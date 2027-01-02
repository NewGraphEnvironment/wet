# Station temperatures, the stream network and the scoring test in one download (#425):
# s3://fresh-bc/water_temperature/fwa/v1/. What it holds, the version rule and how a source is added:
# research/temperature_test_data.md.
#
#   WET_DATA_ROOT=<main checkout>/data WET_PGHOST=127.0.0.1 Rscript scripts/temp_dataset.R
#   WET_TDS_PLANT=all ... Rscript scripts/temp_dataset.R   # a fault for each check, or one: =air
#   WET_PUBLISH=1 ... Rscript scripts/temp_dataset.R       # PUBLISH: upload the built files
#
# BUILD writes one parquet file a table, README.md, manifest.json, receipt.json and a zip of all but
# the receipt into <WET_DATA_ROOT>/publish/water_temperature/fwa/v1_unchecked/, checks the files as
# written (scripts/temp_dataset_check_lib.R), writes data/checks/temp_dataset_v1.txt, and moves them to
# .../fwa/v1/ only when every check has passed: whatever stops the run, v1/ then holds no build. Two
# builds on the same inputs write the same bytes, receipt.json aside, which holds the time.
#
# Version 1 rests on the numbers the baseline was scored on: the gauges' water and air as read on
# fill_read_date (scripts/temp_fill_validate.R), the holdout frame data/checks/temp_baseline_frame.txt
# names, the stored scores of the gauges and of the logger sites, and HYDAT 20260717. Beside them it
# needs the loggers' files in wet's cache (never fetched here), cd at the air's version, the published
# catchment tree's local build, and a database holding the main-flow tree's area build. It works on
# WET_WORKERS processes (4).
#
# PUBLISH refuses unless the report at HEAD names these files with no FAIL, no file in tds_code_files
# has changed since the build's commit, and this version is not live yet: a published version never
# changes. It uploads every file, reads each back with no login, and only then puts the manifest, so a
# run that stopped partway goes on when run again. Anonymous reads under water_temperature/* need a
# bucket-policy change made outside this repo.

publish <- identical(Sys.getenv("WET_PUBLISH"), "1")
plant <- Sys.getenv("WET_TDS_PLANT")
message(if (publish) "PUBLISH run" else if (nzchar(plant)) "PLANT run (no build, no upload)" else
  "BUILD run (no upload)")
suppressMessages(devtools::load_all(quiet = TRUE))
source("scripts/temp_baseline_lib.R")
source("scripts/temp_baseline_loggers_lib.R")
source("scripts/temp_baseline_loggers_rule.R")  # the logger series the rule names
source("scripts/temp_kriging_network_lib.R")
source("scripts/temp_dataset_lib.R")
source("scripts/temp_dataset_check_lib.R")
source("scripts/segment_traits_lib.R")          # trait_area_gauges
options(width = 160)
started <- Sys.time()
stamp <- function(...) message(sprintf("%5.0f s  ", as.numeric(difftime(Sys.time(), started, units = "secs"))), ...)
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
workers <- as.integer(Sys.getenv("WET_WORKERS", "4"))
root <- file.path(data_root, "publish", tds_id)
unchecked <- paste0(root, "_unchecked")
f_report <- file.path("data", "checks", sprintf("temp_dataset_%s.txt", tds_version))
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
if (publish) {
  tds_publish_run(root, f_report, git)
  quit(save = "no")
}
# the code, and the tracked reports the inputs and the checks' references are read from
dirty <- git("status", "--porcelain", "--", "R", "scripts", "inst", "DESCRIPTION", "data/checks",
             paste0(":(exclude)", f_report))
if (length(dirty)) stop("commit these first, so the report's commit can rebuild the files:\n",
                        paste(dirty, collapse = "\n"))
wet_commit <- git("rev-parse", "HEAD")
if (!nzchar(plant)) {
  # a build that goes on to stop must not leave the last one looking like its own
  for (d in c(root, unchecked)) {
    dir.create(d, recursive = TRUE, showWarnings = FALSE)
    unlink(list.files(d, "[.](parquet|json|md|zip)$", full.names = TRUE))
    stopifnot(!length(list.files(d)))
  }
}

# A list's results from forked workers, one job at a time, a job's error stopping the run. Not for
# anything that holds a connection or reads a remote raster.
on_workers <- function(x, f) {
  out <- parallel::mclapply(x, f, mc.cores = workers, mc.preschedule = FALSE)
  bad <- vapply(out, function(o) inherits(o, "try-error") || is.null(o), NA)
  if (any(bad)) stop("a worker failed: ", paste(unlist(out[bad])[1], collapse = " "), call. = FALSE)
  out
}

# ---- what version 1 rests on ----------------------------------------------------------------------
tk <- new.env()
tb_take("scripts/temp_fill_validate.R", c("fill_read_date", "fill_files", "truth_years", "gsdd_year"), tk)
tb_take("scripts/temp_baseline_traits.R", c("stuck_sd", "truth_split"), tk)
fr <- tb_frame_read(file.path(data_root, "temp_baseline"))
stopifnot(identical(fr$key, tbl_gauge_frame), identical(fr$provenance$release, tds_release))
# read directly: fill_load() leaves out the gauge with no air
f_in <- tk$fill_files(file.path(data_root, "temp_fill"))
if (!all(file.exists(f_in))) {
  stop("absent, or cd is not the version the air was read with: ", paste(f_in[!file.exists(f_in)], collapse = ", "))
}
if (!tb_inputs_line(unname(f_in)) %in% readLines(tb_frame_report)) {
  stop("the water and air are not the ones the frame's report names")
}
pinned <- readRDS(f_in[["water"]])
pinned_air <- as.data.frame(readRDS(f_in[["air"]]))
f_gauge <- file.path(data_root, "temp_baseline", sprintf("scores_%s.rds", fr$key))
gs <- readRDS(f_gauge)
logger_report <- readLines(file.path("data", "checks", "temp_baseline_loggers.txt"))
logger_key <- sub("^logger key: ([0-9a-f]{10}) .*$", "\\1", grep("^logger key: ", logger_report, value = TRUE))
f_logger <- file.path(data_root, "temp_baseline", "loggers", sprintf("scores_%s_%s.rds", fr$key, logger_key))
f_stored <- file.path(data_root, "temp_baseline", "loggers", sprintf("inputs_%s.rds", logger_key))
if (!sprintf("logger inputs: %s md5 %s", basename(f_stored), unname(tools::md5sum(f_stored))) %in% logger_report) {
  stop("the stored logger inputs are not the ones the logger report names")
}
ls_ <- readRDS(f_logger)
stored <- readRDS(f_stored)
stopifnot(identical(tbl_series_md5_of(), tbl_series_md5), identical(ls_$gauge_frame, fr$key),
          identical(ls_$key, logger_key),
          identical(as.character(utils::packageVersion("gsdd")), tbl_gsdd))
stamp("inputs read: ", nrow(pinned), " gauge days, ", nrow(stored$water), " scored logger days")

pg <- function() {
  DBI::dbConnect(
    RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10, bigint = "numeric"
  )
}
conn <- pg()
n_tree <- DBI::dbGetQuery(conn, "SELECT count(*) AS n FROM fwapg.mainflow_tree_area")$n
if (n_tree != tds_reaches) stop("the database's main-flow tree holds ", n_tree, " reaches, not version 1's ",
                                tds_reaches)

# ---- the sources ------------------------------------------------------------------------------------
con <- wet:::wet_hydat_connect(wet:::wet_hydat(tds_release))
hydat <- DBI::dbGetQuery(con, "
  SELECT s.STATION_NUMBER station_number, s.STATION_NAME station_name, s.LONGITUDE lon, s.LATITUDE lat,
         s.DRAINAGE_AREA_GROSS drainage_area_gross_km2, r.REGULATED regulated
  FROM STATIONS s LEFT JOIN STN_REGULATION r USING (STATION_NUMBER) ORDER BY s.STATION_NUMBER")
DBI::dbDisconnect(con)
hydat <- hydat[hydat$station_number %in% pinned$station_number, ]

gauges_read <- function() {
  ids <- sort(unique(pinned$station_number), method = "radix")
  sn <- wet_station_snap(conn, hydat[c("station_number", "lon", "lat", "drainage_area_gross_km2")])
  i <- match(ids, hydat$station_number)
  j <- match(ids, sn$station_number)
  other <- tidyhydat::allstations
  k <- match(ids, other$STATION_NUMBER)
  from <- function(a, b) ifelse(is.na(i), b[k], a[i])
  ok <- sn$accepted[j] %in% TRUE
  hand <- unname(tds_by_hand[ids])
  stopifnot(all(names(tds_by_hand) %in% ids[ok]))
  list(
    sites = data.frame(
      id = ids, name = from(hydat$station_name, other$STATION_NAME), kind = "gauge",
      lon = from(hydat$lon, other$LONGITUDE), lat = from(hydat$lat, other$LATITUDE), test_group = substr(ids, 1, 4),
      linear_feature_id = ifelse(ok, ifelse(is.na(hand), sn$linear_feature_id[j], hand), NA),
      placed_by = ifelse(ok, ifelse(is.na(hand), "area", "checked"), NA),
      not_placed = ifelse(ok, NA, ifelse(is.na(i), paste("not in HYDAT", tds_release), sn$reason[j])),
      regulated = c("natural", "regulated", "unflagged")[ifelse(is.na(i), NA, ifelse(is.na(hydat$regulated[i]), 3L,
                                                                                  hydat$regulated[i] + 1L))],
      lake_outlet = ifelse(ok, sn$lake[j], NA)
    ),
    water = stats::setNames(pinned[c("station_number", tds_read_cols$water[-1])], tds_read_cols$water),
    air = data.frame(id = pinned_air$id, date = pinned_air$date, t_air_c = pinned_air$value)
  )
}
logger_sites <- tbl_sites()
# the loggers' days, read through wet's own reader; the placed ones were read, and scored, before
logger_water <- do.call(rbind, on_workers(split(logger_sites$station_number, logger_sites$series), function(ids) {
  # a site with no day is a site all the same
  withCallingHandlers(
    wet_temp_daily(ids, from = tds_window[1], to = tds_window[2], sources = names(tbl_series)),
    warning = function(w) {
      if (!startsWith(conditionMessage(w), "no water temperature found for")) stop(conditionMessage(w), call. = FALSE)
      invokeRestart("muffleWarning")
    }
  )
}))
off <- logger_sites[!logger_sites$placed, ]
off_air <- as.data.frame(tbl_strict(cd::cd_extract_daily(
  data.frame(id = off$station_number, lon = off$lon, lat = off$lat), format(tds_window[1]), format(tds_window[2]),
  variables = "tmean"
)))
tbl_same_build(off_air, pinned_air)
logger_air <- rbind(stored$air[names(off_air)], off_air)
stamp("loggers read: ", nrow(logger_water), " days at ", length(unique(logger_water$station_number)), " of ",
      nrow(logger_sites))
loggers_read <- function(k) {
  force(k)
  function() {
    s <- logger_sites[logger_sites$series == k, ]
    w <- logger_water[logger_water$station_number %in% s$station_number, ]
    a <- logger_air[logger_air$id %in% s$station_number, ]
    list(
      sites = data.frame(id = s$station_number, name = s$name, kind = "logger", lon = s$lon, lat = s$lat,
                         test_group = tbl_fold(s$nearest_hydat), linear_feature_id = s$linear_feature_id,
                         placed_by = ifelse(s$placed, s$leg, NA), not_placed = ifelse(s$placed, NA, s$unplaced),
                         regulated = NA_character_, lake_outlet = NA),
      water = stats::setNames(w[c("station_number", tds_read_cols$water[-1])], tds_read_cols$water),
      air = data.frame(id = a$id, date = a$date, t_air_c = a$value)
    )
  }
}
got <- tds_gather(tds_sources(list(eccc = gauges_read, nhg = loggers_read("nhg"), ubr = loggers_read("ubr"))))
sites <- got$sites
stamp(nrow(sites), " sites, ", sum(!is.na(sites$linear_feature_id)), " on a reach")

# ---- the network, and each site on it -----------------------------------------------------------------
network <- DBI::dbGetQuery(conn, "
  SELECT a.linear_feature_id, a.downstream_id, a.downstream_method,
         round(ST_Distance(s.geom, t.geom)::numeric, 1)::double precision AS downstream_gap_m,
         round(ST_Length(s.geom)::numeric, 3)::double precision AS length_m, a.upstream_area_ha,
         NULLIF(s.stream_order, 0) AS stream_order, s.edge_type,
         s.watershed_group_code, s.blue_line_key, s.downstream_route_measure
  FROM fwapg.mainflow_tree_area a JOIN whse_basemapping.fwa_stream_networks_sp s USING (linear_feature_id)
  LEFT JOIN whse_basemapping.fwa_stream_networks_sp t
    ON t.linear_feature_id = a.downstream_id AND a.downstream_method <> 'node'")
network <- network[order(network$linear_feature_id), ]
rownames(network) <- NULL
if (nrow(network) != n_tree) stop("the tree holds reaches the stream table does not")
network$end_id <- tds_ends(network)
network_md5 <- tds_md5(network)
stamp("network read: ", nrow(network), " reaches, ", length(unique(network$end_id)), " ends")

placed <- sites[!is.na(sites$linear_feature_id), c("id", "lon", "lat", "linear_feature_id")]
ids_sql <- paste(sprintf("%.0f", sort(unique(placed$linear_feature_id))), collapse = ", ")
# this and the snap's are temporary tables, the only ones written: past them the connection only
# reads. The datum step is the catchment tree's, taken the other way, not PROJ's own choice.
DBI::dbWriteTable(conn, "wet_tds_sites", placed, temporary = TRUE)
invisible(DBI::dbExecute(conn, "SET default_transaction_read_only = on"))
at <- DBI::dbGetQuery(conn, sprintf("
  SELECT p.id, ST_Distance(s.geom, p.pt) AS reach_distance_m,
         ST_LineLocatePoint(ST_LineMerge(s.geom), p.pt) * ST_Length(s.geom) AS reach_up_m
  FROM (SELECT id, linear_feature_id,
               ST_InverseTransformPipeline(ST_SetSRID(ST_MakePoint(lon, lat), 4326), %s, 3005) AS pt
        FROM wet_tds_sites) p
  JOIN whse_basemapping.fwa_stream_networks_sp s ON s.linear_feature_id = p.linear_feature_id::bigint",
                                   DBI::dbQuoteString(conn, trait_point_pipeline)))
codes <- DBI::dbGetQuery(conn, tbl_segments_sql(placed$linear_feature_id, wet:::wet_own_line_sql))
if (nrow(at) != nrow(placed) || anyDuplicated(codes$linear_feature_id)) {
  stop("a site has no reach, or a reach two polygons")
}
i <- match(sites$id, at$id)
sites$reach_up_m <- round(at$reach_up_m[i], 1)
sites$reach_distance_m <- round(at$reach_distance_m[i], 1)
sites$watershed_group_code <- network$watershed_group_code[match(sites$linear_feature_id, network$linear_feature_id)]
i <- match(sites$linear_feature_id, codes$linear_feature_id)
sites$wscode <- codes$wscode[i]
sites$localcode <- codes$localcode[i]

# ---- traits ---------------------------------------------------------------------------------------------
traits_cat <- wet_catalog(file.path(data_root, "publish", "catchment", "fwa", "v1", "manifest.json"))
traits_digest <- wet_catalog_digest(traits_cat)
f_traits <- list.files(file.path("data", "checks"), "^segment_traits_[0-9a-f]{10}[.]txt$", full.names = TRUE)
if (length(f_traits) != 1L || !any(grepl(paste0("live parts md5 ", traits_digest, "$"), readLines(f_traits)))) {
  stop("the local catchment build is not the live one its report names")
}
groups <- sort(unique(stats::na.omit(sites$watershed_group_code)))
part <- traits_cat[traits_cat$code %in% groups, ]
if (!setequal(part$code, groups) || any(unname(tools::md5sum(part$href)) != part$md5)) {
  stop("a part of the local catchment build is not the one its manifest lists")
}
reach <- wet_segment_traits(unique(placed$linear_feature_id), groups, catalog = traits_cat)
i <- match(sites$id, fr$stations$station_number)
j <- match(sites$linear_feature_id, reach$linear_feature_id)
sites$test <- !is.na(i)
for (v in tb_traits) sites[[v]] <- ifelse(sites$test, fr$stations[[v]][i], reach[[v]][j])
sites$traits_from <- ifelse(sites$test, "test", ifelse(is.na(j), NA, "reach"))
sites$trait_status <- reach$trait_status[j]

# a site whose own air cell holds no data takes the nearest that does
cells <- rbind(pinned_air, logger_air)
cells <- cells[!duplicated(cells$id), ]
sites$air_cell <- ifelse(cells$cell_moved[match(sites$id, cells$id)], "neighbour", "own")

# ---- days, flags and the test -----------------------------------------------------------------------------
# the days wet_temp_fill() screens, a pool at a time: a day's peers are its own pool's
airy <- pinned[pinned$station_number %in% pinned_air$id, ]
pool_of <- stats::setNames(substr(unique(airy$station_number), 1, 3), unique(airy$station_number))
screen <- on_workers(split(names(pool_of), pool_of), function(ids) {
  x <- wet:::wet_fill_clean(airy[airy$station_number %in% ids, ])
  a <- pinned_air[pinned_air$id %in% ids, ]
  prep <- wet:::wet_fill_prepare(x, a, pool_of[ids], NULL, NULL, 365, 0.1^2)
  list(fitted = prep$fit_st,
       screened = wet:::wet_fill_screen(prep, x, a, pool_of[ids], NULL, NULL, 365, 0.1^2)$screened)
})
edge <- do.call(rbind, lapply(screen, `[[`, "screened"))
all_water <- rbind(pinned, logger_water)
stuck <- tk$truth_split(all_water, tk$truth_years(all_water))$stuck
water <- got$water
one_value <- tds_one_value(water)
if (!setequal(one_value, stuck$station_number)) {
  stop("the sites that read one value are not those the baseline found: ", paste(one_value, collapse = ", "))
}
water$flag <- tds_flags(water, edge, one_value)
sites$edge_screened <- tds_edge_screened(sites, unlist(lapply(screen, `[[`, "fitted")))
stamp("flags: ", sum(water$flag %in% "edge_day"), " days beside a gap, ", length(one_value), " site(s) of one value")
n <- factor(water$id, levels = sites$id)
sites$n_days <- as.integer(table(n))
day <- function(f) as.Date(vapply(split(as.numeric(water$date), n), function(d) if (length(d)) f(d) else NA_real_, 0))
sites$first_date <- day(min)
sites$last_date <- day(max)

link <- tds_connected(sites, network)
gauge_scores <- tds_scores(gs$scores, "gauge")
logger_scores <- tds_scores(ls_$scores, "logger")
season <- rbind(gauge_scores$season, logger_scores$season)
leave_out <- tds_leave_out(unique(season$id), sites, link$connected, tds_km(sites))
stamp("test: ", nrow(season), " seasons, ", nrow(leave_out), " pairs")

# ---- the files ---------------------------------------------------------------------------------------------
dictionary <- tds_dictionary()
cols <- function(t) dictionary$column[dictionary$table == t]
tables <- list(
  station = sites[cols("station")], water_daily = water[cols("water_daily")], air_daily = got$air, network = network,
  test_season = season, test_leave_out = leave_out, test_score = rbind(gauge_scores$score, logger_scores$score),
  source = got$source, column = dictionary
)
files <- c("README.md", paste0(names(tables), ".parquet"))
if (!nzchar(plant)) {
  for (t in names(tables)) tds_write(tables[[t]], t, dictionary, unchecked)
  tds_readme(file.path(unchecked, "README.md"), c(
    version = sub("^v", "", tds_version), gsdd = tbl_gsdd, gsdd_sha = utils::packageDescription("gsdd")$RemoteSha,
    tds_counts(tables)
  ))
  tds_manifest(unchecked, files, c(NA, vapply(tables, nrow, 1L)))
  tds_zip(unchecked, c("README.md", "manifest.json", files[-1]), file.path(unchecked, tds_zip_name))
  stamp("files written")
}

# ---- the references the checks read, none of them made by the code above -----------------------------------
report_rows <- function(f, pool) {
  x <- readLines(f)
  h <- grep("^ +run +gsdd_mae ", x)
  x <- strsplit(sub("^ *((blocked|leakfree) )?", "\\2.", x[h + 1:7]), " +")
  data.frame(pool = pool, run = sub("[.]", " ", sub("^[.]", "", vapply(x, `[`, "", 1L))),
             value = vapply(x, `[`, "", 2L))
}
fill_report <- readLines(file.path("data", "checks", "temp_fill_validate.txt"))
h <- grep("^## Days the screen drops from the stations' whole records", fill_report)
e <- fill_report[seq(h + 3L, h + which(fill_report[-seq_len(h)] == "")[1] - 1L)]
e <- utils::read.table(text = e, col.names = c("station_number", "days", "before", "after"))
frame_report <- readLines(tb_frame_report)
stuck_line <- grep("^truth years dropped as a sensor reading one value", frame_report, value = TRUE)
seeded <- withr::with_seed(425, sort(sample(network$linear_feature_id, 1000)))
seeded_sql <- paste(sprintf("%.0f", seeded), collapse = ", ")
rename <- function(x) stats::setNames(x[c("station_number", tds_read_cols$water[-1])], tds_read_cols$water)
on <- sites[sites$kind == "gauge" & !is.na(sites$linear_feature_id), ]
gaps <- network$linear_feature_id[!is.na(network$downstream_id) & !network$downstream_method %in% "node"]
# the two reaches whose length the atlas's own column gets wrong, by 261 km and 82 m, are among those looked at
looked_sql <- paste(sprintf("%.0f", sort(unique(c(seeded, gaps, 868144444, 831802657)))), collapse = ", ")
k <- fr$stations$station_number
lg <- ls_$frame$sites
# where each site is, read again by other readers than the build's: tidyhydat's for the gauges, its own
# list for the gauges HYDAT lacks, and the loggers' tracked tables as they are
logger_csv <- function(what) {
  do.call(rbind, lapply(names(tbl_series), function(s) {
    x <- utils::read.csv(file.path("inst", "extdata", "temp_loggers",
                                   sprintf("%s_%s_%s.csv", s, tbl_series[[s]], what)),
                         encoding = "UTF-8", na.strings = "")
    x[c("station_number", if (what == "sites") c("lon", "lat") else c("placed", "linear_feature_id"))]
  }))
}
where <- local({
  gauge_ids <- unique(pinned$station_number)
  f <- wet:::wet_hydat(tds_release)
  h <- suppressMessages(as.data.frame(tidyhydat::hy_stations(station_number = hydat$station_number, hydat_path = f)))
  r <- suppressMessages(as.data.frame(tidyhydat::hy_stn_regulation(station_number = hydat$station_number,
                                                                   hydat_path = f)))
  reg <- r$REGULATED[match(h$STATION_NUMBER, r$STATION_NUMBER)]
  a <- as.data.frame(tidyhydat::allstations)
  a <- a[a$STATION_NUMBER %in% setdiff(gauge_ids, h$STATION_NUMBER), ]
  l <- merge(logger_csv("sites"), logger_csv("placement"))
  rbind(
    data.frame(id = h$STATION_NUMBER, lon = h$LONGITUDE, lat = h$LATITUDE,
               regulated = ifelse(is.na(reg), "unflagged", ifelse(reg, "regulated", "natural")), reach = NA_real_),
    data.frame(id = a$STATION_NUMBER, lon = a$LONGITUDE, lat = a$LATITUDE, regulated = NA_character_, reach = NA_real_),
    data.frame(id = l$station_number, lon = l$lon, lat = l$lat, regulated = NA_character_,
               reach = ifelse(l$placed, as.numeric(l$linear_feature_id), NA))
  )
})
ref <- list(
  gauge = rename(pinned), logger = rename(stored$water),
  fresh = rename(logger_water[logger_water$station_number %in% off$station_number, ]),
  window = tds_window, cells = data.frame(id = cells$id, x = cells$cell_x, y = cells$cell_y, moved = cells$cell_moved),
  cube = function(y) cd::cd_cache_fetch(sprintf("%s/tmean_daily_%d.tif", formals(cd::cd_extract_daily)$source[[3]], y)),
  n = n_tree,
  walks = DBI::dbGetQuery(conn, sprintf("
    WITH RECURSIVE w AS (
      SELECT linear_feature_id AS start, linear_feature_id, downstream_id FROM fwapg.mainflow_tree_area
      WHERE linear_feature_id IN (%s)
      UNION ALL
      SELECT w.start, a.linear_feature_id, a.downstream_id FROM w JOIN fwapg.mainflow_tree_area a
        ON a.linear_feature_id = w.downstream_id)
    SELECT start AS linear_feature_id, linear_feature_id AS end_id FROM w WHERE downstream_id IS NULL", seeded_sql)),
  rows = DBI::dbGetQuery(conn, sprintf("
    SELECT s.linear_feature_id, a.downstream_id, a.downstream_method, a.upstream_area_ha,
           CASE WHEN s.stream_order > 0 THEN s.stream_order END AS stream_order, s.edge_type, s.watershed_group_code,
           s.blue_line_key, s.downstream_route_measure
    FROM whse_basemapping.fwa_stream_networks_sp s JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
    WHERE s.linear_feature_id IN (%s)", looked_sql)),
  looked_lines = sf::st_read(conn, quiet = TRUE, query = sprintf(
    "SELECT linear_feature_id, ST_Force2D(geom) AS geom FROM whse_basemapping.fwa_stream_networks_sp
     WHERE linear_feature_id IN (%s)", paste(c(looked_sql, sprintf(
       "%.0f", unique(network$downstream_id[network$linear_feature_id %in% gaps])
     )), collapse = ", "))),
  lines = sf::st_read(conn, quiet = TRUE, query = sprintf(
    "SELECT linear_feature_id, gnis_name, (ST_Dump(ST_LineMerge(ST_Force2D(geom)))).geom AS geom
     FROM whse_basemapping.fwa_stream_networks_sp WHERE linear_feature_id IN (%s)", ids_sql)),
  # lines of another stream at least 30 m nearer a gauge than its reach, draining half to twice as much
  nearer = DBI::dbGetQuery(conn, sprintf("
    WITH p AS (SELECT * FROM unnest(ARRAY[%s], ARRAY[%s]::integer[], ARRAY[%s]::float8[], ARRAY[%s]::float8[])
                 AS u(id, linear_feature_id, lon, lat)),
    q AS (SELECT p.id, ST_Transform(ST_SetSRID(ST_MakePoint(p.lon, p.lat), 4326), 3005) AS pt, s.geom,
                 s.blue_line_key, a.upstream_area_ha AS area
          FROM p JOIN whse_basemapping.fwa_stream_networks_sp s USING (linear_feature_id)
          JOIN fwapg.mainflow_tree_area a USING (linear_feature_id))
    SELECT DISTINCT q.id FROM q JOIN whse_basemapping.fwa_stream_networks_sp n
      ON ST_DWithin(n.geom, q.pt, 1000) AND n.blue_line_key <> q.blue_line_key
    JOIN fwapg.mainflow_tree_area b ON b.linear_feature_id = n.linear_feature_id
    WHERE ST_Distance(n.geom, q.pt) < ST_Distance(q.geom, q.pt) - 30
      AND b.upstream_area_ha BETWEEN q.area / 2 AND q.area * 2",
    paste0("'", on$id, "'", collapse = ", "), paste(sprintf("%.0f", on$linear_feature_id), collapse = ", "),
    paste(sprintf("%.7f", on$lon), collapse = ", "), paste(sprintf("%.7f", on$lat), collapse = ", ")))$id,
  where = where,
  # the sites' reaches whose polygons the database's own function calls upstream of one another
  upstream = DBI::dbGetQuery(conn, sprintf("
    WITH p AS (
      SELECT l.linear_feature_id::double precision AS id, w.wscode_ltree AS ws, w.localcode_ltree AS lc
      FROM whse_basemapping.fwa_streams_watersheds_lut l
      JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
      WHERE l.linear_feature_id IN (%s))
    SELECT a.id AS a, b.id AS b FROM p a JOIN p b ON whse_basemapping.fwa_upstream(a.ws, a.lc, b.ws, b.lc)", ids_sql)),
  frame = fr$stations, related = fr$related, traits = tb_traits, area = trait_area_gauges,
  reach = do.call(rbind, lapply(part$href, function(f) {
    x <- as.data.frame(arrow::read_parquet(f))
    x[x$linear_feature_id %in% c(placed$linear_feature_id, fr$stations$linear_feature_id), ]
  })),
  logger_all = lg, logger_sites = lg[lg$kept, ], logger_related = ls_$frame$related[lg$kept, k],
  truth = rbind(stats::setNames(fr$truth, c("id", "year")), stats::setNames(ls_$frame$truth, c("id", "year"))),
  map = on_workers, gsdd_year = tk$gsdd_year,
  reported = rbind(report_rows(file.path("data", "checks", "temp_baseline.txt"), "gauge"),
                   report_rows(file.path("data", "checks", "temp_baseline_loggers.txt"), "logger")),
  edge = e, stuck = strsplit(sub("^.*[(](.*)[)]$", "\\1", sub("[(]season sd.*?[)]", "", stuck_line)), ", ")[[1]],
  screened = as.integer(sub("^.* of ([0-9]+) fitted stations$", "\\1", fill_report[h])), zip = tds_zip_name
)
DBI::dbDisconnect(conn)
stamp("references read")

# ---- a planted fault for each check --------------------------------------------------------------------------
if (nzchar(plant)) {
  which_ <- if (plant == "all") names(tdc_checks) else plant
  if (!all(which_ %in% names(tdc_checks))) stop("no check called ", plant)
  log_dir <- file.path(data_root, "logs", "425")
  dir.create(log_dir, recursive = TRUE, showWarnings = FALSE)
  built <- normalizePath(file.path(root, c(files, "manifest.json", tds_zip_name)))
  said <- unlist(lapply(which_, function(check) {
    d <- tempfile("plant")
    dir.create(d)
    on.exit(unlink(d, recursive = TRUE))
    stopifnot(all(file.symlink(built, file.path(d, basename(built)))))
    clean <- sum(grepl("FAIL", tdc_checks[[check]](d, ref)))
    what <- tdc_plant(check, d)
    bad <- grep("FAIL", tdc_checks[[check]](d, ref), value = TRUE)
    out <- c(sprintf("%s: %s: %d line(s) fail, %d before the fault -> %s", check, what, length(bad), clean,
                     if (length(bad) && !clean) "stopped" else "NOT STOPPED"), paste("   ", bad))
    stamp(out[1])
    out
  }))
  writeLines(said, file.path(log_dir, sprintf("plant_%s.txt", plant)))
  if (any(grepl("NOT STOPPED", said))) stop("a planted fault was not stopped")
  quit(save = "no")
}

# ---- the checks, the receipt and the report --------------------------------------------------------------------
checks <- lapply(names(tdc_checks), function(k) {
  x <- tdc_checks[[k]](unchecked, ref)
  stamp("checked: ", k, if (any(grepl("FAIL", x))) "  FAIL")
  c(paste("###", tdc_titles[[k]]), x, "")
})
failed <- any(grepl("FAIL", unlist(checks)))
receipt <- crate::crt_receipt_write(
  unchecked, output = list(name = tds_id),
  recipe = list(
    code = list(wet = list(commit = wet_commit, version = as.character(utils::packageVersion("wet")), dirty = FALSE)),
    config = list(settings = list(version = tds_version, gsdd = tbl_gsdd)),
    inputs = lapply(list(
      water = unname(tools::md5sum(f_in[["water"]])), air = unname(tools::md5sum(f_in[["air"]])), frame = fr$key,
      gauge_scores = unname(tools::md5sum(f_gauge)), logger_scores = unname(tools::md5sum(f_logger)),
      loggers = tbl_series_md5, hydat = tds_release, network = network_md5, traits = traits_digest
    ), function(v) list(version_id = v))
  ),
  result = list(parts = sort(files, method = "radix"), summary = list(
    files = length(files), rows_water_daily = nrow(water), rows_air_daily = nrow(got$air), rows_network = nrow(network)
  )),
  context = list(time = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
  keys = crate::crt_receipt_keys(file.path("inst", "receipt", "water_temperature_fwa_v1.yaml")), lockfile = NULL,
  publish = TRUE
)
why <- function(s) {
  s <- sub("^area ratio .*$", "no nearby stream with the gauge's drainage area", s)
  t <- sort(table(s), decreasing = TRUE)
  sprintf("  %s: %d", names(t), t)
}
f_all <- file.path(unchecked, c(files, "manifest.json", tds_zip_name))
pairs <- function(x) if (length(x)) paste(x, collapse = ", ") else "none"
report <- c(
  sprintf("Station temperatures, the stream network and the scoring test in one download: %s (#425)", tds_id),
  sprintf("wet commit %s", wet_commit),
  "",
  "## Inputs",
  tb_inputs_line(unname(f_in)),
  sprintf("holdout frame %s; gauge scores %s (md5 %s)", fr$key, basename(f_gauge), unname(tools::md5sum(f_gauge))),
  sprintf("logger scores %s (md5 %s); logger inputs %s (md5 %s)", basename(f_logger), unname(tools::md5sum(f_logger)),
          basename(f_stored), unname(tools::md5sum(f_stored))),
  sprintf("logger series %s (md5 %s)", paste(names(tbl_series), tbl_series, collapse = ", "), tbl_series_md5),
  sprintf("HYDAT %s; network md5 %s; catchment traits parts md5 %s; gsdd %s; cd %s", tds_release, network_md5,
          traits_digest,
          tbl_gsdd, as.character(utils::packageVersion("cd"))),
  "",
  "## Files",
  sprintf("%-24s %10s rows %12s bytes  md5 %s", basename(f_all),
          c("-", format(vapply(tables, nrow, 1L), big.mark = ",", trim = TRUE), "-", "-"),
          format(file.size(f_all), big.mark = ",", trim = TRUE), unname(tools::md5sum(f_all))),
  tds_files_line(unchecked),
  "",
  "## Sites",
  sprintf("gauges %d, %d of them on a reach; loggers %d, %d on a reach", sum(sites$kind == "gauge"),
          sum(sites$kind == "gauge" & !is.na(sites$linear_feature_id)), sum(sites$kind == "logger"),
          sum(sites$kind == "logger" & !is.na(sites$linear_feature_id))),
  "gauges with no reach:", why(sites$not_placed[sites$kind == "gauge" & !is.na(sites$not_placed)]),
  "loggers with no reach:", why(sites$not_placed[sites$kind == "logger" & !is.na(sites$not_placed)]),
  sprintf("sites on a reach with a trait missing: %s",
          pairs(sites$id[!is.na(sites$linear_feature_id) & !stats::complete.cases(sites[tb_traits])])),
  sprintf("lake outlets %d; regulated %d", sum(sites$lake_outlet %in% TRUE), sum(sites$regulated %in% "regulated")),
  sprintf("days: %d at gauges, %d at loggers; flagged beside a gap %d, at a gauge that reads one value %d",
          nrow(pinned),
          nrow(logger_water), sum(water$flag %in% "edge_day"), sum(water$flag %in% "one_value")),
  "",
  "## Connected pairs of sites",
  sprintf("connected %d; told by the watershed codes alone, and by the walk down the network alone, each marked so:",
          sum(link$connected == "yes") / 2L),
  sprintf("  codes alone (%d): %s", length(link$codes_only), pairs(link$codes_only)),
  sprintf("  walk alone (%d): %s", length(link$walk_only), pairs(link$walk_only)),
  "",
  "## Checks on the files as written",
  unlist(checks)
)
writeLines(utils::head(report, -1), f_report)
if (failed) stop("a check failed: see ", f_report, "; the files are left in ", basename(unchecked))
made <- list.files(unchecked)
stopifnot(setequal(made, c(files, "manifest.json", tds_zip_name, "receipt.json")),
          all(file.rename(file.path(unchecked, made), file.path(root, made))))
stamp("wrote ", f_report, "; zip ", format(file.size(file.path(root, tds_zip_name)) / 1e6, digits = 4), " MB")
