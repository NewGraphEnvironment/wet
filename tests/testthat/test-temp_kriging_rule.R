# The kriging's rule (#223, scripts/temp_kriging_rule.R). scripts/ is not in the installed package, so
# these run from the source tree only.
local_tkg_rule <- function() {
  f <- testthat::test_path("..", "..", "scripts", "temp_kriging_rule.R")
  testthat::skip_if_not(file.exists(f), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(f, envir = e)
  e
}
# a recovery that passes: the leak-free pool at 0, the three leaky pools' expected leak and the gain at -5,
# the leaky pools' simulated leak lost in the noise
tkg_good <- function(r) {
  leak <- expand.grid(pool = r$tkg_pools_of$A, theta = r$tkg_theta, stringsAsFactors = FALSE)
  leak$z <- ifelse(leak$pool == "leakfree", 0, 0.5)
  leak$expected_z <- ifelse(leak$pool == "leakfree", NaN, -5)
  leak$expected_max <- ifelse(leak$pool == "leakfree", 0, 0.1)
  list(leak = leak, gain = data.frame(theta = r$tkg_theta, z = -5), failed = c(A = 0, B = 0, C = 0, "end to end" = 0))
}

test_that("the simulation and the thresholds are the registered ones", {
  r <- local_tkg_rule()
  expect_identical(sum(r$tkg_share), 1)
  expect_identical(r$tkg_share[["traits"]], 0.5)
  expect_identical(r$tkg_seed, 239L)
  expect_identical(r$tkg_n_e2e, 3L)
  expect_identical(r$tkg_n_sets, c(A = 50L, B = 200L, C = 50L))
  expect_identical(r$tkg_expected_max, 1e-8)
  expect_identical(r$tkg_z_max, 3)
  expect_identical(r$tkg_failed_max, 0.01)
  # a correlation of one half at the median nearest-station distance
  r$tkg_nearest_m <- 20000
  expect_equal(exp(-20000 / r$tkg_range_b()), 0.5)
})

test_that("the fit's starts and the boundary", {
  r <- local_tkg_rule()
  expect_identical(r$tkg_starts, data.frame(range = c(3000, 10000, 100000), share = c(0.2, 0.8, 0.5)))
  expect_true(r$tkg_on_boundary(0, 10, 1, 50))
  expect_true(r$tkg_on_boundary(1, 51, 1, 50))
  expect_false(r$tkg_on_boundary(1, 50, 1, 50))
  expect_false(r$tkg_on_boundary(1, 10, 0, 50))
})

test_that("each of the three lines passes and fails on its own", {
  r <- local_tkg_rule()
  g <- tkg_good(r)
  v <- do.call(r$tkg_recover_verdict, g)
  expect_true(v$ok)
  expect_length(grep("^[123]\\. .*: PASS$", v$text), 3)
  expect_identical(utils::tail(v$text, 1), "Recovery: PASS")
  fails <- function(line, change) {
    b <- change(g)
    w <- do.call(r$tkg_recover_verdict, b)
    expect_false(w$ok)
    expect_identical(names(which(!w$pass)), line)
    expect_identical(utils::tail(w$text, 1), "Recovery: FAIL")
  }
  at <- function(p, v, col = "expected_z") {
    function(g) {
      g$leak[[col]][g$leak$pool == p & g$leak$theta == "rate"] <- v
      g
    }
  }
  fails("leakfree", at("leakfree", -3, "z"))    # exactly 3 is not under 3
  fails("leakfree", at("leakfree", 3.1, "z"))
  fails("leakfree", at("leakfree", 1.1e-8, "expected_max"))
  expect_true(do.call(r$tkg_recover_verdict, at("leakfree", 1e-8, "expected_max")(g))$ok)
  fails("can_fail", at("blocked", -3))
  fails("can_fail", at("removes upstream only", 0))
  fails("can_fail", at("removes downstream only", 4))
  fails("found", function(g) {
    g$gain$z[2] <- -2.9
    g
  })
  g$failed[["B"]] <- 0.01
  expect_true(do.call(r$tkg_recover_verdict, g)$ok)
  g$failed[["B"]] <- 0.011
  w <- do.call(r$tkg_recover_verdict, g)
  expect_false(w$ok)
  expect_true(all(w$pass))
  # the end-to-end sets are few, so they are read on their own
  g$failed[] <- c(0, 0, 0, 0.02)
  expect_false(do.call(r$tkg_recover_verdict, g)$ok)
})

test_that("a verdict on incomplete results is refused", {
  r <- local_tkg_rule()
  g <- tkg_good(r)
  expect_error(r$tkg_recover_verdict(g$leak[-1, ], g$gain, g$failed), "exactly once")
  expect_error(r$tkg_recover_verdict(g$leak, g$gain[c(1, 1, 2), ], g$failed), "exactly once")
  bad <- g$leak
  bad$z[1] <- NaN
  expect_error(r$tkg_recover_verdict(bad, g$gain, g$failed), "not finite")
  bad <- g$leak
  bad$expected_z[bad$pool == "blocked"] <- NaN
  expect_error(r$tkg_recover_verdict(bad, g$gain, g$failed), "expected value that is not finite")
  expect_error(r$tkg_recover_verdict(g$leak[c("pool", "theta", "z")], g$gain, g$failed), "exactly once")
  expect_error(r$tkg_recover_verdict(g$leak, g$gain, g$failed[-1]), "each truth")
})

test_that("the kriging's lines beside the baseline say which is better, by pool", {
  r <- local_tkg_rule()
  s <- c("blocked regression" = 293.9, "blocked kriging" = 280, "leakfree regression" = 298, "leakfree kriging" = 299.5)
  x <- r$tkg_beside(s)
  expect_match(x[2], "kriging 280.0 blocked, 299.5 leak-free")
  expect_match(x[3], "it beats the regression by 13.9 blocked, and is worse than the regression by 1.5 leak-free")
  expect_match(x[4], "costs the kriging 19.5 and the regression 4.1")
  s[] <- c(298.04, 298.0, 293.9, 293.8)
  expect_match(r$tkg_beside(s)[3], "it equals the regression blocked, and beats the regression by 0.1 leak-free")
  expect_error(r$tkg_beside(s[-1]), "blocked regression")
})
