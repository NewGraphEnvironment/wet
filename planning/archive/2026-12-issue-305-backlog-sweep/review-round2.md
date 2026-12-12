# Code check, round 2: branch 305-backlog-sweep-2026-12-07 against origin/main 7b495ce8

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, evidence blocks and `|` rows skipped). Not read: the H3s under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none of whose index lines names a tool or shape this diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff changes only Markdown under `planning/`, and no index line names a tool, shape or pattern it uses (all their headings unread).

## Verified (no finding)

- Round 1's fix: `planning/active/` holds no home or absolute path, no host or machine name, and neither the scanner's script name nor the dispatcher's name (grep over all six files). The reworded sentences in `findings.md`, `review-plan.md` and `task_plan.md` read correctly.
- Parser on the branch file: `list` reads every row; `lanes` gives clashes among moves 33, 34 and 37 to 42 that are all ordered by a direct wait except 34/38 (through 37, accepted), plus the five accepted clashes of moves 23 to 25; no `UNKNOWN`.
- Batch 41's seven added Touches equal PR #306's final file list (less `NEWS.md`). Batch 48's gate "where move 39's pull request puts it" holds: main's `CLAUDE.md` and `research/air_temperature_segments.md` now say the air build sources the constant from `scripts/segment_traits_lib.R`.
- #307's and #308's waits lists equal rows 41 and 42; #309's body agrees with `findings.md`'s draft.

## Findings

- **[severity: bug]** planning/backlog.md:115, :121-122, :186, :872, :1043 (the `## Closed and transferred` block); issue #308's body — the branch is stale against `origin/main`. PR #306 (move 39) merged at 2026-12-11T23:16:41Z, closing #296, and main ticked move 39 at 6a3c8565, both after this branch's last pass commit (e46b5fa2) and one minute before the round 1 commit. On the branch, row 39 is still `- [ ] ... open`, the carry line at :872 is unticked, and the `**Verified:**` paragraph says "moves 33 and 39 are in flight (PRs #290 and #306)", that PR #306 "still does" source the lib, and "re-listed at the go on 2026-12-11 against 48". Today 47 of the frozen 52 are open. #296 is in the frozen set and closed since the report, but `## Closed and transferred` does not list it, though the pass lists #292 and #293, the umbrellas of the moves that merged. `free` on the branch file still offers `/planning-init #296`. #308's body says the lib is shared "once move 39's pull request, PR #306, merges", which is no longer true. `git merge-tree HEAD origin/main` conflicts in the Moves rows 37 to 40. The resolution must take main's tick for row 39 and keep the branch's widened `waits on` for rows 37, 38 and 40. Neither side alone is right: the branch has 39 unticked, and main lacks the added 39 waits. Once merged, rerun step 8's `prwaits`/`unwait` and the coverage check. Then update the `**Verified:**` paragraph, add #296 to `## Closed and transferred`, and edit #308's body. Also note that #283, batch 41's member, is still open after the tick: PR #306 closes only #296. Like #244, #258 and #265 at the last pass, it is now an open member of a ticked batch, and the coverage check should say where it is placed.
  - **Rule:** code-check.md "The probe is broken before the world is" (**Fetch the authoritative copy of anything a claim rests on**; **Write the numbers last**, against the final tree), and "A fix lands in one of two callers that share a harness" (a merge of the default branch: grep main's added lines)

- **[severity: fragile]** planning/active/progress.md:8 — round 1's rewording deleted the `### Resume` block, but the line above still says "paste the block under ### Resume". That points to a heading the file no longer has. The paragraph at :10 now records what the resume did, so this line reads as a dangling instruction once the file is archived.
  - **Rule:** none

- **[severity: fragile]** planning/active/review-round1.md:12 — names the private repository's internal backlog parser by its script name. That is the class round 1 flagged and fixed in the other plan files ("internal tools ... named by name", which #301 counts), and `/planning-archive` will move this file into `planning/archive/`. The impact is low, because `planning/backlog.md` on main already names the same script in its "How to use this file" text, which is #301's scope. Still, reword it ("the backlog parser") for consistency with the round 1 fix.
  - **Rule:** none

index, diff and changed files read from file
