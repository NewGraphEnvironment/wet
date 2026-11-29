# The zone adjustment candidates' verdicts (#199, scripts/wb_zone_candidates_rule.R). scripts/ is
# not in the installed package, so these run from the source tree only.
local_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "wb_zone_candidates_rule.R"), envir = e)
  e
}
# binary-exact values, so "exactly on the bound" is exact in floating point
base <- c(hw = 30.5, nes = 17.5, small = 40.5)

test_that("the rule holds the owner's answers at the plan gate", {
  r <- local_rule()
  expect_equal(r$zc_widths_km, c(5, 10, 20, 40))
  expect_equal(r$zc_margin_pts, 1.0)
  expect_equal(r$zc_step_share, 0.5)
  expect_equal(r$zc_median_pts, 5)
  expect_equal(r$zc_traits_added, c("slope", "solar"))
})

test_that("a width passes with every bound met exactly, and fails one test at a time", {
  r <- local_rule()
  at <- base + c(hw = 1, nes = 1, small = 1)
  v <- r$zc_verdict_width(at, base, step = 5, step_shipped = 10, gate_keep = TRUE)
  expect_true(v$pass)
  expect_true(all(v$tests))
  expect_equal(v$step_ratio, 0.5)
  over <- 1 + 1e-9
  expect_false(r$zc_verdict_width(base + c(hw = over, nes = 0, small = 0), base, 1, 10, TRUE)$tests[["A1"]])
  expect_false(r$zc_verdict_width(base, base, 5 + 1e-9, 10, TRUE)$tests[["A2"]])
  expect_false(r$zc_verdict_width(base, base, 1, 10, FALSE)$tests[["A3"]])
  expect_false(r$zc_verdict_width(base + c(hw = 0, nes = over, small = 0), base, 1, 10, TRUE)$tests[["A4"]])
  expect_false(r$zc_verdict_width(base + c(hw = 0, nes = 0, small = over), base, 1, 10, TRUE)$tests[["A4"]])
  expect_false(r$zc_verdict_width(base + c(hw = 0, nes = 0, small = over), base, 1, 10, TRUE)$pass)
  # names are matched, not positions
  expect_true(r$zc_verdict_width(c(small = 40.5, nes = 17.5, hw = 30.5), base, 1, 10, TRUE)$pass)
})

test_that("a width's verdict refuses a shipped step of 0, NA and wrong shapes", {
  r <- local_rule()
  expect_error(r$zc_verdict_width(base, base, 0, 0, TRUE), "shipped fit's step statistic is 0")
  expect_error(r$zc_verdict_width(base, base, NA, 10, TRUE), "finite")
  expect_error(r$zc_verdict_width(base, base, 1, 10, NA), "TRUE or FALSE")
  expect_error(r$zc_verdict_width(c(hw = NA, nes = 1, small = 1), base, 1, 10, TRUE), "finite")
  expect_error(r$zc_verdict_width(base[1:2], base, 1, 10, TRUE), "hw, nes and small")
  expect_error(r$zc_verdict_width(base, base, -1, 10, TRUE), "negative")
})

test_that("the lowest headwater MAE is named, and a tie goes to the narrower width", {
  r <- local_rule()
  w <- c(5, 10, 20, 40)
  expect_equal(r$zc_pick_width(w, c(31, 30.5, 30.9, 30.6), c(TRUE, TRUE, TRUE, TRUE)), 10)
  # the best width fails: the next best passing one is named
  expect_equal(r$zc_pick_width(w, c(31, 30.5, 30.9, 30.6), c(TRUE, FALSE, TRUE, TRUE)), 40)
  # a tie within 1e-9 goes to the narrower, whatever the order given
  expect_equal(r$zc_pick_width(c(40, 20), c(30.5, 30.5 + 5e-10), c(TRUE, TRUE)), 20)
  expect_equal(r$zc_pick_width(c(40, 20), c(30.5, 30.5 + 2e-9), c(TRUE, TRUE)), 40)
  expect_true(is.na(r$zc_pick_width(w, c(31, 30.5, 30.9, 30.6), rep(FALSE, 4))))
  expect_error(r$zc_pick_width(w, c(31, NA, 30.9, 30.6), rep(TRUE, 4)), "finite")
  expect_error(r$zc_pick_width(w, c(31, 30, 30.9, 30.6), c(TRUE, NA, TRUE, TRUE)), "TRUE or FALSE")
  expect_error(r$zc_pick_width(w, c(31, 30, 30.9), rep(TRUE, 4)), "finite")
  expect_error(r$zc_pick_width(c(5, 5), c(1, 2), c(TRUE, TRUE)), "repeat")
})

test_that("the trait regression enters only on check B' explaining the error", {
  r <- local_rule()
  expect_true(r$zc_enters("traits explain the small-basin error"))
  expect_false(r$zc_enters("undecided"))
  expect_false(r$zc_enters("not explained"))
  expect_error(r$zc_enters(NA_character_), "one string")
  expect_error(r$zc_enters(c("a", "b")), "one string")
})

test_that("the trait regression passes at its bounds and fails past them", {
  r <- local_rule()
  expect_true(r$zc_verdict_trait(31.5, 30.5, 5, TRUE)$pass)
  expect_true(r$zc_verdict_trait(30, 30.5, -5, TRUE)$pass)
  expect_false(r$zc_verdict_trait(31.5 + 1e-9, 30.5, 0, TRUE)$tests[["T1"]])
  expect_false(r$zc_verdict_trait(30, 30.5, 5 + 1e-9, TRUE)$tests[["T2"]])
  expect_false(r$zc_verdict_trait(30, 30.5, -5 - 1e-9, TRUE)$tests[["T2"]])
  expect_false(r$zc_verdict_trait(30, 30.5, 0, FALSE)$pass)
  expect_error(r$zc_verdict_trait(30, 30.5, NA, TRUE), "finite")
})

test_that("the step statistic is the median absolute difference over the pairs", {
  r <- local_rule()
  expect_equal(r$zc_step_stat(c(0, 10, 3), c(4, 0, 3)), 4)
  expect_equal(r$zc_step_stat(c(-2, 5), c(2, 5)), 2)
  expect_error(r$zc_step_stat(numeric(), numeric()), "at least one pair")
  expect_error(r$zc_step_stat(c(1, 2), 1), "finite")
  expect_error(r$zc_step_stat(c(1, NA), c(1, 2)), "finite")
})

test_that("an isoline band is read only with enough cells on both sides", {
  r <- local_rule()
  expect_equal(r$zc_band_read(c(30, 29, 100), c(30, 100, 29)), c(TRUE, FALSE, FALSE))
  expect_error(r$zc_band_read(c(30, NA), c(30, 30)), "counts")
})
