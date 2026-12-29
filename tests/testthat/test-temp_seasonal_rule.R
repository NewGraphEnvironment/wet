# The seasonal form's rule (#331, scripts/temp_seasonal_rule.R). scripts/ is not in the installed
# package, so these run from the source tree only.
local_ts_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_seasonal_rule.R"), envir = e)
  e
}
# each argument c(blocked, leakfree): the three-parameter and seasonal scores in the group and outside
ts_scores <- function(g3, g5, r3 = c(300, 300), r5 = c(300, 300)) {
  data.frame(set = rep(c("glacier", "rest"), each = 4), form = rep(rep(c("a2s_3", "a2s_5"), each = 2), 2),
             pool = rep(c("blocked", "leakfree"), 4), gsdd_mae = c(g3, g5, r3, r5))
}
ts_years <- function(glacier = 0, rest = 0) {
  data.frame(set = c("glacier", "rest"), truth = c(200, 600), left_out = c(glacier, rest))
}

test_that("the group, the margin and the sets that can adopt are the registered ones", {
  r <- local_ts_rule()
  expect_identical(r$ts_glacier_min, 0.01)
  expect_identical(r$ts_margin, 10)
  expect_identical(r$ts_left_out_max, 0.10)
  expect_identical(r$ts_adopt, "glacier")
  expect_identical(r$ts_pools, c("blocked", "leakfree"))
})

test_that("a station with exactly 1 % glacier is in the group, and a missing cover is refused", {
  r <- local_ts_rule()
  expect_identical(r$ts_set(c(0, 0.0099, 0.01, 0.5)), c("rest", "rest", "glacier", "glacier"))
  expect_error(r$ts_set(c(0.1, NA)), "none missing")
  expect_error(r$ts_set(c(0.1, 2)), "0 to 1")
})

test_that("a gain exactly on the margin in both pools is taken, and 9.9 is not", {
  r <- local_ts_rule()
  v <- r$ts_verdict(ts_scores(c(260, 270), c(250, 260)), ts_years())
  expect_identical(v$taken, c(glacier = TRUE, rest = FALSE))
  expect_identical(v$start, c(glacier = "a2s_5", rest = "a2s_3"))
  expect_equal(v$gain["glacier", ], c(blocked = 10, leakfree = 10))
  expect_match(v$text[2], "gains 10.0 \\(blocked\\) and 10.0 \\(leak-free\\).*: taken$")
  v <- r$ts_verdict(ts_scores(c(260, 270), c(250.1, 250)), ts_years())
  expect_false(v$taken[["glacier"]])
})

test_that("a pass in one pool only is reported as that and not taken", {
  r <- local_ts_rule()
  v <- r$ts_verdict(ts_scores(c(260, 270), c(240, 265)), ts_years())
  expect_false(v$taken[["glacier"]])
  expect_identical(v$outcome[["glacier"]], "passes in the blocked pool only")
  v <- r$ts_verdict(ts_scores(c(260, 270), c(255, 250)), ts_years())
  expect_identical(v$outcome[["glacier"]], "passes in the leakfree pool only")
  expect_identical(v$start[["glacier"]], "a2s_3")
})

test_that("a pass outside the group alone is reported and changes nothing", {
  r <- local_ts_rule()
  s <- ts_scores(c(260, 270), c(260, 270), c(320, 320), c(300, 300))
  v <- r$ts_verdict(s, ts_years())
  expect_identical(v$start, c(glacier = "a2s_3", rest = "a2s_3"))
  expect_identical(v$outcome[["rest"]], "beats it, and this set cannot adopt it")
  # the same scores under the option the owner did not pick, so ts_adopt is what holds it back
  r$ts_adopt <- c("glacier", "rest")
  expect_identical(r$ts_verdict(s, ts_years())$start, c(glacier = "a2s_3", rest = "a2s_5"))
})

test_that("a set with over 10 % of its truth station-years left out gets no verdict", {
  r <- local_ts_rule()
  s <- ts_scores(c(260, 270), c(200, 200))
  expect_true(r$ts_verdict(s, ts_years(glacier = 20))$taken[["glacier"]])   # exactly 10 %
  v <- r$ts_verdict(s, ts_years(glacier = 21))
  expect_false(v$taken[["glacier"]])
  expect_identical(v$outcome[["glacier"]], "no verdict")
  expect_match(v$text[2], "no verdict \\(10.5 % of its truth station-years left out, over 10 %\\)")
  # the other set's gaps do not touch the group's verdict
  expect_true(r$ts_verdict(s, ts_years(rest = 300))$taken[["glacier"]])
})

test_that("a loss is not taken", {
  r <- local_ts_rule()
  v <- r$ts_verdict(ts_scores(c(260, 270), c(290, 300)), ts_years())
  expect_identical(v$outcome[["glacier"]], "not taken")
  expect_equal(v$gain["glacier", "blocked"], c(blocked = -30), ignore_attr = TRUE)
})

test_that("scores the rule cannot read are refused", {
  r <- local_ts_rule()
  s <- ts_scores(c(260, 270), c(250, 260))
  expect_error(r$ts_verdict(s[-1, ], ts_years()), "exactly once")
  expect_error(r$ts_verdict(rbind(s, s[1, ]), ts_years()), "exactly once")
  expect_error(r$ts_verdict(rbind(s[-1, ], s[2, ]), ts_years()), "exactly once")
  expect_error(r$ts_verdict(s[c("set", "form", "gsdd_mae")], ts_years()), "needs set, form, pool")
  bad <- s
  bad$gsdd_mae[3] <- NA
  expect_error(r$ts_verdict(bad, ts_years()), "finite and not negative")
  bad$gsdd_mae[3] <- -1
  expect_error(r$ts_verdict(bad, ts_years()), "finite and not negative")
  expect_error(r$ts_verdict(s, ts_years()[1, ]), "each set once")
  expect_error(r$ts_verdict(s, ts_years(glacier = 201)), "between 0 and")
})
