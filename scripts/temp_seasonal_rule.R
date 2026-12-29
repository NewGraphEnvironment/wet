# air2stream's seasonal form where glaciers feed the stream (#331, #342): the rule, as pure
# functions. Scores in, a verdict out. Sourced by scripts/temp_seasonal_recover.R (on simulated
# stations) and scripts/temp_seasonal.R (the real scores), and tested by
# tests/testthat/test-temp_seasonal_rule.R. Needs nothing.
#
# ---- The rule -------------------------------------------------------------------------------
# Registered in a commit of its own, with its test, before any five-parameter set was predicted
# for a station. The thresholds and the group are the owner's (2026-12-28, #342).
#
# What had been seen when it was registered:
#   - #325's breakdown by glacier cover (data/checks/temp_flow_20260717.txt): each gauge's own fit,
#     held out by year, a2s_3 144.9 and a2s_5 135.7 degC-days at 70 gauges with any glacier
#     upstream, 116.3 and 115.4 at 63 with none; and its recovery (data/checks/temp_flow_recover.txt),
#     where a simulated 3 degC swing gained 15.2 on own fits.
#   - the whole-station baseline's scores (data/checks/temp_baseline.txt), three-parameter form only.
#   - how many of the frame's stations fall in the group at each threshold considered.
#
# Question. Whether air2stream with a seasonal term (a2s_5: S[t] = S[t-1] + a1 + a2 A[t] - a3 S[t-1]
#   + a6 cos(2 pi (t / 365.25 - a7))) predicts a season's degree days better than the three-parameter
#   form (a2s_3) at a station with no record, its parameters predicted from catchment traits.
# Stations and truth. The whole-station baseline's holdout frame (209 stations, 889 truth
#   station-years) with its folds, its related stations and the caches it was built from.
# Sets. `glacier`: glacier cover of at least 1 % of the upstream area (ts_glacier_min; exactly 1 % is
#   in). `rest`: every other station. The set says where a score is read, not which stations train:
#   one regression over every training station serves both.
# Predicted. Each station's own fits of both forms give its theta: (a1 / a3, a2 / a3, qlogis(a3)) and,
#   for a2s_5, the seasonal swing at equilibrium as two parts, (a6 / a3) cos(2 pi a7) and
#   (a6 / a3) sin(2 pi a7). The baseline's candidate, `regression` (least squares on its eight
#   traits), predicts theta in the baseline's two pools, blocked and leak-free, refitted per form.
# Statistic. The baseline's: the mean over a set's stations of each station's mean absolute GSDD
#   error over its truth years (degC-days), on the station-years in which the observed year and all
#   four runs the verdict reads (both forms in both pools) have a GSDD.
#
# 1. On a set, the seasonal form beats the three-parameter form when its score is lower by at least
#    ts_margin (10 degC-days) in both pools. A difference exactly on the margin counts. A pass in one
#    pool only is reported as that, and does not count.
# 2. Only the set `glacier` can adopt it (ts_adopt). The rest is scored and reported, and #325's
#    outcome (the three-parameter form) stands there whatever it scores.
# 3. A set with more than 10 % (ts_left_out_max) of its truth station-years left out gets no verdict.
# 4. The reach model starts from the seasonal form on a set where it is taken, and from the
#    three-parameter form everywhere else.
#
# Printed beside the rule, deciding nothing: a 90 % interval on each set's gain (percentiles of
# 10,000 resamples of the set's stations, seed 342); all stations together; the candidates `mean` and
# `donor`; each form on the station's own parameters; natural stations alone; the baseline's
# breakdowns; the station-years left out, by set.
#
# Recovery first. scripts/temp_seasonal.R refuses to score unless scripts/temp_seasonal_recover.R's
# report is committed, says PASS, and names the code and the frame.
# ---------------------------------------------------------------------------------------------

ts_glacier_min <- 0.01    # share of the upstream area under glacier, at or over which a station is in the group
ts_margin <- 10           # degC-days, in both pools
ts_left_out_max <- 0.10   # share of a set's truth station-years
ts_sets <- c("glacier", "rest")
ts_adopt <- "glacier"     # the sets that can adopt the seasonal form
ts_forms <- c("a2s_3", "a2s_5")
ts_pools <- c("blocked", "leakfree")
ts_digits <- 1            # the report's precision

# The set of each station, from its glacier cover (a share, 0 to 1).
ts_set <- function(glacier) {
  if (!is.numeric(glacier) || anyNA(glacier) || any(glacier < 0 | glacier > 1)) {
    stop("glacier cover must be a share from 0 to 1, with none missing", call. = FALSE)
  }
  ifelse(glacier >= ts_glacier_min, "glacier", "rest")
}

# `scores`: one row per set, form and pool, with `set`, `form`, `pool` and `gsdd_mae`; every
# combination exactly once. `years`: one row per set, with `set`, `truth` (its truth station-years)
# and `left_out` (those the statistic does not read).
ts_verdict <- function(scores, years) {
  if (!is.data.frame(scores) || !all(c("set", "form", "pool", "gsdd_mae") %in% names(scores))) {
    stop("scores needs set, form, pool and gsdd_mae", call. = FALSE)
  }
  want <- expand.grid(set = ts_sets, form = ts_forms, pool = ts_pools, stringsAsFactors = FALSE)
  key <- function(d) paste(d$set, d$form, d$pool)
  if (nrow(scores) != nrow(want) || !setequal(key(scores), key(want))) {
    stop("scores must hold each set, form and pool exactly once", call. = FALSE)
  }
  if (!is.numeric(scores$gsdd_mae) || !all(is.finite(scores$gsdd_mae)) || any(scores$gsdd_mae < 0)) {
    stop("every score must be finite and not negative", call. = FALSE)
  }
  if (!is.data.frame(years) || !all(c("set", "truth", "left_out") %in% names(years)) ||
        nrow(years) != length(ts_sets) || !setequal(years$set, ts_sets)) {
    stop("years must hold set, truth and left_out, each set once", call. = FALSE)
  }
  years <- years[match(ts_sets, years$set), ]
  if (!all(is.finite(years$truth)) || !all(is.finite(years$left_out)) || any(years$truth <= 0) ||
        any(years$left_out < 0 | years$left_out > years$truth)) {
    stop("a set's left-out station-years must be between 0 and its truth station-years", call. = FALSE)
  }
  get <- function(s, f, p) scores$gsdd_mae[match(paste(s, f, p), key(scores))]
  gain <- t(vapply(ts_sets, function(s) {
    vapply(ts_pools, function(p) get(s, "a2s_3", p) - get(s, "a2s_5", p), numeric(1))
  }, numeric(length(ts_pools))))
  share <- stats::setNames(years$left_out / years$truth, ts_sets)
  read <- share <= ts_left_out_max
  beats <- gain >= ts_margin
  both <- rowSums(beats) == length(ts_pools)
  can <- stats::setNames(ts_sets %in% ts_adopt, ts_sets)
  taken <- read & both & can
  outcome <- vapply(ts_sets, function(s) {
    if (!read[[s]]) {
      "no verdict"
    } else if (taken[[s]]) {
      "taken"
    } else if (both[[s]]) {
      "beats it, and this set cannot adopt it"
    } else if (any(beats[s, ])) {
      paste("passes in the", ts_pools[beats[s, ]], "pool only")
    } else {
      "not taken"
    }
  }, character(1))
  out <- list(gain = gain, beats = beats, left_out_share = share, read = read, taken = taken, outcome = outcome,
              start = stats::setNames(ifelse(taken, "a2s_5", "a2s_3"), ts_sets))
  out$text <- ts_verdict_text(out)
  out
}

# The verdict in the rule's own words, for the report.
ts_verdict_text <- function(v) {
  f <- function(x) formatC(x, format = "f", digits = ts_digits)
  per <- vapply(ts_sets, function(s) {
    tail <- if (v$read[[s]]) {
      ""
    } else {
      sprintf(" (%s %% of its truth station-years left out, over %d %%)", f(100 * v$left_out_share[[s]]),
              round(100 * ts_left_out_max))
    }
    sprintf("  %s: the seasonal form gains %s (blocked) and %s (leak-free) degC-days, needs %d in both: %s%s", s,
            f(v$gain[s, "blocked"]), f(v$gain[s, "leakfree"]), ts_margin, v$outcome[[s]], tail)
  }, character(1), USE.NAMES = FALSE)
  c("The seasonal form against the three-parameter form, parameters predicted from traits:", per,
    sprintf("The reach model starts from: %s", paste(sprintf("%s on %s", v$start, ts_sets), collapse = ", ")))
}
