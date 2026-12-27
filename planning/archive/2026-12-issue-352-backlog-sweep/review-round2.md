## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, without their `|` table rows. Under "Rules that stand alone", only the headings, through the index.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff adds no R, shell or spatial code, only Markdown under `planning/`, so no index line names a tool, shape or pattern it uses.
- index, diff and changed files read from file.

## What was checked (all held)

- **Parser.** I ran the backlog parser, `backlog_moves.sh`, read-only on `planning/backlog.md`:
  - `list` reads move 46 as `open … G 38 fable then opus`, and move 45 as waiting with `…, 44, 46`.
  - `unplaced` is empty, and `next` is `/planning-init #295`.
  - `lanes` shows no `UNKNOWN`. Move 46's only `UNORDERED` clashes are the four accepted in round 1.
  - On a scratch copy I ticked #295, #299, #307, #308 and #353 in turn, each with a placeholder PR URL. `next` moved as the waits say, and the worktree file stayed byte-identical to HEAD.
- **Round 1's fix (backlog.md:1240).** It now reads "as moves 37, 38 and 46 leave them". That matches #342's batch 54 "Why here" and its `Order:` line ("moves 34, 37, 38, 40, 41, 42, 44 and 46 … with 37, 38 and 46 the baseline's frame and holdout"). Nothing else in the file still names "moves 37 and 38" as leaving the frame for move 45.
- **Move 23.** The kriging section (backlog.md:702) names moves 37, 38 and 45, and reaches move 46 through 45, as accepted.
- **#353's body against the backlog.** The "Why here" matches batch 58's prose word for word. The Touches line and the gate match too, with the gate under the issue template's own heading. The member table names #351 and #348, whose titles match. The issue is open.
- **Premises, checked against origin/main and origin/295-backlog-move-38-the-temperature-baseline (PR #349):**
  - The placement file on main has NHG_01FW014 placed by `nearest` at 78.3 m. On the branch it is `FALSE`, with the reason.
  - #348's table gives the trickle as 0.06 km² and the named river as the 8th candidate.
  - `scripts/temp_loggers.R` on the branch takes `rg_snap_candidates` (5) from the regulation rule and holds a `checked` list.
  - The logger lib reads `routed_own_line_sql` (`tbl_segments_sql`, `own_line`).
  - The logger rule fixes `tbl_series_md5`, with the placement file among the files it covers, and `tbl_gauge_frame`. The rule's header says an amendment moves the commit the script names (`rule_commit` in `scripts/temp_baseline_loggers.R`).
  - `scripts/segment_traits_lib.R` on main names `scripts/temp_baseline_traits.R`.
- **Touches paths.**
  - 13 of the 17 paths exist on `origin/main`.
  - The four logger-pool paths exist only on PR #349's branch, as accepted, since move 46 waits on move 38.
- **Numbers.**
  - Open issues now number 54, which is the frozen set's 53 plus #353, filed by this build.
  - PR #350 is merged. PR #337 and PR #349 are open.
- **Private facts.** None found. fwapg (a public fork) and knowledge are public repos. No host, port or local path appears in the added text.
- **Sentences elsewhere that the new order could falsify.** I grepped every mention of moves 38, 45 and 46, batches 54 to 58, #342 and #353, and the earlier Verified paragraphs. None is contradicted by move 46 sitting before move 45.

## Clean
No issues found.

/Users/airvine/Projects/repo/wet-352/planning/active/review-round2.md
