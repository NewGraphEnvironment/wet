# TerraClimate runoff, the BC 1961-1990 runoff isolines and GEOGLOWS v2's flow
# against the held-out balance and HYDAT at the shipped fit's calibration gauges
# (#243, #225, #244), under the rule registered in scripts/runoff_products_rule.R
# before this script or any product value existed, and its Amendment 1 (GEOGLOWS,
# registered before any GEOGLOWS discharge value was read). The products are
# references, never inputs (CLAUDE.md, "Own estimates first").
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/runoff_products_compare.R [workers]
#
# Inputs read from <WET_DATA_ROOT>/runoff_products/raw/, each fetched once on
# 2026-11-27 and logged in <WET_DATA_ROOT>/logs/243/runoff_products_fetch.tsv; a
# missing one stops the run, which never fetches it again:
#   - TerraClimate_19812010_q.nc (the 1981-2010 runoff climatology, 12 monthly
#     layers in mm), from the Climatology Lab's THREDDS file server, the path
#     wet_terraclimate_aet() reads the AET and precipitation climatologies from
#     (its robots.txt, THREDDS's default, disallows it: the owner's decision of
#     2026-11-27, research/runoff_products.md);
#   - WHSE_WATER_MANAGEMENT.HYDZ_ANNUAL_RUNOFF_LINE from the BC WFS (OGL-BC), held
#     to the server's numberMatched.
# GEOGLOWS v2 (the public bucket s3://geoglows-v2/): the reach at each gauge comes
# from the table scripts/geoglows_crosswalk.R cached, held to the md5 its report
# (data/checks/geoglows_crosswalk_<release>.txt) prints. Every bucket object is
# fetched in every run into a directory of that run's own,
# <WET_DATA_ROOT>/runoff_products/raw/geoglows_run/<UTC start>/, logged to
# <WET_DATA_ROOT>/logs/267/geoglows_fetch.tsv, and decoded only from there, by the
# GDAL terra links (its gdalmdimtranslate). No discharge value is decoded before
# the checks on the crosswalk table, the gauges and both stores' metadata, time and
# river_id have passed and every chunk has been fetched; the checks on TerraClimate
# and on the first two products' verdicts run after.
# Stages 1-3 are cached under <WET_DATA_ROOT>/runoff_products/. Stage 1's .tif
# files are named for their inputs' md5s and parameters, not this script's code:
# after changing stage 1 here, remove them. Stage 2 is keyed on the md5 of the
# .tif it samples (so a rebuilt .tif is sampled again), wet_ws_sample.R,
# wet_ws_fetch.R and `sample_version`; stage 3 on stage 2's key and the upstream
# code in R/. After changing stage 2 or 3's code here (sample_group(), upstream(),
# the `sets` entries other than their keys, the group extents in `ext_g`), bump
# `sample_version`. fwapg and installed packages are in no key. Stages 4 to 6 are
# recomputed on every run:
#   1. TerraClimate cropped to BC at its own 1/24 degree lattice; the isolines
#      densified to 1 km and gridded by sf's GDAL to a TIN and an inverse-distance
#      surface on one fixed 1 km BC Albers grid, with a flat-triangle layer;
#   2. each watershed group sampled once per layer set (wet_ws_sample(), area);
#   3. upstream means per first-level watershed code holding a calibration gauge
#      (wet_ws_fetch(), wet_upstream_irregular(), wet_upstream_means()), as
#      scripts/wb_province.R accumulates;
#   4. the period ratio at long-record natural HYDAT gauges (wet_station_select(),
#      wet_station_monthly());
#   5. GEOGLOWS's yearly means at the matched reaches, checked against its daily
#      store at a few;
#   6. scores and verdicts under the rule.
# Report: data/checks/runoff_products_compare_<release>.txt, byte-identical on a
# rerun while the bucket's objects are (its daily store is extended in place, which
# moves that store's md5 lines). Connection from WET_PG*. It refuses an uncommitted file
# under `code_paths` (R/, scripts/, data-raw/, inst/vignette-data/, DESCRIPTION) or
# data/checks/, and records the last commit to `code_paths`.

source("scripts/wb_cv_lib.R")  # load_all(), cal, s, release, key_dir, fit_dir, wb_hydat(), stamp(), score_code_md5

# ---- the rule as registered, and as amended -------------------------------------------------
rule_file <- "scripts/runoff_products_rule.R"
rule_commit <- "a5e867cfa56718631ff26dc478c843b4687cea45"   # the registration
amend_commit <- "d8233ea3fc581fdb660575992dac1d31b9ec2fa1"   # Amendment 1's registration
git <- function(...) {
  x <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
git_bytes <- function(commit, path) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  st <- system2("git", c("show", paste0(commit, ":", path)), stdout = tmp, stderr = FALSE)
  if (!identical(st, 0L)) stop("cannot read ", path, " at ", commit, call. = FALSE)
  readBin(tmp, "raw", file.size(tmp))
}
rule_reg <- git_bytes(rule_commit, rule_file)
rule_md5 <- local({
  now <- readBin(rule_file, "raw", file.size(rule_file))
  # the rule as first registered is a byte prefix of the file: Amendment 1 only appends
  if (length(now) < length(rule_reg) || !identical(now[seq_along(rule_reg)], rule_reg)) {
    stop(rule_file, " does not begin with the file at its registering commit ", substr(rule_commit, 1, 8), call. = FALSE)
  }
  if (!identical(now, git_bytes(amend_commit, rule_file))) {
    stop(rule_file, " differs from Amendment 1's commit ", substr(amend_commit, 1, 8),
         ": a later amendment is dated in the rule file and this commit moved with it", call. = FALSE)
  }
  unname(tools::md5sum(rule_file))
})
# the rule's functions and constants, in an environment of their own (the amendment's
# "Code"); rp0 holds the file as first registered, for the report's sanity line alone
rp <- new.env(parent = baseenv())
sys.source(rule_file, envir = rp)
rp0 <- new.env(parent = baseenv())
eval(parse(text = rawToChar(rule_reg)), rp0)
if (release != rp$rp_release) stop("the rule names HYDAT ", rp$rp_release, ", not ", release, call. = FALSE)

# one set of paths: the clean-tree guard, the recorded commit and the report's label
code_paths <- c("R", "scripts", "data-raw", "inst/vignette-data", "DESCRIPTION")
dirty <- git("status", "--porcelain", "--", code_paths, "data/checks")
if (length(dirty)) stop("commit these first, so the recorded commit can rebuild the report:\n",
                        paste(dirty, collapse = "\n"), call. = FALSE)
code_commit <- substr(git("log", "-1", "--format=%H", "--", code_paths), 1, 8)  # fixed length, as rule_commit

workers <- as.integer(commandArgs(trailingOnly = TRUE)[1])
if (is.na(workers)) workers <- 4L
root <- Sys.getenv("WET_DATA_ROOT", "data")
rp_dir <- file.path(root, "runoff_products")
raw_dir <- file.path(rp_dir, "raw")
log_dir <- file.path(root, "logs", "267")  # the GEOGLOWS fetch log, the crosswalk's too
for (d in c(raw_dir, log_dir)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
report <- file.path("data", "checks", sprintf("runoff_products_compare_%s.txt", release))
md5 <- function(f) unname(tools::md5sum(f))
key_of <- function(...) substr(wet:::wet_md5_text(paste(c(...), collapse = "|")), 1, 10)
save_atomic <- function(x, path) {
  tmp <- paste0(path, ".part")
  saveRDS(x, tmp)
  if (!file.rename(tmp, path)) stop("could not move ", tmp, " to ", path, call. = FALSE)
}
pg <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                 dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"),
                 password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                 connect_timeout = 10)
}

# One logged GET: the time it was sent (UTC), the URL, the HTTP status, and the
# bytes and md5 kept. A non-200 answer keeps nothing and stops.
fetch_log <- file.path(log_dir, "geoglows_fetch.tsv")
if (!file.exists(fetch_log)) writeLines("utc\turl\tstatus\tbytes\tmd5", fetch_log)
fetch <- function(url, dest, timeout = 1800) {
  part <- paste0(dest, ".part")
  on.exit(unlink(part), add = TRUE)
  sent <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  h <- curl::new_handle(followlocation = TRUE, timeout = timeout, useragent = "wet")
  res <- tryCatch(curl::curl_fetch_disk(url, part, handle = h), error = function(e) e)
  status <- if (inherits(res, "error")) paste("error:", conditionMessage(res)) else as.character(res$status_code)
  ok <- identical(status, "200")
  cat(paste(sent, url, status, if (ok) file.size(part) else "", if (ok) md5(part) else "", sep = "\t"),
      "\n", sep = "", file = fetch_log, append = TRUE)
  if (!ok) stop("GET ", url, " answered ", status, call. = FALSE)
  if (!file.rename(part, dest)) stop("could not move download to ", dest, call. = FALSE)
  invisible(dest)
}

# A TerraClimate or isoline file fetched on 2026-11-27: read, never fetched again.
raw_file <- function(name) {
  f <- file.path(raw_dir, name)
  if (!file.exists(f)) {
    stop(f, " is missing: it was fetched once (logs/243/runoff_products_fetch.tsv) and this script does not fetch it ",
         "again; name the data/ that holds it in WET_DATA_ROOT", call. = FALSE)
  }
  f
}

# ---- gauges: observed, the held-out balance, routed PCIC --------------------------------------
cv <- readRDS(file.path(fit_dir, "cv_aet-cfu.rds"))
stopifnot(identical(cv$aet, "cfu"), identical(cv$release, release), identical(cv$code_md5, score_code_md5),
          identical(cv$station_number, cal$station_number))
f_bundle <- file.path("inst", "vignette-data", "monthly_values.rds")
mv <- readRDS(f_bundle)$gauges
cal_years <- s$years  # the years the calibration stations were selected over (`s` is reused below)
stopifnot(nrow(mv) == 315 * 13, !anyDuplicated(mv[c("station_number", "month")]))
g0 <- mv[mv$month == 0, ]
i <- match(cv$station_number, g0$station_number)
stopifnot(nrow(g0) == 315, !anyNA(i), isTRUE(all.equal(g0$obs_mm[i], cv$obs)),
          isTRUE(all.equal(g0$wb_mm[i], cv$cv_ann)), identical(g0$zone[i], cv$zone),
          identical(g0$zone[i], cal$zone), identical(g0$lake[i], cal$lake %in% TRUE))
month_mat <- function(col) {
  m <- matrix(NA_real_, length(cv$station_number), 12)
  for (k in 1:12) {
    x <- mv[mv$month == k, ]
    m[, k] <- x[[col]][match(cv$station_number, x$station_number)]
  }
  m
}
g <- data.frame(station_number = cv$station_number, station_name = g0$station_name[i], zone = cv$zone,
                lake = cal$lake %in% TRUE, area_km2 = g0$area_km2[i],
                watershed_feature_id = cal$watershed_feature_id, wscode = cal$wscode,
                obs = cv$obs, bal = cv$cv_ann, routed = g0$routed_mm[i],
                ppt_tc = cal$ppt_tc, aet_tc = cal$aet_tc, p_yr = cal$p_yr, aet_cfu = cal$aet_cfu)
obs_m <- month_mat("obs_mm")
bal_m <- month_mat("wb_mm")
routed_m <- month_mat("routed_mm")
stopifnot(!anyNA(obs_m), !anyNA(bal_m), !anyNA(g[c("obs", "bal", "ppt_tc", "aet_tc", "p_yr", "aet_cfu")]))
# routed is scored where the gauge's segment carries at least a fifth of observed
# annual flow, the shared set of scripts/gauge_monthly_compare.R
g$shared <- !is.na(g$routed) & g$routed >= 0.2 * g$obs
stopifnot(sum(g$shared) == 283)

# ---- the GEOGLOWS crosswalk table, held before any request -----------------------------------
# The table's and its gauges' canonical text, and a store's chunk digest: copied from
# scripts/geoglows_crosswalk.R, whose md5 keys the cached table, so it is not edited to
# share them (tests/testthat/test-runoff_products_geoglows.R holds the copies equal)
xwalk_text <- function(d) {
  num <- function(v) ifelse(is.na(v), "NA", sprintf("%.17g", v))
  paste(c("station_number\tarea_km2\tlon\tlat\tstatus\triver_id\tarea_reach_km2\tratio\tdist_m\tunit",
          paste(d$station_number, num(d$area_km2), num(d$lon), num(d$lat), d$status, num(d$river_id),
                num(d$area_reach_km2), num(d$ratio), num(d$dist_m), ifelse(is.na(d$unit), "NA", d$unit),
                sep = "\t")), collapse = "\n")
}
gauges_text <- function(d) {
  paste(sprintf("%s\t%.17g\t%.17g\t%.17g", d$station_number, d$area_km2, d$lon, d$lat), collapse = "\n")
}
chunk_digest <- function(keys) {
  keys <- sort(keys, method = "radix")
  wet:::wet_md5_text(paste(paste(keys, md5(file.path(mirror, keys))), collapse = "\n"))
}
# One value the crosswalk report prints: `pattern`'s one group, on exactly one line.
report_value <- function(lines, pattern) {
  m <- regmatches(lines, regexec(pattern, lines))
  m <- vapply(m[lengths(m) == 2], `[`, "", 2)
  if (length(m) != 1) stop("the crosswalk report has ", length(m), " lines matching ", pattern, ", not one", call. = FALSE)
  m
}
hold_md5 <- function(what, now, printed) {
  if (!identical(now, printed)) {
    stop(what, " has md5 ", now, "; the crosswalk report prints ", printed, call. = FALSE)
  }
  invisible(TRUE)
}
# The table is the one the report names, and its gauges are this fit's: the pick rests
# on each gauge's location and FWA area, so a fit that moved either needs its own.
# now: this fit's station_number, area_km2 and HYDAT lon and lat, by station.
hold_crosswalk <- function(xw, text_md5, gauges_md5, now) {
  hold_md5("the crosswalk table's canonical text", wet:::wet_md5_text(xwalk_text(xw)), text_md5)
  hold_md5("the crosswalk table's gauges", substr(wet:::wet_md5_text(gauges_text(xw)), 1, 8), gauges_md5)
  a <- strsplit(gauges_text(now), "\n")[[1]]
  b <- strsplit(gauges_text(xw), "\n")[[1]]
  if (!identical(a, b)) {
    d <- c(setdiff(a, b), setdiff(b, a))
    stop("the fit's gauges, areas or HYDAT locations are not the crosswalk table's: ",
         paste(unique(sub("\t.*$", "", d)), collapse = ", "), call. = FALSE)
  }
  invisible(TRUE)
}
f_xrep <- file.path("data", "checks", sprintf("geoglows_crosswalk_%s.txt", release))
xrep <- readLines(f_xrep)
hold_md5(rule_file, substr(rule_md5, 1, 8), report_value(xrep, "^code commit [0-9a-f]{8}; rule [^ ]+ at ([0-9a-f]{8}) "))
xw_file <- report_value(xrep, "^table: (geoglows_xwalk_[0-9a-f]{10}[.]rds) ")
xw <- readRDS(file.path(rp_dir, xw_file))
hc <- wet:::wet_hydat_connect(wb_hydat(release))
st_loc <- DBI::dbGetQuery(hc, "SELECT STATION_NUMBER station_number, LONGITUDE lon, LATITUDE lat FROM STATIONS
                               ORDER BY STATION_NUMBER")
DBI::dbDisconnect(hc)
xg <- data.frame(station_number = cal$station_number, area_km2 = cal$area_km2)
xg <- cbind(xg, st_loc[match(xg$station_number, st_loc$station_number), c("lon", "lat")])
xg <- xg[order(xg$station_number, method = "radix"), ]
stopifnot(!anyNA(xg))
hold_crosswalk(xw, report_value(xrep, "^table: .*[(]canonical text md5 ([0-9a-f]{32})[)]$"),
               report_value(xrep, "^gauges: .*; md5 ([0-9a-f]{8})[)]$"), xg)
k <- match(g$station_number, xw$station_number)
g$geo_status <- xw$status[k]
g$geo_ok <- g$geo_status == "matched"
g$geo_id <- xw$river_id[k]
g$geo_area_km2 <- xw$area_reach_km2[k]
g$geo_ratio <- xw$ratio[k]     # of the pick, or of the nearest candidate in area where none is eligible
g$geo_dist <- xw$dist_m[k]
stopifnot(all(g$geo_status %in% c("matched", "no eligible reach", "no candidate")),
          identical(g$geo_ok, !is.na(g$geo_id)), identical(g$geo_ok, !is.na(g$geo_area_km2)))
stamp("crosswalk table held: ", sum(g$geo_ok), " of ", nrow(g), " gauges matched")

# ---- 1a. TerraClimate ------------------------------------------------------------------------
tc_url <- paste0("http://thredds.northwestknowledge.net:8080/thredds/fileServer/TERRACLIMATE_ALL/",
                 "climatology/TerraClimate_19812010_q.nc")
f_tc <- raw_file(basename(tc_url))
tc_md5 <- md5(f_tc)
tc_ext <- c(-140, -113, 47, 61)   # BC with a margin, lon/lat
tc_key <- key_of(tc_md5, tc_ext)
f_tc_bc <- file.path(rp_dir, sprintf("tc_q_bc_%s.tif", tc_key))
if (!file.exists(f_tc_bc)) {
  r <- terra::rast(f_tc)
  vn <- unique(terra::varnames(r))
  if (!identical(vn, "q")) stop(basename(f_tc), " holds ", paste(vn, collapse = ", "), ", not q", call. = FALSE)
  if (terra::nlyr(r) != 12) stop(basename(f_tc), " has ", terra::nlyr(r), " layers, not 12", call. = FALSE)
  terra::crs(r) <- "EPSG:4326"  # the netCDF declares none (as wet_terraclimate_grid())
  r <- terra::crop(r, terra::ext(tc_ext), snap = "out")
  names(r) <- sprintf("q_%02d", 1:12)
  tmp <- tempfile(fileext = ".tif", tmpdir = rp_dir)
  terra::writeRaster(r, tmp, datatype = "FLT8S")
  if (!file.rename(tmp, f_tc_bc)) stop("could not move ", tmp, call. = FALSE)
}
tc <- terra::rast(f_tc_bc)
stopifnot(identical(names(tc), sprintf("q_%02d", 1:12)))
tc_res <- terra::res(tc)

# ---- 1b. Isolines ----------------------------------------------------------------------------
# as fetched: version=2.0.0, srsName=EPSG:3005, sortBy=OBJECTID (the fetch log has the URLs)
f_hits <- raw_file("isolines_hits.xml")
f_lines <- raw_file("isolines.geojson")
n_hits <- as.integer(sub('.*numberMatched="([0-9]+)".*', "\\1", paste(readLines(f_hits, warn = FALSE), collapse = "")))
stopifnot(!is.na(n_hits), n_hits > 0, n_hits < 10000)
lines_md5 <- md5(f_lines)
lines <- withCallingHandlers(sf::st_read(f_lines, quiet = TRUE),
                             warning = function(w) stop("reading ", f_lines, ": ", conditionMessage(w), call. = FALSE))
if (nrow(lines) != n_hits) stop(f_lines, " holds ", nrow(lines), " lines; the server reports ", n_hits, call. = FALSE)
lines <- sf::st_zm(lines)
if (is.na(sf::st_crs(lines)$epsg) || sf::st_crs(lines)$epsg != 3005) stop(f_lines, " is not in BC Albers", call. = FALSE)
lines <- lines[order(lines$OBJECTID), ]
lv <- as.numeric(lines$ANNUAL_RUNOFF_IN_MM)
stopifnot(!anyNA(lv), all(lv > 0), all(sf::st_is_valid(lines)))
levels_iso <- sort(unique(lv))
# lines of different levels that touch or cross give one point two values: refused
hit <- sf::st_intersects(lines)
clash <- do.call(rbind, lapply(seq_along(hit), function(a) {
  b <- hit[[a]][hit[[a]] > a]
  b <- b[lv[b] != lv[a]]
  if (length(b)) data.frame(a = lines$OBJECTID[a], b = lines$OBJECTID[b]) else NULL
}))
if (!is.null(clash)) {
  stop("isolines of different levels meet: ", paste(clash$a, clash$b, sep = "/", collapse = ", "), call. = FALSE)
}
densify_m <- 1000
grid_txe <- c(270000, 1880000)   # BC Albers, the FWA watershed groups' extent rounded out to 10 km
grid_tye <- c(1740000, 360000)   # north first, so the grid is north-up
grid_tr <- 1000
alg_tin <- "linear:radius=0:nodata=-9999"
alg_idw <- "invdistnn:power=2:radius=50000:max_points=12:nodata=-9999"
flat_tol <- 1e-3   # mm: a TIN cell this close to a level lies on a flat triangle
gdal_sf <- sf::sf_extSoftVersion()[["GDAL"]]
iso_key <- key_of(lines_md5, densify_m, grid_txe, grid_tye, grid_tr, alg_tin, alg_idw, flat_tol, gdal_sf)
f_iso <- file.path(rp_dir, sprintf("isolines_%s.tif", iso_key))
f_pts <- file.path(rp_dir, sprintf("isoline_points_%s.gpkg", iso_key))
seg <- sf::st_segmentize(lines["ANNUAL_RUNOFF_IN_MM"], densify_m)
sf::st_agr(seg) <- "constant"
pts <- sf::st_cast(sf::st_cast(seg, "MULTIPOINT"), "POINT")
xy <- sf::st_coordinates(pts)
pts <- data.frame(x = xy[, 1], y = xy[, 2], z = as.numeric(pts$ANNUAL_RUNOFF_IN_MM))
pts <- pts[!duplicated(pts), ]
if (anyDuplicated(pts[c("x", "y")])) stop("one isoline vertex carries two levels", call. = FALSE)
n_pts <- nrow(pts)
if (!file.exists(f_iso)) {
  stamp("gridding the isolines from ", n_pts, " points")
  pv <- sf::st_as_sf(pts, coords = c("x", "y"), crs = 3005)
  tmp_pts <- tempfile(fileext = ".gpkg", tmpdir = rp_dir)
  sf::st_write(pv, tmp_pts, layer = "pts", quiet = TRUE)
  file.rename(tmp_pts, f_pts)
  grid_one <- function(alg) {
    out <- tempfile(fileext = ".tif", tmpdir = rp_dir)
    sf::gdal_utils("grid", f_pts, out, options = c(
      "-l", "pts", "-zfield", "z", "-a", alg, "-txe", grid_txe, "-tye", grid_tye, "-tr", grid_tr, grid_tr,
      "-ot", "Float64", "-of", "GTiff", "-a_srs", "EPSG:3005"))
    if (!file.exists(out)) stop("gdal_grid wrote nothing for ", alg, call. = FALSE)
    r <- terra::rast(out)
    r <- terra::classify(r, cbind(-9999, NA))
    terra::values(r) <- terra::values(r)   # into memory before the temporary file goes
    unlink(out)
    r
  }
  tin <- grid_one(alg_tin)
  idw <- grid_one(alg_idw)
  stopifnot(terra::res(tin)[1] == grid_tr, terra::compareGeom(tin, idw),
            terra::ymax(tin) == grid_tye[1], terra::xmin(tin) == grid_txe[1])
  near <- Reduce(function(a, b) min(a, b), lapply(levels_iso, function(L) abs(tin - L)))
  flat <- terra::ifel(near < flat_tol, 1, 0)
  iso <- c(tin, idw, flat)
  names(iso) <- c("iso_tin", "iso_idw", "iso_flat")
  tmp <- tempfile(fileext = ".tif", tmpdir = rp_dir)
  terra::writeRaster(iso, tmp, datatype = "FLT8S")
  if (!file.rename(tmp, f_iso)) stop("could not move ", tmp, call. = FALSE)
}
iso <- terra::rast(f_iso)
stopifnot(identical(names(iso), c("iso_tin", "iso_idw", "iso_flat")))
iso_cells <- unlist(terra::global(!is.na(iso), "sum"))

# ---- 2. one sample per watershed group and layer set -----------------------------------------
sample_version <- "2"  # when to bump: the header, "Stages 1-3"
sample_code <- md5(file.path("R", c("wet_ws_sample.R", "wet_ws_fetch.R")))
# keyed on what each .tif holds, not on the key that named it
sets <- list(tc = list(file = f_tc_bc, key = key_of(md5(f_tc_bc), sample_code, sample_version), crs = "EPSG:4326"),
             iso = list(file = f_iso, key = key_of(md5(f_iso), sample_code, sample_version), crs = "EPSG:3005"))
for (s in names(sets)) {
  sets[[s]]$dir <- file.path(rp_dir, paste0("sample_", s), sets[[s]]$key)
  dir.create(sets[[s]]$dir, recursive = TRUE, showWarnings = FALSE)
}
conn <- pg()
codes <- sort(unique(sub("[.].*$", "", g$wscode)), method = "radix")
ws_by_code <- lapply(stats::setNames(codes, codes), function(code) wet_ws_fetch(conn, code))
need <- sort(unique(unlist(lapply(ws_by_code, function(w) unique(w$watershed_group_code)))), method = "radix")
ext_g <- DBI::dbGetQuery(conn, "
  SELECT watershed_group_code wsg,
         ST_XMin(a) axmin, ST_YMin(a) aymin, ST_XMax(a) axmax, ST_YMax(a) aymax,
         ST_XMin(l) lxmin, ST_YMin(l) lymin, ST_XMax(l) lxmax, ST_YMax(l) lymax
  FROM (SELECT watershed_group_code, ST_Extent(geom) a, ST_Extent(ST_Transform(geom, 4326)) l
        FROM whse_basemapping.fwa_watershed_groups_poly GROUP BY 1) x
  ORDER BY 1")
DBI::dbDisconnect(conn)
stopifnot(all(need %in% ext_g$wsg))
ext_g <- ext_g[ext_g$wsg %in% need, ]
stamp(length(codes), " first-level codes, ", nrow(ext_g), " watershed groups")

sample_group <- function(e, sets, pg) {
  terra::setGDALconfig("GDAL_CACHEMAX", "256")
  conn <- pg()
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  ws <- NULL
  for (s in names(sets)) {
    f <- file.path(sets[[s]]$dir, paste0(e$wsg, ".rds"))
    if (file.exists(f)) next
    if (is.null(ws)) ws <- wet_ws_geom(conn, e$wsg)
    bb <- if (sets[[s]]$crs == "EPSG:4326") {
      terra::ext(e$lxmin - 0.1, e$lxmax + 0.1, e$lymin - 0.1, e$lymax + 0.1)
    } else {
      terra::ext(e$axmin - 2000, e$axmax + 2000, e$aymin - 2000, e$aymax + 2000)
    }
    r <- terra::crop(terra::rast(sets[[s]]$file), bb, snap = "out")
    w <- ws
    if (sets[[s]]$crs == "EPSG:3005") {
      # On a projected CRS terra 1.9.50's exact extract costs some 60-90 ms per
      # polygon on top of its work per cell; with raster and polygons labelled
      # "local" (the same coordinates) that cost goes, so the gain is larger the
      # fewer cells a polygon holds: 3 times at 10 m cells, 177 at this grid's 1 km
      # (50 SALR polygons, #258). Why terra pays it was not looked into. BC Albers
      # is equal-area, so planar fractions are the area fractions either way (the
      # two agree within 1.1e-7 at 1 km). A fresh copy of the polygons, so the
      # other set's keep their CRS. research/runoff_products.md.
      stopifnot(terra::same.crs(r, ws), terra::crs(r, describe = TRUE)$code == "3005")
      w <- wet_ws_geom(conn, e$wsg)
      terra::crs(r) <- "local"
      terra::crs(w) <- "local"
    }
    v <- wet_ws_sample(r, w, "area")
    tmp <- tempfile(fileext = ".rds", tmpdir = dirname(f))
    saveRDS(v, tmp)
    file.rename(tmp, f)
  }
  e$wsg
}
todo <- ext_g[!Reduce(`&`, lapply(sets, function(s) file.exists(file.path(s$dir, paste0(ext_g$wsg, ".rds"))))), ]
if (nrow(todo)) {
  stamp(nrow(todo), " groups to sample with ", workers, " workers")
  cl <- parallel::makePSOCKcluster(workers)
  here <- normalizePath(".")
  parallel::clusterCall(cl, function(p) {
    setwd(p)
    suppressMessages(devtools::load_all(quiet = TRUE))
    NULL
  }, here)
  todo <- todo[order(-(todo$axmax - todo$axmin) * (todo$aymax - todo$aymin)), ]
  done <- parallel::clusterApplyLB(cl, split(todo, seq_len(nrow(todo))), sample_group, sets = sets, pg = pg)
  parallel::stopCluster(cl)
  stopifnot(setequal(unlist(done), todo$wsg))
}
stamp("sampling done")

# ---- 3. upstream means per first-level code ---------------------------------------------------
up_code <- md5(file.path("R", c("wet_upstream_means.R", "wet_upstream_sums.R", "wet_ws_fetch.R")))
conn <- pg()
upstream <- function(s) {
  d <- file.path(rp_dir, paste0("upstream_", s), key_of(sets[[s]]$key, up_code))
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  do.call(rbind, lapply(codes, function(code) {
    f <- file.path(d, paste0(code, ".rds"))
    if (!file.exists(f)) {
      ws <- ws_by_code[[code]]
      irr <- wet_upstream_irregular(conn, code)
      grp <- sort(unique(ws$watershed_group_code), method = "radix")
      vals <- do.call(rbind, lapply(grp, function(w) readRDS(file.path(sets[[s]]$dir, paste0(w, ".rds")))))
      vals <- vals[vals$watershed_feature_id %in% ws$watershed_feature_id, ]
      up <- wet_upstream_means(ws, vals, irregular_pairs = irr)
      save_atomic(up, f)
      stamp(s, " ", code, ": ", nrow(ws), " watersheds")
    }
    up <- readRDS(f)
    up[up$watershed_feature_id %in% g$watershed_feature_id, ]
  }))
}
up_tc <- upstream("tc")
up_iso <- upstream("iso")
DBI::dbDisconnect(conn)
it <- match(g$watershed_feature_id, up_tc$watershed_feature_id)
ii <- match(g$watershed_feature_id, up_iso$watershed_feature_id)
stopifnot(!anyNA(it), !anyNA(ii))
tc_m <- as.matrix(up_tc[it, sprintf("q_%02d", 1:12)])
dimnames(tc_m) <- NULL
g$tc_cov <- up_tc$coverage[it]
g$q_ann <- rowSums(tc_m)
g$iso_cov <- up_iso$coverage[ii]
g$tin <- up_iso$iso_tin[ii]
g$idw <- up_iso$iso_idw[ii]
g$flat <- up_iso$iso_flat[ii]
g$area_fwa_km2 <- up_tc$upstream_area_m2[it] / 1e6
stopifnot(isTRUE(all.equal(g$area_fwa_km2, g$area_km2)))

# ---- 4. the period ratio ---------------------------------------------------------------------
hy <- wb_hydat(release)
period_sel <- function(years) wet_station_select(hy, years = years, min_years = rp$rp_period_years)
s61 <- period_sel(1961:1990)
s81 <- period_sel(1981:2010)
both <- sort(intersect(s61$station_number, s81$station_number), method = "radix")
annual_q <- function(s) {
  k <- s[s$station_number %in% both, ]
  attr(k, "years") <- attr(s, "years")[k$station_number]
  m <- wet_station_monthly(k, hy)
  m <- m[m$month == 0, ]
  m$q_m3s[match(both, m$station_number)]
}
pg_st <- s81[match(both, s81$station_number), c("station_number", "station_name", "lon", "lat")]
pg_st$n61 <- s61$n_years[match(both, s61$station_number)]
pg_st$n81 <- s81$n_years[match(both, s81$station_number)]
pg_st$ratio <- annual_q(s81) / annual_q(s61)
stopifnot(!anyNA(pg_st$ratio), all(pg_st$ratio > 0))
hz_zip <- file.path("data", "hydz", "bc_hydrologic_zones.zip")
if (!file.exists(hz_zip)) stop(hz_zip, " is missing: run scripts/wb_inputs.R, which caches it", call. = FALSE)
hz_src <- tempfile("hydz")
utils::unzip(hz_zip, exdir = hz_src)
hz <- terra::vect(list.files(hz_src, "[.]shp$", full.names = TRUE, recursive = TRUE))
zp <- terra::extract(hz, terra::project(terra::vect(pg_st, geom = c("lon", "lat"), crs = "EPSG:4326"), terra::crs(hz)))
zp <- zp[!duplicated(zp$id.y), ]
stopifnot(nrow(zp) == nrow(pg_st), all(zp$id.y == seq_len(nrow(pg_st))))
pg_st$zone <- ifelse(is.na(zp$HYDZN_NO), NA_character_, sprintf("%02d", as.integer(zp$HYDZN_NO)))
zone_ratio <- function(z) rp$rp_period_ratio(pg_st$ratio[pg_st$zone %in% z])
prov_ratio <- rp$rp_period_ratio(pg_st$ratio)

# ---- 5. GEOGLOWS v2 ----------------------------------------------------------------------------
# each calibration gauge's own complete years, from the read that made cal$obs (the
# stations file lost them at a merge, scripts/wb_shape_daily.R): held to cal$obs
own <- wet_station_select(hy, years = cal_years, min_years = 10)
own_years <- attr(own, "years")[g$station_number]
own <- own[match(g$station_number, own$station_number), ]
stopifnot(!anyNA(own$station_number), identical(unname(lengths(own_years)), as.integer(cal$n_years)),
          all(unlist(own_years) %in% rp$rp_geo_years))
attr(own, "years") <- own_years
own_m <- wet_station_monthly(own, hy)
own_m <- own_m[own_m$month == 0, ]
own_mm <- rp$rp_depth_mm(own_m$q_m3s[match(g$station_number, own_m$station_number)], cal$upstream_area_m2)
stopifnot(isTRUE(all.equal(own_mm, g$obs, tolerance = 1e-9)))

bucket <- "https://geoglows-v2.s3.amazonaws.com"
zs_y <- "retrospective/yearly-timeseries.zarr"
zs_d <- "retrospective/daily.zarr"
mirror <- file.path(raw_dir, "geoglows_run", format(Sys.time(), "%Y%m%dT%H%M%SZ", tz = "UTC"))
if (file.exists(mirror)) stop(mirror, " exists: another run started this second", call. = FALSE)
dir.create(mirror, recursive = TRUE)
# One bucket key into this run's directory. A key already there stops the run: each is
# fetched once, and the second fetch goes under its own directory.
get_key <- function(key, under = mirror) {
  dest <- file.path(under, key)
  if (file.exists(dest)) stop(key, " was already fetched into ", under, call. = FALSE)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  fetch(paste(bucket, key, sep = "/"), dest)
}
# One array, or a window of it, decoded from this run's directory. GDAL 3.13.0 exits 0
# when a chunk fails to decompress, and writes netCDF's default fill there, so any
# output but its progress bar stops the run.
decode <- function(zs, array, view = NULL, dims = NULL) {
  tmp <- tempfile(fileext = ".nc")
  on.exit(unlink(tmp))
  spec <- if (is.null(view)) array else sprintf("name=%s,view=[%s]", array, view)
  msg <- suppressWarnings(system2("gdalmdimtranslate", c("-of", "netCDF", "-array", shQuote(spec),
                                                        shQuote(file.path(mirror, zs)), shQuote(tmp)),
                                  stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(msg, "status")) || !file.exists(tmp) || !all(grepl("^[0-9. ]*(- done[.])?$", msg))) {
    stop("gdalmdimtranslate ", zs, " ", spec, ": ", paste(msg, collapse = " "), call. = FALSE)
  }
  nc <- ncdf4::nc_open(tmp)
  on.exit(ncdf4::nc_close(nc), add = TRUE, after = FALSE)
  v <- nc$var[[array]]
  if (is.null(v)) return(as.numeric(ncdf4::ncvar_get(nc, array)))  # a dimension's own coordinate
  got <- vapply(v$dim, function(d) as.numeric(d$len), 0)
  if (!is.null(dims) && !identical(got, as.numeric(dims))) {
    stop(zs, " ", spec, " decoded to ", paste(got, collapse = " x "), ", not ", paste(dims, collapse = " x "), call. = FALSE)
  }
  as.numeric(ncdf4::ncvar_get(nc, v))
}
n_reach <- 6838900
# A store's metadata, fetched and checked under the amendment, with its time and
# river_id chunks; n_time NA where the store's length is its own (the daily store's)
open_store <- function(zs, n_time, units) {
  f <- get_key(paste0(zs, "/.zmetadata"))
  z <- rp$rp_geo_json(f)$metadata
  meta <- c(".zattrs", ".zgroup", paste(rep(c("Q", "river_id", "time"), each = 2), c(".zarray", ".zattrs"), sep = "/"))
  if (!setequal(names(z), meta)) {
    stop(zs, "'s .zmetadata describes ", paste(names(z), collapse = ", "), call. = FALSE)
  }
  for (k in meta) {
    if (!rp$rp_geo_meta_same(rp$rp_geo_json(get_key(paste0(zs, "/", k))), z[[k]])) {
      stop(zs, "/", k, " differs from its .zmetadata entry", call. = FALSE)
    }
  }
  q <- z[["Q/.zarray"]]
  fill <- rp$rp_geo_zarray(q, c(n_time, n_reach))
  rp$rp_geo_zattrs(z[["Q/.zattrs"]])
  rp$rp_geo_zarray(z[["river_id/.zarray"]], n_reach, rp$rp_geo_rid_dtype)
  rp$rp_geo_zattrs(z[["river_id/.zattrs"]], "river_id", rp$rp_geo_rid_attrs)
  n_time <- as.numeric(q$shape[[1]])
  rp$rp_geo_zarray(z[["time/.zarray"]], n_time, c("<i8", "<i4", "<f8"))
  ta <- z[["time/.zattrs"]]
  if (!identical(unlist(ta[["_ARRAY_DIMENSIONS"]]), "time") || !identical(ta$units, units)) {
    stop(zs, "'s time is not in ", units, " along time", call. = FALSE)
  }
  if (!is.null(ta$calendar) && !ta$calendar %in% c("standard", "gregorian", "proleptic_gregorian")) {
    stop(zs, "'s calendar is ", ta$calendar, call. = FALSE)
  }
  keys <- function(a) {
    za <- z[[paste0(a, "/.zarray")]]
    paste0(zs, "/", a, "/", seq(0, ceiling(za$shape[[1]] / za$chunks[[1]]) - 1))
  }
  out <- list(zs = zs, meta = c(".zmetadata", meta), fill = fill, n_time = n_time,
              chunks = as.numeric(unlist(q$chunks)), shape = as.numeric(unlist(q$shape)),
              sep = if (is.null(q$dimension_separator)) "." else q$dimension_separator,
              time_keys = keys("time"), rid_keys = keys("river_id"))
  for (k in c(out$time_keys, out$rid_keys)) get_key(k)
  out
}
# Q's chunks holding reaches j at times i (both counted from 0)
q_keys <- function(z, i, j) {
  a <- sort(unique(i %/% z$chunks[1]))
  b <- sort(unique(j %/% z$chunks[2]))
  paste0(z$zs, "/Q/", rep(sprintf("%.0f", a), length(b)), z$sep, rep(sprintf("%.0f", b), each = length(a)))
}
# Q at one reach over consecutive times i
read_q <- function(z, i, j) {
  stopifnot(length(j) == 1, all(diff(i) == 1))
  decode(z$zs, "Q", sprintf("%.0f:%.0f,%.0f:%.0f", min(i), max(i) + 1, j, j + 1), dims = c(1, length(i)))
}
as_id <- function(x, what) {
  if (length(x) != n_reach) stop(what, " decoded to ", length(x), " values", call. = FALSE)
  if (anyNA(x) || any(x != round(x)) || any(abs(x) >= 2^53)) {
    stop(what, " holds an id that is not a whole number below 2^53", call. = FALSE)
  }
  x
}

stamp("fetching both stores' metadata, time and river_id into ", basename(mirror))
get_key("licenses.md")
lic <- readLines(file.path(mirror, "licenses.md"), warn = FALSE)
if (!any(grepl("GEOGloWS Hydrologic Model Version 2.0 .* Creative Commons Attribution 4.0", lic)) ||
    !any(grepl("TDX-Hydro.*CC BY-SA 4.0", lic)) || !any(grepl("ERA5.*CC BY 4.0", lic))) {
  stop("licenses.md no longer gives the licences the report states", call. = FALSE)
}
gy <- open_store(zs_y, 85, "days since 1940-01-01")
gd <- open_store(zs_d, NA, "seconds since 1940-01-01")
printed <- function(what) report_value(xrep, sprintf("^  %s +([0-9a-f]{32})$", gsub(".", "[.]", what, fixed = TRUE)))
hold_md5(paste0(zs_y, "/.zmetadata"), md5(file.path(mirror, zs_y, ".zmetadata")), printed("zmetadata"))
for (k in c(".zgroup", ".zattrs", "river_id/.zarray", "river_id/.zattrs", "Q/.zarray", "Q/.zattrs")) {
  hold_md5(paste0(zs_y, "/", k), md5(file.path(mirror, zs_y, k)), printed(paste0("yearly/", k)))
}
hold_md5(paste0(zs_y, "'s river_id"), chunk_digest(gy$rid_keys), printed("river_id"))

stamps <- as.Date("1940-01-01") + decode(zs_y, "time")
if (!identical(stamps, as.Date(sprintf("%d-01-01", 1940:2024)))) {
  stop(zs_y, "'s stamps are not 1 January of 1940 to 2024, in order", call. = FALSE)
}
sec <- decode(zs_d, "time")
if (length(sec) != gd$n_time || !identical(sec, 86400 * (seq_len(gd$n_time) - 1))) {
  stop(zs_d, "'s stamps are not consecutive days from 1940-01-01 00:00 UTC", call. = FALSE)
}
days <- as.Date("1940-01-01") + sec / 86400
rid <- as_id(decode(zs_y, "river_id"), paste0(zs_y, "'s river_id"))
if (anyDuplicated(rid)) stop(zs_y, "'s river_id holds an id twice", call. = FALSE)
if (!identical(as_id(decode(zs_d, "river_id"), paste0(zs_d, "'s river_id")), rid)) {
  stop(zs_d, "'s river_id is not the yearly store's, in its order", call. = FALSE)
}

m <- which(g$geo_ok)
j_y <- match(g$geo_id[m], rid) - 1
chk <- rp$rp_geo_plumbing_pick(g$geo_id[m], g$geo_area_km2[m])
j_d <- match(chk, rid) - 1
i_y <- match(rp$rp_geo_years, as.integer(format(stamps, "%Y"))) - 1
i_d <- which(days >= as.Date("1981-01-01") & days <= as.Date("2010-12-31")) - 1
stopifnot(!anyNA(j_y), !anyNA(j_d), !anyNA(i_y), length(i_d) == 10957)
qk_y <- q_keys(gy, i_y, j_y)
qk_d <- q_keys(gd, i_d, j_d)
stamp("fetching ", length(qk_y), " yearly and ", length(qk_d), " daily Q chunks")
for (k in c(qk_y, qk_d)) get_key(k)

# The Q chunks have no md5 to be held to, so what pairs them with a reach (the yearly
# .zmetadata and both stores' river_id) is fetched again after the last of them, and
# the run stops if any of it changed while it fetched. A store whose values alone
# were rewritten is seen only by the plumbing check, at the reaches it reads.
again <- c(paste0(zs_y, "/.zmetadata"), gy$rid_keys, gd$rid_keys)
for (k in again) get_key(k, file.path(mirror, "second_fetch"))
moved <- again[md5(file.path(mirror, "second_fetch", again)) != md5(file.path(mirror, again))]
if (length(moved)) stop("changed in the bucket during this run: ", paste(moved, collapse = ", "), call. = FALSE)
stamp("second fetch equal; decoding Q")

q_y <- vapply(j_y, function(j) read_q(gy, i_y, j), numeric(length(i_y)))   # years x matched gauges
geo_q <- vapply(seq_along(m), function(k) rp$rp_geo_mean(q_y[, k], rp$rp_geo_years, gy$fill), 0)
gp <- data.frame(river_id = chk, area_km2 = g$geo_area_km2[m][match(chk, g$geo_id[m])],
                 y = geo_q[match(chk, g$geo_id[m])],
                 d = vapply(j_d, function(j) rp$rp_geo_daily_mean(read_q(gd, i_d, j), days[i_d + 1], gd$fill), 0))
if (any(gp$d <= 0)) stop("a checked reach's daily mean is 0 or less", call. = FALSE)
gp$pct <- 100 * abs(gp$y - gp$d) / gp$d
if (any(gp$pct > rp$rp_geo_plumbing)) {
  stop(sprintf("GEOGLOWS's yearly store differs from its daily store by %s %% at reaches %s: a reading fault",
               paste(sprintf("%.3f", gp$pct), collapse = ", "), paste(sprintf("%.0f", gp$river_id), collapse = ", ")),
       call. = FALSE)
}
g$geo_mm <- g$geo_own_mm <- NA_real_
g$geo_mm[m] <- rp$rp_depth_mm(geo_q, g$geo_area_km2[m] * 1e6)
g$geo_own_mm[m] <- rp$rp_depth_mm(vapply(seq_along(m), function(k) {
  mean(q_y[match(own_years[[m[k]]], rp$rp_geo_years), k])
}, 0), g$geo_area_km2[m] * 1e6)
stamp("GEOGLOWS read at ", length(m), " gauges; the plumbing check's largest difference ", sprintf("%.4f", max(gp$pct)), " %")

# ---- 6. scores -------------------------------------------------------------------------------
g$err_b <- rp$rp_error(g$bal, g$obs)
g$err_r <- ifelse(g$shared, 100 * (g$routed / g$obs - 1), NA_real_)
g$tc_ok <- g$tc_cov >= rp$rp_coverage
g$iso_ok <- g$iso_cov >= rp$rp_coverage
g$err_tc <- ifelse(g$tc_ok, 100 * (g$q_ann / g$obs - 1), NA_real_)
g$err_tin <- ifelse(g$iso_ok, 100 * (g$tin / g$obs - 1), NA_real_)
g$err_idw <- ifelse(g$iso_ok, 100 * (g$idw / g$obs - 1), NA_real_)
g$err_geo <- g$err_geo_own <- NA_real_
g$err_geo[g$geo_ok] <- rp$rp_error(g$geo_mm[g$geo_ok], g$obs[g$geo_ok])
g$err_geo_own[g$geo_ok] <- rp$rp_error(g$geo_own_mm[g$geo_ok], g$obs[g$geo_ok])
g <- g[order(g$zone, g$station_number, method = "radix"), ]
tc_m <- tc_m[match(g$station_number, cv$station_number), ]
obs_m <- obs_m[match(g$station_number, cv$station_number), ]
bal_m <- bal_m[match(g$station_number, cv$station_number), ]
routed_m <- routed_m[match(g$station_number, cv$station_number), ]

# the plumbing check: TerraClimate's runoff against the province run's
# ppt_tc - aet_tc (bilinear on the 30" grid, filled where TerraClimate is empty)
g$wb_tc <- g$ppt_tc - g$aet_tc
full <- g$tc_cov >= 1 - 1e-9
if (any(g$wb_tc[full] <= 0)) stop("ppt_tc - aet_tc is not above 0 at a fully covered gauge", call. = FALSE)
plumb <- 100 * abs(g$q_ann - g$wb_tc) / g$wb_tc
plumb_full <- stats::median(plumb[full])
plumb_rest <- stats::median(plumb[!full & g$wb_tc > 0])
if (plumb_full > rp$rp_plumbing) {
  stop(sprintf("TerraClimate runoff differs from ppt_tc - aet_tc by a median %.1f %% at %d fully covered gauges: a sampling fault",
               plumb_full, sum(full)), call. = FALSE)
}

# TerraClimate's gap to the balance in four terms that sum to it
g$t_p <- g$ppt_tc - g$p_yr
g$t_a <- -(g$aet_tc - g$aet_cfu)
g$t_s <- g$q_ann - g$wb_tc
g$t_z <- -(g$bal - (g$p_yr - g$aet_cfu))
g$gap <- g$q_ann - g$bal
stopifnot(all(abs(g$t_p + g$t_a + g$t_s + g$t_z - g$gap) <= 1e-8 * pmax(1, abs(g$gap))))

# verdicts
strip <- function(v) sub("^unstable [(](.*)[)]$", "\\1", v)
# rule: the environment whose rp_judge() and rp_error() give the verdicts
judge_set <- function(d, z, rule = rp) {
  pr <- if (is.null(z)) prov_ratio else zone_ratio(z)
  per <- function(mod, obs) if (is.na(pr)) NA else rule$rp_error(mod * pr, obs)
  chk <- !is.null(z)
  dt <- d[d$tc_ok, ]
  di <- d[d$iso_ok, ]
  v_tc <- rule$rp_judge(dt$err_tc, dt$err_b, check_n = chk)
  v_tin <- rule$rp_judge(di$err_tin, di$err_b, if (nrow(di)) per(di$tin, di$obs) else NULL, check_n = chk)
  v_idw <- rule$rp_judge(di$err_idw, di$err_b, if (nrow(di)) per(di$idw, di$obs) else NULL, check_n = chk)
  if (v_tin != v_idw) v_tin <- paste0(v_tin, ", surface-dependent")
  data.frame(zone = if (is.null(z)) "BC" else z, ratio = pr,
             n_tc = nrow(dt), tc = med(dt$err_tc), b_tc = med(dt$err_b), v_tc = v_tc,
             n_iso = nrow(di), tin = med(di$err_tin), idw = med(di$err_idw), b_iso = med(di$err_b),
             tin_period = if (nrow(di) && !is.na(pr)) med(per(di$tin, di$obs)) else NA_real_,
             v_tin = v_tin, v_idw = v_idw)
}
judge_geo <- function(d, z) {
  d <- d[d$geo_ok, ]
  data.frame(zone = if (is.null(z)) "BC" else z, n = nrow(d), geo = med(d$err_geo), bal = med(d$err_b),
             own = med(d$err_geo_own), ratio = med(d$geo_ratio),
             v = rp$rp_judge(d$err_geo, d$err_b, err_period = NULL, check_n = !is.null(z)))
}
med <- function(x) if (length(x)) stats::median(x) else NA_real_
zones <- sort(unique(g$zone), method = "radix")
by_zone <- function(f, ...) {
  rbind(f(g, NULL, ...), do.call(rbind, lapply(zones, function(z) f(g[g$zone == z, ], z, ...))))
}
vd <- by_zone(judge_set)
vg <- by_zone(judge_geo)
# the amendment's "Versions": the first two products' verdicts are the rule's as first registered
if (!identical(vd, by_zone(judge_set, rule = rp0))) {
  stop("TerraClimate's or the isolines' verdicts differ under the rule as first registered", call. = FALSE)
}

# ---- report ----------------------------------------------------------------------------------
out <- character()
say <- function(...) out <<- c(out, ...)
f1 <- function(x) ifelse(is.na(x), "     -", sprintf("%+6.1f", x))
fq <- function(x) if (length(x)) sprintf("%+6.1f [%+6.1f, %+6.1f]", stats::median(x),
                                         stats::quantile(x, 0.25, names = FALSE), stats::quantile(x, 0.75, names = FALSE)) else "                       -"
fw <- function(x) if (length(x)) sprintf("%3.0f %%", 100 * mean(rp$rp_inside(x))) else "    -"
nse_med <- function(obs, mod, rows) {
  if (!any(rows)) return(NA_real_)
  stats::median(vapply(which(rows), function(k) wet:::wet_nse(obs[k, ], mod[k, ]), 0))
}
shares <- function(m) m / rowSums(m)

# one line per object of a store this run read, with its md5
store_lines <- function(z, qk) {
  n <- function(a, keys) sprintf("%s/%s: %d chunk%s", z$zs, a, length(keys), if (length(keys) == 1) "" else "s")
  arr <- list(time = z$time_keys, river_id = z$rid_keys, Q = qk)
  c(sprintf("  %-54s %s", paste0(z$zs, "/", z$meta), md5(file.path(mirror, z$zs, z$meta))),
    sprintf("  %-54s %s", mapply(n, names(arr), arr), vapply(arr, chunk_digest, "")),
    sprintf("  Q is %.0f x %.0f in chunks of %.0f x %.0f; fill value as read %s.", z$shape[1], z$shape[2], z$chunks[1],
            z$chunks[2], format(z$fill)))
}
say(sprintf("# TerraClimate runoff, the 1961-1990 runoff isolines and GEOGLOWS v2 at the calibration gauges (#243, #225, #244), HYDAT %s", release),
    "",
    "The rule: scripts/runoff_products_rule.R, registered before this script or any product value existed; its Amendment 1 adds GEOGLOWS v2,",
    "registered before any GEOGLOWS discharge value was read.",
    sprintf("Rule md5 %s (registered at %s, Amendment 1 at %s). Code commit %s (the last commit to %s).",
            rule_md5, substr(rule_commit, 1, 8), substr(amend_commit, 1, 8), code_commit, paste(code_paths, collapse = ", ")),
    "Versions: GEOGLOWS has no verdict under the rule as first registered, which has no way to score a reach product. TerraClimate's and the",
    "isolines' verdicts, computed again with the functions as first registered, are the same, so section 8 gives them once.",
    sprintf("Fit: province run %s, cv_aet-cfu.rds under scoring md5 %s; gauges and routed PCIC from %s (md5 %s), held equal to the fit.",
            basename(key_dir), substr(score_code_md5, 1, 8), f_bundle, md5(f_bundle)),
    "The products are references here, never inputs. Error is modelled over observed, in %; within is |error| <= 20 %.",
    "",
    "## 1. Inputs",
    "",
    sprintf("TerraClimate: %s, md5 %s; variable q, 12 layers, read at its own %.6f x %.6f degree lattice, cropped to lon %g to %g, lat %g to %g.",
            tc_url, tc_md5, tc_res[1], tc_res[2], tc_ext[1], tc_ext[2], tc_ext[3], tc_ext[4]),
    sprintf("Isolines: WHSE_WATER_MANAGEMENT.HYDZ_ANNUAL_RUNOFF_LINE (OGL-BC), %d lines (the server's numberMatched %d), md5 %s.",
            nrow(lines), n_hits, lines_md5),
    sprintf("  levels (mm): %s", paste(sprintf("%g x%d", as.numeric(names(table(lv))), as.integer(table(lv))), collapse = ", ")),
    "  no two lines of different levels touch or cross.",
    sprintf("  densified to %d m: %d points. Gridded by sf's GDAL %s on BC Albers, %d m cells, x %d to %d, y %d to %d:",
            as.integer(densify_m), n_pts, gdal_sf, as.integer(grid_tr), as.integer(grid_txe[1]), as.integer(grid_txe[2]),
            as.integer(grid_tye[2]), as.integer(grid_tye[1])),
    sprintf("  TIN -a %s; inverse distance -a %s.", alg_tin, alg_idw),
    sprintf("  cells with a value: TIN %d, inverse distance %d; flat-triangle cells (TIN within %g mm of a level) %d.",
            iso_cells[[1]], iso_cells[[2]], flat_tol, sum(terra::values(iso[["iso_flat"]]) == 1, na.rm = TRUE)),
    sprintf("Samples: TerraClimate %s, isolines %s, over %d watershed groups; upstream means over %d first-level codes: %s.",
            sets$tc$key, sets$iso$key, nrow(ext_g), length(codes), paste(codes, collapse = " ")),
    "",
    "GEOGLOWS v2: the retrospective simulation, as fetched from s3://geoglows-v2/ in this run, taken as not bias-corrected (inferred from",
    sprintf("  GEOGLOWS's documentation; no page names the yearly store). Reaches from %s,", f_xrep),
    sprintf("  table %s (canonical text md5 %s), held to this fit's stations, areas and HYDAT locations.", xw_file,
            wet:::wet_md5_text(xwalk_text(xw))),
    "  Chunks of one array are given by count and the md5 of their key and md5 lines; each chunk's md5 is in logs/267/geoglows_fetch.tsv.",
    store_lines(gy, qk_y), store_lines(gd, qk_d),
    sprintf("  %-54s %s", "licenses.md", md5(file.path(mirror, "licenses.md"))),
    "  Licence: GEOGLOWS v2 model output CC BY 4.0; its TDX-Hydro hydrography CC BY-SA 4.0; the ERA5 runoff it routes CC BY 4.0, copyright European",
    "  Centre for Medium-Range Weather Forecasts (ECMWF), www.ecmwf.int; ECMWF accepts no liability for any error or omission in the data. Here its",
    "  yearly means are averaged over 1981-2010 and divided by each reach's drainage area.",
    "",
    "## 2. Gauges each product scores",
    "",
    sprintf("315 calibration gauges (%d lake outlets); routed PCIC's shared set 283. A product is scored where it covers at least %.0f %% of the basin.",
            sum(g$lake), 100 * rp$rp_coverage),
    sprintf("TerraClimate scores %d; isolines (both surfaces) %d. GEOGLOWS scores the %d the crosswalk matched to a reach.",
            sum(g$tc_ok), sum(g$iso_ok), sum(g$geo_ok)),
    "",
    "Not scored, with each product's coverage and the reason, which is the only way a cell has no value: for TerraClimate, a cell the file leaves empty;",
    "for the isolines, a cell beyond the TIN's triangulation or more than 50 km from an isoline vertex. The lake-outlet flag is shown beside, not tested.",
    "")
nd <- g[!g$tc_ok | !g$iso_ok, ]
nd$reason <- ifelse(!nd$tc_ok & !nd$iso_ok, "both: empty TerraClimate cells; beyond the isolines' surfaces",
                    ifelse(!nd$tc_ok, "TerraClimate: empty cells", "isolines: beyond the surfaces"))
say(sprintf("%-8s %-4s %-5s %8s %8s  %-36s %s", "station", "zone", "lake", "tc_cov", "iso_cov", "name", "reason"),
    sprintf("%-8s %-4s %-5s %8.3f %8.3f  %-36s %s", nd$station_number, nd$zone, ifelse(nd$lake, "yes", "no"),
            nd$tc_cov, nd$iso_cov, nd$station_name, nd$reason), "")
say("By zone: gauges, TerraClimate not scored, isolines not scored",
    sprintf("  zone %s: %3d gauges, TerraClimate %2d, isolines %2d", zones,
            vapply(zones, function(z) sum(g$zone == z), 1L),
            vapply(zones, function(z) sum(g$zone == z & !g$tc_ok), 1L),
            vapply(zones, function(z) sum(g$zone == z & !g$iso_ok), 1L)), "")
ng <- g[!g$geo_ok, ]
n_geo <- function(z, what) sum(g$zone %in% z & g$geo_status == what)
say(sprintf("GEOGLOWS, not scored: %d gauges with reaches within %g m and none within %g %% of the gauge's FWA area, %d with no reach within %g m.",
            n_geo(zones, "no eligible reach"), rp$rp_xwalk_radius_m, 100 * rp$rp_xwalk_area, n_geo(zones, "no candidate"),
            rp$rp_xwalk_radius_m),
    "By zone: gauges, matched, no reach near in area, no reach within the radius",
    sprintf("  zone %s: %3d gauges, %2d, %2d, %2d", zones, vapply(zones, function(z) sum(g$zone == z), 1L),
            vapply(zones, n_geo, 1L, "matched"), vapply(zones, n_geo, 1L, "no eligible reach"),
            vapply(zones, n_geo, 1L, "no candidate")), "",
    "Each unmatched gauge, with the area ratio (reach over FWA) and distance of its candidate nearest in area:",
    sprintf("%-8s %-4s %7s %7s  %s", "station", "zone", "ratio", "dist m", "reason"),
    sprintf("%-8s %-4s %7s %7s  %s", ng$station_number, ng$zone, ifelse(is.na(ng$geo_ratio), "-", sprintf("%.3f", ng$geo_ratio)),
            ifelse(is.na(ng$geo_dist), "-", sprintf("%.0f", ng$geo_dist)), ng$geo_status), "")

say("## 3. Plumbing checks",
    "",
    "TerraClimate's runoff against the province run's ppt_tc - aet_tc.",
    "",
    sprintf("Median |q - (ppt_tc - aet_tc)| / (ppt_tc - aet_tc): %.2f %% at the %d gauges TerraClimate covers fully (bound %g %%: passed); %.2f %% at the other %d.",
            plumb_full, sum(full), rp$rp_plumbing, plumb_rest, sum(!full)),
    "ppt_tc and aet_tc are bilinear on the 30\" grid and filled from climr and CGIAR where TerraClimate is empty, so only full cover tests the sampling.",
    "",
    sprintf("GEOGLOWS's yearly store against its daily store, 1981-2010 mean at %d of the %d matched reaches, by area (bound %g %%: passed); largest %.4f %%.",
            nrow(gp), length(unique(g$geo_id[g$geo_ok])), rp$rp_geo_plumbing, max(gp$pct)),
    sprintf("  %10s %12s %14s %14s %9s", "river_id", "area km2", "yearly m3/s", "daily m3/s", "diff %"),
    sprintf("  %10.0f %12.1f %14.4f %14.4f %9.4f", gp$river_id, gp$area_km2, gp$y, gp$d, gp$pct),
    "")

score_rows <- function(d, label, star_tc = FALSE, star_iso = FALSE, star_geo = FALSE) {
  dg <- d[d$geo_ok, ]
  lg <- paste0(label, if (star_geo) "*" else "")
  dt <- d[d$tc_ok, ]
  di <- d[d$iso_ok, ]
  lt <- paste0(label, if (star_tc) "*" else "")
  li <- paste0(label, if (star_iso) "*" else "")
  c(sprintf("%-4s TerraClimate n %3d  %s %s | balance %s %s | routed n %3d %s %s", lt, nrow(dt), fq(dt$err_tc), fw(dt$err_tc),
            fq(dt$err_b), fw(dt$err_b), sum(dt$shared), fq(dt$err_r[dt$shared]), fw(dt$err_r[dt$shared])),
    sprintf("%-4s isolines TIN  n %3d  %s %s | balance %s %s | routed n %3d %s %s", li, nrow(di), fq(di$err_tin), fw(di$err_tin),
            fq(di$err_b), fw(di$err_b), sum(di$shared), fq(di$err_r[di$shared]), fw(di$err_r[di$shared])),
    sprintf("%-4s isolines IDW  n %3d  %s %s", li, nrow(di), fq(di$err_idw), fw(di$err_idw)),
    sprintf("%-4s GEOGLOWS v2   n %3d  %s %s | balance %s %s | routed n %3d %s %s", lg, nrow(dg), fq(dg$err_geo), fw(dg$err_geo),
            fq(dg$err_b), fw(dg$err_b), sum(dg$shared), fq(dg$err_r[dg$shared]), fw(dg$err_r[dg$shared])))
}
say("## 4. Annual error, % (median [middle half], share within +-20 %), each beside the balance and routed PCIC at the same gauges",
    "",
    "Routed PCIC over those gauges that are also among its 283 shared gauges. A row whose product scores fewer than 5 gauges in its zone is marked * and not read.",
    "",
    score_rows(g, "BC"), "")
for (z in zones) {
  d <- g[g$zone == z, ]
  say(score_rows(d, z, star_tc = sum(d$tc_ok) < rp$rp_min_gauges, star_iso = sum(d$iso_ok) < rp$rp_min_gauges,
                 star_geo = sum(d$geo_ok) < rp$rp_min_gauges))
}
say("")

say("## 5. TerraClimate's months: median per-gauge NSE (monthly runoff) and share NSE (twelve monthly shares)",
    "",
    sprintf("At the %d gauges TerraClimate scores: TerraClimate monthly %.2f, share %.2f; balance monthly %.2f, share %.2f.",
            sum(g$tc_ok), nse_med(obs_m, tc_m, g$tc_ok), nse_med(shares(obs_m), shares(tc_m), g$tc_ok),
            nse_med(obs_m, bal_m, g$tc_ok), nse_med(shares(obs_m), shares(bal_m), g$tc_ok)),
    sprintf("At the %d of them in routed PCIC's shared set: TerraClimate monthly %.2f, share %.2f; balance %.2f, %.2f; routed PCIC %.2f, %.2f.",
            sum(g$tc_ok & g$shared), nse_med(obs_m, tc_m, g$tc_ok & g$shared),
            nse_med(shares(obs_m), shares(tc_m), g$tc_ok & g$shared),
            nse_med(obs_m, bal_m, g$tc_ok & g$shared), nse_med(shares(obs_m), shares(bal_m), g$tc_ok & g$shared),
            nse_med(obs_m, routed_m, g$tc_ok & g$shared), nse_med(shares(obs_m), shares(routed_m), g$tc_ok & g$shared)),
    "")

di <- g[g$iso_ok, ]
spread <- 100 * (di$idw - di$tin) / di$tin
say("## 6. The isolines: TIN against inverse distance, and the flat-triangle share",
    "",
    sprintf("Inverse distance over TIN, %% at the %d scored gauges: median %+.1f, middle half %+.1f to %+.1f, largest |difference| %.1f.",
            nrow(di), stats::median(spread), stats::quantile(spread, 0.25, names = FALSE),
            stats::quantile(spread, 0.75, names = FALSE), max(abs(spread))),
    sprintf("Share of basin area on flat triangles: median %.2f; %d gauges above 0.5. Both surfaces share that bias; their spread cannot show it.",
            stats::median(di$flat), sum(di$flat > 0.5)),
    "The isolines were drawn from Water Survey of Canada gauges, so they are not independent of the gauges they are scored at.",
    "",
    sprintf("%-4s %3s %12s %12s", "zone", "n", "IDW-TIN %", "flat share"),
    vapply(zones, function(z) {
      k <- di$zone == z
      if (!any(k)) return(sprintf("%-4s %3d %12s %12s", z, 0L, "-", "-"))
      sprintf("%-4s %3d %+12.1f %12.2f", z, sum(k), stats::median(spread[k]), stats::median(di$flat[k]))
    }, ""), "")

say("## 7. The period: 1981-2010 over 1961-1990 mean annual flow at long-record natural HYDAT gauges",
    "",
    sprintf("%d natural BC gauges with at least %d complete years in each period; province-wide ratio %.3f. A zone needs %d for a ratio.",
            nrow(pg_st), rp$rp_period_years, prov_ratio, rp$rp_period_min),
    sprintf("  zone %s: %2d gauges, ratio %s", sort(unique(c(zones, stats::na.omit(pg_st$zone))), method = "radix"),
            vapply(sort(unique(c(zones, stats::na.omit(pg_st$zone))), method = "radix"), function(z) sum(pg_st$zone %in% z), 1L),
            vapply(sort(unique(c(zones, stats::na.omit(pg_st$zone))), method = "radix"), function(z) {
              r <- zone_ratio(z)
              if (is.na(r)) "     -" else sprintf("%6.3f", r)
            }, "")),
    sprintf("  outside every zone polygon: %d gauges.", sum(is.na(pg_st$zone))),
    "")

say("## 8. Verdicts (median annual error, %, product and balance over the product's scored gauges)",
    "",
    sprintf("%-4s %3s %7s %7s  %-28s | %3s %7s %7s %7s %7s  %-44s %s", "zone", "n", "TC", "bal", "TerraClimate",
            "n", "TIN", "IDW", "bal", "period", "isolines (TIN)", "isolines (IDW)"),
    sprintf("%-4s %3d %s %s  %-28s | %3d %s %s %s %s  %-44s %s", vd$zone, vd$n_tc, f1(vd$tc), f1(vd$b_tc), vd$v_tc,
            vd$n_iso, f1(vd$tin), f1(vd$idw), f1(vd$b_iso), f1(vd$tin_period), vd$v_tin, vd$v_idw),
    "",
    "period: the TIN's median error with its values multiplied by the zone's period ratio (section 7).",
    "",
    "GEOGLOWS v2, over the matched gauges; own: the median error over each gauge's own complete years (those behind its observed runoff), deciding nothing.",
    sprintf("%-4s %3s %7s %7s %7s  %s", "zone", "n", "GEO", "bal", "own", "GEOGLOWS v2"),
    sprintf("%-4s %3d %s %s %s  %s", vg$zone, vg$n, f1(vg$geo), f1(vg$bal), f1(vg$own), vg$v),
    "")

material <- function(v) !strip(sub(", surface-dependent$", "", v)) %in% c("not material", "too few")
say("## 9. Evidence for each material disagreement",
    "")
mt <- vd[material(vd$v_tc), ]
if (nrow(mt)) {
  say("TerraClimate: its gap to the balance (q - cv_ann), median mm over the zone's scored gauges, in four terms that sum to it at every gauge:",
      "precipitation ppt_tc - p_yr; AET -(aet_tc - aet_cfu); TerraClimate's storage and fill q - (ppt_tc - aet_tc); the zone adjustment -(cv_ann - (p_yr - aet_cfu)).",
      "Each column is that term's median, so the four sum to the gap at every gauge but their medians need not sum to the gap's median.",
      "TerraClimate uses no gauge.",
      sprintf("%-4s %-28s %7s %7s %7s %7s %7s", "zone", "verdict", "gap", "P", "AET", "storage", "zone adj"))
  for (k in seq_len(nrow(mt))) {
    d <- if (mt$zone[k] == "BC") g[g$tc_ok, ] else g[g$tc_ok & g$zone == mt$zone[k], ]
    say(sprintf("%-4s %-28s %+7.0f %+7.0f %+7.0f %+7.0f %+7.0f", mt$zone[k], mt$v_tc[k], stats::median(d$gap),
                stats::median(d$t_p), stats::median(d$t_a), stats::median(d$t_s), stats::median(d$t_z)))
  }
  say("")
} else {
  say("TerraClimate: no material disagreement.", "")
}
mi <- vd[material(vd$v_tin), ]
if (nrow(mi)) {
  say("Isolines: drawn from Water Survey of Canada gauges, for 1961-1990; the period ratio and the period-scaled median are in sections 7 and 8.",
      sprintf("%-4s %-44s %7s %7s %7s %7s", "zone", "verdict", "TIN", "bal", "ratio", "period"),
      sprintf("%-4s %-44s %s %s %s %s", mi$zone, mi$v_tin, f1(mi$tin), f1(mi$b_iso),
              ifelse(is.na(mi$ratio), "      -", sprintf("%7.3f", mi$ratio)), f1(mi$tin_period)), "")
} else {
  say("Isolines: no material disagreement.", "")
}
mg <- vg[material(vg$v), ]
if (nrow(mg)) {
  say("GEOGLOWS: assimilates no observed flow, by its documentation, and is taken as not bias-corrected (section 1); it routes ERA5 runoff.",
      "ratio: the median drainage area of the matched reaches over the gauges' FWA area; gap: the median of its runoff less the balance's, mm.",
      sprintf("%-4s %-28s %7s %7s %7s %7s %7s", "zone", "verdict", "GEO", "bal", "own", "ratio", "gap"))
  for (k in seq_len(nrow(mg))) {
    d <- if (mg$zone[k] == "BC") g[g$geo_ok, ] else g[g$geo_ok & g$zone == mg$zone[k], ]
    say(sprintf("%-4s %-28s %7s %7s %7s %7.3f %+7.0f", mg$zone[k], mg$v[k], f1(mg$geo[k]), f1(mg$bal[k]), f1(mg$own[k]),
                mg$ratio[k], stats::median(d$geo_mm - d$bal)))
  }
  say("")
} else {
  say("GEOGLOWS: no material disagreement.", "")
}

say("## 10. Per gauge (annual mm; errors in %)",
    "",
    sprintf("%-8s %-4s %7s %6s %6s %7s %6s %6s %6s %6s %5s %6s %6s", "station", "zone", "obs", "bal", "routed",
            "tc_mm", "tc", "tin", "idw", "flat", "lake", "tc_cv", "iso_cv"),
    sprintf("%-8s %-4s %7.0f %s %s %7.0f %s %s %s %6.2f %5s %6.3f %6.3f", g$station_number, g$zone, g$obs, f1(g$err_b),
            f1(g$err_r), g$q_ann, f1(g$err_tc), f1(g$err_tin), f1(g$err_idw), g$flat, ifelse(g$lake, "yes", "no"),
            g$tc_cov, g$iso_cov),
    "")
gg <- g[g$geo_ok, ]
say("GEOGLOWS v2 at its matched gauges (attribution and licence: section 1). ratio: the reach's drainage area over the gauge's FWA area;",
    "geo: error over 1981-2010; own: error over the gauge's own complete years.",
    sprintf("%-8s %-4s %10s %7s %7s %7s %7s %6s %5s %6s", "station", "zone", "river_id", "ratio", "dist m", "obs", "geo_mm",
            "geo", "years", "own"),
    sprintf("%-8s %-4s %10.0f %7.3f %7.0f %7.0f %7.0f %s %5d %s", gg$station_number, gg$zone, gg$geo_id, gg$geo_ratio, gg$geo_dist,
            gg$obs, gg$geo_mm, f1(gg$err_geo), lengths(own_years[gg$station_number]), f1(gg$err_geo_own)),
    "")

sub3 <- substr(g$station_number, 1, 3)
say("## 11. GEOGLOWS v2: the crosswalk's drainage areas by region",
    "",
    "The reach's drainage area (DSContArea) over the gauge's FWA area, by Water Survey of Canada sub-drainage: the matched reach, or where none is",
    "within the rule's 10 % the candidate nearest in area. A ratio off 1 over a whole region is a difference between the two drainage maps.",
    sprintf("  %-4s %6s %8s %7s %7s %7s", "sub", "gauges", "matched", "median", "least", "most"),
    vapply(sort(unique(sub3), method = "radix"), function(z) {
      r <- g$geo_ratio[sub3 == z & !is.na(g$geo_ratio)]
      if (!length(r)) return(sprintf("  %-4s %6d %8d %7s %7s %7s", z, sum(sub3 == z), 0L, "-", "-", "-"))
      sprintf("  %-4s %6d %8d %7.3f %7.3f %7.3f", z, sum(sub3 == z), sum(g$geo_ok[sub3 == z]), stats::median(r), min(r), max(r))
    }, ""))

writeLines(out, report)
stamp("wrote ", report)
