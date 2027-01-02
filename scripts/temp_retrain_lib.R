# Shared by the retraining's two scripts (#428): scripts/temp_retrain_inputs.R (the stations, their
# days, air and own fits) and scripts/temp_retrain.R (the scores and the choice). It only defines;
# trn_load() brings in the package, the baseline's libs and the rule, none of them edited here. The
# rule and the simpler model are scripts/temp_retrain_rule.R. Tested by
# tests/testthat/test-temp_retrain_lib.R.
#
# No PSF station is named, placed or quoted here or in a report: its files are read from
# WET_PSF_DIR, and what is printed is counts and scores of at least trn_least sites.

trn_rule_file <- "scripts/temp_retrain_rule.R"
trn_rule_commit <- "ad58f0501846a2353778994bd7f841818bb86689"   # the rule with its Amendment 1
trn_least <- 5L            # the fewest sites a printed class holds
trn_min_days <- 365L       # observed days with air an air2stream fit needs, as wet_temp_fill() asks
# the catchment tree's parts, as its tracked report names them
trn_catchment_md5 <- "9e1dbd86c6d8a9e4d032401185249c1e"

# The data root, the main checkout's data/ when this runs from a worktree, and PSF's files.
trn_root <- function() Sys.getenv("WET_DATA_ROOT", "data")
trn_psf_dir <- function() {
  d <- Sys.getenv("WET_PSF_DIR")
  if (!nzchar(d) || !dir.exists(d)) stop("WET_PSF_DIR must name the directory of PSF's files", call. = FALSE)
  d
}

# Everything a run or one of its workers loads, into `envir`; `tk` holds what is taken from the
# scripts that own it.
trn_load <- function(envir = globalenv()) {
  suppressMessages(devtools::load_all(quiet = TRUE))
  sys.source("scripts/temp_baseline_lib.R", envir = envir)
  sys.source("scripts/temp_baseline_loggers_rule.R", envir = envir)
  sys.source("scripts/temp_baseline_loggers_lib.R", envir = envir)
  sys.source("scripts/temp_retrain_rule.R", envir = envir)
  tk <- new.env(parent = envir)
  envir$tb_take("scripts/temp_fill_validate.R",
                c("held_md5", "truth_years", "gsdd_year", "fill_read_date", "fill_files"), tk)
  envir$tb_take("scripts/temp_baseline_traits.R", c("stuck_sd", "truth_split", "min_frac"), tk)
  envir$tb_take("scripts/pcic_routed_lib.R", "routed_own_line_sql", tk)
  assign("tk", tk, envir = envir)
  invisible(TRUE)
}

# A file of the rule's list, refused unless it is the one the rule names.
trn_held <- function(path, inputs = trn_inputs) {
  want <- inputs[basename(path)]
  if (is.na(want)) stop(basename(path), " is not one of the rule's inputs", call. = FALSE)
  if (!file.exists(path)) stop("absent: ", basename(path), call. = FALSE)
  if (!identical(unname(tools::md5sum(path)), unname(want))) {
    stop(basename(path), " is not the file the rule was registered on", call. = FALSE)
  }
  path
}

# ---- the gauges with no reach ---------------------------------------------------------------
# Gauges the station table could not place, because the atlas's area is over 10 % from HYDAT's gross
# drainage area or there is none. Each was read against the atlas on 2027-01-02 and is placed on the
# stream its name gives (rg_snap_pick() with no area).
trn_named <- c("07FA008", "08HA016", "08HA068", "08MA003", "08ME030", "08NM242", "08NM249", "08NM250", "08NN029")
# ... and those on a stream of their name that stay out, each with its reason
trn_named_out <- c(
  "08ME003" = "its reach takes in Cayoosh Creek, which the gauge does not",
  "08NK031" = "a dam's forebay, not a stream"
)

# ---- who trains, who is tested --------------------------------------------------------------
# The first reason that keeps each site from training, "" for none. `d`: a row a site with
# `linear_feature_id`, `unplaced` (why it has no reach, or NA), `trait_status`, the eight traits,
# `air_gap`, `one_value` and `n_days` (observed days with air). `held`: sites that train as they
# stand, whatever the tests say: the baseline's 209.
trn_why_out <- function(d, held = rep(FALSE, nrow(d))) {
  bare <- !stats::complete.cases(d[tb_traits])
  why <- ifelse(is.na(d$linear_feature_id), ifelse(is.na(d$unplaced), "no reach", d$unplaced),
         ifelse(d$trait_status %in% "no_watershed", "its reach has no watershed",
         ifelse(d$trait_status %in% "other_line", "its reach is not on its watershed's own line",
         ifelse(d$trait_status %in% "partial", "under 95 % of its basin inside BC or on the trait grids",
         ifelse(!d$trait_status %in% "own" | bare, "a trait is missing",
         ifelse(d$one_value, "its sensor reads one value",
         ifelse(d$air_gap, "a hole in its air",
         ifelse(d$n_days < trn_min_days, sprintf("under %d days with air", trn_min_days), ""))))))))
  stopifnot(!anyNA(why))
  ifelse(held, "", why)
}

# PSF's stations the run may use, by its own files: a new place, placed, neither its placement nor its
# clock in doubt. A clock marked assumed is kept. `records`, `placement` and `choice` are its tables.
# Returns the numbers, with how many each test dropped, in order, as `dropped`.
trn_psf_usable <- function(records, placement, choice) {
  id <- records$station_number
  p <- placement[match(id, placement$station_number), ]
  # a station with no row in `choice` keeps no day, or has its clock in doubt
  pick <- choice$choice[match(id, choice$station_number)]
  why <- ifelse(!(records$kept > 0) %in% TRUE, "no day kept",
         ifelse(records$clock_doubt %in% TRUE, "its clock is in doubt",
         ifelse(!pick %in% "new place", "a place we hold, or another PSF station covers",
         ifelse(!p$placed %in% TRUE, "not placed on a stream",
         ifelse(!is.na(p$doubt), "its placement is in doubt", "")))))
  levels <- c("no day kept", "its clock is in doubt", "a place we hold, or another PSF station covers",
              "not placed on a stream", "its placement is in doubt")
  structure(id[why == ""], dropped = table(factor(why[why != ""], levels)))
}

# Our stations with a year of days in the window.
trn_long <- function(water) {
  n <- table(water$station_number[water$date >= trn_window[1] & water$date <= trn_window[2]])
  names(n)[n >= trn_min_days]
}

# A number for each station-day, `who` the stations: as text, millions of days take minutes.
trn_day_key <- function(id, date, who) match(id, who) * 1e6 + as.integer(date)

# The days PSF adds at our stations: only days `own` lacks, or it stops.
trn_fill <- function(own, fill) {
  who <- unique(c(own$station_number, fill$station_number))
  k <- function(x) trn_day_key(x$station_number, x$date, who)
  if (anyDuplicated(k(own)) || anyDuplicated(k(fill))) stop("a station-day is given twice", call. = FALSE)
  if (any(k(fill) %in% k(own))) stop("a filled day is one our own record holds", call. = FALSE)
  rbind(own, fill)
}

# ---- own fits ---------------------------------------------------------------------------------
# One station's calendar, as the baseline makes it: wet_fill_prepare() on its days alone, with no
# fit. list(series, n, air_gap): date, air `a` and water `y`; the observed days with air.
trn_calendar <- function(water, air, id) {
  if (!nrow(water) || !nrow(air)) return(list(series = NULL, n = 0L, air_gap = FALSE))
  p <- wet:::wet_fill_prepare(water, air, NULL, NULL, NULL, Inf, 0.1^2)
  list(series = p$series[[id]][c("date", "a", "y")], n = p$n_obs[[id]], air_gap = id %in% p$air_gap)
}
# The air2stream fit of a calendar, as wet_fill_prepare() makes it: c(a1, a2, a3, rmse).
trn_fit <- function(series) {
  f <- wet:::wet_a2s_fit(series$y, series$a)
  c(f$par, rmse = f$rmse)
}
# A calendar's name among the kept fits: its water and air, and the code that fits them.
trn_fit_key <- function(series, code = unname(tools::md5sum("R/wet_temp_fill.R"))) {
  f <- tempfile()
  on.exit(unlink(f))
  writeBin(c(series$y, series$a), f)
  paste(unname(tools::md5sum(f)), code)
}

# ---- hiding ------------------------------------------------------------------------------------
# The sites hidden with site i (an index), i among them: its drainage group, and for leakfree those
# connected to it too.
trn_hidden <- function(i, group, related, pool = c("blocked", "leakfree")) {
  pool <- match.arg(pool)
  h <- group == group[i]
  if (pool == "leakfree") h <- h | related[i, ]
  h[i] <- TRUE
  which(unname(h))
}
# Every distinct set of hidden sites over the test sites `test` (indices) and both ways of hiding:
# a list of list(hidden, cases), `cases` a data.frame of `i` and `pool`.
trn_sets <- function(test, group, related) {
  cases <- expand.grid(i = test, pool = trn_pools, stringsAsFactors = FALSE)
  hid <- lapply(seq_len(nrow(cases)), function(k) trn_hidden(cases$i[k], group, related, cases$pool[k]))
  key <- vapply(hid, paste, "", collapse = ",")
  lapply(unname(split(seq_along(key), factor(key, unique(key)))), function(k) {
    list(hidden = hid[[k[1]]], cases = cases[k, ])
  })
}

# Both models' predictions at a set's test sites, for one training set. `z` holds the run's data:
#   x, group, related   the traits, drainage groups and connected pairs of every site
#   theta[[train]]      each site's own theta, NA where it does not train
#   rows[[train]]       the simpler model's training rows, with `at`, the site's index
#   series, air, years  per site: its own calendar, its air means (date, a7, a30), its truth seasons
#   observed            per site: the degree days of its truth seasons, on its own record
# `hidden` names the sites left out: a test passes one short of a set to plant a leak. Returns a
# list per case of the predicted daily series by model; air2stream's other predictors, `mean` and
# `donor`, ride along.
trn_predict <- function(z, hidden, cases, train, models = trn_models, methods = tb_methods) {
  th <- z$theta[[train]]
  tr <- setdiff(which(!is.na(th[, 1])), hidden)
  i <- unique(cases$i)
  out <- stats::setNames(rep(list(list()), length(i)), i)
  if ("air2stream" %in% models) {
    p <- lapply(stats::setNames(nm = methods), function(m) {
      tb_predict(m, z$x[tr, , drop = FALSE], th[tr, , drop = FALSE], z$x[i, , drop = FALSE])$mean
    })
    for (k in seq_along(i)) for (m in methods) {
      run <- if (m == "regression") "air2stream" else m
      out[[k]][[run]] <- tb_run(z$series[[i[k]]], tb_theta_inv(p[[m]][k, , drop = FALSE])[1, ])
    }
  }
  if ("simple" %in% models) {
    d <- z$rows[[train]]
    fit <- trn_bam_fit(d[!d$at %in% hidden, ])
    for (k in seq_along(i)) {
      s <- z$series[[i[k]]]
      want <- trn_season(s$date, z$years[[i[k]]])
      a <- z$air[[i[k]]]
      a <- a[match(s$date[want], a$date), c("a7", "a30")]
      new <- cbind(a, doy = trn_doy(s$date[want]), as.data.frame(z$x[rep(i[k], sum(want)), , drop = FALSE]),
                   row.names = NULL)
      v <- rep(NA_real_, length(want))
      v[want] <- trn_bam_predict(fit, new)
      if (anyNA(v[want])) stop("a test season has a day with no prediction", call. = FALSE)
      out[[k]]$simple <- v
    }
  }
  out
}
trn_doy <- function(date) as.integer(format(date, "%j"))
# Which of `date` fall in 1 March to 30 November of `years`.
trn_season <- function(date, years) {
  md <- format(date, "%m%d")
  as.integer(format(date, "%Y")) %in% years & md >= "0301" & md <= "1130"
}

# The simpler model's training rows: `days` (at, date, t_mean_c) on the days the rule trains on,
# each with its air means and its site's traits. A day whose 30-day mean reaches back before the
# air begins is left out.
trn_rows <- function(days, air, x) {
  days <- days[trn_bam_days(days$date), ]
  days <- days[order(days$at, days$date), ]
  k <- split(seq_len(nrow(days)), days$at)
  m <- do.call(rbind, lapply(names(k), function(i) {
    a <- air[[as.integer(i)]]
    a[match(days$date[k[[i]]], a$date), c("a7", "a30")]
  }))
  d <- data.frame(at = days$at, site = sprintf("s%04d", days$at), t_mean_c = days$t_mean_c, doy = trn_doy(days$date),
                  m, x[days$at, , drop = FALSE], row.names = NULL)
  d[!is.na(d$a7) & !is.na(d$a30), ]
}

# ---- scores ------------------------------------------------------------------------------------
trn_runs <- c("air2stream", "simple", "mean", "donor")
# The scores of a set's cases, both models and air2stream's other predictors, for one training set: a
# row per test site, way of hiding, run and truth season. Missing where a season has no degree days.
trn_job <- function(z, set, train, models = trn_models, methods = tb_methods) {
  p <- trn_predict(z, set$hidden, set$cases, train, models, methods)
  one <- do.call(rbind, lapply(names(p), function(i) {
    at <- as.integer(i)
    s <- z$series[[at]]
    do.call(rbind, lapply(names(p[[i]]), function(r) {
      cbind(at = at, run = r, tb_score(s, p[[i]][[r]], z$years[[at]], z$gsdd_year), gsdd_obs = z$observed[[at]])
    }))
  }))
  do.call(rbind, lapply(seq_len(nrow(set$cases)), function(k) {
    cbind(one[one$at == set$cases$i[k], ], pool = set$cases$pool[k])
  }))
}
# Each site's mean absolute degree day error over its seasons, with the means printed beside it.
trn_site_mae <- function(sc) {
  by <- intersect(c("at", "run", "train", "pool"), names(sc))
  e <- data.frame(mae = abs(sc$gsdd - sc$gsdd_obs), gsdd_bias = sc$gsdd - sc$gsdd_obs, rmse = sc$rmse, bias = sc$bias)
  stats::aggregate(e, sc[by], mean, na.action = stats::na.pass)
}
# The baseline's two tracked scores, from its report.
trn_tracked <- function(f) {
  l <- readLines(f)
  v <- vapply(trn_pools, function(p) {
    i <- grep(sprintf("^ *%s regression ", p), l)
    as.numeric(strsplit(trimws(l[i[1]]), " +")[[1]][3])
  }, 0)
  if (anyNA(v)) stop("the baseline's report does not hold its two scores", call. = FALSE)
  v
}

# A model on everything the rule trains it on, as it is kept: air2stream's training table, which
# tb_predict() reads, or the simpler model's fit.
trn_final <- function(model, z, train) {
  on <- !is.na(z$theta[[train]][, 1])
  if (model == "simple") return(trn_bam_fit(z$rows[[train]]))
  list(method = "regression", train = train, x = z$x[on, ], theta = z$theta[[train]][on, ])
}

# ---- the leak check -----------------------------------------------------------------------------
# A copy of the run's data with the days of the sites `move` (indices) changed, as if their sensors
# had read a stream 5 degC warmer: the simpler model's rows, and air2stream's fits made again from
# the changed days, never taken from the stored ones.
trn_moved <- function(z, move, train, add = 5) {
  d <- z$rows[[train]]
  d$t_mean_c[d$at %in% move] <- d$t_mean_c[d$at %in% move] + add
  z$rows[[train]] <- d
  for (i in intersect(move, which(!is.na(z$theta[[train]][, 1])))) {
    s <- z$fit_series[[train]][[i]]
    s$y <- s$y + add
    z$theta[[train]][i, ] <- tb_theta(t(trn_fit(s)[c("a1", "a2", "a3")]))[1, ]
  }
  z
}
# For each of a set's cases and each model, whether the prediction moves when the days of `move` do.
# `a`: the predictions from the days as they are.
trn_moves <- function(z, hidden, cases, train, move, a = trn_predict(z, hidden, cases, train)) {
  b <- trn_predict(trn_moved(z, move, train), hidden, cases, train)
  do.call(rbind, lapply(names(a), function(i) {
    data.frame(i = as.integer(i), model = trn_models,
               moved = vapply(trn_models, function(m) !identical(a[[i]][[m]], b[[i]][[m]]), NA), row.names = NULL)
  }))
}

# The cases the leak check looks at: two small creeks and two rivers, drawn by the rule's seed from
# the test sites hidden with a neighbour that trains without PSF, each hidden both ways, for both
# training sets. Of each two, the first trains without PSF too where there is one, and the second
# only with it; a site that is hidden with more sites one way than the other goes first. `neighbour`
# is the site a planted leak leaves in; `trainer` a site that trains.
trn_leak_cases <- function(s, z) {
  near <- function(i) setdiff(intersect(trn_hidden(i, z$group, z$related, "blocked"), which(s$trains_without)), i)
  ok <- which(s$test)
  ok <- ok[vapply(ok, function(i) length(near(i)) > 0, NA)]
  ok <- withr::with_seed(trn_boot_seed, ok[sample.int(length(ok))])
  same <- vapply(ok, function(i) {
    identical(trn_hidden(i, z$group, z$related, "blocked"), trn_hidden(i, z$group, z$related, "leakfree"))
  }, NA)
  ok <- ok[order(same)]
  pick <- unlist(lapply(trn_classes, function(k) {
    i <- ok[s$class[ok] == k]
    if (length(i) < 2L) stop("the leak check has too few sites of a class", call. = FALSE)
    a <- i[order(!s$trains_without[i])][1]
    i <- setdiff(i, a)
    c(a, i[order(s$trains_without[i])][1])
  }))
  cases <- expand.grid(i = pick, pool = trn_pools, train = trn_trains, stringsAsFactors = FALSE)
  lapply(seq_len(nrow(cases)), function(k) {
    i <- cases$i[k]
    hidden <- trn_hidden(i, z$group, z$related, cases$pool[k])
    free <- setdiff(which(s$trains_without), hidden)
    list(hidden = hidden, move = hidden, cases = cases[k, c("i", "pool")], train = cases$train[k],
         neighbour = near(i)[1], trainer = free[1 + (k * 37L) %% length(free)])
  })
}
trn_leak_job <- function(z, k) {
  as_is <- trn_predict(z, k$hidden, k$cases, k$train)
  a <- trn_moves(z, k$hidden, k$cases, k$train, k$move, as_is)
  b <- trn_moves(z, k$hidden, k$cases, k$train, k$trainer, as_is)
  data.frame(at = a$i, pool = k$cases$pool, train = k$train, model = a$model, hidden_moved = a$moved,
             trainer_moved = b$moved)
}

# ---- intervals and classes ----------------------------------------------------------------------
# A 90 % interval on the mean over sites of `v`, from resampling whole drainage groups.
trn_boot <- function(v, group, n = trn_boot_n, seed = trn_boot_seed) {
  if (!length(v) || anyNA(v) || length(v) != length(group)) stop("the interval needs a value a site", call. = FALSE)
  s <- rowsum(cbind(v, 1), as.character(group))
  if (nrow(s) < 2) stop("the interval needs at least 2 drainage groups", call. = FALSE)
  m <- withr::with_seed(seed, {
    i <- matrix(sample.int(nrow(s), nrow(s) * n, replace = TRUE), nrow(s))
    colSums(matrix(s[i, 1], nrow(s))) / colSums(matrix(s[i, 2], nrow(s)))
  })
  stats::quantile(m, c(0.05, 0.95), names = FALSE)
}
# Counts for a report, one of fewer than trn_least sites shown as that.
trn_few <- function(n) {
  ifelse(n > 0 & n < trn_least, paste0("<", trn_least), format(as.integer(n), big.mark = ",", trim = TRUE))
}
# Stream orders for a report: 7 and over together, since few of PSF's stations are on them.
trn_orders <- function(stream_order) ifelse(stream_order >= 7, "7 and over", as.character(stream_order))
trn_area_bins <- function(km2) {
  cut(km2, c(0, 5, 20, 100, 1000, Inf), c("under 5 km2", "5 to 20", "20 to 100", "100 to 1,000", "1,000 and over"),
      right = FALSE)
}

# ---- workers ---------------------------------------------------------------------------------------
# WET_WORKERS processes, 4 by default. A result does not depend on how many there are.
trn_workers <- function() {
  n <- suppressWarnings(as.integer(Sys.getenv("WET_WORKERS", "4")))
  if (is.na(n) || n < 1L) stop("WET_WORKERS must be a whole number, 1 or more", call. = FALSE)
  n
}

# ---- the code a score depends on ------------------------------------------------------------------
trn_code_files <- c(
  "scripts/temp_retrain_lib.R", "scripts/temp_retrain_rule.R", "scripts/temp_retrain_inputs.R",
  "scripts/temp_baseline_lib.R", "scripts/temp_baseline_loggers_lib.R", "scripts/temp_baseline_loggers_rule.R",
  "scripts/temp_baseline_traits.R", "scripts/temp_fill_validate.R", "scripts/pcic_routed_lib.R",
  "scripts/station_sources_lib.R", "scripts/station_regulation_rule.R", "scripts/station_regulation_lib.R",
  "R/wet_temp_fill.R", "R/wet_temp_gsdd.R", "R/wet_donor_mean.R", "R/wet_cv_folds.R", "R/wet_segment_traits.R",
  "R/wet_catalog.R", "R/wet_air_daily.R", "R/wet_segment_monthly.R"
)
trn_code_sums <- function() {
  if (!all(file.exists(trn_code_files))) {
    stop("missing: ", paste(trn_code_files[!file.exists(trn_code_files)], collapse = ", "), call. = FALSE)
  }
  tools::md5sum(trn_code_files)
}
trn_code_begin <- function(lib_md5) {
  pre <- trn_code_sums()
  if (!identical(unname(pre[["scripts/temp_retrain_lib.R"]]), unname(lib_md5))) {
    stop("scripts/temp_retrain_lib.R changed between its hash and its source(): run it again", call. = FALSE)
  }
  pre
}
# The files above and the packages that fit, sum and read: mgcv, gsdd and cd.
trn_code_of <- function(sums) {
  of <- function(p) {
    d <- utils::packageDescription(p)
    paste(p, d$Version, if (is.null(d$RemoteSha)) "no RemoteSha" else d$RemoteSha)
  }
  wet:::wet_md5_text(c(paste(trn_code_files, unname(sums)), vapply(c("mgcv", "gsdd", "cd"), of, "")))
}
trn_code_same <- function(pre) {
  if (!identical(pre, trn_code_sums())) {
    stop("a file trn_code_files names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(trn_code_of(pre))
}
# Write an R object whole or not at all.
trn_save <- function(x, f) {
  dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
  saveRDS(x, paste0(f, ".part"))
  if (!file.rename(paste0(f, ".part"), f)) stop("could not move ", basename(f), " into place", call. = FALSE)
  invisible(f)
}
