# Code check round 1: backlog sweep 2026-12-16 (#346)

## Checklist read

- code-check-python.md: in full (no Python in the diff beyond the draft script quoted in `findings.md`, which is a record, not shipped code).
- code-check.md: the prose of every H3 under `## Mechanisms` (evidence tables skipped); of `## Rules that stand alone`, "Documentation Staleness"; the rest not read (about 30 headings), none naming a tool or shape this diff uses.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" (the review diffed three-dot); about 95 other headings not read, none naming a tool this diff uses.
- code-check-r.md: none read in full; the diff changes no R (about 150 headings not read).
- code-check-spatial.md: none read; the diff changes no spatial code (about 110 headings not read).

What was checked, against HEAD (c7ea82d8) and GitHub on 2026-12-17:

- Table shape: every `## Moves` row has 7 cells (8 pipes, backtick spans aside), as its header; every `## Order` row 8 pipes, as its header. `backlog_moves.sh list` reads all 45 rows with rc 0.
- Placement: open issues now 53 (the 56 frozen less #276, #294, #312, all closed 2026-12-17 03:50Z by PR #340); `unplaced` over the live open list prints #346 alone. #339, #344 and #345 each sit in exactly one Order row and one batch section; #276, #294 and #312 appear once each under `## Closed and transferred`.
- Counts: move 44's "(7 issues)" = batch 51 (2) + 52 (3) + 53 (1) + 56 (1); move 42's "(3 issues)" = 48 (2) + 57 (1).
- Lanes: 18 `CLASH` lines, as `findings.md` says; no new clash; `prwaits` lists moves 44 and 45 on PR #337 (open); `free` prints moves 24 and 38.
- Issue titles in both umbrella member tables equal the live titles of #339, #344, #345. #341 and #308 bodies agree with the file's batch 52, 56, 57 text, Touches and gates, and the order 51, 52, 56, 53.
- Premises: `wet_provisional_daily()` at `R/wet_station_daily.R:442` (also at 33f396ea); `research/discharge_publish.md` line 3 holds the `**Issues:**` list without #274, line 172 cites it; `R/wet_station_snap.R` calls `wet_snap_pick()` at 68 and `wet_snap_lake()` at 69, `accepted` set at 146, and `wet_snap_lake()` (77-118) never reads `accepted`; `scripts/station_snap_sweep.R` 281 and 351 print `lake`.
- PR #337's branch: `tf_inputs_code` (`scripts/temp_flow_lib.R:181`) names `R/wet_station_daily.R`, `tf_inputs_read()` refuses other code; `scripts/temp_flow_inputs.R:65-66` drops a record with no day above 0; the three `data/checks/temp_flow_*` reports batch 52 names exist there. Neither `R/wet_temp_daily.R` nor `R/wet_station_snap.R` is in `tf_inputs_code`, `tf_code_files` or `tb_code_files`, so batch 56 staling no #325 or baseline report holds. The only other cache keyed on every `R/` file is the donor test's, which the order 52, 56 before 53 covers.
- PR and issue states named in the text: PR #337 open; PRs #338, #340, #343 merged; #274 closed; #339's 08MG022 and 1,400 days and #345's 08KD001 / 08EC014 match their bodies.
- Public repo: the new text in `planning/backlog.md` names no host, port, local path or private repository; `knowledge` and the water temperature archive's repository are both public. The resume block's home-relative checkout path in `progress.md` is the standard parked-plan block, present in 59 archive files.

## Findings

- **[severity: bug]** `planning/backlog.md:191` — the `**Verified:**` paragraph, rewritten at the go to say the re-list on 2026-12-17, says "move 24 is claimed" as the only claim. #295 (move 38) has carried the `in-flight` label since 2026-12-17 04:53 UTC, before the go's merge commit (2ff225c7, 07:15 UTC) and the pass's commit (c7ea82d8, 07:18 UTC). So the line is false against GitHub at the time it says it was verified: it should say moves 24 and 38 are claimed. It matters because the next pass reads this line as what changed since the last one, and move 38 is the move `free` offers next on lane G.
  - **Rule:** none

index, diff and changed files read from file
