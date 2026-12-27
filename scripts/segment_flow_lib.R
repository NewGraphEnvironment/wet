# The area under the water balance's flow on a segment measured further down its river (#374), for
# scripts/segment_output.R, scripts/segment_daily_output.R and scripts/segment_group.R, which make or
# remake the segment tables; tested by tests/testthat/test-segment_flow_lib.R.
#
# A segment reads the balance through the polygon fwa_streams_watersheds_lut gives it, so its flow is
# the one at that polygon's outlet. In the case scripts/segment_lut_area_lib.R describes (`downstream`:
# on the polygon's own line, the polygon coded below the segment) the outlet is further down the
# river, and the flow is taken over the main-flow tree's area at the segment instead, the polygon's
# depth of runoff kept (the owner's answer, 2026-12-26). area_source marks those rows.
#
# Routed PCIC's rows are left alone: fwapg shares the flow generated above each of PCIC's outlets out
# by the same polygon areas (NewGraphEnvironment/fwapg#68), so its flow is at the polygon's outlet too,
# but on a segment that holds one of PCIC's outlets, and so is the area its runoff_mm is over. pick
# compares routed PCIC's flow with the balance's at the polygon's outlet, before that is scaled (#387).
#
# The tables are built from this file, so it is not in scripts/discharge_publish_own.R: what only a
# check needs goes in scripts/segment_flow_check_lib.R. The caller sources
# scripts/segment_lut_area_lib.R (sla_*) first.

# One group's segments ($1): the lookup's polygon, whether it is on the segment's own line (%s, the
# rule in scripts/pcic_routed_lib.R), both local codes and their order, and the tree's area in m2
sfl_seg_sql <- "
  SELECT s.linear_feature_id::int AS linear_feature_id, s.watershed_group_code, s.edge_type, s.stream_order,
         l.watershed_feature_id::int AS watershed_feature_id, w.watershed_group_code AS ws_group,
         coalesce(%s, false) AS own_line, s.localcode_ltree::text AS sl, w.localcode_ltree::text AS pl,
         w.localcode_ltree < s.localcode_ltree AS poly_lower,
         (t.upstream_area_ha * 10000)::double precision AS area_tree_m2
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t USING (linear_feature_id)
  WHERE s.watershed_group_code = $1
  ORDER BY s.linear_feature_id"

# One group's segments with `case`, in place of the codes it is worked out from
sfl_group_segments <- function(conn, wsg, own_line_sql) {
  s <- DBI::dbGetQuery(conn, sprintf(sfl_seg_sql, own_line_sql), params = list(wsg))
  s$case <- sla_class(data.frame(wf = s$watershed_feature_id, s[c("own_line", "sl", "pl", "poly_lower")])) ==
    "downstream"
  s[setdiff(names(s), c("sl", "pl", "poly_lower"))]
}

# Every segment, read by group on `workers` connections of `pg` (a function that opens one), with
# the md5s naming the main-flow tree and the lookup (sla_md5_all()), which hold no watershed code,
# and one over the segments in the case, which the codes decide.
# list(seg, tree_md5, lut_md5, case_md5)
sfl_segments <- function(pg, own_line_sql, workers = 4L) {
  force(own_line_sql)  # an argument not yet evaluated would be looked up on the worker
  conn <- pg()
  groups <- DBI::dbGetQuery(conn, sla_groups_sql)
  DBI::dbDisconnect(conn)
  cl <- parallel::makeCluster(workers)
  on.exit(parallel::stopCluster(cl), add = TRUE)
  parallel::clusterExport(cl, c("sfl_seg_sql", "sfl_group_segments", "sla_class", "sla_tree_sql", "sla_lut_sql"),
                          envir = environment(sfl_segments))
  r <- parallel::clusterApplyLB(cl, groups$wsg, function(g) {
    conn <- pg()
    on.exit(DBI::dbDisconnect(conn), add = TRUE)
    list(seg = sfl_group_segments(conn, g, own_line_sql),
         tree = DBI::dbGetQuery(conn, sla_tree_sql, params = list(g))$md5,
         lut = DBI::dbGetQuery(conn, sla_lut_sql, params = list(g))$md5)
  })
  seg <- do.call(rbind, lapply(r, `[[`, "seg"))
  if (nrow(seg) != sum(groups$n) || anyDuplicated(seg$linear_feature_id)) {
    stop("the segments read are not the stream network's, each once", call. = FALSE)
  }
  list(seg = seg, tree_md5 = sla_md5_all(groups$wsg, vapply(r, `[[`, "", "tree")),
       lut_md5 = sla_md5_all(groups$wsg, vapply(r, `[[`, "", "lut")),
       case_md5 = wet_md5_text(sort(as.character(seg$linear_feature_id[seg$case]), method = "radix")))
}

# What the balance's flow on each segment is multiplied by: the tree's area over the polygon's in the
# case, NA elsewhere, where nothing is multiplied. `area_poly_m2` is the polygon's upstream area.
sfl_ratio <- function(seg, area_poly_m2) {
  if (length(area_poly_m2) != nrow(seg)) stop("one polygon area per segment", call. = FALSE)
  if (anyNA(seg$case)) stop("a segment's case is missing", call. = FALSE)
  ok <- function(a) is.finite(a) & a > 0
  bad <- seg$case & !(ok(seg$area_tree_m2) & ok(area_poly_m2))
  if (any(bad)) {
    stop(sum(bad), " segments measured further down their river have no area above zero in the main-flow tree or ",
         "at their polygon's outlet (e.g. ", seg$linear_feature_id[bad][1], ")", call. = FALSE)
  }
  out <- rep(NA_real_, nrow(seg))
  out[seg$case] <- seg$area_tree_m2[seg$case] / area_poly_m2[seg$case]
  out
}

# Flow at the polygon's outlet to flow at the segment: `q` is a vector, or a matrix of one row per
# segment, `ratio` sfl_ratio()'s, one per segment. Where ratio is NA the number is not touched.
sfl_flow <- function(q, ratio) {
  k <- !is.na(ratio)
  if (is.matrix(q)) {
    stopifnot(nrow(q) == length(ratio))
    q[k, ] <- q[k, , drop = FALSE] * ratio[k]
  } else {
    stopifnot(length(q) == length(ratio))
    q[k] <- q[k] * ratio[k]
  }
  q
}

sfl_area_source <- function(ratio) ifelse(is.na(ratio), "polygon", "mainflow_tree")

# The report lines naming what sfl_segments() read, written by scripts/segment_output.R and
# scripts/segment_daily_output.R; the daily script and the publish hold their own reads to them.
sfl_input_lines <- function(rd) {
  c(sprintf("main-flow tree: md5 %s", rd$tree_md5), sprintf("lookup: md5 %s", rd$lut_md5),
    sprintf("segments further down their river: md5 %s", rd$case_md5))
}
