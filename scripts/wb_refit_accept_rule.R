# The rule a refit on the same HYDAT release is accepted by (#263, #266): zone-line blending at
# 20 km, the candidate move 16 named (scripts/wb_zone_candidates.R), refitted on a new province
# run. Sourced by scripts/wb_refit_accept.R and tested by tests/testthat/test-wb_refit_accept_rule.R.
# Needs nothing.
#
# Registered in a commit of its own, before the province run it judges or any refit number
# existed. The owner chose it at the plan gate (#266, "Answered at the plan gate, 2026-12-03"):
# registered rules only, no new threshold. scripts/wb_fit_accept.R takes only a later release
# (#43, #83) and keeps that record; this rule is for a refit on the release already shipped.
#
# ---- the rule --------------------------------------------------------------------------------
#
# R1. The fit as built is the candidate move 16 judged, so move 16's verdict stands for it:
#   (a) the new run's zone shares (`z<k>`, `zp<k>`) are within rf_share_tol (1e-9) of move 16's
#       cached 20 km shares (`w20_z<k>`, `w20_zp<k>`) in every watershed group move 16 sampled;
#   (b) every other value of the new run equals the old run's (identical()), and each polygon's
#       sum of `z` shares and of `zp` is within rf_share_tol of the old run's, in every group;
#   (c) under AET cfu with the pooled-zone variant `none`, the refit's held-out headwater, nested
#       and small-gauge MAE and the small gauges' median error, read from its stored scores
#       (cv_aet-cfu.rds), and the step statistic as move 16 defined it, print as the candidates'
#       report printed its 20 km line (rf_reference, at rf_reference_fmt), and its gate arm is
#       the one that line names.
# A difference within the tolerance passes; a bound met exactly passes. Any R1 failure ships
# nothing: the difference is attributed (the code, terra or GDAL, the inputs) before anything else.
#
# R2. The decisions are made again on the new run by their own rules: scripts/wb_aet_compare.R
#   picks cfu (its aet_winner.txt) and scripts/wb_pooled_test.R fixes `none` (pooled_test.txt).
#   Either coming out otherwise ships nothing and returns the decision to the owner.
#
# R3. Reported, deciding nothing: the later-release rule of scripts/wb_fit_accept.R (#43, #83),
#   each fit as it ships, MAE on the headwater gauges of both, and whether the new fit's is within
#   its 1.0-point margin of the old fit's.
#
# The verdict (rf_verdict()): "ships" when R1 and R2 hold; "does not ship" on an R1 failure;
# "decision to the owner" on an R2 failure with R1 holding. An R2 failure never reads "ships".

rf_release <- "20260717"
rf_old_run <- "768876badf"
rf_band_km <- 20
rf_share_tol <- 1e-9
rf_aet <- "cfu"
rf_pooled <- "none"
rf_margin_pts <- 1.0   # R3, reported only: scripts/wb_fit_accept.R's margin
# the candidates' report, data/checks/wb_zone_candidates_20260717.txt, its 20 km line
rf_reference <- c(hw = "30.57", nes = "17.80", small = "40.42", small_med = "+16.5%", step = "6.27")
rf_reference_fmt <- c(hw = "%.2f", nes = "%.2f", small = "%.2f", small_med = "%+.1f%%", step = "%.2f")
rf_reference_arm <- "headwater"

# The refit's values printed as the candidates' report printed them.
rf_print <- function(x) {
  stopifnot(is.numeric(x), setequal(names(x), names(rf_reference_fmt)), all(is.finite(x)))
  vapply(names(rf_reference_fmt), function(k) sprintf(rf_reference_fmt[[k]], x[[k]]), "")
}

# R1 (a) and (b) from the largest differences found: each a single finite number, at most the
# tolerance; `others_identical` TRUE when every other value of the run equals the old run's.
rf_r1_run <- function(max_share_diff, max_sum_diff, others_identical) {
  stopifnot(is.numeric(max_share_diff), length(max_share_diff) == 1L, is.numeric(max_sum_diff),
            length(max_sum_diff) == 1L, is.logical(others_identical), length(others_identical) == 1L)
  if (!is.finite(max_share_diff) || !is.finite(max_sum_diff) || is.na(others_identical)) {
    stop("R1: a difference is NA or not finite", call. = FALSE)
  }
  c(shares = max_share_diff <= rf_share_tol, sums = max_sum_diff <= rf_share_tol, others = others_identical)
}

# R1 (c): the refit's scores and step statistic (numeric, named as rf_reference) and its gate arm.
rf_r1_scores <- function(x, arm) {
  stopifnot(is.character(arm), length(arm) == 1L)
  p <- rf_print(x)
  c(stats::setNames(p[names(rf_reference)] == rf_reference, names(rf_reference)),
    arm = !is.na(arm) && identical(arm, rf_reference_arm))
}

# R2: the AET the comparison picked (NA when it wrote no winner) and the variant the pooled-zone
# test fixed ("uninformative" when it fixed none).
rf_r2 <- function(aet_winner, pooled) {
  stopifnot(is.character(aet_winner), length(aet_winner) == 1L, is.character(pooled), length(pooled) == 1L)
  c(aet = !is.na(aet_winner) && identical(aet_winner, rf_aet), pooled = !is.na(pooled) && identical(pooled, rf_pooled))
}

# The verdict from R1's and R2's checks (named logicals, none NA).
rf_verdict <- function(r1, r2) {
  stopifnot(is.logical(r1), is.logical(r2), length(r1) > 0, length(r2) == 2L, !anyNA(r1), !anyNA(r2))
  failed <- c(names(r1)[!r1], names(r2)[!r2])
  if (!all(r1)) {
    sprintf("does not ship: R1 fails (%s)", paste(names(r1)[!r1], collapse = ", "))
  } else if (!all(r2)) {
    sprintf("decision to the owner: R2 fails (%s)", paste(names(r2)[!r2], collapse = ", "))
  } else {
    stopifnot(!length(failed))
    "ships"
  }
}

# R3, reported: does the new fit's headwater MAE stay within the margin of the old fit's?
rf_r3 <- function(mae_old, mae_new) {
  stopifnot(is.numeric(mae_old), is.numeric(mae_new), length(mae_old) == 1L, length(mae_new) == 1L,
            is.finite(mae_old), is.finite(mae_new))
  mae_new - mae_old <= rf_margin_pts
}
