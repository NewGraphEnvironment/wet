# Task: Backlog sweep 2026-12-21 (#365)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan; the build writes the file, files the umbrella, comments no closure (there are none) and opens one pull request that closes this issue.

Sweep: 1 moves, 2 batches, 0 closures, 42/42 placed

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2026-12-21). The placements below are the sweep's own, made by its rules (an issue filed since the last pass joins the open move whose batches touch its files; batching by shared files and cost). Nothing here needs the owner before the build: every fork a batch carries is that batch's plan gate, written in its `Gate` line.

## The report

### Proposed closures

None. Each of the three issues filed since the last pass has open asks, and no older issue's premise moved.

### The moves and their batches

**Folded into an open move: #361 into batch 56 (move 44, #341).** Batch 56 becomes "the snap: the lake flag on a refused snap, and gauges off their watershed's own line", members #345 and #361. Both change what `wet_station_snap()` picks or returns, in `R/wet_station_snap.R` and its test, and both land before batch 53's donor rerun, whose cache is keyed on every file under `R/`. #361 was filed by move 46, so it joins a move other than that one. Its gate (the owner's, at move 44's plan): the rule for a candidate off its watershed's own line, and whether the stations file, the fit and the temperature baseline's frame are rebuilt in this move or the change rides the next HYDAT release's refit (which #76 and #334 already ride). The stations a snap change moves are measured with `scripts/station_snap_sweep.R` taught to compare two versions of the snap (or a new script, which the plan says), over every caller of the snap. Move 44 grows to 8 issues; its model stays opus and its wait on PR #337 stands, and it now also waits on move 47 (below). Move 46's gate already left the baseline's three gauges where they are (the owner, 2026-12-20), and the batch's gate says so rather than asking again.

**New move 47 (umbrella to file), lane N, waits on nothing, model opus**: two batches, one PR. Moves 44 and 45 wait on it (from the Plan review): the snap takes each candidate's area through the lookup batch 60 counts, so batch 56's rule reads that count; and a batch 60 rule that changes a frame gauge's segment changes the baseline's frame, which move 45 scores on.

- **Batch 59: the catchment tree's manifest and the catalogue checks, exported (#363).** Three internals knowledge's low-flow script reaches through `wet:::` (`wet_traits_catalog_url`, `wet_catalog_verify()`, `wet_catalog_digest()`), all in `R/wet_catalog.R` and `R/wet_segment_traits.R`. Both files are in the published trees' build checks, so the edit lands before each tree's next BUILD or reruns it. Gate (the owner's, since another repository reads them): export the three as they are (a promise only a deprecation undoes), give `wet_catalog()` a way to name the tree, or leave them internal and say so (undone by exporting later). Headless: —.
- **Batch 60: segment area on double-line rivers (#364).** Measured for this pass: the five outlying segments of the upper Bulkley read high (1,103 km² where the river reads 886), because the watershed lookup gives them a river polygon coded downstream of them; the issue reads them as a dip, and a running maximum downstream would keep the wrong values. The batch counts the case province-wide for every reader of the lookup (the catchment traits, the discharge segment table, the snap, and the baseline frame's gauges), then the owner picks how such a segment takes its area, and whether the trees are rebuilt here, overwriting them in place, or by their own issue. #364's body is corrected with the measurement, since knowledge's reader acts on its reading. Headless: —.
- Model: opus, by the rubric's default clause, "multi-file code with real design choices" (batch 60's measurement and the area rule; batch 59 alone would be sonnet).

**Move 23 opens** (#239, from the Plan review): the fwapg fork closed its network check on every watershed group at 2026-12-21T15:18Z, after this pass's read. The row's state becomes `open`; it still waits on move 45.

### Ranked top three

1. Move 47: the one open move nobody has claimed, waiting on nothing, and moves 44 and 45 now wait on it.
2. PR #337's merge (#325, air2stream with discharge): with move 47 it frees moves 44 and 45. The merge is the owner's.
3. Move 44, once both have landed: it now also corrects where a gauge is snapped, which decides the routed flow read at up to eight gauges (#361).

No issue names a failure that recurred since it was filed, so the recurrence rule moves nothing.

### The lanes the pass makes

- `CLASH 44 47: CLAUDE.md · ordered 44 waits on 47` and `CLASH 45 47: CLAUDE.md, research/catchment_traits_segments.md · ordered 45 waits on 47`: the waits are real dependencies (batch 60's count, above), not the shared files.
- `CLASH 25 47: CLAUDE.md · UNORDERED`: a shared file, not a dependency; whichever merges second brings main in.
- Existing rows whose `waits on` changes: move 44 gains 47, move 45 gains 47. Move 23's state becomes `open`. No older batch's Touches line is narrowed.

### Research issues

None. The research check flags seven files by words alone, the same seven the last pass settled (each organised by topic around the current state and verified since 2026-11-27), so no consolidate or re-verify issue is proposed.

### Umbrella to file

One: move 47's, title and body in `findings.md` under "Umbrella body, move 47". The pass also edits move 44's umbrella (#341) to add #361 to batch 56: the text is in `findings.md` under "Edit to #341".

### The placed count

The frozen set is 42 open issues: 17 in batches (#4, #205, #355 in move 25; #223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #363, #364 in move 47), 20 singles (unchanged), 4 move umbrellas (#239, #241, #341, #342), and this sweep's own issue, #365, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as the step says; then apply `findings.md`'s "Patch to `planning/backlog.md`" (`git apply`), widening the `**Verified:**` paragraph with what the re-list found; then step 5's coverage check with `SWEEP_ISSUE=365`
- [x] `/backlog-sweep` step 6: draft move 47's umbrella body (`findings.md`, "Umbrella body, move 47") to `$GD/umbrella_47.md` after the go stamp, `UMBRELLAS=1`, then the scan over `planning/backlog.md` and the draft

## Phase 2: File and record

- [x] Step 7: file move 47's umbrella (`gh issue create --body-file`), write its number in place of `#9001` in the Moves row, the two `## Order` rows and batches 59 and 60's carry lines; edit #341's body by `findings.md`'s "Edit to #341" (body to a file, revised, `gh issue edit --body-file`); run step 7's tick check on a copy (every path passed explicitly), then `lanes`, then the model check
- [x] No closure comments: the report proposes none
- [x] Edit #364's body (to a file, revised, `gh issue edit --body-file`): add a "Measured" section from `findings.md`'s #364 bullet, saying the outliers read high (1,103 km² where the river reads 886) and naming the five segments, and that a running maximum downstream keeps the wrong values; keep its "If done / If never" line, reworded to match
- [x] Step 8 on this branch, never the default branch: `prwaits` and `unwait` for a merged PR, then commit `planning/backlog.md` ("Backlog pass: 1 move, 2 batches, 0 closures"); no ledger write
- [x] `/code-check` after the last edit to `planning/backlog.md`

## Phase 3: Close out

- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #365` outside any code span (no closures to close)

## Validation

- [x] Tests pass (no code changes: `planning/backlog.md` only)
- [x] `/code-check branch`: five rounds, ended by enumeration (`review-enumeration.md`), not by a clean round
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 42 frozen issues placed`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints the three pairs involving move 47 above (44 and 45 ordered after it, 25 unordered) and no `UNKNOWN`; the model check names no word outside the rubric; step 6's scan prints `SCAN: clean`.
