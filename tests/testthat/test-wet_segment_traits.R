# wet_segment_traits() (#249, #270) on the made-up tree wet:::wet_traits_example() lays out from
# the bundled extdata/traits_example.csv.

traits_catalog <- function(env = parent.frame()) {
  skip_if_not_installed("duckdb")
  wet_catalog(wet_traits_example(file.path(withr::local_tempdir(.local_envir = env), "tree")))
}

test_that("segments come back in the order given, with a missing segment as a row of NA", {
  cat <- traits_catalog()
  x <- wet_segment_traits(c(5, 1, 99, 3), groups = c("AAAA", "BBBB"), catalog = cat)
  expect_identical(names(x), wet_traits_cols)
  expect_identical(x$linear_feature_id, c(5L, 1L, 99L, 3L))
  expect_identical(x$trait_status, c("own", "own", NA, "own"))
  expect_true(all(is.na(unlist(x[3, -1]))))
  expect_type(x$watershed_feature_id, "integer")
  expect_type(x$elev, "double")
  expect_identical(x$watershed_feature_id, c(22L, 11L, NA, 12L))
  expect_identical(x$lake_cover[1], 0.25)
})

test_that("segments that share a polygon share their traits, and no_watershed has none", {
  cat <- traits_catalog()
  x <- wet_segment_traits(c(1, 2, 6), groups = c("AAAA", "BBBB"), catalog = cat)
  expect_identical(x$watershed_feature_id[1], x$watershed_feature_id[2])
  read_at <- setdiff(wet_traits_cols, c("linear_feature_id", "watershed_group_code", "watershed_feature_id",
                                        "trait_status", "point_x", "point_y"))
  expect_length(read_at, 11L)
  expect_identical(unlist(x[1, read_at]), unlist(x[2, read_at]))
  expect_identical(x$trait_status, c("own", "other_line", "no_watershed"))
  expect_true(all(is.na(unlist(x[3, c("watershed_feature_id", read_at)]))))
  expect_false(anyNA(x[3, c("point_x", "point_y")]))
})

test_that("a segment measured further down its river has its own area, and says so (#373)", {
  cat <- traits_catalog()
  x <- wet_segment_traits(c(3, 7, 6), groups = c("AAAA", "BBBB"), catalog = cat)
  expect_type(x$area_source, "character")
  expect_identical(x$area_source, c("polygon", "mainflow_tree", NA))
  expect_identical(x$watershed_feature_id[1], x$watershed_feature_id[2])
  expect_lt(x$log_area[2], x$log_area[1])
  shared <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max", "glacier", "lake_cover", "bc_fraction", "coverage")
  expect_equal(x[1, shared], x[2, shared], ignore_attr = TRUE)
})

test_that("only the groups passed are read: a segment in another group reads as missing", {
  cat <- traits_catalog()
  x <- wet_segment_traits(c(1, 5), groups = "AAAA", catalog = cat)
  expect_identical(x$trait_status, c("own", NA))
})

test_that("a group the catalog lacks, a catalog of another tree and bad segments are refused", {
  cat <- traits_catalog()
  expect_error(wet_segment_traits(1, groups = "ZZZZ", catalog = cat), "no catchment/fwa/v1/segment_traits part")
  expect_error(wet_segment_traits(1, groups = "AAAA"[0], catalog = cat), "groups")
  expect_error(wet_segment_traits(1, catalog = cat), "groups")
  air <- wet_catalog(system.file("air", "manifest.json", package = "wet"))
  expect_error(wet_segment_traits(1, groups = "AAAA", catalog = air), "not the catchment tree")
  expect_error(wet_segment_traits(c(1, 1), groups = "AAAA", catalog = cat), "twice")
  expect_error(wet_segment_traits(1.5, groups = "AAAA", catalog = cat), "whole-number")
  expect_error(wet_segment_traits(NA_real_, groups = "AAAA", catalog = cat), "whole-number")
})

test_that("the reader's columns are the build's, and the example tree is the bundled file", {
  lib <- testthat::test_path("..", "..", "scripts", "segment_traits_lib.R")
  skip_if_not(file.exists(lib), "scripts/ is not in the installed package")
  skip_if_not_installed("arrow")
  e <- new.env()
  sys.source(lib, envir = e)
  expect_identical(wet_traits_cols, e$trait_cols)
  expect_identical(wet_traits_id, e$trait_id)
  expect_true(wet_catalog_same(wet_traits_catalog_url, e$trait_url))
  cat <- traits_catalog()
  expect_identical(sort(cat$key), sort(vapply(c("AAAA", "BBBB"), e$trait_part_key, "", USE.NAMES = FALSE)))
  csv <- utils::read.csv(system.file("extdata", "traits_example.csv", package = "wet"))
  x <- wet_segment_traits(csv$linear_feature_id, groups = c("AAAA", "BBBB"), catalog = cat)
  expect_equal(x, csv, ignore_attr = TRUE)
})

test_that("wet_db_load() takes the catchment tree, a dataset with no time column (#274)", {
  expect_identical(wet_timebase("catchment/fwa/v1/segment_traits"), list(col = NA_character_, values = NULL))
  expect_identical(wet_dataset_id_col("catchment/fwa/v1/segment_traits"), "linear_feature_id")
})
