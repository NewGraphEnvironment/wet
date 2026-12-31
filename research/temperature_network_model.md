# A stream temperature network model: what we can bring, what we are hoping for, and how it is tested

**Verified:** 2026-11-27; the filled series row 2026-12-03; the per-segment rows and where results would live 2026-12-04; the daily observations and discharge rows and what the holdout cannot say 2026-12-15; the two per-segment trees' publication 2026-12-19; the SSN object, the stations on it and the kriging test 2026-12-31 · **Issues:** #217 (this file), from the roadmap #214; #223 (the SSN object and the kriging); #302 and #308 (the two published trees' points compared); it rests on the whole-station baseline (#213) and on the baseline read against Bayesian practice (#218) · **Produced by:** the code at this commit and the issues named in the table, read for where each input stands; `scripts/segment_point_trees.R` for the two per-segment trees; how SSN2 and SSNbler hold more than one network, read from their documentation (SSN2 0.4.0, SSNbler 1.1.2.9000) · **Status:** written; its open points are listed under the questions, and nothing in it is a commitment to a method, a format or a date.

## What it is for

Growing-season degree days for every stream reach in BC, with their uncertainty, so that a reach can be placed on one side or the other of the degree-day thresholds that matter for fish. Growing-season degree days (GSDD) are summed from daily mean water temperature over the season the gsdd package defines, from the first week whose 7-day mean rises above 5 °C and stays there to the first that falls below 4 °C, so they rest on a daily series. A reach is a Freshwater Atlas stream segment, one `linear_feature_id`. Temperature is measured at a few hundred stations, and every reach between them needs a model on the stream network. The roadmap (#214) says where the work stands and what comes next; this file says what such a model could start from, what would make its results usable, and how it would be tested. The method itself is open.

## What we can bring

Each input as a file, with its columns. *In place* means it is built and named here by the function or file that holds it; most of these files are on our machines and not yet published, so formats are open. *Filed, not started* names the issue that will build it.

| input | the file and its columns | where it stands |
|---|---|---|
| The network as tables | the main-flow tree, a stream network with no splits computed from the Freshwater Atlas for the province (main flow, plus the stretches of side channel that keep tributaries attached to it), so every segment has one downstream parent: `linear_feature_id`, `watershed_group_code`, `blue_line_key`, `source`, `upstream_area_ha` (`whse_basemapping.fwa_stream_networks_mainflow_tree`) | in place for the province, computed from [`fwapg`](https://github.com/smnorris/fwapg) (Simon Norris) on the [`newgraph` branch of a fork](https://github.com/NewGraphEnvironment/fwapg/tree/newgraph/extras/mainflow_tree); being checked on every watershed group (NewGraphEnvironment/fwapg#19) |
| The network as an SSN object per region | an SSNbler build of that tree: edges with additive function values from upstream area, observation sites and prediction sites; the SSNbler build that made it named beside it | one object over the 44 outlets that hold a station is built, a network per outlet, 49,076 lines with the stations as observation sites and no prediction sites (`scripts/temp_kriging_network.R`, #223); an object per region with a prediction site per segment is filed, not started (#412) |
| Stations placed on the network | `wet_station_snap()`: `station_number`, `linear_feature_id`, `watershed_feature_id`, `wscode`, `localcode`, `distance_m`, `upstream_area_km2`, `area_ratio`, `accepted`, `reason`, `lake` | in place for the stations; 209 of them as observation sites in an SSN object (#223) |
| One prediction site per segment | the midpoint of every Freshwater Atlas segment, the main-flow tree's among them: `point_x`, `point_y` with `linear_feature_id` and `watershed_group_code` in `catchment/fwa/v1/segment_traits`, read with `wet_segment_traits()` | in place; published on 2026-12-15 (#249) |
| Daily observations at stations | `wet_temp_daily()`: `station_number`, `date`, `t_mean_c`, `t_min_c`, `t_max_c`, `n_hours`, `source`, `status` | in place for the hydrometric stations and for the small-stream loggers of the Nechako and the upper Bulkley (#215, #269) |
| Filled series and the fits behind them | `wet_temp_fill()`: the daily columns plus `filled`, `t_lo_c`, `t_hi_c` (the fill's interval), and per station air2stream's three parameters `a1`, `a2`, `a3` (daily water changes by a1 + a2 × air − a3 × water), `rmse_open` (its error run on air alone), and the departure from it carried across a gap, an AR(1) with persistence `rho`, peer weight `b` and noise `sigma`; `n_obs`, `loglik` | in place; a reading beside a gap that jumps while its peers hold steady is dropped before the fit and listed in the attribute `screened` (#222), and two reads of the archive are identical (#224) |
| Catchment traits per station | the holdout frame's stations: upstream means of elevation, easting, northing, the date half the snow has melted and peak snow water equivalent; log upstream area; glacier cover and lake and reservoir cover (`scripts/temp_baseline_traits.R`) | in place |
| Catchment traits per segment | the same traits for every segment, read by the station recipe at the polygon the stream-to-watershed lookup gives it, but for the upstream area of the 1.2 % of main-flow segments whose polygon is coded further down their river, which is the main-flow tree's at the segment and marked in `area_source` (#373), with `bc_fraction`, `coverage` and a `trait_status` that flags a segment with no polygon, another line's polygon or an upstream area partly outside BC or off the water balance's analysis mask (`catchment/fwa/v1/segment_traits`, `wet_segment_traits()`; `research/catchment_traits_segments.md`) | in place; published on 2026-12-15 (#249), and with the segments' own area on 2026-12-25 (#373) |
| Daily air temperature per station | `cd::cd_extract_daily()`: `id`, `date`, `variable`, `value` (ERA5-Land) | in place |
| Daily discharge per segment | each segment's mean discharge on the 365 days of a common year, 1981–2010, from routed PCIC or the water balance, `pick` marking the default: `linear_feature_id`, `doy`, `q_m3s`, `source`, `pick` (`discharge/fwa/v1` `segment_daily`, `wet_segment_daily()`; `research/discharge_publish.md`) | in place |
| Daily air temperature per segment | a lookup from every segment to its ERA5-Land cell, and each cell's daily series (`air_temperature/fwa/v1`, `wet_air_daily()`; `research/air_temperature_segments.md`) | in place; published on 2026-12-15 (#216) |
| The holdout frame | the stations the baseline held out, each predicted from the others: their folds, whether another station is upstream, and the neighbours removed in the leak-free pool (below); the complete growing seasons they are scored on; dropped stations with reasons; each station's own fit (`tb_frame_read()`) | in place |
| The baseline's scores | per station, year and candidate prediction: daily error and bias, the predicted and observed GSDD; the statistic and the rule's verdict (`data/temp_baseline/scores_<frame>.rds`); the same at the logger sites, beside the gauges and never in training (`data/temp_baseline/loggers/`) | in place |

The network stands on `fwapg`, Simon Norris's Freshwater Atlas in PostGIS, and on its upstream and downstream functions. SSN objects come from SSNbler; SSN2 fits them by likelihood and gives no posterior draws, while the Nechako ([Hill et al. 2024](https://www.poissonconsulting.ca/analyses/fish-passage-22b/)) and Skeena ([Hill et al. 2025](https://www.poissonconsulting.ca/analyses/skeena-stream-temp-25/)) network models were fitted in Stan. The numbers each in-place input gives are in `research/station_temperature_fill.md` and the tracked reports it names.

## What we are hoping for

What the habitat work needs in the end:

- **Temperature at every segment, week by week, with intervals.**
- **Degree days per segment and year, with the uncertainty carried through** from the model to the sum, not added up from weekly bounds: whatever the method, that takes joint draws, or simulations, of each reach's daily series.
- **What lets us lean on the results:** for a Bayesian model, convergence diagnostics and posterior predictive checks against the stations, and for another method their equivalents; and recovery on data simulated from known values before any real score, as the baseline's recovery run does.

`research/temperature_bayesian_alignment.md` ends with the baseline's departures from Bayesian practice that a network model could remove, largest first: no uncertainty reaching degree days, stations that share no information, no priors, correlated parameters treated as unrelated, plug-in intervals, and air temperature and observations taken as exact.

## Where results would live

Beside wet's other per-segment products, read by segment id, so that anything that reads a `linear_feature_id` can read them. Three trees show the shape: the published discharge (`discharge/fwa/v1`, `research/discharge_publish.md`), daily air temperature (`air_temperature/fwa/v1`) and the catchment traits (`catchment/fwa/v1`): parquet parts under a manifest, one dataset ID naming the location, the schema and the table. No dataset ID for results is coined here.

## How it is tested

On the baseline's holdout, so the numbers sit beside each other:

- **The same stations, held out whole,** with the same folds (by Water Survey of Canada sub-sub-drainage) and the same two pools: blocked cross-validation, and the leak-free pool that also removes each held-out station's upstream and downstream neighbours. Both pools leave out the held-out station's whole sub-sub-drainage; beyond it, the leak-free pool removes flow-connected stations only, so stations of other sub-sub-drainages on sister tributaries, which share a confluence downstream but not flow, stay in, and a tail-down or Euclidean covariance can borrow from them. The difference between the two pools is about what flow-connected neighbours are worth, mixed with training on fewer stations.
- **The same statistic, for comparison with the baseline:** the mean over held-out stations of each station's mean absolute error in growing-season degree days, beside daily error. Further measures (interval coverage, a log score) are open.
- **A rule for what counts as better, written down before the first score,** as the baseline's was. The baseline's own rule already says a later candidate is scored in both pools and reported beside it.
- **Recovery first,** on data simulated from known values with a part shared along the network, including the check that the leak-free pool removes what it claims to. The baseline's simulated network part is shared by flow-connected stations only; a tail-down covariance needs its own.
- **What the holdout cannot say:** its stations are year-round gauges, mostly on rivers, so skill on small streams is all but untested. The logger records (#215, #269) do not settle it: none of their 44 placed sites is on a stream of order 1 or 2, and 36 are on order 5 to 8 (`inst/extdata/temp_loggers/*_placement.csv` joined to the Freshwater Atlas's stream order, read 2026-12-17). They do give a second pool outside the gauge network, 28 sites that never train, where the baseline's regression misses by less than at the gauges, inside the margin registered for that comparison (#253; `research/station_temperature_fill.md`, "The logger sites").

Kriging the baseline's three parameters on the network (#223) is one such test, not a template for others. It misses a season's degree days by 289.8 °C-days blocked and 296.9 leak-free, against the trait regression's 293.9 and 298.0, after a recovery on stations simulated with a tail-down part along the stream (`research/station_temperature_fill.md`, "Kriging on the stream network").

## Questions to work through

From the roadmap:

- How a station with a short record, or a reach with none, borrows from the others.
- What reaches on the same stream say about each other from week to week.
- How short logger records count beside long gauge records.
- What to do where air temperature does not explain the water: groundwater-fed reaches, lake outlets, glacier melt, regulated flow.
- How uncertainty reaches degree days.

And:

- **What is modelled:** daily or weekly temperature, or air2stream's three parameters; and with what structure in time and space together. A weekly result needs a way to become degree days, whose rule reads daily means.
- **Whether the network's gain shows with few stations on one stream.** The whole-station holdout hides a station's near neighbours with it, so it measures what the network adds in a drainage with no station (little, for kriging: #223). What a neighbour close by is worth is not measured yet (#411 holds the question); most reaches are small streams with no station on them.
- **Prediction under a changed climate,** which a holdout on the observed record does not test.
- **How a model that predicts temperature directly, not through air2stream's three parameters, is compared on the holdout.** A station's own fitted parameters are a reference for predictions of those parameters (and are fitted on the seasons they are scored on), not a bound on a model that predicts temperature directly.
- **Which error measure and which time step** any model is compared on.
- **Formats:** whether results are keyed on `linear_feature_id` and the first day of the week (with the rule for a week stated), and whether they come as draws or as quantiles.
- **The size of region fitted at once.**
- **A region with more than one outlet.** The province's network has drainages with outlets of their own (dead ends, and outlets with no parent inside BC). Two ways to hold them, both of which SSN2 supports: each outlet's tree as its own network inside one SSN object, fitted together, where tail-up and tail-down covariance between two networks is zero and only a Euclidean component, or covariates they share such as air temperature, carries what they have in common (a partition factor on the network id would remove even that); or one region per outlet, each fitted alone. The first SSN object (#223) holds them the first way: of its 44 outlets, 24 have one station and 11 have two or three, too few to fit alone. For a model on one basin with many stations the question is open (#412).
