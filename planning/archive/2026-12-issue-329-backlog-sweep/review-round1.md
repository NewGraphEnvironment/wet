# Code-check round 1, branch review (#329)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), skipping `|` table rows and evidence blocks; under
  `## Rules that stand alone`, "Documentation Staleness" (the only one whose subject this diff, planning text and issue
  bodies, touches); 17 not read.
- code-check-r.md: no heading read; the diff holds no R code (0 of its headings apply).
- code-check-shell.md: no heading read; the diff holds no shell (0 of its headings apply). The parser's shape was
  checked by a re-parse of the file's tables, not by its rules.
- code-check-spatial.md: no heading read; nothing spatial in the diff.

Checks run against the tree at HEAD (6592fa57) and against GitHub, read only:

- Every open issue (60, `gh issue list`) against the file's placements (open moves' umbrellas, open batches' members in
  `## Order`, Singles, Closed and transferred): no issue placed twice that this diff placed; #44, #263 and #283 are under
  Closed and still open, to close by this pass's pull request (`task_plan.md` names the three `Closes` lines); #339 is
  placed nowhere, as `findings.md` "At the build" records (left for the next pass); #244, #258, #265 (carried by #297),
  #232 (batch 29 and a single) and move 8's count are as they were before this diff.
- Moves rows: seven cells each; Order rows: seven cells each, member counts equal to `#` counts, each tracking cell equal
  to its move's umbrella; batch sections 1 to 55 in order, each first line's move and umbrella equal to the Moves row,
  ticks in step.
- `waits on` against every overlap of `**Touches:**` between open moves: every overlap for moves 23, 42, 44 and 45 is
  covered one way or the other.
- Premises against the tree: `R/wet_temp_daily.R` line 20 to 21, `R/wet_station_daily.R` line 440, `R/wet_bcenv_daily.R`
  line 26, `sources = "hydat"` in both departure scripts, which reports name 08JC017 and 08NJ168, the site script's
  rule line (efc23f1, dc33a61, "HYDAT approved days only"), the donor cache key (the station sources folder and every
  `R/*.R`), seven site reports, every non-new path in batches 48 and 51 to 55, the three live builds in their tracked
  reports, b3561e0a and 02341dad on main, the eight moved cells in `data/checks/air_point_compare_2025.txt`, PR #337's
  `scripts/temp_flow_forms.R` and `scripts/temp_flow_lib.R`, #331's 70 stations, 144.9, 135.7 and 116, #319's 16
  stations: all hold.
- #308, #341 and #342 as live on GitHub equal the bundle's copies, blank lines aside.
- No host, machine, local path or private repository in the diff's added lines.

## Findings

- **[severity: fragile]** planning/backlog.md:1068-1070 (batch 48), and the same sentence in #308's body ("Why here") —
  "The 'not yet published' status lines of `research/air_temperature_segments.md` and
  `research/catchment_traits_segments.md` are rewritten for the uploads with it." At HEAD only the air file's status line
  (line 5) still says "not yet published"; the catchment file's status line (line 5) already reads "published on
  2026-12-15, its parts the live ones", rewritten by move 33's merge (PR #290), which main took after the plan was
  written. The plan's sentence ("Batch 48 also rewrites the 'not yet published' status lines of the air and catchment
  research files") predates that merge, and the build's corrections for move 33 (`task_plan.md` "At the build",
  `findings.md` "At the build") did not reach it. Move 42's planner is sent to rewrite a line that is already current;
  only the air file's status line is owed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:659-662 (batch 25's prose) and #239's body, against planning/backlog.md:220
  (move 23's `waits on`: `20, 31, 37, 38, 45`) — this pass added move 45 to move 23's `waits on` (open decision 2), and
  batch 54 and #342 say "move 23 (kriging) waits on this move", but batch 25's own prose still lists its waits as the
  network check, move 20 and moves 37 and 38, and move 23's umbrella (#239, not edited by this pass) says it "starts after
  move 20 ... and move 31 ... and after moves 37 and 38", naming no move 45. A session that plans move 23 from its
  umbrella, as the umbrella's own "Run `/planning-init <this issue>`" line sends it, reads a wait list without move 45, so
  its edit to `research/station_temperature_fill.md` can land before move 45's. The parser's `waits on` cell is right;
  the umbrella and batch prose disagree with it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

index, diff and changed files read from file
