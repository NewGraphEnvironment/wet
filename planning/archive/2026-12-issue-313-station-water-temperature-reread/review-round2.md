# Review round 2 (#313)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: by heading, from the index only; I read no section in full (about 400 R, shell and spatial rules not read). The diff is prose plus two reruns of unedited scripts, and uses none of their tools. The one tool-level trap I met while probing (duckdb needing `INSTALL icu; LOAD icu` in a fresh session) is the "duckdb in R: the query that autoloads `icu`" rule, which the file's own duckdb note covers.
- code-check.md: the Mechanisms H3 titles read from the index; I read "One fact derived twice", "A proxy is not the property" and "Verification that reads its own output" in substance (about 11 other Mechanisms H3s not read in full; none fits a prose-claims diff).
- Claim checks were done directly, not from the checklist:
  - Every count, percentage and date in the rewritten sections and header, recomputed against the two rerun reports (sums 194,827 + 74,015 + 46,384 + 24,619 = 339,845; 121,239 + 218,606; 299 + 42 + 3 = 344; 15–18 = 60.0 %, 6–8 = 62.0 %; 633,901/648,336 = 97.77 %; the per-year kept days sum to 633,901; 84 + 15 % cadence).
  - The report diff, which moves only the 2026 row in the per-year table, so "no earlier year's kept days changed" holds.
  - The code: `R/wet_temp_daily.R` (inclusive `BETWEEN`, the unlisted-station warning only for stations that return days, `min_hours`), `R/wet_window_stats.R` (`min7`, `max`, `min_frac`), `scripts/temp_coverage.R` and `scripts/temp_day_boundary.R` (hourly-mean extremes, the open-water definition, the sentinel set).
  - Three read-only re-runs of the archive, from a scratch directory outside the repo: the 44,319 of 46,384 October–April split (96 %), the 261 / 135 / 117 stations of 2024 (UTC dates, no hour rule), and the "2,123 at −1.86 or −1.87" figure in findings (it is `round(Value, 2)` over the two; exact values give 2,111, so the logged figure holds on its rounding).
  - The round-1 fixes: pre-2011 bullet (40,184 + 874 = 41,058; the 41,057 code-`4` count plus one code-`1` reading matches), 96 %, the stated basis of the seasonal-sensor count, planning files (no private repository, host, path or internal script name; `private_refs.sh`: added 0), and the restored dynWat bullet.
  - "Logger records", its two sub-sections and "duckdb note" are unchanged (the diff's hunks stop at line 40 and resume at line 102); the header's logger text is word for word.
  - The research-file size and section check prints `words=2982 sections=0 verified=2026-12-14 OK`.

## Findings

- **[severity: fragile]** research/station_water_temperature.md:107 ("Not yet done") — "Its coast-only VIC-GL-dynWat reaches (`pcic_hydrology.md`) have no issue." The cited file does not support "reaches". `research/pcic_hydrology.md` line 35 describes the Salmon Climate Impacts Portal as VIC-GL coupled to dynWat, ten hazard indices, CMIP5, "by watershed group, conservation unit or custom outlet" in the coastal domain, and says it was "not re-read" (2026-09-25). "Per reach" came from the old bullet and the round-1 restoration copied it unchecked, so the sentence is held to the old text rather than to its cited source. "Its" also attaches the dynWat product to the channel-scale series named just before it, which is a different product (hydromosaic outlets, a different model chain). "Have no issue" itself holds: `gh` open-issue searches for "dynWat" and "Salmon Climate Impacts" return only #205, the re-verify issue for `pcic_hydrology.md`. Mechanism: a restored claim repeated from the superseded text without reading the file the new sentence cites.
  - **Rule:** none

- **[severity: fragile]** research/station_water_temperature.md:3 (header, "Produced by") with planning/active/findings.md "Read-only measurements" — the header says the queries behind the other claims are in findings.md, and the plan promised each query's text and output there. Findings holds the outputs and a one-line description of each measurement, but not the query text. It says the scratch scripts live in the session scratchpad, which is not kept. A reader cannot rerun the cadence, pre-2011, junk-class or realtime-list measurements from what is archived; the 2024 seasonal-sensor count and the −5…−1 °C split reproduce only because their descriptions happen to be exact (I re-ran both from them and got the logged figures). The claims are true today; the provenance line promises more than the archive holds.
  - **Rule:** none

No other issue found. Round 1's four fixed items hold (pre-2011 counts, 96 %, the stated basis of the 117, the planning wording). Every other count, percentage, date, issue number (#214, #217, #219, #223, #253 all open; #36, #224 closed) and code reference in the rewritten sections equals its report line, findings entry or code line.

index, diff and changed files read from file.
