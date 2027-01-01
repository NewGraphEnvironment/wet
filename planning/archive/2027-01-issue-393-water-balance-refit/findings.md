# Findings — Backlog move 53: The next refit of the water balance (#393)

## Issue context

**If we do it:** one refit puts the calibration gauges on the area above them and takes the snap and the wording that were held for it. **If we never do:** each stays wrong or waits for a rebuild of its own, and the balance stays on a HYDAT release that is no longer served.

Order: `planning/backlog.md`, move 53. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 53, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** moves 44 and 52, ticked in `planning/backlog.md` first.

## Batch 67: The next refit: a newer HYDAT release, gauges on the area above them, and the snap and wording held for it

**Why here:** each of the three needs the stations file, the province run or every score made again, and one refit pays for all of it once; it follows move 44, whose snap rule the stations file takes

One refit of the water balance takes three things that each need it. #389: today 11 of the 336 accepted calibration gauges, and
2 of the 117 accepted short-record test gauges, stand on a segment measured further down its river, so their depths are over a larger or smaller area than the one above the gauge, 6.3 % at
07FD004 and under 3 % at the rest. #76: 08KD006's new snap, which the owner left for the next HYDAT release's refit on
2026-10-27. #334: the wording on zone shares and `zp<k>`, in files whose md5s name the province run and the scores, so
an edit alone makes both again. The refit also takes whatever move 44 decides on gauges snapped off their river. ECCC serves
HYDAT 2026-10-19, and only until its next release, so the refit takes whichever is served when it starts: the window is fixed at
1981 to 2010, so a later one brings revisions and no new years. A backup is kept before anything reads it.

What the refit meets, read for this pass.

- **#389's area is in `scripts/wb_cv_lib.R`,** not the stations file: the fit takes the province run's accumulated area
  at the gauge's polygon, and the four scripts #389 names take it from there, so one edit there changes the fit and all four.
  The run holds no area above the gauge, so that is read from the main-flow tree and carried, most simply in the stations
  file. The guard on routed PCIC's error compares at the one decimal `scripts/pcic_routed_compare.R` prints, which the
  change does not move, so both compare at more first.
- **What #389 does to the fit is measured apart.** Both sides of the acceptance rule would carry the new area, so it judges the
  release alone. The shipped release is scored before and after the change, and the difference in held-out error,
  overall and at those gauges, is reported beside the verdict.
- **The gauges are listed again** on the stations file the refit makes: move 44's recommended snap would add 08KH006.
- **#76 needs the database changed first.** The local fwapg does not hold the tie-break in `fwa_indexpoint()`. The fork has it as one
  migration file of three. That file alone replaces one function. The fork's own update script would apply all three here, since
  this database records no version: they also replace both `fwa_watershedatmeasure()` functions and refill
  `whse_basemapping.fwa_named_streams`. `research/station_snap.md`, the live snap tests and `scripts/station_snap_sweep.R` were all
  written for an earlier version of that file, so they are held to the present one, in a trial, before the owner is asked.
- **The acceptance script reads both fits from one province run,** and refuses one not current under today's scoring code
  (`scripts/wb_fit_accept.R`). #334's edits give the run a new key, so the shipped release's fit is made again under
  the new run before the newer one is compared with it. The script takes only a later release. A refit on the shipped one needs
  an acceptance rule of its own, registered before any score, since `scripts/wb_refit_accept_rule.R` was written for one candidate.
- **Two checks stop on a province run they do not know** (`scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`):
  each takes a dated amendment.
- **The comparison with other groups' products stops on either release.** `scripts/runoff_products_compare.R` holds each gauge's area to
  its polygon's, which #389 parts, and its registered rule names both that area and the July release. So
  `scripts/runoff_products_rule.R` takes a second dated amendment, then `scripts/geoglows_crosswalk.R`, which matches on the gauges'
  areas, is run again, and then the comparison.
- **On a newer release the coverage report needs one edit:** `scripts/pcic_coverage.R` looks for the channel-scale and scenario reports under its
  own release's date, and those two stay July's.
- **Any upload makes the two Gosnell site reports run again,** on July's release: the comparison article's data script stops unless
  they read the live build.
- **Move 44's answers change what is left.** If it makes the stations file and the fit again itself, this batch is
  #389 and #334, and #76 too unless the database was changed first. If it leaves the snap as it is, #76 is 08KD006 alone.
- **It is probably two pull requests,** as the last refit was (moves 28 and 34): the refit, the tables and the upload, then the
  diagnostics and the article bundles. The last build of the flow tables took about 7.3 hours on a shared machine, and 45 minutes more to upload.
- **What it leaves alone:** the catchment tree and the temperature baseline read an earlier province run and are not made again. The
  tree's code list names `scripts/wb_small_basin.R` and the logger baseline's names `scripts/wb_fit_lib.R`, both edited here, so each report then
  stands as a record of the code before. Once the
  stations file is, the baseline's gauge frame can be rebuilt, and the owner is asked then about its three gauges.
- **One more may ride:** if fwapg has settled its downstream walk by then, #111 may change the fit's folds, which are
  hashed into the scores too. It stays a single until then.

The plan lists what reads the release, the run or the build by four searches: the release's date, `wb_release()`, `wb_hydat()` and
`wb_shipped_release` in `scripts/`, `data-raw/`, `R/` and the tests; what sources `scripts/wb_cv_lib.R`; what calls the catalogue or a segment reader; and the gauge counts, 315 and 283,
written as numbers in the scripts and the tests. #389 was split from move 50, so
it joins a move other than that one. Members: #389, #76, #334.

**Touches:** `scripts/wb_cv_lib.R`, `scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_stations.R`, `scripts/wb_fit_lib.R`, `scripts/wb_province.R`, `R/wet_zone_soft.R`, `R/wet_wb_fit.R`, `man/wet_wb_fit.Rd`, `scripts/wb_fit_accept.R`, `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`, `scripts/discharge_publish.R`, `scripts/segment_output.R`, `inst/receipt/discharge_fwa_v1.yaml`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-wet_station_daily.R`, `tests/testthat/test-publish_report_live.R`, `data/checks/wb_province_run.txt`, `data/checks/segment_lut_area.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/monthly_map.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `research/wb_runoff_annual.png`, `research/station_snap.md`, `research/water_balance_method.md`, `research/monthly_error.md`, `research/discharge_publish.md`, `research/segment_group.md`, `research/wally.md`, `research/runoff_products.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/temperature_bayesian_alignment.md`, `research/README.md`, `CLAUDE.md`, `tests/testthat/helper-fwapg.R`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `data/checks/station_snap_sweep_20260717.txt`, `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_compare.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `scripts/wally_compare.R`, `scripts/pcic_coverage.R`, `tests/testthat/test-vignette_data.R`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/discharge_network_join_20260717.txt`, a new report of `scripts/temperature_bayesian_alignment_check.R`, and each of the fit's, the tables' and the diagnostics' reports, new under a newer release's date or rewritten under the shipped one's; only if the shipped release is scored again, a new `scripts/wb_refit_area_rule.R` and a new `tests/testthat/test-wb_refit_area_rule.R`

Gate (the owner's):

- Which federal data: the newest release, or the July one the balance uses now? The newest brings recent corrections, under a rule
  for accepting it that is already written. July moves nothing else to a new release, but its rule has to be written first.
- May the local database take the change #76 needs? The one file is undone by loading the older function again. All three also
  replace two more functions and refill a table, so a copy of each is kept first.
- At the gauges whose area changes, is the climate the one read at the polygon, as published flow there has it, or the
  one above the gauge, as batch 66 measures it? The second fits those gauges on what the flow tables do not yet carry.
- Which other scripts move to the newest release? The departure, station and temperature scripts read the same default, and
  several of the departure and station ones stop on any release but July's: each keeps July's by its setting, or its rule is amended. Reports
  not rerun stay as records of the July release, the two Gosnell ones aside.
- Does the refit wait so that one build and one upload also carry batch 68, or the segment's own depth if move 52's
  answer was yes? Waiting saves a build and a reload in every repository that reads the flows, and holds the refit back.
- The upload, which replaces the published flows. The old ones come back only from a copy kept first.

| issue | title |
|---|---|
| #389 | Calibration gauges on segments measured further down their river: the area their depths are over |
| #76 | Order wet_ws_fetch() rows so province runs reproduce to the bit |
| #334 | Zone-share wording and the zp<k> documentation, for the next province run and rescore (from move 34) |

## Found while building move 52, 2026-12-28

- **The next flow build stops until 14 scripts are read and listed in `scripts/discharge_publish_own.R`.** None of them is in the list of scripts no segment table is built from, and `tests/testthat/test-publish_own.R` warns of them, as it did before move 52: `departure_donors.R`, `departure_donors_rule.R`, `station_day_stamps.R`, `station_hydat_join_years.R`, `station_regulation_lib.R`, `station_snap_compare.R`, `station_sources_bound.R`, `station_sources_harvest.R`, `temp_flow.R`, `temp_flow_forms.R`, `temp_flow_inputs.R`, `temp_flow_lib.R`, `temp_flow_recover.R` and `temp_flow_rule.R`. If this move builds no flow tables, it falls to the first one that does.
- Move 52's answer is no: the flow tables keep the depth of runoff as published (#388, closed), so nothing for it rides in this build.


## Read for the plan, 2026-12-28 (at e7335207)

### Probes

- ECCC's current release: `tidyhydat::hy_remote()` read `20261019` at 23:34 UTC. wet's cache holds `20260717` only.
- The local database (read-only): no `fwapg.db_version` table; `whse_basemapping.fwa_indexpoint(point, tolerance, num_features)` definition md5 `ac5caf794ea0bce610d75f9a86d35805`, with no ordering on the id after the distance; `fwa_watershedatmeasure()` still holds the `exbc` branch; `whse_basemapping.fwa_stream_networks_mainflow_tree` and `fwapg.mainflow_tree_area` are there.
- The fork's working branch, `db/migrations/`: `202610131654__watershedatmeasure_drop_exbc.sql`, `202610240132__indexpoint_tiebreak.sql`, `202611131236__namedstreams.sql`. The tie-break file's last change is 012fcdc (2026-11-19); its md5 is `8b1c6a3728769b6ed179dbea9dec5edb`; it holds no `include_disconnected`. The copy wet's sweep ran on has md5 `98d84a339d18f1eb11a917c60f9012ad`. The fork's `db/migrate.sh` creates `fwapg.db_version` at tag 0 when it is missing and then applies every file newer than the tag, so on this database it would apply all three.
- `wet:::wet_zone_stamp()` hashes the tokens of `R/wet_zone_soft.R` other than comments, so a comment edit there does not move a run's `zone_dist.txt` stamp; the run's key hashes the file whole.
- `tests/testthat/test-publish_own.R`: 5 tests, 0 failed, 1 warning ("a changed file that no table reads and the list does not name is reported").
- First-party installs where this was read: cd 0.6.13, crate 0.28.0 and fresh 0.67.0 current; the installed wet (0.15.1) and link (0.78.1) are behind. Every script of this pull request loads the source tree; link is read by the split issue's network join.

### Search 1: the release's date, `wb_release()`, `wb_hydat()`, `wb_shipped_release`

Files under `scripts/`, `data-raw/`, `R/` and `tests/` that write `20260717` (count of lines):

- tests: `test-wet_hydat.R` 28, `test-departure_site_parity.R` 16, `test-publish_report_live.R` 9, `test-wet_station_snap.R` 2, `test-wet_station_daily.R` 2, and one each in `test-wet_station_select.R`, `test-wet_station_doy.R`, `test-wet_bcenv_daily.R`, `test-wb_refit_accept_rule.R`, `test-temp_baseline_lib.R`, `test-scenario_output_lib.R`, `helper-hydat.R`
- the balance: `scripts/wb_gate_score.R` 12, `scripts/wb_validate.R` 4, `scripts/wb_small_basin.R` 4, `scripts/wb_fit_lib.R` 4, `scripts/wb_zone_candidates_rule.R` 4, `scripts/wb_fit_accept.R` 3, `scripts/wb_shape_daily.R` 2, `scripts/wb_refit_accept_rule.R` 2, `scripts/wb_gauge_diversion.R` 2, and one each in `scripts/wb_zone_candidates.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_stations.R`, `scripts/wb_share_snow.R`, `scripts/wb_share_donor.R`, `scripts/wb_pooled_test.R`, `scripts/segment_output.R`
- other groups' products: `scripts/runoff_products_rule.R` 7
- departure: `scripts/departure_site.R` 9, `scripts/departure_site_snow.R` 8, `scripts/departure_pcic.R` 8, `scripts/departure_site_lib.R` 4, `scripts/departure_donors.R` 3, `scripts/departure_donors_rule.R` 3, `data-raw/short_record_vignette_data.R` 6, `data-raw/chinook_sites_data.R` 5, `data-raw/snow_pilot_data.R` 3, and one each in `data-raw/short_record_vignette_map.R`, `data-raw/chinook_sites_map.R`, `scripts/chinook_sites_use.R`
- stations: `scripts/station_sources_harvest.R` 4, `scripts/station_sources_bound.R` 4, `data-raw/station_sources_snapshot.R` 4, `data-raw/station_sources_bcwatertool.R` 4, `scripts/station_sources_probe.R` 3, `R/wet_bcenv_daily.R` 2, and one each in `scripts/station_sources_portal.R`, `scripts/station_snap_compare.R`, `scripts/station_regulation.R`, `scripts/station_hydat_join.R`, `scripts/station_hydat_join_years.R`, `scripts/station_hydat_join_rule.R`, `scripts/station_day_stamps.R`, `R/wet_station_doy.R`
- temperature: `scripts/temp_flow.R` 2, `scripts/temp_flow_inputs.R` 2, and one each in `scripts/temp_flow_lib.R`, `scripts/temp_logger_thresholds.R`, `scripts/channel_temp_rule.R`, `data-raw/temp_loggers_ubr.R`, `data-raw/temp_loggers_nhg.R`

Files that call `wb_release()`, `wb_hydat()` or read `wb_shipped_release` (67): the balance's (`scripts/wb_cv_lib.R`, `wb_fit_accept.R`, `wb_fit_lib.R`, `wb_gauge_diversion.R`, `wb_map.R`, `wb_output.R`, `wb_refit_accept.R`, `wb_run_published.R`, `wb_shape_daily.R`, `wb_share_snow.R`, `wb_stations.R`); the tables and the publish (`scripts/segment_output.R`, `segment_daily_output.R`, `segment_group.R`, `segment_flow_compare.R`, `segment_lut_area.R`, `segment_depth.R`, `discharge_publish.R`, `discharge_network_join.R`, `pcic_routed_lib.R`, `vignette_data_lib.R`); the diagnostics (`scripts/gauge_monthly_compare.R`, `geoglows_crosswalk.R`, `runoff_products_compare.R`, `wally_compare.R`, `pcic_coverage.R`, `pcic_coverage_map.R`, `scenario_basis.R`, `scenario_output.R`, `channel_scale_pilot.R`, `channel_temp_compare.R`, `mad_basin.R`); departure, station and temperature scripts (`scripts/departure_donors.R`, `departure_pcic.R`, `departure_site.R`, `departure_site_snow.R`, `chinook_sites_use.R`, `station_day_stamps.R`, `station_departure.R`, `station_hydat_join.R`, `station_hydat_join_years.R`, `station_regulation.R`, `station_snap_compare.R`, `station_snap_sweep.R`, `station_sources_bound.R`, `station_sources_harvest.R`, `station_sources_probe.R`, `air_station_check.R`, `temp_baseline_own_line.R`, `temp_baseline_traits.R`, `temp_logger_thresholds.R`); and 16 data scripts (`data-raw/chinook_sites_data.R`, `chinook_sites_map.R`, `monthly_vignette_data.R`, `monthly_vignette_map.R`, `segment_vignette_map.R`, `short_record_vignette_data.R`, `short_record_vignette_map.R`, `snow_pilot_data.R`, `station_sources_bcwatertool.R`, `station_sources_snapshot.R`, `station_vignette_data.R`, `station_vignette_map.R`, `temp_loggers_nhg.R`, `temp_loggers_ubr.R`, `temperature_vignette_data.R`, `temperature_vignette_map.R`).

After the pin moves, each of these reads the new release unless it is run with `WET_HYDAT_RELEASE=20260717` or names July itself.

### Search 2: what sources `scripts/wb_cv_lib.R`

`scripts/wb_validate.R`, `wb_aet_compare.R`, `wb_pooled_test.R`, `wb_shape_daily.R`, `wb_share_donor.R`, `wb_refit_accept.R`, `pcic_routed_compare.R` (this pull request's chain); `scripts/wb_zone_candidates.R`, `wb_term_diagnose.R`, `wb_gauge_diversion.R`, `wb_small_basin.R`, `gauge_monthly_compare.R`, `geoglows_crosswalk.R`, `runoff_products_compare.R`, `departure_pcic.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R` (the split issue's, or records). Two tests name the file in a planted example only.

Where the gauge's area is read through `cal`: `scripts/pcic_routed_compare.R:36,69,121-124,157,216`; `scripts/gauge_monthly_compare.R:205,213-214,252,645,767`; `data-raw/segment_vignette_data.R:65,163`; `data-raw/monthly_vignette_data.R:361,369`; `scripts/runoff_products_compare.R:179,247,484,527` (line 484 holds it equal to the polygon's); `scripts/geoglows_crosswalk.R:165,169,189,306`.

### Search 3: what calls the catalogue or a segment reader

Scripts: `scripts/discharge_publish.R`, `discharge_publish_lib.R`, `discharge_publish_own.R`, `vignette_data_lib.R`, `vignette_map_lib.R`, `pcic_routed_lib.R`, `pcic_coverage.R`, `pcic_coverage_map.R`, `segment_group.R`, `segment_lut_area.R`, `segment_depth.R`, `segment_flow_compare.R`, `segment_area_compare.R`, `segment_point_trees.R`, `segment_traits.R`, `station_regulation.R`, `station_snap_compare.R`, `departure_site.R`, `departure_site_snow.R`, `chinook_sites_use.R`, `channel_scale_pilot.R`, `temp_baseline_own_line.R`, `temp_flow.R`, `temp_flow_inputs.R`, `wb_run_published.R`, `air_publish.R`, `air_publish_lib.R`, `air_point_compare.R`, `air_station_check.R`. Data scripts: the four article bundles' (`segment_vignette_data.R`, `segment_vignette_map.R`, `monthly_vignette_data.R`, `monthly_vignette_map.R`), `chinook_sites_data.R`, `chinook_sites_map.R`, `short_record_vignette_data.R`, `short_record_vignette_map.R`, `snow_pilot_data.R`, `station_vignette_map.R`, `temperature_vignette_data.R`, `temperature_vignette_map.R`, `discharge_fixture.R`.

### Search 4: the gauge counts written as numbers

- 315: `scripts/geoglows_crosswalk.R:169`, `scripts/runoff_products_compare.R:164,167,837`, `scripts/runoff_products_rule.R:32`, `tests/testthat/test-vignette_data.R:187`, and in comments at `scripts/wb_validate.R:79` and `scripts/departure_pcic.R:57`
- 283: `scripts/wally_compare.R:116`, `scripts/runoff_products_compare.R:190,837,901`, `scripts/runoff_products_rule.R:85`
- 336 and 117 are written in no script or test

All are the split issue's but the comment in `scripts/wb_validate.R`, a hashed file, which is left as it is.

### Tracked reports named for July's release

68 files under `data/checks/` carry July's date in their name. This pull request writes new ones under the new release's date for: the stations, the eleven validation reports, the AET comparison, the pooled-zone test, the acceptance, the daily shape, the donor shares, the output, the routed comparison, the segment table, the daily table and the publish. It rewrites two of July's: the snap sweep and the new area comparison. The rest stay as records of July's fit or go to the split issue.

### Times, from earlier builds' archives

Province run 14.6 to 25 min; one scoring chain 11 min with five variants at a time; monthly table 8.5 to 13 min; daily table 142 to 172 min; BUILD 3 h 11 min to 4 h 17 min; upload 45 min; row-by-row comparison of two builds 6.5 min; two-drainage rehearsal 10 min.

## Errors that cost a retry

- 2026-12-28: the issue body was edited between the plan's first read and the baseline (a section "Found while building move 52"); the re-read before the baseline caught it, and the plan took in the 14 scripts for the publish list.

## Phase 1, 2026-12-29

### What moved on main since the park

CLAUDE.md, NEWS.md, `planning/backlog.md`, `research/README.md` and `scripts/discharge_publish_own.R` (move 45, #342). Read against the phases that edit them: the new temperature scripts are already in the publish list, and nothing else touches a phase. The plan stands.

### Every use of a gauge's area in the scripts of Phases 4 and 5, and the area it must read

| where | what it does | area |
|---|---|---|
| `scripts/wb_cv_lib.R`, `with_predictors()` | observed depth, `area_km2`, `area_ratio_fwa`, `area_class`, the folds' leak share | the gauge's |
| `scripts/wb_aet_compare.R:213` | error under 100 km2 | the gauge's, through `area_km2` |
| `scripts/wb_shape_daily.R:349` | held-out depth back to flow at a gauge | the gauge's, as the segment tables scale flow |
| `scripts/pcic_routed_compare.R`, errors | routed flow to depth, against observed depth | the gauge's, both sides |
| `scripts/pcic_routed_compare.R`, the pick | routed against the balance | the polygon's, as `scripts/segment_output.R` picks before it scales |
| `scripts/wb_output.R`, major rivers | the watershed's modelled flow beside observed flow | the polygon's: the watershed table's own row, unscaled |
| `scripts/segment_output.R`, `scripts/segment_daily_output.R` | read no gauge | - |

The split issue's: `scripts/runoff_products_compare.R:484` holds the gauge's area equal to the polygon's and stops on this change; `scripts/geoglows_crosswalk.R` matches on `upstream_area_m2`; `scripts/gauge_monthly_compare.R:205` and the two bundles take depth over it and should follow.

### Rehearsals before the review (throwaway copy, the shipped run linked, the database as it stands)

- `scripts/wb_stations.R` on July's release: 336 accepted, 352 selected; against the shipped file only the seven rows the plan lists and `lake` at the 36 refused rows differ, beside the two new columns. 12 calibration gauges are in the case, the 11 the area report lists, at its areas, and 08KH006 (11,620.87 against 11,558.37 km2); 2 test gauges. The furthest tree area from HYDAT's gross is 07FD004's, +3.1 %. 18 s.
- `scripts/wb_validate.R cfu`: runs, 42 s on a busy machine.
- `scripts/wb_gauge_area_compare.R`: runs; the fit made again over the gauge's own area equals the stored scores, and the first two columns part only at 08KH006, 08MH141 and 10BB002.
- `scripts/wb_release_changes.R` on one fit against its own published tables: 0 watersheds changed of 3,223,412, 0 defaults moved of 4,532,843.

## Errors that cost a retry, 2026-12-29

- ECCC answered 403 partway through `wet_hydat()`'s download, twice, ten minutes apart: the first requests of a burst are answered and the next refused. `tidyhydat` 1.0.1 sends about six (the index is read for each of three checks, then a HEAD and the file).
- The published watershed parts leave out the 22,041 watersheds with no value; the fit's `output/` carries them as `NA`. The changes report pairs on values.
- The 403 is not only a burst limit: the host's `robots.txt` (read once, 2026-12-29 18:41 UTC) disallows the folder HYDAT is served from, for every agent. No further scripted request is made; the file is asked of the owner (open decision 1). `wet:::wet_hydat()` and `tidyhydat` both read that folder by script, which is worth an issue of its own.

### The review, round 1 (staged diff, 2026-12-29)

Three real findings, all fixed, none in the area calculation: a stale help page; `zp<k>` worded as a share-weighted mean where the code takes the mean of share times P (two equal cells at 1,000 and 400 mm, one in the zone: the code gives 500, that wording 1,000); the changes script comparing the new fit's rivers with themselves on one release, which now stops. `review-staged-round1.md`.

### The fork's migrations, read before the trial

- The three files at the fork's 7e4327b (md5 `a048f8e2`, `8b1c6a37`, `b5605e68`). The first warns that a database without the cross-border watershed polygons loses area outside BC: this one holds 2,053 of them in 40 watershed groups, and its hydrosheds and NHD tables are empty, so the old branch reads nothing.
- The merged tie-break moves 08KD006 (to 703862887, 2,861.1 km2) and 07EA001's candidate, leaves 08EC013, and leaves 07FA007's two stream-head candidates where `fwa_locatealong()` finds nothing: only the unmerged rework mended those, so that live test is removed. 08LB050's catchment comes back at 287.5 km2 through the other migration, which drops the border test that raised the error.
- 25 planted ties (joints of the Willow River): the upper segment at 13 before, 25 under the trial. The test helper asks this of the function.
- No wet code reads `whse_basemapping.fwa_named_streams`. Its refill locks the table until the transaction ends, so the sweep tries it apart, briefly.

### Kept from the rehearsals, for the later phases

- Phase 4's cross-check, July's release rehearsed before the database change: gate 30.52 against 30.65 % at headwater gauges (published 30.57 and 30.69), donor shares ship; the area comparison 27.451, 27.448 and 27.410 over all gauges, 22.865, 22.866 and 21.881 at the gauges whose area changes; routed PCIC 22.327 and the balance 27.565 over 290 gauges. The tie-break then moves 08KD006, so the real run may differ at that gauge.
- Phase 6's split issue: with move 44's snaps the gauges where routed PCIC is far too low fall from 7 to 4, so the count without them is 286, not 283, on July's release too. The hard-coded 283s listed above and the article's change whatever the new release does.
- Phase 5's set-aside: the only copy of the published tree found on disk is the one from before move 50, so the live tree is downloaded and verified against its manifest before anything replaces it.

### The sweep of the fork's migrations, 2026-12-29 (26 min 55 s)

- As the plan expects: 08KD006 is the only station that moves, 08EC013 stays, 0 of 490 change acceptance, every function has its old definition after the rollback. The before run differs from the shipped stations file at the seven gauges move 44 moved, and nowhere else. `research/station_snap.md` holds the numbers.
- A gap in the sweep itself (fixed with round 2): it takes a picked position from the five candidates, and since #341 a snap can land on a segment that is not one (07GC001, 08BB001, 08KH006), so its catchment lines cover 487 of the 490. Probed apart, before and under the trial, the three give 2,402.6, 15,345.3 and 11,571.0 km2 both ways. It now takes the measure on the snapped segment itself, as `vm_catchments()` does, and runs again.

### The review, round 2 (2026-12-29)

Two real findings, both fixed. The sweep's check that the refilled table was back counted rows, and the refill keeps the count (11,681 both ways, 11,666 geometries different): it now compares every row. The changes script held its copy of the published tree to the copy's own manifest, so an earlier build passed: it now takes the live build's md5 from the published release's publish report and the province run from its output report. Tried on both: the build set aside before move 50 is refused, the live manifest accepted. The second sits where round 1's third finding was fixed (release equal, run and build not), so the loop ends on the table of planted defects. `review-staged-round2.md`.

### The planted defects (Phase 1 review, 2026-12-29)

Each planted alone in a copy of the tree, the two test files run on it (10 tests, all passing unplanted, the database one included). 25 of 26 fail a test. The one that does not, comparing the codes as text, is no defect on this data: every local code is a label of 3 digits and then labels of 6 (0 others among 95,634 polygons in 8 groups), so text and `ltree` sort alike. The first run also missed the own-line test in the query; the database test now holds four segments off their polygon's line whose polygon is coded further down, and catches it.

| planted | result |
|---|---|
| area: the case never taken | caught |
| area: the tree's area at every gauge | caught |
| area: a source named the wrong way round | caught |
| area: another polygon than the snap's let through | caught |
| area: a missing tree area let through | caught |
| area: a segment not read let through | caught |
| area: a segment read twice let through | caught |
| query: hectares left as they are | caught |
| query: the codes' order reversed | caught |
| query: the codes compared as text | no difference |
| query: the own-line test dropped | caught |
| query: segments with no tree row dropped | caught |
| fit: the polygon's area kept in the case | caught |
| fit: the polygon's area lost | caught |
| fit: a file with no gauge area let through | caught |
| fit: an area and source that disagree let through | caught |
| changes: watersheds paired by row | caught |
| changes: a watershed listed twice let through | caught |
| changes: % of the new value | caught |
| changes: a zero counted in the shares | caught |
| changes: the wrong field of a river's row | caught |
| changes: defaults paired by row | caught |
| changes: a default in one table counted as moved | caught |
| changes: an unnamed source let through | caught |
| changes: an earlier build let through | caught |
| changes: another run's river report let through | caught |

### The review, round 3 (2026-12-29)

Three findings, all fixed, none in the area calculation. The area comparison took any run directory as "published": five others on disk pass its checks, one of them the run before blending, which has the same scoring code; it is now held to the run and scoring code in the publish report. The research file said the database has no hydrosheds or NHD table (it has both, empty) and counted 29 border positions of 487 stations where the text beside it counts 490 (30). The round's list of every guard in the diff, with what each is computed from, found one more gap of the same kind, also closed: the new release's output report is held to the run in use.

The review of Phase 1 ends here, on that list and on the planted defects above. The mechanism of all three rounds: a guard that shows a thing agrees with itself, where the sentence beside it says it is the one meant; what was missing each time is a second record, made elsewhere, that says which.

### Before the database change (2026-12-29)

- Undo saved under `data/logs/393/undo/`: the four definitions of `fwa_indexpoint()` and `fwa_watershedatmeasure()`, the md5 of all 42 functions in the schemas the fork writes, and a dump of `fwa_named_streams` (11,681 rows, read back; rows' md5 `0e71214bb8f4b5b128e8841283910f43`). The undo loads the functions and the dump and drops `fwapg.db_version`.
- The fork holds the three migrations and no others. Its update script needs bash 4.3 or later (`${sorted[-1]}`).

### The database change (2026-12-29, 19:41 UTC, 19 s)

- The fork's update script applied its three migrations at 7e4327b (log `data/logs/393/migrate.log`), with nothing else connected. `fwapg.db_version` holds 0, 202610131654, 202610240132 and 202611131236.
- Of the 42 functions recorded before, three moved, each to the md5 the trial gave: `whse_basemapping.fwa_indexpoint(geometry, ...)` to `7dfc7dab...`, both `fwa_watershedatmeasure()` copies to `b4068974...` and `4207257c...`. `fwa_named_streams` holds 11,681 rows, all names distinct, in 24,797 line parts, as under the trial.
- The sweep before it, run again with the position fix, covers all 490 stations: 30 picked positions with an upstream border crossing, 443 catchments within 10 % of gross (441 before), one snap moved.
- The live snap tests under `WET_FWAPG_CURRENT=true`: 14 tests, 0 failed, 0 skipped.

### July's stations file on the migrated database (2026-12-29)

- Made twice, md5 `313a76dd...` both times, and its report `07b38780...` both times (kept under `data/logs/393/`; the tracked report restored).
- Against the shipped file, as the plan expects and nothing else: calibration segments at 08KD006, 08KG003, 08KH006, 08MH141, 10BB002 and 10BC001, test segments at 07GC001 and 08BB001, `lake` at 16 and 20 rows, all of refused snaps, and the two new columns. Selected 352 and 137, accepted 336 and 117, unchanged.
- Gauges in the case: 12 calibration (07EA007 07FB001 07FD004 08JB002 08KF001 08KH006 08NE039 08NK016 08NL050 08NP004 10AC004 10BE012) and 2 test (08DA009 10BB001). The tree's area over HYDAT's gross is 0.996 to 1.031, well inside 10 %.
- 08EE013 and 08EE004 are accepted calibration stations; 08EE003 is not one.

### The province run under the new key (2026-12-29)

- Key `47d09f623f`. Smoke test on BULK and SALR 19:48 to 19:52 UTC, both samples `identical()` to the shipped run's; full run 19:52 to 20:07 UTC, 15 min 30 s with 4 workers (244 groups, the two from the smoke test kept); `data/checks/wb_province_run.txt` holds both logs.
- `scripts/wb_run_compare.R` against `042b51cc4a`: IDENTICAL, 277 of 277 files byte-identical. So the key moved for the wording alone, and nothing a fit reads from the run changed.

### July's fit under the new run (2026-12-29, 20:13 to 20:27 UTC)

- `pooled_variant.txt` carried from the shipped fit, which holds no `aet_decision.txt`. Ten variants, the comparison, cfu, the pooled-zone test, then all ten, the comparison and cfu again: cfu wins both times, the test fixes `none` again (46.2 % against 76.3 % on 39 decision gauges). Scoring code `14213f5b...`; AET cfu, snow share predictors, donor shares, adjustment kept through the headwater arm.
- Held out, against the tracked July report: all 27.4 % (27.5), headwater 30.52 % against raw 30.65 % (30.57 and 30.69), nested 17.8 % (17.8). Zone 06, with 3 gauges, moves most: 23.6 to 21.1 %. The rehearsal's figures hold after the tie-break.
- July's rewritten reports are kept under `data/logs/393/fit_20260717/` and the tracked ones restored.

### HYDAT 2026-10-19 (2026-12-31)

- The owner downloaded the zip by hand (md5 `8e0ca045f2dd9d61add64ea100380527`). `Hydat.sqlite3`: 1,302,107,136 bytes, md5 `739e1d83b2246cee9e9c230dded85744`, quick_check ok, `VERSION` 2026-10-19; installed in wet's cache by its own checks.
- `origin/main` (0.18.1: moves 55 and 23) merged before this at f84799e9; it touches no file the province run or the scores hash.
- Its stations file, made twice: md5 `1c80d47c...`, report `45310df7...`, both times. Calibration: 352 selected, 336 accepted, the same gauges, segments, gross areas and years as July's. Test: 139 and 119, two more than July's (08NN003, 08NN026) and none lost. In the case: the same 12 and 2 gauges, the tree's area over gross 0.996 to 1.031. 08EE013 and 08EE004 are calibration gauges, 08EE003 is not. So a change in the scores comes from corrected flows, not from another set of gauges.
- The new release's first scoring pass takes about 4.6 minutes a variant where July's took 40 s: July's fit began with its `pooled_variant.txt`, and a new release has none until `scripts/wb_pooled_test.R` runs, so every fold chooses the pooled-zone variant by an inner cross-validation. The first-pass scores are not the ones a fit ships on; the pass after the test rescores all ten.

### The new release's fit, and the acceptance (2026-12-31)

- **HYDAT 2026-10-19 changes no daily flow in 1981-2010 at any gauge the balance uses.** Read from both releases side by side: 336 calibration gauges, 97,992 station-months, and 119 test gauges, 7,427 station-months, 0 days differing. What it adds is later months (885 at the calibration gauges after 2010) and the two test gauges. So the expectation written above, that a change in the scores would come from corrected flows, had nothing to act on.
- The new release's fit equals July's remade fit: every element of `fits.rds` but the release and two md5s, and every element of the cfu scores but the release and the code md5, is `identical()`. cfu in both passes, pooled test `none`, snow shares, donor, gate PASS at 30.52 % against raw 30.65 %. Scoring code `7dd01a127ea7e09de4b6a9da82e26de9`.
- `scripts/wb_fit_accept.R 20260717 20261019`: SHIPS, +0.00 points, 30.52 % both, 238 headwater gauges in both.
- What moves the published fit is the gauges' area alone (`wb_gauge_area_compare_20260717.txt`): headwater 30.573 % as published, 30.519 % with it; all gauges 27.451 to 27.410; the 12 gauges 22.865 to 21.880; nested 17.800 to 17.802.

### Branch review, round 1 (2026-12-31)

- One finding, fragile, fixed: `scripts/wb_release_changes.R` took any files under the new fit's `output/` and `segment/`, so a segment table with a drainage missing gave a report with exit 0 and no default moved. It now holds the table to its segment report (run, scoring code, the files' times, every drainage of the balance output) and the defaults it reads to the report's count by source, and names the commit the table was built at.
- The reviewer ran the script to its end against the set-aside tree with stand-in new tables: 4,532,843 published defaults, about 5 minutes, 4.2 GB at the peak.

### Branch review, rounds 2 and 3, and what moved routed PCIC's score (2026-12-31)

- Rounds 2 and 3 clean at 431d89dd and 16b25b2c; no round found a defect inside a fix.
- Routed PCIC's own error at the gauges, 23.1 to 22.3 % over 290 and 11.8 to 7.0 % over the 19 largest, is **the snaps, not the gauges' area**: the error is flow over flow, so the area cancels. 08KH006, 08KG003 and 08MH141 moved off side channels onto the river (#361) and 08KD006 by the tie-break (#393); 08KH006 alone is the change over the 19 largest. Say so in the research text.
- The rehearsal's first run stopped at `scripts/segment_output.R`'s province-wide count of the segments in the case (38 in two drainages, 53,833 in the province): the clone's copy of that number is changed, nothing here.

### What the refit moves against the live tables (2026-12-31, `wb_release_changes_20261019.txt`)

- 3,223,412 watersheds with a value in both, none lost or gained. The annual depth changes by a median absolute 0.01 mm; the 5th to 95th percentiles are -0.02 to +0.11 %. Past 1 %: 14,808 watersheds (0.46 %); past 10 %: 1,390 (0.04 %); the largest is 17.7 mm.
- No printed ratio of the seven major rivers moves. The default source moves at 27 of 4,532,843 segments (21 to the balance, 6 to routed PCIC), in 7 watershed groups; routed PCIC's flows are the live ones.
- So an upload replaces nearly every balance row with a value a reader would not tell from the one there: it is worth making for the record the tables name (the release, the fit, the gauges' area), not for a change in flow. That belongs in the upload question.

### The daily table's run, and two notes for Phase 6 (2026-12-31)

- A daily worker needs up to about 8 GB. With four on a machine short of memory each got 80 minutes of processor time in 6.6 hours; set `WET_WORKERS` by free memory, and say so in `research/discharge_publish.md` beside the run times. The costly step of the script is its `paste()`-based check for repeated keys; comparing a kept piece of 5.6 million rows costs 1.3 s of processor time in Arrow against 2.2 s in R.
- `data/checks/station_snap_sweep_20260717.txt` and `research/station_snap.md` describe the database as it was on 2026-12-29, the 110 candidates with no point among them. `fwa_locatealong()` changed on 2027-01-01, so Phase 6 dates those statements, or runs the sweep again if the live snap tests move.

### The documents' claims by evidence (2027-01-01)

The list the plan asks for is the table in `review-round5.md`: every sentence the documents gained or changed since fdfb318d, 79 rows, each with its source.

- `scripts/departure_pcic.R` runs under no release setting since the pin moved (it stops on any release but July's, and `shipped_heldout()` in `scripts/pcic_routed_lib.R` on any but the shipped one). Its report stands as July's record; the mend is in the split issue, since the scripts are frozen here.
- The full suite, run again on 2027-01-01 at 17:49 UTC in four parts: 1,100 tests, one error, in the live Buck Creek test alone. The provisional archive was refreshed that day and holds 2027-01-01, so no day is left for the real-time feed and the test's own probe asked for a range that ends before it starts. The reader was right (it returns nothing there); the test now says so and skips.
- Seen beside it: `wet_station_daily()` leaves today out of the real-time feed, its mean "still accumulating", but takes it from the provisional archive when the archive was refreshed the same day. A record read on the day of a refresh can end on a part day. One occurrence, nothing here reads it.
