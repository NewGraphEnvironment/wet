## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of the 14 H3s under Mechanisms, and "Documentation Staleness"; 24 headings not read
- code-check-r.md: "A CTE used once can re-run for every outer row", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "An `information_schema` lookup by the literal table name misses what Postgres resolves"; 135 not read
- code-check-shell.md: none applies to the added prose; 78 not read
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "A name is not a key: `GNIS_NAME` matches features all over BC"; 99 not read

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:1831-1833 (the bullet on the comparison with other groups' products, changed in rounds 1 and 2; the same text in #393) — The bullet says a refit on July's release needs only the crosswalk made again, and that the rule's amendment is for a newer release. #389's edit stops `scripts/runoff_products_compare.R` on either release.
  - `scripts/runoff_products_compare.R:483-484` takes each gauge's polygon area from its own accumulation and stops unless it equals the gauge's `area_km2`. That column comes from `cal$area_km2` through `inst/vignette-data/monthly_values.rds` (`data-raw/monthly_vignette_data.R:368-369`), so #389 changes it at 11 gauges.
  - I put the segment's own area at one gauge and ran the comparison: the mean relative difference is 0.059 at 07FD004 and 0.0004 at 07FB001, against a tolerance of 1.5e-8.
  - The registered rule defines the area as "the gauge's accumulated FWA area (cal$area_km2, the area the other products and observed runoff use)" (`scripts/runoff_products_rule.R:307-309`). After #389 observed runoff is over the segment's area and the products' depths are still the polygon's. Which area the products are scored on is then a dated amendment on July's release too.
  - The bullet should say that on either release the area check stops the script, and that the amendment settles the area.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:1847-1849 and :1852 (the searches and the Touches line, both changed in earlier rounds; the same text in #393) — `inst/vignette-data/monthly_map.rds` is missing, and none of the four searches finds the script that makes it.
  - `tests/testthat/test-vignette_data.R:221-224` requires the map's HYDAT date to equal `monthly_values.rds`'s release. Both read 2026-07-17 today. On a newer release this batch rebuilds the values, so the test fails until `data-raw/monthly_vignette_map.R` is run as well.
  - That script reads the release through `wb_release()` (`:33`). It holds no release date, sources no `scripts/wb_cv_lib.R`, calls no catalogue or segment reader and holds no gauge count.
  - The first search looks for the release's date, but most scripts read the release through a function. 16 files that call `wb_release()`, `wb_hydat()` or read `wb_shipped_release` are found by none of the four. This map is the only one of them that a test ties to a file the batch rebuilds.
  - Add the map to Touches, and search for the three names beside the date.
  - **Rule:** code-check.md "A proxy is not the property"

Private text: the diff's added lines were read for home paths, host names, loopback addresses, ports, credentials, account names and private repository names. Nothing to flag.

## Claims table

Not re-read here: the province archive's header as of 2026-12-27 (`research/station_sources.md:118` records it as of 2026-11-27), the research check's own run (`task_plan.md:59` records the eight flags), and the state of the work #137 waits on, which is in a repository this public file does not name.

### (a) Every sentence added to planning/backlog.md: 113 rows, 2 false

| line | sentences | claim | source | verdict |
|---|---|---|---|---|
| 304 | 1 | 40 open issues | GitHub lists 43 now, the three umbrellas added; each is named in the file | held |
| 304 | 1 | #387 to #389 filed 2026-12-26, split from move 50, no comment | the three issues | held |
| 304 | 1 | the premises of #387, #388, #389; the fork's issue open with no pull request | `segment_lut_area.txt`; `wb_cv_lib.R:26-51`; the fork's issue and its one open pull request, on another subject | held; #387's estimates (about 21,000, 185, 263) are its own, and batch 68 calls them so |
| 304 | 1 | HYDAT 2026-10-19 served, no backup; the three make a batch | ECCC's directory; the backup store holds two releases; `wb_score_md5.R` | held |
| 304 | 1 | move 50 and PR #337 merged; moves 44 and 51 claimed, nothing built | merges; both branches hold one parked commit each | held |
| 304 | 1 | the singles' waits | #111 and #246 open; the rest not re-read, above | held as far as read |
| 304 | 1 | the research check; batch 56 edits `station_snap.md` | `task_plan.md:59`; batch 56's Touches | held |
| 304 | 2 | four sibling repositories each hold an open reload issue; #391 | GitHub: four, filed 2026-12-27 | held |
| 391-393 | 3 | the Moves rows: states, waits, counts | rows 467 to 469, the batches, the umbrellas | held, consistent |
| 467-469 | 3 | the Order rows; 11 gauges are fitted; about 448 | all 11 are among the bundle's 315; 185 + 263 | held; each gate matches its batch's |
| 1768-1777 | 8 | #388's question; 53,833; depth over the segment's own area; changes nothing published | report; `segment_flow_lib.R` | held |
| 1779-1782 | 3 | one segment at most; 53,288 of 3,245,453; 1,116; the walk held to `upstream_area_ha` | local database: 3,245,453 rows, 3,192,165 with a segment, 1,116 with `shared_ha` | held |
| 1782-1786 | 2 | `fit/` holds the fit and 246 samples; whole polygon to the highest segment; 812 | publish report line 12; `segment_lut_area.txt` | held |
| 1786-1789 | 4 | the sample's rule first; 11 and 2 gauges; 702643531 for 08KH006; split; members | report; move 44's findings; local database: polygon coded below the segment, 11,620.9 against 11,558.4 km² | held |
| 1793-1795 | 1 | batch 66's gate | row 467 | held |
| 1797-1807 | 10 | 11 of 336, 2 of 117, 6.3 %, under 3 %; #76's date; #334's files; the window | report: 6.29, next 2.67; #133's last comment; `wb_province.R:61-70`; `wb_stations.R:21` | held |
| 1809-1815 | 4 | the area is in `wb_cv_lib.R`; one edit reaches the four scripts; the guard's one decimal | each reads `cal$upstream_area_m2`; `segment_vignette_data.R:167-175`; #389 | held |
| 1816-1819 | 3 | both sides carry the area; scored before and after; 08KH006 added | `wb_fit_accept.R`; move 44's findings | held |
| 1820-1824 | 5 | no tie-break here; one file of three; what each replaces; no version recorded; written for an earlier version | live function; the fork's three files on its default branch; no `fwapg.db_version`; `helper-fwapg.R:48-52`, `station_snap_sweep.R:86,242` | held |
| 1825-1828 | 4 | one run, no stale fit, a later release only; the refit rule is for one candidate | `wb_fit_accept.R`; `wb_refit_accept_rule.R` | held |
| 1829-1830 | 1 | two checks stop on a run they do not know | the only two `switch()`es on the run in a check this batch reruns | held |
| 1831-1833 | 1 | two scripts stop on a newer release until a second amendment | `geoglows_crosswalk.R:66`; the rule holds one amendment | held |
| 1833 | 1 | on either release the crosswalk is made again | `geoglows_crosswalk.R`; `runoff_products_compare.R:483-484` | false as the whole of what July needs: finding 1 |
| 1834-1835 | 1 | any upload makes the two Gosnell reports run again | `chinook_sites_data.R:466-469` | held |
| 1836-1837 | 2 | what move 44's answers leave | its decisions 5 and 6 | held |
| 1838-1839 | 2 | two pull requests; 7.3 hours; 45 minutes | merges 0fa1388d and 2e70b289; move 50's archive: 11 + 172 + 257 minutes, 45 | held |
| 1840-1843 | 3 | what it leaves alone; the two code lists; the frame after the stations file | `trait_code_files`, `tbl_code_files`; none of `tb_code_files` is edited; `temp_baseline_traits.R:115-129` | held |
| 1844-1845 | 2 | #111 may ride | `wb_score_md5.R` lists `R/wet_cv_folds.R`; #111 | held |
| 1847-1849 | 1 | the four searches list what reads the release, the run or the build | run as worded | false: finding 2 |
| 1849-1850 | 2 | split; members | #389 | held |
| 1854-1857 | 4 | the release gate | `wb_fit_accept.R`; no rule for a July refit | held |
| 1858-1859 | 3 | what undoing the database change takes | the three files: two replace functions in place, one empties and refills a table | held |
| 1860-1861 | 2 | the climate gate | `segment_flow_lib.R` | held |
| 1862-1864 | 3 | the same default; several stop off July's; records | the release checks in the departure and station scripts | held |
| 1865-1868 | 4 | sharing a build; the upload | the four reload issues | held |
| 1869-1880 | 8 | 53,833; 33,314; about 21,000; 185 and 263; the mend | report; #387 | held |
| 1881-1887 | 7 | `pick` needs both flows; 715; 33 of 772; the statuses; the parts kept | `segment_flow_lib.R`; `discharge_publish.md:145`; #387; report: 14 of 16; move 50's archive, "Owed" | held |
| 1891-1896 | 6 | batch 68's gate | row 469 | held |
| 1929 | 1 | #325 closed by PR #337; the three-parameter form | #325; `temp_flow_20260717.txt:39,41` | held |

### (b) The three Touches lines: 129 paths, 0 false

Every path exists or is marked "a new", and each has a reason.

| batch | paths | which | verdict and reason |
|---|---|---|---|
| 66 | 4 | `scripts/segment_depth.R`, `scripts/segment_depth_lib.R`, `tests/testthat/test-segment_depth_lib.R`, `data/checks/segment_depth_20260717.txt` | marked "a new"; the measurement, its functions, its test and its report |
| 66 | 1 | `scripts/discharge_publish_own.R` | exists; a new file under `scripts/` that no table reads must be on its list, or the publish guard asks for a rebuild |
| 66 | 4 | `research/discharge_publish.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md` | exists; where the result is written up |
| 67 | 6 | `scripts/wb_cv_lib.R`, `scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_stations.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R` | exists; #389: where the area is carried and read |
| 67 | 9 | `scripts/wb_fit_lib.R`, `scripts/wb_fit_accept.R`, `scripts/discharge_publish.R`, `scripts/segment_output.R`, `inst/receipt/discharge_fwa_v1.yaml`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-wet_station_daily.R`, `tests/testthat/test-publish_report_live.R`, `research/discharge_publish.md` | exists; the shipped release, or the run and fit a file names |
| 67 | 5 | `scripts/wb_province.R`, `R/wet_zone_soft.R`, `R/wet_wb_fit.R`, `man/wet_wb_fit.Rd`, `data/checks/wb_province_run.txt` | exists; #334's wording, and the run it makes again |
| 67 | 2 | `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R` | exists; a dated amendment each |
| 67 | 7 | `data/checks/segment_lut_area.txt`, `data/checks/scenario_basis_20260717.txt`, `inst/vignette-data/chinook_sites_values.rds`, `research/chinook_sites.md`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/discharge_network_join_20260717.txt` | exists; reads the live build, the stations file or the article's bundle |
| 67 | 5 | `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md` | exists; the statuses and the join read the published flow |
| 67 | 15 | `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `research/wb_runoff_annual.png`, `research/water_balance_method.md`, `research/monthly_error.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/README.md`, `CLAUDE.md`, `tests/testthat/test-vignette_data.R` | exists; the article, its bundles, the README and the write-ups that quote scores |
| 67 | 5 | `research/station_snap.md`, `tests/testthat/helper-fwapg.R`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `data/checks/station_snap_sweep_20260717.txt` | exists; #76 and the present migration file |
| 67 | 7 | `research/wally.md`, `research/runoff_products.md`, `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_compare.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `scripts/wally_compare.R` | exists; the comparison with other groups' products |
| 67 | 2 | `research/temperature_bayesian_alignment.md`, `scripts/temperature_bayesian_alignment_check.R` | exists; it cites a line of `scripts/wb_cv_lib.R` |
| 67 | 2 | `scripts/wb_refit_area_rule.R`, `tests/testthat/test-wb_refit_area_rule.R` | marked "a new", for the July branch only |
| 68 | 19 | `scripts/segment_flow_lib.R`, `scripts/segment_flow_check_lib.R`, `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/segment_flow_compare.R`, `scripts/discharge_publish.R`, `inst/receipt/discharge_fwa_v1.yaml`, `inst/extdata/discharge_manifest.json`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `tests/testthat/helper-discharge.R`, `tests/testthat/helper-segment-flow.R`, `tests/testthat/test-segment_flow_lib.R`, `tests/testthat/test-segment_flow_check_lib.R`, `scripts/pcic_routed_compare.R` | exists; routed rows on the segment's own area, the pick made again, the readers' help, the checks and their tests |
| 68 | 15 | `data/checks/pcic_routed_compare_20260717.txt`, `data/checks/scenario_basis_20260717.txt`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_flow_compare_20260717.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt` | exists; names the live build, the routed run or the article's bundle |
| 68 | 5 | `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md` | exists; the statuses and the join read the default flow |
| 68 | 16 | `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `research/discharge_publish.md`, `research/segment_group.md`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/catchment_traits_segments.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md` | exists; the article, its bundles and the write-ups |

### (c) Files each batch would change or stale that its Touches line lacks: 204 rows, 1 true omission

Batch 67's population is 221 files: the files changed by the four merges, the four searches as the batch words them, and one more search, for `wb_release()`, `wb_hydat()` and `wb_shipped_release`. 170 of them are not on the line. Batch 68's is 81 files: aac7fc96, the live-build search and the search for the fwapg commit and the routed table's fingerprint. 33 are not on the line. Batch 66 lacks nothing (one row).

| batch | files | which | class |
|---|---|---|---|
| 67 | 1 | `data-raw/monthly_vignette_map.R` | its output is the omission of finding 2; the script needs no edit |
| 67 | 2 | `DESCRIPTION`, `NEWS.md` | written at the merge or as every move writes it; no batch lists it |
| 67 | 15 | `data/checks/segment_flow_compare_20260717.txt`, `data/checks/stations_wb.txt`, `data/checks/wb_refit_accept_20260717.txt`, `data/checks/wb_refit_changes_20260717.txt`, `data/checks/wb_validation.txt`, `data/checks/wb_validation_aet-cfu.txt`, `data/checks/wb_validation_aet-cgiar.txt`, `data/checks/wb_validation_aet-cmod16.txt`, `data/checks/wb_validation_aet-fu.txt`, `data/checks/wb_validation_aet-fu15.txt`, `data/checks/wb_validation_aet-fu20.txt`, `data/checks/wb_validation_aet-fu35.txt`, `data/checks/wb_validation_aet-lc.txt`, `data/checks/wb_validation_aet-mod16.txt`, `data/checks/wb_validation_aet-tc.txt` | a record of an earlier fit or build, not rerun |
| 67 | 31 | `data/checks/discharge_publish_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/pcic_routed_compare_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_output_20260717.txt`, `data/checks/stations_wb_20260717.txt`, `data/checks/wally_compare_20260717.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_fit_accept_20260717.txt`, `data/checks/wb_gauge_diversion_20260717.txt`, `data/checks/wb_output_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt`, `data/checks/wb_share_donor_20260717.txt`, `data/checks/wb_small_basin_20260717.txt`, `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_validation_aet-cfu_20260717.txt`, `data/checks/wb_validation_aet-cgiar_20260717.txt`, `data/checks/wb_validation_aet-cmod16_20260717.txt`, `data/checks/wb_validation_aet-fu15_20260717.txt`, `data/checks/wb_validation_aet-fu20_20260717.txt`, `data/checks/wb_validation_aet-fu35_20260717.txt`, `data/checks/wb_validation_aet-fu_20260717.txt`, `data/checks/wb_validation_aet-lc_20260717.txt`, `data/checks/wb_validation_aet-mod16_20260717.txt`, `data/checks/wb_validation_aet-tc_20260717.txt` | covered by the closing phrase (the fit's, the tables' and the diagnostics' reports) |
| 67 | 36 | `R/wet_bcenv_daily.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_flow_window.R`, `R/wet_segment_daily.R`, `R/wet_segment_monthly.R`, `R/wet_station_doy.R`, `R/wet_station_select.R`, `data-raw/discharge_fixture.R`, `data-raw/segment_vignette_map.R`, `inst/extdata/discharge_manifest.json`, `man/wet_segment_daily.Rd`, `man/wet_segment_monthly.Rd`, `research/catchment_traits_segments.md`, `scripts/discharge_network_join.R`, `scripts/discharge_publish_lib.R`, `scripts/discharge_publish_own.R`, `scripts/pcic_coverage.R`, `scripts/pcic_coverage_map.R`, `scripts/pcic_routed_lib.R`, `scripts/segment_daily_output.R`, `scripts/segment_flow_check_lib.R`, `scripts/segment_flow_lib.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/vignette_data_lib.R`, `scripts/wb_aet_compare.R`, `scripts/wb_gate_rule.R`, `scripts/wb_map.R`, `scripts/wb_output.R`, `scripts/wb_pooled_test.R`, `scripts/wb_score_md5.R`, `scripts/wb_shape_daily.R`, `scripts/wb_share_donor.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_validate.R` | run or read as it is; nothing in it names the release, the run or a count that moves |
| 67 | 25 | `tests/testthat/helper-discharge.R`, `tests/testthat/helper-segment-flow.R`, `tests/testthat/test-departure_site_parity.R`, `tests/testthat/test-publish_own.R`, `tests/testthat/test-sample_group_copy.R`, `tests/testthat/test-segment_flow_check_lib.R`, `tests/testthat/test-segment_flow_lib.R`, `tests/testthat/test-temp_baseline_lib.R`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `tests/testthat/test-wb_refit_accept_rule.R`, `tests/testthat/test-wb_run_published_lib.R`, `tests/testthat/test-wb_zone_candidates_lib.R`, `tests/testthat/test-wet_air_daily.R`, `tests/testthat/test-wet_bcenv_daily.R`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_flow_window.R`, `tests/testthat/test-wet_hydat.R`, `tests/testthat/test-wet_segment_daily.R`, `tests/testthat/test-wet_segment_monthly.R`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-wet_station_doy.R`, `tests/testthat/test-wet_station_select.R`, `tests/testthat/test-wet_zone_soft.R`, `tests/testthat/test-worker_exports.R` | tests with their own fixtures, or that name July on purpose; stay as they are |
| 67 | 40 | `data-raw/chinook_sites_data.R`, `data-raw/chinook_sites_map.R`, `data-raw/short_record_vignette_data.R`, `data-raw/short_record_vignette_map.R`, `data-raw/snow_pilot_data.R`, `data-raw/station_sources_bcwatertool.R`, `data-raw/station_sources_snapshot.R`, `data-raw/station_vignette_data.R`, `data-raw/station_vignette_map.R`, `data-raw/temp_loggers_nhg.R`, `data-raw/temp_loggers_ubr.R`, `data-raw/temperature_vignette_data.R`, `data-raw/temperature_vignette_map.R`, `scripts/channel_scale_pilot.R`, `scripts/channel_temp_compare.R`, `scripts/channel_temp_rule.R`, `scripts/chinook_sites_use.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`, `scripts/departure_pcic.R`, `scripts/departure_site.R`, `scripts/departure_site_lib.R`, `scripts/departure_site_snow.R`, `scripts/mad_basin.R`, `scripts/scenario_basis.R`, `scripts/station_departure.R`, `scripts/station_hydat_join.R`, `scripts/station_hydat_join_rule.R`, `scripts/station_regulation.R`, `scripts/station_regulation_lib.R`, `scripts/station_sources_bound.R`, `scripts/station_sources_harvest.R`, `scripts/station_sources_portal.R`, `scripts/station_sources_probe.R`, `scripts/temp_baseline_own_line.R`, `scripts/temp_baseline_traits.R`, `scripts/temp_flow.R`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `scripts/temp_logger_thresholds.R` | departure, station, temperature and scenario scripts: keep July's by their setting, or only their output is listed; no edit |
| 67 | 10 | `R/wet_air_daily.R`, `R/wet_segment_traits.R`, `scripts/air_point_compare.R`, `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `scripts/air_station_check.R`, `scripts/segment_area_compare.R`, `scripts/segment_point_trees.R`, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R` | the other two trees: left alone |
| 67 | 10 | `scripts/segment_flow_compare.R`, `scripts/wb_gate_score.R`, `scripts/wb_refit_accept.R`, `scripts/wb_refit_accept_rule.R`, `scripts/wb_run_compare.R`, `scripts/wb_run_published.R`, `scripts/wb_share_snow.R`, `scripts/wb_zone_candidates.R`, `scripts/wb_zone_candidates_lib.R`, `scripts/wb_zone_candidates_rule.R` | scripts of an earlier record: not run on the new fit, or run as they are |
| 68 | 2 | `DESCRIPTION`, `NEWS.md` | written as every move writes it; no batch lists it |
| 68 | 11 | `R/wet_catalog.R`, `data-raw/chinook_sites_data.R`, `data-raw/monthly_vignette_data.R`, `data-raw/segment_vignette_data.R`, `scripts/departure_site.R`, `scripts/discharge_network_join.R`, `scripts/discharge_publish_lib.R`, `scripts/discharge_publish_own.R`, `scripts/pcic_coverage.R`, `scripts/station_regulation.R`, `scripts/vignette_data_lib.R` | run or read as it is; reads the live build by its manifest |
| 68 | 8 | `data/checks/air_publish_2025.txt`, `data/checks/segment_traits_768876badf.txt`, `scripts/air_point_compare.R`, `scripts/air_publish.R`, `scripts/air_station_check.R`, `scripts/segment_area_compare.R`, `scripts/segment_point_trees.R`, `scripts/segment_traits.R` | the other two trees: left alone |
| 68 | 7 | `data/checks/channel_scale_pilot_20260717.txt`, `data/checks/channel_temp_compare.txt`, `scripts/channel_scale_pilot.R`, `scripts/mad_basin.R`, `scripts/mad_parity.R`, `scripts/temp_baseline_own_line.R`, `scripts/wb_run_published.R` | a record, or not run on the new build |
| 68 | 5 | `tests/testthat/test-publish_report_live.R`, `tests/testthat/test-vignette_data.R`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-worker_exports.R` | tests with their own fixtures, or that hold for either build; stay as they are |
| 66 | 1 | none | a new script, its functions, test, report and list entry are all on the line |

Three notes on (c), none a finding:

- On the July branch a rule and its test are listed but no script that applies them. `scripts/wb_refit_accept.R` is tied to the old rule's commit, so the new one needs a script of its own. It is a new file and clashes with no other move.
- Batch 68 changes routed PCIC's values at the calibration gauges on these segments, which `data/checks/wally_compare_20260717.txt` and `data/checks/runoff_products_compare_20260717.txt` read from the bundle. The second already names an earlier bundle than the present one, so it stands as a record today.
- If #111 rides batch 67 and edits `R/wet_cv_folds.R`, the baseline's code list names that file, so its recovery report goes stale.

### (d) The umbrella bodies and the edited member bodies: 8 rows, 1 with stale or false text

| body | against the file | verdict |
|---|---|---|
| #392 | every line of batch 66 compared by script | identical, the heading apart |
| #393 | every line of batch 67 compared by script | identical, so it carries both findings' sentences |
| #394 | every line of batch 68 compared by script | identical, the heading apart |
| #76 | "Move 53 (#393) carries the refit this waits on" | held |
| #334 | the same, and no "not placed" left | held |
| #387 | move 54, and its wait on move 52 | held |
| #388 | one segment at most, the walk, `fit/`; moves 53 and 54 wait on it | held |
| #389 | the area in `scripts/wb_cv_lib.R`; waits on moves 44 and 52 | held |

### Total

454 rows walked: 113 sentences, 129 Touches paths, 204 files a line might lack, 8 bodies. False: 2 sentences, both repeated in #393, and 1 true omission, which is the second sentence's own miss. That is 2 findings.
