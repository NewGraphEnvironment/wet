# Findings — Backlog sweep 2027-01-02 (#432)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read

- The eight issues the file did not place (#423 to #425, #427 to #431): bodies in full; the only comments are claims.
- The plans on the branches of #425, #427, #428 and #429, and of moves 53 and 57 to 60; move 53's archive README and its diff.
- The singles' own records, and the state of what each waits on.
- The fwapg fork's open issues, and the open issues of the sibling repositories that read the flow tables, the snap or the temperature stations.

## The draft's claims, each with its source

| claim | source | verdict |
|---|---|---|
| #423's line numbers and counts hold where its work starts | each line read on PR #426's branch (`git show`) | held |
| `scripts/station_hydat_join.R` records no code md5, so it is due only when the regulation statuses change | its `code` list is used for the "commit first" check alone; the table stores the registry, days, day rules and regulation md5s | held; #423 says it hashes every `R/` file |
| a test holds the monthly bundle to the scenario check's report | `tests/testthat/test-scenario_output_lib.R`, "the bundle and the gauges are rule 5's"; `so_hold_bundle()` stops on another md5 | held; #423 does not name it |
| `sp_bundle()` finds an older bundle in git by md5 | `scripts/scenario_publish_lib.R` | held |
| 283 stops two scripts | `stopifnot(sum(...$shared) == 283)` in `scripts/runoff_products_compare.R` and `scripts/wally_compare.R` | held |
| 286 on the new fit | `data/checks/pcic_routed_compare_20261019.txt` on PR #426's branch | held |
| `R/wet_station_snap.R` is not on the list of files no flow table reads | `scripts/discharge_publish_own.R`, on main and on PR #426's branch | held |
| it is on the code list of #425's download, as `scripts/temp_baseline_traits.R` is | `tds_code_files` on that branch | held |
| the two ways of taking a measure agree | 53,376 segments of BULK, SALR and ADMS, a point set 6 m off each line at 37 % of its length: largest difference 2.1 mm, none over 1 cm (the database, 2027-01-02) | held there; the fork's count is the source for the rest |
| two segments have a `length_metre` that is not their line's length | 111006060: 416.8 against 241.6 m; 831802657: 137.0 against 218.6 m | held |
| `geom` is a single line | `geometry_columns`: LINESTRING, four dimensions | held |
| the regulation run rests on the snap's function | `scripts/station_regulation_lib.R` has its own copy of the query as it was at dacbdc50 | false; taken out of the draft |
| moving the three gauges changes no score by more than 0.02 °C-days; leaving them out costs 1.9 at the gauges and up to 4.9 at the loggers | `data/checks/temp_baseline_own_line.txt` | held |
| #430's check is on move 53's branch | `git diff origin/main...` on `tests/testthat/test-wet_station_daily.R` | held |
| #425, #427, #428 and move 58 read the frame `df0de9be8a` | `stopifnot(identical(fr$key, tbl_gauge_frame))` in #425's build; the plans of the other three | held |
| #427 and move 58 start after #428 | "Order set at a plan gate" in #427's and #418's bodies | held |

## Member bodies to edit

- **#423:** "Placed nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it" becomes "Placed in move 61, batch 78". In phase 5, "(it hashes every `R/` file)" becomes "(due only if the regulation statuses change: its table records their md5 and no code)". "The bundle guard and `monthly_values.rds` come before phase 1's gauge comparison and phase 3, which stop on a bundle from another fit; `scripts/wb_term_diagnose.R` comes before `scripts/wb_small_basin.R`." goes above the phases. Phase 7 gains: "`tests/testthat/test-scenario_output_lib.R` and `scripts/scenario_output.R` hold `monthly_values.rds` to the md5 the scenario check's report names, and both stop once it is made again; `sp_bundle()` finds the older copy in git."
- **#424:** the same placing sentence becomes "Placed in move 62, batch 79". It gains "## Waits on: PR #426; #401 (its scoring on the 2026 season), #425, #427, #429 and move 58 (#418), which still read the frame as it is." and, in its question, "Moving the three changes no score by more than 0.02 °C-days, so the first question is whether the frame is made again at all."
- **#431:** gains "Placed in move 61, batch 78. The edit lands after PR #426 and after #425's upload, whose code list holds `R/wet_station_snap.R`."
- **#401, #425, #427, #429, #418:** each gains one plain line, no bullet, "The temperature baseline's gauge frame is not made again until this is done (#424).", under a heading of its own, "## Order", and never under "## Order set at a plan gate", whose lines are read by script. Nothing else in these bodies is touched: each has a session of its own.
- **#430:** gains "Done on PR #426's branch; closed by hand once that merges."

## Umbrellas to file

Each body is the opening lines below, then what the umbrella printer gives for the move from `planning/backlog.md`. Both share two lines after the first:

> Order: `planning/backlog.md`, move <m>. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move <m>, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

- **"Backlog move 61: Diagnostics and article bundles on the refit, and the snap's measure"**
  > **If we do it:** the articles, the README figure and the diagnostic reports read the water balance as it is now published, and a station's place on its stream is measured one way. **If we never do:** once the new flow tables are live the article scripts refuse to run, and the pages keep quoting July's fit.
- **"Backlog move 62: The temperature baseline's gauge frame on the new stations file"**
  > **If we do it:** the temperature baseline can take a new gauge, a newer year or newer air, with its gauges where the water balance has them. **If we never do:** the baseline stays as it was scored in December 2026, and nothing can be added to it.

The printed part of each, from the draft:

### BODY move 61, below its typed title and opening lines

**Waits on:** move 53, ticked in `planning/backlog.md` first; and PR #426.

#### Batch 78: Diagnostics and article bundles on the refit, and the snap's measure

**Why here:** everything in #423 reads the build PR #426 uploads, as batches 39 and 40 read the one before; #431 edits the snap's file and its test, which PR #426 edits too, and is too small for a move of its own

#423 is the second half of move 53's refit: the diagnostic reports, the four article bundles, the segment-discharge article and the README figure
read the fit on HYDAT 2026-10-19 and the flow tables built from it. It waits on PR #426, which merges only after the owner has
uploaded those tables. What moves is small, and the issue lists it in seven phases with their line numbers.

#431 makes both ways `wet_station_snap()` takes a measure give the same one: the query that looks for a gauge's river works the
measure out from `length_metre`, where the fwapg fork's `fwa_indexpoint()` will read it from the stream. The two agree within
1 cm but on two segments, so no gauge's place changes, and it can land before or after the fork's migration.

What the work meets, read for this pass.

- **#431 has two uploads to stay behind.** `R/wet_station_snap.R` is not on the discharge build's list of files that no flow table
  reads, so an edit before move 53's upload would stop it; after PR #426 that is past. It is on the code list of #425's download too, whose
  upload refuses a changed file. So it lands after that upload as well, or the download is built again. If that upload has not run when the rest is
  ready, #431 is taken out of this move and left open for the next pass. It moves no gauge, so nothing in #423 waits for it.
- **The monthly bundle comes before the diagnostics that read it.** `scripts/gauge_monthly_compare.R`, `scripts/runoff_products_compare.R` and
  `scripts/wally_compare.R` stop on a bundle made from another fit, and `scripts/pcic_coverage.R` reads it with no check, so it would print July's
  errors. `data-raw/monthly_vignette_data.R` reads none of their reports. The issue lists the bundles last.
- **`scripts/wb_term_diagnose.R` comes before `scripts/wb_small_basin.R`,** which reads what it saves for the release.
- **#431 needs a test that can fail:** at segment 111006060 the two measures are up to 175 m apart, by the fork's count. Its `geom` is a single line
  already, so the merge the query makes is not needed. Five scripts work a measure out the same way
  (`scripts/station_regulation_lib.R`, `scripts/wb_gauge_diversion.R`, `scripts/vignette_map_lib.R`, `scripts/station_snap_sweep.R` and
  `scripts/temp_baseline_own_line.R`, the last a record). The issue asks for none of them, and the plan says whether any follows.
- **A count that stops two scripts:** 283 shared gauges are 286 on the new fit, and `scripts/runoff_products_compare.R` and
  `scripts/wally_compare.R` stop on any other number. The 315 calibration gauges are as many as before.
- **Registered checks take a dated amendment first,** each stating the new fit's numbers before it runs:
  `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R` and `scripts/runoff_products_rule.R`.
- **The new monthly bundle parts from the scenario check's report.** `tests/testthat/test-scenario_output_lib.R` holds
  `inst/vignette-data/monthly_values.rds` to the md5 that report names, and fails once the bundle is made again.
  `scripts/scenario_output.R` stops for the same reason. `sp_bundle()` in `scripts/scenario_publish_lib.R` already finds the older copy in
  git by its md5, so the test and the script can read it that way. Both libraries are in the scenario tree's code list: an edit to
  either means that tree is built again before its next upload. The report is not made again.
- **The coverage report** looks for the channel-scale and scenario reports under its own release's date, and those two stay July's.
- **The two Gosnell site reports run again on July's release,** because the comparison article's data script stops unless they read the live build.
- **`scripts/station_hydat_join.R` is due only if the regulation statuses change,** since its table records their md5 and no code.
- **`scripts/wb_small_basin.R` is in the catchment tree's code list,** so that tree is built again before its next upload; none is waiting.
- **Two reports need more than the live build.** `scripts/segment_lut_area.R` stops unless the province run it finds is the one the live
  catchment tree names, `768876badf`, with the new stations file beside it. `scripts/discharge_network_join.R` reads the flow table loaded in
  Postgres, which is loaded again after the upload.
- **Comment lines.** The three in `scripts/segment_output.R`, `scripts/segment_daily_output.R` and `scripts/segment_group.R` may be made here, since the
  upload is past. The one in `scripts/wb_validate.R` is hashed into the scores, so it waits for a rescore. The two notes on the daily script's
  disk use and key check wait for the next table build.

If it is two pull requests, the bundles and the article are the first and the other diagnostics the second. #389 is marked done by hand once the
gauge comparison and the bundles have landed. If PR #426 is closed unmerged, the next pass places #431 alone and asks again about #423.
#423 was split from move 53, so it joins a move other than that one. Members: #423, #431.

**Touches:** `R/wet_station_snap.R`, `tests/testthat/test-wet_station_snap.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`, `scripts/wb_term_diagnose.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_compare.R`, `scripts/wally_compare.R`, `scripts/pcic_coverage.R`, `scripts/segment_daily_output.R`, `scripts/segment_output.R`, `scripts/segment_group.R`, `scripts/scenario_output.R`, `tests/testthat/test-scenario_output_lib.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `tests/testthat/test-vignette_data.R`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `data/checks/segment_lut_area.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, a new `data/checks/gauge_monthly_compare_20261019.txt`, a new `data/checks/wb_small_basin_20261019.txt`, a new `data/checks/wb_gauge_diversion_20261019.txt`, a new `data/checks/wb_term_diagnose_20261019.txt`, a new `data/checks/geoglows_crosswalk_20261019.txt`, a new `data/checks/runoff_products_compare_20261019.txt`, a new `data/checks/wally_compare_20261019.txt`, a new `data/checks/pcic_coverage_20261019.txt`, a new `data/checks/segment_group_BULK_20261019.txt`, a new `data/checks/segment_group_BULK_published_20261019.txt`, a new `data/checks/segment_group_SALR_20261019.txt`, a new `data/checks/segment_depth_20261019.txt`, a new `data/checks/discharge_network_join_20261019.txt`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/discharge_publish.md`, `research/segment_group.md`, `research/wally.md`, `research/runoff_products.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/station_sources.md`, `research/station_snap.md`, `research/catchment_traits_segments.md`, `research/pcic_coverage.png`, `research/README.md`, `CLAUDE.md`; only if the regulation statuses change, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`; only if the other scripts follow #431, `scripts/station_regulation_lib.R`, `scripts/vignette_map_lib.R`, `scripts/station_snap_sweep.R`; only if the finder of the older bundle moves, `scripts/scenario_output_lib.R`, `scripts/scenario_publish_lib.R`; only if the per-year PCIC report is to run on July's release again, `scripts/departure_pcic.R` and `scripts/pcic_routed_lib.R`, which is in the catchment, scenario and logger code lists

Gate (the owner's):

- Asked only if it arises: if a registered check gives another verdict on the new fit, what follows from it? The plan shows the verdict before and after. No published flow table changes here.

| issue | title |
|---|---|
| #423 | Diagnostics and article bundles on the refit (from move 53) |
| #431 | wet_station_snap(): read the measure from the stream's m, as fwa_indexpoint() will |
### BODY move 62, below its typed title and opening lines

**Waits on:** moves 53 and 58, ticked in `planning/backlog.md` first; and #401, #425, #427 and #429.

#### Batch 79: The temperature baseline's gauge frame on the new stations file

**Why here:** a new frame makes every score that names the old one a record, so it follows the work that still reads it

#424: the water temperature baseline rests on a frame of 209 gauges, `df0de9be8a`, made in December 2026. Three of them, 08KH006,
08MH141 and 08NM050, sit on a side channel or a connector beside their river. `wet_station_snap()` now puts such a gauge on the river, so
`scripts/temp_baseline_traits.R` stops where its snap differs from the older stations file, and the frame cannot be made again until it reads
one that holds the new places. Move 53 made July's stations file again with them.

What a rebuild meets, read for this pass.

- **Moving the three changes almost nothing.** Scored both ways in `data/checks/temp_baseline_own_line.txt`: no score at the gauges
  or the logger sites moves by more than 0.02 °C-days, and no verdict changes. Leaving them out costs 1.9 at the
  gauges and up to 4.9 at the logger sites. So the rebuild does not improve the
  baseline. It lets the frame take a new gauge, a newer archive read or a new air cube.
- **What it makes a record of.** The frame's key is over all it holds, so the recovery, the scores, the logger pool, the seasonal form, the
  groundwater traits, the kriging and PCIC's water temperature comparison would each describe the frame before. Each rule that names it takes a dated amendment
  or stays as that record. The kriging's recovery alone took about 11 hours.
- **It waits for the work that still reads the old frame.** #425's build refuses any other, and its upload refuses once the frame's script has changed. #427 takes the gauges' stored
  fits and must first return the scores made on it. #429 runs the logger report again on it. In move 58 the kriging at the
  logger sites refuses a recovery made on another, and the seasonal rule names it, so it has to stand until that rule is scored on the 2026 season,
  which is #401's last step and waits on air due near the end of February 2027. #428 reads it too, and both #427 and move 58 start after #428.
  A frame made in the middle would stop each of them.
- **HYDAT stays July's** for the temperature scripts, the owner's answer in move 53: the run is made with `WET_HYDAT_RELEASE=20260717`, on July's
  stations file as move 53 made it again.
- **It needs the province run's upstream means** at the stations' watersheds. The run move 53 made equals the one before it in every file.
- **Other records.** The frame script and its report are in the catchment tree's code list, so that tree is built again before its next upload.
  `data/checks/segment_lut_area.txt` names the frame too. The temperature article's bundle takes the baseline's scores from `data/checks/temp_baseline.txt`, and
  move 58 plans that it stops unless the kriging's report is on the same frame. So a new baseline with the old kriging leaves that bundle
  unbuildable, and PCIC's temperature comparison stops too. Version 1 of #425's download keeps the
  frame it was made on, since a published version never changes.

If PR #426 is closed unmerged, the next pass asks again about this batch. Split from move 53, so it joins a move other than that one. Members: #424.

**Touches:** `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `scripts/temp_baseline_loggers_rule.R`, `tests/testthat/test-temp_baseline_loggers_rule.R`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `data/checks/temp_baseline_loggers.txt`, `data/checks/segment_lut_area.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`, a new dated report of the alignment check; only if the tests that stand on the frame are scored again, `scripts/temp_seasonal_rule.R`, `data/checks/temp_seasonal_recover.txt`, `data/checks/temp_seasonal.txt`, `scripts/temp_trait_candidates_rule.R`, `data/checks/temp_trait_candidates.txt`, `data/checks/temp_holdout_sensitivity.txt`, `scripts/temp_kriging_rule.R`, `data/checks/temp_kriging_network.txt`, `data/checks/temp_kriging_recover.txt`, `data/checks/temp_kriging.txt`, `scripts/channel_temp_rule.R`, `data/checks/channel_temp_compare.txt`, `inst/vignette-data/temperature_values.rds`, `vignettes/articles/segment-temperature.Rmd`

Gate (the owner's):

- Is the frame made again now, or kept as the record of what was scored on it? #428 may by then have chosen a model trained on far more stations. Making it again
  costs the reruns above, and the old scores stay in git. Keeping it costs nothing until a gauge, a year or a cube has to be added.
- If it is made again, do the three gauges move to their river? That is what the script now does, and keeping them where they are
  needs a special case. They stayed by the owner's answer of 2026-12-20. The kriging and #425's
  download already place them there.
- Which of the tests that stand on the old frame are scored again, and which stay as its record? The kriging, about 11 hours, goes with the baseline
  if the temperature article is to be built again.

| issue | title |
|---|---|
| #424 | The temperature baseline's gauge frame on the new stations file, and its three gauges off their river (from move 53) |

## Frozen set

#14
#67
#76
#111
#113
#118
#124
#137
#140
#214
#215
#217
#232
#245
#246
#252
#330
#332
#334
#336
#387
#389
#393
#394
#399
#401
#405
#407
#409
#410
#411
#412
#413
#417
#418
#419
#420
#423
#424
#425
#427
#428
#429
#430
#431
#432

frozen: 2027-01-02T15:01:25Z 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa
since: 2027-01-02T15:01:25Z 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa
state: MOVE-STATE: move 53 (#393) claimed on 393-backlog-move-53-the-next-refit-of-the-wa; PR #426
state: MOVE-STATE: move 54 (#394) unclaimed
state: MOVE-STATE: move 56 (#407) unclaimed
state: MOVE-STATE: move 57 (#417) claimed on 417-backlog-move-57-the-published-files-at-t
state: MOVE-STATE: move 58 (#418) claimed on 418-backlog-move-58-the-seasonal-form-s-rule
state: MOVE-STATE: move 59 (#419) claimed on 419-backlog-move-59-a-stream-network-object
state: MOVE-STATE: move 60 (#420) claimed on 420-backlog-move-60-flow-on-side-channels-an
state: MOVE-STATE: move 61 (#90001) new, no umbrella yet
state: MOVE-STATE: move 62 (#90002) new, no umbrella yet
state: GO-TAKEN: #425 claimed on 425-station-temperatures-the-stream-network
state: GO-TAKEN: #427 claimed on 427-a-first-estimate-of-growing-season-degre
state: GO-TAKEN: #428 claimed on 428-retrain-the-stream-temperature-models-on
state: GO-TAKEN: #429 claimed on 429-read-logger-stamps-in-pacific-local-time
