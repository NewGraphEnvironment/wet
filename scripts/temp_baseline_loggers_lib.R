# The logger pool's functions (#253): scripts/temp_baseline_loggers.R's frame, held-out
# predictions, scores and report, under the rule in scripts/temp_baseline_loggers_rule.R. It only
# defines. It calls scripts/temp_baseline_lib.R's functions (tb_*) and the rule's, so both are
# sourced beside it, and wet's internals, so the package is loaded by the time they run
# (tbl_code_load() does all of it). Tested by tests/testthat/test-temp_baseline_loggers_lib.R.
#
# What it reads of other scripts is taken from where it is assigned, never copied
# (tbl_code_loader()), and passed to the functions below as the environment `tk`.

# ---- sites ------------------------------------------------------------------------------------
# Every site of the rule's series, with where its placement file puts it. A placement made from
# another registry than the current one is refused.
tbl_sites <- function(versions = tbl_series) {
  do.call(rbind, lapply(names(versions), function(k) {
    reg <- wet:::wet_logger_sites(k, versions[[k]])
    f <- tbl_series_files(k, versions[[k]])
    pl <- utils::read.csv(f[["placement"]], na.strings = "", encoding = "UTF-8")
    if (!all(pl$registry_md5 == unname(tools::md5sum(f[["sites"]])))) {
      stop(f[["placement"]], " was made from another registry: place the series again", call. = FALSE)
    }
    if (!setequal(pl$station_number, reg$station_number) || anyDuplicated(pl$station_number)) {
      stop(f[["placement"]], " does not hold one row per site of its registry", call. = FALSE)
    }
    pl <- pl[match(reg$station_number, pl$station_number), ]
    data.frame(station_number = reg$station_number, series = k, name = reg$name, lon = reg$lon, lat = reg$lat,
               nearest_hydat = reg$nearest_hydat, placed = pl$placed, leg = pl$leg, snap_m = pl$distance_m,
               linear_feature_id = as.numeric(pl$linear_feature_id), unplaced = pl$reason)
  }))
}
# the tracked files of a series version that decide its sites and its days
tbl_series_files <- function(series, version) {
  # one name at a time: system.file() leaves an absent file out of its answer
  f <- vapply(c(manifest = "", sites = "_sites", placement = "_placement", clock = "_clock"), function(x) {
    wet:::wet_logger_path(sprintf("%s_%s%s.csv", series, version, x))
  }, character(1))
  if (!all(nzchar(f[c("manifest", "sites", "placement")]))) {
    stop("the series ", series, " ", version, " lacks a manifest, registry or placement file", call. = FALSE)
  }
  f[nzchar(f)]
}

# Distances in km, sites x stations, in BC Albers.
tbl_distance_km <- function(sites, stations) {
  xy <- function(d) {
    sf::st_coordinates(sf::st_transform(sf::st_as_sf(d[c("lon", "lat")], coords = c("lon", "lat"), crs = 4326), 3005))
  }
  a <- xy(sites)
  b <- xy(stations)
  out <- sqrt(outer(a[, 1], b[, 1], "-")^2 + outer(a[, 2], b[, 2], "-")^2) / 1000
  dimnames(out) <- list(sites$station_number, stations$station_number)
  out
}
# is each distance within the rule's: exactly tbl_near_km is
tbl_near <- function(km) km <= tbl_near_km

# A site's fold: the WSC sub-sub-drainage of its nearest HYDAT station, as wet_cv_folds() cuts a
# gauge's own number.
tbl_fold <- function(nearest_hydat) {
  bad <- is.na(nearest_hydat) | !grepl("^[0-9]{2}[A-Z]{2}[0-9]{3}$", nearest_hydat)
  if (any(bad)) stop("not a HYDAT station number: ", paste(nearest_hydat[bad], collapse = ", "), call. = FALSE)
  substr(nearest_hydat, 1, 4)
}

# related[i, j]: gauge j is upstream or downstream of site i by the FWA codes of their
# fundamental watersheds, or on the same one.
tbl_related <- function(sites, gauges) {
  out <- matrix(FALSE, nrow(sites), nrow(gauges), dimnames = list(sites$station_number, gauges$station_number))
  for (i in seq_len(nrow(sites))) {
    w <- sites$wscode[i]
    l <- sites$localcode[i]
    up <- wet:::wet_fwa_upstream(w, l, gauges$wscode, gauges$localcode)
    down <- vapply(seq_len(nrow(gauges)), function(j) {
      wet:::wet_fwa_upstream(gauges$wscode[j], gauges$localcode[j], w, l)
    }, logical(1))
    out[i, ] <- up | down
  }
  out
}

# Each segment's fundamental watershed, that watershed's FWA codes (as wet_station_snap() gives a
# gauge's), and whether the segment is on that watershed's own line (`own_line`, the expression
# of scripts/pcic_routed_lib.R over s and w).
tbl_segments_sql <- function(ids, own_line) {
  sprintf("
    SELECT s.linear_feature_id::double precision AS linear_feature_id, s.stream_order, s.edge_type,
           l.watershed_feature_id, w.wscode_ltree::text AS wscode, w.localcode_ltree::text AS localcode,
           %s AS own_line
    FROM whse_basemapping.fwa_stream_networks_sp s
    LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    LEFT JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
    WHERE s.linear_feature_id IN (%s)
    ORDER BY s.linear_feature_id, l.watershed_feature_id", own_line,
    paste(sprintf("%.0f", sort(unique(ids))), collapse = ", "))
}

# ---- the held-out predictions -----------------------------------------------------------------
# theta at sites that never train, by tb_predict(), in one pool:
#   blocked    site i is predicted from the training rows whose fold is not fold_new[i]
#   leakfree   from those less the rows related to it, related_new[i, ]
# `x`, `th` and `fold` have a row per training station, `x_new`, `fold_new` and `related_new` a
# row per site, and related_new a column per training station. Returns what tb_cv() does: per
# method a list(mean, sd, df) with a row per site. A training row passed as a site gets
# tb_cv()'s own prediction. A site whose fold no training row has trains on every row.
tbl_cv_test <- function(x, th, fold, x_new, fold_new, related_new, pool = c("blocked", "leakfree"),
                        methods = tb_methods) {
  pool <- match.arg(pool)
  x <- as.matrix(x)
  th <- as.matrix(th)
  x_new <- as.matrix(x_new)
  n <- nrow(x)
  m <- nrow(x_new)
  if (nrow(th) != n || length(fold) != n || length(fold_new) != m || !identical(colnames(x), colnames(x_new)) ||
        !identical(dim(related_new), c(m, n))) {
    stop("x, th, fold, x_new, fold_new and related_new do not line up", call. = FALSE)
  }
  named <- function(a, b) is.null(a) || is.null(b) || identical(a, b)
  if (!named(rownames(x), colnames(related_new)) || !named(rownames(x_new), rownames(related_new)) ||
        !named(rownames(x), rownames(th))) {
    stop("the rows of x, th, x_new and related_new are not in one order", call. = FALSE)
  }
  if (anyNA(fold) || anyNA(fold_new) || anyNA(related_new) || !is.logical(related_new)) {
    stop("fold, fold_new and related_new must be complete", call. = FALSE)
  }
  blank <- matrix(NA_real_, m, ncol(th), dimnames = list(rownames(x_new), colnames(th)))
  out <- stats::setNames(lapply(methods, function(k) list(mean = blank, sd = blank, df = rep(NA_real_, m))), methods)
  for (i in seq_len(m)) {
    tr <- tbl_train(fold, fold_new[i], related_new[i, ], pool)
    for (k in methods) {
      r <- tb_predict(k, x[tr, , drop = FALSE], th[tr, , drop = FALSE], x_new[i, , drop = FALSE])
      out[[k]]$mean[i, ] <- r$mean
      out[[k]]$sd[i, ] <- r$sd
      out[[k]]$df[i] <- r$df
    }
  }
  out
}
# the training rows of one site in one pool
tbl_train <- function(fold, fold_site, related_site, pool) {
  tr <- fold != fold_site
  if (pool == "leakfree") tr <- tr & !related_site
  unname(tr)
}

# ---- seasons ----------------------------------------------------------------------------------
# The shoulders-only seasons of `water` (station_number, date): a season outside `ty` (the truth
# years and the seasons dropped for reading one value), with an observed day, whose every missing
# day is one of `hidden_days`' (scripts/temp_fill_validate.R) "shoulders".
tbl_shoulders <- function(water, ty, hidden_days) {
  truth <- paste(ty$station_number, ty$year)
  none <- data.frame(station_number = character(), year = integer())
  out <- lapply(split(water$date, water$station_number, drop = TRUE), function(d) {
    y <- sort(unique(as.integer(format(d, "%Y"))))
    y[vapply(y, function(k) {
      season <- seq(as.Date(paste0(k, "-03-01")), as.Date(paste0(k, "-11-30")), by = "day")
      miss <- season[!season %in% d]
      length(miss) < length(season) && all(miss %in% hidden_days(k, "shoulders"))
    }, logical(1))]
  })
  out <- rbind(none, data.frame(station_number = rep(names(out), lengths(out)),
                                year = as.integer(unlist(out, use.names = FALSE))))
  out <- out[!paste(out$station_number, out$year) %in% truth, ]
  rownames(out) <- NULL
  out
}

# ---- the frame --------------------------------------------------------------------------------
# Every site with its gauge distance, watershed, traits, record and the first reason that drops
# it, in the rule's order. `sites` is tbl_sites()'s, `segments` tbl_segments_sql()'s rows, `up`
# the province run's upstream means at their watersheds (upstream_read()), `gl` and `lk` the
# glacier and lake area per fundamental watershed, `gauges` the gauge frame's stations, `water`
# and `air` the sites' days.
tbl_frame <- function(sites, segments, up, gl, lk, gauges, water, air, tk) {
  if (anyDuplicated(segments$linear_feature_id)) stop("a segment has two fundamental watersheds", call. = FALSE)
  lost <- setdiff(sites$linear_feature_id[sites$placed], segments$linear_feature_id)
  if (length(lost)) stop("not an FWA segment: ", paste(lost, collapse = ", "), call. = FALSE)
  d <- sites
  i <- match(d$linear_feature_id, segments$linear_feature_id)
  cols <- c("stream_order", "edge_type", "watershed_feature_id", "wscode", "localcode", "own_line")
  d[cols] <- segments[i, cols]
  j <- match(d$watershed_feature_id, up$watershed_feature_id)
  d[setdiff(names(up), "watershed_feature_id")] <- up[j, setdiff(names(up), "watershed_feature_id")]
  d$area_km2 <- d$upstream_area_m2 / 1e6
  d$log_area <- log10(d$area_km2)
  has_ws <- d$placed & !is.na(d$watershed_feature_id) & !is.na(d$wscode) & !is.na(d$localcode)
  if (any(has_ws & is.na(j))) stop("a placed site's watershed has no upstream mean", call. = FALSE)
  d$glacier <- tk$cover(gl, "glacier_m2", d$wscode, d$localcode, d$upstream_area_m2, has_ws)
  d$lake_cover <- tk$cover(lk, "lake_m2", d$wscode, d$localcode, d$upstream_area_m2, has_ws)

  km <- tbl_distance_km(d, gauges)
  near <- max.col(-km, ties.method = "first")
  d$near_gauge <- gauges$station_number[near]
  d$near_km <- km[cbind(seq_len(nrow(d)), near)]
  d$fold <- tbl_fold(d$nearest_hydat)
  d$n_fold <- vapply(d$fold, function(f) sum(gauges$fold == f), integer(1), USE.NAMES = FALSE)
  related <- matrix(FALSE, nrow(d), nrow(gauges), dimnames = list(d$station_number, gauges$station_number))
  related[has_ws, ] <- tbl_related(d[has_ws, ], gauges)

  # every placed site's own fit, as wet_temp_fill() makes it with no screen
  water <- water[water$station_number %in% d$station_number[d$placed], ]
  prep <- wet:::wet_fill_prepare(water, air, NULL, NULL, NULL, 365, 0.1^2)
  n_kept <- function(x) as.integer(table(factor(x$station_number, levels = d$station_number)))
  d$n_days <- n_kept(water)
  seasons <- tk$truth_split(water, tk$truth_years(water))
  ty <- seasons$kept[order(seasons$kept$station_number, seasons$kept$year), ]
  d$n_years <- n_kept(ty)

  miss <- !stats::complete.cases(d[tb_traits])
  why <- ifelse(!d$placed, paste("not placed:", d$unplaced),
         ifelse(tbl_near(d$near_km), sprintf("%.2f km from %s, a gauge the frame keeps", d$near_km, d$near_gauge),
         ifelse(!has_ws, "its segment has no fundamental watershed",
         ifelse(!d$own_line %in% TRUE, "its segment is not on its watershed's own line",
         ifelse(!(d$bc_fraction >= tk$min_frac) %in% TRUE,
                sprintf("%.0f %% of the basin inside BC", 100 * d$bc_fraction),
         ifelse(!(d$coverage >= tk$min_frac) %in% TRUE,
                sprintf("%.0f %% of the basin on the grids", 100 * d$coverage),
         ifelse(miss, "a trait is missing",
         ifelse(d$station_number %in% prep$air_gap, "a hole in its air",
         ifelse(!d$station_number %in% prep$fit_st, "too little record to fit",
         ifelse(d$n_years == 0, tbl_no_truth, ""))))))))))
  stopifnot(!anyNA(why))
  d$reason <- why
  d$kept <- why == ""
  rownames(d) <- NULL
  list(sites = d, related = related, truth = ty[ty$station_number %in% d$station_number[d$kept], ],
       stuck = seasons$stuck, prep = prep, water = water, all_truth = ty)
}
tbl_no_truth <- "no truth year"

# The trait path, held to the gauge frame: a placed site on the very segment a kept gauge is on
# must get that gauge's watershed, codes, traits and related gauges exactly (the gauge itself
# aside, which the frame does not call related to itself). Returns the gauges it held.
tbl_identity <- function(d, related, fr) {
  g <- fr$stations
  at <- match(d$linear_feature_id, g$linear_feature_id)
  hit <- which(d$placed & !is.na(at))
  for (i in hit) {
    k <- at[i]
    cols <- c("watershed_feature_id", "wscode", "localcode", tb_traits, "bc_fraction", "coverage", "area_km2")
    bad <- cols[!vapply(cols, function(v) isTRUE(all.equal(d[[v]][i], g[[v]][k], tolerance = 0)), logical(1))]
    row <- related[i, ]
    if (!row[[k]]) bad <- c(bad, "its own gauge is not related")
    row[[k]] <- FALSE
    if (!identical(row, fr$related[k, ])) bad <- c(bad, "related")
    if (length(bad)) {
      stop(d$station_number[i], " is on ", g$station_number[k], "'s segment and differs from its row in the frame: ",
           paste(bad, collapse = ", "), call. = FALSE)
    }
  }
  unique(g$station_number[at[hit]])
}

# The gauges through the logger's own functions: the frame's related pairs rebuilt by
# tbl_related(), and every gauge passed to tbl_cv_test() as a site, held to the stored tb_cv()
# predictions (`cv`, per pool and method) to 1e-10.
tbl_gauges_same <- function(fr, cv) {
  g <- fr$stations
  rel <- tbl_related(g, g)
  diag(rel) <- FALSE
  if (!identical(rel, fr$related)) stop("tbl_related() does not rebuild the frame's related pairs", call. = FALSE)
  x <- tbl_x(g)
  th <- tbl_gauge_theta(fr)
  for (p in tb_pools) {
    got <- tbl_cv_test(x, th, g$fold, x, g$fold, fr$related, p)
    for (m in tb_methods) for (w in c("mean", "sd", "df")) {
      ok <- all.equal(unname(got[[m]][[w]]), unname(cv[[p]][[m]][[w]]), tolerance = 1e-10)
      if (!isTRUE(ok)) stop("a gauge passed as a site is not predicted as stored: ", p, " ", m, " ", w, call. = FALSE)
    }
  }
  invisible(TRUE)
}
tbl_x <- function(d) {
  x <- as.matrix(d[tb_traits])
  rownames(x) <- d$station_number
  x
}
tbl_gauge_theta <- function(fr) {
  p <- as.matrix(fr$fit[c("a1", "a2", "a3")])
  rownames(p) <- fr$fit$station_number
  tb_theta(p)
}

# ---- running and scoring ----------------------------------------------------------------------
# The gauge pool's stored scores as the transfer and the context read them: `scores` is
# data/temp_baseline/scores_<frame>.rds.
tbl_gauge_pool <- function(scores) {
  runs <- tbl_run_names()
  st <- tb_statistic(scores$scores, runs)
  list(statistic = st$statistic, by_station = st$by_station, scores = tbl_candidates(st$statistic),
       benchmark = st$statistic[["benchmark"]])
}
tbl_run_names <- function() c("benchmark", paste(rep(tb_pools, each = length(tb_methods)), tb_methods))
tbl_candidates <- function(statistic) {
  out <- data.frame(candidate = rep(tb_methods, length(tb_pools)), pool = rep(tb_pools, each = length(tb_methods)))
  out$gsdd_mae <- unname(statistic[paste(out$pool, out$candidate)])
  out
}

# Everything the rule reads and prints, from the frame `f` (tbl_frame()), the gauge frame `fr`
# and the gauge pool (tbl_gauge_pool()). No file, no database, no archive.
tbl_score <- function(f, fr, gauge, tk) {
  d <- f$sites
  g <- fr$stations
  # predicted: the kept sites, and those only a truth year short, for their shoulders-only seasons
  p <- d[d$reason %in% c("", tbl_no_truth), ]
  if (!any(p$kept)) stop("no logger site is kept", call. = FALSE)
  own <- t(vapply(p$station_number, function(s) f$prep$open[[s]]$par, numeric(3)))
  x <- tbl_x(p)
  th <- tbl_gauge_theta(fr)
  rel <- f$related[p$station_number, , drop = FALSE]
  runs <- list(benchmark = tb_theta(own))
  for (k in tb_pools) {
    cv <- tbl_cv_test(tbl_x(g), th, g$fold, x, p$fold, rel, k)
    for (m in tb_methods) runs[[paste(k, m)]] <- cv[[m]]$mean
  }
  runs <- runs[tbl_run_names()]
  series <- f$prep$series[p$station_number]
  par_of <- function(w, i) tb_theta_inv(runs[[w]][i, , drop = FALSE])[1, ]

  sc <- do.call(rbind, lapply(which(p$kept), function(i) {
    z <- series[[i]]
    s <- p$station_number[i]
    years <- f$truth$year[f$truth$station_number == s]
    # the benchmark is the fit wet_fill_prepare() made: the same error over every observed day
    o <- !is.na(z$y)
    stopifnot(isTRUE(all.equal(sqrt(mean((tb_run(z, par_of("benchmark", i))[o] - z$y[o])^2)),
                               f$prep$open[[s]]$rmse, tolerance = 1e-10)))
    obs <- tb_gsdd_observed(z, years, tk$gsdd_year)
    do.call(rbind, lapply(names(runs), function(w) {
      cbind(station_number = s, run = w, tb_score(z, tb_run(z, par_of(w, i)), years, tk$gsdd_year), gsdd_obs = obs)
    }))
  }))
  stat <- tb_statistic(sc, names(runs))
  b <- stat$by_station
  scored <- p[match(rownames(b), p$station_number), ]
  verdict <- tbl_verdict(tbl_candidates(stat$statistic), stat$statistic[["benchmark"]], gauge$scores, gauge$benchmark,
                         nrow(b))

  e <- stat$scores
  e$err <- e$gsdd - e$gsdd_obs
  over <- function(v) unname(tapply(v, e$run, mean)[names(runs)])
  summ <- data.frame(run = names(runs), gsdd_mae = unname(stat$statistic[names(runs)]),
                     gsdd_mae_median_site = unname(apply(b, 2, stats::median)), gsdd_mae_site_year = over(abs(e$err)),
                     gsdd_bias = over(e$err), rmse = over(e$rmse), bias = over(e$bias),
                     gauge_pool = unname(gauge$statistic[names(runs)]))
  summ$less_gauge <- summ$gsdd_mae - summ$gauge_pool

  sh <- tbl_shoulders(f$water[f$water$station_number %in% p$station_number, ], rbind(f$all_truth, f$stuck),
                      tk$hidden_days)
  sh_rmse <- vapply(names(runs), function(w) {
    mean(vapply(seq_len(nrow(sh)), function(k) {
      i <- match(sh$station_number[k], p$station_number)
      z <- series[[i]]
      tbl_season_rmse(z, tb_run(z, par_of(w, i)), sh$year[k])
    }, numeric(1)))
  }, numeric(1))

  a <- gauge$by_station[g$station_number[g$area_km2 >= min(scored$area_km2) & g$area_km2 <= max(scored$area_km2)], ,
                        drop = FALSE]
  base <- paste(tb_pools, verdict$baseline)
  scored$n_related <- rowSums(f$related[scored$station_number, , drop = FALSE])
  scored$near_related <- f$related[cbind(scored$station_number, scored$near_gauge)]
  list(frame = f, predicted = p, scored = scored, stat = stat, summary = summ, verdict = verdict,
       gauge_range = list(n = nrow(a), statistic = colMeans(a)),
       boot = tbl_boot(b[, base, drop = FALSE], gauge$statistic[base]),
       shoulders = sh, shoulders_rmse = sh_rmse, theta = runs, scores = sc)
}
# daily RMSE over a season's observed days
tbl_season_rmse <- function(series, s, year) {
  i <- series$date >= as.Date(paste0(year, "-03-01")) & series$date <= as.Date(paste0(year, "-11-30")) &
    !is.na(series$y)
  if (!any(i)) stop("no observed day in the season of ", year, call. = FALSE)
  sqrt(mean((s[i] - series$y[i])^2))
}

# The transfer difference's bootstrap interval: the scored sites (rows of `b`, a column per pool)
# resampled with replacement, the gauge pool's statistic held fixed; tb_level wide, percentiles.
tbl_boot <- function(b, gauge) {
  stopifnot(identical(colnames(b), names(gauge)))
  withr::with_seed(tbl_boot_seed, {
    i <- matrix(sample.int(nrow(b), nrow(b) * tbl_boot_n, replace = TRUE), nrow(b))
  })
  q <- c((1 - tb_level) / 2, 1 - (1 - tb_level) / 2)
  vapply(colnames(b), function(k) {
    stats::quantile(colMeans(matrix(b[i, k], nrow(b))) - gauge[[k]], q, names = FALSE)
  }, numeric(2))
}

# ---- the report -------------------------------------------------------------------------------
tbl_order_bin <- function(x) ifelse(x >= 5, "5 and over", "1 to 4")
# terciles by rank, ties in row order, so two sites on one segment cannot leave a class empty
tbl_tercile <- function(a) c("smallest", "middle", "largest")[ceiling(3 * rank(a, ties.method = "first") / length(a))]

tbl_breakdown <- function(b, class, levels = sort(unique(class))) {
  out <- do.call(rbind, lapply(intersect(levels, class), function(g) {
    data.frame(class = g, sites = sum(class == g), t(colMeans(b[class == g, , drop = FALSE])), check.names = FALSE)
  }))
  names(out) <- tbl_short(names(out))
  out
}
tbl_short <- function(x) sub("^blocked ", "b.", sub("^leakfree ", "lf.", x))

# The report's lines, from tbl_score()'s result; `head` is what the script says of its inputs.
tbl_report <- function(r, head) {
  fmt <- function(x, digits = 4) utils::capture.output(print(x, row.names = FALSE, digits = digits))
  num <- function(x) formatC(x, format = "f", digits = 1)
  d <- r$frame$sites
  s <- r$scored
  b <- r$stat$by_station
  v <- r$verdict
  drop <- d[!d$kept, c("station_number", "name", "n_days", "n_years", "reason")]
  stuck <- r$frame$stuck
  twin <- d$linear_feature_id[d$kept]
  twin <- d$kept & d$linear_feature_id %in% twin[duplicated(twin)]
  site <- data.frame(site = s$station_number, name = substr(s$name, 1, 40), order = s$stream_order, edge = s$edge_type,
                     km2 = round(s$area_km2), leg = s$leg, fold = s$fold, in_fold = s$n_fold, related = s$n_related,
                     years = as.integer(table(factor(sub(" .*", "", r$stat$paired), levels = s$station_number))),
                     round(b, 1), check.names = FALSE, row.names = NULL)
  names(site) <- tbl_short(names(site))
  area <- tbl_tercile(s$area_km2)
  lv <- c("smallest", "middle", "largest")
  rng <- vapply(lv, function(k) paste(format(round(range(s$area_km2[area == k])), trim = TRUE), collapse = " to "), "")
  area_l <- sprintf("%s (%s km2)", lv, rng)
  c("The whole-station temperature baseline on the small-stream logger sites (#253): sites that never train",
    head, "",
    sprintf(paste("sites %d; placed %d; kept %d, truth station-years %d; scored %d on %d station-years;",
                  "left out (no GSDD in some series) %d"), nrow(d), sum(d$placed), sum(d$kept),
            nrow(r$frame$truth), nrow(s), length(r$stat$paired), r$stat$left_out),
    sprintf("truth years dropped as a sensor reading one value: %d", nrow(stuck)),
    sprintf("kept sites by the leg that placed them: %s",
            paste(names(table(d$leg[d$kept])), table(d$leg[d$kept]), collapse = ", ")),
    sprintf("kept sites sharing a segment, all of them in: %s",
            if (any(twin)) paste(d$station_number[twin], collapse = ", ") else "none"),
    sprintf("scored sites whose fold holds no gauge, so every gauge trains in the blocked pool: %d",
            sum(s$n_fold == 0)),
    sprintf(paste("scored sites whose nearest frame gauge is neither upstream nor downstream of them,",
                  "nor on their watershed: %d of %d"),
            sum(!s$near_related), nrow(s)),
    "",
    "## Scores by run (GSDD in degC-days, daily RMSE and bias in degC)",
    "gsdd_mae is the rule's statistic: the mean over sites of each site's mean absolute GSDD error; gauge_pool",
    "is the same at the gauges (data/checks/temp_baseline.txt); b. is blocked, lf. the leak-free pool below",
    fmt(r$summary), "",
    "## The rule's outcomes", v$text, "",
    "## Beside the rule, deciding nothing",
    if (v$enough) {
      sprintf(paste("%d %% bootstrap interval on the transfer difference (%d resamples of the sites):",
                    "%s to %s blocked, %s to %s leak-free"), round(100 * tb_level), tbl_boot_n,
              num(r$boot[1, 1]), num(r$boot[2, 1]), num(r$boot[1, 2]), num(r$boot[2, 2]))
    },
    sprintf("gauge pool at the %d gauges whose upstream area is inside the scored sites' range (%s to %s km2):",
            r$gauge_range$n, num(min(s$area_km2)), num(max(s$area_km2))),
    fmt(stats::setNames(data.frame(t(r$gauge_range$statistic)), tbl_short(names(r$gauge_range$statistic)))),
    if (nrow(r$shoulders)) {
      c(sprintf("mean daily RMSE on the observed days of a season, over the %d shoulders-only seasons at %d sites:",
                nrow(r$shoulders), length(unique(r$shoulders$station_number))),
        fmt(stats::setNames(data.frame(t(r$shoulders_rmse)), tbl_short(names(r$shoulders_rmse))), 3))
    } else {
      "no shoulders-only season"
    },
    "",
    "## GSDD mean absolute error by site, by series (degC-days)", fmt(tbl_breakdown(b, s$series)), "",
    "## GSDD mean absolute error by site, by stream order (degC-days)",
    fmt(tbl_breakdown(b, tbl_order_bin(s$stream_order))), "",
    "## GSDD mean absolute error by site, by tercile of upstream area (degC-days)",
    fmt(tbl_breakdown(b, area_l[match(area, lv)], area_l)), "",
    "## Scored sites (in_fold: the gauges of its fold; related: the gauges above, below or on its watershed)",
    fmt(site), "",
    sprintf("## Dropped sites (%d)", nrow(drop)), if (nrow(drop)) fmt(drop) else "none")
}

# ---- what a run reads -------------------------------------------------------------------------
# An expression whose every warning stops the run: a failed series read and a cell with no air
# come back as warnings.
tbl_strict <- function(expr) {
  withCallingHandlers(expr, warning = function(w) stop("a warning while reading: ", conditionMessage(w), call. = FALSE))
}

# The rule's inputs, held before anything is read: the gauge frame, wet's pinned series versions
# (a series wet gains later is not in the pool) and their tracked files, and cd and gsdd, each as
# installed and as the gauges' `report` names it.
tbl_inputs_fixed <- function(frame, report, versions = wet:::wet_logger_versions,
                             cd = as.character(utils::packageVersion("cd")),
                             gsdd = as.character(utils::packageVersion("gsdd"))) {
  if (!identical(frame, tbl_gauge_frame)) {
    stop("the rule names gauge frame ", tbl_gauge_frame, ", not ", frame, call. = FALSE)
  }
  if (!identical(versions[names(tbl_series)], tbl_series)) {
    stop("wet reads other versions of the rule's series: ", paste(names(versions), versions, collapse = ", "),
         call. = FALSE)
  }
  if (!identical(tbl_series_md5_of(), tbl_series_md5)) {
    stop("a tracked file of the rule's series changed since it was registered", call. = FALSE)
  }
  txt <- readLines(report)
  read <- sub("^inputs .*_cd([0-9.]+)[.]rds [(]md5 ([0-9a-f]+)[)]$", "\\1 \\2", grep("^inputs ", txt, value = TRUE))
  if (!identical(cd, tbl_cd) || !identical(read, paste(tbl_cd, tbl_gauge_air_md5))) {
    stop("the rule's air is cd ", tbl_cd, "'s: installed ", cd, ", and the gauges' was read with ",
         paste(read, collapse = ", "), call. = FALSE)
  }
  if (!identical(gsdd, tbl_gsdd) || !identical(grep("^gsdd ", txt, value = TRUE), paste("gsdd", tbl_gsdd))) {
    stop("the rule's GSDD is gsdd ", tbl_gsdd, "'s: installed ", gsdd, call. = FALSE)
  }
  invisible(TRUE)
}
tbl_series_md5_of <- function(series = tbl_series) {
  f <- unlist(lapply(names(series), function(k) unname(tbl_series_files(k, series[[k]]))))
  wet:::wet_md5_text(paste(basename(f), unname(tools::md5sum(f))))
}

# The cube build the sites' `air` was read from is the gauges': each year of the two carries one
# checksum, and the same one. `gauge_air` is the gauges' air cache.
tbl_same_build <- function(air, gauge_air) {
  of <- function(a) {
    k <- unique(data.frame(year = format(a$date, "%Y"), checksum = a$checksum))
    k <- k[order(k$year, k$checksum), ]
    if (!nrow(k) || anyNA(k) || anyDuplicated(k$year)) {
      stop("a year of the air is not of one known build", call. = FALSE)
    }
    stats::setNames(k$checksum, k$year)
  }
  ours <- of(air)
  theirs <- of(gauge_air)
  if (!identical(ours, theirs)) {
    y <- union(names(ours), names(theirs))
    stop("the sites' air is from another cube build than the gauges' in ",
         paste(y[!mapply(identical, unname(ours[y]), unname(theirs[y]))], collapse = ", "), call. = FALSE)
  }
  invisible(TRUE)
}

# The key of the sites' inputs: the series' tracked files, the code that reads and makes days of
# them (the script's own calls among it), the window, cd's version and the segments' query. The
# atlas rows the query returns are not in it: the report prints the inputs' md5, which they move.
tbl_key <- function(sql) {
  f <- c("scripts/temp_baseline_loggers.R", grep("^R/", tbl_code_files, value = TRUE))
  substr(wet:::wet_md5_text(c(tbl_series_md5_of(), paste(f, unname(tools::md5sum(f))), tbl_window, sql,
                              paste("cd", tbl_cd, tbl_gauge_air_md5))), 1, 10)
}

# The inputs are this key's, hold some water and some air for every placed site, and no logger
# day twice or without a mean. It does not check their values: the md5 in the report names them.
tbl_inputs_whole <- function(inputs, key, placed) {
  if (!identical(inputs$key, key)) stop("the inputs are another run's: ", inputs$key, call. = FALSE)
  id <- placed$station_number
  w <- inputs$water
  lost <- setdiff(id, w$station_number)
  if (length(lost)) stop("no water read for ", paste(lost, collapse = ", "), call. = FALSE)
  if (anyNA(w$t_mean_c) || anyDuplicated(w[c("station_number", "date")])) {
    stop("a logger day with no mean, or twice", call. = FALSE)
  }
  lost <- setdiff(id, inputs$air$id[!is.na(inputs$air$value)])
  if (length(lost)) stop("no air read for ", paste(lost, collapse = ", "), call. = FALSE)
  invisible(TRUE)
}

# The gauge pool's stored scores, refused unless they are this frame's and this code's, `report`
# is HEAD's copy and prints them, and the rule on them names the baseline they store.
tbl_gauge_held <- function(gs, fr, code, report) {
  if (!identical(gs$frame, fr$key) || !identical(gs$code, code)) {
    stop("the gauge scores are another run's: frame ", gs$frame, ", code ", gs$code, call. = FALSE)
  }
  if (!tb_committed(report)) stop(report, " is not committed as it stands", call. = FALSE)
  txt <- readLines(report)
  # as scripts/temp_baseline.R prints its table and its verdict
  old <- options(width = 200)
  on.exit(options(old))
  said <- c(paste("frame:", fr$key), paste("code:", code),
            utils::capture.output(print(gs$summary, row.names = FALSE, digits = 3)), gs$verdict$text)
  if (!all(said %in% txt)) {
    stop(report, " does not report the stored gauge scores: ", said[!said %in% txt][1], call. = FALSE)
  }
  g <- tbl_gauge_pool(gs)
  if (!isTRUE(all.equal(unname(g$statistic), gs$summary$gsdd_mae[match(names(g$statistic), gs$summary$run)],
                        tolerance = 1e-12))) {
    stop("the stored gauge statistics are not their own scores'", call. = FALSE)
  }
  if (!identical(tb_verdict(g$scores, g$benchmark)$baseline, gs$verdict$baseline)) {
    stop("the gauge rule on the stored scores does not name the stored baseline", call. = FALSE)
  }
  g
}

# ---- the code a score depends on --------------------------------------------------------------
# What the logger script sources and takes and the R/ files the wet objects it reaches live in,
# less tb_code_files, whose own md5 the report names beside this one's.
tbl_code_lib <- "scripts/temp_baseline_loggers_lib.R"
tbl_code_files <- c(tbl_code_lib, "scripts/temp_baseline_loggers.R", "scripts/temp_baseline_loggers_rule.R",
                    "scripts/temp_baseline_traits.R", "scripts/pcic_routed_lib.R", "scripts/wb_fit_lib.R",
                    "R/wet_logger_daily.R", "R/wet_temp_daily.R", "R/wet_bcenv.R", "R/wet_station_daily.R")
tbl_code_md5_of <- function(md5) wet:::wet_md5_text(paste(tbl_code_files, unname(md5)))
tbl_code_md5 <- function(root = ".") {
  f <- file.path(root, tbl_code_files)
  if (!all(file.exists(f))) stop("missing: ", paste(f[!file.exists(f)], collapse = ", "), call. = FALSE)
  tbl_code_md5_of(tools::md5sum(f))
}
# Load what a run needs, as tb_code_load() does and through it, and return the two md5s of what
# was loaded. The caller hashes both libs before sourcing them and passes those md5s in. The
# loader takes from a file of tb_code_files too, after tb_code_load() has closed its own check,
# so the files of both lists are hashed around all of it.
tbl_code_load <- function(lib_md5, tb_lib_md5, envir = parent.frame(), load = tbl_code_loader, tb_load = tb_code_load) {
  both <- c(tbl_code_files, tb_code_files)
  pre <- tools::md5sum(both)
  if (anyNA(pre)) stop("missing: ", paste(both[is.na(pre)], collapse = ", "), call. = FALSE)
  if (!identical(unname(pre[[tbl_code_lib]]), unname(lib_md5))) {
    stop(tbl_code_lib, " changed between its hash and its source(): run it again", call. = FALSE)
  }
  gauge <- tb_load(tb_lib_md5, envir)
  load(envir)
  if (!identical(pre, tools::md5sum(both))) {
    stop("a file tbl_code_md5() or tb_code_md5() names changed while it was being loaded: run it again",
         call. = FALSE)
  }
  list(gauge = gauge, logger = tbl_code_md5_of(pre[tbl_code_files]))
}
# The rule into `envir`, and beside it `tk`, the environment holding what is taken from the
# scripts that own it.
tbl_code_loader <- function(envir) {
  sys.source("scripts/temp_baseline_loggers_rule.R", envir = envir)
  tk <- new.env(parent = envir)
  tb_take("scripts/temp_fill_validate.R", c("truth_years", "shapes", "hidden_days", "gsdd_year", "held_md5"), tk)
  tb_take("scripts/temp_baseline_traits.R", c("stuck_sd", "truth_split", "min_frac", "upstream_read", "cover"), tk)
  tb_take("scripts/pcic_routed_lib.R", "routed_own_line_sql", tk)
  tb_take("scripts/wb_fit_lib.R", "wb_key_dir", tk)
  assign("tk", tk, envir = envir)
}
tbl_code_same <- function(md5) {
  tb_code_same(md5$gauge)
  if (!identical(tbl_code_md5(), md5$logger)) {
    stop("a file tbl_code_md5() names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(md5)
}
