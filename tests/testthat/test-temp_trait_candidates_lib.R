# The trait candidates' shared code (#333, scripts/temp_trait_candidates_lib.R). scripts/ is not in
# the installed package, so these run from the source tree only.
local_ttc_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_baseline_lib.R", "temp_seasonal_rule.R", "temp_seasonal_lib.R", "temp_trait_candidates_rule.R",
              "temp_trait_candidates_lib.R")) {
    sys.source(file.path(scripts, f), envir = e)
  }
  e
}
# The filter written out step by step from its definition, for the lib's to be held to.
slow_baseflow <- function(q, alpha, passes, reflect) {
  n <- length(q)
  x <- c(rev(q[2:(reflect + 1)]), q, rev(q[(n - reflect):(n - 1)]))
  m <- length(x)
  for (k in seq_len(passes)) {
    i <- if (k %% 2 == 1) seq_len(m) else rev(seq_len(m))
    f <- numeric(m)
    f[i[1]] <- x[i[1]]
    for (j in 2:m) f[i[j]] <- alpha * f[i[j - 1]] + (1 + alpha) / 2 * (x[i[j]] - x[i[j - 1]])
    x <- ifelse(f > 0, x - f, x)
  }
  x[(reflect + 1):(reflect + n)]
}
flashy <- function(n, seed = 1) {
  set.seed(seed)
  storms <- ifelse(stats::runif(n) < 0.05, stats::rexp(n, 1 / 40), 0)
  5 + as.numeric(stats::filter(storms, 0.7, method = "recursive"))
}

test_that("the baseflow filter is its definition, day by day", {
  l <- local_ttc_lib()
  for (s in 1:3) {
    q <- flashy(800, s)
    expect_equal(l$ttc_baseflow(q), slow_baseflow(q, 0.925, 3, 30), tolerance = 1e-12)
    expect_equal(l$ttc_baseflow(q, passes = 1), slow_baseflow(q, 0.925, 1, 30), tolerance = 1e-12)
  }
  expect_true(all(l$ttc_baseflow(q) <= q))
  expect_error(l$ttc_baseflow(c(q, NA)), "none missing")
  expect_error(l$ttc_baseflow(q[1:30]), "not longer than")
  expect_length(l$ttc_baseflow(q[1:31]), 31)
})

test_that("a steady river has a higher index than a flashy one, and scale does not matter", {
  l <- local_ttc_lib()
  date <- seq(as.Date("2001-01-01"), as.Date("2006-12-31"), by = "day")
  steady <- 10 + sin(2 * pi * seq_along(date) / 365.25)
  a <- l$ttc_bfi(date, steady)
  b <- l$ttc_bfi(date, flashy(length(date)))
  expect_identical(a[["years"]], 6)
  expect_gt(a[["bfi"]], 0.95)
  expect_lt(b[["bfi"]], 0.8)
  expect_equal(l$ttc_bfi(date, 100 * steady), a, tolerance = 1e-12)
})

test_that("the index reads complete years alone, and the filter never crosses a gap", {
  l <- local_ttc_lib()
  date <- seq(as.Date("2000-01-01"), as.Date("2007-12-31"), by = "day")
  q <- flashy(length(date))
  gone <- date == as.Date("2003-06-15")
  r <- l$ttc_bfi(rev(date[!gone]), rev(q[!gone]))   # and the order of the days does not matter
  expect_identical(r[["years"]], 7)
  # a day below 0 is a missing day
  expect_identical(l$ttc_bfi(date, ifelse(gone, -4, q)), r)
  # by hand: the two runs filtered apart, 2003 left out of both sums
  yr <- as.integer(format(date, "%Y"))
  i <- which(gone)
  b <- c(slow_baseflow(q[seq_len(i - 1)], 0.925, 3, 30), NA, slow_baseflow(q[(i + 1):length(q)], 0.925, 3, 30))
  k <- yr != 2003
  expect_equal(r[["bfi"]], sum(b[k]) / sum(q[k]), tolerance = 1e-12)
  # four complete years are too few, five are enough; a leap year short of a day is not complete
  expect_true(is.na(l$ttc_bfi(date[yr <= 2003], q[yr <= 2003])[["bfi"]]))
  expect_false(is.na(l$ttc_bfi(date[yr <= 2004], q[yr <= 2004])[["bfi"]]))
  expect_identical(l$ttc_bfi(date[yr <= 2004 & date != as.Date("2004-02-29")],
                             q[yr <= 2004 & date != as.Date("2004-02-29")])[["years"]], 4)
  expect_true(is.na(l$ttc_bfi(date, 0 * q)[["bfi"]]))
  expect_error(l$ttc_bfi(c(date, date[1]), c(q, 1)), "two flows on one day")
})

test_that("the low-flow share is the lowest month over the annual mean, NA with no flow", {
  l <- local_ttc_lib()
  m <- function(s, q, source = "pcic_routed") {
    data.frame(linear_feature_id = s, month = 0:12, q_m3s = q, source = source)
  }
  year <- c(3, 2, 1, 4, 6, 8, 9, 7, 5, 4, 3, 2)
  d <- rbind(m(11L, c(mean(year), year)), m(12L, rep(NA, 13)), m(13L, rep(0, 13)), m(11L, rep(99, 13), "wet_balance"))
  d <- d[rev(seq_len(nrow(d))), ]
  r <- l$ttc_low_share(d, c(12, 11, 13, 11))
  expect_equal(r$share, c(NA, 1 / mean(year), NA, 1 / mean(year)))
  expect_identical(r$month, c(NA, 3L, NA, 3L))
  expect_error(l$ttc_low_share(d[d$month != 4, ], 11), "lacks a month")
  d$q_m3s[d$linear_feature_id == 11 & d$month == 5] <- NA
  expect_error(l$ttc_low_share(d, 11), "some months only")
})

test_that("a column a training set cannot fit is barred", {
  l <- local_ttc_lib()
  fold <- rep(letters[1:5], each = 6)
  none <- matrix(FALSE, 30, 30)
  set.seed(1)
  v <- stats::rnorm(30)
  expect_identical(l$ttc_bar(v, 8, fold, none), "")
  # spread in one fold only: gone when that fold is held out
  expect_match(l$ttc_bar(ifelse(fold == "a", v, 0), 8, fold, none), "no spread")
  # 24 training stations a fold: enough for 22 traits' 23 coefficients and not for 24
  expect_match(l$ttc_bar(v, 22, fold, none), "no more stations than coefficients")
  # related stations count: station 1 trains on 24 less the 14 related to it
  rel <- none
  rel[1, 7:20] <- TRUE
  expect_match(l$ttc_bar(v, 8, fold, rel), "no more stations than coefficients")
})

test_that("two arms are compared on the station-years all four runs have", {
  l <- local_ttc_lib()
  yrs <- data.frame(station_number = rep(sprintf("S%03d", 1:120), each = 2), year = rep(1:2, 120))
  arm <- function(blocked, leakfree) {
    rbind(data.frame(yrs, run = "blocked regression", gsdd = 1000 + blocked, gsdd_obs = 1000),
          data.frame(yrs, run = "leakfree regression", gsdd = 1000 - leakfree, gsdd_obs = 1000))
  }
  r <- l$ttc_compare(arm(290, 300), arm(270, 285))
  expect_true(r$verdict$pass)
  expect_equal(r$verdict$gain, c(blocked = 20, leakfree = 15))
  expect_identical(c(r$stations, r$truth), c(120L, 240L))
  expect_identical(dim(r$gain), c(120L, 2L))
  # a printed run beside, with a gap, moves nothing the rule reads
  donor <- data.frame(yrs, run = "blocked donor", gsdd = c(NA, rep(1500, 239)), gsdd_obs = 1000)
  expect_equal(l$ttc_compare(rbind(arm(290, 300), donor), rbind(arm(270, 285), donor))$verdict, r$verdict)
  # a run the rule reads with a gap leaves the station-year out of every run
  w <- arm(270, 285)
  w$gsdd[1:30] <- NA
  s <- l$ttc_compare(arm(290, 300), w)
  expect_identical(s$left_out, 30L)
  expect_identical(s$verdict$outcome, "no verdict")
})

test_that("ttc_code_files is what the script and its libs load and reach", {
  testthat::skip_if_not_installed("codetools")
  l <- local_ttc_lib()
  root <- testthat::test_path("..", "..")
  own <- c("scripts/temp_trait_candidates.R", "scripts/temp_trait_candidates_lib.R",
           "scripts/temp_trait_candidates_rule.R", "scripts/temp_seasonal_lib.R", "scripts/temp_seasonal_rule.R")
  ex <- stats::setNames(lapply(file.path(root, own), parse, keep.source = FALSE), own)
  taken <- "scripts/temp_fill_validate.R"   # ts_load()'s take, spelled envir$tb_take()
  expect_true(any(grepl(taken, deparse(body(l$ts_load)), fixed = TRUE)))
  listed <- function(d) sort(grep(d, l$ttc_code_files, value = TRUE), method = "radix")
  scripts <- sort(unique(c(own, taken, unlist(lapply(ex, walk_scripts)))), method = "radix")
  expect_identical(scripts, listed("^scripts/"))
  file_of <- walk_wet_files(root)
  tk <- new.env()
  l$tb_take(file.path(root, taken), c("gsdd_year", "fill_files", "fill_load"), tk)
  used <- c(ex, lapply(file.path(root, c("scripts/temp_baseline_lib.R", "scripts/temp_flow_forms.R")), parse,
                       keep.source = FALSE))
  named <- unique(c(unlist(lapply(used, all.names)), unlist(lapply(as.list(tk), function(f) all.names(body(f))))))
  reached <- walk_wet(intersect(named, names(file_of)), file_of)
  # wet_md5_text() builds the md5 itself, so a change to it moves every md5: it needs no entry
  at <- file_of[setdiff(reached, "wet_md5_text")]
  expect_identical(sort(unique(paste0("R/", at)), method = "radix"), listed("^R/"))
})

test_that("a code file that moves while it is loaded, or while a run is going, stops it", {
  l <- local_ttc_lib()
  withr::local_dir(withr::local_tempdir())
  for (d in unique(dirname(l$ttc_code_files))) dir.create(d)
  for (f in l$ttc_code_files) writeLines(f, f)
  pre <- l$ttc_code_begin(tools::md5sum("scripts/temp_trait_candidates_lib.R"))
  md5 <- l$ttc_code_loaded(pre)
  expect_identical(l$ttc_code_same(md5), md5)
  expect_error(l$ttc_code_begin("0"), "between its hash and its source")
  cat("moved\n", file = "R/wet_segment_monthly.R", append = TRUE)
  expect_error(l$ttc_code_loaded(pre), "while it was being loaded")
  expect_error(l$ttc_code_same(md5), "while this ran")
})
