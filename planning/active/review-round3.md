## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, without their `|` table rows. Under "Rules that stand alone", only the headings, through the index.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff adds only Markdown under `planning/` and no R, shell or spatial code, so no index line names a tool, shape or pattern it uses.
- index, diff and changed files read from file.

## The mechanism behind round 1's finding

The pass changed facts that live in several hand-kept copies, and nothing derives one copy from another:

- the Moves table's `waits on` cells;
- the batch sections' prose explaining those waits;
- the `## Order` table's "why here" cells;
- the umbrella issue bodies (`Order:` lines and batch "Why here" paragraphs);
- the PWF files' report.

Editing one copy (move 45's row, #342's body) leaves the others stale unless every copy is listed and checked. That is code-check.md "Written data outlives the fix" (when a value changes, enumerate every artifact quoting it, issue bodies in every repo included, and verify each). It ends, as "A guard's scope, escape hatches, and remedies" prescribes, in an enumeration and not a quiet round. The enumeration follows.

## Every copy, checked (all hold)

Facts the pass changed:
- (a) which moves move 45 waits on;
- (b) which moves set the baseline's frame and logger pool;
- (c) the move count and the next move;
- (d) batch 58's members and gate.

`backlog_moves.sh` was run read-only (`list`, `next`, `unplaced`, `lanes`) on the worktree file. Nothing was written.

- **Moves row 45** (backlog.md:279): `34, 37, 38, 40, 41, 42, 44, 46`. The parser reads the same.
- **Moves row 46** (backlog.md:280): `open`, lane G, waits on `38`, `(2 issues)`.
- **`## Order` row 58** (backlog.md:346): members #351 and #348, count 2, gate "the owner's" with the same four choices as the section, headless `—`, and "before move 45 scores on the frame and the logger pool". This agrees with (a) and (b).
- **Order rows 54 and 55** name no moves, so there is nothing to go stale.
- **Batch 54 section** (backlog.md:1240): "as moves 37, 38 and 46 leave them". This is round 1's fix, and it matches #342's batch 54 "Why here" word for word.
- **Batch 55 section**: "keyed to the baseline's frame" names no moves.
- **Batch 58 section** (backlog.md:1297–1329): members `#351, #348`, carried by move 46, #353. It says it waits on move 38 and that move 45 waits on it. Its Touches and gate are identical to #353's body.
- **Batch 45 section (move 38)**: holds nothing this pass changed.
- **Batch 25 section (move 23)** (backlog.md:701–702): names moves 37, 38 and 45, and reaches 46 through 45, as accepted.
- **Singles, #325**: "Moves 44 and 45 wait on its merge" still holds, since move 46 does not wait on PR #337.
- **The 2026-12-19 `**Verified:**` paragraph**: "moves 44 and 45 still wait on PR #337" holds. It says nothing about move 45's move waits.
- **Earlier `**Verified:**` paragraphs** are dated records and are not rewritten.
- **#342 body**: the `Order:` line ("moves 34, 37, 38, 40, 41, 42, 44 and 46 … with 37, 38 and 46 the baseline's frame and holdout") matches row 45. Batch 54's "Why here" reads "moves 37, 38 and 46".
- **#353 body**: waits on move 38 (#295, PR #349), and "Move 45 (#342) waits on this move". The batch 58 Why here, Touches, gate and member table are identical to the backlog's. The issue is open.
- **#239 body (move 23)**: waits on 20, 31, 37, 38 and 45, and reaches move 46 through 45, as accepted. It is not edited by this pass (updated 2026-12-16).
- **#295 body (move 38)**: no fact this pass changed appears there. Its 2026-12-17 decision (NHG_01FW014 left unplaced, its record too short to score) agrees with batch 58 ("no complete growing season, so no score moves").
- **Move count and next move**:
  - `list` ends at move 46, which agrees with the commit subject "1 moves, 1 batches".
  - `next` is `/planning-init #295`, the move task_plan.md ranks first.
  - `unplaced` is empty.
  - No copy in the file or the PWF states a move total.
- **task_plan.md**:
  - The report says move 45 "`waits on` gains 46".
  - The #342 edit it states is the two sentences now in the body.
  - "moves 40, 41, 42, 44, 45 and 46 wait on it [move 38]" is true of each move named.
  - The placed count adds up: 22 + 2 + 20 + 8 + #352 = 53. The 20 singles were recounted from the file, and the 53 against `## Frozen set`.
- **findings.md**: its "The pass as drafted" diff predates round 1 and so lacks the batch 54 hunk. It is labelled as the draft step 5 applied, a record and not a statement of the current file.

## Premises re-read (all hold)

- **Pull requests**: PR #337 and PR #349 (head `295-backlog-move-38-the-temperature-baseline`) are open. PR #350 merged on 2026-12-18.
- **Open issues**: 54 (the frozen 53 plus #353). `origin/main` has not moved past 4d4a5161.
- **On main**:
  - `scripts/segment_traits_lib.R`'s code list names `scripts/temp_baseline_traits.R` and `data/checks/temp_baseline_frame.txt`.
  - `data/checks/channel_temp_compare.txt` names frame `df0de9be8a` and 209 stations.
- **On move 38's branch**: `scripts/temp_baseline_loggers_rule.R` fixes `tbl_series_md5` and `tbl_gauge_frame` (`df0de9be8a`), and states that a run on any other input is an amendment.
- **#348's table**: the 0.06 km² trickle at 78 m, and "the named river was the 8th" of `place`'s candidates.
- **#351**: three of 209 gauges, IDs 08MH141, 08KH006, 08NM050.
- **Private facts**: none in the added text.

## Clean
No issues found.

index, diff and changed files read from file
