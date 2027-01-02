# What the segments off their watershed polygon's own line are, what enters them by the main-flow tree,
# and the estimates of their flow (#420), for scripts/side_channel_flow.R; tested by
# tests/testthat/test-side_channel_flow.R.
#
# Off its line: the lookup gives the segment a polygon that is another line's (routed_own_line_sql says
# which, scripts/pcic_routed_lib.R), so the balance there is the other line's flow.

# ---- the kinds --------------------------------------------------------------------------------------
# One kind per edge type (fwa_edge_type_codes). 1475, a line down a lake's arm, and 2300, a canal's
# secondary flow, are side channels here and keep their own rows in the tables.
scf_edge_kind <- c(
  `1100` = "side channel", `1150` = "side channel", `1300` = "side channel", `1350` = "side channel",
  `2300` = "side channel", `1475` = "side channel", `1400` = "connector", `1410` = "connector",
  `1450` = "waterbody connection", `1000` = "other", `1050` = "other", `1200` = "other"
)
scf_edge_name <- c(
  `1000` = "main flow, single line", `1050` = "main flow through wetland", `1100` = "secondary flow, single line",
  `1150` = "secondary flow through wetland", `1200` = "main flow, construction line",
  `1300` = "secondary flow, construction line", `1350` = "secondary flow, double-line river",
  `1400` = "inferred connection", `1410` = "network connector", `1450` = "connection in a waterbody",
  `1475` = "lake arm", `2300` = "canal, secondary flow"
)
scf_kinds <- c("side channel", "connector", "waterbody connection", "other")
scf_kind <- function(edge_type) {
  k <- unname(scf_edge_kind[as.character(edge_type)])
  if (anyNA(k)) {
    stop("no kind for edge type ", paste(sort(unique(edge_type[is.na(k)]), na.last = TRUE), collapse = ", "), call. = FALSE)
  }
  factor(k, scf_kinds)
}

# Secondary flow by edge type, as research/water_balance_method.md counted it at #57, and the four of
# them the backlog counted on the tree
scf_secondary <- c(1100, 1150, 1300, 1350, 2300)
scf_secondary_tree <- c(1100, 1150, 1300, 1350)

# Segments and km by edge type, whether the polygon is of the segment's own watershed code, and on the
# tree or not
scf_cells <- function(x) {
  stopifnot(!anyNA(x$same_code), !anyNA(x$on_tree), !anyNA(x$edge_type))
  x$n <- 1L
  x$km <- x$len / 1000
  out <- stats::aggregate(x[c("n", "km")], x[c("on_tree", "same_code", "edge_type")], sum)
  out <- out[order(out$edge_type, !out$same_code, !out$on_tree), c("edge_type", "same_code", "on_tree", "n", "km")]
  rownames(out) <- NULL
  out
}
scf_split_research <- function(cells) {
  second <- cells$edge_type %in% scf_secondary
  c(`side channels` = sum(cells$n[second]), `another code's watershed` = sum(cells$n[!second & !cells$same_code]),
    `waterbody connections` = sum(cells$n[!second & cells$same_code]))
}
scf_split_backlog <- function(cells) {
  cells <- cells[cells$on_tree, ]
  k <- ifelse(cells$edge_type %in% scf_secondary_tree, 1L,
              ifelse(cells$edge_type == 1450, 2L, ifelse(cells$edge_type == 1410, 3L, 4L)))
  c(`side channels` = sum(cells$n[k == 1L]), `waterbody connections` = sum(cells$n[k == 2L]),
    connectors = sum(cells$n[k == 3L]), others = sum(cells$n[k == 4L]))
}
scf_kind_totals <- function(cells) {
  k <- scf_kind(cells$edge_type)
  vapply(stats::setNames(scf_kinds, scf_kinds), function(i) sum(cells$n[k == i]), 0L)
}

# ---- the walk ---------------------------------------------------------------------------------------
# What enters each segment off its line by the main-flow tree. `tree`: id, dn (the segment below, NA at a
# mouth), line ("own", on its polygon's own line; "off"; "none", no lookup row) and local (the area the
# tree gives the segment itself). `values`: a matrix, a row a segment, read at the own-line ones only.
#
# Going up from a segment, the walk stops at the first own-line segment on each branch and takes its
# values; it passes through the rest and goes on. A missing value among those entering makes the sum
# missing. Where nothing enters, the sum is 0 and `streams` is 0, so that case can be told apart.
# One row per segment not on its own line: the values' sums, streams (own-line segments stopped at),
# direct (of those, draining straight into it), above (segments passed that drain straight into it) and
# passed (the area of every segment passed through, which is in no published flow that enters).
scf_walk <- function(tree, values) {
  stopifnot(is.matrix(values), nrow(values) == nrow(tree), !is.null(colnames(values)))
  if (anyNA(tree$id) || anyDuplicated(tree$id)) stop("a segment is in the tree twice, or has no id", call. = FALSE)
  if (!all(tree$line %in% c("own", "off", "none"))) stop("a segment's line must be own, off or none", call. = FALSE)
  own <- tree$line == "own"
  node <- which(!own)
  n <- length(node)
  below <- match(tree$dn, tree$id[node])  # the node each segment drains straight into, NA for none
  add <- function(m, rows, to) {
    if (!length(rows)) return(m)
    s <- rowsum(rows, to, reorder = TRUE)
    i <- as.integer(rownames(s))
    m[i, ] <- m[i, , drop = FALSE] + s
    m
  }
  k <- ncol(values)
  enters <- which(own & !is.na(below))
  m <- matrix(0, n, k + 2L)
  m <- add(m, cbind(values[enters, , drop = FALSE], 1, 0), below[enters])
  direct <- tabulate(below[enters], n)
  down <- below[node]
  above <- tabulate(down[!is.na(down)], n)
  # from the segments no other passed segment drains into, down: each is added to the one below it once
  # everything above it has been added to it
  left <- above
  local <- tree$local[node]
  now <- which(left == 0L)
  done <- 0L
  while (length(now)) {
    done <- done + length(now)
    go <- now[!is.na(down[now])]
    if (!length(go)) break
    rows <- m[go, , drop = FALSE]
    rows[, k + 2L] <- rows[, k + 2L] + local[go]
    m <- add(m, rows, down[go])
    t <- tabulate(down[go], n)
    left <- left - t
    now <- which(t > 0L & left == 0L)
  }
  if (done != n) stop("the segments off their line hold a loop", call. = FALSE)
  out <- data.frame(id = tree$id[node], m[, seq_len(k), drop = FALSE])
  names(out) <- c("id", colnames(values))
  out$streams <- m[, k + 1L]
  out$direct <- direct
  out$above <- above
  out$passed <- m[, k + 2L]
  out
}

# The walk's check: the tree's area at the segments it stopped at (`up`), the land passed through and the
# segment's own, less the tree's area at the segment. 0 everywhere, unless a stream was missed.
scf_area_gap <- function(walk, tree) {
  i <- match(walk$id, tree$id)
  walk$up + walk$passed + tree$local[i] - tree$up[i]
}

# only passed on: what drains into it is off its own line too, or has no lookup row
scf_enter_levels <- c("a stream", "only passed on", "nothing", "not on the tree")
scf_enters <- function(id, walk) {
  i <- match(id, walk$id)
  factor(ifelse(is.na(i), "not on the tree",
                ifelse(walk$direct[i] > 0, "a stream", ifelse(walk$above[i] > 0, "only passed on", "nothing"))),
         scf_enter_levels)
}

# ---- the estimates ----------------------------------------------------------------------------------
# A side channel's share of the two channels' flow by their widths, flow going as width to the power n:
# 1 at equal depth and speed, 2 where width grows as the square root of flow
scf_width_share <- function(w_side, w_main, n) {
  if (length(w_side) != length(w_main)) stop("the widths must be the same length", call. = FALSE)
  if (any(c(w_side, w_main) < 0, na.rm = TRUE)) stop("negative width", call. = FALSE)
  s <- as.numeric(w_side^n + w_main^n)
  out <- w_side^n / s
  out[!(s > 0)] <- NA
  out
}

# The same flow: within 1 % of `to`, or within 0.00001 m3/s, the decimals the tables are rounded to
scf_same <- function(q, to) abs(q - to) <= pmax(0.01 * to, 1e-5 * (1 + 1e-6))

# One flow against another, where both are known. Two zeros agree on nothing, so they are apart.
scf_against_levels <- c("within 1 %", "above", "below", "both zero", "not comparable")
scf_against <- function(q, to, ok = TRUE) {
  out <- ifelse(scf_same(q, to), "within 1 %", ifelse(q > to, "above", "below"))
  out[q %in% 0 & to %in% 0] <- "both zero"
  out[is.na(q) | is.na(to) | !(ok %in% TRUE)] <- "not comparable"
  factor(out, scf_against_levels)
}

# What a routed value is: `river` and `enters` are the same source's flow at the river's segment and
# entering by the tree, `streams` how many enter. First match, set last to first.
scf_classes <- c("the river's", "the entering water's", "both", "neither", "zero", "not comparable", "no routed value")
scf_class <- function(q, river, enters, streams) {
  if (length(unique(lengths(list(q, river, enters, streams)))) != 1L) {
    stop("the flows must be the same length", call. = FALSE)
  }
  r <- scf_same(q, river)
  e <- scf_same(q, enters)
  out <- ifelse(r, ifelse(e, "both", "the river's"), ifelse(e, "the entering water's", "neither"))
  out[is.na(river) | is.na(enters) | !(streams > 0) %in% TRUE] <- "not comparable"
  out[q %in% 0] <- "zero"
  out[is.na(q)] <- "no routed value"
  factor(out, scf_classes)
}

# Each row's estimates: how many there are, and the largest over the smallest where there are two. `of`
# names the estimate each column belongs to: one width gives a share at each exponent, and is one
scf_spread <- function(m, of = seq_len(ncol(m))) {
  stopifnot(length(of) == ncol(m))
  has <- vapply(unique(of), function(k) rowSums(!is.na(m[, of == k, drop = FALSE])) > 0, logical(nrow(m)))
  n <- as.integer(rowSums(matrix(has, nrow(m))))
  two <- n >= 2
  ratio <- rep(NA_real_, nrow(m))
  cols <- lapply(seq_len(ncol(m)), function(j) m[, j])
  hi <- do.call(pmax, c(cols, na.rm = TRUE))
  lo <- do.call(pmin, c(cols, na.rm = TRUE))
  ratio[two] <- hi[two] / lo[two]
  data.frame(n = n, ratio = ratio)
}

# ---- the gauges -------------------------------------------------------------------------------------
# A name that says part of a river, by whole words; a town or bay named so (Salmon Arm, Seymour Arm) is not
scf_name_match <- function(name) {
  name <- gsub("(SALMON|SEYMOUR) ARM", "", toupper(name))
  grepl("\\b(CHANNEL|ARM|BRANCH|SLOUGH|OVERFLOW|BACKWATER|OXBOW|ANABRANCH)\\b", name)
}

# One gauge's share of two gauges' flow, over the months complete at both. Each: year, month, q, full.
scf_gauge_share <- function(side, main) {
  p <- merge(side[side$full == 1 & !is.na(side$q), c("year", "month", "q")],
             main[main$full == 1 & !is.na(main$q), c("year", "month", "q")],
             by = c("year", "month"), suffixes = c("_side", "_main"))
  p <- p[order(p$year, p$month), ]
  rownames(p) <- NULL
  p$share <- p$q_side / (p$q_side + p$q_main)
  sums <- function(by) {
    if (!nrow(p)) return(data.frame(p[by], n = integer(), q_side = numeric(), q_main = numeric(), share = numeric()))
    s <- stats::aggregate(cbind(n = 1L, p[c("q_side", "q_main")]), p[by], sum)
    data.frame(s[by], n = as.integer(s$n), q_side = s$q_side / s$n, q_main = s$q_main / s$n,
               share = s$q_side / (s$q_side + s$q_main))
  }
  y <- sums("year")
  list(months = p, by_month = sums("month"), by_year = y[y$n == 12L, ])
}

# ---- the reads, one watershed group at a time ($1) ----------------------------------------------------
# Every segment off its line, with its place in the tree and the waterbody it sits in
scf_off_sql <- function(own_line) {
  sprintf("
  SELECT s.linear_feature_id::float8 AS id, s.watershed_group_code AS wsg, s.edge_type::float8 AS edge_type,
         s.blue_line_key::float8 AS blk, s.length_metre AS len, s.wscode_ltree = w.wscode_ltree AS same_code, a.linear_feature_id IS NOT NULL AS on_tree,
         CASE WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_rivers_poly p WHERE p.waterbody_key = s.waterbody_key) THEN 'river'
              WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_lakes_poly p WHERE p.waterbody_key = s.waterbody_key) THEN 'lake'
              WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_manmade_waterbodies_poly p WHERE p.waterbody_key = s.waterbody_key) THEN 'lake'
              WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_wetlands_poly p WHERE p.waterbody_key = s.waterbody_key) THEN 'wetland'
              WHEN s.waterbody_key IS NULL THEN 'none' ELSE 'other' END AS waterbody
  FROM whse_basemapping.fwa_stream_networks_sp s
  JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
  WHERE s.watershed_group_code = $1 AND NOT coalesce(%s, false)
  ORDER BY 1", own_line)
}
# What the walk reads of the whole tree, whichever groups are measured, since a stream can enter from
# another group: every segment not on its own line, and every one that drains straight into one
scf_tree_sql <- function(own_line) {
  sprintf("
  WITH o AS MATERIALIZED (
    SELECT a.linear_feature_id AS id, CASE WHEN l.watershed_feature_id IS NULL THEN 'none' ELSE 'off' END AS line
    FROM fwapg.mainflow_tree_area a JOIN whse_basemapping.fwa_stream_networks_sp s USING (linear_feature_id)
    LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
    WHERE NOT coalesce(%s, false)
  )
  SELECT a.linear_feature_id::float8 AS id, a.downstream_id::float8 AS dn, coalesce(o.line, 'own') AS line,
         coalesce(a.local_area_ha, 0) AS local, a.upstream_area_ha AS up
  FROM fwapg.mainflow_tree_area a
  LEFT JOIN o ON o.id = a.linear_feature_id LEFT JOIN o d ON d.id = a.downstream_id
  WHERE o.id IS NOT NULL OR d.id IS NOT NULL ORDER BY 1", own_line)
}
# An md5 of which segment each drains into, which scripts/segment_lut_area_lib.R's of the tree leaves out
scf_down_sql <- "
  SELECT md5(coalesce(string_agg(a.linear_feature_id || ':' || coalesce(a.downstream_id::text, '-'), ','
                                 ORDER BY a.linear_feature_id), '')) AS md5
  FROM whse_basemapping.fwa_stream_networks_sp s JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
  WHERE s.watershed_group_code = $1"
# An md5 of the lines a group's widths are measured on: its streams in a river polygon, and that
# polygon's banks in whichever group they are
scf_line_sql <- "
  WITH s AS (
    SELECT linear_feature_id AS id, edge_type, waterbody_key, geom FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = $1 AND waterbody_key IN (SELECT waterbody_key FROM whse_basemapping.fwa_rivers_poly)
  ), x AS (
    SELECT 's' AS k, id, edge_type, waterbody_key, geom FROM s
    UNION ALL
    SELECT 'b', b.linear_feature_id, b.edge_type, b.waterbody_key, b.geom FROM whse_basemapping.fwa_linear_boundaries_sp b
    WHERE b.waterbody_key IN (SELECT waterbody_key FROM s) AND b.edge_type IN (1800, 1825, 1900, 1850, 1875, 1950)
  )
  SELECT md5(coalesce(string_agg(concat_ws(':', k, id, edge_type, waterbody_key, md5(ST_AsBinary(geom))), ',' ORDER BY k, id), '')) AS md5
  FROM x"
# Segments with no lookup row, by edge type and whether on the tree
scf_none_sql <- "
  SELECT s.edge_type::float8 AS edge_type, a.linear_feature_id IS NOT NULL AS on_tree, count(*) AS n
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  LEFT JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
  WHERE s.watershed_group_code = $1 AND l.linear_feature_id IS NULL GROUP BY 1, 2 ORDER BY 1, 2"
# The river beside each side channel ($2, their ids): the nearest main-flow segment, single line or
# double-line river, on its own line with the same watershed code within 5 km; ties by id
scf_pair_m <- 5000
scf_pair_sql <- function(own_line) {
  sprintf("
  SELECT x.linear_feature_id::float8 AS id, r.river, r.river_edge, r.dist
  FROM whse_basemapping.fwa_stream_networks_sp x
  LEFT JOIN LATERAL (
    SELECT s.linear_feature_id::float8 AS river, s.edge_type::float8 AS river_edge, ST_Distance(s.geom, x.geom) AS dist
    FROM whse_basemapping.fwa_stream_networks_sp s
    JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
    WHERE s.edge_type IN (1000, 1250) AND s.wscode_ltree = x.wscode_ltree AND %s AND ST_DWithin(s.geom, x.geom, %d)
    ORDER BY s.geom <-> x.geom, s.linear_feature_id LIMIT 1
  ) r ON true
  WHERE x.watershed_group_code = $1 AND x.linear_feature_id = ANY($2::bigint[]) ORDER BY 1", own_line, scf_pair_m)
}
# Bank to bank at 5 points a segment, the mean: from each to the nearest right bank and the nearest left
# one of its own river polygon, an island's banks among them, as the atlas database measures its mapped
# widths at 30. Every main-flow segment of a double-line river in the group, and the side channels in
# $2; or, by scf_width_of_sql, the segments in $1 and no others.
scf_width_from <- function(which) sprintf("
  WITH pt AS (
    SELECT s.linear_feature_id AS id, s.waterbody_key, ST_LineInterpolatePoint(ST_Force2D(s.geom), f) AS geom
    FROM whse_basemapping.fwa_stream_networks_sp s CROSS JOIN unnest(ARRAY[0.1, 0.3, 0.5, 0.7, 0.9]::float8[]) f
    WHERE %s
  )
  SELECT pt.id::float8 AS id, avg(r.d + l.d) AS width
  FROM pt
  CROSS JOIN LATERAL (
    SELECT ST_Distance(b.geom, pt.geom) AS d FROM whse_basemapping.fwa_linear_boundaries_sp b
    WHERE b.waterbody_key = pt.waterbody_key AND b.edge_type IN (1800, 1825, 1900) ORDER BY b.geom <-> pt.geom LIMIT 1) r
  CROSS JOIN LATERAL (
    SELECT ST_Distance(b.geom, pt.geom) AS d FROM whse_basemapping.fwa_linear_boundaries_sp b
    WHERE b.waterbody_key = pt.waterbody_key AND b.edge_type IN (1850, 1875, 1950) ORDER BY b.geom <-> pt.geom LIMIT 1) l
  WHERE r.d < 4000 AND l.d < 4000
  GROUP BY 1 ORDER BY 1", which)
scf_width_sql <- scf_width_from("s.watershed_group_code = $1 AND (s.edge_type = 1250 OR s.linear_feature_id = ANY($2::bigint[]))")
scf_width_of_sql <- scf_width_from("s.linear_feature_id = ANY($1::bigint[])")
# The atlas database's mapped width of a group's main-flow segments
scf_atlas_sql <- "
  SELECT s.linear_feature_id::float8 AS id, c.channel_width::float8 AS atlas
  FROM whse_basemapping.fwa_stream_networks_sp s JOIN whse_basemapping.fwa_stream_networks_channel_width c USING (linear_feature_id)
  WHERE s.watershed_group_code = $1 AND s.edge_type = 1250 AND c.channel_width_source = 'FWA_RIVERS_POLY' ORDER BY 1"
