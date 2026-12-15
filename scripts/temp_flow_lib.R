# Shared by #325's scripts: scripts/temp_flow_inputs.R (the flow series), scripts/temp_flow_recover.R
# (the forms on simulated stations) and scripts/temp_flow.R (the real scores). It only defines; the
# functions that call wet's internals need the package loaded by the time they run. The rule is
# registered in scripts/temp_flow.R's header and scripts/temp_flow_rule.R.

tf_release <- "20260717"               # HYDAT, as the baseline frame's
tf_flow_to <- as.Date("2025-12-31")    # the last day the archive caches hold
tf_flow_sources <- c("hydat", "provisional")
tf_gap <- 3L                           # days of measured flow interpolated across, as wet_air_gap
tf_normal_years <- 1981:2010
tf_normal_min <- 20L                   # complete years in tf_normal_years for a 1981-2010 normal
tf_season_normal_max <- 0.10           # share of a held-out season's flow days taken from the normal
tf_min_days <- 365L                    # observed days left after a hold-out, wet_temp_fill()'s min_days

# The data root: the main checkout's data/ when this runs from a worktree.
tf_root <- function() Sys.getenv("WET_DATA_ROOT", "data")

# Day 1-365 of a common year, 29 February as 28 February (segment_daily's doy).
tf_doy <- function(date) {
  md <- format(date, "%m-%d")
  md[md == "02-29"] <- "02-28"
  match(md, wet:::wet_doy_md())
}

# Indices of the NA runs in `v` that have a value on both sides and are at most `gap` long.
tf_short_gaps <- function(v, gap) {
  na <- is.na(v)
  r <- rle(na)
  end <- cumsum(r$lengths)
  start <- end - r$lengths + 1L
  inner <- r$values & start > 1L & end < length(v) & r$lengths <= gap
  unlist(lapply(which(inner), function(k) start[k]:end[k]), use.names = FALSE)
}

# A gauge's mean flow by day of year from its measured days (`date`, `q`, no NA): over its
# complete years (flow on every day) in 1981-2010 when it has at least tf_normal_min there, else
# over its complete years, else over every measured day. A day of year with no value is
# interpolated around the year. Returns 365 values with attribute `basis`.
tf_normal <- function(date, q) {
  if (!length(q) || anyNA(q) || anyNA(date)) stop("tf_normal() takes measured days only", call. = FALSE)
  yr <- as.integer(format(date, "%Y"))
  days <- table(yr)
  full <- as.integer(names(days))
  len <- ifelse((full %% 4 == 0 & full %% 100 != 0) | full %% 400 == 0, 366L, 365L)
  complete <- full[as.integer(days) == len]
  in_period <- intersect(complete, tf_normal_years)
  basis <- if (length(in_period) >= tf_normal_min) {
    "1981-2010"
  } else if (length(complete)) {
    "complete years"
  } else {
    "every measured day"
  }
  keep <- switch(basis, "1981-2010" = yr %in% in_period, "complete years" = yr %in% complete, rep(TRUE, length(q)))
  v <- as.numeric(tapply(q[keep], factor(tf_doy(date[keep]), levels = 1:365), mean))
  if (anyNA(v)) {
    i <- which(!is.na(v))
    x <- c(i - 365, i, i + 365)
    v[is.na(v)] <- stats::approx(x, rep(v[i], 3), xout = which(is.na(v)))$y
  }
  attr(v, "basis") <- basis
  attr(v, "years") <- switch(basis, "1981-2010" = length(in_period), "complete years" = length(complete), 0L)
  v
}

# Measured flow on a station's calendar `cal`: the measured days, gaps of up to tf_gap days
# interpolated, every other day from the 365-day `normal`. `how` says which each day is.
tf_measured_series <- function(cal, date, q, normal) {
  v <- q[match(cal, date)]
  how <- ifelse(is.na(v), "normal", "measured")
  g <- tf_short_gaps(v, tf_gap)
  if (length(g)) {
    i <- which(!is.na(v))
    v[g] <- stats::approx(as.numeric(cal[i]), v[i], xout = as.numeric(cal[g]))$y
    how[g] <- "interpolated"
  }
  out <- is.na(v)
  v[out] <- normal[tf_doy(cal[out])]
  list(q = v, how = how)
}

# The fit the published discharge build names, with its held-out months and daily shape, copied
# beside the inputs cache under <root>/temp_flow/fit_<run>_<release>/ (scripts/wb_validate.R and
# scripts/wb_shape_daily.R wrote them; fits.rds is held to the manifest's md5, and the two
# held-out files to its release and scoring code).
tf_fit_read <- function(catalog, root = tf_root()) {
  fit <- attr(catalog, "fit")
  if (is.null(fit) || is.null(fit$province_run)) stop("the manifest names no fit", call. = FALSE)
  dir <- file.path(root, "temp_flow", sprintf("fit_%s_%s", fit$province_run, fit$release))
  f <- file.path(dir, c(fits = "fits.rds", cv = "cv_aet-cfu.rds", shape = "cv_shape_daily.rds"))
  names(f) <- c("fits", "cv", "shape")
  if (!all(file.exists(f))) {
    stop("copy the published build's fit (fits.rds, cv_aet-cfu.rds, cv_shape_daily.rds) into ", dir,
         call. = FALSE)
  }
  want <- fit$files$md5[fit$files$key == "fit/fits.rds"]
  if (!identical(unname(tools::md5sum(f[["fits"]])), want)) {
    stop(f[["fits"]], " is not the published build's fits.rds", call. = FALSE)
  }
  cv <- readRDS(f[["cv"]])
  sh <- readRDS(f[["shape"]])
  for (x in list(cv, sh)) {
    if (!identical(x$release, fit$release) || !identical(x$code_md5, fit$score_code_md5)) {
      stop("a held-out file in ", dir, " was made for another release or scoring code", call. = FALSE)
    }
  }
  if (!identical(sh$aet, "cfu") || !identical(cv$aet, "cfu")) stop("the held-out files are not cfu's", call. = FALSE)
  list(run = fit$province_run, release = fit$release, md5 = unname(tools::md5sum(f)), cv = cv, shape = sh)
}

# The balance's 365 days at calibration gauges, held out: each gauge's held-out monthly shares
# (cv_share, a share of the annual volume) laid on its held-out daily weights for the shipped shape
# method (each month's weights summing to 1). A day's flow is Q[m] n[m] w[d] (wet_shape_daily()),
# and Q[m] n[m] is the month's volume, so the day is proportional to share[m] w[d]; the annual
# volume, a constant, cancels in theta. Rows: `stations` (NA rows for one that is not a gauge).
tf_balance_heldout <- function(fit, stations) {
  cv <- fit$cv
  sh <- fit$shape
  w <- sh$held[[sh$ship]]
  if (is.null(w)) stop("the held-out shape file has no ", sh$ship, " weights", call. = FALSE)
  m <- wet:::wet_doy_month()
  out <- matrix(NA_real_, length(stations), 365, dimnames = list(stations, NULL))
  i <- match(stations, cv$station_number)
  j <- match(stations, sh$station_number)
  ok <- !is.na(i) & !is.na(j)
  share <- cv$cv_share[i[ok], , drop = FALSE]
  ww <- w[j[ok], , drop = FALSE]
  if (any(abs(rowSums(share) - 1) > 1e-8)) stop("held-out shares do not sum to 1", call. = FALSE)
  tot <- t(apply(ww, 1, function(r) tapply(r, m, sum)))
  if (any(abs(tot - 1) > 1e-8)) stop("held-out weights do not sum to 1 in every month", call. = FALSE)
  out[ok, ] <- share[, m, drop = FALSE] * ww
  out
}

# Each segment's watershed group, from fwapg.
tf_groups <- function(conn, lfid) {
  q <- sprintf(paste("SELECT linear_feature_id, watershed_group_code FROM whse_basemapping.fwa_stream_networks_sp",
                     "WHERE linear_feature_id IN (%s) ORDER BY linear_feature_id"),
               paste(sprintf("%.0f", unique(lfid)), collapse = ", "))
  g <- DBI::dbGetQuery(conn, q)
  g$linear_feature_id <- as.numeric(g$linear_feature_id)
  if (anyDuplicated(g$linear_feature_id) || !all(lfid %in% g$linear_feature_id)) {
    stop("a segment has no watershed group, or more than one", call. = FALSE)
  }
  g$watershed_group_code[match(lfid, g$linear_feature_id)]
}

# The published days at each segment by source, as a list of 365-day vectors (NULL where the
# source has no value), with the source pick takes.
tf_segment_days <- function(days, lfid) {
  lapply(lfid, function(l) {
    d <- days[days$linear_feature_id == l, ]
    by <- lapply(c(pcic_routed = "pcic_routed", wet_balance = "wet_balance"), function(s) {
      x <- d[d$source == s, ]
      x <- x[order(x$doy), ]
      if (nrow(x) != 365 || !identical(as.integer(x$doy), 1:365)) stop("segment ", l, " lacks days of ", s, call. = FALSE)
      if (all(is.na(x$q_m3s))) NULL else x$q_m3s
    })
    if (is.null(by$pcic_routed) && is.null(by$wet_balance)) {
      stop("segment ", l, " has no value from either source: its watershed group's parts were not read", call. = FALSE)
    }
    pk <- unique(d$source[d$pick %in% TRUE])
    if (length(pk) > 1) stop("segment ", l, " has two picks", call. = FALSE)
    list(routed = by$pcic_routed, balance = by$wet_balance, pick = if (length(pk)) pk else NA_character_)
  })
}

# theta for one flow series on the calendar: the series over its own mean, floored (the
# registration's floor, so a dry day leaves delta defined).
tf_theta_floor <- 0.01
tf_theta <- function(q) {
  if (anyNA(q) || any(q < 0)) stop("a flow series must be complete and not negative", call. = FALSE)
  m <- mean(q)
  if (!(m > 0)) stop("a flow series with no flow", call. = FALSE)
  pmax(q / m, tf_theta_floor)
}

# ---- the inputs, and which truth years are read ---------------------------------------------------
# The code an inputs cache depends on: scripts/temp_flow_inputs.R keys its cache on these and
# records their md5s, and tf_inputs_read() refuses a cache made under other code.
tf_inputs_code <- c("scripts/temp_flow_lib.R", "scripts/temp_flow_inputs.R", "R/wet_station_daily.R",
                    "R/wet_segment_daily.R", "R/wet_segment_monthly.R", "R/wet_temp_fill.R", "R/wet_doy_month.R",
                    "R/wet_hydat.R", "R/wet_station_select.R", "R/wet_catalog.R")
# What names a set of inputs downstream: the cache's key (what it was built from) and the md5s of
# the measured flow and of the segment days as they were read, which the key cannot hold (the
# provisional archive is live, and the discharge build is overwritten in place).
tf_inputs_id <- function(key, flow_md5, days_md5) paste0(key, "-", substr(flow_md5, 1, 8), "-", substr(days_md5, 1, 8))
tf_inputs_report <- file.path("data", "checks", sprintf("temp_flow_inputs_%s.txt", tf_release))
tf_inputs_read <- function(frame, root = tf_root()) {
  if (!file.exists(tf_inputs_report)) stop(tf_inputs_report, " is missing: run scripts/temp_flow_inputs.R", call. = FALSE)
  key <- sub("^inputs: ", "", grep("^inputs: ", readLines(tf_inputs_report), value = TRUE))
  if (length(key) != 1L || !grepl("^[0-9a-f]{10}$", key)) stop(tf_inputs_report, " names no inputs", call. = FALSE)
  f <- file.path(root, "temp_flow", sprintf("inputs_%s.rds", key))
  if (!file.exists(f)) stop("the inputs the report names are not here: ", f, call. = FALSE)
  inp <- readRDS(f)
  if (!identical(inp$key, key)) stop(f, " holds inputs ", inp$key, call. = FALSE)
  if (!identical(inp$frame, frame)) {
    stop("the inputs were built on frame ", inp$frame, ", not ", frame, ": run scripts/temp_flow_inputs.R again",
         call. = FALSE)
  }
  if (is.null(inp$id) || !identical(inp$id, tf_inputs_id(inp$key, inp$flow_md5, inp$days_md5))) {
    stop(f, " has no inputs id", call. = FALSE)
  }
  if (!identical(inp$code, unname(tools::md5sum(tf_inputs_code)))) {
    stop("the code the inputs were built with changed: run scripts/temp_flow_inputs.R again", call. = FALSE)
  }
  inp
}

# Share of each truth year's 1 March - 30 November whose measured flow came from the gauge normal
# (NA where the station has no measured flow).
tf_season_normal <- function(inp, truth) {
  vapply(seq_len(nrow(truth)), function(r) {
    f <- inp$flow[[truth$station_number[r]]]
    if (is.null(f$how)) return(NA_real_)
    cal <- inp$series[[truth$station_number[r]]]$date
    i <- cal >= as.Date(paste0(truth$year[r], "-03-01")) & cal <= as.Date(paste0(truth$year[r], "-11-30"))
    mean(f$how[i] == "normal")
  }, numeric(1))
}

# The truth years the real run holds out: the station has measured flow and a segment_pick value,
# and the year's season takes at most tf_season_normal_max of its flow from the normal. Attribute
# `text` counts the rest by reason (first that applies).
tf_read_years <- function(inp, truth) {
  sn <- tf_season_normal(inp, truth)
  pick <- vapply(truth$station_number, function(s) !is.null(inp$flow[[s]]$inputs$segment_pick), logical(1))
  why <- ifelse(is.na(sn), "no measured flow at the station",
                ifelse(!pick, "no segment_pick value at the segment",
                       ifelse(sn > tf_season_normal_max, "season's flow more than 10 % from the normal", "read")))
  out <- truth[why == "read", c("station_number", "year")]
  rownames(out) <- NULL
  t <- table(factor(why, levels = c("read", "no measured flow at the station", "no segment_pick value at the segment",
                                    "season's flow more than 10 % from the normal")))
  attr(out, "text") <- sprintf("truth years %d: %s", nrow(truth),
                               paste(sprintf("%s %d", names(t), as.integer(t)), collapse = "; "))
  out
}

# ---- the code a score depends on ---------------------------------------------------------------------
# One md5 over the files whose change could move a score or the recovery's verdict, and the gsdd
# version every GSDD comes from. The recovery writes it into its report and scripts/temp_flow.R
# refuses to score under another. Each script hashes the files before it loads any of them
# (tf_code_begin(), after sourcing this lib alone, held to the lib's own md5 taken before that),
# checks after loading that none moved (tf_code_loaded()), and checks again before it writes.
tf_code_files <- c("scripts/temp_flow_lib.R", "scripts/temp_flow_forms.R", "scripts/temp_flow_rule.R",
                   "scripts/temp_flow_recover.R", "scripts/temp_flow.R", "scripts/temp_baseline_lib.R",
                   "scripts/temp_fill_validate.R", "R/wet_temp_fill.R", "R/wet_temp_gsdd.R")
tf_code_sums <- function() {
  if (!all(file.exists(tf_code_files))) {
    stop("missing: ", paste(tf_code_files[!file.exists(tf_code_files)], collapse = ", "), call. = FALSE)
  }
  tools::md5sum(tf_code_files)
}
tf_code_begin <- function(lib_md5) {
  pre <- tf_code_sums()
  if (!identical(unname(pre[["scripts/temp_flow_lib.R"]]), unname(lib_md5))) {
    stop("scripts/temp_flow_lib.R changed between its hash and its source(): run it again", call. = FALSE)
  }
  pre
}
tf_code_loaded <- function(pre) {
  if (!identical(pre, tf_code_sums())) {
    stop("a file tf_code_files names changed while it was being loaded: run it again", call. = FALSE)
  }
  wet:::wet_md5_text(c(paste(tf_code_files, unname(pre)), tf_gsdd_id()))
}
tf_code_md5 <- function() {
  wet:::wet_md5_text(c(paste(tf_code_files, unname(tf_code_sums())), tf_gsdd_id()))
}
# The installed gsdd: its version and, for a GitHub install, the commit it was built from (a
# development version number does not change between commits).
tf_gsdd_id <- function() {
  d <- utils::packageDescription("gsdd")
  paste("gsdd", d$Version, if (is.null(d$RemoteSha)) "no RemoteSha" else d$RemoteSha)
}
# Each parallel worker loads the code again from disk: it returns tf_code_sums() after loading,
# and the caller refuses unless every worker loaded what the caller hashed.
tf_code_workers <- function(sums, pre) {
  bad <- !vapply(sums, identical, logical(1), pre)
  if (any(bad)) stop(sum(bad), " worker(s) loaded code other than this run hashed: run it again", call. = FALSE)
  invisible(TRUE)
}
tf_code_same <- function(md5) {
  if (!identical(tf_code_md5(), md5)) {
    stop("a file tf_code_files names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  invisible(md5)
}
