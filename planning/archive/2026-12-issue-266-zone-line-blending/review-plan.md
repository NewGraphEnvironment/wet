# Plan review for #266, before the baseline (park review, 2026-12-03)

Blockers raised: 1
Owner forks: 4

One `Plan` reviewer read the plan against the issue, its two member issues and the code, read-only, with no run and no province run on its machine. Each finding was probed in the code before it was folded or declined. 20 findings: 20 folded, 0 declined. Three of the four owner forks were in the plan before the review (acceptance, the band, the chinook bundle); the review raised the fourth (finding 4).

## Findings and verdicts

1. **Blocker, confirmed, folded.** `scripts/wb_share_snow.R:44,62-66` reads the fit set aside before the snow layers and stops when a variant's held-out annual differs from it by more than 1e-9; blending moves every held-out annual. Dropped from Phase 4; the snow pick is read from `fits.rds$share_spec`; its report is named in Phase 6 and its guard goes to split issue (b).
2. **Ordering, confirmed, folded.** `scripts/wb_validate.R:105,306-308` quotes `pooled_test.txt`'s third line; without the file the sentence is `character(0)` and drops from the validation reports. Phase 4 scores the ten variants and cfu again after the pooled-zone test, always.
3. **Ordering and Acceptance, confirmed, folded.** The 6.27 mm step is the median over the pairs the shipped fit steps across, of the candidate's unfloored in-sample adjustment (`scripts/wb_zone_candidates.R:471-509`), not a statistic of the floored runoff grid. The acceptance script rebuilds it that way in Phase 4; Phase 5 gains a cell-for-cell check of `runoff_annual.tif`.
4. **Scope, confirmed, folded as an owner fork.** The issue lists how move 16's record stays reproducible among the gate's decisions; the plan had decided it. Now open decision 4, with the tag and the move as the recommendation. The tag facts hold (045eb580 is the merge commit; the path log there reads db2992e5).
5. **Assumption, confirmed, folded.** Nothing said what a builder does with no answers. "Open decisions" now says which decision each phase needs, and that no phase is built on a recommendation alone.
6. **Gap, confirmed, folded.** `scripts/wb_score_md5.R:34` finds decision files through `wb_key_dir()`, so the old fit's currency cannot be read by sourcing it. The acceptance script computes the old fit's md5 from the same file list and the old fit directory's decision files.
7. **Gap, confirmed, folded.** `scripts/wb_run_compare.R:26,40-46` refuses a run missing any part; `zone_dist.tif` is compared when both runs hold it, and the required parts are unchanged.
8. **Assumption, confirmed, folded.** The candidates' cap was 25 km (`scripts/wb_zone_candidates.R:201`); the plan now names `wet_zone_cap_km` (25) and `FLT8S`. Whether terra's `maxdist` changes distances inside the cap was not measured; the same cap removes the question.
9. **Acceptance, confirmed, folded.** One bar: within 1e-9, with the largest difference and `identical()` reported.
10. **Assumption, confirmed, folded.** `zc_zone_soft()` stops on a window with no weight and `scripts/wb_province.R:211` tolerates a crop with no zone; the sampler tests first, a test covers it, the preflight counts such samples, and the share sums are held in all 246 groups.
11. **Gap, confirmed, folded.** `vignettes/segment-discharge.Rmd:938` stops unless the gate's arm is `margin`; named in split issue (a). `scripts/wb_fit_lib.R:16-20`'s comment is rewritten in Phase 2 to quote no figure a refit moves.
12. **Gap, reads confirmed, folded.** `scripts/pcic_coverage.R` and `scripts/channel_scale_pilot.R:712-715` read the live build's parts; their reports join Phase 6's list and split issue (a). That their numbers move is the reviewer's inference.
13. **Gap, confirmed, folded.** The manifest's `fit` description (`scripts/discharge_publish.R:492-499`) and the receipt declaration's comment naming the old run key (`inst/receipt/discharge_fwa_v1.yaml:6`) are edited in Phase 2, before any table.
14. **Assumption, confirmed, folded.** `R/wet_wb_fit.R:24` is in the scoring md5; it is left alone here and its reword goes to split issue (b).
15. **Ordering, folded.** The rerun rule now covers what a merge brings, and a merge is taken before the province run as well as before the tables.
16. **Acceptance, folded.** The acceptance script's mutation rows run on toy runs built in a temporary directory.
17. **Acceptance, folded.** The script has three named modes; `--run` writes no tracked report.
18. **Acceptance, confirmed, folded.** The edited sampler copy first runs in split issue (a), under `WET_WB_RESAMPLE=1`; here the copy test is its only proof, and the plan says so.
19. **Acceptance, folded.** The comparisons with the old fit are the script's `--changes` mode and a tracked report.
20. **Assumption, folded.** The disk sum counts the rasters and `zone_dist.tif`; the run's time counts the distances; the run log's copy is committed.

Smaller notes folded: R1 reads the scores from `cv_aet-cfu.rds` (the validation report prints one decimal); two line references corrected.

What the review found sound: the three builders of zone cells are the only ones, and no code assumes a share is 0 or 1; the parity with the cached samples (same crop, mask order, zero fill and accumulation); the chain's order on its hard dependencies; no Phase 1 or 2 edit touches a scoring file; the worktree with its own `data/wb`.

## Files the plan names

```
CLAUDE.md
NEWS.md
README.md
R/wet_wb_fit.R
R/wet_zone_soft.R
data-raw/chinook_sites_data.R
data/checks/channel_scale_pilot_20260717.txt
data/checks/discharge_publish_20260717.txt
data/checks/gauge_monthly_compare_20260717.txt
data/checks/pcic_coverage_20260717.txt
data/checks/wb_fit_accept_20260717.txt
data/checks/wb_province_run.txt
data/checks/wb_refit_accept_20260717.txt
data/checks/wb_refit_changes_20260717.txt
data/checks/wb_zone_candidates_20260717.txt
inst/receipt/discharge_fwa_v1.yaml
inst/vignette-data/chinook_sites_values.rds
inst/vignette-data/monthly_values.rds
inst/vignette-data/segment_map.rds
inst/vignette-data/segment_values.rds
planning/backlog.md
research/README.md
research/discharge_publish.md
research/monthly_error.md
research/segment_group.md
research/water_balance_method.md
research/wb_runoff_annual.png
scripts/discharge_publish.R
scripts/discharge_publish_own.R
scripts/pcic_routed_compare.R
scripts/segment_daily_output.R
scripts/segment_group.R
scripts/segment_output.R
scripts/wally_compare.R
scripts/wb_aet_compare.R
scripts/wb_cv_lib.R
scripts/wb_fit_accept.R
scripts/wb_fit_lib.R
scripts/wb_gauge_diversion.R
scripts/wb_map.R
scripts/wb_output.R
scripts/wb_pooled_test.R
scripts/wb_province.R
scripts/wb_refit_accept.R
scripts/wb_refit_accept_rule.R
scripts/wb_run_compare.R
scripts/wb_score_md5.R
scripts/wb_shape_daily.R
scripts/wb_share_donor.R
scripts/wb_share_snow.R
scripts/wb_small_basin.R
scripts/wb_term_diagnose.R
scripts/wb_validate.R
scripts/wb_zone_candidates.R
scripts/wb_zone_candidates_lib.R
scripts/wb_zone_candidates_rule.R
tests/testthat/test-publish_own.R
tests/testthat/test-sample_group_copy.R
tests/testthat/test-wb_refit_accept_rule.R
tests/testthat/test-wb_zone_candidates_lib.R
tests/testthat/test-wet_zone_soft.R
vignettes/segment-discharge.Rmd
```
