# Review round 4: the round 3 fixes, walked

## Checklist read

- code-check.md, by heading (each cut at 2,200 characters, table rows skipped): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "One fact derived twice", "Documentation Staleness", "An assertion that matches an interpolated value...". The other headings: not read.
- code-check-r.md, by heading (cut at 900 characters): "`identical()` on two reader results...", "`tryCatch(warning = )`...", "`match()` treats NA...", "`expect_false(identical(x, y))`...". 4 read; the rest not.
- code-check-python.md, code-check-shell.md, code-check-spatial.md and the index: not opened (the commit holds no Python, shell or spatial code).
- The commit's prepared diff was read from file. The full scripts, reports and research file were read in the tree at 80d27576; the prepared `diff` and `changed` files of the whole branch were not opened.

## The set

92 rows: 51 from the commit, 19 from the bodies of #331, #333, #342 and #401 (fetched live), and 22 copies of the same facts elsewhere in the repository and in #332, #333 and #342. The round's row-by-row verdicts are in the reviewer's scratch folder, not tracked.

| verdict | rows |
|---|---|
| true | 78 |
| short: says more than its source | 8 |
| false | 2 |
| not a claim | 4 |

## Findings

No finding changes a verdict of either rule or a number in a report.

1. **[severity: bug]** "The gain outside the group passes the margin only with two stations' fits in the training": research/station_temperature_fill.md:236 (the bullet's heading), CLAUDE.md:91, planning/active/progress.md:11 and #331's Outcome. Inside round 3's fix, and in the wording round 3 proposed. The sensitivity run takes the two out together, never one at a time. I took each out alone (blocked pool, the 157 stations and 665 station-years, through the scripts' own functions; the published 15.92 comes out again):

   | out of the training | out of both forms' | out of the seasonal form's alone |
   |---|---|---|
   | 08HA002 alone | 16.4 | 16.0 |
   | 08MH149 alone | 10.2 | 8.5 |
   | both (the report) | 9.3 | 7.3 |

   - So the gain passes without 08HA002, and in the paired arrangement it passes, narrowly, without 08MH149 too. Nearly all of the fall is 08MH149's. The leak-free pool was not run one at a time.
   - Right wording, which the tracked report supports as it stands: "With two stations' fits out of the training, the gain outside the group falls under the margin". The sentences and numbers after the heading are right.
   - #401's "Record length alone would not find both" is true, but it points its rule at the wrong lesson: the fit that moves the gain is the short record's (723 days). If the one-at-a-time numbers are to be quoted, the script should print them first.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: fragile]** planning/active/findings.md:134 - "The write-up states each correctly." False. `research/station_temperature_fill.md` covers the months, the modelled index and the plant. It says nothing about which rows of the seasonal table the rule reads, how the filter's passes start, where the side table is built, the order of a first run, when the old report is removed, or `WET_WORKERS`.
   - Right wording: "The write-up repeats none of them."
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** planning/active/findings.md:132-141 - the section leaves out seven of round 3b's rows, which were not fixed either. Findings 1 to 6 of round 3b are all fixed or recorded; these are from its row list:
   - 642 and 817: the two scripts print more than their rules list.
   - 673 (and half of 870): both libs are loaded by more scripts than their headers name.
   - 687: the run is linear in the two seasonal parts only while the water stays above 0 °C.
   - 690: the phase comes back in [-0.5, 0.5], not (-0.5, 0.5].
   - 953: with no candidate at 100 stations the script stops with no scores, where the rule says they are printed.
   - 956: the plants are made and checked before any candidate is judged, not before any is scored; the script's copy of this is recorded, the rule's is not.
   - One line each closes it. 953 is the one a later candidate could meet.
   - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: fragile]** planning/active/task_plan.md:3 - "glacier-fed reaches keep the air-only form, which misses them by about 145 °C-days ... against about 116 elsewhere". This copy of round 3's finding 9 was not corrected; findings.md:5, #331 and #342 were.
   - Right wording: as findings.md:5.
   - **Rule:** code-check.md "Documentation Staleness"

5. **[severity: fragile]** planning/active/findings.md:65 - "Nearly every late-melting station has some glacier upstream". It holds at one threshold and names none; the sentence it replaced said "at the late thresholds". From the frame: 48 of 50 at day 150, 55 of 64 at day 145, 66 of 87 at day 140, 70 of 97 at day 135. Inside round 3's fix.
   - Right wording: "Nearly every station melting on or after day 150 has some glacier upstream (48 of 50)".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: fragile]** planning/active/progress.md:13, two sentences:
   - "929 of the 1,240 sentences and messages": 929 were listed, but round 3's own table has 134 of them skipped and 14 unchecked. Say "929 listed, 134 of them plan or resume text and skipped".
   - "No verdict or published number changed": two numbers in #331's public table did (127.6 to 128.4, 122.6 to 121.9). Say "no verdict and no report's number changed".
   - **Rule:** code-check.md "One fact derived twice"

7. **[severity: fragile]** #342's opening - "we learn ... whether floodplain extent or groundwater upstream helps". The same sentence pair was edited in round 3, and batch 55 further down says the floodplain trait was taken out. The issue closes with this move, which did not test it.
   - Right wording: "whether groundwater upstream helps", with the floodplain trait left to #332.
   - **Rule:** code-check.md "Documentation Staleness"

## The guards the commit changed

`same_scores()` was taken from the script and run on the cached arms: the seasonal form's four runs (3,556 rows), and the low-flow share's eight-trait and nine-trait arms (1,762 each).

| guard | an input it must refuse | refused? |
|---|---|---|
| `same_scores()`, the new half | every observed GSDD 100 higher (round 3b's probe, which passed before); one observed value 1e-5 higher | yes, on all three |
| `same_scores()`, the rest | one predicted value 1e-5 higher or missing; a row dropped; a row twice; a run renamed | yes, on all three |
| `same_scores()`, an observed value missing | one `NA` | yes, by R's own error, not the script's message |
| the call for the seasonal form | the altered seasonal rows above | yes |
| the call for the eight traits (new) | the nine-trait arm in its place; a cached arm that is not there | yes |
| the call for the low-flow share | the altered nine-trait rows above | yes |
| the parts check (new) | a part whose md5 is not the live one; a wrong size; a part that is gone; no part at all | yes |

- Unchanged and shuffled rows pass, as they should, and all 20 live routed monthly parts pass the parts check.
- What passes: two empty tables (with two warnings), which the script cannot reach, and a changed daily RMSE, which the header does not promise. The report's daily RMSE table is the cached one.

## Round 3's findings, one by one

- **review-round3.md:** 13 findings, the last in four parts. All were acted on. Three left something: finding 2's replacement wording (1 above), finding 9's copy in the plan (4), and the melt sentence of finding 13 (5).
- **review-round3b.md:** findings 1 to 3 are fixed, and 4 to 6 recorded. Of its 21 false and short rows, 4 are fixed (633, 980, 981, 999), 10 recorded and 7 neither (3 above). Its guards table is recorded only for `WET_WORKERS`; it calls the others not reached.

## Checked, and holds

- `data/checks/temp_holdout_sensitivity.txt` equals the log of the run made after the script's last edit.
- From the frame, caches and reports: the nine interior gauges and no tenth; the counts by melt date; the 8 and 3 stations that share the two stations' folds; the recovery's gains outside the group (11.07 and 10.82, 26.49 and 25.04); #325's figures in #331; every number in #401's tables.
- The two rule files are unchanged from their registering commits.

## Not checked

- The long scripts and the sensitivity script were not run. The 11.9 in findings.md:136 is round 3's probe, not made again.
- The smoke test's 46 and 85 (findings.md:114), which rest on the session's word.
