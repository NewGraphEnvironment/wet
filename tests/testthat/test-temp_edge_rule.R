# The screen for days beside a gap and its ship verdict (#222,
# scripts/temp_edge_rule.R). scripts/ is not in the installed package, so these
# run from the source tree only.
local_edge_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_edge_rule.R"), envir = e)
  e
}

# One station's departure on a daily calendar from a seeded noise series.
edge_dep <- function(seed, n = 400, sd = 0.25) {
  set.seed(seed)
  data.frame(date = as.Date("2020-01-01") + seq_len(n) - 1,
             dep = as.numeric(stats::filter(stats::rnorm(n, 0, sd), 0.8, method = "recursive")))
}
# Peers whose departure barely moves on day `day` and the day before
edge_steady <- function(x, day) {
  k <- match(as.Date(day), x$date)
  x$dep[k] <- x$dep[k - 1]
  x
}

test_that("the rule holds the owner's answers at the plan gate", {
  r <- local_edge_rule()
  expect_equal(c(r$te_gap, r$te_k, r$te_j), c(3, 4, 1))
  expect_identical(r$te_no_peer, "keep")
  expect_equal(c(r$te_rmse_margin, r$te_gsdd_margin), c(0.01, 1))
  expect_identical(r$te_shapes, c("season", "shoulders", "gap30", "gap7"))
})

test_that("wet_temp_fill()'s screen uses the rule's constants", {
  r <- local_edge_rule()
  expect_identical(wet_fill_gap, r$te_gap)
  expect_identical(wet_screen_k, r$te_k)
  expect_identical(wet_screen_j, r$te_j)
})

test_that("a jump into the day before a gap is dropped when the peers hold steady", {
  r <- local_edge_rule()
  a <- edge_dep(1)
  a$dep[200] <- a$dep[200] + 5
  a$dep[201:220] <- NA
  dep <- list(A = a, B = edge_steady(edge_dep(2), a$date[200]),
              C = edge_steady(edge_dep(3), a$date[200]))
  f <- r$te_flag_reference(dep, c(A = "p", B = "p", C = "p"))
  expect_equal(f$station_number, "A")
  expect_equal(f$date, a$date[200])
  expect_equal(f$side, "before")
})

test_that("a jump out of the day after a gap is tested on t to t + 1", {
  r <- local_edge_rule()
  a <- edge_dep(1)
  a$dep[180:199] <- NA
  a$dep[200] <- a$dep[200] - 5
  dep <- list(A = a, B = edge_steady(edge_dep(2), a$date[201]),
              C = edge_steady(edge_dep(3), a$date[201]))
  f <- r$te_flag_reference(dep, c(A = "p", B = "p", C = "p"))
  expect_equal(f$date, a$date[200])
  expect_equal(f$side, "after")
})

test_that("a jump the peers share, a short gap, a lone station and a clean edge are kept", {
  r <- local_edge_rule()
  a <- edge_dep(1)
  a$dep[200] <- a$dep[200] + 5
  a$dep[201:220] <- NA
  # the peers jump with it
  b <- edge_dep(2)
  b$dep[200] <- b$dep[200] + 5
  cc <- edge_dep(3)
  cc$dep[200] <- cc$dep[200] + 5
  expect_equal(nrow(r$te_flag_reference(list(A = a, B = b, C = cc), c(A = "p", B = "p", C = "p"))), 0)
  # no peer: kept under te_no_peer = "keep"
  expect_equal(nrow(r$te_flag_reference(list(A = a), c(A = "p"))), 0)
  # a peer in another pool is no peer
  steady <- edge_steady(edge_dep(2), a$date[200])
  expect_equal(nrow(r$te_flag_reference(list(A = a, B = steady), c(A = "p", B = "q"))), 0)
  # two missing days are not a gap
  s <- edge_dep(1)
  s$dep[200] <- s$dep[200] + 5
  s$dep[201:202] <- NA
  expect_equal(nrow(r$te_flag_reference(list(A = s, B = steady), c(A = "p", B = "p"))), 0)
  # a clean edge
  cl <- edge_dep(1)
  cl$dep[201:220] <- NA
  expect_equal(nrow(r$te_flag_reference(list(A = cl, B = steady), c(A = "p", B = "p"))), 0)
})

# Scores for two arms on three station-years per shape, the screen's mean
# RMSE and GSDD error moved by `d_rmse` and `d_gsdd` (binary-exact).
edge_scores <- function(r, d_rmse = 0, d_gsdd = 0, shape = r$te_shapes) {
  base <- expand.grid(station_number = c("08AA001", "08AA002"), year = 2019:2020, shape = r$te_shapes,
                      stringsAsFactors = FALSE)
  base$rmse <- 0.5
  base$gsdd_err <- c(-8, 8)
  scr <- base
  hit <- scr$shape %in% shape
  scr$rmse[hit] <- scr$rmse[hit] + d_rmse
  scr$gsdd_err[hit] <- sign(scr$gsdd_err[hit]) * (abs(scr$gsdd_err[hit]) + d_gsdd)
  rbind(cbind(scr, arm = "screen"), cbind(base, arm = "noscreen"))
}

test_that("the screen ships with every bound met exactly, and fails on one shape", {
  r <- local_edge_rule()
  v <- r$te_verdict(edge_scores(r, d_rmse = 0.0078125, d_gsdd = 1))
  expect_true(attr(v, "ship"))
  expect_true(all(v$pass))
  v <- r$te_verdict(edge_scores(r, d_rmse = 0.015625, shape = "gap7"))
  expect_false(attr(v, "ship"))
  expect_equal(v$pass, c(TRUE, TRUE, TRUE, FALSE))
  v <- r$te_verdict(edge_scores(r, d_gsdd = 1.25, shape = "season"))
  expect_equal(v$pass, c(FALSE, TRUE, TRUE, TRUE))
  # better on both passes
  expect_true(attr(r$te_verdict(edge_scores(r, d_rmse = -0.25, d_gsdd = -4)), "ship"))
})

test_that("GSDD is compared only where both arms have one, and unpaired arms stop", {
  r <- local_edge_rule()
  s <- edge_scores(r)
  s$gsdd_err[s$arm == "screen" & s$shape == "gap7" & s$year == 2019] <- NA
  v <- r$te_verdict(s)
  expect_equal(v$n_gsdd[v$shape == "gap7"], 2)
  expect_error(r$te_verdict(s[-1, ]), "do not pair")
  expect_error(r$te_verdict(s[s$shape != "gap7", ]), "lack a shape")
})
