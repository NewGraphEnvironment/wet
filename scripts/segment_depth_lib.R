# The ground above each segment by the main-flow tree, and the balance's depth of runoff on it
# (#388), for scripts/segment_depth.R; tested by tests/testthat/test-segment_depth_lib.R. The caller
# loads the package and sources scripts/segment_depth_rule.R first.
#
# fwapg.mainflow_tree_area_polygons gives a polygon to one segment at most and says how much of it is
# shared out by length (mainflow_tree_area_shares). Each polygon is counted at the nearest segment
# measured (a node) at or below its own, and the nodes' sums are then passed down from node to node, so
# every segment in the case is measured and none is walked twice. Sums are added in polygon order
# within a group, then by group, then down the tree, so they do not turn on any row order.

# ---- the walk ---------------------------------------------------------------------------------------
# `tree`: id, dn (the segment below, NA at a mouth); `nodes`: the ids measured, in increasing order.
# at: for each row of `tree`, the node at or below it (an index into nodes, NA for none); below: for
# each node, the next node below it.
sd_nearest <- function(tree, nodes) {
  if (is.unsorted(nodes, strictly = TRUE)) stop("the segments measured must be in order, each once", call. = FALSE)
  n <- nrow(tree)
  at_node <- match(nodes, tree$id)
  if (anyNA(at_node)) stop(sum(is.na(at_node)), " segments measured are not in the main-flow tree", call. = FALSE)
  end <- n + 1L
  dn <- match(tree$dn, tree$id)
  if (any(is.na(dn) & !is.na(tree$dn))) stop("a segment flows into one the tree does not hold", call. = FALSE)
  dn[is.na(dn)] <- end
  dn <- c(dn, end)
  stop_at <- c(at_node, end)
  p <- dn
  p[stop_at] <- stop_at
  # each round doubles the distance jumped, so 40 rounds pass any river; more is a loop
  for (i in seq_len(40L)) {
    q <- p[p]
    if (identical(q, p)) break
    p <- q
  }
  if (!all(p %in% stop_at)) stop("the main-flow tree holds a loop", call. = FALSE)
  k <- rep(NA_integer_, end)
  k[at_node] <- seq_along(nodes)
  list(at = k[p[seq_len(n)]], below = k[p[dn[at_node]]])
}

# Every piece of ground above a node: node, wf, ha and the polygon's watershed group, in group, node and
# polygon order. `poly`: wf, id (its segment or NA), wsg, area_ha, shared_ha; `shares`: id, wf, share_ha.
sd_parts <- function(poly, shares, tree, at) {
  whole <- poly[!is.na(poly$id), ]
  g <- poly$wsg[match(shares$wf, poly$wf)]
  if (anyNA(g)) stop("a shared polygon is not in the polygon table", call. = FALSE)
  out <- data.frame(id = c(whole$id, shares$id), wf = as.numeric(c(whole$wf, shares$wf)),
                    ha = c(whole$area_ha - whole$shared_ha, shares$share_ha), wsg = c(whole$wsg, g))
  i <- match(out$id, tree$id)
  if (anyNA(i)) stop("a polygon is given to a segment the tree does not hold", call. = FALSE)
  out$node <- at[i]
  out <- out[!is.na(out$node), c("node", "wf", "ha", "wsg")]
  out <- out[order(out$wsg, out$node, out$wf, method = "radix"), ]
  rownames(out) <- NULL
  out
}

# One watershed group's sums by node: w (covered m2), a (m2), each of `cols` times w, and the in-BC
# share times a. `part`: that group's rows of sd_parts(); `values`: its sample.
# list(node, sums)
sd_group_sums <- function(part, values, cols) {
  lack <- setdiff(c("watershed_feature_id", "cover", "in_bc", cols), names(values))
  zone <- grepl("^zp?[0-9]+$", lack)
  if (any(!zone)) stop("the sample lacks ", paste(lack[!zone], collapse = ", "), call. = FALSE)
  for (k in lack) values[[k]] <- 0  # a zone absent from a group has share 0
  i <- match(part$wf, values$watershed_feature_id)
  if (anyNA(i)) stop(sum(is.na(i)), " polygons above a segment have no row in the sample", call. = FALSE)
  cover <- values$cover[i]
  cover[is.na(cover)] <- 0
  a <- part$ha * 1e4
  w <- a * cover
  x <- as.matrix(values[i, cols, drop = FALSE])
  dimnames(x) <- NULL
  if (anyNA(x[cover > 0, ])) stop("a covered polygon has no value", call. = FALSE)
  x[!(cover > 0), ] <- 0
  bc <- values$in_bc[i]
  bc[is.na(bc)] <- 0
  s <- rowsum(cbind(w, a, x * w, bc * a), part$node, reorder = TRUE)
  out <- list(node = as.integer(rownames(s)), sums = s)
  dimnames(out$sums) <- NULL
  out
}

# The groups' sums, added in the order given, as one matrix of `n` nodes
sd_gather <- function(parts, n) {
  out <- matrix(0, n, ncol(parts[[1]]$sums))
  for (p in parts) out[p$node, ] <- out[p$node, , drop = FALSE] + p$sums
  out
}

# Each node's own sums to its sums with everything above it: the furthest up first, each passed to the
# node below. `depth` counts segments to the mouth.
sd_down <- function(m, depth, below) {
  stopifnot(nrow(m) == length(depth), length(depth) == length(below))
  bad <- !is.na(below) & depth[below] >= depth
  if (any(bad)) stop("a segment is no further up than the one below it", call. = FALSE)
  has <- which(!is.na(below))
  lev <- split(has, depth[has])
  for (i in rev(lev[order(as.numeric(names(lev)))])) {
    s <- rowsum(m[i, , drop = FALSE], below[i], reorder = TRUE)
    j <- as.integer(rownames(s))
    m[j, ] <- m[j, , drop = FALSE] + s
  }
  m
}

# The sums as wet_upstream_means() gives them: each of `cols` over the covered ground, bc_fraction,
# coverage and upstream_area_m2
sd_means <- function(m, cols) {
  k <- length(cols)
  stopifnot(ncol(m) == k + 3L)
  x <- m[, 2L + seq_len(k), drop = FALSE] / m[, 1]
  x[!(m[, 1] > 0), ] <- NA
  out <- as.data.frame(x)
  names(out) <- cols
  out$bc_fraction <- m[, k + 3L] / m[, 2]
  out$coverage <- m[, 1] / m[, 2]
  out$upstream_area_m2 <- m[, 2]
  out
}

# The published side: one basin's polygons, their sample and the basin's irregular pairs, by watershed
# codes as scripts/wb_province.R sums them, kept at the polygons in `want`
sd_published_means <- function(ws, values, irregular, want, cols) {
  for (k in setdiff(cols, names(values))) {
    if (!grepl("^zp?[0-9]+$", k)) stop("the sample lacks ", k, call. = FALSE)
    values[[k]] <- 0
  }
  ws$in_bc <- values$in_bc[match(ws$watershed_feature_id, values$watershed_feature_id)]
  ws$in_bc[is.na(ws$in_bc)] <- 0
  up <- wet_upstream_means(ws, values[c("watershed_feature_id", cols, "cover")], irregular_pairs = irregular,
                           extra = "in_bc")
  names(up)[names(up) == "in_bc"] <- "bc_fraction"
  up <- up[up$watershed_feature_id %in% want, ]
  up <- up[order(up$watershed_feature_id), ]
  rownames(up) <- NULL
  attr(up, "irregular") <- NULL
  up
}

# The code of the functions named and of every sd_ object they reach, as text, for a cache's key
sd_code <- function(entry, env = environment(sd_code)) {
  seen <- character()
  todo <- entry
  while (length(todo)) {
    f <- get(todo[1], envir = env)
    seen <- c(seen, todo[1])
    if (is.function(f)) todo <- c(todo, intersect(codetools::findGlobals(f), ls(env, pattern = "^sd_")))
    todo <- setdiff(todo, seen)
  }
  seen <- sort(seen, method = "radix")
  unlist(lapply(seen, function(n) c(n, deparse(get(n, envir = env), control = c("keepNA", "keepInteger")))))
}

# ---- the reads --------------------------------------------------------------------------------------
# A group's published sample: the columns given that it holds, cover and the in-BC share
sd_sample_cols <- function(f) names(arrow::ParquetFileReader$create(f)$GetSchema())
sd_read_sample <- function(f, cols) {
  have <- sd_sample_cols(f)
  as.data.frame(arrow::read_parquet(f, col_select = tidyselect::all_of(
    intersect(c("watershed_feature_id", cols, "cover", "in_bc"), have)
  )))
}
# On a worker: one group's sums above the segments. `j`: part (its rows of sd_parts()) and file
sd_own_job <- function(j, cols) sd_group_sums(j$part, sd_read_sample(j$file, cols), cols)

# On a worker: one basin's means at the polygons in `want`, by codes. `pg` opens a connection, `smp`
# names each group's sample, `only` keeps to some groups (none for all). The areas are the tree's
# table's, which are the polygons' own (ST_Area).
sd_published_job <- function(basin, pg, smp, want, only, cols) {
  conn <- pg()
  on.exit(DBI::dbDisconnect(conn))
  ws <- DBI::dbGetQuery(conn, "
    SELECT w.watershed_feature_id, w.watershed_group_code, w.wscode_ltree::text AS wscode,
           w.localcode_ltree::text AS localcode, p.area_ha * 10000 AS area_m2
    FROM whse_basemapping.fwa_watersheds_poly w LEFT JOIN fwapg.mainflow_tree_area_polygons p USING (watershed_feature_id)
    WHERE w.wscode_ltree <@ $1::ltree AND w.localcode_ltree IS NOT NULL ORDER BY 1", params = list(basin))
  if (length(only)) ws <- ws[ws$watershed_group_code %in% only, ]
  if (!any(ws$watershed_feature_id %in% want)) return(NULL)
  if (anyNA(ws$area_m2)) stop("a polygon of basin ", basin, " has no area in the tree's table", call. = FALSE)
  irr <- wet_upstream_irregular(conn, basin)
  irr <- irr[irr$id_up %in% ws$watershed_feature_id, ]
  v <- lapply(smp[sort(unique(ws$watershed_group_code), method = "radix")], function(f) {
    x <- sd_read_sample(f, cols)
    x[setdiff(cols, names(x))] <- 0  # a zone absent from a group has share 0
    x[x$watershed_feature_id %in% ws$watershed_feature_id, c("watershed_feature_id", cols, "cover", "in_bc")]
  })
  sd_published_means(ws, do.call(rbind, unname(v)), irr, want, cols)
}

# The published balance at the polygons `wf`, every month, and both sources' annual rows on the
# segments `id`. `parts`: the monthly parts of the manifest.
sd_published_rows <- function(parts, wf, id) {
  d <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  on.exit(DBI::dbDisconnect(d, shutdown = TRUE))
  DBI::dbExecute(d, "INSTALL httpfs; LOAD httpfs; SET threads = 4")
  hrefs <- function(unit, source) {
    wet:::wet_sql_in(d, parts$href[parts$source == source & parts$dataset == paste0("discharge/fwa/v1/", unit, "_monthly")])
  }
  duckdb::duckdb_register(d, "want_wf", data.frame(id = as.integer(wf)))
  duckdb::duckdb_register(d, "want_id", data.frame(id = as.integer(id)))
  annual <- function(source) {
    DBI::dbGetQuery(d, sprintf("
      SELECT linear_feature_id AS id, runoff_mm, q_m3s, coverage, area_source, pick
      FROM read_parquet([%s], hive_partitioning = false)
      WHERE month = 0 AND linear_feature_id IN (SELECT id FROM want_id) ORDER BY 1", hrefs("segment", source)))
  }
  list(poly = DBI::dbGetQuery(d, sprintf("
         SELECT watershed_feature_id AS wf, month, runoff_mm, q_m3s, coverage, bc_fraction
         FROM read_parquet([%s], hive_partitioning = false)
         WHERE watershed_feature_id IN (SELECT id FROM want_wf) ORDER BY 1, 2", hrefs("watershed", "wet_balance"))),
       wet_balance = annual("wet_balance"), pcic_routed = annual("pcic_routed"))
}

# ---- the fit ----------------------------------------------------------------------------------------
# What the shipped fit reads of a sample, zones aside
sd_cols <- function(fits) {
  if (!identical(fits$share$method, "donor")) stop("the monthly shares are not the donor method's", call. = FALSE)
  unique(c("p_yr", wet:::wet_wb_aet_cols()[[fits$aet]], fits$share$static))
}

# Annual depth (mm) and monthly shares, as scripts/wb_output.R applies the fit
sd_fit <- function(up, fits) {
  up$raw <- wet:::wet_wb_raw(up, fits$aet)
  zc <- grep("^zp?[0-9]+$", names(up), value = TRUE)
  # a zone the fit never saw gets no adjustment
  drop <- setdiff(zc, c(paste0("z", fits$wb$coef$zone), paste0("zp", fits$wb$coef$zone)))
  ann <- if (fits$keep_adjust) wet_wb_adjust(fits$wb, up[setdiff(names(up), drop)]) else pmax(up$raw, 0)
  list(annual = ann, share = unname(wet_share_predict(fits$share, up)))
}

# Whether each row stands at a calibration gauge, by wet_donor_mean()'s own test: there the gauge's own
# shares and shape are published
sd_at_gauge <- function(fit, up) {
  x <- sweep(as.matrix(up[fit$static]), 2, fit$sd, "/")
  t_x <- t(fit$x)
  vapply(seq_len(nrow(x)), function(i) {
    if (anyNA(x[i, ])) return(FALSE)
    d <- sqrt(colSums((t_x - x[i, ])^2))
    min(d) <= 1e-9 * stats::median(d)
  }, NA)
}

# The share of a row's water that moves to another column, and of each month's that moves to another day
sd_shift <- function(a, b) rowSums(abs(a - b)) / 2
sd_day_shift <- function(a, b) {
  m <- wet:::wet_doy_month()
  vapply(1:12, function(k) sd_shift(a[, m == k, drop = FALSE], b[, m == k, drop = FALSE]), numeric(nrow(a))) |>
    matrix(nrow = nrow(a))
}

# ---- the tables -------------------------------------------------------------------------------------
# How the tree came by a segment's area, as scripts/segment_lut_area.R sorts the case. `given`: the
# polygons the tree gives the segments, not wholly shared out, as id, wf and own_code (the polygon
# carries the segment's own codes)
sd_froms <- c("only what flows in from above", "the lookup's polygon, moved up its line to it, and what flows in",
              "another polygon placed on it, and what flows in", "a polygon of its own codes, and what flows in",
              "a share of a polygon by length, an estimate")
sd_from <- function(id, lookup, has_share, given) {
  is_lookup <- given$wf == lookup[match(given$id, id)]
  k <- ifelse(has_share, 5L, ifelse(id %in% given$id[given$own_code], 4L,
                                    ifelse(id %in% given$id[is_lookup], 2L, ifelse(id %in% given$id, 3L, 1L))))
  factor(sd_froms[k], sd_froms)
}

sd_size <- function(km2) {
  cut(km2, c(0, 1, 10, 100, 1000, 10000, Inf), right = FALSE,
      labels = c("under 1 km2", "1 to 10", "10 to 100", "100 to 1,000", "1,000 to 10,000", "10,000 and over"))
}
# how far apart the two areas are, either way: the polygon's over the segment's, less one
sd_gap_band <- function(gap) {
  cut(abs(gap), c(-1, 0.01, 0.05, 0.10, 0.25, 0.50, 1, Inf),
      labels = c("within 1 %", "1 to 5 %", "5 to 10 %", "10 to 25 %", "25 to 50 %", "50 to 100 %", "over 100 %"))
}

sd_lines <- c(0.01, 0.05, 0.10, 0.20, 0.25, 0.50, 1)
sd_line_names <- sprintf("over_%g", 100 * sd_lines)
# One row: how many segments are past each line, either way, and the quartiles of the difference in
# percent and in mm. The quartiles are values seen, not between two, since a difference can be Inf.
sd_row <- function(d, mm, label) {
  stopifnot(length(d) == length(mm))
  q <- function(v) if (length(v)) unname(stats::quantile(v, c(.25, .5, .75), type = 1)) else rep(NA_real_, 3)
  n <- vapply(sd_lines, function(l) sum(sd_past(d, l)), 0L)
  data.frame(label = label, segments = length(d), as.list(stats::setNames(n, sd_line_names)),
             as.list(stats::setNames(100 * q(d), c("q25", "q50", "q75"))),
             as.list(stats::setNames(q(mm), c("mm25", "mm50", "mm75"))), check.names = FALSE)
}
sd_rows <- function(d, mm, by) {
  stopifnot(is.factor(by), !anyNA(by))
  do.call(rbind, lapply(levels(by)[levels(by) %in% by], function(k) sd_row(d[by == k], mm[by == k], k)))
}

# The accepted gauges on segments of the case, from data/checks/segment_lut_area.txt
sd_gauges <- function(lines) {
  one <- function(head, kind) {
    i <- grep(paste0("^", head, ": [0-9]+ of"), lines)
    if (length(i) != 1L) stop("the report names no ", head, call. = FALSE)
    n <- as.integer(sub("^.*: ([0-9]+) of.*", "\\1", lines[i]))
    x <- lines[i + seq_len(n)]
    m <- regmatches(x, regexec("^  ([0-9A-Z]+) +segment ([0-9]+) ", x))
    if (any(lengths(m) != 3L)) stop("a gauge's row does not read as one", call. = FALSE)
    data.frame(station = vapply(m, `[[`, "", 2L), id = as.numeric(vapply(m, `[[`, "", 3L)), kind = kind)
  }
  rbind(one("accepted calibration gauges of the water balance", "calibration"),
        one("accepted short-record test gauges", "short record"))
}
