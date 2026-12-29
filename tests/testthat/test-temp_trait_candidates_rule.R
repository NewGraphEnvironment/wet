# The trait candidates' rule (#333, scripts/temp_trait_candidates_rule.R). scripts/ is not in the
# installed package, so these run from the source tree only.
local_ttc_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_trait_candidates_rule.R"), envir = e)
  e
}
# each argument c(blocked, leakfree)
ttc_scores <- function(traits, with) {
  data.frame(arm = rep(c("traits", "with"), each = 2), pool = rep(c("blocked", "leakfree"), 2),
             gsdd_mae = c(traits, with))
}

test_that("the candidates, the margin, the minimum and the filter's settings are the registered ones", {
  r <- local_ttc_rule()
  expect_identical(r$ttc_candidates, c("bfi_gauge", "winter_share"))
  expect_identical(r$ttc_margin, 10)
  expect_identical(r$ttc_min_stations, 100L)
  expect_identical(r$ttc_left_out_max, 0.10)
  expect_identical(c(r$ttc_bfi_alpha, r$ttc_bfi_passes, r$ttc_bfi_reflect, r$ttc_bfi_min_years), c(0.925, 3, 30, 5))
})

test_that("a gain exactly on the margin in both pools passes, and 9.9 in one does not", {
  r <- local_ttc_rule()
  v <- r$ttc_verdict(ttc_scores(c(290, 300), c(280, 290)), 188, 800, 0)
  expect_true(v$pass)
  expect_equal(v$gain, c(blocked = 10, leakfree = 10))
  expect_match(r$ttc_verdict_text("bfi_gauge", v, 188), "gains 10.0 \\(blocked\\) and 10.0 \\(leak-free\\).*: passes$")
  expect_false(r$ttc_verdict(ttc_scores(c(290, 300), c(280.1, 280)), 188, 800, 0)$pass)
})

test_that("a pass in one pool only is reported as that and is not a pass", {
  r <- local_ttc_rule()
  v <- r$ttc_verdict(ttc_scores(c(290, 300), c(270, 295)), 188, 800, 0)
  expect_false(v$pass)
  expect_identical(v$outcome, "passes in the blocked pool only, which is not a pass")
  v <- r$ttc_verdict(ttc_scores(c(290, 300), c(289, 280)), 188, 800, 0)
  expect_identical(v$outcome, "passes in the leakfree pool only, which is not a pass")
  expect_identical(r$ttc_verdict(ttc_scores(c(290, 300), c(300, 310)), 188, 800, 0)$outcome, "does not pass")
})

test_that("a candidate under the minimum, or with too many station-years left out, gets no verdict", {
  r <- local_ttc_rule()
  s <- ttc_scores(c(290, 300), c(200, 200))
  expect_true(r$ttc_verdict(s, 100, 800, 80)$pass)   # both exactly on their limits
  v <- r$ttc_verdict(s, 99, 800, 0)
  expect_identical(v$outcome, "no verdict")
  expect_false(v$pass)
  expect_match(r$ttc_verdict_text("floodplain", v, 99), "no verdict \\(99 stations have it, under 100\\)")
  v <- r$ttc_verdict(s, 150, 800, 81)
  expect_identical(v$outcome, "no verdict")
  expect_match(v$why, "10.1 % of its truth station-years left out, over 10 %")
  expect_length(r$ttc_verdict(s, 50, 800, 500)$why, 2)
})

test_that("scores the rule cannot read are refused", {
  r <- local_ttc_rule()
  s <- ttc_scores(c(290, 300), c(280, 290))
  expect_error(r$ttc_verdict(s[-1, ], 188, 800, 0), "exactly once")
  expect_error(r$ttc_verdict(rbind(s[-1, ], s[2, ]), 188, 800, 0), "exactly once")
  expect_error(r$ttc_verdict(s[c("arm", "gsdd_mae")], 188, 800, 0), "needs arm, pool")
  bad <- s
  bad$gsdd_mae[2] <- NA
  expect_error(r$ttc_verdict(bad, 188, 800, 0), "finite and not negative")
  expect_error(r$ttc_verdict(s, 188, 800, 801), "agree")
  expect_error(r$ttc_verdict(s, NA, 800, 0), "agree")
  expect_error(r$ttc_verdict(s, 188, 100, 0), "agree")
})
