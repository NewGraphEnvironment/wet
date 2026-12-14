# Review round 1 (#313)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: by heading, index only. I read no section in full, because the diff is prose and two reruns of existing scripts and uses none of their tools or shapes. I did not read the other headings (about 400 R, shell and spatial rules).
- code-check.md: by heading. I read "A proxy is not the property", "One fact derived twice" and "Documentation Staleness" in full or in part. The other Mechanisms H3s I skimmed by title only (about 12 not read). Nothing in them fits a prose-claims diff.
- The claim checks were done directly. I recomputed every percentage and sum against the two rerun reports. I read `R/wet_temp_daily.R`, `R/wet_window_stats.R`, `R/wet_station_daily.R`, `R/wet_logger_daily.R`, `inst/vignette-data/life_history_bulk.csv`, `scripts/temp_coverage.R` and `scripts/temp_day_boundary.R`. I diffed the old and new research file. I ran the research-file size and section check (words=2986, OK) and the private-reference check (added 0). I also re-ran one read-only duckdb query, from a scratch directory outside the repo, against the archive's pre-2011 readings.

## Findings

- **[severity: fragile]** planning/active/findings.md, bullet "Before 2011" under "Read-only measurements" — the bullet contradicts itself, and the figures are wrong. It says 41,058 readings at two stations, then "2009 and 2010 together hold 877 readings at four stations (788 and 89)". I re-ran the query. Readings before 2011 come from two stations only. 08GF007 has 787 in 2009 and 87 in 2010 (874 in all, matching the bullet's own 874). 08HB034 has 1 in 2009. So 2009 and 2010 together hold 875 readings at two stations. The sentence in the research file ("only 08HB034 ... and 08GF007 ..., fewer than 900 in 2009 and 2010 together") is true. The log that is meant to be its evidence is wrong. `planning/active/` is archived and public, and the research file's header points to it as the source of this claim.
  - **Rule:** none

- **[severity: fragile]** research/station_water_temperature.md:17 ("Junk readings" section) — "46,384 are in −5…−1 °C, 95 % in October–April". Findings logs 44,319 of 46,384, which is 95.55 %, and findings itself says "95.5 %". Rounded to a whole percent that is 96 %, not 95 %. The claim holds as "about 95 %", but the printed figure under-rounds.
  - **Rule:** none

- **[severity: fragile]** research/station_water_temperature.md:37 (Baseline) — "of 261 stations with readings in 2024, 117 had 100 to 299 days" sits in a paragraph where "kept days" means local-standard-time days that pass the 20-hour rule. The measurement in findings.md was made on a different population: UTC dates with any reading in −1…35 °C and no hour rule. The coverage report's own 2024 row is 259 stations of kept days. The sentence gives neither basis. A reader will take it as kept days, and the 117 and 135 do not come from the kept-day table. The conclusion (many sensors run part of the year) probably survives, but the number is not held to the report's population.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/active/task_plan.md:21 and :33 — two Phase 1 items named a private repository and its internal check tools. The private-reference check reported them for a human. The reviewer asked for wording by what each check does, since the file is archived into a public tree. Fixed in round 1's commit.
  - **Rule:** none

- **[severity: fragile]** research/station_water_temperature.md:104-108 ("Not yet done") — the old second bullet's fact about PCIC's VIC-GL-dynWat (coast only, per reach) was dropped and never placed anywhere. The new bullet points to #219, which findings.md titles "PCIC channel-scale temperature at the gauges". That is hydromosaic's outlet series, a different product from the dynWat Salmon Climate Impacts Portal that `research/pcic_hydrology.md` line 35 still describes. The text now implies #219 covers what the old bullet said was next. No open issue is named for the dynWat product, so a "no modelled yardstick" gap that was real has been replaced by one that reads as covered. Check that #219's scope includes dynWat, or say the dynWat product is not planned.
  - **Rule:** none

Checked and holding, no finding: all sums (194,827 + 74,015 + 46,384 + 24,619 = 339,845; 1.9 %; 299 + 42 + 3 = 344; 42 = 14 + 21 + 7; 15–18 → 60.0 %; 6–8 → 62.0 %; 97.77 %; 84 % and 15 % cadence; 79 % and 5 % stamps), the two reports against the rewritten figures (each rewritten figure equals its line), and "no earlier year's kept days changed" (only the 2026 row moved in the report diff). On the code claims:
- the inclusive `BETWEEN`
- the `^(Final|Approved)` rule shared with `wet_station_daily()`
- logger days always `"provisional"`
- the warning only when the unlisted station returns days
- the window-year rule (inside first and last kept day, `min_frac`)
- `min7` and `max` in `wet_window_stats()`
- the CSV windows
- the day-boundary script's hourly-mean extremes

"Logger records" and "duckdb note" are unchanged. The header's logger text is unchanged. No heading names an issue. the research-file size and section check prints OK. The `planning/active` files hold no host, machine path or credential.

One note, not a finding: `R/wet_temp_daily.R` roxygen says UTC-7 is "the Peace and parts of the Kootenays", while the rewritten file lists Peace, Liard and Columbia/Kootenay basins. The code doc is incomplete, not wrong.

index, diff and changed files read from file.
