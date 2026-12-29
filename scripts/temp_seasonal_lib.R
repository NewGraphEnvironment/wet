# Shared by the seasonal form's two scripts (#331, #342): scripts/temp_seasonal_recover.R (the form
# and the rule on simulated stations) and scripts/temp_seasonal.R (the real scores). It only
# defines; ts_load() brings in the package, the baseline's lib and #325's forms, none of them
# edited here. The rule is registered in scripts/temp_seasonal_rule.R. Tested by
# tests/testthat/test-temp_seasonal_lib.R.

ts_rule_file <- "scripts/temp_seasonal_rule.R"
ts_rule_commit <- "8d7ac6f48ec9547d3e180eba613d3efeb4876351"
ts_boot_n <- 10000L   # resamples of a set's stations
ts_seed <- 342L

# The data root: the main checkout's data/ when this runs from a worktree.
ts_root <- function() Sys.getenv("WET_DATA_ROOT", "data")

# Everything a run or one of its workers loads, into `envir`.
ts_load <- function(envir = globalenv()) {
  suppressMessages(devtools::load_all(quiet = TRUE))
  sys.source("scripts/temp_baseline_lib.R", envir = envir)
  sys.source("scripts/temp_flow_forms.R", envir = envir)
  sys.source("scripts/temp_seasonal_rule.R", envir = envir)
  envir$tb_take("scripts/temp_fill_validate.R",
                c("held_md5", "gsdd_year", "fill_read_date", "fill_files", "fill_load"), envir)
  envir$tf_forms_compile(envir)
  invisible(TRUE)
}

# ---- five parameters as a five-part theta ---------------------------------------------------------
# theta = (eq0, eq1, rate) as tb_theta() has them, and the seasonal term's swing at equilibrium
# as two parts: (a6 / a3) cos(2 pi a7) and (a6 / a3) sin(2 pi a7), degC. The run is linear in the two
# (cos(u - v) = cos u cos v + sin u sin v), so a mean of them is a mean of runs' forcings, which a
# mean of a phase is not, and a swing of zero needs no phase.
ts_theta_names <- c("eq0", "eq1", "rate", "swing_cos", "swing_sin")
ts_theta <- function(par) {
  par <- as.matrix(par)
  if (!all(c("a1", "a2", "a3", "a6", "a7") %in% colnames(par))) stop("par needs a1, a2, a3, a6 and a7", call. = FALSE)
  if (!all(is.finite(par[, c("a6", "a7")]))) stop("a6 and a7 must be finite", call. = FALSE)
  swing <- par[, "a6"] / par[, "a3"]
  out <- cbind(tb_theta(par), swing_cos = swing * cos(2 * pi * par[, "a7"]),
               swing_sin = swing * sin(2 * pi * par[, "a7"]))
  rownames(out) <- rownames(par)
  out
}
# Back to a1 to a8, the ones the form leaves out 0. The amplitude comes back positive and the phase
# in (-0.5, 0.5], so a fit with a negative a6 returns as the same run under another pair.
ts_theta_inv <- function(theta) {
  theta <- as.matrix(theta)
  if (!identical(colnames(theta), ts_theta_names)) {
    stop("theta needs ", paste(ts_theta_names, collapse = ", "), ", in that order", call. = FALSE)
  }
  p <- tb_theta_inv(theta[, tb_theta_names, drop = FALSE])
  out <- matrix(0, nrow(theta), 8, dimnames = list(rownames(theta), paste0("a", 1:8)))
  out[, c("a1", "a2", "a3")] <- p
  out[, "a6"] <- sqrt(theta[, "swing_cos"]^2 + theta[, "swing_sin"]^2) * p[, "a3"]
  out[, "a7"] <- atan2(theta[, "swing_sin"], theta[, "swing_cos"]) / (2 * pi)
  out
}

# ---- one station ------------------------------------------------------------------------------------
# A station's calendar (date, air, observed water) and its own three-parameter fit, as
# wet_fill_prepare() gives them from its whole record: its entries depend on its own data alone.
ts_series <- function(water, air, station) {
  prep <- wet:::wet_fill_prepare(water, air, stats::setNames(substr(station, 1, 3), station), NULL, NULL, 365, 0.1^2)
  if (!identical(prep$fit_st, station)) stop(station, " has no fit", call. = FALSE)
  list(z = as.data.frame(prep$series[[station]][c("date", "a", "y")]), par = prep$open[[station]]$par)
}

# Both forms fitted to a station's observed days: a1 to a8 of each, and the fitted series.
ts_fit <- function(z) {
  f <- tf_fit_all(z$y, z$a, z$date, list())
  list(par = rbind(a2s_3 = f$a2s_3$par, a2s_5 = f$a2s_5$par), s = list(a2s_3 = f$a2s_3$s, a2s_5 = f$a2s_5$s))
}

# The open-loop run of `form` from one row of its theta, on the station's calendar.
ts_run <- function(form, theta, z) {
  if (identical(form, "a2s_3")) return(tb_run(z, tb_theta_inv(theta)[1, ]))
  s <- tf_run("a2s_5", unname(ts_theta_inv(theta)[1, ]), z$a, NULL, z$date)
  if (is.null(s)) stop("a predicted parameter set was refused", call. = FALSE)
  s
}

# One station's runs scored on its truth years: `runs` is a list by name of list(form, theta), theta
# one row. A row per run and year: tb_score()'s columns with the observed year's GSDD.
ts_score_station <- function(station, z, years, runs) {
  obs <- tb_gsdd_observed(z, years, gsdd_year)
  do.call(rbind, lapply(names(runs), function(w) {
    s <- ts_run(runs[[w]]$form, runs[[w]]$theta, z)
    cbind(station_number = station, run = w, tb_score(z, s, years, gsdd_year), gsdd_obs = obs)
  }))
}

# Every station's runs scored, on the cluster: `z` and `years` are lists in the order of `ids`, and
# each run's theta has a row per station in that order.
ts_score_all <- function(cl, ids, z, years, runs) {
  one <- lapply(seq_along(ids), function(i) {
    lapply(runs, function(r) list(form = r$form, theta = r$theta[i, , drop = FALSE]))
  })
  sc <- do.call(rbind, parallel::clusterMap(cl, ts_score_station, ids, z, years, one, .scheduling = "dynamic"))
  rownames(sc) <- NULL
  sc
}

# ---- every station ----------------------------------------------------------------------------------
# The predicted theta of every run, named "<form> <pool> <method>": both forms' own thetas (a list,
# a2s_3 and a2s_5, a row per station) predicted by tb_cv() in both pools.
ts_predict <- function(own, x, fold, related, methods = "regression") {
  out <- list()
  cv <- list()
  for (f in ts_forms) {
    for (p in ts_pools) {
      r <- tb_cv(x, own[[f]], fold, related, p, methods)
      cv[[f]][[p]] <- r
      for (m in methods) out[[paste(f, p, m)]] <- list(form = f, theta = r[[m]]$mean)
    }
  }
  list(runs = out, cv = cv)
}
ts_need <- as.vector(outer(c("a2s_3", "a2s_5"), c("blocked regression", "leakfree regression"), paste))

# The statistic on the station-years the rule reads: those with a GSDD in the observed year and in
# the four runs of ts_need. Any other run is averaged over those station-years where it has one,
# and `short` counts the ones it lacks. `set` names each station's set.
ts_statistic <- function(sc, set, truth) {
  st <- tb_statistic(sc[sc$run %in% ts_need, ], ts_need)
  d <- sc[paste(sc$station_number, sc$year) %in% st$paired, ]
  d$err <- d$gsdd - d$gsdd_obs
  runs <- unique(sc$run)
  by_station <- tapply(abs(d$err), list(d$station_number, factor(d$run, levels = runs)), mean, na.rm = TRUE)
  by_station[is.nan(by_station)] <- NA
  stopifnot(identical(by_station[, ts_need], st$by_station[, ts_need]))
  key <- paste(truth$station_number, truth$year)
  if (!setequal(key, unique(paste(sc$station_number, sc$year)))) {
    stop("the scores are not on the truth station-years", call. = FALSE)
  }
  in_set <- factor(set[truth$station_number], levels = ts_sets)
  years <- data.frame(set = ts_sets, stations = as.integer(table(factor(set, levels = ts_sets))),
                      truth = as.integer(table(in_set)),
                      left_out = as.integer(table(in_set[!key %in% st$paired])))
  list(by_station = by_station, set = set[rownames(by_station)], years = years, data = d, paired = st$paired,
       short = tapply(is.na(d$err), factor(d$run, levels = runs), sum))
}

# The rule's scores table and its verdict.
ts_verdict_of <- function(stat) {
  s <- expand.grid(set = ts_sets, form = ts_forms, pool = ts_pools, stringsAsFactors = FALSE)
  s$gsdd_mae <- vapply(seq_len(nrow(s)), function(i) {
    mean(stat$by_station[stat$set == s$set[i], paste(s$form[i], s$pool[i], "regression")])
  }, numeric(1))
  ts_verdict(s, stat$years)
}

# A 90 % interval on a mean of station gains `g` (a matrix, a column per pool): percentiles of
# ts_boot_n resamples of the stations, the same resamples for every column.
ts_boot <- function(g, n = ts_boot_n, seed = ts_seed) {
  g <- as.matrix(g)
  if (anyNA(g) || nrow(g) < 2) stop("the interval needs at least 2 stations and no missing gain", call. = FALSE)
  set.seed(seed)
  m <- vapply(seq_len(n), function(i) colMeans(g[sample.int(nrow(g), replace = TRUE), , drop = FALSE]),
              numeric(ncol(g)))
  t(apply(matrix(m, nrow = ncol(g), dimnames = list(colnames(g), NULL)), 1, stats::quantile, c(0.05, 0.95),
          names = FALSE))
}

# ---- workers ------------------------------------------------------------------------------------------
# WET_WORKERS processes (4 by default), each loading the code again from disk and refused unless it
# loaded what the caller hashed. A result does not depend on how many there are.
ts_cluster <- function(pre) {
  n <- suppressWarnings(as.integer(Sys.getenv("WET_WORKERS", "4")))
  if (is.na(n) || n < 1L) stop("WET_WORKERS must be a whole number, 1 or more", call. = FALSE)
  cl <- parallel::makeCluster(n)
  sums <- parallel::clusterCall(cl, function() {
    source("scripts/temp_seasonal_lib.R")
    ts_load()
    ts_code_sums()
  })
  if (!all(vapply(sums, identical, logical(1), pre))) {
    parallel::stopCluster(cl)
    stop("a worker loaded code other than this run hashed: run it again", call. = FALSE)
  }
  cl
}

# ---- the code a score depends on ----------------------------------------------------------------------
# One md5 over the files whose change could move a score or the recovery's verdict, and the gsdd
# build. The recovery writes it into its report, and scripts/temp_seasonal.R refuses to score under
# another. Hashed before anything is loaded, checked after, and again before a run writes.
ts_code_files <- c("scripts/temp_seasonal_lib.R", "scripts/temp_seasonal_rule.R", "scripts/temp_seasonal_recover.R",
                   "scripts/temp_seasonal.R", "scripts/temp_baseline_lib.R", "scripts/temp_flow_forms.R",
                   "scripts/temp_fill_validate.R", "R/wet_temp_fill.R", "R/wet_temp_gsdd.R", "R/wet_donor_mean.R",
                   "R/wet_cv_folds.R")
ts_code_sums <- function() {
  if (!all(file.exists(ts_code_files))) {
    stop("missing: ", paste(ts_code_files[!file.exists(ts_code_files)], collapse = ", "), call. = FALSE)
  }
  tools::md5sum(ts_code_files)
}
ts_code_begin <- function(lib_md5) {
  pre <- ts_code_sums()
  if (!identical(unname(pre[["scripts/temp_seasonal_lib.R"]]), unname(lib_md5))) {
    stop("scripts/temp_seasonal_lib.R changed between its hash and its source(): run it again", call. = FALSE)
  }
  pre
}
ts_code_of <- function(sums) {
  d <- utils::packageDescription("gsdd")
  wet:::wet_md5_text(c(paste(ts_code_files, unname(sums)),
                       paste("gsdd", d$Version, if (is.null(d$RemoteSha)) "no RemoteSha" else d$RemoteSha)))
}
ts_code_loaded <- function(pre) {
  if (!identical(pre, ts_code_sums())) {
    stop("a file ts_code_files names changed while it was being loaded: run it again", call. = FALSE)
  }
  ts_code_of(pre)
}
ts_code_same <- function(md5) {
  if (!identical(ts_code_of(ts_code_sums()), md5)) {
    stop("a file ts_code_files names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(md5)
}

# Recovery first: stop unless the report is HEAD's copy, passed, and names this code and frame.
ts_recover_report <- file.path("data", "checks", "temp_seasonal_recover.txt")
ts_recovery_first <- function(frame, code, f = ts_recover_report) {
  if (!file.exists(f)) stop(f, " is missing: run scripts/temp_seasonal_recover.R", call. = FALSE)
  if (!tb_committed(f)) stop(f, " is not committed as it stands: commit the recovery run first", call. = FALSE)
  rec <- readLines(f)
  named <- function(tag) sub(paste0("^", tag, ": "), "", grep(paste0("^", tag, ": "), rec, value = TRUE))
  if (!identical(named("frame"), frame)) stop("the recovery ran on another frame", call. = FALSE)
  if (!identical(named("code"), code)) {
    stop("the code a score depends on changed since the recovery: run scripts/temp_seasonal_recover.R again",
         call. = FALSE)
  }
  if (!identical(utils::tail(rec, 1), "Recovery: PASS")) stop("the recovery did not pass", call. = FALSE)
  invisible(TRUE)
}
