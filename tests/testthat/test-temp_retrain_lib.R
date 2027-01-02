# The retraining's shared code (#428, scripts/temp_retrain_lib.R), on made-up stations. scripts/ is
# not in the installed package, so these run from the source tree only.
local_trn_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_baseline_lib.R", "temp_baseline_loggers_rule.R", "temp_baseline_loggers_lib.R",
              "temp_retrain_rule.R", "temp_retrain_lib.R")) {
    sys.source(file.path(scripts, f), envir = e)
  }
  e
}
trn_site <- function(l, ...) {
  d <- data.frame(linear_feature_id = 1, unplaced = NA_character_, trait_status = "own", air_gap = FALSE,
                  one_value = FALSE, n_days = 365L)
  d[l$tb_traits] <- 1
  utils::modifyList(d, list(...))
}
# Twelve made-up stations in four drainage groups, their air, water and traits, as trn_predict()
# takes them: water follows air2stream from parameters the traits give.
trn_world <- function(l, n = 12) {
  set.seed(428)
  date <- seq(as.Date("2018-01-01"), as.Date("2020-12-31"), by = "day")
  doy <- as.integer(format(date, "%j"))
  x <- matrix(stats::runif(n * length(l$tb_traits)), n, dimnames = list(sprintf("m%02d", seq_len(n)), l$tb_traits))
  a1 <- 0.3 + 0.1 * x[, "elev"]
  a2 <- 0.08 + 0.02 * x[, "log_area"]
  a3 <- 0.12 + 0.02 * x[, "glacier"]
  series <- lapply(seq_len(n), function(i) {
    a <- 5 + 12 * sin(2 * pi * (doy - 105) / 365) + stats::rnorm(length(date), 0, 2)
    list(date = date, a = a, y = wet_a2s_run(a1[i], a2[i], a3[i], a) + stats::rnorm(length(date), 0, 0.3))
  })
  air <- lapply(series, function(s) {
    data.frame(date = s$date, a7 = l$trn_air_mean(s$date, s$a, 7), a30 = l$trn_air_mean(s$date, s$a, 30))
  })
  days <- do.call(rbind, lapply(seq_len(n), function(i) data.frame(at = i, date = date, t_mean_c = series[[i]]$y)))
  th <- l$tb_theta(cbind(a1 = a1, a2 = a2, a3 = a3))
  rownames(th) <- rownames(x)
  related <- matrix(FALSE, n, n)
  if (n == 12) related[1, 12] <- related[12, 1] <- TRUE
  rows <- l$trn_rows(days, air, x)
  list(x = x, group = rep(c("A", "B", "C", "D"), each = 3), related = related, theta = list(without = th, with = th),
       rows = list(without = rows, with = rows), fit_series = list(without = series, with = series),
       series = series, air = air, years = rep(list(2019L), n))
}

test_that("a site is kept from training by the first reason that applies, and by none", {
  l <- local_trn_lib()
  expect_identical(l$trn_why_out(trn_site(l)), "")
  expect_identical(l$trn_why_out(trn_site(l, linear_feature_id = NA_real_, unplaced = "a dam")), "a dam")
  expect_identical(l$trn_why_out(trn_site(l, linear_feature_id = NA_real_)), "no reach")
  expect_match(l$trn_why_out(trn_site(l, trait_status = "no_watershed")), "no watershed")
  expect_match(l$trn_why_out(trn_site(l, trait_status = "other_line")), "own line")
  expect_match(l$trn_why_out(trn_site(l, trait_status = "partial")), "95 %")
  expect_match(l$trn_why_out(trn_site(l, trait_status = NA_character_)), "trait")
  expect_match(l$trn_why_out(trn_site(l, glacier = NA_real_)), "trait")
  expect_match(l$trn_why_out(trn_site(l, one_value = TRUE)), "one value")
  expect_match(l$trn_why_out(trn_site(l, air_gap = TRUE)), "hole")
  expect_match(l$trn_why_out(trn_site(l, n_days = 364L)), "under 365")
  # two at once: the first in order
  expect_match(l$trn_why_out(trn_site(l, trait_status = "partial", n_days = 3L)), "95 %")
  # the 209 train as the frame holds them
  expect_identical(l$trn_why_out(trn_site(l, trait_status = "other_line"), held = TRUE), "")
})

test_that("a PSF station is used only where its own files leave no doubt, an assumed clock aside", {
  l <- local_trn_lib()
  id <- paste0("P", 1:7)
  rec <- data.frame(station_number = id, kept = c(400, 400, 400, 400, 400, 0, NA),
                    clock_doubt = c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE), clock = "UTC-7, assumed")
  pl <- data.frame(station_number = rev(id), placed = rev(c(TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE)),
                   doubt = rev(c(NA, NA, NA, NA, "a far larger stream as near", NA, NA)))
  ch <- data.frame(station_number = id[c(1, 3, 4, 5)],
                   choice = c("new place", "repeat of ours", "new place", "new place"))
  u <- l$trn_psf_usable(rec, pl, ch)
  expect_identical(as.character(u), "P1")
  expect_identical(as.integer(attr(u, "dropped")), c(2L, 1L, 1L, 1L, 1L))
})

test_that("a filled day never replaces our own", {
  l <- local_trn_lib()
  own <- data.frame(station_number = "a", date = as.Date("2020-01-01") + 0:2, t_mean_c = 1:3)
  add <- data.frame(station_number = "a", date = as.Date("2020-01-04"), t_mean_c = 9)
  expect_identical(nrow(l$trn_fill(own, add)), 4L)
  expect_error(l$trn_fill(own, transform(add, date = as.Date("2020-01-03"))), "our own record")
  expect_error(l$trn_fill(own, rbind(add, add)), "twice")
})

test_that("a site's group is hidden with it, and its connected sites too where the pool says so", {
  l <- local_trn_lib()
  g <- c("A", "A", "B", "B", "C")
  r <- matrix(FALSE, 5, 5)
  r[1, 5] <- r[5, 1] <- TRUE
  expect_identical(l$trn_hidden(1, g, r, "blocked"), 1:2)
  expect_identical(l$trn_hidden(1, g, r, "leakfree"), c(1L, 2L, 5L))
  s <- l$trn_sets(c(1, 2, 3), g, r)
  # {1,2} serves 1 and 2 blocked and 2 leak-free; {1,2,5} site 1 leak-free; {3,4} site 3 both ways
  expect_length(s, 3)
  expect_identical(sum(vapply(s, function(k) nrow(k$cases), 1L)), 6L)
  for (k in s) for (i in k$cases$i) expect_true(i %in% k$hidden)
})

test_that("a held file is refused when it is another, absent or not the rule's", {
  l <- local_trn_lib()
  f <- file.path(withr::local_tempdir(), "records.csv")
  expect_error(l$trn_held(f), "absent")
  writeLines("x", f)
  expect_error(l$trn_held(f), "not the file")
  expect_identical(l$trn_held(f, stats::setNames(unname(tools::md5sum(f)), "records.csv")), f)
  expect_error(l$trn_held(sub("records", "other", f)), "not one of the rule's inputs")
})

test_that("the fit and the calendar are wet_fill_prepare()'s", {
  l <- local_trn_lib()
  z <- trn_world(l, 3)$series[[1]]
  w <- data.frame(station_number = "q", date = z$date, t_mean_c = z$y)[-(100:120), ]
  a <- data.frame(id = "q", date = z$date, variable = "tmean", value = z$a)
  p <- wet_fill_prepare(w, a, NULL, NULL, NULL, 365, 0.1^2)
  k <- l$trn_calendar(w, a, "q")
  expect_identical(k$series, p$series$q[c("date", "a", "y")])
  expect_identical(k$n, p$n_obs[["q"]])
  f <- l$trn_fit(k$series)
  expect_identical(f[1:3], p$open$q$par)
  expect_identical(f[["rmse"]], p$open$q$rmse)
  expect_identical(l$trn_calendar(w[0, ], a, "q")$n, 0L)
  other <- utils::modifyList(k$series, list(y = k$series$y + 1))
  expect_false(identical(l$trn_fit_key(k$series, "c"), l$trn_fit_key(other, "c")))
})

test_that("both models predict a hidden site, and the leak check sees a neighbour left in", {
  testthat::skip_if_not_installed("mgcv")
  l <- local_trn_lib()
  # the made-up world has few stations: fewer traits and bends, so both models can be fitted
  l$tb_traits <- c("elev", "log_area", "glacier")
  l$trn_formula <- t_mean_c ~ te(a7, doy, k = c(4, 4)) + s(a30, k = 4) + elev + log_area + s(site, bs = "re") +
    s(site, a7, bs = "re")
  for (f in c("trn_bam_fit", "trn_predict")) environment(l[[f]]) <- l
  z <- trn_world(l)
  sets <- l$trn_sets(1L, z$group, z$related)
  k <- sets[[which(vapply(sets, function(s) "leakfree" %in% s$cases$pool, NA))]]
  expect_identical(k$hidden, c(1L, 2L, 3L, 12L))
  p <- suppressWarnings(l$trn_predict(z, k$hidden, k$cases, "with"))[["1"]]
  s <- z$series[[1]]
  on <- l$trn_season(s$date, 2019)
  for (m in c("air2stream", "simple")) expect_lt(sqrt(mean((p[[m]][on] - s$y[on])^2)), 2)
  expect_true(all(is.na(p$simple[!on])))
  moves <- function(hidden, move) {
    v <- suppressWarnings(l$trn_moves(z, hidden, k$cases, "with", move))
    stats::setNames(v$moved, v$model)
  }
  # the hidden sites' own days change nothing; a training site's change both; a neighbour left in is seen
  expect_identical(moves(k$hidden, k$hidden), c(air2stream = FALSE, simple = FALSE))
  expect_identical(moves(k$hidden, 5L), c(air2stream = TRUE, simple = TRUE))
  expect_identical(moves(setdiff(k$hidden, 12L), k$hidden), c(air2stream = TRUE, simple = TRUE))
})

test_that("a set is scored for each case, run and season, and a site's score is over its seasons", {
  testthat::skip_if_not_installed("gsdd")
  l <- local_trn_lib()
  l$tb_traits <- c("elev", "log_area", "glacier")
  z <- trn_world(l)
  z$gsdd_year <- function(date, value, year) sum(value[format(date, "%Y") == year])
  z$years[[2]] <- 2019:2020
  z$observed <- lapply(1:12, function(i) l$tb_gsdd_observed(z$series[[i]], z$years[[i]], z$gsdd_year))
  k <- l$trn_sets(1:2, z$group, z$related)
  k <- k[[which(vapply(k, function(s) nrow(s$cases), 1L) == 3L)]]
  environment(l$trn_job) <- l
  sc <- l$trn_job(z, k, "without", "air2stream")
  expect_identical(nrow(sc), (1L + 2L + 2L) * 3L)
  expect_setequal(sc$run, c("air2stream", "mean", "donor"))
  m <- l$trn_site_mae(sc)
  one <- sc[sc$at == 2 & sc$run == "mean" & sc$pool == "blocked", ]
  expect_equal(m$mae[m$at == 2 & m$run == "mean" & m$pool == "blocked"], mean(abs(one$gsdd - one$gsdd_obs)))
})

test_that("the leak check draws creeks and rivers hidden with a neighbour, and a planted one", {
  l <- local_trn_lib()
  z <- trn_world(l)
  s <- data.frame(test = TRUE, trains_without = rep(c(TRUE, TRUE, FALSE), 4), class = rep(c("creek", "river"), 6))
  k <- l$trn_leak_cases(s, z)
  expect_length(k, 4 * 2 * 2)
  for (j in k) {
    expect_true(j$cases$i %in% j$hidden && j$neighbour %in% j$hidden && j$neighbour != j$cases$i)
    expect_false(j$trainer %in% j$hidden)
  }
  i <- unique(vapply(k, function(j) j$cases$i, 1L))
  expect_identical(as.integer(table(s$class[i], s$trains_without[i])), rep(1L, 4))
  for (j in k) expect_true(all(s$trains_without[c(j$neighbour, j$trainer)]))
})

test_that("the simpler model's rows are the rule's days with their air and traits", {
  l <- local_trn_lib()
  z <- trn_world(l, 3)
  r <- z$rows$with
  expect_setequal(unique(r$at), 1:3)
  expect_false(anyNA(r))
  i <- which(r$at == 2)[7]
  a <- z$air[[2]]
  k <- which(a$a7 == r$a7[i])
  expect_length(k, 1)
  expect_true(l$trn_bam_days(a$date[k]))
  expect_identical(r$doy[i], as.integer(format(a$date[k], "%j")))
  expect_identical(r$a30[i], a$a30[k])
  expect_identical(r$elev[i], unname(z$x[2, "elev"]))
})

test_that("an interval resamples whole drainage groups, and small classes are not printed apart", {
  l <- local_trn_lib()
  expect_equal(l$trn_boot(rep(3, 6), rep(c("a", "b", "c"), 2), n = 50), c(3, 3))
  # two groups, one of value 0 and one of 10: a resample is 0, 5 or 10
  b <- l$trn_boot(c(0, 0, 10, 10), c("a", "a", "b", "b"), n = 400)
  expect_equal(b, c(0, 10))
  expect_error(l$trn_boot(1:3, rep("a", 3)), "2 drainage groups")
  expect_identical(l$trn_few(c(0, 4, 5, 1234)), c("0", "<5", "5", "1,234"))
})

test_that("trn_code_files is what the scripts and the lib load and reach", {
  testthat::skip_if_not_installed("codetools")
  l <- local_trn_lib()
  root <- testthat::test_path("..", "..")
  own <- c("scripts/temp_retrain_lib.R", "scripts/temp_retrain_inputs.R", "scripts/temp_retrain_rule.R")
  expect_setequal(setdiff(walk_scripts(parse(file.path(root, "scripts/temp_retrain.R"), keep.source = FALSE)),
                          l$trn_code_files), character())
  ex <- stats::setNames(lapply(file.path(root, own), parse, keep.source = FALSE), own)
  # trn_load()'s takes are spelled envir$tb_take(), which the walk does not follow: read from its body
  body <- paste(deparse(body(l$trn_load)), collapse = "")
  taken <- c("scripts/temp_fill_validate.R", "scripts/temp_baseline_traits.R", "scripts/pcic_routed_lib.R")
  for (f in taken) expect_true(grepl(f, body, fixed = TRUE), info = f)
  listed <- function(d) sort(grep(d, l$trn_code_files, value = TRUE), method = "radix")
  expect_identical(sort(unique(c(own, taken, unlist(lapply(ex, walk_scripts)))), method = "radix"), listed("^scripts/"))
  # the package: every wet object these name or call through the baseline's libs, and what those reach
  file_of <- walk_wet_files(root)
  tk <- new.env()
  l$tb_take(file.path(root, taken[1]), c("truth_years", "gsdd_year", "fill_files"), tk)
  # wet_catalog() reaches the other trees' files by the addresses it can open
  calls <- c("tb_predict", "tb_run", "tb_frame_read", "tb_frame_key", "tbl_related")
  named <- unique(c(unlist(lapply(ex, all.names)), unlist(lapply(as.list(tk), function(f) all.names(body(f)))),
                    unlist(lapply(calls, function(f) all.names(body(l[[f]]))))))
  reached <- walk_wet(intersect(named, names(file_of)), file_of)
  at <- file_of[setdiff(reached, "wet_md5_text")]
  expect_identical(sort(unique(paste0("R/", at)), method = "radix"), listed("^R/"))
})
