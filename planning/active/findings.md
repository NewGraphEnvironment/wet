# Findings — Backlog move 43: The station water temperature file re-read (#313)

## Issue context

Batch 49 of move 43. Member #309: consolidate and re-verify `research/station_water_temperature.md` (first four sections: "The archive", "Junk readings and the `valid` range", "Days", "Baseline"). The research-file check flags it by length (3,017 words against a threshold of 3,000) and by age (header date 2026-10-06; only "Logger records" 2026-11-27, "The Upper Bulkley loggers" 2026-12-04 and the duckdb note 2026-12-03 were re-verified since). The duckdb note is #113's and the logger rows #215's; both stay as they are.

Done when (from #309):

- the four sections are read against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's `canonical/Parameter=5/` as they stand, each statement corrected or confirmed, each section dated;
- the figures from `scripts/temp_coverage.R` and `scripts/temp_day_boundary.R` are held to their reports, and the plan says whether either reruns;
- "Not yet done" names what is open by its issue (PCIC's water temperature is #219), and what a later section supersedes is cut;
- the header's `**Verified:**` line carries the new dates.

The claim on #313 comments only on the claim; no comment asks for anything.

## What the plan's exploration found (2026-12-14)

- **The reader as it stands** (`R/wet_temp_daily.R`, 260 lines): readings kept by `Value BETWEEN valid[1] AND valid[2]` (inclusive, −1 and 35); local standard time from `tidyhydat::allstations$standard_offset`, a station it lacks taken as UTC−8 with a warning; hours from `sec // 3600` of the shifted epoch; the day mean an ordered aggregate over hourly means (`avg(v ORDER BY sec, v)`, then `avg(v_mean ORDER BY hh)`); a day kept at `count(*) >= min_hours` hours; `status` `"approved"` only where every reading's `Approval` matches `^(Final|Approved)` (`wet_approval_final`, in `R/wet_station_daily.R`). Logger ids go to `wet_logger_daily()` and follow the same steps with their own clock and three more rules.
- **What changed since the file's first four sections were dated (2026-10-06):** ordered means (#224, 2026-12-03); loggers beside the archive (#235, 2026-11-27) and the Upper Bulkley series (#269, 2026-12-04); provincial and Tool stations in `wet_station_daily()` (not temperature). The day rule itself is unchanged.
- **Statements in the first four sections that depend on a read of the archive:** 17,428,356 readings, 306 stations, 2002-04-30 to 2026-10-01; the `Approval` ranges and counts; the junk counts and shares; the offset counts (276, 27, three unlisted); the day-split percentages; 630,001 and 615,802 station-days; the baseline table. All of these come from the two reports dated 2026-10-06.
- **Statements that depend on the code and were true on 2026-10-06:** the hour rule, the mean of hourly means, min and max over readings, midnight split, "taken as UTC−8 with a warning", `wet_window_stats(min_frac = 0.8)`. Each is re-read against the code in the phase.
- **Statements that may not be re-measured:** "These agree with water-temp-bc's `stations_realtime.parquet` on all 291 stations both list" (neither script measures it), and the "issue's counts" sentences (a record of superseded figures). The phase cuts or dates each.
- **The baseline table's windows** (`ch_migration` 05-01–08-01, `ch_spawning` 08-01–09-15, `ch_fry_migration` 07-15–09-07) equal `inst/vignette-data/life_history_bulk.csv`'s migration, spawning and fry-migration rows.
- **Not yet done**, read against GitHub on 2026-12-14: #36 and #224 are closed; #113, #214, #215, #219, #223 are open. The first bullet (fill and GSDD) is done work (#40); the PCIC bullet is #219; there is still no maximum metric beside `min7` in `wet_window_stats()`.
- **Where the file is cited:** `CLAUDE.md`, `research/README.md` (row 14), `NEWS.md`, `R/wet_temp_daily.R` (two comments), `R/wet_logger_daily.R` (one comment) and `research/temperature_bayesian_alignment.md` (line 158, the day rule's definition). The research README's row and `CLAUDE.md` are left alone by this batch; the phase lists their stale sentences.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Plan review (2026-12-14)

The review is in `review-plan.md`; its findings are folded into `task_plan.md`. Facts it checked: the reader changed last on 2026-12-04 (the issue's 2026-12-05 is a day late), `scripts/temp_coverage.R` calls `wet_temp_daily()` with the 306 archive ids and never reaches the logger branch, and each script writes only its own report.

## Phase 1 run, 2026-12-14

### The reruns (both from the repository root of the branch; no script edited)

- `Rscript scripts/temp_coverage.R`: 49 s, wrote `data/checks/temp_coverage_report.txt` (run line `2026-12-14 10:42 MST`). `tidyhydat` 1.0.1, duckdb 1.5.6. Its header reads `valid -1 to 35 degC, min_hours 20`, equal to `wet_temp_daily()`'s defaults.
- `Rscript scripts/temp_day_boundary.R`: 24 s, wrote `data/checks/temp_day_boundary_report.txt` (same header).

Before (2026-10-06) and after (2026-12-14), coverage report:

| line | 2026-10-06 | 2026-12-14 |
|---|---|---|
| readings (with a value) | 17,428,356 (17,422,356) | 17,898,896 (17,892,896) |
| stations | 306 | 344 |
| last reading (UTC) | 2026-10-01 18:00 | 2026-12-02 10:00 |
| below −1 | 120,500 (0.69 %) | 121,239 (0.68 %) |
| above 35 | 216,872 (1.24 %) | 218,606 (1.22 %) |
| sentinels among them | 193,092 | 194,827 |
| −1…−0.5 kept | 12,662 | 12,817 |
| `99999` / `-99999` | 184,177 / 839 | 185,911 / 840 |
| Provisional/Provisoire | to 2026-10-01, 8,202,007 | to 2026-12-02, 8,672,547 |
| UTC−8 / UTC−7 / unlisted | 276 / 27 / 3 | 299 / 42 / 3 |
| station-days with a reading; kept | 630,001; 615,802 (97.75 %) | 648,336; 633,901 (97.77 %) |
| 2026 row | 74,138 days, 292 stations | 92,237 days, 330 stations |

Everything else (the 2002–2025 per-year rows, the approval codes 4, 1 and none with their counts, the baseline table, median 24 and 10th percentile 24 hours) is unchanged line for line. The baseline table did not move, as the plan expected.

Day-boundary report: the 00:00, 03:00, 12:00 and 18:00 rows keep their shares (16.5, 18.6, 17.1, 56.5 %); the 06:00 row's either-share is 48.8 % (was 48.7 %); open-water days at midnight 189,409 (was 189,306); the extreme-hour rows are unchanged but for the minimum at hour 6, 17.7 % (was 17.6 %).

### Read-only measurements (not in either script), run 2026-12-14 on the whole archive

Scratch scripts live in the session scratchpad; each query runs over `read_parquet('s3://water-temp-bc/data/canonical/Parameter=5/*.parquet')` with the keyless secret, duckdb 1.5.6, `LOAD icu` first.

- **Duplicate keys.** `count(*)` 17,898,896 = `count(DISTINCT (STATION_NUMBER, Date))` 17,898,896, 344 stations: no duplicate key. (The `wet_temp_eccc()` comment's "even where the archive repeats a timestamp" is a guard, not a finding.)
- **`Symbol`.** `count(Symbol)` = 0 of 17,898,896: empty on every row.
- **`Approval` "none".** `Approval IS NULL` on 50,890 rows; `Approval = ''` on none. The report's `(none)` is NULL. Distinct values: `1` 9,134,402, `4` 41,057, `Provisional/Provisoire` 8,672,547, NULL 50,890; `^(Final|Approved)` matches none, so every kept day's `final` is false and `status` is `"provisional"`.
- **Cadence** (gap to the previous reading of the same station): 60 min 83.93 %, 15 min 9.57 %, 5 min 4.90 % (876,975 gaps of 300 s), 10 min 0.66 % (118,881), 30 min 0.07 %, over 60 min 0.47 %, others 0.4 %. Stamps: 14,077,595 (78.65 %) on the hour, 690,166 (3.86 %) at :02:00, 173,917 (0.97 %) at :03:00, 4 at :32:30. The 5- and 10-minute gaps are the sub-hourly records the hour means absorb.
- **Before 2011.** 41,058 readings at two stations: 08HB034 (2002-04-30 to 2009-11-22, 40,184) and 08GF007 (2009-09-24 to 2010-07-07, 874). Years 2002–2007 hold one station each (1,375, 6,229, 6,855, 8,756, 8,705, 8,263 by local year); 2009 and 2010 together hold 875 readings at those two stations (08GF007 787 and 87, 08HB034 1; round 1 of the review re-ran it; the first count, 877 at "four stations", used duckdb's local year and was wrong about the stations). The first year with more than one station is 2011 (335,622 readings, 38 stations).
- **Junk classes** (340,000 = 121,239 + 218,606 outside −1…35): sentinels (`99999`, `-99999`, `999`, `99.9`) 194,827; below −5 other than the sentinels 74,015 (`-108` 1,092 at 3 stations, then `-17.0`, `-10.2` and such); −5…−1 °C 46,384, 95.5 % in October–April (44,319, 96 % rounded), including 2,123 at −1.86 or −1.87; 35…100 °C 8,099 (5,321 of them near 100 at 5 stations); above 100 other than the sentinels 16,520. They sum to 339,845.
- **UTC−7 stations.** 42 archive stations: Peace 07E and 07F (14), upper Columbia and Kootenay 08N (21), Liard 10B, 10C and 10D (7). In `stations_realtime.parquet` (object dated 2025-07-10; 291 stations, all also in the archive) they are `America/Dawson_Creek` 12, `America/Edmonton` 10, `America/Fort_Nelson` 2 (18 of the 42 are not in that list).
- **Agreement with `stations_realtime.parquet`.** 291 stations in both; `standard_offset` equals `tidyhydat::allstations`' on all 291 (267 at −8 as `America/Vancouver`, 24 at −7). 53 archive stations are not in the realtime list. The three unlisted (08DA013, 08DB015, 08NHX18) are in neither.
- **Flow days.** `R/wet_station_daily.R` (comment above `wet_provisional_daily()`): the archived daily flow means are stamped 08:00 UTC, local midnight; cited in the file.
- **Baseline windows** equal `inst/vignette-data/life_history_bulk.csv`: CH migration 05-01–08-01, spawning 08-01–09-15, fry_migration 07-15–09-07. `wet_window_series()` keeps a window-year inside the station's first and last day with at least `min_frac` (0.8) of its days present; `wet_window_stats()` has `mean`, `min`, `max`, `min7`, `frac_below`, `cov_day` and no highest seven-day mean.

### Open issues read from GitHub, 2026-12-14

#113 open (duckdb `icu`), #214 open (roadmap), #215 open (loggers as a second pool), #217 open (network model; its file `research/temperature_network_model.md`), #219 open (PCIC channel-scale temperature at the gauges), #223 open (kriging), #252 open (Morice), #253 open (baseline on the logger pool), #312 open (`CLAUDE.md` station count and the index row). Closed: #36, #40, #224, #251.
- **Seasonal sensors** (read-only, 2026-12-14, by UTC date, any reading in −1…35 °C, no hour rule): of 261 stations with readings in 2024, 135 had 300 or more days and 117 had 100 to 299. Used for "many sensors run part of the year" in the baseline section.
