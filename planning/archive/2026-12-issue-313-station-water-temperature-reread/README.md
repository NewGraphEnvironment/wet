## Outcome

Move 43, batch 49 (#309): `research/station_water_temperature.md`'s first four sections ("The archive", "Junk readings and the `valid` range", "Days", "Baseline"), its "Not yet done" list and its header were re-read against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive, rewritten to the current state and dated 2026-12-14; the file went from 3,017 prose words with a words and an age flag to 2,972 with neither. "Logger records" and the duckdb note are byte-identical to main's. Both reports were rerun, no script edited. Claims no script measures (duplicate keys, `Symbol`, the `Approval` NULL, cadence, pre-2011 coverage, the junk classes, which stations are UTC-7, the agreement with water-temp-bc's realtime list, seasonal sensors) were measured once by read-only queries whose outputs are in `findings.md`; the flow-day-stamp sentence was cut after a review found it holds for the UTC-8 stations only. The review ran three rounds (five, two and three fragile findings), ended by an enumeration of the 70 statements in the 19 lines the branch added; the wrong turns are in `review-round1.md` to `review-round3.md` and the verdict in `review-verdict.md`.

## Measurement

The archive grew from 306 stations to 2026-10-01 (read 2026-10-06) to 344 to 2026-12-02 (read 2026-12-14); no year before 2026 changed its kept days or stations, so the baseline table (69, 81, 86 and 86 stations for 2016–2025) and the day-split ranking (midnight 16.5 % of days with an extreme at the day's edge, noon 17.1 %, 03:00 18.6 %) did not move. The kept station-days rose from 615,802 to 633,901 (97.77 % of 648,336 with a reading); stations at UTC-7 from 27 to 42 (Peace 14, Liard 7, Columbia and Kootenay 21). Before and after tables are in `findings.md`. The first count of pre-2011 readings (877 at four stations) was wrong and was replaced by 875 at two, after the review re-ran the query.

## Evidence

`data/checks/temp_coverage_report.txt` and `data/checks/temp_day_boundary_report.txt` (run 2026-12-14); the queries' outputs in `findings.md`.

## Owed

- Mark #309 done by hand once the pull request merges, if its closing keyword did not
- Say in the pull request body which sentences of `CLAUDE.md` and `research/README.md` the re-read made stale, and post the re-read's station count, its read date and the tidyhydat version on #312, which takes them after this merges

Also filed: [wet#317](https://github.com/NewGraphEnvironment/wet/issues/317), the reader's documentation of the UTC-7 basins (move 43, placed nowhere in the backlog).

Closed by: the pull request for branch 313-backlog-move-43-the-station-water-temper
