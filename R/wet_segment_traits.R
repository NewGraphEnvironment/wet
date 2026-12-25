#' Catchment traits on FWA segments
#'
#' Reads the eight catchment traits of Freshwater Atlas stream segments from
#' wet's published `catchment/fwa/v1` tree, with the point a prediction is
#' made at. They are the traits wet's whole-station temperature baseline reads
#' at its stations, computed by the same recipe (one exception, the upstream
#' area of some segments, is under "The recipe"), so a model fitted on station
#' traits can be run at any segment that has them.
#'
#' @section The recipe:
#' A segment reads the fundamental watershed polygon the Freshwater Atlas's
#' stream-to-watershed lookup gives it (`watershed_feature_id`), and the
#' traits describe everything upstream of that polygon's outlet: upstream
#' means of elevation (`elev`, m), BC Albers easting and northing (`e_km`,
#' `n_km`), the 1981–2010 day of the year by which half the snowmelt has
#' happened (`snowmelt_doy_50`) and peak snow water equivalent (`swe_max`,
#' mm); `log_area`, log10 of the upstream area in km²; and glacier and lake
#' and reservoir area as shares of the upstream area (`glacier`,
#' `lake_cover`). `bc_fraction` and `coverage` are the shares of the upstream
#' area inside BC and on the water balance's analysis mask, which stops at the
#' BC border; the five means are over the part on the mask.
#'
#' The polygon's outlet is not always at the segment. Where no polygon carries
#' a segment's own watershed codes, the lookup gives it the polygon it lies
#' in, and on 1.2 % of main-flow segments that one is on the segment's own
#' line but coded further down the river, so its area is nearly always a larger
#' basin's: more than 5 % off on about two
#' thirds of those segments and more than double on one in seven. There
#' `log_area` is the area at the segment instead, from the Freshwater Atlas's
#' main-flow tree, and `area_source` reads `"mainflow_tree"`; on every other
#' segment with a polygon it reads `"polygon"`. Only the area is the segment's
#' own on such a row. Its other seven traits, `bc_fraction` and `coverage` still
#' describe the basin at the polygon's outlet, so drop the rows by
#' `area_source` where all eight must describe one basin. Segments that share a
#' polygon share those seven traits, and share `log_area` where `area_source`
#' is `"polygon"`.
#'
#' Upstream area can still fall from one segment to the next going downstream:
#' by more than 1 % at 1,773 places on the main-flow tree, where the polygons'
#' areas alone fall at 4,053. 362 of the 1,773 are where a segment with the
#' tree's area meets one with its polygon's. On 812 segments the tree's area is an
#' estimate, a share of a polygon by length. A running maximum down the river
#' hides a fall but carries whichever value was too large downstream.
#'
#' The point (`point_x`, `point_y`) is the segment's midpoint
#' along its line, in WGS 84 degrees.
#'
#' @section Status:
#' `trait_status` is the first of these a segment meets: `"no_watershed"` (no
#' polygon; every trait `NA`), `"other_line"` (the polygon is another line's:
#' side channels and connectors; its traits are given), `"partial"` (under
#' 95 % of the upstream area inside BC or on the mask; the five means are `NA`
#' where none of it is), `"no_value"` (a trait
#' is not finite) and `"own"`. `"own"` means the polygon is on the segment's own
#' line, not that its outlet is at the segment: `area_source` says that (see
#' "The recipe").
#'
#' @param segments FWA `linear_feature_id`s, whole numbers, none `NA`, none
#'   twice.
#' @param groups Watershed group codes holding the segments (required): only
#'   their parts are read. A segment outside them reads as missing.
#' @param catalog A [wet_catalog()] of the catchment tree. The default reads
#'   option `wet.traits_catalog_url`, or else the published manifest.
#' @return `data.frame(linear_feature_id, watershed_group_code,
#'   watershed_feature_id, trait_status, point_x, point_y, elev, e_km, n_km,
#'   snowmelt_doy_50, swe_max, log_area, area_source, glacier, lake_cover,
#'   bc_fraction, coverage)`, one row per segment in the order given. A segment the parts
#'   do not hold is a row of `NA` but its `linear_feature_id`.
#' @examples
#' # a tiny made-up tree laid out as the published one, in a temporary directory
#' cat <- wet_catalog(wet:::wet_traits_example())
#' wet_segment_traits(c(3, 1, 99), groups = c("AAAA", "BBBB"), catalog = cat)
#' @export
wet_segment_traits <- function(segments, groups, catalog = NULL) {
  if (!is.numeric(segments) || !length(segments) || anyNA(segments) || any(segments != round(segments))) {
    stop("`segments` must be whole-number linear_feature_ids, none NA", call. = FALSE)
  }
  if (anyDuplicated(segments)) stop("`segments` lists a segment twice", call. = FALSE)
  if (missing(groups) || !is.character(groups) || !length(groups) || anyNA(groups) ||
        !all(grepl("^[A-Z]{4}$", groups))) {
    stop("`groups` must name the watershed groups (four capital letters) that hold the segments", call. = FALSE)
  }
  if (!requireNamespace("duckdb", quietly = TRUE)) stop("install duckdb to read the parquet parts", call. = FALSE)
  if (is.null(catalog)) catalog <- wet_catalog(tree = "catchment")
  if (!identical(attr(catalog, "id"), wet_traits_id)) {
    stop("the catalog is ", attr(catalog, "id"), ", not the catchment tree ", wet_traits_id, call. = FALSE)
  }
  ds <- paste(wet_traits_id, "segment_traits", sep = "/")
  parts <- catalog[catalog$dataset == ds & catalog$scenario == "historical" & catalog$code %in% groups, ]
  absent <- setdiff(groups, parts$code)
  if (length(absent)) {
    stop("the catalog has no ", ds, " part for group ", paste(absent, collapse = ", "), call. = FALSE)
  }
  ids <- as.integer(segments)
  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  if (any(grepl("^https?://", parts$href))) DBI::dbExecute(duck, "INSTALL httpfs; LOAD httpfs;")
  got <- DBI::dbGetQuery(duck, sprintf(
    "SELECT %s FROM read_parquet([%s], hive_partitioning = false) WHERE linear_feature_id IN (%s)",
    paste(wet_traits_cols, collapse = ", "), wet_sql_in(duck, parts$href), wet_sql_in(duck, ids)
  ))
  if (anyDuplicated(got$linear_feature_id)) {
    stop(ds, " lists segment ", got$linear_feature_id[duplicated(got$linear_feature_id)][1], " twice",
         call. = FALSE)
  }
  m <- match(ids, got$linear_feature_id)
  out <- data.frame(linear_feature_id = ids)
  ints <- c("watershed_feature_id")
  chrs <- c("watershed_group_code", "trait_status", "area_source")
  for (k in wet_traits_cols[-1]) {
    v <- got[[k]][m]
    out[[k]] <- if (k %in% ints) as.integer(v) else if (k %in% chrs) as.character(v) else as.numeric(v)
  }
  rownames(out) <- NULL
  out
}

wet_traits_id <- "catchment/fwa/v1"
wet_traits_catalog_url <- "https://fresh-bc.s3.us-west-2.amazonaws.com/catchment/fwa/v1/manifest.json"
wet_traits_cols <- c("linear_feature_id", "watershed_group_code", "watershed_feature_id", "trait_status",
                     "point_x", "point_y", "elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max", "log_area",
                     "area_source", "glacier", "lake_cover", "bc_fraction", "coverage")

# A made-up catchment tree laid out as the published one, from the bundled
# extdata/traits_example.csv (written by data-raw/traits_example_data.R through
# the build's conform step): one part per watershed group and a manifest, under
# `dir`. Built at call time because the parts' Hive keys are too long for a
# bundled tree to stay under R's 100-byte tarball path. Returns the manifest's
# path.
wet_traits_example <- function(dir = tempfile("traits")) {
  if (!requireNamespace("duckdb", quietly = TRUE)) stop("install duckdb to write the parquet parts", call. = FALSE)
  f <- system.file("extdata", "traits_example.csv", package = "wet")
  if (!nzchar(f)) stop("the bundled traits example is missing", call. = FALSE)
  ints <- c("linear_feature_id", "watershed_feature_id")
  chrs <- c("watershed_group_code", "trait_status", "area_source")
  cls <- ifelse(wet_traits_cols %in% ints, "integer", ifelse(wet_traits_cols %in% chrs, "character", "numeric"))
  x <- utils::read.csv(f, colClasses = stats::setNames(cls, wet_traits_cols), na.strings = "NA")
  if (!identical(names(x), wet_traits_cols)) stop("the bundled traits example has other columns", call. = FALSE)
  key <- "segment_traits/scenario=historical/forcing=ERA5-Land/source=wet_upstream/part-%s.parquet"
  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  codes <- sort(unique(x$watershed_group_code))
  for (g in codes) {
    path <- file.path(dir, sprintf(key, g))
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    duckdb::duckdb_register(duck, "part", x[x$watershed_group_code == g, ], overwrite = TRUE)
    DBI::dbExecute(duck, sprintf("COPY (SELECT * FROM part ORDER BY linear_feature_id) TO %s (FORMAT parquet)",
                                 DBI::dbQuoteString(duck, path)))
    duckdb::duckdb_unregister(duck, "part")
  }
  wet_manifest_write(
    dir, wet_traits_id, drainage = stats::setNames(codes, codes),
    sources = list(list(source = "wet_upstream", description = "Made-up example traits on made-up segments.",
                        citation = "Example data, not for use.", provenance = list(example = "made up"))),
    provenance = list(wet_version = "example", wet_commit = "example"),
    crate_version = "0.0.0", built = as.POSIXct("2026-12-03 00:00:00", tz = "UTC")
  )
}
