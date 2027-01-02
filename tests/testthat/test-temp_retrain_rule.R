# The rule that chooses between two stream temperature models (#428, scripts/temp_retrain_rule.R).
# scripts/ is not in the installed package, so these run from the source tree only.
local_trn_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_retrain_rule.R"), envir = e)
  e
}
# Six sites in three drainage groups: A holds three creeks, B two rivers, C one river. Each run's
# score is given for creeks, B and C; `simple` and `air` are functions of way of hiding and set.
trn_scores <- function(air = function(pool, train) c(300, 300, 300), simple = function(pool, train) c(300, 300, 300)) {
  at <- data.frame(site = paste0("s", 1:6), group = c("A", "A", "A", "B", "B", "C"),
                   class = rep(c("creek", "river"), each = 3))
  d <- expand.grid(model = c("air2stream", "simple"), train = c("without", "with"), pool = c("blocked", "leakfree"),
                   stringsAsFactors = FALSE)
  do.call(rbind, lapply(seq_len(nrow(d)), function(i) {
    v <- (if (d$model[i] == "simple") simple else air)(d$pool[i], d$train[i])
    cbind(at, d[i, ], mae = v[match(at$group, c("A", "B", "C"))], row.names = NULL)
  }))
}
all_runs <- function(a, b, c) function(pool, train) c(a, b, c)

test_that("the margin, the classes and the window are the registered ones", {
  r <- local_trn_rule()
  expect_identical(r$trn_margin, 10)
  expect_identical(r$trn_class(1:4), c("creek", "creek", "river", "river"))
  expect_error(r$trn_class(c(1, NA)), "stream order")
  expect_identical(r$trn_window, as.Date(c("2002-01-01", "2025-12-31")))
})

test_that("a difference of exactly the margin chooses the simpler model, and 9.9 does not", {
  r <- local_trn_rule()
  v <- r$trn_verdict(trn_scores(simple = all_runs(290, 290, 290)))
  expect_identical(v$chosen, "simple")
  expect_identical(v$chosen_train, "with")
  expect_match(v$text[length(v$text)], "^Chosen: the simpler model, which trains with PSF's stations")
  v <- r$trn_verdict(trn_scores(simple = all_runs(290.1, 290.1, 290.1)))
  expect_identical(v$chosen, "air2stream")
})

test_that("equal models keep air2stream", {
  r <- local_trn_rule()
  expect_identical(r$trn_verdict(trn_scores())$chosen, "air2stream")
})

test_that("a win in one way of hiding only keeps air2stream", {
  r <- local_trn_rule()
  one <- function(which) function(pool, train) if (pool == which) c(250, 250, 250) else c(295, 295, 295)
  expect_identical(r$trn_verdict(trn_scores(simple = one("blocked")))$chosen, "air2stream")
  expect_identical(r$trn_verdict(trn_scores(simple = one("leakfree")))$chosen, "air2stream")
})

test_that("a win by sites that is not one by drainage groups keeps air2stream, and the reverse", {
  r <- local_trn_rule()
  # by site (3 * 30 + 2 * -5 + 1 * -5) / 6 = 12.5; by group (30 - 5 - 5) / 3 = 6.7
  v <- r$trn_verdict(trn_scores(simple = all_runs(270, 305, 305)))
  expect_equal(v$gain[, "blocked"], c(site = 12.5, group = 20 / 3))
  expect_false(v$wins)
  expect_identical(v$chosen, "air2stream")
  # by site (-1 * 3 + 2 * 5 + 50) / 6 = 9.5; by group (-1 + 5 + 50) / 3 = 18
  v <- r$trn_verdict(trn_scores(simple = all_runs(301, 295, 250)))
  expect_equal(v$gain[, "leakfree"], c(site = 9.5, group = 18))
  expect_identical(v$chosen, "air2stream")
})

test_that("a model ten worse on one class is not chosen however much it wins on the other", {
  r <- local_trn_rule()
  v <- r$trn_verdict(trn_scores(simple = all_runs(310, 200, 200)))
  expect_true(v$wins)
  expect_identical(unname(v$harm["creek", ]), c(TRUE, TRUE))
  expect_identical(v$chosen, "air2stream")
  expect_match(v$text[length(v$text)], "10 or more worse on: creek")
  expect_identical(r$trn_verdict(trn_scores(simple = all_runs(309.9, 200, 200)))$chosen, "simple")
  # worse in one way of hiding is enough
  v <- r$trn_verdict(trn_scores(simple = function(pool, train) c(if (pool == "blocked") 310 else 300, 200, 200)))
  expect_identical(v$chosen, "air2stream")
})

test_that("PSF's stations are dropped for the one model they make ten worse both ways, and for no other", {
  r <- local_trn_rule()
  worse <- function(pool, train) if (train == "with") c(300, 300, 300) else c(290, 290, 290)
  v <- r$trn_verdict(trn_scores(air = worse))
  expect_identical(v$train, c(air2stream = "without", simple = "with"))
  # air2stream is then read at 290, so a simpler model at 285 gains 5 and not 15
  v <- r$trn_verdict(trn_scores(air = worse, simple = all_runs(285, 285, 285)))
  expect_equal(v$gain["site", "blocked"], 5)
  expect_identical(v$chosen, "air2stream")
  one_way <- function(pool, train) if (train == "with" && pool == "blocked") c(300, 300, 300) else c(280, 280, 280)
  expect_identical(r$trn_verdict(trn_scores(air = one_way))$train[["air2stream"]], "with")
})

test_that("a missing, repeated or unreadable score stops", {
  r <- local_trn_rule()
  s <- trn_scores()
  expect_error(r$trn_verdict(s[-1, ]), "exactly once")
  expect_error(r$trn_verdict(rbind(s, s[1, ])), "exactly once")
  s$mae[3] <- NA
  expect_error(r$trn_verdict(s), "none missing")
  s$mae[3] <- -1
  expect_error(r$trn_verdict(s), "not negative")
  s <- trn_scores()
  s$group[1] <- "Z"
  expect_error(r$trn_verdict(s), "two groups")
  expect_error(r$trn_verdict(trn_scores()[trn_scores()$class == "river", ]), "both classes")
})

test_that("the air means look back only, and need an unbroken series", {
  r <- local_trn_rule()
  d <- as.Date("2002-01-01") + 0:9
  expect_equal(r$trn_air_mean(d, 1:10, 7), c(rep(NA, 6), 4:7))
  expect_equal(r$trn_air_mean(d[1:3], 1:3, 7), rep(NA_real_, 3))
  expect_error(r$trn_air_mean(d[-4], (1:10)[-4], 7), "no day missing")
})

test_that("the simpler model trains on every fifth day of the season", {
  r <- local_trn_rule()
  d <- seq(as.Date("2020-01-01"), as.Date("2020-12-31"), by = "day")
  k <- d[r$trn_bam_days(d)]
  expect_true(all(diff(as.numeric(k)) == 5))
  expect_gte(min(k), as.Date("2020-03-01"))
  expect_lte(max(k), as.Date("2020-11-30"))
  expect_length(k, 55)
})

test_that("a prediction does not depend on the station label or the other days asked for, and is never under 0", {
  testthat::skip_if_not_installed("mgcv")
  r <- local_trn_rule()
  set.seed(428)
  n <- 40
  tr <- data.frame(site = sprintf("m%02d", 1:n), elev = runif(n, 0, 2000), log_area = runif(n, 0, 4),
                   lake_cover = runif(n, 0, 0.1), glacier = runif(n, 0, 0.3), snowmelt_doy_50 = runif(n, 80, 180),
                   swe_max = runif(n, 20, 2000), e_km = runif(n, 600, 1700), n_km = runif(n, 400, 1500))
  off <- rnorm(n, 0, 2)
  slope <- rnorm(n, 0, 0.2)
  d <- merge(tr, data.frame(doy = seq(60, 334, by = 5)))
  i <- match(d$site, tr$site)
  d$a7 <- 12 * sin((d$doy - 100) / 365 * 2 * pi) + rnorm(nrow(d), 0, 3)
  d$a30 <- 12 * sin((d$doy - 110) / 365 * 2 * pi) + rnorm(nrow(d))
  d$t_mean_c <- 5 + off[i] + (0.5 + slope[i]) * d$a7 - d$elev / 1000 + rnorm(nrow(d), 0, 0.5)
  fit <- suppressWarnings(r$trn_bam_fit(d))
  new <- d[1:200, setdiff(names(d), c("site", "t_mean_c"))]
  p <- r$trn_bam_predict(fit, new)
  expect_identical(r$trn_bam_predict(fit, new, "m40"), p)
  expect_equal(r$trn_bam_predict(fit, new[7, ]), p[7], tolerance = 1e-10)
  # the station terms are in the fit: with them, two stations differ on one day
  on <- function(s) as.numeric(stats::predict(fit, cbind(new[1, ], site = factor(s, levels(fit$model$site)))))
  expect_gt(abs(on("m01") - on("m02")), 0.1)
  expect_true(all(r$trn_bam_predict(fit, transform(new, a7 = -40, a30 = -40)) >= 0))
  d$elev[1] <- NA
  expect_error(r$trn_bam_fit(d), "lacks a value")
})
