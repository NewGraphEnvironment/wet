# Findings — Backlog sweep 2026-12-20 (#359)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the pass measured (2026-12-20)

- Open issues: 42, re-listed and frozen; unplaced by the file at `origin/main` da2d8d91: #355 and #359 (this sweep, exempt).
- #355's premise: `scripts/pcic_coverage.R` line 258 and `data/checks/pcic_coverage_20260717.txt` line 33 on `origin/main` still read "GEOGLOWS v2: no report scores it yet". Move 25's branch (`241-backlog-move-25-the-registered-scenario`, tip 9be20719) replaces the script's line in commit 3c4bdbb4, plans the report's rerun (Phase 4), and records the owner's decision 3 at its plan gate (2026-12-19): "Rerun it with the stale line fixed; the pull request also closes #355."
- Move 25's branch edits, against `origin/main`: `CLAUDE.md`, `research/pcic_hydrology.md`, `scripts/pcic_coverage.R`, `scripts/scenario_basis.R`, `scripts/scenario_basis_lib.R`, `tests/testthat/test-scenario_basis_lib.R` (and its planning files); its plan also edits `research/pcic_scenarios.md`, `research/README.md` and `data/checks/scenario_basis_20260717.txt`, and reruns `data/checks/pcic_coverage_20260717.txt`.
- Claims: #241 (move 25) on its branch, building; #353 (move 46) on its branch, parked 2026-12-19; #359 this sweep.
- PR #337 (#325): open, last updated 2026-12-15; moves 44 and 45 wait on it.
- Research check: seven files flagged by words alone (`chinook_sites.md`, `discharge_publish.md`, `station_sources.md`, `station_temperature_fill.md`, `station_water_temperature.md`, `temperature_bayesian_alignment.md`, `water_balance_method.md`). `station_water_temperature.md` is 3,045 words (threshold 3,000), past it after move 38's logger edits on 2026-12-17, verified 2026-12-14 by move 43. `runoff_prior_art.md` is no longer flagged.
- Other repos: an organisation search on GEOGLOWS and on the PCIC coverage report finds nothing outside this repository that bears on #355; the fwapg fork has an open question on routing PCIC's flow on the FWA, which bears on scenarios, not on the line.
- Lanes on the draft: FREE 23 25; three new CLASH lines, all UNORDERED: 25 with 44 (`CLAUDE.md`), 25 with 45 (`research/README.md`, `CLAUDE.md`), 25 with 46 (`CLAUDE.md`). Coverage on the draft: only #359 unplaced.

## The draft's edits

Five edits to `planning/backlog.md`, nothing else (revised after the Plan review, `review-plan.md`):

1. A new `**Verified:**` paragraph after the 2026-12-19 one (ending `· #352`), before "How to use this file":

   > **Verified:** 2026-12-20 against 42 open issues · **Produced by:** a read of every open issue the file did not place
   > (#355, filed on 2026-12-19 by move 40's plan) and its comments · its premise read against `origin/main` at da2d8d91
   > (`scripts/pcic_coverage.R` and `data/checks/pcic_coverage_20260717.txt` still print "GEOGLOWS v2: no report scores it
   > yet") and against move 25's branch, which already replaces the line in the script and plans the report's rerun, under
   > the owner's answer at its plan gate (2026-12-19) that its pull request closes #355 too, so #355 joins batch 27 and the
   > batch's Touches gain the files that branch edits · since the last pass's report, its own pull request (PR #354), move 38 (PR #349),
   > move 40 (PR #356), move 41 (PR #357) and move 42 (PR #358) merged;
   > PR #337 (#325) is still open, so moves 44 and 45 still wait on it; moves 25 and 46 are claimed, move 25 building on its
   > branch and move 46 parked · the research check (seven files flagged, by words alone: the six an earlier pass settled,
   > and `station_water_temperature.md`, at 3,045 words after move 38's logger edits and re-read by move 43 on 2026-12-14,
   > settled by the same method, so no issue; `runoff_prior_art.md` is no longer flagged after move 40) · open issues and
   > pull requests across the organisation on GEOGLOWS and the PCIC coverage report: none outside this repository bears on
   > #355; the fwapg fork's open question on routing PCIC's flow on the FWA bears on scenarios, not on the line · #113's upstream report was
   > closed as fixed on 2026-11-19, the fix shipping in duckdb-r 2.0.1 (released 2026-11-25), so no reply is owed; its retest and
   > the research note's update remain · #359

2. Moves row 25: the batches cell's "(2 issues)" becomes "(3 issues)".
3. `## Order` row 27: the batch cell ends `#4, #205, #355`, and the issues cell is 3.
4. Batch 27: the Touches line becomes

   > **Touches:** `scripts/scenario_basis.R`, `data/checks/scenario_basis_20260717.txt`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`, `scripts/scenario_basis_lib.R`, a new `tests/testthat/test-scenario_basis_lib.R`, `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_channel_scale.md`, `research/README.md`, `CLAUDE.md`, and `research/pcic_coverage.png` only if the coverage group table's md5 moves

   and after the gate paragraph a new paragraph:

   > The 2026-12-20 pass folds in #355: the coverage report still says no report scores GEOGLOWS v2, which move 40 made
   > false. Move 25 reruns that report after rules 4 and 5 and has already replaced the line on its branch, and the owner
   > decided at its plan gate (2026-12-19) that its pull request closes #355. Since the same rerun reports rules 4 and 5
   > as run, more than #355's one line moves in that report: its check reads as the GEOGLOWS line written as its neighbours.
   > Members add #355.

5. `## Singles`: the #113 line becomes

   > - #113: the duckdb icu autoload; the upstream report was closed as fixed on 2026-11-19, the fix shipping in duckdb-r
   >   2.0.1, so no reply is owed. What is left is a retest on 2.0.1, the research note updated with it, and whether the
   >   `epoch_ms()` workaround and the `LOAD icu` advice can go.

## Frozen set

#4
#14
#67
#76
#111
#113
#118
#124
#137
#140
#205
#214
#215
#217
#223
#232
#239
#241
#245
#246
#252
#316
#317
#319
#321
#325
#330
#331
#332
#333
#334
#335
#336
#339
#341
#342
#345
#348
#351
#353
#355
#359

## Errors Encountered

| Error | Resolution |
|-------|------------|
