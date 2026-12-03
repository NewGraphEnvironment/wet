# Code check, round 1: backlog sweep pass (#255)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness". No other heading names a tool, shape or pattern this diff uses (the diff is planning markdown only); the rest were not read (about 40 headings).
- code-check-r.md: no heading read. None names a tool or pattern this diff uses (no R, roxygen, testthat, duckdb or data layer code changed).
- code-check-shell.md: no heading read. The diff changes no shell; the backlog parser was only run read-only.
- code-check-spatial.md: no heading read. No spatial code or data in the diff.

## What was checked

- `backlog_moves.sh` `list`, `lanes`, `next` and `free` on `planning/backlog.md`: all rc 0, no REFUSE, no UNKNOWN. The five clashes it prints (12/28, 12/29, 20/23, 20/31, 23/31) are each settled in the later move's `waits on`.
- `unplaced`, fed every issue open on GitHub now (46: the 40 frozen plus #265 to #270), prints only #255, the sweep itself.
- `tick` on a scratch copy for #242, #189 and #266 ticks batches 30, 14 and 32 and nothing else. The ticked batch 29 under the still-open move 26 does not get in the way.
- Every row in the Moves table (34 rows) and the Order table (39 rows) has 7 cells, the same as its header. Each batch section 1 to 37 opens with a "Carried by move N, #U" line, and its tick state matches the move: open for moves 12, 20, 23 to 26 and 28 to 32, ticked for the rest, and batch 29 ticked by hand for PR #250.
- Issue counts in the Moves table match the members listed: move 12 has 1 (#261); move 20 has 3 (#224, #222, #247); move 26 has 1 (#227); move 28 has 2; move 29 has 3; move 31 has 2; move 32 has 1. The batch numbers in the Moves, Order and batch sections agree. The placed count in task_plan.md comes to 17 + 6 + 16 + #255 = 40.
- gh, read-only: PRs #250, #254, #256, #257, #259, #260, #262 and #264 are merged. #226, #233, #181, #183, #184, #206 and #133 are closed. #265 to #270 are open, and each title is the first line of its draft file. Each live body equals its draft apart from a trailing blank line. The live bodies of #236, #239 and #242 agree with the file: #247 added, move 31 added to #239's wait, #232 moved out of #242. `in-flight` is gone from #189 and still on #242. fwapg#39 was closed on 2026-11-19, and fwapg#19 and cd#161 are open, as the file says. Every member issue the new paragraph calls "filed since the last pass" was created on or after 2026-11-27.
- No stand-in number (#9101, #9028 to #9032) is left in `planning/backlog.md` or in the filed bodies.
- Public-repo scan of the added lines and the three edited bodies for private repos, hosts, ports, tunnels and clients: one hit, below.

## Findings

- **[severity: security]** planning/active/review-plan.md:11 — The B2 entry names a private organisation repository outright while recording that the repository is private. `planning/` is public in this repo, so the line publishes the very name B2 says it took out of the new text. task_plan.md ("no private repository named") and the B2 entry itself both say the pass names no private repository; this line breaks that, and it will be archived as written. Fix: describe it as "a private repository" without the name. Not introduced here, and only for context: the four older **Verified:** paragraphs at the top of `planning/backlog.md`, and their copy in `planning/active/sweep/backlog_draft.md`, already name the same repository as the owner of the research check. The new paragraph avoids doing so.
  - **Rule:** none

No other defects found. The move, batch and wait facts, the counts, the parser's view of the file and the filed issue bodies all agree with GitHub and with each other.

index, diff and changed files read from file
