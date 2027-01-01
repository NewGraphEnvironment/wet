# Plan review for #418, backlog move 58

Blockers raised: 1
Owner forks: 2

One read-only reviewer read the drafted plan on 2027-01-01 against #418, #401, #411 and #413, their comments, batches 73 to 75 of the backlog and the code the plan names. Each finding was probed before it was folded in or declined. The counts are of what the review raised, before any was folded.

## Findings and verdicts

1. **Blocker, Phase 3: the article's rounding guard cannot hold for the kriging's figure.** The page rounds to 5 and holds the leak-free score within 5 of the blocked one rounded. The kriging scores 289.8 blocked, which rounds to 290, and 296.9 leak-free, 6.9 away. Two rounded levels would also show a gain of 5 where the report has 4.1 and 1.1.
   Verdict: confirmed against the page and `data/checks/temp_kriging.txt`. Folded: the page quotes the gain as a range, the bundle reads the gain and interval lines, and the guard is on the range and on each interval including zero.
2. **Gap, Phase 3: the word cap has about 12 words of room.** Confirmed by the page's own counting rule: 1,338 against 1,350. Folded: the budget is stated in the phase, with a ceiling of 1,450 and a reason if the revision goes over.
3. **Gap, decisions 1 to 3: the options left out what the seasons already seen give under the recommended answers.** With the two extreme fits out of the seasonal form's training the gain over all stations is about 7 °C-days (6.8 blocked, 7.4 leak-free), and the daily error over all stations is higher by about 0.003 °C.
   Verdict: confirmed from `data/checks/temp_holdout_sensitivity.txt`, weighting its two sets by their stations. Folded: both numbers are in the decisions, and decision 3 now recommends a stated tolerance, since a limit of zero on a difference of 0.003 °C decides by chance.
4. **Gap, decisions 1 to 3: the amendment window was stated wrongly.** The logger sites can be scored before the 2026 air, so the window closes at the first score of either source. Confirmed against the backlog. Folded into the decisions and the rule's header.
5. **Gap: four choices under "Decided at the gate" that the review thought the owner's.**
   - (a) The logger sites withholding at exactly 0. Verdict: an owner fork. Written under `## Open decisions` as decision 4.
   - (b) An extreme fit leaving the seasonal form's training alone, or both forms'. Verdict: an owner fork. Written into decision 2 as an option of its own.
   - (c) Batch 74 read by the baseline's 10 °C-day margin. Verdict: folded by dropping the reading (finding 12); nothing left to ask.
   - (d) A default registering where the owner has not answered. Verdict: declined. Every constant can be amended, dated, until the first score of either source; the header marks a default as one; the batch is dated.
6. **Gap, Phase 1: the rule left things that could be chosen after a score:** the daily error's definition, the run's calendar and air, the recovery's pass and fail lines, two entries missing from what had been seen, and "no verdict" against "not taken". Verdict: each confirmed against the code it cites. Folded into the header's list and the tests.
7. **Assumption, Phase 1: "what trains is fixed" rested on a cache nothing tracked names.** Confirmed: the seasonal script fits again when its stored scores are absent, under a key that moves with eleven files. Folded: the rule names the file by the run's code and by md5, and the stations over the limit; the scoring's need to leave a station out of the training goes into #401's body.
8. **Gap, Phase 2: the kriging's cross-validation cannot run on the second network as it stands.** Confirmed: the predictor wants a value per row of the network. Folded: a wrapper in the new lib lays the gauges over the network's rows, gauges first in the frame's order; no file in the kriging's code list is edited. The stored logger parameters hold 42 sites, not the 28 scored, so they are read by site id.
9. **Assumption, Phase 2: nobody had checked the 28 sites' segments are in the main-flow tree.** Probed for the plan: all 28 are. The tree's md5 against the first network's is reported by the build and stops nothing; the gauges' distances are the test.
10. **Gap, Phase 2: the identity test and a failed parity.** Folded: the two networks are compared on the distance matrix alone, since SSNbler's network numbers can differ between builds; a failed parity has the same way out as differing distances; and the plan now says when the recovery stands: distances identical or within 1e-9 relative, and the blocked pool made again at the gauges. The reviewer's other suggestion, running the parity before the rule is registered so the rule states a fact, is declined: the rule states it as a condition checked at every run, with what follows a failure.
11. **Gap, Phase 2: the leak-free pool at the sites.** A gauge connected to a site on the network but not among the logger pool's related gauges would stay in the pool. Folded: the build reports each such pair before the rule is written, and the plan says what the rule states for each outcome.
12. **Scope, Phase 2: a reading with a threshold #411 does not ask for.** Confirmed: the gauge rule reads nothing by a margin, and #411's acceptance is rows in a report. Folded: the reading is dropped, the report's layout is specified, and the build counts the sites with a training gauge within the fitted ranges before any site is predicted.
13. **Assumption, Phase 2: a copied build that nothing holds to the original.** Folded: the unchanged steps are taken from the first build's script with `tb_take()`, and that script joins the second network's code files.
14. **Gap: the publish code's exclusion list names none of the kriging's six scripts on main.** Confirmed by a grep. Folded: all ten go in, and the acceptance is a grep for each name, since the list's test only warns on an unlisted file.
15. **Ordering.** Folded: each registering commit is pushed once made; the bundle's test is committed with the bundle; the commit before the network's run names the lib; the two rule files a run holds are named.
16. **Gap, docs.** Folded: where the close-neighbour question sits once #411 closes; the page's heading in the present tense, with the changed anchor and the commit line expected in the comparison.
17. **Acceptance.** Folded: unchanged files are shown by a diff against main and not by a pattern that also matches the new reports; a test holds the new code list to what the script loads; the bundle stops unless the kriging's report and the baseline's are one frame's; the test allows the report's one decimal; the bundle's shape when Phase 2 scores nothing.

## Checked by the reviewer and found sound

- The logger pool's stored scores hold the traits, folds, related gauges, series, truth and each run's parameters, so no province run or air read is needed.
- `tkg_network_read()`, `tkg_network_key()`, `tkg_content()` and `tkg_ssn()` work for a second network with its own report and recipe; `tkg_weights()` works on a site's row; `tkg_recovery_first()` can be called with the first network's key.
- A site's row with no parameters of its own and traits from the logger frame can be predicted: the fit needs values on training rows only.
- Nothing in the plan edits a file in the four code lists or the first network's two files, and the research edits do not touch what the alignment check reads.
- The three parity tolerances are the ones the gauge scoring and the recovery already use.
- The seasonal term runs on dates, so a longer calendar shifts no phase.
- The bundle script takes a new element, and its clean-tree guard is met by the plan's order.
- All four gate questions of the backlog are asked in the owner's words.

## Files the plan names

```
CLAUDE.md
data-raw/temperature_vignette_data.R
data-raw/vignette_bib.R
data/checks/temp_baseline_loggers.txt
data/checks/temp_flow_20260717.txt
data/checks/temp_holdout_sensitivity.txt
data/checks/temp_kriging.txt
data/checks/temp_kriging_loggers.txt
data/checks/temp_kriging_loggers_network.txt
data/checks/temp_kriging_network.txt
data/checks/temp_kriging_recover.txt
data/checks/temp_seasonal.txt
data/checks/temp_seasonal_recover.txt
inst/vignette-data/temperature_chain_nodes.csv
inst/vignette-data/temperature_values.rds
planning/backlog.md
research/README.md
research/station_temperature_fill.md
research/temperature_network_model.md
scripts/discharge_publish_own.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_baseline_rule.R
scripts/temp_holdout_sensitivity.R
scripts/temp_kriging.R
scripts/temp_kriging_lib.R
scripts/temp_kriging_loggers.R
scripts/temp_kriging_loggers_lib.R
scripts/temp_kriging_loggers_network.R
scripts/temp_kriging_loggers_rule.R
scripts/temp_kriging_network.R
scripts/temp_kriging_network_lib.R
scripts/temp_kriging_recover.R
scripts/temp_kriging_rule.R
scripts/temp_seasonal.R
scripts/temp_seasonal_lib.R
scripts/temp_seasonal_reach_rule.R
scripts/temp_seasonal_rule.R
tests/testthat/test-publish_own.R
tests/testthat/test-temp_kriging_lib.R
tests/testthat/test-temp_kriging_loggers_lib.R
tests/testthat/test-temp_kriging_loggers_rule.R
tests/testthat/test-temp_seasonal_reach_rule.R
tests/testthat/test-temp_seasonal_rule.R
tests/testthat/test-vignette_data.R
tests/testthat/test-worker_exports.R
vignettes/articles/segment-temperature.Rmd
vignettes/articles/segment-temperature.bib
```
