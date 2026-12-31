# Plan review for #239 (backlog move 23: kriging on the stream network), 2026-12-29

Blockers raised: 1
Owner forks: 0

One read-only reviewer read `task_plan.md` and `findings.md` against #239, #223, the code they name and the fwapg fork's pilot, before the baseline commit. Each finding was probed by the planning session before it was folded or declined; the verdict says which. The counts above are what the review raised, before anything was folded.

## Blocker

- **B1. SSN2's tail-down exponential has no factor 3.** The plan wrote the hand-made covariance as sill × exp(−3 × distance / range) and truth B's range as 3 × distance / ln 2. **Confirmed** in the installed source (`SSN2:::cov_matrix.taildown_exponential`: `m * de * exp(-h / range)`); the 3 belongs to the fork pilot's reference model. **Folded:** the covariance and the range (distance / ln 2) are corrected in "Decided at the gate" and Phase 2. The other half of the claim held: one form serves flow-connected and unconnected pairs.

## Ordering

- **O1. The recovery ran before the scoring script existed, though the code list names the scoring script.** Confirmed against `ts_code_files` and move 45's order. **Folded:** both scripts are written and checked in Phase 2; Phases 3 and 4 are runs.
- **O2. The network's key was over "the code", and the lib changes in every later phase.** Confirmed by reading the plan against itself. **Folded:** the network's functions live in `scripts/temp_kriging_network_lib.R`; the key is over that file and the network script, neither edited after Phase 1; the candidate has its own code list.
- **O3. `/code-check` on Phase 2 came after the registering commit.** **Folded:** it runs before the pilot is used and before the rule is registered; the rule and its test are registered together in a commit of their own, as move 45's were.
- **O4. Phase 1's code-list test named scripts that did not exist yet.** **Folded:** the test lands in Phase 2, when every file it lists exists.

## Gap

- **G1. The PASS lines were said two ways and were incomplete.** **Folded:** Phase 2 writes each line as truth, pool, candidate, thetas and stations; the leak statistic is read at the 97 stations with a related station in another fold; the "can fail" line reads the kriging in three pools known to leak (blocked, and the baseline's two planted pools).
- **G2. The design-settling step had no criterion, ladder or next step.** **Folded:** a pilot of 20 sets under another seed; predicted z at four set counts; a stated ladder (truth A's network share, then the weaker "can fail" line); then a stop to the owner with nothing real scored. The rule's header lists what had been seen at registration.
- **G3. What follows a failed recovery was looser than the precedent.** The reviewer wrote it as a question for the owner. **Folded as the precedent, not asked:** move 45's plan already decided it (a failed recovery goes to the owner as it is, and no setting is tuned to reach a PASS), and this plan takes that decision over, so no option is left open. Tuning is confined to simulated data before the rule is registered.
- **G4. Which way a kriging station-year with no GSDD is counted.** Confirmed: `tb_statistic()` drops a station-year for every run when one run lacks it. **Folded:** move 45's way: a run printed beside never moves the baseline's statistic; the kriging's missing years are counted and named.
- **G5. `test-worker_exports.R` cannot follow the seasonal lib's worker set-up.** Confirmed by reading the test's walker. **Folded:** the workers use the calls that test walks, and both scripts join its list.
- **G6. Another check holds five sentences of the section Phase 5 rewrites.** Confirmed in `scripts/temperature_bayesian_alignment_check.R`. **Folded:** a Phase 5 checkbox keeps them word for word and runs the check.
- **G7. Interfaces a builder would have to invent.** **Folded:** `tkg_predict()`'s and `tkg_cv()`'s arguments are written out, and `tkg_cv()` takes the predictor as an argument so its sets can be held to `tb_cv()`'s.
- **G8. A failed fit stopped the whole run.** **Folded:** one retry from starting values in the rule; in the recovery a second failure is counted and falls back to the fit with no network part, and more than 1 % fails the recovery; in the real scores it stops. Fits on a boundary are counted. The nugget's floor (confirmed in `SSN2:::cov_matrix.nugget_nugget`) is in the covariance test.
- **G9. Smaller things.** **Folded:** the Database sentence in `CLAUDE.md` is corrected without crediting this move; the article sentence names the new issue; `NEWS.md` gets a development heading; the roadmap's line is an owed item; SSN2's version is in the code's md5; the end-to-end part is 3 sets under truth B; the nearest-neighbour distance is over the 185 stations that have one; the recovery holds truth B's range to the loaded network; joining segments are taken by `downstream_id` and checked against the pilot's tables, which join by the lines' ends; `SSN2` joins `Suggests` in Phase 2; the scoring parity holds both pools.

## Assumption

- **A1. That the recovery fits its budget.** Unmeasured. **Folded:** Phase 1 ends with one timed fit on the real object, and Phase 2's set count is chosen from the pilot and that timing, inside 24 hours.
- **A2. That a tail-down fit shows the blocked leak under truth A.** Unknown until the pilot. **Folded:** the ladder in Phase 2, and a third PASS line under truth B (below).
- **A3. That SSN2 handles a network with one station, or none observed.** Read in its code, not run. **Folded:** a test on SSN2's example in Phase 2 and a check on the real object at the end of Phase 1.
- **A4. That all three off-line gauges on the river's own segment give the frame's 640 pairs.** The plan had measured another placement (630). **Measured now:** 640 of 640 with all three moved. **Folded** into the decision and `findings.md`; the build checks it before SSNbler runs.
- **A5. That 1e-8 parity with the regression holds on the real traits.** **Folded:** the recovery opens with that parity on one simulated set on the real traits and folds.

## Scope

- **S1. The registered model reads no additive function value, yet Phase 1 builds and gates them.** True. **Declined, with the reason written under "Decided at the gate":** the joining segments and the values stay, because that is the recipe SSNbler has run clean on these lines, the pilot's tables check the subset rule through them, and their equality with the whole tree's is the test that no joining segment is missing.
- **S2. None of the three split pieces is in #223's Acceptance.** Agreed; said in the plan.
- **S3. Not editing `scripts/temp_baseline.R` is right.** No change.

## Acceptance

- **AC1. Every Acceptance item has a checkbox.** The research checkbox now names the restated outcome.
- **AC2. Nothing that could fail read truth B.** **Folded:** a third PASS line: under truth B, in the blocked pool, the kriging's squared error less the regression's is below −3 Monte Carlo standard errors.
- **AC3. "One SSN object per basin" becomes one object with a network per outlet.** The edit to #223's body says so in those words.
- **AC4, AC5.** No finding: five phases in one pull request matches the earlier move; neither issue's comments ask for anything else.

## What the reviewer concluded is sound, and checked

The leak statistic holds for a kriging whose covariance is estimated on the training stations (the prediction is a function of the training thetas alone); settling the simulation on simulated data before registration; reusing the blocked fit where the training set is the same set (112 stations reuse, 97 refit); the nugget-only parity; `tb_verdict()` taking a further candidate; no file in an existing code list edited or forced; no decision that is the owner's alone; no private name, host name or home path in the planning files.

## Files the plan names

```
scripts/temp_kriging_network_lib.R
scripts/temp_kriging_network.R
scripts/temp_kriging_rule.R
scripts/temp_kriging_lib.R
scripts/temp_kriging_recover.R
scripts/temp_kriging.R
tests/testthat/test-temp_kriging_network_lib.R
tests/testthat/test-temp_kriging_lib.R
tests/testthat/test-temp_kriging_rule.R
tests/testthat/test-worker_exports.R
tests/testthat/test-temp_seasonal_lib.R
data/checks/temp_kriging_network.txt
data/checks/temp_kriging_recover.txt
data/checks/temp_kriging.txt
data/checks/temp_baseline_own_line.txt
data/checks/temp_baseline.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
scripts/temp_baseline.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline_recover.R
scripts/temp_fill_validate.R
scripts/temp_seasonal_lib.R
scripts/temp_seasonal_rule.R
scripts/temperature_bayesian_alignment_check.R
scripts/segment_depth.R
scripts/segment_lut_area.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
R/wet_donor_mean.R
R/wet_cv_folds.R
research/station_temperature_fill.md
research/temperature_network_model.md
research/README.md
CLAUDE.md
DESCRIPTION
NEWS.md
planning/backlog.md
```
