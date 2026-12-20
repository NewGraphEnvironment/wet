## Checklist read

code-check.md: the prose under "### A guard's scope, escape hatches, and remedies" and "### One fact derived twice", table rows skipped. Nothing else of the checklist read.

index, diff and changed files read from file (the index not searched beyond those two headings; the diff byte-identical to `git diff origin/main...HEAD` at e44c435b).

## Findings

No committed file has a defect. Both findings are in issue bodies.

- **[severity: fragile]** issue #351, "Outcome", second sentence — "the scores and verdicts do not depend on which segment they sit on" is false for the scores, and the same body says so below: three logger-pool statistics change in their second decimal (245.87 to 245.89, 250.44 to 250.46, 245.02 to 245.03 °C-days), and each gauge's own regression error moves by 0.1 to 2.5 °C-days. It is the claim on scores that round 3 had cut from NEWS and the research file, left in a third copy. Wording that holds: "no verdict depends on which segment they sit on".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** issue #361, "Proposed", second box — it lists "the station regulation table" among what a moved station stales. Nothing supports that. `scripts/station_regulation.R` never calls `wet_station_snap()`: it has its own query (`rg_sql_snap`) and its own picker (`rg_snap_pick()`, which takes the named stream first), and its table holds the non-HYDAT stations only. A change to `wet_station_snap()` moves no row of it. What it does leave is a copy that no longer matches: the registered rule describes its area leg as "`wet_station_snap()`'s own pick" (`scripts/station_regulation_rule.R:33-35`). The other two in the list, the stations file and fit and the temperature frame, do call it.
  - **Rule:** none

## The last commit's sentences

Sources: the flow read again from the published parts in this round (digest 7282f2f3…, the report's), all 12 month-0 values equal to `own_line_balance_flow.log`.

| sentence | verdict |
|---|---|
| NEWS: "The segments are filed against the station snap (#361)." | holds |
| research: "The flow published by default there (`pick`, routed PCIC) is not the river's" | holds at all three: `pick` is TRUE on `pcic_routed` at all six segments; 0.28 against 221, 0.99 against 8.93, 0.007 against 21.0 |
| research: "the water balance's is, within 1 % (#361)" | holds at all three: -0.06 %, -0.75 %, -0.06 %. The figures are in #361, which it cites |
| findings.md: "The flow published by default … 16.8" | holds, against the report |
| findings.md: "The script read the default rows alone." | holds: the filter is `q$pick %in% TRUE` |
| findings.md: the balance "is the river's at all three, since it reaches a segment through the same lookup polygon as the traits: 191.4 against 191.5, 6.04 against 6.08, 20.12 against 20.13" | holds: each snapped segment's lookup polygon carries the river's watershed code (fwapg); values as logged |
| progress.md: "one false claim, in two places … the water balance's is the river's. Corrected in #361 and #351 too" | holds: round 4's file, and both bodies name the source |
| progress.md: "Next: round 5 …" | a plan, no claim |

## Round 4's other 35 claims

`git diff 1da2e68b HEAD -- NEWS.md CLAUDE.md research scripts` changes two sentences, NEWS.md:3 and research/station_temperature_fill.md:116: round 4's claims 3 and 12, the two that failed. `CLAUDE.md`, `scripts/`, `tests/`, `data/checks/` and the other research files are unchanged, so the other 35 stand as walked.

## Issue #361, claim by claim

| claim | source | verdict |
|---|---|---|
| "a few gauges keep reading a side channel's or a connector's routed flow, which is the default source at the three measured here" | report, `source` and `pick` | holds |
| one candidate per stream, the closest upstream area kept | `wet_station_snap()`, `wet_snap_pick()` | holds |
| the polygon is the river's, the segment is not | fwapg, the three segments' codes and polygons | holds |
| the table: segments, edge types, 12 m, off the tree, 62, 14 and 19 m from the gauge, nine flows | report | holds |
| "the river's at all three, within 1 %" and its six values | flow log, read again | holds |
| "the defect reaches reads of routed flow and of the network, not reads of the balance or of the catchment traits" | flow log; report, traits and `on_tree` | holds at the three measured |
| cause 1: 1.005 and 0.998 lose to 0.996 and 0.999, the river nearer | report, candidates | holds |
| cause 2: 08KH006's nearest river segment has no lookup polygon | report: 702643420, no polygon | holds |
| 5 of 336 accepted calibration and 3 of 117 accepted test stations, the eight numbers | census run again from the stations file and fwapg: the same eight | holds |
| 08GE001 is on a side channel by name | census log: "WEST CHANNEL (OVERFLOW)" | holds |
| what a move stales | code | **one of three unsupported** (the second finding) |
| `own_line_pick()` gives the river's segment at all three, and nothing uses it to place a station | report; only its script and its test name it | holds |
| not placed in `planning/backlog.md` | searched for the number | holds |

## Places walked (22 of 22)

Every place that states anything about flow at the three gauges' segments. Rows 15 to 22 are outside the diff (issue bodies, then files this branch does not change).

| # | place | what it says | verdict |
|---|---|---|---|
| 1 | NEWS.md:3 | no flow claim now; points to #361 | holds |
| 2 | research/station_temperature_fill.md:116 | default not the river's, balance the river's within 1 % | holds |
| 3 | research/catchment_traits_segments.md, research/station_water_temperature.md (changed lines) | traits and the logger only, no flow | nothing to check |
| 4 | CLAUDE.md, the new clause | the segments, the picker and the scores, no flow | nothing to check |
| 5 | script header | no flow claim beyond needing the published parts | holds |
| 6 | script, the comment "published flow at both segments, beside the gauge's own" | the code under it keeps `pick` rows and carries their source to the table | holds |
| 7 | report, "Mean annual flow, m3/s: published at each segment …" | a source column beside each value, `pcic_routed` in all six | holds |
| 8 | the script's test | no flow | nothing to check |
| 9 | findings.md, "The segment is not." | both sources | holds |
| 10 | progress.md, round 4's entry | both sources | holds |
| 11 | task_plan.md | the `pick` flow to be read; "reads by segment (modelled flow …) get the wrong line" | working record, no number; the source is not named in the second |
| 12 | review-plan.md | 08KH006 and 08MH141 under 20 % of observed flow | working record; number holds (0.1 % and 15 %) |
| 13 | review-round3.md and earlier rounds | no flow number at these segments that differs from the report | working record |
| 14 | review-round4.md | the two-source table, from the locally loaded build of 2026-10-24 | working record; it names that build, so its balance values (192.03, 6.01, 17.56) differing from the live build's is stated |
| 15 | #351, "What is wrong is the segment itself" | no flow | holds |
| 16 | #351, the bullet on flow | default (routed PCIC) 0.28 against 221; balance within 1 % | holds |
| 17 | #353, batch 58: two side channels "carrying under a fifth of their segment's observed flow" | 0.28 of 240 and 0.99 of 6.6 | number holds, for the routed source it does not name; written before this branch |
| 18 | #353, decision 5 | the segment filed as #361, no flow | holds |
| 19 | #361, opening, table and balance paragraph | both sources | holds |
| 20 | planning/backlog.md:204 and the batch's text | as row 17, citing `research/water_balance_method.md` | as row 17; not in the diff |
| 21 | research/water_balance_method.md:250 | 08KH006 and 08MH141 among 7 gauges under 20 % of observed, in a comparison of routed with the balance | holds; not in the diff |
| 22 | data/checks/channel_temp_compare.txt:46, 56, 62 | PCIC's outlet is on another segment at all three | consistent; not in the diff |

The flow fact now holds in every copy.
