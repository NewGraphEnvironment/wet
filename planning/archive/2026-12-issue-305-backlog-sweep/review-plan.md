# Plan review for #305 (backlog sweep 2026-12-07), 2026-12-07

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan, the draft lines, the issues and the in-flight branches. Each finding was probed before it was folded or declined.

## Findings

- **B1 (Blocker), folded.** The public-text scan read batch 48's report path, two words and a year, as a project name, in findings.md and task_plan.md; the current backlog file scans clean. Reproduced. The report is now named in words ("its check report under the checks folder"), as batch 41 names its reports; findings.md and the draft scan clean.
- **G1 (Gap), folded.** Move 35's PR #304 edits `CLAUDE.md`, a new `scripts/discharge_network_join.R`, its check report and its archive, none in batch 42's Touches. Reproduced from the PR's file list. Batch 42's Touches gain them (the report in words), as the 2026-12-04 pass did for move 33.
- **G2 (Gap), folded.** Move 39's branch adds `scripts/air_point_compare.R`, its lib and test; its plan's last phase edits `CLAUDE.md` and `research/catchment_traits_segments.md` and archives. Reproduced. Batch 41's Touches gain them; moves 33, 34, 37, 38, 40, 41 and 42 wait on 39 and moves 34, 37, 38, 40, 41 and 42 on 35 where they clash; the in-flight pairs among 35, 36 and 39 stay unordered and are named in the report. `NEWS.md` (move 39 and move 33's PR) is left out: every merge edits it.
- **S1 (Scope), folded.** Batch 47 now names #301's uncounted classes, that some READMEs hold them, and asks at its gate whether later archives are in scope; renamed "the rest of the archived planning text".
- **G3 (Gap), folded.** Batch 48's Touches gain `scripts/air_point_compare_lib.R` and its test, and its gate asks standalone or built on that lib.
- **A1 (Assumption), folded.** #113 and #215 name `research/station_water_temperature.md` (duckdb note, logger rows). Reproduced. The text says so, and the research issue leaves those sections to them.
- **A2 (Assumption), folded.** Move 39's sentence is in its unticked last phase, not yet in `CLAUDE.md`; the text now says "where move 39's last phase puts it".
- **A3 (Assumption), folded.** A file flagged by words is consolidated, not only re-verified; the research issue is titled consolidate and re-verify.
- **G4 (Gap), folded.** The research issue's Done-when covers "Junk readings" and "Not yet done", and names `scripts/temp_coverage.R` and `scripts/temp_day_boundary.R` and their reports (all four exist).
- **O1 (Ordering), folded.** A no at move 41's gate now closes #301 and ticks the move with #301's address, so move 42 never waits on a move that cannot tick.
- **Acceptance (ranked item 1; Order table in the plan), folded.** Item 1 now says every move not started that edits `CLAUDE.md` waits on move 36; the plan's Order table is replaced by a pointer to the draft, so the owner reads the build's wording.
- **G5, G6, G7, folded** into the build phases: the steps if #301 is closed; the research issue's number (or "not filed") into the `**Verified:**` paragraph; the research body scanned beside the umbrellas.
- **Placed count clause, folded**: #244, #258 and #265 named as ticked batch 33's members placed by batch 46.
- **Item 7, folded** into Phase 3: the archive README names checks by what they do. Checked: no host, private repository or local path in either plan file.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
research/station_water_temperature.md
scripts/segment_traits_lib.R
CLAUDE.md
