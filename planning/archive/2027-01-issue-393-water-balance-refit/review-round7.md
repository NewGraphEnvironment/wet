# Review of round 6's fix, round 7: an enumeration

Range: b7514da6..7aa200f7.

## Checklist read

- `code-check.md`: the prose of all 14 headings under "Mechanisms" (their evidence tables not read); "Documentation Staleness" in full. The other headings by the index only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: not read beyond the index (R, shell and spatial in part). No code changed in the range.
- index, diff and changed files read from file.

## The set

| set | size | verdicts |
|---|---|---|
| 1. reports under `data/checks/` | 162 | the rule is right for 160; 2 it classes wrongly or at odds with line 11 (finding 1) |
| 2. lines of `research/water_balance_method.md` that draw on a report or figure from outside the refit's own | 42 rows | 39 say what they stand on; 2 do not (lines 21 and 25, finding 1); 1 is line 11, at odds with the rule (finding 1) |
| 3. examples named in line 13 | 18 reports | 18 on the fit, build or run the sentence gives |
| 4. other files stating the same fact | `CLAUDE.md` above the conventions, `research/*.md`, `README.md`, `NEWS.md` | 0 contradict line 13 |
| 5. figures in `progress.md` | 2 | both right |

### Set 1: the 162 reports by what they stand on

The runs, releases and published-tree digests named in every report were read by script; the doubtful headers were opened. "By the rule" is what line 13 says of them.

| stands on | reports | which | by the rule |
|---|---|---|---|
| the shipped fit (HYDAT 2026-10-19, run `47d09f623f`) | 24 | the 23 with `20261019` in their name; `wb_province_run` (every run key in it is `47d09f623f`) | shipped: right |
| the shipped run with July's release, beside the published fit | 1 | `wb_gauge_area_compare_20260717` | not the shipped fit: right; line 33 says "on July's release" |
| July's fit (run `042b51cc4a`) or the tables published from it | 43 | the validation, its ten variants and the eight others of July's chain (`wb_aet_compare`, `wb_pooled_test`, `wb_shape_daily`, `wb_share_donor`, `wb_output`, `pcic_routed_compare`, `segment_output`, `segment_daily_output`, all `_20260717`); `wb_run_published`, `discharge_publish_20260717`, `segment_flow_compare`, `segment_lut_area`, `segment_depth`, three `segment_group_*_20260717`, `discharge_network_join`, `gauge_monthly_compare`, `pcic_coverage`, `runoff_products_compare`, `wally_compare`, `wb_small_basin`, `wb_term_diagnose`, `wb_gauge_diversion`, `station_regulation`, `station_snap_compare`, two Gosnell site reports, `temp_flow_inputs`, `temp_flow_20260717`, `temp_trait_candidates`, `scenario_publish_20260717` (the run for its checks' areas only) | earlier: right |
| July's fit against the one before blending | 2 | `wb_refit_accept_20260717`, `wb_refit_changes_20260717` | earlier: right |
| the fit, run or build before blending (`768876badf`) | 9 | `wb_gate_main_stems` (and the 2025-10-14 fit), `wb_share_snow_20260717`, `wb_zone_candidates`, `channel_scale_pilot`, `geoglows_crosswalk`, `segment_traits_768876badf`, `temp_baseline_frame`, `temp_baseline_loggers`, `temp_baseline_own_line` | earlier: right |
| an older fit on July's release | 1 | `departure_pcic_20260717` | earlier: right |
| the 2025-10-14 fit, or runs `e675918817` and `962a9cc2c4` | 16 | the twelve unsuffixed validation and AET reports, `stations_wb`, `wb_share_snow`, `wb_output`, `wb_upstream_identity` | earlier: right |
| the 2025-10-14 fit against the first on July's release | 1 | `wb_fit_accept_20260717` | earlier: right |
| the balance's fixed inputs, which are also the shipped fit's | 2 | `climr_eccc`, `wb_inputs` | **at odds: finding 1** |
| July's release or another station snapshot, no fit | 28 | the other departure, site, snow, donor, interval and Chinook-use reports, the station source, join, day-stamp and snap-sweep reports, `stations_wb_20260717` | own release or inputs: right |
| temperature, no balance fit named | 24 | the other `temp_*`, `channel_temp_compare`, six `temperature_bayesian_alignment_*` | own inputs: right |
| trees, topology and scenarios, no fit | 10 | three `air_*`, `segment_area_compare`, `segment_point_trees`, `segment_group_closure`, two `upstream_area_100_*`, `scenario_basis`, `scenario_output` | own build or inputs: right |
| precipitation observations | 1 | `wb_plateau_p` | no fit: right, and line 13 says so |
| total | 162 | | |

Doubtful by name, checked by header: `station_hydat_join_20261028` names HYDAT 20260717 (the `20261028` is the provincial snapshot, and the 2026-10-19 in its text is the last day of a provincial record), `station_snap_sweep_20260717` was rewritten during the refit but reads July's stations, `segment_daily_output_20261019` names fit 20261019 and run `47d09f623f`. `20261019` in a name picks out no report that is not the refit's.

### Set 2: lines drawing on something other than the refit's own reports

| line | draws on | does it say so | verdict |
|---|---|---|---|
| 3 | the whole file's sources | dates, and "lines drawn on a report not rerun name July's fit or an earlier one" | holds but for lines 21 and 25 |
| 11 | `climr_eccc.txt` among "that fit's tracked reports" | line 13 says it is not one | **finding 1** |
| 20 | #11's check of climr's average | names #11 | holds |
| 21 | `climr_eccc.txt` (2026-11-13) | names the file, no fit or date | **finding 1** |
| 25 | `wb_inputs.txt` (built 2026-11-13); #16; a file of the province run "not re-read" | names them, no fit or date for the first | **finding 1** |
| 26 | #163's rebuild under new keys | names #163 | holds |
| 31 | #43's snap count on 2025-10-14 | names release and issue | holds |
| 33 | `wb_gauge_area_compare_20260717.txt` | "Scored on July's release with and without it" | holds |
| 69 | AET gaps on July's release | "On 2026-07-17" | holds |
| 87 | #15, #18, #81, #91 | each fit and issue named | holds |
| 99, 103, 105, 113 | #15's measurements | name #15 or its write-up | holds (4) |
| 110 | checks made when built | "in #15 and #18, and not re-run" | holds |
| 118 | raw P − AET at four river mouths | "on the shipped fit", then "#43's output run"; raw P − AET uses no fitted value, and #43's archive gives the same four ratios | holds, loosely worded |
| 120 | `wb_gate_main_stems.txt`; July's fit; the fit before blending | each named, "not rerun" | holds |
| 135 | #65's count | names #65 | holds |
| 139–151 | `wb_share_snow_20260717.txt`, `wb_share_snow.txt` | "on the fit before blending ... not rerun since", "on 2025-10-14" | holds |
| 153–154 | the same report's groups | line 139 covers "the bullets under them" | holds |
| 155 | `wb_upstream_identity.txt`; `wb_share_snow_20260717.txt` | "#16's two runs"; "On the fit before blending" | holds |
| 157, 175 | #70's scores | name #70 | holds (2) |
| 189, 199 | the monthly-flow article; #70's free curve | named | holds (2) |
| 219 | PCIC through `wet` (0.93) | says it is PCIC's; also in `wb_output_20261019.txt` | holds |
| 221 | `wb_refit_accept_20260717.txt`, `wb_zone_candidates_20260717.txt`, the two fits' rasters | "on July's release", "the earlier fit's" | holds |
| 228 | `wb_fit_accept_20260717.txt` | "named the 2026-07-17 fit ... stays its record" | holds |
| 243, 245 | July's published fit and tables beside the new | both named | holds (2) |
| 252 | `wb_refit_accept_20260717.txt`, `wb_refit_changes_20260717.txt` | "On the blended refit", under "on the release already shipped" and a 2026-12-04 date | holds |
| 260 | July's routed comparison | "July's comparison (23.1 %)" | holds |
| 261 | #103's two runs | names the build and the archive | holds |
| 262 | the older build's reservoir gauges | names fwapg 7c30f58 | holds |
| 263 | `data/basin/100_report.txt` | PCIC's run, no balance fit; the same flow in `wb_output_20261019.txt` | holds |
| 274–278, 281 | counts made at #57 | "counted at #57" | holds |
| 285 | flips before fwapg#24 | names #163's archive | holds |
| 290 | #103's ratio | "measured on fwapg 7c30f58's build ... not re-read" | holds |
| 294 | #241's listing | names it | holds |
| 299 | the three dry-interior reports | dates, files, "rerun on the refit from cache ... #291" | holds |
| 301 | the three checks' fit | "ran on July's fit ... not rerun on this one" | holds |
| 303–308 | the same three; the rule's numbers | line 301; line 308 names both runs | holds |
| 310–331 | `wb_term_diagnose_20260717.txt` | lines 299, 301, 311 ("July's calibration gauges") | holds |
| 333–344 | `wb_plateau_p.txt` | line 13: reads no fit; line 299 and "measured 2026-10-07" | holds |
| 346–357 | `wb_gauge_diversion_20260717.txt` | lines 299, 301; line 349 names the older runs | holds |
| 359 | `wb_small_basin_20260717.txt` | "On July's fit" | holds |
| 363–382 | the 2025-10-14 fit at its tag | the section is about it | holds |
| 394 | `wb_run_published_20260717.txt`, the older runs | each run named | holds |

42 rows; a number in brackets is how many lines a row groups. The other figures in section 0 that name a file name a `_20261019` one. The checked ones (the skill table, lines 93–97, 107, 120, 181, 219, 262, 278, 283) are in it. Sections 1 to 7 cite no report.

### Set 3: the examples in line 13

| example | what its header names | verdict |
|---|---|---|
| small-basin, term, gauge-diversion and WALLY reports; monthly gauge comparison; runoff-products report | run `042b51cc4a` | right (6) |
| coverage report | live build 79ce4296, July's | right |
| three group rebuild reports (BULK, BULK from the published fit, SALR) | run `042b51cc4a`, build 79ce4296 | right (3) |
| depth report | digest `1ae9e657...`, run `042b51cc4a` | right |
| network join | build 79ce4296 | right |
| lookup areas, station regulation | digest `1ae9e657...`; the first takes its polygons' areas from run `768876badf`, whose areas are the same | right (2) |
| the gate's main-stem record | run `768876badf`, and the 2025-10-14 fit beside it, as line 120 says | right |
| snow-share report, candidates' report | run `768876badf` | right (2) |
| channel-scale report | digest `d554e3aa...`, which the publish report of that day gives for a build on run `768876badf` | right |

Those are 18. The plateau report (no fit named) and the temperature baseline's frame report (run `768876badf`) are as the sentence says too. The sentence after them holds: the skill table's largest move from July's is 0.3 points (within ±20 %, 53.3 to 53.0 and 60.3 to 60.0), and the 0.01 mm is line 245's.

### Set 4: the same fact elsewhere

- `CLAUDE.md` lines 143, 144, 148 and 152, `research/README.md` lines 11 and 22, `research/discharge_publish.md` lines 7, 22, 30–34 and 127, `research/monthly_error.md` lines 3 and 5, `research/station_snap.md` lines 17 and 21, `research/wally.md` line 3 and `NEWS.md` line 3 agree with line 13.
- "The shipped fit" still means July's in `research/discharge_publish.md` line 174, `NEWS.md` line 19 and `research/pcic_hydrology.md` line 77. Each is a dated measurement or a past release's note, and names or cites its own report, so none is a claim about today's.
- No other file gives the rule or a list of which reports are current.

### Set 5: the figures in `progress.md`

- 162 reports: `git ls-files data/checks` gives 162. Right.
- 126 not written since the refit began: 36 differ between tag `fit-20260717-published` (the commit before the refit's first change, an ancestor of HEAD) and HEAD, 34 added and 2 changed, and 162 − 36 = 126. Right, and the wording is right: it says "not written since", not "not written by the refit". Of the 36, 24 are the rule's, 3 more were written on this branch (`wb_gauge_area_compare_20260717`, `station_snap_sweep_20260717`, `temperature_bayesian_alignment_20261229`) and 9 came in by merge from other work.

## Findings

- **[severity: fragile]** research/water_balance_method.md:13 — the rule contradicts line 11 on `climr_eccc.txt`. Line 11 lists it among "that fit's tracked reports", the shipped fit's; line 13 says only the reports with `20261019` in their name and `wb_province_run.txt` describe the shipped fit, and the refit did not write it (last written at b2edff57, 2026-11-13). `wb_inputs.txt`, which line 25 cites, is the same case. Both describe inputs the shipped fit still reads: `scripts/wb_inputs.R` is unchanged since that commit, and by line 394 the shipped run's samples equal those of the runs since, the zone shares aside. So by the rule a reader takes the climate check in line 21 and the snow cells in line 25 for another day's inputs, and neither line says so, where line 3 promises that lines drawn on a report not rerun name their fit. Name the two in line 13 as the exception, for example: "and `climr_eccc.txt` and `wb_inputs.txt`, not rerun, describe inputs that have not changed since".
  - **Rule:** `code-check.md`, "Documentation Staleness"

No figure is wrong by this. No other report is misclassed, no example is on another fit than the one given, and no other file contradicts the line.

Private matter: the range's added lines were searched for home paths, host names, ssh commands and ports; none found.

## Limits

- What a report stands on is read from the report's own text. 24 temperature reports and most of the station ones name no balance fit; they were classed by their headers, not by reading the scripts that made them.
- The figures in set 2 were traced to their source's name, not all compared again; round 5 did that.
- That the climate inputs are unchanged rests on the unedited script and on line 394, not on a new comparison of the rasters.
- `review-round6.md`, in the range, was read, its 30 rows counted and its six named reports checked; its claims about issues were not read again.
