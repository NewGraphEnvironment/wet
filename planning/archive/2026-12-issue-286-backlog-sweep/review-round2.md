# Code check, round 2 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3 under `## Mechanisms` (table rows skipped); of the 25 other headings, none read in full (the diff is planning text; "Do not write to an artifact a human is testing on" and "Documentation Staleness" weighed from their index lines).
- code-check-r.md: no section read (no heading names a tool, shape or pattern this diff uses: the diff is Markdown planning text and GitHub issue bodies); 136 not read.
- code-check-shell.md: no section read, for the same reason (the backlog parser was run read-only, `tick` on copies outside the repo); 77 not read.
- code-check-spatial.md: no section read, for the same reason; 101 not read.

What was run: the backlog parser's `list`, `free`, `next`, `lanes` and `unplaced` on the tree at 190c0910 (origin/main d722b77e is an ancestor), and `tick` for #280, #291–#295, #239 and #267 on copies; every backticked path in batches 39–45 against origin/main (all exist but the "a new" files and prose spans); the frozen set against the open issues (only #286 unplaced, exempt; five new umbrellas the only additions); the states of #251, #266, #269, #270 and PRs #287–#289 (each as the Closed entries say); the bodies of #239, #267, #276, #253, #279, #280, #282–#285 and #291–#295, and the edit histories of the umbrellas this pass edited; the #282 counts at 05072d9 (8 READMEs; 66 lines in 43 files; 54 path lines, all reproduce). Round 1's four fixes hold (move 31's merge is reflected; batch 40's gate names "coverage or channel-scale"; batch 43 lists `CLAUDE.md` and moves 29 and 34 wait on 36; the resume block uses placeholders). Every CLASH `lanes` prints between open moves is ordered by a wait (38 against 34 through 37).

## Findings

- **[severity: bug]** GitHub #280 body (edited by this pass at 2026-12-05T19:47Z) — the edit removed the `## Decisions` / `### Answered at the plan gate, 2026-12-05` section that move 33's own session had written at 17:33Z: decision 1 (the table's key, option a) and decision 2 (option a: build to the PR now, merge only after both trees' uploads). The current body has no Decisions section; the edit history shows it in the 17:33Z revision and gone from the 19:47Z one. The pass rewrote the body from its parked draft rather than from the live body. The owner's recorded answers are gone from the issue the next session reads. Restore the section from the 17:33Z revision.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: bug]** planning/backlog.md:162 (move 33's row), :841–858 (batch 41), :953 (#249's single) — batch 41 (#283) was added to move 33 after that move was already in flight. #280 has carried the `in-flight` label since 2026-12-05T07:48Z, and PR #290 (opened 18:52Z, before this pass edited #280) says "Closes #280" and "Closes #274" and carries batch 38 alone: none of `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `scripts/segment_traits_lib.R` or `research/air_temperature_segments.md` is among its files. When #290 merges, #280 closes, and `tick #280` (run on a copy) prints `TICKED move 33 (#280): batches 38, 41`, so #283 is left open in a ticked batch. Its owner-decided hold (merge after both uploads) also rules out batch 41's gate option "with batch 38, before the air tree's upload with a BUILD rerun", and line 953's "Batch 38's gate asks whether the loader lands before or after that upload" was answered on 2026-12-05. task_plan.md:13 and :33 base the fold on "Move 33 is unclaimed", which was false by the go. #283 needs a move other than 33, or #290 must stop closing #280.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: bug]** planning/backlog.md:788 (batch 38's Touches) — it leaves out files move 33's work edits, so `lanes` reports FREE where there are clashes. Batch 38's own text (line 785) says the `CLAUDE.md` sentence about the loader is corrected, and PR #290 edits `CLAUDE.md`, `research/discharge_publish.md` and `research/catchment_traits_segments.md`. `lanes` prints `FREE 29 33`, `FREE 33 34`, `FREE 33 36`, `FREE 33 37` and `FREE 33 38` although all five of those moves list `CLAUDE.md`, and `FREE 33 35` although batch 42 (move 35) lists `research/discharge_publish.md`. No wait orders move 33 against any of them, and the owner's order for the moves sharing `CLAUDE.md` (36, 34, 37 and 38, 29) does not include it. Batch 41's Touches (line 853) likewise omits `CLAUDE.md`, whose catchment section names where the datum constant lives.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** planning/backlog.md:573–576 (batch 25, move 23) — the text still says move 23 waits "on move 31, which reruns the baseline's recovery and scores on the screened fill (#276), the path this kriging is scored through, and adds the logger pool it can be scored on too." Move 31 merged (PR #289) without #276 or #253; they are now moves 37 and 38. The row (line 152) now waits on 37 and 38, and #239's body was edited to say so, but the batch section the next session plans from still credits move 31 with the rerun and the logger pool and never names moves 37 and 38.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: security]** planning/active/review-round1.md:11 — the line names the internal (private) repository that holds the backlog parser, by name, in this public repository's committed planning text. This is the class #282 and move 36 exist to remove, added again by this branch. It also contradicts task_plan.md's gate bullet that "This pass's text names the internal repository and its scripts nowhere". Reword it to describe the tool by what it does, as the backlog's own new text does.
  - **Rule:** none

index, diff and changed files read from file
