# PCIC's channel-scale water temperature at the stations (#240, #219): the rule, registered in
# this file before scripts/channel_temp_compare.R existed and before any PCIC water temperature
# at a station of the frame was read for this comparison, and the functions that apply it.
# scripts/channel_temp_compare.R sources this file and refuses to run when it differs from its
# registering commit. No database, no download: the script supplies every input. The thresholds
# are the owner's (#240's plan gate, decision 2a, 2026-12-17).
#
# ---- question --------------------------------------------------------------------------------
#
# How close is PCIC's routed water temperature (hydromosaic, Raven's thermal wrapper over
# VIC-GL) to the station records, in daily error and in growing season degree days (GSDD), set
# beside the whole-station baseline (#213) on the same truth set; and are its CMIP6 runs close
# enough in degree days to trust a change over time?
#
# ---- population ------------------------------------------------------------------------------
#
# The stations of the holdout frame the tracked data/checks/temp_baseline.txt names, and their
# truth station-years (1 March - 30 November observed, no gap over 2 days). A station's outlet
# is the sub-basin its segment belongs to (pcic.segment_weights.subid), when that outlet is
# placed (pcic.fwa_crosswalk.flag NULL) on the station's own segment; a station with none is
# counted and reported, never scored. A station's class is HYDAT's regulation flag as the
# frame holds it: "natural", "regulated" or unflagged. Every verdict reads natural stations
# only; regulated and unflagged stations are scored and printed as a breakdown.
#
# ---- series and degree days ------------------------------------------------------------------
#
# PCIC's series at an outlet: the daily water_temp hydromosaic serves for a run, requested only
# where the outlet's listing names that run's water_temp. PNWNAmet (historical, to 2012) and
# the CMIP6 GCMs under "historical, ssp245" (ct_scenario), MBCn-corrected, to 2100.
# GSDD of a series in a year: gsdd_year() of scripts/temp_fill_validate.R, taken as the
# baseline takes it (1 March - 30 November, gaps of 1-2 days interpolated, then
# wet_temp_gsdd()). The observed GSDD of a truth station-year is the baseline's gsdd_obs
# (data/temp_baseline/scores_<frame>.rds).
# NA clause. A series with no GSDD in a year (gsdd::gsdd() finds no season) leaves that
# station-year out of every statistic that reads it, and the number left out is printed.
#
# ---- pool 1: PNWNAmet against the baseline (paired) ------------------------------------------
#
# The truth station-years up to ct_end (2012, PNWNAmet's last year) at stations with an
# outlet. The baseline is the candidate the tracked report's verdict names
# (scores$verdict$baseline), its GSDD per station-year read from scores_<frame>.rds in both
# pools (blocked and leak-free). A station-year enters when PNWNAmet, the observed year and
# the baseline in both pools all have a GSDD.
# Statistic, for PNWNAmet and for the baseline in each pool: the mean over stations of each
# station's mean absolute GSDD error over its paired years (degC-days), the baseline's own
# statistic.
# Verdict (ct_paired()):
#   - fewer than ct_min_paired (10) natural stations: "too few to tell";
#   - PNWNAmet's statistic at least ct_displace (10) degC-days below the baseline's in both
#     pools (exactly 10 included): "PNWNAmet beats the baseline";
#   - otherwise: "PNWNAmet does not beat the baseline".
# Printed beside it and deciding nothing: daily RMSE and bias of PNWNAmet on the baseline's
# days (the observed days of 1 March - 30 November in the paired station-years), every day
# PCIC and the station share as context, the mean and donor candidates and the own-parameter
# benchmark on the same station-years.
#
# ---- pool 2: CMIP6 degree days (unpaired) ----------------------------------------------------
#
# Natural stations with an outlet. A GCM's weather is not the observed year's, so no year is
# paired with its own: each station's observed mean GSDD over its truth years is set against
# each GCM's mean GSDD over the same years. The GCMs are those the outlet's listing names under
# ct_scenario (known before registration: 9, and 8 on the coast, which has no TaiESM1). A
# station enters with at least ct_min_years (3) truth years left after the NA clause (a year is
# left out when the observed year or any of the station's GCMs has no GSDD in it) and at least
# ct_min_gcms (8) GCMs; the others are counted.
# Per station: inside when the observed mean lies in [min, max] of the GCMs' means (both ends
# included); its bias is the median of the GCMs' means minus the observed mean.
# Verdict (ct_unpaired()): "close enough to trust a change over time" when the share of
# stations inside is at least ct_inside (0.7) and the median over stations of the bias is
# within +-ct_bias (50) degC-days (both ends included); otherwise "not close enough", naming
# the part that failed. Context, deciding nothing: exchangeable members put a station inside
# the range of n GCMs with probability (n - 1) / (n + 1), 0.8 with 9 and 0.78 with 8.
# Printed beside it and deciding nothing: each GCM's median bias, the regulated and unflagged
# stations scored the same way, and the breakdowns.
#
# ---- breakdowns, deciding nothing ------------------------------------------------------------
#
# The baseline's: WSC sub-drainage, lake outlet, lake and reservoir cover, glacier cover,
# HYDAT's regulation flag; and PCIC's lake outlets (pcic.fwa_crosswalk.islake).
#
# ---- known before registration ---------------------------------------------------------------
#
# - The pilot (#168, data/checks/channel_scale_pilot_20260717.txt) read PNWNAmet's water
#   temperature at its six sites. At Hope (08MF005, in the frame, truth years 2015-2025) it ran
#   0.50 degC warm, RMSE 3.06 degC over 409 days in 2002-2012. No other station's PCIC water
#   temperature has been read.
# - The baseline's scores as data/checks/temp_baseline.txt prints them on frame df0de9be8a
#   (code a67cac25): baseline regression; GSDD mean absolute error by station 293.9 blocked and
#   298.0 leak-free, the population mean 412.8 and 414.1, donor 308.2 and 319.7, the benchmark
#   97.5 degC-days; daily RMSE 1.94 degC for regression in both pools.
# - Counts on that frame: 209 stations, 168 with an outlet (168 distinct outlets, share 1); 731
#   truth station-years at them, 18 up to 2012 at 15 stations, of which 7 are natural and 8
#   regulated, so pool 1 reads "too few to tell" whatever the scores; 111 natural stations
#   with an outlet, 66 of them with at least 3 truth years. The median interannual standard
#   deviation of observed GSDD is about 152 degC-days (the plan review's measure), which is
#   why pool 2 tests a range and a median bias, not a distance per station.
# ---------------------------------------------------------------------------------------------

ct_end <- 2012L          # PNWNAmet's last year
ct_scenario <- "historical, ssp245"
ct_pools <- c("blocked", "leakfree")
ct_displace <- 10        # degC-days: PNWNAmet beats the baseline by at least this in both pools
ct_min_paired <- 10L     # natural stations pool 1 needs for a verdict
ct_inside <- 0.7         # share of stations whose observed mean lies in the GCMs' range
ct_bias <- 50            # degC-days: the band for the median bias
ct_min_years <- 3L       # truth years a station needs in pool 2
ct_min_gcms <- 8L        # GCMs a station needs in pool 2
ct_digits <- 1           # the report's precision for degC-days

# The mean over stations of each station's mean of `err` (absolute GSDD errors), one value.
ct_station_mean <- function(station, err) {
  stopifnot(length(station) == length(err), length(err) > 0L, !anyNA(err))
  mean(tapply(err, station, mean))
}

# Pool 1. `x`: one row per truth station-year up to ct_end at a station with an outlet, with
# station_number, year, class ("natural", "regulated", "unflagged"), gsdd_obs, pcic (PNWNAmet's
# GSDD) and blocked and leakfree (the baseline's GSDD in each pool). Rows with an NA among the
# GSDDs are left out (the NA clause) and counted. Returns the counts, the statistic per series
# for natural stations, the gains and the verdict.
ct_paired <- function(x) {
  need <- c("station_number", "year", "class", "gsdd_obs", "pcic", ct_pools)
  if (!is.data.frame(x) || !all(need %in% names(x))) stop("x needs ", paste(need, collapse = ", "), call. = FALSE)
  if (any(x$year > ct_end)) stop("pool 1 holds years up to ", ct_end, " only", call. = FALSE)
  if (anyDuplicated(x[c("station_number", "year")])) stop("a station-year appears twice", call. = FALSE)
  if (!all(x$class %in% c("natural", "regulated", "unflagged"))) stop("class must be natural, regulated or unflagged",
                                                                      call. = FALSE)
  ok <- stats::complete.cases(x[c("gsdd_obs", "pcic", ct_pools)])
  left_out <- sum(!ok)
  x <- x[ok, ]
  nat <- x[x$class == "natural", ]
  n_nat <- length(unique(nat$station_number))
  stat <- stats::setNames(rep(NA_real_, 3), c("pcic", ct_pools))
  if (nrow(nat)) {
    for (k in names(stat)) stat[[k]] <- ct_station_mean(nat$station_number, abs(nat[[k]] - nat$gsdd_obs))
  }
  gain <- stat[ct_pools] - stat[["pcic"]]
  verdict <- if (n_nat < ct_min_paired) {
    "too few to tell"
  } else if (all(gain >= ct_displace)) {
    "PNWNAmet beats the baseline"
  } else {
    "PNWNAmet does not beat the baseline"
  }
  list(n_station_years = nrow(x), n_stations = length(unique(x$station_number)), n_natural = n_nat,
       left_out = left_out, stat = stat, gain = gain, verdict = verdict)
}

# Pool 2. `x`: one row per truth station-year and GCM at a station with an outlet, with
# station_number, year, class, gsdd_obs, gcm and gsdd (that GCM's GSDD). Each station carries
# the GCMs its listing names. Returns, per station scored, the observed mean, the GCMs' range
# and bias and whether it is inside; the counts left out; the share inside, the median bias and
# the verdict, over natural stations.
ct_unpaired <- function(x) {
  need <- c("station_number", "year", "class", "gsdd_obs", "gcm", "gsdd")
  if (!is.data.frame(x) || !all(need %in% names(x))) stop("x needs ", paste(need, collapse = ", "), call. = FALSE)
  if (anyDuplicated(x[c("station_number", "year", "gcm")])) stop("a station-year has a GCM twice", call. = FALSE)
  if (!all(x$class %in% c("natural", "regulated", "unflagged"))) stop("class must be natural, regulated or unflagged",
                                                                      call. = FALSE)
  per <- lapply(split(x, x$station_number), function(s) {
    id <- s$station_number[1]
    cls <- s$class[1]
    if (length(unique(s$class)) != 1L) stop("station ", id, " has two classes", call. = FALSE)
    gcms <- sort(unique(s$gcm))
    years <- sort(unique(s$year))
    full <- vapply(years, function(y) {
      r <- s[s$year == y, ]
      !is.na(r$gsdd_obs[1]) && setequal(r$gcm[!is.na(r$gsdd)], gcms)
    }, TRUE)
    s <- s[s$year %in% years[full], ]
    obs <- if (nrow(s)) mean(s$gsdd_obs[!duplicated(s$year)]) else NA_real_
    gm <- if (nrow(s)) tapply(s$gsdd, s$gcm, mean) else numeric()
    data.frame(station_number = id, class = cls,
               n_years = sum(full), years_left_out = sum(!full), n_gcms = length(gcms),
               obs = obs, gcm_min = if (length(gm)) min(gm) else NA_real_,
               gcm_max = if (length(gm)) max(gm) else NA_real_,
               bias = if (length(gm)) stats::median(gm) - obs else NA_real_)
  })
  per <- do.call(rbind, per)
  rownames(per) <- NULL
  per$scored <- per$n_years >= ct_min_years & per$n_gcms >= ct_min_gcms
  per$inside <- ifelse(per$scored, per$obs >= per$gcm_min & per$obs <= per$gcm_max, NA)
  nat <- per[per$scored & per$class == "natural", ]
  if (!nrow(nat)) stop("no natural station has ", ct_min_years, " truth years and ", ct_min_gcms, " GCMs",
                       call. = FALSE)
  share <- mean(nat$inside)
  med <- stats::median(nat$bias)
  ok_share <- share >= ct_inside
  ok_bias <- abs(med) <= ct_bias
  verdict <- if (ok_share && ok_bias) {
    "close enough to trust a change over time"
  } else {
    paste0("not close enough (", paste(c(if (!ok_share) "too few stations inside the GCMs' range",
                                         if (!ok_bias) "the median bias is outside the band"), collapse = "; "), ")")
  }
  list(stations = per, n_natural = nrow(nat), share_inside = share, median_bias = med,
       verdict = verdict)
}

# The two verdicts in the rule's words, for the report.
ct_verdict_text <- function(p1, p2) {
  f <- function(x) formatC(x, format = "f", digits = ct_digits)
  c(sprintf("Pool 1, PNWNAmet against the baseline (%d natural stations; a verdict needs %d): %s", p1$n_natural,
            ct_min_paired, p1$verdict),
    if (p1$n_natural > 0L) {
      sprintf("  GSDD mean absolute error by station: PNWNAmet %s, baseline %s blocked and %s leak-free; gain %s and %s (needs %d in both)",
              f(p1$stat[["pcic"]]), f(p1$stat[["blocked"]]), f(p1$stat[["leakfree"]]), f(p1$gain[["blocked"]]),
              f(p1$gain[["leakfree"]]), ct_displace)
    },
    sprintf("Pool 2, CMIP6 (%s) degree days over %d natural stations: %s", ct_scenario, p2$n_natural, p2$verdict),
    sprintf("  inside the GCMs' range: %s (needs %s); median bias %s degC-days (needs within +-%d)",
            formatC(p2$share_inside, format = "f", digits = 3), formatC(ct_inside, format = "f", digits = 2),
            f(p2$median_bias), ct_bias))
}
