# Enumeration after code-check round 3 (#315), 2026-12-14

Round 3 found defects inside earlier fixes (the open decision written after round 1 named one of the stale PCIC lines;
the rows-changed sentence no longer matched round 1's added fix), so the loop ends on an enumeration, not a quiet round.

**Mechanism (round 3's):** copies of a fact this pass changed were fixed from a list in the plan ("the places the wait
is written", the `in-flight` label), never checked against a search of every copy later sessions read.

**The set, by construction:** for each fact this pass changed, every tracked file outside `planning/archive/` and every
open issue body (54, read 2026-12-14 at the enumeration), searched.

| fact changed | search | copies found | verdict |
|---|---|---|---|
| moves 24 and 25 no longer wait on PCIC's answer | `PCIC.?s answer`, `ask PCIC`, `mid-December`, `nothing is requested`, `no new request`, `wait(s/ing) on PCIC`, case-insensitive | `planning/backlog.md` 152, 648 (the new text); `CLAUDE.md` 94, 95; `research/README.md` 7, 9; `research/fwapg_mad_method.md` 80; `research/pcic_channel_scale.md` 18, 73, 75; `research/pcic_hydrology.md` 64; `research/pcic_scenarios.md` 12; bodies #240, #241 (rewritten), #4, #205 (consistent: reads may begin about mid-December), #67 (another question: a note about the hydrograph shape), #315 (the answer) | every copy outside `planning/backlog.md` and the umbrellas is named in `task_plan.md`'s open decision 1, with the move whose Touches covers it or none; nothing else stale |
| move 37 gains batch 50 and waits on 43 | `34, 36, 39`, `moves 34 and 36`, `37 waits`, `wait(s) on (move) 43` | backlog row 37, batch 50's section, #294 edit 2 | consistent; no other copy restates move 37's waits |
| moves 26 and 43's claim state | `parked`, `in flight`, `claimed` in the live text | the new `**Verified:**` clause; `progress.md`'s own park lines | consistent with #242's and #313's `in-flight` labels, PR #318 open, move 26's two build commits |
| the owner's answer on the five PCIC lines (round 4) | `#322`, `pull request of their own` in the live text and the open issue bodies | `task_plan.md`'s decisions; #315's body (`### Decided after the review, 2026-12-15`); #322's body | consistent: all three name the same five lines and "no backlog row changes" |
| #312 placed in batch 50 | `#312` | backlog 145 (Verified), row 50, batch 50's section (twice); #294's body | placed once, under batch 50 (`unplaced` lists #315, #316 and #317 only) |

**Round 3's fixes, claim by evidence:** option b's added clashes (moves 33, 37, 38, 40, 41 and 42) measured with
`lanes` on a scratch copy with the three files added to batch 26's Touches (34 already a wait); "four existing rows
change" against the diff of `planning/backlog.md` (rows 24, 25 and 37, and `## Order` row 27); batch 40's section in the
three sections named.

Round 4 (after `origin/main` brought move 43's merge): one finding, the owner's answer held only in the plan file; fixed by
filing #322 and writing the answer into #315's body, and added as a row above.
