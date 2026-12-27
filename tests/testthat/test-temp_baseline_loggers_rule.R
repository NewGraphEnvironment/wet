# The logger pool's rule (#253, scripts/temp_baseline_loggers_rule.R), through the gauge rule's
# own tb_verdict(). scripts/ is not in the installed package, so these run from the source tree.
local_tbl_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_baseline_rule.R", "temp_baseline_loggers_rule.R")) sys.source(file.path(scripts, f), envir = e)
  e
}
# scores for mean, regression and donor, each c(blocked, leakfree)
tbl_scores <- function(mean, regression, donor) {
  x <- list(mean = mean, regression = regression, donor = donor)
  data.frame(candidate = rep(names(x), each = 2), pool = rep(c("blocked", "leakfree"), length(x)),
             gsdd_mae = unlist(x, use.names = FALSE))
}
gauge <- tbl_scores(c(400, 400), c(300, 300), c(320, 320))

test_that("the thresholds are the registered ones", {
  r <- local_tbl_rule()
  expect_identical(r$tbl_near_km, 0.5)
  expect_identical(r$tbl_transfer, 50)
  expect_identical(r$tbl_min_sites, 10)
  expect_identical(r$tbl_boot_n, 10000)
  expect_identical(r$tbl_boot_seed, 253)
})

test_that("the gauge score holds within 50 in both pools, on either side, and exactly 50 holds", {
  r <- local_tbl_rule()
  t <- function(reg) r$tbl_verdict(tbl_scores(c(500, 500), reg, c(490, 490)), 100, gauge, 97, 12)
  v <- t(c(350, 250))
  expect_true(v$transfer$holds)
  expect_equal(v$transfer$diff, c(blocked = 50, leakfree = -50))
  expect_match(v$text, "\\(within 50 degC-days in both pools\\): holds$", all = FALSE)
  expect_match(v$text, "regression, logger pool less gauge pool: \\+50.0 blocked, -50.0 leak-free", all = FALSE)
  # unrounded: 50.04 prints as 50.0 and does not hold
  expect_false(t(c(350.04, 350))$transfer$holds)
  # a logger pool that does better by more than 50 is as little a transfer as one that does worse
  expect_false(t(c(249, 249))$transfer$holds)
  expect_match(t(c(351, 351))$text, "does not hold$", all = FALSE)
})

test_that("a transfer in one pool only is reported as that, and does not hold", {
  r <- local_tbl_rule()
  t <- function(reg) r$tbl_verdict(tbl_scores(c(500, 500), reg, c(490, 490)), 100, gauge, 97, 12)
  b <- t(c(300, 351))
  expect_false(b$transfer$holds)
  expect_equal(b$transfer$within, c(blocked = TRUE, leakfree = FALSE))
  expect_match(b$text, "does not hold \\(within 50 in the blocked pool only\\)$", all = FALSE)
  l <- t(c(351, 300))
  expect_false(l$transfer$holds)
  expect_match(l$text, "does not hold \\(within 50 in the leakfree pool only\\)$", all = FALSE)
})

test_that("the transfer reads the gauge pool's baseline, whatever the logger pool would name", {
  r <- local_tbl_rule()
  # on the loggers the donor is best by far, and the regression does not beat the mean
  v <- r$tbl_verdict(tbl_scores(c(340, 340), c(335, 335), c(100, 100)), 90, gauge, 97, 12)
  expect_identical(v$baseline, "regression")
  expect_identical(v$logger$baseline, "donor")
  expect_equal(v$transfer$diff, c(blocked = 35, leakfree = 35))
  expect_true(v$transfer$holds)
  expect_match(v$text[1], "the baseline stays the gauge pool's, regression")
  # a gauge pool whose baseline is the population mean is read on the mean
  m <- r$tbl_verdict(tbl_scores(c(500, 500), c(300, 300), c(320, 320)), 90,
                     tbl_scores(c(400, 400), c(395, 395), c(395, 395)), 97, 12)
  expect_identical(m$baseline, "mean")
  expect_equal(m$transfer$diff, c(blocked = 100, leakfree = 100))
  # the two benchmarks are each their own pool's
  expect_equal(unname(v$logger$gap["donor", ]), c(10, 10))
  expect_equal(unname(v$gauge$gap["regression", ]), c(203, 203))
})

test_that("ten scored sites give a verdict and nine do not", {
  r <- local_tbl_rule()
  s <- tbl_scores(c(500, 500), c(300, 300), c(490, 490))
  ten <- r$tbl_verdict(s, 100, gauge, 97, 10)
  expect_true(ten$enough)
  expect_true(ten$transfer$holds)
  nine <- r$tbl_verdict(s, 100, gauge, 97, 9)
  expect_false(nine$enough)
  expect_null(nine$transfer)
  expect_null(nine$logger)
  expect_identical(nine$text, "No verdict: 9 scored sites, under the 10 the rule needs")
  expect_error(r$tbl_verdict(s, 100, gauge, 97, NA), "one count")
  # scores it cannot read are refused even where there would be no verdict
  expect_error(r$tbl_verdict(s[-1, ], 100, gauge, 97, 9), "in both pools")
  expect_error(r$tbl_verdict(s, NA, gauge, 97, 12), "benchmark")
})
