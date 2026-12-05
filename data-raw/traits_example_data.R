# The bundled catchment traits example, inst/extdata/traits_example.csv (#249, #270): six made-up
# segments in two made-up watershed groups, one of each trait status and two sharing a polygon,
# put through the build's conform step (scripts/segment_traits_lib.R's trait_conform(), the
# crate schema) so the example holds the published types and null rules.
# wet:::wet_traits_example() lays it out as a tree with a manifest in a temporary directory, for
# wet_segment_traits()'s example and tests: a bundled tree's Hive keys would pass R's 100-byte
# tarball path.
#
# Run from the package root: Rscript data-raw/traits_example_data.R
# Needs arrow and the crate release carrying the segment_traits schema (R_LIBS may name a
# library holding it). Byte-identical on a rerun.

pkgload::load_all(".", quiet = TRUE)
source("scripts/temp_baseline_lib.R")
source("scripts/segment_traits_lib.R")

x <- data.frame(
  linear_feature_id = c(1L, 2L, 3L, 4L, 5L, 6L),
  watershed_group_code = c("AAAA", "AAAA", "AAAA", "BBBB", "BBBB", "BBBB"),
  watershed_feature_id = c(11L, 11L, 12L, 21L, 22L, NA),
  trait_status = c("own", "other_line", "own", "partial", "own", "no_watershed"),
  point_x = c(-126.61, -126.62, -126.70, -121.05, -121.10, -121.20),
  point_y = c(54.43, 54.44, 54.50, 49.02, 49.10, 49.20),
  elev = c(1012.5, 1012.5, 1430.25, 1650, 980.5, NA),
  e_km = c(1003.25, 1003.25, 997.5, 1503.75, 1480, NA),
  n_km = c(1101.75, 1101.75, 1110.5, 460.25, 470.5, NA),
  snowmelt_doy_50 = c(131.5, 131.5, 142.25, 150, 118.75, NA),
  swe_max = c(212.5, 212.5, 405, 520.25, 95.5, NA),
  log_area = c(2.3125, 2.3125, 1.5, 3.25, 1.125, NA),
  glacier = c(0, 0, 0.0625, 0.125, 0, NA),
  lake_cover = c(0.0125, 0.0125, 0, 0.03125, 0.25, NA),
  bc_fraction = c(1, 1, 1, 0.75, 1, NA),
  coverage = c(1, 1, 1, 0.9375, 1, NA),
  stringsAsFactors = FALSE
)
stopifnot(identical(names(x), trait_cols), identical(trait_cols, wet:::wet_traits_cols))
out <- do.call(rbind, lapply(split(x, x$watershed_group_code), trait_conform))
rownames(out) <- NULL
stopifnot(setequal(setdiff(out$trait_status, "no_value"), setdiff(trait_statuses, "no_value")))
f <- file.path("inst", "extdata", "traits_example.csv")
utils::write.csv(out, f, row.names = FALSE, na = "NA")
cat(f, file.size(f), "bytes\n")
