# Snap HYDAT stations to FWA fundamental watersheds, checked by drainage area

Finds the `num_features` nearest streams to each station with fwapg's
`fwa_indexpoint()`, in one query for all stations, and keeps the
candidate whose upstream area is closest to HYDAT's gross drainage area
on a log scale. The nearest segment at a confluence is often the wrong
stream, and the area is what tells them apart. A snap is accepted when
that area is within `max_dev` of the gross drainage area.

## Usage

``` r
wet_station_snap(
  conn,
  stations,
  tolerance = 1000,
  num_features = 5,
  max_dev = 0.1,
  lake_dist = 3000,
  lake_min_ha = 100,
  lake_min_share = 0.5,
  river_dist = 500,
  river_dev = 0.02
)
```

## Arguments

- conn:

  A DBI connection to an fwapg database.

- stations:

  `data.frame(station_number, lon, lat, drainage_area_gross_km2)`, e.g.
  from
  [`wet_station_select()`](https://newgraphenvironment.github.io/wet/reference/wet_station_select.md).

- tolerance:

  Search distance, m.

- num_features:

  Candidates per station.

- max_dev:

  Accepted relative deviation of the snapped area from the gross
  drainage area.

- lake_dist, lake_min_ha, lake_min_share:

  A station is flagged as a lake outlet when a lake of at least
  `lake_min_ha` hectares lies within `lake_dist` metres of the gauge,
  has stream segments upstream of the snapped point on the FWA network
  (`fwa_upstream()`), **and** drains between `lake_min_share` and
  `1 + max_dev` of the gauge's upstream area. So an inlet, an
  off-network pond, or a lake on a tributary is not one; the upper bound
  also catches an inlet that an FWA coding fault places upstream.

- river_dist:

  How far from the gauge, m, a snap off its watershed's own line may
  move to the river's segment; no farther than `tolerance`. 0 leaves
  every such snap where it is.

- river_dev:

  The largest relative difference between the river segment's upstream
  area and the snapped one's for that move.

## Value

`data.frame(station_number, linear_feature_id, watershed_feature_id, wscode, localcode, distance_m, upstream_area_km2, area_ratio, accepted, reason, lake)`,
one row per station. Stations with no candidate keep a row with
`accepted = FALSE`. `lake` is `NA` where `accepted` is `FALSE`: the
gauge is not on the stream it would describe.

## Details

`fwa_indexpoint()` returns one candidate per stream, its nearest point,
so the choice is between streams. `fresh::frs_point_snap()` lists
candidates per segment, several of which can lie on one stream, so it is
not used here.

A side channel or a short connector beside a river can be looked up to
the river's own watershed polygon, so it carries the river's upstream
area and can win by a fraction of a per cent, while the flow routed down
it is a small part of the river's. An accepted snap that lies off its
watershed's own line is therefore moved to the river: the nearest
segment on the own line of a watershed with the same watershed code,
within `river_dist` of the gauge and with an upstream area within
`river_dev` of the snapped one, where that segment is accepted too. With
none in reach the snap stays where it is, as at a gauge on a side
channel far from its river. The river's segments are looked up beyond
the `num_features` candidates, since the river's nearest segment may
have no watershed polygon and so not be one of them.

Upstream area here is fwapg's stored `fwa_watersheds_upstream_area`,
which is good enough to choose between candidates. The area the water
balance compares against is accumulated later from the live polygons, or
is the main-flow tree's at a gauge whose polygon is measured further
down the river.
