## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, table rows and evidence blocks skipped). No "Rules that stand alone" heading names a tool or shape this diff uses beyond "Documentation Staleness", whose index line I read; the rest not read.
- code-check-shell.md: `gh` CLI (the branch's issue edits and comments); the other headings not read, since the diff holds no shell code.
- code-check-r.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (Markdown planning text and issue bodies only); none read.

index, diff and changed files read from file.

Measured for this round (2026-12-16 UTC): `backlog_moves.sh lanes`, `list`, `next`, `prwaits`, `unplaced` (339, 337, 338, 340, 329) and `tick` of #341 and #342 on a scratch copy, all read only. Lanes: no `UNKNOWN`, 14 clashes involving move 44 or 45 (7 with 44, 7 more with 45), which matches task_plan's new "16 at the report, 14 at the build" (the report's 16 included 33-44 and 33-45). `unplaced` reads #339 as unplaced, so the `**Verified:**` mention is provenance. #339 is open, filed 2026-12-15T20:56Z, and its fix sits in `wet_provisional_daily()`, which is in `R/wet_station_daily.R`. Batch 52 touches that file and lands before batch 53's donor rerun. Batch 50's "Moves 38, 40 and 45 edit `research/README.md` too and wait on move 37" holds: the open moves that edit it are 34, 37, 38, 40 and 45, and 34 does not wait on 37. Bodies of #239, #308 and #342 agree with their Moves rows. PRs #337, #338 and #340 are open and #290 merged at 2026-12-16T03:29Z.

## Findings

- **[severity: fragile]** planning/backlog.md:1035 (batch 46, carried by move 40): "and moves 25, 44 and 45 wait on it" leaves out moves 41 and 42. Their Moves rows wait on move 40 (`33, 34, 36, 37, 38, 39, 40` and `33, 34, 37, 38, 39, 40, 41`), and the lanes check prints `CLASH 40 41: CLAUDE.md` and `CLASH 40 42: CLAUDE.md`. That is the same reason move 44 waits on move 40: its own body (#341) and the clash line give only `CLAUDE.md`. So the list is incomplete under any reading of its scope, whether every move that waits or every move that waits for the files. On main the sentence read "moves 25 and 33" and already left out 41 and 42. This branch has edited it twice (rounds 2 and 3), the fix added only the moves this pass created, and findings.md:387 records the line as now correct. That is the mechanism round 3 named: patching by searching for the facts the build knew had changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:389-390: the enumeration says that PRs #338 and #340, opened by moves 34 and 37, are "each now written where the file records it". Neither number appears anywhere in planning/backlog.md or task_plan.md. The new `**Verified:**` block says only "moves 34 and 37 are claimed and under way". Earlier blocks record a claimed move's open pull request in that place (line 158: "move 43's build open as PR #318"; line 135: "move 33's pull request (PR #290) is built and held"). The backlog sentence is still true. The defect is in the enumeration, which marks this member done when it is not, so it does not end the round as findings.md claims.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
