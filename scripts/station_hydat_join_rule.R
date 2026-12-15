# A HYDAT gauge continued by the provincial station at its site (#227, move 26's batch 30, #242):
# the same-flow rule, as constants and pure functions. Sourced by scripts/station_hydat_join.R
# after scripts/station_sources_lib.R, and tested by tests/testthat/test-station_hydat_join_rule.R.
# Needs no database and no download.
#
# Registered in a commit of its own, with its test, before scripts/station_hydat_join.R existed
# or any HYDAT or provincial value was read for either pair under it. The script records this
# file's registering commit in its report and in the table it writes, and stops when this file
# differs from that commit.
#
# ---- The rule -------------------------------------------------------------------------------
# Decided at #242's plan gates: the join and the check (2026-11-26, decisions 1 and 2), and
# which pairs and the minimums (2026-12-14, answers 1a and 2a).
#
# Candidates (hj_candidates()). A provincial station of the snapshot's registry
# (bcenv_<snapshot>_hydat.csv) whose `hydat_site` names a HYDAT gauge, where
#   - the provincial station is natural in the shipped regulation status
#     (regulation_<snapshot>.csv; the registry's own `regulation` column is the survey's);
#   - the HYDAT gauge holds a 1981-2010 baseline: it is in
#     wet_station_select(hydat, 1981:2010, min_years = 10), which also makes it natural (HYDAT's
#     REGULATED = 0);
#   - the HYDAT gauge stopped before the provincial record began: its last HYDAT day is before
#     the registry's `first`.
# The provincial station's own days only; a Water Tool or Hakai listing that continues it is
# not part of the pair.
#
# Eras. The HYDAT era is the calendar years of the HYDAT gauge's HYDAT days (approved only; the
# federal provisional and real-time feeds are not read). The provincial era is the calendar
# years of the provincial station's days as wet_station_daily(sources = "bcenv") gives them,
# "unchecked" days included.
#
# Monthly flow (hj_months()). A month counts for a record where it holds a flow on every day
# of the month; its value is the mean of those days.
#
# Reference. A BC HYDAT gauge whose regulation flag is 0 (as wet_station_select() reads them),
# the pair's own HYDAT gauge excluded, searched nearest first by distance in BC Albers from the
# provincial station's point (albers() in scripts/station_sources_lib.R, as hydat_match()
# measures), ties broken by station number. Its days are HYDAT's approved days only, so a
# provincial year after the reference's last HYDAT year is not counted. The first gauge that
# spans both eras is taken (hj_reference()); none within the search is "no reference".
#
# Ratios and a year's value (hj_pairs(), hj_era_values()). A month's ratio is the record's
# monthly flow over the reference's, for a month both count and where the reference's monthly
# flow is above 0. Only calendar months that have a ratio in at least one year of each era are
# compared, in both eras. A year's value is the median of its ratios over those months, and a
# year counts with at least hj_min_months of them.
#
# Spanning. A reference spans both eras with at least hj_min_years counted years in the HYDAT
# gauge's era and hj_min_years in the provincial station's.
#
# Verdict (hj_verdict()). With no reference: not joined, "no reference spans both eras". With
# fewer counted years than hj_min_years in either era: not joined, "too few years". Otherwise
# the provincial years' median ratio is the median of the provincial years' values, and the
# pair joins where it lies inside the range, minimum to maximum inclusive, of the HYDAT years'
# values; else not joined, "outside the HYDAT years' range".
#
# What was seen before this was registered. The donor test (#211) already read both provincial
# records' window statistics against nearby HYDAT gauges by OLS extension (slopes 0.73 for
# 08JC0002 and 1.39 for 08NH0001, data/checks/departure_donors_20260717_20261028.txt, section
# 4), and #227 measured the pairs from the registry and HYDAT's station table: 16 natural
# provincial stations at a HYDAT site, of which 2 sit at a natural HYDAT gauge with a 1981-2010
# baseline that stopped before the provincial record began, 08JC0002 at 08JC017 (HYDAT
# 1997-2007, provincial 2016-2020) and 08NH0001 at 08NJ168 (HYDAT 1983-2015, provincial
# 2016-2026). No monthly flow, ratio or reference was computed for either pair before this
# commit.
#
# Amendments. A change after any value is read under this rule is dated and appended below this
# header, with the reason; the registering commit moves with it.
# ---------------------------------------------------------------------------------------------

hj_baseline_years <- 1981:2010  # the baseline the join is for
hj_baseline_min_years <- 10L    # complete years in it, as wet_station_select()'s default
hj_min_months <- 3L             # compared months a year needs to count
hj_min_years <- 3L              # counted years each era needs

# The candidate pairs. `prov`: station_number, hydat_site (NA where none), first (Date, the
# registry's first day), regulation (the shipped status), hydat_last (Date, the HYDAT gauge's
# last HYDAT day; NA where it has none) and baseline (TRUE where the HYDAT gauge holds a
# 1981-2010 baseline). Returns the qualifying rows, ordered by station number.
hj_candidates <- function(prov) {
  ok <- !is.na(prov$hydat_site) & prov$regulation %in% "natural" & prov$baseline %in% TRUE &
    !is.na(prov$hydat_last) & !is.na(prov$first) & prov$hydat_last < prov$first
  out <- prov[ok, ]
  out <- out[order(out$station_number, method = "radix"), ]
  rownames(out) <- NULL
  out
}

# Complete months of one record. `days`: date (Date), q_m3s, one row per day with a flow.
# Returns year, month, q (the month's mean flow) for each month holding a flow on every day.
hj_months <- function(days) {
  days <- days[!is.na(days$q_m3s), ]
  if (!nrow(days)) return(data.frame(year = integer(), month = integer(), q = numeric()))
  if (anyDuplicated(days$date)) stop("hj_months(): a day given twice", call. = FALSE)
  y <- as.integer(format(days$date, "%Y"))
  m <- as.integer(format(days$date, "%m"))
  key <- y * 100L + m
  n <- tapply(days$q_m3s, key, length)
  q <- tapply(days$q_m3s, key, mean)
  k <- as.integer(names(n))
  first <- as.Date(sprintf("%04d-%02d-01", k %/% 100L, k %% 100L))
  dim <- vapply(seq_along(first), function(i) {
    as.integer(format(seq(first[i], by = "month", length.out = 2)[2] - 1, "%d"))
  }, 1L)
  full <- as.vector(n) == dim
  out <- data.frame(year = k[full] %/% 100L, month = k[full] %% 100L, q = as.vector(q)[full])
  rownames(out) <- NULL
  out
}

# Monthly ratios of a record to a reference: the months both count, where the reference's flow
# is above 0. `rec`, `ref`: hj_months() output. Returns year, month, ratio.
hj_pairs <- function(rec, ref) {
  x <- merge(rec, ref, by = c("year", "month"), suffixes = c("_rec", "_ref"))
  x <- x[x$q_ref > 0, ]
  out <- data.frame(year = x$year, month = x$month, ratio = x$q_rec / x$q_ref)
  out <- out[order(out$year, out$month), ]
  rownames(out) <- NULL
  out
}

# Each era's counted years. `hydat`, `prov`: hj_pairs() output for the HYDAT gauge and the
# provincial station against one reference. Compares only calendar months with a ratio in at
# least one year of each era; a year counts with at least hj_min_months of them, its value the
# median of their ratios. Returns list(hydat, prov, months), each era a data.frame(year,
# n_months, value) and months the calendar months compared.
hj_era_values <- function(hydat, prov) {
  months <- sort(intersect(unique(hydat$month), unique(prov$month)))
  per_year <- function(p) {
    p <- p[p$month %in% months, ]
    if (!nrow(p)) return(data.frame(year = integer(), n_months = integer(), value = numeric()))
    yrs <- sort(unique(p$year))
    n <- vapply(yrs, function(y) sum(p$year == y), 1L)
    v <- vapply(yrs, function(y) stats::median(p$ratio[p$year == y]), 0)
    out <- data.frame(year = yrs, n_months = n, value = v)
    out[out$n_months >= hj_min_months, , drop = FALSE]
  }
  out <- list(hydat = per_year(hydat), prov = per_year(prov), months = months)
  rownames(out$hydat) <- NULL
  rownames(out$prov) <- NULL
  out
}

# Whether one reference's era values span both eras.
hj_spans <- function(vals) {
  !is.null(vals) && nrow(vals$hydat) >= hj_min_years && nrow(vals$prov) >= hj_min_years
}

# The reference: the first of `cands` (station_number, distance_km), nearest first and ties by
# station number, whose era values span both eras. `values_of(station_number)` returns that
# gauge's hj_era_values() (or NULL where it holds no HYDAT days). Returns list(station_number,
# distance_km, vals, tried), or NULL with no reference among the candidates; `tried` counts
# the gauges read.
hj_reference <- function(cands, values_of) {
  cands <- cands[order(cands$distance_km, cands$station_number, method = "radix"), ]
  for (i in seq_len(nrow(cands))) {
    vals <- values_of(cands$station_number[i])
    if (hj_spans(vals)) {
      return(list(station_number = cands$station_number[i], distance_km = cands$distance_km[i],
                  vals = vals, tried = i))
    }
  }
  NULL
}

# The verdict for one pair. `ref`: hj_reference() output or NULL. Returns a one-row
# data.frame(joined, reason, n_hydat, n_prov, prov_median, hydat_min, hydat_max).
hj_verdict <- function(ref) {
  row <- function(joined, reason, vals = NULL) {
    h <- if (is.null(vals)) numeric() else vals$hydat$value
    p <- if (is.null(vals)) numeric() else vals$prov$value
    data.frame(joined = joined, reason = reason, n_hydat = length(h), n_prov = length(p),
               prov_median = if (length(p)) stats::median(p) else NA_real_,
               hydat_min = if (length(h)) min(h) else NA_real_,
               hydat_max = if (length(h)) max(h) else NA_real_)
  }
  if (is.null(ref)) return(row(FALSE, "no reference spans both eras"))
  vals <- ref$vals
  if (nrow(vals$hydat) < hj_min_years || nrow(vals$prov) < hj_min_years) {
    return(row(FALSE, "too few years", vals))
  }
  med <- stats::median(vals$prov$value)
  if (med >= min(vals$hydat$value) && med <= max(vals$hydat$value)) {
    row(TRUE, "inside the HYDAT years' range", vals)
  } else {
    row(FALSE, "outside the HYDAT years' range", vals)
  }
}
