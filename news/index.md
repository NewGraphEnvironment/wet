# Changelog

## wet (development version)

- No function changed. The published flow on side channels and
  connectors was checked against what is known there. The Freshwater
  Atlas gives 96,431 segments (2.1 % of those with a watershed polygon)
  another line’s polygon, and on 24,184 of them the default is that
  line’s whole flow. 7,313 of them are connectors that carry a stream
  across another’s polygon, and the default is at least twice the
  stream’s flow on 5,284 of the 6,514 where the two can be compared. On
  side channels nothing held here says what the flow is: the estimates
  mostly differ by ten times or more where there are two, and at the one
  gauge in British Columbia found to measure a side channel beside its
  river, on the Klinaklini, the channel took 4.7 % of the flow where the
  estimates give 1.2 % to 25 %. No published table changes
  ([\#420](https://github.com/NewGraphEnvironment/wet/issues/420),
  [\#410](https://github.com/NewGraphEnvironment/wet/issues/410);
  `scripts/side_channel_flow.R`, `data/checks/side_channel_flow.txt`;
  `research/water_balance_method.md`).

## wet 0.19.0

- The water balance is fitted again on HYDAT 2026-10-19, the newest
  federal flow record, and no function changed. The record’s daily flows
  in 1981–2010 are the same as the release before at every gauge the
  balance uses, so the fit stays as good: held out, it misses annual
  runoff by 27.4 % at 315 gauges. Twelve gauges that sit partway up
  their watershed polygon now have their runoff taken over the area
  above the gauge, and their error falls from 22.9 % to 21.9 %
  ([\#389](https://github.com/NewGraphEnvironment/wet/issues/389)).
  Seven gauges that sat on a side channel or connector are on their
  river, the Quesnel near Quesnel among them, and routed PCIC’s error at
  the gauges reads 22.3 % in place of 23.1 %, from its flows being read
  at the right segments
  ([\#361](https://github.com/NewGraphEnvironment/wet/issues/361),
  [\#393](https://github.com/NewGraphEnvironment/wet/issues/393)).
  Across the province the annual depth of runoff changes by a median
  0.01 mm, and the default source at 27 of 4,532,843 segments
  (`research/water_balance_method.md`, “Accepting the next refit”).

## wet 0.18.1

- No function changed. In a drainage with no temperature station,
  stations elsewhere on the stream network add little to what the
  catchment says. Kriging air2stream’s parameters along the stream
  network, with 209 gauges held out in turn and the ones near each
  hidden with it, misses a season’s degree days by 290 °C-days against
  294 for catchment traits alone, and by 297 against 298 with the
  stations up- and downstream left out too
  ([\#223](https://github.com/NewGraphEnvironment/wet/issues/223))
  (`research/station_temperature_fill.md`,
  `data/checks/temp_kriging.txt`).

## wet 0.18.0

- Mean flow under an emissions pathway can now be read by segment:
  `wet_segment_monthly(NULL, segments, scenario = "rcp45", period = "2041-2070")`
  gives the median of six climate models for the Fraser’s segments, and
  `forcing` names one of the six instead. The periods are 1981–2010,
  2011–2040, 2041–2070 and 2070–2099; a change is a period less
  1981–2010 within one model and pathway, then the median over the
  models (the difference of the two medians is another number), and the
  help page shows it.
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  loads a pathway, and gains `forcing` to choose the models.
  `wet_catalog(tree = "discharge_scenario")` is the flows’ own manifest:
  they are kept apart from the historical flows, whose tables do not
  change, and whose reads change in one case: a table loaded for some
  watershed groups, asked for a scenario it does not hold, stops instead
  of giving missing values
  ([\#398](https://github.com/NewGraphEnvironment/wet/issues/398),
  [\#406](https://github.com/NewGraphEnvironment/wet/issues/406);
  `research/pcic_scenarios.md`). The flows are published at
  `s3://fresh-bc/discharge_scenario/fwa/v1/`.

## wet 0.17.3

- No function changed. Two ways to better predict a stream’s temperature
  where there is no record were tested at up to 209 gauges held out in
  turn, and neither is taken. air2stream’s seasonal form misses a
  season’s degree days by about 5 °C-days less than the three-parameter
  form where glaciers feed the stream, under the 10 asked for
  ([\#331](https://github.com/NewGraphEnvironment/wet/issues/331)), and
  a measure of groundwater, the gauge’s own baseflow index or the
  published low-flow share, changes the error by under 1
  ([\#333](https://github.com/NewGraphEnvironment/wet/issues/333))
  (`research/station_temperature_fill.md`).

## wet 0.17.2

- No function changed. On the 53,833 main-flow segments (1.2 %) whose
  watershed polygon is measured further down the river, the water
  balance’s published depth of runoff is the one over the basin the
  polygon drains, and its flow there assumes that depth holds upstream.
  It nearly always does: of the 19,980 segments counted, where the
  balance is the default, the shipped fit applied to the ground above
  the segment gives a depth more than 10 % away from the published one
  on 2.2 %. The rule, set before any depth was read, asked for 10 % of
  them before the tables would be worth rebuilding for it
  ([\#388](https://github.com/NewGraphEnvironment/wet/issues/388);
  `scripts/segment_depth.R`, `data/checks/segment_depth_20260717.txt`;
  `research/discharge_publish.md`, “Flow on segments measured further
  down their river”).

## wet 0.17.1

- No function changed. The Fraser’s mean flows for 2011–2040, 2041–2070
  and 2070–2099 are built from PCIC’s gridded CMIP5 runs, six models
  under RCP 4.5 and RCP 8.5, and checked; they are not published yet
  ([\#382](https://github.com/NewGraphEnvironment/wet/issues/382),
  [\#398](https://github.com/NewGraphEnvironment/wet/issues/398)). The
  seasons change far more than the year does: by 2070–2099 under RCP 8.5
  the median of 73 gauges has 11.5 % more flow in the year, and 56 %
  less in August (`scripts/scenario_output.R`,
  `data/checks/scenario_output_20260717.txt`;
  `research/pcic_scenarios.md`).

## wet 0.17.0

- [`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md)
  keeps a river’s gauge on its river. Where the snap lands on a side
  channel or a connector, it moves to the nearest segment of the same
  river within 500 m whose upstream area is within 2 %; 29 of British
  Columbia’s HYDAT gauges move, the Quesnel River near Quesnel among
  them. `lake` is `NA` where a snap is refused, since it described a
  stream the gauge is not on
  ([\#361](https://github.com/NewGraphEnvironment/wet/issues/361),
  [\#345](https://github.com/NewGraphEnvironment/wet/issues/345)). The
  published flows and the stations they were fitted to do not change
  until the next HYDAT release’s refit.
- [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  leaves out two kinds of day that are not a stream’s flow. Five Mile
  Creek’s provincial record (`"08NH0001"`, and `"08NJ168"`, which it
  continues) reads far too high from 2 January 2021 to 25 April 2023 and
  is missing there
  ([\#321](https://github.com/NewGraphEnvironment/wet/issues/321)). A
  gauge whose provisional record is 0 on every day most likely reports
  level only, and its zeros are no longer returned as flow: one gauge,
  08MG022
  ([\#339](https://github.com/NewGraphEnvironment/wet/issues/339)).
- The day labels of provisional flows were checked against HYDAT at 267
  gauges, and none is a day off
  ([\#319](https://github.com/NewGraphEnvironment/wet/issues/319)).
  [`?wet_temp_daily`](https://newgraphenvironment.github.io/wet/reference/wet_temp_daily.md)
  now names the basins that keep UTC-7
  ([\#317](https://github.com/NewGraphEnvironment/wet/issues/317)).
- The flow departure scripts read Corkscrew Creek and Five Mile Creek as
  one record each with the provincial station that continues them
  ([\#316](https://github.com/NewGraphEnvironment/wet/issues/316)). In
  the article on streams with few gauges, Naver Creek’s ranges move by a
  few points and no conclusion changes.
- A pre-commit hook runs gitleaks on staged changes; contributors
  install it once per clone with
  `pre-commit install --allow-missing-config`. No function changed.

## wet 0.16.1

- No function changed. Giving air2stream a river’s flow does not make
  its water temperature better by enough to use. With each year held out
  in turn at 133 gauges, the best form with measured flow misses a
  growing season’s degree days by 125.3 °C-days, against 126.0 for the
  best form on air temperature alone, and every form does worse on the
  flow wet publishes per segment than that form does. The rule, set
  before any fit, asked for a gain of 10. The model for reaches with no
  station starts from the three-parameter form
  [`wet_temp_fill()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_fill.md)
  already fits
  ([\#325](https://github.com/NewGraphEnvironment/wet/issues/325);
  `scripts/temp_flow.R`, `data/checks/temp_flow_20260717.txt`;
  `research/station_temperature_fill.md`, “Does discharge explain the
  miss?”).

## wet 0.16.0

- The water balance’s published flow on a segment partway up a river is
  the flow there. On 53,833 main-flow segments (1.2 %) the Freshwater
  Atlas gives the segment a watershed polygon on its own line but
  measured further down the river, and the balance’s flow was the one at
  that polygon’s outlet. `q_m3s` on those segments is now the polygon’s
  depth of runoff over the segment’s own upstream area, by month and by
  day. The balance is the default on 20,497 of them, and on half of
  those its mean annual flow comes down by 14 % or more. The published
  segment rows carry a new column, `area_source` (`"mainflow_tree"` on
  the adjusted rows, `"polygon"` on every other). `runoff_mm`,
  `coverage`, `pick` and every `pcic_routed` row are as they were:
  routed PCIC on these segments waits on fwapg
  ([\#387](https://github.com/NewGraphEnvironment/wet/issues/387)). A
  flow table loaded into Postgres before this has to be dropped and
  loaded again. `scripts/segment_flow_compare.R` holds every row to the
  build before it
  ([\#374](https://github.com/NewGraphEnvironment/wet/issues/374)).

## wet 0.15.1

- No function changed. The two checks wet’s climate scenarios wait on
  have run (`scripts/scenario_basis.R`,
  `data/checks/scenario_basis_20260717.txt`). Of PCIC’s 18 routed CMIP6
  runs, 16 cover every outlet the 1981–2010 flow is built on, and
  TaiESM1’s two have nothing on the coast. In the Fraser, PCIC’s gridded
  CMIP5 runs give 1981–2010 flow close enough to build on, under both
  RCP 4.5 and RCP 8.5. No scenario is published yet
  ([\#382](https://github.com/NewGraphEnvironment/wet/issues/382)).
  `research/pcic_hydrology.md` is re-read against PCIC’s files
  ([\#205](https://github.com/NewGraphEnvironment/wet/issues/205)), and
  the coverage report says where GEOGLOWS v2 is scored
  ([\#355](https://github.com/NewGraphEnvironment/wet/issues/355)).

## wet 0.15.0

- [`wet_segment_traits()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_traits.md)
  gives a segment partway up a river its own upstream area. On 53,833
  main-flow segments (1.2 %) `log_area` was the area at the outlet of a
  watershed polygon coded further down the river, more than double the
  segment’s own on 7,415 of them; it is now the area at the segment,
  from the Freshwater Atlas’s main-flow tree, and a new column,
  `area_source`, says which area a row holds. The other seven traits are
  unchanged and still describe the polygon’s basin
  ([\#373](https://github.com/NewGraphEnvironment/wet/issues/373)). A
  `catchment` table loaded into Postgres before this has to be dropped
  and loaded again. The water balance’s published flow on those
  segments, and the `runoff_mm` beside routed PCIC’s, still stand on the
  polygon’s area
  ([\#374](https://github.com/NewGraphEnvironment/wet/issues/374)).

## wet 0.14.1

- No function changed. The province run and fit behind the published
  discharge, lost with the worktree that held them, were made again from
  their inputs, and `scripts/wb_run_published.R` finds them identical to
  what was published from the originals
  (`data/checks/wb_run_published_20260717.txt`,
  [\#370](https://github.com/NewGraphEnvironment/wet/issues/370)). The
  discharge build no longer stops on 41 changed files that no segment
  table reads, and a test traces the code the tables, the run and the
  fit are built from and fails if it reaches a listed file
  ([\#368](https://github.com/NewGraphEnvironment/wet/issues/368)).

## wet 0.14.0

- [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)
  takes the name of a published tree, `tree = "discharge"`,
  `"air_temperature"` or `"catchment"`, so a reader no longer needs a
  manifest’s address.
  [`wet_catalog_verify()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog_verify.md),
  which checks each part’s size and ETag against the manifest, and
  [`wet_catalog_digest()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog_verify.md),
  one md5 over a build’s parts, are exported
  ([\#363](https://github.com/NewGraphEnvironment/wet/issues/363)). On
  53,833 main-flow segments (1.2 %) the published upstream area, and the
  flow that rests on it, are those of a watershed polygon coded further
  down the river than the segment: `data/checks/segment_lut_area.txt`
  counts them,
  [`?wet_segment_traits`](https://newgraphenvironment.github.io/wet/reference/wet_segment_traits.md),
  [`?wet_segment_monthly`](https://newgraphenvironment.github.io/wet/reference/wet_segment_monthly.md)
  and
  [`?wet_segment_daily`](https://newgraphenvironment.github.io/wet/reference/wet_segment_daily.md)
  say so, and the published numbers have not changed
  ([\#364](https://github.com/NewGraphEnvironment/wet/issues/364)).

## wet 0.13.7

- No function changed. The three gauges in the whole-station water
  temperature baseline whose segment is a side channel or a connector
  (Quesnel River near Quesnel, Coquitlam River above Coquitlam Lake,
  Okanagan River at Penticton) are measured on the river’s own segment
  (`scripts/temp_baseline_own_line.R`): their catchment traits are the
  river’s already and no verdict changes, so the baseline stands
  ([\#351](https://github.com/NewGraphEnvironment/wet/issues/351)). The
  segments are filed against the station snap
  ([\#361](https://github.com/NewGraphEnvironment/wet/issues/361)). The
  Nechako logger NHG_01FW014 stays unplaced
  ([\#348](https://github.com/NewGraphEnvironment/wet/issues/348)).

## wet 0.13.6

- No function changed. `scripts/segment_traits_lib.R` now says that the
  air build reads its datum step from it, so an edit there stales both
  published trees, and gives the province’s measured shift. The
  catchment build’s point check, `trait_check_points()`, counts a
  missing or NA recomputed point as a difference, where an NA used to
  stop the check. The two published trees’ segment points are compared
  (`scripts/segment_point_trees.R`,
  `data/checks/segment_point_trees.txt`): all 4,907,441 segments are in
  both, and every point is equal. The catchment reader’s time over HTTPS
  is in `research/catchment_traits_segments.md`, and the research files
  say both trees are published
  ([\#308](https://github.com/NewGraphEnvironment/wet/issues/308),
  [\#302](https://github.com/NewGraphEnvironment/wet/issues/302),
  [\#249](https://github.com/NewGraphEnvironment/wet/issues/249),
  [\#344](https://github.com/NewGraphEnvironment/wet/issues/344)).

## wet 0.13.5

- No function changed. GEOGLOWS v2’s flow is scored at the calibration
  gauges beside TerraClimate’s runoff, the 1961–1990 runoff isolines,
  the held-out balance and routed PCIC, in the runoff products report
  rebuilt on the blended fit, under the amendment registered before any
  GEOGLOWS discharge was read (`scripts/runoff_products_compare.R`). At
  the 217 gauges matched to one of its reaches it runs a median 20 %
  below observed, high at the quarter of them with the least observed
  runoff and low at the quarter with the most.
  `research/runoff_products.md` states what terra’s exact extract costs
  on a projected CRS as it was measured, and
  `research/runoff_prior_art.md` is re-read against its sources
  ([\#299](https://github.com/NewGraphEnvironment/wet/issues/299),
  [\#244](https://github.com/NewGraphEnvironment/wet/issues/244),
  [\#258](https://github.com/NewGraphEnvironment/wet/issues/258),
  [\#265](https://github.com/NewGraphEnvironment/wet/issues/265)).

## wet 0.13.4

- No function changed. The whole-station water temperature baseline is
  scored at 28 logger sites outside the gauge network, which never
  train, under a rule registered first: its regression on catchment
  traits misses a season’s degree days there by 246 °C-days, against 294
  at the gauges, so the gauge score holds there, within the registered
  margin of 50. The sites are mostly on mid-sized streams, none on
  stream order 1 or 2
  ([\#253](https://github.com/NewGraphEnvironment/wet/issues/253)). Two
  Nechako loggers were placed on the wrong stream: `NHG_01FW006` moves
  to the larger stream beside it, and `NHG_01FW014`, whose coordinates
  settle no stream, is now unplaced
  ([\#295](https://github.com/NewGraphEnvironment/wet/issues/295)).

## wet 0.13.3

- No function changed. PCIC’s routed water temperature (hydromosaic’s
  `water_temp`) is scored at the stations against the whole-station
  baseline under a rule registered before any value was read
  (`scripts/channel_temp_rule.R`): on the paired years to 2012 it reads
  “too few to tell” at 7 natural stations, its degree-day error there
  more than twice the baseline’s, and the 9 CMIP6 models are not close
  enough in degree days to trust a change over time at the stations
  (`data/checks/channel_temp_compare.txt`,
  `research/pcic_channel_scale.md`). One shared, polite hydromosaic
  reader, `scripts/channel_scale_lib.R`, now serves the PCIC scripts,
  and its tests and the rule’s ship with the package’s tests
  ([\#240](https://github.com/NewGraphEnvironment/wet/issues/240),
  [\#219](https://github.com/NewGraphEnvironment/wet/issues/219)).

## wet 0.13.2

- No function changed. The whole-station water temperature baseline and
  its recovery run are run again on the water temperature archive as
  read on 2026-12-03, and the comparison with the Skeena network model
  on the fill as it now ships, which screens a reading beside a gap that
  is not water
  ([\#276](https://github.com/NewGraphEnvironment/wet/issues/276)).
  Their scripts read that read’s two caches and its validation scores,
  never the archive itself, and the reports name both caches.
  `CLAUDE.md` gives the archive’s station count from its 2026-12-14
  re-read, and the research index names the findings file’s logger
  sections
  ([\#312](https://github.com/NewGraphEnvironment/wet/issues/312)).

## wet 0.13.1

- No function changed. The articles, the README and the reports that
  read the published flow now read the blended build live since
  2026-12-15, where the water balance’s zone adjustment fades across a
  20 km band at zone lines. “Stream Discharge per Segment” says the
  adjustment beats raw precipitation less evapotranspiration on
  headwater basins by little and on nested ones by more, with the band’s
  width, and its scores move slightly (routed PCIC is closer at 176 of
  283 gauges; the balance’s yearly error 27.3 % on those gauges). The
  diagnostics behind the water balance’s research notes were rerun on
  it, the small-basin and licensed-use checks each under a dated
  amendment that states the new baselines: every registered verdict
  holds ([\#291](https://github.com/NewGraphEnvironment/wet/issues/291),
  [\#284](https://github.com/NewGraphEnvironment/wet/issues/284),
  [\#285](https://github.com/NewGraphEnvironment/wet/issues/285)).

## wet 0.13.0

- [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  loads the catchment traits (`catchment/fwa/v1/segment_traits`) into
  Postgres, as `catchment.fwa_v1_segment_traits` keyed on scenario,
  forcing, source and segment, each loaded part recorded in
  `catchment.wet_load`, so SQL readers can join the traits by segment; a
  load for some watershed groups holds only those groups
  ([\#274](https://github.com/NewGraphEnvironment/wet/issues/274)). The
  discharge tables load as before.

## wet 0.12.1

- No function changed. The article “Stream Temperature per Segment: How
  We Get There” now says what is built: the small-stream logger series,
  air temperature, catchment traits and mean daily flow at every
  segment, and the baseline’s result. Its chain diagram draws flow at
  every reach as an input to the network model, and it reads how the
  Nechako and Skeena network models used discharge
  ([\#326](https://github.com/NewGraphEnvironment/wet/issues/326)).

## wet 0.12.0

- [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  now continues two HYDAT gauges’ records with the provincial station at
  their site: Corkscrew Creek (08JC017, continued by 08JC0002) and Five
  Mile Creek (08NJ168, continued by 08NH0001). Each gauge stopped before
  the provincial record began, and the two measure the same flow under a
  rule registered before either was read
  ([\#227](https://github.com/NewGraphEnvironment/wet/issues/227)).
  Called with both `"hydat"` and `"bcenv"` in `sources`, the provincial
  days after the gauge’s last federal day come back under the HYDAT
  number, with `source` `"bcenv"` and the provincial `status`.
  [`wet_station_list()`](https://newgraphenvironment.github.io/wet/reference/wet_station_list.md)
  gains `continues_hydat`, naming the gauge a station continues. The
  live test of the HYDAT, provisional and real-time chain no longer
  fails on a day ECCC’s real-time feed holds nothing past the
  provisional archive, and an offline test holds the chaining without
  the network
  ([\#277](https://github.com/NewGraphEnvironment/wet/issues/277)).

## wet 0.11.3

- No function changed. The air temperature tree’s segment point is now
  taken to degrees by the datum step the catchment tree pins, so a
  segment’s point, and so its ERA5-Land cell near a cell edge, no longer
  depends on which PROJ grids the database ships, and both trees make a
  segment’s point the same way
  ([\#296](https://github.com/NewGraphEnvironment/wet/issues/296),
  [\#283](https://github.com/NewGraphEnvironment/wet/issues/283)).

## wet 0.11.2

- No change to the package’s functions. `research/discharge_publish.md`
  gains a subsection on reading wet’s mean annual discharge on link’s
  minimal network: the annual pick joins onto it by `linear_feature_id`,
  exactly, because link keeps each segment’s key on the pieces it breaks
  streams into. `scripts/discharge_network_join.R` checks the join, with
  coverage by edge type and per watershed group, in
  `data/checks/discharge_network_join_20260717.txt`
  ([\#292](https://github.com/NewGraphEnvironment/wet/issues/292)).
- The README’s ecosystem table lists peek.

## wet 0.11.1

- GEOGLOWS v2’s retrospective flow can now be scored at the calibration
  gauges under a registered amendment to the runoff products rule
  ([\#267](https://github.com/NewGraphEnvironment/wet/issues/267)).
  `scripts/runoff_products_rule.R` gains Amendment 1, which takes the
  yearly store’s 1981–2010 mean as runoff depth over each reach’s own
  drainage area and crosswalks each gauge to one TDX-Hydro reach (within
  1 km, drainage area within 10 %). `scripts/geoglows_crosswalk.R`
  matches 217 of 315 calibration gauges; most of the rest follow a
  regional offset in drainage area between TDX-Hydro and the FWA. No
  published value changes; the scoring itself comes in
  [\#297](https://github.com/NewGraphEnvironment/wet/issues/297).

## wet 0.11.0

- The water balance’s zone adjustment is blended across hydrologic zone
  lines ([\#263](https://github.com/NewGraphEnvironment/wet/issues/263),
  [\#44](https://github.com/NewGraphEnvironment/wet/issues/44)): each
  zone’s adjustment now fades into its neighbour’s across a 20 km band
  centred on the line instead of stopping at it, so the published runoff
  no longer steps where two zones meet. The median change in adjustment
  between neighbouring cells across a zone line falls from 148 mm to 6
  mm, and the held-out error is within a fraction of a point of the
  previous fit’s (headwater 30.6 % against 30.7 %, nested 17.8 % against
  17.6 %). It was refitted on a new province run and accepted under a
  rule registered before that run (`scripts/wb_refit_accept.R`); the
  AET, the pooled-zone choice, the donor monthly shares and the daily
  shape were chosen again by their own rules and came out as before. The
  segment tables are rebuilt on it, moving the default `pick` at 10,656
  of 4.5 million segments, most of them to routed PCIC
  ([\#266](https://github.com/NewGraphEnvironment/wet/issues/266)).

## wet 0.10.0

- [`wet_temp_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_daily.md)
  reads a second small-stream logger series, Fisheries and Oceans
  Canada’s Upper Bulkley River loggers (18 sites, 2016-2025, hourly, ODC
  PDDL), as ids `"UBR_<site alias>"` with `sources = "ubr"`
  ([\#251](https://github.com/NewGraphEnvironment/wet/issues/251)).
  Their files are copied into wet’s cache by hand, since the catalogue
  refuses automated agents, and wet never requests them. Their stamps
  follow each deployment’s own clock, Pacific local time or a fixed
  offset, so a tracked clock table puts every reading in UTC; the 4,650
  of 744,065 readings whose clock no rule settles, whose local stamp
  falls in the hour a clock change skips or repeats, or that land on one
  instant with another reading, are left out.

## wet 0.9.0

- Eight catchment traits on every Freshwater Atlas stream segment
  ([\#249](https://github.com/NewGraphEnvironment/wet/issues/249)):
  [`wet_segment_traits()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_traits.md)
  reads, for any segment, the traits the whole-station temperature
  baseline predicts from (upstream mean elevation, easting, northing,
  snowmelt date and peak snow water equivalent; log upstream area;
  glacier and lake cover), computed as they are at the stations, at the
  fundamental watershed the Freshwater Atlas gives the segment, with the
  segment’s midpoint as the point a prediction is made at, from a new
  tree, `catchment/fwa/v1`. A segment whose traits cannot stand as its
  own is flagged, not dropped: no watershed, another line’s watershed,
  or an upstream area partly outside BC or off the grid the means are
  taken over. `scripts/segment_traits.R` builds and checks the tree; at
  the baseline’s 209 stations its traits equal the station recipe’s. The
  upload waits on anonymous reads for the new prefix.

## wet 0.8.0

- [`wet_temp_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_daily.md)
  returns the same numbers on every read: it now takes its hourly and
  daily means as ordered sums, which made a whole read of the archive
  about twice as slow (17 to 35 s) and every file built on the daily
  means comparable by checksum
  ([\#224](https://github.com/NewGraphEnvironment/wet/issues/224)).
- [`wet_temp_fill()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_fill.md)
  gains `screen`, on by default: the last observed day before a gap, or
  the first after it, is left out of the fit and filled with the gap
  when its departure from air2stream jumps beyond 4 of the station’s own
  spread while the pool’s peers hold steady (a station that would be
  left too short to fit keeps its days), so a logger lifted out of the
  stream no longer sets where the fill begins. What it drops is listed
  in the attribute `screened`. The rule was registered in
  `scripts/temp_edge_rule.R` before it was scored; on the fill’s
  held-out validation it moved no shape’s mean daily error by more than
  0.004 °C or its GSDD error by more than 0.22 °C-days, and on the
  archive it drops 63 days at 29 of 255 stations
  ([\#222](https://github.com/NewGraphEnvironment/wet/issues/222)).
  `screen = FALSE` gives the previous fill exactly.
- The fill’s validation reads the archive once on a pinned date, keeps
  the Petitot River now that cd’s daily cube reaches 60.05° N
  ([\#247](https://github.com/NewGraphEnvironment/wet/issues/247)), and
  is rerun: 1,005 station-years at 258 stations. The temperature
  article’s year at Simpson Creek is the screened fill, and its bundle
  rebuilds byte for byte
  ([\#236](https://github.com/NewGraphEnvironment/wet/issues/236)).

## wet 0.7.3

- No change to the package’s functions. The Maxan Creek article
  (`vignettes/short-record-flow.Rmd`) now opens its section on how five
  summers can say anything with the test both routes were put through:
  years of a gauge’s record are hidden, predicted from other gauges and
  compared with what the gauge measured. It also says that its scores,
  the medians over the left-out gauges and the 0.92 and 0.59 on Maxan’s
  own five summers alike, compare the year-to-year pattern of
  departures, each series centred on its own mean, not the level of flow
  ([\#268](https://github.com/NewGraphEnvironment/wet/issues/268),
  [\#248](https://github.com/NewGraphEnvironment/wet/issues/248)).

## wet 0.7.2

- No change to the package’s functions. The water balance’s two
  candidate fixes for its zone adjustment are scored under a rule
  registered before their numbers (`scripts/wb_zone_candidates.R`,
  [\#199](https://github.com/NewGraphEnvironment/wet/issues/199),
  [\#209](https://github.com/NewGraphEnvironment/wet/issues/209)):
  blending each zone’s adjustment across a 20 km band at zone lines
  passes, cutting the step between neighbouring cells across a zone line
  from a median 148 mm to 6 mm with headwater and nested error within a
  fraction of a point of the shipped fit’s, and its refit and republish
  is [\#263](https://github.com/NewGraphEnvironment/wet/issues/263); a
  catchment-trait regression does not enter, since the trait check with
  slope and solar exposure added stays undecided. Blending raises the
  median error at gauges under 100 km² from +14.3 % to +16.5 %, so the
  small-basin bias stays open. The dry-interior term check reruns under
  the current PCIC fetch, every value unchanged
  ([\#226](https://github.com/NewGraphEnvironment/wet/issues/226)).

## wet 0.7.1

- Hakai Institute’s four other Calvert and Hecate island watersheds are
  stations of their own
  ([\#233](https://github.com/NewGraphEnvironment/wet/issues/233)):
  [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  reads WTS693, WTS708, WTS819 and WTS1015 under those numbers
  (`sources = "hakai"`), 2013–2019, and `wet_station_list("hakai")`
  lists them. Each has 5–6 complete Chinook-window years; all four are
  `unknown` for regulation, since their names give no stream to place
  them on. The other 257 stations’ regulation statuses are unchanged. A
  newer pin of the province’s files waits: the province has not
  republished its 2019–2021 archive, so a new copy would not bring the
  revised 2021 months
  ([\#232](https://github.com/NewGraphEnvironment/wet/issues/232)).

- [`wet_temp_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_daily.md)
  reads small-stream logger records beside the ECCC gauges
  ([\#235](https://github.com/NewGraphEnvironment/wet/issues/235),
  [\#215](https://github.com/NewGraphEnvironment/wet/issues/215)). The
  first series is UNBC’s Northern Hydrometeorology Group’s Nechako
  loggers (32 sites, 2019–2024, 15-minute readings, CC BY 4.0 on
  Zenodo), ids `NHG_<site code>`, fetched once and held to Zenodo’s
  checksums; `sources =` names what is read. Logger days are made as
  gauge days are, then screened for stuck sensors, deployment ends and
  days a logger read air, under thresholds registered before any logger
  day was screened (`research/station_water_temperature.md`). The series
  holds 30 complete growing seasons at 22 sites; 28 sites are placed on
  the Freshwater Atlas and its main-flow tree, and each carries the
  sub-drainage that pools it with its ECCC neighbours in
  [`wet_temp_fill()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_fill.md).

- Daily air temperature on every Freshwater Atlas stream segment
  ([\#216](https://github.com/NewGraphEnvironment/wet/issues/216)).
  [`wet_air_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_air_daily.md)
  reads a segment’s daily mean, maximum and minimum from a new published
  tree, `air_temperature/fwa/v1`: `segment_cell` gives every segment the
  ERA5-Land cell whose series it reads, and `cell_daily` holds each used
  cell’s days from 1950, copied unchanged from cd’s daily cube. A
  segment takes the cell cd gives its midpoint, or, where that cell has
  no data, the nearest of the eight cells around it that has; a segment
  with no cell is listed, not dropped. The result is what
  [`wet_temp_fill()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_fill.md)
  takes as `air`. `scripts/air_publish.R` builds and checks the tree;
  `scripts/air_station_check.R` holds it to cd at the temperature
  stations. The cell’s elevation is not given yet
  ([\#246](https://github.com/NewGraphEnvironment/wet/issues/246)).

## wet 0.7.0

- Swift Creek and Naver Creek now also run under their own stocks’ cited
  chinook windows, the upper Fraser’s (UFRA) and the Cottonwood’s
  (COTR), beside the Bulkley’s
  ([\#182](https://github.com/NewGraphEnvironment/wet/issues/182)). Four
  new site and snow reports were added, and the comparison article
  reports both streams under their own windows: each stream’s
  spawning-window drop barely moves (Swift −15 %, Naver −35 %), and
  neither range clears no change. `data-raw/life_history_data.R` reads
  knowledge’s life history table at a475dfe7, and `lh_pin_guard()` stops
  the read if any Bulkley or Morice window would move. The article’s
  limits now say the Fraser windows’ edges are survey estimates.

## wet 0.6.0

- [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  reads Hakai Institute’s published discharge package
  (`sources = "hakai"`,
  [\#192](https://github.com/NewGraphEnvironment/wet/issues/192)): at
  three Calvert and Hecate island watersheds (H08KC0626, H08KC0703,
  H08KC0844), its 2014–2019 days continue the provincial records that
  begin in October 2021, under the provincial number, as the Water
  Tool’s gauges continue theirs. A day is a Pacific Standard Time day of
  at least 20 of Hakai’s hourly means, `"approved"` where Hakai accepted
  every hour after quality control (its level 2). The file is fetched
  once from the package’s pinned commit (CC-BY 4.0). H08KC0703 now has 7
  complete Chinook-window years instead of 2.
  [`wet_station_list()`](https://newgraphenvironment.github.io/wet/reference/wet_station_list.md)
  takes `"hakai"` too.
- The province’s Aquarius portal shows the pinned provincial files equal
  its series from October 2021 to May 2026 wherever the portal logs on
  the hour; January–September 2021 has since been revised at four of
  five stations, the portal holds months the pin lacks at four stations,
  and spans where a logger records off the hour were not compared
  (`scripts/station_sources_portal.R`,
  [\#190](https://github.com/NewGraphEnvironment/wet/issues/190); the
  newer pin is
  [\#232](https://github.com/NewGraphEnvironment/wet/issues/232)).

## wet 0.5.2

- No change to the package’s functions. Water temperature at a station
  with no record is scored under a rule registered before any score
  (`scripts/temp_baseline.R`,
  [\#213](https://github.com/NewGraphEnvironment/wet/issues/213)): with
  a whole station held out, air2stream parameters predicted from
  catchment traits miss growing-season degree days by about 295 °C-days
  at 209 stations, against 97 with a station’s own parameters and 413
  for the population mean, which is not close under the rule
  (`research/station_temperature_fill.md`). Network kriging on the same
  holdout is
  [\#223](https://github.com/NewGraphEnvironment/wet/issues/223).

## wet 0.5.1

- A new article, Stream Temperature per Segment: How We Get There, shows
  in four figures what growing-season degree days are, where water
  temperature is measured in one basin, and the steps from stations to
  every stream reach
  ([\#220](https://github.com/NewGraphEnvironment/wet/issues/220)). No
  change to the package’s functions.

## wet 0.5.0

- [`wet_runoff_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_runoff_monthly.md)
  and
  [`wet_pcic_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_pcic_monthly.md)
  give a PCIC gridded run’s mean monthly totals;
  [`wet_pcic_fetch()`](https://newgraphenvironment.github.io/wet/reference/wet_pcic_fetch.md)
  reads its HTTP status, waits when PCIC asks it to, and refuses a
  download whose days are not the ones asked for
  ([\#169](https://github.com/NewGraphEnvironment/wet/issues/169),
  [\#5](https://github.com/NewGraphEnvironment/wet/issues/5)).
  `inst/cartography/wet_coverage.csv` records which product covers each
  watershed group.

## wet 0.4.45

- No change to the package’s functions;
  [`wet_station_list()`](https://newgraphenvironment.github.io/wet/reference/wet_station_list.md)
  and
  [`wet_station_select()`](https://newgraphenvironment.github.io/wet/reference/wet_station_select.md)
  say what the test below found. The natural stations outside HYDAT
  ([\#211](https://github.com/NewGraphEnvironment/wet/issues/211),
  [\#202](https://github.com/NewGraphEnvironment/wet/issues/202)) were
  tested as departure donors under a rule registered before any score
  (`scripts/departure_donors_rule.R`, report
  `data/checks/departure_donors_20260717_20261028.txt`). None holds the
  10 years of 1981–2010 record a baseline needs, so the 33 with at least
  3 complete window-years through 2024 were each given one estimated
  from HYDAT gauges; held out at HYDAT’s gauges, they made the carried
  migration-window departure worse (median paired difference in RMSE
  +0.032 leave-one-gauge-out, +0.015 leak-free, against a bar of −0.01).
  Donor selection stays HYDAT-only, and no site report moves.

## wet 0.4.44

- [`wet_station_list()`](https://newgraphenvironment.github.io/wet/reference/wet_station_list.md)’s
  `regulation` is now each station’s status from what sits upstream of
  it: natural, regulated or unknown
  ([\#196](https://github.com/NewGraphEnvironment/wet/issues/196),
  [\#191](https://github.com/NewGraphEnvironment/wet/issues/191)). Of
  the 257 provincial and Water Tool stations, 75 are natural, 110
  regulated and 72 unknown, from BC’s dam register and water rights
  licences placed upstream on the Freshwater Atlas under a rule
  registered before it was applied (`scripts/station_regulation.R`,
  report `data/checks/station_regulation_20261028.txt`). A station is
  regulated where its name says so, an active dam in the register’s
  regulated classes sits upstream, or licensed use or storage is at
  least 10 % of the segment’s published mean annual flow; unknown where
  it cannot be placed, part of its basin is outside BC, or a power
  licence or one that states no volume draws upstream. The licence
  layer’s terms allow only values wet computes to ship.
  [`wet_station_select()`](https://newgraphenvironment.github.io/wet/reference/wet_station_select.md)
  stays HYDAT-only; using the natural stations as donors is
  [\#202](https://github.com/NewGraphEnvironment/wet/issues/202).

## wet 0.4.43

- [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  reads the BC Water Tool’s third-party gauges
  (`sources = "bcwatertool"`,
  [\#144](https://github.com/NewGraphEnvironment/wet/issues/144),
  [\#195](https://github.com/NewGraphEnvironment/wet/issues/195)): 46
  stations from regional districts, industry, BC Hydro, the Regulator
  and research projects, from a pinned snapshot of the Tool’s daily
  files, listed by
  [`wet_station_list()`](https://newgraphenvironment.github.io/wet/reference/wet_station_list.md)
  beside the provincial network. Where a Tool gauge sits at a provincial
  station’s site, its days before the provincial record begins continue
  that record under the provincial number (BC Conservation Foundation’s
  2012–2015 years at three Vancouver Island stations). These stations
  are records and held-out tests, not donors, until their regulation is
  known.

## wet 0.4.42

- No change to the package’s functions. The water balance’s small-basin
  error is diagnosed under a rule registered before any check ran
  (`scripts/wb_small_basin.R`,
  [\#176](https://github.com/NewGraphEnvironment/wet/issues/176),
  [\#188](https://github.com/NewGraphEnvironment/wet/issues/188)): its
  +14 % median at gauges under 100 km² comes in with the zone
  adjustment, where raw P − AET is +1.9 %. WALLY’s zone regressions are
  compared desk-side at a pinned commit (`scripts/wally_compare.R`,
  `research/wally.md`,
  [\#178](https://github.com/NewGraphEnvironment/wet/issues/178)), and
  `research/monthly_error.md` is arranged by subject
  ([\#185](https://github.com/NewGraphEnvironment/wet/issues/185)). The
  candidate fixes are filed as
  [\#199](https://github.com/NewGraphEnvironment/wet/issues/199).

## wet 0.4.41

- [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
  reads the province’s non-integrated hydrometric stations
  ([\#179](https://github.com/NewGraphEnvironment/wet/issues/179)):
  given a provincial number (`"08EE0001"`), it returns that station’s
  daily flow from a pinned snapshot of the province’s hourly files
  (`sources = "bcenv"`). Days above a plausibility bound measured on
  HYDAT, per WSC sub-drainage, are dropped; a day with any ungraded hour
  is `"unchecked"`, and `frac_provisional` now counts every status but
  `"approved"`. Under the survey’s own rules the reader reproduces it
  ([\#123](https://github.com/NewGraphEnvironment/wet/issues/123),
  [\#142](https://github.com/NewGraphEnvironment/wet/issues/142)). These
  stations are records and held-out tests, not donors, until their
  regulation is known
  ([\#191](https://github.com/NewGraphEnvironment/wet/issues/191)).
- duckdb 1.2.0 or later is required.

## wet 0.4.40

- [`wet_segment_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_monthly.md)
  and
  [`wet_segment_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_daily.md)
  return `pick`, a logical column last: `TRUE` where the source is the
  segment’s default, `NA` on a missing segment’s rows and, from fwapg’s
  table, on every row
  ([\#177](https://github.com/NewGraphEnvironment/wet/issues/177)). The
  two guards that hold a publish to the code its tables were built from,
  in `scripts/discharge_publish.R` and `scripts/segment_daily_output.R`,
  now exclude one shared list of files no table reads,
  `scripts/discharge_publish_own.R`, which gains the readers and the
  chinook-site and departure code
  ([\#171](https://github.com/NewGraphEnvironment/wet/issues/171)).

## wet 0.4.39

- Departures at the chinook sites can be borrowed from the gauges whose
  years PCIC’s model says move most like the stream’s
  ([\#147](https://github.com/NewGraphEnvironment/wet/issues/147),
  [\#167](https://github.com/NewGraphEnvironment/wet/issues/167)). Each
  site report gains a section 6 that scores `covariance_pick` against
  the five nearest gauges at the box’s PCIC-covered gauges, under a rule
  registered before any run; it ships at Maxan, Naver and Gosnell
  creeks, and Swift Creek keeps the nearest. The comparison article
  carries each stream’s shipped route, says in plain words how donors
  are chosen, and states Maxan’s 10-year 1951–1980 base;
  [`wet_departure_carry()`](https://newgraphenvironment.github.io/wet/reference/wet_departure_carry.md)’s
  help page gains the step-by-step. PCIC’s per-year files now come from
  a per-machine cache filled from the public bucket, each file kept only
  at its `pcic.series` size, with `WET_PCIC_YEARS` still naming any
  other directory
  ([\#135](https://github.com/NewGraphEnvironment/wet/issues/135)).

## wet 0.4.38

- The README’s Ecosystem table lists crate, the canonical schemas and
  provenance receipts wet’s published build writes through.

## wet 0.4.37

- Article maps rebuild byte for byte, and the article bundles read the
  live build
  ([\#165](https://github.com/NewGraphEnvironment/wet/issues/165)).
  `scripts/vignette_map_lib.R` takes lakes and stream segments from
  fresh’s fetchers, orders every query and aggregate, sorts names by
  radix and simplifies polygons in sf: PostGIS’s
  `ST_SimplifyPreserveTopology()` under GEOS 3.9.0 drew the same lake
  differently on repeated calls in one session
  (`research/map_rebuild.md`). `vm_write()` leaves a committed map
  untouched when a rebuild changes nothing
  ([\#155](https://github.com/NewGraphEnvironment/wet/issues/155)).
  `data-raw/segment_vignette_data.R` runs the segment article’s group
  recipe from the article itself and refuses unless it returns the
  published picks, and the data scripts install httpfs before loading it
  ([\#74](https://github.com/NewGraphEnvironment/wet/issues/74)). The
  bundles carry the live build’s receipt. Routed PCIC is now picked on
  99 % of the Nechako Reservoir groups’ segments, so the article no
  longer names the Nechako. The README’s Ecosystem table is rendered
  from the shared package registry, with links to published sites
  ([\#97](https://github.com/NewGraphEnvironment/wet/issues/97)), and
  [`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md)’s
  docs say why it uses `fwa_indexpoint()`
  ([\#55](https://github.com/NewGraphEnvironment/wet/issues/55)).

## wet 0.4.36

- Each published discharge build now records itself, and the fit is
  published with it
  ([\#164](https://github.com/NewGraphEnvironment/wet/issues/164)). The
  build writes crate’s provenance receipt, `receipt.json`, beside
  `manifest.json`. The manifest stays at `manifest_version = 1` and
  gains optional `receipt` and `fit` entries, which
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)
  returns as attributes and an older wet ignores
  ([\#161](https://github.com/NewGraphEnvironment/wet/issues/161); crate
  is in Suggests). `fits.rds` and each watershed group’s sample are
  published as parquet under `discharge/fwa/v1/fit/`, so
  `WET_GROUP_FROM=published Rscript scripts/segment_group.R <WSG>`
  rebuilds one group on a machine without the province run, given a
  checkout holding the build’s commit
  ([\#160](https://github.com/NewGraphEnvironment/wet/issues/160)).
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  records each loaded part in `discharge.wet_load` inside the load’s
  transaction, keyed by dataset, scenario and part. The table comment is
  unchanged
  ([\#88](https://github.com/NewGraphEnvironment/wet/issues/88)). The
  manifest’s daily description now names the February fold beside the
  clamp
  ([\#108](https://github.com/NewGraphEnvironment/wet/issues/108)). The
  live build’s 512 parts are byte-identical to the previous build’s.

## wet 0.4.35

- One refit chain for six changes that each staled the fit
  ([\#163](https://github.com/NewGraphEnvironment/wet/issues/163)). The
  CGIAR AET crop is cached under its archives’ md5s, checked against
  figshare’s on a rebuild, and the GLO-90 DEM under its tiles’ ETags, so
  a revised upstream source rebuilds them
  ([\#23](https://github.com/NewGraphEnvironment/wet/issues/23)). The
  climr check against ECCC normals averages only the 30 observed years
  ([\#51](https://github.com/NewGraphEnvironment/wet/issues/51)).
  `scripts/wb_run_compare.R` compares two province runs file by file and
  exits 1 on any difference
  ([\#24](https://github.com/NewGraphEnvironment/wet/issues/24)); the
  rerun under the rekeyed inputs equalled the previous run in every
  file, and every tracked fit report reproduced byte for byte
  ([\#21](https://github.com/NewGraphEnvironment/wet/issues/21)).
  `wet_donor_mean()` treats a donor within `1e-9 * median(d)` of a row
  as the row itself, so a calibration gauge keeps its own shares when
  its upstream means differ in their last bits, and one group’s rebuild
  now matches every published row
  ([\#158](https://github.com/NewGraphEnvironment/wet/issues/158)). The
  water-balance gate also scores nested gauges, where the main stems
  are, under a rule registered before it was scored; the shipped zone
  adjustment is kept by its 1.0-point margin, and the per-fit override
  is retired
  ([\#47](https://github.com/NewGraphEnvironment/wet/issues/47)). The
  published routed PCIC flow moved to fwapg’s rebuild that places the
  Nechako Reservoir: picks moved on 59,206 segments, and routed annual
  error at 290 gauges fell from 24.2 to 23.1 %.

## wet 0.4.34

- One watershed group’s balance rows and pick can now be rebuilt alone
  from the shipped fit, in about 20 seconds instead of a province run
  ([\#157](https://github.com/NewGraphEnvironment/wet/issues/157)).
  [`wet_ws_reach()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_reach.md)
  finds the polygons a group’s upstream sums need, cut from the
  upstream-closed set under the group’s roots
  ([`wet_ws_closure()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_closure.md),
  [`wet_ws_roots()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_roots.md));
  `scripts/segment_group.R <WSG>` builds over that set and compares
  every row with the published product. SALR matches it exactly; BULK
  matches except at 11 calibration-gauge watersheds in months 1–12, by
  up to 5.8e-5 relative, where the donor shares’ exact-zero distance
  test turns on the last bits of the upstream means
  ([\#158](https://github.com/NewGraphEnvironment/wet/issues/158)).
  Publishing the fit, so the build runs anywhere, is
  [\#160](https://github.com/NewGraphEnvironment/wet/issues/160).

## wet 0.4.33

- Maxan Creek now runs from its row of the Chinook site table, like
  Swift, Naver and Gosnell creeks, so the record extension, the borrowed
  departures and the snow regression have one code path
  ([\#146](https://github.com/NewGraphEnvironment/wet/issues/146)). The
  two Maxan pilot scripts are retired. Their reports stay as the record,
  and the site runs must reproduce them line by line before writing
  anything (`tests/testthat/test-departure_site_parity.R`). The
  short-record article’s data now come from the site run, with the same
  values.

## wet 0.4.32

- The two flow-change articles now say what each does
  ([\#152](https://github.com/NewGraphEnvironment/wet/issues/152)), at
  unchanged addresses. “Measured Stream Flow Against Its 1981–2010
  Normal: Two Long-Record Gauges” compares 2016–2025 at Buck Creek and
  the Bulkley near Houston with the 1981–2010 normal, cited as a WMO
  standard normal and as the period `wet`‘s published flows are normals
  of; mean flow was 5–48 % below normal in every window, and every
  window at both gauges was below normal in each year from 2023.
  “Rebuilding Stream Flow History Where Gauges Are Few” compares
  1951–1980, the decades before warming sped up, with 2016–2025 at
  Maxan, Swift, Naver and Gosnell creeks, and adds the lowest seven-day
  flow and snow: peak snow over each catchment held 6–9 % less water and
  melted 9–16 days earlier. Both articles define the chinook salmon life
  history timing window from what the fish do. A resampled range is
  called a 90 % range only where its coverage, measured on simulated
  no-change series, reaches 0.87
  (`scripts/departure_interval_coverage.R`). All three articles’
  references are now written by `data-raw/vignette_bib.R`.

## wet 0.4.31

- The “Chinook Flow at Two Stations” article is now “How Stream Flow Has
  Departed from Its 1981–2010 Normal: A Case Study”
  ([\#145](https://github.com/NewGraphEnvironment/wet/issues/145)), and
  its old address redirects to it. It opens with the answer: over
  2022–2026, mean flow in the chinook salmon migration and spawning
  windows at Buck Creek and the Bulkley near Houston was 25–62 % below
  its 1981–2010 normal. It then shows where the gauges are, each
  window’s flow in each of the last five years, the mean and median day
  over the whole year and over July to October, and each window’s change
  in mean flow. The trend tests and the year-by-year strip are gone. Its
  references are written by a new `data-raw/vignette_bib.R` from each
  package’s own [`citation()`](https://rdrr.io/r/utils/citation.html)
  and the Zotero group library.

## wet 0.4.30

- The “Monthly Flow per Segment” article is merged into “Stream
  Discharge per Segment”, one article for the yearly, monthly and daily
  values
  ([\#149](https://github.com/NewGraphEnvironment/wet/issues/149)); the
  old address redirects to it. It opens with a province map of which
  source gives each river’s default flow, scores routed PCIC and the
  held-out water balance on the same 279 gauges in one table (and the
  balance on all 315), shows both sources through the year at three
  Bulkley gauges with the chinook salmon life history timing windows,
  and says what reading a timing window from monthly means rather than
  the published days costs. Routed PCIC is described at a high level,
  with VIC-GL, Raven and the `fwapg` fork’s notes cited, and every
  package the article uses is cited inline from
  `vignettes/segment-discharge.bib`. A build check for a claim the
  article no longer made is gone
  ([\#80](https://github.com/NewGraphEnvironment/wet/issues/80)).

## wet 0.4.29

- A new article, “How Stream Flow Has Changed Where Gauges Are Few”,
  runs the Maxan Creek method at three more Chinook streams, fixed in
  advance: Swift Creek (08KA012) and Naver Creek (08KE014), extended
  from short records, and Gosnell Creek in the Morice, which has no
  gauge
  ([\#126](https://github.com/NewGraphEnvironment/wet/issues/126)). The
  spawning-window drop and the flat migration window hold at all three.
  Carried spawning-window mean flow fell 12 % at Swift, 41 % at Naver
  and 35 % at Gosnell, against 46 % at Maxan. The method travels less
  well: record extension fails in the sparse upper Fraser box, and the
  borrowed departures score below the 0.5 bar in the spawning window
  everywhere. The article takes the Maxan article’s place in the
  Articles menu and the README; the Maxan article is still built at its
  address. The streams are keyed on a site table,
  `scripts/departure_sites.csv`, read by `scripts/departure_site.R` and
  `scripts/departure_site_snow.R` (`research/chinook_sites.md`).

## wet 0.4.28

- The Maxan Creek article’s opening now says how Chinook use the upper
  Bulkley through the year: adults spawn in August and September, the
  eggs stay in the gravel until the fry emerge in spring, and the young
  rear in the river and its spawning creeks, Maxan Creek among them
  (Gottesfeld and Rabnett 2007, pp. 29 and 355). Its map draws and
  labels Foxy Creek, Maxan’s tributary, and labels Maxan Lake, the two
  ends of the creek’s spawning reach. The snow figure is gone, and its
  paragraph stays. The limits section, now “Where could it be wrong?”,
  says how each filled year is made and that the Bulkley at Quick also
  takes in the Morice River.

## wet 0.4.27

- The Maxan Creek article now opens with two sentences on chinook
  spawning there: DFO’s spawner surveys found them in some years between
  the late 1980s and the early 2000s, and Gottesfeld and Rabnett (2007)
  suggest where the main spawning grounds lie and note the creek’s low
  flows. Both sources are cited, and the article’s body-prose cap rises
  from 600 to 800 words. The fuller account waits on a per-stream table
  of salmon records
  ([\#137](https://github.com/NewGraphEnvironment/wet/issues/137)).

## wet 0.4.26

- A new article, “Chinook Flow at a Short-Record Stream”, shows how flow
  in two Chinook windows has changed at Maxan Creek, gauged for only
  five summers: the rest of its years filled from nearby gauges, and the
  window flows set beside each year’s snow. Its spawning-window flow
  fell by more than half from 1931–1980 to 2011–2024
  ([\#130](https://github.com/NewGraphEnvironment/wet/issues/130)). The
  four articles now cite the Freshwater Atlas, upstream `fwapg` and New
  Graph’s fork of it separately, the fork only where it places PCIC’s
  routed flow.

## wet 0.4.25

- [`wet_routed_years()`](https://newgraphenvironment.github.io/wet/reference/wet_routed_years.md)
  routes PCIC’s per-year sub-basin days to segments, and
  [`wet_departure_carry()`](https://newgraphenvironment.github.io/wet/reference/wet_departure_carry.md)
  can weight donors by PCIC’s modelled covariance
  ([\#122](https://github.com/NewGraphEnvironment/wet/issues/122)).
  `scripts/departure_pcic.R` found donors picked by that covariance
  carry departures best (median held-out NSE 0.72, against 0.67 for the
  nearest donors). PCIC’s own per-year departures (0.48) and a blend of
  the two (0.71) do not ship (`research/pcic_hydrology.md`).

## wet 0.4.24

- `scripts/station_snap_sweep.R` measures what
  NewGraphEnvironment/fwapg#41’s `fwa_indexpoint()` rework changes on
  [`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md)’s
  path ([\#127](https://github.com/NewGraphEnvironment/wet/issues/127)).
  It does not migrate the database: it tries the migration inside a
  transaction that is rolled back, through the internal
  `wet_pg_trial()`. Over HYDAT 2026-07-17’s 490 stations only 08KD006’s
  snap moves, to the upper segment at the vertex it is tied on
  (watershed 8483126 → 7713002, accepted either way).
  `fwa_locatealong()` places every candidate measure (114 missed before,
  110 of them at stream heads), and two picked catchments that came back
  empty or raised an error come back. Live tests pin four cases. They
  skip on an older database, run against the migration under
  `WET_FWAPG_TRIAL`, and fail under `WET_FWAPG_CURRENT=true`. The report
  is `data/checks/station_snap_sweep_20260717.txt`. The shipped stations
  file and fit stay as they are until the next HYDAT release’s refit.

## wet 0.4.23

- [`wet_snow_annual()`](https://newgraphenvironment.github.io/wet/reference/wet_snow_annual.md)
  returns each year’s ERA5-Land snow from cd’s annual layers, such as
  peak snow water equivalent and the 50 % melt date, over one
  watershed’s dissolved polygons, 1950–2025
  ([\#121](https://github.com/NewGraphEnvironment/wet/issues/121)). Its
  example reads Maxan Creek’s outline and cd’s layers, bundled in
  `inst/extdata/snow_pilot/`. `scripts/departure_snow.R` regresses the
  Maxan pilot’s Chinook window flows on them: more peak snow and a later
  melt mean more migration-window flow at every series, and snow
  explains almost nothing in the spawning window
  (`research/station_flow_departure.md`).

## wet 0.4.22

- Two functions estimate window flow at a site with a short record or
  none ([\#120](https://github.com/NewGraphEnvironment/wet/issues/120)).
  [`wet_window_extend()`](https://newgraphenvironment.github.io/wet/reference/wet_window_extend.md)
  extends a short record of window statistics from the nearest
  long-record donors that cover each year (OLS, MOVE.1 or a ratio of
  means), with an interval per year.
  [`wet_departure_carry()`](https://newgraphenvironment.github.io/wet/reference/wet_departure_carry.md)
  carries donors’ log departures, each from the donor’s own 1981–2010
  mean, onto a site. `scripts/departure_pilot.R` chose OLS under a rule
  registered before any candidate existed, and found carried departures
  usable (median held-out NSE 0.63 on the Chinook migration-window mean,
  against 0.5 set in advance). At Maxan Creek (08EE018), extended to
  1931–2024 from five gauged years, the spawning-window mean was 56 %
  lower in 2011–2025 than before 1981 (90 % interval −73 % to −28 %).
  The report is `data/checks/departure_pilot_20260717.txt`.

## wet 0.4.21

- After an upload, `scripts/discharge_publish.R` (`WET_PUBLISH=1`)
  rewrites the publish report’s live-build line itself once its
  anonymous verify passes, so no second BUILD follows a republish
  ([\#117](https://github.com/NewGraphEnvironment/wet/issues/117)). The
  report now records the md5 of its own tree’s parts and of the live
  parts (`wet:::wet_catalog_digest()`). PUBLISH uploads a tree only
  under a committed report naming that tree’s md5, and the vignette data
  scripts refuse a report that names the live commit and part count but
  describes other parts
  ([\#94](https://github.com/NewGraphEnvironment/wet/issues/94)).

## wet 0.4.20

- The published discharge is rebuilt on the first province run under
  [\#76](https://github.com/NewGraphEnvironment/wet/issues/76)’s
  order-free sums (`92b893c4da`), with the fit refit on it: every
  decision is unchanged and every value moved by rounding only (at most
  7.2e-11 relative). The articles’ data bundles are rebuilt from that
  build; no number in them changes.

## wet 0.4.19

- Upstream sums no longer depend on the order rows arrive in
  ([\#76](https://github.com/NewGraphEnvironment/wet/issues/76)).
  [`wet_upstream_sums()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_sums.md)
  adds polygons that share `(wscode, localcode)`, and each watershed’s
  irregular pairs, in `watershed_feature_id` order; shuffled Fraser and
  Columbia inputs moved the old sums by up to 4.4e-16 relative and leave
  the new ones [`identical()`](https://rdrr.io/r/base/identical.html).
  The fetches on the province path
  ([`wet_ws_fetch()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_fetch.md),
  [`wet_upstream_irregular()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_irregular.md),
  [`wet_ws_geom()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_geom.md),
  [`wet_upstream_pairs()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_pairs.md))
  order on a unique key, so a run’s stored files come out in one row
  order, and
  [`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md)
  breaks an exact score-and-distance tie on `linear_feature_id`.
  `scripts/wb_upstream_order.R` replays two province runs’ stored row
  orders through the current sums. The change alters the province run
  key, so it reaches the published balance with the next province run.

## wet 0.4.18

- The three articles name, link and cite the software they run on
  ([\#110](https://github.com/NewGraphEnvironment/wet/issues/110)). Each
  ends in a “Software and citation” section computed at render from
  every package’s own citation, through the internal
  `wet_software_cite()`: the version, the first DOI its citation carries
  (wet’s concept DOI) and the commit when the install recorded one.
  Their closing provenance now says which numbers were checked against
  what: routed PCIC against fwapg’s tables, the balance remade from its
  fit where the bundle holds it, the scores held out against HYDAT, and
  the rest on the build report. The monthly-flow article’s Data line
  gains the balance’s inputs. The segment-discharge article drops its
  Validation section and its pointer to an open fwapg issue, states the
  zone adjustment as kept by decision, and puts the score table’s note
  in a footnote. The station-flow article defines its Theil–Sen and
  Mann–Kendall trend tests and cites them, with `Kendall` and `zyp`. The
  word caps of those two articles count body prose up to the citation
  section.

## wet 0.4.17

- The monthly-flow article gives each Chinook window’s flow from the
  published days as well as from monthly means
  ([\#107](https://github.com/NewGraphEnvironment/wet/issues/107)), with
  the gauge’s own monthly means against its daily record as the cost of
  reading a window from months; its data bundle carries the three
  Bulkley segments’ days, checked as the publish checks them (routed
  PCIC routed again from fwapg’s sub-basin days, the balance made again
  from its months and the fit’s daily shape). The article is rewritten
  for its reader: a locator map of the three gauges and their nested
  catchments, the months and their scoring before the windows, `fwapg`
  (Norris 2026) and the windows’ source (Gottesfeld and Rabnett 2007)
  cited, the Nash–Sutcliffe score defined and rated (Moriasi and
  others 2007) under the group table through `kableExtra` (now in
  Suggests), and the build checks out of the article, which run in the
  data script. `scripts/vignette_map_lib.R` makes the map layers for
  both station articles; the gq registry gains the `bulkley_map` layer.

## wet 0.4.16

- Per-segment daily flow is published as
  `discharge/fwa/v1/segment_daily`
  ([\#99](https://github.com/NewGraphEnvironment/wet/issues/99)): every
  FWA segment’s mean flow on each day of a 365-day year (29 February
  folded into 28), for both sources, one parquet part per source and
  watershed group (2,886,046,240 rows in build 77585a8). The balance’s
  days are its published months laid on the fit’s daily shape
  ([\#70](https://github.com/NewGraphEnvironment/wet/issues/70)), so
  each month’s days average to it. Routed PCIC’s days are routed from
  fwapg’s sub-basin climatology and segment weights, clamped at zero and
  rounded as fwapg makes its months; the months rebuilt from them equal
  fwapg’s on every segment, and their plain mean need not equal the
  published month (the clamp, and February’s fold).
  [`wet_segment_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_daily.md)
  reads them for named groups, `wet_db_load(doys =, groups =)` loads a
  subset, and `wet_values_compare(time = "doy")` compares them. The
  segment-discharge article shows the read.
- The package is cited by its Zenodo concept DOI (`Config/DOI`, read by
  `citation("wet")`).

## wet 0.4.15

- The water balance’s monthly shares come from donor gauges
  ([\#102](https://github.com/NewGraphEnvironment/wet/issues/102)): each
  watershed takes the inverse-distance mean of the observed monthly
  shares of the five calibration gauges most like it in elevation,
  location, snowmelt timing and peak snow water equivalent
  (`wet_share_fit(method = "donor")`; `"blend"` and the twelve
  regressions remain as methods). A rule registered in
  `scripts/wb_validate.R` before any candidate was coded chose it: held
  out, the median per-gauge share NSE rises from 0.874 to 0.939 (0.935
  with each gauge’s upstream and downstream neighbours removed), and on
  110 short-record gauges no fit uses from 0.772 to 0.837. The freshet,
  the Liard’s winter and non-snowmelt regimes gain most; four zones (17,
  06, 16 and 26) score lower under the donor. The annual flow and every
  segment’s default source are unchanged. The published product at
  `s3://fresh-bc/discharge/fwa/v1/` was rebuilt and republished with the
  new months (build 8ca2dee), and on a calibration gauge’s segment the
  balance now carries that gauge’s own monthly pattern. The monthly-flow
  article is rewritten on it, including the balance’s late-summer
  overshoot at 08EE003.
  [`wet_shape_predict()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_predict.md)’s
  donor shares its weighting with the shares (`wet_donor_mean()`); its
  output is unchanged.

## wet 0.4.14

- Routed PCIC is read from fwapg’s PNWNAmet historical 1981–2010 run
  instead of 1951–2012
  ([\#103](https://github.com/NewGraphEnvironment/wet/issues/103)), so
  both sources on every segment, and the gauge scores, describe the same
  period. The published product at `s3://fresh-bc/discharge/fwa/v1/` was
  rebuilt and republished from it: 4,733 segments changed their default
  source (3,013 to routed, 1,720 to the balance), and annual skill at
  the gauges barely moved (routed mean absolute error 24.2 %, 24.1 %
  before). Routed’s spring-low, summer-high shape survives on matching
  periods (March–April −11.5 %, July–August +15.8 %), so the period
  explains part of it and PCIC’s model the rest
  ([\#67](https://github.com/NewGraphEnvironment/wet/issues/67)). The
  monthly-flow article’s period section is gone, and both articles,
  their data and the README map are rebuilt on the new build.

## wet 0.4.13

- `wet_segment_monthly(from = "fwapg")` and the routed scripts read
  PCIC’s routed flow from fwapg’s `pcic.discharge_monthly`, for the
  PNWNAmet historical 1951-2012 run, instead of the frozen
  `whse_basemapping.fwa_stream_networks_discharge_monthly`
  ([\#101](https://github.com/NewGraphEnvironment/wet/issues/101)). The
  run equals the frozen table row for row. The table and run are named
  once, in the internal `wet_segment_sources()`. A table without the
  run’s rows is an error that names fwapg’s load files, and the routed
  fingerprint must equal the run’s row in `pcic.runs`. A segment’s
  routed month 0 is now the mean of its months summed in month order,
  which moves its last bits in 11.4 % of routed segments; the published
  product is unchanged until
  [\#103](https://github.com/NewGraphEnvironment/wet/issues/103)
  republishes it.

## wet 0.4.12

- The water balance has a daily shape within the month
  ([\#70](https://github.com/NewGraphEnvironment/wet/issues/70)).
  [`wet_station_doy()`](https://newgraphenvironment.github.io/wet/reference/wet_station_doy.md)
  gives each calibration gauge’s day-of-year record on a 365-day common
  year (29 February folded into 28);
  [`wet_shape_fit()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_fit.md)
  and
  [`wet_shape_predict()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_predict.md)
  (`donor`, `basis`),
  [`wet_shape_flat()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_predict.md)
  and
  [`wet_shape_spline()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_predict.md)
  give within-month weights that sum to 1 per month;
  [`wet_shape_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_shape_predict.md)
  lays monthly means on them, so every calendar month’s mean stays the
  published one and `segment_monthly` is untouched.
  `scripts/wb_shape_daily.R` scores the candidates held out on the
  shipped fit under a rule registered before any candidate existed, and
  donor gauges (k = 5) ship to `fit_20260717/shape_daily.rds`: median
  per-gauge NSE 0.982 against 0.899 for flat months
  (`data/checks/wb_shape_daily_20260717.txt`). Nothing is published yet;
  `segment_daily` for both sources is
  [\#99](https://github.com/NewGraphEnvironment/wet/issues/99), blocked
  on NewGraphEnvironment/fwapg#25.

## wet 0.4.11

- The README is rewritten in plain language
  ([\#75](https://github.com/NewGraphEnvironment/wet/issues/75)). It
  says what wet gives: modelled monthly flow on almost every BC stream,
  published openly, and flow and water temperature at stations in the
  seasons that matter to fish. It shows a province map of where each
  river’s default flow comes from, drawn by `data-raw/readme_figure.R`,
  and a read of the published flow that needs no credentials. It lists
  all three articles. link can now read wet’s published discharge
  (NewGraphEnvironment/link#331). The function reference is grouped by
  purpose, and DESCRIPTION names the two published sources.

## wet 0.4.10

- `data-raw/segment_vignette_data.R` accepts the segment report that the
  tracked publish build read, so a rerun that leaves every published
  part identical needs only a passing BUILD, not a republish
  ([\#93](https://github.com/NewGraphEnvironment/wet/issues/93)). It
  requires that report to be identical to its copy at the build’s
  commit, and the segment article’s data now record its commit
  (`segment_report_commit`). The values are unchanged.

- `citation("wet")` has the key `wet` and a note
  [`knitr::write_bib()`](https://rdrr.io/pkg/knitr/man/write_bib.html)
  keeps, so a report can cite `@wet` and get the publisher and the
  installed version.

## wet 0.4.9

- The monthly-flow article’s data are rebuilt from the shipped fit after
  its rescore under the AET rule that keeps cfu on a near-tie
  ([\#91](https://github.com/NewGraphEnvironment/wet/issues/91)). The
  values are unchanged.

## wet 0.4.8

- The citation names New Graph Environment Ltd. as publisher and funder:
  `citation("wet")` now reads from `inst/CITATION`, and `Authors@R`
  gives the author’s affiliation. The small logo keeps its name clear of
  the icon.

## wet 0.4.7

- Scripts, data scripts and live tests now read a named HYDAT release,
  from one per-user cache
  (`tools::R_user_dir("wet", "cache")/hydat/<release>/`), instead of
  whichever release a machine last downloaded
  ([\#46](https://github.com/NewGraphEnvironment/wet/issues/46)). The
  internal `wet_hydat()` downloads ECCC’s current release into the
  cache, and checks every file is whole and holds the release it is
  named for. `WET_HYDAT_RELEASE` names the release, by default the
  shipped one; `WET_HYDAT` is retired and refused. Station-flow outputs
  record their release. `wet_station_*()` still default to tidyhydat’s
  own directory for interactive use.

## wet 0.4.6

- The published discharge at `s3://fresh-bc/discharge/fwa/v1/` now
  carries the snow-informed monthly balance (build acb820f,
  [\#77](https://github.com/NewGraphEnvironment/wet/issues/77)). Annual
  flow and each segment’s `pick` are unchanged. The monthly-flow
  article’s data were rebuilt from it, and the article now describes the
  snow terms. The balance reads high only in April and May, by a median
  of 7 % to 11 %, and is within 5 % in the other months. The freshet is
  still flattened. `data-raw/monthly_vignette_data.R` reads the held-out
  months each fit stores, instead of recomputing them
  ([\#68](https://github.com/NewGraphEnvironment/wet/issues/68)).

## wet 0.4.5

- The water balance’s monthly shares now also use snow: ERA5-Land’s
  1981-2010 day by which half the snowpack has melted and its peak snow
  water equivalent (capped at 3,000 mm for glacier points), from cd
  through the new
  [`wet_snow_normals()`](https://newgraphenvironment.github.io/wet/reference/wet_snow_normals.md),
  averaged upstream like the other predictors. A rule fixed before
  scoring kept them: the held-out median share NSE rose from 0.856 to
  0.874 on the shipped fit. Winter and early-spring flow is much less
  overpredicted, the spring peak is a little less flattened, and zone 27
  is worse. The annual balance is unchanged
  ([\#16](https://github.com/NewGraphEnvironment/wet/issues/16)). Each
  fit now stores its held-out monthly balance
  ([\#68](https://github.com/NewGraphEnvironment/wet/issues/68)). The
  published discharge still carries the earlier monthly values until
  [\#77](https://github.com/NewGraphEnvironment/wet/issues/77).

## wet 0.4.4

- [`wet_segment_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_monthly.md)
  reads flow per FWA segment and source in the shape of
  [`wet_station_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_station_monthly.md)
  (`linear_feature_id, month, q_m3s, source`), so a gauge comparison is
  a join on `month`
  ([\#59](https://github.com/NewGraphEnvironment/wet/issues/59)). It
  reads the published product, from Postgres after
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  or from the parquet parts through duckdb, or with `from = "fwapg"`
  fwapg’s routed table, which `scripts/pcic_routed_compare.R` scores
  before a publish. A segment with no value comes back as 13 `NA` rows.
  [`wet_flow_window()`](https://newgraphenvironment.github.io/wet/reference/wet_flow_window.md)
  turns monthly means into mean flow over month-day windows, labelled
  `basis = "monthly"`; the monthly article’s read and its Chinook
  windows now go through both, with its numbers unchanged.

## wet 0.4.3

- The segment-discharge article is simpler
  ([\#71](https://github.com/NewGraphEnvironment/wet/issues/71)). It now
  says what the published product is, which value to use, how to read it
  and how good it is, in that order. `pick` has its own early section
  with its rule and the province counts: routed PCIC on 3,152,838
  segments, the balance on 1,380,005, neither on 374,598. One province
  map of the source `pick` takes on main rivers replaces the Salmon
  River maps and the scatter. The map’s picks are read from the live
  published parts by `data-raw/segment_vignette_map.R`, under the guards
  the values script uses. The rename of `pick` to `is_default` at v2 is
  recorded in `research/discharge_publish.md`.

## wet 0.4.2

- A new article covers months 1–12 of the published product
  ([\#65](https://github.com/NewGraphEnvironment/wet/issues/65)): how to
  read one stream’s twelve months, both sources’ hydrographs at three
  Bulkley gauges with the Chinook windows, the flow in each window
  beside the gauge’s daily record, and month-by-month scores at the
  calibration gauges. Held out at all 315, the water balance reads 8–16
  % high from January to May and within ±5 % from June to December, and
  67–96 % low in January–March at the 25 northern gauges routed flow
  does not reach
  ([\#16](https://github.com/NewGraphEnvironment/wet/issues/16)). Routed
  PCIC, at 279 gauges, reads 20 % low in March–April and 19 % high in
  July–August, and its 1951–2012 period explains only part of that
  ([\#67](https://github.com/NewGraphEnvironment/wet/issues/67)). The
  values are read from the published parts and checked against their
  sources before they are bundled (`data-raw/monthly_vignette_data.R`),
  under guards now shared with the segment article
  (`scripts/vignette_data_lib.R`).

## wet 0.4.1

- The segment-discharge article now introduces the published product
  ([\#64](https://github.com/NewGraphEnvironment/wet/issues/64)): where
  it is, what a row holds, how to read it with
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md),
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  or duckdb, what `pick` selects, how each source was made, and how both
  score at the 315 calibration gauges, with the Salmon River as the one
  worked group. The values it shows are read from the published parts
  and checked against their sources before they are bundled.
  `scripts/discharge_publish.R` now reads each part it writes back and
  compares the flows, and the segment rows’ runoff, coverage and `pick`,
  value by value with what they were built from: on build 7c62b9e,
  555,857,796 values with none differing, and all 67 parts identical to
  the live upload. The fwapg parity and sampling results moved to
  `research/fwapg_mad_method.md`.

## wet 0.4.0

- Per-segment and per-watershed discharge have a published layout at
  `s3://fresh-bc/discharge/fwa/v1/`
  ([\#7](https://github.com/NewGraphEnvironment/wet/issues/7)):
  Hive-partitioned parquet keyed `scenario` / `forcing` / `source`, one
  part per FWA top-level drainage with one row group per watershed
  group, and a `manifest.json` describing every part, because the bucket
  allows reads but no listing.
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)
  reads the manifest.
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  loads one scenario of a dataset into Postgres
  (`discharge.fwa_v1_segment_monthly` or
  `discharge.fwa_v1_watershed_monthly`), checking each part’s size and
  md5 first, so fresh can join `month = 0 AND pick`.
  `scripts/discharge_publish.R` conforms each part to its crate schema
  (crate 0.7.0), builds the tree and writes a tracked report. Uploading
  is a separate, explicit step and has not been run yet. One dataset ID,
  `<variable>/<network>/<version>/<unit>_<timebase>`, names the S3
  prefix, the crate schema and the table
  (`research/discharge_publish.md`).

## wet 0.3.2

- FWA segments now carry both estimates where each exists, PCIC’s routed
  flow (NewGraphEnvironment/fwapg#6) and the open water balance,
  labelled by `source` and `period`, with a logical `pick` marking the
  default
  ([\#57](https://github.com/NewGraphEnvironment/wet/issues/57)).
  `scripts/segment_output.R` writes them per basin as
  `linear_feature_id, month, runoff_mm, q_m3s, coverage, source, period, pick`.
  The default is routed unless its mean annual flow is under 0.2 of the
  balance’s, and only a segment on its watershed’s own line can fall to
  the balance, because the balance reaches a segment through
  `fwa_streams_watersheds_lut` and off that line it is another line’s
  flow. 224,199 of 3,374,133 segments with both sources fall to the
  balance, 26.7 % of them in the Nechako Reservoir groups, where PCIC’s
  outlets are almost all unplaced (NewGraphEnvironment/fwapg#24). At the
  290 calibration gauges routed flow covers, the pick’s mean absolute
  error is 22.9 % against routed’s 24.1 % and the balance’s 27.6 %. The
  369,217 segments with no lut row get neither. The balance stays the
  independent estimate both are scored against.

## wet 0.3.1

- The segment vignette compares the open water balance with PCIC’s
  routed flow (NewGraphEnvironment/fwapg#6) instead of fwapg’s older
  annual table
  ([\#58](https://github.com/NewGraphEnvironment/wet/issues/58)): the
  table of strengths and limits, the scatter, the province coverage
  outline, the Salmon River pair and the Bulkley gauges. At the 290 of
  315 calibration gauges routed flow covers, its mean absolute error is
  24.1 % against the held-out balance’s 27.6 % (median 13.0 against
  18.0); by mean error the balance is closer in the Peace and the
  Fraser. Where the older annual table also had values, the two PCIC
  products tie once 7 far-low gauges are set aside, so what routed flow
  adds is coverage: the coast and the largest rivers. The scores come
  from `scripts/pcic_routed_compare.R`, whose report records the fwapg
  commit and the table’s fingerprint, and the vignette’s data script
  refuses any other build.

## wet 0.3.0

- [`wet_temp_fill()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_fill.md)
  fills gaps in daily water temperature at stations, loggers included
  ([\#40](https://github.com/NewGraphEnvironment/wet/issues/40)).
  Air2stream is run open-loop on daily air temperature from
  [`cd::cd_extract_daily()`](https://newgraphenvironment.github.io/cd/reference/cd_extract_daily.html),
  and a Kalman smoother carries each station’s departure from it across
  a gap, from both ends, adding the error its peers in the same `pool`
  saw that day. Held out at 999 station-years, it beats air2stream alone
  on every gap: 0.48 against 1.31 °C on 7 days, 0.76 against 1.43 °C on
  30 days, 0.84 against 1.14 °C on a seasonal logger’s spring and
  autumn. Over a whole missing season its GSDD is no better than
  air2stream alone (130 against 129 °C-days), the one criterion of a
  rule fixed beforehand that it fails.
  [`wet_temp_gsdd()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_gsdd.md)
  gives growing season degree days per station-year in
  [`wet_window_stats()`](https://newgraphenvironment.github.io/wet/reference/wet_window_stats.md)’s
  long format, with the share of each season that was filled. At the 17
  Skeena stations, every site’s GSDD lies inside the network model’s 95
  % interval (`hill_etal2025Spatialstream`).

## wet 0.2.5

- The dry-interior gauges are scored against licensed water use above
  them, under a rule fixed before any licence was matched to a gauge
  ([\#53](https://github.com/NewGraphEnvironment/wet/issues/53)). BC
  water rights licences, placed upstream of each calibration gauge on
  the FWA network, account for 0–2 mm/yr above the zone-24 gauges
  against overshoots of 26–245 mm; returning all of it moves zone 24’s
  held-out error by half a point. Diversions above the gauges do not
  explain the overshoot. The shipped estimate does not change.

## wet 0.2.4

- Climr precipitation is scored against the River Forecast Centre’s
  plateau-elevation precipitation gauges and snow courses, under a rule
  fixed before any product value was computed
  ([\#50](https://github.com/NewGraphEnvironment/wet/issues/50)). climr
  is at most modestly high on the dry plateaus relative to the rest of
  the interior (dry over contrast 1.09, not decided), and part of
  [\#45](https://github.com/NewGraphEnvironment/wet/issues/45)’s gap
  between climr and PNWNAmet is PNWNAmet’s. Precipitation alone does not
  explain zone 24’s overshoot; the next check is gauges with water taken
  out upstream
  ([\#53](https://github.com/NewGraphEnvironment/wet/issues/53)). The
  shipped estimate does not change.

## wet 0.2.3

- The open water balance’s overshoot in the dry interior (hydrologic
  zones 15, 17, 23 and 24) is diagnosed against PCIC VIC-GL’s split of
  precipitation and evapotranspiration, under a rule fixed before any
  PCIC value was computed
  ([\#45](https://github.com/NewGraphEnvironment/wet/issues/45)).
  Neither term is named: our precipitation runs 1.4–1.6 times PCIC’s
  there, and our AET offsets most of the difference. The dry zones
  differ from the rest in precipitation, not AET, so the next check is
  precipitation observed at plateau elevation. The shipped estimate does
  not change.

- The README and package description now cover the water-temperature
  path, and no longer claim seasonal or climate-scenario output, which
  no script builds.

## wet 0.2.2

- The open water balance is refit on HYDAT 2026-07-17
  ([\#43](https://github.com/NewGraphEnvironment/wet/issues/43)). The
  pipeline now keeps one fit per HYDAT release (`WET_HYDAT` names the
  file), and the 2025-10-14 fit is reproduced exactly beside it. The new
  fit has 315 calibration gauges and a held-out mean absolute error of
  27.5 % (headwater 30.7 %, nested 17.6 %). Pooled zones get no
  adjustment, settled on short-record gauges no fit uses, which retires
  the “mildly optimistic” caveat. The zone adjustment ties raw P − AET
  on headwater gauges and is kept by a recorded decision because it
  corrects the major rivers
  ([\#47](https://github.com/NewGraphEnvironment/wet/issues/47) revisits
  the gate).

- The segment discharge article compares the two estimates in a table of
  each one’s strengths and limits, with guidance on which suits which
  job, in place of a single recommendation. PCIC’s model fits gauges
  more closely where fwapg has a value; the open water balance covers
  all of BC and ships its code.

## wet 0.2.1

- The segment discharge article is reordered for readers: what mean
  annual discharge is, which estimate to use and why, how close the open
  water balance comes at 290 gauges, the Salmon River and Bulkley River
  as maps that hold every gauge they name, and limits in order of what
  affects a user. fwapg (PCIC) is now scored at the 168 gauges it
  covers: it is closer there (25.5 % against 30.5 % mean absolute
  error), and the article recommends the balance everywhere on the
  strength of its coverage and open code, stating that gap
  ([\#39](https://github.com/NewGraphEnvironment/wet/issues/39)).

## wet 0.2.0

- [`wet_temp_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_temp_daily.md)
  starts a `wet_temp_*` family: daily mean, minimum and maximum water
  temperature at about 300 hydrometric stations from the water-temp-bc
  archive, in each station’s local standard time, in the shape
  [`wet_window_stats()`](https://newgraphenvironment.github.io/wet/reference/wet_window_stats.md)
  takes. Departures are against 2016-2025, since few stations have
  year-round records before the 2010s
  ([\#36](https://github.com/NewGraphEnvironment/wet/issues/36)).

## wet 0.1.1

- Hex sticker, and a README that follows fresh, link and drift: install,
  prerequisites, a station example, vignettes and the package ecosystem.

## wet 0.1.0

- Package scaffold, PCIC VIC-GL OPeNDAP subsetting, annual/monthly
  runoff aggregation, upstream area weighting and an fwapg MAD parity
  check ([\#1](https://github.com/NewGraphEnvironment/wet/issues/1)).

- Join-free upstream accumulation over FWA codes
  ([`wet_upstream_sums()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_sums.md),
  [`wet_upstream_irregular()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_irregular.md),
  [`wet_ws_fetch()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_fetch.md)):
  whole basins, no order-8 skip.
  [`wet_upstream_mean()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_mean.md)
  now takes `(ws, values, denom, irregular_pairs, upstream_area)`
  instead of a pairs table.
  [`wet_pcic_annual()`](https://newgraphenvironment.github.io/wet/reference/wet_pcic_annual.md)
  fetches PCIC one year at a time; `scripts/mad_basin.R` builds the
  Fraser ([\#2](https://github.com/NewGraphEnvironment/wet/issues/2)).

- An open, province-wide water balance after Chapman et al. (2018), the
  BC Water Tools method, validated out of sample at 290 HYDAT stations
  ([\#11](https://github.com/NewGraphEnvironment/wet/issues/11)).

  - Inputs: CGIAR AET
    ([`wet_cgiar_aet()`](https://newgraphenvironment.github.io/wet/reference/wet_cgiar_aet.md)),
    a GLO-90 DEM
    ([`wet_dem_glo90()`](https://newgraphenvironment.github.io/wet/reference/wet_dem_glo90.md))
    and climr 1981-2010 normals
    ([`wet_climr_normals()`](https://newgraphenvironment.github.io/wet/reference/wet_climr_normals.md)).
  - Stations:
    [`wet_station_select()`](https://newgraphenvironment.github.io/wet/reference/wet_station_select.md),
    [`wet_station_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_station_monthly.md),
    [`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md),
    shared with
    [\#6](https://github.com/NewGraphEnvironment/wet/issues/6).
  - Multi-layer sampling and accumulation:
    [`wet_ws_sample()`](https://newgraphenvironment.github.io/wet/reference/wet_ws_sample.md)
    now takes several layers;
    [`wet_upstream_means()`](https://newgraphenvironment.github.io/wet/reference/wet_upstream_means.md).
  - The Chapman fit and monthly shares:
    [`wet_wb_fit()`](https://newgraphenvironment.github.io/wet/reference/wet_wb_fit.md),
    [`wet_wb_adjust()`](https://newgraphenvironment.github.io/wet/reference/wet_wb_adjust.md),
    [`wet_wb_pooled()`](https://newgraphenvironment.github.io/wet/reference/wet_wb_pooled.md),
    [`wet_share_fit()`](https://newgraphenvironment.github.io/wet/reference/wet_share_fit.md),
    [`wet_share_predict()`](https://newgraphenvironment.github.io/wet/reference/wet_share_predict.md).
  - Blocked cross-validation:
    [`wet_cv_folds()`](https://newgraphenvironment.github.io/wet/reference/wet_cv_folds.md),
    [`wet_flow_validate()`](https://newgraphenvironment.github.io/wet/reference/wet_flow_validate.md).
  - Out of sample, the zone adjustment improves annual runoff only
    slightly (blocked-CV mean absolute error 33.1 % against 34.7 % raw),
    and passes its gate only under a variant added after the pre-set
    specification failed. The `scripts/wb_output.R` province output
    applies it, with the monthly shares. See
    `research/water_balance_method.md`.
  - [`wet_mm_to_m3s()`](https://newgraphenvironment.github.io/wet/reference/wet_mm_to_m3s.md)
    gains `days`;
    [`wet_month_days()`](https://newgraphenvironment.github.io/wet/reference/wet_month_days.md)
    is new.

- The water balance’s annual AET is now CGIAR floored by a Fu-Budyko
  AET, chosen from four candidates by a rule fixed before scoring
  ([\#15](https://github.com/NewGraphEnvironment/wet/issues/15)).
  Blocked-CV mean absolute error on annual runoff drops from 33.1 % to
  27.7 % (headwater basins 38.1 % to 31.2 %; 32.3 % under a fully nested
  selection), mostly on the dry interior plateaus.

  - New:
    [`wet_pet_hargreaves()`](https://newgraphenvironment.github.io/wet/reference/wet_pet_hargreaves.md),
    [`wet_aet_budyko()`](https://newgraphenvironment.github.io/wet/reference/wet_aet_budyko.md),
    [`wet_aet_landcover()`](https://newgraphenvironment.github.io/wet/reference/wet_aet_landcover.md),
    [`wet_chapman_table3()`](https://newgraphenvironment.github.io/wet/reference/wet_chapman_table3.md),
    [`wet_landcover_nrcan()`](https://newgraphenvironment.github.io/wet/reference/wet_landcover_nrcan.md),
    [`wet_terraclimate_aet()`](https://newgraphenvironment.github.io/wet/reference/wet_terraclimate_aet.md).
  - Chapman’s land-cover AET ratios, built from their published Table 3,
    make the interior worse; see `research/water_balance_method.md`.
  - `scripts/wb_validate.R` scores one AET variant per run, and
    `scripts/wb_aet_compare.R` applies the rule. Shipping is tied to the
    comparison and to the current scoring code.

- MOD16A3GF v061 annual ET
  ([`wet_mod16_aet()`](https://newgraphenvironment.github.io/wet/reference/wet_mod16_aet.md))
  was scored as a challenger to the shipped AET under a rule fixed
  before scoring
  ([\#18](https://github.com/NewGraphEnvironment/wet/issues/18)). It
  improves on CGIAR alone but not on CGIAR floored by Fu-Budyko, which
  stays: headwater MAE is 36.3 % for MOD16 and 34.6 % for max(CGIAR,
  MOD16), against 31.2 %. `scripts/wb_aet_compare.R` now re-runs
  [\#15](https://github.com/NewGraphEnvironment/wet/issues/15)’s
  comparison, which must reproduce, before the
  [\#18](https://github.com/NewGraphEnvironment/wet/issues/18) one. See
  `research/water_balance_method.md`.

- The input builders
  [`wet_cgiar_aet()`](https://newgraphenvironment.github.io/wet/reference/wet_cgiar_aet.md),
  [`wet_dem_glo90()`](https://newgraphenvironment.github.io/wet/reference/wet_dem_glo90.md)
  and
  [`wet_climr_normals()`](https://newgraphenvironment.github.io/wet/reference/wet_climr_normals.md),
  and the hydrologic-zones grid in `scripts/wb_inputs.R`, now key their
  caches on a method version (and the normals on climr’s version too),
  so a builder change never reuses an old file
  ([\#19](https://github.com/NewGraphEnvironment/wet/issues/19)).
  Existing caches rebuild once under the new names; re-run under them,
  the water balance reproduces every shipped number.

- Flow departure at hydrometric stations
  ([\#25](https://github.com/NewGraphEnvironment/wet/issues/25)).

  - [`wet_station_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_station_daily.md)
    gives one daily flow series per station, from approved HYDAT through
    ECCC provisional daily means (the water-temp-bc archive) to
    real-time. Each source continues the one before it, from its whole
    record. Ported from `ngr::ngr_hyd_q_daily()`.
  - [`wet_window_stats()`](https://newgraphenvironment.github.io/wet/reference/wet_window_stats.md)
    summarises any daily series over month-day windows once per year, in
    cd’s long format, and
    [`wet_windows_calendar()`](https://newgraphenvironment.github.io/wet/reference/wet_windows_calendar.md)
    supplies the calendar windows. Departure and trend come from cd.
  - `scripts/station_departure.R` runs it for real-time stations. At
    Buck Creek and Bulkley nr Houston, 2023-2026 summer and early-fall
    flow ran 54-87 % below the 1981-2010 mean. Provisional winter flows
    are uncorrected ice readings; see
    `research/station_flow_departure.md`.

- A pkgdown site and the first vignette, *Chinook flow at two stations*
  ([\#27](https://github.com/NewGraphEnvironment/wet/issues/27)). It
  maps Buck Creek and Bulkley nr Houston and their nested catchments,
  then compares the last five years with 1981-2010 in the three
  open-water Chinook windows (migration, spawning, fry migration), from
  bundled data (`data-raw/station_vignette_data.R`,
  `data-raw/station_vignette_map.R`). Every window at both stations was
  below its 1981-2010 mean in 2023-2026, and 21 of the 24 station-window
  values from those years were drier than nine baseline years in ten.

- A second vignette, *Mean annual discharge per segment*
  ([\#28](https://github.com/NewGraphEnvironment/wet/issues/28)). It
  reproduces fwapg’s discharge on the 9,000 Salmon River (SALR) segments
  it gives a value, and shows how area-weighted sampling moves small
  watersheds. It maps discharge per segment for SALR and for the Bulkley
  (BULK), where fwapg has none and the open water balance is the only
  estimate, and plots the balance’s blocked-CV skill at 290 HYDAT gauges
  by zone. On SALR the balance runs a median 1.47 times PCIC. At the
  four gauges within 30 km of SALR and its outlet gauge, the balance is
  high at all five. PCIC is within 5 % at the two small basins and low
  at the three large ones. Data from `data-raw/segment_vignette_data.R`
  and `data-raw/segment_vignette_map.R`.
