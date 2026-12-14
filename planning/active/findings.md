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
