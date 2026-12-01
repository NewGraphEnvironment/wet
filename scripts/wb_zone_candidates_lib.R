# Functions for the zone adjustment candidates (#199, scripts/wb_zone_candidates.R), under the rule
# in scripts/wb_zone_candidates_rule.R. Sourced, not run; needs terra and wet (loaded from the source
# tree). Tested by tests/testthat/test-wb_zone_candidates_lib.R. None is exported: if a candidate
# ships, its issue moves what scripts/wb_province.R needs into R/.

# Each zone's distance layer, in km: from every cell centre to the nearest cell centre of zone k,
# 0 inside it, NA beyond `cap_km`. terra::distance() measures from the NA cells to the non-NA ones,
# so each zone's target is that zone's cells with NA elsewhere. Layers named d<k> (two digits, as
# scripts/wb_province.R names its zone columns), in zone order.
zc_zone_dist <- function(zone, cap_km, filename = "") {
  stopifnot(inherits(zone, "SpatRaster"), terra::nlyr(zone) == 1L, is.numeric(cap_km), length(cap_km) == 1L,
            is.finite(cap_km), cap_km > 0)
  zones <- sort(unique(stats::na.omit(terra::values(zone, mat = FALSE))))
  if (!length(zones)) stop("the zone raster holds no zone", call. = FALSE)
  if (any(zones != round(zones))) stop("zone codes must be whole numbers", call. = FALSE)
  d <- terra::rast(lapply(zones, function(z) {
    target <- terra::ifel(zone == z, 1, NA)
    terra::distance(target, unit = "km", method = "haversine", maxdist = cap_km)
  }))
  names(d) <- sprintf("d%02d", as.integer(zones))
  if (nzchar(filename)) d <- terra::writeRaster(d, filename, datatype = "FLT8S", overwrite = TRUE)
  d
}

# Soft zone shares for a band `width_km` wide (the full width of the transition across a zone
# line): weight max(0, 1 - d_k / (width_km / 2)), a distance beyond the cap (NA) weighing 0; shares
# are the weights over their sum, NA where every weight is 0. One layer per zone with any weight
# in `dist`, named z<k>. A width of 0 is the indicator.
zc_zone_soft <- function(dist, width_km) {
  stopifnot(inherits(dist, "SpatRaster"), all(grepl("^d[0-9]+$", names(dist))), is.numeric(width_km),
            length(width_km) == 1L, is.finite(width_km), width_km >= 0)
  half <- width_km / 2
  w <- if (half == 0) {
    terra::ifel(!is.na(dist) & dist == 0, 1, 0)
  } else {
    terra::ifel(is.na(dist), 0, terra::clamp(1 - dist / half, lower = 0, values = TRUE))
  }
  names(w) <- sub("^d", "z", names(dist))
  any_w <- unlist(terra::global(w > 0, "max", na.rm = TRUE)) > 0
  if (!any(any_w)) stop("no zone has any weight in this window", call. = FALSE)
  w <- w[[which(any_w)]]
  s <- sum(w)
  sh <- terra::ifel(s > 0, w / s, NA)
  names(sh) <- names(w)
  sh
}

# Slope in percent (rise over run) and solar exposure (a hillshade with the sun at azimuth 180 and
# altitude 45, no cast shadows, negatives set to 0), by the rule's calls.
zc_terrain <- function(dem) {
  stopifnot(inherits(dem, "SpatRaster"), terra::nlyr(dem) == 1L)
  t <- terra::terrain(dem, c("slope", "aspect"), unit = "radians", neighbors = 8)
  slope_pct <- 100 * tan(t[["slope"]])
  solar <- terra::shade(t[["slope"]], t[["aspect"]], angle = 45, direction = 180, normalize = FALSE)
  solar <- terra::ifel(solar < 0, 0, solar)
  x <- c(slope_pct, solar)
  names(x) <- c("slope", "solar")
  x
}

# Masked to the analysis mask (`bad`: TRUE off it), each mask cell left NA filled with the mean of
# its eight neighbours already filled, pass by pass, as scripts/wb_province.R fills the snow
# normals. Returns the layers and the count filled per layer.
zc_fill_mask <- function(x, bad, max_passes = 200L) {
  stopifnot(inherits(x, "SpatRaster"), inherits(bad, "SpatRaster"), terra::nlyr(bad) == 1L)
  x <- terra::mask(x, bad, maskvalues = TRUE)
  n_gap <- unlist(terra::global(is.na(x) & !bad, "sum", na.rm = TRUE))
  for (k in 0:max_passes) {
    left <- unlist(terra::global(is.na(x) & !bad, "sum", na.rm = TRUE))
    if (all(left == 0)) break
    if (k == max_passes) {
      stop("still missing on ", max(left), " mask cells after ", max_passes, " passes", call. = FALSE)
    }
    x <- terra::focal(x, 3, "mean", na.policy = "only", na.rm = TRUE)
  }
  x <- terra::mask(x, bad, maskvalues = TRUE)
  list(x = x, filled = stats::setNames(n_gap, names(x)), passes = k)
}

# A copy of the gauges' frame with every z<k> and zp<k> column removed and those of `shares` put in
# (matched on watershed_feature_id), in zone order, for every zone with a share at any gauge. `d`
# itself is never changed (R copies on modify).
zc_frame <- function(d, shares) {
  z <- grep("^z[0-9]+$", names(shares), value = TRUE)
  k <- sub("^z", "", z)
  if (!length(z) || !all(paste0("zp", k) %in% names(shares))) stop("shares needs paired z<k> and zp<k>", call. = FALSE)
  if (!"watershed_feature_id" %in% names(shares) || anyDuplicated(shares$watershed_feature_id)) {
    stop("shares needs one row per watershed_feature_id", call. = FALSE)
  }
  i <- match(d$watershed_feature_id, shares$watershed_feature_id)
  if (anyNA(i)) stop(sum(is.na(i)), " gauges have no shares", call. = FALSE)
  s <- shares[i, c(z, paste0("zp", k)), drop = FALSE]
  if (anyNA(s)) stop("a share is NA at a gauge", call. = FALSE)
  k <- k[colSums(s[z] != 0) > 0]
  k <- k[order(as.integer(k))]
  out <- d[setdiff(names(d), grep("^zp?[0-9]+$", names(d), value = TRUE))]
  for (j in k) {
    out[[paste0("z", j)]] <- s[[paste0("z", j)]]
    out[[paste0("zp", j)]] <- s[[paste0("zp", j)]]
  }
  out
}

# The cell pairs the step statistic reads: every two cells sharing an edge, both with a zone (on
# the analysis mask), in different zones, whose shipped adjustments differ. `zone` and `ship` are
# matrices of one grid (rows north to south). Returns the pairs as linear indices into the
# matrices (one row per pair), and the count of pairs left out because their shipped adjustments
# are equal.
zc_step_pairs <- function(zone, ship) {
  stopifnot(is.matrix(zone), is.matrix(ship), identical(dim(zone), dim(ship)))
  nr <- nrow(zone)
  nc <- ncol(zone)
  idx <- matrix(seq_len(nr * nc), nr, nc)
  a <- c(as.vector(idx[, -nc, drop = FALSE]), as.vector(idx[-nr, , drop = FALSE]))
  b <- c(as.vector(idx[, -1, drop = FALSE]), as.vector(idx[-1, , drop = FALSE]))
  on <- !is.na(zone[a]) & !is.na(zone[b]) & zone[a] != zone[b]
  a <- a[on]
  b <- b[on]
  if (anyNA(ship[a]) || anyNA(ship[b])) stop("a shipped adjustment is NA on a zoned cell", call. = FALSE)
  differ <- ship[a] != ship[b]
  list(pairs = cbind(a = a[differ], b = b[differ]), n_equal = sum(!differ),
       zones = unique(data.frame(lo = pmin(zone[a], zone[b]), hi = pmax(zone[a], zone[b]))))
}

# The trait regression, scored nested (the rule's four steps): for each outer fold, the zone
# adjustment is held out again among its training gauges by `cv_annual(d, fold, variant)` on the
# same fold labels; the response log(max(value, floor_mm) / obs) on those values; the traits
# standardized with the training set's means and standard deviations; one least-squares model;
# and the held-out fold's floored balance from the outer training fit divided by exp(prediction).
# Returns the corrected held-out values and the count of floored responses.
zc_nested <- function(d, fold, traits, variant, cv_annual, floor_mm = 1) {
  stopifnot(length(fold) == nrow(d), !anyNA(fold), all(traits %in% names(d)), is.function(cv_annual))
  if (anyNA(d[traits])) stop("a trait is NA", call. = FALSE)
  out <- rep(NA_real_, nrow(d))
  n_floored <- 0L
  for (f in unique(fold)) {
    tr <- fold != f
    dt <- d[tr, , drop = FALSE]
    inner <- cv_annual(dt, fold[tr], variant)
    if (anyNA(inner)) stop("an inner held-out value is NA in fold ", f, call. = FALSE)
    n_floored <- n_floored + sum(inner < floor_mm)
    y <- log(pmax(inner, floor_mm) / dt$obs)
    mu <- vapply(dt[traits], mean, 1)
    sdv <- vapply(dt[traits], stats::sd, 1)
    if (any(!is.finite(sdv) | sdv == 0)) stop("a trait is constant in fold ", f, "'s training set", call. = FALSE)
    z <- function(x) as.data.frame(Map(function(v, m, s) (v - m) / s, x[traits], mu, sdv))
    m <- stats::lm(y ~ ., data = cbind(y = y, z(dt)))
    pred <- unname(stats::predict(m, newdata = z(d[!tr, , drop = FALSE])))
    bal <- wet_wb_adjust(wet_wb_fit(dt, pooled_adjust = variant), d[!tr, , drop = FALSE])
    out[!tr] <- bal / exp(pred)
  }
  list(value = out, n_floored = n_floored)
}
