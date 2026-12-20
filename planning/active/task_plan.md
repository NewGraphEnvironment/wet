# Task: Backlog sweep 2026-12-20 (#359)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The build writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges.

Sweep: 0 moves, 0 batches, 0 closures, 42/42 placed

## Decided at the gate

No plan gate in this pane: the coordinator dispatched this park (the coordinator's plan gate decides at the resume). Mechanism decided while planning, each with why:

- **#355 joins batch 27 (move 25), not a new move.** Move 25's branch already replaces the line #355 reports (commit 3c4bdbb4) and plans the coverage report's rerun after rules 4 and 5, and the owner answered at move 25's plan gate (2026-12-19, decision 3) that its pull request closes #355. A move of its own would rerun the same report twice. #355 was found while planning move 40 (done), not split from move 25, so the rule that a split issue joins another move does not apply.
- **Batch 27's Touches gain the files move 25's branch edits that the line lacked** (`scripts/scenario_basis_lib.R`, `tests/testthat/test-scenario_basis_lib.R`, `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt`, `research/README.md`, `CLAUDE.md`), so the lanes check reads the move as it is. This makes three new clashes, all UNORDERED and on shared files only (`CLAUDE.md` with moves 44, 45 and 46; `research/README.md` with move 45). A shared file is no wait: whichever merges second brings main in. No `waits on` changes.
- **No research issue for `research/station_water_temperature.md`.** It is flagged by words alone (3,045 against 3,000) after move 38's logger edits, organised by topic, and re-read by move 43 on 2026-12-14. Earlier passes settled six such files the same way (move 12's method keeps known facts over the word count).
- **#241's body gains #355 in batch 27's members table**, so the umbrella and the file agree. The members re-check move 25 ran before building is unaffected.

## The report

### Proposed closures

None. Every single and batched member was re-read against what has changed since the last pass (moves 40 and 42 merged; PR #337 still open). None has a disproved premise, a superseding issue, or an "if we never do" line that now reads "nothing".

### The moves and their batches

No new moves and no new batches. One fold:

- **#355 into batch 27, move 25 (#241)**, `sonnet` unchanged (the rubric's "well-specified work with tests in place"). The batch cell becomes "(3 issues)", its `## Order` row lists `#4, #205, #355` with 3 issues, and its section gains "Members add #355." and the six Touches paths above. The gate cell is unchanged, and the `headless` cell stays `—`, since batch 27's gate is not empty.

Open moves as they stand: move 23 (#239) **waiting** on the fwapg fork's network check; move 25 (#241) open, claimed and building on its branch; moves 44 (#341) and 45 (#342) **waiting** on PR #337 (#325, open since 2026-12-15); move 46 (#353) open, claimed and parked.

### Ranked top three

1. **Move 25** (#241): building; it now carries #355 as well, and it holds the one PCIC read this Mac runs at a time.
2. **Move 46** (#353): parked with its plan reviewed; free to build (it waits only on move 38, done), and move 45 waits on it.
3. **PR #337's merge** (#325, the owner's): moves 44 and 45 wait on it, seven and three issues.

No recurrence among the open issues since the last pass.

### The lanes the pass makes

- CLASH 25 44: `CLAUDE.md` · UNORDERED
- CLASH 25 45: `research/README.md`, `CLAUDE.md` · UNORDERED
- CLASH 25 46: `CLAUDE.md` · UNORDERED

None is a dependency (each is a shared file), so no `waits on` changes; no older Touches line is narrowed.

### Research issues

None proposed (above).

### Umbrellas

None filed. #241's body gains one members-table row in batch 27: `| #355 | The PCIC coverage report still says no report scores GEOGLOWS v2 |`.

### Placed count

Frozen set 42 open issues: 16 in batches of open moves (move 23: 1; move 25: 3, #355 among them; move 44: 7; move 45: 3; move 46: 2), 5 umbrellas of open moves, 20 singles, 0 closed, 0 transferred, 0 on a track, and #359 (this sweep) named on its `**Verified:**` line. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5, then step 6: the re-list against the frozen set (a `GO-CLOSED` #355 or a merged move 25 is applied as a fact: #355 then goes to `## Closed and transferred` and batch 27's fold is dropped), then the edits shown in `findings.md` under "The draft's edits" applied to `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=359`, then the scan (`UMBRELLAS=0`)
- [ ] Step 7: no umbrellas to file and no closures to comment. Re-read #241's body and add the #355 row to batch 27's members table (`gh issue view 241 --json body`, edit, `gh issue edit 241 --body-file`), unless move 25's pull request has merged. Then the tick check on a copy, the lanes (expect the three CLASH lines above and no `UNKNOWN`), and the model check. Pass a copy's path to `tick`, never the tracked file.
- [ ] Step 8 on this branch, never the default branch: `prwaits` and `unwait` (PR #337 merged opens moves 44 and 45), commit `Backlog pass: 0 moves, 0 batches, 0 closures`, push
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying Closes #359 outside any code span (no agreed closures)

## Validation

- [ ] Tests pass (no code changes; none run beyond the sweep's own checks)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Each change is proved by: the coverage check printing every frozen issue placed (#359 exempt); the tick check ticking every open move cleanly on a copy; the lanes check printing the three CLASH lines above and no `UNKNOWN`; the public scan clean over `planning/backlog.md`.
