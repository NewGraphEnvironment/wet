# Which gauges wet_station_snap() places somewhere else since it moves a snap off its
# watershed's own line to the river (#361) and gives no lake flag where the snap is refused
# (#345): the function as it was against the one in this tree, over every BC HYDAT gauge with
# a drainage area.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/station_snap_compare.R
#
# The function before is R/wet_station_snap.R at `before`, read from git. scripts/station_snap_sweep.R
# asks another question, what a pending fwapg migration moves, and refuses a migrated database.
# Stations: HYDAT's BC gauges with coordinates and a gross drainage area, and any other in the
# water balance's stations file. For each that moves: the old and new segment, distance and
# area, and the mean annual flow published there (month 0, both sources, read from the public
# parts of the live build, which the report names by digest).
# It holds the change to what was agreed (the owner, 2026-12-28): the moved gauges are `expected`,
# every one within 500 m and 2 %, no accepted gauge becomes refused, 08GE001 (a side channel by
# name) stays, and nothing but `lake` differs at any other. Any difference stops the run after
# the report is written; another moved gauge goes to the owner.
#
# Reads fwapg through WET_PG* on `workers` connections; needs data/wb/stations_<release>.rds.
# Writes data/checks/station_snap_compare_<release>.txt, byte-identical on a rerun on one
# database and one live build.

pkgload::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")  # wb_release(), wb_hydat(), wb_stations_path(), wb_report()
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
before <- "dacbdc500986a8b5863bb20212a32beecee2b7bb"
workers <- 4L
expected <- c("07GC001", "08BB001", "08EE002", "08FB001", "08GA009", "08HB001", "08KD003", "08KG003", "08KH006", "08LC003",
              "08LF060", "08MC016", "08MG025", "08MH044", "08MH141", "08NA004", "08NA005", "08NB006", "08ND004",
              "08NE098", "08NG036", "08NH053", "08NJ007", "08NJ008", "08NM050", "08NM163", "08NM227", "10BB002",
              "10BC001")
release <- wb_release()
need <- c("station_number", "lon", "lat", "drainage_area_gross_km2")

# ---- both versions of the function -------------------------------------------------------------
src <- system2("git", c("show", paste0(before, ":R/wet_station_snap.R")), stdout = TRUE)
if (!is.null(attr(src, "status"))) stop("cannot read the snap at ", before, call. = FALSE)
old <- new.env(parent = asNamespace("wet"))
eval(parse(text = src, keep.source = FALSE), old)
stopifnot(!"river_dist" %in% names(formals(old$wet_station_snap)), "river_dist" %in% names(formals(wet_station_snap)))

# ---- stations ----------------------------------------------------------------------------------
con <- wet:::wet_hydat_connect(wb_hydat(release))
hy <- DBI::dbGetQuery(con, "
  SELECT s.STATION_NUMBER station_number, s.STATION_NAME station_name, s.LONGITUDE lon, s.LATITUDE lat,
         s.DRAINAGE_AREA_GROSS drainage_area_gross_km2, s.PROV_TERR_STATE_LOC prov, r.REGULATED regulated
  FROM STATIONS s LEFT JOIN STN_REGULATION r USING (STATION_NUMBER)
  WHERE s.DRAINAGE_AREA_GROSS IS NOT NULL AND s.LONGITUDE IS NOT NULL AND s.LATITUDE IS NOT NULL
  ORDER BY s.STATION_NUMBER")
DBI::dbDisconnect(con)
stopifnot(!anyDuplicated(hy$station_number))
wb <- readRDS(wb_stations_path(release))
hy$set <- ifelse(hy$station_number %in% wb$stations$station_number, "calibration",
                 ifelse(hy$station_number %in% wb$test$station_number, "test", ""))
st <- hy[hy$prov == "BC" | nzchar(hy$set), ]
stamp(nrow(st), " gauges, ", sum(nzchar(st$set)), " of them in the water balance's stations file")

connect <- function() {
  DBI::dbConnect(RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                 connect_timeout = 10)
}
# fresh processes: a forked one crashes RPostgres's connect on macOS
cl <- parallel::makePSOCKcluster(workers)
got <- tryCatch({
  parallel::clusterExport(cl, c("connect", "src", "need"))
  invisible(parallel::clusterEvalQ(cl, {
    pkgload::load_all(quiet = TRUE)
    old <- new.env(parent = asNamespace("wet"))
    eval(parse(text = src, keep.source = FALSE), old)
    NULL
  }))
  parallel::parLapplyLB(cl, split(st[need], seq_len(nrow(st)) %% (4L * workers)), function(x) {
    conn <- connect()
    on.exit(DBI::dbDisconnect(conn))
    list(was = old$wet_station_snap(conn, x), now = wet_station_snap(conn, x))
  })
}, finally = parallel::stopCluster(cl))
side <- function(k) {
  x <- do.call(rbind, lapply(got, `[[`, k))
  x <- x[match(st$station_number, x$station_number), ]
  rownames(x) <- NULL
  x
}
was <- side("was")
now <- side("now")
stopifnot(identical(was$station_number, st$station_number), identical(now$station_number, st$station_number),
          identical(names(was), names(now)))
stamp("both versions run")

# ---- what differs --------------------------------------------------------------------------------
same <- function(a, b) (is.na(a) & is.na(b)) | (a == b) %in% TRUE
moved <- !same(was$linear_feature_id, now$linear_feature_id)
place <- setdiff(names(was), c("station_number", "lake"))
other <- !moved & rowSums(!vapply(place, function(n) same(was[[n]], now[[n]]), logical(nrow(st)))) > 0
lake_acc <- !moved & now$accepted & !same(was$lake, now$lake)
lake_moved <- moved & !same(was$lake, now$lake)
refused <- !now$accepted
conn <- connect()
own <- DBI::dbGetQuery(conn, sprintf("
  SELECT s.linear_feature_id::double precision AS id, s.watershed_group_code AS wsg, s.gnis_name, s.edge_type, %s AS own
  FROM whse_basemapping.fwa_stream_networks_sp s
  JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
  WHERE s.linear_feature_id IN (%s)", wet:::wet_own_line_sql,
  paste(sprintf("%.0f", stats::na.omit(unique(c(was$linear_feature_id, now$linear_feature_id)))), collapse = ", ")))
DBI::dbDisconnect(conn)
at <- function(x, col) own[[col]][match(x, own$id)]
off <- was$accepted & !(at(was$linear_feature_id, "own") %in% TRUE)

# ---- the flow published at each end ------------------------------------------------------------------
m <- which(moved)
seg <- unique(c(was$linear_feature_id[m], now$linear_feature_id[m]))
catalog <- wet_catalog()
flow <- wet_segment_monthly(NULL, seg, groups = sort(unique(at(seg, "wsg"))), catalog = catalog)
flow <- flow[flow$month == 0, ]
q <- function(id, s) flow$q_m3s[match(paste(id, s), paste(flow$linear_feature_id, flow$source))]
digest <- wet_catalog_digest(catalog)
if (!identical(wet_catalog_digest(wet_catalog()), digest)) stop("the live build changed during the read", call. = FALSE)
stamp("published flow read at ", length(seg), " segments")

# ---- report --------------------------------------------------------------------------------------------
f <- function(x, d = 3) ifelse(is.na(x), "-", formatC(x, format = "f", digits = d))
s3 <- function(x) ifelse(is.na(x), "-", formatC(x, format = "g", digits = 4))
flag <- function(x) ifelse(is.na(x), "NA", as.character(x))
ord <- m[order(match(st$set[m], c("calibration", "test", "")), st$station_number[m])]
line <- function(i) {
  c(sprintf("  %s %s%s%s", st$station_number[i], st$station_name[i],
            if (nzchar(st$set[i])) paste0(" [", st$set[i], "]") else "",
            if (st$regulated[i] %in% 1) " [regulated]" else ""),
    sprintf("      from %.0f (edge type %d) at %s m, %s km2   to %.0f at %s m, %s km2, area %+.2f %%",
            was$linear_feature_id[i], at(was$linear_feature_id[i], "edge_type"), f(was$distance_m[i], 0),
            f(was$upstream_area_km2[i], 1), now$linear_feature_id[i], f(now$distance_m[i], 0),
            f(now$upstream_area_km2[i], 1), 100 * (now$upstream_area_km2[i] / was$upstream_area_km2[i] - 1)),
    sprintf("      published mean annual flow, m3/s: wet_balance %s -> %s; pcic_routed %s -> %s; lake %s -> %s",
            s3(q(was$linear_feature_id[i], "wet_balance")), s3(q(now$linear_feature_id[i], "wet_balance")),
            s3(q(was$linear_feature_id[i], "pcic_routed")), s3(q(now$linear_feature_id[i], "pcic_routed")),
            flag(was$lake[i]), flag(now$lake[i])))
}
ids <- function(i) if (any(i)) paste(st$station_number[i], collapse = ", ") else "none"
checks <- c(
  "the moved gauges are the 29 agreed" = setequal(st$station_number[moved], expected),
  "every move is within 500 m of the gauge" = all(now$distance_m[moved] <= 500),
  "every move changes the area by at most 2 %" =
    all(abs(now$upstream_area_km2[moved] / was$upstream_area_km2[moved] - 1) <= 0.02),
  "every moved gauge lands on its watershed's own line" = all(at(now$linear_feature_id[moved], "own")),
  "no accepted gauge becomes refused, no refused one accepted" = identical(was$accepted, now$accepted),
  "08GE001 stays" = !moved[st$station_number == "08GE001"],
  "08KD006 stays" = !moved[st$station_number == "08KD006"],
  "nothing but lake differs at a gauge that did not move" = !any(other),
  "lake is the same at every accepted gauge that did not move" = !any(lake_acc),
  "lake is NA at every refused gauge and at no accepted one" =
    all(is.na(now$lake[refused])) && !anyNA(now$lake[now$accepted]))
out <- c(
  "The station snap before and after #361 and #345: a snap off its watershed's own line goes to the river",
  sprintf("Produced by scripts/station_snap_compare.R; before: R/wet_station_snap.R at %s; HYDAT %s", substr(before, 1, 8),
          release),
  sprintf("published flow: live build, catalog digest %s", digest),
  "",
  sprintf("gauges: %d (%d in BC with a drainage area; %d in the water balance's stations file)", nrow(st),
          sum(st$prov == "BC"), sum(nzchar(st$set))),
  sprintf("accepted: %d before, %d after", sum(was$accepted), sum(now$accepted)),
  sprintf("accepted off their watershed's own line: %d before, %d after", sum(off),
          sum(now$accepted & !(at(now$linear_feature_id, "own") %in% TRUE))),
  sprintf("moved: %d (%d calibration, %d test, %d other natural or unflagged, %d other regulated)", sum(moved),
          sum(moved & st$set == "calibration"), sum(moved & st$set == "test"),
          sum(moved & st$set == "" & !st$regulated %in% 1), sum(moved & st$set == "" & st$regulated %in% 1)),
  sprintf("off their line and left where they are: %s", ids(off & !moved)),
  sprintf("lake at refused gauges, before: TRUE %d, FALSE %d, NA %d; after: NA %d", sum(was$lake[refused] %in% TRUE),
          sum(was$lake[refused] %in% FALSE), sum(is.na(was$lake[refused])), sum(is.na(now$lake[refused]))),
  sprintf("lake changed at a moved gauge: %s", ids(lake_moved)),
  sprintf("largest change in the balance's published flow at a moved calibration or test gauge: %.1f %%",
          100 * max(abs(q(now$linear_feature_id[moved & nzchar(st$set)], "wet_balance") /
                          q(was$linear_feature_id[moved & nzchar(st$set)], "wet_balance") - 1), na.rm = TRUE)),
  "",
  "== Checks",
  sprintf("  %s  %s", ifelse(checks, "PASS", "FAIL"), names(checks)),
  "",
  "== The gauges that move",
  unlist(lapply(ord, line)))
path <- wb_report("station_snap_compare", release)
writeLines(out, path, useBytes = TRUE)
stamp("wrote ", path)
if (!all(checks)) stop("failed: ", paste(names(checks)[!checks], collapse = "; "), call. = FALSE)
