# Plan review: backlog move 52 (#392)

Blockers raised: 1
Owner forks: 1

Reviewed 2026-12-28 by a separate reader against the issues, the code and the reports. Neither the review nor the checks on it applied the fit to these segments. The reviewer opened `data/checks/segment_flow_compare_20260717.txt`, which prints flows on five of them.

1. **Blocker: a published depth with no own depth had no answer in the rule.** Folded. Reproduced: 37 segments of the case have no covered ground of their own, 235 under half, 622 under 0.95. Both kinds are kept apart and numbered; covered ground with no depth is still refused.
2. **Gap: the control was 16,439 polygons by a narrower test than the plan stated, and dropped the segments with small gaps.** Folded. Reproduced: 20,371 by codes alone, 16,439 when the lookup must agree too. The wide one is used.
3. **Gap: "unresolved" was not fully defined.** Folded: the segment that stands for a polygon, the denominators, the least size of the second count, a zero depth, and what is recommended on unresolved.
4. **Gap: the difference had no stated base.** Folded: own over published, less one, tested on both signs.
5. **Assumption: the control tests method at the outlet only.** Folded into what the finding does not show, and the count is printed by how the tree came by the area.
6. **Gap: the published side's means need whole basins.** Folded as a step of its own..
7. **Gap: "about a minute" did not fit the md5 checks.** Folded: two to four minutes, the md5s not cached.
8. **Gap: a two-group trial works only for groups that reach no other.** Folded: ADMS and ATNA, checked in the closure report.
9. **Gap: a scoring md5 does not tell two runs' fits apart.** Folded. Reproduced: two fits share it with other zone coefficients, their daily shapes equal today. Read by the manifest's run, with a check on one group's published days.
10. **Gap: the gauge rows did not hold what #389 chooses between.** Folded: the fit's inputs on both grounds, and the area ratio.
11. **Acceptance: the worker test lists its scripts by hand.** Folded. Reproduced.
12. **Ordering: each new script is listed for the publish guard in the commit that adds it; the rule is shown to come first by ancestry.** Folded.
13. **Scope: measuring every segment in place of a sample is fine.** Nothing to change.
14. **The owner's question** (the fork): it filled in an unanswered gate, left out what a yes costs, and did not say which segments decide or that it counts in percent. Folded into the question under "Open decisions"; unanswered, the build now stops before any depth. A floor in mm is not put to the owner: the count without differences under 10 mm is printed beside the verdict.

## Files the plan names

```
planning/backlog.md
scripts/segment_depth_rule.R
scripts/segment_depth_lib.R
scripts/segment_depth.R
tests/testthat/test-segment_depth_rule.R
tests/testthat/test-segment_depth_lib.R
tests/testthat/test-publish_own.R
tests/testthat/test-worker_exports.R
data/checks/segment_depth_20260717.txt
data/checks/segment_lut_area.txt
data/checks/segment_output_20260717.txt
data/checks/segment_flow_compare_20260717.txt
data/checks/discharge_publish_20260717.txt
data/checks/wb_validation_20260717.txt
scripts/discharge_publish_own.R
scripts/segment_lut_area_lib.R
scripts/segment_lut_area.R
scripts/segment_flow_lib.R
scripts/segment_flow_compare.R
scripts/pcic_routed_lib.R
scripts/wb_fit_lib.R
scripts/wb_output.R
scripts/segment_group.R
scripts/segment_output.R
scripts/segment_daily_output.R
R/wet_catalog.R
R/wet_ws_fetch.R
R/wet_upstream_means.R
R/wet_upstream_sums.R
R/wet_donor_mean.R
R/wet_wb_raw.R
R/wet_wb_adjust.R
R/wet_share_predict.R
R/wet_shape_predict.R
research/discharge_publish.md
research/water_balance_method.md
research/README.md
CLAUDE.md
```
