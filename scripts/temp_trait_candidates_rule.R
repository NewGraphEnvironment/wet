# A groundwater trait for the stream temperature baseline (#333, #342): the rule, as pure functions.
# Scores in, a verdict out. Sourced by scripts/temp_trait_candidates.R and tested by
# tests/testthat/test-temp_trait_candidates_rule.R. Needs nothing.
#
# ---- The rule -------------------------------------------------------------------------------
# Registered in a commit of its own, with its test, before any candidate entered a fit. The margin,
# the minimum station count and the two candidates are the owner's (2026-12-28, #342).
#
# What had been seen when it was registered:
#   - the whole-station baseline's scores (data/checks/temp_baseline.txt), and the seasonal form's
#     (data/checks/temp_seasonal.txt): scores of forms on the eight traits, none of a new trait. The
#     seasonal form was not taken on either set, so this rule reads the three-parameter form alone.
#   - how many stations have each candidate (188 and 207 of 209), and for the baseflow index which
#     gauges have it; no value of either against a station's temperature or parameters.
#   - the plants below on the full frame: noise gained 0.4 and 0.1 (blocked, leak-free) on all 209
#     stations and 0.1 and -0.5 on the 188; eq0 plus noise 14.0 and 15.2, and 13.1 and 14.8. So a
#     column that lifts the explained variance of eq0 from 0.33 to 0.57 held out passes narrowly,
#     and a weaker trait will not pass.
#   - the script's path, tried on 45 stations with the candidates' values shuffled among them.
#
# Question. Whether a measure of groundwater contribution, added to the whole-station baseline's
#   eight traits, helps predict air2stream's parameters at a station with no record. A pass says a
#   signal exists. It does not adopt a trait: putting one on every segment is its own issue.
# Candidates (ttc_candidates), each a column with NA where a station has no value:
#   bfi_gauge     the baseflow index of the station's own daily flow in HYDAT 20260717: the volume
#                 the Lyne and Hollick recursive filter calls baseflow over the total volume, over
#                 every complete calendar year (flow on every day) of the record. A gauge with fewer
#                 than 5 complete years has no value. It exists at gauges only, so it shows the most
#                 a flow-based groundwater trait could add. A day HYDAT gives below 0 (a reversed
#                 flow or an error: 4 days of 1961 at 08JB003, 1 of 2016 at 08LE020) counts as
#                 missing, so its year is not complete. The filter runs over each unbroken run
#                 of days, never across a gap, by the published standard: parameter 0.925, three
#                 passes (forward, backward, forward), 30 days reflected at each end, each pass
#                 starting at the measured flow. Source: Ladson et al. (2013, Australian Journal of
#                 Water Resources 17(1), 25-34, doi 10.7158/13241583.2013.11465417), which has no
#                 open copy, so its settings are taken from its implementation on CRAN (hydroEvents
#                 0.13.0, baseflowB(): alpha 0.925, passes 3, r 30); 0.925 and the three passes for
#                 daily flow are Nathan and McMahon's (1990), as doi 10.1016/j.jhydrol.2024.131483
#                 reports them (its second page).
#   winter_share  the lowest of the twelve published monthly mean flows over the annual mean, from
#                 routed PCIC's 1981-2010 months at the station's segment (discharge/fwa/v1). The low
#                 month is in winter in the interior and can be in late summer on the coast; the
#                 report counts them. NA where routed PCIC has no flow.
#   Neither can tell groundwater from snowmelt, glacier melt, lake storage or a dam's releases.
# Stations and truth. The baseline's holdout frame, its folds, its related stations and its caches.
#   A candidate is judged on the stations that have it, and the eight-trait arm is fitted again on
#   those same stations, so the comparison is paired.
# Predicted. The three-parameter theta, by the baseline's regression, in its two pools: on the eight
#   traits, and on the eight and the candidate.
# Statistic. The baseline's: the mean over stations of each station's mean absolute GSDD error over
#   its truth years (degC-days), on the station-years in which the observed year and the four runs
#   (both arms in both pools) have a GSDD.
#
# 1. A candidate passes when the nine-trait score is lower than the eight-trait score by at least
#    ttc_margin (10 degC-days) in both pools. A difference exactly on the margin counts. A pass in
#    one pool only is reported as that, and is not a pass.
# 2. No verdict, scores printed: fewer than ttc_min_stations (100) stations have the candidate, or
#    more than 10 % of their truth station-years are left out. No verdict and no scores: the
#    candidate has no spread in some training set, or some training set has no more stations than
#    coefficients (ten), so the nine-trait regression cannot be fitted there.
# 3. Each candidate is judged alone; the margin is the guard against one of several passing by
#    chance.
#
# Shown able to fail and to pass, at the start of every run, through the same functions: a column of
# noise (seed 342), which must not pass, and each station's own eq0 plus noise of eq0's own spread,
# which must; both on all stations and on those of the smallest candidate that reaches the minimum.
# The run stops if any of the four comes out otherwise.
#
# Printed beside the rule, deciding nothing: a 90 % interval on each gain (percentiles of 10,000
# resamples of the stations, seed 342); the candidates `mean` and `donor`; natural stations alone;
# stations that are not lake outlets; the candidate's spread, and its correlation with each trait.
# ---------------------------------------------------------------------------------------------

ttc_candidates <- c("bfi_gauge", "winter_share")
ttc_margin <- 10            # degC-days, in both pools
ttc_min_stations <- 100L
ttc_left_out_max <- 0.10    # share of a candidate's truth station-years
ttc_arms <- c("traits", "with")
ttc_pools <- c("blocked", "leakfree")
ttc_digits <- 1             # the report's precision

ttc_bfi_alpha <- 0.925
ttc_bfi_passes <- 3L
ttc_bfi_reflect <- 30L      # days
ttc_bfi_min_years <- 5L     # complete calendar years

# One candidate's verdict. `scores`: a row per arm and pool, with `arm` ("traits", the eight; "with",
# the eight and the candidate), `pool` and `gsdd_mae`. `stations`: how many have the candidate.
# `truth`, `left_out`: their truth station-years, and those the statistic does not read.
ttc_verdict <- function(scores, stations, truth, left_out) {
  if (!is.data.frame(scores) || !all(c("arm", "pool", "gsdd_mae") %in% names(scores))) {
    stop("scores needs arm, pool and gsdd_mae", call. = FALSE)
  }
  want <- as.vector(outer(ttc_arms, ttc_pools, paste))
  key <- paste(scores$arm, scores$pool)
  if (nrow(scores) != length(want) || !setequal(key, want)) {
    stop("scores must hold each arm and pool exactly once", call. = FALSE)
  }
  if (!is.numeric(scores$gsdd_mae) || !all(is.finite(scores$gsdd_mae)) || any(scores$gsdd_mae < 0)) {
    stop("every score must be finite and not negative", call. = FALSE)
  }
  one <- function(v) length(v) == 1L && is.numeric(v) && is.finite(v)
  if (!one(stations) || !one(truth) || !one(left_out) || stations < 1 || truth < stations || left_out < 0 ||
        left_out > truth) {
    stop("stations, truth and left_out must be counts that agree", call. = FALSE)
  }
  get <- function(a, p) scores$gsdd_mae[match(paste(a, p), key)]
  gain <- vapply(ttc_pools, function(p) get("traits", p) - get("with", p), numeric(1))
  beats <- gain >= ttc_margin
  why <- c(if (stations < ttc_min_stations) sprintf("%d stations have it, under %d", stations, ttc_min_stations),
           if (left_out / truth > ttc_left_out_max) {
             sprintf("%s %% of its truth station-years left out, over %d %%",
                     formatC(100 * left_out / truth, format = "f", digits = ttc_digits), round(100 * ttc_left_out_max))
           })
  outcome <- if (length(why)) {
    "no verdict"
  } else if (all(beats)) {
    "passes"
  } else if (any(beats)) {
    paste("passes in the", ttc_pools[beats], "pool only, which is not a pass")
  } else {
    "does not pass"
  }
  list(gain = gain, beats = beats, why = why, outcome = outcome, pass = identical(outcome, "passes"))
}

# A verdict in the rule's own words, for the report.
ttc_verdict_text <- function(name, v, stations) {
  f <- function(x) formatC(x, format = "f", digits = ttc_digits)
  sprintf("  %s (%d stations) gains %s (blocked) and %s (leak-free) degC-days, needs %d in both: %s%s", name,
          stations, f(v$gain[["blocked"]]), f(v$gain[["leakfree"]]), ttc_margin, v$outcome,
          if (length(v$why)) paste0(" (", paste(v$why, collapse = "; "), ")") else "")
}
