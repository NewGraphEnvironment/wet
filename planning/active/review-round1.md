# Code check, round 1: branch 305-backlog-sweep-2026-12-07 against origin/main 7b495ce8

## Checklist read

- code-check-python.md: in full (not relevant: the diff holds no Python).
- code-check.md: the prose of `## Mechanisms` read for "A guard that fails toward pass" and "A fixture that cannot reach the failure mode" in full, and the remaining twelve Mechanisms H3s by heading and opening paragraph ("One fact derived twice" and "Written data outlives the fix" the ones that bear on a counts-and-claims file); "Documentation Staleness" from the index. Not read: every other H3 under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs` (none names a tool or shape this diff uses).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read. The diff changes only Markdown under `planning/` (no R, shell, SQL or spatial code), so no index line names a tool, shape or pattern it uses; all of their headings unread.

## Verified (no finding)

- PRs: #290 open (closes #274, #280); #303 merged 2026-12-07 (closes #282, #293); #304 merged 2026-12-11 (closes #292); #306 open (closes #296). Issues #279, #282, #292, #293 closed; #301, #302, #305, #307, #308, #309 open with the titles the file gives. #279 was closed by hand two minutes after #304 merged, with a comment saying it was done in #304; the file's "by PR #304 (batch 42)" follows the section's established wording for that case.
- `backlog_moves.sh` reads the branch file: `list` parses every row (41 and 42 with model `sonnet`), `free` gives #242 and #296, `next` gives #242, `unplaced` prints nothing, `prwaits` nothing. `tick` on a scratch copy ticks moves 41 (#307, batch 47), 42 (#308, batch 48), 33 and 39 cleanly.
- `lanes`: every clash among moves 33, 34 and 37 to 42 is ordered by a direct wait, except 34/38, ordered through 37 (38 waits on 37, which waits on 34; that row's waits on 34 predates the branch). No clash of 41 or 42 with moves 23 to 26; no `UNKNOWN`.
- Batch 41's added Touches equal PR #306's file list (less `NEWS.md`, left out by the file's convention): the compare script, lib and test, `CLAUDE.md`, `research/catchment_traits_segments.md`, the #296 archive and the point comparison report: seven, as the line says. PR #306's diff sources `scripts/segment_traits_lib.R` from `scripts/air_publish.R` and adds it to `air_code_files`, as the `**Verified:**` paragraph and batch 48 say.
- #307, #308 and #309 bodies agree with `findings.md`'s drafts as corrected at the resume (36 dropped from #307's waits list and stated as followed, merged; "once move 39's pull request, PR #306, merges" in #308; waits lists equal the Moves rows). #305's body holds the two answers the task plan records.
- #309's claims: the research check prints `words=3017 ... verified=2026-10-06 FLAG words age` for `research/station_water_temperature.md`; its section names and the three re-verified dates match the file's header; the six files it names exist; #219 is PCIC's water temperature at the gauges.
- Frozen set: 52 entries; today's open list is 51 = 52 less #279, #282, #292, #293, plus #307, #308, #309; every open issue appears in `planning/backlog.md` (#309 in provenance only, as the paragraph says the next sweep places it).
- Park base 9018a94 is an ancestor of HEAD.

## Findings

- **[severity: fragile]** planning/active/progress.md:13, :17, :19 (also :5 and :51); planning/active/task_plan.md:11 and :61; planning/active/findings.md:21 — the Resume block writes local filesystem paths (a home-relative checkout path and a sibling worktree path), and the plan files name an internal scanner by its script name and an internal dispatch tool. These are exactly the classes #301 counts (local paths; internal tools and checkers named by name), in a public repo, and `/planning-archive` will move these files into `planning/archive/`, adding fresh instances to the very set move 41 (#307) exists to decide on. The new `CLAUDE.md` rule (from PR #303) covers only the archive README, so nothing later catches them. Reword before the archive commit: the checkout as "the main checkout" / "a sibling worktree", the scanner as "the public-text scan", the dispatcher as "the plan gate". (`review-plan.md`'s mentions are left alone, as accepted.)
  - **Rule:** none

index, diff and changed files read from file
