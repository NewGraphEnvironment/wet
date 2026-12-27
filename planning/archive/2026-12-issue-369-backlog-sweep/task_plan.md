# Task: Backlog sweep 2026-12-22 (#369)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan; the build writes the file, files the umbrella, comments no closure (there are none) and opens one pull request that closes this issue.

Sweep: 1 moves, 2 batches, 0 closures, 45/45 placed

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2026-12-22). The placements are the sweep's own, by its rules (batch by shared files and cost; an issue split from or filed by a move joins another one). Nothing here needs the owner before the build.

## The report

### Proposed closures

None. Both issues filed since the last pass have every ask open, and no older issue's premise moved.

### The moves and their batches

**New move 48 (umbrella to file), lane S, waits on nothing, model opus**: two batches, one PR. Both are what the next flow rebuild meets first, and neither touches a file another open batch edits but `CLAUDE.md`.

- **Batch 61: the shipped province run and its fit made again (#370).** The run behind the published flows was removed with the worktree it was built in. Today's code and the cached inputs still give its key, so a rerun should reproduce it, and the published samples, fit and watershed parts say whether it does. The pass found the loss is wider than the issue says: the fit's directory and the segment tables went too. The batch makes the run, the fit and the balance's output again, holds each to what is published, then moves it in and sets the older run aside in one step, since the scripts stop when they find two. From the Plan review: the fit is scored again and not copied back; an existing check covers the upstream means, so the new script does only what is new; differences have a stated bar; and the scripts that still need the older run are shown how to reach it. It does not make the segment tables again; the next flow rebuild does. Gate: none expected; a value further than 1e-9 relative from the published one goes to the owner. Headless: —.
- **Batch 62: the discharge build's code check (#368).** 37 changed files stand outside the list of files no table reads. Traced for this pass: none is sourced or called by the scripts that make the tables. The batch repeats the trace on its own tree, adds those that pass, and decides how the list is kept from falling behind; a test that fails would turn every open move's branch red (from the Plan review), so it reports, or those moves are told. Gate: none. Headless: likely.
- Model: opus, the rubric's default (from the Plan review): batch 61 has no tests in place and moves the only full runs.

**No fold, no other row changes.** #370 was filed while move 47 was planned, so it joins a move other than that one. #334 stays a single, its bullet now saying it does not ride move 48's rerun, which has to keep the shipped key.

### Ranked top three

1. Move 47 (#366): planned and parked; its four questions are the owner's, and moves 44 and 45 wait on it.
2. PR #337's merge (#325, air2stream with discharge): moves 44 and 45 wait on it too, and it now conflicts with main, so it needs main brought in first. The merge is the owner's.
3. Move 48: free to start, and needed before any flow rebuild.

No issue names a failure that recurred since it was filed. #370 is the second time a removed worktree took what the record cites (run logs in October), so batch 61 widens `CLAUDE.md`'s rule on removing one.

### The lanes the pass makes

- `CLASH 25 48`, `CLASH 44 48`, `CLASH 45 48` and `CLASH 47 48`, each on `CLAUDE.md` alone and `UNORDERED`: a shared file, not a dependency; whichever merges second brings main in.
- No row's `waits on` changes. Two dependencies are conditional on an owner's answer, so they are written in batch 61 and not in a row: move 47 needs it first if the flow tables change now, and move 44 if batch 56 rebuilds the stations file and the fit in that move.
- No older batch's Touches line is narrowed.

### Research issues

None. The research check flags seven files by words alone, the seven the last passes settled.

### Umbrella to file

One: move 48's, title and body in `findings.md` under "Umbrella body, move 48". The pass also adds what it measured to #368's and #370's bodies ("Edits to the members' bodies").

### The placed count

The frozen set is 45 open issues: 19 in batches (#4, #205, #355 in move 25; #223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #363, #364 in move 47; #368, #370 in move 48), 20 singles (unchanged), 5 move umbrellas (#239, #241, #341, #342, #366), and this sweep's own issue, #369, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella body will be scanned before writing.

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as the step says; then apply `findings.md`'s "Patch to `planning/backlog.md`" (`git apply`), adding to its `**Verified:**` paragraph what the re-list found; then step 5's coverage check with `SWEEP_ISSUE=369`
- [x] `/backlog-sweep` step 6: draft move 48's umbrella body (`findings.md`, "Umbrella body, move 48") to `$GD/umbrella_48.md` after the go stamp, `UMBRELLAS=1`, then the scan over `planning/backlog.md` and the draft

## Phase 2: File and record

- [x] Step 7: file move 48's umbrella (`gh issue create --body-file`), write its number in place of `#9001` in the Moves row, the two `## Order` rows and batches 61 and 62's carry lines; run step 7's tick check on a copy (every path passed explicitly), then `lanes`, then the model check
- [x] No closure comments: the report proposes none
- [x] Edit #370's and #368's bodies by `findings.md`'s "Edits to the members' bodies"
- [x] Step 8 on this branch, never the default branch: `prwaits` and `unwait` for a merged PR, then commit `planning/backlog.md` ("Backlog pass: 1 move, 2 batches, 0 closures"); no ledger write
- [x] `/code-check` after the last edit to `planning/backlog.md`

## Phase 3: Close out

- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #369` outside any code span (no closures to close)

## Validation

- [x] Tests: none run here, since no code changed (`planning/` only); the pull request's checks run them
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 45 frozen issues placed`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints the four pairs involving move 48 above, all unordered, and no `UNKNOWN`; the model check names no word outside the rubric; step 6's scan prints `SCAN: clean`.
