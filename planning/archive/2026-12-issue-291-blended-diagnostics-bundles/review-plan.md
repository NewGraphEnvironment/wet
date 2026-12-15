# Plan review for #291, before the baseline (park review, 2026-12-15)

Blockers raised: 1
Owner forks: 0

One `Plan` reviewer read the plan against the issue, its members (#284, #285), #297 and the code, read-only. Each finding was probed before it was folded or declined. 13 findings: 10 folded, 2 folded in part (5 and 10), 1 noted (13).

## Findings and verdicts

1. **Blocker, confirmed, folded.** The worktree for the fit before blending lacked `data/hydz`. The ECCC cache key hashes the zones zip: `174d11f64d` with it, `169f07d11c` without, recomputed here. The script would stop and advise a rerun that downloads. Phase 5 now names that worktree's links and copies, `diagnose_20260717.rds` among them, and forbids the rerun there.
2. **Gap, confirmed, folded.** `scripts/wb_small_basin.R:363,371` would print that the new medians were registered and known before the rule. On any other run the two lines name Amendment 4.
3. **Assumption, confirmed, folded.** The stop condition sits in the registered definitions (`scripts/wb_small_basin.R:27`). The amendment says that one condition changed and quotes the registered verdicts.
4. **Acceptance, confirmed, folded.** The baselines are cited to lines of `data/checks/wb_validation_20260717.txt`; the larger gauges' pair has no tracked line, and the plan says so.
5. **Gap, half right.** The site script does connect through `PG*` (`scripts/departure_site.R:284`), but R on the bundle machine has all five set, so no values are written into the plan. Phase 1 gains a connection check.
6. **Gap, confirmed, folded.** The member check is written so it runs.
7. **Acceptance, confirmed, folded.** The final pattern gains the rounded figures (`research/README.md:26` says "+14 %"); `claims.md` is the complete list.
8. **Assumption, confirmed, folded.** `planning/backlog.md:152-153`: moves 24 and 25 no longer wait on PCIC's answer. The pilot stays a record because no verdict reads the balance.
9. **Ordering, confirmed, folded.** Pull requests #324, #290 and #327 edit this move's files; `origin/main` is merged before the coverage script is touched and again at the end.
10. **Scope, declined as an owner fork, folded otherwise.** The swap happens after the merge, #297's body already expects it, and it renames gitignored files that can be made again. The item now sets the old files aside instead of overwriting them.
11. **Gap, confirmed, folded.** The second worktree's removal is owed.
12. **Gap, confirmed, folded.** The article's check asserts the two comparisons its sentence makes.
13. **Assumption, confirmed, noted.** The zone-candidates script does not run on this fit whatever `known` looks like; `findings.md` says so.

Found by the planner after the draft: the README example was stale before blending (#102), not because of it.

Not checked by the reviewer: the machine with the full province run, the live manifest (read while planning), and whether the snow store or the per-year series moved since November.

## Files the plan names

CLAUDE.md
NEWS.md
README.md
data-raw/chinook_sites_data.R
data-raw/monthly_vignette_data.R
data-raw/readme_figure.R
data-raw/segment_vignette_data.R
data-raw/segment_vignette_map.R
data/checks/channel_scale_pilot_20260717.txt
data/checks/departure_site_gosnell_bulk_20260717.txt
data/checks/departure_site_gosnell_morr_20260717.txt
data/checks/departure_site_snow_gosnell_bulk_20260717.txt
data/checks/departure_site_snow_gosnell_morr_20260717.txt
data/checks/discharge_publish_20260717.txt
data/checks/gauge_monthly_compare_20260717.txt
data/checks/pcic_coverage_20260717.txt
data/checks/scenario_basis_20260717.txt
data/checks/segment_group_BULK_20260717.txt
data/checks/segment_group_BULK_published_20260717.txt
data/checks/segment_group_SALR_20260717.txt
data/checks/station_regulation_20261028.txt
data/checks/wally_compare_20260717.txt
data/checks/wb_gauge_diversion_20260717.txt
data/checks/wb_small_basin_20260717.txt
data/checks/wb_term_diagnose_20260717.txt
data/checks/wb_validation_20260717.txt
inst/vignette-data/chinook_sites_values.rds
inst/vignette-data/monthly_values.rds
inst/vignette-data/segment_map.rds
inst/vignette-data/segment_values.rds
man/figures/readme-pick.png
R/wet_wb_fit.R
R/wet_zone_soft.R
research/README.md
research/chinook_sites.md
research/discharge_publish.md
research/monthly_error.md
research/pcic_channel_scale.md
research/pcic_coverage.png
research/pcic_scenarios.md
research/segment_group.md
research/wally.md
research/water_balance_method.md
scripts/departure_site.R
scripts/departure_site_snow.R
scripts/gauge_monthly_compare.R
scripts/pcic_coverage.R
scripts/pcic_coverage_map.R
scripts/segment_group.R
scripts/station_regulation_lib.R
scripts/vignette_data_lib.R
scripts/wally_compare.R
scripts/wb_cv_lib.R
scripts/wb_fit_lib.R
scripts/wb_gauge_diversion.R
scripts/wb_province.R
scripts/wb_share_snow.R
scripts/wb_small_basin.R
scripts/wb_term_diagnose.R
tests/testthat/test-vignette_data.R
vignettes/articles/flow-change-sparse-gauges.Rmd
vignettes/segment-discharge.Rmd
