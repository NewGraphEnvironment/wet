# Code-check round 1: #286 backlog pass (branch diff against origin/main at 283b6655)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); no `## Rules that stand alone` or Security heading applies to a planning-text diff beyond "Documentation Staleness", read.
- code-check-shell.md: none of its headings names a tool or shape this diff uses (the diff is planning text; the shell parser it feeds was run, not changed); 0 read, all skipped.
- code-check-r.md: none applies (no R changed); 0 read, all skipped.
- code-check-spatial.md: none applies; 0 read, all skipped.

What was checked: every backticked path on the five new Touches lines exists on origin/main, except `R/wet_zone_soft.R`, which is on move 28's branch as the text says; soul's `backlog_moves.sh` `list`, `lanes`, `free`, `next`, `unplaced` and `tick` (on copies, for #280, #291, #292, #293) all read the file; the Order table's 45 rows are all seven cells; #291, #292, #293, #280 and #267 match the file but for finding 2; the counts (47 open at 2026-12-04; eight READMEs, 66 lines in 43 files and 54 `/Users/` lines at 05072d9), the cited script lines (`air_publish.R:208-209`, `segment_traits_lib.R:23`, `air_code_files`, `trait_code_files`, `wally_compare.R:104-111`, `runoff_products_compare.R:122-128`, `wb_share_snow.R`'s set-aside guard, `chinook_sites_data.R`'s Gosnell digest check), the research headings ("By basin size", "The dry interior"), the research files' verified dates, the margin/headwater gate arm on main and move 28's branch, move 28's branch touching no bundle, the air report's unreadable live manifest, and PR #287 (merged, closes #270, #249 open until upload) all hold.

## Findings

- **[severity: bug]** planning/backlog.md:105-107, planning/active/task_plan.md:7 and :76, planning/active/findings.md "At the go" — the branch is behind origin/main by move 31's merge, and the pass's "47/47 placed" and "None was left open in a ticked batch" stop holding once it is merged. PR #289 (move 31) merged at 07:54Z on 2026-12-05, six minutes after this branch's merge of origin/main (85993bc6, 07:48Z) and about twelve hours before the pass commit and the three umbrellas (19:46Z), closing #269 and #251. The go's re-list recorded only `GO-CLOSED: #270`. origin/main (f706c2d9) now ticks move 31 and batch 36 ("Carried by #276 and #253, each its own pull request naming move 31"), so #276 and #253 are open in a ticked batch with no move carrying them, the situation this pass resolved for #249 by placing it as a single. Merged (`git merge-tree` is clean), `backlog_moves.sh unplaced` over the open issues reads `#253` as unplaced; #276 passes only by an incidental mention in batch 25's prose (merged file line 568), not by any move. The Verified paragraph's "at the go" sentence also names move 32's merge but not move 31's. Before the PR, merge origin/main and place #276 and #253 (or say they are left for the next pass), and correct the counts.
  - **Rule:** none

- **[severity: bug]** planning/backlog.md:829 — batch 40's Gate says "a rerun of the coverage report moves the PCIC research files moves 24 and 25 also edit". The coverage report's findings are `research/pcic_scenarios.md` (move 25's batch 27 Touches) and its figure `research/pcic_coverage.png`; the file move 24's batch 26 edits is `research/pcic_channel_scale.md`, which only the channel-scale report moves (`lanes`: `CLASH 24 34: research/pcic_channel_scale.md`, `CLASH 25 34: research/pcic_scenarios.md`). The same section's body (line 824) and #291's batch 40 gate both say "the coverage or channel-scale report"; the gate line drops the half that justifies move 24's wait on move 34.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:877 and :881 — batch 43's gate names `CLAUDE.md`'s working conventions as one place the "keep new archive READMEs to that wording" rule may be written, and task_plan.md's report says move 29 also edits that file, but the Touches line holds only `planning/archive/`. `lanes` prints `FREE 29 36` and `FREE 34 36`, though moves 29 (batch 33) and 34 (batch 40) both list `CLAUDE.md`, and move 36 waits on nothing. If the gate picks `CLAUDE.md`, the clash is hidden from the lanes check and from `free`, which offers move 36 now.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: security]** planning/active/progress.md:13, :17 (and the relative worktree path on :19) — the parked resume block holds a home-relative local checkout path in this public repo's committed text, the kind of line batch 43 (#282) counts and the public-repo rule keeps out. It is the planning tool's standard resume block (earlier archives carry the same), but `/planning-archive` will add these lines to `planning/archive/` too, and review-plan.md:41 states the notes hold no local path. Reword or drop the path before archiving.
  - **Rule:** none

index, diff and changed files read from file
