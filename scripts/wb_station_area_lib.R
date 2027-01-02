# The area above a gauge whose polygon is measured further down its river (#389), for
# scripts/wb_stations.R; tested by tests/testthat/test-wb_gauge_area.R. The caller sources
# scripts/segment_lut_area_lib.R (sla_class()) first and has the package loaded.
#
# A gauge is snapped to a segment, and the province run's area is the one at the outlet of the polygon
# the lookup gives that segment. In the case scripts/segment_lut_area_lib.R describes (`downstream`)
# the outlet is further down the river, so the stations file carries the main-flow tree's area at the
# segment, as the segment tables take their flow over (scripts/segment_flow_lib.R, #374), and
# scripts/wb_cv_lib.R turns the gauge's observed flow into a depth with it. A snap is accepted by the
# snap's own rule, on the polygon's stored area; this decides nothing.

sta_has_tree <- function(conn) {
  t <- "SELECT to_regclass('whse_basemapping.fwa_stream_networks_mainflow_tree')::text AS t"
  !is.na(DBI::dbGetQuery(conn, t)$t)
}

# The segments `ids`, each once, in id order: the lookup's polygon, whether it is on the segment's own
# line, both local codes and their order (worked out in SQL: ltree does not sort as text does), and
# the tree's area in m2, with the text PostgreSQL gives it, which sta_tree_md5() hashes.
sta_segments <- function(conn, ids) {
  ids <- sort(unique(ids[!is.na(ids)]))
  if (!length(ids)) stop("no segment to read", call. = FALSE)
  DBI::dbGetQuery(conn, sprintf("
    SELECT s.linear_feature_id::double precision AS linear_feature_id,
           l.watershed_feature_id::int AS watershed_feature_id, coalesce(%s, false) AS own_line,
           s.localcode_ltree::text AS sl, w.localcode_ltree::text AS pl,
           w.localcode_ltree < s.localcode_ltree AS poly_lower,
           (t.upstream_area_ha * 10000)::double precision AS area_tree_m2, t.upstream_area_ha::text AS area_text
    FROM whse_basemapping.fwa_stream_networks_sp s
    LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
    LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t USING (linear_feature_id)
    WHERE s.linear_feature_id IN (%s)
    ORDER BY s.linear_feature_id, l.watershed_feature_id", wet_own_line_sql,
                                paste(sprintf("%.0f", ids), collapse = ", ")))
}

# `st` (wet_station_snap()'s rows) with gauge_area_m2, the tree's area at the segment in the case and
# NA elsewhere, and area_source: mainflow_tree in the case, polygon elsewhere, NA with no segment.
sta_area <- function(st, seg) {
  if (anyDuplicated(seg$linear_feature_id)) stop("a segment is read twice", call. = FALSE)
  has <- !is.na(st$linear_feature_id)
  i <- match(st$linear_feature_id, seg$linear_feature_id)
  if (any(has & is.na(i))) {
    stop("segments not read: ", paste(sprintf("%.0f", st$linear_feature_id[has & is.na(i)]), collapse = ", "),
         call. = FALSE)
  }
  s <- seg[i[has], ]
  # the polygon the snap took must be the one the class is worked out from
  off <- !(s$watershed_feature_id == st$watershed_feature_id[has]) %in% TRUE
  if (any(off)) {
    stop("the lookup gives another polygon than the snap's at ",
         paste(st$station_number[has][off], collapse = ", "), call. = FALSE)
  }
  case <- rep(FALSE, nrow(st))
  case[has] <- sla_class(data.frame(wf = s$watershed_feature_id, s[c("own_line", "sl", "pl", "poly_lower")])) ==
    "downstream"
  a <- seg$area_tree_m2[i]
  bad <- case & !(is.finite(a) & a > 0)
  if (any(bad)) {
    stop("no area above zero in the main-flow tree at ", paste(st$station_number[bad], collapse = ", "),
         call. = FALSE)
  }
  st$gauge_area_m2 <- ifelse(case, a, NA_real_)
  st$area_source <- ifelse(!has, NA_character_, ifelse(case, "mainflow_tree", "polygon"))
  st
}

# What names the tree the areas came from (it carries no version): one md5 over the segments read and
# their areas as PostgreSQL prints them. sta_segments() returns them in id order.
sta_tree_md5 <- function(seg) {
  wet_md5_text(paste(sprintf("%.0f", seg$linear_feature_id), ifelse(is.na(seg$area_text), "-", seg$area_text)))
}

# What names the snap function the stations were placed with: the md5 of its definition as the
# database holds it, read by signature, since a database can hold another function of the name.
sta_snap_sig <- "whse_basemapping.fwa_indexpoint(public.geometry, double precision, integer)"
sta_snap_md5 <- function(conn) {
  DBI::dbGetQuery(conn, "SELECT md5(pg_get_functiondef($1::regprocedure)) AS md5", params = list(sta_snap_sig))$md5
}

# Report lines: a row per accepted gauge in the case, the furthest from HYDAT's gross area first
sta_lines <- function(st) {
  x <- st[st$accepted & st$area_source %in% "mainflow_tree", ]
  if (!nrow(x)) return("none")
  tree <- x$gauge_area_m2 / 1e6
  ratio <- tree / x$drainage_area_gross_km2
  o <- order(-abs(log(ratio)), x$station_number)
  c(sprintf("%-8s %10s %11s %11s %11s %11s %11s", "station", "segment", "gross km2", "polygon km2", "tree km2",
            "tree/gross", "tree/polyg"),
    sprintf("%-8s %10.0f %11.2f %11.2f %11.2f %11.4f %11.4f", x$station_number, x$linear_feature_id,
            x$drainage_area_gross_km2, x$upstream_area_km2, tree, ratio, tree / x$upstream_area_km2)[o])
}
