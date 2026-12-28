# Plan review for #385 (backlog move 51: scenario flows per segment), 2026-12-27

Blockers raised: 0
Owner forks: 1

One reviewer read the plan against #385, #382, the batch's text in `planning/backlog.md` and the code the plan names, at 87378522, read-only: no script run, no test run, no request to PCIC. Each finding was probed here before it was folded.

## Findings

1. **Scope: the fetch is not on record as decided. Confirmed; written under `## Open decisions`.** The owner's answer of 2026-12-19 reads "PCIC's `/data/` for the Fraser check" (`planning/archive/2026-12-issue-241-scenario-checks/task_plan.md`, "Decisions"), and `research/pcic_hydrology.md` scopes it to that script's fetch run. #382's body records the manners and is not itself an answer. This read is three times that one. The plan now asks, with holding the fetch as the default, and its citation is reworded. The reviewer found the split itself within #385's split clause, provided #382's text is moved and not dropped: Phase 5 says so.
2. **Ordering: the checks that need no PCIC file ran after the fetch. Confirmed; folded.** Rule 5 held its parity before asking for a file. Phase 2 now runs every cache-only check and the whole 1981–2010 build before Phase 3's fetch. The check of the main-flow tree and lookup's md5s is first, with what follows a mismatch said: the tracked segment report names a province run this machine may not hold, so whether its database is the one the tables were built on is unproven until that check runs.
3. **Ordering: Phase 1 listed a script that did not exist yet. Confirmed** (`tests/testthat/test-publish_own.R` requires every listed file to exist); **folded:** the lib joins the list in Phase 1, the script in Phase 2.
4. **Acceptance: "the Fraser's share of the case" had no reference. Confirmed** (the tracked segment report gives the case for the province only; its "By basin" table gives basin 100's segments, 1,012,101); **folded:** the Fraser's segments are defined by their lookup polygon and held to that count, and the case count is reported as a number.
5. **Gap: the fetch's run conditions were thinner than the earlier fetch's. Confirmed** (`pcic_lock_hold()` stops on a held lock and does not wait; `wet_pcic_fetch()` downloads to a temporary file in the cache directory); **folded:** the job runs detached with the machine kept awake, a held lock means the job is started again later, unfinished downloads are removed before a restart, and a run short of 2099-12-31 is the owner's.
6. **Assumption: two things the reuse depends on. Confirmed** (after `install_paced_transport()` a probe of an uncached file goes through the paced transport; the lib sources its own with `local = TRUE`); **folded** into Phase 1's lib and Phase 2's script.
7. **Ordering: `/code-check` came after the build, and the cache was keyed on the lib's whole text. Folded:** the review of the lib and script runs before anything is accumulated, and the key is the inputs, the `R/` files the accumulation calls and a version constant.
8. **Gap: one report line read a table fwapg builds. Confirmed; folded:** the count of segments by PCIC domain moves to the routed half's issue.
9. **Acceptance: the pairwise oracle works a whole watershed group, not a sample of polygons. Confirmed** (`wet_upstream_pairs(conn, wsg)`); **folded:** one headwater group of the Fraser.
10. **Acceptance: three Validation lines. Folded:** the log's seconds include the pause, so pacing is proved by the lib's test and the log shows spacing only; a size check on every fetched file; "nothing else moved" covers `scripts/` too.
11. **Gap: pointers and hand-offs. Folded:** `CLAUDE.md` and `research/pcic_scenarios.md` take the new issues' numbers; `origin/main` comes in before the build; the publishing issue's list gains the flow under partial coverage (`scripts/wb_output.R` takes the covered depth over the whole area), the note a Fraser published alone carries, and the separate tree's variable name and bucket access; the glacier gauges come from rule 5's report; the bundle is held to rule 5's md5.

## Checked by the reviewer and found as the plan says

The counts (2,856, 2,136, 48), the time (7.5 hours at 12.6 s a request) and the size (31.5 GiB); the reference lines the parity checks read, in the form the plan assumes; the identity, exact with a centroid cover of 0 or 1; the published tables' covered-area depth and the same upstream area as the segment tables use; that sourcing the three segment libs needs no fwapg commit, province run or fit; that the fetch helpers work from another script and that an uncached file reads as missing; that no test walks all of `scripts/` and no code list is touched.

## Not examined

Whether this machine's main-flow tree and lookup match the tracked report (Phase 2's first check); whether PCIC's files reach 2099 (Phase 3's first requests); the other repositories' issues; any test run.

## Files the plan names

```
scripts/scenario_output.R
scripts/scenario_output_lib.R
tests/testthat/test-scenario_output_lib.R
data/checks/scenario_output_20260717.txt
scripts/discharge_publish_own.R
tests/testthat/test-publish_own.R
scripts/scenario_basis.R
scripts/scenario_basis_lib.R
scripts/channel_scale_lib.R
tests/testthat/test-scenario_basis_lib.R
scripts/segment_flow_lib.R
scripts/segment_lut_area_lib.R
scripts/pcic_routed_lib.R
scripts/segment_output.R
scripts/wb_output.R
scripts/mad_parity.R
R/wet_pcic_fetch.R
R/wet_pcic_monthly.R
R/wet_runoff_monthly.R
R/wet_ws_sample.R
R/wet_ws_fetch.R
R/wet_upstream_mean.R
R/wet_upstream_means.R
R/wet_upstream_sums.R
R/wet_upstream_pairs.R
R/wet_mm_to_m3s.R
data/checks/scenario_basis_20260717.txt
data/checks/channel_scale_pilot_20260717.txt
data/checks/segment_output_20260717.txt
inst/vignette-data/monthly_values.rds
research/pcic_scenarios.md
research/pcic_hydrology.md
research/README.md
CLAUDE.md
NEWS.md
```
