# What hour the archive's provisional daily flows are stamped with, whether each day's label is
# the day its mean covers, and which stations' records are 0 on every day (#319, #339).
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/station_day_stamps.R
#
# wet:::wet_provisional_daily() takes the UTC calendar date of each stamp as the day. The
# ECCC daily means in the water-temp-bc archive (Parameter=6) are stamped at one of two hours, and
# at UTC-7 stations one of them is 01:00 local standard time, so the label is checked
# against HYDAT, whose approved days are known: per station, the mean absolute log difference
# between the provisional flow labelled day d and HYDAT's flow on d-1, d and d+1, over the
# days where all four are above 0. A label a day off would match HYDAT's neighbour best.
# At least 60 such days; a station with fewer is not compared.
#
# Offsets are tidyhydat::allstations' standard offset. Reads the archive once (public, no
# credentials) and HYDAT from wet's cache; no database. Writes
# data/checks/station_day_stamps_<read date, UTC>.txt. The archive grows monthly, so a
# rerun on another day reads other rows; the report carries its read date and row count.

pkgload::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")  # wb_release(), wb_hydat()
release <- wb_release()
hydat <- wb_hydat(release)
read_date <- format(Sys.time(), "%Y%m%d", tz = "UTC")
min_days <- 60L

# ---- the archive, one read -------------------------------------------------------------------------
root <- getOption("wet.provisional_root", "s3://water-temp-bc/data/canonical/Parameter=6/")
con <- DBI::dbConnect(duckdb::duckdb())
if (startsWith(root, "s3://")) {
  invisible(DBI::dbExecute(con, "INSTALL httpfs; LOAD httpfs;"))
  invisible(DBI::dbExecute(con, "CREATE SECRET wet_anon (TYPE s3, PROVIDER config, REGION 'us-west-2')"))
}
d <- DBI::dbGetQuery(con, sprintf(
  "SELECT STATION_NUMBER id, epoch_ms(Date)::BIGINT AS ms, Value q FROM read_parquet(%s)
   WHERE Value IS NOT NULL ORDER BY 1, 2",
  DBI::dbQuoteString(con, paste0(sub("/?$", "/", root), "*.parquet"))))
DBI::dbDisconnect(con, shutdown = TRUE)
stopifnot(nrow(d) > 0)
d$ms <- as.numeric(d$ms)
day_ms <- 864e5
d$day <- as.Date(floor(d$ms / day_ms), origin = "1970-01-01")
d$stamp <- sprintf("%02d:%02d", as.integer((d$ms %% day_ms) %/% 36e5), as.integer((d$ms %% 36e5) %/% 6e4))
twice <- sum(duplicated(d[c("id", "day")]))
st <- data.frame(id = unique(d$id))
st$stamp <- vapply(split(d$stamp, factor(d$id, st$id)), function(x) paste(sort(unique(x)), collapse = "+"), "")
all_st <- tidyhydat::allstations
st$offset <- all_st$standard_offset[match(st$id, all_st$STATION_NUMBER)]
st$sub <- substr(st$id, 1, 3)
st$n <- as.integer(table(factor(d$id, st$id)))
st$zero <- vapply(split(d$q == 0, factor(d$id, st$id)), sum, 0L)
st$local <- ifelse(st$stamp %in% c("07:00", "08:00") & !is.na(st$offset),
                   sprintf("%02d:00", (as.integer(substr(st$stamp, 1, 2)) + as.integer(st$offset)) %% 24L), "?")

# ---- the label against HYDAT's day ------------------------------------------------------------------------
hy <- wet:::wet_hydat_daily(hydat, st$id)
hy <- hy[hy$date >= min(d$day) - 1, ]
hk <- paste(hy$station_number, as.integer(hy$date))
lags <- c(-1L, 0L, 1L)
h <- vapply(lags, function(l) hy$q_m3s[match(paste(d$id, as.integer(d$day) + l), hk)], numeric(nrow(d)))
ok <- d$q > 0 & rowSums(is.na(h)) == 0 & rowSums(h > 0, na.rm = TRUE) == 3
off <- abs(log(h[ok, ] / d$q[ok]))
by <- factor(d$id[ok], st$id)
st$compared <- as.integer(table(by))
m <- vapply(seq_along(lags), function(j) as.vector(tapply(off[, j], by, mean)), numeric(nrow(st)))
st$same <- as.vector(tapply(off[, 2] < 0.005, by, mean))
use <- st$compared >= min_days
best <- rep(NA_character_, nrow(st))
best[use] <- apply(m[use, , drop = FALSE], 1, function(x) paste(sprintf("%+d", lags[x == min(x)]), collapse = " and "))
st$best <- best

# ---- report --------------------------------------------------------------------------------------------------
tz <- ifelse(is.na(st$offset), "no offset", sprintf("UTC%+d", as.integer(st$offset)))
grp <- paste0(tz, ", stamped ", st$stamp, " UTC (", st$local, " local standard time)")
subs <- function(i) {
  t <- table(st$sub[i])
  paste(sprintf("%s %d", names(t), as.integer(t)), collapse = ", ")
}
some <- st[st$zero > 0 & st$zero < st$n, ]
some <- some[order(-some$zero / some$n, some$id), ]
allz <- st[st$zero == st$n, ]
stamped <- function(o, s) !is.na(st$offset) & st$offset == o & st$stamp == s
out <- c(
  sprintf("The archive's provisional daily flows: their stamps, their day labels and their zeros (#319, #339), read %s",
          read_date),
  "Produced by scripts/station_day_stamps.R, whose header gives the comparison.",
  sprintf("%d rows at %d stations, %s to %s; station-days given twice: %d; HYDAT %s", nrow(d), nrow(st), min(d$day),
          max(d$day), twice, release),
  "",
  "== Stations by standard offset and stamp",
  unlist(lapply(sort(unique(grp)), function(g) {
    i <- grp == g
    c(sprintf("  %-62s %d stations", g, sum(i)), if (any(st$offset[i] %in% -7)) paste0("    ", subs(i)))
  })),
  sprintf("  stations with more than one stamp: %d", sum(grepl("+", st$stamp, fixed = TRUE))),
  "",
  sprintf("== The label against HYDAT's day, at the %d stations with %d days to compare", sum(use), min_days),
  "  the day of HYDAT the provisional label matches best (-1 the day before, +0 the same day, +1 the day after)",
  unlist(lapply(sort(unique(grp[use])), function(g) {
    i <- use & grp == g
    t <- table(st$best[i])
    sprintf("  %-62s %s; within 0.5 %% on the same day: %.0f to %.0f %% of days", g,
            paste(sprintf("%s: %d", names(t), as.integer(t)), collapse = ", "), 100 * min(st$same[i]),
            100 * max(st$same[i]))
  })),
  sprintf("  stations whose best day is not the same day alone: %s",
          if (any(st$best[use] != "+0")) paste(st$id[use][st$best[use] != "+0"], collapse = ", ") else "none"),
  "",
  "== The UTC-7 stations: stamp, days compared, mean absolute log difference at -1, 0 and +1, same-day share",
  local({
    i <- which(!is.na(st$offset) & st$offset == -7)
    f <- function(x) ifelse(is.na(x), "     -", sprintf("%6.4f", x))
    sprintf("  %s  %s  %5d  %s %s %s  %s", st$id[i], st$stamp[i], st$compared[i], f(m[i, 1]), f(m[i, 2]), f(m[i, 3]),
            ifelse(is.na(st$same[i]), "-", sprintf("%.0f %%", 100 * st$same[i])))
  }),
  "",
  "== Records that are 0",
  sprintf("  0 on every day: %d station%s%s", nrow(allz), if (nrow(allz) == 1) "" else "s",
          if (nrow(allz)) paste0(" (", paste(sprintf("%s, %d days", allz$id, allz$n), collapse = "; "), ")") else ""),
  sprintf("  0 on some days and above 0 on others: %d", nrow(some)),
  sprintf("    %s  %d of %d days", some$id, some$zero, some$n))
f <- file.path("data", "checks", sprintf("station_day_stamps_%s.txt", read_date))
writeLines(out, f, useBytes = TRUE)
message("wrote ", f)
