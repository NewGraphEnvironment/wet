# Findings — Backlog move 31: The Upper Bulkley logger series, and the baseline on the logger pool (#269)

## Issue context

**If we do it:** a second small-stream logger series is in wet, and the whole-station temperature baseline is scored on the logger sites as well as the gauges, so its error is known on the kind of stream most reaches with no station are. **If we never do:** every baseline score comes from year-round gauges, mostly on rivers.

Order: `planning/backlog.md`, move 31. Run `/planning-init <this issue>`: one phase per batch, one PR. It starts once move 20 has merged: both edit the temperature research files, and move 20 changes the fits the baseline is scored on.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 31, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 35: the Upper Bulkley logger series

**Why here:** the series reuses move 19's pinned manifest, site registry, logger QA and placement. A script written here fetches the program's files once, run by hand by the owner; the files are pinned with `fetch = FALSE` and backed up privately, and agent sessions read only that copy.

**Touches:** `R/wet_logger_daily.R`, `R/wet_temp_daily.R`, `tests/testthat/test-wet_logger_daily.R`, `inst/extdata/temp_loggers/`, `scripts/temp_loggers.R`, a new `data-raw/temp_loggers_ubr.R`, `research/station_water_temperature.md`, and the series' check report (named at the plan gate)

**Decided at the gate:** the owner runs the fetch; the site ids under move 19's rule.

| issue | title |
|---|---|
| #251 | Upper Bulkley River logger temperatures in wet: DFO's monitoring data, fetched once by hand |

## Batch 36: the baseline on the logger pool

**Why here:** it scores the pool batch 35 completes, on the fits move 20 changes. A change to the baseline's scripts stales its recovery report, which reruns first, and the Bayesian alignment check reruns on the rows it moves. The traits come from the province run the frame names; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28, and if 28 has merged first the frame is built where its run is.

**Touches:** `scripts/temp_baseline_traits.R`, `scripts/temp_baseline.R`, `scripts/temp_baseline_lib.R`, `scripts/temp_baseline_rule.R`, `tests/testthat/test-temp_baseline_rule.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`

**Decided at the gate:** the rule, registered before any score; which logger sites enter (placed sites only, a site beside a gauge counted once); how a seasonal record is scored; the Nechako alone or with the Upper Bulkley sites.

| issue | title |
|---|---|
| #253 | Score the whole-station temperature baseline on the small-stream logger pool |


### Comments on #269

One, 2026-12-04: the dispatch claim (`in-flight`). It asks for nothing.

### The members

- #251, Upper Bulkley River logger temperatures in wet: no comments. Done when the series loads through `wet_temp_daily()` under the registered logger QA with its check report, and its row in `research/station_water_temperature.md` carries holder, licence and counts.
- #253, score the whole-station temperature baseline on the small-stream logger pool: no comments. To settle in the plan: the rule, registered before any score; traits from the placement and the province run; the Nechako alone or with the Upper Bulkley.

## What planning read (2026-12-04, at 72ce51af)

- `R/wet_logger_daily.R`: the manifest's URL check is Zenodo's (`/records/<version>/`); members are zip members; one reader format; version digits only; registry ids `^<SERIES>_[0-9A-Z]+$` and equal to `<SERIES>_<toupper(code)>`.
- `data-raw/temp_loggers_nhg.R`: fetch, manifest, backup and registry in one script, `fetch = TRUE` because a Zenodo record never changes.
- `scripts/temp_loggers.R`: `place` and the report; the earlier Nechako record, the two-record comparison and the flag legend are written in.
- `scripts/temp_baseline_traits.R`, `temp_baseline_recover.R`, `temp_baseline.R`: read `water_2002_2025.rds`, `air_2002_2025.rds` and `validate_scores.rds` by name; own fits from `wet:::wet_fill_prepare()` with no screen.
- `scripts/temp_baseline_lib.R`: `tb_code_files` holds the lib, the rule, the recovery and scoring scripts, `scripts/temp_fill_validate.R`, `R/wet_temp_fill.R`, `R/wet_temp_gsdd.R`, `R/wet_donor_mean.R`, `R/wet_cv_folds.R`. `tb_cv()` builds each pool from `fold` and `related` alone.
- `scripts/temp_fill_validate.R`: `fill_read_date <- "20261203"`, `fill_inputs()`, `truth_years()`, `gsdd_year()`; the screened preparation is built from `wet_fill_flags()`, `wet_fill_swap()`; the package's own is `wet_fill_screen()`.
- `R/wet_cv_folds.R`: a fold is the first four characters of the station number.
- `data/checks/temp_baseline.txt` (frame `edfbc29809`, 209 stations, 889 station-years): baseline regression, 293.9 blocked and 298.0 leak-free °C-days against a benchmark of 97.5; not close.
- `data/checks/temp_loggers_nhg_15053907.txt`: 32 sites, 28 placed, 34,017 kept days, 30 complete growing seasons at 22 sites, 24 more needing only shoulders at 18 sites, 31 sites with 365 kept days; `NHG_01FW009` and `NHG_01FW010` within 0.5 km of ECCC stations.
- #276 (open, in no move): the baseline's rerun and the Skeena comparison on the screened fill, left stale by move 20.
- Move 32's branch (`origin/270-…`, no pull request yet): takes `q_lake`, `lk_table`, `lk_key`, `f_lk` from `scripts/temp_baseline_traits.R` with `tb_take()`, lists that file in its upload guard, and checks its rows against the frame the tracked frame report names.
- `scripts/temperature_bayesian_alignment_check.R`: `scope` holds the five baseline files; every top-level numeric constant in scope needs a registry row.
- `vignettes/articles/segment-temperature.Rmd` line 326 says small-stream loggers are not in wet yet; the Nechako series has been since move 19. Its wording is the owner's; reported, not in this move.

## What is not known until the owner's fetch

The Upper Bulkley dataset's file names, sizes, columns, site codes, time step, time format, flags, years and clock. #251's body says: an aggregated CSV of about 56 MB, the same by site, the raw files, a site coordinates CSV, and the program's 2016–21 data report; hourly, from 2016; Open Data Commons PDDL.

## Guards and the defect each was shown to catch

(filled as each guard lands)

| guard | defect restored | went red? |
|---|---|---|

## Errors Encountered

| Error | Resolution |
|-------|------------|
