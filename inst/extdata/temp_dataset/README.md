# Stream temperature in British Columbia: stations, the stream network and a scoring test, version {version}

Daily water temperature and air temperature at {n_sites} sites, the stream network they sit on, and a test for comparing models of stream temperature. {n_gauges} sites are federal hydrometric gauges. {n_loggers} are temperature loggers in the Nechako and the Upper Bulkley, on creeks, rivers and lakes.

The test asks one question: how well does a model predict a stream it has never seen? At {n_test} of the gauges, each gauge is left out in turn with the sites near it, its growing season degree days are predicted, and the miss is measured.

This version never changes, so a score can always say which data it used. New stations come out as a new version, with the same test.

## The files

Each table is one parquet file. `column.parquet` says what every column holds, with its unit.

| file | one row for each | what it holds |
|---|---|---|
| `station` | site | name, location, reach, eight catchment traits, test group, and whether it is one of the {n_test} test gauges |
| `water_daily` | site and day | daily mean, lowest and highest water temperature, 2002 to 2025 |
| `air_daily` | site and day | daily mean air temperature, every day from 2002 to 2025 |
| `network` | reach | the reach it flows into, length, upstream area, stream order, stream and type of line |
| `test_season` | scored site and year | observed growing season degree days |
| `test_leave_out` | scored site and other site | whether the two share a test group, and whether they are connected by the stream |
| `test_score` | scored site, year and prediction | what `wet`'s baseline predicted, and its daily error |
| `source` | source | its terms, credit, link and the day it was read |
| `column` | column | its table, type, unit and meaning |

`linear_feature_id` is the BC Freshwater Atlas's number for a reach. It joins `station` to `network`. The same eight traits, and daily air temperature, are published for almost every reach of the network. The R package `wet` reads them with `wet_segment_traits()` and `wet_air_daily()`.

## How a model is scored

For each scored site in `test_season`:

1. Leave out the site itself, and the sites `test_leave_out` names for it. There are two ways, and a model is scored both ways:
   - **blocked**: leave out every site with `same_group` true.
   - **leak-free**: leave out those, and every site with `connected` equal to `yes` or `unknown`.
2. Fit the model to the sites that are left. Every site may be used, the short records and the loggers included.
3. Predict the left-out site's daily water temperature, and from it the growing season degree days of each scored year.
4. Take the size of the miss in each year, and average over the site's years.

The score is the mean of those averages over the sites, in degree days. Lower is better. Score the {n_test} gauges (`pool` is `gauge`) and the {n_scored_loggers} loggers (`pool` is `logger`) apart. The gauges are the test. The loggers are a second look, at sites that are not federal gauges.

`km` is for information. It decides nothing.

Growing season degree days come from the R package `gsdd`, version {gsdd}, on the daily means of 1 March to 30 November, with gaps of one or two days filled by a straight line:

```r
pak::pak("poissonconsulting/gsdd@{gsdd_sha}")
gsdd::gsdd(data.frame(date, temperature), start_date = as.Date("1972-03-01"), end_date = as.Date("1972-11-30"))
```

`test_score` holds the baseline's own predictions, so its scores can be worked out from these files alone. They were made with air2stream, a model of water temperature from air temperature. Its `candidate` named `own` is fitted to the site's own record: it shows what that kind of model can reach where there is a record, and is not a prediction of an unseen stream.

## Good to know

- **The federal water temperatures are provisional.** Environment and Climate Change Canada does not check them to the standard of its water levels and flows.
- **What was cleaned.** Readings below -1 or above 35 degrees are left out, and a day needs readings in 20 of its hours. Loggers have three more rules, for a stuck sensor, the ends of a deployment, and a sensor in the air.
- **What was flagged and kept.** `flag` in `water_daily` marks two things: days beside a gap that look like a sensor out of the water, and every day of 08LG048, whose sensor reads 4.00 on all 586 of its days. They stay as they were read, because the test reads them that way. Leave them out of training if you like.
- **What was not tested.** Only the days beside a gap of 3 or more missing days were tested for a sensor out of the water, and only where another gauge of the sub-drainage had readings to compare (`edge_screened`). Longer spells in the air are still in the gauges' records: 08NG065 has 55 days in the summer of 2013 with a mean above 28 degrees.
- **Gaps are left as gaps.** No day is filled in.
- **{n_no_reach} sites have no reach.** `not_placed` says why for each. They have no traits, and `connected` is `unknown` for them. One gauge, 08NHX18, has no location in our sources, so it has no air temperature either.
- **Three test gauges moved.** 08KH006, 08MH141 and 08NM050 are given the river's own reach. Their traits are those the baseline was scored on.
- **Three gauges were placed by hand.** 08MH028, the Fraser River at Steveston, 08NM240, Two Forty Creek, and 08OA003, Premier Creek, are on the reach of their own stream. Matching by area alone had put each on a neighbour.
- **Some averages cover part of a basin.** At {n_partial} sites, where `trait_status` is `partial`, under 95 % of the basin is inside BC or on the grid that elevation, position and snow are averaged over. The averages leave out what is off the grid, over half the basin at 07FD007. `log_area` is the whole basin. `glacier` and `lake_cover` are shares of the whole basin too, but count only what the Freshwater Atlas draws, all of it in BC, so they read low where a basin crosses the border.
- **Some sites are on lakes or below them.** `lake_outlet` marks gauges whose basin drains mostly through a large lake close by, whether the gauge is below the lake or in it.
- **The network is main flow**, and the stretches of side channel that keep a tributary joined to it. Other side channels are not in it. `edge_type` tells them apart.
- **{n_gaps} steps cross a gap between two lines**, the longest {gap_km} km. `downstream_gap_m` gives each.
- **{n_connectors} reaches are connectors** (`edge_type` 6010), for a stream that leaves a watershed group and comes back. The land it crosses is added at the next reach, so `upstream_area_ha` can be far too low on the connector itself.
- **{n_no_order} reaches have no stream order** in the Freshwater Atlas, and `stream_order` is empty for them.
- **Air comes from the nearest grid cell with data** at {n_neighbour} sites whose own cell has none (`air_cell`).

## Terms and credit

Each record keeps the terms of its source. `source.parquet` lists them all, with the credit each asks for.

- **Gauges:** Environment and Climate Change Canada. May be copied and passed on with an acknowledgement. The raw records may not be bundled and resold, so this collection is not for resale in raw form.
- **Nechako loggers:** University of Northern British Columbia's Northern Hydrometeorology Group, CC BY 4.0.
- **Upper Bulkley loggers:** Fisheries and Oceans Canada, through the Skeena Salmon Data Catalogue, public domain (ODC PDDL).
- **Air temperature:** ERA5-Land, Copernicus Climate Change Service, CC BY 4.0. Contains modified Copernicus Climate Change Service information.
- **Stream network:** the BC Freshwater Atlas, Open Government Licence - British Columbia, read through Simon Norris's `fwapg`.
- **What is added here** (the steps from reach to reach, the upstream areas, the sites' reaches, the traits, the test and the scores): New Graph Environment Ltd., CC BY 4.0.

To cite the collection: New Graph Environment Ltd. (2027). Stream temperature in British Columbia: stations, the stream network and a scoring test, version {version}. Please credit the sources of the records you use as well.
