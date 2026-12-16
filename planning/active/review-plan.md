# Plan review: Backlog sweep 2026-12-16 (#346)

Blockers raised: 0
Owner forks: 0

The sweep's step 7 brief (each changed batch's Touches against every file its members' bodies name and the work would edit; each closure against its issue's asks), run before the baseline. Each finding probed before it was folded or declined.

Checked and holding: the draft matches the script in `findings.md`; `unplaced` over the draft and the frozen set prints #346 alone (10 umbrellas, 25 members, 20 singles); a fresh re-list gives the same 56; no `LANES-NEW` line; the donor cache is keyed on every file under `R/` and on `inst/extdata/station_sources/`, so the order 51, 52, 56, 53 holds; every premise holds on origin/main; no closure is due; `members_check.sh --list` reads the live bodies' members under their batches; the plan files name no local path, host or private repository.

## Findings

1. **Gap.** On #325's branch (PR #337) `scripts/temp_flow_lib.R` keys its inputs cache on `R/wet_station_daily.R`, so after that merge any batch 52 edit stales #325's three reports and the cache move 45 reads. **Folded** (probed: `tf_inputs_code` names the file, and `tf_inputs_read()` refuses other code): move 44 waits on PR #337; batch 52 names the `temp_flow` scripts and reports as conditional Touches, and its gate gains whether #325's chain reruns on the archive as it then stands or its reports stay as #325's record. That choice is move 44's plan gate, not the sweep's, so it is in batch 52's gate cell, not under open decisions here.
2. **Gap.** If #339 is documented or flagged, the text lands in `CLAUDE.md` ("Station flow after HYDAT") and `research/station_flow_departure.md`. **Folded** as conditional Touches; no new clash.
3. **Assumption.** "wet's scripts read `lake` only on accepted snaps" is overstated: `scripts/station_snap_sweep.R` prints it for every station. **Folded** (probed, lines 281 and 351): reworded to "wet's analyses", naming the diagnostic.
4. **Assumption.** "`accepted` is decided after it" is false: `wet_snap_pick()` sets it before `wet_snap_lake()` runs, which never reads it. **Folded** (probed, lines 68-70 and 146) in the draft and `findings.md`.
5. **Acceptance.** #341's new If-we-do text presupposed the drop and NA options. **Folded**: reworded so either option of each gate satisfies it.
6. **Ordering (build).** The new umbrella sections are shown indented; a heading must sit at column 1, and a member row directly under its table's last row. **Folded** as a build note in the plan and in Phase 1.
7. **Gap (minor).** Umbrella titles. **Folded**: both titles stay, said in the plan.
8. **Ordering.** Fold this review before the go. **Done**: this review ran before the baseline and the report is amended.
9. **Scope.** #344 in move 42 waits behind moves 37 to 41. **Declined**: the reviewer keeps it too; nothing is lost while it waits, and a move of its own for one line is not worth an umbrella.
10. **Notes.** The `R/` edits also stale the discharge BUILD guard (as many `R/` edits do; no open move republishes); `scripts/station_regulation_lib.R` cites line numbers of `R/wet_station_snap.R` (left, since editing that lib touches batch 51's path); Order row 52's "all three need one read" reworded ("#317 is a help fix from the same re-read"). **Folded** the wording; the rest recorded, no change.

## Files the plan names

planning/backlog.md
research/discharge_publish.md
R/wet_station_daily.R
R/wet_station_snap.R
man/wet_station_daily.Rd
man/wet_station_snap.Rd
tests/testthat/test-wet_station_daily.R
tests/testthat/test-wet_station_snap.R
R/wet_temp_daily.R
scripts/departure_donors.R
scripts/station_snap_sweep.R
research/station_flow_departure.md
CLAUDE.md
