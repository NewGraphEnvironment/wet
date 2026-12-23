# Catchment traits on FWA segments

Reads the eight catchment traits of Freshwater Atlas stream segments
from wet's published `catchment/fwa/v1` tree, with the point a
prediction is made at. They are the traits wet's whole-station
temperature baseline reads at its stations, computed by the same recipe,
so a model fitted on station traits can be run at any segment.

## Usage

``` r
wet_segment_traits(segments, groups, catalog = NULL)
```

## Arguments

- segments:

  FWA `linear_feature_id`s, whole numbers, none `NA`, none twice.

- groups:

  Watershed group codes holding the segments (required): only their
  parts are read. A segment outside them reads as missing.

- catalog:

  A
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)
  of the catchment tree. The default reads option
  `wet.traits_catalog_url`, or else the published manifest.

## Value

`data.frame(linear_feature_id, watershed_group_code, watershed_feature_id, trait_status, point_x, point_y, elev, e_km, n_km, snowmelt_doy_50, swe_max, log_area, glacier, lake_cover, bc_fraction, coverage)`,
one row per segment in the order given. A segment the parts do not hold
is a row of `NA` but its `linear_feature_id`.

## The recipe

A segment reads the fundamental watershed polygon the Freshwater Atlas's
stream-to-watershed lookup gives it (`watershed_feature_id`), and the
traits describe everything upstream of that polygon's outlet: upstream
means of elevation (`elev`, m), BC Albers easting and northing (`e_km`,
`n_km`), the 1981–2010 day of the year by which half the snowmelt has
happened (`snowmelt_doy_50`) and peak snow water equivalent (`swe_max`,
mm); `log_area`, log10 of the upstream area in km²; and glacier and lake
and reservoir area as shares of the upstream area (`glacier`,
`lake_cover`). `bc_fraction` and `coverage` are the shares of the
upstream area inside BC and on the water balance's analysis mask, which
stops at the BC border; the five means are over the part on the mask.
Segments that share a polygon share their traits.

The polygon's outlet is not always at the segment. Where no polygon
carries a segment's own watershed codes, the lookup gives it the polygon
it lies in, and on 1.2 % of main-flow segments that one is coded further
down the river. All eight traits are then that polygon's, nearly always
a larger basin's: the upstream area is more than 5 % too large on about
two thirds of those segments and more than double on one in seven.
Upstream area can therefore fall from one segment to the next going
downstream. A running maximum does not mend it: it carries the values
that are too large downstream.

The point (`point_x`, `point_y`) is the segment's midpoint along its
line, in WGS 84 degrees.

## Status

`trait_status` is the first of these a segment meets: `"no_watershed"`
(no polygon; every trait `NA`), `"other_line"` (the polygon is another
line's: side channels and connectors; its traits are given), `"partial"`
(under 95 % of the upstream area inside BC or on the mask; the five
means are `NA` where none of it is), `"no_value"` (a trait is not
finite) and `"own"`. `"own"` means the polygon is on the segment's own
line, not that its outlet is at the segment (see "The recipe").

## Examples

``` r
# a tiny made-up tree laid out as the published one, in a temporary directory
cat <- wet_catalog(wet:::wet_traits_example())
#> duckdb keeps downloaded extensions and secrets in a temporary directory:
#> ℹ /tmp/RtmpIIl5zf/duckdb
#> This is removed when the R session ends.
#> • Extensions are re-downloaded each session.
#> • Secrets are lost.
#> ℹ Run duckdb(shared_home = TRUE) (or create ~/.duckdb) to keep them (suitable for most users).
#> ℹ Run duckdb(shared_home = FALSE) to accept the temporary directory (and silence this message).
#> ℹ See ?duckdb_storage for details and alternatives.
#> duckdb keeps downloaded extensions and secrets in a temporary directory:
#> ℹ /tmp/RtmpIIl5zf/duckdb
#> This is removed when the R session ends.
#> • Extensions are re-downloaded each session.
#> • Secrets are lost.
#> ℹ Run duckdb(shared_home = TRUE) (or create ~/.duckdb) to keep them (suitable for most users).
#> ℹ Run duckdb(shared_home = FALSE) to accept the temporary directory (and silence this message).
#> ℹ See ?duckdb_storage for details and alternatives.
wet_segment_traits(c(3, 1, 99), groups = c("AAAA", "BBBB"), catalog = cat)
#> duckdb keeps downloaded extensions and secrets in a temporary directory:
#> ℹ /tmp/RtmpIIl5zf/duckdb
#> This is removed when the R session ends.
#> • Extensions are re-downloaded each session.
#> • Secrets are lost.
#> ℹ Run duckdb(shared_home = TRUE) (or create ~/.duckdb) to keep them (suitable for most users).
#> ℹ Run duckdb(shared_home = FALSE) to accept the temporary directory (and silence this message).
#> ℹ See ?duckdb_storage for details and alternatives.
#>   linear_feature_id watershed_group_code watershed_feature_id trait_status
#> 1                 3                 AAAA                   12          own
#> 2                 1                 AAAA                   11          own
#> 3                99                 <NA>                   NA         <NA>
#>   point_x point_y    elev    e_km    n_km snowmelt_doy_50 swe_max log_area
#> 1 -126.70   54.50 1430.25  997.50 1110.50          142.25   405.0   1.5000
#> 2 -126.61   54.43 1012.50 1003.25 1101.75          131.50   212.5   2.3125
#> 3      NA      NA      NA      NA      NA              NA      NA       NA
#>   glacier lake_cover bc_fraction coverage
#> 1  0.0625     0.0000           1        1
#> 2  0.0000     0.0125           1        1
#> 3      NA         NA          NA       NA
```
