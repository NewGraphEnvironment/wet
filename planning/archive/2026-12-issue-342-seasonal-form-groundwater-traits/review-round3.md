# Review round 3: every claim, walked (documents, issues, planning records)

## Checklist read

- code-check-python.md: in full (the diff holds no Python).
- code-check.md, by heading: the prose of the H3 sections under "Mechanisms", table rows skipped, except "Zero-length, empty, and unset", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" and the end of "A wrapper's exit is not the work" (index line only); and "Documentation Staleness". The other headings: index line only.
- code-check-r.md, by heading: "A test from n random resamples...", "Numeric routines that err at their edge...", "Rscript reads a script as it runs...". 3 read of 139; the rest: index line only.
- code-check-spatial.md, by heading: "FWA lookup area follows watershed codes...", "A relation between FWA watershed codes is not a place". 2 read of 103; the rest: index line only.
- code-check-shell.md: index line only (the part walked holds no shell).
- index, diff and changed files read from file. The scripts and rules were read in the tree, not in the `changed` copy.

## The set walked

551 rows of claims.tsv: 269 from CLAUDE.md, NEWS.md, the research files, planning/backlog.md, #331, #332, #333 and #401 (bodies fetched live, the same as the set's text), and 282 from planning/active/findings.md and progress.md.

| verdict | documents and issues (269) | findings.md and progress.md (282) |
|---|---|---|
| true | 196 | 100 |
| short: says more than its source | 11 | 4 |
| false | 4 | 2 |
| unchecked: source not reachable, or a record of the day | 2 | 12 |
| not a claim (heading, label, table rule, proposal) | 56 | 30 |
| skipped (plan or resume text, states no result) | 0 | 134 |

Rows of one kind were judged together where one source settles them (a table's rows against one report's table).

## Findings

No finding changes a verdict of either rule or a number in a report. Findings 1 to 4 matter most: each is a false or overstated sentence in public text.

1. **[severity: bug]** research/station_temperature_fill.md:265 (row 94) - "A weaker trait would not pass." False. The planted column with 1.2 times the noise explains 0.51 of the intercept's variance held out, not 0.57, and still gains 11.9 °C-days in the blocked pool, over the margin of 10. (My probe: `scripts/temp_trait_candidates_lib.R`'s functions, all 209 stations. The leak-free pool was not run; there the original plant gains more than in the blocked one, 15.2 against 14.0.)
   - Right wording: "A much weaker trait would not pass", or drop the sentence: "The test sees only a large effect" says it.
   - The registered rule's header says "a weaker trait will not pass" too. It is held to its commit, so leave it.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** The gain outside the glacier group "rests on two stations' fits": research/station_temperature_fill.md:236 (row 50), CLAUDE.md:91 (row 11), #331 (row 1020), #401 (row 1209), planning/active/progress.md:11 (row 317). Inside a round 1 and a round 2 fix. With the two out of both forms' training, 9.3 of 15.9 (blocked) and 9.0 of 15.6 (leak-free) remain, so 42 % goes, not the gain.
   - #401's "most of the gain first seen rests on two stations' fits" is false by its own table's first column; over half goes only when the two leave the seasonal form's training alone (7.3 and 6.7). At the 96 natural stations most does go (10.8 to 3.3).
   - progress.md's "15.9 to 7.3 without them" does not name that arrangement.
   - What both arrangements support: the gain is over the margin only with the two stations in the training. Right wording: "The gain outside the group passes the margin only with two stations' fits in the training"; #401: "without two stations' fits in the training the gain is under the margin (below)"; progress.md: "15.9 to 9.3 without them, or 7.3 with them out of the seasonal form's training alone".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** #331's Problem section (rows 1032, 1033) - the discharge form `a2s_8` at 127.6 °C-days at glacier stations and 122.6 at those without. `data/checks/temp_flow_20260717.txt` says 128.4 and 121.9. The issue's figures are from that report's first run (023bafea), replaced at 2a816cd9; the research file already has 128.4. The text predates this branch, but this move closes the issue.
   - Right wording: 128.4 and 121.9. "Most of the gain needs no flow" still holds (9.2 of 16.5).
   - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: bug]** #401, Proposed solution (row 1238) - "The scripts take it as they stand". They do not. `scripts/temp_seasonal_lib.R` loads the registered rule, where only the glacier group can adopt; `ts_predict()` trains on every station, with no way to leave out or damp an extreme fit, which the same list asks for; and `scripts/temp_seasonal.R` reads the frame's truth years, which end in 2025.
   - Right wording: "`scripts/temp_seasonal_lib.R` holds the five-part parameters, their prediction and the scoring, to reuse; the test needs its own rule, its own run script and the new seasons' truth."
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** #401, "What to be careful of" (row 1234) - "a swing planted at glacier stations alone gained 11 to 26 °C-days outside them" leaves out the 1.5 °C swing, where the gain outside was 5.8 and 5.4 (`data/checks/temp_seasonal_recover.txt`). The research file names its swings and is right.
   - Right wording: "gained 11 °C-days outside them at a 3 °C swing and 25 to 26 at 6".
   - **Rule:** code-check.md "One fact derived twice"

6. **[severity: fragile]** research/station_temperature_fill.md:261 (row 87) - "What is left after them carries no signal here." The report shows no gain over the 188 stations (−0.9, interval −8 to 7). The next bullet gives a gain of 7.5 at the natural gauges, and :265 says the test sees only a large effect, so "no signal" is more than was measured.
   - Right wording: "What is left after them does not lower the error over the 188 gauges."
   - **Rule:** code-check.md "A proxy is not the property"

7. **[severity: fragile]** research/station_temperature_fill.md:236 (row 55) - "because #325 had already settled them on each gauge's own fits". #325 gave one verdict on 133 gauges together, 70 of them with glacier upstream, not on these 157 stations.
   - Right wording: "because #325 had already settled the reach model's form, on 133 gauges taken together and their own fits".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

8. **[severity: fragile]** NEWS.md:3 (row 29) - "Two ways ... were tested at 209 gauges held out in turn". Only the seasonal form was; the baseflow index was tested at 188 and the low-flow share at 207.
   - Right wording: "were tested at up to 209 gauges held out in turn".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

9. **[severity: fragile]** #331's opening (row 1011), copied in planning/active/findings.md:5 (row 156) and #342's opening - "glacier-fed reaches keep the air-only form, which misses them by about 145 °C-days ... against about 116 elsewhere". Those are gauges on their own fits. With parameters predicted from traits, as at a reach, this branch's report has it the other way round: 245 in the glacier group and 310 outside.
   - Right wording: "at gauges, on their own fits, it misses by about 145 °C-days where a glacier lies upstream and about 116 where none does".
   - **Rule:** code-check.md "A proxy is not the property"

10. **[severity: fragile]** planning/backlog.md:1393 - batch 55's gate line still reads "which floodplain layer, and whether it covers every watershed group the frame holds; each trait's rule". The order row, the heading and the section above it dropped the floodplain trait, and so did #342's own gate line. The line is not in claims.tsv, because the branch did not touch it.
    - Right wording: "Gate: the groundwater measure, picked once each candidate is read; the rule registered before any score; a trait that passes enters ...".
    - **Rule:** code-check.md "Documentation Staleness"

11. **[severity: fragile]** #333's outcome table (row 1075) - "the lowest month's share of the annual flow". The measure is the lowest monthly mean flow over the annual mean flow (`ttc_low_share()`), which is about 12 times a month's share.
    - Right wording: "the lowest monthly mean flow over the annual mean, routed PCIC as published".
    - **Rule:** none

12. **[severity: fragile]** #401 (row 1230) - "One extreme fit bends every prediction". 8 stations never train on 08HA002 and 3 never on 08MH149 (their folds). The body's own earlier line says "nearly every other station".
    - Right wording: "bends nearly every prediction".
    - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

13. **[severity: fragile]** Planning records, archived with the move:
    - progress.md:11 (row 316, false): "Round 1: nine findings". The two files hold five each: ten.
    - findings.md:114 (row 279, false): the trial's regression "trained on under 28 stations". The cut has 29 stations and training sets of 26 to 28 (blocked) and 24 to 28 (leak-free). Write "at most 28".
    - findings.md:65 (row 222, short): "Late melt and glaciers pick nearly the same stations at the late thresholds". 48 of the 50 stations at day 150 or later have some glacier, but 96 stations do. Write "nearly every late-melting station has some glacier upstream".
    - findings.md:124 (row 294, short): "each pass starting at the measured flow". In hydroEvents' `baseflowB()` only the first does; each later one starts at what the pass before left. The branch's filter does the same, so no value changes. The registered rule has the same phrase and stays.
    - **Rule:** code-check.md "Documentation Staleness"

## Copies of one fact

- Agree in every copy walked, except as above: the gains (5.2 / 4.6, 15.9 / 15.6, −0.9, 0.8) and their intervals; the two-station figures in both arrangements; the swings; the RMSE differences; the floodplain counts (23 of 246 groups, 40 of 209 stations, 132 station-years, 14 folds, 163 groups touched, 11 more to reach 100); the coverage counts (188, 196, 207); the rule commits.
- Disagree: finding 3 (#331 against the report and the write-up), 5 (#401 against the write-up), 10 (backlog.md against itself and #342).

## Made again

- From the frame: every row of the group table, the melt-date counts, the two correlations, the regulation, lake and sub-drainage counts.
- From the cached scores: both sets' gains, the RMSE differences over stations, the standard errors 8.547 and 17.67, and the recovery's gains outside the group.
- From HYDAT 20260717: 196, 194 and 188 stations, the median of 50 years, and the five days below 0.
- From the Freshwater Atlas: the floodplain coverage, and the 11 groups in order (ties at seven of the steps, which the text does not mention).
- The two rule files equal their registering commits by md5. The two traits runs' caches are identical. No file in `tb_code_files`, `tf_code_files` or `tbl_code_files` is changed.

## Outside sources

- Checked, one public read each: the aquifer count (1,166, the province's WFS; that host serves no robots.txt); hydroEvents 0.13.0's version and `baseflowB()` (CRAN); Ladson et al.'s title, volume and pages (Crossref); GLHYMPS 2.0's title and global, two-layer extent (DataCite); the floodplain collection's README. From copies already on this machine: the 2024 paper's second page (0.925, three passes) and both quotes from Toffolon and Piccolroaz (2015).
- Not checked: GLHYMPS's licence and zip size (its host disallows the metadata API and DataCite carries neither); the aquifer layer's licence, the word "developed" and what its polygons are drawn from (the catalogue page needs JavaScript and its API is disallowed); that Ladson et al. has no open copy.

## Not checked

- The four long scripts and `scripts/temp_holdout_sensitivity.R` were not run. What each stamp covers was not tabulated again in this round, which walks claims.
- The rows marked unchecked in findings.md also include timings and timeouts of the day, and what the planning session did not do.
- For the half that walks the scripts: `data/checks/temp_holdout_sensitivity.txt` says "both published arms predicted and scored again". In part 2 that is the nine-trait arm alone; the low-flow share's eight-trait arm is read from the cache.
