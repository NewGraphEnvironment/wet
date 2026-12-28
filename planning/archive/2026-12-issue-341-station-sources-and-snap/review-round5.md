# Code review, round 5: what came after round 4's reading point (#341)

An enumeration of `git diff 1577c165 41637fe1`, less what merge 7420b5bc brought from `origin/main`. Read at 41637fe1. No test suite, site script or donor script was run, and the donor rerun in flight was left alone.

**No code defect and no wrong published number.** Four false statements, one of them in the article and one in NEWS.md.

## Checklist read

- code-check-python.md: in full (the diff has no Python).
- code-check.md: the prose of the 14 H3s under Mechanisms, table rows and evidence blocks skipped; the opening part (up to 2,500 characters) of "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading". 22 of 39 not read.
- code-check-r.md: the opening part of 7 sections ("`identical()` on two reader results tests the reader, not the file", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "Regenerated binaries churn git even when nothing changed", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Numeric routines that err at their edge, and `round()`", "A test from n random resamples cannot report a p below 1/n, so a 0 is not "< 0.001""). 132 of 139 not read.
- code-check-shell.md: the opening part of 2 sections ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question"). 76 of 78 not read (the diff has no shell script).
- code-check-spatial.md: the opening part of 2 sections ("FWA lookup area follows watershed codes, so side channels get the river's", "A name is not a key: `GNIS_NAME` matches features all over BC"). 101 of 103 not read.

index and diff read from file (the index in full; this round's part of the diff by path from git, the whole-branch diff file not read through)

## Findings

1. **[severity: bug]** vignettes/articles/flow-change-sparse-gauges.Rmd:675-676 — "One gauge near Naver Creek, on Corkscrew Creek, counts only toward the scores". It also counts toward Naver's 90 % ranges, which the article draws and tests against no change. `cov_run()` and `carry_run()` in scripts/departure_site.R pool every held-out gauge's residuals (`resid = unlist(lapply(hs, ...))`), and `interval_of()` adds draws from that pool to every borrowed year. 08JC017 is one of the 23 gauges scored on the migration mean in both Naver reports, on 13 years now, 3 of them the provincial station's, and those 13 residuals are in the pool of 1,123 (Bulkley windows) and 1,114 (Cottonwood). What is true, checked in the saved series: 08JC017 is in no filled-in or borrowed year at 08KE014, on either route, in any statistic. So a reader is told unapproved provincial days reach the scores alone, when they reach the published ranges too. Wording that holds: "counts only toward the scores and the ranges, which carry the error at held-out gauges". The sentence at research/chinook_sites.md:27 says only that no year of Naver's uses it, which holds.
   - Beside it: "near Naver Creek" is 118 km from Naver's mouth (measured from the map bundle's target point; the box gauges Naver's numbers rest on have a median of 74 km). "In Naver Creek's box" is what the reports say. Not a finding of its own.
   - **Inside an earlier fix:** no (b569c3d7).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

2. **[severity: bug]** NEWS.md:5 — "The day labels of provisional flows and water temperatures were checked against HYDAT at 267 gauges, and none is a day off; the help pages now name the basins that keep UTC-7". Only the flows were checked. scripts/station_day_stamps.R reads `Parameter=6` (daily discharge) and compares it with HYDAT's daily flow; the 267 of data/checks/station_day_stamps_20261228.txt are flow stations, and no script or report on the branch compares a water temperature day with anything. For water temperature the branch corrected one sentence of documentation (#317). And one help page names the basins, `wet_temp_daily()`'s; man/wet_station_daily.Rd names none. As written, a release note claims a validation of the temperature days that was not made. Wording that holds: "The day labels of provisional flows were checked against HYDAT at 267 gauges, and none is a day off (#319); `wet_temp_daily()`'s help now names the basins that keep UTC-7 (#317)".
   - **Inside an earlier fix:** no (e63d304e).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** research/station_snap.md:23 — 08EE002 is said to move at Maxan and Gosnell "in no reported number". The reruns show it does move one: the count of PCIC sub-basins read goes from 203 to 204 in Maxan's report and from 196 to 197 in both of Gosnell's. 08EE002 is the only gauge of the 29 that the same row gives those boxes, and it is in both saved series' box and covered lists. research/chinook_sites.md:3 and planning/active/progress.md say the count moved, so the two research files now disagree. No flow, score, change or range moves there. Wording that holds: "in one count, the PCIC sub-basins read". The same cell's "rerun in #341" is done.
   - **Inside an earlier fix:** the line was last edited in round 3's (1577c165), but the phrase is older than that edit and was true until b9a599df's reruns.
   - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: fragile]** planning/active/progress.md:124 — "08KH006's watershed is now the river's (31,082 against 31,006 km2)". Those are the counts of fundamental watershed polygons (the `polygons` column of data/checks/departure_site_snow_naver_bulk_20260717.txt, section 1). The areas are 11,620.9 against 11,570.7 km2, HYDAT 11,560. The unit makes the river nearly three times its size, and this file feeds the archive README and the pull request.
   - **Inside an earlier fix:** no (df6f6310).
   - **Rule:** none

## Set A

100 members. A member is a sentence, a table row or a bullet; the bytes each was read against are named. "Donor report" is data/checks/departure_donors_20260717_20261028.txt, "old" is `origin/main`'s copy.

### CLAUDE.md, above the marker (6)

| # | member | verdict |
|---|---|---|
| 1 | rule registered at a7455e45, Amendment 1 before any score under it, two gauges one record | holds: the rule file's log (a7455e45, then ee10de5c, 08aa950d, 17b73048), the donor report's line 5 |
| 2 | the script refuses any file but its `rule_commit`'s | holds: scripts/departure_donors.R:49-62; the file has md5 51cf1593 at 17b73048 and at HEAD, as the report prints |
| 3 | it gives the verdict under both versions | holds: donor report section 7 |
| 4 | +0.040 and +0.032 under Amendment 1; +0.028 and +0.013 as registered | holds: 0.0402, 0.0317, 0.0277, 0.0130 |
| 5 | so donor selection stays HYDAT-only | holds: section 3 and both lines of section 7 |
| 6 | scripts/temp_baseline_traits.R stops on any run until the refit | holds: its lines 119-129 stop on a changed accepted snap, and 08KH006 and 08MH141 are in the stations file and move |

### NEWS.md (8)

| # | member | verdict |
|---|---|---|
| 7 | a snap on a side channel or connector moves to the same river within 500 m and 2 % | holds: snap comparison report, checks 2 to 4 |
| 8 | 29 HYDAT gauges move, the Quesnel near Quesnel among them | holds: same report |
| 9 | `lake` is `NA` where refused | holds: "after: NA 402" and its last check |
| 10 | published flows and fitted stations wait for the refit | holds: no published tree and no stations file changed on the branch; research/station_snap.md:21 |
| 11 | Five Mile Creek missing 2 January 2021 to 25 April 2023, under both numbers | holds: R/wet_bcenv_daily.R's fault row and the join report |
| 12 | one gauge, 08MG022, 0 on every day | holds: day stamps report, "Records that are 0" |
| 13 | the day labels, 267 gauges, the help pages | **finding 2** |
| 14 | the departure scripts read two gauges as one record; Naver's ranges move by a few points, no conclusion changes | holds for the article: in the rows it draws (Bulkley windows, mean and min7, and the Cottonwood spawning mean) no range end moves by more than 3.0 points, and each keeps its side of 0. The +65 % to +43 % move is under the Cottonwood migration min7, which the article does not report |

### research/chinook_sites.md (57)

| # | member | verdict |
|---|---|---|
| 15 | Verified 2026-12-28: Naver's rows; the other sites' reports moved in one count | holds: five site reports differ in one line each, the sub-basin count, and their snow reports do not differ |
| 16 | "One gauge is read past HYDAT": 08JC017, after its last federal day, by 08JC0002, not approved | holds: both Naver reports' line 3 |
| 17 | scored held out; no filled-in or carried year of Naver's uses it | holds: the donors of all 8 statistic and window pairs on both routes in the saved Bulkley series, and every mention of 08JC017 in the Cottonwood report |
| 18 | 2 to 4 gauges per box uncovered | holds: Naver 54 of 58 and 52 of 54 |
| 19-20 | carried table, Naver BULK and COTR | hold: section 6 (0.58, 0.75, 0.47/0.70; 0.60, 0.79, 0.54/0.71) |
| 21-22 | score table, Naver BULK and COTR, 8 values each | hold: section 6 |
| 23 | migration mean clears 0.5 in every row; spawning mean below it only at Swift | holds: Naver 0.60 and 0.61 |
| 24 | min7 below 0.5 in 4 of the 8 Bulkley site-windows, 7 on section 3's pool | holds: 0.41, 0.32, 0.41, 0.39; Naver's section 3 values 0.27 and 0.45 are still both below |
| 25 | the change intervals carry held-out residuals | holds: `interval_of()` (this is what finding 1 contradicts) |
| 26 | the race at Naver, 0.63/0.63 and 0.55/0.58 | holds: no line of section 2 changed |
| 27-28 | shipped change table, Naver BULK and COTR | hold: rounded from the bundle's unrounded values, as −59.54 to −60 and +42.55 to +43 |
| 29-30 | filled-in table, Naver BULK and COTR | hold: −42.46 is −42 (the old −43 was a rounding slip; the value did not move) |
| 31 | spawning mean: order, ranges, own windows, filled in | holds |
| 32 | migration mean: 5 to 30 %, Naver −0 and +2 %, range below 0 only at Maxan | holds |
| 33 | spawning min7: falls at three, clearly at two, holds at Swift | holds: Naver −53 to +6 |
| 34 | migration min7: clearly falls only at Gosnell MORR, clearly rises only at Swift BULK filled in | holds over all 14 table rows |
| 35 | intervals covered 0.904 to 1.000, `covariance_pick` 0.92 or more | holds: the bundle's 72 rows; 0.920 is section 5's inverse-distance value at COTR |
| 36 | every change range qualifies at 0.87 | holds: the bundle's minimum is 0.904 |
| 37 | the OLS band's coverage, 83-85 % | holds: 85.0, 82.7, 85.3 |
| 38 | 1951-1980 has 20 to 30 years with the exceptions named | holds: Naver's 16 `covariance_pick` counts; only 18 is under 20, the maximum under COTR is now 28 |
| 39 | 2016-2025 has 9 or 10 | holds |
| 40 | Naver's filled-in years since 1999 | holds: the per-year extension rows did not change |
| 41 | stations beyond HYDAT add no donor | holds: 08JC017 was a donor-pool gauge before |
| 42-45 | snow bullets: R² 0.53 and 0.04 at Naver; SWE 243 to 223; 0.25-0.62 at eight gauges; the gauge rule | hold: section 6 of the snow reports, 08KE014's rows unchanged, 08KH006 0.55, 0.54, 0.37 and 0.33 |
| 46 | Amendment 1's text and date | holds: the rule file's lines 163 to 189 |
| 47 | "As seen before registration": 75, 71, 185, 179, 36, 33, box counts | holds as a dated record; the report now names one count that differs, 183 window-years, for the days left out |
| 48 | +0.040, 44 gauges, 14 and 30; +0.032, 46, 14 better | holds: section 2 |
| 49 | both 90 % intervals above zero | holds: 0.0089 and 0.0064 |
| 50 | every other scored statistic positive but migration cov_day, −0.08 and −0.09, spanning zero | holds: the other 8 scored lines; the 4 reported `max` lines are positive too |
| 51 | as registered, +0.028 (50) and +0.013 (53) | holds: section 7 |
| 52 | first run +0.032 and +0.015 on the same numbers of gauges | holds: old, section 2 |
| 53 | the days left out move only 08NH0001's gauges, 7 and 8, 6 or 7 years to 4 or 5 | holds: old section 6 against new section 7, 103 rows each; exactly 15 differ |
| 54 | regulation statuses and snaps move no gauge's score on the migration mean | holds by the same comparison, at the printed precision |
| 55 | the joined records take those gauges out and bring 08JC017 in, on 3 years | holds: sections 6 and 7 |
| 56 | over the 43 and 45 both score, +0.037 and +0.026 in both | holds: 0.0372 and 0.0262. Nine gauges' own scores move in each pool, 08JE004 most (−0.224 to −0.313), and the text does not say otherwise |
| 57 | NSE 0.83 to 0.76; signed error −0.012 to −0.021 | holds: section 4 |
| 58 | 3 to 8 fit years, slopes −3.55 to 6.76 | holds: the 31 station lines |
| 59 | at least 5 fit years, +0.008 (16) | holds |
| 60 | no unchecked day, +0.079 (24), so it does not reduce the loss | holds |
| 61 | k = 3 +0.066, k = 8 +0.015, HYDAT-site exclusion +0.042; none would ship | holds |
| 62 | 179 of 218 gauge-years; always among those without | holds |
| 63 | +0.001 in the years no station has a value | holds: 0.0014 |
| 64 | 191 of 392; 67 on the migration mean | holds |
| 65 | 24 stations: 10, 6, 3, 3, 2 | holds, counted from the list |
| 66 | 29 of the 31 eligible start in 2010 or later; 1AHA040's are 1999-2002 | holds: 61004 (2008) is the other |
| 67 | Maxan's and Gosnell's two stations hold 2 years each; Swift none | holds: station registry and research/station_sources.md:71-72 |
| 68 | Naver's three stations with 3 window-years; a fourth is now 08JC017's | holds: 08JC0001, 0005, 0006; 08JC0003 is regulated |
| 69 | the most any holds is 8 fit years | holds: 08NM0004 |
| 70 | two of the stations tested in November are now the gauges' own years | holds |
| 71 | the test found no fault in the stations' day status | holds as said of the donor test; Five Mile Creek's fault was found by another script and is reported apart |

### research/station_snap.md (4)

| # | member | verdict |
|---|---|---|
| 72 | a migrated database changes 08KD006 and nothing else beyond the snap's own moves | holds |
| 73 | the before run reproduced all 489 stations | holds as a dated record (past tense now) |
| 74 | 08KD006's row beside the seven rows and 36 `lake` values | holds: agrees with line 21 and round 4's measurement |
| 75 | line 23's 08EE002, "in no reported number" (a copy of a fact the reruns changed) | **finding 3** |

### The article (4)

| # | member | verdict |
|---|---|---|
| 76 | one gauge, on Corkscrew Creek, counts only toward the scores | **finding 1** |
| 77 | continued past its federal record by the province's station there | holds: the reports' line 3 |
| 78 | under the Open Government Licence – British Columbia | holds: research/station_sources.md's terms for the provincial files |
| 79 | "The flows in this article are from HYDAT release ..." before it | holds with the sentence that follows |

### Script headers and the two amendments (4)

| # | member | verdict |
|---|---|---|
| 80 | scripts/departure_donors_rule.R:183-185, the owner admits Five Mile Creek only because its days are left out; the join's own rule joins with them in | holds: the join years report, lines 153-154, JOINED both ways |
| 81 | scripts/departure_site.R:239-242, the same | holds |
| 82 | scripts/departure_donors.R:48, `# Amendment 1` at 17b73048 | holds |
| 83 | the amendments' other sentences, unchanged since round 4 | hold: 75 to 73, 50 and 53, 08JC017's 10 baseline years, re-read against the new reports |

### Copies elsewhere (8)

| # | member | verdict |
|---|---|---|
| 84 | research/station_sources.md:75 and :133, on an estimated baseline the natural stations made carried departures worse | holds |
| 85 | :75, the provincial stations add no donor at the four sites | holds |
| 86 | :73, Naver's box list | holds |
| 87 | :189, both scripts read the joined record since #316 | holds |
| 88 | :208, 75 natural (52, 23) | holds: that is the regulation table's count, not the donor test's 73 |
| 89 | research/README.md:13 | holds |
| 90 | the older NEWS.md entries with the November numbers | hold as dated records |
| 91 | README.md, research/station_flow_departure.md, the other vignettes | no copy of a Naver or donor-test number found |

### planning/active, lines added since 1577c165 (9)

| # | member | verdict |
|---|---|---|
| 92 | round 4's count: 4 false statements, where they lay | holds |
| 93 | the logger baseline moved three lines | holds for the lines; "every score `identical()`" was not re-run |
| 94 | seven site and snow runs, one count at three sites | holds |
| 95 | Naver's Cottonwood migration min7, +65 % to +43 % | holds |
| 96 | 08KH006's watershed, "31,082 against 31,006 km2" | **finding 4** |
| 97 | the article's text is word for word the same but one sentence | not finished: the page was not rendered. Every number its prose prints for Naver rounds as before in the two bundles |
| 98 | the donor test's attribution | holds, as 51 to 56 |
| 99 | test, check and lint counts | not re-run, as instructed |
| 100 | task_plan.md's ticked boxes | hold where a commit or report shows the work (the runs, the attribution, the bundle, the source sentence); the test-suite box rests on 99 |

Private text in the lines added since 1577c165 to planning/active, NEWS.md, research, CLAUDE.md, scripts and the article: none found, searched for home paths, host labels and names, network addresses, ports and credentials.

## Set B

13 members, all explained.

| # | file | change and cause |
|---|---|---|
| 1 | departure_donors_20260717_20261028.txt | the two rule versions and the days left out. Days returned reconcile exactly: 69,619 less 64,709 is 4,910, which is 828 left out, 1,372 now 08JC017's and 2,710 now 08NJ168's. Window-years: 185, 183 (days left out), 174 (3 and 6 joined) |
| 2-3 | departure_site_naver_bulk, _cotr | 08JC017 on 13 years, out of the short-record set; 08KH006 on its river, so covered donors, PCIC scores and ranges move; sub-basins 185 to 189 |
| 4-5 | departure_site_snow_naver_bulk, _cotr | 08KH006's watershed only; 73 year rows each differ in its three columns alone; the target's rows unchanged; the gain line follows the site report |
| 6-7 | departure_site_swift_bulk, _ufra | one count, 87 to 88 (08NB006) |
| 8 | departure_site_maxan_bulk | one count, 203 to 204 (08EE002) |
| 9-10 | departure_site_gosnell_bulk, _morr | one count, 196 to 197 (08EE002) |
| 11 | temp_baseline_loggers.txt | code md5, key and inputs md5 only, from the two readers' edits |
| 12 | chinook_sites_values.rds | only Naver rows differ, in `change`, `scores`, `snow`, `snow_change`, `score_settings`, `carry` and `gauges`; the rest is provenance. Its recorded md5s equal every tracked report and both scripts. `years` is identical |
| 13 | chinook_sites_map.rds | one gauge, 08KH001 out and 08KH006 in as a Naver borrowed gauge, as the reports' donor lists have it |

## Set C

2 members.

| # | guard or code | verdict |
|---|---|---|
| 1 | scripts/departure_donors.R:48, `rule_commit` moved to 17b73048 | holds: the file at that commit and at HEAD are the same bytes, and both amendments' commits precede the report's |
| 2 | the rest of `scripts/`, `R/`, `tests/` and `data-raw/` | nothing else: the other two script changes are comment lines, and no file under `R/`, `tests/` or `data-raw/` changed |

## Sizes

Set A 100, Set B 13, Set C 2. Not finished: A97 (the rendered article), A99 and the score half of A93 (not re-run). Findings: 4, one of them (3) on a line an earlier round's fix last edited, none introduced by an earlier round's fix.
