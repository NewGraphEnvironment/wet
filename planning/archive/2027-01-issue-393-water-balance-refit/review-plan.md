# Plan review for #393: Backlog move 53, the next refit of the water balance

Blockers raised: 1
Owner forks: 1

A read-only review of `task_plan.md` against the issue, its members (#389, #76, #334) and the code the plan names, 2026-12-28, before the baseline commit. Each finding was probed by reading the lines it rests on before it was folded or declined. 18 findings: 17 folded, 1 declined.

## What checked out

- The issue body in `findings.md` is the current one, the section added while move 52 was built included.
- A comment-only edit to `R/wet_zone_soft.R` and `scripts/wb_province.R` gives a new run key and leaves the zone stamp alone (`scripts/wb_province.R:61-70`, `R/wet_zone_soft.R:73-77`); the copy test parses without comments.
- `scripts/wb_fit_accept.R 20260717 <new>` can run with both fits under one run in the worktree's `data/wb/`. The only July tracked report Phases 4 and 5 read is the pooled-zone test's, which must be the remade one, and the plan restores the tracked reports after the acceptance.
- The pin moves at the right point: after the acceptance, before the tables.
- `scripts/segment_lut_area_lib.R` can be sourced by the stations script, `sla_class()` is vectorised, and `downstream` is the case.
- No script of Phases 4 and 5 stops on the changed area; the one assertion that a gauge's area is its polygon's is the split issue's.
- No test reads a report under the new release's date, so leaving the bundles to the split issue is safe for the suite and the package check.
- The receipt declaration needs no edit.

## Findings

1. **Blocker. Stale wording in hashed files the plan did not edit.** `scripts/wb_validate.R:287` prints "observed mm use the accumulated FWA area" into every validation report, `scripts/wb_cv_lib.R:47` says the same in a comment, and `R/wet_wb_fit.R:6-7` repeats the `zp<k>` wording #334 names at lines 24-25. All three are in the scoring list, so a later fix is another full rescore. Verdict: confirmed by reading; folded into Phase 1, with the routed comparison's header.
2. **Ordering. The merge and the upload contradicted each other.** After the pin, main names a shipped release that is not published, and `scripts/segment_group.R:107`, `vd_published()`, `scripts/segment_lut_area.R` and `scripts/segment_depth.R` refuse that. Verdict: confirmed; decision 5, Phase 5's question and the first owed item now say the upload comes before the merge, and a refused upload leaves the pull request unmerged.
3. **Ordering. No freeze after the tables.** The daily table and the BUILD stop on any change under `R/` or `scripts/` outside the publish list since the segment table, and the upload on any change at all since the BUILD (`scripts/discharge_publish.R:86`). Verdict: confirmed; decision 6, Phase 5's opening and Phase 6's scope.
4. **Gap. The shipped stations file would have been overwritten.** One path per release; the sweep reads it and a later checkbox wrote the remade file to it. Verdict: confirmed; decision 4 keeps the shipped file under `data/wb/_shipped/` in the worktree and sets it aside with its run at the end, and `CLAUDE.md` says what a July-release script then reads.
5. **Ordering. The changes report cannot come from the refit script's `--changes` mode.** It stops on another release and another old run (`scripts/wb_refit_accept.R:71,75`). Verdict: confirmed; `scripts/wb_release_changes.R` is written and tested in Phase 1, against the set-aside published tree.
6. **Gap. The climate at the gauges is the owner's.** The plan had decided it from the owner's answer to move 52, which answered another question. Verdict: agreed; open decision 4, the polygon recommended.
7. **Gap. Open decision 1 left out the gate.** The acceptance also sends the decision to the owner when the strict headwater gate fails, and the shipped fit passes it by 0.12 points. Verdict: confirmed (`data/checks/wb_validation_20260717.txt:17`); the option says a second question may follow and names the newest release served when the build starts; Phase 4 names the gate.
8. **Gap. Open decision 2 named no database, and its second option was untried.** Verdict: agreed; the question names the database with the main-flow tree, option (b) widens the trial and lists its undo in full, 08EC013 is expected to stay, and Phase 2 copies the stations files with their md5s checked. The issue's order, trial before the question, is kept by the option's own stop: any other station moving asks again.
9. **Gap. The sweep and the helper need more than one changed test.** The sweep's rollback check compares the arguments, which the present file does not change (`scripts/station_snap_sweep.R:249-252`), and a bare function name cannot be cast where there are two signatures. Verdict: confirmed; Phase 2 reads the definition by signature and tells the tie-break in the helper by what the function returns.
10. **Assumption. The routed comparison's pick would part from the published one.** It picks over `upstream_area_m2`; the tables pick before scaling. Verdict: confirmed (`scripts/pcic_routed_compare.R:69,79`, `scripts/segment_output.R:168-169`); Phase 1 has the pick read the polygon's area.
11. **Assumption. Nothing checks the tree's area against HYDAT's.** Verdict: agreed; the stations report gives gross, polygon and tree areas, acceptance stays the snap's, and a tree area more than 10 % from gross stops before any score.
12. **Ordering. Pooled-variant edge cases.** The comparison cannot run before the ten variants are rescored (`scripts/wb_aet_compare.R:48`); a July test that fixes nothing leaves the carried file and the acceptance stops; the new release's reports lack the test's sentence unless rescored after it. Verdict: confirmed; Phase 4's order and stops.
13. **Acceptance. The area comparison's middle column was ambiguous.** Verdict: agreed; it is a full refit under the same folds over the polygon's area.
14. **Acceptance. The acceptance report is one-shot and its old side untracked.** Verdict: agreed; the area report carries the remade fit's run key, stations md5, scoring md5 and the headwater error on the gauges of both, and the restore is checked by a diff against the tag.
15. **Assumption. Hard stops the plan did not name.** `scripts/wb_shape_daily.R:165,328` and the publish's checks on cfu, the share method and the daily shape. Verdict: confirmed; Phase 2 reads the three Bulkley gauges on the new stations file and Phase 4 checks the fit before the acceptance.
16. **Gap. The `CLAUDE.md` line named too few script families.** Verdict: agreed; scenario, coverage and channel-scale added.
17. **Gap. Two items for the split issue.** The segment table's July constants stay as a record, and the small-basin script is in the catchment tree's code list. Verdict: agreed; both in the split issue's list.
18. **Scope. A smaller first pull request for the snap sweep and the publish list.** Verdict: declined (decision 1): both are a few files with no long run, and a pull request of their own puts a merge between the trial and the stations file. Its two corrections are taken: one alignment row anchors on `scripts/wb_cv_lib.R`, not two, and the 14 scripts would not stop this BUILD, though listing them is still right.

## Files the plan names

```
CLAUDE.md
NEWS.md
R/wet_zone_soft.R
R/wet_wb_fit.R
R/wet_station_snap.R
man/wet_wb_fit.Rd
scripts/wb_province.R
scripts/wb_stations.R
scripts/wb_cv_lib.R
scripts/wb_score_md5.R
scripts/wb_fit_lib.R
scripts/wb_validate.R
scripts/wb_aet_compare.R
scripts/wb_pooled_test.R
scripts/wb_fit_accept.R
scripts/wb_run_compare.R
scripts/wb_refit_accept.R
scripts/wb_shape_daily.R
scripts/wb_share_donor.R
scripts/wb_output.R
scripts/wb_map.R
scripts/pcic_routed_compare.R
scripts/pcic_routed_lib.R
scripts/segment_lut_area_lib.R
scripts/segment_flow_lib.R
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/segment_group.R
scripts/discharge_publish.R
scripts/discharge_publish_own.R
scripts/vignette_data_lib.R
scripts/station_snap_sweep.R
scripts/temperature_bayesian_alignment_check.R
scripts/runoff_products_compare.R
scripts/departure_donors.R
scripts/departure_donors_rule.R
scripts/station_day_stamps.R
scripts/station_hydat_join_years.R
scripts/station_regulation_lib.R
scripts/station_snap_compare.R
scripts/station_sources_bound.R
scripts/station_sources_harvest.R
scripts/temp_flow.R
scripts/temp_flow_forms.R
scripts/temp_flow_inputs.R
scripts/temp_flow_lib.R
scripts/temp_flow_recover.R
scripts/temp_flow_rule.R
tests/testthat/test-publish_own.R
tests/testthat/helper-fwapg.R
tests/testthat/helper-hydat.R
tests/testthat/test-wet_station_snap.R
tests/testthat/test-wet_station_daily.R
research/station_snap.md
research/temperature_bayesian_alignment.md
research/water_balance_method.md
research/discharge_publish.md
research/monthly_error.md
research/segment_group.md
research/README.md
research/wb_runoff_annual.png
planning/backlog.md
data/checks/segment_lut_area.txt
data/checks/segment_depth_20260717.txt
data/checks/station_snap_compare_20260717.txt
data/checks/station_snap_sweep_20260717.txt
data/checks/stations_wb_20260717.txt
data/checks/wb_validation_20260717.txt
data/checks/wb_pooled_test_20260717.txt
data/checks/pcic_routed_compare_20260717.txt
data/checks/wb_output_20260717.txt
data/checks/wb_province_run.txt
```
