# Code-check round 2, #329 (backlog sweep 2026-12-15)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 of 14, table rows skipped), plus "Documentation Staleness" under "Rules that stand alone"; the other 32 headings outside Mechanisms not read (no spreadsheet, PDF, security, YAML, URL or dispatch content in this diff).
- code-check-r.md: no heading read (0 of the index's headings apply: the diff changes no R, Rmd, roxygen, test or data file; it is markdown planning text and GitHub bodies). All headings not read.
- code-check-shell.md: no heading read (the diff has no shell code; I ran the backlog parser read-only myself). All headings not read.
- code-check-spatial.md: no heading read (no spatial code or data). All headings not read.

index, diff and changed files read from file

## What was checked

- Fix (a): `research/catchment_traits_segments.md:5` at HEAD says "published on 2026-12-15", and `research/air_temperature_segments.md:5` still says "not yet published". So batch 48 and #308's body are now right to name the air file alone.
- Fix (b): batch 25 (backlog.md:662-663), Moves row 23 (`waits on` 20, 31, 37, 38, 45) and #239's body all name the wait on move 45, and they agree.
- The parser (`backlog_moves.sh list`, `prwaits`, `lanes`, `unplaced`) reads every row as intended. Every Moves and Order row has 7 cells. Move 45 is `waiting` and opens on PR #337. Run against the live open-issue list, `unplaced` names only #339 (left for the next pass on purpose) and #329 (this sweep). Every clash the new moves make (23-45, 34/37/38/40/41/42 against 44 and 45) has a wait edge. The only clashes with no wait edge are 34-37 and 34-38, both from before this branch.
- Each open issue is placed exactly once (accepted tradeoff 4 aside for #232). Moves 44's and 45's `waits on` match #341's and #342's bodies, and move 33 has been dropped from both.
- Claims checked against the tree: `R/wet_temp_daily.R:20-21` ("the Peace and parts of the Kootenays"); `R/wet_station_daily.R:440` (08:00 UTC, local midnight); `R/wet_bcenv_daily.R:26` (the Peace and Liard drainages); `scripts/departure_site.R:280` and `scripts/departure_donors.R:120` (`sources = "hydat"`); the rule line naming efc23f1/dc33a61 printed in the 7 site reports; Corkscrew Creek = 08JC017 and Five Mile Creek = 08NJ168 in the tracked reports; the Touches paths all exist; the donor cache key covers `inst/extdata/station_sources`. Also: #331's 70 stations and 144.9 / 135.7 / 116.3; PR #337's `scripts/temp_flow_forms.R` and `scripts/temp_flow_lib.R`; the closure comments' a1f0a66c, cb9767d6 and 930a3e36 against the tracked reports; b3561e0a and 02341dad both on origin/main.
- 2026-12-16 in batch 25 and task_plan.md is the date of the issue's "Answered at the plan gate" subsection (UTC), not an error.
- No private fact (host, path, private repo) appears in the lines this branch adds or in the four bodies and three comments.

## Findings

- **[severity: fragile]** planning/backlog.md:1032-1033 (batch 46, move 40, open): "and moves 25 and 33 wait on it". Move 33 merged (PR #290, ticked on main at 9b641c7b) while move 40 is still open, so move 33 no longer waits on move 40. This is the same miss round 1 asked about: a sentence written before move 33 merged that the build's move-33 corrections did not reach. The build removed move 33 from moves 44's and 45's waits and their bodies, but not here. A reader planning move 40 would think it still has to leave room for move 33. Reword it to "move 25 waits on it", or note that move 33 merged first. (Moves row 33, a ticked row that still lists open moves 34, 37, 38 and 40 under `waits on`, is the same historical fact. The parser ignores it once a row is ticked, so it is harmless.)
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/backlog.md:299 (Order row 48, "why here") and #308's body ("**Why here:** both asks wait on the two trees' uploads and read both published trees"): this is still present tense. The same pass records the uploads as landed (backlog.md:169, :1067; #308's Order line) and sets move 42's state to `open`. This pass edited row 48 (it gained #249), so the stale clause sits in a line the build touched. It contradicts the row's own state, which no longer waits.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/active/task_plan.md:48-49 ("## Decided at the gate"): "Batch 48 also rewrites the 'not yet published' status lines of the air and catchment research files". Round 1's fix (a) corrected batch 48 and #308 to the air file alone, but this bullet still names both. Line 58, the build's correction note, does not mention it. The only correction is in findings.md "At the build", and that section is not "The report", which accepted tradeoff 3 covers. When `/planning-archive` moves this file, the archive README keeps a decision that contradicts the backlog file it was archived with. Reword the bullet, or add the correction to line 58's note.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

None of the three breaks the parser or misplaces an issue. Each is a sentence that contradicts the file's own state.
