# The shared core of scripts/segment_traits.R (#249, move 32): the whole-station temperature
# baseline's eight catchment traits for every Freshwater Atlas segment, computed by the station
# recipe (scripts/temp_baseline_traits.R) at the fundamental watershed fwa_streams_watersheds_lut
# gives the segment, with the point a prediction is made at. One trait leaves the recipe on some
# segments (#373): where the segment is on that polygon's own line and the polygon is coded further
# down the river, log_area is the main-flow tree's area at the segment, and area_source says so. Source it after
# scripts/temp_baseline_lib.R (tb_take()); trait_rows() also needs scripts/segment_lut_area_lib.R
# (the rule: sla_class(), sla_rule_area()), which the build sources and this file does not, because
# it is sourced alone elsewhere. The functions that call wet's internals need the package loaded
# when they run. Nothing at its top level touches a database or a file. Tested by
# tests/testthat/test-segment_traits_lib.R.
#
# Shared with the air tree (#296): scripts/air_publish.R sources this file for trait_point_pipeline
# alone (without temp_baseline_lib.R), so the air tree's segment_cell points are the catchment
# tree's. The file is in both trait_code_files and air_code_files: an edit to it, a comment
# included, stales both built trees, and each tree's next republish reruns its own BUILD first.

# The tree, its one dataset and the Hive keys of its parts (decision 1 at #270's plan gate).
trait_bucket <- "fresh-bc"
trait_id <- "catchment/fwa/v1"
trait_unit <- "segment_traits"
trait_dataset <- paste(trait_id, trait_unit, sep = "/")
trait_url <- sprintf("https://%s.s3.us-west-2.amazonaws.com/%s/manifest.json", trait_bucket, trait_id)
trait_scenario <- "historical"
trait_forcing <- "ERA5-Land"
trait_source <- "wet_upstream"
trait_point <- "midpoint along the line, half its length in BC Albers, to WGS 84 degrees by EPSG:1188 (no shift)"
# The datum step from BC Albers to degrees, pinned: left to PROJ, PostGIS applies the US
# Washington-Oregon HARN grid (when the database image ships it) to points whose area meets that
# grid's, and sf, without the grid, does not. EPSG:1188 (NAD83 to WGS 84 (1), no shift) is what
# both choose elsewhere. On the air tree's province build the grid moved 92,881 of 4,907,441
# segments (1.9 %), none north of 49.4637 N, by up to 2.481e-5 degrees (2.27 m), as
# data/checks/air_point_compare_2025.txt records.
# The air build reads this constant too (scripts/air_publish.R sources this file for it, #296), so
# a segment has one point in both trees: an edit to it, or to anything else in this file, stales
# both trees (the file is in trait_code_files and in air_code_files).
# scripts/segment_point_trees.R compares the two published trees' points.
trait_point_pipeline <- paste("+proj=pipeline +step +inv +proj=aea +lat_0=45 +lon_0=-126 +lat_1=50 +lat_2=58.5",
                              "+x_0=1000000 +y_0=0 +ellps=GRS80 +step +proj=unitconvert +xy_in=rad +xy_out=deg")

# The traits, under the frame's names and in its order (tb_traits), and the published columns.
trait_names <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max", "log_area", "glacier", "lake_cover")
trait_means <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max")
trait_cols <- c("linear_feature_id", "watershed_group_code", "watershed_feature_id", "trait_status", "point_x",
                "point_y", append(trait_names, "area_source", after = match("log_area", trait_names)),
                "bc_fraction", "coverage")

# Where a row's log_area comes from (decision 1 at #378's plan gate), NA on no_watershed:
#   polygon        the upstream area at the outlet of watershed_feature_id
#   mainflow_tree  the main-flow tree's at the segment, where it is on that polygon's own line and
#                  the polygon is coded further down the river (sla_class() "downstream")
trait_area_sources <- c("polygon", "mainflow_tree")
# The frame's kept stations on such a segment: the frame holds the polygon's area there and the
# tree the segment's, all within 0.2 %. The baseline stands as it is (the owner, 2026-12-22).
trait_area_gauges <- c("08JB002", "08LE020", "08LF033", "08NE039", "08NL050")

# A segment's status, by the first rule it meets (decision 2 at #270's plan gate):
#   no_watershed  no row in fwa_streams_watersheds_lut: no polygon, every trait null
#   other_line    the lookup's polygon is another line's (scripts/pcic_routed_lib.R's own-line
#                 rule: side channels, connectors in another stream's polygon); its traits kept
#   partial       under trait_min_frac of the basin inside BC or on the water balance's analysis
#                 mask (the frame's bar); the five means are NA where coverage is 0
#   no_value      a trait is not finite
#   own           the segment reads its own polygon, at least trait_min_frac of the basin inside
#                 BC and on the mask, every trait finite
trait_statuses <- c("no_watershed", "other_line", "partial", "no_value", "own")
trait_min_frac <- 0.95

# The tolerances the frame check holds the published traits to (declared once, here):
#   mean      the five upstream means, read from the same province run: identical
#   log_area  log10 of the same area: within 1e-12 of the larger magnitude, or 1e-12 near zero
#             (another machine's log10() may differ in the last bit)
#   cover     glacier and lake cover, summed in another order: equal when both are zero, else
#             within a relative 1e-9
trait_tol <- c(log_area = 1e-12, cover = 1e-9)
trait_kind <- c(stats::setNames(rep("mean", 5), trait_means), log_area = "log_area", glacier = "cover",
                lake_cover = "cover")
trait_equal <- function(a, b, kind) {
  kind <- match.arg(kind, c("mean", "log_area", "cover"))
  both_na <- is.na(a) & is.na(b)
  # an infinite value is within any relative bar of anything, so past equality both must be finite
  fin <- is.finite(a) & is.finite(b)
  ok <- switch(kind,
    mean = !is.na(a) & !is.na(b) & a == b,
    log_area = (a == b) %in% TRUE | (fin & abs(a - b) <= trait_tol[["log_area"]] * pmax(1, abs(a), abs(b))),
    cover = fin & ((a == 0 & b == 0) | abs(a - b) <= trait_tol[["cover"]] * pmax(abs(a), abs(b)))
  )
  both_na | ok
}
trait_diff <- function(a, b, kind) {
  d <- abs(a - b)
  if (kind != "mean") d <- d / pmax(if (kind == "log_area") 1 else 0, abs(a), abs(b))
  d[is.na(d) | !is.finite(d)] <- 0
  d
}

# The pairwise check's sample in each basin: this many polygons at this seed, plus up to this
# many of the polygons with an irregular polygon upstream other than themselves.
trait_pair_n <- 200L
trait_pair_seed <- 249L

# ---- the traits of every polygon of one basin ---------------------------------------------------
# `up` one basin's file of the province run (data/wb/<key>/upstream/<CODE>.rds: the polygon's
# id, codes and area, its upstream means, bc_fraction, coverage, upstream_area_m2); `gl` and `lk`
# the glacier and lake caches (watershed_feature_id, wscode, localcode, glacier_m2 or lake_m2);
# `pairs` wet_upstream_irregular() for the basin. Cover is the cache's area summed over the
# FWA_Upstream set of each polygon (wet_upstream_sums(), the province run's accumulation), over
# the province run's upstream area; log_area is the frame's formula. Cache rows count as the
# frame counts them: positive area and both codes present. Returns one row per polygon, in
# `up`'s order.
trait_ws <- function(up, gl, lk, pairs) {
  need <- c("watershed_feature_id", "wscode", "localcode", "upstream_area_m2", trait_means, "bc_fraction",
            "coverage")
  miss <- setdiff(need, names(up))
  if (length(miss)) stop("the upstream file is missing ", paste(miss, collapse = ", "), call. = FALSE)
  if (anyDuplicated(up$watershed_feature_id)) stop("polygon ids must be unique in a basin", call. = FALSE)
  area_of <- function(w, col) {
    w <- w[w[[col]] > 0 & !is.na(w$wscode) & !is.na(w$localcode), ]
    i <- match(w$watershed_feature_id, up$watershed_feature_id)
    j <- !is.na(i)
    if (any(w$wscode[j] != up$wscode[i[j]] | w$localcode[j] != up$localcode[i[j]])) {
      stop("a ", col, " cache row's codes are not its polygon's in the upstream file: another FWA build?",
           call. = FALSE)
    }
    a <- numeric(nrow(up))
    a[i[j]] <- w[[col]][j]
    a
  }
  ws <- data.frame(watershed_feature_id = up$watershed_feature_id, wscode = up$wscode, localcode = up$localcode,
                   glacier_m2 = area_of(gl, "glacier_m2"), lake_m2 = area_of(lk, "lake_m2"))
  s <- wet_upstream_sums(ws, c("glacier_m2", "lake_m2"), irregular_pairs = pairs)
  stopifnot(identical(s$watershed_feature_id, up$watershed_feature_id))
  out <- up[c("watershed_feature_id", "wscode", "localcode", "upstream_area_m2", trait_means)]
  out$log_area <- log10(up$upstream_area_m2 / 1e6)
  out$glacier <- s$glacier_m2 / up$upstream_area_m2
  out$lake_cover <- s$lake_m2 / up$upstream_area_m2
  out$bc_fraction <- up$bc_fraction
  out$coverage <- up$coverage
  rownames(out) <- NULL
  out
}

# scripts/pcic_routed_lib.R's own-line rule (routed_own_line_sql) in R, for the check that
# recomputes it: the segment's blue line is its watershed key and its code is the polygon's.
trait_own_line <- function(blue_line_key, watershed_key, wscode, poly_wscode) {
  ifelse(is.na(poly_wscode), NA, blue_line_key == watershed_key & wscode == poly_wscode)
}

# Each row's status by the first rule it meets. `x` holds watershed_feature_id, own_line,
# bc_fraction, coverage and the eight traits; an NA share is never read as inside.
trait_status <- function(x) {
  inside <- !is.na(x$bc_fraction) & x$bc_fraction >= trait_min_frac &
    !is.na(x$coverage) & x$coverage >= trait_min_frac
  finite <- rowSums(!is.finite(as.matrix(x[trait_names]))) == 0
  out <- ifelse(is.na(x$watershed_feature_id), "no_watershed",
         ifelse(!x$own_line, "other_line",
         ifelse(!inside, "partial",
         ifelse(!finite, "no_value", "own"))))
  stopifnot(!anyNA(out))
  out
}

# One watershed group's rows: `seg` (linear_feature_id, watershed_group_code, watershed_feature_id
# from the lookup or NA, own_line, point_x, point_y; and for the area rule sl and pl, the segment's
# and the polygon's local codes, poly_lower, the polygon's sorts below the segment's, and a_tree,
# the main-flow tree's area in km2 or NA), `poly` the trait_ws() rows of every basin.
# A segment whose polygon is in no basin is refused: the run read is not the whole province. So is
# one that needs the tree's area where the tree has none above zero.
trait_rows <- function(seg, poly) {
  i <- match(seg$watershed_feature_id, poly$watershed_feature_id)
  lost <- !is.na(seg$watershed_feature_id) & is.na(i)
  if (any(lost)) {
    stop(sum(lost), " segments read a polygon in no basin of the province run (e.g. ",
         seg$watershed_feature_id[lost][1], "): a reduced bundle?", call. = FALSE)
  }
  x <- data.frame(linear_feature_id = seg$linear_feature_id, watershed_group_code = seg$watershed_group_code,
                  watershed_feature_id = seg$watershed_feature_id, trait_status = NA_character_,
                  point_x = seg$point_x, point_y = seg$point_y, stringsAsFactors = FALSE)
  for (k in c(trait_names, "bc_fraction", "coverage")) x[[k]] <- poly[[k]][i]
  x$own_line <- seg$own_line
  class <- sla_class(data.frame(wf = seg$watershed_feature_id, seg[c("own_line", "sl", "pl", "poly_lower")]))
  case <- class == "downstream"
  bad <- case & !(is.finite(seg$a_tree) & seg$a_tree > 0)
  if (any(bad)) {
    stop(sum(bad), " segments measured further down their river have no area above zero in the main-flow tree (e.g. ",
         seg$linear_feature_id[bad][1], ")", call. = FALSE)
  }
  log_tree <- rep(NA_real_, nrow(x))
  log_tree[case] <- log10(seg$a_tree[case])
  x$log_area <- sla_rule_area(class, x$log_area, log_tree)
  x$area_source <- ifelse(is.na(seg$watershed_feature_id), NA_character_, ifelse(case, "mainflow_tree", "polygon"))
  x$trait_status <- trait_status(x)
  x <- x[order(x$linear_feature_id, method = "radix"), trait_cols]
  rownames(x) <- NULL
  x
}

# ---- definitions taken from the scripts that own them ---------------------------------------------
# The glacier query, its table check and cache key from scripts/wb_small_basin.R, the lake
# query's from scripts/temp_baseline_traits.R, and the own-line rule from
# scripts/pcic_routed_lib.R, each evaluated by tb_take() (not copied).
trait_taken <- list(
  "wb_small_basin.R" = c("q_glacier", "gl_table", "gl_key", "f_gl"),
  "temp_baseline_traits.R" = c("q_lake", "lk_table", "lk_key", "f_lk"),
  "pcic_routed_lib.R" = "routed_own_line_sql"
)

# The cache paths and keys, with conn and their directories preset under `root` (the data
# root), and the own-line rule. Runs the two table-check queries; never the intersections.
trait_caches <- function(conn, root, scripts = "scripts") {
  e <- new.env()
  e$conn <- conn
  e$gl_dir <- file.path(root, "wb_small_basin")
  e$out_dir <- file.path(root, "temp_baseline")
  for (f in names(trait_taken)) tb_take(file.path(scripts, f), trait_taken[[f]], e)
  e
}

# The one complete province run under `wb_root` (<data root>/wb), as wb_key_dir() finds it
# under data/wb.
trait_run_dir <- function(wb_root) {
  keys <- list.dirs(wb_root, recursive = FALSE, full.names = TRUE)
  keys <- keys[file.exists(file.path(keys, "upstream", "_complete"))]
  if (length(keys) != 1L) {
    stop("expected one complete province run under ", wb_root, ", found ", length(keys), call. = FALSE)
  }
  keys
}

# The files whose change since the build's commit stales the catchment tree: what the build and its
# checks run, the scripts tb_take() reads from, the receipt declaration, and the tracked frame
# report tb_frame_read() takes the frame's key from (tb_frame_report). This file is also in the air
# tree's list (air_code_files), which holds its own files and this one: a change here stales both.
# tests/testthat/test-segment_traits_lib.R derives the same list from the calls the scripts
# make, so a new dependency fails that test rather than passing the upload's guard.
trait_code_files <- c(
  "scripts/segment_traits.R", "scripts/segment_traits_lib.R", "scripts/temp_baseline_lib.R",
  "scripts/wb_small_basin.R", "scripts/temp_baseline_traits.R", "scripts/pcic_routed_lib.R",
  "scripts/segment_lut_area_lib.R", "R/wet_source_pick.R",  # the area rule, and what its file calls
  "R/wet_catalog.R", "R/wet_climr_normals.R", "R/wet_cv_folds.R", "R/wet_db_load.R", "R/wet_segment_monthly.R",
  "R/wet_segment_traits.R", "R/wet_upstream_sums.R", "R/wet_ws_fetch.R",
  "R/wet_donor_mean.R", "R/wet_temp_fill.R",  # called by scripts/temp_baseline_lib.R, which the build sources whole
  "inst/receipt/catchment_fwa_v1.yaml", "data/checks/temp_baseline_frame.txt"
)

# ---- the checks: each returns compared, differing, the largest difference ------------------------
trait_check_line <- function(name, x) {
  sprintf("%s: compared %d, differing %d, largest difference %s -> %s", name, x$compared, x$differing,
          if (is.null(x$largest) || is.na(x$largest)) "-" else format(signif(x$largest, 6)),
          if (x$differing == 0L) "pass" else "FAIL")
}

# The point check's tolerance, in degrees, in either coordinate (the air build's air_point_tol is
# its own and left alone; both are 1e-7).
trait_point_tol <- 1e-7

# Each sampled segment's stored point against its point made again apart from the build: `stored`
# and `recomputed` data.frame(linear_feature_id, point_x, point_y), matched by id. Compared is the
# number of stored ids; one missing from `recomputed`, or more than trait_point_tol degrees off in
# either coordinate (NA included), differs once. Returns compared, differing and the largest
# difference (NA when no difference is a number).
trait_check_points <- function(stored, recomputed) {
  i <- match(stored$linear_feature_id, recomputed$linear_feature_id)
  d <- pmax(abs(recomputed$point_x[i] - stored$point_x), abs(recomputed$point_y[i] - stored$point_y))
  list(compared = nrow(stored), differing = sum(is.na(d) | d > trait_point_tol),
       largest = if (all(is.na(d))) NA_real_ else max(d, na.rm = TRUE))
}

# The area rule restated apart from sla_class() and sla_rule_area(): each segment's log_area and
# area_source as they must be. `apart` holds linear_feature_id, lut_watershed_feature_id,
# blue_line_key, watershed_key, wscode, code_below (the polygon's local code sorts below the
# segment's as C-order text, compared in the check's own query) and tree_ha; `codes` the polygons'
# watershed_feature_id, wscode and upstream_area_m2 from the province run's files. `case`: on the
# polygon's own line and coded above it. log_tree is the tree's area on every segment that has one.
trait_area_want <- function(apart, codes) {
  j <- match(apart$lut_watershed_feature_id, codes$watershed_feature_id)
  own <- trait_own_line(apart$blue_line_key, apart$watershed_key, apart$wscode, codes$wscode[j])
  case <- own %in% TRUE & apart$code_below %in% TRUE
  log_tree <- suppressWarnings(log10(apart$tree_ha / 100))
  log_area <- log10(codes$upstream_area_m2[j] / 1e6)
  log_area[case] <- log_tree[case]
  source <- rep("polygon", nrow(apart))
  source[case] <- "mainflow_tree"
  source[is.na(apart$lut_watershed_feature_id)] <- NA
  data.frame(linear_feature_id = apart$linear_feature_id, case = case, log_area = log_area, area_source = source,
             log_tree = log_tree)
}

# Every row's log_area (at trait_tol) and area_source against `want` (trait_area_want()). A row
# differs once, whether by one or both; a segment with no row, a row with no segment and a segment
# in the case the tree has no area for differ too.
trait_check_area <- function(rows, want) {
  i <- match(want$linear_feature_id, rows$linear_feature_id)
  have <- !is.na(i)
  w <- want[have, ]
  a <- rows$log_area[i[have]]
  s <- rows$area_source[i[have]]
  same_source <- (is.na(s) & is.na(w$area_source)) | (s == w$area_source) %in% TRUE
  bad <- !trait_equal(w$log_area, a, "log_area") | !same_source | (w$case & !is.finite(w$log_area))
  extra <- sum(!rows$linear_feature_id %in% want$linear_feature_id)
  list(compared = nrow(want), differing = sum(bad) + sum(!have) + extra,
       largest = if (length(a)) max(trait_diff(w$log_area, a, "log_area")) else 0)
}

# One set of traits per polygon over the segments that read it, each row held to the first of its
# polygon. log_area is left out on the rows that carry the tree's (area_source) and held on the
# rest. Counts polygons.
trait_check_shared <- function(rows) {
  differs <- function(x, cols) {
    f <- match(x$watershed_feature_id, x$watershed_feature_id)
    bad <- rep(FALSE, nrow(x))
    for (k in cols) {
      a <- x[[k]]
      b <- a[f]
      bad <- bad | !((is.na(a) & is.na(b)) | (a == b) %in% TRUE)
    }
    x$watershed_feature_id[bad]
  }
  x <- rows[!is.na(rows$watershed_feature_id), ]
  ids <- unique(c(differs(x, setdiff(trait_names, "log_area")),
                  differs(x[!x$area_source %in% "mainflow_tree", ], "log_area")))
  list(compared = length(unique(x$watershed_feature_id)), differing = length(ids))
}

# The frame's kept stations (station_number, linear_feature_id, watershed_feature_id, the eight
# traits) against the published rows: the polygon, every trait at trait_tol, and the published
# area_source, which must read mainflow_tree at the listed `gauges` and polygon at the rest, as the
# area rule's case (`want`, trait_area_want()) must say too.
# At those gauges log_area is held to the main-flow tree's area in place of the frame's. A station
# with no row differs in every field, and a listed gauge that is no kept station differs once.
trait_check_frame <- function(stations, rows, want, gauges = trait_area_gauges) {
  i <- match(stations$linear_feature_id, rows$linear_feature_id)
  w <- match(stations$linear_feature_id, want$linear_feature_id)
  listed <- stations$station_number %in% gauges
  stations$log_area[listed] <- want$log_tree[w[listed]]
  n_f <- 2L + length(trait_names)
  bad <- sum(!gauges %in% stations$station_number)
  largest <- 0
  for (s in seq_len(nrow(stations))) {
    if (is.na(i[s])) {
      bad <- bad + n_f
      next
    }
    bad <- bad + as.integer(!identical(as.numeric(rows$watershed_feature_id[i[s]]),
                                       as.numeric(stations$watershed_feature_id[s]))) +
      as.integer(!identical(want$case[w[s]], listed[s]) ||
                   !identical(as.character(rows$area_source[i[s]]), if (listed[s]) "mainflow_tree" else "polygon"))
    for (k in trait_names) {
      a <- stations[[k]][s]
      b <- rows[[k]][i[s]]
      bad <- bad + as.integer(!trait_equal(a, b, trait_kind[[k]]))
      largest <- max(largest, trait_diff(a, b, trait_kind[[k]]))
    }
  }
  list(compared = nrow(stations) * n_f, differing = bad, largest = largest)
}

# Glacier and lake cover at a seeded sample of polygons, and at polygons with an irregular
# polygon upstream other than themselves, by the stations' pairwise sum
# (wet:::wet_fwa_upstream() over the cache rows, scripts/temp_baseline_traits.R's cover())
# over the province run's upstream area. `x` holds watershed_feature_id, wscode, localcode,
# upstream_area_m2, glacier and lake_cover; `pairs` the basin's wet_upstream_irregular().
trait_check_pairwise <- function(x, gl, lk, pairs, n = trait_pair_n, seed = trait_pair_seed) {
  ids <- sort(unique(x$watershed_feature_id))
  irr <- sort(unique(pairs$watershed_feature_id[pairs$watershed_feature_id != pairs$id_up]))
  irr <- intersect(irr, ids)
  pick <- withr::with_seed(seed, {
    a <- if (length(ids) > n) ids[sort(sample.int(length(ids), n))] else ids
    b <- if (length(irr) > n) irr[sort(sample.int(length(irr), n))] else irr
    sort(unique(c(a, b)))
  })
  x <- x[match(pick, x$watershed_feature_id), ]
  prep <- function(w, col) w[w[[col]] > 0 & !is.na(w$wscode) & !is.na(w$localcode), ]
  gl <- prep(gl, "glacier_m2")
  lk <- prep(lk, "lake_m2")
  bad <- 0L
  largest <- 0
  for (r in seq_len(nrow(x))) {
    for (k in c("glacier", "lake_cover")) {
      w <- if (k == "glacier") gl else lk
      col <- if (k == "glacier") "glacier_m2" else "lake_m2"
      ref <- sum(w[[col]][wet:::wet_fwa_upstream(x$wscode[r], x$localcode[r], w$wscode, w$localcode)]) /
        x$upstream_area_m2[r]
      bad <- bad + as.integer(!trait_equal(ref, x[[k]][r], "cover"))
      largest <- max(largest, trait_diff(ref, x[[k]][r], "cover"))
    }
  }
  list(compared = 2L * nrow(x), differing = bad, largest = largest, ids = pick)
}

# Every row's status recomputed, by the rule stated again here, from columns fetched apart from
# the build's query: `apart`
# (linear_feature_id, watershed_group_code, lut_watershed_feature_id, blue_line_key, watershed_key,
# wscode: the segment's), `codes` (watershed_feature_id, wscode, bc_fraction, coverage: the polygon's, from
# the upstream files). The rule's traits (for no_value) are the published ones.
# A row differs if its polygon is not the lookup's or its status is not the rule's; a segment
# with no row, or a row with no segment, differs too.
trait_check_status <- function(rows, apart, codes) {
  i <- match(apart$linear_feature_id, rows$linear_feature_id)
  have <- !is.na(i)
  r <- rows[i[have], ]
  a <- apart[have, ]
  same_ws <- (is.na(r$watershed_feature_id) & is.na(a$lut_watershed_feature_id)) |
    (!is.na(r$watershed_feature_id) & !is.na(a$lut_watershed_feature_id) &
       r$watershed_feature_id == a$lut_watershed_feature_id)
  stopifnot(all(c("watershed_feature_id", "wscode", "bc_fraction", "coverage") %in% names(codes)),
            "watershed_group_code" %in% names(apart))
  j <- match(a$lut_watershed_feature_id, codes$watershed_feature_id)
  own <- trait_own_line(a$blue_line_key, a$watershed_key, a$wscode, codes$wscode[j])
  # the shares from the upstream files, not the parts: a row differs if it stores others
  bcf <- codes$bc_fraction[j]
  cov <- codes$coverage[j]
  same <- function(x, y) (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)
  # the rule restated apart from trait_status(), lowest precedence first, with its bar written out
  # (decision 2 at #270's plan gate), so a fault in the rule the build applied shows here
  want <- rep("own", nrow(r))
  want[Reduce(`|`, lapply(trait_names, function(k) !is.finite(r[[k]])))] <- "no_value"
  short <- function(v) is.na(v) | !(v >= 0.95)
  want[short(bcf) | short(cov)] <- "partial"
  want[is.na(own) | !own] <- "other_line"
  want[is.na(a$lut_watershed_feature_id)] <- "no_watershed"
  bad <- sum(!same_ws | want != r$trait_status | !same(bcf, r$bc_fraction) | !same(cov, r$coverage) |
               !same(a$watershed_group_code, r$watershed_group_code)) + sum(!have) +
    sum(!rows$linear_feature_id %in% apart$linear_feature_id)
  list(compared = nrow(apart), differing = as.integer(bad))
}

# Cache rows with positive area whose polygon is in no basin of the run: cover the build
# cannot have counted. The report line passes only at zero.
trait_orphans <- function(cache, col, ids) {
  w <- cache[cache[[col]] > 0, ]
  list(compared = nrow(w), differing = as.integer(sum(!w$watershed_feature_id %in% ids)))
}

# ---- the source's description and citation, for the manifest ----------------------------------------
trait_source_description <- paste(
  "Eight catchment traits for each BC Freshwater Atlas stream segment, read at the fundamental watershed",
  "polygon the Freshwater Atlas's stream-to-watershed lookup gives it, over everything upstream of that",
  "polygon's outlet, but for the upstream area of some segments:",
  "upstream means of elevation (Copernicus GLO-90 DEM), BC Albers easting and northing,",
  "and the 1981-2010 ERA5-Land 50 % snowmelt day and peak snow water equivalent, over the part of the",
  "upstream area on wet's water balance analysis mask; log10 of the upstream area; and Freshwater Atlas",
  "glacier and lake and reservoir area as shares of the area at the outlet. Where the segment is on the polygon's",
  "own line and the polygon is coded further down the river (area_source mainflow_tree), log_area is the area",
  "at the segment from the Freshwater Atlas main-flow tree and the other seven traits stay the polygon's.",
  "The recipe is the one wet's whole-station temperature baseline uses at its stations, and the build",
  "holds the traits equal to that baseline's at every one, the area at five stations on such a",
  "segment aside, which is held to the tree's.",
  "Each segment's midpoint is the point a prediction is made at."
)
trait_source_citation <- paste(
  "Province of British Columbia. Freshwater Atlas (fwapg, Simon Norris). European Space Agency (2021),",
  "Copernicus Global Digital Elevation Model GLO-90, https://doi.org/10.5270/ESA-c5d3d65. Munoz-Sabater,",
  "J., et al. (2021). ERA5-Land: a state-of-the-art global reanalysis dataset for land applications. Earth",
  "System Science Data, 13, 4349-4383, https://doi.org/10.5194/essd-13-4349-2021 (CC BY 4.0)."
)

# ---- the stored shape ------------------------------------------------------------------------------
# Each column's parquet type: the crate schema says integer, string, double.
trait_arrow_types <- c(
  list(linear_feature_id = arrow::int32(), watershed_group_code = arrow::utf8(),
       watershed_feature_id = arrow::int32(), trait_status = arrow::utf8(), point_x = arrow::float64(),
       point_y = arrow::float64()),
  stats::setNames(rep(list(arrow::float64()), length(trait_names) + 2L), c(trait_names, "bc_fraction", "coverage")),
  list(area_source = arrow::utf8())
)[trait_cols]

# The part key for a watershed group, through wet's own parser, so writer and reader agree.
trait_part_key <- function(code) {
  key <- sprintf("%s/scenario=%s/forcing=%s/source=%s/part-%s.parquet", trait_unit, trait_scenario,
                 trait_forcing, trait_source, code)
  p <- wet:::wet_part_parse(key, trait_id)
  stopifnot(identical(p$dataset, trait_dataset), identical(p$code, as.character(code)))
  key
}

# Conform a frame to its crate schema, check what conforming must not change and what the
# dataset must hold, and return it in its stored order: a unique key, one watershed group, a
# status from the set, a point on every row, and nulls only where the status allows them
# (no_watershed: no polygon, no trait, no area source, no share; every other status: a polygon, an
# area source and both shares).
trait_conform <- function(x) {
  if (!identical(names(x), trait_cols)) stop("columns must be ", paste(trait_cols, collapse = ", "), call. = FALSE)
  na_before <- vapply(x, function(v) sum(is.na(v)), 0)
  y <- as.data.frame(crate::crt_schema_conform(x, "nge", trait_dataset))
  if (!identical(names(y), trait_cols) || !identical(vapply(y, function(v) sum(is.na(v)), 0), na_before)) {
    stop(trait_dataset, ": crt_schema_conform() changed a column or an NA count; fix the frame, not the schema",
         call. = FALSE)
  }
  nw <- y$trait_status %in% "no_watershed"
  held <- c("watershed_feature_id", trait_names, "bc_fraction", "coverage")
  stopifnot(
    !anyNA(y$linear_feature_id), !anyDuplicated(y$linear_feature_id),
    length(unique(y$watershed_group_code)) == 1L, !anyNA(y$watershed_group_code),
    all(y$trait_status %in% trait_statuses), !anyNA(y$point_x), !anyNA(y$point_y),
    all(is.na(as.matrix(y[nw, held, drop = FALSE]))), all(is.na(y$area_source[nw])),
    all(y$area_source[!nw] %in% trait_area_sources),
    !anyNA(y$watershed_feature_id[!nw]), !anyNA(y$bc_fraction[!nw]), !anyNA(y$coverage[!nw])
  )
  y <- y[order(y$linear_feature_id, method = "radix"), , drop = FALSE]
  rownames(y) <- NULL
  y
}

# Write a conformed frame as one group's part under `root`, typed by trait_arrow_types, to a
# temporary file then moved. No time, host or path is written into the file, so the same
# frame writes the same bytes.
trait_part_write <- function(x, root, code, rows_per_group = 1e5) {
  stopifnot(identical(names(x), names(trait_arrow_types)), all(x$watershed_group_code == code))
  path <- file.path(root, trait_part_key(code))
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  arrays <- Map(function(v, ty) arrow::Array$create(v)$cast(ty), x, trait_arrow_types)
  tab <- do.call(arrow::arrow_table, arrays)
  tmp <- paste0(path, ".tmp")
  arrow::write_parquet(tab, tmp, compression = "zstd", chunk_size = rows_per_group)
  if (!file.rename(tmp, path)) stop("could not move ", tmp, call. = FALSE)
  invisible(path)
}
