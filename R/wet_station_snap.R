#' Snap HYDAT stations to FWA fundamental watersheds, checked by drainage area
#'
#' Finds the `num_features` nearest streams to each station with fwapg's
#' `fwa_indexpoint()`, in one query for all stations, and keeps the candidate
#' whose upstream area is closest to HYDAT's gross drainage area on a log
#' scale. The nearest
#' segment at a confluence is often the wrong stream, and the area is what
#' tells them apart. A snap is accepted when that area is within `max_dev` of
#' the gross drainage area.
#'
#' `fwa_indexpoint()` returns one candidate per stream, its nearest point, so
#' the choice is between streams. `fresh::frs_point_snap()` lists candidates
#' per segment, several of which can lie on one stream, so it is not used here.
#'
#' A side channel or a short connector beside a river can be looked up to the
#' river's own watershed polygon, so it carries the river's upstream area and
#' can win by a fraction of a per cent, while the flow routed down it is a small
#' part of the river's. An accepted snap that lies off its watershed's own line
#' is therefore moved to the river: the nearest segment on the own line of a
#' watershed with the same watershed code, within `river_dist` of the gauge and
#' with an upstream area within `river_dev` of the snapped one, where that
#' segment is accepted too. With none in reach the snap stays where it is, as
#' at a gauge on a side channel far from its river. The river's segments are
#' looked up beyond the `num_features` candidates, since the river's nearest
#' segment may have no watershed polygon and so not be one of them.
#'
#' Upstream area here is fwapg's stored `fwa_watersheds_upstream_area`, which
#' is good enough to choose between candidates. The area the water balance
#' compares against is accumulated later from the live polygons, or is the
#' main-flow tree's at a gauge whose polygon is measured further down the river.
#'
#' @param conn A DBI connection to an fwapg database.
#' @param stations `data.frame(station_number, lon, lat,
#'   drainage_area_gross_km2)`, e.g. from [wet_station_select()].
#' @param tolerance Search distance, m.
#' @param num_features Candidates per station.
#' @param max_dev Accepted relative deviation of the snapped area from the
#'   gross drainage area.
#' @param river_dist How far from the gauge, m, a snap off its watershed's own
#'   line may move to the river's segment; no farther than `tolerance`. 0
#'   leaves every such snap where it is.
#' @param river_dev The largest relative difference between the river segment's
#'   upstream area and the snapped one's for that move.
#' @param lake_dist,lake_min_ha,lake_min_share A station is flagged as a lake
#'   outlet when a lake of at least `lake_min_ha` hectares lies within
#'   `lake_dist` metres of the gauge, has stream segments upstream of the
#'   snapped point on the FWA network (`fwa_upstream()`), **and** drains
#'   between `lake_min_share` and `1 + max_dev` of the gauge's upstream area.
#'   So an inlet, an off-network pond, or a lake on a tributary is not one; the
#'   upper bound also catches an inlet that an FWA coding fault places upstream.
#' @return `data.frame(station_number, linear_feature_id, watershed_feature_id,
#'   wscode, localcode, distance_m, upstream_area_km2, area_ratio, accepted,
#'   reason, lake)`, one row per station. Stations with no candidate keep a
#'   row with `accepted = FALSE`. `lake` is `NA` where `accepted` is `FALSE`:
#'   the gauge is not on the stream it would describe.
#' @export
wet_station_snap <- function(conn, stations, tolerance = 1000, num_features = 5,
                             max_dev = 0.1, lake_dist = 3000, lake_min_ha = 100,
                             lake_min_share = 0.5, river_dist = 500, river_dev = 0.02) {
  need <- c("station_number", "lon", "lat", "drainage_area_gross_km2")
  miss <- setdiff(need, names(stations))
  if (length(miss)) stop("stations is missing: ", paste(miss, collapse = ", "), call. = FALSE)
  stopifnot(!anyDuplicated(stations$station_number))
  if (!nrow(stations)) return(wet_snap_empty())

  tmp <- paste0("wet_snap_", paste(sample(letters, 12, TRUE), collapse = ""))
  DBI::dbWriteTable(conn, tmp, as.data.frame(stations[, need]), temporary = TRUE)
  on.exit(DBI::dbRemoveTable(conn, tmp, temporary = TRUE), add = TRUE)
  cand <- DBI::dbGetQuery(conn, sprintf("
    SELECT s.station_number,
           -- bigint arrives as bit64::integer64, which reads back as garbage
           -- doubles wherever bit64 is not loaded; FWA ids fit a double
           c.linear_feature_id::double precision AS linear_feature_id,
           c.distance_to_stream AS distance_m, c.blue_line_key,
           c.downstream_route_measure AS measure,
           c.wscode_ltree::text AS seg_wscode, c.localcode_ltree::text AS seg_localcode,
           l.watershed_feature_id, w.wscode_ltree::text AS wscode,
           w.localcode_ltree::text AS localcode,
           u.upstream_area_ha / 100 AS upstream_area_km2, o.own_line
    FROM %s s
    CROSS JOIN LATERAL whse_basemapping.fwa_indexpoint(
      ST_Transform(ST_SetSRID(ST_MakePoint(s.lon, s.lat), 4326), 3005), %f, %d) c
    LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    LEFT JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
    LEFT JOIN whse_basemapping.fwa_watersheds_upstream_area u USING (watershed_feature_id)
    LEFT JOIN LATERAL (
      SELECT %s AS own_line FROM whse_basemapping.fwa_stream_networks_sp s
      WHERE s.linear_feature_id = c.linear_feature_id) o ON true",
    DBI::dbQuoteIdentifier(conn, tmp), tolerance, as.integer(num_features), wet_own_line_sql))
  out <- wet_snap_pick(stations, cand, max_dev)
  off <- wet_snap_off(cand, out)
  if (any(off)) {
    river <- wet_snap_river(conn, stations, out[off, ], min(river_dist, tolerance))
    out <- wet_snap_move(stations, cand, out, river, min(river_dist, tolerance), river_dev, max_dev)
    # the lake flag looks the snapped segment up by its position on the network
    cand <- rbind(cand[names(river)], river)
  }
  out$lake <- NA
  ok <- out$accepted
  out$lake[ok] <- wet_snap_lake(conn, stations, cand, out[ok, ], lake_dist, lake_min_ha,
                                c(lake_min_share, 1 + max_dev))
  out
}

# Whether a segment (alias s, fwa_stream_networks_sp) lies on its watershed's
# own line (alias w, fwa_watersheds_poly): scripts/pcic_routed_lib.R's
# routed_own_line_sql, held to it by a test. Off it are side channels and
# connectors, which carry the area of a line they are not.
wet_own_line_sql <- "(s.blue_line_key = s.watershed_key AND s.wscode_ltree = w.wscode_ltree)"

# Which accepted picks sit off their watershed's own line.
wet_snap_off <- function(cand, picked) {
  own <- cand$own_line[match(paste(picked$station_number, picked$linear_feature_id),
                             paste(cand$station_number, cand$linear_feature_id))]
  picked$accepted & !(own %in% TRUE)
}

# The segments within `dist` of each station in `off` (rows of the pick) that
# are on the own line of a watershed with the pick's watershed code, with the
# columns the candidates carry. The distance search runs first, in a query
# of its own: joined to the lookup in one statement, the planner reads the
# network by watershed code instead and takes minutes. Border connectors (edge
# type 6010) are left out, as fwa_indexpoint() leaves them out.
wet_snap_river <- function(conn, stations, off, dist) {
  i <- match(off$station_number, stations$station_number)
  p <- data.frame(station_number = off$station_number, lon = stations$lon[i], lat = stations$lat[i])
  tmp <- paste0("wet_river_", paste(sample(letters, 12, TRUE), collapse = ""))
  DBI::dbWriteTable(conn, tmp, p, temporary = TRUE)
  on.exit(DBI::dbRemoveTable(conn, tmp, temporary = TRUE), add = TRUE)
  near <- paste0(tmp, "_near")
  DBI::dbExecute(conn, sprintf("
    CREATE TEMPORARY TABLE %s AS
    SELECT p.station_number, s.linear_feature_id, p.pt
    FROM (SELECT station_number, ST_Transform(ST_SetSRID(ST_MakePoint(lon, lat), 4326), 3005) AS pt FROM %s) p
    JOIN whse_basemapping.fwa_stream_networks_sp s ON ST_DWithin(s.geom, p.pt, %f)
    WHERE s.edge_type <> 6010",
    DBI::dbQuoteIdentifier(conn, near), DBI::dbQuoteIdentifier(conn, tmp), dist))
  on.exit(DBI::dbRemoveTable(conn, near, temporary = TRUE), add = TRUE)
  # distance and measure as fwa_indexpoint() gives a candidate's
  r <- DBI::dbGetQuery(conn, sprintf("
    SELECT n.station_number, s.linear_feature_id::double precision AS linear_feature_id,
           round(ST_Distance(s.geom, n.pt)::numeric, 3)::double precision AS distance_m, s.blue_line_key,
           ST_LineLocatePoint(ST_LineMerge(s.geom), n.pt) * s.length_metre + s.downstream_route_measure AS measure,
           s.wscode_ltree::text AS seg_wscode, s.localcode_ltree::text AS seg_localcode,
           l.watershed_feature_id, w.wscode_ltree::text AS wscode, w.localcode_ltree::text AS localcode,
           u.upstream_area_ha / 100 AS upstream_area_km2
    FROM %s n
    JOIN whse_basemapping.fwa_stream_networks_sp s USING (linear_feature_id)
    JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
    JOIN whse_basemapping.fwa_watersheds_upstream_area u USING (watershed_feature_id)
    WHERE %s
    ORDER BY 1, 3, 2", DBI::dbQuoteIdentifier(conn, near), wet_own_line_sql))
  r[r$wscode == off$wscode[match(r$station_number, off$station_number)], ]
}

# Move each accepted pick that is off its watershed's own line to the river:
# the nearest of `river` (wet_snap_river()) with the pick's watershed code, no
# farther than `dist`, with an upstream area within `dev` of the pick's and
# within `max_dev` of the gauge's; ties by segment id. A pick with none stays.
wet_snap_move <- function(stations, cand, picked, river, dist, dev, max_dev) {
  i <- match(river$station_number, picked$station_number)
  gross <- stations$drainage_area_gross_km2[match(river$station_number, stations$station_number)]
  river$area_ratio <- river$upstream_area_km2 / gross
  ok <- wet_snap_off(cand, picked)[i] & river$wscode == picked$wscode[i] & river$distance_m <= dist &
    abs(river$upstream_area_km2 / picked$upstream_area_km2[i] - 1) <= dev & abs(river$area_ratio - 1) <= max_dev
  river <- river[ok %in% TRUE, ]
  river <- river[order(river$station_number, river$distance_m, river$linear_feature_id), ]
  river <- river[!duplicated(river$station_number), ]
  i <- match(river$station_number, picked$station_number)
  cols <- c("linear_feature_id", "watershed_feature_id", "wscode", "localcode", "distance_m", "upstream_area_km2",
            "area_ratio")
  picked[i, cols] <- river[cols]
  picked
}

# Lake outlet: a lake of at least lake_min_ha within lake_dist of the gauge,
# with a stream segment upstream of the chosen snapped point, whose own
# upstream area is a share of the gauge's inside `share`.
wet_snap_lake <- function(conn, stations, cand, picked, lake_dist, lake_min_ha, share) {
  i <- match(paste(picked$station_number, picked$linear_feature_id),
             paste(cand$station_number, cand$linear_feature_id))
  p <- data.frame(station_number = picked$station_number,
                  lon = stations$lon[match(picked$station_number, stations$station_number)],
                  lat = stations$lat[match(picked$station_number, stations$station_number)],
                  blue_line_key = cand$blue_line_key[i], measure = cand$measure[i],
                  wscode = cand$seg_wscode[i], localcode = cand$seg_localcode[i])
  p <- p[!is.na(i), ]
  lake <- rep(NA, nrow(picked))
  if (!nrow(p)) return(lake)
  tmp <- paste0("wet_lake_", paste(sample(letters, 12, TRUE), collapse = ""))
  DBI::dbWriteTable(conn, tmp, p, temporary = TRUE)
  on.exit(DBI::dbRemoveTable(conn, tmp, temporary = TRUE), add = TRUE)
  # A lake qualifies when some segment of it is upstream of the point; its own
  # upstream area is taken at its outlet (the largest over ALL its segments),
  # so an inlet, whose lake drains more than the gauge, fails the upper bound
  # even where an FWA coding fault makes fwa_upstream() call it upstream.
  r <- DBI::dbGetQuery(conn, sprintf("
    WITH hit AS (
      SELECT DISTINCT p.station_number, lk.waterbody_key
      FROM %s p
      JOIN whse_basemapping.fwa_lakes_poly lk
        ON lk.area_ha >= %f
       AND ST_DWithin(lk.geom, ST_Transform(ST_SetSRID(ST_MakePoint(p.lon, p.lat), 4326), 3005), %f)
      JOIN whse_basemapping.fwa_stream_networks_sp s
        ON s.waterbody_key = lk.waterbody_key
       AND whse_basemapping.fwa_upstream(p.blue_line_key, p.measure, p.wscode::ltree,
             p.localcode::ltree, s.blue_line_key, s.downstream_route_measure,
             s.wscode_ltree, s.localcode_ltree))
    SELECT h.station_number, h.waterbody_key, MAX(u.upstream_area_ha) / 100 AS lake_up_km2
    FROM hit h
    JOIN whse_basemapping.fwa_stream_networks_sp s ON s.waterbody_key = h.waterbody_key
    JOIN whse_basemapping.fwa_streams_watersheds_lut l ON l.linear_feature_id = s.linear_feature_id
    JOIN whse_basemapping.fwa_watersheds_upstream_area u USING (watershed_feature_id)
    GROUP BY 1, 2", DBI::dbQuoteIdentifier(conn, tmp), lake_min_ha, lake_dist))
  up <- picked$upstream_area_km2[match(r$station_number, picked$station_number)]
  r$ok <- r$lake_up_km2 / up >= share[1] & r$lake_up_km2 / up <= share[2]
  lake[!is.na(i)] <- FALSE
  hit <- unique(r$station_number[r$ok %in% TRUE])
  lake[picked$station_number %in% hit] <- TRUE
  lake
}

# Choose one candidate per station: the smallest |log(area ratio)| among
# candidates with a watershed and an area; nearest when the station has no
# gross area.
wet_snap_pick <- function(stations, cand, max_dev) {
  cand$gross <- stations$drainage_area_gross_km2[match(cand$station_number, stations$station_number)]
  cand$area_ratio <- cand$upstream_area_km2 / cand$gross
  usable <- !is.na(cand$watershed_feature_id) & !is.na(cand$upstream_area_km2)
  cand$score <- ifelse(is.na(cand$gross), cand$distance_m, abs(log(cand$area_ratio)))
  cand <- cand[usable, ]
  # linear_feature_id last, so a tie between two candidates does not fall to
  # their fetch order. fwa_indexpoint() returns one segment per stream; an
  # exact tie within a stream goes to the segment starting at the shared vertex
  # only on a database with NewGraphEnvironment/fwapg#41's migration, and to
  # row order before it (#127, research/station_snap.md).
  cand <- cand[order(cand$station_number, cand$score, cand$distance_m, cand$linear_feature_id), ]
  best <- cand[!duplicated(cand$station_number), ]
  i <- match(stations$station_number, best$station_number)
  out <- data.frame(
    station_number = stations$station_number,
    linear_feature_id = best$linear_feature_id[i],
    watershed_feature_id = best$watershed_feature_id[i],
    wscode = best$wscode[i], localcode = best$localcode[i],
    distance_m = best$distance_m[i], upstream_area_km2 = best$upstream_area_km2[i],
    area_ratio = best$area_ratio[i]
  )
  out$accepted <- !is.na(out$area_ratio) & abs(out$area_ratio - 1) <= max_dev
  out$reason <- ifelse(out$accepted, "",
                ifelse(is.na(out$watershed_feature_id), "no candidate within tolerance",
                ifelse(is.na(stations$drainage_area_gross_km2), "no gross drainage area",
                       sprintf("area ratio %.2f outside 1 +/- %.2f", out$area_ratio, max_dev))))
  out
}

wet_snap_empty <- function() {
  data.frame(station_number = character(), linear_feature_id = numeric(),
             watershed_feature_id = integer(), wscode = character(), localcode = character(),
             distance_m = numeric(), upstream_area_km2 = numeric(), area_ratio = numeric(),
             accepted = logical(), reason = character(), lake = logical())
}
