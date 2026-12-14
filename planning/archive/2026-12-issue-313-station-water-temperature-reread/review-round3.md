# Review round 3 (#313)

## Checklist read

- code-check-python.md: read in full (206 lines; no Python in the diff, nothing applies).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index read, plus the full section "duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it" (R), the one tool shape the re-runs touch. The shell and spatial files hold no pattern this prose diff uses.
- code-check.md: prose of "One fact derived twice" in full (the table rows skipped); the other Mechanisms H3s read by title ("A proxy is not the property", "Written data outlives the fix", "Verification that reads its own output" matter here only as the same restated-claim family). "Documentation Staleness" read.
- The claim checks were made directly: the 19 added lines enumerated below, the two reports and `findings.md`, the code (`R/wet_temp_daily.R`, `R/wet_window_stats.R`, `R/wet_station_daily.R`, `R/wet_logger_daily.R`, `scripts/temp_coverage.R`, `scripts/temp_day_boundary.R`, `inst/vignette-data/life_history_bulk.csv`), the cited research files and GitHub issue titles. Read-only duckdb re-runs against the public archive were made from a scratch directory outside the repository: pre-2011 stations and the 2009–2010 count, cadence gaps and on-the-hour share, key uniqueness, `Symbol`, `Approval` NULL and `^(Final|Approved)` counts, UTC−8/−7/unlisted counts and 42 by prefix, `stations_realtime.parquet` agreement (291 of 291, none of the three unlisted), the 2024 seasonal-sensor split under two populations, and the stamp hour of the archived daily flow by station offset.
- The research-file size and section check prints `words=2986 sections=0 verified=2026-12-14 OK`.

index, diff and changed files read from file.

## Enumeration

Source key: C = `data/checks/temp_coverage_report.txt`, D = `data/checks/temp_day_boundary_report.txt`, F = `planning/active/findings.md`, Q = my re-run on 2026-12-14.

| line | statement | source | verdict |
|---|---|---|---|
| 1 | "Verified: 2026-12-14", and the three older section dates unchanged | the diff: the "Logger records", "The Upper Bulkley loggers" and "duckdb note" lines and bodies are untouched | holds |
| 1 | Issues add "#309 and #313 for the 2026-12-14 re-read" | F (#309 member, #313 claim) | holds |
| 1 | both scripts "run 2026-12-14 (archive to 2026-12-02, `tidyhydat` 1.0.1)" | C and D header lines; C last reading 2026-12-02; Q `packageVersion` 1.0.1 | holds |
| 1 | the other claims' query outputs are in `planning/archive/2026-12-issue-313-*/findings.md` | F holds the outputs; the directory exists only after the archive step (the old header did the same with `2026-10-issue-36-*`, which exists) | holds, with the one caveat that round 2 raised (query text not kept) |
| 2 | read by `wet_temp_daily()` with duckdb and a keyless S3 secret | `R/wet_temp_daily.R` `CREATE SECRET wet_anon` | holds |
| 2 | "Since water-temp-bc#19 folded `historic/` into it, it is the only read path" | unchanged from the old text | holds |
| 2 | "Figures through 'Baseline' are from 2026-12-14 unless dated" | every figure in lines 3–16 is in C, D, F or Q of that date; the 2026-10-06 mention is dated | holds |
| 3 | 17,898,896 readings, 344 stations, 2002-04-30 to 2026-12-02 | C line 1; Q 17,898,896 and 344 | holds |
| 3 | "The read of 2026-10-06 held 306 stations to 2026-10-01" | the old C header and old text | holds |
| 3 | "no earlier year's kept days changed" | the diff of C moves only the 2026 row | holds |
| 4 | `Date` is a `TIMESTAMP WITH TIME ZONE` holding UTC | old text; `epoch_ms(p.Date)` in the reader | holds |
| 4 | no (station, `Date`) key repeats | Q: 17,898,896 rows, 17,898,896 distinct keys | holds |
| 4 | `Symbol` is empty, so there is no ice flag | Q `count(Symbol)` = 0; the reader's return has no ice flag | holds |
| 5 | 84 % hourly | Q gap 3600 s = 83.93 % | holds (a share of gaps between consecutive readings, not of readings) |
| 5 | 15 % every 5, 10 or 15 minutes | Q 9.57 + 4.90 + 0.66 = 15.13 % | holds |
| 5 | 79 % of stamps sit on the hour | Q 14,077,595 of 17,898,896 = 78.65 % | holds |
| 6 | before 2011 only 08HB034 (2002–2009) and 08GF007 (2009–2010) have readings | Q: two stations, 08HB034 2002-04-30 to 2009-11-22, 08GF007 2009-09-24 to 2010-07-07 | holds (08HB034 has no readings in 2008, so "2002–2009" is its span) |
| 6 | "fewer than 900 in 2009 and 2010 together" | Q by UTC year: 788 + 87 = 875 | holds |
| 6 | "Almost all of it is from 2011 on" | Q: 41,058 of 17,898,896 before 2011 | holds |
| 7 | `Approval` codes `4` (2002–2010), `1` (2009–2022), `Provisional/Provisoire` (2022 on), NULL (50,890 rows, 2023–2025) | C approval block; Q NULL count 50,890 | holds |
| 7 | "their meanings were not published with the bulk dump" | the old text (cited a water-temp-bc file); `R/wet_temp_daily.R` roxygen says the same | holds (no source is cited any more) |
| 7 | none matches `wet_approval_final`, `^(Final|Approved)`, the rule `wet_station_daily()` uses | `R/wet_station_daily.R:383` and `:391`; Q 0 matches | holds |
| 7 | so every day, a logger's too, is `"provisional"` | `R/wet_temp_daily.R` `status` from `final`; `R/wet_logger_daily.R:467` `status = "provisional"` | holds |
| 8 | 1.9 % outside −1…35 °C: 121,239 below, 218,606 above | C; (121,239 + 218,606) / 17,892,896 = 1.90 % | holds |
| 8 | 194,827 ECCC sentinels; `99999` is 185,911 | C | holds |
| 8 | 74,015 more below −5 °C | F: 121,239 − 840 (`-99999`) − 46,384 = 74,015 | holds |
| 8 | 46,384 in −5…−1 °C, 96 % in October–April | F 44,319 / 46,384 = 95.55 % | holds |
| 8 | "a logger in air or ice" | the pattern (October–April, −1.86 and −1.87 values) is consistent; no source states the cause | source does not say (an inference, carried from the old text) |
| 8 | 24,619 others exceed 35 °C | F 8,099 + 16,520; 218,606 − 193,987 | holds |
| 8 | the four classes add to the 339,845 outside the range | arithmetic | holds |
| 8 | `valid = c(-1, 35)` keeps readings in the range, ends included, before it counts hours | `Value BETWEEN ... AND ...` in the reader's `WHERE` | holds |
| 8 | so a day of sentinels does not pass the hour rule | reader order: filter in `r`, count in `HAVING` | holds |
| 8 | 12,817 readings in −1…−0.5 are kept | C | holds |
| 8 | "No range removes a logger out of the water in summer" | old claim; the reader's roxygen says the same | holds |
| 9 | UTC midnight is 16:00 PST, near the diurnal maximum | arithmetic; D hours 15–18 hold 60 % of maxima | holds |
| 9 | UTC−8 for 299 and UTC−7 for 42 archive stations | C; Q 299, 42, 3 | holds |
| 9 | the 42 are in the Peace (07E, 07F), Liard (10B–10D) and Columbia and Kootenay (08N) basins | Q prefixes: 07E 1, 07F 13, 08N 21, 10B 5, 10C 1, 10D 1 | holds |
| 9 | `stations_realtime.parquet` agrees at the 291 stations it lists (2026-12-14) | Q: 291 in both, `standard_offset` equal on all 291 | holds |
| 9 | three stations (08DA013, 08DB015, 08NHX18) are in neither | C; Q: none of the three is in the realtime list | holds |
| 9 | "taken as UTC−8 with a warning when days come back for one" | `no_tz <- intersect(no_tz, d$station_number)` then `warning()` | holds |
| 9 | daylight saving is ignored | the reader's fixed `offset_s` | holds |
| 10 | 189,409 open-water days (May–September, diurnal range of hourly means ≥ 1 °C) | D row 00:00; `open_water()` in the script | holds |
| 10 | 16.5 % at midnight; 18.6, 48.8, 17.1, 56.5 % at 03:00, 06:00, 12:00, 18:00 | D "either" column | holds |
| 10 | maximum in hours 15–18 on 60 % of days, minimum in hours 6–8 on 62 % | D: 13.6 + 17.1 + 16.5 + 12.8 = 60.0; 17.7 + 25.7 + 18.6 = 62.0 | holds |
| 10 | noon within 0.6 points of midnight, so the data rule out 06:00 and 18:00 but do not choose midnight over noon | D: 17.1 − 16.5 = 0.6 | holds |
| 10 | midnight is "the stamp of the archived daily flow means (`R/wet_station_daily.R`), so temperature and flow days match" | the comment at `R/wet_station_daily.R:345-347` says 08:00 UTC, local midnight; Q on Parameter=6 by offset: 22 of the 38 UTC−7 stations with flow are stamped 07:00 UTC, 16 (07E, 07F, 10B–10D) at 08:00 UTC | wrong for 16 stations (finding 2) |
| 11 | at least 20 of 24 hours; 648,336 station-days, 633,901 (97.77 %) pass | C; 633,901 / 648,336 = 97.774 % | holds |
| 11 | the median and 10th-percentile day have 24 hours | C | holds |
| 11 | short days are dropped, not filled | `HAVING count(*) >= min_hours` | holds |
| 12 | `t_mean_c` is the mean of hourly means, so four 15-minute readings in one hour count once | reader: `avg(v ORDER BY sec, v)` per hour, then `avg(v_mean ORDER BY hh)` | holds |
| 12 | it is an ordered aggregate (the duckdb note) | the same lines; the "duckdb note" section | holds |
| 12 | `t_min_c` and `t_max_c` are over readings | `min(v_min)`, `max(v_max)` of readings | holds |
| 12 | the day-boundary report's extremes are of hourly means | `avg(v)` per hour, then `max(v) OVER w` in `temp_day_boundary.R` | holds |
| 13 | loggers differ in clock and three more rules: "Logger records" | "Logger records" lists three more rules and the clock tables | holds |
| 14 | a usable year is at least 300 kept days | `temp_coverage.R`: `year_days$Freq >= 300` over kept days | holds |
| 14 | a usable window-year: the window lies inside its first and last kept day with at least 80 % of its days kept (`min_frac = 0.8`) | `wet_window_series`: `if (a < first \|\| b > last) next`, `nd / length(idx) < min_frac` | holds |
| 14 | a decade is usable at 8 of 10 years | `>= 8` in the script | holds |
| 14 | the windows are rows of `inst/vignette-data/life_history_bulk.csv` | CH migration 05-01–08-01, spawning 08-01–09-15, fry_migration 07-15–09-07 in the CSV; the script types them | holds |
| 14 | the counts are of ECCC archive stations, no logger series | the script calls `wet_temp_daily()` with the archive's ids only | holds |
| 14 | the table (0, 26/34/35/35, 53/58/67/63, 69/81/86/86) and the heading "2026-12-14" | C | holds |
| 15 | a temperature departure is taken against 2016–2025, never 1981–2010 | unchanged | holds |
| 15 | windows clear the bar at more stations than whole years "because many sensors run part of the year" | the table; the 2024 split below | holds as inference |
| 15 | "of 261 stations with readings in 2024, 117 had 100 to 299 days with a reading (UTC dates, no hour rule)" | F and Q reproduce 261, 135, 117, 9 only when readings are restricted to −1…35 °C; over every reading Q gives 262 stations and 113 | wrong as worded (finding 1) |
| 16 | the departure is cd's, in degrees C, with `wet_window_stats(value = "t_mean_c", level_anomaly = "absolute", unit = "degC")` then `cd_baseline(x, 2016:2025)` and `cd_anomaly()` | unchanged; the roxygen example matches | holds |
| 17 | degree days for every reach: roadmap #214; network model `temperature_network_model.md` (#217); kriging #223 | `gh`: #214, #217, #223 open with those titles; the file's header names #217 | holds |
| 18 | PCIC's channel-scale temperature at the gauges (`pcic_channel_scale.md`): #219 | `gh` #219 "PCIC's channel-scale water temperature at the gauges ..."; the file has a "Change signals and water temperature" section | holds |
| 18 | "PCIC's coast-only VIC-GL-dynWat hazard indices (`pcic_hydrology.md`) have no issue" | `pcic_hydrology.md:35` (coastal domain, 10 hazard indices); a `gh` search for dynWat finds only #36 (closed) and #205 (re-verify the file) | holds |
| 18 | "The baseline on the logger pool: #253" | `gh` #253 open | holds |
| 19 | no highest seven-day mean; `wet_window_stats()` has `min7`, the lowest, and `max`, the highest daily value | stats `mean`, `min`, `max`, `min7`, `frac_below`, `cov_day`; `out["max"] <- max(p)` | holds |
| 19 | a window's highest daily maximum is a second call on `t_max_c` | the roxygen "With wet_window_stats()" | holds |

Rows: 70 clause-level rows. Rows per added line: line 1 has 4, line 2 has 3, line 3 has 3, line 4 has 3, line 5 has 3, line 6 has 3, line 7 has 4, line 8 has 11, line 9 has 7, line 10 has 5, line 11 has 3, line 12 has 4, line 13 has 1, line 14 has 6, line 15 has 3, line 16 has 1, line 17 has 1, line 18 has 3, line 19 has 2 (19 lines, none skipped). Verdicts: 67 hold, 1 source does not say (the "air or ice" cause), 2 wrong (the 117 population, the flow-stamp claim). The third finding below is a copy outside the file, not a row.

Old statements checked for loss: the dropped "remaining edge cases cluster in hour 0 / hour 23 ... may be days that cooled" and "No split tested gets below about 16 %" removed information, not truth; "`n_hours` is returned" is still true (the reader returns it) and is no longer stated; "No row is `Final/Finales`" is replaced by the stronger "none matches `^(Final|Approved)`"; the dropped "issue's counts" and "643,440" sentences are not copied elsewhere (grep over `R/`, `man/`, `scripts/`, `vignettes/`, `tests/`, `NEWS.md`, `CLAUDE.md`, `research/*.md`, `inst/`: no `643,440`, `630,001`, `615,802`, `17,428,356`, `306 stations`, `276 stations`, `97.75`, `189,306`, `12,662`, `120,500` outside the rewritten file). No old right statement was turned wrong.

Copies left stale elsewhere: `R/wet_temp_daily.R` "about 340 BC stations" stays right at 344; its "No reading in the archive was final on 2026-10-06" is dated and still true on 2026-12-14. `CLAUDE.md` and `research/README.md` are the known ones. The one new stale copy is finding 3.

## Findings

- **[severity: fragile]** research/station_water_temperature.md:37 (Baseline, "of 261 stations with readings in 2024, 117 had 100 to 299 days with a reading (UTC dates, no hour rule)") — the population is not fully stated. The figures 261, 135 and 117 come from readings restricted to −1…35 °C (F says so: "any reading in −1…35 °C"); the prose says only "readings" and "a reading". Re-run over every reading, UTC dates, no hour rule: 262 stations, 140 with 300 or more days, 113 with 100 to 299, 9 with fewer. So a reader who reproduces the sentence as written gets 113, not 117. Round 1's fix named the date basis and the missing hour rule but not the valid range; the figure is held to F's wording and not to the sentence's. Add "in −1…35 °C" (or "valid readings") beside "UTC dates, no hour rule".
  - **Rule:** code-check.md "One fact derived twice" (publish every derived figure with its population; its terminating step: enumerate each derived column with its population and show none disagrees with its name).

- **[severity: fragile]** research/station_water_temperature.md:21 (Days, "Why midnight": "Midnight is the calendar day and the stamp of the archived daily flow means (`R/wet_station_daily.R`), so temperature and flow days match") — restated from the old sentence ("ECCC's daily flow means are stamped at local standard midnight") and from a code comment, not re-derived. Reading the archive's `Parameter=6` stamps by station offset (tidyhydat `standard_offset`): all UTC−8 stations are stamped 08:00 UTC (552,580 rows), but of the 38 UTC−7 stations with archived flow, 22 (08N, the Edmonton zone) are stamped 07:00 UTC and 16 (07E, 07F, 10B–10D; Dawson Creek and Fort Nelson zones) at 08:00 UTC, which is 01:00 local standard time, not local standard midnight. The temperature days of those 16 stations are cut at 07:00 UTC. The calendar-date label of the two series still agrees there, so "match" may survive as labels, but the stamp claim as written ("the stamp of the archived daily flow means" at local standard midnight, "so ... match") holds for the other 22 of 38 UTC−7 stations and every UTC−8 station only. The same sentence sits in the code comment at `R/wet_station_daily.R:345-347`, which the research cites as its source, so the source and the claim share one ancestor. Either say "for the UTC−8 stations" and name the 16, or state that the date label, not the stamp, is what matches.
  - **Rule:** code-check.md "One fact derived twice" ("a fact about another artifact is read from that artifact").

- **[severity: fragile]** R/wet_temp_daily.R:19-20 and man/wet_temp_daily.Rd (UTC-7 "for the Peace and parts of the Kootenays") — a copy left behind by the rewrite. The research file now says the 42 UTC−7 archive stations lie in the Peace (07E, 07F), the Liard (10B–10D) and Columbia and Kootenay (08N) basins; 7 are Liard and 21 are in 08N, which includes the upper Columbia, so the code's doc omits a whole basin and understates 08N. The research file was the old sentence's origin ("the Peace and parts of the Kootenays"); it was corrected there only. Round 1 noted this as "incomplete, not wrong"; with the research file now naming the Liard it reads as a disagreement between two statements of one fact.
  - **Rule:** code-check.md "Documentation Staleness"

No other statement in the 19 added lines is wrong. "Logger records", its sub-sections and the "duckdb note" are unchanged (the diff's hunks stop at line 40 and resume at line 105 inside "Not yet done").
