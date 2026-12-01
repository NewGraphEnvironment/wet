# The zone adjustment candidates' rule (#199, #209): zone-line blending (#44) and a trait
# regression (#178's fourth item), scored beside the shipped fit under one rule. Sourced by
# scripts/wb_zone_candidates.R, which holds this file to its registering commit by md5, and
# tested by tests/testthat/test-wb_zone_candidates_rule.R. Needs nothing.
#
# Registered in a commit of its own, before scripts/wb_zone_candidates.R or its lib existed and
# before any number below was computed. The band widths, the pass tests, T2's reading and the
# trait set were the owner's answers at the plan gate (#209, "Answered at the plan gate,
# 2026-11-29"). Nothing below may change after the first run; an amendment made after numbers
# were seen is listed apart, at the end of this header, with the verdict as registered beside it.
#
# ---- the rule --------------------------------------------------------------------------------
#
# Nothing ships under this rule. A candidate that passes opens its own issue for the refit and
# republish, whose gate decides how the refit is accepted and, if both pass, which ships.
#
# Gauges and baseline. The shipped fit's calibration gauges (fit 20260717 on province run
# 768876badf, AET cfu, the pooled-zone variant its decision file fixes, `none`): headwater and
# nested as `cal$nesting`; small under 100 km2 of accumulated FWA area. Error is
# 100 * (modelled - observed) / observed, annual. Every MAE and median is wet_flow_validate()'s
# (`mae_pct`, `median_err_pct`; a gauge observed under 10 mm is left out, as it reads it), over
# headwater, nested and small gauges, read as scripts/wb_validate.R's hw() and nes() read it.
# The baseline is the held-out balance as shipped (`cv_ann`). Held out means the fit's blocked
# folds (`cal$fold`), every candidate fitted on a fold's training gauges alone.
#
# Disclosed, known before registration: headwater MAE 30.72 % adjusted against 30.69 % raw,
# nested 17.62 % against 21.52 % (data/checks/wb_validation_20260717.txt); the small gauges'
# median error +14.3 % adjusted and +1.9 % raw; check B on seven traits: median +2.7 %, interval
# -8.8 to +15.6 %, small MAE 40.4 to 33.7, larger 22.8 to 23.0, "undecided"
# (data/checks/wb_small_basin_20260717.txt); that the step test (A2) is expected to pass by
# construction for any band several cells wide. Not known: any step along a zone line, any
# blended score, check B', the isoline bands.
#
# Blending, per band width w in zc_widths_km (the full width of the transition across a zone
# line). For each zone k, d_k is the distance from a cell's centre to the nearest cell centre of
# zone k (0 inside it), from the zone raster the province run read (data/hydz/hydz_*.tif),
# unmasked. Weight max(0, 1 - d_k / (w / 2)); share = weight over the sum of weights; zp<k> =
# share * p_yr, cell by cell; the shares are then masked to the analysis mask. They are sampled
# and accumulated as the province run does (wet_ws_sample(..., "area"), wet_upstream_means()).
# wet_wb_fit() and wet_wb_adjust() are unchanged; pooled zones are decided in each fold from the
# soft shares (wet_wb_pooled()).
#
# The step statistic. A cell's adjustment is unfloored: sum over zones of
# share_k * (a_k + b_k * p_yr), with the indicator shares and fits.rds$wb$coef for the shipped
# fit, and each width's shares under that width's in-sample fit (wet_wb_fit() on all gauges with
# the fixed pooled variant). The pairs are every two cells on the analysis mask that share an
# edge, lie in different zones, and whose shipped adjustments differ; that one set is used for
# the shipped fit and every width. The statistic is the median over the pairs of the absolute
# difference in adjustment (zc_step_stat()). Pairs between two zones that both carry no
# adjustment are outside the set and counted. A shipped statistic of 0 stops the run.
#
# A width passes (zc_verdict_width()) when all hold:
#   A1. its headwater MAE is no more than zc_margin_pts (1.0) point above the baseline's;
#   A2. its step statistic is at most zc_step_share (50 %) of the shipped fit's;
#   A3. the gate of #47, wb_gate in scripts/wb_gate_rule.R, keeps the adjustment against raw P - AET;
#   A4. its nested MAE and its small-gauge MAE are each no more than zc_margin_pts above the
#       baseline's.
# A bound met exactly passes. Of several passing widths the lowest headwater MAE is named; a tie
# within zc_tie_tol goes to the narrower (zc_pick_width()). None passing reads "blending does not
# pass".
#
# The trait layers. From the DEM file the province run read (data/dem/glo90_*.tif), unmasked:
# terra::terrain(dem, c("slope", "aspect"), unit = "radians", neighbors = 8); slope in percent is
# 100 * tan(slope); solar exposure is terra::shade(slope, aspect, angle = 45, direction = 180,
# normalize = FALSE), negative values set to 0 (WALLY's definitions: slope in % rise over run,
# the hillshade at azimuth 180 and altitude 45; the 30" slope is that of a mean-elevation surface
# about 1 km across, and terra's hillshade casts no shadows). Both are masked to the analysis
# mask; a mask cell left NA is filled with the mean of its eight neighbours, pass by pass until
# none is left, as scripts/wb_province.R fills the snow normals, and the count is reported. A
# gauge's value is the upstream area-weighted mean.
#
# Check B', the trait regression's entry. Check B as scripts/wb_small_basin.R runs it, with
# slope and solar exposure (zc_traits_added) added to its seven traits and nothing else changed
# (the model, the folds, 1,000 fold draws, seed 188, sb_verdict_traits() and its thresholds, set
# by the owner on 2026-11-23). The trait regression enters only when B' reads "traits explain the
# small-basin error" (zc_enters()).
#
# The trait regression, only if it enters, scored nested. For each outer fold f of `cal$fold`:
#   1. among its training gauges, the zone adjustment is held out again by cv_annual() with the
#      same fold labels (cal$fold restricted to the training gauges) and the fixed pooled variant;
#   2. the response is log(max(value, 1 mm) / obs) on those values, a floored value counted;
#   3. the nine traits of B' are standardized with that training set's means and standard
#      deviations, and one least-squares model is fitted;
#   4. the held-out fold gets the outer training fit's floored balance (wet_wb_adjust()) divided
#      by exp(prediction).
# It passes (zc_verdict_trait()) when all hold:
#   T1. its headwater MAE is no more than zc_margin_pts above the baseline's;
#   T2. the small gauges' median held-out error is within +/- zc_median_pts (5 %), the median
#       alone (a bound exactly on it is inside);
#   T3. wb_gate() keeps the adjustment.
#
# Both passing: the passing width's shares and the trait stage together are scored the same
# nested way and reported, deciding nothing.
#
# The isolines, described and deciding nothing. For each pair of zones that meet: the cells of
# each within zc_strip_km (10 km) of the other (from the zone distances) where the isoline
# surface's iso_tin layer has a value (scripts/runoff_products_compare.R's surface, the one its
# report's sample key 5176108a9b names); the difference between the two strips' means, for the
# isoline surface, for raw P - AET and for the shipped adjusted balance. Lines with fewer than
# zc_strip_min_cells (30) cells in either strip are printed, marked and not read.
#
# Amendments after numbers were seen: none.

zc_release <- "20260717"
zc_run_key <- "768876badf"
zc_widths_km <- c(5, 10, 20, 40)
zc_margin_pts <- 1.0      # A1, A4, T1: points of MAE above the baseline's
zc_step_share <- 0.5      # A2: the width's step statistic over the shipped fit's
zc_median_pts <- 5        # T2: the small gauges' median held-out error within +/- this, %
zc_small_km2 <- 100       # small gauges: accumulated FWA area under this
zc_floor_mm <- 1          # the trait response's floor, mm
zc_tie_tol <- 1e-9        # headwater MAEs this close are a tie, which the narrower width takes
zc_strip_km <- 10         # the isoline bands: cells within this of the other zone
zc_strip_min_cells <- 30  # a line with fewer cells in either strip is not read
zc_iso_sample_key <- "5176108a9b"
zc_traits_added <- c("slope", "solar")
zc_enter_verdict <- "traits explain the small-basin error"

zc_finite <- function(x, what, n = length(x)) {
  if (!is.numeric(x) || length(x) != n || !all(is.finite(x))) {
    stop(what, " must be ", n, " finite number", if (n != 1) "s", call. = FALSE)
  }
  invisible(x)
}
zc_flag <- function(x, what) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) stop(what, " must be TRUE or FALSE", call. = FALSE)
  invisible(x)
}

# The step statistic: the median over the pairs of the absolute difference between the adjustments
# at a pair's two cells. `a1` and `a2` hold one value per pair, in the same order.
zc_step_stat <- function(a1, a2) {
  if (!length(a1)) stop("the step statistic needs at least one pair", call. = FALSE)
  zc_finite(a1, "a1")
  zc_finite(a2, "a2", length(a1))
  stats::median(abs(a1 - a2))
}

# A2's share: a width's step statistic over the shipped fit's. A shipped statistic of 0 stops.
zc_step_ratio <- function(step, step_shipped) {
  zc_finite(step, "the width's step statistic", 1)
  zc_finite(step_shipped, "the shipped step statistic", 1)
  if (step < 0 || step_shipped < 0) stop("a step statistic is negative", call. = FALSE)
  if (step_shipped == 0) stop("the shipped fit's step statistic is 0: nothing to shrink", call. = FALSE)
  step / step_shipped
}

# One width's verdict. `cand` and `base`: named numbers hw, nes and small (MAE, %); `step` and
# `step_shipped`: the step statistics; `gate_keep`: whether wb_gate() keeps the width's adjustment.
zc_verdict_width <- function(cand, base, step, step_shipped, gate_keep) {
  nm <- c("hw", "nes", "small")
  for (x in list(cand, base)) {
    if (!setequal(names(x), nm) || length(x) != 3L) stop("cand and base need hw, nes and small", call. = FALSE)
  }
  zc_finite(unname(cand[nm]), "cand", 3)
  zc_finite(unname(base[nm]), "base", 3)
  zc_flag(gate_keep, "gate_keep")
  ratio <- zc_step_ratio(step, step_shipped)
  tests <- c(A1 = cand[["hw"]] - base[["hw"]] <= zc_margin_pts,
             A2 = ratio <= zc_step_share,
             A3 = gate_keep,
             A4 = cand[["nes"]] - base[["nes"]] <= zc_margin_pts && cand[["small"]] - base[["small"]] <= zc_margin_pts)
  list(pass = all(tests), tests = tests, step_ratio = ratio)
}

# The width named among those that pass: the lowest headwater MAE, a tie within zc_tie_tol going
# to the narrower. NA when none passes.
zc_pick_width <- function(widths, hw, pass) {
  n <- length(widths)
  if (!n) stop("no widths", call. = FALSE)
  zc_finite(widths, "widths", n)
  zc_finite(hw, "hw", n)
  if (!is.logical(pass) || length(pass) != n || anyNA(pass)) stop("pass must be ", n, " TRUE or FALSE", call. = FALSE)
  if (anyDuplicated(widths)) stop("widths repeat", call. = FALSE)
  if (!any(pass)) return(NA_real_)
  w <- widths[pass]
  h <- hw[pass]
  tied <- h - min(h) <= zc_tie_tol
  min(w[tied])
}

# Whether the trait regression enters: check B' reads "traits explain the small-basin error".
zc_enters <- function(b_verdict) {
  if (!is.character(b_verdict) || length(b_verdict) != 1L || is.na(b_verdict) || !nzchar(b_verdict)) {
    stop("check B' verdict must be one string", call. = FALSE)
  }
  identical(b_verdict, zc_enter_verdict)
}

# The trait regression's verdict: headwater MAE `hw` against the baseline's `base_hw`, the small
# gauges' median held-out error `med_small` (%), and whether wb_gate() keeps the adjustment.
zc_verdict_trait <- function(hw, base_hw, med_small, gate_keep) {
  zc_finite(hw, "hw", 1)
  zc_finite(base_hw, "base_hw", 1)
  zc_finite(med_small, "med_small", 1)
  zc_flag(gate_keep, "gate_keep")
  tests <- c(T1 = hw - base_hw <= zc_margin_pts, T2 = abs(med_small) <= zc_median_pts, T3 = gate_keep)
  list(pass = all(tests), tests = tests)
}

# An isoline band is read only when both strips hold at least zc_strip_min_cells cells.
zc_band_read <- function(n_a, n_b) {
  if (!is.numeric(n_a) || !is.numeric(n_b) || length(n_a) != length(n_b) || anyNA(n_a) || anyNA(n_b)) {
    stop("n_a and n_b must be counts of one length", call. = FALSE)
  }
  n_a >= zc_strip_min_cells & n_b >= zc_strip_min_cells
}
