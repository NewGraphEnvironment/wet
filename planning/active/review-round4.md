## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of the 14 H3s under Mechanisms (evidence blocks and table rows skipped), and "Documentation Staleness"; 24 headings not read
- code-check-r.md: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; 137 not read
- code-check-shell.md: none applies to the added prose; 78 not read
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone"; 100 not read

index, diff and changed files read from file, in part: the index's Python section and most of its R section whole and every other heading; of the diff, the changes since round 2 and batches 66 to 68 whole; the changed files in the repository. The rest of the diff (planning/active/, the older passes) was not read again.

## Findings

- **[severity: fragile]** planning/backlog.md:1853 (batch 67's Touches line; the same line in #393) — `scripts/pcic_coverage.R` is missing, and on a newer release it stops whichever release it is told to use.
  - Left on the newer release, it looks for `channel_scale_pilot_<release>.txt` and `scenario_basis_<release>.txt` under that release's date (`scripts/pcic_coverage.R:45-46`). Neither will exist: only July's are tracked, the pilot is not rerun, and the Touches line keeps the scenario check on July's report. `scripts/scenario_basis.R:135` reads the pilot the same way, so it can only run on July's setting.
  - Set to July, it calls `vd_published("20260717")` (`scripts/pcic_coverage.R:57`), which stops unless July's publish report names the live build. After the newer fit is uploaded, it does not. I ran that function against a catalogue naming another build, and it stopped with "is not a passing value check of the live build".
  - The line expects this report: `data/checks/pcic_coverage_<release>.txt` is one of the diagnostics its closing phrase covers, and `research/pcic_scenarios.md`, which quotes it, is listed. Round 3 classed the script as run as it is; that holds only if the refit stays on July's release.
  - Fix: add `scripts/pcic_coverage.R` to the line, to read the pilot's and the scenario check's reports under July's date, or have the batch say the coverage report stays as July's record. Rerunning the pilot under the new date is the worse route: a newly scored gauge would send requests through a reader with no pacing.
  - **Rule:** none

Not findings:

- planning/backlog.md:1833-1834: "is run again before it" can be read as before the amendment. The crosswalk has to run after the amendment and before the comparison, because its report carries the rule file's md5 (`scripts/runoff_products_compare.R:240`). The wrong order stops with a message, so it costs one rerun.
- On a newer release the segment-discharge article would still draw 08EE003's observed months from `station_daily.rds`, which stays on July's because another article pins its md5 (`vignettes/flow-departure-normal.Rmd:291`). It would name only the newer release as the source of its gauge records. The article is on the Touches line, so the fix has a place.

Private text: the lines added since round 2 were read for home paths, host names, addresses, ports, credentials and private repository names. Nothing to flag.

## Claims table

### (a) Sentences and paths changed since round 2: 9 rows, 0 false

| line | claim | source | verdict |
|---|---|---|---|
| 1831 | the comparison stops on either release | the two stops below: the area on July's, the release's name on a newer one | held |
| 1831-1832 | the script holds each gauge's area to its polygon's, which #389 parts | `runoff_products_compare.R:483-484`, `all.equal()` at its default tolerance; `area_km2` is `cal`'s, through the bundle | held |
| 1832 | the rule names that area | `runoff_products_rule.R:307-309` | held |
| 1832 | the rule names the July release | `runoff_products_rule.R:128`; both scripts stop on another (`runoff_products_compare.R:94`, `geoglows_crosswalk.R:66`) | held |
| 1833 | it takes a second dated amendment | the rule holds Amendment 1 only; both scripts hold the file to that commit | held |
| 1833-1834 | the crosswalk matches on the gauges' areas | `geoglows_crosswalk.R:165,306` | held |
| 1834 | it is run again before it | `hold_crosswalk()` stops when a gauge's area is not the table's | held; the wording is noted above |
| 1848-1849 | the first search takes the release's date and the three names | run as worded: 95 files, `data-raw/monthly_vignette_map.R` among them | held |
| 1853 | `inst/vignette-data/monthly_map.rds` | exists; `test-vignette_data.R:224` ties its HYDAT date to `monthly_values.rds`. A rebuild on a newer release is written even where every layer is identical, since `vm_write()` compares the provenance too | held |

### (b) Files the first search finds that the Touches line lacks: 75 of 95 rows, 1 true omission

| files | which | class |
|---|---|---|
| 1 | `scripts/pcic_coverage.R` | **must change** on a newer release: the finding |
| 17 | `data-raw/monthly_vignette_map.R`, `data-raw/segment_vignette_map.R`, `scripts/discharge_network_join.R`, `scripts/pcic_coverage_map.R`, `scripts/pcic_routed_lib.R`, `scripts/segment_daily_output.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/vignette_data_lib.R`, `scripts/wb_aet_compare.R`, `scripts/wb_map.R`, `scripts/wb_output.R`, `scripts/wb_pooled_test.R`, `scripts/wb_shape_daily.R`, `scripts/wb_share_donor.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_validate.R` | run as they are: each takes the release from `wb_release()` or `wb_shipped_release`, and every file it reads by release is one this batch makes (`pcic_coverage_map.R` reads only `pcic_coverage.R`'s own report) |
| 37 | `data-raw/chinook_sites_data.R`, `data-raw/chinook_sites_map.R`, `data-raw/short_record_vignette_data.R`, `data-raw/short_record_vignette_map.R`, `data-raw/snow_pilot_data.R`, `data-raw/station_sources_bcwatertool.R`, `data-raw/station_sources_snapshot.R`, `data-raw/station_vignette_data.R`, `data-raw/station_vignette_map.R`, `data-raw/temp_loggers_nhg.R`, `data-raw/temp_loggers_ubr.R`, `data-raw/temperature_vignette_data.R`, `data-raw/temperature_vignette_map.R`, `scripts/air_station_check.R`, `scripts/channel_scale_pilot.R`, `scripts/channel_temp_compare.R`, `scripts/chinook_sites_use.R`, `scripts/departure_donors.R`, `scripts/departure_pcic.R`, `scripts/departure_site.R`, `scripts/departure_site_lib.R`, `scripts/departure_site_snow.R`, `scripts/mad_basin.R`, `scripts/scenario_basis.R`, `scripts/station_departure.R`, `scripts/station_hydat_join.R`, `scripts/station_regulation.R`, `scripts/station_sources_bound.R`, `scripts/station_sources_harvest.R`, `scripts/station_sources_portal.R`, `scripts/station_sources_probe.R`, `scripts/temp_baseline_own_line.R`, `scripts/temp_baseline_traits.R`, `scripts/temp_flow.R`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `scripts/temp_logger_thresholds.R` | kept on July by its setting, by a stop on any other release, or by July written in it; or not run in this batch; where the batch rebuilds its output, that output is on the line |
| 11 | `scripts/channel_temp_rule.R`, `scripts/departure_donors_rule.R`, `scripts/station_hydat_join_rule.R`, `scripts/segment_flow_compare.R`, `scripts/wb_gate_score.R`, `scripts/wb_refit_accept.R`, `scripts/wb_refit_accept_rule.R`, `scripts/wb_run_published.R`, `scripts/wb_share_snow.R`, `scripts/wb_zone_candidates.R`, `scripts/wb_zone_candidates_rule.R` | a registered rule, or a script that is the record of an earlier fit or build |
| 9 | `R/wet_bcenv_daily.R`, `R/wet_station_doy.R`, `tests/testthat/test-departure_site_parity.R`, `tests/testthat/test-temp_baseline_lib.R`, `tests/testthat/test-wb_refit_accept_rule.R`, `tests/testthat/test-wet_bcenv_daily.R`, `tests/testthat/test-wet_hydat.R`, `tests/testthat/test-wet_station_doy.R`, `tests/testthat/test-wet_station_select.R` | July named on purpose: the plausibility bound's source, an example, or a test's own fixture or July record |

### (c) Bundles, and the tests that read two: 24 rows, 0 false

`inst/vignette-data/` holds 18 files. No test reads a bundle together with a tracked report.

| rows | which | verdict |
|---|---|---|
| 5 | `segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `monthly_map.rds`, `chinook_sites_values.rds` | rebuilt by this batch, all on the line |
| 7 | `chinook_sites_map.rds`, `short_record_values.rds`, `short_record_map.rds`, `station_daily.rds`, `station_map.rds`, `temperature_values.rds`, `temperature_map.rds` | not rebuilt; HYDAT 2026-07-17 in each |
| 6 | the four `life_history_*.csv`, `temperature_chain_nodes.csv`, `temperature_chain_edges.csv` | no release and no build in them |
| 1 | test: `segment_map.rds` and `segment_values.rds`, one build and receipt | both rebuilt |
| 1 | test: `monthly_map.rds` and `monthly_values.rds`, one HYDAT date | both rebuilt since round 3's fix |
| 1 | test: `chinook_sites_map.rds` and `chinook_sites_values.rds`, sites and donor gauges | one rebuilt, on July's release: the site reports' donors do not come from the flow build, so the sets stay equal |
| 1 | test: `short_record_map.rds` and `short_record_values.rds` | neither rebuilt |
| 1 | test: `temperature_map.rds` and `temperature_values.rds` | neither rebuilt |
| 1 | the segment-discharge article's setup: one build, date, run and HYDAT release across its two values bundles | both rebuilt; it takes only the outline from `station_map.rds` |

### (d) The umbrella bodies: 3 rows, 0 false

| body | against the file | verdict |
|---|---|---|
| #392 | batch 66's 21 lines compared by script | identical, the heading apart |
| #393 | batch 67's 62 lines compared by script | identical, round 3's fixes included, so it carries the finding's omission too |
| #394 | batch 68's 20 lines compared by script | identical, the heading apart |

### (e) 40 of round 3's held rows, drawn at random: 0 false

Drawn with Python's `random.seed(20261227)` and `random.sample()` over 443 rows: 110 sentences of (a), 129 paths of (b) and 204 files of (c).

| rows | which | source | verdict |
|---|---|---|---|
| 1 | 1797-1807, sentence 1: three things that each need the refit | the members #389, #76, #334 | held |
| 1 | 1797-1807, sentence 3: 08KD006 left for the next release's refit on 2026-10-27 | #133's comment of that date; `research/station_snap.md:7,49` | held |
| 1 | 1816-1819, sentence 2: the shipped release scored before and after | `wb_fit_accept.R` compares two releases under one scoring code, so it cannot show #389's effect | held |
| 1 | 1816-1819, sentence 3: 08KH006 would be added | move 44's findings; local database: segment 702643531 is coded 100.458399.184471 and its polygon 100.458399.171300, below it | held |
| 1 | 1825-1828, sentence 3: the script takes only a later release | `wb_fit_accept.R`, the stop on `args[2] <= args[1]` | held |
| 1 | 1834-1835: any upload makes the two Gosnell reports run again | `chinook_sites_data.R:466-469` | held |
| 1 | 1836-1837, sentence 2: if the snap stays as it is, #76 is 08KD006 alone | `research/station_snap.md:47-48`: 08EC013 already returns the upper segment | held |
| 1 | 1865-1868, sentence 2: waiting saves a build and a reload | each upload changes the build its readers load; three of the reload issues seen open, the fourth not looked for | held |
| 1 | 1881-1887, sentence 5: most stations outside HYDAT on these segments read routed PCIC | `segment_lut_area.txt:120-136`: 14 of 16 | held |
| 2 | batch 66: `segment_depth_20260717.txt`, `research/discharge_publish.md` | the first is marked new; the second exists and holds the area rule | held |
| 6 | batch 67: `scenario_basis_20260717.txt`, `readme-pick.png`, `discharge_publish.R`, `wb_cv_lib.R`, `helper-fwapg.R`, `test-publish_report_live.R` | the bundle's md5 on the report's line 9; `readme_figure.R:18`; the balance's description and its stop on the shipped release; `wb_cv_lib.R:44-51`; the migration it names; the July fixture | held |
| 7 | batch 68: `pcic_routed_compare_20260717.txt`, `segment_group_BULK_20260717.txt`, `segment_lut_area.txt`, `man/wet_segment_monthly.Rd`, `pcic_channel_scale.md`, `segment_group.md`, `segment_daily_output.R` | each names the routed run, the live build or how routed rows are treated | held |
| 12 | (c), batch 67: `R/wet_station_select.R`, `temperature_vignette_data.R`, `pcic_coverage_20260717.txt`, `wb_small_basin_20260717.txt`, `wb_validation_aet-cfu.txt`, `air_publish_lib.R`, `wb_aet_compare.R`, `wb_gate_score.R`, `wb_zone_candidates_lib.R`, `test-wb_run_published_lib.R`, `test-wet_bcenv_daily.R`, `test-wet_catalog.R` | each opened: a report the closing phrase covers, the 2025-10-14 record, another tree, or nothing in it that moves | held; the coverage report is covered, the script that writes it is the finding |
| 4 | (c), batch 68: `channel_temp_compare.txt`, `departure_site.R`, `discharge_network_join.R`, `discharge_publish_own.R` | a record naming the runs before; the next two read the live or the loaded build; the last is a list the batch adds no file to | held |

Round 3's row for `scripts/pcic_coverage.R` was not in the draw. Its class, "run or read as it is", is the one false row found in round 3's tables, through (b).

### Total

151 rows walked: 9 changed sentences and paths, 75 files, 24 bundle rows, 3 bodies, 40 redrawn rows. False: 0 sentences and 1 true omission, `scripts/pcic_coverage.R`.
