# Plan review for #313 (move 43, the station water temperature file re-read), 2026-12-14

Blockers raised: 0
Owner forks: 0

Reviewer: a Plan-type subagent, read-only, against the issue, the research file, the reader's code, both scripts and their reports. Each finding was probed before it was folded; the verdicts below say what changed in `task_plan.md`.

- **Blocker: none.** Both scripts run unmodified from the tree: `scripts/temp_coverage.R` calls `wet_temp_daily()` with the 306 archive ids and never reaches the logger branch, each script writes only its own report, and no test or `R/` file reads either report. The first run installs duckdb's `httpfs`, which needs the network (the plan's fallback covers it).
- **G1 (Gap), folded.** Claims in "The archive" that neither script measures (duplicate keys, `Symbol` empty, cadence, 2009 and 2010 readings, the −5…−1 °C band, the UTC−7 stations, the 291-station agreement). A "Decided at the gate" item and a checkbox now require a read-only measurement logged in `findings.md`, a dated keep, or a cut; no script edit.
- **G2 (Gap), folded.** 306 stations (this file) against 344 (its duckdb note) against "about 340" (the roxygen intro). Probed: #312 exists and is open and takes the `CLAUDE.md` count and the index row. The plan names #312, reconciles the counts inside "The archive", and posts the new count on #312.
- **G3 (Gap), folded, reviewer's arithmetic confirmed.** The plan's "2024 and 2025 added 165,000 days" was rows of the 2026-10-06 report itself, not growth. Probed: 615,802 less the 2026 row's 74,138 is 541,664, the duckdb note's figure through 2025. The rerun decision stands on the last day, the station count and the 2026 row; the plan no longer predicts that the baseline counts grow.
- **G4 (Gap), folded.** Statements in the four sections the phase did not list ("the same way as the provisional flows", the only-read-path sentence, the pre-2011 sentence, the "Why midnight" grounds, the 643,440 parenthesis, "because many loggers are seasonal", the closing `cd_*` paragraph, min and max over readings against the day-boundary script's hourly means, when the unlisted-station warning fires). All now named in the phase's checkboxes.
- **G5 (Gap), folded.** Reader sentences quoting the subject: `R/wet_temp_daily.R` line 4 ("about 340") and line 98 ("No reading in the archive was final on 2026-10-06", also in `man/wet_temp_daily.Rd`; probed, both present). The batch reads the reader and does not edit it: the plan files one issue naming move 43 if the rerun makes either wrong. The grep step now lists `man/` and `tests/` and runs before the word count.
- **G6 (Gap), folded.** "Not yet done": the seven-day bullet is about a highest seven-day mean (`wet_window_stats()` has `min7` and `max`, no `max7`; probed, no `max7` in the file); the yardstick bullet is stale beyond its number (the channel-scale series exist, the network model has a research file); cutting the first bullet leaves the second without an antecedent.
- **G7 (Gap), folded.** Run details: the scripts write relative paths, so run from the repository root; the day-boundary script says a few minutes; record the `tidyhydat` version beside the offset counts; the coverage script's comment cites the flow-departure vignette for windows it only partly defines (the file cites the CSV).
- **Ordering, folded.** Grep before the word count; `/planning-archive` before the merge; the header's `**Verified:**` last, carrying the rerun's date.
- **Assumption, folded.** The issue's "2026-12-05" for the reader's last change is 2026-12-04 in the log; the findings say so.
- **Acceptance, folded.** Dropped the escape that allowed a `words` flag; added the word budget (the editable parts 970 words of 3,017, to end under about 950), no issue number in a section heading, a `git diff` check that "Logger records" and the duckdb note are unchanged, and the header's logger text kept word for word.
- **Scope, no change.** One file, two reruns, no script edit: one pull request.

## Files the plan names

research/station_water_temperature.md
scripts/temp_coverage.R
scripts/temp_day_boundary.R
data/checks/temp_coverage_report.txt
data/checks/temp_day_boundary_report.txt
R/wet_temp_daily.R
R/wet_window_stats.R
R/wet_station_daily.R
R/wet_logger_daily.R
man/wet_temp_daily.Rd
inst/vignette-data/life_history_bulk.csv
research/README.md
research/temperature_bayesian_alignment.md
research/pcic_channel_scale.md
CLAUDE.md
NEWS.md
