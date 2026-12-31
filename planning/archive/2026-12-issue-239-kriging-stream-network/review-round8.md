# Review round 8: round 7's fixes (#239)

## Checklist read

- index: the code-check.md headings; the other files' headings as the project instructions carry them.
- code-check.md, prose without table rows: "A guard's scope, escape hatches, and remedies", "A proxy is not the property", "Documentation Staleness".
- code-check-r.md, code-check-shell.md, code-check-python.md, code-check-spatial.md: not opened; the diff is prose only.
- index, diff and changed files read from file

## Enumeration: 51 statements

T true, F false or unsupported (finding number).

### CLAUDE.md, NEWS.md, research/README.md (10)

| line | statement | verdict |
|---|---|---|
| CLAUDE 101 | the stored baseline's GSDD again "before any verdict" | T, the script's header and order |
| CLAUDE 163 | area tables; `blk_paths` for the channel-scale pilot; the pilot's SSN tables, checked against where they exist (3) | T: every `fwapg.` table named in `scripts/` and `R/` is one of these |
| NEWS 3 | "In a drainage with no temperature station, stations elsewhere on the stream network add little to what the catchment says" | T, for a sub-sub-drainage, which is what is held out |
| NEWS 3 | 209 held out in turn; "the ones near each hidden with it" (2) | T: 99 of the 112 stations with one within 43 km lose every such one |
| NEWS 3 | 290 against 294; 297 against 298 (2) | T |
| README 17 | "in place, or filed and by which issue" | T of the table's rows; the file's own legend differs (2) |

### research/station_temperature_fill.md (19)

| line | statement | verdict |
|---|---|---|
| 162 | "before any station's own parameters were predicted with a network part" | T, as the rule's header |
| 164 | "Very little, where the stations close by are hidden too" | T |
| 168 | 7.1 and 4.1, the unsupported sentence gone | T |
| 170 | intercept and slope vary along the stream | T: 0.530 and 0.521, above truth C's upper quartiles 0.354 and 0.346, and like truth B's medians |
| 170 | the response rate may not | T |
| 170 | 53 %, 52 %; 46 and 31 km (2) | T: 46.494 and 30.664 km in the scores cache |
| 170 | 20 % is about what a fit gives with no network part, median 24 % | T: truth C, blocked, 0.068 / 0.24 / 0.572 |
| 172 | the holdout hides the near stations; median 30 km; 112 within 43 km (3) | T: 30.1; 112 (of the 185, and the median is of those) |
| 172 | a fold holds a sub-sub-drainage, so it takes most of those out together | T: `wet_cv_folds()`, one fold per sub-sub-drainage; 104 of the 112 pairs within 43 km share a fold |
| 174-178 | table: 185 / 30 / 112; 137 / 109 / 13; 134 / 125 / 7 (3 rows) | T, run again: 30.1, 109.4, 124.8 km |
| 180 | the source named | T of the findings file; the path exists only once the plan is archived (see "To watch") |
| 180 | what the network adds in a drainage with no station, and not what a station a few kilometres away would | T, follows from the table |
| 200-201 | both pools hide the close ones; the logger sites are a second pool outside the gauge network (2) | T |

### research/station_water_temperature.md (3)

| line | statement | verdict |
|---|---|---|
| 106 | the network model's file and issue; the kriging is scored (2) | T |
| 106 | "adds little" | F as a general statement (1) |

### Issue 411 (19)

| part | statement | verdict |
|---|---|---|
| lead | 1 to 4 degC-days at the gauges; known at the gauges only (2) | T |
| Problem | 289.8 / 296.9; 4.1 / 1.1; each interval includes zero; 28 sites that never train; the kriging not scored there; two basins, mostly order 5 and over (22 of 28), none on order 1 or 2 (6) | T |
| Approach | predicted from the gauges alone as #253 did; the network built again with the sites on it; the logger rule fixes inputs and candidates, so an amendment first (3) | T, `scripts/temp_kriging_network.R`, `scripts/temp_baseline_loggers_rule.R` |
| What it will not say | near stations hidden, 13 of 209 against 112; 17 of the 28; so neither tests a close neighbour (3) | T |
| Question | a pool that keeps the neighbours would measure one; it needs its own rule (2) | T |
| Scope, acceptance, split line (3) | | T, consistent with the question |

### Section "Kriging on the stream network", read top to bottom

No two of its sentences contradict each other now. "A small gain here is what a real network would give" sits with the new table: both are about this holdout.

### Private references

None in the added lines or the issue body (searched: home and scratch paths, host names, ports, tunnels, logins, private repository names).

## Round 7's nine findings

| finding | state |
|---|---|
| 1 | closed at the two places it named (`station_temperature_fill.md`, `NEWS.md`); the same fact stands uncorrected in three others, finding 1 below |
| 2 | closed: each median has its count of stations and the source is named |
| 3 | closed: sentence deleted |
| 4 | closed |
| 5 | closed, in the issue and in the section |
| 6 | closed at both lines it named; a third copy, finding 2 below |
| 7 | closed |
| 8 | closed |
| 9 | closed |

## Findings

1. **[severity: fragile]** research/temperature_network_model.md:70, research/station_water_temperature.md:106, research/station_temperature_fill.md:336 — the correction of round 7's finding 1 did not reach the other copies of the fact.
   - Line 70 says "The whole-station holdout measures what neighbours are worth where they exist". The section now says the opposite: the holdout hides the near ones (99 of the 112 stations with one within 43 km lose all of them), and its scores do not say what a close station would add. The sentence is older than the branch, but the branch edited this file and found it untrue. It is the one place that tells modellers what the holdout can test.
   - Line 106, new in this commit, says kriging on the network "adds little" with no condition, which is the general statement `NEWS.md` was just narrowed from. Line 336 ("kriging the three parameters adds little") does the same.
   - Fix: line 70, "measures what stations outside the held-out sub-sub-drainage are worth; the near ones are hidden with it"; lines 106 and 336, add "with the near stations hidden too".
   - **Rule:** code-check.md "Documentation Staleness"

2. **[severity: fragile]** research/temperature_network_model.md:11 — the legend above the table still defines a state no row has: "*Being built* names the issue that builds it." No row of the table reads "being built" any more, and `research/README.md`:17 was reworded in this commit to say so, so the index and the file now list different states. Fix: delete that sentence from the legend.
   - **Rule:** code-check.md "Documentation Staleness"

No wrong number was found, and no new false statement in the section or in the issue body.

## To watch, not findings

- station_temperature_fill.md:180 cites `planning/archive/2026-12-issue-239-*/findings.md`, which does not exist until the plan is archived. If that happens in January the directory's month will differ and the path must follow it.
- station_water_temperature.md:107, older than this branch: under "Not yet done" it still lists #219 and #253, whose reports are both in `data/checks/`.
