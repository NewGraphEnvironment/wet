# Task: Backlog sweep 2026-12-24 (#377)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan; the build writes the file, files two umbrellas, comments no closure (there are none) and opens one pull request that closes this issue.

Sweep: 2 moves, 2 batches, 0 closures, 42/42 placed

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2026-12-24). The placements are the sweep's own, by its rules (batch by shared files and cost; an issue split from a move joins another one). Nothing here needs the owner before the build; what the two new moves need from the owner is asked at each move's own plan gate.

## The report

### Proposed closures

None. Both issues filed since the last pass have every ask open, and no older issue's premise moved.

### The moves and their batches

Both unplaced issues build the rule the owner chose on 2026-12-22: where a segment's published upstream area is measured further down its river, it takes the main-flow tree's own area instead. They are two moves, not one, because each rebuilds and overwrites a different published tree from a different province run, and the first can start now while the second has to wait.

- **New move 49 (umbrella to file), batch 63: the catchment tree (#373).** Lane N, waits on nothing, model opus (the rule is decided and its functions are tested; what is left is a build with real design choices). 53,833 segments get their own area in `wet_segment_traits()`. This pass found that the script that counts the case reads the published area from this tree, for the flow tables too, so the batch settles how the case is counted afterwards. Gate, the owner's: whether a row says which area it carries, the shares and means that stay at the polygon's outlet, whether the 362 new falls and 812 estimated areas are accepted, whether this is a correction inside `v1` or a `v2` beside it (one answer for both trees), and when to upload, since the two published trees disagree on these segments until move 50's. From the Plan review: a build check that would have failed, a lasting source for the counting script, and the last two gate questions. Headless: —.
- **New move 50 (umbrella to file), batch 64: the flow tables (#374).** Lane D, waits on moves 25 and 49, model fable then opus (published flows are overwritten in place and about a dozen outputs follow, so a missed one is expensive). The balance's flow on 20,497 segments is taken over the segment's own area, and 603 segments change their default source if the balance's depth of runoff is kept. Its old wait, the lost province run, was met by move 48. Gate, the owner's: whether the balance keeps its polygon's depth of runoff, and the upload. From the Plan review: the receipt, a research file, the coverage map and PR #337's three reports added to what it touches, and #374's expectation about the article's checks corrected. Headless: —.

**No fold, no other row changes.** Nothing open edits the two builds these issues change.

### Ranked top three

1. PR #337's merge (#325, air2stream with discharge): moves 44, 45 and, through 45, 23 wait on it. It has not changed since 2026-12-15 and conflicts with main, so it needs main brought in first. The merge is the owner's.
2. Move 49: the only move free to start once this lands.
3. Move 25: its last requests are about 85 % in, with about 20 hours left on 2026-12-24; it then has its reports and write-up to finish, and move 50 waits on it.

No issue names a failure that recurred since it was filed.

### The waits

Moves 44 and 45 wait on PR #337, still open. No row waits on an issue, none by hand, and none is met.

### What claimed branches already build

Move 25 is the one claimed move with a branch. Its diff and its plan name neither #373 nor #374.

### The lanes the pass makes

- `25 50`, `49 50`: ordered, since move 50 waits on both. It needs move 49's answers and its way of counting the case, and it reruns the coverage report with move 25's edited script.
- `25 49`, `44 49`, `45 49`, `45 50`: unordered, on `CLAUDE.md` and research files. A shared file, not a dependency; whichever merges second brings main in. Move 50's edits to the segment readers' help also stale PR #337's inputs cache, which move 45 reads, once that has merged; batch 64 says so.
- `44 50`: unordered, on `CLAUDE.md`, the station regulation and station join outputs, and the comparison article with its bundle. Neither needs the other: move 44 reruns the regulation statuses on the build it finds, and move 50 reruns them only if move 44 has merged first.
- No existing row's `waits on` changes, and no older batch's Touches line is narrowed.

### Research issues

None. The research check flags seven files by words alone, the seven the last passes settled.

### Umbrellas to file

Two: moves 49 and 50, titles and bodies in `findings.md` under "Umbrella body, move 49" and "Umbrella body, move 50".

### The placed count

The frozen set is 42 open issues: 17 in batches (#4, #205, #355 in move 25; #223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #373 in move 49; #374 in move 50), 20 singles (unchanged), 4 move umbrellas (#239, #241, #341, #342), and this sweep's own issue, #377, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as the step says; then apply `findings.md`'s "Patch to `planning/backlog.md`" (`git apply`), adding to its `**Verified:**` paragraph what the re-list found; then step 5's coverage check with `SWEEP_ISSUE=377`
- [ ] `/backlog-sweep` step 6: draft the two umbrella bodies (`findings.md`) to `$GD/umbrella_49.md` and `$GD/umbrella_50.md` after the go stamp, `UMBRELLAS=2`, then the scan over `planning/backlog.md` and both drafts

## Phase 2: File and record

- [ ] Step 7: file move 49's umbrella, then move 50's (`gh issue create --body-file`); write their numbers in place of `#9001` and `#9002` in the Moves rows, the `## Order` rows and the carry lines of batches 63 and 64; run step 7's tick check on a copy (every path passed explicitly), then `lanes`, then the model check
- [ ] No closure comments: the report proposes none
- [ ] Step 8 on this branch, never the default branch: `prwaits` and `unwait` for a merged PR, then commit `planning/backlog.md` ("Backlog pass: 2 moves, 2 batches, 0 closures"); no ledger write
- [ ] `/code-check` after the last edit to `planning/backlog.md`

## Phase 3: Close out

- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #377` outside any code span (no closures to close)

## Validation

- [ ] Tests: none run here, since no code changes (`planning/` only); the pull request's checks run them
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 42 frozen issues placed`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints the pairs above and no `UNKNOWN`; the model check names no word outside the rubric; step 6's scan prints `SCAN: clean`.
