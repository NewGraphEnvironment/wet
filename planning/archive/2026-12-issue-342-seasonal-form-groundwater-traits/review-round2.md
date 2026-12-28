# Review round 2: the round 1 fixes first, then the whole branch

## Checklist read

- code-check-python.md: in full (the diff holds no Python).
- code-check.md, by heading: the prose of all 14 H3 sections under "Mechanisms" (table rows and evidence blocks skipped), and "Documentation Staleness". The other headings: index line only.
- code-check-r.md, by heading (evidence blocks skipped, long sections cut at 3,500 characters): "A test from n random resamples...", "Numeric routines that err at their edge...", "Rscript reads a script as it runs...", "A design matrix does not hold everything a formula says", "`match()` treats NA...", "`vapply(..., USE.NAMES = FALSE)`...", "Verify a float-formatting fix...", "`stats::aggregate()`...", "Tests that silently do not run". 9 read; the rest: index line only.
- code-check-spatial.md, by heading: "FWA lookup area follows watershed codes...", "A relation between FWA watershed codes is not a place". 2 read; the rest: index line only.
- code-check-shell.md: index lines only (no shell in the diff).
- index, diff and changed files read from file (the changed files from the working tree at 919c49c4, clean).

## What each token covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| `scripts/temp_holdout_sensitivity.R`: the two reports' `code:` lines equal the code as it stands | `ts_code_files`, `ttc_code_files`, gsdd | the reports' gains: they are never read. The script's own md5 is not in its report. See finding 1 |
| the same script: `r$inputs`, `arms$inputs` | both water and air caches' md5 | nothing |
| the same script: the traits cache's key | frame, code, HYDAT release, live parts digest | nothing found. A new discharge build makes the file name miss, so the script stops |
| the same script: predictions within 1e-8 of `r$cv` | the regression's thetas, both forms and pools | the scoring of part 1, and all of part 2. See finding 1 |
| the same script: `river` in `temp_baseline_own_line.txt` | the three segment ids | the frame that report names (it is this one, `df0de9be8a`) |
| `scripts/temp_trait_candidates.R`: `wet_catalog_verify(parts)` after the read, and the digest (round 1's fix) | the size and ETag of every live routed monthly part | nothing: it closes round 1b's finding 2 |
| `ts_recovery_first()`: frame, code, PASS, committed | as round 1 tabled them | the input caches' md5; each station's refit is held to the frame at 1e-12 instead |

No gap changes a number.

## Findings

1. **[severity: bug]** scripts/temp_holdout_sensitivity.R:13 - "Each part first makes the published gains again from the same functions, and stops if it cannot" is true of neither part. This is inside a round 1 fix.
   - Part 1 (lines 71-73) remakes the predicted parameters and stops on a difference. It does not score them: the "as published" gains (line 96) are the statistic of the cached scores, compared with nothing, and `ts_score_all()` is never run on a case with a known answer. `data/checks/temp_seasonal.txt` is read for its `code:` line only.
   - Part 2 has no check at all. Line 134 sets the cached `winter_share with` arm beside a newly scored one. If the series, the parameters or the context built at lines 125-127 differed from the published run's, the difference would print as the effect of the three gauges' segments.
   - No number changes. I remade both. The published `with` arm, predicted and scored again at 21 stations (198 rows, both pools), equals the cache exactly; the river's segments give 0.512 and 0.488 against 0.781 and 0.827. Part 1's blocked gains, from my own `lm()` and all 889 station-years scored again, are 5.28, 7.29, -13.86 and -1.33 (out of the seasonal form's training) and 1.08, 9.27, -18.36 and 3.26 (out of both), as the report prints.
   - Either add the two checks (score the all-stations predictions against `r$scores`; score `share` as published against `with`, before moving it), or word the line as what is checked.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** Issue #331's body, "Outcome", and research/station_temperature_fill.md:236 - the two-station figures are one of two arrangements the report prints, and #331 describes the other one. This is inside a round 1 fix.
   - #331 says "without them in the training it is 7.3 and 6.7, and -1.3 and -2.0 at the natural stations". Those are the gains with the two left out of the **seasonal form's** training alone. With them out of the training, both forms alike, `data/checks/temp_holdout_sensitivity.txt` gives 9.3 and 9.0, and +3.3 and +2.8 at the natural stations.
   - The research file and #401 say "of the seasonal form's training alone", so their numbers are right. Neither mentions the paired arrangement, where the comparison is like for like, the gain at the natural stations does not change sign, and the glacier group's falls to 1.1 and 4.8.
   - What survives under both: the gain outside falls under the margin of 10. "Goes to -1.3 and -2.0" does not. Changes no verdict; it changes what the corrected sentence may claim. Fix #331's wording, and give both arrangements in the write-up and #401.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** research/station_temperature_fill.md:236 ("with response rates near 0.005, their records do not pin those parameters down") and issue #401's body ("gives a swing no river has") - a cause stated as measured, which no report in the branch measures, and which is only partly so. This is inside a round 1 fix.
   - I refitted the seasonal form at each of the two with the response rate held at a series of values. 08MH149 (723 observed days) bears the sentence out: swings from 12 to 57 °C fit within 0.014 °C of its best daily RMSE, 0.832.
   - 08HA002 has 5,280 observed days over 15 years. Swings from 16 to 43 °C fit within 0.033 °C of its best, 1.472, but a swing of 7.2, the size of the next largest stations', costs 0.107. Its record does call for a large swing at equilibrium; how large is loose. It is a lake outlet, where a slow response is not surprising.
   - "A swing no river has" compares the wrong quantity. The 29.5 and 19.0 °C are swings of the equilibrium, not of the water. At those response rates the seasonal term moves the water by about 7.1 and 5.6 °C.
   - It matters because #401 asks its rule to keep "an unpinned fit" out of training. On this evidence a guard on record length or fit would not catch 08HA002. No number or verdict changes.
   - **Rule:** code-check.md "A proxy is not the property"

4. **[severity: fragile]** Issue #333's body, last "Outcome" bullet - "the gauges are mostly rivers, with hardly any spring-fed creeks" is still there. Round 1b noted that no report measures it, and the write-up was changed to say "None was checked for being spring-fed". The fix reached the file and not the issue. No number changes.
   - **Rule:** code-check.md "Documentation Staleness"

5. **[severity: fragile]** Issue #331's body - "Snowmelt date was not in the group: only 2 stations melt late with no glacier" holds at one threshold and names none. `planning/active/findings.md` counts 2 with half the snow gone on or after day 150, 9 at day 145, 21 at day 140 and 27 at day 135. Say "on or after 30 May". No number or verdict changes.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: fragile]** research/station_temperature_fill.md:237 - the RMSE bullet mixes the two averages again in its last sentence. It opens "averaged over stations", then says the report's tables average over station-years, then gives "the station's own fits improve by 0.11 to 0.12" with no basis. That is over station-years (0.110 and 0.116). Over stations, the bullet's own basis, it is 0.125 in the group and 0.156 outside. This is inside a round 1 fix. No verdict changes.
   - **Rule:** code-check.md "One fact derived twice"

## Checked, and holds

- **The sensitivity report's numbers.** Both parts remade as finding 1 gives them. The two stations are the two largest swings. Its RMSE differences over stations are 0.060, 0.066, -0.0149 and -0.0184, as I compute them from the cache. The river's shares are 0.2944, 0.4606 and 0.5758, read again from the live parts.
- **The write-up against the three reports.** The two tables, the intervals, the swing and intercept variances (11 %, none, 4 % against 33 %, and 29 % against 33 % without the two), the month counts (156 and 47), the correlations and the 75 % all agree.
- **The recovery sentence.** Standard errors 8.55 (blocked) at a 3 °C swing and 17.67 in the real scores. The outside gains are 11.1 and 10.8 at 3 °C, 26.5 and 25.0 at 6.
- **The planted column.** It lifts the intercept's held-out variance explained to 0.566 blocked (0.553 leak-free), as "0.33 to 0.57" says.
- **The traits rerun after f7e8f7dd.** Its cached arms and side table are identical to the run before it, and its report names the code as it stands (`5b2be8a3...`). The seasonal code md5 is `7bfa8fd2...`, as both seasonal reports say.
- **#325's 5.3** is that report's own line.
- **The new research section "Adding a trait"** and the backlog's rows 45 and 55 agree with the findings file and the issues' coverage counts.
- **Tests**: `test-publish_own.R` (72), `test-temp_seasonal_rule.R` (35) and `test-temp_trait_candidates_rule.R` (27) pass, none skipped. The two lib tests were read, not run.
- **Private text**: the added lines were searched for host names, home paths and addresses, and nothing was found outside the review files.

## Not checked

- The four long scripts and `scripts/temp_holdout_sensitivity.R` were not run end to end; its leak-free gains were not remade, only the blocked ones.
- The outside sources in the candidates' table (aquifer count, permeability archive, the two papers) were not read again.
