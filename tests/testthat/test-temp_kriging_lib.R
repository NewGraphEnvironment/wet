# The kriging's shared code (#223, scripts/temp_kriging_lib.R). scripts/ is not in the installed
# package, so these run from the source tree only.
local_tkg_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_kriging_network_lib.R", "temp_baseline_lib.R", "temp_baseline_rule.R", "temp_kriging_rule.R",
              "temp_kriging_lib.R")) {
    sys.source(file.path(scripts, f), envir = e)
  }
  e
}
# SSN2's bundled network: 45 sites on 2 networks, with its stream distances in the sites' order
local_middle_fork <- function(env = parent.frame()) {
  testthat::skip_if_not_installed("SSN2")
  dir <- withr::local_tempdir(.local_envir = env)
  file.copy(system.file("lsndata", "MiddleFork04.ssn", package = "SSN2"), dir, recursive = TRUE)
  ssn <- SSN2::ssn_import(file.path(dir, "MiddleFork04.ssn"), overwrite = TRUE)
  SSN2::ssn_create_distmat(ssn, overwrite = TRUE)
  pid <- as.numeric(SSN2::ssn_get_netgeom(ssn$obs, "pid", reformat = TRUE)$pid)
  one <- matrix(NA_real_, length(pid), length(pid))
  for (m in SSN2::ssn_get_stream_distmat(ssn)) {
    one[match(as.numeric(rownames(m)), pid), match(as.numeric(colnames(m)), pid)] <- m
  }
  o <- sf::st_drop_geometry(ssn$obs)
  list(ssn = ssn, dist = one + t(one), y = o$Summer_mn, x = as.matrix(o[c("ELEV_DEM", "AREAWTMAP")]), net = o$netID)
}

test_that("with no network part the kriging is lm(), in the order asked", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  test <- c(30L, 2L, 11L)
  train <- !seq_along(m$y) %in% c(test, 20L)
  p <- l$tkg_predict(m$ssn, m$y, m$x, train, test, network = FALSE)
  d <- data.frame(y = m$y, m$x)
  f <- stats::lm(y ~ ELEV_DEM + AREAWTMAP, d[train, ])
  w <- stats::predict(f, d[test, ], se.fit = TRUE)
  expect_equal(p$mean, unname(w$fit), tolerance = 1e-8)
  # the nugget is found by search, so the spread is lm()'s only to the search's tolerance
  expect_equal(p$sd, unname(sqrt(w$se.fit^2 + w$residual.scale^2)), tolerance = 1e-4)
  expect_identical(p$df, Inf)
  expect_false(p$fit$boundary)
  # a trait with no spread in the training rows is left out
  flat <- cbind(m$x, flat = ifelse(train, 1, 5))
  expect_equal(l$tkg_predict(m$ssn, m$y, flat, train, test, network = FALSE)$mean, p$mean, tolerance = 1e-10)
  # the held-out values are never read
  y2 <- replace(m$y, !train, NA)
  expect_identical(l$tkg_predict(m$ssn, y2, m$x, train, test, network = FALSE)$mean, p$mean)
  expect_error(l$tkg_predict(m$ssn, m$y, m$x, train, c(test, 1L), network = FALSE), "is a training row")
  expect_error(l$tkg_predict(m$ssn, m$y, m$x, train, test), "stream distances")
})

test_that("a network with no training site, and one of a single site, are predicted", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  small <- as.numeric(names(which.min(table(m$net))))
  test <- which(m$net == small)
  p <- l$tkg_predict(m$ssn, m$y, m$x, m$net != small, test, dist = m$dist)
  expect_length(p$mean, length(test))
  expect_true(all(is.finite(p$mean) & p$sd > 0))
  # cut the small network to its first site
  keep <- m$net != small | seq_along(m$net) == test[1]
  cut <- m$ssn
  cut$obs <- cut$obs[keep, ]
  dir <- withr::local_tempdir()
  SSN2::ssn_write(cut, file.path(dir, "cut.ssn"))
  cut <- SSN2::ssn_import(file.path(dir, "cut.ssn"), overwrite = TRUE)
  SSN2::ssn_create_distmat(cut, overwrite = TRUE)
  k <- match(m$ssn$obs$pid[keep], cut$obs$pid)
  cut$obs <- cut$obs[k, ]
  alone <- which(which(keep) == test[1])
  q <- l$tkg_predict(cut, m$y[keep], m$x[keep, ], seq_len(sum(keep)) != alone, alone, dist = m$dist[keep, keep])
  # nothing on its network, so it is predicted as from the big network alone
  expect_equal(q$mean, p$mean[1], tolerance = 1e-4)
})

test_that("the network's SSN object comes back in the stations' order, and is refused when its layer is another's", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  ssn <- m$ssn
  ssn$obs$station_number <- sprintf("s%02d", seq_len(nrow(ssn$obs)))
  dir <- withr::local_tempdir()
  SSN2::ssn_write(ssn, file.path(dir, "a.ssn"), copy_dist = TRUE)
  ids <- rev(ssn$obs$station_number)
  k <- rev(seq_along(ids))
  net <- list(ssn = file.path(dir, "a.ssn"), total = m$dist[k, k],
              stations = data.frame(station_number = ids, network = as.integer(m$net[k])))
  expect_identical(l$tkg_ssn(net)$obs$station_number, ids)
  other <- net
  other$stations$network <- 3L - net$stations$network   # the two networks' numbers change places
  expect_error(l$tkg_ssn(other), "other distances")
  # two stations of one network change places in the station layer; the matrices stay as they were
  i <- which(m$net == m$net[1])[1:2]
  ssn$obs$station_number[i] <- ssn$obs$station_number[rev(i)]
  SSN2::ssn_write(ssn, file.path(dir, "b.ssn"), copy_dist = TRUE)
  net$ssn <- file.path(dir, "b.ssn")
  expect_error(l$tkg_ssn(net), "other distances")
})

test_that("the covariance written by hand is SSN2's", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  ssn <- m$ssn
  ssn$obs$y <- m$y
  f <- SSN2::ssn_lm(y ~ 1, ssn, taildown_type = "exponential", nugget_type = "nugget")
  td <- stats::coef(f, type = "taildown")
  ng <- stats::coef(f, type = "nugget")[["nugget"]]
  expect_gt(ng, 1e-3 * td[["de"]])   # clear of the floor SSN2 sets on the diagonal
  v <- as.matrix(SSN2::covmatrix(f))
  expect_equal(unname(l$tkg_cov_td(m$dist, td[["de"]], td[["range"]], ng)), unname(v), tolerance = 1e-8)
  expect_true(any(v == 0))
  g <- l$tkg_factor(m$dist, 5000)
  expect_equal(g %*% t(g), l$tkg_cov_td(m$dist, 1, 5000, 0), tolerance = 1e-12, ignore_attr = TRUE)
})

# a toy frame: 24 stations in 6 folds, stations 1 and 7, and 2 and 3, on one stream
toy_frame <- function() {
  set.seed(3)
  n <- 24
  id <- sprintf("s%02d", seq_len(n))
  x <- matrix(stats::rnorm(n * 3), n, 3, dimnames = list(id, c("a", "b", "c")))
  th <- matrix(stats::rnorm(n * 3), n, 3, dimnames = list(id, c("eq0", "eq1", "rate")))
  up <- matrix(FALSE, n, n, dimnames = list(id, id))
  up[1, 7] <- up[2, 3] <- TRUE
  list(x = x, th = th, fold = rep(letters[1:6], each = 4), up = up, related = up | t(up), area = 1 + seq_len(n))
}

test_that("the held-out sets are tb_cv()'s, with and without the reuse of the blocked fits", {
  l <- local_tkg_lib()
  d <- toy_frame()
  for (pool in c("blocked", "leakfree")) {
    want <- l$tb_cv(d$x, d$th, d$fold, d$related, pool, "regression")$regression
    got <- l$tkg_cv(l$tkg_regression, d$x, d$th, d$fold, d$related, pool)
    expect_identical(got[c("mean", "sd", "df")], want[c("mean", "sd", "df")])
  }
  b <- l$tkg_cv(l$tkg_regression, d$x, d$th, d$fold, d$related, "blocked")
  r <- l$tkg_cv(l$tkg_regression, d$x, d$th, d$fold, d$related, "leakfree", blocked = b)
  expect_identical(which(!r$reused), c(1L, 7L))   # 2 and 3 are related inside one fold
  expect_equal(r[c("mean", "sd", "df")], got[c("mean", "sd", "df")], tolerance = 1e-12)
  bad <- d$related
  bad[1, 2] <- NA
  expect_error(l$tkg_cv(l$tkg_regression, d$x, d$th, d$fold, bad, "leakfree"), "complete")
})

test_that("the best of the four starts is kept, and a fit with none stops the run or falls back and is counted", {
  l <- local_tkg_lib()
  d <- toy_frame()
  testthat::skip_if_not_installed("SSN2")
  ssn <- list(obs = data.frame(id = seq_len(24)))
  dist <- matrix(1, 24, 24)
  # each start's log-likelihood by its range, SSN2's own first; NA errors, and `stops_short` does not converge
  own <- 1
  ll <- c("3000" = 2, "10000" = 7, "1e+05" = 3)
  stops_short <- character()
  seen <- list()
  # nolint next: object_name_linter. SSN2's own argument name
  testthat::local_mocked_bindings(.package = "SSN2", ssn_lm = function(formula, ssn.object, taildown_type,
                                                                       taildown_initial = NULL, ...) {
    net <- taildown_type == "exponential"
    s <- if (is.null(taildown_initial)) "own" else as.character(taildown_initial$initial[["range"]])
    v <- if (s == "own") own else ll[[s]]
    seen[[length(seen) + 1L]] <<- s
    if (net && is.na(v)) stop("no optimum")
    structure(list(missing_index = which(is.na(ssn.object$obs$tkg_y)), v = if (net) v else 0,
                   optim = list(convergence = if (net && s %in% stops_short) 1L else 0L)), class = "tkg_mock")
  })
  registerS3method("predict", "tkg_mock", function(object, ...) {
    v <- object$missing_index + 100 * object$v
    list(fit = v, se.fit = rep(1, length(v)))
  }, envir = asNamespace("stats"))
  registerS3method("coef", "tkg_mock", function(object, type, ...) {
    if (type == "nugget") c(nugget = 1) else c(de = 1, range = 0.5)
  }, envir = asNamespace("stats"))
  registerS3method("logLik", "tkg_mock", function(object, ...) object$v, envir = asNamespace("stats"))
  train <- d$fold != "b"
  go <- function() l$tkg_predict(ssn, d$th[, 1], d$x, train, 5:8, dist = dist)
  p <- go()
  expect_identical(unlist(seen), c("own", "3000", "10000", "1e+05"))
  expect_identical(p$mean, 700 + c(5, 6, 7, 8))
  expect_identical(p$fit[c("starts", "short")], data.frame(starts = 4L, short = 6))
  # a start that errors, or whose search stops short, is passed over, however high it reads
  ll[["3000"]] <- NA
  stops_short <- "10000"
  p <- go()
  expect_identical(p$mean, 300 + c(5, 6, 7, 8))
  expect_identical(p$fit$starts, 2L)
  own <- NA
  expect_identical(go()$fit$short, Inf)
  ll[] <- NA
  expect_error(go(), "no optimum", class = "tkg_fit_failed")
  expect_error(l$tkg_krige(ssn, dist)(d$x, d$th, train, 5:8), "eq0 held out at s05, s06, s07, s08.*no optimum")
  r <- l$tkg_krige(ssn, dist, fallback = TRUE)(d$x, d$th, train, 5:8)
  expect_true(all(r$fits$failed))
  expect_identical(r$mean[, 1], c(5, 6, 7, 8))
})

test_that("the kept fit is the best SSN2 gives from the four starts", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  p <- l$tkg_predict(m$ssn, m$y, m$x, rep(TRUE, 45), integer(0), dist = m$dist)
  ssn <- m$ssn
  ssn$obs$y <- m$y
  z <- scale(m$x)
  ssn$obs$a <- z[, 1]
  ssn$obs$b <- z[, 2]
  own <- SSN2::ssn_lm(y ~ a + b, ssn, taildown_type = "exponential", nugget_type = "nugget")
  # the restricted likelihood at the kept covariance, given as known, is the one reported
  at <- SSN2::ssn_lm(y ~ a + b, ssn, nugget_type = "nugget",
                     taildown_initial = SSN2::taildown_initial("exponential", p$fit$sill, p$fit$range, known = "given"),
                     nugget_initial = SSN2::nugget_initial("nugget", p$fit$nugget, known = "given"))
  expect_equal(as.numeric(stats::logLik(at)) - as.numeric(stats::logLik(own)), p$fit$short, tolerance = 1e-6)
  expect_gte(p$fit$short, 0)
  expect_length(p$mean, 0)
})

test_that("each truth draws the network part it says, and an independent copy beside it", {
  l <- local_tkg_lib()
  d <- toy_frame()
  known <- l$tkg_known(d$x, d$th, l$tkg_share, 1)
  zx <- scale(d$x)
  expect_equal(unname(apply(zx %*% known$beta, 2, stats::sd)^2 / known$sd_tot^2), rep(0.5, 3))
  dist <- as.matrix(stats::dist(seq_len(24))) * 1000
  dist[1:12, 13:24] <- dist[13:24, 1:12] <- NA
  f <- l$tkg_factor(dist, 2000)
  set.seed(9)
  a <- l$tkg_simulate("A", d$x, d$up, d$area, known, f)
  set.seed(9)
  base <- l$tb_simulate(d$x, d$up, d$area, known$b0, known$beta, known$sd_net, known$sd_noise)
  expect_identical(a[names(base)], base)
  draws <- lapply(l$tkg_truths, function(t) {
    set.seed(5)
    replicate(4000, {
      s <- l$tkg_simulate(t, d$x, d$up, d$area, known, f)
      c(own = (s$theta - s$fixed)[1:2, 1], alt = (s$alt - s$fixed)[1:2, 1])
    })
  })
  names(draws) <- l$tkg_truths
  v <- known$sd_tot[[1]]^2
  for (t in l$tkg_truths) {
    s <- stats::cov(t(draws[[t]]))
    expect_equal(unname(diag(s)), rep(0.5 * v, 4), tolerance = 0.08)
    # stations 1 and 2 are not on one stream but are 1 km apart: only B ties them
    expect_lt(abs(s[1, 2] / v - if (t == "B") 0.25 * exp(-0.5) else 0), 0.03)
    expect_lt(abs(s[3, 4]) / v, 0.02)
  }
})

test_that("a set's rows are the statistics of its held-out predictions", {
  l <- local_tkg_lib()
  d <- toy_frame()
  known <- l$tkg_known(d$x, d$th, l$tkg_share, 1)
  set.seed(2)
  sim <- l$tkg_simulate("A", d$x, d$up, d$area, known, NULL)
  leaky <- c(1L, 7L)
  got <- l$tkg_set(sim, d$x, d$fold, list(blocked = NULL, leakfree = d$related, "removes upstream only" = d$up), leaky,
                   l$tkg_regression)
  expect_identical(unique(got$rows$pool), c("blocked", "leakfree", "removes upstream only"))
  reg <- got$rows[got$rows$candidate == "regression", names(got$rows) != "candidate"]
  expect_equal(reg, got$rows[got$rows$candidate == "kriging", names(got$rows) != "candidate"], ignore_attr = TRUE)
  m <- l$tb_cv(d$x, sim$theta, d$fold, d$related, "leakfree", "regression")$regression$mean
  w <- got$rows[got$rows$pool == "leakfree" & got$rows$candidate == "kriging", ]
  expect_equal(w$sq, unname(colMeans((m - sim$theta)^2)))
  expect_equal(w$leak, unname(colMeans(((m - sim$theta)^2 - (m - sim$alt)^2)[leaky, ])))
  expect_null(got$fits)
  expect_true(all(is.na(got$rows[c("expected", "expected_max")])))
})

test_that("the leak expected from a fit's weights is the simulated one's mean, 0 where the pool is leak-free", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  n <- length(m$y)
  rownames(m$x) <- names(m$y) <- sprintf("s%02d", seq_len(n))
  fold <- rep(1:5, length.out = n)
  # the network part is shared by pairs of stations, each beside the next, in different folds
  pair <- (seq_len(n) + 1) %/% 2
  up <- outer(pair, pair, "==") & row(diag(n)) > col(diag(n))
  related <- up | t(up)
  leaky <- which(rowSums(related) > 0)
  share <- (related + diag(n) * 2) / 2
  cov <- list(a = 4 * share, b = share)
  th <- cbind(a = m$y, b = m$y^2 / 10)
  rownames(th) <- rownames(m$x)
  krige <- l$tkg_krige(m$ssn, m$dist)
  b <- l$tkg_cv(krige, m$x, th, fold, related, "blocked")
  f <- l$tkg_cv(krige, m$x, th, fold, related, "leakfree", b)
  h <- l$tkg_cv(krige, m$x, th, fold, up, "leakfree", b)
  ex <- function(cv, pairs, pool) l$tkg_leak_expected(cv, b, m$x, th, fold, pairs, pool, m$dist, cov, leaky)
  expect_identical(max(abs(ex(f, related, "leakfree"))), 0)
  # one fit here has a nugget SSN2 raises to its least, which the weights must follow
  expect_true(any(b$fits$nugget < 1e-4 * b$fits$sill))
  got <- ex(b, related, "blocked")
  expect_gt(min(abs(got)), 0)
  # one direction removed: 0 at the stations whose partner is upstream, the blocked fit's elsewhere
  one <- ex(h, up, "leakfree")
  has_up <- rowSums(up)[leaky] > 0
  expect_identical(max(abs(one[has_up, ])), 0)
  expect_identical(one[!has_up, ], got[!has_up, ])
  # against draws: the weights held, the network parts and their replacements drawn
  w <- t(vapply(leaky, function(i) {
    fit <- b$fits[b$fits$first == match(fold[i], fold) & b$fits$theta == "a", ]
    l$tkg_weights(fit, m$dist, m$x, fold != fold[i], i)
  }, numeric(n)))
  set.seed(9)
  k <- 40000
  u <- t(chol(cov$a)) %*% matrix(stats::rnorm(n * k), n)
  p <- w %*% u
  d <- (p - u[leaky, ])^2 - (p - 2 * matrix(stats::rnorm(length(leaky) * k), length(leaky)))^2
  z <- (rowMeans(d) - got[, "a"]) / (apply(d, 1, stats::sd) / sqrt(k))
  expect_lt(max(abs(z)), 4.5)
  # weights that are not the fit's stop it
  b$mean[leaky[1], "a"] <- b$mean[leaky[1], "a"] + 0.01
  expect_error(ex(b, related, "blocked"), "do not give the prediction of a")
})

test_that("a kriging is blind to theta outside its training set, and one that is not is caught", {
  l <- local_tkg_lib()
  m <- local_middle_fork()
  th <- cbind(a = m$y, b = m$y^2 / 10)
  train <- rep(1:5, length.out = 45) != 2
  krige <- l$tkg_krige(m$ssn, m$dist)
  expect_true(l$tkg_blind(krige, m$x, th, train, c(2, 7)))
  # a covariance fitted with the held-out stations' theta, its weights still on the training set alone
  peeks <- function(x, th, train, test) {
    fit <- l$tkg_predict(m$ssn, th[, "a"], x, rep(TRUE, 45), integer(0), dist = m$dist)$fit
    list(mean = vapply(test, function(i) sum(l$tkg_weights(fit, m$dist, x, train, i)[train] * th[train, "a"]), 0))
  }
  expect_false(l$tkg_blind(peeks, m$x, th, train, c(2, 7)))
  apart <- function(x, th, train, test) list(mean = diff(th[!train, "a"])[1:2])
  expect_false(l$tkg_blind(apart, m$x, th, train, c(2, 7)))
})

test_that("tkg_code_files is what the two scripts and the lib load and reach", {
  testthat::skip_if_not_installed("codetools")
  l <- local_tkg_lib()
  root <- testthat::test_path("..", "..")
  own <- c("scripts/temp_kriging.R", "scripts/temp_kriging_recover.R", "scripts/temp_kriging_lib.R",
           "scripts/temp_kriging_rule.R")
  ex <- stats::setNames(lapply(file.path(root, own), parse, keep.source = FALSE), own)
  # tkg_load()'s take is spelled envir$tb_take(), which the walk does not follow: read from its body
  taken <- "scripts/temp_fill_validate.R"
  expect_true(any(grepl(taken, deparse(body(l$tkg_load)), fixed = TRUE)))
  # the network's two files have a key of their own, which tkg_network_read() holds them to
  scripts <- function(ex) {
    setdiff(sort(unique(c(names(ex), taken, unlist(lapply(ex, walk_scripts)))), method = "radix"), l$tkg_network_files)
  }
  listed <- function(d) sort(grep(d, l$tkg_code_files, value = TRUE), method = "radix")
  expect_identical(scripts(ex), listed("^scripts/"))
  planted <- ex
  planted[[1]] <- c(planted[[1]], parse(text = 'source("scripts/temp_flow_lib.R")'))
  expect_identical(setdiff(scripts(planted), listed("^scripts/")), "scripts/temp_flow_lib.R")
  # the package: every wet object these and the baseline's lib name, and what those reach
  file_of <- walk_wet_files(root)
  tk <- new.env()
  l$tb_take(file.path(root, taken), c("gsdd_year", "fill_files", "fill_load"), tk)
  used <- c(ex, list(parse(file.path(root, "scripts/temp_baseline_lib.R"), keep.source = FALSE)))
  named <- unique(c(unlist(lapply(used, all.names)), unlist(lapply(as.list(tk), function(f) all.names(body(f))))))
  reached <- walk_wet(intersect(named, names(file_of)), file_of)
  # wet_md5_text() builds the md5 itself, so a change to it moves every md5: it needs no entry
  at <- file_of[setdiff(reached, "wet_md5_text")]
  expect_identical(sort(unique(paste0("R/", at)), method = "radix"), listed("^R/"))
})

test_that("a code file that moves while it is loaded, or while a run is going, stops it", {
  l <- local_tkg_lib()
  testthat::skip_if_not_installed("SSN2")
  testthat::skip_if_not_installed("gsdd")
  withr::local_dir(withr::local_tempdir())
  for (d in unique(dirname(l$tkg_code_files))) dir.create(d)
  for (f in l$tkg_code_files) writeLines(f, f)
  pre <- l$tkg_code_begin(tools::md5sum("scripts/temp_kriging_lib.R"))
  md5 <- l$tkg_code_loaded(pre)
  expect_identical(l$tkg_code_same(md5), md5)
  expect_error(l$tkg_code_begin("0"), "between its hash and its source")
  cat("moved\n", file = "R/wet_temp_fill.R", append = TRUE)
  expect_error(l$tkg_code_loaded(pre), "while it was being loaded")
  expect_error(l$tkg_code_same(md5), "while this ran")
})

test_that("a rule that is not registered is refused, never held to its own staged copy", {
  l <- local_tkg_lib()
  l$held_md5 <- function(file, commit) paste("held to", commit)
  for (bad in c("", "8d7ac6f4", "HEAD")) expect_error(l$tkg_rule_held(bad), "is not registered")
  sha <- strrep("a1", 20)
  expect_identical(l$tkg_rule_held(sha), paste("held to", sha))
})

test_that("recovery first refuses a missing, uncommitted, other or failing report", {
  l <- local_tkg_lib()
  f <- withr::local_tempfile(fileext = ".txt")
  go <- function(frame = "k", code = "c", network = "n", rule = "r") l$tkg_recovery_first(frame, code, network, rule, f)
  expect_error(go(), "is missing")
  good <- c("frame: k", "code: c", "network: n", "rule: r", "1. a: PASS", "2. b: PASS", "3. c: PASS", "Recovery: PASS")
  writeLines(good, f)
  expect_error(go(), "not committed")
  l$tb_committed <- function(f) TRUE
  expect_true(go())
  expect_error(go(frame = "x"), "another frame")
  expect_error(go(code = "x"), "another code")
  expect_error(go(network = "x"), "another network")
  expect_error(go(rule = "x"), "another rule")
  for (i in 5:8) {
    writeLines(replace(good, i, sub("PASS", "FAIL", good[i])), f)
    expect_error(go(), "did not pass")
  }
})
