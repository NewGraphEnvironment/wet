# Plan review for #242 (batch 30: #227, #277), 2026-12-13

Blockers raised: 1
Owner forks: 2

A synchronous Plan review of `task_plan.md` against #242, #227, #277 and the tree at cefa3c0b. Each finding was probed before it was folded in. Probes run: tidyhydat 1.0.1's `realtime_ws()` body (it stops with "No data exists for this station query" on an empty result); `NEWS.md`'s first heading (0.11.3, no development heading); the exact column set in `tests/testthat/test-wet_station_list.R`; the `sources` that `scripts/departure_donors.R`, `departure_site.R`, `departure_pcic.R` and `wb_shape_daily.R` pass (`"hydat"`).

## Findings and verdicts

1. **Blocker (#277).** On the very day the issue targets, `realtime_ws()` stops instead of returning zero rows, so the planned probe would error rather than skip. A probe that catches every error would hide a tidyhydat break. **Folded:** Phase 1 allows only that exact ECCC message, as a warning from the reader and as an error from the probe; any other fails. The probe mirrors `wet_realtime_daily()`, and `expect_chained()` runs before any `skip()`.
2. **Gap (#277).** "The day after" is stricter than the issue and than the reader, which allows seam gaps, and the mutation touched only the helper. **Folded:** "starts after" plus a check for skipped held days against `held`, the repeating chain as a hand-built frame, and reader mutations of `wet_daily_after()` (`>=` and `> cut + 1`).
3. **Gap (#227 reader).** The plan did not say how a call with only HYDAT numbers reaches the provincial reader, and a list of existing tests depends on it. **Folded:** under Decided in the plan, with tests in Phase 4, and the `@param sources` and `@param snapshot` rewrites.
4. **Gap (#227 reader).** With no federal day, `wet_daily_after()` would pass the whole provincial record. **Folded:** only a station with at least one federal row in the call is joined, with two tests.
5. **Gap (#227).** A stale table could turn every default call into a skipped warning, and the provincial days key was missing. **Folded:** `wet_registry_conflict`, raised only for a joined number. The provenance adds the days key, the regulation md5 and the last HYDAT day. A test checks the shipped snapshot's table, and the docs say a registry rewrite means rerunning the join.
6. **Assumption.** The cut depends on which sources a call asks for, unlike the registry precedent. **Kept, with a test** that the joined days are identical with and without `"provisional"`, and each gauge's last HYDAT day stored.
7. **Gap (rule).** Mechanism details had to be fixed before registering. **Folded into Phase 2:** the baseline, "stopped before" and natural tests, the reference pool and its distance, approved days only, calendar years, the disclosure paragraph and the test's skip.
8. **Owner fork (rule values).** Which months, which median, and whether unchecked days count. **Written into Open decision 2** as options a, b and c.
9. **Owner fork (scope).** No tracked report reads the joined record. **Verified** (all four eras' scripts pass `sources = "hydat"`). Recorded under Decided in the plan, and the follow-up for the departure scripts is **Open decision 3**.
10. **Assumption.** `continues` would mean something different in the list than in the registries. **Folded:** the column is named `continues_hydat`, decided in the plan, and the gate may rename it.
11. **Gap.** The exact column test, the `data.frame()` calls, the example and docs, NEWS's development heading and the live 08NJ168 test's sources and assertions were not named. **Folded into Phases 4 and 5.**
12. **Scope (minor).** Open decision 1 covers provincial stations only, and the join returns only the provincial station's own days. **Folded.**
13. **Ordering.** No rebase after the registering commit. **Folded into Phase 2:** merge only.

## Files the plan names

R/wet_station_daily.R
R/wet_station_list.R
R/wet_station_select.R
R/wet_bcenv_daily.R
R/wet_hydat.R
man/wet_station_daily.Rd
man/wet_station_list.Rd
tests/testthat/test-wet_station_daily.R
tests/testthat/test-wet_station_list.R
tests/testthat/test-station_regulation_rule.R
tests/testthat/helper-hydat.R
tests/testthat/test-station_hydat_join_rule.R
scripts/station_hydat_join_rule.R
scripts/station_hydat_join.R
scripts/station_regulation_rule.R
scripts/station_regulation.R
scripts/station_sources_lib.R
scripts/wb_fit_lib.R
scripts/departure_donors.R
scripts/departure_site.R
scripts/departure_pcic.R
scripts/station_departure.R
scripts/wb_shape_daily.R
data-raw/station_vignette_data.R
data-raw/station_sources_snapshot.R
vignettes/flow-departure-normal.Rmd
inst/extdata/station_sources/bcenv_20261028_hydat.csv
inst/extdata/station_sources/regulation_20261028.csv
inst/extdata/station_sources/hydat_join_20261028.csv
data/checks/departure_donors_20260717_20261028.txt
data/checks/station_hydat_join_20261028.txt
research/station_sources.md
CLAUDE.md
NEWS.md
