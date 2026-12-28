cand <- function(...) {
  x <- data.frame(...)
  x$wscode <- "100"
  x$localcode <- "100"
  x
}

test_that("the candidate whose area matches wins over a nearer one", {
  st <- data.frame(station_number = "A", lon = 0, lat = 0, drainage_area_gross_km2 = 144)
  cd <- cand(station_number = "A", linear_feature_id = c(1, 2), distance_m = c(36, 300),
             watershed_feature_id = c(10L, 20L), upstream_area_km2 = c(3.1, 145))
  out <- wet:::wet_snap_pick(st, cd, 0.1)
  expect_equal(out$watershed_feature_id, 20L)
  expect_true(out$accepted)
  expect_equal(out$area_ratio, 145 / 144)
})

test_that("stations without a usable candidate or area keep a row with a reason", {
  st <- data.frame(station_number = c("A", "B", "C"), lon = 0, lat = 0,
                   drainage_area_gross_km2 = c(100, NA, 100))
  cd <- cand(station_number = c("B", "B", "C"), linear_feature_id = c(1, 2, 3),
             distance_m = c(50, 10, 5), watershed_feature_id = c(1L, 2L, 3L),
             upstream_area_km2 = c(40, 60, 150))
  out <- wet:::wet_snap_pick(st, cd, 0.1)
  expect_equal(out$station_number, c("A", "B", "C"))
  expect_false(any(out$accepted))
  expect_equal(out$reason[1], "no candidate within tolerance")
  # no gross area: nearest candidate, not accepted
  expect_equal(out$watershed_feature_id[2], 2L)
  expect_equal(out$reason[2], "no gross drainage area")
  expect_match(out$reason[3], "area ratio 1.50 outside")
})

test_that("real stations snap to the right stream: mainstem, headwater, confluence", {
  conn <- local_fwapg()
  h <- local_hydat_pinned()
  con <- wet:::wet_hydat_connect(h)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  st <- DBI::dbGetQuery(con, "
    SELECT STATION_NUMBER station_number, LONGITUDE lon, LATITUDE lat,
           DRAINAGE_AREA_GROSS drainage_area_gross_km2
    FROM STATIONS WHERE STATION_NUMBER IN ('08EE004', '08OA003', '08ME023', '08JB003', '08LE077',
                                          '09AE003', '08GA079')")
  out <- wet_station_snap(conn, st)
  expect_true(all(out$accepted))
  expect_true(all(abs(out$area_ratio - 1) < 0.1))
  # 08ME023: the nearest segment drains ~3 km2; the gauge drains 144 km2
  expect_gt(out$upstream_area_km2[out$station_number == "08ME023"], 100)
  # 08JB003 sits 845 m below Fraser Lake: an outlet. 08LE077 has a lake
  # downstream of the gauge (an inlet), which is not one.
  expect_true(out$lake[out$station_number == "08JB003"])
  expect_false(out$lake[out$station_number == "08LE077"])
  # 09AE003: a lake draining 0.25 % of the basin, on a tributary. 08GA079: an
  # inlet that an FWA localcode fault places upstream; its lake drains more
  # than the gauge does.
  expect_false(out$lake[out$station_number == "09AE003"])
  expect_false(out$lake[out$station_number == "08GA079"])
  # base types only: a bigint id must not arrive as integer64, whose typeof()
  # is also "double", so the class is what tells them apart
  expect_identical(class(out$linear_feature_id), "numeric")
  expect_type(out$watershed_feature_id, "integer")
})

test_that("a tie in score and distance goes to the lower segment id, in any order", {
  st <- data.frame(station_number = "A", lon = 0, lat = 0, drainage_area_gross_km2 = 100)
  # two segments meeting at the node nearest the station, in one watershed
  cd <- cand(station_number = "A", linear_feature_id = c(7, 3), distance_m = c(25, 25),
             watershed_feature_id = c(10L, 10L), upstream_area_km2 = c(101, 101))
  expect_equal(wet:::wet_snap_pick(st, cd, 0.1)$linear_feature_id, 3)
  expect_equal(wet:::wet_snap_pick(st, cd[2:1, ], 0.1)$linear_feature_id, 3)
})

# A river's gauge that snapped to a side channel (#361): the pick, and the
# river's segments near the gauge as wet_snap_river() reads them
river <- function(station_number = "A", linear_feature_id, distance_m, upstream_area_km2, wscode = "100",
                  watershed_feature_id = 10L) {
  data.frame(station_number = station_number, linear_feature_id = linear_feature_id,
             watershed_feature_id = watershed_feature_id, wscode = wscode, localcode = "100.1",
             distance_m = distance_m, upstream_area_km2 = upstream_area_km2)
}
off_pick <- function(gross = 100, area = 100, own_line = FALSE, distance_m = 20) {
  st <- data.frame(station_number = "A", lon = 0, lat = 0, drainage_area_gross_km2 = gross)
  cd <- cand(station_number = "A", linear_feature_id = 5, distance_m = distance_m, watershed_feature_id = 9L,
             upstream_area_km2 = area)
  cd$own_line <- own_line
  list(st = st, cd = cd, out = wet:::wet_snap_pick(st, cd, 0.1))
}
move <- function(p, rv) wet:::wet_snap_move(p$st, p$cd, p$out, rv, dist = 500, dev = 0.02, max_dev = 0.1)

test_that("a pick off its watershed's own line moves to the river's nearest segment", {
  p <- off_pick()
  out <- move(p, river(linear_feature_id = c(7, 8), distance_m = c(90, 60), upstream_area_km2 = c(100, 101)))
  expect_equal(out$linear_feature_id, 8)
  expect_equal(out$watershed_feature_id, 10L)
  expect_equal(out$localcode, "100.1")
  expect_equal(out$distance_m, 60)
  expect_equal(out$upstream_area_km2, 101)
  expect_equal(out$area_ratio, 1.01)
  expect_true(out$accepted)
  expect_equal(out$reason, "")
  expect_named(out, names(p$out))
  # equally near: the lower segment id, in any order
  tie <- river(linear_feature_id = c(9, 6), distance_m = c(60, 60), upstream_area_km2 = c(100, 100))
  expect_equal(move(p, tie)$linear_feature_id, 6)
  expect_equal(move(p, tie[2:1, ])$linear_feature_id, 6)
})

test_that("a pick stays where nothing qualifies as the river, or where it is on it already", {
  p <- off_pick()
  near <- river(linear_feature_id = 8, distance_m = 60, upstream_area_km2 = 100)
  # both limits, each side of it
  expect_equal(move(p, transform(near, distance_m = 500))$linear_feature_id, 8)
  expect_equal(move(p, transform(near, distance_m = 500.1)), p$out)
  expect_equal(move(p, transform(near, upstream_area_km2 = 101.9))$linear_feature_id, 8)
  expect_equal(move(p, transform(near, upstream_area_km2 = 102.1)), p$out)
  expect_equal(move(p, transform(near, upstream_area_km2 = 97.9)), p$out)
  # another watershed code is another stream; no segment near is no move
  expect_equal(move(p, transform(near, wscode = "100.2")), p$out)
  expect_equal(move(p, near[0, ]), p$out)
  # on its own line
  own <- off_pick(own_line = TRUE)
  expect_equal(move(own, near), own$out)
})

test_that("only an accepted pick moves, and only to a segment that is accepted too", {
  near <- river(linear_feature_id = 8, distance_m = 60, upstream_area_km2 = 120)
  refused <- off_pick(area = 120)
  expect_false(refused$out$accepted)
  expect_equal(move(refused, near), refused$out)
  # 109 of 100 is accepted; 111, within 2 % of it, is not
  edge <- off_pick(area = 109)
  expect_true(edge$out$accepted)
  expect_equal(move(edge, transform(near, upstream_area_km2 = 111)), edge$out)
  expect_equal(move(edge, transform(near, upstream_area_km2 = 109.9))$linear_feature_id, 8)
})

test_that("the snap's own-line test is the one the published pick uses", {
  f <- test_path("..", "..", "scripts", "pcic_routed_lib.R")
  skip_if_not(file.exists(f), "the scripts are not beside the tests")
  e <- new.env()
  for (x in as.list(parse(f))) if (is.call(x) && identical(x[[2]], quote(routed_own_line_sql))) eval(x, e)
  expect_identical(wet:::wet_own_line_sql, e$routed_own_line_sql)
})

test_that("river gauges leave a side channel or connector, a channel's own gauge stays, and lake is NA where refused", {
  conn <- local_fwapg()
  con <- wet:::wet_hydat_connect(local_hydat_pinned("20260717"))
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  ids <- c("08GE001", "08KD001", "08KH006", "08MH141", "08NM050", "08KH001")
  st <- DBI::dbGetQuery(con, sprintf("
    SELECT STATION_NUMBER station_number, LONGITUDE lon, LATITUDE lat,
           DRAINAGE_AREA_GROSS drainage_area_gross_km2
    FROM STATIONS WHERE STATION_NUMBER IN (%s) ORDER BY 1", paste0("'", ids, "'", collapse = ", ")))
  out <- wet_station_snap(conn, st)
  got <- stats::setNames(out$linear_feature_id, out$station_number)
  expect_equal(got[["08KH006"]], 702643531)  # Quesnel River, which none of its five candidates offers
  expect_equal(got[["08MH141"]], 701621626)
  expect_equal(got[["08NM050"]], 707355445)
  expect_equal(got[["08GE001"]], 86106629)   # Klinaklini's West Channel: the river is 779 m off
  moved <- out$station_number %in% c("08KH006", "08MH141", "08NM050")
  expect_true(all(out$accepted[moved]))
  expect_false(anyNA(out$lake[out$accepted]))
  # 08KD001's snap is refused; its lake read TRUE for a stream it is not on
  expect_false(out$accepted[out$station_number == "08KD001"])
  expect_true(is.na(out$lake[out$station_number == "08KD001"]))
  # the limits are the caller's
  still <- wet_station_snap(conn, st[st$station_number == "08KH006", ], river_dist = 0)
  expect_equal(still$linear_feature_id, 702643498)
})

test_that("the river's segment is never a border connector, which fwa_indexpoint() leaves out", {
  skip_on_cran()
  conn <- local_fwapg()
  # the middle of a border connector on the Similkameen, which passes the own-line test
  g <- DBI::dbGetQuery(conn, "
    SELECT 'S1' AS station_number, wscode_ltree::text AS wscode, ST_X(p) AS lon, ST_Y(p) AS lat
    FROM (SELECT wscode_ltree, ST_Transform(ST_LineInterpolatePoint(ST_LineMerge(geom), 0.5), 4326) AS p
          FROM whse_basemapping.fwa_stream_networks_sp
          WHERE linear_feature_id = 863099262 AND edge_type = 6010) s")
  expect_equal(nrow(g), 1)
  r <- wet_snap_river(conn, g, g, 500)
  expect_false(863099262 %in% r$linear_feature_id)
})

test_that("the database has fwapg#41's fwa_indexpoint() wherever WET_FWAPG_CURRENT says it should", {
  if (!fwapg_current_wanted()) skip("WET_FWAPG_CURRENT does not say the database is current")
  # no skip helper and no trial: an unreachable database errors here, and a
  # stale one fails, so neither can turn the suite green
  conn <- fwapg_connect()
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  expect_true(fwapg_indexpoint_current(conn),
              info = "migration 202610240132__indexpoint_tiebreak (NewGraphEnvironment/fwapg#41) is not applied")
})

# A station's candidates as wet_station_snap() fetches them, on the same
# connection; and the snapped position on its picked segment, the blue line and
# measure scripts/vignette_map_lib.R cuts the catchment at
candidates <- function(conn, st) {
  DBI::dbGetQuery(conn, sprintf("
    SELECT c.linear_feature_id::double precision AS linear_feature_id, c.blue_line_key,
           c.downstream_route_measure AS measure
    FROM whse_basemapping.fwa_indexpoint(
      ST_Transform(ST_SetSRID(ST_MakePoint(%.10f, %.10f), 4326), 3005), 1000, 5) c", st$lon, st$lat))
}
snapped_position <- function(conn, st, linear_feature_id) {
  cd <- candidates(conn, st)
  cd[cd$linear_feature_id == linear_feature_id, c("blue_line_key", "measure")]
}
locate_n <- function(conn, pos) {
  DBI::dbGetQuery(conn, sprintf("SELECT count(*)::integer AS n FROM whse_basemapping.fwa_locatealong(%d, %.17g)",
                                pos$blue_line_key, pos$measure))$n
}
watershed_km2 <- function(conn, pos) {
  DBI::dbGetQuery(conn, sprintf("SELECT sum(area_ha)::double precision / 100 AS km2
                                 FROM whse_basemapping.fwa_watershedatmeasure(%d, %.17g)",
                                pos$blue_line_key, pos$measure))$km2
}

test_that("08KD006 snaps to the segment starting at its tied vertex, and its watershed comes back", {
  conn <- local_fwapg_indexpoint()
  # Willow River above Hay Creek (HYDAT 2026-07-17). The gauge is exactly as far
  # from the two Willow segments meeting at a vertex; the old fwa_indexpoint()
  # returned the lower one, 703862843, at a measure a hair below the upper one's
  # start, where fwa_locatealong() and fwa_watershedatmeasure() find nothing.
  st <- data.frame(station_number = "08KD006", lon = -122.373062133789, lat = 54.0455589294434,
                   drainage_area_gross_km2 = 2863)
  out <- wet_station_snap(conn, st)
  expect_equal(out$linear_feature_id, 703862887)
  expect_true(out$accepted)
  pos <- snapped_position(conn, st, out$linear_feature_id)
  expect_equal(nrow(pos), 1L)
  expect_equal(locate_n(conn, pos), 1L)
  km2 <- watershed_km2(conn, pos)
  expect_false(is.na(km2))
  expect_lt(abs(km2 - 2861.2), 2)
})

# Three more cases from scripts/station_snap_sweep.R's run on HYDAT 2026-07-17
# (data/checks/station_snap_sweep_20260717.txt, research/station_snap.md)

test_that("a measure at a stream's head is one fwa_locatealong() finds", {
  conn <- local_fwapg_indexpoint()
  # Cypress Creek near the mouth: two of its candidates lie on the top segment
  # of their streams, where the old measure ran past the segment's top by under
  # a millimetre (110 such candidates in the sweep, every one at a head)
  st <- data.frame(station_number = "07FA007", lon = -122.624717712402, lat = 56.8233299255371)
  cd <- candidates(conn, st)
  head <- cd[cd$blue_line_key %in% c(359001991L, 359001990L), ]
  expect_setequal(head$linear_feature_id, c(223047489, 223047585))
  for (i in seq_len(nrow(head))) expect_equal(locate_n(conn, head[i, ]), 1L)
})

test_that("a tie on a candidate stream goes to the segment starting at the shared vertex", {
  conn <- local_fwapg_indexpoint()
  # Finlay River at Ware: exactly as far from 207086752 and 207086967 on blue
  # line 359014591; the old function returned 207086967, where
  # fwa_locatealong() finds nothing
  st <- data.frame(station_number = "07EA001", lon = -125.626388549805, lat = 57.4208297729492)
  cd <- candidates(conn, st)
  tie <- cd[cd$blue_line_key == 359014591L, ]
  expect_equal(tie$linear_feature_id, 207086752)
  expect_equal(locate_n(conn, tie), 1L)
})

test_that("08LB050's catchment, which errored, comes back at the same snap", {
  conn <- local_fwapg_indexpoint()
  # Mann Creek near Blackpool: the snap does not move, but
  # fwa_watershedatmeasure() raised "line_interpolate_point: 2nd arg isn't
  # within [0,1]" at the old measure
  st <- data.frame(station_number = "08LB050", lon = -120.138328552246, lat = 51.5761108398438,
                   drainage_area_gross_km2 = 287)
  out <- wet_station_snap(conn, st)
  expect_equal(out$linear_feature_id, 701842242)
  km2 <- watershed_km2(conn, snapped_position(conn, st, out$linear_feature_id))
  expect_lt(abs(km2 - 287.5), 1)
})
