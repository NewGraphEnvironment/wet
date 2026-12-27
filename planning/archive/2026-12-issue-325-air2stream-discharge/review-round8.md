# Review round 8: the merge resolved at 2ec049d1 and its fixes d1403f64 and 26873e6b

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness". The other 24 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question" and "A verification command can be shadowed by a shell function or alias". The other 75 not read.
- `code-check-r.md`: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" and "Numeric routines that err at their edge, and `round()`". The other 137 not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's". The other 102 not read.
- index, diff and changed files read from file (the changed files' text also read from the commits; the synced conventions compared, not read)

## Clean
No issues found.

## Checked by comparison

- The diff file equals `git log -p --first-parent --remerge-diff 18474e5d..HEAD` byte for byte. The merge's parents are 18474e5d and 77616221, and only `CLAUDE.md` and the research file needed resolving.
- `CLAUDE.md` against main: 6 lines added, none removed or altered. From "# Agent Operating Rules" down the two have the same md5.
- `CLAUDE.md`'s block against 18474e5d: three of its five text lines are identical. The other two are the inputs bullet ("from that cache" added at its end) and the last paragraph.
- Research file against main: two lines altered (the header and the hysteresis bullet), each keeping all of main's text; everything else is added.
- The re-landed section against 18474e5d: one bullet altered (the open-loop clause) and two added (the frame, the three gauges). No number in it changed, and each score in it is in the report.
- Outside the two files, HEAD differs from main only by the PR's own scripts, test, reports and archive folder. The baseline and fill functions the discharge scripts take from main's files are still defined there.
- No conflict marker is left in either file.
- Private text in the diff's added lines: none found of local paths, host names, network addresses, credentials or private repository names.

## Noted, not a finding

- The archive README's "The branch's code review ran five rounds" is the record of the review before the merge, as its verdict file says (5 rounds). The rounds on the resolution have files of their own beside it.

## Enumeration

Built by construction. First, both files at HEAD were split into sentences and clauses, and every one not in main's copy was kept: 25 pieces in `CLAUDE.md` and 60 in the research file, the headings and lead-ins folded into the rows they introduce, and a piece with two claims given a row for each. Then come main's sentences in the two files, and those in the branch's archive README, that state the frame, the archive read, the caches, rerun behaviour, the scores held to them or the published flow at the three gauges. Values marked recomputed or live were read again in this round from the caches or from the published build.

C = `CLAUDE.md`, R = `research/station_temperature_fill.md`, A = `planning/archive/2026-12-issue-325-air2stream-discharge/README.md`.

| # | place | claim | source | holds |
|---|---|---|---|---|
| 1 | C:81 | five forms, two without flow, three with θ = Q/Q̄ | temp_flow_forms.R `tf_form_par`, `tf_uses_*` | yes |
| 2 | C:81 | held out year by year at the baseline frame's stations | temp_flow.R, held_jobs over the frame's truth years | yes |
| 3 | C:81 | rule in the header and temp_flow_rule.R at b71536b0, threshold the owner's, tested | commit is an ancestor; rule file unchanged since; the test file exists | yes |
| 4 | C:81 | explains / can use / starts from, by 10 °C-days | `tf_margin`, `tf_verdict()` | yes |
| 5 | C:81 | run in this order, WET_DATA_ROOT the main checkout's data/ | inputs, recovery, scores each read the one before; `tf_root()` | yes |
| 6 | C:82 | flow by `wet_station_daily()`, HYDAT 20260717 then provisional to 2025, gaps over 3 days from the normal | temp_flow_lib.R constants, `tf_measured_series()` | yes |
| 7 | C:82 | the normal, and the published segment days; needs fwapg for the groups | temp_flow_inputs.R, `tf_groups()` | yes |
| 8 | C:82 | `segment_pick` is the pick, except the balance at a calibration gauge | temp_flow_inputs.R, last loop | yes |
| 9 | C:82 | there rebuilt from the live fit's held-out shares and shape; fits.rds held to the manifest | `tf_balance_heldout()`, `tf_fit_read()`; run against the live manifest: accepted, run 042b51cc4a | yes |
| 10 | C:82 | cache path `inputs_<key>.rds` | temp_flow_inputs.R; the file | yes |
| 11 | C:82 | the report is byte-identical on a rerun from that cache (changed by a fix) | the script reads the cache only at the same key, and every report line comes from it, the frame's truth years and constants | yes |
| 12 | C:83 | forms and rule on simulated stations, three truths on real air and flow | temp_flow_recover.R | yes |
| 13 | C:83 | the report says PASS or FAIL and names the code, hashed before loading, with gsdd's version | `tf_code_begin()`, `tf_code_loaded()`, data/checks/temp_flow_recover.txt | yes |
| 14 | C:84 | scores refused unless the recovery is HEAD's copy, PASS, same code | temp_flow.R, "recovery first"; `tb_committed()` still in main's lib | yes |
| 15 | C:84 | compiled forms, 8 workers | temp_flow.R `makeCluster(min(8L, ...))` | yes |
| 16 | C:84 | in-sample `a2s_3` must give the baseline's benchmark, a `stopifnot` | temp_flow.R | yes |
| 17 | C:84 | held-out `a2s_3` printed beside the hidden-season open loop, deciding nothing | temp_flow.R; the report's context section | yes |
| 18 | C:84 | report and scores cache paths | the files | yes |
| 19 | C:85 | none of these edits a file in `tb_code_files` | the PR's file list from the merge base against that list | yes |
| 20 | C:85 | the three reports are the record of one run on `edfbc29809` (changed by a fix) | the reports' frame and inputs lines (one inputs id in all three; the recovery and the scores name one code md5) | yes |
| 21 | C:85 | three October caches, by name, still read by the two scripts named | search of every .R file at HEAD: those two and no other; the files exist | yes |
| 22 | C:85 | the exception to "read by nothing since #276" | quotes C:72 as written | yes |
| 23 | C:85 | the scripts are not set up for the newer frame (changed by a fix) | `tf_inputs_read()` refuses on the frame; past a rebuild the benchmark check fails: 97.466302 against 97.471455 at a relative 1e-10 | yes |
| 24 | C:85 | the inputs script would build new inputs from live sources and overwrite its report (changed by a fix) | key holds the frame's key and three code files main changed, so the cache is missed; its two stops pass (own parameters equal the new frame's to 1e-12, the live fit accepted), and the live segment read works; it was not run whole | yes |
| 25 | R:3 | Verified: discharge forms 2026-12-15 | dates of the cached inputs, recovery and scores | yes |
| 26 | R:3 | Issues: #325 (discharge forms) in main's list | main's header with that one item added | yes |
| 27 | R:3 | three scripts, `temp_flow_*.txt`, b71536b0, the archive folder | the tree | yes |
| 28 | R:182-184 | not by enough: 0.7 better on measured, 5.4 or more worse on modelled, 133 stations | data/checks/temp_flow_20260717.txt, outcome lines (0.7; -5.4, -6.1, -8.3) | yes |
| 29 | R:184 | 10 asked on both, so the reach model starts from the three-parameter form | the same report's last outcome line | yes |
| 30 | R:186 | the forms: equation, δ and θ | temp_flow_forms.R `tf_run_c`; the registered header | yes |
| 31 | R:186 | two forms without flow, three with, and what each has | temp_flow_forms.R | yes |
| 32 | R:188 | registered before any fit, at b71536b0 | that commit; the rule file unchanged since | yes |
| 33 | R:188 | each truth year's 1 March to 30 November hidden, forms refitted | the registered header, `tf_station_scores()` | yes |
| 34 | R:188 | the statistic is the baseline's | `tf_statistic()`, `tb_statistic()` | yes |
| 35 | R:188 | a flow form had to beat the better of the two by 10 | `tf_verdict()` | yes |
| 36 | R:189-190 | measured flow, and the gauge's day-of-year normal | temp_flow_inputs.R | yes |
| 37 | R:191 | the published `segment_daily` normal; rebuilt at three calibration gauges | data/checks/temp_flow_inputs_20260717.txt: 3 rebuilt; the cache: 08DB013, 10AC005, 10CD004 | yes |
| 38 | R:193-196 | table: 131.4 and 126.0 | data/checks/temp_flow_20260717.txt | yes |
| 39 | R:197 | table: 128.3, 132.6, 134.3 | data/checks/temp_flow_20260717.txt | yes |
| 40 | R:198 | table: 128.5, 130.6, 131.5 | data/checks/temp_flow_20260717.txt | yes |
| 41 | R:199 | table: 125.3, 130.3, 132.1 | data/checks/temp_flow_20260717.txt | yes |
| 42 | R:202 | RMSE 1.30 to 1.12, GSDD error down 6 | 1.304, 1.116; 131.4 less 125.3 | yes |
| 43 | R:203 | in sample 101.4 against 116.8; held out the gap is 6 | data/checks/temp_flow_20260717.txt, in-sample table | yes |
| 44 | R:204 | normals and pick between 130.3 and 134.3, within 3 of 131.4, worse than `a2s_5` | the six values | yes |
| 45 | R:205 | glacier: 128.4, 131.9, 135.7, 142.6, 70 stations | data/checks/temp_flow_20260717.txt, glacier table | yes |
| 46 | R:205 | lake outlets 155.2 against 125.9 (19); regulated 140.3 against 133.3 (43); every measured-flow form worse | lake: 141.1, 150.0, 155.2; regulated: 133.5, 142.88, 140.33 against 133.29 | yes |
| 47 | R:208 | in sample `a2s_3` gives the benchmark, 97.5 on 889 | recomputed from the cached scores: 97.466302, equal to `edfbc29809`'s and 97.5 at the printed digit on `df0de9be8a` too | yes |
| 48 | R:209 | the runs read `edfbc29809` (changed by a fix) | reports and inputs cache | yes |
| 49 | R:209 | the archive as read 2026-10-07, air from cd 0.6.1 (changed by a fix) | data/checks/temp_fill_validate.txt, "Since the October run"; the header at 18474e5d; the caches' dates | yes |
| 50 | R:209 | `df0de9be8a` holds the same stations, truth years and own `a1`-`a3` | both frame files: stations and truth `identical()`, parameters equal to 1e-12; the #294 README | yes |
| 51 | R:209 | the scores stand beside its benchmark | as R:208 | yes |
| 52 | R:209 | the reports are that run's record; not set up to rerun on the newer frame (changed by a fix) | as C:85 | yes |
| 53 | R:210 | equal to the open loop as scored on the October read, 131.6 and 131.6 (changed by a fix) | recomputed on 780 station-years against the October scores: 131.633 and 131.639 | yes |
| 54 | R:210 | single years within 1.5 | 1.497 (4.470 against the December scores, which the sentence does not name) | yes |
| 55 | R:211 | 30 stations simulated on real air and flow | data/checks/temp_flow_recover.txt | yes |
| 56 | R:211 | found by 23.0, none where none, seasonal credited to `a2s_5` | data/checks/temp_flow_recover.txt | yes |
| 57 | R:214 | at the three gauges the pick, routed PCIC, is not the river's flow | inputs cache: 0.288, 0.989, 0.0070 against 250, 6.63, 18.4 m3/s measured; the live build of 2026-12-27 still picks routed there with 0.289, 0.990, 0.0070 | yes |
| 58 | R:214 | the measured flow is the gauge's own | `wet_station_daily()` by station number; all three gauges are in the scored years | yes |
| 59 | R:215 | 780 station-years, 133 stations; 59 dropped under 365 days | data/checks/temp_flow_20260717.txt | yes |
| 60 | R:216 | seasonal form better by 5.3, under 10 | data/checks/temp_flow_20260717.txt | yes |
| 61 | R:217 | step 3 only if flow helped; not done | the #325 README | yes |
| 62 | R:228 | main's hysteresis bullet plus the 5.3 clause | main's sentence kept in full; data/checks/temp_flow_20260717.txt | yes |
| 63 | R:232 | no discharge in the model; neither fill nor baseline takes flow | best flow form against `a2s_3` 6.1, against `a2s_5` 0.7; wet_temp_fill.R, temp_baseline_lib.R take none | yes |
| 64 | C:28 | PCIC's water temperature scored at the frame temp_baseline.txt names | channel_temp_compare.R reads it through `tb_frame_read()` | yes |
| 65 | C:72 | validation on the archive read once, dated caches; `fill_files()`, `fill_read()`, `fill_load()` | temp_fill_validate.R | yes |
| 66 | C:72 | the baseline's scripts and the parity read those, each naming files and md5s | the four reports' inputs lines | yes |
| 67 | C:72 | the October caches are read by nothing since #276 | two scripts read them; ACCEPTED, C:85 names the exception | no, accepted |
| 68 | C:74 | frame, recovery and scores read the caches of `fill_read_date` | as above | yes |
| 69 | C:75 | the own-line report is the record of `df0de9be8a`; three gauges off their line | data/checks/temp_baseline_own_line.txt | yes |
| 70 | C:76-77 | recovery and scores name the frame and the code | data/checks/temp_baseline_recover.txt, temp_baseline.txt; `tb_recovery_first()` | yes |
| 71 | C:78 | the logger rule fixes the gauge frame and the gauges' air | temp_baseline_loggers_rule.R | yes |
| 72 | R:3 | validation: archive read 2026-12-03, cd 0.6.13 | data/checks/temp_fill_validate.txt | yes |
| 73 | R:3 | the parity and the whole-station holdout read the same archive and cube | their inputs lines: same two md5s | yes |
| 74 | R:3 | gsdd 0.3.0.9007 | the validation and discharge reports | yes |
| 75 | R:27, 72 | measured on the archive read 2026-12-03 | temp_fill_validate.txt, temp_edge_screen.txt | yes |
| 76 | R:103 | rerun on the 2026-12-03 read, frame `df0de9be8a`, statistics and verdict unchanged | temp_baseline.txt; the #294 README | yes |
| 77 | R:105, 129 | own parameters miss by 97, 97.5 | temp_baseline.txt | yes |
| 78 | R:114 | 209 stations, 889 station-years | temp_baseline_frame.txt | yes |
| 79 | R:116 | three gauges off the river's own line; the pick there is not the river's | temp_baseline_own_line.txt | yes |
| 80 | R:116 | the balance's flow there is the river's within 1 % | live build at the three segments: 191.5, 6.04, 20.1 m3/s, against #361's figures for the river's own segments | yes |
| 81 | R:145 | 822 station-years, 119 against 130 when hidden | temp_baseline.txt, scored on the December read | yes |
| 82 | R:158 | the scores are in `scores_df0de9be8a.rds` | the file | yes |
| 83 | R:229, 231 | validation at gauges only; what is missing with no record | main's text, unchanged | yes |
| 84 | A, Outcome | scored at the baseline's stations under the rule at b71536b0; 0.7 on measured, loses on modelled | data/checks/temp_flow_20260717.txt | yes |
| 85 | A, Outcome | routed PCIC is the pick at 205 of 209; the rebuild reached 3 | data/checks/temp_flow_inputs_20260717.txt | yes |
| 86 | A, Measurement | the error table | each value in data/checks/temp_flow_20260717.txt | yes |
| 87 | A, Measurement | RMSE 1.30 to 1.12, error down 6; in sample 101.4 against 116.8 | as R:202-203 | yes |
| 88 | A, Measurement | in sample `a2s_3` gives the benchmark, 97.5 on 889 | as R:208 | yes |
| 89 | A, Measurement | held out, equal to the fill's open loop to 0.1 in the mean | true on both reads' scores (131.639 and 131.645) | yes |
| 90 | A, Measurement | the recovery's figures | data/checks/temp_flow_recover.txt | yes |
| 91 | A, Measurement | 08MG022's record counts as no flow | data/checks/temp_flow_inputs_20260717.txt | yes |
| 92 | A, Evidence | each report byte-identical on a rerun from its cache | carries the condition; no claim about the merged tree | yes |

Rows: 92. Do not hold: 1, main's own sentence at C:72, accepted in the brief and answered by C:85. Not accepted and not holding: 0.
