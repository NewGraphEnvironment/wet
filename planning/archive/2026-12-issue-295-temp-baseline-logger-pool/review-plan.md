# Plan review for #295 (move 38, the temperature baseline on the logger pool), 2026-12-17
Blockers raised: 2
Owner forks: 1

A Plan agent read the draft against #295, #253 (its `## Plan` and its finding of 2026-12-15) and the code at origin/main 20703008. Each finding below was probed before it was folded or declined.

## Blockers

- **B1. `tbl_verdict()` as drafted could not name the gauge baseline**: one benchmark, but `tb_verdict()` needs the gauge pool's own to name it (`scripts/temp_baseline_rule.R:26-31`). Folded: `tbl_verdict(logger_scores, logger_benchmark, gauge_scores, gauge_benchmark, n_sites)`; a scored site is one with a paired site-year; the transfer difference unrounded, exactly 50 holds; the script asserts the gauge verdict names the stored baseline.
- **B2. Taking `r2` by `tb_take()` fails the alignment check**, which requires `365, 0.1^2` by position in every `wet_fill_prepare()` call of a scope script (probed: `scripts/temperature_bayesian_alignment_check.R:464-487`). Folded: the call passes them literally; `r2`, `seed` and `n_sim` (the recovery's) dropped from the list; the bootstrap gets `tbl_boot_n` and `tbl_boot_seed`.

## Gaps

- **G1. `tbl_code_files` as listed would fail its own derivation test** (the logger script takes from the lib, the rule, `scripts/temp_fill_validate.R`, likely `scripts/wb_fit_lib.R`, and R objects in more files). Folded: defined as what the script sources and takes and the R files its objects reach, less `tb_code_files`; both walks of `tests/testthat/test-temp_baseline_lib.R` reused; hashed before and after loading; the test moved to Phase 2, when the body exists.
- **G2. Only the rule file was to be held to its commit, but the rule's prose sat in the script header Phase 2 edits.** Folded: the rule text lives in the rule file's header; the script points to it.
- **G3. FWA codes must be the fundamental watershed's**, as `wet_station_snap()` gives the gauges' (`R/wet_station_snap.R:58-65`); and `stream_order` must be read. Folded.
- **G4. `wet_temp_daily()` turns a failed series read into a warning and an empty frame** (`R/wet_temp_daily.R:160-165`). Folded: warnings as errors, every placed site returns rows, each placement's `registry_md5` checked, `R/wet_temp_daily.R` in the cache key.
- **G5. The untracked gauge scores file was read unchecked.** Folded: its frame, code and statistics held to the run and to HEAD's `data/checks/temp_baseline.txt`.
- **G6. Nothing reproduced the trait path.** Folded: the two Upper Bulkley sites on 08EE013's and 08EE003's segments must give those gauges' frame rows exactly, and the both-directions builder must rebuild `fr$related`.
- **G7. The shoulders-only season and the bootstrap were undefined.** Folded: shoulders-only is "not a truth year, every missing day in 1 March–15 May or 1 October–30 November"; the bootstrap resamples scored logger sites with the gauge statistic fixed.
- **G8. The cross-check through `wet_temp_fill()` must pass `screen = FALSE`**, and the stored predictions are compared on mean, sd and df. Folded.
- **G9. The worktree holds no data.** Folded: the run is where the validation's pinned caches are, with the data directories linked to the main checkout, as #213 ran; the cd version is read from the tracked gauge report.
- **Decision 6, stale comments.** Folded: two comments listing users of the lib and of `scripts/temp_fill_validate.R` go stale and stay so.
- **Alignment step.** Folded: registry, values and anchors for every new constant; rows for the new modelling choices; the figures trap (a figure with a unit stated in both research files); the `CLAUDE.md` scope sentence.

## Ordering, assumptions, scope

- **O1** (the code-list test in Phase 2): folded with G1.
- **O2 / A1. The pool may not reach 10 scored sites.** Probed before the baseline: `truth_years()` on the placed sites' logger days gives a truth year at at least 16 sites, 15 after the distance drop (`findings.md`). A count, not a score. So the review's owner question D1 (register if under 10) does not arise; declined as a fork.
- **A2. Factual corrections** (Nadina Lake is the 0.50 site, 0.498 km from 08JB007 in the frame; Skins Lake Spillway's 08JA023 is not in the frame; ≤ or <). Folded: inclusive, boundary tested.
- **A3. The fold from `nearest_hydat` may differ from the catchment's sub-sub-drainage.** Folded as a limit in the research text.
- **Scope. "Small streams" wording.** The issue frame is quoted as written with a note under it; Phase 3 rewords NEWS, research and both issue bodies; stream-order bins 1–4 and 5 and over.
- **Acceptance.** Folded: the identity checks, the scores-file checks, the `screen = FALSE` cross-check, a planted take caught.

## The review's owner questions

- **D1** (register under 10 sites): moot by measurement, above.
- **D2** (Buck Creek above and below Bessemer Creek, one segment, both enter?): declined as a fork. The gate's rule text admits every placed site, and the plan records it under the gate's decisions; the report lists the pair.
- **D3** (rewording the gate-drafted transfer outcome from "on small streams" to "at sites outside the gauge network"): an owner fork, written under `## Open decisions` in `task_plan.md`.

## Files the plan names

scripts/temp_baseline_loggers.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_loggers_rule.R
tests/testthat/test-temp_baseline_loggers_rule.R
tests/testthat/test-temp_baseline_loggers_lib.R
data/checks/temp_baseline_loggers.txt
scripts/temp_baseline_traits.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline.R
scripts/temp_fill_validate.R
scripts/wb_fit_lib.R
scripts/temperature_bayesian_alignment_check.R
tests/testthat/test-temp_baseline_lib.R
R/wet_logger_daily.R
R/wet_temp_daily.R
R/wet_cv_folds.R
R/wet_station_snap.R
inst/extdata/temp_loggers/nhg_15053907_sites.csv
inst/extdata/temp_loggers/nhg_15053907_placement.csv
inst/extdata/temp_loggers/ubr_20261204_sites.csv
inst/extdata/temp_loggers/ubr_20261204_placement.csv
data/checks/temp_baseline.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
research/station_temperature_fill.md
research/temperature_bayesian_alignment.md
research/temperature_network_model.md
research/README.md
CLAUDE.md
NEWS.md
