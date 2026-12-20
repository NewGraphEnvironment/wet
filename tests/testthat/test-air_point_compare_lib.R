# scripts/air_point_compare_lib.R (#296): the comparison of two builds of the air tree's
# segment_cell dataset. scripts/ is not shipped to R CMD check, so this runs under
# devtools::test() only.

apc_lib <- function() {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(d, "air_point_compare_lib.R"), envir = e)
  e
}

# three segments: one unmoved, one shifted within its cell, one shifted across a cell edge
apc_old <- function() {
  data.frame(linear_feature_id = c(1, 2, 3), watershed_group_code = c("AAAA", "AAAA", "BBBB"),
             cell_id = c(100L, 200L, 300L), cell_status = c("own", "own", "own"),
             point_x = c(-125.33, -123.27, -122.9500001), point_y = c(54.31, 49.12, 48.98),
             stringsAsFactors = FALSE)
}

test_that("the comparison counts moved points, changed cells and groups", {
  e <- apc_lib()
  old <- apc_old()
  new <- old
  new$point_x[2] <- new$point_x[2] + 2e-5
  new$point_x[3] <- new$point_x[3] + 2e-7
  new$cell_id[3] <- 301L
  cmp <- e$apc_compare(old, new[3:1, ])
  expect_identical(cmp$n, 3L)
  expect_identical(cmp$moved, c(2L, 2L))
  expect_equal(cmp$largest_deg, 2e-5, tolerance = 1e-6)
  expect_gt(cmp$largest_m, 1)
  expect_lt(cmp$largest_m, 2)
  expect_identical(cmp$north, 49.12)
  expect_identical(c(cmp$cell_changed, cmp$status_changed), c(1L, 0L))
  expect_identical(cmp$by_group$group, c("AAAA", "BBBB"))
  expect_identical(cmp$by_group$moved, c(1L, 1L))
  expect_identical(cmp$by_group$cell_changed, c(0L, 1L))
  expect_identical(c(cmp$cells_added, cmp$cells_removed), c(1L, 1L))
  lines <- e$apc_lines(cmp, strrep("a", 32), strrep("b", 32))
  expect_true(any(grepl("^points moved over 1e-07 degrees: 2$", lines)))
  expect_false(any(grepl("/", sub("^#.*$", "", lines))))
})

test_that("an unmoved tree reports nothing moved, and different segments are refused", {
  e <- apc_lib()
  old <- apc_old()
  cmp <- e$apc_compare(old, old)
  expect_identical(c(cmp$moved, cmp$cell_changed), c(0L, 0L, 0L))
  expect_true(is.na(cmp$north))
  expect_true(any(e$apc_lines(cmp, "x", "y") == "none"))
  new <- old
  new$linear_feature_id[3] <- 4
  expect_error(e$apc_compare(old, new), "different segments")
  na <- old
  na$cell_id[1] <- NA
  na$cell_status[1] <- "no_data"
  one <- e$apc_compare(old, na)
  expect_identical(c(one$cell_changed, one$status_changed), c(1L, 1L))
  expect_identical(one$cells_removed, 1L)
  # a change with no point moved still has its group's row
  expect_identical(one$moved, c(0L, 0L))
  expect_identical(one$by_group$group, "AAAA")
  expect_identical(c(one$by_group$moved, one$by_group$cell_changed, one$by_group$status_changed), c(0L, 1L, 1L))
  expect_identical(e$apc_compare(na, na)$cell_changed, 0L)
})

# the two published trees' points (#308): segment_cell and segment_traits, one point per segment in each
apc_tree <- function() {
  data.frame(linear_feature_id = c(1, 2, 3, 4), watershed_group_code = c("AAAA", "AAAA", "BBBB", "BBBB"),
             point_x = c(-125.33, -123.27, -122.95, -121.1), point_y = c(54.31, 49.12, 48.98, 50.5),
             stringsAsFactors = FALSE)
}

test_that("the two trees' comparison finds identical points identical, in any row order", {
  e <- apc_lib()
  a <- apc_tree()
  cmp <- e$apc_trees(a, a[4:1, ])
  expect_identical(c(cmp$n_air, cmp$n_catchment, cmp$both), c(4L, 4L, 4L))
  expect_identical(c(cmp$only_air, cmp$only_catchment, cmp$group_changed, cmp$differing), rep(0L, 4))
  expect_identical(cmp$over, c(0L, 0L))
  expect_identical(cmp$largest_deg, 0)
  expect_true(e$apc_trees_ok(cmp))
  lines <- e$apc_trees_lines(cmp, strrep("a", 32), strrep("b", 32))
  expect_true(any(grepl("^segments in both trees: 4$", lines)))
  expect_true(any(grepl("^points differing at all: 0$", lines)))
  # the dataset ids hold slashes; no path, data folder or date does
  expect_false(any(grepl("/Users|data/|[0-9]{4}-[0-9]{2}-[0-9]{2}", lines)))
})

test_that("a nudged point, a dropped segment, a changed group and an NA point each fail the comparison", {
  e <- apc_lib()
  a <- apc_tree()
  # a nudge under both tolerances: counted exactly, not over apc_tol
  n <- a
  n$point_x[2] <- n$point_x[2] + 1e-12
  cmp <- e$apc_trees(a, n)
  expect_identical(c(cmp$differing, cmp$over), c(1L, 0L, 0L))
  expect_false(e$apc_trees_ok(cmp))
  # a nudge over both
  n$point_y[3] <- n$point_y[3] + 2e-5
  cmp <- e$apc_trees(a, n)
  expect_identical(c(cmp$differing, cmp$over), c(2L, 1L, 1L))
  expect_equal(cmp$largest_deg, 2e-5, tolerance = 1e-6)
  # a segment dropped from one tree is counted on its side, the rest still compared
  cmp <- e$apc_trees(a, a[-2, ])
  expect_identical(c(cmp$n_air, cmp$n_catchment, cmp$both, cmp$only_air, cmp$only_catchment), c(4L, 3L, 3L, 1L, 0L))
  expect_false(e$apc_trees_ok(cmp))
  cmp <- e$apc_trees(a[-2, ], a)
  expect_identical(c(cmp$only_air, cmp$only_catchment), c(0L, 1L))
  expect_false(e$apc_trees_ok(cmp))
  # a changed watershed group
  g <- a
  g$watershed_group_code[4] <- "AAAA"
  cmp <- e$apc_trees(a, g)
  expect_identical(c(cmp$group_changed, cmp$differing), c(1L, 0L))
  expect_false(e$apc_trees_ok(cmp))
  # an NA coordinate differs at every tolerance, and the largest still reads from the others
  m <- a
  m$point_y[1] <- NA
  m$point_x[3] <- m$point_x[3] + 3e-6
  cmp <- e$apc_trees(a, m)
  expect_identical(c(cmp$differing, cmp$over), c(2L, 2L, 2L))
  expect_equal(cmp$largest_deg, 3e-6, tolerance = 1e-6)
  expect_false(e$apc_trees_ok(cmp))
  # nothing in common: no point to compare, and nothing passes
  other <- a
  other$linear_feature_id <- other$linear_feature_id + 10
  cmp <- e$apc_trees(a, other)
  expect_identical(c(cmp$both, cmp$only_air, cmp$only_catchment), c(0L, 4L, 4L))
  expect_true(is.na(cmp$largest_deg))
  expect_false(e$apc_trees_ok(cmp))
  expect_true(any(grepl("^largest difference: -$", e$apc_trees_lines(cmp, "x", "y"))))
})

test_that("the two trees' comparison refuses a repeated, missing or absent id or column", {
  e <- apc_lib()
  a <- apc_tree()
  expect_error(e$apc_trees(a, a[c(1, 1:4), ]), "missing or repeated")
  expect_error(e$apc_trees(a[c(1, 1:4), ], a), "missing or repeated")
  na <- a
  na$linear_feature_id[2] <- NA
  expect_error(e$apc_trees(a, na), "missing or repeated")
  expect_error(e$apc_trees(a, a[, -1]), "each frame needs")
})
