# The shared core of scripts/segment_traits.R (#249, move 32): the whole-station temperature
# baseline's eight catchment traits for every Freshwater Atlas segment, computed by the station
# recipe (scripts/temp_baseline_traits.R) at the fundamental watershed fwa_streams_watersheds_lut
# gives the segment, with the point a prediction is made at. Source it after
# scripts/temp_baseline_lib.R (tb_take()); the functions that call wet's internals need the
# package loaded when they run. Nothing at its top level touches a database or a file. Tested by
# tests/testthat/test-segment_traits_lib.R.

# The traits, under the frame's names and in its order (tb_traits), and the published columns.
trait_names <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max", "log_area", "glacier", "lake_cover")
trait_means <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max")
trait_cols <- c("linear_feature_id", "watershed_group_code", "watershed_feature_id", "trait_status", "point_x",
                "point_y", trait_names, "bc_fraction", "coverage")

# A segment's status, by the first rule it meets (decision 2 at #270's plan gate):
#   no_watershed  no row in fwa_streams_watersheds_lut: no polygon, every trait null
#   other_line    the lookup's polygon is another line's (scripts/pcic_routed_lib.R's own-line
#                 rule: side channels, connectors in another stream's polygon); its traits kept
#   partial       under trait_min_frac of the basin inside BC or on the trait grids (the frame's bar)
#   no_value      a trait is not finite
#   own           the segment reads its own polygon, whole, every trait finite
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
  ok <- switch(kind,
    mean = !is.na(a) & !is.na(b) & a == b,
    log_area = !is.na(a) & !is.na(b) & abs(a - b) <= trait_tol[["log_area"]] * pmax(1, abs(a), abs(b)),
    cover = !is.na(a) & !is.na(b) & ((a == 0 & b == 0) | abs(a - b) <= trait_tol[["cover"]] * pmax(abs(a), abs(b)))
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
# from the lookup or NA, own_line, point_x, point_y), `poly` the trait_ws() rows of every basin.
# A segment whose polygon is in no basin is refused: the run read is not the whole province.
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
  x$trait_status <- trait_status(x)
  x <- x[order(x$linear_feature_id, method = "radix"), trait_cols]
  rownames(x) <- NULL
  x
}

# ---- the caches: taken from the scripts that own them -------------------------------------------
# The glacier query, its table check and cache key from scripts/wb_small_basin.R, the lake
# query's from scripts/temp_baseline_traits.R, evaluated with conn and their directories preset
# under `root` (the data root). Runs the two table-check queries; never the intersections.
trait_caches <- function(conn, root, scripts = "scripts") {
  e <- new.env()
  e$conn <- conn
  e$gl_dir <- file.path(root, "wb_small_basin")
  e$out_dir <- file.path(root, "temp_baseline")
  tb_take(file.path(scripts, "wb_small_basin.R"), c("q_glacier", "gl_table", "gl_key", "f_gl"), e)
  tb_take(file.path(scripts, "temp_baseline_traits.R"), c("q_lake", "lk_table", "lk_key", "f_lk"), e)
  e
}

# ---- the checks: each returns compared, differing, the largest difference ------------------------
trait_check_line <- function(name, x) {
  sprintf("%s: compared %d, differing %d, largest difference %s -> %s", name, x$compared, x$differing,
          if (is.null(x$largest) || is.na(x$largest)) "-" else format(signif(x$largest, 6)),
          if (x$differing == 0L) "pass" else "FAIL")
}

# The frame's kept stations (linear_feature_id, watershed_feature_id, the eight traits) against
# the published rows: the polygon and every trait at trait_tol. A station with no row differs
# in every field.
trait_check_frame <- function(stations, rows) {
  i <- match(stations$linear_feature_id, rows$linear_feature_id)
  n_f <- 1L + length(trait_names)
  bad <- 0L
  largest <- 0
  for (s in seq_len(nrow(stations))) {
    if (is.na(i[s])) {
      bad <- bad + n_f
      next
    }
    bad <- bad + as.integer(!identical(as.numeric(rows$watershed_feature_id[i[s]]),
                                       as.numeric(stations$watershed_feature_id[s])))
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

# Every row's status recomputed from columns fetched apart from the build's query: `apart`
# (linear_feature_id, lut_watershed_feature_id, blue_line_key, watershed_key, wscode: the
# segment's), `codes` (watershed_feature_id, wscode: the polygon's, from the upstream files).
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
  x <- r
  x$watershed_feature_id <- a$lut_watershed_feature_id
  x$own_line <- trait_own_line(a$blue_line_key, a$watershed_key, a$wscode,
                               codes$wscode[match(a$lut_watershed_feature_id, codes$watershed_feature_id)])
  want <- trait_status(x)
  bad <- sum(!same_ws | want != r$trait_status) + sum(!have) +
    sum(!rows$linear_feature_id %in% apart$linear_feature_id)
  list(compared = nrow(apart), differing = as.integer(bad))
}

# Cache rows with positive area whose polygon is in no basin of the run: cover the build
# cannot have counted. The report line passes only at zero.
trait_orphans <- function(cache, col, ids) {
  w <- cache[cache[[col]] > 0, ]
  list(compared = nrow(w), differing = as.integer(sum(!w$watershed_feature_id %in% ids)))
}
