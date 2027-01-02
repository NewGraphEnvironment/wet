Review of the plan for #428, 2027-01-02, by a fresh reader, before the baseline was committed
Blockers raised: 0
Owner forks: 0

Each finding was checked before it was folded in; the ones that rest on a fact were measured again. All 15 are folded into `task_plan.md` or `findings.md`.

1. Gap: the simpler model was described and not written down. Folded: the exact call, its days, its floor.
2. Gap: 08LG048, which reads 4.0 °C on all 586 days, would train. Confirmed. Folded: a one-value sensor does not train; 269 and 614 in place of 270 and 615.
3. Gap: the 30-day air had no stated source. Confirmed: 8 PSF test seasons at 8 sites begin under 29 days after the record. Folded: made from the full air series.
4. Gap: a mistyped label keeps a station's slope, silently. Confirmed on made-up data: with `discrete = TRUE` the slope is `s(a,s)`, and excluding `s(s,a)` gave 5.72 and 7.65 for two labels where the right exclusion gives 6.57 for both. Folded: labels from the fit, and a test.
5. Gap: no step fitted the chosen model. Folded into Phase 3: both retrained models are fitted and saved.
6. Gap: two steps of the rule did not say how they count. Folded.
7. Gap: PSF's filled days could move the truth. Confirmed: 6 days in 4 tracked seasons. Folded: every run is scored on our own days.
8. Gap: the leak check could pass on cached air2stream fits. Folded: it makes them again, and the planted leak must be caught in each model.
9. Gap: nothing held the new air to the gauges' build. Confirmed `tbl_same_build()` does it. Folded.
10. Gap: functions for codes, order and placement were not named. Folded.
11. Gap: stream order depends on which reach is read. Confirmed: 4 of the 209 are on orders 1 and 2 by the frame's reach, 1 by the station table's. Folded: the table's.
12. Gap: an assumed clock could be read as one in doubt. Folded: the filter is written out, assumed clocks kept.
13. Assumption: the built station table could be made again under this work. Folded: a copy, and the score files beside it named as not to be opened.
14. Acceptance: "group" and "collectors" were loose where privacy depends on them. Confirmed: `organization` has 31 values and none missing at the stations used. Folded.
15. Assumption: 73 and 75 drainage groups. Folded: only the 73 with a test site need a fit.

## Files the plan names

```
scripts/temp_retrain_rule.R
scripts/temp_retrain_lib.R
scripts/temp_retrain_inputs.R
scripts/temp_retrain.R
tests/testthat/test-temp_retrain_rule.R
tests/testthat/test-temp_retrain_lib.R
tests/testthat/test-worker_exports.R
data/checks/temp_retrain_inputs.txt
data/checks/temp_retrain.txt
research/station_temperature_fill.md
research/README.md
scripts/discharge_publish_own.R
CLAUDE.md
DESCRIPTION
NEWS.md
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_baseline_traits.R
scripts/temp_fill_validate.R
scripts/temp_loggers.R
scripts/station_sources_lib.R
scripts/station_regulation_rule.R
scripts/station_regulation_lib.R
scripts/pcic_routed_lib.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
R/wet_cv_folds.R
data/checks/temp_baseline.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_loggers.txt
```
