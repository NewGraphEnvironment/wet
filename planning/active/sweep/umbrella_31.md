Title: Backlog move 31: The Upper Bulkley logger series, and the baseline on the logger pool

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
