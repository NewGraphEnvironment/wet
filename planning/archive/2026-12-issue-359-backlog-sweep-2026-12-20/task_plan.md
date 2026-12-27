# Task: Backlog sweep 2026-12-20 (#359)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The build writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges.

Sweep: 0 moves, 0 batches, 0 closures, 42/42 placed

## Decided at the gate

No plan gate in this pane: the coordinator dispatched this park (the coordinator's plan gate decides at the resume). Mechanism decided while planning, each with why:

- **#355 joins batch 27 (move 25), not a new move.** Move 25's branch already replaces the line #355 reports (commit 3c4bdbb4) and plans the coverage report's rerun after rules 4 and 5, and the owner answered at move 25's plan gate (2026-12-19, decision 3) that its pull request closes #355. A move of its own would rerun the same report twice. #355 was found while planning move 40 (done), not split from move 25, so the rule that a split issue joins another move does not apply.
- **Batch 27's Touches gain the files move 25's branch edits or plans to edit that the line lacked** (`scripts/scenario_basis_lib.R`, a new `tests/testthat/test-scenario_basis_lib.R`, `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_channel_scale.md`, `research/README.md`, `CLAUDE.md`, and `research/pcic_coverage.png` only if the coverage group table's md5 moves), so the lanes check reads the move as it is. The Plan review added the channel-scale file and the map. This makes three new clashes, all UNORDERED and on shared files only (`CLAUDE.md` with moves 44, 45 and 46; `research/README.md` with move 45). A shared file is no wait: whichever merges second brings main in. No `waits on` changes.
- **No research issue for `research/station_water_temperature.md`.** It is flagged by words alone (3,045 against 3,000) after move 38's logger edits, organised by topic, and re-read by move 43 on 2026-12-14. Earlier passes settled six such files the same way (move 12's method keeps known facts over the word count).
- **#241's body gains #355 in batch 27's members table**, so the umbrella and the file agree, and a comment on #241 points at its decision 3, since move 25's own plan lists only #4, #205 and #241 as what its pull request closes (the Plan review). The members re-check move 25 ran before building is unaffected.
- **#113 stays open, reworded, not closed** (the Plan review proposed a closure). Its upstream report was closed as fixed on 2026-11-19 and the fix shipped in duckdb-r 2.0.1 on 2026-11-25, so the reply it asked for is moot; but its retest, the research note's update and whether wet's `epoch_ms()` workaround and `LOAD icu` advice can go are still open, and one open ask keeps an issue. Its Singles line and its body say what is left.

## The report

### Proposed closures

None. Every single and batched member was re-read against what has changed since the last pass (moves 38, 40, 41 and 42 merged; PR #337 still open). None has a disproved premise, a superseding issue, or an "if we never do" line that now reads "nothing". #113 came closest: its upstream report was fixed in duckdb-r 2.0.1, which makes the reply it asked for moot, but its retest on 2.0.1 and the question of retiring wet's workaround are still open (above).

### The moves and their batches

No new moves and no new batches. One fold:

- **#355 into batch 27, move 25 (#241)**, `sonnet` unchanged (the rubric's "well-specified work with tests in place"). The batch cell becomes "(3 issues)", its `## Order` row lists `#4, #205, #355` with 3 issues, and its section gains the Touches paths above and a paragraph ending "Members add #355.", which restates #355's check as the GEOGLOWS line written as its neighbours (the same rerun reports rules 4 and 5 as run, so more than one line moves). The gate cell is unchanged, and the `headless` cell stays `—`, since batch 27's gate is not empty.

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

None filed. #241's body gains one members-table row in batch 27: `| #355 | The PCIC coverage report still says no report scores GEOGLOWS v2 |`, and #241 gets a comment: "The 2026-12-20 backlog pass places #355 in batch 27, by this move's decision 3 (its pull request also closes #355). The pull request step in this move's plan lists #4, #205 and #241 only, so add #355 to the pull request body's closing lines."

#113's body gains a short section, "Where it stands (2026-12-20)": the upstream report closed as fixed on 2026-11-19, the fix in duckdb-r 2.0.1 (2026-11-25), so no reply is owed; what is left is a retest on 2.0.1 by the same 15-process method, `research/station_water_temperature.md` revised with it, and whether the `epoch_ms()` workaround and the `LOAD icu` advice can go. The upstream item stays backticked, never linked.

### Placed count

Frozen set 42 open issues: 16 in batches of open moves (move 23: 1; move 25: 3, #355 among them; move 44: 7; move 45: 3; move 46: 2), 5 umbrellas of open moves, 20 singles, 0 closed, 0 transferred, 0 on a track, and #359 (this sweep) named on its `**Verified:**` line. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5, then step 6: the re-list against the frozen set (a `GO-CLOSED` #355 or a merged move 25 is applied as a fact: #355 then goes to `## Closed and transferred` and batch 27's fold is dropped; where move 25 merged, keep main's tick of row 25), then the five edits shown in `findings.md` under "The draft's edits" applied to `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=359`, then the scan (`UMBRELLAS=0`)
- [x] Step 7: no umbrellas to file and no closures to comment. The tick check on a copy (pass the copy's path to `tick` and a URL where the URL goes, never the tracked file), the lanes (expect the three CLASH lines above, all UNORDERED, and no `UNKNOWN`), and the model check
- [x] Then, unless move 25's pull request has merged: #241's body, guarded: read the body and `updatedAt` together, insert the one #355 row after the `| #205 |` row in batch 27's table, check the change is one added line, re-read `updatedAt` just before `gh issue edit 241 --body-file` and stop if it moved (re-read and redo), and copy every other byte unchanged (the body holds a literal `?` and shortened decision lines: do not fix them). Then the comment on #241 above. Then #113's body: its "Where it stands (2026-12-20)" section, by the same read, edit and `updatedAt` check
- [x] Step 8 on this branch, never the default branch: `prwaits` and `unwait` (PR #337 still open makes `unwait` print `NONE`, exit 3, which is expected; merged, it opens moves 44 and 45), commit `Backlog pass: 0 moves, 0 batches, 0 closures`, push
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying Closes #359 outside any code span (no agreed closures). No commit message or PR text of this branch puts a closing keyword before #355 or #113: #355 closes with move 25's pull request, and a closing line for it here would make move 25's member re-check read it as held by another pull request

## Validation

- [x] Tests pass (no code changes; none run beyond the sweep's own checks)
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Each change is proved by: the coverage check printing every frozen issue placed (#359 exempt); the tick check ticking every open move cleanly on a copy; the lanes check printing the three CLASH lines above and no `UNKNOWN`; the public scan clean over `planning/backlog.md`.
