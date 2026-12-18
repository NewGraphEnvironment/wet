# Plan review for #240 (move 24, batch 26: #219), 2026-12-16

Blockers raised: 3
Owner forks: 3

One synchronous Plan review of the drafted `task_plan.md`, read against #240, #219, `planning/backlog.md`'s section 26 and the code. Each finding was probed before it was folded. "Folded" means `task_plan.md` now says it.

## Blockers

- **B1. The pilot's report names the script's commit (`script: … at <short sha>`, `scripts/channel_scale_pilot.R` line 936), so a byte-identical rerun parity between base and branch cannot pass.** Probed: confirmed. Folded: the pilot is left as it is, which `scripts/scenario_basis_lib.R`'s header had already recorded. The parity check moves to the scenario-basis report from the cache, with its commit line removed.
- **B2. A rerun of the old pilot has no fetch switch, so a cache miss would send a request to PCIC.** Move 34 declined such a rerun for this reason. Folded: no rerun of the pilot at all. The new lib refuses any request unless fetching is on.
- **B3. Decision 1 counted series, not requests.** The pilot's log holds 2,349 requests, 1,754 of them answered 422, from batching by subid prefix where PCIC serves Kettle, Okanagan, Columbia and the coast as separate domains. Probed: 1,754 422s and 595 200s, confirmed. Folded: batching by served domain (from the cached NetCDFs' `domain` attribute) and a request only where the outlet's listing names the run. A dry run counts the requests before decision 1's first one, and decision 1 now says so (owner fork).

## Gaps

- **G1.** The coast has 8 GCMs (no TaiESM1). Probed against the listings: 74 coast outlets with 8. Folded.
- **G2.** The baseline's degree days come from `gsdd_year()` (`scripts/temp_fill_validate.R` line 153), not from a bare `wet_temp_gsdd()`, and no rule covered a PCIC year with no GSDD. Probed: confirmed. Folded: taken through `tb_take()`, with an NA clause in the rule.
- **G3.** The daily error was on every shared day, not on the baseline's days. Folded: the baseline's days decide, and all shared days are printed as context.
- **G4.** The outlet's upstream area has no column in `pcic`, and on the station's own segment the ratio barely moves. Folded: no area threshold in the rule. The 41 stations without an outlet are reported with their nearest downstream outlet's ratio, deciding nothing.
- **G5.** "Restore the defect" for the fetch switch would make a real request. Folded: testthat with a stubbed transport or a refusing host.
- **G6.** `CLAUDE.md`, `research/pcic_hydrology.md` and `research/README.md` still say the access decision is pending, and the scenario-basis bullet says it copies the pilot's helpers. Folded into Phase 4.
- **G7.** #219's "Count what can be scored first" was not a report section. Folded: the report opens with the counts.
- **G8.** There was no guard that the frame, the scores and the water cache are the tracked baseline's, and no `WET_DATA_ROOT` for a worktree. Folded.
- **G9.** The segment-temperature article's chain node for PCIC was not mentioned. Folded: left alone, since the article is revised when #223 has run too.
- **G10.** progress.md named a Resume block that did not exist yet. Declined: step 10 of the park writes it.

## Assumptions

- **A1.** A distance threshold on CMIP6 degree days fails whatever the model's skill: the median interannual SD is 152 degC-days and 77 stations have one truth year. Folded into decision 2a (owner fork): an exchangeability range test over stations with at least 3 truth years, plus a median bias band.
- **A2.** 8 of the 15 paired stations are regulated, while PCIC's series are naturalized. Folded into decision 2a (owner fork): verdicts on natural stations, with regulated stations as a breakdown.
- **A3.** The comparator was hard-coded as leak-free regression. Folded: it is read from `scores$verdict`, in both pools.
- **A4.** The numbers seen before registration were not listed. Folded: a "known before registration" list in the rule.
- **A5.** The lock was not specified. Folded: pid, host and start time, with stale-lock handling.

## Scope

- **S1.** Extracting the pilot's helpers reverses `scenario_basis_lib.R`'s recorded choice. The review offered it as an owner fork. Decided as a mechanism: the generic helpers move from `scenario_basis_lib.R` into `scripts/channel_scale_lib.R`, which keeps one copy, and the pilot is untouched.
- **S2.** There were two listing caches. Folded: one cache in the lib's format, seeded from the pilot's.
- **S3.** The logger pool was not mentioned. Folded: out of scope, since it is not in the frame.
- **S4.** The terms are already read in `research/pcic_hydrology.md`. Folded: cite from there.

## Ordering

- **O1.** PR #340 changes the baseline's code, not only its data. Folded: Phase 3 starts only after it merges.
- **O2.** The rule's sha was to go into a script that does not exist yet. Folded: it goes into Phase 3's script, enforced by `fetch_guard()`.
- **O3.** Move 25 needs to know which lib and cache to use. Folded: the PR body says so.

## Acceptance

- **AC1–AC6.** The circular checks (a request count read from the log, baseline scores read from their own file, a registration check on a fresh log) and the switch test that would make a real request are replaced by the independent counts, the full-frame `gsdd_mae` against the tracked report, `fetch_guard()` and stubbed tests. Folded.

## Files the plan names

```
planning/active/task_plan.md
scripts/channel_scale_lib.R
scripts/channel_scale_pilot.R
scripts/scenario_basis_lib.R
scripts/scenario_basis.R
scripts/channel_temp_rule.R
scripts/channel_temp_compare.R
tests/testthat/test-channel_temp_rule.R
scripts/temp_baseline.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_fill_validate.R
scripts/runoff_products_rule.R
tests/testthat/test-runoff_products_rule.R
R/wet_temp_gsdd.R
inst/vignette-data/temperature_chain_nodes.csv
data/checks/temp_baseline.txt
data/checks/channel_scale_pilot_20260717.txt
data/checks/scenario_basis_20260717.txt
data/checks/channel_temp_compare.txt
research/pcic_channel_scale.md
research/pcic_hydrology.md
research/README.md
CLAUDE.md
```
