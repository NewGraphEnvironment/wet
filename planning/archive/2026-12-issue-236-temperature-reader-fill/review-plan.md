# Plan review for #236 (move 20: #224, #222, #247), 2026-12-03

Blockers raised: 4
Owner forks: 3

A Plan agent reviewed the drafted `task_plan.md` against the three issue bodies and the code. Before deciding each finding, its key claims were checked: `scripts/temp_baseline.R:191` reads `validate_scores.rds`; `scripts/wb_zone_candidates.R:43-61` keeps `rule_commit` in the script; `tests/testthat/test-temp_baseline_lib.R:435` holds reachable objects to `tb_code_files`; `NEWS.md:1` is the released `# wet 0.7.2`; the held-out station is prepared alone and swapped in (`scripts/temp_fill_validate.R:126-128`). Before the review, a probe found that duckdb 1.5.6 keeps `ORDER BY` inside `avg()` (`findings.md`).

## Blockers

- **B1. The screen inside `wet_fill_prepare()` sees no peers for the held-out station.** Confirmed. Folded in: the screen became its own step, `wet_fill_screen()`; the validation swaps the station in and then screens it; `wet_fill_swap()` copies the screen's entries; the peers whose flags change are refitted; the "depends only on their own data" comments are amended.
- **B2. The rule cannot test the first day after a gap.** Confirmed: its day before falls in the gap. Folded in: the after-gap side uses t to t+1. This is written into the text of Open decision 1, so it counts as an owner fork.
- **B3. A rule file cannot carry its own registration sha.** Confirmed. Folded in: the repo's pattern. The sha lives in `scripts/temp_fill_validate.R`, the research file and the report, held by md5.
- **B4. The DECIMAL candidate weights a day by readings, and its daily mean is still order-dependent.** Confirmed against the roxygen and the test. Folded in: the candidate is dropped. It is replaced by per-hour rows with the daily mean taken in R.

## Gaps

- **G1.** `validate_scores.rds` is overwritten by name. Folded in: `validate_scores_<yyyymmdd>.rds`.
- **G2.** Cache naming and location. Folded in: the read date is pinned as a constant; `data/temp_fill` is symlinked to the main checkout; logs are moved before the worktree is removed; the October caches' path is named.
- **G3.** Edits to the Bayesian check script. Folded in: `figures`, `registry` and `registry_values` are named; the rule file stays out of `scope`.
- **G4.** The article, bundle and test guards. Folded in: each is listed with its line in Phase 6.
- **G5.** No branch for the rule failing to flag 08EE012's day, or flagging others. Folded in: a stop in Phase 4; `edge` allows several days.
- **G6.** Undecided mechanism. All decided in the plan: gaps on the record; one pass; an unclipped own statistic; `min_days` counted after the drop; re-filling not promised to be idempotent; `wet_fill_prepare()` untouched; `screened` attached only when the screen is on.
- **G7.** How screened days are scored. Folded in: dropped holdout edge days take the fill value in the GSDD, and their error is reported as the false-positive cost.
- **G8.** The report's method names. Folded in: `full` is the shipped arm.
- **G9.** The screen lives in `R/wet_temp_fill.R`. Folded in, with the reason.
- **G10.** The parity report, the whole-station figures and NEWS. Folded in: named as stale, carried by decision 3's follow-up; `NEWS.md:232` stays as the record.
- **G11.** No stop rule for missing answers. Folded in: build #224 and #247 and the exact bundle, and leave #222 open (the issue allows the split).
- **G12.** NEWS heading practice, the cd floor raised to 0.6.13, a reference flagger in the rule file, and a map rerun if `fitted` changes. All folded in.

## Ordering

- **O1.** Measure before registering. Folded in: Phase 3's descriptive report comes first. Open decision 1 gains option (y), setting k and j after that report, which counts as an owner fork. The rule's counts come from the package's own flagger.
- **O2.** Commit before bundle runs (`vd_commit()`). Folded in, in Phases 5 and 6; the Bayesian report is the last committed.

## Assumptions

- **A1.** ORDER BY inside `avg()`: confirmed kept by the probe, with `EXPLAIN` evidence required; the order is `sec, v`.
- **A2.** The fixture's power depends on the machine. Folded in: multiple files with a small row group, `skip_on_cran()`, cores recorded.
- **A3.** Proving `screen = FALSE` identical. Folded in: compared against `origin/main`'s file sourced, on real data, plus a mock showing the screen is never called.
- **A4.** Open decision 3's claim that "#223's target holds still" was misleading. Folded in: the decision now says #223's path is blocked either way. This is a change to an owner fork.
- **A5.** Noisy S3 timings. Folded in: timings are interleaved.

## Scope and acceptance

- **S1.** The fallback split is named.
- **AC1–AC4** are folded into "How each change is proved".

## Files the plan names

```
R/wet_temp_daily.R
R/wet_station_daily.R
R/wet_logger_daily.R
R/wet_temp_fill.R
man/wet_temp_fill.Rd
NEWS.md
CLAUDE.md
tests/testthat/test-wet_temp_daily.R
tests/testthat/test-wet_temp_fill.R
tests/testthat/helper-temp-fill.R
tests/testthat/test-temp_edge_rule.R
tests/testthat/test-vignette_data.R
tests/testthat/test-temp_baseline_lib.R
scripts/temp_edge_rule.R
scripts/temp_edge_screen.R
scripts/temp_fill_validate.R
scripts/temperature_bayesian_alignment_check.R
scripts/temp_baseline_lib.R
scripts/temp_baseline.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_recover.R
scripts/temp_fill_parity.R
scripts/vignette_data_lib.R
scripts/wb_zone_candidates.R
data/checks/temp_fill_validate.txt
data/checks/temp_edge_screen.txt
data/checks/temp_baseline_recover.txt
data/checks/temp_fill_skeena_parity.txt
data-raw/temperature_vignette_data.R
data-raw/temperature_vignette_map.R
inst/vignette-data/temperature_values.rds
inst/vignette-data/temperature_map.rds
vignettes/articles/segment-temperature.Rmd
research/station_temperature_fill.md
research/station_water_temperature.md
research/temperature_bayesian_alignment.md
research/temperature_network_model.md
research/README.md
```
