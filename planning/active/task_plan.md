# Task: Backlog sweep 2026-12-07 (#305)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report; the owner's yes is the go, and the build writes the file, files the umbrellas and the research issue, and opens one pull request that closes this issue.

Sweep: 2 moves, 2 batches, 0 closures, 52/52 placed

## Decided at the gate

- No plan gate in this pane: the park was dispatched, so the owner reads this report at the plan gate, whose yes is the go. Explored and drafted 2026-12-07; the Plan review ran the same day (`review-plan.md`) and its corrections are folded in.
- Mechanism (decided here): move 41 shares lane P with move 36 (the archive) and move 42 lane Q with move 39 (the shared point), since each waits on that move. Model `sonnet` for both (the rubric's well-specified doc and small script work).
- Mechanism: batches 41 and 42 gain the files their moves' work in flight edits (move 39's branch and its plan's last phase; move 35's pull request, PR #304), as the 2026-12-04 pass did for move 33. The moves not yet started that edit those files wait on moves 35 and 39; the three pairs among moves 35, 36 and 39, all in flight, stay unordered, whichever merges second taking `main` in.
- Mechanism: the build reproduces the draft from `findings.md`'s `## Draft of the pass`, which holds every line this pass adds or replaces in `planning/backlog.md` (49 lines, checked line by line), since the draft written during exploration sits under one checkout's git directory.

- Answered at the plan gate, 2026-12-11 (the owner, issue body): 1, #301 placed as move 41; 2, the consolidate and re-verify issue for `research/station_water_temperature.md` filed.
- Corrected at the resume, 2026-12-11: moves 35 and 36 merged after the park (PRs #304 and #303), closing #279, #282, #292 and #293, and move 39 opened PR #306. So the four closures go to `## Closed and transferred` as closed since the report; batch 42's Touches stays as it is (its move is done, so it orders nothing) and no row gains 35 in `waits on`; move 42 drops 36 (its only tie to 36 was `CLAUDE.md`), move 41 keeps it (split from it); batch 41's added files are named from PR #306; the `**Verified:**` paragraph says what moved between the report and the go.
- Corrected in review, 2026-12-11: move 39's pull request (PR #306) merged during round 2, closing #296 and leaving #283 open until the air tree's upload; main merged in (row 39 ticked as main has it, rows 37, 38 and 40 keeping their wait on 39), #296 listed as closed, #283 placed as a single, the `**Verified:**` paragraph and #308's body brought up to it.

## The report

### Proposed closures

None. Neither issue read is done or superseded; #301's own "to decide first" line was put to the owner, who placed it (above).

### The moves and their batches

**Move 41, batch 47: the rest of the archived planning text.** Member: #301, split from move 36. Move 36's pull request (PR #303) rewords the eight archive READMEs that named an internal checker or its repository, as the owner chose at its gate. #301 is the rest: lines in the archived working and review records naming a checker or helper script or its repository (at least 115 lines in 61 files), local paths (at least 141 lines in 85 files), and uncounted classes (other internal tools by name, machine names, local config files, internal commands, some in READMEs). Touches `planning/archive/`, `planning/backlog.md`, `CLAUDE.md`. Gate (the owner's): reword at all, or let the new rule for archive READMEs stand; if reworded, which classes, and whether archives written later are in scope. A no at that gate closes #301 with the owner's words and the move is ticked with #301's address. Model `sonnet` (doc and convention edits). State `open`, lane P, waits on 33, 34, 35, 36, 37, 38, 39, 40.

**Move 42, batch 48: the shared point said in the catchment lib, the two trees' points compared.** Member: #302, filed by move 39. Once the catchment tree is uploaded, `scripts/segment_traits_lib.R` says the air build reads `trait_point_pipeline`; once both trees are uploaded, their `point_x` and `point_y` are compared segment for segment through `wet_catalog()` (expected: none differ). Touches the lib, `CLAUDE.md`, both trees' research files, move 39's point comparison lib and its test, a new `scripts/segment_point_trees.R` and its check report. Gate: the comment in the lib, which since move 39 is in both trees' code lists, so it stales both and each republish reruns its BUILD, or the sentence left to `CLAUDE.md` and the research files, where move 39's last phase puts it; the comparison standalone or built on move 39's lib. Model `sonnet` (well specified, one small script). State `**waiting** on the uploads of the catchment tree and of the air tree rebuilt by move 39, the owner's`, lane Q, waits on 33 to 41.

The Order rows, Touches lines and sections the build writes are in `findings.md`, `## Draft of the pass`; both rows' `headless` cell is `—`, since each has a gate.

### Ranked top three

1. **Move 36** (PR #303, open): every move not yet started that edits `CLAUDE.md` waits on it, moves 34, 37, 38, 40, 41 and 42 among them, and move 33 too.
2. **The owner's uploads**: move 28's blended publish BUILD (move 34 waits on it, and so 37, 38 and 40), the catchment tree, and the air tree once move 39 rebuilds it (move 33's PR #290 merges only after both, and move 42 waits on them); #44, #263 and #249 are marked done by hand on them.
3. **Move 26** (#242): open since 2026-11-28 with nothing in its way, lane B, clashing with no open move.

No issue named a failure that has happened again since it was filed, so the recurrence rule moves nothing.

### The lanes the pass makes

New moves: 41 waits on 33 to 40 and 42 on 33 to 41 (`CLAUDE.md`; the archive; the shared lib and research files), each open move keeping its place. Existing rows whose `waits on` changes, from batches 41 and 42's widened Touches: move 33 gains 39; move 34 gains 35 and 39; moves 37 and 38 gain 35 and 39; move 40 gains 35 and 39. Narrowed Touches: none. Left unordered: 35 and 36, 35 and 39, 36 and 39, all in flight.

### Research issue proposed (filed by the build on the go, placed by the next pass)

The research check flags eight files. Seven are the last pass's, each settled there (`runoff_prior_art.md` is #265's; six by words alone, organised by topic and verified since 2026-11-27). New: `research/station_water_temperature.md`, by words (3,017) and by age: its header date is 2026-10-06, and only its logger sections and duckdb note were re-verified since. #113 names the file for the duckdb note and #215 for the logger rows; neither covers the rest. Proposed, consolidate and re-verify: title and body in `findings.md`, `## Research issue body`.

### The placed count

The frozen set holds 52 open issues: 12 move umbrellas, 20 batch members (#301 and #302 placed this pass, in batches 47 and 48; #244, #258 and #265, members of ticked batch 33 still open, placed by batch 46), 19 singles, none closed or transferred, and #305, this pass's own, named on the `**Verified:**` line, which the coverage check exempts.

Public repo: the file, the umbrella bodies and the research issue's body are scanned before writing (all three read clean in exploration).

## Phase 1: Write the pass (on the go)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the git directory's `backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] Read the owner's answers (the issue body's `### Answered at the plan gate`) and record them under "Decided at the gate"
- [x] `/backlog-sweep` step 5: re-list against the frozen set and apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as a fact; then write into `planning/backlog.md` every block of `findings.md`'s `## Draft of the pass` where its heading says; the coverage check with `SWEEP_ISSUE=305`
- [x] If the owner closes #301 (not closed: placed as move 41, the owner, 2026-12-11): drop move 41 and batch 47, renumber move 42 to 41 and batch 48 to 47 (row, Order row, section, carry line, umbrella body), take 41 out of its `waits on` and its body, list #301 under `## Closed and transferred` with the owner's words, and say in the `**Verified:**` paragraph that it was closed
- [x] `/backlog-sweep` step 6: draft each umbrella body under the git directory after the go stamp, `UMBRELLAS` set to their count; draft the research issue's body there too under another name (not `umbrella_*.md`) and run the public-text scan on it beside the scan of the file and the umbrella drafts

## Phase 2: File, tick-check and lanes

- [x] Step 7: file the umbrellas through `--body-file` and, if the go keeps it, the research issue; write the umbrella numbers in place of `#9001` and `#9002` (Moves rows, Order rows, carry lines), and the research issue's number, or "not filed (the owner, <date>)", in the `**Verified:**` paragraph; the tick check on a copy; `lanes` on the file (it must print the waits above and no clash but the three in-flight pairs and those already there); the model check. If #301 was closed, comment the owner's reason on it.
- [x] Step 8 on this branch, never the default branch: `prwaits`/`unwait` for any row whose PR merged while the pass was open; commit "Backlog pass: 2 moves, 2 batches, 0 closures" (or the counts the go left); push the branch

## Phase 3: Review and the pull request

- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive` (its README names each check by what it does, as move 36's `CLAUDE.md` rule asks once merged), then `/gh-pr-push`, the PR body carrying `Closes #305` outside any code span, and `Closes #301` too if the owner closed it

## Validation

- [x] Tests pass (no code changes; none run)
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the coverage check reads every frozen issue placed; the tick check ticks every open move cleanly on a copy; `lanes` prints only the clashes named above; the model check reads every row in the rubric; the public scan reads the file, both umbrella bodies and the research issue's body clean.
