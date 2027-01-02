# HYDAT stations for the open water balance (#11): select, summarise, snap.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/wb_stations.R
#
# Writes data/wb/stations_<release>.rds (gitignored; the station table later
# phases read) and the tracked report wb_report("stations_wb", release)
# (scripts/wb_fit_lib.R). Each HYDAT release gets its own stations file, so a
# newer one never changes a fit made from an older one (#43).
#
# Besides the calibration stations (at least min_years complete years), it
# snaps the natural stations with 1 to min_years - 1 complete years as `test`:
# gauges no fit uses, on which scripts/wb_pooled_test.R settles the pooled-zone
# adjustment (#43).
#
# A gauge on a segment partway up its polygon carries the area above it, the
# main-flow tree's at the segment (gauge_area_m2, area_source;
# scripts/wb_station_area_lib.R, #389), so this needs an fwapg that holds the
# tree. The report names the tree's rows and the snap function by md5.
# Connection from WET_PG* env vars.

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/segment_lut_area_lib.R")
source("scripts/wb_station_area_lib.R")
release <- wb_release()
hydat <- wb_hydat(release)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
years <- 1981:2010
min_years <- 10
dir.create("data/wb", recursive = TRUE, showWarnings = FALSE)

conn <- DBI::dbConnect(
  RPostgres::Postgres(),
  host = Sys.getenv("WET_PGHOST", "localhost"),
  port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
  dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
  user = Sys.getenv("WET_PGUSER", "postgres"),
  password = Sys.getenv("WET_PGPASSWORD", "postgres")
)

if (!sta_has_tree(conn)) {
  stop("this fwapg holds no whse_basemapping.fwa_stream_networks_mainflow_tree, which gives the area above a gauge ",
       "whose polygon is measured further down its river (#389)", call. = FALSE)
}

# ---- selection, and what it leaves out -----------------------------------------------
st <- wet_station_select(hydat, years = years, min_years = min_years)
con <- wet:::wet_hydat_connect(hydat)
flag <- DBI::dbGetQuery(con, "
  SELECT s.STATION_NUMBER station_number, r.REGULATED regulated
  FROM STATIONS s LEFT JOIN STN_REGULATION r USING (STATION_NUMBER)
  WHERE s.PROV_TERR_STATE_LOC = 'BC'")
# stations with any daily flow in the window, to count what the rules drop
active <- DBI::dbGetQuery(con, sprintf("
  SELECT DISTINCT STATION_NUMBER station_number FROM DLY_FLOWS
  WHERE YEAR BETWEEN %d AND %d", min(years), max(years)))$station_number
hydat_release <- DBI::dbGetQuery(con, "SELECT Date FROM VERSION")$Date[1]
DBI::dbDisconnect(con)
flag <- flag[flag$station_number %in% active, ]
n_reg <- sum(flag$regulated %in% 1)
n_unknown <- sum(is.na(flag$regulated))
natural <- flag$station_number[flag$regulated %in% 0]
# natural stations with a record in the window but no complete year (seasonal
# gauges and gappy records), or too few
loose <- wet_station_select(hydat, years = years, min_years = 1)
n_seasonal <- sum(!natural %in% loose$station_number)
n_short <- sum(natural %in% loose$station_number & !natural %in% st$station_number)
# the short-record natural stations, for the pooled-zone test, with the
# "years" attribute wet_station_monthly() reads set to theirs alone
test <- loose[!loose$station_number %in% st$station_number, ]
attr(test, "years") <- attr(loose, "years")[test$station_number]
stopifnot(nrow(test) == n_short, all(test$n_years < min_years), !anyNA(names(attr(test, "years"))))
stamp(nrow(st), " stations selected; ", nrow(test), " short-record stations for the pooled-zone test")

# ---- monthly climatology and snapping ------------------------------------------------------
mon <- wet_station_monthly(st, hydat)
sn <- wet_station_snap(conn, st)
test_mon <- wet_station_monthly(test, hydat)
test_sn <- wet_station_snap(conn, test)
seg <- sta_segments(conn, c(sn$linear_feature_id, test_sn$linear_feature_id))
snap_md5 <- sta_snap_md5(conn)
DBI::dbDisconnect(conn)
sn <- sta_area(sn, seg)
test_sn <- sta_area(test_sn, seg)
st <- merge(st, sn, by = "station_number", sort = TRUE)
st$subsubdrainage <- substr(st$station_number, 1, 4)  # WSC sub-sub-drainage, e.g. 08MF
test <- merge(test, test_sn, by = "station_number", sort = TRUE)
test$subsubdrainage <- substr(test$station_number, 1, 4)
stopifnot(!any(test$station_number %in% st$station_number))
saveRDS(list(stations = st, monthly = mon, years = years, release = release, hydat_release = hydat_release,
             test = test, test_monthly = test_mon),
        wb_stations_path(release))
stamp(sum(st$accepted), " snapped within 10 %; test stations ", sum(test$accepted))

# ---- report --------------------------------------------------------------------------------
acc <- st[st$accepted, ]
q <- stats::quantile(acc$area_ratio, c(0, 0.1, 0.5, 0.9, 1))
tab <- function(x) paste(sprintf("%s %d", names(x), as.integer(x)), collapse = ", ")
con <- file(wb_report("stations_wb", release), "w")
writeLines(c(
  "# HYDAT stations for the open water balance (#11)", "",
  sprintf("HYDAT release: %s", hydat_release),
  sprintf("window %d-%d; complete year = 12 months each with >= 20 days of flow; >= %d complete years",
          min(years), max(years), min_years), "",
  "## Selection (BC stations with daily flow in the window)",
  sprintf("regulated (flag 1): %d", n_reg),
  sprintf("no regulation record (left out): %d", n_unknown),
  sprintf("natural, no complete year in the window (seasonal or gappy record): %d", n_seasonal),
  sprintf("natural, fewer than %d complete years: %d", min_years, n_short),
  sprintf("selected: %d", nrow(st)), "",
  "## Snapping (fwa_indexpoint, 5 candidates within 1 km, picked by drainage area)",
  sprintf("accepted (area within +/- 10 %%): %d", nrow(acc)),
  sprintf("rejected: %d", sum(!st$accepted)),
  sprintf("area ratio of accepted, min / p10 / median / p90 / max: %s",
          paste(sprintf("%.3f", q), collapse = " / ")),
  sprintf("accepted lake outlets (lake >= 100 ha within 3 km, upstream on the network, draining 50-110 %% of the gauge's area): %d",
          sum(acc$lake, na.rm = TRUE)),
  "", sprintf("## Accepted by WSC sub-sub-drainage (%d; in %d sub-drainages)",
              length(unique(acc$subsubdrainage)), length(unique(substr(acc$station_number, 1, 3)))),
  tab(table(acc$subsubdrainage)),
  "", "## Accepted gauges on a segment partway up its polygon: the area above the gauge (#389)",
  "The polygon the lookup gives the segment is measured further down the river. Observed depths there are over the",
  "main-flow tree's area at the segment; everywhere else, over the province run's area at the polygon. gross is",
  "HYDAT's, polygon the stored area the snap was accepted on.",
  sprintf("main-flow tree: md5 %s over its area at the %d segments snapped to", sta_tree_md5(seg), nrow(seg)),
  sprintf("fwa_indexpoint(geometry, double precision, integer): definition md5 %s", snap_md5),
  sprintf("calibration: %d of %d", sum(acc$area_source == "mainflow_tree"), nrow(acc)),
  sta_lines(st),
  sprintf("short-record test: %d of %d", sum(test$area_source[test$accepted] == "mainflow_tree"), sum(test$accepted)),
  sta_lines(test),
  "", "## Rejected snaps (station, gross km2, reason)",
  sprintf("%s  %9.1f  %s", st$station_number[!st$accepted],
          st$drainage_area_gross_km2[!st$accepted], st$reason[!st$accepted]),
  "", "## Short-record stations for the pooled-zone test (#43; never in a fit)",
  sprintf("natural, 1 to %d complete years: %d; snapped within +/- 10 %%: %d", min_years - 1, nrow(test),
          sum(test$accepted))
), con)
close(con)
stamp("report written")
