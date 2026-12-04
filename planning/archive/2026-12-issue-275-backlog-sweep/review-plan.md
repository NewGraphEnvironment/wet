# Plan review: backlog sweep 2026-12-03 (#275)

Blockers raised: 1
Owner forks: 0

A Plan agent reviewed the plan, the draft file, the umbrella body, the bodies of #274, #276, #277, #242, #269 and #270, PR #278's file list and move 32's branch, against the tree at 7af3553 (2026-12-04 UTC). Each finding below was probed before it was folded in or declined. Folded findings are listed first.

## Folded

1. **Blocker (ordering): batch 38 would refuse move 32's catchment upload.** Confirmed: `trait_code_files` (`scripts/segment_traits_lib.R:187` on move 32's branch) names `R/wet_db_load.R`, `R/wet_segment_monthly.R` and `R/wet_catalog.R`. Move 32's decision 7 lets it merge with the upload owed. Batch 38's gate, its Order row and the umbrella body now say "after both the air and the catchment trees' uploads, or rerun both builds". It stays a gate, not a `**waiting**` state: the issue offers both routes.
2. **Ordering: batch 36 has the same edge with move 32.** Confirmed: `scripts/temp_baseline_traits.R`, `scripts/temp_baseline_lib.R` and `R/wet_temp_fill.R` are in `trait_code_files`. Folded into batch 36's gate, prose and the #269 edit. `waits on` is left unchanged, because it means a merge and this edge is about an upload (recorded under "Decided at the gate").
3. **Ordering (in flight): PR #278 edits `R/wet_temp_fill.R`, which move 32's build guards.** Confirmed from the PR's file list. Noted in the report's in-flight paragraph and the `**Verified:**` block, together with the `CLAUDE.md` and `research/temperature_network_model.md` overlap that batch 22's Touches line misses.
4. **Ordering: #276 would wait on batch 35's hand fetch.** Folded: batch 36's gate and the #269 edit let #276 ship first, and the ranking says so.
5. **Gap: `tests/testthat/test-wet_segment_traits.R`.** Confirmed: move 32's refusal test expects the error "timebase". Added to batch 38's Touches.
6. **Gap: `man/wet_db_load.Rd`.** The roxygen says "published discharge" and a key with a time column. Added.
7. **Gap: `CLAUDE.md` for batch 38.** Named in words, not backticked, so it makes no clash with move 29 (recorded under "Decided at the gate").
8. **Gap: the Bayesian alignment check in batch 36.** Confirmed: `scripts/temperature_bayesian_alignment_check.R:159` holds "leakfree regression    298.0" from `data/checks/temp_baseline.txt`. Added the script, and in words its new dated log.
9. **Gap: `tests/testthat/test-temp_baseline_lib.R`.** Added. The batch 35 ordering it raises is in the gate.
11. **Assumption: the table's name and the load record.** Confirmed: `wet_dataset_table()` derives `catchment.fwa_v1_segment_traits`, and `wet_load_record(conn, tbl[["schema"]], ...)` writes to `catchment.wet_load`. The gate drops "name"; the text says `catchment`.
12. **Assumption: key the no-time case on the unit word.** Folded into batch 38's prose and the umbrella body.
13. **Assumption: an amendment or "as registered".** Added to batch 36's gate.
14. **"The same chain" is loose.** Reworded in the draft, the Order row and the plan.
16. **Acceptance: #274's "Done when" signature and "no-op".** Confirmed: the signature at `R/wet_db_load.R:67` is `(conn, catalog, dataset, ...)`. Folded into batch 38, and a body correction was added to Phase 2.
17. **Acceptance: #277's `max(d$date)` line and the offline test.** Confirmed at `tests/testthat/test-wet_station_daily.R:293`. Folded into batch 30, the #242 edit and a body correction (08EE004 becomes 08EE013).
18. **Batch 30's name was inconsistent.** The section heading and #242's heading now match the Moves and Order rows.
19. **Batch 37's words claimed the loader.** Narrowed.
20. **#214's single line.** Now reads moves 19 to 24 and 31 to 33.

## Declined

15. **`water_balance_method.md` at 13,544 words.** The flag stands as measured. The sweep files no consolidation issue a day after move 12's consolidation, and says plainly in "Decided at the gate" that the owner can overrule this.
- **Public text: older `**Verified:**` blocks name soul's `research_check.sh`.** This predates this pass; the new block names it too, as the earlier ones do (corrected at code-check round 1). Phase 1's scan decides whether it counts.

## Confirmed as stated

10, 21, 22: no placement is wrong, batch 30's Touches line is complete for #277, and #274 needs move 32. The counts (45 open, 45 placed) and the file and line references were verified.

## Files the plan names

planning/backlog.md
planning/active/backlog_draft.md
planning/active/umbrella_33.md
planning/active/findings.md
planning/active/task_plan.md
planning/active/progress.md
R/wet_db_load.R
R/wet_segment_monthly.R
R/wet_catalog.R
tests/testthat/test-wet_db_load.R
tests/testthat/test-wet_station_daily.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_traits.R
scripts/temp_baseline.R
scripts/temp_baseline_recover.R
scripts/temp_fill_parity.R
scripts/temperature_bayesian_alignment_check.R
scripts/air_publish_lib.R
scripts/discharge_publish_own.R
data/checks/air_publish_2025.txt
research/runoff_prior_art.md
research/water_balance_method.md
