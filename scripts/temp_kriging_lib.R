# Shared by the kriging's two scripts (#223, #239): scripts/temp_kriging_recover.R (the candidate on
# simulated stations) and scripts/temp_kriging.R (the real scores). It only defines; tkg_load()
# brings in the package, the network's lib and the baseline's lib and rule, none of them edited
# here. The rule is registered in scripts/temp_kriging_rule.R. Tested by
# tests/testthat/test-temp_kriging_lib.R.

tkg_lib_file <- "scripts/temp_kriging_lib.R"
tkg_rule_file <- "scripts/temp_kriging_rule.R"
tkg_rule_commit <- "c8a2739df1a565b4946d435a9649c2f2a6a6caed"   # the commit that registered the rule

# The rule file's md5, or a stop unless it is the file its registering commit holds. An empty commit
# is refused here: `git show :<file>` reads the index, so held_md5() would hold the file to itself.
tkg_rule_held <- function(commit = tkg_rule_commit) {
  if (!grepl("^[0-9a-f]{40}$", commit)) stop(tkg_rule_file, " is not registered: tkg_rule_commit names no commit", call. = FALSE)
  held_md5(tkg_rule_file, commit)
}

# Everything a run or one of its workers loads, into `envir`.
tkg_load <- function(envir = globalenv()) {
  suppressMessages(devtools::load_all(quiet = TRUE))
  sys.source("scripts/temp_kriging_network_lib.R", envir = envir)
  sys.source("scripts/temp_baseline_lib.R", envir = envir)
  sys.source("scripts/temp_baseline_rule.R", envir = envir)
  sys.source("scripts/temp_kriging_rule.R", envir = envir)
  envir$tb_take("scripts/temp_fill_validate.R",
                c("held_md5", "gsdd_year", "fill_read_date", "fill_files", "fill_load"), envir)
  invisible(TRUE)
}

# ---- the candidate ------------------------------------------------------------------------------------
# The network's SSN object with its stations in the order of the network's station table, which is
# the frame's. The distances a fit will read, paired with stations by the object's own station layer,
# must be the network's: a layer from another build would pair them wrongly without an error.
tkg_ssn <- function(net) {
  ids <- net$stations$station_number
  ssn <- suppressMessages(SSN2::ssn_import(net$ssn, overwrite = FALSE))
  w <- tkg_ssn_one_way(ssn, ids)
  # by pid and by network number: SSN2 pairs a station with its matrix by both
  if (!identical(unname(w$one + t(w$one)), unname(net$total)) || !identical(w$network, net$stations$network)) {
    stop("the SSN object pairs its stations with other distances than the network's", call. = FALSE)
  }
  ssn$obs <- ssn$obs[match(ids, ssn$obs$station_number), ]
  ssn
}

# One theta `y` predicted at the rows `test` from the rows `train`, by least squares on the traits
# `x` with, when `network`, a tail-down exponential covariance along the stream and a nugget
# (SSN2::ssn_lm(), REML), else a nugget alone. `ssn`'s stations, `y`, `x` and the stream distances
# `dist` (metres, NA between networks) are in one order. A trait with no spread in the training rows
# is left out, as tb_predict() leaves it; the rest are z-scored on the training rows, which changes
# no prediction. With no `test` row it only fits. With a network part the fit is the best of SSN2's own
# start and tkg_starts by restricted likelihood; a start that errors, or whose search does not
# converge (SSN2 returns it without a warning), is passed over. When none is left, or the kept fit gives
# no finite prediction, the error has class `tkg_fit_failed`. Returns tb_predict()'s shape, a value per row of `test`, and `fit`: the
# covariance, whether it sits on a boundary (tkg_on_boundary()), the starts that gave a fit, and
# `short`, how far the log-likelihood from SSN2's own start is below the one kept (Inf where that
# start gave none).
tkg_predict <- function(ssn, y, x, train, test, network = TRUE, dist = NULL) {
  x <- as.matrix(x)
  n <- nrow(ssn$obs)
  if (length(y) != n || nrow(x) != n || !is.logical(train) || length(train) != n) {
    stop("ssn, y, x and train do not line up", call. = FALSE)
  }
  if (any(train[test])) stop("a row to predict is a training row", call. = FALSE)
  if (!all(is.finite(x)) || !all(is.finite(y[train]))) stop("traits and theta must be finite", call. = FALSE)
  if (network && !identical(dim(dist), c(n, n))) stop("the kriging needs the stations' stream distances", call. = FALSE)
  mid <- colMeans(x[train, , drop = FALSE])
  spread <- apply(x[train, , drop = FALSE], 2, stats::sd)
  use <- spread > 0
  if (sum(train) <= sum(use) + 1) stop("the kriging needs more training stations than coefficients", call. = FALSE)
  z <- sweep(sweep(x[, use, drop = FALSE], 2, mid[use]), 2, spread[use], "/")
  colnames(z) <- sprintf("tkg_x%d", seq_len(ncol(z)))
  ssn$obs$tkg_y <- ifelse(train, y, NA_real_)
  for (k in colnames(z)) ssn$obs[[k]] <- z[, k]
  form <- stats::reformulate(colnames(z), "tkg_y")
  v <- stats::var(y[train])
  fit_from <- function(start) {
    a <- list(form, ssn, taildown_type = if (network) "exponential" else "none", nugget_type = "nugget",
              estmethod = "reml")
    if (!is.null(start)) {
      a$taildown_initial <- SSN2::taildown_initial("exponential", de = start$share * v, range = start$range)
      a$nugget_initial <- SSN2::nugget_initial("nugget", nugget = (1 - start$share) * v)
    }
    m <- do.call(SSN2::ssn_lm, a)
    if (!identical(as.integer(m$optim$convergence), 0L)) stop("the search for the covariance did not converge")
    ll <- as.numeric(stats::logLik(m))
    if (!is.finite(ll)) stop("the fit has no likelihood")
    list(model = m, ll = ll)
  }
  starts <- c(list(NULL), if (network) lapply(seq_len(nrow(tkg_starts)), function(i) tkg_starts[i, ]))
  got <- lapply(starts, function(s) tryCatch(fit_from(s), error = identity))
  bad <- vapply(got, inherits, logical(1), "error")
  fail <- function(e) {
    stop(structure(class = c("tkg_fit_failed", "error", "condition"),
                   list(message = paste(if (all(bad)) "no start gave a fit:" else "the fit gave no prediction:",
                                         conditionMessage(e)), call = NULL)))
  }
  if (all(bad)) fail(got[[1]])
  ll <- vapply(got, function(g) if (inherits(g, "error")) -Inf else g$ll, numeric(1))
  m <- got[[which.max(ll)]]$model
  r <- list(mean = numeric(0), sd = numeric(0), df = Inf)
  if (length(test)) {
    p <- tryCatch(stats::predict(m, newdata = ".missing", se.fit = TRUE), error = fail)
    k <- match(test, m$missing_index)
    if (anyNA(k)) stop("SSN2 did not predict a row it was asked for", call. = FALSE)
    r$mean <- unname(p$fit)[k]
    r$sd <- unname(p$se.fit)[k]
  }
  if (!all(is.finite(c(r$mean, r$sd)))) fail(simpleError("SSN2 returned a prediction that is not finite"))
  td <- stats::coef(m, type = "taildown")
  r$fit <- data.frame(sill = td[["de"]], range = td[["range"]], nugget = stats::coef(m, type = "nugget")[["nugget"]])
  r$fit$boundary <- network && tkg_on_boundary(r$fit$sill, r$fit$range, r$fit$nugget, max(dist, na.rm = TRUE))
  r$fit$starts <- sum(!bad)
  r$fit$short <- max(ll) - ll[1]
  r
}

# The kriging as tkg_cv() calls a predictor: every theta of `th` in turn. With `fallback`, a fit that
# failed is counted and predicted with no network part (the recovery); without, it stops
# the run, naming the theta (the real scores).
tkg_krige <- function(ssn, dist, network = TRUE, fallback = FALSE) {
  force(ssn)
  force(dist)
  function(x, th, train, test) {
    r <- lapply(colnames(th), function(k) {
      failed <- FALSE
      p <- tryCatch(tkg_predict(ssn, th[, k], x, train, test, network, dist), tkg_fit_failed = function(e) {
        if (!fallback) {
          stop(k, " held out at ", paste(rownames(th)[test], collapse = ", "), ": ", conditionMessage(e), call. = FALSE)
        }
        failed <<- TRUE
        tkg_predict(ssn, th[, k], x, train, test, FALSE, dist)
      })
      p$fit <- cbind(theta = k, p$fit, failed = failed)
      p
    })
    list(mean = do.call(cbind, lapply(r, `[[`, "mean")), sd = do.call(cbind, lapply(r, `[[`, "sd")), df = Inf,
         fits = do.call(rbind, lapply(r, `[[`, "fit")))
  }
}

# Held-out predictions of every station's theta by any predictor, on tb_cv()'s held-out and training
# sets: `predict(x, th, train, test)` returns mean and sd (a row per `test`, a column per theta), df,
# and for a kriging `fits`. `blocked` is the same predictor's blocked result, if at hand: a station
# whose leak-free training set is its fold's takes its prediction from there, the fit being the same
# one. Returns mean, sd and df in the stations' order, `fits` with the first station each fit held
# out, and `reused`, the stations taken from `blocked`.
tkg_cv <- function(predict, x, th, fold, related, pool = c("blocked", "leakfree"), blocked = NULL) {
  pool <- match.arg(pool)
  x <- as.matrix(x)
  th <- as.matrix(th)
  n <- nrow(x)
  if (nrow(th) != n || length(fold) != n || !identical(dim(related), c(n, n))) {
    stop("x, th, fold and related do not line up", call. = FALSE)
  }
  if (anyNA(fold) || anyNA(related) || !is.logical(related)) stop("fold and related must be complete", call. = FALSE)
  parts <- if (pool == "blocked") {
    lapply(unique(fold), function(f) list(te = which(fold == f), tr = unname(fold != f)))
  } else {
    lapply(seq_len(n), function(i) list(te = i, tr = unname(fold != fold[i] & !related[i, ])))
  }
  out <- list(mean = matrix(NA_real_, n, ncol(th), dimnames = list(rownames(x), colnames(th))))
  out$sd <- out$mean
  out$df <- rep(NA_real_, n)
  out$reused <- logical(n)
  fits <- list()
  for (p in parts) {
    if (any(p$tr[p$te])) stop("a held-out station is in its own training set", call. = FALSE)
    if (pool == "leakfree" && !is.null(blocked) && identical(p$tr, unname(fold != fold[p$te]))) {
      out$mean[p$te, ] <- blocked$mean[p$te, ]
      out$sd[p$te, ] <- blocked$sd[p$te, ]
      out$df[p$te] <- blocked$df[p$te]
      out$reused[p$te] <- TRUE
      next
    }
    r <- predict(x, th, p$tr, p$te)
    out$mean[p$te, ] <- r$mean
    out$sd[p$te, ] <- r$sd
    out$df[p$te] <- r$df
    if (!is.null(r$fits)) fits[[length(fits) + 1L]] <- cbind(pool = pool, first = p$te[1], r$fits)
  }
  out$fits <- do.call(rbind, fits)
  out
}
# The weights a kriging fit gives the training stations (`train`, logical) in its prediction at station
# `i`: the generalised least squares mean on the traits and the kriged residual, from the fit's `sill`,
# `range` and `nugget`, which SSN2 raises to 1e-4 of the sill where it is less
# (SSN2:::cov_matrix.nugget_nugget). A vector over the stations, 0 off the training set.
tkg_weights <- function(fit, dist, x, train, i) {
  v <- tkg_cov_td(dist, fit$sill, fit$range, max(fit$nugget, 1e-4 * fit$sill))
  d <- cbind(1, scale(x))
  vi <- chol2inv(chol(v[train, train]))
  xv <- crossprod(d[train, , drop = FALSE], vi)
  k <- drop(v[i, train] %*% vi)
  w <- numeric(nrow(d))
  w[train] <- k + drop((d[i, ] - k %*% d[train, , drop = FALSE]) %*% solve(xv %*% d[train, , drop = FALSE], xv))
  w
}
# The leak statistic's expected value at each station of `leaky` (a row) and theta (a column), given the
# fits `cv` holds for one pool (`blocked`: the blocked result it reuses fits from). The error's square
# less the same with the station's network part drawn again has the mean -2 cov(prediction, network
# part), so with `cov` the known covariance of the network parts it is -2 x the weights on it. Stops
# unless the weights give the predictions `cv` holds, within 1e-6 of theta's spread.
tkg_leak_expected <- function(cv, blocked, x, th, fold, related, pool, dist, cov, leaky) {
  out <- matrix(NA_real_, length(leaky), ncol(th), dimnames = list(NULL, colnames(th)))
  for (a in seq_along(leaky)) {
    i <- leaky[a]
    own <- pool == "leakfree" && !cv$reused[i]
    train <- unname(fold != fold[i] & !(own & related[i, ]))
    fits <- if (own) cv$fits[cv$fits$first == i, ] else blocked$fits[blocked$fits$first == match(fold[i], fold), ]
    for (k in colnames(th)) {
      f <- fits[fits$theta == k, ]
      if (nrow(f) != 1L) stop("not one fit of ", k, " for station ", i, call. = FALSE)
      w <- tkg_weights(f, dist, x, train, i)
      if (!isTRUE(abs(sum(w[train] * th[train, k]) - cv$mean[i, k]) < 1e-6 * stats::sd(th[, k]))) {
        stop("the weights at station ", i, " do not give the prediction of ", k, call. = FALSE)
      }
      out[a, k] <- -2 * sum(w * cov[[k]][i, ])
    }
  }
  out
}
# Whether a predictor is blind to what it must not see: the same result, bit for bit, when every theta
# outside the training set, the held-out stations' among them, is changed, each by an amount of its own.
tkg_blind <- function(predict, x, th, train, test) {
  other <- th
  other[!train, ] <- th[!train, , drop = FALSE] + outer(4 + sqrt(seq_len(sum(!train))), apply(th, 2, stats::sd))
  identical(predict(x, th, train, test), predict(x, other, train, test))
}
# The baseline's regression as a predictor, for the parity with tb_cv().
tkg_regression <- function(x, th, train, test) {
  tb_predict("regression", x[train, , drop = FALSE], th[train, , drop = FALSE], x[test, , drop = FALSE])
}

# ---- simulation ---------------------------------------------------------------------------------------
# The covariance SSN2's tail-down exponential gives, written by hand: sill x exp(-distance / range)
# within a network, flow-connected or not, 0 between networks, and the nugget on the diagonal.
tkg_cov_td <- function(dist, sill, range, nugget) {
  v <- sill * exp(-dist / range)
  v[is.na(dist)] <- 0
  diag(v) <- sill + nugget
  v
}
# The lower factor of that covariance at unit variance: a draw is this times independent normals.
tkg_factor <- function(dist, range) t(chol(tkg_cov_td(dist, 1, range, 0)))

# The known values a simulation rests on, from the stations' own thetas: as the baseline's recovery
# makes them, with the trait coefficients drawn under `seed` and scaled to carry their share.
tkg_known <- function(x, th_fit, share, seed) {
  sd_tot <- apply(th_fit, 2, stats::sd)
  set.seed(seed)
  zx <- scale(x)
  beta <- matrix(stats::rnorm(ncol(x) * 3), ncol(x), 3, dimnames = list(colnames(x), colnames(th_fit)))
  beta <- sweep(beta, 2, sqrt(share[["traits"]]) * sd_tot / apply(zx %*% beta, 2, stats::sd), "*")
  list(b0 = colMeans(th_fit), beta = beta, sd_tot = sd_tot, sd_net = sqrt(share[["network"]]) * sd_tot,
       sd_noise = sqrt(share[["noise"]]) * sd_tot)
}

# One simulated set under a truth of tkg_truths: A, the network part tb_simulate() draws, shared by
# flow-connected stations only; B, a tail-down exponential part through `factor`; C, none, its
# variance given to the noise. Returns tb_simulate()'s parts, and `alt`: theta with every station's
# network part replaced by an independent draw of the same variance.
tkg_simulate <- function(truth, x, up, area, known, factor) {
  truth <- match.arg(truth, tkg_truths)
  n <- nrow(x)
  k <- known
  if (truth == "C") {
    k$sd_noise <- sqrt(k$sd_net^2 + k$sd_noise^2)
    k$sd_net <- 0 * k$sd_net
  }
  sim <- if (truth == "B") {
    s <- tb_simulate(x, up, area, k$b0, k$beta, 0 * k$sd_net, k$sd_noise)
    s$net[] <- factor %*% matrix(stats::rnorm(n * 3), n, 3)
    s$theta <- s$theta + sweep(s$net, 2, k$sd_net, "*")
    s
  } else {
    tb_simulate(x, up, area, k$b0, k$beta, k$sd_net, k$sd_noise)
  }
  sim$alt <- sim$fixed + sweep(matrix(stats::rnorm(n * 3), n, 3), 2, k$sd_net, "*") + sweep(sim$noise, 2, k$sd_noise, "*")
  sim
}

# One set scored: per pool, candidate and theta, the means over the stations of the error, its
# square, the interval's coverage, and, at the stations `leaky` (a related station in another fold),
# of the square less the same against `alt`. `rows` is a data frame, `fits` the kriging's fits.
# `related` is a list by pool name of the pairs a leak-free pool removes, NULL for blocked CV. With
# `known`, a list of the stations' `dist` and `cov`, the network parts' covariance per theta, `expected`
# is the kriging's leak as its own weights give it (tkg_leak_expected()), the mean over `leaky`, and
# `expected_max` the largest at one station, sign aside; NA without.
tkg_set <- function(sim, x, fold, related, leaky, krige, known = NULL) {
  blocked <- list()
  got <- lapply(names(related), function(p) {
    pairs <- if (is.null(related[[p]])) matrix(FALSE, nrow(x), nrow(x)) else related[[p]]
    pool <- if (is.null(related[[p]])) "blocked" else "leakfree"
    r <- lapply(list(regression = tkg_regression, kriging = krige), function(f) f)
    cv <- lapply(names(r), function(m) {
      tkg_cv(r[[m]], x, sim$theta, fold, pairs, pool, if (pool == "leakfree") blocked[[m]])
    })
    names(cv) <- names(r)
    if (pool == "blocked") blocked <<- cv
    rows <- do.call(rbind, lapply(names(cv), function(m) {
      e <- cv[[m]]$mean - sim$theta
      ex <- if (m == "kriging" && !is.null(known)) {
        tkg_leak_expected(cv[[m]], blocked[[m]], x, sim$theta, fold, pairs, pool, known$dist, known$cov, leaky)
      } else {
        matrix(NA_real_, 1, ncol(e))
      }
      iv <- tb_interval(cv[[m]])
      data.frame(pool = p, candidate = m, theta = colnames(e), err = colMeans(e), sq = colMeans(e^2),
                 cover = colMeans(sim$theta >= iv$lo & sim$theta <= iv$hi),
                 leak = colMeans((e^2 - (cv[[m]]$mean - sim$alt)^2)[leaky, , drop = FALSE]),
                 expected = colMeans(ex), expected_max = apply(abs(ex), 2, max))
    }))
    fits <- cv$kriging$fits
    if (!is.null(fits)) fits$pool <- p
    list(rows = rows, fits = fits)
  })
  rows <- do.call(rbind, lapply(got, `[[`, "rows"))
  rownames(rows) <- NULL
  list(rows = rows, fits = do.call(rbind, lapply(got, `[[`, "fits")))
}

# A mean over sets in Monte Carlo standard errors.
tkg_z <- function(v) mean(v) / (stats::sd(v) / sqrt(length(v)))

# ---- the code a score depends on ------------------------------------------------------------------------
# One md5 over the files whose change could move a score or the recovery's verdict, and the SSN2 and
# gsdd builds. The network's own two files are not here: the network's key is over them, and
# tkg_network_read() refuses a network they no longer match. The recovery writes the md5 into its
# report, and scripts/temp_kriging.R refuses to score under another. Hashed before anything is
# loaded, checked after, and again before a run writes.
tkg_code_files <- c("scripts/temp_kriging_lib.R", "scripts/temp_kriging_rule.R", "scripts/temp_kriging_recover.R",
                    "scripts/temp_kriging.R", "scripts/temp_baseline_lib.R", "scripts/temp_baseline_rule.R",
                    "scripts/temp_fill_validate.R", "R/wet_temp_fill.R", "R/wet_temp_gsdd.R", "R/wet_donor_mean.R",
                    "R/wet_cv_folds.R")
tkg_code_sums <- function() {
  if (!all(file.exists(tkg_code_files))) {
    stop("missing: ", paste(tkg_code_files[!file.exists(tkg_code_files)], collapse = ", "), call. = FALSE)
  }
  tools::md5sum(tkg_code_files)
}
tkg_code_begin <- function(lib_md5) {
  pre <- tkg_code_sums()
  if (!identical(unname(pre[[tkg_lib_file]]), unname(lib_md5))) {
    stop(tkg_lib_file, " changed between its hash and its source(): run it again", call. = FALSE)
  }
  pre
}
tkg_code_of <- function(sums) {
  build <- vapply(c("SSN2", "gsdd"), function(p) {
    d <- utils::packageDescription(p)
    paste(p, d$Version, if (is.null(d$RemoteSha)) "no RemoteSha" else d$RemoteSha)
  }, character(1), USE.NAMES = FALSE)
  wet:::wet_md5_text(c(paste(tkg_code_files, unname(sums)), build))
}
tkg_code_loaded <- function(pre) {
  if (!identical(pre, tkg_code_sums())) {
    stop("a file tkg_code_files names changed while it was being loaded: run it again", call. = FALSE)
  }
  tkg_code_of(pre)
}
tkg_code_same <- function(md5) {
  if (!identical(tkg_code_of(tkg_code_sums()), md5)) {
    stop("a file tkg_code_files names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(md5)
}

# WET_WORKERS, 4 by default. A result does not depend on it.
tkg_workers <- function() {
  n <- suppressWarnings(as.integer(Sys.getenv("WET_WORKERS", "4")))
  if (is.na(n) || n < 1L) stop("WET_WORKERS must be a whole number, 1 or more", call. = FALSE)
  n
}

# Recovery first: stop unless the report is HEAD's copy, passed on its three lines, and names this
# frame, code, network and rule.
tkg_recover_report <- file.path("data", "checks", "temp_kriging_recover.txt")
tkg_recovery_first <- function(frame, code, network, rule, f = tkg_recover_report) {
  if (!file.exists(f)) stop(f, " is missing: run scripts/temp_kriging_recover.R", call. = FALSE)
  if (!tb_committed(f)) stop(f, " is not committed as it stands: commit the recovery run first", call. = FALSE)
  rec <- readLines(f)
  named <- function(tag) sub(paste0("^", tag, ": "), "", grep(paste0("^", tag, ": "), rec, value = TRUE))
  want <- c(frame = frame, code = code, network = network, rule = rule)
  for (k in names(want)) {
    if (!identical(named(k), want[[k]])) {
      stop("the recovery ran on another ", k, ": run scripts/temp_kriging_recover.R again", call. = FALSE)
    }
  }
  if (sum(grepl("^[123]\\. .*: PASS$", rec)) != 3L || !identical(utils::tail(rec, 1), "Recovery: PASS")) {
    stop("the recovery did not pass", call. = FALSE)
  }
  invisible(TRUE)
}
