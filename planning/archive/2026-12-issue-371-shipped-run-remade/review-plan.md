# Plan review for #371 (move 48), 2026-12-23

Blockers raised: 1
Owner forks: 0

One Plan reviewer read the plan against #371, #370, #368 and the code. Every finding was probed before it was folded; none was declined.

1. **Blocker: batch 62's first test fails on today's list.** Probed: `scripts/pcic_routed_lib.R:16` calls `wet:::wet_segment_sources()` (`R/wet_segment_monthly.R:88`) and `:234` calls `wet:::wet_pcic_years()` (`R/wet_pcic_years.R:17`), both listed; `scripts/segment_daily_output.R:81` sources the list itself. Folded: the test names these three as exceptions with their reasons. Not an owner fork: the list's own comment already records the first, and none of the three is a new claim.
2. **Acceptance: `wb_refit_accept_20260717.txt` cannot come back byte-identical.** Probed: line 3 reads "Code commit 472032e1", from `git log -1 -- R scripts data-raw DESCRIPTION` (`scripts/wb_refit_accept.R:69,458`). Folded: compared with its code-commit lines aside, and not recommitted (decided in the plan).
3. **Ordering: the branch is not on origin and the run is on another machine.** Folded: push, worktree there at that commit, clean-tree check, before the preflight.
4. **Ordering: the chain is not the refit's.** Probed: the refit ran `scripts/wb_refit_accept.R` before `scripts/wb_shape_daily.R`, and `scripts/wb_share_donor.R`, whose report `data/checks/wb_share_donor_20260717.txt` is tracked. Folded: the refit's order, the donor breakdown and its report added.
5. **Gap: the key cannot be read by running the script without writing directories.** Probed: `scripts/wb_province.R:70-72`. Folded: evaluate only its input and key lines.
6. **Gap: the held copies are not located.** Folded: a preflight step that finds them and records their md5s, `fits.rds` held to the published md5.
7. **Gap: `output/` against the published watershed parts needs the BUILD's reshaping.** Probed: `scripts/discharge_publish.R:347-361` drops NA-flow rows and renames `discharge_m3s`; `wet_values_compare()` takes one `value` column, keyed on id and month. Folded: the reshaping, one call per column, the dropped count held to the output report, and the manifest's provenance asserted.
8. **Gap: a test cannot source the new script.** Folded: the comparison functions in `scripts/wb_run_published_lib.R`, tested by `tests/testthat/test-wb_run_published_lib.R`; both go on the list.
9. **Gap: the tables' commits are hard-coded, and a trace helper already exists.** Probed: `tests/testthat/helper-code_walk.R` defines `walk_scripts()`, `walk_wet_files()` and `walk_wet()`. Folded: commits read from the reports as the guards read them; the helper reused.
10. **Gap: decisions written for the builder.** Folded as decisions in the plan (mechanism): a failed try at pointing a script at the set-aside run is recorded in `CLAUDE.md` and carried by a split issue, the PR not waiting; the trial script is chosen by stated criteria and named in `progress.md`; a moved report is committed only with every moved line attributed. None stores data or changes scope, so none went to the owner.
11. **Assumption: the CI reason for warning rather than failing.** Probed: `scripts/` is in `.Rbuildignore` and `scripts_dir()` skips the file under R CMD check. Folded: the reason restated (local suites of other moves' sessions), and the warning test given a real expectation.
12. **Assumption: a linked run is found.** Reviewer's probe: `list.dirs()` lists symlinked directories and `file.exists()` follows them. Folded: link each data subdirectory, not `data/`, since `data/checks/` is tracked; pick a script that writes only under `data/checks/`.
13. **Assumption: what the new files move.** Neither the key nor the scoring md5; they do move the refit-accept report's code-commit line (item 2) and both table guards, which Phase 2 covers by listing them. Edits to `CLAUDE.md`, `NEWS.md`, `research/` and `tests/` reach no guard.

Every task in #370 and #368 is in the plan.

## Files the plan names

```
scripts/wb_province.R
scripts/wb_fit_lib.R
scripts/wb_score_md5.R
scripts/wb_cv_lib.R
scripts/wb_refit_accept.R
scripts/wb_refit_accept_rule.R
scripts/wb_validate.R
scripts/wb_aet_compare.R
scripts/wb_pooled_test.R
scripts/wb_shape_daily.R
scripts/wb_share_donor.R
scripts/wb_output.R
scripts/segment_group.R
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/pcic_routed_lib.R
scripts/discharge_publish.R
scripts/discharge_publish_lib.R
scripts/discharge_publish_own.R
scripts/segment_traits_lib.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_loggers.R
scripts/temp_baseline_own_line.R
scripts/wb_zone_candidates.R
scripts/wb_share_snow.R
scripts/wb_upstream_identity.R
R/wet_values_compare.R
R/wet_segment_monthly.R
R/wet_pcic_years.R
R/wet_station_daily.R
R/wet_station_list.R
tests/testthat/test-publish_own.R
tests/testthat/helper-code_walk.R
CLAUDE.md
research/water_balance_method.md
NEWS.md
data/checks/wb_output_20260717.txt
data/checks/wb_validation_20260717.txt
data/checks/wb_aet_compare_20260717.txt
data/checks/wb_pooled_test_20260717.txt
data/checks/wb_shape_daily_20260717.txt
data/checks/wb_share_donor_20260717.txt
data/checks/wb_refit_accept_20260717.txt
data/checks/segment_output_20260717.txt
data/checks/segment_daily_output_20260717.txt
```
