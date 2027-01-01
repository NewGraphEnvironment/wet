# Review of the refit's documents and reports, round 5

Range: fdfb318d..d60c5b11, documents and reports only (`CLAUDE.md` above its shared conventions).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms"; "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Do not edit files a long test run is reading". The other 22 headings not read beyond the index.
- `code-check-r.md`: "Regenerated binaries churn git even when nothing changed", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it". Both in their opening rules, not to the end of their evidence. The other 142 not read beyond the index: no R changed.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A point on a polygon edge can test outside on arm64 and inside on amd64". Both in their opening rules, not to the end of their evidence. The other 101 not read beyond the index.
- `code-check-shell.md`: none of its 81 read beyond the index: no shell changed.
- index, diff and changed files read from file.

## Claims by evidence

The evidence reports are under `data/checks/` unless a path is given.

| file:line | claim | source | verdict |
|---|---|---|---|
| CLAUDE.md:24 | the sweep takes several migrations in order, tries a refilling one apart, needs the commit named, refuses a database that has the tie-break | `scripts/station_snap_sweep.R` header, argument handling, `breaks_ties()` | holds |
| CLAUDE.md:25 | the stations file took the moved places and 08KD006's tie-break at the refit | `stations_wb_20261019.txt`; `findings.md`, "July's stations file on the migrated database" | holds |
| CLAUDE.md:25 | `scripts/temp_baseline_traits.R` stops until the frame is rebuilt on the new file | `scripts/temp_baseline_traits.R:115-129` | does not hold (finding 2) |
| CLAUDE.md:42 | the stations file carries `gauge_area_m2` and `area_source`; `with_predictors()` uses them and keeps `polygon_area_m2`; the report names the function and the tree by md5 | `scripts/wb_cv_lib.R:31-63`; `scripts/wb_stations.R`; `stations_wb_20261019.txt` | holds |
| CLAUDE.md:43 | run `47d09f623f` equals `042b51cc4a` in every file, keyed anew by comments; `042b51cc4a` equals `768876badf` but for the zone shares | `findings.md` (277 of 277 files); the diff of `R/` against main (comments and roxygen alone); `wb_refit_accept_20260717.txt` | holds |
| CLAUDE.md:48 | the acceptance ran on HYDAT 20261019: ships, +0.00 points | `wb_fit_accept_20261019.txt` | holds |
| CLAUDE.md:49-50 | what `scripts/wb_gauge_area_compare.R` and `scripts/wb_release_changes.R` take, refuse, decide and write; `--changes` is for one release | the headers and argument checks of both scripts | holds |
| CLAUDE.md:63 | `WET_DAILY_REUSE=1`: every piece worked out again, a kept one used where equal, about a quarter of the cost; 8 GB a worker; 85 GB free | `scripts/segment_daily_output.R:42-84,325-345,418`; `progress.md` (3.9 against 16.5 minutes a GB) | holds |
| CLAUDE.md:143 | the shipped release is 20261019 since #393, 20260717 before | `scripts/wb_fit_lib.R:22` | holds |
| CLAUDE.md:144 | six families of scripts stay on July's record by the owner's word and are run with `WET_HYDAT_RELEASE=20260717` | `scripts/departure_pcic.R:295,327`, `scripts/pcic_routed_lib.R:97`; `task_plan.md:45` | does not hold (finding 1) |
| CLAUDE.md:144 | the tag `fit-20260717-published` is the commit before the refit's first change | the tag reads 740a8a79, the plan's baseline | holds |
| CLAUDE.md:147 | 2026-10-19 is backed up beside the other two; the owner fetched the zip; the download is #405 | a listing of the prefix (both files); issue #405's title | holds |
| CLAUDE.md:148 | the three edits of the pin; 20260717 still read by scripts and tests | `scripts/wb_fit_lib.R:22`, `tests/testthat/helper-hydat.R:6`, `tests/testthat/test-wet_station_daily.R:435`; 13 test files name 20260717 | holds |
| CLAUDE.md:152 | where the shipped run, the remade July fit and `_pre393/` are kept | listings of `data/wb/` in the main checkouts and the worktrees | does not hold today (finding 3) |
| CLAUDE.md:152 | the remade `fit_20260717` is not the one published; July's release path holds the remade stations file | `wb_gauge_area_compare_20260717.txt` (two scoring md5s); `findings.md` | holds |
| CLAUDE.md:153 | `scripts/temp_baseline_traits.R` stops on any run but one holding a file made since #393 | `scripts/temp_baseline_traits.R:115-129` | holds |
| NEWS.md:3 | no function changed | the diff of `R/` and `NAMESPACE` against main: comments and roxygen only | holds |
| NEWS.md:3 | the two releases' flows in 1981-2010 are the same at every gauge the balance uses; 27.4 % at 315 gauges | `findings.md`, "The new release's fit"; `wb_validation_20261019.txt` | holds |
| NEWS.md:3 | twelve gauges, 22.9 to 21.9 %; seven gauges moved, the Quesnel among them; routed 23.1 to 22.3 % | `wb_gauge_area_compare_20260717.txt`; `station_snap_sweep_20260717.txt` (the seven); both routed reports | holds |
| NEWS.md:3 | median 0.01 mm; 27 of 4,532,843 segments; the heading named in the method file exists | `wb_release_changes_20261019.txt`; `water_balance_method.md:224` | holds |
| research/README.md:11 | 27.4 %, 315 gauges, 30.5 %, 32.6 % | `wb_aet_compare_20261019.txt` | holds |
| research/README.md:18 | 29 of 1,867, 7 of 453, taken by the refit | `station_snap_compare_20260717.txt`; 336 + 117 = 453 | holds |
| research/README.md:22 | the live build is of 2026-12-27; the new one is not live | the live manifest (wet 79ce4296, built 2026-12-27T06:10:50Z) | holds |
| research/discharge_publish.md:32 | fit, run, scoring code; wet e482b727, tables 84e71f1b and 4270ff77; crate 0.29.0, arrow and duckdb the same | the built manifest; the publish report's head | holds |
| research/discharge_publish.md:32 | routed PCIC, the main-flow tree and the lookup are the live build's | fingerprints and md5s equal in both manifests and both publish reports | holds |
| research/discharge_publish.md:34 | 512 parts, 33.43 GB, every row count the live one's; digest `fad07524...` | computed over the two manifests (33.426 GB, the same keys and rows); the report | holds |
| research/discharge_publish.md:36 | 0.01 mm, 3,223,412, 14,808 (0.46 %), 1,390 (0.04 %), 17.7 mm; seven rivers the same to two decimals | `wb_release_changes_20261019.txt` | holds |
| research/discharge_publish.md:37 | 27 segments, 21 and 6, seven groups | the same report (BONP, COLR, KETL, OSPK, REVL, SMAR, UHAF) | holds |
| research/discharge_publish.md:38 | 303 parts, 24.4 GB: every balance part (246 + 23 + 24), three monthly and seven daily routed parts; 209 identical; of 247 fit files only `fits.rds` | md5 by md5 over the two manifests (24.412 GB); the seven daily parts are the seven groups | holds |
| research/discharge_publish.md:40 | as many values as the live build check by check, 27,113,574,390, 0 differing | the 25-row tables of both publish reports are the same text; their sum | holds |
| research/discharge_publish.md:42 | BUILD 4 h 47 min on two workers, about 35 GB; daily table 9 h 42 min; a first run on four stopped; 85 GB | the build log's end; `elapsed: 581.7 min`; 33.43 + 1.46 GB; `progress.md` | holds |
| research/discharge_publish.md:127 | the build not yet live compares the same counts | as line 40 | holds |
| research/discharge_publish.md:205 | 3,219,910 routed and 1,312,933 balance | the publish report's reader lines; `segment_output_20261019.txt` | holds |
| research/monthly_error.md:5 | every figure is of July's release; 08KH006, 08KG003 and 08MH141 sit on their river, so 286 | `pcic_routed_compare_20261019.txt` (4 gauges under the cut, 286 left) | holds |
| research/station_snap.md:3 | the later change to two functions, its version, the live snap tests, the sweep not run again | `progress.md`, 04:36 UTC; the sweep's report is unchanged in the range | holds |
| research/station_snap.md:17 | the fit took the move at the refit | `stations_wb_20261019.txt`; `findings.md` | holds |
| research/station_snap.md:23 | seven on the river, 08KD006 by the tie-break, `lake` `NA` at the refused; 23.1 to 22.3 % over 290 gauges from the calibration gauges' moves | both routed reports gauge by gauge: only 08KH006, 08KG003 and 08MH141 move by more than 0.5 points | holds |
| research/station_snap.md:24 | the frame could not be rebuilt before the refit; an issue of its own | `scripts/temp_baseline_traits.R:115-129`; issue #424 | holds |
| research/water_balance_method.md:3, 13 | release, run, AET, band, pooled `none`; 27.4 / 30.5 and 32.6 / 36.7 % | `wb_validation_20261019.txt`; `wb_aet_compare_20261019.txt` | holds |
| research/water_balance_method.md:13 | what the refit's chain reran, ten per-variant reports among it | the reports dated 20261019 under `data/checks/` | holds |
| research/water_balance_method.md:15 | which reports stand on July's fit, which on the fit before blending | the run or build each report names | holds for the reports listed (two left out, finding 5) |
| research/water_balance_method.md:15 | no figure of the skill table moves by more than 0.3 points | the table against the July report at the tag | holds at the precision printed |
| research/water_balance_method.md:31 | 336 snapped again, no daily flow differing | `stations_wb_20261019.txt`; `findings.md` | holds |
| research/water_balance_method.md:33 | 12 of 315; at most 6 %, 338.9 against 318.8 km2; 22.9 to 21.9 %; 27.45 to 27.41 % | `wb_gauge_area_compare_20260717.txt` | holds |
| research/water_balance_method.md:73-84 | the eight rows of the AET table | `wb_aet_compare_20261019.txt`, all 40 cells read | holds |
| research/water_balance_method.md:86-87 | `cfu` in all 94 folds of both stages; every nested score 30.5 %; (d) prints fail | the same report | holds |
| research/water_balance_method.md:91-97 | the semi-arid zones, small basins and Greata | the same report, "Detail, as shipped" | holds |
| research/water_balance_method.md:106-107 | 19.0, 66.2, 17.8, 70.1 %; on 218 basins 31.4, 36.0, 34.8 % | the same report | holds |
| research/water_balance_method.md:120 | 30.52 against 30.65 %; 17.8 against 21.5 %; July 30.57 against 30.69 %; `fu35` alone kept by the nested arm | `wb_validation_20261019.txt`; the July report at the tag; `wb_aet_compare_20261019.txt` | holds |
| research/water_balance_method.md:126-131 | nine pooled zones; 112 and 41 gauges; 45.8, 76.7, 42.4, 41.6, 53.2 %; +10.83 to +54.35; 41.5 against 30.5 % | `wb_pooled_test_20261019.txt`; `wb_validation_20261019.txt` | holds |
| research/water_balance_method.md:139 | the snow predictors kept again, 0.8558 to 0.8735, the same gain | `wb_validation_20261019.txt`; the July report at the tag | holds |
| research/water_balance_method.md:166-180 | the donor shares' tables and bullets, zone 27 from 0.514 | `wb_share_donor_20261019.txt` | holds |
| research/water_balance_method.md:193-199 | the daily shape's medians, leaders, margins and window errors | `wb_shape_daily_20261019.txt` | holds |
| research/water_balance_method.md:204-213 | the five rows of the skill table | `wb_validation_20261019.txt` | holds |
| research/water_balance_method.md:217 | own zone 28.5 to 27.9 % (151), pooled 34.3 to 35.1 % (87) | the same report | holds |
| research/water_balance_method.md:219-220 | large rivers 0.82 to 1.12; under 100 km2 40.4 (raw 37.2) %; 43.4 % over 40 gauges; raw errors by zone | `wb_output_20261019.txt`; `wb_validation_20261019.txt`, the 43.4 computed from its four zones | holds |
| research/water_balance_method.md:221-222 | the blending refit's figures are of July's release; 22,041 watersheds (0.7 %) | `wb_refit_accept_20260717.txt`; `wb_output_20261019.txt` | holds |
| research/water_balance_method.md:241 | ships, 30.52 % both, 238 gauges, the gate passing on both | `wb_fit_accept_20261019.txt` | holds |
| research/water_balance_method.md:242 | 97,992 and 7,427 station-months, 0 days; two test gauges added | `findings.md` (no tracked report); 110 and 112 in the two pooled-test reports | holds |
| research/water_balance_method.md:243 | 30.57 to 30.52, 27.45 to 27.41, 17.80 both | `wb_gauge_area_compare_20260717.txt` | holds |
| research/water_balance_method.md:245 | the changes against the tables built from July's fit | `wb_release_changes_20261019.txt` | holds |
| research/water_balance_method.md:257-259 | coverage and every score over the 290, by nesting, size and basin; 25.6 % at the 25; 47 groups with no routed segment | `pcic_routed_compare_20261019.txt`; `segment_output_20261019.txt`, counted | holds |
| research/water_balance_method.md:260 | the gain is the snaps; over the 19 largest the Quesnel is the whole change, 11.8 to 7.0 %; the area cancels | computed from the per-gauge lines of both routed reports (11.84 to 7.00, 08KH006 the one gauge that moves) | holds |
| research/water_balance_method.md:262 | 4 gauges under the cut; 21.4 and 27.1 %; 97 against 491 mm; three unresolved; the three that left were the snap | the same report; July's listed the seven | holds |
| research/water_balance_method.md:263 | at 178: 25.2, 25.5, 30.1 %; without 08NE039 24.9, 25.2, 30.2 %; at 112: 17.2 and 23.5 % | the same report | holds |
| research/water_balance_method.md:279, 283 | the pick at the gauges; 3,219,910, 1,312,933, 157,127 (4.7 %), 49,534 | the same report; `segment_output_20261019.txt` | holds |
| research/water_balance_method.md:301, 311, 359 | July's 43.5 and 93.7 % beside 43.4 and 93.6 %; the calibration gauges the same 315; +16.5 % on both fits | `wb_gauge_diversion_20260717.txt`, quoted in the file's table; `wb_fit_accept_20261019.txt`; `wb_validation_20261019.txt` | holds |
| research/water_balance_method.md:386 | about 27 % and 31 %; 22 % in sample | 27.4, 30.5 and 21.7 % | holds |
| research/water_balance_method.md:391, 394 | the wording went in with the refit; 08KD006 no longer on row order; the new key's run equal to `042b51cc4a` | the diff of `R/`; `station_snap_sweep_20260717.txt`; `findings.md` | holds |
| research/wb_runoff_annual.png | drawn again on the shipped fit | read: the legend, scale bar and gauges are in place, no band, nothing overlaps | holds |
| planning/active/findings.md:315-318 | the daily run's costs; the sweep's date | `progress.md`; the sweep refuses a database with the tie-break, so "runs the sweep again" was not open, and the other branch was taken | holds |
| planning/active/progress.md:52-57 | the daily table: 9 h 42 min, 246 groups, 2,886,046,240 rows, counts July's, 1.18e-15, 0 differing, 114 kept | `segment_daily_output_20261019.txt` against July's line by line; the run's log summed (114 of 289) | holds |
| planning/active/progress.md:59 | 136 of 943,950 map pixels differ | the two PNGs compared: 138 of 943,950 differ, 136 by more than 5 of 255 levels | does not hold as written (finding 6) |
| planning/active/progress.md:60 | what comes next; the suite was last run before 4270ff77 | `progress.md:59` and `:62` | does not hold (finding 6) |
| planning/active/progress.md:62 | the BUILD: 25 checks, the sum, 209 and 303, 24.4 GB, 27, `fits.rds` | as `discharge_publish.md:38-40` | holds |
| planning/active/task_plan.md:75-123, 127, 130-134 | the boxes ticked for work done | the commits, reports, log ends and issues #423, #424 and #389 | holds |
| planning/active/task_plan.md:128-129 | every figure listed claim by evidence in `findings.md`; each report not rerun named in the method file | `findings.md`; `segment_lut_area.txt`; `station_regulation_20261028.txt` | does not hold (finding 5) |
| data/checks/segment_daily_output_20261019.txt | the report agrees with itself, with the monthly table and with July's but for commits and three rounding figures | `diff` against July's from line 13; `segment_output_20261019.txt` | holds |
| data/checks/discharge_publish_20261019.txt | the report agrees with the tree it describes and with the live one | the built and live manifests; no line reads FAIL | holds |

79 rows, each a claim or a tight group of claims; 73 hold, 6 do not.

Private matter: the added lines of the whole range, the two reports included, were searched for host names, home paths, private repository names, tunnels and ports: none found.

## Findings

- **[severity: bug]** CLAUDE.md:144 — "run them with `WET_HYDAT_RELEASE=20260717`" cannot be followed for one of the flow departure scripts it covers. `scripts/departure_pcic.R:295` stops on any release but 20260717, and at line 327 it calls `shipped_heldout()`, whose `stopifnot()` (`scripts/pcic_routed_lib.R:97`) wants the release to be `wb_shipped_release`, now 20261019. So since the pin moved it runs under neither setting, and the line tells a later session it does. The script can be rerun only at the tag `fit-20260717-published`, or not until it is changed after the upload. The same sentence credits six families to the owner's answer of 2026-12-29; the recorded answer (`planning/active/task_plan.md:45`, and the issue) names four: flow departure, station, scenario and water temperature. Coverage and channel-scale were added by the plan's review (`planning/active/review-plan.md:36`), and for coverage the line also goes against #423, whose phase 5 has `scripts/pcic_coverage.R` read the new build: once that is uploaded, `vd_published("20260717")` refuses, since July's report no longer names the live build.
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** CLAUDE.md:25 — "`scripts/temp_baseline_traits.R` stops until the frame is rebuilt on the new file" is wrong, and circular: that script is what rebuilds the frame. Its stop (lines 115-129) compares its own snaps with the stations file of the release, never with the frame, so it stopped on July's older file and no longer does on a file made since #393. Read as written, it tells the session that takes #424 that its tool is blocked. CLAUDE.md:153, `research/station_snap.md:24` and #424 each say it correctly.
  - **Rule:** `code-check.md`, "Documentation Staleness"
- **[severity: fragile]** CLAUDE.md:152 — says in the present tense that the main checkout's `data/wb/` on the machine with the full runs' inputs holds `47d09f623f` and `_pre393/042b51cc4a`. Listed during this review, it holds neither: `042b51cc4a` is still at the top level, and the new run, both remade fits and both remade stations files are only in this branch's worktrees. Moving them is an open box (`planning/active/task_plan.md:143`, "Before the worktree is removed"), which goes to the archive before the merge. Until it is done the sentence tells a session that the run is safe in the main checkout when deleting the worktrees would lose it, which is how the last run was lost (#370). It also names `_pre393/042b51cc4a` as the run without segment tables, but the new fit's copy there has none either: `segment/` and `segment_daily/` were built on another machine, in its worktree. Say what is owed, or make the move before the merge.
  - **Rule:** `code-check.md`, "A guard that fails toward pass"
- **[severity: fragile]** research/monthly_error.md:3, research/wally.md:3, research/discharge_publish.md:87, research/water_balance_method.md:382 — unchanged sentences that the changed ones now contradict. The first two give their inputs as "the shipped fit (HYDAT 2026-07-17, province run 042b51cc4a ...)", where the shipped fit is 2026-10-19 on `47d09f623f`; monthly_error.md:5 now says so two lines below, and wally.md says nothing. discharge_publish.md:87 has `cfu` "re-decided on the shipped release by #81", which was July's; on the shipped release it was re-decided in #393. water_balance_method.md:382 says in the present tense that fwapg's `fwa_indexpoint()` breaks a tie within a stream by row order and that 08KD006 sits on one, while line 394 says its snap no longer depends on row order, the migration having been applied on 2026-12-29: a session that follows the rebuild recipe there would not expect 08KD006 to land on the other segment.
  - **Rule:** `code-check.md`, "Documentation Staleness"
- **[severity: fragile]** planning/active/task_plan.md:128-129 — both boxes are ticked with part of each undone. Line 128 asks for every figure "listed claim by evidence in `findings.md`"; `findings.md` holds no such list (the range adds five lines to it, none of them that). Line 129 asks that each report which reads the replaced fit and is not rerun be named in `research/water_balance_method.md`; `data/checks/segment_lut_area.txt` and `data/checks/station_regulation_20261028.txt` both read July's published build (parts digest `1ae9e657...`) and are not among those named at its line 15, though #423 lists both.
  - **Rule:** none
- **[severity: fragile]** planning/active/progress.md:59-60 — line 60, added in this range, is out of date on the day it was written: it gives the BUILD and Phase 6 as next, and says the full suite was last run before 4270ff77 and must run again, where line 59 records that run (1,100 tests, 0 failed) and line 62 the finished BUILD. A session that resumes from it repeats work already done. Line 59's "136 of 943,950 pixels differ" is 138 when the two images are compared exactly; 136 differ by more than 5 of 255 levels.
  - **Rule:** `code-check.md`, "Documentation Staleness"

No number in `NEWS.md`, `research/README.md`, `research/discharge_publish.md`'s new section or section 0 of `research/water_balance_method.md` was found wrong.

## Limits

- No script, test, database query or BUILD was run. The departure and baseline stops are read from the code, not made to happen.
- That no daily flow of 1981-2010 differs between the two HYDAT releases rests on `planning/active/findings.md`; no tracked report holds it, and the two files were not read.
- The run parity (277 of 277 files), the live snap tests, the suite counts, the memory and disk figures, the processor times and the database's version number are as the planning files and logs give them.
- The live objects were not downloaded: the comparison of builds is of the two manifests, and the published bytes were not hashed.
- Figures in section 0 that stand on earlier reports or archives (the 2025-10-14 fit, #43's raw river ratios, #103's period figures, counts "at #57") were not re-read.
- The stations files, `fits.rds` and the parquet tables were not opened; the 43.4 % is computed from the report's rounded zone errors.
