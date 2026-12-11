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
