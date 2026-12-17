# Code check round 2: backlog sweep 2026-12-16 (#346)

## Checklist read

- code-check-python.md: in full (the only Python is the draft script quoted in `findings.md`, a record, not shipped code).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped); of `## Rules that stand alone`, "Documentation Staleness"; about 30 other headings not read, none naming a tool or shape this diff uses.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" (read in round 1, applied here: main's moves since the park taken as `33f396ea..2ff225c7^2`); about 95 other headings not read, none naming a tool this diff uses.
- code-check-r.md: none read; the diff changes no R (about 150 headings not read).
- code-check-spatial.md: none read; the diff changes no spatial code (about 110 headings not read).

What was checked, against HEAD (71c8bdea) and GitHub on 2026-12-17 07:2x UTC:

- Parser: `backlog_moves.sh list` reads all 45 Moves rows, rc 0; `prwaits` gives moves 44 and 45 on PR #337; `free` gives moves 24 and 38; `unplaced` over the live open list (53 issues) prints #346 alone. Every `## Order` row has the header's 7 cells (backtick spans aside).
- Lanes: 18 `CLASH` lines, the same move pairs as `lanes` over main's file before the pass (`2ff225c7^2`, run in a detached scratch worktree, since removed).
- Round 1's fix: `planning/backlog.md:191` now names moves 24 and 38 as claimed; the live `in-flight` labels are #240, #295 and #346 only. Holds.
- Other present-state claims re-read at the go: 53 open issues; #276, #294, #312 closed 2026-12-17 03:50Z by PR #340; PRs #338, #340, #343 merged, #337 open; move 37 and batches 44 and 50 ticked on main; the three new closed-list lines follow the file's earlier "closed since the report" lines (as #280/#274 and #313/#309 did).
- Premises at HEAD: `wet_provisional_daily()` at `R/wet_station_daily.R:442`; `research/discharge_publish.md` line 3's `**Issues:**` list runs `... #266, #279 ...` with no #274, line 172 cites it; `R/wet_station_snap.R` calls `wet_snap_pick()` at 68, `wet_snap_lake()` at 69, sets `accepted` at 146, and lines 77-120 never read `accepted`. PR #337's head (18474e5d): `tf_inputs_code` names `R/wet_station_daily.R`, `scripts/temp_flow_inputs.R` drops a record with no day above 0, and the three `data/checks/temp_flow_*` reports exist. Only `scripts/departure_donors.R` keys a cache on every `R/` file; neither `R/wet_station_snap.R` nor `R/wet_temp_daily.R` is in `tf_inputs_code` or `tb_code_files`.
- Umbrella bodies: #341's and #308's live bodies agree with the file's batch 52, 56, 53 and 57 text, Touches, gates and the order 51, 52, 56, 53; their member titles equal the live titles of #339, #344, #345. Each new issue's body (all OWNER, no comments) names no file the Touches miss.
- `CLAUDE.md`'s "Station flow after HYDAT" item and `research/station_flow_departure.md`'s provisional-source table, the places batch 52 names, exist at HEAD. Of the plan's files only `planning/backlog.md` (move 37's tick) and `CLAUDE.md` moved on main since the park, as `progress.md` says.
- Public repo: the new text names no host, port or local env file; `knowledge` is public. The resume block's home-relative checkout path and the helper-script names in the planning files are the pattern #301 (move 41) already holds open; not flagged.

## Findings

- **[severity: fragile]** `planning/backlog.md:1180` (batch 52's Touches) — "(each of the last eight only where the gate's choices reach it)": the Touches list has twelve entries and the conditional ones the plan names are seven (`CLAUDE.md`, `research/station_flow_departure.md`, the two `temp_flow` scripts and the three reports; `task_plan.md`'s report: "Touches gain `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, and, only where the gates' choices reach them, ..."). Counting eight from the end takes in `tests/testthat/test-wet_station_daily.R`, so the line marks the test file conditional where the plan made it unconditional. The same "the last eight" is in #341's live body (batch 52's **Touches**) and in the draft script in `findings.md`. Move 44's plan reads this line to scope its tests; either the count should read seven, or, if the test file is meant to be conditional, the plan's own sentence is the one that is wrong.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `planning/backlog.md:195-198` (the new `**Verified:**` paragraph) — the organisation-wide line, under "open issues and pull requests across the organisation on the provisional discharge archive and the station snap", lists "knowledge's low-flow work in life-stage windows reads `wet_station_snap()`'s `lake` ...". That work was open at the park (`findings.md:88`: "knowledge has an open issue and an open PR"), but knowledge's issue closed and its pull request merged at 2026-12-17 03:42Z, before the go's merge commit (07:15Z) that the paragraph says it was re-listed at. Same shape as round 1's finding: a present-state statement carried from the park's reading into a paragraph dated at the go. The substance still holds (the merged code reads `lake` and sets it to `NA` on a refused snap, so either choice in batch 56 leaves it harmless), so only the framing as open work is wrong; `findings.md`'s go section does not record the change. Reword to say the work merged (or "knowledge's merged low-flow work ... reads"), and note it in the go section.
  - **Rule:** none

index, diff and changed files read from file
