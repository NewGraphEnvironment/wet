# The picker of scripts/temp_baseline_own_line.R (#351), on made-up segments. scripts/ is not in
# the installed package, so these run from the source tree only.
local_own_line <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_baseline_lib.R"), envir = e)
  e$tb_take(file.path(scripts, "station_sources_lib.R"), "stream_of", e)
  e$tb_take(file.path(scripts, "temp_baseline_own_line.R"), "own_line_pick", e)
  e
}
near_toy <- function() {
  data.frame(linear_feature_id = c(14, 13, 12, 11, 15), gnis_name = c(rep("Toy River", 4), NA),
             distance_m = c(90, 50, 50, 200, 1), own_line = TRUE, watershed_feature_id = 1:5,
             upstream_area_km2 = c(100, 101, 102, 99, 100))
}

test_that("the nearest of the river's own segments is picked, a tie by the smaller id", {
  e <- local_own_line()
  pick <- function(x, dev = 0.1) e$own_line_pick(x, "TOY RIVER NEAR TOWN", 100, dev)$linear_feature_id
  x <- near_toy()
  expect_identical(pick(x), 12)
  expect_identical(pick(x[5:1, ]), 12)
  expect_identical(pick(x[x$distance_m != 50, ]), 14)
  expect_identical(names(e$own_line_pick(x, "TOY RIVER", 100, 0.1)), names(x))
})

test_that("a nearer segment off its own line, with no polygon, outside the area or on another stream is passed over", {
  e <- local_own_line()
  pick <- function(x, dev = 0.1) e$own_line_pick(x, "TOY RIVER NEAR TOWN", 100, dev)$linear_feature_id
  off <- function(col, value) {
    x <- near_toy()
    x[[col]][x$distance_m == 50] <- value
    x
  }
  expect_identical(pick(off("own_line", FALSE)), 14)
  expect_identical(pick(off("own_line", NA)), 14)
  expect_identical(pick(off("watershed_feature_id", NA)), 14)
  expect_identical(pick(off("upstream_area_km2", NA)), 14)
  expect_identical(pick(off("upstream_area_km2", 111)), 14)
  expect_identical(pick(off("upstream_area_km2", 89)), 14)
  expect_identical(pick(off("gnis_name", "Other Creek")), 14)
  expect_identical(pick(near_toy(), dev = 0.015), 13)
})

test_that("no segment left is a stop", {
  e <- local_own_line()
  x <- near_toy()
  expect_error(e$own_line_pick(x, "ANOTHER RIVER AT TOWN", 100, 0.1), "no segment of another river")
  expect_error(e$own_line_pick(x[0, ], "TOY RIVER", 100, 0.1), "no segment of toy river")
  x$own_line <- FALSE
  expect_error(e$own_line_pick(x, "TOY RIVER", 100, 0.1), "no segment of toy river")
})
