# The files under R/ and scripts/ that no segment table is built from (#171), the one list the two
# code guards exclude: scripts/discharge_publish.R (the BUILD's monthly and daily checks) and
# scripts/segment_daily_output.R (its check that the monthly table is current). Sourced by both.
#
# Each guard compares every file under R/ and scripts/ with the commit its table was built at, rather
# than a list of what the tables depend on: a list misses a dependency and passes, while a file left
# off these exclusions only forces a rebuild. So an entry here is a claim that no table reads the
# file, and a file gains one only after checking what scripts/segment_output.R, scripts/wb_output.R
# and scripts/segment_daily_output.R source or call.
#
# What the daily script alone changes is kept out: scripts/segment_daily_output.R must still show as
# changed to the BUILD's daily check (it is added in the daily script's own `own`, not here).
publish_own <- c(
  # the publish side: it reads the product and the tables, and writes no table
  "R/wet_catalog.R", "R/wet_db_load.R", "R/wet_values_compare.R",
  "scripts/discharge_publish.R", "scripts/discharge_publish_lib.R", "scripts/discharge_publish_own.R",
  "scripts/vignette_data_lib.R", "scripts/segment_group.R",
  # the checks of the area under the balance's flow and the comparison of two builds (#374). What the
  # tables are built with is scripts/segment_flow_lib.R and scripts/segment_lut_area_lib.R, not here
  "scripts/segment_flow_check_lib.R", "scripts/segment_flow_compare.R",
  # the readers of the published product (#164, #177). R/wet_segment_monthly.R also holds
  # wet_segment_sources(), the run and table scripts/pcic_routed_lib.R reads; the routed-line check
  # in both scripts (the report's `routed:` line against the run named) covers part of that
  "R/wet_segment_daily.R", "R/wet_segment_monthly.R",
  # the chinook-site and departure work, which reads the product and the fit and feeds no table:
  # none is sourced by segment_output.R, wb_output.R or segment_daily_output.R, and none of its
  # functions is called by them (checked against the code at the commit the segment report names)
  "R/wet_departure_carry.R", "R/wet_pcic_years.R",
  "scripts/departure_pcic.R", "scripts/departure_site.R", "scripts/departure_site_lib.R",
  "scripts/departure_site_snow.R", "scripts/gauge_monthly_compare.R", "scripts/vignette_map_lib.R",
  # the channel-scale pilot (#168) and its site table: a script of its own, called by none
  "scripts/channel_scale_pilot.R", "scripts/channel_scale_sites.csv",
  # PCIC's gridded readers and what scenarios and coverage build on (#169): R/wet_pcic_fetch.R is
  # called by the MAD and term scripts, not by the three table scripts or what they source
  "R/wet_pcic_fetch.R", "R/wet_pcic_monthly.R", "R/wet_runoff_monthly.R",
  "scripts/scenario_basis.R", "scripts/scenario_basis_lib.R", "scripts/pcic_coverage.R",
  "scripts/pcic_coverage_map.R",
  # the air temperature tree (#216): its reader and its build, which read the Freshwater Atlas
  # and cd's cube and no discharge table; none is sourced or called by the three table scripts
  "R/wet_air_daily.R", "scripts/air_publish.R", "scripts/air_publish_lib.R", "scripts/air_station_check.R",
  # the zone adjustment candidates (#199): a script, its rule and its functions, which read the fit and
  # the province run and write a report only; none is sourced by the three table scripts, and no table
  # script calls a zc_ function (checked against segment_output.R, wb_output.R, segment_daily_output.R)
  "scripts/wb_zone_candidates.R", "scripts/wb_zone_candidates_lib.R", "scripts/wb_zone_candidates_rule.R",
  # The groups below were added for #368, each file traced from the three table scripts by
  # tests/testthat/test-publish_own.R (none reached) and read for what a trace cannot see: none is
  # called by a built name, and none runs anything but constants when the package loads.
  # daily flow at stations and the station registries (#142, #144, #227): records and the departure
  # work; the balance's stations come from R/wet_station_select.R and R/wet_station_monthly.R.
  # scripts/wb_shape_daily.R calls wet_station_daily() for its Chinook comparison alone, which goes to
  # its report and cv_shape_daily.rds, not to the shape_daily.rds the daily table reads
  "R/wet_bcenv_daily.R", "R/wet_station_daily.R", "R/wet_station_list.R",
  "scripts/station_hydat_join.R", "scripts/station_hydat_join_rule.R",
  # the path of the HYDAT release a script names (#405). scripts/wb_output.R opens it for the river
  # mouths in its report, scripts/wb_stations.R for the stations and scripts/wb_shape_daily.R for the
  # daily shape. It changes no value: it returns a path, and refuses a file of another release or cut
  # short. Damage inside a file of the right size gets past it: the full check of a new file finds a
  # broken page, and only the backup's md5 a changed value. An edit that changes what it returns or
  # refuses takes it off
  "R/wet_hydat.R",
  # water temperature at stations and loggers, its gap fill and the whole-station baseline (#36, #40,
  # #213, #235, #253): they read the province run and the traits, and
  # scripts/temp_baseline_own_line.R the published flow at some segments; none writes a discharge table
  "R/wet_logger_daily.R", "R/wet_temp_daily.R",
  "scripts/temp_baseline.R", "scripts/temp_baseline_frame_compare.R", "scripts/temp_baseline_lib.R",
  "scripts/temp_baseline_loggers.R", "scripts/temp_baseline_loggers_lib.R", "scripts/temp_baseline_loggers_rule.R",
  "scripts/temp_baseline_own_line.R", "scripts/temp_baseline_recover.R", "scripts/temp_baseline_traits.R",
  "scripts/temp_edge_screen.R", "scripts/temp_fill_parity.R", "scripts/temp_fill_validate.R",
  "scripts/temp_loggers.R", "scripts/temperature_bayesian_alignment_check.R",
  # PCIC's routed water temperature and the hydromosaic reader it shares (#240)
  "scripts/channel_scale_lib.R", "scripts/channel_temp_compare.R", "scripts/channel_temp_rule.R",
  # the catchment tree, its reader, and the checks across it and the air tree (#249, #296, #308, #364, #373)
  "R/wet_segment_traits.R", "scripts/segment_traits.R", "scripts/segment_traits_lib.R",
  "scripts/segment_lut_area.R", "scripts/segment_point_trees.R",
  "scripts/air_point_compare.R", "scripts/air_point_compare_lib.R",
  "scripts/segment_area_compare.R", "scripts/segment_area_compare_lib.R",
  # the published pick joined onto a network link cuts (#292): it reads a loaded table
  "scripts/discharge_network_join.R",
  # other groups' runoff products beside the held-out balance (#243, #267)
  "scripts/geoglows_crosswalk.R", "scripts/runoff_products_compare.R", "scripts/runoff_products_rule.R",
  # diagnostics that read the fit and write a report only (#16, #53, #176)
  "scripts/wb_gauge_diversion.R", "scripts/wb_share_snow.R", "scripts/wb_small_basin.R",
  # a province run and its fit against what is published from them (#370)
  "scripts/wb_run_published.R", "scripts/wb_run_published_lib.R",
  # the Fraser's scenario flows (#382): they read the atlas and PCIC's gridded runs, by the segment
  # tables' own area code, and write a cache of their own and a report
  "scripts/scenario_output.R", "scripts/scenario_output_lib.R",
  # and the tree they are published as (#398), which reads that cache
  "scripts/scenario_publish.R", "scripts/scenario_publish_lib.R",
  # the temperature baseline's seasonal form and groundwater traits (#331, #333): they read the
  # temperature caches, HYDAT, the atlas and the published flow, and write caches of their own and
  # reports
  "scripts/temp_seasonal.R", "scripts/temp_seasonal_lib.R", "scripts/temp_seasonal_recover.R",
  "scripts/temp_seasonal_rule.R", "scripts/temp_holdout_sensitivity.R", "scripts/temp_trait_candidates.R",
  "scripts/temp_trait_candidates_lib.R", "scripts/temp_trait_candidates_rule.R",
  # kriging the temperature model's parameters over the stream network (#223): they read the baseline's
  # frame and scores and the main-flow tree, and nothing but each other reads them
  "scripts/temp_kriging.R", "scripts/temp_kriging_lib.R", "scripts/temp_kriging_network.R",
  "scripts/temp_kriging_network_lib.R", "scripts/temp_kriging_recover.R", "scripts/temp_kriging_rule.R",
  # a segment's own depth of runoff against the published one (#388): it reads the published build and
  # the main-flow tree, and writes a cache of its own and a report
  "scripts/segment_depth.R", "scripts/segment_depth_lib.R", "scripts/segment_depth_rule.R",
  # departures carried from stations outside HYDAT, and those stations' own checks: the day stamps and
  # the all-zero records, the joined gauges' years, regulation, the plausibility bound and the harvest
  # (#142, #196, #211, #319, #321, #361): they read HYDAT, the archives and the atlas, and write
  # caches of their own and reports
  "scripts/departure_donors.R", "scripts/departure_donors_rule.R", "scripts/station_day_stamps.R",
  "scripts/station_hydat_join_years.R", "scripts/station_regulation_lib.R", "scripts/station_snap_compare.R",
  "scripts/station_sources_bound.R", "scripts/station_sources_harvest.R",
  # air2stream with discharge (#325): it reads the published flow and the fit's held-out files, and
  # writes caches of its own and reports
  "scripts/temp_flow.R", "scripts/temp_flow_forms.R", "scripts/temp_flow_inputs.R", "scripts/temp_flow_lib.R",
  "scripts/temp_flow_recover.R", "scripts/temp_flow_rule.R",
  # routed PCIC and the balance at the gauges (#58): it writes a report, whose `routed:` and `table:`
  # lines scripts/segment_output.R holds its own read of the routed table to
  "scripts/pcic_routed_compare.R",
  # what a pending fwapg migration moves on the snap path (#127): it writes a report
  "scripts/station_snap_sweep.R",
  # what a refit moves (#393): the fit's scores and the finished tables against the published ones
  "scripts/wb_gauge_area_compare.R", "scripts/wb_release_changes.R", "scripts/wb_release_changes_lib.R"
)
