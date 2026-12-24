## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: no section read; the diff holds no R code. All headings left unread beyond their index lines.
- `code-check-shell.md`: no section read; the diff holds no shell code. All headings left unread beyond their index lines.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone"; the other headings not read.
- `code-check.md`: the prose of the 14 H3 under `## Mechanisms` (table rows and evidence blocks skipped), "Documentation Staleness"; the other headings outside Mechanisms not read.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1666 (batch 64, "What differs is routed runoff at the 11 accepted calibration gauges in the case"; the same sentence in #379) — False for 3 of the 11. 08NP004, 10AC004 and 10BE012 have no routed PCIC flow: `routed_mm` is `NA` for them in both `inst/vignette-data/monthly_values.rds` and `inst/vignette-data/segment_values.rds`, and `data/checks/segment_lut_area.txt` gives their pick as `wet_balance`. Routed runoff differs at 8 gauges (07FD004, 08KF001, 08NK016, 08NE039, 08NL050, 08JB002, 07EA007, 07FB001). A session that writes a check expecting 11 moved gauges from this text would fail it on a correct build.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1666 and batch 64's Touches (1674) (the same in #379) — The gauge comparison is listed as a report to rerun, but not its script. The Touches line lists `data-raw/segment_vignette_data.R` and `data-raw/monthly_vignette_data.R` for edit, and the only change the section names for them is the area they divide routed flow by. `scripts/gauge_monthly_compare.R` divides by the same stations file area itself (line 205) and stops unless its `routed_mm` for months 1 to 12 is `identical()` to the bundle's (the check that stops with "the gauge table differs from"). If the bundle takes the segment's own area, a rerun stops at the 8 gauges above until the script is edited too. Add the script on that condition, or say the bundle keeps the stations file's area.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** planning/backlog.md:1623 (batch 63, "On the second the upload comes before batch 64's edit to that same file is in the checkout, or this tree is built again"; the same in #378) — Defect INSIDE previous fix 2. The upload's guard is over every file in `trait_code_files` (scripts/segment_traits.R, the `git diff` of the build's commit against HEAD), not over `R/wet_segment_monthly.R` alone, and batch 64's edit is not the only one planned to a listed file while the tree is held. Batch 56 (move 44) may edit `scripts/temp_baseline_traits.R` and `data/checks/temp_baseline_frame.txt`, both on the list, and move 44 does not wait on move 49 or 50. On a `v2`, batch 64 also edits `R/wet_catalog.R` and `R/wet_db_load.R`, both on the list. A session that holds the tree on this sentence and uploads before batch 64's edit can still be refused with "rerun the build". The condition is that no file in `trait_code_files` has changed between the build's commit and the checkout the upload runs from, for example a worktree at that build's report commit.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1674 (batch 64's text and Touches; the same in #379) — Batch 63's gate may answer that a row says which area it carries by a column or a status, "a crate schema change that the flow tables would follow". Batch 64 waits on that answer but does not carry it: its text never says the flow schemas need a crate release first, and its Touches has no "only if a column is added" list, though batch 63 has both. The flow BUILD refuses a part whose columns are not crate's (scripts/discharge_publish_lib.R:133) and a schema the installed crate's release tag does not hold (scripts/discharge_publish.R:176 to 183), so a session following batch 64 makes the two tables (about 2.6 hours) and then meets the refusal. The column also reaches at least `tests/testthat/helper-discharge.R` and `DESCRIPTION`, which the line does not name. A `v2` needs the crate release first for the same reason.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Checked and held

- The prose, Touches and gates of batches 63 and 64 equal the live bodies of #378 and #379 (whitespace aside), so each finding applies to both places.
- Every count taken from `data/checks/segment_lut_area.txt` matches it: the case, its bands, the picks, the falls, the areas by length, the five frame gauges, the 11 accepted calibration gauges as members of the case, and the two regulation stations.
- Every path written in backticks in the two Touches lines exists.
- Both live manifests carry the digests the report read; the discharge manifest lists 24 `watershed_monthly` parts.
- Fix 1: the md5 in `scripts/segment_lut_area.R` covers the tree's sources, areas and polygons and not the lookup, as the text says.
- Fix 2, first route: `R/wet_segment_monthly.R` is in `trait_code_files`, `R/wet_segment_daily.R` is not, and both are in PR #337's inputs key list, as the text says.
- Fixes 4 and 5: `research/discharge_publish.md` records the rename of `pick` for a `v2`, with the four places it moves.
- `chk_shared`, the 1e-12 tolerance, the source of the published area in the counting script, the air tree's list, the exclusion list and its test, and the lookup joins in the four build and publish scripts are as described.
- The refit's record gives 13 minutes, 142 minutes and 39 GB.
- On a copy, every pair of open moves reads as the plan's lanes say, no move is unreadable, moves 25 and 49 are the only ones free to start, and #377 alone is unplaced.
- Private text: the added lines were searched for home paths, host labels, local addresses and tunnels; nothing found.
- Not checked: move 25's listing count, the seven-file research check, the state of what the singles wait on, and the open issues in the peer repositories.
