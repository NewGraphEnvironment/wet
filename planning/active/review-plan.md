Plan review for #427, 2027-01-01: the plan against the issue, its comments and the code it names.
Blockers raised: 4
Owner forks: 2

One reviewer, with none of the planning context. Each finding was tested before it was folded; none was declined. No second review was run, because the two owner forks send the plan to the owner anyway. The reviewer read the plan while it still had a correction factor on every range; the probe that made it a fallback came in during the review.

## Blockers

- **B1. The training rule drops three of the 209** (08KH006, 08MH141, 08NM050 sit off their polygon's own line). True, by `data/checks/temp_baseline_own_line.txt`. Folded: the 209 train as the frame holds them, and the rule decides only what is added.
- **B2. One of the "Skeena's 17" is not in the Skeena, and one has no estimate.** True, by a query: 08EG016 is on code 910.784071, and 08ED001's reach is a line through a lake. Folded: 16 gauges, chosen by watershed code; 08ED001 named as having no estimate; the prefix column dropped.
- **B3. Check and map share one report, and the map's guard refuses what the map writes.** True by reading. Folded: two scripts, two reports, and the map's functions written in Phase 1, before the check's report is made.
- **B4. The check as named does not score the map's method.** True: `tb_cv()` passes the traits to `tb_predict()` with nothing held. Folded: `tb_cv()` first, to give the tracked scores again; then the map's own predict function, which the rules read.

## Gaps

- **G1, G2. The draws' correlation and the own-fit error were not defined, and the second could use the hidden station's own record.** True: `tb_predict()` returns no correlation. Folded: both defined, the hidden station's test group left out, whole stations drawn so that errors do not cancel over ten years.
- **G3, G4. The factor was under-defined, and the average needs its own.** Folded: no factor unless the range holds under 85 % or over 95 %; what it multiplies and how it is found are fixed; seasons and averages judged apart.
- **G5. The range is untested under 5.35 km².** Folded into the error method, decision 2 and the captions.
- **G6, G7. What the taken functions depend on, and the data paths.** True: `fill_files()` defaults to `fill_read_date`, and `tbl_near()` reads a constant of the rule file. Folded into Phase 1.
- **G8, G9. Watershed codes, lake lines and geometry come from the database.** True: the published trait tree carries no codes. Folded.
- **G10. Where the loggers' fits are.** Folded, with the tracked logger scores as a second thing to give again.
- **G11. "Reads one value" had no window for a gauge with no complete season.** Folded.

## Acceptance

- **A1, A2. The sample made again skipped the settings and the range, and one check could not fail.** Folded: `stats::lm()` for the settings, the range of 20 in plain R; the check that could not fail is now a count.
- **A3. The worker test follows only `clusterApplyLB()`, and a compiled function does not travel.** True by reading the test. Folded.

## For the owner

- **O1. The count in decision 2 was wrong.** True: 48,872, not 53,000. Folded.
- **O2 (fork). Letting small streams cool with size was decided in the plan, and it moves the map by more than the gap between the two trout lines.** Folded: it is now a choice in decision 2.
- **O3 (fork). Keeping only the figures back would still have published what the map says.** True. Folded: decision 3 now covers the map's report, the research page and the news line; the estimates were taken out of `findings.md` for the same reason.
- **O4, O5. Pictures, not a layer, for a phone; and the reason in decision 1 was misworded.** Folded.
- **O6. Falling back to the 209 departs from the issue.** Kept, since the margin is fixed beforehand; the final report tells the owner if it happens.

## Scope

- **S1, S2. `beyond` goes past the issue, and some scores were already read.** Folded: both are said in the plan.

## Files the plan names

```
CLAUDE.md
NEWS.md
R/wet_air_daily.R
R/wet_segment_traits.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
data/checks/air_publish_2025.txt
data/checks/segment_traits_768876badf.txt
data/checks/temp_baseline.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_loggers.txt
data/checks/temp_baseline_own_line.txt
inst/cartography/wet_temperature.csv
research/README.md
research/station_temperature_fill.md
research/temperature_network_model.md
scripts/temp_baseline_lib.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_baseline_traits.R
scripts/temp_fill_validate.R
scripts/temp_flow_forms.R
tests/testthat/test-worker_exports.R
```
