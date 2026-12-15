## Checklist read

- code-check-python.md: the header and its first two rules read; nothing in it applies (the diff has no Python).
- code-check.md: the prose under `## Mechanisms`. Read closely: "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness" and "One fact derived twice". The other ten were skimmed for their rules only. No `## Rules that stand alone` heading names a tool or shape this diff uses; none read.
- code-check-shell.md, code-check-r.md, code-check-spatial.md: no heading names a tool, shape or pattern this Markdown-only diff uses; every heading skipped.

## The mechanism behind rounds 1 to 3

The pass chose the copies of a changed fact to correct from a list in its own plan. For decision 1 that list was "the places the wait is written": two state cells, two sections and two umbrella "Order" lines. For the claims it was the `in-flight` label. Each list was then checked against itself, never against an enumeration of every copy a later session reads. So the list and the real set agreed only where the author remembered: batch 40, #291 and #241's batch 27 for the PCIC wait (round 1, findings 1 and 2). The claims had the same gap one step over: the label stood in for the branch and pull request state (round 1, finding 3).

Checked this round, by enumeration rather than from the plan's list (2026-12-14, about 18:26Z):

- `planning/backlog.md`: every line naming PCIC, mid-December, bulk reads, a reply, or moves 24 and 25. Lines 152–153, 201–202, 255, 645–648, 659–662 and 896 and 901 are consistent with the clearing. Older `**Verified:**` blocks are history.
- All 54 open issue bodies, searched for the wait. #240 and #241 (their "Order" lines and batch 27's "Why here") and #291 (batch 40's "Why here" and "Decided at the gate") are consistent. #4 and #205 are accepted. #219, #294, #297, #299 and #313 carry no wait.
- The claims: #242 and #313 are labelled `in-flight`. PR #318 is open from move 43's branch. Move 26's branch carries two build commits past its parked plan and has no pull request. PR #290 is open. All of this matches the new `**Verified:**` clause.
- `backlog_moves.sh` `next` and `free` still name #242 and #313, and `list` reads rows 24 and 25 as `open` and move 37's `waits on` as `34, 36, 39, 43`.
- The tree: `CLAUDE.md` line 95 is accepted. The two findings below are the places this mechanism still reaches.

## Findings

- **[fragile] planning/active/task_plan.md:48-53** — Open decision 1 records only `CLAUDE.md`'s PCIC channel-scale bullet (line 95) as stale under decision 1. It misses three more copies of the rule that nothing goes to PCIC's disallowed paths before PCIC answers:
  - `CLAUDE.md` line 94, the `hydro_model_out` bullet: "the owner chose to ask PCIC how it would like bulk reads done before any new request there". It is loaded into every session, the plan sessions of moves 24 and 25 included.
  - `research/pcic_hydrology.md` line 64: "Until then wet makes no new request to a disallowed path". Line 94 cites this file.
  - `research/pcic_scenarios.md` line 12: "Until then nothing is requested".

  The two research files are in batch 27's Touches (move 25). Line 94 is in no batch's Touches. Move 24 runs first: move 25 waits on it, and batch 26 touches only `research/pcic_channel_scale.md` of these files. So move 24's plan is the first to settle "how PCIC's paths are read", under a standing `CLAUDE.md` rule that still forbids any request, and no move is set to correct that rule. Option (a), "leave it to move 25's plan", does not cover move 24. The fix stays inside this sweep's files: widen the open decision to name line 94 and the two research lines, and say move 24 plans before move 25. This is not the accepted line-95 item. Line 94 is a different bullet, and the plan does not name it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "One fact derived twice"

- **[fragile] planning/active/task_plan.md:82-84** — "Three existing rows change: ... and batch 26's and 27's sections drop the PCIC wait the same way." The sentence was written after the park, since it cites decision 1 (a), so the park-record exemption does not apply. It no longer matches the commit:
  - Four rows changed: Moves 24, 25 and 37, and `## Order` row 27's why cell.
  - Batch 40's section (line 896) was also rewritten.

  "Decided at the gate" (lines 32-37) lists every place correctly, so the plan now gives two different accounts of what the pass changed. It is the same curated list, counted before round 1's fixes.
  - **Rule:** code-check.md "One fact derived twice"

index, diff and changed files read from file
