# Plan review for #294 (move 37), 2026-12-15

Blockers raised: 1
Owner forks: 1

A Plan agent read `task_plan.md` against #294, #276 (its `## Plan`), #312 with comments, #318, #253 and the code, and made read-only measurements on the caches. Each finding below was probed before it was folded or declined.

## Blocker

- **B1. Taking `fill_inputs()` into the scoring path.** It can write a new air cache, or tell the builder to re-read the archive, when a cache is missing (`scripts/temp_fill_validate.R:96-117`), and it reaches `wet_temp_daily()`, which is outside `tb_code_files`, so the lib test (`tests/testthat/test-temp_baseline_lib.R:454-479`, which walks only `gsdd_year` today: confirmed) would go red with no allowed fix. **Folded:** `fill_files()`, `fill_read()`, `fill_load()`, with `fill_inputs()` composed of them; the four scripts take `fill_read_date`, `fill_files`, `fill_load`, stop on a missing file, never call the read path, and print the inputs' md5s; the take in the scoring scripts inside `tb_code_loader()`.

## Assumption

- **A1. "344 stations, so the truth set may gain stations" is wrong.** Probed: both water caches hold 303 stations and 541,664 station-days; only 10DA001 gains air. **Folded** into "Decided at the gate" and findings; the open decision restated with this fact.
- **A2. The machine's `data/wb` is not the 237-watershed cut.** Probed: `data/wb/768876badf/upstream/` holds 25 files (the water balance bundle); the cut is `data/temp_baseline/upstream_bundle_768876badf/`. **Folded.**
- **A3. Folds do not renumber.** Probed: `substr(station_number, 1, 4)` (`R/wet_cv_folds.R:37`). **Folded:** the frame check holds every `stations` column but `nesting`, `leak_*`, `n_years`, and `related[shared, shared]`, in a named script.
- **A4.** Nothing else reads the October caches (the review's grep). No change.

## Gap

- **G1. The worktree has no data.** **Folded:** a Phase 1 step lays out the links and a real `data/wb/` with only the cut.
- **G2. Function signatures for the traits refactor and the recovery-first function.** **Folded:** inputs as arguments, a `findGlobals` test, `tb_recovery_first(fr, code, f_recover = ...)`.
- **G3. The `tb_code_files` derivation test's mechanics.** **Folded:** sourced via `lib <- ...` and taken via `tb_code_loader()`, modelled on `tests/testthat/test-segment_traits_lib.R:357-397`, which also guards the lib.
- **G4. The owed catchment BUILD needs the new frame copied first.** **Folded** into Owed.
- **G5. The frame script may not stop on the first pass.** **Folded:** the cut is made anyway, for the logger sites, and the frame rerun on it.

## Ordering

- **O1. Decision (a)'s "why the scores moved" cannot be written before the recovery run.** **Folded:** the "Needs" paragraph names only the read date and files; the why goes to findings and research.
- **O2. A late `tb_code_files` edit.** **Folded:** rerun recovery and scores, and hold `tb_code_md5()` to the reports' `code:` line before the PR and the merge.
- **O3. Run the alignment check, books not needed, before the recovery run.** **Folded.**

## Scope

- **S1. Catchment pointers to `edfbc29809`.** **Folded:** they stay until the owed BUILD rerun, then change.
- **S2. Research figures no report prints, and a longer grep list.** **Folded:** each recomputed with its code in findings, or cut; the grep extended over the four research files and `CLAUDE.md`.
- **S3. "with the reason", the header Verified and Produced-by lines, the traits header's anchored sentences.** **Folded.**

## Acceptance

- `NEWS.md` has no development heading (confirmed). **Folded:** add `# wet (development version)`.
- The alignment check must exit 0, not 2. **Folded.**
- `research/station_temperature_fill.md` must not grow. **Folded.**

## Open decision

Open decision 1 (rule as registered or Amendment 3) is kept for the owner, restated with A1's facts; (a) reworded per O1.

## Files the plan names

planning/backlog.md
planning/archive/2026-11-issue-213-temp-baseline-whole-station/progress.md
scripts/temp_baseline_traits.R
scripts/temp_baseline_recover.R
scripts/temp_baseline.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline_frame_compare.R
scripts/temp_fill_validate.R
scripts/temp_fill_parity.R
scripts/temp_edge_screen.R
scripts/temperature_bayesian_alignment_check.R
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/wb_fit_lib.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
R/wet_donor_mean.R
R/wet_cv_folds.R
R/wet_temp_daily.R
tests/testthat/test-temp_baseline_lib.R
tests/testthat/test-segment_traits_lib.R
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
data/checks/temp_baseline.txt
data/checks/temp_fill_skeena_parity.txt
data/checks/temp_coverage_report.txt
data/checks/segment_traits_768876badf.txt
inst/extdata/temp_loggers/nhg_15053907_placement.csv
inst/extdata/temp_loggers/ubr_20261204_placement.csv
research/station_temperature_fill.md
research/temperature_bayesian_alignment.md
research/temperature_network_model.md
research/catchment_traits_segments.md
research/README.md
research/station_water_temperature.md
CLAUDE.md
NEWS.md
