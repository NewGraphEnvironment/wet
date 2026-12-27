# scripts/segment_area_compare_lib.R (#373): two builds of the catchment tree, row by row, on a
# made-up tree of five segments.

sac_lib <- function() {
  lib <- testthat::test_path("..", "..", "scripts", "segment_area_compare_lib.R")
  testthat::skip_if_not(file.exists(lib), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(lib, envir = e)
  e
}
sac_old <- function() {
  data.frame(linear_feature_id = 1:5, watershed_group_code = c("AAAA", "AAAA", "BBBB", "BBBB", "BBBB"),
             trait_status = c("own", "own", "partial", "own", "no_watershed"), elev = c(10, 10, 30, 40, NA),
             log_area = c(log10(200), log10(200), 1, 2, NA), glacier = c(0, 0, 0.5, 0, NA))
}
sac_new <- function(old = sac_old()) {
  old$log_area[c(2, 3)] <- c(log10(100), log10(12.5))
  data.frame(old[1:5], area_source = c("polygon", "mainflow_tree", "mainflow_tree", "polygon", NA), old[6])
}

test_that("only the rows that carry the tree's area may move, and only their area", {
  e <- sac_lib()
  ok <- e$sac_compare(sac_old(), sac_new())
  expect_true(e$sac_ok(ok))
  expect_identical(c(ok$n, sum(ok$other), ok$outside), c(5L, 0L, 0L))
  expect_identical(ok$case$linear_feature_id, 2:3)
  expect_equal(ok$case$change, c(1, -0.2))
  expect_identical(as.integer(ok$by_source), c(2L, 2L, 1L))
  # the order of the rows does not matter
  expect_identical(e$sac_compare(sac_old()[5:1, ], sac_new())$case, ok$case)
  bad <- function(k, i, v) {
    n <- sac_new()
    n[[k]][i] <- v
    e$sac_compare(sac_old(), n)
  }
  expect_identical(bad("log_area", 1, 2.5)$outside, 1L)
  expect_identical(bad("log_area", 4, NA)$outside, 1L)
  expect_identical(bad("log_area", 5, 1)$outside, 1L)
  expect_identical(bad("elev", 2, 11)$other[["elev"]], 1L)       # another trait, in the case
  expect_identical(bad("glacier", 5, 0)$other[["glacier"]], 1L)  # a value where there was none
  expect_identical(bad("trait_status", 3, "own")$other[["trait_status"]], 1L)
  for (x in list(bad("log_area", 1, 2.5), bad("elev", 2, 11), bad("log_area", 2, NA))) expect_false(e$sac_ok(x))
  # nothing in the case is not a pass
  n <- sac_new(sac_old())
  n$area_source[2:3] <- "polygon"
  n$log_area <- sac_old()$log_area
  expect_false(e$sac_ok(e$sac_compare(sac_old(), n)))
})

test_that("trees of other segments or other columns are refused", {
  e <- sac_lib()
  expect_error(e$sac_compare(sac_old()[-1, ], sac_new()), "different segments")
  o <- sac_old()
  o$linear_feature_id[1] <- 9L
  expect_error(e$sac_compare(o, sac_new()), "different segments")
  expect_error(e$sac_compare(sac_old()[c(1, 1:4), ], sac_new()), "repeated")
  expect_error(e$sac_compare(sac_old()[-4], sac_new()), "columns")
  expect_error(e$sac_compare(sac_new(), sac_new()), "columns")
})

test_that("the report says what moved and names each failed check", {
  e <- sac_lib()
  l <- e$sac_lines(e$sac_compare(sac_old(), sac_new()), "aa", "bb", 2, "A river")
  expect_false(any(grepl("FAIL", l)))
  expect_true("area_source: polygon 2, mainflow_tree 2, none 1" %in% l)
  expect_true("rows with the main-flow tree's area: 2; trait_status own 1, partial 1" %in% l)
  expect_true(any(grepl("^over  50 % either way: 1; read high before 1, low 0$", l)))
  expect_true(any(grepl("segment 2 +before +200.00 km2 +after +100.00 km2", l)))
  expect_identical(utils::tail(l, 2), c("AAAA 1 1 100.0 %", "BBBB 1 1 -20.0 %"))
  n <- sac_new()
  n$elev[1] <- 0
  n$log_area[1] <- 0
  l <- e$sac_lines(e$sac_compare(sac_old(), n), "aa", "bb", 2, "A river")
  expect_identical(sum(grepl("-> FAIL$", l)), 2L)
  expect_true(any(grepl("(elev 1)", l, fixed = TRUE)))
})
