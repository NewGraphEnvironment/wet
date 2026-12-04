# Findings — Backlog move 20: The temperature reader and the fill (#236)

## Issue context

**If we do it:** two reads of the temperature archive give identical numbers, and a fill no longer starts from a reading that is not water. **If we never do:** every file built on the daily means is compared with a tolerance, and a gap that begins with a sensor leaving the stream carries that reading into the fill and the year's degree days.

Order: `planning/backlog.md`, move 20. Run `/planning-init <this issue>`: one phase, one PR. Move 19, which edits one research file with it, has merged (PR #256), so it is free to start.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 20, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 22: the temperature reader and the fill

**Why here:** #224 and #222 both change what `wet_temp_fill()` is fitted on, so one rerun of the fill's validation and one rebuild of the temperature article's bundle serve both. #224 goes first, so the rerun compares exactly. #247 corrects the edge of cd's daily cube in two of the files this batch edits. The fill and `scripts/temp_fill_validate.R` are in the Bayesian alignment check's scope, so the build reruns `scripts/temperature_bayesian_alignment_check.R` and updates the rows it moves. A defect #224 finds in `wet_station_daily()`'s provisional path is filed as its own issue, not fixed here.

**Touches:** `R/wet_temp_daily.R`, `R/wet_temp_fill.R`, `tests/testthat/test-wet_temp_daily.R`, `tests/testthat/test-wet_temp_fill.R`, `scripts/temp_fill_validate.R`, `data/checks/temp_fill_validate.txt`, `data-raw/temperature_vignette_data.R`, `inst/vignette-data/temperature_values.rds`, `vignettes/articles/segment-temperature.Rmd`, `research/station_temperature_fill.md`, `research/station_water_temperature.md`, `research/temperature_bayesian_alignment.md`.

**Decided at the gate:** an ordered aggregate or a single-threaded read (#224), from a timing on the whole archive; the screening rule for days beside a gap, registered before it is applied (#222); whether the whole-station baseline is rerun on the new fits in this move or in its own.

| issue | title |
|---|---|
| #224 | wet_temp_daily(): two reads of the same archive differ in the last bits of the daily mean |
| #222 | wet_temp_fill(): a reading that is not water, on the day before a gap, is carried into the fill |
| #247 | Correct the stale edge of cd's daily cube in the gap-fill notes |

### Member issues, as read 2026-12-03

#### #224: wet_temp_daily(): two reads of the same archive differ in the last bits of the daily mean

**If we do it:** a file built from `wet_temp_daily()` rebuilds byte for byte, and "did anything change" can be answered with a checksum. **If we never do:** every bundle and check built on the daily means has to be compared with a tolerance, and a real change in the last bits cannot be told from noise.

## Problem

Two reads of the same archive by `wet_temp_daily()` do not return the same numbers. On 2026-11-25, two reads of the 25 stations of sub-drainage 08E over 2002–2025, minutes apart, differed in `t_mean_c` on 22,201 of 47,430 station-days, by 7.1e-15 °C at most. `t_min_c`, `t_max_c` and `n_hours` were identical.

The daily mean is `avg(v_mean)` over the hourly means, and the hourly mean is `avg(v)` over the readings, both in duckdb, which aggregates in parallel in no fixed order. A float sum depends on the order it is taken in.

Found building the temperature article's bundle (#220), whose data script now compares a rebuild to `all.equal()`'s tolerance for this reason.

Reproduce:

```r
st <- c("08EE003", "08EE004", "08EE012", "08EE013")
a <- wet_temp_daily(st, from = "2015-01-01", to = "2025-12-31")
b <- wet_temp_daily(st, from = "2015-01-01", to = "2025-12-31")
identical(a$t_mean_c, b$t_mean_c)   # FALSE on most runs
max(abs(a$t_mean_c - b$t_mean_c))
```

## Proposed approach

- Fix the order of both sums: an ordered aggregate (`avg(v ORDER BY ...)` on a unique key, the reading's timestamp and then the hour), or a single-threaded connection for this query, whichever a timing on the whole archive favours.
- A test that two reads of a local fixture with many readings per hour are `identical()`.
- Check whether `wet_station_daily()`'s provisional path has the same shape.

## Out of scope

- Rounding the output.

## Done when

- Two reads of the whole archive are `identical()`, measured and reported with the read's time before and after.
- The temperature article's data script goes back to an exact comparison.

Relates to #220

#### #222: wet_temp_fill(): a reading that is not water, on the day before a gap, is carried into the fill

**If we do it:** a fill no longer starts from a reading that is not water, and the degree days of a filled year stop inheriting it. **If we never do:** every gap that begins with a sensor leaving the stream carries that sensor's last readings into the first weeks of the fill.

## Problem

`wet_temp_fill()` restarts from every observed day, so the day before a gap sets where the fill begins. `wet_temp_daily()` drops readings outside −1…35 °C, and its documentation says a range cannot catch a logger out of the water in summer, when air and water overlap. Nothing between the two screens the days beside a gap.

Found while picking the station-year for the temperature article (#220). At 08EE012 (Simpson Creek at the mouth) the record stops on 24 August 2020 and resumes on 23 September:

| day (2020) | daily mean (°C) | min | max | hours | air, ERA5-Land (°C) |
|---|---|---|---|---|---|
| 22 Aug | 9.36 | 8.80 | 10.04 | 24 | 9.90 |
| 23 Aug | 9.56 | 8.86 | 13.77 | 24 | 9.75 |
| 24 Aug | 15.54 | 12.37 | 17.43 | 21 | 9.78 |

None of the five other Bulkley stations observed that week moved by more than 0.5 °C over those three days, and air fell. The fill enters the gap at 14.6 °C and decays to meet 8.76 °C on 23 September; open-loop air2stream reads 8.8 to 8.1 °C over the same days. The year's degree days (1,460 °C-days) carry the difference.

Reproduce: `Rscript data-raw/temperature_vignette_data.R` on the branch of #220, then `readRDS("inst/vignette-data/temperature_values.rds")$year` for 15 August to 27 September 2020.

## Proposed approach

- **Measure first:** over every gap of 3 days or more in the archive, how often the last observed day before it (or the first after it) departs from open-loop air2stream by more than the station's usual departure, against days not beside a gap. That says whether this is one logger or a pattern.
- **Then a rule fixed before it is applied:** which days beside a gap are dropped before the fit and the fill (for example a one-day change in the daily minimum beyond some multiple of the station's own day-to-day spread while its pool peers hold steady), scored on the fill validation's holdouts so it cannot make a clean gap worse.
- Report what the rule drops per station, as `wet_temp_daily()` reports nothing today.

## Out of scope

- Screening days away from a gap.
- Hourly screening in `wet_temp_daily()`.

## Done when

- A check report under `data/checks/` with the count of gaps and of suspect edge days, and the validation's scores with and without the rule.
- `research/station_temperature_fill.md` says what the rule does and what it costs.

Relates to #220, #214

#### #247: Correct the stale edge of cd's daily cube in the gap-fill notes

**If we do it:** the notes on cd's daily cube say where it stops, and nobody plans around an edge that has moved. **If we never do:** the next reader of the gap-fill work believes points north of 59.95° N fall outside the cube and that one such point aborts the call.

## Problem

`scripts/temp_fill_validate.R` and `research/station_temperature_fill.md` say cd's daily cube stops at 59.95° N and that a point outside it aborts the call. The cube now reaches 60.05° N (read from its 2025 `tmean` file on 2026-11-26: extent −140.05 to −113.95° E, 47.95 to 60.05° N, 121 × 261 cells at 0.1°), and `cd_extract_daily()` (0.6.13) warns for a point outside the box and returns NA cells rather than aborting.

## Proposed approach

Correct both statements to the extent read from the cube and to the current behaviour, naming the cd version. A wording change; whether any result moves is checked before editing.

## Done when

- Neither file states the 59.95° N edge or the abort; the extent quoted is the cube's.

Found by backlog move 21 (#237).

## Read while planning (2026-12-03)

- `wet_temp_eccc()` (`R/wet_temp_daily.R`) takes the hourly mean with `avg(v)` and the daily mean with `avg(v_mean)` in one duckdb query, no fixed order: the source of #224.
- `wet_logger_daily()` takes its hourly and daily means in R with `rowsum()` over sorted keys, so the logger path repeats exactly.
- `wet_station_daily()`'s provisional path (`wet_provisional_daily()`) is a plain `SELECT` of ECCC's published daily means: no aggregate.
- `wet_temp_fill()` restarts from every observed day (Kalman smoother pins each), so the last observed day before a gap sets where the fill begins (#222).
- `data/checks/temp_fill_validate.txt` was made 2026-10-07 on wet 0.2.5, cd 0.6.1; its caches `data/temp_fill/{water,air}_2002_2025.rds` sit in the main checkout's `data/temp_fill/` and are read by name by `scripts/temp_baseline_traits.R`, `scripts/temp_baseline_recover.R` and `scripts/temp_fill_parity.R`.
- `scripts/temp_baseline_lib.R`'s `tb_code_files` include `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R`: editing either stales the tracked recovery report, and `scripts/temp_baseline.R` then refuses.
- `scripts/temperature_bayesian_alignment_check.R` covers every formal with a default of `wet_temp_fill()` and every top-level numeric constant in its scope; the books' PDFs and `pdftotext` are on the machine that holds the validation's caches.
- Installed on that machine: cd 0.6.13, duckdb 1.5.6, gsdd 0.3.0.9007.
- The article's bundle was built on another machine (its caches are there only); the rebuild re-reads the archive anyway, so it runs on the machine with the validation's caches.
- Probe, 2026-12-03 (duckdb 1.5.6, in-memory table of 4,000,000 rows in 2,000 groups, values `runif()/3`): `avg(v)` grouped gave non-identical results across 5 reads; `avg(v ORDER BY k)` gave identical results in all 5, and `EXPLAIN` keeps the order key as an argument (`avg(#1, #2)`). So duckdb 1.5.6 does not drop the `ORDER BY` here, and a fixture of that size does reach the parallel nondeterminism. Phase 1 still times all three candidates on the whole archive.

## #247, the cube's edge (read 2026-12-03, cd 0.6.13, on m1)

- `tmean_daily_2025.tif` from cd's cache: extent −140.05 to −113.95 °E, 47.95 to 60.05 °N, 121 × 261 cells at 0.1°, 365 bands (2025-01-01 to 2025-12-31). cd checks every year's cube is on the 2002 template's grid, so this is the extent the validation reads.
- `cd_extract_daily()` for a point at 60.2 °N: warning "Outside the daily cube's extent (-140.05 to -113.95 E, 47.95 to 60.05 N): north. Their values are NA.", rows returned with `value` and `cell` NA. No abort.
- Against the October caches (`data/temp_fill/water_2002_2025.rds`, 303 stations; air 301): only 10DA001 (Petitot River below Highway 77, 59.98856 °N) lies above 59.9 °N, and it was dropped as outside. It holds six truth station-years (2015, 2018, 2019, 2023, 2024, 2025: 1 Mar and 30 Nov observed, no gap over 2 days), so the rerun adds it. 08NHX18, the other station without air, is not in `tidyhydat::allstations` (no coordinates), unrelated to the cube.

## #224, the reader (measured 2026-12-03 UTC on m1: 10 cores, duckdb 1.5.6 at 10 threads; logs `data/logs/236/20261203_reader_*`)

- The archive as read: 344 stations (`SELECT DISTINCT` over `canonical/Parameter=5/`, 12 files, 76 MB), 2002-01-01 to 2025-12-31, 541,664 station-days.
- **Before:** two reads 10.5 and 11.1 s; `t_mean_c` differed on 278,684 station-days, largest 1.42e-14 °C; `t_min_c`, `t_max_c`, `n_hours`, `final` identical. At 08E: 24,346 of 47,430 station-days, 25 stations (the issue had 22,201).
- **Candidates, interleaved, three reads each** (`reader_probe.log`): ordered aggregates 31.7, 34.0, 31.2 s (median 31.7); `SET threads = 1` 49.4, 47.3, 50.9 (49.4); per-hour rows with the day's mean in R 31.6, 33.5, 31.4 (31.6). Each identical across its three reads. Against the current read each differs in the last bits on ~308,000 station-days (another order, same 1.4e-14 ceiling).
- Candidate 3 as drafted was not order-free by itself: the hour's mean is still a duckdb `avg()` over readings that can sit in several files, so the probe ordered that aggregate too; it then ties candidate 1 on time and is the larger change. Pick: **candidate 1, ordered aggregates** (fastest of the identical, a tie with candidate 3 going to the smaller change).
- **Interleaved timing against the current read**, four rounds (`reader_timing.log`): current 16.2, 17.4, 17.5, 13.4 s (median 16.8); ordered 35.4, 35.4, 35.7, 30.9 (35.4); threads1 62.1, 56.3, 60.1, 65.4 (61.1). So the fix doubles a whole-archive read. The first two current reads' 10–11 s were not interleaved; S3 timings move by a few seconds.
- `EXPLAIN` of the ordered query keeps the order keys as aggregate arguments: `HASH_GROUP_BY avg(#3, #4, #5)` (value, sec, v) for the hour and `avg(#2, #3)` for the day.
- **After, through the package** (`reader_after.log`): two reads of the whole archive 34.4 and 32.2 s, `identical()` TRUE, equal to the probe's ordered read; the issue's reproduction (08EE003/004/012/013, 2015–2025) `identical()`.
- **Test:** the fixture is 86,400 one-minute readings over 60 days dealt to 8 parquet files in 2,048-row groups. A prototype gave 8 different `t_mean_c` vectors in 8 reads under the old query and 1 under the new. Mutation run (old `R/wet_temp_daily.R` in a scratch worktree with the new test): the test failed on 7 of its 7 repeats (10 cores, duckdb threads 10).
- **`wet_station_daily()`'s provisional path:** two reads of the same four stations (14,362 rows) `identical()`. It selects ECCC's published daily means with no aggregate, so nothing to file.

## #222, the edges described (2026-12-03 23:48 UTC, `data/checks/temp_edge_screen.txt`, logs `data/logs/236/20261203_temp_edge_screen*`)

- Pinned inputs: the archive read 2026-12-03 (UTC) by the fixed reader, `data/temp_fill/water_2002_2025_20261203.rds` (md5 d759be61…), and `air_2002_2025_20261203_cd0.6.13.rds` (md5 b2456462…). The air file carries the read date as well as cd's version, since its stations come from that water read (the plan named it by cd's version only). 302 stations with air, 255 fitted.
- 1,244 gaps of ≥ 3 missing days inside fitted records, at 170 stations; 2,064 testable edges (1,026 before, 1,038 after).
- Beyond z = 4: 6.1 % of days before a gap and 4.8 % after, against 2.7 % of 523,221 changes not beside a gap; beyond z = 6: 3.0 % and 2.1 % against 0.9 %. So a pattern, about twice the base rate, concentrated: 47 of 170 stations, 08JC002 alone 15 of its 70 edges.
- Of the 113 edges at z ≥ 4, 63 have peers steady (median peer z < 1) and 4 have no peer.
- 08EE012, 24 August 2020: z = 24.8 (change 6.03 °C in departure, spread 0.243), 16 peers, median peer z 0.56. Its after-gap edge, 23 September, z = 0.83.
- Rerun from the caches: byte-identical.
- The statistics are `wet:::wet_fill_edges()` (`R/wet_temp_fill.R`), which the screen will use, so the report and the screen cannot disagree. On a planted +5 °C jump with two independent-noise peers, the helper gave z = 22.6 but peer median 1.15: with few peers, `j = 1` is not a given, so the package tests use peers steady by construction.

## #222, the screen in the package (2026-12-03, rule registered at e9ed8b02650d00a9c5fb7ab601475818bf551431)

- `wet_fill_flags()` (rows of `wet_fill_edges()` with `z > 4`, peers present, peer median `< 1`) and `wet_fill_screen()` (drop the flagged days, prepare each flagged station again alone, `wet_fill_swap()`); `wet_fill_swap()` now drops a station that falls below `min_days` from `fit_st` into `short`. The screen keeps no entries in the preparation, so there is nothing for `wet_fill_swap()` to copy: the validation recomputes the flags itself (the plan's "copies the screen's entries" is moot).
- A screened day outside `from`/`to` is dropped and not filled; it is still listed in `screened`.
- `screen = FALSE` against `origin/main`'s `R/wet_temp_fill.R` sourced: `identical()` on the test helper's stations and on the 08E pool (25 stations, 60 s) (`data/logs/236/20261203_screen_check.log`).
- The screen on the 08E pool drops 4 days: 08EE012 2020-08-24 (z 24.8, 16 peers at 0.56), and not 23 Aug or 23 Sep; 08EC013 2021-10-31 (z 13.9) and 2023-10-26 (z 8.2); 08EF005 2020-03-13 (z 4.4). 08EE012's fill on 24–27 Aug 2020 goes from 15.5, 14.6, 14.2, 13.8 °C to 9.5, 9.5, 9.5, 9.3 °C.
- Mutation runs: the package's peer median replaced by a mean fails the reference-flagger agreement; the spread taken over every change (edges included) passed every test until a direct check of the spread's definition was added, which then fails.

## The fill's validation with and without the screen (2026-12-04 00:01–00:23 UTC, 21.2 min on 8 workers; log `data/logs/236/20261204_temp_fill_validate.log`)

- 1,005 truth station-years at 258 stations (October: 999 at 257; 10DA001 now has air), 4,020 jobs, 3,787 scored, no errors.
- Verdict: SHIPS. d_rmse (screen − noscreen, mean daily RMSE °C): season −0.001, shoulders 0.000, gap30 +0.003, gap7 +0.004; d_gsdd (GSDD MAE °C-days): −0.217, −0.131, +0.174, +0.031. All within 0.01 °C and 1 °C-day.
- Whole-record drops: 63 days at 29 of 255 fitted stations (08JC002 9; 08DB001, 08MC018 6).
- Cost at the holdouts' own edges (real readings dropped beside hidden days): season 7 station-years (MAE of the fill against the reading 1.90 °C), shoulders 34 (35 days, 1.43), gap30 27 (1.14), gap7 27 (1.15).
- #40's pre-registered rule: FAIL, as in October (GSDD 130.26 vs open 128.85).
- `full` in the report is the screened fill; `noscreen` the other arm, so `data-raw/temperature_vignette_data.R`'s single `full` match holds.
- Decision 3: filed #276 (rerun the baseline, recovery, frame, Skeena parity on the screened fill and pinned caches), left out of `planning/backlog.md`.

## The article's bundle, exactly (2026-12-04 00:29–00:40 UTC; logs `data/logs/236/20261204_temperature_vignette_data_*`)

- Cold run (caches absent, fwapg on the local host, HYDAT 20260717): pick unchanged, 08EE012 2020, 29 days from 25 August; the recipe returns it; the screen drops exactly 24 August 2020 in that year (z 24.8, 16 peers at 0.558). Degree days 1,393.4 with the screen, 1,460 without (67 °C-days); gap sums: open-loop 245, screened fill 260, unscreened 321.
- First attempt stopped at the drop check: `identical()` on two `Date`s, one stored as integer and one as double, is FALSE; compared by value since.
- Water cache removed, rebuilt from a fresh read: "no value changed, left as it is" under `identical()`, the file byte-for-byte the committed one.
- Against main's bundle: stations (and `fitted`) identical, pick identical, so the map bundle needs no rerun; the candidate table's `gsdd_filled` moves (mean relative 8.9e-4) as the screen touches other years.
- Article body: 1,215 words before, 1,216 after by the same count (prose only, chunks out); the figure gains an open circle for the dropped reading (registry class `dropped` in `inst/cartography/wet_temperature.csv`), the caption and alt text name it. Rendered from a scratch install of the branch and the figure read.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| bundle script: "the screen does not drop exactly the day before the picked gap" though it did | `identical()` on Dates of different storage type; compare by value |
