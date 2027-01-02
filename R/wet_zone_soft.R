# Blended hydrologic zone shares for the water balance's zone adjustment (#263, #44). Internal.
#
# The balance's zone adjustment was a per-zone indicator, so the published runoff stepped where
# two zones met. Each zone's weight now falls linearly from 1 at its edge to 0 at half the band
# beyond it, and its share is its weight over the sum of the zones' weights. The two functions
# were scripts/wb_zone_candidates_lib.R's zc_zone_dist() and zc_zone_soft(), scored as zone-line
# blending by scripts/wb_zone_candidates.R under its registered rule (move 16); their bodies are
# unchanged, so the shares scripts/wb_province.R, scripts/segment_group.R and scripts/wb_output.R
# build are the ones that were scored. Move 16's record reproduces at tag zone-candidates-record.

# The band's full width across a zone line, in km: the width move 16's rule named (20 km passed
# with the lowest headwater error; 5 and 10 km also passed).
wet_zone_band_km <- 20

# The cap on each zone's distance layer, in km: a distance beyond it is NA and weighs 0. It must be
# at least half the band, or a cell inside the band would read as outside it. 25 km is the cap
# the scored distances were made with.
wet_zone_cap_km <- 25

# Each zone's distance layer, in km: from every cell centre to the nearest cell centre of zone k,
# 0 inside it, NA beyond `cap_km`. terra::distance() measures from the NA cells to the non-NA ones,
# so each zone's target is that zone's cells with NA elsewhere. Layers named d<k> (two digits, as
# scripts/wb_province.R names its zone columns), in zone order.
wet_zone_dist <- function(zone, cap_km, filename = "") {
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
# in `dist`, named z<k>. A width of 0 is the indicator. Stops when no zone has any weight in the
# window, so a caller sampling a crop tests for weight first.
wet_zone_soft <- function(dist, width_km) {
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

# What makes a run's blended shares: the band, the cap and this file's code, as lines of text.
# scripts/wb_province.R writes it beside zone_dist.tif (zone_dist.txt); every later script that
# rebuilds shares from the distances or states the band (scripts/wb_output.R,
# scripts/segment_group.R, scripts/discharge_publish.R, scripts/wb_refit_accept.R) refuses a tree
# whose stamp differs, since the run key is not recomputed after the run. The code is hashed from
# the parser's tokens of `file` with comments left out (getParseData()), so neither a comment edit
# nor a new R whose deparse() prints the same code differently moves it. The scripts run from the
# source tree, so `file` is the source file; an installed package has none, and this stops.
wet_zone_stamp <- function(file = file.path("R", "wet_zone_soft.R")) {
  if (!file.exists(file)) stop("no ", file, ": the stamp is read from the source tree", call. = FALSE)
  pd <- utils::getParseData(parse(file, keep.source = TRUE), includeText = TRUE)
  tok <- pd$text[pd$terminal & pd$token != "COMMENT"]
  c(sprintf("band_km %s", format(wet_zone_band_km, digits = 15)),
    sprintf("cap_km %s", format(wet_zone_cap_km, digits = 15)),
    sprintf("code_md5 %s", wet_md5_text(paste(tok, collapse = " "))))
}
