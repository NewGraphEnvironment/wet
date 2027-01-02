# scripts/segment_daily_output.R taking up a run cut off part way: a kept piece is used only if it is what is
# worked out again. scripts/ is not shipped to R CMD check.

daily_fns <- function(names) {
  p <- testthat::test_path("..", "..", "scripts", "segment_daily_output.R")
  testthat::skip_if_not(file.exists(p), "scripts/ is not in the installed package")
  e <- new.env()
  for (x in as.list(parse(p))) {
    if (is.call(x) && identical(x[[1]], as.name("<-")) && is.name(x[[2]]) && as.character(x[[2]]) %in% names) eval(x, e)
  }
  stopifnot(all(names %in% ls(e)))
  e
}

test_that("a kept piece is used only when every value is the one worked out again", {
  skip_if_not_installed("arrow")
  e <- daily_fns(c("piece_holds", "piece_write"))
  out <- data.frame(linear_feature_id = rep(c(7L, 9L), each = 365), doy = rep(1:365, 2),
                    runoff_mm = c(rep(NA_real_, 365), stats::runif(365)), q_m3s = stats::runif(730) / 3,
                    coverage = rep(c(NA_real_, 0.97), each = 365), area_source = "polygon",
                    source = rep(c("pcic_routed", "wet_balance"), each = 365), period = "1981-2010",
                    pick = rep(c(TRUE, FALSE), each = 365))
  # the script's rows come out of an order(), so their row names are not 1:n
  out <- out[order(out$linear_feature_id, decreasing = TRUE), ]
  f <- file.path(withr::local_tempdir(), "ADMS_100.parquet")
  expect_false(e$piece_holds(f, out))
  e$piece_write(f, out)
  expect_identical(list.files(dirname(f)), basename(f))
  expect_true(e$piece_holds(f, out))

  # one value in any column, one row or one column short, the same rows in another order
  for (v in names(out)) {
    x <- out
    x[[v]][400] <- switch(class(x[[v]])[1], integer = 1L, numeric = 0.5, character = "other", logical = !x[[v]][400])
    expect_false(e$piece_holds(f, x), info = v)
  }
  expect_false(e$piece_holds(f, out[-730, ]))
  expect_false(e$piece_holds(f, out[-9]))
  expect_false(e$piece_holds(f, out[c(2, 1, 3:730), ]))
  # the last bit of a flow
  x <- out
  x$q_m3s[1] <- x$q_m3s[1] * (1 + .Machine$double.eps)
  expect_false(e$piece_holds(f, x))

  # a file cut off part way
  b <- readBin(f, "raw", file.size(f))
  writeBin(b[seq_len(length(b) %/% 2)], f)
  expect_false(e$piece_holds(f, out))
  e$piece_write(f, out)
  expect_true(e$piece_holds(f, out))
})
