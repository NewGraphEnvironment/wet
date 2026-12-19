# Task: Backlog sweep 2026-12-19 (#352)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan. The build writes `planning/backlog.md`, files one umbrella, edits move 45's, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 1 batches, 0 closures, 53/53 placed

## Decided at the gate

No plan gate in this pane (a coordinator-dispatched `park review`): the plan was drafted and parked for the coordinator's plan gate. Decided in the plan, as mechanism:

- #351 and #348 go together into one new batch, 58, carried by a new move, 46, which waits on move 38 and which move 45 waits on. Both correct what move 38's logger pool rule holds fixed (the gauge frame's key and one md5 over the series' files, the placement file among them), so one dated amendment and one logger pool rerun serve them. The first draft folded them into move 45; the Plan review showed that would make them wait on PR #337 and moves 40, 41, 42 and 44, none of which they need, while a move of its own still lands them before move 45 scores on the frame.
- #348 is not a single: its placement edit alone moves the series md5 move 38's rule holds (and turns move 38's logger lib test red until amended), which is the shared cost; its outside question is gated so it cannot hold the move.
- Move 46's model is `fable then opus`, as moves 38 and 45 (rubric: a plan for high-stakes work whose build is routine: a registered rule's amendment, and a frame change that stales the published catchment tree).
- No new research issue: the research check flags the same seven files the last pass found, each settled by an earlier pass.

## The report

### Proposed closures

None. No open issue's asks are all done on `origin/main` at 4d4a5161: since the last pass only move 24 merged (PR #350), which closed its own members, and PR #337 (#325) and move 38's PR #349 are still open. The review spot-checked #344, #317, #345 and #258 on main: each still open as asked.

### Moves and batches

One new move, one new batch:

- **Move 46 (new umbrella), batch 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream.** Members #351, #348. State `open`, waits on 38, lane G, model `fable then opus`.
  - Why here: both were found by move 38's build. #351: three of the frame's 209 gauges (08MH141, 08KH006, 08NM050) sit on segments `routed_own_line_sql` reads as off their watershed's own line, so they take another line's polygon's traits; two are side channels carrying under a fifth of their segment's observed flow, so the river's polygon may be the right catchment. #348: NHG_01FW014 ("Nadina River above Nadina Lake") is left unplaced by move 38; it has no complete growing season, so no score moves. Either edit is a dated amendment to move 38's logger pool rule once it merges, and one serves both. A frame change stales the published catchment tree (its code list names the frame script and report) and reruns the recovery, the baseline, the logger pool and the Bayesian alignment check.
  - Gate (the owner's, at move 46's plan): the three gauges kept on the river's polygon, reassigned or dropped, read beside how far each pool's scores move against a margin set first (the baseline rule's 10 °C-day displacement, or another); a frame change before the catchment tree's next upload with its BUILD rerun, or after it; the logger's stream from the holder's published sheet, a question to the holder only on the owner's word for its wording, and #348 closed or kept if neither settles it; a dated amendment to the logger pool's rule. `place` looking past its 5 nearest candidates is a count local to `scripts/temp_loggers.R`, not an amendment to the station regulation rule that registers the 5.
  - `## Order` row 58's `headless` cell: `—` (its gate is not empty).
- Move 45 (#342): batches unchanged (54, 55; 3 issues), still **waiting** on PR #337; `waits on` gains 46.

### Ranked top three

1. Move 38's pull request (PR #349, open): the move `backlog_moves.sh next` names, and the base both new issues correct; moves 40, 41, 42, 44, 45 and 46 wait on it.
2. Move 46 (new): free once move 38 merges, and move 45 (and through it the kriging, move 23) waits on it.
3. PR #337 (#325, air2stream with discharge, open): its merge frees moves 44 and 45 from their **waiting** state.

Move 40 (#299, GEOGLOWS scored at the gauges) is free beside move 46 once move 38 merges. No issue reports a recurrence this pass.

### Lanes the pass makes

`LANES-NEW` lines, all pairs with the new move 46:

- `CLASH 38 46` (move 38's logger rule, script, lib test and report, the alignment check, two research files, `CLAUDE.md`): ordered, 46 waits on 38, a real dependency (46 amends the rule 38 registers and extends its `checked` placement).
- `CLASH 45 46` (`research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, `CLAUDE.md`): ordered, 45 waits on 46, a real dependency (45 scores on the frame and the logger pool 46 may change).
- `CLASH 23 46` (`research/station_temperature_fill.md`): ordered, 23 waits on 46 through 45.
- `CLASH 40 46`, `CLASH 41 46` (`CLAUDE.md`), `CLASH 42 46` (`CLAUDE.md`, `research/catchment_traits_segments.md`) and `CLASH 44 46` (`CLAUDE.md`, `research/station_temperature_fill.md`): UNORDERED. Shared files only, so no wait: whichever merges second brings main in.

Existing rows: move 45's `waits on` gains 46. No older Touches line is narrowed.

### Research issues

None proposed: the research check flags `chinook_sites.md`, `discharge_publish.md`, `station_sources.md`, `station_temperature_fill.md`, `temperature_bayesian_alignment.md` and `water_balance_method.md` by words and `runoff_prior_art.md` by age, the same seven as the last pass, each settled by an earlier pass (`runoff_prior_art.md` is #265's, in batch 46).

### Umbrellas

**New, move 46.** Title: `Backlog move 46: The baseline frame's gauges off their own line, and the Nadina River logger's stream`

````markdown
**If we do it:** three gauges in the whole-station temperature baseline take their catchment traits from the right polygon, or are known to be fine as they are, and the Nechako logger NHG_01FW014 gets a stream, before the seasonal form and the candidate traits are scored on that frame. **If we never do:** those gauges' traits stay the river's polygon's, unexamined, under every later score, and the logger stays unplaced.

Order: `planning/backlog.md`, move 46. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on move 38 (#295, PR #349), whose logger pool rule it amends and whose `checked` placement it extends. Move 45 (#342) waits on this move, since its batches score on the frame and the logger pool.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 46, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream

**Why here:** Two corrections move 38's review found in what its logger pool rule holds fixed. #351: three of the 209 gauges the whole-station baseline's frame keeps (08MH141, 08KH006, 08NM050) sit on segments `routed_own_line_sql` reads as off their watershed's own line, so the stream-to-watershed lookup gives them another line's polygon and the frame takes their traits from it; the logger pool tests own-line for its sites and the gauge frame does not. Two of the three are side channels carrying under a fifth of their segment's observed flow, so the river's polygon the lookup gives may be the right catchment, and a side channel may have no polygon of its own; the catchment tree already keeps such segments' traits and flags them `other_line`. The batch first reads what each gauge's traits would be from the polygon of the stream it sits on (the province run's upstream means for those polygons, from the full run or a bundle cut to them) and how far each pool's scores move; only on the owner's choice does the frame's code change, which reruns the recovery, the baseline, the logger pool and the Bayesian alignment check, and stales the catchment tree, whose code list names the frame script and its report. #348: the Nechako logger NHG_01FW014 ("Nadina River above Nadina Lake") is left unplaced by move 38, its coordinates settling no stream; the batch finds the stream from the holder's site sheet or report, puts its segment in `checked`, reruns `place` and the series report. `place` reads the 5 nearest candidates by the station regulation rule's registered constant, and the named river was the 8th, so placing it there needs a count local to `scripts/temp_loggers.R`, not a change to that rule. The site has no complete growing season, so no score moves. Either edit changes what move 38's logger pool rule fixes (the gauge frame's key, and the md5 over the series' files), so the two land as one dated amendment, which moves the commit the logger script names, and one logger pool rerun. Records that name the frame as it stands (move 24's channel temperature report among them) stay as their own builds' record. Both issues name move 38's umbrella, so they join a move other than that one, and the move waits on move 38; move 45 waits on it, since its batches score on the frame and the logger pool.

**Touches:** each only where the gate's choices reach it: `scripts/temp_loggers.R`, `inst/extdata/temp_loggers/nhg_15053907_placement.csv`, `data/checks/temp_loggers_nhg_15053907.txt`, `scripts/temp_baseline_loggers_rule.R`, `scripts/temp_baseline_loggers.R`, `data/checks/temp_baseline_loggers.txt`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `scripts/temperature_bayesian_alignment_check.R`, `research/temperature_bayesian_alignment.md`, `research/station_temperature_fill.md`, `research/station_water_temperature.md`, `research/catchment_traits_segments.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder

**Decided at the gate (the owner's):** the three gauges kept on the river's polygon (as the catchment tree keeps `other_line` segments), reassigned to the polygon of the stream they sit on, or dropped, read beside how far each pool's scores move and a margin set first (the baseline rule's 10 °C-day displacement, or another); a frame change landing before the catchment tree's next upload, with its BUILD rerun, or after it; the logger's stream from the holder's published site sheet, a question to the holder only on the owner's word for its wording, and if neither settles it #348 closed with that reason or kept open; a dated amendment to the logger pool's rule moving its series md5, and its gauge frame key if the frame changes.

| issue | title |
|---|---|
| #351 | Three gauges in the temperature baseline frame sit off their watershed's own line |
| #348 | Settle which stream the Nechako logger NHG_01FW014 is in |
````

**Edited, move 45 (#342).** Title unchanged. Two sentences change, nothing else: its `Order:` line waits on moves "34, 37, 38, 40, 41, 42, 44 and 46 (`CLAUDE.md`; with 37, 38 and 46 the baseline's frame and holdout, which they rerun or correct first, and its research file)", and batch 54's "Why here" reads "the baseline's frame and holdout as moves 37, 38 and 46 leave them".

### Placed count

53 open issues frozen: 22 in open moves' batches before this pass and 2 placed by it (#351 and #348, batch 58), 20 singles, the 8 umbrellas of open moves, and #352, this sweep's own, named on its `**Verified:**` line. None closed, none transferred, none on a track; none left open in a ticked batch. Checked: `backlog_moves.sh unplaced` over the draft reads only #352.

public repo: the file and the umbrella bodies will be scanned before writing.

The backlog text this pass writes is in `findings.md`, "The pass as drafted", with the new umbrella as the stand-in `#9046`, replaced by its number at step 7.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5 (re-list against the frozen set, apply `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as facts; apply `findings.md`'s drafted diff to `planning/backlog.md`; the coverage check with `SWEEP_ISSUE=352`), then step 6 (draft the new umbrella's body and #342's edited body as `umbrella_*.md` under the git dir after the go, `UMBRELLAS=2`, and the scan)
- [ ] Step 7: file move 46's umbrella with the title and body above (changed only where the go changed them), write its number in place of `#9046` in the Moves row, the `## Order` row and batch 58's carry line (move 45's body names move 46 by its move number, so it needs none); edit #342's body; run the tick check on a copy, the lanes (fill move 46's lane from it) and the model read; no closure to comment
- [ ] Step 8 on this branch, never the default branch (open any move whose PR merged meanwhile with `prwaits`/`unwait`; commit `Backlog pass: 1 moves, 1 batches, 0 closures`)
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #352`, outside any code span

## Validation

- [ ] Tests pass (none touched: the pass changes only `planning/`)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proved by: step 5's coverage check (every frozen issue placed, #352 exempt), step 6's scan clean, step 7's tick check on a copy (every open move ticks cleanly) and lanes (no `UNKNOWN`, no `CLASH` the report did not name), and `backlog_moves.sh next` printing the move the report ranks first.
