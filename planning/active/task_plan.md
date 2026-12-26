# Task: Backlog sweep 2026-12-26 (#384)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan; the build writes the file, files one umbrella, comments no closure (there are none) and opens one pull request that closes this issue.

Sweep: 1 moves, 1 batches, 0 closures, 39/39 placed

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2026-12-26). The placement is the sweep's own, by its rules (batch by shared files and cost; an issue split from a move joins another one). Nothing here needs the owner before the build; what the new move needs from the owner is asked at that move's own plan gate.

## The report

### Proposed closures

None. #382 has every ask open, and no older issue's premise was seen to have moved.

### The moves and their batches

- **New move 51, batch 65: scenario flows per segment (#382).** Lane J, waits on move 50, model fable then opus (the stored form is an open design that is costly to change once published, and the build after it is multi-file work). It publishes mean flow for 2011–2040, 2041–2070 and 2070–2099 beside the 1981–2010 normals, from PCIC's gridded runs in the Fraser and its routed runs on the coast, Columbia and Peace. It waits on move 50 for the owner's answer on depth of runoff, the flow tables' `area_source` column and the code that applies the area rule. It is probably two pull requests: the Fraser needs nothing from fwapg, and the rest needs up to 18 model runs through fwapg's job, whose way of reading PCIC the owner settles first. Gate, the owner's: where the flows are stored, the scenario and source names, the period labels, which rows are published, how a change is stored, the default source per period, TaiESM1, how fwapg's job reads PCIC, the Fraser first or everything at once, and the upload. From the Plan review: the source name, the form of the change, fwapg's reading of PCIC and the separate-tree choice joined the gate; the list of files a flow rebuild ignores and the publish library joined Touches; the boundary check no longer blocks a Fraser published alone; and the reason for waiting on move 50 was corrected. Headless: —.

**No fold, no other row changes.** #382 was filed by move 25, so it could not go back there. Move 50 edits some of the same files, but it is already claimed and is a full pull request.

### Ranked top three

1. PR #337's merge (#325, air2stream with discharge): moves 44, 45 and, through 45, 23 wait on it. It has not changed since 2026-12-15 and conflicted with main at the last pass. The merge is the owner's.
2. Move 50: the one move free to start. It is claimed, and move 51 waits on it.
3. Move 51: next in line after move 50.

No issue names a failure that recurred since it was filed.

### The waits

Moves 44 and 45 wait on PR #337, still open. No row waits on an issue, none by hand, and none is met.

### What claimed branches already build

Move 50 is the one claimed move. It had no branch when the claims were read; its plan has since been written, with nothing built.

### The lanes the pass makes

- `50 51`: ordered, since move 51 waits on 50. It needs that move's answer, column and code.
- `44 51`, `45 51`: unordered, on `CLAUDE.md` (and `research/README.md` with 45). A shared file, not a dependency; whichever merges second brings main in.
- No existing row's `waits on` changes, and no older batch's Touches line is narrowed.

### Open pull requests no move owns

PR #337 shares `CLAUDE.md` with moves 50 and 51. Neither needs it first; whichever merges second brings main in, and batch 65's row says so. Its overlaps with moves 44, 45 and 23 are the waits above.

### Research issues

None. The research check flags seven files by words alone, the seven the last passes settled.

### Umbrellas to file

One: move 51, title and body in `findings.md` under "Umbrella body, move 51".

### The placed count

The frozen set is 39 open issues: 14 in batches (#223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #374 in move 50; #382 in move 51), 20 singles (unchanged), 4 move umbrellas (#239, #341, #342, #379), and this sweep's own issue, #384, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as the step says; then apply `findings.md`'s "Patch to `planning/backlog.md`" (`git apply`), adding to its `**Verified:**` paragraph what the re-list found; then step 5's coverage check with `SWEEP_ISSUE=384`
- [ ] `/backlog-sweep` step 6: draft the umbrella body (`findings.md`) to `$GD/umbrella_51.md` after the go stamp, `UMBRELLAS=1`, then the scan over `planning/backlog.md` and the draft

## Phase 2: File and record

- [ ] Step 7: file move 51's umbrella (`gh issue create --body-file`); write its number in place of `#9001` in the Moves row, the `## Order` row and batch 65's carry line; run step 7's tick check on a copy (every path passed explicitly), then `lanes`, then the model check
- [ ] No closure comments: the report proposes none
- [ ] Step 8 on this branch, never the default branch: `prwaits` and `unwait` for a merged PR, then commit `planning/backlog.md` ("Backlog pass: 1 move, 1 batch, 0 closures"); no ledger write
- [ ] `/code-check` after the last edit to `planning/backlog.md`

## Phase 3: Close out

- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #384` outside any code span (no closures to close)

## Validation

- [ ] Tests: none run here, since no code changes (`planning/` only); the pull request's checks run them
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 39 frozen issues placed`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints the pairs above and no `UNKNOWN`; the model check names no word outside the rubric; step 6's scan prints `SCAN: clean`.
