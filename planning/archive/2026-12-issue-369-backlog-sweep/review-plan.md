# Plan review: #369, 2026-12-22

Blockers raised: 0
Owner forks: 0

One Plan reviewer, read-only, over the plan, the patch, the two issues, the open batches and the code they name. 13 findings, each probed before it was folded. All folded.

1. **Gap, folded.** After the older run is set aside, the scripts that need it cannot find it. Confirmed: `scripts/temp_baseline_loggers.R` and `scripts/temp_baseline_own_line.R` stop on a run other than the frame's, `scripts/segment_traits.R` reports FAIL, `scripts/temp_baseline_traits.R` checks nothing. Batch 61 now tries and writes down how they are pointed at it.
2. **Gap, folded.** Batch 61's Touches named no path for the fit's reports. Named; `data/checks/wb_province_run.txt` stays as the first run's log.
3. **Ordering, folded.** A second conditional dependency: move 44, if batch 56 rebuilds the fit. Written in batch 61.
4. **Ordering, folded.** A failing test on unlisted files would turn the other open branches red. Batch 62 says so and gives two ways round it.
5. **Ordering, folded.** The move of the two runs checks first that nothing is running against `data/wb`.
6. **Scope, folded.** `scripts/wb_refit_accept.R --run` already checks the run against the older one and move 16's shares, `upstream/` included. Confirmed from its header, and the caches it reads are still held. The new script does only the published comparisons.
7. **Scope, folded.** `research/segment_group.md` dropped from Touches; `research/water_balance_method.md` added, whose line records which reruns reproduced.
8. **Scope, folded.** The note on the body edits says one sentence of #368 is replaced.
9. **Acceptance, folded.** A copied `fits.rds` proves nothing about the run, so the scoring chain is run again. `cv_aet-cfu.rds` added to what comes back.
10. **Acceptance, folded.** The chain's reports carry no commit (six headers read), so the check is that they come back byte-identical.
11. **Acceptance, folded.** The bar is stated: `identical()` expected, 1e-9 relative reported, beyond it the owner's.
12. **Assumption, folded.** A matching key does not show matching polygons or software; the versions are compared first.
13. **Assumption, folded.** "Every script" narrowed to those that find the run by the two finders; the model is opus, not sonnet.

Held, by the reviewer's own checks: the set-aside depth, the files a flow rebuild reads, the scoring md5, the 37 files and their count, the 16 key files, every ask of both issues, no missing wait, a new move over a fold, the count of 45, the patch applying, and no private name in the plan files.

The reviewer could not run `lanes` and `tick` or read the other checkouts; both were run or read in this session, `lanes` and `tick` again after these folds.

## Files the plan names

planning/backlog.md
scripts/wb_province.R
scripts/wb_fit_lib.R
scripts/wb_score_md5.R
scripts/wb_output.R
scripts/wb_refit_accept.R
scripts/wb_shape_daily.R
scripts/segment_group.R
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/segment_traits_lib.R
scripts/temp_baseline_traits.R
scripts/discharge_publish.R
scripts/discharge_publish_own.R
tests/testthat/test-publish_own.R
research/water_balance_method.md
CLAUDE.md
