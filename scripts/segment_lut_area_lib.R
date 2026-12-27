# The segments whose lookup polygon is measured further down their river (#364), and the area they
# take (#373), for scripts/segment_lut_area.R, which counts them, and scripts/segment_traits.R, which
# builds the catchment tree by the rule; tested by tests/testthat/test-segment_lut_area_lib.R.
#
# fwa_streams_watersheds_lut gives a segment the polygon carrying both its codes and, where none
# does, the polygon its midpoint lies in. A polygon that spans several local codes carries its
# lowest, so a segment partway up it reads the upstream area at the polygon's outlet, downstream
# of the segment. The case: a segment on its polygon's own line (routed_own_line_sql) whose
# polygon's local code is below its own.
#
# In the catchment tree's code list (trait_code_files), since that build applies sla_class() and
# sla_rule_area() and names its inputs by the md5s here: an edit to this file stales that tree.

# Where the polygon the lookup gives a segment is coded, first match (set last to first):
#   no polygon      no row in the lookup
#   off its line    another line's polygon (side channels, connectors); published as other_line
#   no local code   the segment or its polygon has none, so the two do not compare
#   same code       the polygon carries the segment's own local code
#   downstream      the polygon is coded below the segment: the case
#   upstream        the polygon is coded above it
sla_classes <- c("same code", "downstream", "upstream", "off its line", "no polygon", "no local code")

# `x` holds wf (the lookup's polygon or NA), own_line, sl and pl (the segment's and the polygon's
# local codes) and poly_lower (the polygon's code sorts below the segment's, by ltree).
sla_class <- function(x) {
  out <- ifelse(x$poly_lower, "downstream", "upstream")
  out[(x$sl == x$pl) %in% TRUE] <- "same code"
  out[is.na(x$sl) | is.na(x$pl)] <- "no local code"
  out[!x$own_line %in% TRUE] <- "off its line"
  out[is.na(x$wf)] <- "no polygon"
  stopifnot(!anyNA(out))
  out
}

# the area at the polygon's outlet over the tree's, less one: 0.05 reads 5 % high
sla_gap <- function(a_lut, a_tree) {
  if (anyNA(a_lut) || anyNA(a_tree) || any(a_lut <= 0) || any(a_tree <= 0)) {
    stop("both areas must be positive", call. = FALSE)
  }
  a_lut / a_tree - 1
}

sla_gaps <- c(0.01, 0.05, 0.10, 0.25, 0.50, 1)
sla_gap_names <- sprintf("over_%g", 100 * sla_gaps)

# one row: segments, km, and how many have a gap past each of sla_gaps, either way
sla_gap_table <- function(x, label) {
  n <- vapply(sla_gaps, function(g) sum(abs(x$gap) > g), 0L)
  data.frame(label = label, segments = nrow(x), km = sum(x$len) / 1000,
             as.list(stats::setNames(n, sla_gap_names)), check.names = FALSE)
}

# the atlas draws 1200 through a lake, wetland or reservoir, and 1250 through a double-line river
sla_kind <- function(edge_type) {
  out <- rep("other edge types", length(edge_type))
  out[edge_type %in% 1250] <- "double-line river (1250)"
  out[edge_type %in% 1200] <- "line through a lake or wetland (1200)"
  out[edge_type %in% 1000] <- "single line (1000)"
  out[edge_type %in% 1050] <- "wetland (1050)"
  out
}

# Places where area falls by more than sla_fall of the area below, going downstream from one
# segment to the next below it on its line (`blk`, by route measure `drm`, then id). Returns
# places, lines with any, and the count per line with any.
sla_fall <- 0.01
sla_falls <- function(blk, drm, id, area) {
  if (anyNA(area)) stop("every segment needs an area", call. = FALSE)
  o <- order(blk, drm, id)
  blk <- blk[o]
  area <- area[o]
  n <- length(area)
  same <- blk[-1] == blk[-n]
  fall <- same & area[-1] - area[-n] > sla_fall * area[-n]
  t <- table(blk[-1][fall])
  # `fall` is per pair of neighbours in the line's order, so two areas on the same segments compare place by place
  list(places = sum(fall), lines = length(t), by_line = stats::setNames(as.integer(t), names(t)), fall = fall)
}

# the area under the rule the owner chose (decision 2, 2026-12-22): the main-flow tree's in the
# case, the polygon's elsewhere, each as given (km2, or log10 of it in the catchment tree)
sla_rule_area <- function(class, a_lut, a_tree) ifelse(class == "downstream", a_tree, a_lut)

# The balance's flow with the area changed and its depth of runoff kept, and the default source
# before and after (wet_source_pick()). Every segment in the case is on its own line.
sla_picks <- function(q_routed, q_balance, a_lut, a_tree, far_low) {
  q <- q_balance * a_tree / a_lut
  data.frame(q_balance_tree = q, now = wet_source_pick(q_routed, q_balance, far_low),
             then = wet_source_pick(q_routed, q, far_low))
}

# ---- what names the main-flow tree and the lookup -------------------------------------------------
# fwapg records no commit for the main-flow tree, and the lookup's row count does not change when a
# segment is given another polygon, so a report or a receipt names each by an md5 of what is read of
# it: one md5 per watershed group ($1), rolled up by sla_md5_all() over the groups that hold a
# segment (sla_groups_sql).
sla_groups_sql <- "
  SELECT watershed_group_code AS wsg, count(*) AS n FROM whse_basemapping.fwa_stream_networks_sp
  GROUP BY 1 ORDER BY 2 DESC, 1"
# the tree: every segment's source and areas, every polygon given to it
sla_tree_sql <- "
  WITH t AS (
    SELECT s.linear_feature_id AS id, t.source, t.upstream_area_ha, a.local_area_ha, a.shared_area_ha
    FROM whse_basemapping.fwa_stream_networks_sp s
    LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t USING (linear_feature_id)
    LEFT JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
    WHERE s.watershed_group_code = $1
  )
  SELECT md5(coalesce((SELECT string_agg(md5(t::text), '' ORDER BY id) FROM t), '') || '|' ||
             coalesce((SELECT string_agg(md5(concat_ws('|', p.watershed_feature_id, p.linear_feature_id,
                                                       p.area_ha, p.shared_ha)), '' ORDER BY p.watershed_feature_id)
                       FROM fwapg.mainflow_tree_area_polygons p JOIN t ON t.id = p.linear_feature_id), '')) AS md5"
# the lookup: every segment with the polygon it is given, or '-' for none
sla_lut_sql <- "
  SELECT md5(string_agg(s.linear_feature_id || ':' || coalesce(l.watershed_feature_id::text, '-'), ','
                        ORDER BY s.linear_feature_id, l.watershed_feature_id)) AS md5
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  WHERE s.watershed_group_code = $1"

sla_md5_all <- function(groups, md5) {
  if (anyNA(groups) || anyDuplicated(groups)) stop("a watershed group is missing or listed twice", call. = FALSE)
  if (length(md5) != length(groups) || anyNA(md5)) stop("every group needs its md5", call. = FALSE)
  wet_md5_text(sort(paste(groups, md5), method = "radix"))
}
