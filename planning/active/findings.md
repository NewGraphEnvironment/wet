# Findings — Backlog move 16: Zone adjustment candidates under one registered rule (#209)

## Issue context

**If we do it:** the zone adjustment either improves at small basins and across hydrologic zone lines, or we know, by a rule set before the numbers, that it does not. **If we never do:** move 11's small-basin diagnosis has no consequence for the published flows, small basins stay the weakest range (held-out balance a median +14.3 % high under 100 km²), and the annual map keeps its steps along zone lines.

Order: `planning/backlog.md`, move 16. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 15 has merged, and runs where the full province run is.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 16, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 18: zone adjustment candidates

**Why here:** one oracle (the held-out balance at the calibration gauges) and one rescore and refit chain under one registered rule serve both candidates: zone-line blending (#44) and a trait regression (#178's fourth item), as #199 lays out. #178's one other open ask, a hand check of a few sites in WALLY's hosted tool, goes with it where the tool's terms allow.

**Touches:** `R/wet_wb_fit.R`, `R/wet_wb_adjust.R`, `scripts/wb_validate.R`, `scripts/wb_province.R`, a new candidate script with its report under `data/checks/`, `research/monthly_error.md`, `research/wally.md`, and, if a candidate ships, the output, segment, daily and publish chain with the runoff map.

**Decided at the gate:** the band widths and the trait set that enter, fixed before scoring; the ship rule, registered in the script's header before its numbers (#199's draft: no more than 1.0 point worse headwater MAE under blocked CV, and the candidate does what it is for); whether WALLY's hosted tool's terms allow the hand check.

| issue | title |
|---|---|
| #199 | Zone adjustment candidates: score zone-line blending and a trait regression under one registered rule (from move 11) |
| #44 | Blend the zone adjustment across hydrologic zone boundaries |
| #178 | WALLY: score its flows against the gauges, and test its approach as a candidate adjustment |


## Batch 28: the dry-interior term check under the current PCIC fetch

**Why here:** the small-basin check the candidates are read beside cannot run until the term check's cache is rekeyed, and both run on the machine that holds the shipped fit, where this move already works (#226). Expected to change one line of one report.

**Touches:** `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_small_basin_20260717.txt`.

**Decided at the gate:** none beyond #226's order: the rerun points PCIC's base at an address that refuses, so a cache miss fails instead of asking PCIC.

| issue | title |
|---|---|
| #226 | Rerun the dry-interior term check (#45) under #169's PCIC fetch, so the small-basin check runs again |


## Before the next publish BUILD (from move 15, #208, PR #260)

Move 15 rebuilt the segment tables and a publish BUILD at 0.7.0 with every part identical to the live build. `main` moved during those runs (0.7.1). With it merged, the BUILD's code guard, run from the segment table's commit 6a1d7316, lists 12 files that are not on `publish_own` (`scripts/discharge_publish_own.R`): `R/wet_hakai.R`, `R/wet_logger_daily.R`, `R/wet_station_daily.R`, `R/wet_station_list.R`, `R/wet_temp_daily.R`, `R/wet_temp_fill.R`, `scripts/station_regulation.R`, `scripts/station_regulation_rule.R`, `scripts/station_sources_hakai.R`, `scripts/temp_logger_thresholds.R`, `scripts/temp_loggers.R`, `scripts/temperature_bayesian_alignment_check.R`. So a BUILD refuses those tables until they are rerun, or until each file is checked against what the table scripts source or call and added to the list. The list was as of merge commit c64f84bf; later work on `main` can add to it.

## Read at the park (2026-11-28, tree at 109f78eb)

### Where the zone shares come from

- `scripts/wb_province.R`, `sample_group()`: per watershed group, each zone `z` present becomes two layers, `ifel(zone == z, 1, 0)` and that times `p_yr`, named `z<k>` and `zp<k>`, sampled area-weighted with every other layer. So the shares are hard by construction, in the province run, not in the fit.
- `R/wet_wb_fit.R` and `R/wet_wb_adjust.R` read whatever `z<k>` and `zp<k>` hold: fractional shares already work (a basin that straddles zones has them). Blending therefore needs no change to either.
- `scripts/wb_province.R` is in its own run key (`code_files`), so an edit there makes a new key and a whole new run.

### What stales the fit

- `scripts/wb_score_md5.R`, `score_files_for()`: `scripts/wb_score_md5.R`, `scripts/wb_cv_lib.R`, `scripts/wb_gate_rule.R`, `scripts/wb_validate.R`, `scripts/wb_aet_compare.R`, the stations file, `R/wet_wb_fit.R`, `R/wet_wb_adjust.R`, `R/wet_share_fit.R`, `R/wet_share_predict.R`, `R/wet_donor_mean.R`, `R/wet_flow_validate.R`, `R/wet_cv_folds.R`, `R/wet_wb_raw.R`, `R/wet_mm_to_m3s.R`, plus the fit's decision files.
- A change to any of them moves `score_code_md5`; then `scripts/wb_small_basin.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_output.R` and the publish chain refuse the fit until every variant is rescored.
- `scripts/wb_fit_accept.R` refuses a "new" fit that is not a later HYDAT release, so it cannot accept a method change on the same release.

### The shipped fit's numbers the rule discloses

- `data/checks/wb_validation_20260717.txt`: 315 calibration gauges, 94 folds, headwater 238, nested 77; held-out headwater MAE 30.72 % against raw 30.69 % (the gate keeps the adjustment by its margin arm); nested 17.62 % against 21.52 %; pooled variant fixed to `none`.
- `data/checks/wb_small_basin_20260717.txt`: 84 small gauges; check B full model +2.7 %, interval −8.8 to +15.6 %, small MAE 40.4 to 33.7, larger 22.8 to 23.0, undecided; area alone +3.8 %, undecided. Only zones 08, 22 and 28 hold 5 small and 5 larger gauges.

### Batch 28's premise, measured

- The keys `scripts/wb_term_diagnose.R` makes on this tree: `pcic_key` 114b40232c (the tracked report names 7589068ca4), `eccc_key` 174d11f64d (unchanged: its cache exists, so the ECCC stage does not rerun).
- `R/wet_pcic_url.R` reads `getOption("wet.pcic_base")`, so #226's refusing base is honoured. `R/wet_pcic_fetch.R` calls `getOption("wet.pcic_request_log")` when it is a function, once per request.
- With no upstream cache under the new key, the script rebuilds the per-cell PCIC layers from the cached yearly files and samples the three basins again (about 12 minutes by the last run's file times), which needs fwapg.

### WALLY's two traits

- Its report's predictor list: "the hillshade image (using an azimuth of 180° and altitude of 45° with shadows, a.k.a. Solar Exposure)" and "Slope in % (rise/run)". `terra::shade()` gives a hillshade with no cast shadows.
- The province run's DEM is on the 30″ grid (`R/wet_dem_glo90.R`), so slope from it is the slope of a mean-elevation surface, not of the ground.

### What `scripts/runoff_products_compare.R` already does that the candidate script repeats

- Holds its rule file to the rule's registering commit by md5; refuses an uncommitted tree; samples each watershed group once per layer set on socket workers; accumulates each first-level code holding a calibration gauge; caches under `<WET_DATA_ROOT>/`. Its isoline surface is a 1 km BC Albers grid, sampled under a `"local"` CRS label.
- Its report names the isolines' raw file md5 (c56e6747e35dd0e4d3d278c67b58fde0), not the surface's.

### Members

- `members_check.sh` at the park: #199, #44, #178 and #226 all `FREE`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `zc_frame()`: "shares needs one row per watershed_feature_id" | 08NM240 and 08NM241 sit on one watershed; share frames are one row per watershed (fd82e0fd) |
| parity 2 off by 4.47e3 after that fix | it compared the 314-row frame with `cal`'s 315 rows, recycling; parity 2 reads the per-gauge upstream means (00f166a3) |
| auto mode refused a push (information leakage), then a history rewrite (destructive) | a Phase 1 progress line named the machine; removed from the tree (b73e52b4), the rewrite left undone, the push retried with clean content |

## Measured at the run (2026-11-29)

- Grid 1428 x 3012 cells at 30"; 29 zones; distances capped at 25 km; 3,962 mask cells filled for slope and solar.
- Step pairs: 21,739 edge-sharing pairs across zone lines with different shipped adjustments, 1,150 with equal ones (both zones pooled with none).
- Isoline bands over the 64 lines read: median |difference between the strips 10 km either side| 43 mm for the 1961-1990 isolines, 60 mm raw P - AET, 105 mm the shipped balance unfloored per cell (103 mm floored, before code-check round 3).
- Pooled zones are the same nine at every width (02 04 05 06 09 11 12 16 17).
