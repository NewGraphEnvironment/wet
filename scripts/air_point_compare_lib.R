# The comparison behind scripts/air_point_compare.R (#296): two builds of the air tree's
# segment_cell dataset, segment by segment, to count what pinning the segment point's datum step
# moved. Not in air_code_files: it reads two trees and makes nothing in either. Needs terra (the
# geodesic distance). Tested by tests/testthat/test-air_point_compare_lib.R.

# Shifts over these, in degrees, are counted: the first anything at all, the second the point
# check's tolerance (air_point_tol), the set the check fails at.
apc_tol <- c(1e-9, 1e-7)

# `old` and `new`: data.frame(linear_feature_id, watershed_group_code, cell_id, cell_status,
# point_x, point_y), one row per segment, the same segments in each (refused otherwise).
# Returns a list: n, the moved counts by apc_tol, the largest shift in degrees (the larger
# coordinate difference) and in metres (terra::distance(lonlat = TRUE), geodesic, rounded to
# 0.01 m), the northernmost moved point's latitude, the counts of cell_id and cell_status changed,
# a per-group table of the groups with a point moved or a cell or status changed, and the used
# cells added and removed.
apc_compare <- function(old, new) {
  cols <- c("linear_feature_id", "watershed_group_code", "cell_id", "cell_status", "point_x", "point_y")
  for (x in list(old, new)) {
    if (!all(cols %in% names(x))) stop("each frame needs ", paste(cols, collapse = ", "))
    if (anyNA(x$linear_feature_id) || anyDuplicated(x$linear_feature_id)) stop("a segment id is missing or repeated")
  }
  if (!setequal(old$linear_feature_id, new$linear_feature_id)) stop("the two trees hold different segments")
  old <- old[order(old$linear_feature_id, method = "radix"), cols]
  new <- new[order(new$linear_feature_id, method = "radix"), cols]
  if (!identical(old$watershed_group_code, new$watershed_group_code)) stop("a segment changed watershed group")
  d <- pmax(abs(new$point_x - old$point_x), abs(new$point_y - old$point_y))
  if (anyNA(d)) stop("a point is missing")
  moved <- d > apc_tol[1]
  same_cell <- (is.na(old$cell_id) & is.na(new$cell_id)) |
    (!is.na(old$cell_id) & !is.na(new$cell_id) & old$cell_id == new$cell_id)
  cell_changed <- !same_cell
  status_changed <- old$cell_status != new$cell_status
  metres <- if (any(moved)) {
    terra::distance(as.matrix(old[moved, c("point_x", "point_y")]), as.matrix(new[moved, c("point_x", "point_y")]),
                    lonlat = TRUE, pairwise = TRUE)
  } else {
    0
  }
  g <- sort(unique(old$watershed_group_code[moved | cell_changed | status_changed]), method = "radix")
  by_group <- data.frame(
    group = g,
    segments = as.vector(table(factor(old$watershed_group_code, g))),
    moved = as.vector(table(factor(old$watershed_group_code[moved], g))),
    cell_changed = as.vector(table(factor(old$watershed_group_code[cell_changed], g))),
    status_changed = as.vector(table(factor(old$watershed_group_code[status_changed], g))),
    stringsAsFactors = FALSE
  )
  used_old <- unique(stats::na.omit(old$cell_id))
  used_new <- unique(stats::na.omit(new$cell_id))
  list(
    n = nrow(old),
    moved = vapply(apc_tol, function(t) sum(d > t), 0L),
    largest_deg = max(d),
    largest_m = round(max(metres), 2),
    north = if (any(moved)) max(new$point_y[moved]) else NA_real_,
    cell_changed = sum(cell_changed),
    status_changed = sum(status_changed),
    by_group = by_group,
    cells_added = length(setdiff(used_new, used_old)),
    cells_removed = length(setdiff(used_old, used_new))
  )
}

# The report's lines for a comparison `cmp` (apc_compare()) of the trees whose parts digests are
# `old_md5` and `new_md5`. No path or time.
apc_lines <- function(cmp, old_md5, new_md5) {
  cnt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
  c(
    "# The air tree's segment points before and after the datum step was pinned (#296), by scripts/air_point_compare.R",
    "",
    sprintf("before: tree parts md5 %s (the build of b2de756e, the datum step left to the database's PROJ)", old_md5),
    sprintf("after:  tree parts md5 %s (the datum step pinned, trait_point_pipeline)", new_md5),
    "",
    sprintf("segments compared: %s, the same in both trees", cnt(cmp$n)),
    sprintf("points moved over %g degrees: %s", apc_tol, cnt(cmp$moved)),
    sprintf("largest shift: %s degrees, %s m (geodesic)", format(signif(cmp$largest_deg, 4)),
            formatC(cmp$largest_m, format = "f", digits = 2)),
    sprintf("northernmost moved point: %s N",
            if (is.na(cmp$north)) "none" else formatC(cmp$north, format = "f", digits = 4)),
    sprintf("cell_id changed: %s; cell_status changed: %s", cnt(cmp$cell_changed), cnt(cmp$status_changed)),
    sprintf("used cells: %s added, %s removed", cnt(cmp$cells_added), cnt(cmp$cells_removed)),
    "",
    paste("## Watershed groups with a point moved or a cell or status changed",
          "(segments, moved, cell_id changed, cell_status changed)"),
    if (nrow(cmp$by_group)) {
      sprintf("%s %s %s %s %s", cmp$by_group$group, cnt(cmp$by_group$segments), cnt(cmp$by_group$moved),
              cnt(cmp$by_group$cell_changed), cnt(cmp$by_group$status_changed))
    } else {
      "none"
    }
  )
}
