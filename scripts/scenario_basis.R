# What wet's scenarios can be built on (#169, #4): the two checks move 6 (#168,
# research/pcic_channel_scale.md) left open, each under a rule registered below
# before any value it scores was read.
#
#   WET_FWAPG_COMMIT=<sha> WET_DATA_ROOT=<data dir> Rscript scripts/scenario_basis.R
#
# Rule 4 reads hydromosaic's listing of each outlet's series (no flow value) and
# says what each CMIP6 run lacks against the crosswalk fwapg stores. Rule 5 scores
# PCIC's six RCP 4.5 CMIP5 gridded runs against PNWNAmet in the Fraser, accumulated
# as the channel-scale pilot accumulated PNWNAmet.
#
# PCIC's robots.txt disallows /data/ and /hydromosaic. The owner chose to read both
# politely (#241, 2026-12-19; #240 for /hydromosaic): one request at a time, 10 s
# apart, waiting when PCIC asks, naming wet and its repository, every request logged
# (research/pcic_hydrology.md, "Access and robots.txt"). No request is made unless
# WET_SCENARIO_FETCH says so:
#   1         fetch the gridded files rule 5 needs, then rule 4's listings, and exit
#   listings  fetch rule 4's listings only; /data/ is asked nothing
#   unset     write the report from the cache alone. Every gridded read goes to an
#             address that refuses (option wet.pcic_base), and a check whose files
#             or listings are not all cached reports "not run".
# Every request made is logged to <data root>/logs/169/scenario_basis_fetch.tsv,
# which the report reads. The fetch holds the shared reader's lock for days.
#
# Report: data/checks/scenario_basis_<release>.txt (tracked). Findings:
# research/pcic_scenarios.md. Connection from WET_PG*.
#
# ---- rules registered before any flow value was read (#169) ------------------------------------
# Rule 4, each CMIP6 run against the stored crosswalk. Known before
# registration, from fwapg's own notes: 3 of PNWNAmet's 28 outlets with no
# series also lacked one for CNRM-ESM2-1 when it was last fetched, so that run
# has series where PNWNAmet has none, and fwapg's job, which refuses a run
# whose crosswalk differs from the stored one, would refuse it. The rule
# therefore measures what each run lacks, not whether the job runs unchanged.
# Population: every outlet of pcic.fwa_crosswalk. The reference set S is the
# outlets the stored crosswalk treats as having a series (flag is not
# no_series). An outlet's row for a run (a model and scenario) is its listing's
# streamflow row for that model and scenario; two such rows at one outlet stop
# the script. A row passes the day test when num_times equals the days from
# start_time to end_time, both ends counted, it starts on or before 1951-01-01
# and it ends on or after 2012-12-31 (PNWNAmet, historical) or 2099-12-31 (a
# GCM under "historical, ssp245" or "historical, ssp585"). An outlet has a
# series for the run when its row passes; an outlet whose row fails is counted
# apart ("listed, fails the day test") and has none. No flow value is read.
# Reported first, deciding nothing: the outlets where PNWNAmet's listing and S
# disagree (hydromosaic may have changed since the build). Then, per run of the
# 9 GCMs x 2 scenarios: A, the outlets of S with no series for the run, and B,
# the outlets outside S with one, each counted over the network, by PCIC
# domain (the pilot's domain_of()) and by crosswalk flag. Verdict per run,
# typed in this order: "runs as the job stands" (A and B empty); "runs on the
# stored crosswalk" (A empty, B not: the job need only keep the stored
# crosswalk and leave B's series out); "lacks series the crosswalk places" (A
# holds an outlet whose flag is NULL), with A's placed outlets by domain and
# whether the run's outlets with no series pass 100, where the job stops;
# otherwise "lacks series at unplaced outlets only". A run is "whole in a
# domain" when A holds none of that domain's outlets. A listing is a proxy for
# what a bulk request returns, which is what fwapg's job reads, so the pilot's
# cache is set against it: every outlet in a kept NetCDF of a model and
# scenario must have a series by its listing, and every single-outlet missing
# marker (batch_name() of the one outlet) must have none; the outlets where
# they disagree are listed and that run's verdict gains "listing and bulk
# disagree at n outlets". Nothing here chooses a GCM.
#
# Rule 5, CMIP5 gridded in the Fraser. Population: the pilot's scored gauges
# with an outlet whose domain is the Fraser (73 in the pilot's report), with
# their segments and observed annual flow as the pilot takes them (q_obs: the
# bundle's month-0 obs_mm over area_km2 at 365.25 days). Depth at a gauge, for
# PNWNAmet (TPS_gridded_obs_init) and for each CMIP5 run: RUNOFF + BASEFLOW,
# each month the mean over 1981-2010 of the month's total per cell
# (wet_pcic_monthly(), on the pilot's bbox for the Fraser), accumulated as the
# pilot's "wet's accumulation" was: the polygons of wet_ws_fetch(conn, "100"),
# centroid sampling, and for each month wet_upstream_mean(ws, <the month>,
# "total", irregular_pairs = wet_upstream_irregular(conn, "100")), read at the
# watershed of the gauge's segment. That gives twelve depths in mm. The annual
# flow is wet_mm_to_m3s(their sum, the accumulated area) at its default 365
# days; the monthly shares are the twelve depths over their sum. Parity before
# any CMIP5 file is asked for: PNWNAmet's annual flow at the pilot's sites
# salmon, quesnel, hope and lillooet (segments from
# scripts/channel_scale_sites.csv) equals the "wet acc" column of the pilot's
# tracked report at its two decimals. The rule is the pilot's rule 2 with the
# six RCP 4.5 runs in place of the nine "historical, ssp245" series, all six
# required at every gauge: |median over the 6 GCMs of annual flow -
# PNWNAmet's| / q_obs <= 0.05, and the share NSE (wet:::wet_nse() against the
# gauge's observed shares, the bundle's twelve obs_mm over their sum) of the
# 6-GCM median month (the median of the six depths month by month, then
# shares) no more than 0.05 below PNWNAmet's. The Fraser passes when the
# median over its gauges of each statistic meets it. RCP 8.5: each GCM's
# RCP 8.5 file is set against its RCP 4.5 file for 1981, 1993 and 2005 (the
# CMIP5 historical experiment ends in 2005), day by day and cell by cell, per
# variable, and the largest absolute difference reported; 2008, where the
# scenarios differ by construction, is compared the same way and only
# reported. Where a difference in 1981, 1993 or 2005 exceeds the larger
# scale_factor of the two files, the rule is scored on the six RCP 8.5 runs
# too, and the Fraser passes only if both sets do. Verdict: pass, "the Fraser
# builds on CMIP5 gridded"; fail, "DECISION TO USER: neither generation meets
# rule 2 in the Fraser", with the pilot's CMIP6 statistics for the Fraser
# beside these. Reported, deciding nothing: each GCM's own statistics; the
# rule with the gauges left out whose watershed is more than 5 % glacier (the
# CMIP5 runs carry no glacier model and PNWNAmet's does); the signed annual
# difference.
# ---- end of registered rules --------------------------------------------------------------------

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")         # wb_release(), wb_report()
source("scripts/pcic_routed_lib.R")    # routed_*
source("scripts/scenario_basis_lib.R") # domain_of(), listing(), fetch_log(), the guards

f_self <- "scripts/scenario_basis.R"
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
dirty <- git("status", "--porcelain", "--", "R", "scripts", "data-raw", "inst/vignette-data")
if (length(dirty)) stop("commit these first, so the recorded commit can rebuild the report:\n",
                        paste(dirty, collapse = "\n"))
wet_commit <- git("rev-parse", "--short", "HEAD")
fwapg_commit <- routed_commit()
release <- wb_release()
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
stopifnot(dir.exists(data_root))
mode <- Sys.getenv("WET_SCENARIO_FETCH")
if (!mode %in% c("", "0", "1", "listings")) {
  stop("WET_SCENARIO_FETCH is unset, 0, 1 or listings, not ", mode, call. = FALSE)
}
fetch_gridded <- mode == "1"
fetching <- mode %in% c("1", "listings")
# a gridded cache miss fails, asking nothing, in every mode; only the fetch block below lifts this
options(wet.pcic_base = "http://127.0.0.1:9")
f_log <- file.path(data_root, "logs", "169", "scenario_basis_fetch.tsv")
listing_dir <- file.path(data_root, "channel_scale", "listing")   # the shared reader's, seeded from the pilot's
pcic_dir <- file.path(data_root, "pcic")
pilot_raw <- file.path(data_root, "channel_scale", "raw", "services")
f_report <- file.path("data", "checks", sprintf("scenario_basis_%s.txt", release))
f_pilot <- file.path("data", "checks", sprintf("channel_scale_pilot_%s.txt", release))
pilot <- readLines(f_pilot)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
utc_txt <- function(x) format(x, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")

# ---- the registration, and no request before it -------------------------------------------------
reg <- rule_registration(f_self, git)
first_fetch <- fetch_guard(read_fetch_log(f_log), reg$utc)

# ---- constants ----------------------------------------------------------------------------------
gcms6 <- c("CNRM-ESM2-1", "FGOALS-g3", "IPSL-CM6A-LR", "MIROC-ES2L", "MPI-ESM1-2-HR", "MRI-ESM2-0",
           "NorESM2-LM", "TaiESM1", "UKESM1-0-LL")
ssps <- c("historical, ssp245", "historical, ssp585")
cmip5 <- c(`ACCESS1-0` = "r1i1p1", CanESM2 = "r1i1p1", CCSM4 = "r2i1p1", `CNRM-CM5` = "r1i1p1",
           `HadGEM2-ES` = "r1i1p1", `MPI-ESM-LR` = "r3i1p1")
run5 <- function(gcm, rcp) sprintf("%s_%s_%s", gcm, rcp, cmip5[[gcm]])
pnw_run <- "TPS_gridded_obs_init"
base_years <- 1981:2010
r85_years <- c(1981L, 1993L, 2005L)
r85_report_only <- 2008L
vars <- c("RUNOFF", "BASEFLOW")
r5_ann <- 0.05
r5_nse <- 0.05
glacier_cut <- 0.05
domains <- c("Fraser", "Coast", "Columbia", "Peace")
parity_sites <- c("salmon", "quesnel", "hope", "lillooet")

# ---- database and the routed run ----------------------------------------------------------------
conn <- DBI::dbConnect(RPostgres::Postgres(),
                       host = Sys.getenv("WET_PGHOST", "localhost"),
                       port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                       dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                       user = Sys.getenv("WET_PGUSER", "postgres"),
                       password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                       connect_timeout = 10)
routed_fp <- routed_fingerprint(conn)
rr <- readLines(wb_report("pcic_routed_compare", release))
if (!routed_report_line(fwapg_commit) %in% rr || !paste("table:", routed_fp) %in% rr) {
  stop("the routed table or WET_FWAPG_COMMIT is not the tracked routed report's", call. = FALSE)
}
xw <- DBI::dbGetQuery(conn, "
  SELECT subid, linear_feature_id::double precision AS linear_feature_id, flag
  FROM pcic.fwa_crosswalk ORDER BY subid")
stopifnot(!anyDuplicated(xw$subid))
xw$domain <- domain_of(xw$subid)
xw$flag_txt <- ifelse(is.na(xw$flag), "placed", xw$flag)
placed <- xw$subid[is.na(xw$flag)]

# ---- the pilot's scored gauges with an outlet, in the Fraser -----------------------------------
f_bundle <- file.path("inst", "vignette-data", "monthly_values.rds")
bundle <- readRDS(f_bundle)
gb <- bundle$gauges
g <- gb[gb$month == 0, c("station_number", "station_name", "linear_feature_id", "area_km2", "obs_mm", "routed_mm")]
g <- g[!is.na(g$routed_mm) & g$routed_mm / g$obs_mm >= routed_far_low, ]
g <- g[order(g$station_number), ]
rownames(g) <- NULL
w_g <- routed_weights(conn, g$linear_feature_id)
wi <- match(g$linear_feature_id, w_g$linear_feature_id)
own_seg <- xw$linear_feature_id[match(w_g$subid[wi], xw$subid)]
g$outlet <- ifelse(!is.na(wi) & !is.na(own_seg) & own_seg == g$linear_feature_id & w_g$subid[wi] %in% placed,
                   w_g$subid[wi], NA_integer_)
g$domain <- ifelse(is.na(g$outlet), NA, domain_of(g$outlet))
fr <- g[g$domain %in% "Fraser", ]
rownames(fr) <- NULL
n_pilot <- pilot_with_outlet(pilot, "Fraser")
if (nrow(fr) != n_pilot) {
  stop(nrow(fr), " Fraser gauges with an outlet, the pilot's Domains line says ", n_pilot, call. = FALSE)
}
obs_m <- reshape(gb[gb$month > 0, c("station_number", "month", "obs_mm")], idvar = "station_number",
                 timevar = "month", direction = "wide")
obs_m <- as.matrix(obs_m[match(fr$station_number, obs_m$station_number), paste0("obs_mm.", 1:12)])
fr_share <- obs_m / rowSums(obs_m)
fr$q_obs <- fr$obs_mm / 1000 * fr$area_km2 * 1e6 / (365.25 * 86400)
stamp(nrow(fr), " Fraser gauges with an outlet")

# ---- rule 5: CMIP5 gridded in the Fraser ---------------------------------------------------------
stamp("rule 5: the Fraser's polygons")
ws <- wet_ws_fetch(conn, "100")
irr <- wet_upstream_irregular(conn, "100")
e <- DBI::dbGetQuery(conn, "
  SELECT ST_XMin(e) xmin, ST_YMin(e) ymin, ST_XMax(e) xmax, ST_YMax(e) ymax
  FROM (SELECT ST_Extent(geom) e FROM whse_basemapping.fwa_watersheds_poly WHERE wscode_ltree <@ '100'::ltree) x")
ext <- terra::project(terra::ext(unlist(e)[c("xmin", "xmax", "ymin", "ymax")]), "EPSG:3005", "EPSG:4326")
bbox <- c(ext$xmin, ext$ymin, ext$xmax, ext$ymax) + c(-1, -1, 1, 1) * 0.0625
lut <- function(lfid) {
  DBI::dbGetQuery(conn, sprintf("
    SELECT linear_feature_id::double precision AS linear_feature_id, watershed_feature_id
    FROM whse_basemapping.fwa_streams_watersheds_lut WHERE linear_feature_id IN (%s)
    ORDER BY linear_feature_id", paste(sprintf("%.0f", lfid), collapse = ", ")))
}
sites <- utils::read.csv(file.path("scripts", "channel_scale_sites.csv"), colClasses = "character")
sites <- sites[match(parity_sites, sites$site_id), ]
stopifnot(!anyNA(sites$site_id))
targets <- lut(c(as.numeric(fr$linear_feature_id), as.numeric(sites$linear_feature_id)))
fr$watershed_feature_id <- targets$watershed_feature_id[match(fr$linear_feature_id, targets$linear_feature_id)]
sites$watershed_feature_id <- targets$watershed_feature_id[match(as.numeric(sites$linear_feature_id),
                                                                 targets$linear_feature_id)]
stopifnot(!anyNA(fr$watershed_feature_id), !anyNA(sites$watershed_feature_id))
want_ws <- sort(unique(c(fr$watershed_feature_id, sites$watershed_feature_id)))
DBI::dbDisconnect(conn)   # everything the database gives is read

# the cached files of a run's years, per variable and year; one not in the cache is NA, and no request
# is made to find out
run_files <- function(run, years) {
  unlist(lapply(vars, function(v) vapply(years, function(y) gridded_cached(v, bbox, y, run, pcic_dir), "")))
}
# twelve monthly depths (mm) of RUNOFF + BASEFLOW accumulated to each target watershed
depths <- function(run) {
  stamp("rule 5: ", run)
  m <- wet_pcic_monthly("RUNOFF", bbox, base_years, run = run, dir = pcic_dir) +
    wet_pcic_monthly("BASEFLOW", bbox, base_years, run = run, dir = pcic_dir)
  cen <- wet_ws_sample(m, ws[, c("watershed_feature_id", "lon", "lat")], "centroid")
  out <- matrix(NA_real_, length(want_ws), 12, dimnames = list(want_ws, sprintf("m%02d", 1:12)))
  area <- NULL
  for (k in 1:12) {
    v <- data.frame(watershed_feature_id = cen$watershed_feature_id, value = cen[[sprintf("m%02d", k)]],
                    cover = cen$cover)
    acc <- wet_upstream_mean(ws, v, "total", irregular_pairs = irr)
    i <- match(want_ws, acc$watershed_feature_id)
    out[, k] <- acc$value[i]
    a <- acc$upstream_area_m2[i]
    if (is.null(area)) area <- a else stopifnot(identical(area, a))
  }
  rf <- run_files(run, base_years)
  list(mm = out, area_m2 = stats::setNames(area, want_ws), n_files = length(rf),
       files_md5 = md5_text(sort(unname(tools::md5sum(rf)))))
}
shares <- function(mm) mm / rowSums(mm)
ann_q <- function(d, ws_id) {
  i <- match(as.character(ws_id), rownames(d$mm))
  wet_mm_to_m3s(rowSums(d$mm[i, , drop = FALSE]), d$area_m2[i])
}
pnw <- depths(pnw_run)
q_par <- stats::setNames(ann_q(pnw, sites$watershed_feature_id), sites$site_id)
par_lines <- parity_lines(q_par, pilot)
fi <- match(as.character(fr$watershed_feature_id), rownames(pnw$mm))
fr$area_ratio <- pnw$area_m2[fi] / (fr$area_km2 * 1e6)
fr$q_pnw <- ann_q(pnw, fr$watershed_feature_id)
sh_pnw <- shares(pnw$mm[fi, , drop = FALSE])
fr$nse_pnw <- vapply(seq_len(nrow(fr)), function(k) wet_nse(fr_share[k, ], sh_pnw[k, ]), 1)

# glacier cover over each gauge's upstream area (the small-basin cache, deciding nothing)
f_gl <- list.files(file.path(data_root, "wb_small_basin"), "^glacier_ws_[0-9a-f]{10}\\.rds$", full.names = TRUE)
if (length(f_gl) != 1L) stop("expected one glacier cache under ", file.path(data_root, "wb_small_basin"), call. = FALSE)
gw <- readRDS(f_gl)
gw <- gw[gw$glacier_m2 > 0 & !is.na(gw$wscode) & !is.na(gw$localcode), ]
wsc <- ws[match(fr$watershed_feature_id, ws$watershed_feature_id), c("wscode", "localcode")]
fr$glacier <- vapply(seq_len(nrow(fr)), function(i) {
  sum(gw$glacier_m2[wet_fwa_upstream(wsc$wscode[i], wsc$localcode[i], gw$wscode, gw$localcode)])
}, 1) / pnw$area_m2[fi]

score_set <- function(rcp) {
  d <- lapply(names(cmip5), function(gm) depths(run5(gm, rcp)))
  names(d) <- names(cmip5)
  q <- sapply(d, function(x) ann_q(x, fr$watershed_feature_id))
  q <- matrix(q, nrow = nrow(fr), dimnames = list(NULL, names(cmip5)))
  if (anyNA(q)) stop("a CMIP5 run has no flow at a Fraser gauge", call. = FALSE)
  med_month <- t(vapply(seq_len(nrow(fr)), function(k) {
    apply(sapply(d, function(x) x$mm[as.character(fr$watershed_feature_id[k]), ]), 1, stats::median)
  }, numeric(12)))
  s <- data.frame(station_number = fr$station_number, q_med = apply(q, 1, stats::median))
  s$signed <- (s$q_med - fr$q_pnw) / fr$q_obs
  s$stat_ann <- abs(s$signed)
  sh <- med_month / rowSums(med_month)
  s$nse <- vapply(seq_len(nrow(fr)), function(k) wet_nse(fr_share[k, ], sh[k, ]), 1)
  s$d_nse <- s$nse - fr$nse_pnw
  per_gcm <- t(sapply(names(cmip5), function(gm) {
    shg <- shares(d[[gm]]$mm[fi, , drop = FALSE])
    c(stat_ann = stats::median(abs(q[, gm] - fr$q_pnw) / fr$q_obs),
      d_nse = stats::median(vapply(seq_len(nrow(fr)), function(k) wet_nse(fr_share[k, ], shg[k, ]), 1) -
                              fr$nse_pnw))
  }))
  list(s = s, per_gcm = per_gcm, md5 = vapply(d, `[[`, "", "files_md5"), n_files = vapply(d, `[[`, 1L, "n_files"),
       pass = stats::median(s$stat_ann) <= r5_ann && stats::median(s$d_nse) >= -r5_nse)
}
# `files`: the RCP 4.5 and 8.5 files the check read, so their md5s can be named
r85_check <- function() {
  files <- character()
  rows <- do.call(rbind, lapply(names(cmip5), function(gm) {
    do.call(rbind, lapply(c(r85_years, r85_report_only), function(y) {
      do.call(rbind, lapply(vars, function(v) {
        f45 <- run_files(run5(gm, "rcp45"), y)[match(v, vars)]
        f85 <- run_files(run5(gm, "rcp85"), y)[match(v, vars)]
        files <<- c(files, f45, f85)
        sf <- vapply(c(f45, f85), function(f) {
          nc <- ncdf4::nc_open(f)
          on.exit(ncdf4::nc_close(nc))
          abs(ncdf4::ncatt_get(nc, v, "scale_factor")$value)
        }, 1)
        dv <- abs(terra::values(terra::rast(f85)) - terra::values(terra::rast(f45)))
        data.frame(gcm = gm, year = y, variable = v, max_diff = max(dv, na.rm = TRUE), step = max(sf))
      }))
    }))
  }))
  list(table = rows, files = files)
}
r85_must_score <- function(chk) {
  t <- chk$table[chk$table$year %in% r85_years, ]
  any(t$max_diff > t$step)
}

# ---- the files rule 5 needs ---------------------------------------------------------------------
need_45 <- expand.grid(run = vapply(names(cmip5), run5, "", rcp = "rcp45"), v = vars,
                       y = sort(unique(c(base_years, r85_report_only))), stringsAsFactors = FALSE)
need_85 <- expand.grid(run = vapply(names(cmip5), run5, "", rcp = "rcp85"), v = vars,
                       y = c(r85_years, r85_report_only), stringsAsFactors = FALSE)
need_85rest <- expand.grid(run = vapply(names(cmip5), run5, "", rcp = "rcp85"), v = vars,
                           y = setdiff(base_years, c(r85_years, r85_report_only)), stringsAsFactors = FALSE)
cached_files <- function(need) {
  mapply(function(v, y, run) gridded_cached(v, bbox, y, run, pcic_dir), need$v, need$y, need$run)
}
n_listing_missing <- function() sum(!file.exists(file.path(listing_dir, paste0(xw$subid, ".json.gz"))))

# ---- the fetch run: ask, cache, exit -------------------------------------------------------------
if (fetching) {
  listing_seed(xw$subid, listing_dir, file.path(pilot_raw, "listing"))
  left <- n_listing_missing()
  if (fetch_gridded) {
    miss <- lapply(list(`RCP 4.5` = need_45, `RCP 8.5 check` = need_85, `RCP 8.5 other years, if scored` = need_85rest),
                   function(n) n[is.na(cached_files(n)), ])
    for (k in names(miss)) stamp("to fetch, ", k, ": ", nrow(miss[[k]]), " one-year files")
    stamp("to fetch, listings: ", left, " of ", nrow(xw))
    install_paced_transport()
    options(wet.pcic_base = NULL)   # PCIC's own address, from here on
    fetch_all <- function(need) {
      for (i in seq_len(nrow(need))) {
        gridded_fetch(need$v[i], bbox, need$y[i], need$run[i], pcic_dir, f_log)
        if (i %% 12L == 0L) stamp(i, " of ", nrow(need), " files")
      }
    }
    fetch_all(miss[["RCP 4.5"]])
    fetch_all(miss[["RCP 8.5 check"]])
    chk <- r85_check()
    if (r85_must_score(chk)) {
      stamp("the RCP 8.5 check says RCP 8.5 is scored too: fetching its other years")
      fetch_all(miss[["RCP 8.5 other years, if scored"]])
    } else {
      stamp("the RCP 8.5 check says RCP 8.5 need not be scored")
    }
  } else {
    stamp("to fetch, listings: ", left, " of ", nrow(xw), " (no gridded file is asked for)")
  }
  for (k in seq_along(xw$subid)) {
    listing_retry(xw$subid[k], listing_dir, f_log, TRUE)
    if (k %% 500L == 0L) stamp("listings: ", k, " of ", nrow(xw))
  }
  stamp("fetched; now write the report with WET_SCENARIO_FETCH unset")
  quit(save = "no")
}

# ---- rule 4, from the cache ----------------------------------------------------------------------
listing_ids <- file.path(listing_dir, paste0(xw$subid, ".json.gz"))
r4 <- if (n_listing_missing() == 0L) {
  # rule 4 sets the listings against the pilot's bulk cache: without it, no run would be compared
  if (!dir.exists(pilot_raw)) stop("the pilot's bulk cache is not under ", pilot_raw, call. = FALSE)
  rule4(xw, xw$subid, function(id) listing(id, listing_dir, f_log, FALSE), listing_ids, pilot_raw,
        gcms6, ssps, domains)
}

# ---- rule 5's score, from the cache --------------------------------------------------------------
r5 <- NULL
r5_missing <- NULL
n_miss <- sum(is.na(cached_files(rbind(need_45, need_85))))
if (n_miss) {
  r5_missing <- sprintf("%d of %d one-year files are not cached", n_miss, nrow(need_45) + nrow(need_85))
} else {
  chk <- r85_check()
  scored_85 <- r85_must_score(chk)
  n_rest <- if (scored_85) sum(is.na(cached_files(need_85rest))) else 0L
  if (n_rest) {
    r5_missing <- sprintf("RCP 8.5 must be scored and %d of its %d other one-year files are not cached", n_rest,
                          nrow(need_85rest))
  } else {
    r5 <- list(r45 = score_set("rcp45"), r85chk = chk$table, r85_files = chk$files, r85_scored = scored_85)
    if (scored_85) r5$r85 <- score_set("rcp85")
    r5$pass <- r5$r45$pass && (!scored_85 || r5$r85$pass)
  }
}

# the two figures the rules report beside each scored set, deciding nothing; `s` is in `fr`'s order
beside_lines <- function(s, rcp) {
  keep <- fr$glacier <= glacier_cut
  c(sprintf("median signed annual difference, %s (deciding nothing): %s", rcp, fmt(stats::median(s$s$signed))),
    sprintf("without the %d gauges more than 5 %% glacier, %s (deciding nothing): |dQ|/Qobs %s, dNSE %s",
            sum(!keep), rcp, fmt(stats::median(s$s$stat_ann[keep])), fmt(stats::median(s$s$d_nse[keep]))))
}

# ---- report ---------------------------------------------------------------------------------------
log <- read_fetch_log(f_log)
first_fetch <- fetch_guard(log, reg$utc)   # again at the end, so a run that fetched names its own first request
access_line <- paste("requests made one at a time by the shared reader's manners",
                     "(research/pcic_hydrology.md, \"Access and robots.txt\")")
log_line <- if (is.null(log)) "requests logged: none" else {
  sprintf("requests logged: %d, %.1f MiB (<data root>/logs/169/scenario_basis_fetch.tsv)", nrow(log),
          sum(as.numeric(log$bytes)) / 2^20)
}
fmt <- function(x, d = 3) ifelse(is.na(x), "-", formatC(x, format = "f", digits = d))
pilot_dom <- grep("^Fraser ", pilot[grep("^## Domains", pilot):length(pilot)], value = TRUE)[1]
pf <- strsplit(trimws(pilot_dom), " +")[[1]]   # Fraser, gauges, with outlet, GCMs, ..., |dQ|, dNSE, rule 2
rep <- c(
  sprintf("# What scenarios can be built on (#169, #4), HYDAT %s", release),
  "",
  "## Provenance",
  sprintf("rules registered: %s (%s)", reg$sha, utc_txt(reg$utc)),
  sprintf("first fetch: %s", if (is.null(first_fetch)) "none" else utc_txt(first_fetch)),
  sprintf("script commit: %s", wet_commit),
  routed_report_line(fwapg_commit),
  paste("table:", routed_fp),
  sprintf("bundle: %s md5 %s", f_bundle, unname(tools::md5sum(f_bundle))),
  sprintf("pilot report: %s md5 %s", f_pilot, unname(tools::md5sum(f_pilot))),
  sprintf("PNWNAmet gridded files (%s, %d one-year files): md5 of md5s %s", pnw_run, pnw$n_files, pnw$files_md5),
  log_line,
  sprintf("PCIC access: %s", if (is.null(log) || !nrow(log)) "no request logged" else access_line),
  "",
  "## Rule 4: what each CMIP6 run lacks against the stored crosswalk",
  sprintf("crosswalk outlets: %d; S (flag is not no_series): %d", nrow(xw), sum(xw$flag_txt != "no_series"))
)
if (is.null(r4)) {
  rep <- c(rep, sprintf("not run: %d of %d listings are not cached (<data root>/channel_scale/listing)",
                        n_listing_missing(), nrow(xw)))
} else {
  asked <- log$file[log$what == "listing"]
  rep <- c(
    rep,
    rule4_lines(r4, domains),
    sprintf("listings whose last logged request answered 404, each cached as empty: %d", last_404(log)),
    sprintf(paste("listings the request log holds no request for, from earlier caches: %d (the channel-scale",
                  "pilot's, some fetched before these rules were registered, or the temperature comparison's;",
                  "a listing holds no flow value)"), sum(!basename(listing_ids) %in% asked))
  )
}
rep <- c(rep,
  "",
  "## Rule 5: CMIP5 gridded in the Fraser",
  sprintf("gauges: %d Fraser gauges with an outlet; the pilot's Domains line: %s", nrow(fr), pilot_dom),
  "parity, PNWNAmet's accumulated annual flow (twelve months' total, 365 days) against the pilot's wet acc:",
  par_lines,
  "Rule 5 is the pilot's rule 2 in its thresholds, its median over gauges and its gauges, and differs in three ways:",
  "  its year is the twelve months' total, where the pilot takes the plain mean of twelve monthly mean flows;",
  "  its PNWNAmet side is the gridded run accumulated unrouted, where the pilot's is the routed outlet series;",
  "  its two sides are different models (VICGL against VICGL-RGM), so a fail can be model structure, not forcing.",
  sprintf("the pilot's rule 2 in the Fraser, beside it (%s CMIP6 GCMs against routed PNWNAmet): |dQ|/Qobs %s, dNSE %s, %s",
          pf[4], pf[8], pf[9], pf[10]),
  "",
  "PNWNAmet at each gauge (accumulated area over the bundle's area; glacier share of the accumulated area):",
  "station    area ratio  glacier   q_obs m3/s   q_pnw m3/s   share NSE",
  sprintf("%-10s %10s %8s %12s %12s %11s", fr$station_number, fmt(fr$area_ratio), fmt(fr$glacier),
          fmt(fr$q_obs, 2), fmt(fr$q_pnw, 2), fmt(fr$nse_pnw)),
  sprintf("median: area ratio %s, PNWNAmet share NSE %s", fmt(stats::median(fr$area_ratio)),
          fmt(stats::median(fr$nse_pnw))),
  ""
)
if (is.null(r5)) {
  rep <- c(rep, sprintf("CMIP5 score: not run: %s. A report asks PCIC for no file.", r5_missing))
} else {
  rep <- c(rep,
    sprintf("RCP 4.5, the six GCMs: median |dQ|/Qobs %s, median dNSE %s: %s", fmt(stats::median(r5$r45$s$stat_ann)),
            fmt(stats::median(r5$r45$s$d_nse)), if (r5$r45$pass) "pass" else "fail"),
    sprintf("  %s: %d one-year files, md5 of md5s %s", vapply(names(cmip5), run5, "", rcp = "rcp45"),
            r5$r45$n_files, r5$r45$md5),
    sprintf("RCP 8.5 check files (%d): md5 of md5s %s", length(r5$r85_files),
            md5_text(sort(unname(tools::md5sum(r5$r85_files))))),
    "each GCM alone (deciding nothing): |dQ|/Qobs, dNSE",
    sprintf("  %-12s %s %s", rownames(r5$r45$per_gcm), fmt(r5$r45$per_gcm[, "stat_ann"]),
            fmt(r5$r45$per_gcm[, "d_nse"])),
    beside_lines(r5$r45, "RCP 4.5"),
    "RCP 8.5 against RCP 4.5, largest daily cell difference (mm) and the larger scale_factor:",
    sprintf("  %-12s %d %-8s %10s %10s%s", r5$r85chk$gcm, r5$r85chk$year, r5$r85chk$variable, fmt(r5$r85chk$max_diff, 6),
            fmt(r5$r85chk$step, 6), ifelse(r5$r85chk$year == r85_report_only, "  (reported only)", "")),
    if (r5$r85_scored) c(
      sprintf("RCP 8.5 scored: median |dQ|/Qobs %s, dNSE %s: %s", fmt(stats::median(r5$r85$s$stat_ann)),
              fmt(stats::median(r5$r85$s$d_nse)), if (r5$r85$pass) "pass" else "fail"),
      sprintf("  %s: %d one-year files, md5 of md5s %s", vapply(names(cmip5), run5, "", rcp = "rcp85"),
              r5$r85$n_files, r5$r85$md5),
      "each GCM alone under RCP 8.5 (deciding nothing): |dQ|/Qobs, dNSE",
      sprintf("  %-12s %s %s", rownames(r5$r85$per_gcm), fmt(r5$r85$per_gcm[, "stat_ann"]),
              fmt(r5$r85$per_gcm[, "d_nse"])),
      beside_lines(r5$r85, "RCP 8.5"))
    else "RCP 8.5 not scored: its 1981, 1993 and 2005 equal RCP 4.5's within the packing step",
    sprintf("verdict: %s", if (r5$pass) "the Fraser builds on CMIP5 gridded"
            else "DECISION TO USER: neither generation meets rule 2 in the Fraser"))
}
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
writeLines(rep, f_report)
stamp("wrote ", f_report)
