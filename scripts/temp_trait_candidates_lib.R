# Shared code of scripts/temp_trait_candidates.R (#333, #342): the two groundwater measures, the
# side table they go in, and the paired scoring every column goes through. It only defines. The rule
# is scripts/temp_trait_candidates_rule.R. Tested by tests/testthat/test-temp_trait_candidates_lib.R.
# A later candidate (the floodplain share, #332) is one more column of the side table.

ttc_rule_file <- "scripts/temp_trait_candidates_rule.R"
ttc_rule_commit <- "672d2980dd6f5e27d1677fbfb7b088e7073f3510"
ttc_release <- "20260717"   # HYDAT, as the baseline frame's

# Everything a run or one of its workers loads: the seasonal form's lib brings in the package, the
# baseline's lib and the runs' scoring (ts_load(), ts_score_station(), ts_series(), ts_boot()).
ttc_load <- function(envir = globalenv()) {
  sys.source("scripts/temp_seasonal_lib.R", envir = envir)
  envir$ts_load(envir)
  sys.source("scripts/temp_trait_candidates_rule.R", envir = envir)
  invisible(TRUE)
}

# ---- the gauge's baseflow index -----------------------------------------------------------------------
# The baseflow of an unbroken daily series `q`, by the Lyne and Hollick filter as the rule states it.
# A pass runs x in its own direction: quickflow f[1] = x[1], then
#   f[i] = alpha f[i - 1] + (1 + alpha) / 2 (x[i] - x[i - 1]),
# and what is left after taking off f where it is above 0 goes to the next pass.
ttc_baseflow <- function(q, alpha = ttc_bfi_alpha, passes = ttc_bfi_passes, reflect = ttc_bfi_reflect) {
  n <- length(q)
  if (anyNA(q) || any(q < 0)) stop("the filter takes measured flow, none missing or negative", call. = FALSE)
  if (n <= reflect) stop("the series is not longer than the days reflected at its ends", call. = FALSE)
  x <- c(q[(reflect + 1):2], q, q[(n - 1):(n - reflect)])
  for (k in seq_len(passes)) {
    if (k %% 2 == 0) x <- rev(x)
    f <- as.numeric(stats::filter(c(x[1], (1 + alpha) / 2 * diff(x)), alpha, method = "recursive"))
    x <- x - pmax(f, 0)
    if (k %% 2 == 0) x <- rev(x)
  }
  x[reflect + seq_len(n)]
}

# The baseflow index of a gauge's measured days: baseflow volume over total volume on the days of its
# complete calendar years. The filter runs over each unbroken run of days that holds one. Returns
# c(bfi, years), bfi NA under ttc_bfi_min_years or with no flow. A day below 0 counts as missing.
ttc_bfi <- function(date, q) {
  date <- date[q >= 0]
  q <- q[q >= 0]
  if (anyDuplicated(date)) stop("a gauge has two flows on one day", call. = FALSE)
  o <- order(date)
  date <- date[o]
  q <- q[o]
  yr <- as.integer(format(date, "%Y"))
  n <- table(yr)
  y <- as.integer(names(n))
  full <- y[as.integer(n) == ifelse((y %% 4 == 0 & y %% 100 != 0) | y %% 400 == 0, 366L, 365L)]
  if (length(full) < ttc_bfi_min_years) return(c(bfi = NA_real_, years = length(full)))
  run <- cumsum(c(TRUE, diff(as.numeric(date)) != 1))
  b <- rep(NA_real_, length(q))
  for (r in unique(run[yr %in% full])) b[run == r] <- ttc_baseflow(q[run == r])
  k <- yr %in% full
  total <- sum(q[k])
  if (!(total > 0)) return(c(bfi = NA_real_, years = length(full)))
  bfi <- sum(b[k]) / total
  if (!is.finite(bfi) || bfi < 0 || bfi > 1) stop("a baseflow index outside 0 to 1", call. = FALSE)
  c(bfi = bfi, years = length(full))
}

# ---- the published low-flow share -----------------------------------------------------------------------
# From wet_segment_monthly()'s rows of routed PCIC: per segment, the lowest of the twelve monthly means
# over the annual mean (month 0), with the month it falls in; NA where there is no flow.
ttc_low_share <- function(months, segments) {
  d <- months[months$source == "pcic_routed", ]
  out <- lapply(segments, function(s) {
    m <- d[d$linear_feature_id == s, ]
    m <- m[order(m$month), ]
    if (!identical(as.integer(m$month), 0:12)) stop("segment ", s, " lacks a month", call. = FALSE)
    if (anyNA(m$q_m3s) != all(is.na(m$q_m3s))) stop("segment ", s, " has some months only", call. = FALSE)
    if (is.na(m$q_m3s[1]) || !(m$q_m3s[1] > 0)) return(data.frame(share = NA_real_, month = NA_integer_))
    data.frame(share = min(m$q_m3s[-1]) / m$q_m3s[1], month = which.min(m$q_m3s[-1]))
  })
  do.call(rbind, out)
}

# ---- the paired scoring ----------------------------------------------------------------------------------
# Why the nine-trait regression cannot be fitted on the stations that have `extra` (a value per
# station, none missing), or "": a training set of either pool with no spread in it, or with no more
# stations than coefficients.
ttc_bar <- function(extra, n_traits, fold, related) {
  sets <- c(lapply(unique(fold), function(f) fold != f),
            lapply(seq_along(fold), function(i) fold != fold[i] & !related[i, ]))
  if (min(vapply(sets, sum, integer(1))) <= n_traits + 2) {
    return("a training set has no more stations than coefficients")
  }
  if (any(vapply(sets, function(s) stats::sd(extra[s]) == 0, logical(1)))) {
    return("it has no spread in a training set")
  }
  ""
}

# One arm scored on the stations `keep` (a logical per station of `ctx`): the traits, and `extra`
# beside them when given, predict the three-parameter theta in both pools. `ctx` holds ids, z (their
# series), years, x, th, fold, related and cl. Rows as ts_score_station()'s, run "<pool> <method>".
ttc_arm <- function(ctx, keep, extra = NULL, methods = "regression") {
  x <- ctx$x[keep, , drop = FALSE]
  if (!is.null(extra)) x <- cbind(x, candidate = extra[keep])
  runs <- list()
  for (p in ttc_pools) {
    r <- tb_cv(x, ctx$th[keep, , drop = FALSE], ctx$fold[keep], ctx$related[keep, keep], p, methods)
    for (m in methods) runs[[paste(p, m)]] <- list(form = "a2s_3", theta = r[[m]]$mean)
  }
  ts_score_all(ctx$cl, ctx$ids[keep], ctx$z[keep], ctx$years[keep], runs)
}

# Two arms on the same stations, `traits` and `with`, as ttc_arm() returns them, under the rule:
# the statistic on the station-years the four regression runs and the observed year have, the
# verdict, and each run's station means on those station-years.
ttc_compare <- function(traits, with) {
  sc <- rbind(cbind(arm = "traits", traits), cbind(arm = "with", with))
  sc$run <- paste(sc$arm, sc$run)
  need <- paste(as.vector(outer(ttc_arms, ttc_pools, paste)), "regression")
  st <- tb_statistic(sc[sc$run %in% need, ], need)
  d <- sc[paste(sc$station_number, sc$year) %in% st$paired, ]
  runs <- unique(sc$run)
  by <- tapply(abs(d$gsdd - d$gsdd_obs), list(d$station_number, factor(d$run, levels = runs)), mean, na.rm = TRUE)
  by[is.nan(by)] <- NA
  s <- expand.grid(arm = ttc_arms, pool = ttc_pools, stringsAsFactors = FALSE)
  s$gsdd_mae <- unname(st$statistic[paste(s$arm, s$pool, "regression")])
  stations <- length(unique(sc$station_number))
  truth <- length(unique(paste(sc$station_number, sc$year)))
  gain <- vapply(ttc_pools, function(p) {
    by[, paste("traits", p, "regression")] - by[, paste("with", p, "regression")]
  }, numeric(nrow(by)))
  list(verdict = ttc_verdict(s, stations, truth, st$left_out), stations = stations, truth = truth,
       left_out = st$left_out, by_station = by, gain = gain)
}

# ---- workers and the code a score depends on ----------------------------------------------------------------
ttc_cluster <- function(pre) {
  n <- suppressWarnings(as.integer(Sys.getenv("WET_WORKERS", "4")))
  if (is.na(n) || n < 1L) stop("WET_WORKERS must be a whole number, 1 or more", call. = FALSE)
  cl <- parallel::makeCluster(n)
  sums <- parallel::clusterCall(cl, function() {
    source("scripts/temp_trait_candidates_lib.R")
    ttc_load()
    ttc_code_sums()
  })
  if (!all(vapply(sums, identical, logical(1), pre))) {
    parallel::stopCluster(cl)
    stop("a worker loaded code other than this run hashed: run it again", call. = FALSE)
  }
  cl
}

ttc_code_files <- c("scripts/temp_trait_candidates_lib.R", "scripts/temp_trait_candidates_rule.R",
                    "scripts/temp_trait_candidates.R", "scripts/temp_seasonal_lib.R", "scripts/temp_seasonal_rule.R",
                    "scripts/temp_baseline_lib.R", "scripts/temp_flow_forms.R", "scripts/temp_fill_validate.R",
                    # what the fits, the scores and the two readers reach in the package
                    "R/wet_air_daily.R", "R/wet_catalog.R", "R/wet_cv_folds.R", "R/wet_db_load.R", "R/wet_donor_mean.R",
                    "R/wet_hydat.R", "R/wet_segment_monthly.R", "R/wet_segment_traits.R", "R/wet_station_daily.R",
                    "R/wet_station_select.R", "R/wet_temp_fill.R", "R/wet_temp_gsdd.R")
ttc_code_sums <- function() {
  if (!all(file.exists(ttc_code_files))) {
    stop("missing: ", paste(ttc_code_files[!file.exists(ttc_code_files)], collapse = ", "), call. = FALSE)
  }
  tools::md5sum(ttc_code_files)
}
ttc_code_begin <- function(lib_md5) {
  pre <- ttc_code_sums()
  if (!identical(unname(pre[["scripts/temp_trait_candidates_lib.R"]]), unname(lib_md5))) {
    stop("scripts/temp_trait_candidates_lib.R changed between its hash and its source(): run it again", call. = FALSE)
  }
  pre
}
ttc_code_of <- function(sums) {
  d <- utils::packageDescription("gsdd")
  wet:::wet_md5_text(c(paste(ttc_code_files, unname(sums)),
                       paste("gsdd", d$Version, if (is.null(d$RemoteSha)) "no RemoteSha" else d$RemoteSha)))
}
ttc_code_loaded <- function(pre) {
  if (!identical(pre, ttc_code_sums())) {
    stop("a file ttc_code_files names changed while it was being loaded: run it again", call. = FALSE)
  }
  ttc_code_of(pre)
}
ttc_code_same <- function(md5) {
  if (!identical(ttc_code_of(ttc_code_sums()), md5)) {
    stop("a file ttc_code_files names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(md5)
}
