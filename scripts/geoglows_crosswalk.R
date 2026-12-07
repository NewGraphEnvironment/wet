# Each calibration gauge to one GEOGLOWS v2 reach (TDX-Hydro), under Amendment 1
# of the rule registered in scripts/runoff_products_rule.R (#244, #267). It reads
# the hydrography, the model table and the yearly store's river_id coordinate,
# and no discharge value: GEOGLOWS's flow is scored by
# scripts/runoff_products_compare.R through the table this script caches.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/geoglows_crosswalk.R
#
# Every byte of the public bucket s3://geoglows-v2/ is fetched by key through
# fetch() below into a local mirror, <WET_DATA_ROOT>/runoff_products/raw/geoglows/
# (the key's path under it), each request logged to
# <WET_DATA_ROOT>/logs/267/geoglows_fetch.tsv, and read from the mirror; a file
# already in the mirror is not fetched again. Read: hydrography-global/
# vpu-boundaries.gpkg; hydrography/vpu=<n>/streams_<n>.gpkg for each processing
# unit within rp_xwalk_unit_m of a gauge; tables/v2-model-table.parquet; and
# retrospective/yearly-timeseries.zarr's .zmetadata and every chunk of river_id,
# decoded by the GDAL terra links (its gdalmdimtranslate, Zarr to netCDF, read
# with ncdf4).
#
# Gauges: the fit's calibration gauges (scripts/wb_cv_lib.R's cal: station and
# accumulated FWA area, cal$area_km2), located at HYDAT's STATIONS LATITUDE and
# LONGITUDE. No zone: the zones moved with blending (#263), the gauges and their
# areas did not, so the table holds nothing that moves with the fit; the compare
# script reports the unmatched gauges by zone, on the fit it scores.
#
# The table is cached under <WET_DATA_ROOT>/runoff_products/, keyed on the
# inputs' md5s, the rule file's md5 and this script's, and named in the report by
# the md5 of its canonical text (xwalk_text()), which the compare script holds it
# to. Report: data/checks/geoglows_crosswalk_<release>.txt, byte-identical on a
# rerun. It refuses an uncommitted file under `code_paths` or data/checks/.

source("scripts/wb_cv_lib.R")  # load_all(), cal, release, key_dir, wb_hydat(), stamp()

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
rule_md5 <- local({
  now <- readBin(rule_file, "raw", file.size(rule_file))
  reg <- git_bytes(rule_commit, rule_file)
  # the rule as first registered is a byte prefix of the file: Amendment 1 only appends
  if (length(now) < length(reg) || !identical(now[seq_along(reg)], reg)) {
    stop(rule_file, " does not begin with the file at its registering commit ", substr(rule_commit, 1, 8), call. = FALSE)
  }
  if (!identical(now, git_bytes(amend_commit, rule_file))) {
    stop(rule_file, " differs from Amendment 1's commit ", substr(amend_commit, 1, 8),
         ": a later amendment is dated in the rule file and this commit moved with it", call. = FALSE)
  }
  unname(tools::md5sum(rule_file))
})
# the rule's functions and constants, in an environment of their own (the amendment's "Code")
rp <- new.env(parent = baseenv())
sys.source(rule_file, envir = rp)
if (release != rp$rp_release) stop("the rule names HYDAT ", rp$rp_release, ", not ", release, call. = FALSE)

code_paths <- c("R", "scripts", "data-raw", "inst/vignette-data", "DESCRIPTION")
dirty <- git("status", "--porcelain", "--", code_paths, "data/checks")
if (length(dirty)) stop("commit these first, so the recorded commit can rebuild the report:\n",
                        paste(dirty, collapse = "\n"), call. = FALSE)
code_commit <- substr(git("log", "-1", "--format=%H", "--", code_paths), 1, 8)

root <- Sys.getenv("WET_DATA_ROOT", "data")
rp_dir <- file.path(root, "runoff_products")
mirror <- file.path(rp_dir, "raw", "geoglows")
log_dir <- file.path(root, "logs", "267")
for (d in c(mirror, log_dir)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
report <- file.path("data", "checks", sprintf("geoglows_crosswalk_%s.txt", release))
md5 <- function(f) unname(tools::md5sum(f))
key_of <- function(...) substr(wet:::wet_md5_text(paste(c(...), collapse = "|")), 1, 10)
save_atomic <- function(x, path) {
  tmp <- paste0(path, ".part")
  saveRDS(x, tmp)
  if (!file.rename(tmp, path)) stop("could not move ", tmp, " to ", path, call. = FALSE)
}

# One logged GET: the time it was sent (UTC), the URL, the HTTP status, and the
# bytes and md5 kept. A non-200 answer keeps nothing and stops: a key not in the
# bucket stops the run, as the amendment asks of a streams file and a Q chunk.
bucket <- "https://geoglows-v2.s3.amazonaws.com"
fetch_log <- file.path(log_dir, "geoglows_fetch.tsv")
if (!file.exists(fetch_log)) writeLines("utc\turl\tstatus\tbytes\tmd5", fetch_log)
fetch <- function(url, dest, timeout = 7200) {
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
# The mirror's copy of one bucket key, fetched if absent.
get_key <- function(key) {
  dest <- file.path(mirror, key)
  if (!file.exists(dest)) {
    dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
    stamp("fetching ", key)
    fetch(paste(bucket, key, sep = "/"), dest)
  }
  dest
}
read_quiet <- function(f, ...) {
  withCallingHandlers(sf::st_read(f, quiet = TRUE, ...),
                      warning = function(w) stop("reading ", f, ": ", conditionMessage(w), call. = FALSE))
}
one_layer <- function(f) {
  lay <- sf::st_layers(f)$name
  if (length(lay) != 1) stop(f, " holds ", length(lay), " layers, not one", call. = FALSE)
  lay
}
# A file's coordinates to BC Albers metres (the amendment's "location"): lon/lat as
# read on a declared EPSG:4326, or by rp_xwalk_merc_lonlat() on a declared
# EPSG:3857 (`merc`: allowed for the streams files only); then every vertex by one
# sf::sf_project() call from rp_xwalk_lonlat to rp_xwalk_albers, written back into
# each geometry in st_coordinates()' order
proj_sfc <- function(g, what, merc = FALSE) {
  epsg <- sf::st_crs(g)$epsg
  ok <- c(4326L, if (merc) 3857L)
  if (!isTRUE(epsg %in% ok)) stop(what, " declares neither of EPSG:", paste(ok, collapse = ", "), call. = FALSE)
  g <- sf::st_zm(g)
  xy <- sf::st_coordinates(g)[, c("X", "Y"), drop = FALSE]
  if (epsg == 3857L) xy <- rp$rp_xwalk_merc_lonlat(xy)
  p <- sf::sf_project(rp$rp_xwalk_lonlat, rp$rp_xwalk_albers, xy, keep = FALSE, warn = FALSE)
  if (!all(is.finite(p))) stop(what, ": a vertex did not project", call. = FALSE)
  k <- 0L
  put <- function(x) {
    if (is.matrix(x)) {
      n <- nrow(x)
      x[, 1:2] <- p[k + seq_len(n), ]
      k <<- k + n
      return(x)
    }
    for (j in seq_along(x)) x[[j]] <- put(x[[j]])
    x
  }
  out <- lapply(g, put)
  stopifnot(k == nrow(p))
  sf::st_sfc(out, crs = sf::st_crs(rp$rp_xwalk_albers), recompute_bbox = TRUE)
}
as_id <- function(x, what) {
  x <- as.numeric(x)
  if (anyNA(x) || any(x != round(x)) || any(abs(x) >= 2^53)) {
    stop(what, " holds an id that is not a whole number below 2^53", call. = FALSE)
  }
  x
}

# ---- gauges -----------------------------------------------------------------------------------
g <- data.frame(station_number = cal$station_number, area_km2 = cal$area_km2,
                area_class = as.character(cal$area_class))
g <- g[order(g$station_number, method = "radix"), ]
rownames(g) <- NULL
stopifnot(nrow(g) == 315, !anyDuplicated(g$station_number), all(is.finite(g$area_km2) & g$area_km2 > 0))
hc <- wet:::wet_hydat_connect(wb_hydat(release))
st <- DBI::dbGetQuery(hc, "SELECT STATION_NUMBER station_number, LONGITUDE lon, LATITUDE lat FROM STATIONS
                           ORDER BY STATION_NUMBER")
DBI::dbDisconnect(hc)
i <- match(g$station_number, st$station_number)
if (anyNA(i)) {
  stop("not in HYDAT ", release, "'s STATIONS: ", paste(g$station_number[is.na(i)], collapse = ", "), call. = FALSE)
}
g$lon <- st$lon[i]
g$lat <- st$lat[i]
if (anyNA(g$lon) || anyNA(g$lat)) {
  stop("no HYDAT location: ", paste(g$station_number[is.na(g$lon) | is.na(g$lat)], collapse = ", "), call. = FALSE)
}
xy <- sf::sf_project(rp$rp_xwalk_lonlat, rp$rp_xwalk_albers, cbind(g$lon, g$lat), keep = FALSE, warn = FALSE)
stopifnot(all(is.finite(xy)))
g$x <- xy[, 1]
g$y <- xy[, 2]
pts <- sf::st_sfc(lapply(seq_len(nrow(g)), function(k) sf::st_point(xy[k, ])),
                  crs = sf::st_crs(rp$rp_xwalk_albers))
gauges_text <- paste(sprintf("%s\t%.17g\t%.17g\t%.17g", g$station_number, g$area_km2, g$lon, g$lat), collapse = "\n")
gauges_md5 <- wet:::wet_md5_text(gauges_text)

# A store's chunks of one array, as the amendment's "Provenance" names them: the
# md5 of one line per chunk (its full bucket key, a space, its md5), each ending in
# a newline (wet_md5_text() writes the last one), keys sorted by radix.
chunk_digest <- function(keys) {
  keys <- sort(keys, method = "radix")
  wet:::wet_md5_text(paste(paste(keys, md5(file.path(mirror, keys))), collapse = "\n"))
}

# ---- the yearly store's river_id ----------------------------------------------------------------
zs <- "retrospective/yearly-timeseries.zarr"
f_zmeta <- get_key(paste0(zs, "/.zmetadata"))
zmeta <- rp$rp_geo_json(f_zmeta)$metadata
# river_id's .zarray and .zattrs from .zmetadata (the copy GDAL decodes from), each
# standalone copy fetched and required identical, then checked under the rule
# (the store's root .zgroup and .zattrs too: GDAL opens a store by its .zgroup; and
# Q's, whose metadata is checked here as the scoring run checks it)
meta_keys <- c(".zgroup", ".zattrs", "river_id/.zarray", "river_id/.zattrs", "Q/.zarray", "Q/.zattrs")
for (k in meta_keys) {
  if (is.null(zmeta[[k]])) stop(zs, "'s .zmetadata has no ", k, call. = FALSE)
  own <- rp$rp_geo_json(get_key(paste0(zs, "/", k)))
  if (!rp$rp_geo_meta_same(own, zmeta[[k]])) stop(zs, "/", k, " differs from its .zmetadata entry", call. = FALSE)
}
za <- zmeta[["river_id/.zarray"]]
invisible(rp$rp_geo_zarray(za, 6838900, rp$rp_geo_rid_dtype))
rp$rp_geo_zattrs(zmeta[["river_id/.zattrs"]], "river_id", rp$rp_geo_rid_attrs)
invisible(rp$rp_geo_zarray(zmeta[["Q/.zarray"]], c(85, 6838900)))
rp$rp_geo_zattrs(zmeta[["Q/.zattrs"]])
rid_shape <- as.numeric(unlist(za$shape))
rid_chunk <- as.numeric(unlist(za$chunks))
stopifnot(length(rid_chunk) == 1, rid_chunk > 0)
rid_keys <- paste0(zs, "/river_id/", seq(0, ceiling(rid_shape / rid_chunk) - 1))
for (k in rid_keys) get_key(k)
rid_nc <- file.path(rp_dir, sprintf("geoglows_river_id_%s.nc", key_of(md5(f_zmeta), chunk_digest(rid_keys))))
if (!file.exists(rid_nc)) {
  tmp <- tempfile(fileext = ".nc", tmpdir = rp_dir)
  out <- suppressWarnings(system2("gdalmdimtranslate", c("-of", "netCDF", "-array", "river_id",
                                                        file.path(mirror, zs), tmp), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status")) || !file.exists(tmp)) {
    stop("gdalmdimtranslate river_id: ", paste(out, collapse = " "), call. = FALSE)
  }
  if (!file.rename(tmp, rid_nc)) stop("could not move ", tmp, call. = FALSE)
}
nc <- ncdf4::nc_open(rid_nc)
river_id <- as_id(ncdf4::ncvar_get(nc, "river_id"), "river_id")
ncdf4::nc_close(nc)
if (length(river_id) != rid_shape) stop("river_id decoded to ", length(river_id), " values", call. = FALSE)
if (anyDuplicated(river_id)) stop(zs, "'s river_id holds an id twice", call. = FALSE)

# ---- processing units within the margin of a gauge ----------------------------------------------
f_vpu <- get_key("hydrography-global/vpu-boundaries.gpkg")
vpu <- read_quiet(f_vpu, layer = one_layer(f_vpu))
fld <- names(vpu)[tolower(names(vpu)) %in% c("vpucode", "vpu")]
if (length(fld) != 1) stop(f_vpu, " has ", length(fld), " fields named VPUCode or vpu, not one", call. = FALSE)
vpu_n <- as.character(vpu[[fld]])
if (anyNA(vpu_n) || anyDuplicated(vpu_n)) stop(f_vpu, " holds a unit number twice, or none", call. = FALSE)
stamp("projecting ", nrow(vpu), " processing units")
vpu_g <- proj_sfc(sf::st_geometry(vpu), f_vpu)
near_u <- sf::st_is_within_distance(pts, vpu_g, rp$rp_xwalk_unit_m)
units <- sort(unique(vpu_n[unlist(near_u)]), method = "radix")
units <- units[order(as.numeric(units), units, method = "radix")]
if (any(lengths(near_u) == 0)) {
  stop("no processing unit within ", rp$rp_xwalk_unit_m, " m of ", paste(g$station_number[lengths(near_u) == 0], collapse = ", "),
       call. = FALSE)
}
stamp(length(units), " processing units within ", rp$rp_xwalk_unit_m, " m of a gauge: ", paste(units, collapse = ", "))
rm(vpu, vpu_g)

# ---- reaches within the radius ------------------------------------------------------------------
cand <- list()
all_link <- list()
f_streams <- character()
for (u in units) {
  f <- get_key(sprintf("hydrography/vpu=%s/streams_%s.gpkg", u, u))
  f_streams[u] <- f
  s <- read_quiet(f, layer = one_layer(f))
  if (!"LINKNO" %in% names(s)) stop(f, " has no LINKNO", call. = FALSE)
  link <- as_id(s$LINKNO, paste(f, "LINKNO"))
  all_link[[u]] <- link
  geo <- proj_sfc(sf::st_geometry(s), f, merc = TRUE)
  # narrowed by a test that keeps every line within the radius; the distance itself is st_distance()'s
  hit <- sf::st_is_within_distance(pts, geo, rp$rp_xwalk_radius_m + 10)
  for (k in which(lengths(hit) > 0)) {
    j <- hit[[k]]
    cand[[length(cand) + 1]] <- data.frame(station_number = g$station_number[k], unit = u, river_id = link[j],
                                           dist_m = as.numeric(sf::st_distance(pts[k], geo[j])))
  }
  stamp("unit ", u, ": ", nrow(s), " reaches, ", sum(lengths(hit) > 0), " gauges with one within the radius")
  rm(s, geo)
}
all_link <- unlist(all_link, use.names = FALSE)
if (anyDuplicated(all_link)) stop("a LINKNO is more than one feature across the streams files read", call. = FALSE)
rm(all_link)
cand <- do.call(rbind, cand)
cand <- cand[cand$dist_m <= rp$rp_xwalk_radius_m, ]   # the amendment's candidates; the lookups below are theirs

# ---- drainage area from the model table ---------------------------------------------------------
f_mt <- get_key("tables/v2-model-table.parquet")
mt <- as.data.frame(arrow::read_parquet(f_mt, col_select = c("LINKNO", "DSContArea")))
mt$LINKNO <- as_id(mt$LINKNO, "the model table's LINKNO")
if (anyDuplicated(mt$LINKNO)) stop(f_mt, " holds a LINKNO twice", call. = FALSE)
j <- match(cand$river_id, mt$LINKNO)
if (anyNA(j)) stop("candidate reaches missing from the model table: ", paste(unique(cand$river_id[is.na(j)]), collapse = ", "),
                   call. = FALSE)
cand$area_km2 <- as.numeric(mt$DSContArea[j]) / 1e6
if (!all(is.finite(cand$area_km2) & cand$area_km2 > 0)) stop("a candidate's DSContArea is not positive", call. = FALSE)
if (!all(cand$river_id %in% river_id)) {
  stop("candidate reaches missing from ", zs, "'s river_id: ",
       paste(unique(cand$river_id[!cand$river_id %in% river_id]), collapse = ", "), call. = FALSE)
}
rm(mt, river_id)

# ---- the pick -----------------------------------------------------------------------------------
x <- do.call(rbind, lapply(seq_len(nrow(g)), function(k) {
  cc <- cand[cand$station_number == g$station_number[k], ]
  p <- rp$rp_xwalk_pick(cc$river_id, cc$dist_m, cc$area_km2, g$area_km2[k])
  data.frame(station_number = g$station_number[k], status = p$status, river_id = as.numeric(p$river_id),
             ratio = p$ratio, dist_m = p$dist_m, n_cand = nrow(cc),
             area_reach_km2 = if (is.na(p$river_id)) NA_real_ else cc$area_km2[match(p$river_id, cc$river_id)],
             unit = if (is.na(p$river_id)) NA_character_ else cc$unit[match(p$river_id, cc$river_id)])
}))
xw <- cbind(g, x[-1])
stopifnot(identical(x$station_number, g$station_number))
m <- xw$status == "matched"
stopifnot(all(abs(xw$ratio[m] - 1) <= rp$rp_xwalk_area), all(xw$dist_m[m] <= rp$rp_xwalk_radius_m))

# The table's canonical text: one line per gauge, numbers to 17 digits, NA as NA.
xwalk_text <- function(d) {
  num <- function(v) ifelse(is.na(v), "NA", sprintf("%.17g", v))
  paste(c("station_number\tarea_km2\tlon\tlat\tstatus\triver_id\tarea_reach_km2\tratio\tdist_m\tunit",
          paste(d$station_number, num(d$area_km2), num(d$lon), num(d$lat), d$status, num(d$river_id),
                num(d$area_reach_km2), num(d$ratio), num(d$dist_m), ifelse(is.na(d$unit), "NA", d$unit),
                sep = "\t")), collapse = "\n")
}
xw_md5 <- wet:::wet_md5_text(xwalk_text(xw))
inputs <- c(vpu_boundaries = md5(f_vpu), model_table = md5(f_mt), zmetadata = md5(f_zmeta),
            stats::setNames(md5(file.path(mirror, zs, meta_keys)), paste0("yearly/", meta_keys)),
            river_id = chunk_digest(rid_keys),
            stats::setNames(md5(f_streams), paste0("streams_", names(f_streams))))
xw_key <- key_of(inputs, rule_md5, md5("scripts/geoglows_crosswalk.R"), gauges_md5)
f_xw <- file.path(rp_dir, sprintf("geoglows_xwalk_%s.rds", xw_key))
if (file.exists(f_xw)) {
  if (!identical(wet:::wet_md5_text(xwalk_text(readRDS(f_xw))), xw_md5)) stop(f_xw, " differs from this run's table", call. = FALSE)
} else {
  save_atomic(xw, f_xw)
}

# ---- report -------------------------------------------------------------------------------------
fmt <- function(v, d = 3) ifelse(is.na(v), "NA", formatC(v, format = "f", digits = d))
qs <- function(v) paste(fmt(stats::quantile(v, c(0, 0.1, 0.25, 0.5, 0.75, 0.9, 1), names = FALSE, type = 7)), collapse = " ")
lines <- c(
  sprintf("GEOGLOWS v2 crosswalk: calibration gauges to TDX-Hydro reaches, HYDAT %s (#244, #267)", release),
  "",
  sprintf("code commit %s; rule %s at %s (registered at %s, Amendment 1 at %s)", code_commit, rule_file,
          substr(rule_md5, 1, 8), substr(rule_commit, 1, 8), substr(amend_commit, 1, 8)),
  sprintf("gauges: %d calibration gauges of province run %s (stations and accumulated FWA areas; md5 %s)",
          nrow(g), basename(key_dir), substr(gauges_md5, 1, 8)),
  sprintf("rule: radius %g m on BC Albers from the HYDAT location; eligible within %g %% of the FWA area,",
          rp$rp_xwalk_radius_m, 100 * rp$rp_xwalk_area),
  sprintf("      bound included; pick by |log area ratio|, then distance, then river_id; units within %g m of a gauge",
          rp$rp_xwalk_unit_m),
  "",
  "Inputs (s3://geoglows-v2/, md5):",
  sprintf("  %-28s %s", names(inputs), inputs),
  sprintf("  (river_id: %d chunk(s) of %s, the md5 of their key and md5 lines; each chunk's md5 is in logs/267)",
          length(rid_keys), zs),
  "",
  "GEOGLOWS v2 hydrography is TDX-Hydro (CC BY-SA 4.0); the GEOGLOWS v2 model output is CC BY 4.0",
  "(s3://geoglows-v2/licenses.md). This report reads no discharge value.",
  "",
  sprintf("Processing units read: %s", paste(units, collapse = ", ")),
  "",
  "1. Gauges by outcome and area class",
  "")
tab <- table(factor(xw$status, c("matched", "no eligible reach", "no candidate")),
             factor(xw$area_class, levels(cal$area_class)))
tab <- cbind(tab, all = rowSums(tab))
lines <- c(lines, sprintf("  %-18s %s", "", paste(sprintf("%12s", colnames(tab)), collapse = "")))
for (r in rownames(tab)) lines <- c(lines, sprintf("  %-18s %s", r, paste(sprintf("%12d", tab[r, ]), collapse = "")))
lines <- c(lines, "",
  "2. Matched gauges: the area ratio (DSContArea / FWA area) and the distance (m), quantiles 0, 10, 25, 50, 75, 90, 100 %",
  "",
  sprintf("  ratio     %s", qs(xw$ratio[m])),
  sprintf("  distance  %s", paste(fmt(stats::quantile(xw$dist_m[m], c(0, 0.1, 0.25, 0.5, 0.75, 0.9, 1), names = FALSE), 1),
                                  collapse = " ")),
  sprintf("  gauges sharing a reach with another: %d", sum(m & xw$river_id %in% xw$river_id[m][duplicated(xw$river_id[m])])),
  "",
  "3. Per gauge (ratio and distance: the pick, or for \"no eligible reach\" the candidate first in the pick's order)",
  "",
  sprintf("  %-8s %10s %-18s %12s %7s %7s %5s", "station", "FWA km2", "status", "river_id", "ratio", "dist m", "cand"))
for (k in seq_len(nrow(xw))) {
  lines <- c(lines, sprintf("  %-8s %10s %-18s %12s %7s %7s %5d", xw$station_number[k], fmt(xw$area_km2[k], 1), xw$status[k],
                            ifelse(is.na(xw$river_id[k]), "NA", sprintf("%.0f", xw$river_id[k])), fmt(xw$ratio[k]),
                            fmt(xw$dist_m[k], 0), xw$n_cand[k]))
}
lines <- c(lines, "", sprintf("table: %s (canonical text md5 %s)", basename(f_xw), xw_md5))
writeLines(lines, report)
stamp("wrote ", report, ": ", sum(m), " of ", nrow(xw), " gauges matched")
