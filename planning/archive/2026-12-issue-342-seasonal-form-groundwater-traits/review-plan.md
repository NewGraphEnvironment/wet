# Plan review: #342, backlog move 45 (the seasonal form, floodplain share and groundwater on the temperature baseline holdout)

Blockers raised: 1
Owner forks: 2

Reviewed 2026-12-28 by a reader with no prior context, against #342, #331, #332, #333 and the code the plan names, before the baseline commit. Each finding was probed before it was folded or declined. The counts are of what the review raised, before anything was folded.

## What the review confirmed

- `tb_predict()` and `tb_cv()` size their results from the theta's columns, so five parts go through unchanged.
- `tf_fit_all()` with no flow input fits the three-parameter and seasonal forms alone, and it, `tf_nm()` and `tf_run()` need nothing outside `scripts/temp_flow_forms.R` and the package.
- `cover()` reads only its arguments and `wet:::wet_fwa_upstream()`; an existing test already takes it from the frame script.
- No code list and no alignment `scope` entry names a file the plan creates.
- The five-part theta is linear in the run, so least squares, the plain mean and the donor mean are sound, and the inverse is defined at a swing of zero.

## Findings

1. **Blocker**: the recovery gates the real run, yet none of its settings was fixed, and #325's own recovery gained only 15.2 at a 3 °C swing against a margin of 10. Probed: `data/checks/temp_flow_recover.txt` says 15.2. **Folded**: every setting is fixed in Phase 1 (stations, base parameters, noise, phase, seed, refits), the must-pass swing is 6 °C with 1.5 and 3 printed as the rule's power, and a FAIL goes to the owner untuned.
2. **Gap**: the recovery checked verdicts only, though the seasonal term trades against the other parameters. **Folded**: check 1 holds each refitted form to the noise-free truth, and the refitted theta's error is printed by part.
3. **Gap**: which runs define the station-years a rule reads was unsaid; `tb_statistic()` drops a station-year when any run lacks a GSDD. Probed in `scripts/temp_baseline_lib.R`. **Folded**: the deciding runs define the set, printed runs never shrink it, left-out counts print by set, and a set with over 10 % left out gets no verdict.
4. **Scope, owner fork**: taking the seasonal form "on each set where it is taken" gives two tries at the margin and could overturn #325's registered outcome outside the group. **Written under Open decisions** as decision 3.
5. **Acceptance**: the stored 293.9 and 298.0 rest on a paired set of seven runs. **Folded**: parity compares `gsdd` station-year by station-year for the two regression runs.
6. **Assumption**: the hint is on own fits; point estimates at 52 stations carry no uncertainty. **Folded**: a 90 % interval on each gain is printed beside, and decision 2 tells the owner the likeliest outcome at 10 is "not taken".
7. **Gap**: Phase 2 had no recovery that gated anything, and a station's own `eq0` as a planted trait passes trivially. **Folded**: the script runs two plants at the start of every run and stops on either failing; the signal plant is `eq0` plus noise of its own spread; "Decided at the gate" now says which phase has a recovery report.
8. **Gap**: the groundwater decision said the winter share "exists on every segment", and neither groundwater measure's coverage was counted. The review's own reason (routed PCIC in Peace, Fraser and Columbia only) did not hold: that is the gridded product, and routed PCIC had flow at 207 of 209 stations on the earlier frame. **Folded in part**: the decision's wording is corrected, and both measures are counted in the tabling step before the rule is registered.
9. **Assumption**: a baseflow filter passes snowmelt, glacier melt, lake storage and regulation as baseflow; the years were unsaid. **Folded**: the decision and the rule say what the filter cannot tell apart, a pass means a signal exists, the years and their minimum are fixed, and natural stations and non-lake-outlets print beside.
10. **Gap**: partial coverage: `tb_predict()` stops on too few stations and silently drops a trait with no spread. Probed in `scripts/temp_baseline_lib.R`. **Folded**: such a candidate prints no verdict, related pairs are taken by index, and parity is one all-station run through the same function.
11. **Gap**: the floodplain recipe left the flood-factor field, the union, the rows across a group boundary, where the intersection runs, the projection, the gate's denominator and real zeros unsaid. **Folded** into the floodplain checkbox, which now runs only if decision 5 keeps the trait.
12. **Assumption**: "no large download" was unmeasured, and the monthly reader takes up to 1.8 GB with no `groups`. Probed in `R/wet_segment_monthly.R`. **Folded**: sizes are read first with a 2 GB cap, and the reader is given `groups`.
13. **Gap**: an unanswered threshold registered on the plan's default cannot be redone after scores. **Folded**: with decision 1, 2 or 4 unanswered the build stops at the rule's draft; decision 1 now says the threshold becomes the line between reaches.
14. **Scope**: the holdout question was mechanism, since the gauges decide in both options. **Folded**: moved to "Decided at the gate", saying the owner can ask for the logger sites.
15. **Scope, owner fork**: the 100-station minimum governed every candidate but sat inside one option. **Written under Open decisions** as decision 4.
16. **Ordering**: the trait rule is registered after Phase 1's scores. **Declined in part**: the rule's header says so and lists them; both rules are not registered up front, which would undo one phase per batch, and Phase 1's scores are of forms, with no candidate trait in any fit.
17. **Scope**: more than one comfortable pull request, the floodplain trait the cleanest cut. **Folded**: decision 5 now recommends leaving #332 out of this move, with the drop written as a Phase 1 checkbox.
18. **Gap**: no existing test compiles and Rcpp is not in `DESCRIPTION`. Probed. **Folded**: a test that runs a form compiles into its own environment and skips without Rcpp.
19. **Gap**: `scripts/discharge_publish_own.R` lists the scripts no segment table is built from, and its test warns on one left off. Probed: #325's scripts are absent from it. **Folded**: a Phase 3 checkbox lists the new scripts; #325's are named in the pull request and left to their own change.
20. **Acceptance**: what marks each member done, the rule tests' cases and the alignment check's report were unsaid. **Folded**: "Decided at the gate" says what marks each member done, each rule's test cases are listed, and the alignment check is not rerun because nothing in its scope changes (the validation's diff line holds that).

## Files the plan names

```
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_recover.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_fill_validate.R
scripts/temp_flow_forms.R
scripts/temp_flow_lib.R
scripts/temp_flow_rule.R
scripts/temp_flow_recover.R
scripts/temperature_bayesian_alignment_check.R
scripts/discharge_publish_own.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
R/wet_donor_mean.R
R/wet_cv_folds.R
R/wet_segment_monthly.R
R/wet_catalog.R
R/wet_station_daily.R
R/wet_hydat.R
tests/testthat/test-temp_baseline_lib.R
tests/testthat/test-temp_flow_rule.R
tests/testthat/test-publish_own.R
data/checks/temp_baseline.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
data/checks/temp_flow_20260717.txt
data/checks/temp_flow_recover.txt
data/checks/temp_flow_inputs_20260717.txt
research/station_temperature_fill.md
research/catchment_traits_segments.md
research/README.md
planning/backlog.md
DESCRIPTION
CLAUDE.md
NEWS.md
```
