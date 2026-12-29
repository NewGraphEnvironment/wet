# The seasonal form's shared code (#331, scripts/temp_seasonal_lib.R). scripts/ is not in the
# installed package, so these run from the source tree only.
local_ts_lib <- function(compile = FALSE) {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  if (compile) testthat::skip_if_not_installed("Rcpp")
  e <- new.env()
  for (f in c("temp_baseline_lib.R", "temp_flow_forms.R", "temp_seasonal_rule.R", "temp_seasonal_lib.R")) {
    sys.source(file.path(scripts, f), envir = e)
  }
  if (compile) e$tf_forms_compile(e)
  e
}
ts_calendar <- function(n = 900) {
  date <- as.Date("2015-01-01") + seq_len(n) - 1
  set.seed(1)
  data.frame(date = date, a = 5 + 12 * sin(2 * pi * (as.numeric(format(date, "%j")) - 105) / 365) + rnorm(n, 0, 2))
}

test_that("five parameters go to theta and back to the same run", {
  l <- local_ts_lib(compile = TRUE)
  z <- ts_calendar()
  p <- rbind(up = c(0.4, 0.09, 0.12, 0, 0, 0.3, 0.6, 0), down = c(0.4, 0.09, 0.12, 0, 0, -0.3, 0.6, 0),
             late = c(0.2, 0.05, 0.08, 0, 0, 0.1, 3.9, 0), flat = c(0.4, 0.09, 0.12, 0, 0, 0, 0.6, 0))
  colnames(p) <- paste0("a", 1:8)
  th <- l$ts_theta(p)
  expect_identical(colnames(th), l$ts_theta_names)
  back <- l$ts_theta_inv(th)
  for (k in rownames(p)) {
    a <- l$tf_run("a2s_5", unname(p[k, ]), z$a, NULL, z$date)
    expect_equal(l$tf_run("a2s_5", unname(back[k, ]), z$a, NULL, z$date), a, tolerance = 1e-10)
    expect_equal(l$ts_run("a2s_5", th[k, , drop = FALSE], z), a, tolerance = 1e-10)
  }
  # the seasonal term is in the run: up and down differ, by about twice the swing over a year
  s <- lapply(c("up", "down"), function(k) l$tf_run("a2s_5", unname(p[k, ]), z$a, NULL, z$date))
  expect_gt(max(abs(s[[1]] - s[[2]])), 2)
  expect_error(l$ts_theta_inv(th[, 5:1]), "in that order")
  bad <- p
  bad[1, "a6"] <- NA
  expect_error(l$ts_theta(bad), "finite")
})

test_that("a zero seasonal term is the three-parameter run", {
  l <- local_ts_lib(compile = TRUE)
  z <- ts_calendar()
  th3 <- l$tb_theta(cbind(a1 = 0.4, a2 = 0.09, a3 = 0.12))
  th5 <- cbind(th3, swing_cos = 0, swing_sin = 0)
  expect_equal(l$ts_run("a2s_5", th5, z), l$ts_run("a2s_3", th3, z), tolerance = 1e-12)
})

test_that("the statistic is read by set on the station-years the four runs have, and other runs never shrink it", {
  l <- local_ts_lib()
  truth <- data.frame(station_number = c("A", "A", "B", "C"), year = c(1, 2, 1, 1))
  set <- c(A = "glacier", B = "rest", C = "rest")
  err <- c("a2s_3 blocked regression" = 30, "a2s_5 blocked regression" = 10, "a2s_3 leakfree regression" = 40,
           "a2s_5 leakfree regression" = 25, "a2s_5 own" = 5)
  sc <- do.call(rbind, lapply(names(err), function(w) {
    data.frame(truth, run = w, gsdd = 1000 + err[[w]], gsdd_obs = 1000)
  }))
  s <- l$ts_statistic(sc, set, truth)
  expect_identical(s$years$truth, c(2L, 2L))
  expect_identical(s$years$left_out, c(0L, 0L))
  v <- l$ts_verdict_of(s)
  expect_equal(v$gain["glacier", ], c(blocked = 20, leakfree = 15))
  expect_true(v$taken[["glacier"]])
  # a run printed beside loses a year: still read, and counted
  own <- sc
  own$gsdd[own$run == "a2s_5 own" & own$station_number == "B"] <- NA
  s <- l$ts_statistic(own, set, truth)
  expect_length(s$paired, 4)
  expect_identical(s$short[["a2s_5 own"]], 1L)
  expect_true(is.na(s$by_station["B", "a2s_5 own"]))
  # a run the rule reads loses one: left out of every run, and counted in its set
  own$gsdd[own$run == "a2s_5 blocked regression" & own$station_number == "A" & own$year == 2] <- NA
  s <- l$ts_statistic(own, set, truth)
  expect_identical(s$years$left_out, c(1L, 0L))
  expect_identical(l$ts_verdict_of(s)$outcome[["glacier"]], "no verdict")
  expect_error(l$ts_statistic(sc, set, truth[-1, ]), "not on the truth")
})

test_that("the interval is one draw per seed, brackets the mean and refuses a missing gain", {
  l <- local_ts_lib()
  g <- cbind(blocked = c(5, 10, 15, 20, 0), leakfree = c(1, 2, 3, 4, 5))
  a <- l$ts_boot(g, 500)
  expect_identical(a, l$ts_boot(g, 500))
  expect_true(all(a[, 1] < colMeans(g) & a[, 2] > colMeans(g)))
  expect_error(l$ts_boot(rbind(g, NA)), "no missing gain")
})

test_that("ts_code_files is what the two scripts and the lib load and reach", {
  testthat::skip_if_not_installed("codetools")
  l <- local_ts_lib()
  root <- testthat::test_path("..", "..")
  own <- c("scripts/temp_seasonal.R", "scripts/temp_seasonal_recover.R", "scripts/temp_seasonal_lib.R",
           "scripts/temp_seasonal_rule.R")
  ex <- stats::setNames(lapply(file.path(root, own), parse, keep.source = FALSE), own)
  # ts_load()'s take is spelled envir$tb_take(), which the walk does not follow: read from its body
  taken <- "scripts/temp_fill_validate.R"
  expect_true(any(grepl(taken, deparse(body(l$ts_load)), fixed = TRUE)))
  scripts <- function(ex) sort(unique(c(names(ex), taken, unlist(lapply(ex, walk_scripts)))), method = "radix")
  listed <- function(d) sort(grep(d, l$ts_code_files, value = TRUE), method = "radix")
  expect_identical(scripts(ex), listed("^scripts/"))
  planted <- ex
  planted[[1]] <- c(planted[[1]], parse(text = 'source("scripts/temp_flow_lib.R")'))
  expect_identical(setdiff(scripts(planted), listed("^scripts/")), "scripts/temp_flow_lib.R")
  # the package: every wet object these, the baseline's lib and the forms name, and what those reach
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
  l <- local_ts_lib()
  withr::local_dir(withr::local_tempdir())
  for (d in unique(dirname(l$ts_code_files))) dir.create(d)
  for (f in l$ts_code_files) writeLines(f, f)
  pre <- l$ts_code_begin(tools::md5sum("scripts/temp_seasonal_lib.R"))
  md5 <- l$ts_code_loaded(pre)
  expect_identical(l$ts_code_same(md5), md5)
  expect_error(l$ts_code_begin("0"), "between its hash and its source")
  cat("moved\n", file = "R/wet_temp_fill.R", append = TRUE)
  expect_error(l$ts_code_loaded(pre), "while it was being loaded")
  expect_error(l$ts_code_same(md5), "while this ran")
})

test_that("recovery first refuses a missing, uncommitted, other-frame, other-code or failing report", {
  l <- local_ts_lib()
  f <- withr::local_tempfile(fileext = ".txt")
  expect_error(l$ts_recovery_first("k", "c", f), "is missing")
  good <- c("frame: k", "code: c", "Recovery: PASS")
  writeLines(good, f)
  expect_error(l$ts_recovery_first("k", "c", f), "not committed")
  l$tb_committed <- function(f) TRUE
  expect_true(l$ts_recovery_first("k", "c", f))
  expect_error(l$ts_recovery_first("other", "c", f), "another frame")
  expect_error(l$ts_recovery_first("k", "other", f), "changed since the recovery")
  writeLines(sub("PASS", "FAIL", good), f)
  expect_error(l$ts_recovery_first("k", "c", f), "did not pass")
})
