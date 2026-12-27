## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of the 14 H3s under Mechanisms (table rows skipped); the other 25 H3s not read
- code-check-r.md: none applies to the added prose; 139 not read
- code-check-shell.md: none applies; 78 not read
- code-check-spatial.md: none applies; 103 not read

index, diff and changed files read from file, in part: the index was searched by term, not read whole; of the diff, the change since round 3 and batch 67 whole; the changed files in the repository. The rest was not read again.

## Findings

- **[severity: fragile]** planning/backlog.md:1855 (batch 67's Touches line; the same line in #393) — `scripts/scenario_basis.R` is missing, and it stops on the bundle this batch makes once move 44's recommended snap is in, on either release.
  - The line has `data/checks/scenario_basis_20260717.txt` rewritten, so the script is run on July's setting. It reads its gauges from `inst/vignette-data/monthly_values.rds` (`scripts/scenario_basis.R:184`), which this batch remakes, counts the Fraser gauges with an outlet, and stops unless the count is the one in the pilot's July report (`:199-202`). That report says 73 and is not made again.
  - The recommended snap moves two calibration gauges in the Fraser that carry too little routed flow today to be counted: 08KH006 to segment 702643531 and 08KG003 to 700413104. Each new segment holds a placed PCIC outlet of its own (2010121 and 2010100), and routed flow there is about 0.92 and 0.88 of observed, over the 0.2 cut.
  - I replayed the script's gauge block on the local database: 73 with today's bundle, 74 with 08KH006 moved, 75 with both. The run would stop with "75 Fraser gauges with an outlet, the pilot's Domains line says 73". A newer release that adds or drops a Fraser gauge does the same.
  - It is not only a number to edit: rule 5's registered text fixes its population as the pilot's gauges, "73 in the pilot's report" (`:64-65`). The parked plan of move 44 (its task plan and findings) does not name the script either.
  - Fix: either say the scenario report stays as July's record and take it off the line (`scripts/pcic_coverage.R` reads only its verdicts, and no test holds it to the present bundle), or add `scripts/scenario_basis.R` to the line, to keep to the pilot's own 73 gauges. Batch 68's Touches line (1892) lists the same report and meets the same stop after this batch.
  - **Rule:** none

## Claims table

### (a) The lines changed since round 3: 5 rows, 0 false

| line | claim | source | verdict |
|---|---|---|---|
| 1833 | the rule takes a second dated amendment first | `runoff_products_rule.R:128` names July; both scripts hold the file to Amendment 1's commit (`runoff_products_compare.R:82-85`) | held |
| 1833-1834 | then the crosswalk is run again, and then the comparison | `runoff_products_compare.R:238-252` reads the crosswalk's report and table and stops when a gauge's area is not the table's | held |
| 1835-1836 | the coverage report looks for the two reports under its own release's date | `pcic_coverage.R:45-46` | held |
| 1835-1836 | those two stay July's, and one edit is enough | no `_<newer>` copy is made of either; the rest of the script reads files this batch makes, and takes only verdict and count lines from the two (`:131-155`) | held; the scenario report's rerun is the finding |
| 1855 | `scripts/pcic_coverage.R` added | exists; it is the file to edit | held |

### (b) Scripts that build a file name from the release: 57 files, 1 false

The set: every `.R` file in `scripts/` and `data-raw/` (148) parsed, and each call that builds a file name from a release, or calls a shared path helper, taken: 146 calls in 57 files. The scripts that reach such files only through a library they source are covered by the library's row.

| files | which | verdict |
|---|---|---|
| 17 | `discharge_publish.R`, `gauge_monthly_compare.R`, `geoglows_crosswalk.R`, `monthly_vignette_data.R`, `segment_vignette_data.R`, `pcic_coverage.R`, `pcic_routed_compare.R`, `runoff_products_compare.R`, `segment_output.R`, `station_snap_sweep.R`, `wally_compare.R`, `wb_cv_lib.R`, `wb_fit_accept.R`, `wb_fit_lib.R`, `wb_gauge_diversion.R`, `wb_small_basin.R`, `wb_stations.R` | on the Touches line |
| 17 | `discharge_network_join.R`, `discharge_publish_lib.R`, `pcic_coverage_map.R`, `segment_daily_output.R`, `segment_group.R`, `segment_lut_area.R`, `segment_vignette_map.R`, `vignette_data_lib.R`, `wb_aet_compare.R`, `wb_map.R`, `wb_output.R`, `wb_pooled_test.R`, `wb_score_md5.R`, `wb_shape_daily.R`, `wb_share_donor.R`, `wb_term_diagnose.R`, `wb_validate.R` | run as they are: every file they read by release is one this batch makes |
| 14 | `channel_scale_pilot.R`, `channel_temp_compare.R`, `chinook_sites_data.R`, `departure_donors.R`, `departure_pcic.R`, `departure_site.R`, `departure_site_snow.R`, `short_record_vignette_data.R`, `station_sources_bound.R`, `station_sources_probe.R`, `temp_baseline_traits.R`, `temp_flow.R`, `temp_flow_inputs.R`, `temp_flow_lib.R` | July by the setting, by a stop on any other release or by July written in it; or not run in this batch. The Gosnell snow reports take no published flow, so the two site reports' rerun does not reach them |
| 1 | `scenario_basis.R` | July by its setting, but it stops on the new bundle: **the finding** |
| 6 | `segment_flow_compare.R`, `wb_gate_score.R`, `wb_refit_accept.R`, `wb_run_published.R`, `wb_share_snow.R`, `wb_zone_candidates.R` | the record of an earlier fit or build |
| 2 | `scenario_basis_lib.R`, `temp_loggers_nhg.R` | caught by the search, but the name is not a HYDAT release's |

### (c) Umbrella #393 against batch 67: 4 rows, 0 false

| part | verdict |
|---|---|
| the text from "One refit" to the end of the gate, 70 lines, the Touches line among them | the same, byte for byte |
| waits on moves 44 and 52 | as move 53's row |
| members #389, #76, #334 | as the batch and the table of batches |
| "Why here" | as the table of batches |

66 rows walked, 1 false: `scripts/scenario_basis.R`, missing from batch 67's Touches line.

Checked for private text in the lines changed since round 3: machine names, network addresses, home paths, private repositories and links. None found.
