# Whether Five Mile Creek's provincial years measure the same flow as the rest of its record
# (#321): 08NH0001, joined under 08NJ168 (scripts/station_hydat_join.R, #227), against the
# HYDAT gauge's own range and five nearby gauges, and the days the high flows span.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/station_hydat_join_years.R
#
# Reads HYDAT at the release (wb_hydat()) and the pinned provincial snapshot from wet's cache,
# its stored days (wet:::wet_bcenv_days(), before any read-time rule drops a day, so the
# report reads the same whatever wet_bcenv_daily() leaves out) and its hourly files for the
# grades. No download, no database. Writes data/checks/station_hydat_join_years_<snapshot>.txt,
# with no time in it, so a rerun writes the same bytes. It decides nothing: what is done with
# the days is the owner's (2026-12-28: they are dropped). It then stops unless the reader's table
# of them, wet:::wet_bcenv_faults, holds the days measured here.
#
# The test, written before this script was first run. The plan's probe had already counted the
# high months (above the range at most references in every month from January 2021 to April
# 2023 but June 2021, and in October 2016); the day test had not been tried. (June 2022 has too
# few days for a ratio, which the probe's count passed over; the report names such months.)
# - References: the five gauges the probe read, 08NE087, 08NH115, 08NJ026, 08NJ130 and 08NJ160.
# - Monthly ratio: the gauge's mean flow over the reference's, on the days both hold, in months
#   with at least 20 such days and a reference mean above 0.
# - A month is high when its ratio is above the largest 1983-2015 ratio (the HYDAT gauge's
#   record) of that calendar month, at more than half of the references that have one. Months
#   below the smallest are counted the same way, and named.
# - The excursion is the longest run of high months, a single month that is not high inside it
#   allowed.
# - A day is high when its ratio is above that same monthly limit at more than half of the
#   references that have the day. The first day of the excursion is the one, in its first
#   month and the month before, that best splits the days into not high before it and high
#   from it on (the fewest days on the wrong side, the earliest on a tie); the last day is
#   found the same way in its last month and the month after, the latest on a tie.
# - The join's verdict is computed again by the registered rule's own functions
#   (scripts/station_hydat_join_rule.R) with the excursion's days left out.

pkgload::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")  # wb_release(), wb_hydat()
source("scripts/station_hydat_join_rule.R")
release <- wb_release()
hydat <- wb_hydat(release)
snapshot <- wet_bcenv_snapshot
cache <- tools::R_user_dir("wet", "cache")
gauge <- "08NJ168"
station <- "08NH0001"
refs <- c("08NE087", "08NH115", "08NJ026", "08NJ130", "08NJ160")
join_ref <- "08NJ130"
min_common <- 20L
base_years <- 1983:2015
fmt <- function(x, d = 2) ifelse(is.na(x), "-", formatC(x, format = "f", digits = d))

# ---- the days ------------------------------------------------------------------------------------
con <- wet:::wet_hydat_connect(hydat)
nm <- DBI::dbGetQuery(con, sprintf("SELECT STATION_NUMBER id, STATION_NAME name FROM STATIONS WHERE STATION_NUMBER IN (%s)",
                                   paste0("'", c(gauge, refs), "'", collapse = ", ")))
DBI::dbDisconnect(con)
hy <- wet:::wet_hydat_daily(hydat, c(gauge, refs))
fed <- hy[hy$station_number == gauge, c("date", "q_m3s")]
stored <- wet:::wet_bcenv_days_read(wet:::wet_bcenv_days(snapshot, cache), station)
stored <- stored[order(stored$date), ]
prov <- stored[stored$hours >= wet:::wet_bcenv_min_hours & stored$q_m3s >= 0, ]
prov$status <- ifelse(prov$ungraded > 0, "unchecked", "provisional")
stopifnot(nrow(prov) > 0, max(fed$date) < min(prov$date), !anyDuplicated(prov$date))
rec <- rbind(fed, prov[c("date", "q_m3s")])

# ---- ratios to each reference, by month and by day --------------------------------------------------
ym <- function(d) as.integer(format(d, "%Y")) * 100L + as.integer(format(d, "%m"))
pair <- function(r) {
  x <- merge(rec, hy[hy$station_number == r, c("date", "q_m3s")], by = "date", suffixes = c("", "_ref"))
  x$ym <- ym(x$date)
  x$ref <- rep(r, nrow(x))
  x
}
days <- do.call(rbind, lapply(refs, pair))
k <- paste(days$ref, days$ym)
mon <- data.frame(key = unique(k))
mon$ref <- substr(mon$key, 1, 7)
mon$ym <- as.integer(substr(mon$key, 9, 14))
i <- factor(k, mon$key)
mon$n <- as.integer(table(i))
mon$ratio <- as.vector(tapply(days$q_m3s, i, mean)) / as.vector(tapply(days$q_m3s_ref, i, mean))
mon <- mon[mon$n >= min_common & is.finite(mon$ratio), ]
mon$month <- mon$ym %% 100L
base <- mon[mon$ym %/% 100L %in% base_years, ]
lim <- stats::aggregate(ratio ~ ref + month, base, function(x) c(lo = min(x), hi = max(x), n = length(x)))
lim <- data.frame(ref = lim$ref, month = lim$month, lim$ratio)
at <- function(ref, month) match(paste(ref, month), paste(lim$ref, lim$month))
mon$high <- mon$ratio > lim$hi[at(mon$ref, mon$month)]
mon$low <- mon$ratio < lim$lo[at(mon$ref, mon$month)]
new <- mon[mon$ym >= ym(min(prov$date)) & !is.na(mon$high), ]
votes <- data.frame(ym = sort(unique(new$ym)))
votes$n <- vapply(votes$ym, function(m) sum(new$ym == m), 0L)
votes$high <- vapply(votes$ym, function(m) sum(new$high[new$ym == m]), 0L)
votes$low <- vapply(votes$ym, function(m) sum(new$low[new$ym == m]), 0L)
votes$is_high <- votes$high > votes$n / 2
votes$is_low <- votes$low > votes$n / 2

# the longest run of high months, one month not high allowed inside it
idx <- function(m) (m %/% 100L) * 12L + m %% 100L - 1L
unidx <- function(x) (x %/% 12L) * 100L + x %% 12L + 1L
h <- idx(votes$ym[votes$is_high])
stopifnot(length(h) > 0)
run <- cumsum(c(TRUE, diff(h) > 2L))
long <- which.max(table(run))
span_m <- range(h[run == long])

# the day each end falls on
days$month <- days$ym %% 100L
days$high <- days$q_m3s / days$q_m3s_ref > lim$hi[at(days$ref, days$month)]
dd <- days[days$date >= min(prov$date) & days$q_m3s_ref > 0 & !is.na(days$high), ]
day <- data.frame(date = sort(unique(dd$date)))
j <- factor(as.integer(dd$date), as.integer(day$date))
day$high <- as.vector(tapply(dd$high, j, mean)) > 0.5
edge <- function(months, start) {
  w <- day[idx(ym(day$date)) %in% months, ]
  wrong <- vapply(seq_len(nrow(w)), function(s) {
    inside <- if (start) seq_len(nrow(w)) >= s else seq_len(nrow(w)) <= s
    sum(inside != w$high)
  }, 0L)
  s <- if (start) which(wrong == min(wrong))[1] else utils::tail(which(wrong == min(wrong)), 1)
  list(date = w$date[s], wrong = min(wrong), n = nrow(w))
}
first <- edge(span_m[1] + c(-1L, 0L), TRUE)
last <- edge(span_m[2] + c(0L, 1L), FALSE)
in_span <- prov$date >= first$date & prov$date <= last$date

# ---- the hourly grades through the span ----------------------------------------------------------------
con <- DBI::dbConnect(duckdb::duckdb())
wet:::wet_bcenv_hours(con, wet:::wet_bcenv(snapshot, cache))
gr <- DBI::dbGetQuery(con, sprintf(
  "SELECT CAST(CAST(t AS TIMESTAMP) - INTERVAL 8 HOUR AS DATE) BETWEEN DATE '%s' AND DATE '%s' AS inside, grade,
          count(*)::INTEGER AS n FROM h WHERE id = '%s' GROUP BY 1, 2 ORDER BY 1 DESC, 3 DESC, 2",
  first$date, last$date, station))
DBI::dbDisconnect(con, shutdown = TRUE)

# ---- the join with the span left out ----------------------------------------------------------------------
ref_m <- hj_months(hy[hy$station_number == join_ref, ])
verdict <- function(p) {
  vals <- hj_era_values(hj_pairs(hj_months(fed), ref_m), hj_pairs(hj_months(p), ref_m))
  list(v = hj_verdict(list(vals = vals)), prov = vals$prov)
}
v_all <- verdict(prov)
v_out <- verdict(prov[!in_span, ])

# ---- the report ----------------------------------------------------------------------------------------------
month_name <- function(m) sprintf("%d-%02d", m %/% 100L, m %% 100L)
yr <- as.integer(format(rec$date, "%Y"))
by_year <- lapply(2016:max(as.integer(format(prov$date, "%Y"))), function(y) {
  v <- vapply(refs, function(r) {
    x <- days[days$ref == r & days$ym %/% 100L == y & days$q_m3s_ref > 0, ]
    if (nrow(x) < 90) NA_real_ else stats::median(x$q_m3s / x$q_m3s_ref)
  }, 0)
  if (all(is.na(v))) return(NULL)
  sprintf("  %d %s", y, paste(sprintf("%9s", fmt(v)), collapse = ""))
})
base_med <- vapply(refs, function(r) {
  x <- days[days$ref == r & days$ym %/% 100L %in% base_years & days$q_m3s_ref > 0, ]
  a <- tapply(x$q_m3s / x$q_m3s_ref, x$ym %/% 100L, stats::median)[table(x$ym %/% 100L) >= 90]
  paste0(fmt(min(a)), "-", fmt(max(a)))
}, "")
fed_m <- hj_months(fed)
prov_m <- hj_months(prov)
prov_m <- prov_m[prov_m$year * 100L + prov_m$month >= ym(first$date) & prov_m$year * 100L + prov_m$month <= ym(last$date), ]
fed_day <- vapply(1:12, function(m) max(fed$q_m3s[as.integer(format(fed$date, "%m")) == m]), 0)
fed_mean <- vapply(1:12, function(m) mean(fed_m$q[fed_m$month == m]), 0)
fed_max <- vapply(1:12, function(m) max(fed_m$q[fed_m$month == m]), 0)
odd <- votes[votes$is_high & !(idx(votes$ym) >= span_m[1] & idx(votes$ym) <= span_m[2]), ]
no_ratio <- setdiff(seq(span_m[1], span_m[2]), idx(votes$ym))   # span months with too few common days
inside_not <- votes[!votes$is_high & idx(votes$ym) >= span_m[1] & idx(votes$ym) <= span_m[2], ]
st_tab <- function(p) paste(sprintf("%s %d", names(table(p$status)), as.integer(table(p$status))), collapse = ", ")
gr_line <- function(w) {
  g <- gr[gr$inside == w, ]
  paste(sprintf("%s %d", g$grade, g$n), collapse = ", ")
}
vv <- function(x) sprintf("%s (%s): provincial median %s over %d years; HYDAT range %s to %s",
                          if (x$v$joined) "JOINED" else "NOT JOINED", x$v$reason, fmt(x$v$prov_median), x$v$n_prov,
                          fmt(x$v$hydat_min), fmt(x$v$hydat_max))
report <- c(
  sprintf("Five Mile Creek's provincial years, %s joined under %s (#321), snapshot %s, HYDAT %s", station, gauge, snapshot,
          release),
  "Produced by scripts/station_hydat_join_years.R, whose header states the test.",
  sprintf("stored days %s; days of at least %d hours, none dropped by a read-time rule", wet:::wet_bcenv_days_key(snapshot),
          wet:::wet_bcenv_min_hours),
  "",
  sprintf("reference %s: %s", refs, nm$name[match(refs, nm$id)]),
  "",
  "== Median daily ratio of the gauge to each reference, by year (years with 90 common days)",
  sprintf("  year %s", paste(sprintf("%9s", refs), collapse = "")),
  unlist(by_year),
  sprintf("  1983-2015 yearly medians at %s: %s", refs, base_med),
  "",
  "== Months above the 1983-2015 ratios of the calendar month, at how many references",
  sprintf("  %s  high at %d of %d%s", month_name(votes$ym), votes$high, votes$n, ifelse(votes$is_high, "  HIGH", ""))[
    votes$high > 0],
  sprintf("  months with a ratio: %d; high at most references: %d; low at most references: %d%s", nrow(votes),
          sum(votes$is_high), sum(votes$is_low),
          if (any(votes$is_low)) paste0(" (", paste(month_name(votes$ym[votes$is_low]), collapse = ", "), ")") else ""),
  sprintf("  the excursion's months: %s to %s; inside it, not high: %s; with too few days for a ratio: %s; high outside it: %s", month_name(unidx(span_m[1])),
          month_name(unidx(span_m[2])),
          if (nrow(inside_not)) paste(month_name(inside_not$ym), collapse = ", ") else "none",
          if (length(no_ratio)) paste(month_name(unidx(no_ratio)), collapse = ", ") else "none",
          if (nrow(odd)) paste(month_name(odd$ym), collapse = ", ") else "none"),
  "",
  "== The excursion's days",
  sprintf("  first day %s (%d of %d days in the two months on the wrong side of it)", first$date, first$wrong, first$n),
  sprintf("  last day  %s (%d of %d days in the two months on the wrong side of it)", last$date, last$wrong, last$n),
  sprintf("  days inside: %d (%s); outside: %d (%s)", sum(in_span), st_tab(prov[in_span, ]), sum(!in_span),
          st_tab(prov[!in_span, ])),
  sprintf("  hours inside, by grade: %s", gr_line(TRUE)),
  sprintf("  hours outside, by grade: %s", gr_line(FALSE)),
  "",
  "== Daily flow around each end (m3/s), with how the day reads",
  unlist(lapply(list(first$date, last$date), function(d) {
    w <- prov[prov$date >= d - 8 & prov$date <= d + 8, ]
    c(sprintf("  %s  %7.3f  %s", w$date, w$q_m3s, ifelse(day$high[match(w$date, day$date)], "high", "not high")), "")
  })),
  sprintf("== Complete months of the excursion (m3/s): the station, then %s's 1983-2015 mean, highest month and highest day",
          gauge),
  sprintf("  %d-%02d  %7.3f   %6.3f  %6.3f  %6.3f", prov_m$year, prov_m$month, prov_m$q, fed_mean[prov_m$month],
          fed_max[prov_m$month], fed_day[prov_m$month]),
  "",
  sprintf("== The join's verdict against %s, by the registered rule's functions", join_ref),
  sprintf("  every day:                 %s", vv(v_all)),
  sprintf("  the excursion left out:    %s", vv(v_out)),
  sprintf("  provincial years left (year, months, ratio): %s",
          paste(sprintf("%d %d %s", v_out$prov$year, v_out$prov$n_months, fmt(v_out$prov$value)), collapse = "; ")),
  "",
  "Attribution: the gauge's record. The references are five separate gauges, and all or most of them",
  "read the same months high, so no one reference makes the excursion. The files read give no cause",
  "(a rating, a shift or the stage sensor), and most of the days carry a grade, so nothing in them marks it.")
out <- file.path("data", "checks", sprintf("station_hydat_join_years_%s.txt", snapshot))
writeLines(report, out, useBytes = TRUE)
message("wrote ", out)
fault <- wet:::wet_bcenv_faults[wet:::wet_bcenv_faults$station_number == station, ]
if (!identical(paste(fault$from, fault$to), paste(first$date, last$date))) {
  stop("wet_bcenv_faults does not hold the days measured here, ", first$date, " to ", last$date,
       ": a changed span goes to the owner where it moves by more than a month", call. = FALSE)
}
