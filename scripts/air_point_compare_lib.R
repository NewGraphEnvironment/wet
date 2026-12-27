# The comparisons behind scripts/air_point_compare.R (#296) and scripts/segment_point_trees.R (#308).
# apc_compare(): two builds of the air tree's segment_cell dataset, segment by segment, to count
# what pinning the segment point's datum step moved. apc_trees(): the air tree's segment_cell and
# the catchment tree's segment_traits, which hold one point per segment in each, to count the
# segments whose point differs. Neither is in air_code_files or trait_code_files: they read two
# trees and make nothing in either. apc_compare() needs terra (the geodesic distance). Tested by
# tests/testthat/test-air_point_compare_lib.R.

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

# The air tree's segment_cell against the catchment tree's segment_traits, point by point (#308):
# `air` and `catchment` data.frame(linear_feature_id, watershed_group_code, point_x, point_y), one
# row per segment (a missing or repeated id is refused). Differences are counted over the segments
# in both; a segment in one tree only is counted on its side. A point differs when either
# coordinate is NA or not exactly equal; `over` counts those more than each apc_tol away (NA
# included). Returns n_air, n_catchment, both, only_air, only_catchment, group_changed, differing,
# over, and the largest coordinate difference in degrees (NA when no pair has a number).
apc_trees <- function(air, catchment) {
  cols <- c("linear_feature_id", "watershed_group_code", "point_x", "point_y")
  for (x in list(air, catchment)) {
    if (!all(cols %in% names(x))) stop("each frame needs ", paste(cols, collapse = ", "))
    if (anyNA(x$linear_feature_id) || anyDuplicated(x$linear_feature_id)) stop("a segment id is missing or repeated")
  }
  i <- match(air$linear_feature_id, catchment$linear_feature_id)
  both <- !is.na(i)
  a <- air[both, cols]
  b <- catchment[i[both], cols]
  d <- pmax(abs(a$point_x - b$point_x), abs(a$point_y - b$point_y))
  differs <- is.na(d) | a$point_x != b$point_x | a$point_y != b$point_y
  list(
    n_air = nrow(air),
    n_catchment = nrow(catchment),
    both = sum(both),
    only_air = sum(!both),
    only_catchment = sum(!catchment$linear_feature_id %in% air$linear_feature_id),
    group_changed = sum(a$watershed_group_code != b$watershed_group_code | is.na(a$watershed_group_code) !=
                          is.na(b$watershed_group_code), na.rm = TRUE),
    differing = sum(differs),
    over = vapply(apc_tol, function(t) sum(is.na(d) | d > t), 0L),
    largest_deg = if (all(is.na(d))) NA_real_ else max(d, na.rm = TRUE)
  )
}

# Whether the two trees agree: the same segments, none changed group, no point differing.
apc_trees_ok <- function(cmp) {
  cmp$both > 0L && cmp$only_air == 0L && cmp$only_catchment == 0L && cmp$group_changed == 0L && cmp$differing == 0L
}

# The report's lines for a comparison `cmp` (apc_trees()) of the trees whose parts digests are
# `air_md5` and `catchment_md5`. No path or time.
apc_trees_lines <- function(cmp, air_md5, catchment_md5) {
  cnt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
  c(
    "# The segment points of the air tree and of the catchment tree, by scripts/segment_point_trees.R",
    "",
    sprintf("air tree (air_temperature/fwa/v1, segment_cell): tree parts md5 %s", air_md5),
    sprintf("catchment tree (catchment/fwa/v1, segment_traits): tree parts md5 %s", catchment_md5),
    "",
    sprintf("segments in the air tree: %s; in the catchment tree: %s", cnt(cmp$n_air), cnt(cmp$n_catchment)),
    sprintf("segments in both trees: %s", cnt(cmp$both)),
    sprintf("segments in the air tree only: %s; in the catchment tree only: %s", cnt(cmp$only_air),
            cnt(cmp$only_catchment)),
    sprintf("segments whose watershed group differs: %s", cnt(cmp$group_changed)),
    sprintf("points differing at all: %s", cnt(cmp$differing)),
    sprintf("points differing over %g degrees: %s", apc_tol, cnt(cmp$over)),
    sprintf("largest difference: %s", if (is.na(cmp$largest_deg)) "-" else paste(format(signif(cmp$largest_deg, 4)), "degrees")),
    sprintf("the two trees hold one point per segment: %s", if (apc_trees_ok(cmp)) "yes" else "NO")
  )
}
