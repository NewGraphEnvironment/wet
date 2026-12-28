# Task: Backlog sweep 2026-12-27 (#391)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session read the issues and parks the report below as its plan; the build writes the file, files three umbrellas, comments no closure (there are none) and opens one pull request that closes this issue.

Sweep: 3 moves, 3 batches, 0 closures, 40/40 placed

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2026-12-27). The placement is the sweep's own, by its rules (batch by shared files and cost; an issue split from a move joins another one). Nothing here needs the owner before the build; what each new move needs from the owner is asked at that move's own plan gate.

- **#76 and #334 leave the singles for a move.** The owner left #76 for the next HYDAT release's refit on 2026-10-27, and #334 was filed to ride the next province run. That release is out, and #389, filed on 2026-12-26, needs the same rescore, so there are now three issues for one refit. Whether and on which release to refit is still the owner's, at that move's gate.
- **#387 is a waiting move, not a single:** the rebuild it asks for is known file by file. Its wait is written in words, since a public plan names other repositories' work in words, so each pass reads it by hand.

## The report

### Proposed closures

None. Every ask of #387, #388 and #389 is open, and no older issue's premise was seen to have moved.

### The moves and their batches

- **New move 52, batch 66: a segment's own depth of runoff, measured (#388).** Free to start; model opus (multi-file code with real design choices). Since move 50, a segment partway up a river publishes its polygon's depth of runoff over its own area; this measures how far that depth is from the segment's own. It needs no province run. Gate, the owner's, twice: at the plan, how large a difference is worth a rebuild; once measured, whether the flow tables should carry the segment's own depth. The Plan review found that a yes had nowhere to go: it is now placed with or ahead of the first rebuild, and both later gates ask about it.
- **New move 53, batch 67: the next refit (#389, #76, #334).** Waits on moves 44 and 52; model fable then opus (a registered acceptance rule, and a wrong choice is a published product built again). One refit takes three things that each need the stations file, the province run or every score made again: 11 calibration gauges on the area above them, 08KD006's new snap, and wording in files that are hashed. Gate, the owner's: which release, the database change #76 needs, the climate used at those gauges, which scripts move to the newer release, what shares its rebuild, and the upload. From the Plan review: that database change, a separate measure of what #389 does to the fit, where the new area comes from, the gauges listed again after move 44, the files the rebuild makes stale, and a gate written as questions.
- **New move 54, batch 68: routed PCIC's flow at the segment (#387).** Waiting on the fwapg fork's change to how a segment's share of local flow is made, and on move 52; model opus (the rule is written and tested for the balance, and this extends it). Gate, the owner's: the default source made again, what shares its rebuild, the upload, and deleting the catchment tree's earlier parts. From the Plan review: the station statuses that rest on the default flow, and twelve files.

**No fold, and no existing row changes.** The three issues were split from move 50, which is done. Moves 44 and 51 are claimed with their plans parked, so neither takes a fold; moves 23 and 45 are the temperature model and share one research file with move 54, beside the two index files.

### Ranked top three

1. Move 52: the one move free to start, and moves 53 and 54 both need its answer.
2. The owner's answers to move 44's seven open decisions: moves 45 and 53 wait on that move, and move 23 on move 45.
3. The fwapg fork's change that move 54 waits on: until it lands, routed PCIC's flow is over 5 % too high on about 21,000 segments by a first estimate, and it is the default on 33,314 of the 53,833.

No issue names a failure that recurred since it was filed.

### The waits

No move was waiting when this pass began, so none is met and none is read by hand. Move 54 is the first, by hand. Of the singles that wait on something outside this file, #232's archive is unchanged (header dated 2023-06-09, read 2026-12-27) and the open work #111, #137 and #246 wait on is still open.

### What claimed branches already build

Moves 44 and 51 are claimed, and each branch holds only its plan. Neither names #387, #388 or #389. Move 51's plan will file two issues of its own when it is built, for the next pass to place.

### The lanes the pass makes

- `44 53`: ordered; move 53 needs move 44's snap rule. `52 53` and `52 54`: ordered; both need move 52's answer.
- `53 54`: unordered. They build the same tables, and neither needs the other. Each one's gate asks whether one build and one upload carry both.
- `44 54`: unordered, on the comparison article's bundle, the station regulation table and the station join. `45 54`: unordered, on one research file. `51 52`, `51 53` and `51 54`: unordered, on the publishing notes and, for 53 and 54, the publish scripts; move 51's parked plan publishes nothing and edits none of the publish scripts, so what stays shared is small. Whichever merges second brings main in.
- No existing row's `waits on` changes, and no older batch's Touches line is narrowed.

### Orders outside the moves

No track or single edits a new move's files but #113 and #67, each in one research file at most. No open pull request exists, so none overlaps.

### Research issues

None. The check flags eight files: seven by words alone, each settled by an earlier pass, and `research/station_snap.md` by age, which move 44's parked plan revises.

### For the owner to know

- HYDAT 2026-10-19 has no backup yet, and ECCC serves it only until its next release. Move 53 takes whichever release is served when it starts. Nothing is lost by that: the fit reads 1981 to 2010 only, so a later release brings revisions and no new years.
- Two issue bodies say something the code does not: #389 on where the fit's area comes from, and #388 on what one table lists. The build corrects both (`findings.md`, "Member bodies to edit").

### Umbrellas to file

Three, titles and heads in `findings.md` under "Umbrellas to file"; the rest of each body is printed from the batch section by script.

### The placed count

The frozen set is 40 open issues: 18 in batches (#223 in move 23; #316, #317, #319, #321, #335, #339, #345, #361 in move 44; #331, #332, #333 in move 45; #382 in move 51; #388 in move 52; #76, #334, #389 in move 53; #387 in move 54), 17 singles, 4 move umbrellas (#239, #341, #342, #385), and this sweep's own issue, #391, named on the `**Verified:**` line. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty. The record stays in `findings.md`
- [x] Read #391 and the coordinator's gate line for the go, then `/backlog-sweep` step 5 with `SWEEP_ISSUE=391`: the go's re-read, each line it prints applied; the draft is `planning/active/backlog_edits.py` over origin's file; then the coverage check
- [x] Step 6: draft the three umbrella bodies (`findings.md`'s heads, then the part printed from the file) after the go stamp, `UMBRELLAS=3`, then the scan over `planning/backlog.md` and the drafts

## Phase 2: File and record

- [x] Step 7: file the three umbrellas (`--body-file`); write their numbers in place of `#90001`, `#90002` and `#90003` in the Moves rows, the `## Order` rows and the carry lines; then the tick check on a copy (every path passed explicitly), `lanes`, the model check, and the umbrella bodies against the file
- [x] Edit the five member bodies as `findings.md` drafts them
- [x] No closure comments: the report proposes none
- [x] Step 8 on this branch, never the default branch: commit `planning/backlog.md` ("Backlog pass: 3 moves, 3 batches, 0 closures")
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [x] Step 8's re-read with `MODE=push` before each push

## Phase 3: Close out

- [x] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived `findings.md` (`FROZEN=`); the PR body carrying `Closes #391` outside any code span (no closures to close)

## Validation

- [x] Tests: none run here, since no code changes (`planning/` only); the pull request's checks run them
- [x] `/code-check` run over the branch: five rounds, ended by enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: the coverage check prints all 40 frozen issues placed; the tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints the pairs above and no `UNKNOWN`; the model check names no word outside the rubric; the scan prints `SCAN: clean`; `backlog_edits.py` over origin's file gives the draft, and refuses its own output.
