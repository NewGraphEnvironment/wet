## Checklist read

- index: the headings of `code-check.md`; `code-check.md`: the prose under "## Mechanisms" from "A guard that fails toward pass" into "A proxy is not the property" (each paragraph cut at 700 characters); the later mechanisms by heading and first sentence only. The language files by heading only: HEAD changes no code.

index, diff and changed files read from file

## Enumeration

52 rows: A, the 21 sentences HEAD wrote or changed; B, 7 facts and every other copy of each; C, 20 claims of the section, "Where things stand" and NEWS; D, 4 checks of scope. "Recount" is a script over the report's rows; "raw" is my own calculation from the 48 kept accumulations.

### A. Sentences HEAD changed

| # | claim | source | verdict |
|---|---|---|---|
| 1 | CLAUDE.md:29, a later run and period with a file missing reads "not built"; a missing 1981-2010 file stops it | `scenario_output.R`, the stop on `is_base`, and `tasks$built` | right |
| 2 | progress.md:111, the day count was dropped in review and why | round3b/round3 record; research section no longer holds it | right |
| 3 | progress.md:111, a cut file is ruled out by its size, which the build checks | `so_hold_sizes()`, called before the database is read | right |
| 4 | task_plan.md:53, `/code-check` came after the 1981-2010 accumulations; no fix touched `so_depths()` | commit 0a04cb27 adds `so_hold_sizes()` only to the lib; accumulations are 19:29 on, that commit 19:42 | right |
| 5 | task_plan.md:59, the two baseline reports differed in the lines the fetch moves; the identical pair is Phase 4's | progress.md:110, 112 | right |
| 6 | discharge_publish.md:75, the `pick` rule per period is undecided (#398); the Fraser's periods are built, unpublished | #398 item 7; the report | right |
| 7 | fwapg_mad_method.md:80, only the scenario scripts pace themselves | `install_paced_transport()` is called in `scenario_basis.R` and `scenario_output.R` and no other script | right |
| 8 | pcic_channel_scale.md:94, four of its six Fraser sites | pilot report, sites table: six rows; four compared | right |
| 9 | pcic_hydrology.md:9, the fetch runs of the two scripts; any other call unpaced | as 7 | right |
| 10 | pcic_hydrology.md:24, the other runs' files read to 2099-12-31; their 1945 start rests on the catalog | fetch log (every run's 2099 a 200); the table above it gives PNWNAmet's own span | right |
| 11 | pcic_hydrology.md:65, `scenario_output.R`'s fetch run does the same | `gridded_fetch()` through the same transport, lock, pause and agent | right |
| 12 | pcic_scenarios.md:57, four of its six Fraser sites, with the four flows | scenario_basis report, lines 102-105; pilot report | right |
| 13 | pcic_scenarios.md:78, four of its six sites, the other two not compared | report, four lines; `sites[match(...)]` | right |
| 14 | pcic_scenarios.md:91, August 2011-2040, 47 and 59 gauges | recount and raw: 47, 59 | right |
| 15 | pcic_scenarios.md:91, each percentage is of that month's own 1981-2010 flow | `so_change()` by month column | right |
| 16 | pcic_scenarios.md:95, more glacier-fed gauges fall than rise | recount, fall/rise: 8/3, 9/2, 8/3, 7/3 (one 0.0), 6/5, 7/4 | right |
| 17 | pcic_scenarios.md:95, median below zero in every case, 2 to 5 rise in each | recount: -2.0, -6.0, -2.5, -2.9, -1.4, -0.8 | right |
| 18 | pcic_scenarios.md:95, 08MA001 falls under every model in every case, the median by 10 to 28 % | six rows "all down"; -10.0 to -28.1 | right |
| 19 | `scenario_output.R`:19-20, holds the database to those first, and that the 720 files are there | the stop on `is_base`; `so_hold_inputs()`; both before the cluster | right |
| 20 | `scenario_output.R`:20-21, that they and PNWNAmet's 60 are rule 5's is checked by md5 after, before the report | `so_hold_files()` twice, both before `writeLines()` | right |
| 21 | the no-RUNOFF bullet removed from the limits | no reader left pointing at it | right |

### B. Other copies of each changed fact

| # | fact | copies found | verdict |
|---|---|---|---|
| 22 | the pilot has six Fraser sites, four compared | `scenario_output.R`:112, :181; task_plan.md:28, :56, :101; progress.md:107 | **old wording left (finding 2)** |
| 23 | who paces reads of `/data/` | CLAUDE.md:112, research/README.md:7, pcic_hydrology.md:9, :65, fwapg_mad_method.md:80 | right. `channel_scale_lib.R`:19 names one of the two scripts as an example, without "only": still true |
| 24 | the no-RUNOFF day counts | none outside the round-3 records | right |
| 25 | 45 and 56 gauges | none outside the round-3 records | right |
| 26 | Chilko River's range | one copy | right |
| 27 | "not built" for a run and period with a file missing | CLAUDE.md:29; task_plan.md:52 (says the 720 are refused, in its next sentence); `scenario_output.R`:15 | **header not corrected (finding 3)** |
| 28 | the four bodies' text on these facts (#382, #398, #399, fwapg#70) | none carries an old copy; #398 now says the segment step is run again | right |

### C. The section, "Where things stand" and NEWS, against the report

| # | claim | source | verdict |
|---|---|---|---|
| 29 | the 78 table cells | compared by script with the report's six rows | all equal |
| 30 | 644,710 polygons; 1,012,101 segments; 11,806 | report | right |
| 31 | 5,239; 12,248; 102 with no value | report; 1,012,101 - 1,011,999 | right |
| 32 | identity in June at every polygon; the join over SALR, twelve months; 1e-9 | report | right |
| 33 | tree, lookup and segment count are the published tables' | report; `so_hold_inputs()`, `so_basin_segments()` | right |
| 34 | 2070-2099, RCP 8.5: December to March up under all six at 71 or more | recount: 71, 72, 72, 72 | right |
| 35 | July down at 67, August at 64 | recount: 67, 64; raw August 64 | right |
| 36 | the year: 17 to 22 in three named cases, 7 or fewer in the other three | recount: 19, 22, 17; 5, 7, 2 | right |
| 37 | **the gap between lowest and highest model, a median of 14 to 31 points** | raw: 13.75, 15.20, 19.17, 16.87, 20.63, **30.47** | **wrong: 14 to 30 (finding 1)** |
| 38 | 2011-2040, the gap 14 and 17 | raw: 13.75, 16.87 | right |
| 39 | median segment +19.1 and +10.2; median gauge +11.5 and +6.0 | report | right |
| 40 | 2011-2040, +1.9 against +3.7, under 2 points | report | right |
| 41 | at RCP 8.5, 2070-2099: more than twice as much, December to April | +166, +177, +245, +330, +149 | right |
| 42 | less than half as much, July and August | -59, -56 | right |
| 43 | 11 gauges over 5 % glacier | recount | right |
| 44 | 631 million and 105 million rows | 631,487,376; 105,247,896 | right |
| 45 | 2070 in both of the last two periods | `so_periods` | right |
| 46 | rules 4 and 5 as "Where things stand" gives them (16 of 18; 14,577; 3.1 and 3.0 %) | the file's own tables below; scenario_basis report's figures as round 3 checked them | consistent |
| 47 | what #398 and #399 hold | the two bodies | right |
| 48 | NEWS: 11.5 % and 56 %, no function changed, not published | report; `git diff --stat -- R` empty | right |

### D. Scope

| # | claim | source | verdict |
|---|---|---|---|
| 49 | nothing under `R/` | `git diff origin/main...HEAD --stat` | right |
| 50 | under `scripts/`, three files only | same | right: `scenario_output.R`, `scenario_output_lib.R`, `discharge_publish_own.R` |
| 51 | `scenario_basis.R`, its lib and its report unchanged | same, by path: empty | right |
| 52 | HEAD changes no code | the diff of `scripts/scenario_output.R` is comment lines only | right |

## Findings

- **[severity: fragile]** research/pcic_scenarios.md:92 — "The gap between the lowest and highest model at a gauge has a median of 14 to 31 points" should read **14 to 30**. The largest case is RCP 8.5, 2070-2099: from the kept accumulations the median gap is 30.468 (08JA028, +35.281 less +4.813). The report's one-decimal cells give 30.5, and rounding that again gives 31. The other five medians are 13.75, 15.20, 16.87, 19.17 and 20.63, so 14 holds, and line 94's "14 and 17" holds. The report prints no median gap, so the sentence has no source line. This sentence is not one that was reworded before; round 3 passed it from the same one-decimal rows.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** scripts/scenario_output.R:112 — the comment "the pilot's four Fraser sites" keeps the wording round 3 corrected in `research/`: the pilot has six sites, all in the Fraser, and this build compares four. The progress message at :181 ("the pilot's four sites") says the same, as do planning/active/task_plan.md:28 ("its four Fraser sites"), :56 and :101 ("the pilot's four flows") and planning/active/progress.md:107. This is a defect inside a fix (the pilot's four-of-six sites): the copies outside `research/` were missed. No value is affected.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** scripts/scenario_output.R:14-16 — the header says, with the fetch switch unset, "a run and period whose files are not all cached is reported 'not built'". That holds for the three later periods only: a missing 1981-2010 file stops the script and no report is written. Round 3 corrected this sentence in CLAUDE.md and not in the header it was taken from, so it is a defect inside a fix (the "not built" clause). The header's next paragraph says the 720 files are needed, so the two paragraphs disagree. "A later run and period" is enough.
  - **Rule:** code-check.md "Documentation Staleness"
