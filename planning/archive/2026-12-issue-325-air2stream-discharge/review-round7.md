# Review round 7: the merge resolved at 2ec049d1 and its fix d1403f64

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness". The other headings (24) not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "Git plumbing calls whose default answers a different question". The rest not read (76).
- `code-check-r.md`: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" and "Numeric routines that err at their edge, and `round()`". The rest not read (137).
- `code-check-spatial.md`: no heading read (103 not read): the diff is prose, with no spatial call.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** research/station_temperature_fill.md:209 (and CLAUDE.md:85) — the new sentence gives two steps after which the discharge scores run on frame `df0de9be8a`: build the inputs again, then rerun the recovery. After both, `scripts/temp_flow.R` still stops. Its line 191-192 is a `stopifnot()` that in-sample `a2s_3` equals the frame's own benchmark to a relative 1e-10, read from `scores_<frame>.rds`. `scripts/temp_flow_inputs.R` still builds from the October caches, and the new frame's benchmark was scored on the 2026-12-03 read.
  - Measured with `tb_statistic()` on the cached discharge scores against both baseline score files: in-sample `a2s_3` is 97.466302; the benchmark is 97.466302 on `edfbc29809` (passes) and 97.471455 on `df0de9be8a` (fails). The new frame's stations, truth years and own parameters, the October caches and `R/wet_temp_fill.R` are all unchanged, so a rebuild gives the same in-sample value.
  - Cause: one station-year, 08HF014 in 2023. Its observed GSDD is 3352.4 on one read and 3356.7 on the other, though the two reads' water differs by at most 1.4e-14 °C and the air is identical. It is the only observed GSDD of the 889 that moved, and no modelled GSDD did.
  - Why it matters: the check comes after the scoring loop (about 82 minutes by the archive README), so someone who follows the sentence runs the whole chain and gets no report. CLAUDE.md:85 adds to it: it says to keep the October caches because the scripts still read them, but on the present frame reading them is what makes the run stop.
  - Fix: say that the scores also need the inputs (and the validation scores `scripts/temp_flow.R` reads) moved to the 2026-12-03 read, or say plainly that the three reports stay as the record of frame `edfbc29809` and are not rerunnable on the new one as the scripts stand. The numbers in the section are not in doubt: 97.5 is right for both frames at the printed digit.
  - This hits two passages already changed once: the frame bullet in Checks, and the last paragraph of the #325 block. The second step of the sentence was added by d1403f64.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:82 — "report `data/checks/temp_flow_inputs_20260717.txt`, byte-identical on a rerun" was true on the branch and is false in the merged tree. The script's cache key holds the frame's key and the md5s of `tf_inputs_code`. Main moved the frame to `df0de9be8a` and changed three of those files (`R/wet_catalog.R`, `R/wet_segment_daily.R`, `R/wet_segment_monthly.R`, compared with the md5s the cache holds). A rerun now misses `inputs_12a417b21c.rds`, reads the live provisional archive and the live discharge build again, and overwrites the tracked report with another frame and inputs key.
  - Why it matters: a rerun reads as a harmless check, and it replaces the only tracked file that names the inputs the committed recovery and scores stand on. The script's own header has the condition ("from the cache").
  - Fix: say "from its cache", and that on the present frame a rerun builds new inputs and rewrites the report. One clause in the last paragraph of the block would do.
  - Not one of the three passages changed before, though the last paragraph of the block is the natural place for the fix.
  - **Rule:** code-check.md "Documentation Staleness"

**The mechanism.** A claim about a rerun, a cache or a comparison rests on three things that the branch held together: the frame, the archive read and the scoring code. Main moved all three and the branch's scripts follow only two (the frame through `tb_frame_read()`, the code through the md5s). They still name the archive read by file. So a sentence that names one of the three and leaves out another can be true on each side and false once merged. Both findings above are that.

## Noted, not findings

- `scripts/temp_flow.R`:12-14, the registered rule text, calls the undated files "the archive caches it was built from". That is true of `edfbc29809`, the frame it was registered on, and not of the frame `tb_frame_read()` now returns. It is the registration's record, outside the resolution, and both merged files say which frame was used.
- The October caches' files carry 2026-10-07 in the local zone. The repo uses that date for the read throughout, so the new sentence agrees with its sources.
- Private text in the diff and in the committed round 6 file: none found of local paths, host names, network addresses, credentials, private repository names or client names.

## Enumeration

Files at HEAD (d1403f64). R = research/station_temperature_fill.md, C = CLAUDE.md.

| # | place | claim | source | holds |
|---|---|---|---|---|
| 1 | C:72 | the validation reads the dated caches; `fill_files()`, `fill_read()`, `fill_load()` | scripts/temp_fill_validate.R | yes |
| 2 | C:72 | the October caches are read by nothing since #276 | temp_flow_inputs.R:41-42, temp_flow.R:199 read them | no; accepted, C:85 names the exception |
| 3 | C:74 | the baseline's frame, recovery and scores read the dated caches | the three reports' `inputs` lines | yes |
| 4 | C:75 | `temp_baseline_own_line.txt` is the record of frame `df0de9be8a`; three gauges off their line | that report | yes |
| 5 | C:77-78 | the baseline and logger scores read the frame as it stands | tracked reports, `tb_recovery_first()` | yes |
| 6 | C:81 | five forms held out at the baseline frame's stations; rule at b71536b0 | temp_flow.R header, temp_flow_rule.R | yes |
| 7 | C:82 | flow sources, 3-day gaps, the normal, `segment_daily` at the station's segment | temp_flow_inputs.R, temp_flow_lib.R | yes |
| 8 | C:82 | `segment_pick` is the pick, rebuilt held out at a calibration gauge that picks the balance | inputs report: 3 rebuilt | yes |
| 9 | C:82 | `fits.rds` held to the manifest | `tf_fit_read()` | yes |
| 10 | C:82 | the inputs report is byte-identical on a rerun | key over frame and code, both moved | **no** (finding 2) |
| 11 | C:83 | the recovery's truths; its report names the code | temp_flow_recover.R and its report | yes |
| 12 | C:84 | scores refused unless the recovery is HEAD's copy, PASS, same code | temp_flow.R, "recovery first" | yes |
| 13 | C:84 | in-sample `a2s_3` must give the baseline's benchmark, a `stopifnot` | temp_flow.R:191-192 | yes, and it fails on `df0de9be8a` (finding 1) |
| 14 | C:84 | held-out `a2s_3` printed beside the fill's hidden-season open loop | temp_flow.R:199, the report | yes |
| 15 | C:85 | none edits a file in `tb_code_files` | the branch's changed files against that list | yes |
| 16 | C:85 | the reports stand on `edfbc29809` | the scores and inputs reports; the recovery by its inputs id | yes |
| 17 | C:85 | exactly three October files, read by `temp_flow_inputs.R` and `temp_flow.R` | grep of every reader at HEAD | yes |
| 18 | C:85 | "keep them", since the scripts still read them | as 17 | yes as a record; they do not serve a rerun on the new frame (finding 1) |
| 19 | R:3 | archive read 2026-12-03, cd 0.6.13 (the validation) | temp_fill_validate.txt | yes |
| 20 | R:3 | the parity and the whole-station holdout read the same archive and cube | their reports' `inputs` lines | yes |
| 21 | R:3 | discharge forms: date, issue, three scripts, reports, b71536b0, archive path | tree, reports | yes |
| 22 | R:3 | gsdd 0.3.0.9007 | baseline and discharge reports | yes |
| 23 | R:23 | cd's cube extent, read 2026-12-03, cd 0.6.13 | scripts/temp_fill_validate.R comment | yes |
| 24 | R:27, 72 | measured on the archive read 2026-12-03 | temp_fill_validate.txt, temp_edge_screen.txt | yes |
| 25 | R:103 | baseline rerun on the 2026-12-03 read, frame `df0de9be8a`, verdict unchanged | temp_baseline.txt, the #294 README | yes |
| 26 | R:105, 129 | own parameters miss by 97, 97.5 | temp_baseline.txt | yes |
| 27 | R:114 | 209 stations, 889 station-years | temp_baseline_frame.txt | yes |
| 28 | R:116 | three gauges off the river's own line; the pick there, routed PCIC, is not the river's flow | temp_baseline_own_line.txt | yes |
| 29 | R:158 | the scores are in `scores_df0de9be8a.rds` | the file | yes |
| 30 | R:184 | 0.7 on measured flow, loses by 5.4 or more on modelled; 133 stations | temp_flow_20260717.txt | yes |
| 31 | R:188 | each truth year hidden, as the fill's season holdout; rule before any fit | temp_flow.R header | yes |
| 32 | R:191 | published `segment_daily` normal; rebuilt at three calibration gauges | inputs report | yes |
| 33 | R:193-199 | the score table | temp_flow_20260717.txt, each value | yes |
| 34 | R:201-205 | what flow does do, by group | temp_flow_20260717.txt | yes |
| 35 | R:208 | in sample `a2s_3` gives the benchmark, 97.5 on 889 | the report; 97.4663 | yes, at the printed digit on both frames |
| 36 | R:209 | the runs read `edfbc29809` | reports and the inputs cache | yes |
| 37 | R:209 | the archive as read 2026-10-07, air from cd 0.6.1 | the header at 18474e5d, temp_fill_validate.txt:10, the caches' dates | yes |
| 38 | R:209 | `df0de9be8a` holds the same stations, truth years and own `a1`-`a3` | the #294 README; both frame files `identical()` | yes |
| 39 | R:209 | the scores stand beside its benchmark | 97.4663 against 97.4715 | yes |
| 40 | R:209 | the recovery and scoring scripts refuse until the inputs are built again | `tf_inputs_read()`'s frame check | yes |
| 41 | R:209 | the scores refuse until the recovery is rerun too | `tf_code_files` holds two files main changed; the inputs id moves | the refusal holds; as the full condition, **no** (finding 1) |
| 42 | R:210 | equal to the open loop on the October read, 131.6 and 131.6, years within 1.5 | recomputed on 780 station-years: 131.63, 131.64, 1.50 (4.47 on the December scores) | yes |
| 43 | R:211 | the recovery: 30 stations, 23.0, the seasonal truth to `a2s_5` | temp_flow_recover.txt | yes |
| 44 | R:214 | at the three gauges the pick is routed PCIC and not the river's flow; the measured flow is the gauge's own | the inputs cache: pick means 0.29, 0.99, 0.007 against 250, 6.6, 18.4 m3/s | yes |
| 45 | R:215 | 780 station-years at 133 stations; 59 dropped | temp_flow_20260717.txt | yes |
| 46 | R:216, 228 | the seasonal form better by 5.3, under the margin | temp_flow_20260717.txt | yes |
| 47 | R:217 | step 3 not done | the #325 README | yes |
| 48 | R:229, 231 | the validation is at gauges only; what is missing at a station with no record | main's text, unchanged | yes |
| 49 | R:232 | the flow forms do not beat the model by the margin; neither fill nor baseline takes flow | 131.4 less 125.3 is 6.1, under 10 | yes |

Rows: 49. Also compared: CLAUDE.md differs from main by 6 added lines and none removed, so the synced conventions are main's; the branch's research section differs from 18474e5d only in the frame bullet, the open-loop clause and the three-gauges bullet; no conflict marker is left.
