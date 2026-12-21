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

**Folded into an open move: #361 into batch 56 (move 44, #341).** Batch 56 becomes "the snap: the lake flag on a refused snap, and gauges off their watershed's own line", members #345 and #361. Both change what `wet_station_snap()` picks or returns, in `R/wet_station_snap.R` and its test, and both land before batch 53's donor rerun, whose cache is keyed on every file under `R/`. #361 was filed by move 46, so it joins a move other than that one. Its gate (the owner's, at move 44's plan): the rule for a candidate off its watershed's own line, and whether the stations file, the fit and the temperature baseline's frame are rebuilt in this move or the change rides the next HYDAT release's refit (which #76 and #334 already ride). Touches gain a new `scripts/station_snap_own_line.R` and its report. Move 44 grows to 8 issues; its model stays opus and its wait on PR #337 stands.

**New move 47 (umbrella to file), lane N, waits on nothing, model opus**: two batches, one PR.

- **Batch 59: the catchment tree's manifest and the catalogue checks, exported (#363).** Three internals knowledge's low-flow script reaches through `wet:::` (`wet_traits_catalog_url`, `wet_catalog_verify()`, `wet_catalog_digest()`), all in `R/wet_catalog.R` and `R/wet_segment_traits.R`. Gate (the owner's, since another repository reads them): export the three as they are, give `wet_catalog()` a way to name the tree in place of the URL, or leave them internal and say so. Headless: —.
- **Batch 60: segment area on double-line rivers (#364).** Measured for this pass: the five outlying segments of the upper Bulkley read high (1,103 km² where the river reads 886), because the watershed lookup gives them a river polygon coded downstream of them; the issue reads them as a dip, and a running maximum downstream would keep the wrong values. The batch measures the case province-wide in both trees that read the lookup (the catchment traits and the balance's segment values), then the owner picks how such a segment takes its area, and whether the trees are rebuilt here or by their own issue. Headless: —.
- Model: opus, by the rubric's default clause, "multi-file code with real design choices" (batch 60's measurement and the area rule; batch 59 alone would be sonnet).

### Ranked top three

1. PR #337's merge (#325, air2stream with discharge): it frees moves 44 and 45, both waiting on it. The merge is the owner's.
2. Move 47: the one open move nobody has claimed, waiting on nothing.
3. Move 44, once PR #337 merges: it now also corrects where a gauge is snapped, which decides the routed flow read at up to eight gauges (#361).

No issue names a failure that recurred since it was filed, so the recurrence rule moves nothing.

### The lanes the pass makes

- `LANES-NEW: CLASH 45 47: research/catchment_traits_segments.md · UNORDERED`. A shared research file, not a dependency: neither move needs the other's merged code, decision or output, so neither waits; whichever merges second brings main in.
- No existing row's `waits on` changes, and no older batch's Touches line is narrowed. Move 44's new Touches (a new script) add no clash.

### Research issues

None. The research check flags seven files by words alone, the same seven the last pass settled (each organised by topic around the current state and verified since 2026-11-27), so no consolidate or re-verify issue is proposed.

### Umbrella to file

One: move 47's, title and body in `findings.md` under "Umbrella body, move 47". The pass also edits move 44's umbrella (#341) to add #361 to batch 56: the text is in `findings.md` under "Edit to #341".

### The placed count

The frozen set is 42 open issues: 17 in batches (#4, #205, #355 in move 25; #223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #363, #364 in move 47), 20 singles (unchanged), 4 move umbrellas (#239, #241, #341, #342), and this sweep's own issue, #365, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as the step says; then apply `findings.md`'s "Patch to `planning/backlog.md`" (`git apply`), widening the `**Verified:**` paragraph with what the re-list found; then step 5's coverage check with `SWEEP_ISSUE=365`
- [ ] `/backlog-sweep` step 6: draft move 47's umbrella body (`findings.md`, "Umbrella body, move 47") to `$GD/umbrella_47.md` after the go stamp, `UMBRELLAS=1`, then the scan over `planning/backlog.md` and the draft

## Phase 2: File and record

- [ ] Step 7: file move 47's umbrella (`gh issue create --body-file`), write its number in place of `#9001` in the Moves row, the two `## Order` rows and batches 59 and 60's carry lines; edit #341's body by `findings.md`'s "Edit to #341" (body to a file, revised, `gh issue edit --body-file`); run step 7's tick check on a copy (every path passed explicitly), then `lanes`, then the model check
- [ ] No closure comments: the report proposes none
- [ ] Step 8 on this branch, never the default branch: `prwaits` and `unwait` for a merged PR, then commit `planning/backlog.md` ("Backlog pass: 1 move, 2 batches, 0 closures"); no ledger write
- [ ] `/code-check` after the last edit to `planning/backlog.md`

## Phase 3: Close out

- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #365` outside any code span (no closures to close)

## Validation

- [ ] Tests pass (no code changes: `planning/backlog.md` only)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 42 frozen issues placed`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints `CLASH 45 47` as the only pair involving move 47 and no `UNKNOWN`; the model check names no word outside the rubric; step 6's scan prints `SCAN: clean`.
