# The rule the depth of runoff on segments measured further down their river is judged by (#388,
# scripts/segment_depth_rule.R). scripts/ is not in the installed package, so these run from the
# source tree only.
local_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "segment_depth_rule.R"), envir = e)
  e
}

test_that("the rule holds the owner's answer", {
  r <- local_rule()
  expect_identical(r$sd_line, 0.10)
  expect_identical(r$sd_share, 0.10)
  expect_identical(r$sd_control_tol, 0.01)
  expect_identical(r$sd_control_keep, 0.5)
  expect_identical(r$sd_cover_min, 0.5)
})

test_that("the difference is own over published, less one, on both signs", {
  r <- local_rule()
  expect_equal(r$sd_diff(c(110, 90, 100), 100 + numeric(3)), c(0.1, -0.1, 0))
  # past means more than: at the line is not past it, though 110 / 100 - 1 is over 0.1 in doubles
  expect_true(110 / 100 - 1 > 0.1)
  own <- c(110, 110.001, 109.999, 90, 89.999, 90.001)
  expect_identical(r$sd_past(r$sd_diff(own, rep(100, 6)), 0.10), c(FALSE, TRUE, FALSE, FALSE, TRUE, FALSE))
})

test_that("a depth of zero at both is no difference, and at one alone is past every line", {
  r <- local_rule()
  d <- r$sd_diff(c(0, 5, 0), c(0, 0, 5))
  expect_identical(d, c(0, Inf, -1))
  for (l in c(0.01, 0.10, 1)) expect_identical(r$sd_past(d, l), c(FALSE, TRUE, TRUE))
  # a published depth can be more than twice the segment's own, but the own is never over 100 % below
  expect_identical(r$sd_past(r$sd_diff(1e-6, 5), 1), FALSE)
  expect_error(r$sd_diff(-1, 5), "zero or more")
  expect_error(r$sd_diff(NA, 5), "zero or more")
  expect_error(r$sd_diff(Inf, 5), "zero or more")
  expect_error(r$sd_diff(1:2, 5), "one published depth")
})

test_that("estimates, segments with no covered ground and those under half covered are kept apart", {
  r <- local_rule()
  a <- r$sd_apart(estimate = c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE),
                  coverage = c(1, 0, 0, 0.499, 0.5, 1), depth = c(3, NA, NA, 3, 3, 0))
  expect_identical(as.character(a), r$sd_aparts[c(1, 1, 2, 3, 4, 4)])
  expect_identical(levels(a), r$sd_aparts)
  expect_identical(as.integer(table(a)), c(2L, 1L, 1L, 2L))
  expect_error(r$sd_apart(FALSE, 0.3, NA), "covered ground and no depth")
  expect_error(r$sd_apart(FALSE, NA, 3), "coverage")
  expect_error(r$sd_apart(NA, 1, 3), "estimate")
})

test_that("the lowest segment on the polygon's own line that carries its codes stands for it", {
  r <- local_rule()
  s <- data.frame(poly = c(7, 7, 7, 8, 8, 9), id = c(1, 2, 3, 5, 4, 6), drm = c(20, 10, 5, 3, 3, 1),
                  own_line = c(TRUE, TRUE, FALSE, TRUE, TRUE, FALSE))
  want <- data.frame(poly = c(7, 8), id = c(2, 4))
  expect_equal(r$sd_stand(s), want)
  expect_equal(r$sd_stand(s[6:1, ]), want)
})

test_that("a polygon agrees when both its area and its depth are within 1 %", {
  r <- local_rule()
  ok <- function(at, ap, dt, dp) r$sd_agrees(area_tree = at, area_poly = ap, depth_tree = dt, depth_poly = dp)
  expect_true(ok(101, 100, 99, 100))
  expect_false(ok(101.1, 100, 100, 100))
  expect_false(ok(100, 100, 98.9, 100))
  # a published depth of zero agrees only with zero
  expect_true(ok(100, 100, 0, 0))
  expect_false(ok(100, 100, 0.001, 0))
  expect_false(ok(100, 100, 0, 0.001))
  # no segment stands for the polygon, or no depth there
  expect_false(ok(NA, 100, NA, 100))
  expect_false(ok(100, 100, NA, 100))
})

test_that("the verdict counts just under, at and just over the owner's line", {
  r <- local_rule()
  v <- function(...) r$sd_verdict(...)$verdict
  expect_identical(v(99, 1000, 99, 1000), "not worth it")
  expect_identical(v(100, 1000, 100, 1000), "worth it")
  expect_identical(v(101, 1000, 101, 1000), "worth it")
  # each count over its own number of segments
  expect_identical(v(100, 1000, 60, 600), "worth it")
  expect_identical(v(99, 1000, 59, 600), "not worth it")
})

test_that("two counts on different sides, or a second under half the size, read unresolved", {
  r <- local_rule()
  a <- r$sd_verdict(100, 1000, 59, 600)
  expect_identical(a$verdict, "unresolved")
  expect_match(a$why, "different sides")
  expect_identical(r$sd_verdict(99, 1000, 60, 600)$verdict, "unresolved")
  b <- r$sd_verdict(200, 1000, 200, 499)
  expect_identical(b$verdict, "unresolved")
  expect_match(b$why, "under half")
  expect_identical(r$sd_verdict(200, 1000, 200, 500)$verdict, "worth it")
  expect_identical(r$sd_verdict(200, 1000, 0, 0)$verdict, "unresolved")
  expect_error(r$sd_verdict(0, 0, 0, 0), "no segment")
  expect_error(r$sd_verdict(11, 10, 5, 10), "more segments past")
  expect_error(r$sd_verdict(5, 10, 11, 12), "not among")
})
