# The checks on the published segment tables' area rule (#374): the rule restated apart from
# scripts/segment_flow_lib.R, each value remade from it, and the comparison of two builds. Used by
# scripts/discharge_publish.R, scripts/segment_flow_compare.R, scripts/segment_lut_area.R and
# scripts/scenario_publish.R; tested by
# tests/testthat/test-segment_flow_check_lib.R. No segment table is built from it
# (scripts/discharge_publish_own.R), so a fix here does not stale one.
#
# Every check takes parts as read back and returns c(compared, differing, max_abs_diff), as
# wet_values_compare() does. Copied values are held exactly; a scaled flow or a depth remade by
# another expression than the build's, to sfc_tol relative.
sfc_tol <- 1e-12

# The sources whose flow is over the segment's own area in the case: wet accumulates both, the
# balance and PCIC's gridded runs (#398). Routed PCIC's is not adjusted.
sfc_scaled <- c("wet_balance", "pcic_gridded")

# ---- the rule, restated ---------------------------------------------------------------------------
# One group's segments ($1): the lookup's polygon, what says whether the segment is on that polygon's
# line, whether the polygon's local code sorts below the segment's as C-order text (the build compares
# ltree), and the main-flow tree's area in hectares.
sfc_sql <- "
  SELECT s.linear_feature_id::int AS linear_feature_id, s.watershed_group_code,
         l.watershed_feature_id::int AS watershed_feature_id,
         s.blue_line_key::double precision AS blue_line_key, s.watershed_key::double precision AS watershed_key,
         s.wscode_ltree::text AS wscode,
         (w.localcode_ltree::text COLLATE \"C\") < (s.localcode_ltree::text COLLATE \"C\") AS code_below,
         t.upstream_area_ha::double precision AS tree_ha
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l ON l.linear_feature_id = s.linear_feature_id
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t ON t.linear_feature_id = s.linear_feature_id
  WHERE s.watershed_group_code = $1
  ORDER BY s.linear_feature_id"

# Every group's sfc_sql rows, on `workers` connections of `pg` (a function that opens one), and the
# md5s naming the main-flow tree and the lookup. list(apart, tree_md5, lut_md5). The caller sources
# scripts/segment_lut_area_lib.R (sla_*) first.
sfc_fetch <- function(pg, workers = 4L) {
  conn <- pg()
  groups <- DBI::dbGetQuery(conn, sla_groups_sql)
  DBI::dbDisconnect(conn)
  cl <- parallel::makeCluster(workers)
  on.exit(parallel::stopCluster(cl), add = TRUE)
  sql <- c(rows = sfc_sql, tree = sla_tree_sql, lut = sla_lut_sql)
  r <- parallel::clusterApplyLB(cl, groups$wsg, function(g) {
    conn <- pg()
    on.exit(DBI::dbDisconnect(conn), add = TRUE)
    lapply(sql, function(q) DBI::dbGetQuery(conn, q, params = list(g)))
  })
  apart <- do.call(rbind, lapply(r, `[[`, "rows"))
  if (nrow(apart) != sum(groups$n)) stop("the segments read are not the stream network's", call. = FALSE)
  list(apart = apart, tree_md5 = sla_md5_all(groups$wsg, vapply(r, function(x) x$tree$md5, "")),
       lut_md5 = sla_md5_all(groups$wsg, vapply(r, function(x) x$lut$md5, "")))
}

# The polygons' codes and upstream areas, read from the province run's files
sfc_polygons <- function(key_dir) {
  do.call(rbind, lapply(sort(list.files(file.path(key_dir, "upstream"), "[.]rds$", full.names = TRUE)), function(f) {
    readRDS(f)[c("watershed_feature_id", "wscode", "upstream_area_m2")]
  }))
}

# Per segment of `apart` (sfc_sql) with a polygon: own (on the polygon's own line), case, poly_m2 (the
# area at the polygon's outlet) and ratio (the segment's area over it, 1 outside the case). `codes`
# holds the polygons' watershed_feature_id, wscode and upstream_area_m2, from the province run's files.
sfc_rule <- function(apart, codes) {
  x <- apart[!is.na(apart$watershed_feature_id), ]
  if (anyDuplicated(x$linear_feature_id)) stop("a segment is listed twice", call. = FALSE)
  j <- match(x$watershed_feature_id, codes$watershed_feature_id)
  own <- (x$blue_line_key == x$watershed_key & x$wscode == codes$wscode[j]) %in% TRUE
  case <- own & x$code_below %in% TRUE
  ratio <- rep(1, nrow(x))
  ratio[case] <- x$tree_ha[case] * 1e4 / codes$upstream_area_m2[j[case]]
  data.frame(linear_feature_id = x$linear_feature_id, watershed_group_code = x$watershed_group_code,
             watershed_feature_id = x$watershed_feature_id, own = own, case = case,
             poly_m2 = codes$upstream_area_m2[j], ratio = ratio)
}

# The segments in the case, as one md5: scripts/segment_flow_lib.R's, from the rule restated
sfc_case_md5 <- function(rule) {
  wet:::wet_md5_text(sort(as.character(rule$linear_feature_id[rule$case]), method = "radix"))
}

# The rule for `ids`, refused where one has none or a ratio that is no number above zero
sfc_at <- function(rule, ids) {
  i <- match(ids, rule$linear_feature_id)
  # columns, not a data frame: a frame would make a row name for each of a daily part's rows
  r <- lapply(rule[c("own", "case", "poly_m2", "ratio")], `[`, i)
  if (anyNA(i)) stop("a published segment has no polygon in the lookup", call. = FALSE)
  if (!all(is.finite(r$ratio) & r$ratio > 0)) stop("a published segment has no area to stand on", call. = FALSE)
  r
}

# ---- the checks -------------------------------------------------------------------------------------
sfc_sum <- function(...) {
  x <- rbind(...)
  c(compared = sum(x[, "compared"]), differing = sum(x[, "differing"]), max_abs_diff = max(x[, "max_abs_diff"]))
}

# The balance's flow in `part` against `at_outlet`, each segment's flow at its polygon's outlet
# (linear_feature_id, `time`, q_m3s), scaled by the rule: exact outside the case.
sfc_check_flow <- function(part, at_outlet, rule, time = "month") {
  want <- at_outlet[c("linear_feature_id", time, "q_m3s")]
  r <- sfc_at(rule, want$linear_feature_id)
  want$q_m3s[r$case] <- want$q_m3s[r$case] * r$ratio[r$case]
  cases <- rule$linear_feature_id[rule$case]
  k <- list(part$linear_feature_id %in% cases, want$linear_feature_id %in% cases)
  sfc_sum(wet_values_compare(part[!k[[1]], ], want[!k[[2]], ], tol = 0, time = time),
          wet_values_compare(part[k[[1]], ], want[k[[2]], ], tol = sfc_tol, time = time))
}

# Each row's runoff_mm against its q_m3s over the area its flow stands on: the segment's own on a
# scaled source's rows (sfc_scaled) in the case, the one at the polygon's outlet on every other. A routed row off its
# polygon's own line has none, and no other row lacks one.
sfc_check_depth <- function(part, rule, source, time = "month") {
  r <- sfc_at(rule, part$linear_feature_id)
  area <- r$poly_m2 * if (source %in% sfc_scaled) r$ratio else 1
  secs <- 86400 * if (time == "month") unname(c(365.25, wet_month_days()))[part$month + 1L] else 1
  want <- part[c("linear_feature_id", time)]
  want$runoff_mm <- 1000 * (part$q_m3s * secs) / area
  if (source == "pcic_routed") want$runoff_mm[!r$own] <- NA
  wet_values_compare(part, want, value = "runoff_mm", tol = sfc_tol, time = time)
}

# area_source on every row: mainflow_tree on a scaled source's rows in the case, polygon on the rest
sfc_check_mark <- function(part, rule, source) {
  r <- sfc_at(rule, part$linear_feature_id)
  want <- ifelse(r$case & source %in% sfc_scaled, "mainflow_tree", "polygon")
  bad <- !(part$area_source == want) %in% TRUE
  c(compared = nrow(part), differing = sum(bad), max_abs_diff = as.numeric(any(bad)))
}

# Each segment's default source, from the annual rows of both sources' monthly parts and the rule
# wet_source_pick() applies, written out again: routed PCIC where it has a flow, unless that is
# under far_low of the balance's on the polygon's own line. The balance's flow is taken at the
# polygon's outlet, as the published pick took it, so a scaled one is put back there; routed PCIC's
# is as published. data.frame(linear_feature_id, routed).
sfc_routed_default <- function(routed, balance, rule, far_low) {
  r0 <- routed[routed$month == 0L & !is.na(routed$q_m3s), ]
  b0 <- balance[balance$month == 0L & !is.na(balance$q_m3s), ]
  ids <- union(r0$linear_feature_id, b0$linear_feature_id)
  r <- sfc_at(rule, ids)
  q_r <- r0$q_m3s[match(ids, r0$linear_feature_id)]
  q_b <- b0$q_m3s[match(ids, b0$linear_feature_id)] / r$ratio
  low <- r$own & (q_r < far_low * q_b) %in% TRUE
  data.frame(linear_feature_id = ids, routed = !is.na(q_r) & !low)
}

# pick on every row of `part` against sfc_routed_default()'s `default`
sfc_check_pick <- function(part, default, source) {
  d <- default$routed[match(part$linear_feature_id, default$linear_feature_id)]
  want <- if (source == "pcic_routed") d else !d
  bad <- !(part$pick == want) %in% TRUE
  c(compared = nrow(part), differing = sum(bad), max_abs_diff = as.numeric(any(bad)))
}

# ---- two builds, row by row -------------------------------------------------------------------------
# One source's rows of the build before the rule against the build with it, in duckdb. `old` and
# `new` are SQL relations (a read_parquet() or a table), `rule` the name of a table holding
# sfc_rule()'s linear_feature_id, case and ratio, `time` the time column, `cols` the columns
# that must be identical on every row. A row listed twice in one build pairs twice, so the caller
# holds `rows` to both manifests. One row of counts, each but `rows`, `scaled` and `moved` a fault:
# `one_side`, a row in one build only; `other`, a row where a column of `cols` differs; `flow`, a
# balance flow in the case that is not the earlier one times the ratio (sfc_tol), or any other flow
# that is not the earlier one; `mark`, an area_source that is not the rule's.
# `scaled` counts the balance's rows in the case, `moved` every row whose flow changed, and
# `largest` is the largest relative distance of a scaled flow from the earlier one times the ratio.
sfc_compare <- function(duck, old, new, rule, source, time = "month",
                        cols = c("watershed_group_code", "runoff_mm", "coverage", "period", "pick")) {
  bal <- source == "wet_balance"
  differs <- paste(sprintf("o.%1$s IS DISTINCT FROM n.%1$s", cols), collapse = " OR ")
  sql <- sprintf("
    WITH j AS (
      SELECT o.linear_feature_id AS oid, n.linear_feature_id AS nid, %1$s AS other,
             o.q_m3s AS oq, n.q_m3s AS nq, n.area_source AS mark, (r.\"case\" AND %2$s) AS k,
             o.q_m3s * r.ratio AS want, r.linear_feature_id AS rid
      FROM %3$s o FULL JOIN %4$s n ON o.linear_feature_id = n.linear_feature_id AND o.%5$s = n.%5$s
      LEFT JOIN %6$s r ON r.linear_feature_id = coalesce(n.linear_feature_id, o.linear_feature_id)
    )
    SELECT count(*)::DOUBLE AS rows,
           count(*) FILTER (WHERE oid IS NULL OR nid IS NULL OR rid IS NULL)::DOUBLE AS one_side,
           count(*) FILTER (WHERE oid IS NOT NULL AND nid IS NOT NULL AND other)::DOUBLE AS other,
           count(*) FILTER (WHERE oid IS NOT NULL AND nid IS NOT NULL AND
             CASE WHEN k THEN NOT coalesce(abs(nq - want) <= %7$s * greatest(abs(nq), abs(want)), false)
                  ELSE nq IS DISTINCT FROM oq END)::DOUBLE AS flow,
           count(*) FILTER (WHERE nid IS NOT NULL AND
             mark IS DISTINCT FROM CASE WHEN k THEN 'mainflow_tree' ELSE 'polygon' END)::DOUBLE AS mark,
           count(*) FILTER (WHERE k)::DOUBLE AS scaled,
           count(*) FILTER (WHERE oid IS NOT NULL AND nid IS NOT NULL AND nq IS DISTINCT FROM oq)::DOUBLE AS moved,
           coalesce(max(CASE WHEN k AND want <> 0 THEN abs(nq - want) / abs(want) END), 0)::DOUBLE AS largest
    FROM j", differs, if (bal) "true" else "false", old, new, time, rule, format(sfc_tol, scientific = TRUE))
  cbind(data.frame(source = source), DBI::dbGetQuery(duck, sql))
}
sfc_faults <- c("one_side", "other", "flow", "mark")
