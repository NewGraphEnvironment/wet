# The rule the balance's depth of runoff is judged by on segments measured further down their river
# (#388, #392), for scripts/segment_depth.R; tested by tests/testthat/test-segment_depth_rule.R.
# Needs nothing.
#
# Registered in a commit of its own, before the script that measures existed and before any depth on
# these segments was read. The line is the owner's (#392, "Answered at the plan gate, 2026-12-28").
#
# On a segment on its lookup polygon's own line whose polygon has a local code below its own (the
# case, sla_class() == "downstream" in scripts/segment_lut_area_lib.R), the published runoff_mm is the
# depth over everything above the polygon's outlet, further down the river, and the published flow is
# that depth over the segment's own area. The segment's own depth is the same fit on the ground above
# the segment, by the main-flow tree. Both flows are over one area, so a difference in annual depth is
# the same difference in annual flow.
#
# ---- the rule --------------------------------------------------------------------------------
#
# D1. The difference is the segment's own annual depth over the published one, less one, on both
#   signs. Zero at both is no difference; zero at one alone is past every line. Past a line means
#   more than it, beyond sd_tol, so a difference of exactly 10 % is not past 10 %.
#
# D2. Counted: the segments of the case whose default flow (pick) is the balance's, less those kept
#   apart, each kind with its number printed, first match:
#     - an estimate: the tree gives the segment a share of a polygon by its length;
#     - no covered ground: nothing above the segment lies on the balance's grid, so no own depth;
#     - under half covered: less than sd_cover_min of the ground above it does.
#   Covered ground with no depth is an error, not a kind.
#
# D3. Worth it when at least sd_share (1 in 10) of the counted segments are past sd_line (10 %).
#
# D4. The control. The published depth finds its ground by watershed codes and the segment's own by
#   the tree, so part of a difference can be the two ways of finding it. The lowest tree segment on
#   the polygon's own line that carries the polygon's own codes stands for the polygon (sd_stand()):
#   one place, two ways. A polygon agrees when the tree's area and the tree's depth there are each
#   within sd_control_tol (1 %) of the published ones (sd_agrees()). The count is made again on the
#   counted segments whose polygon agrees, over their own number.
#
# D5. The verdict (sd_verdict()): unresolved when the second count holds under sd_control_keep (half)
#   of the first's segments, or when the two fall on different sides of the owner's line; otherwise
#   worth it or not worth it, as both read.

sd_line <- 0.10          # the owner's: off by more than 10 %
sd_share <- 0.10         # the owner's: at least 1 in 10 of the segments counted
sd_tol <- 1e-9           # the depths are reproduced to this, so a difference is no finer
sd_cover_min <- 0.5
sd_control_tol <- 0.01
sd_control_keep <- 0.5

# D1
sd_diff <- function(own, published) {
  if (length(own) != length(published)) stop("one published depth per segment", call. = FALSE)
  if (!all(is.finite(own) & is.finite(published) & own >= 0 & published >= 0)) {
    stop("a depth must be a number, zero or more", call. = FALSE)
  }
  ifelse(own == 0 & published == 0, 0, own / published - 1)
}
sd_past <- function(d, line) {
  if (anyNA(d)) stop("a difference is missing", call. = FALSE)
  abs(d) > line + sd_tol | d == -1
}

# D2
sd_aparts <- c("an estimate", "no covered ground", "under half covered", "counted")
sd_apart <- function(estimate, coverage, depth) {
  if (anyNA(estimate)) stop("whether a segment's area is an estimate is missing", call. = FALSE)
  if (!all(is.finite(coverage) & coverage >= 0)) stop("a coverage is missing or below zero", call. = FALSE)
  if (any(coverage > 0 & is.na(depth))) stop("a segment has covered ground and no depth", call. = FALSE)
  k <- ifelse(estimate, 1L, ifelse(coverage == 0, 2L, ifelse(coverage < sd_cover_min, 3L, 4L)))
  factor(sd_aparts[k], sd_aparts)
}

# D4. `x`: the tree segments that carry a polygon's own codes, as poly, id, drm (route measure) and
# own_line. One row per polygon that has one on its own line: the lowest, then the lower id.
sd_stand <- function(x) {
  x <- x[x$own_line %in% TRUE, ]
  x <- x[order(x$poly, x$drm, x$id), ]
  out <- x[!duplicated(x$poly), c("poly", "id")]
  rownames(out) <- NULL
  out
}
sd_agrees <- function(area_tree, area_poly, depth_tree, depth_poly) {
  near <- function(a, b) abs(a - b) <= (sd_control_tol + sd_tol) * b
  (near(area_tree, area_poly) & near(depth_tree, depth_poly)) %in% TRUE
}

# D3 and D5: how many are past sd_line, of how many counted, and the same on the control's segments
sd_verdict <- function(past, n, past_control, n_control) {
  if (n < 1) stop("no segment is counted", call. = FALSE)
  if (past > n || past_control > n_control) stop("more segments past the line than counted", call. = FALSE)
  if (n_control > n || past_control > past) stop("the control's segments are not among those counted", call. = FALSE)
  if (n_control < sd_control_keep * n) {
    return(list(verdict = "unresolved", why = "the control keeps under half of the segments counted"))
  }
  worth <- c(past / n, past_control / n_control) >= sd_share
  if (worth[1] != worth[2]) {
    return(list(verdict = "unresolved", why = "the two counts fall on different sides of the owner's line"))
  }
  list(verdict = if (worth[1]) "worth it" else "not worth it", why = "both counts read the same")
}
