# Code check, round 4 (#326)

## Checklist read
- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with "A proxy is not the property", "A guard's scope, escape hatches, and remedies" (its compression and terminate-by-enumeration paragraphs) and "One fact derived twice" read closely. Of `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read: no heading names a tool, shape or pattern this diff uses (about 30 headings not read).
- code-check-r.md: read "Moving prose into a code chunk hides it from tools that scan the document", "Numeric routines that err at their edge, and `round()`", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it". About 150 headings not read.
- code-check-shell.md: no heading read; the diff has no shell code (about 110 headings not read).
- code-check-spatial.md: no heading read; the diff touches no spatial code (about 120 headings not read).

What was checked, beyond reading (all at 2449ed7f, in the worktree read-only; scratch scripts in the session scratchpad):
- Placement: both `inst/extdata/temp_loggers/*_placement.csv` (the glob matches exactly the two series' files), 50 rows, 45 `placed`, all 45 `on tree`; `linear_feature_id` joined to `whse_basemapping.fwa_stream_networks_sp.stream_order` on the local fwapg. Orders: Nechako 1:2, 3:1, 4:3, 5:4, 6:11, 7:3, 8:4; upper Bulkley 3:2, 4:2, 5:8, 6:4, 8:1. Order 1 or 2: 2 of 45; order 5 to 8: 35 of 45. The same on `tree_linear_feature_id`. Round 3's numbers and the research file's "2 of the 45 ... most on order 5 to 8" hold.
- The new discharge row against `R/wet_segment_daily.R`: return `data.frame(linear_feature_id, doy, q_m3s, source, pick)`, `doy` 1–365 on a common year, both sources by default, `pick` the default source; 1981–2010 for routed PCIC (the run wet reads since #103) and the balance. The row's columns, period and sources hold; `research/discharge_publish.md` is the file CLAUDE.md names for the tree.
- The header's re-dating: the branch changed three parts of the research file (the daily observations row, the new discharge row, the holdout bullet), and the header dates exactly those 2026-12-15.
- Logger records' coverage: each site's kept days (the "What can be scored, per site" tables of `data/checks/temp_loggers_nhg_15053907.txt` and `data/checks/temp_loggers_ubr_20261204.txt`) over the days from its registry's `first_reading` to `last_reading` (`*_sites.csv`): median 0.90, 24 of 50 sites above 0.90; e.g. a Nechako river site 1,437 of 1,491 days (2020-07-16 to 2024-08-14), an upper Bulkley creek 3,077 of 3,203 (2017-01-01 to 2025-10-08). All 18 upper Bulkley sites and 31 of 32 Nechako sites reach 365 kept days.
- Body prose recounted with the `wordcount` chunk's own steps: 1,338 (1,348 before the cut), under 1,350.
- `data/checks/temp_baseline.txt` against the bundle's `baseline` and the chunk's guards: 97.5, 412.8, 293.9, 308.2, 414.1, 298.0, 319.7; 209 stations, 0 left out, pick regression.
- The two report extracts for the Nechako and Skeena discharge sentences (fish-passage-22b lines 40–62, 120–136; skeena-stream-temp-25 lines 56–59).
- `#253`, `#215`, `#223`, `#219` open; `#269` closed.

## Findings

- **[fragile]** research/temperature_network_model.md:53 — "The logger records (#215, #269) add seasonal sites, but few on small streams either". Two words carry claims no source in the repo supports, the same mechanism round 3 named (a label standing in for the artifact). (1) "seasonal": the loggers' own reports say otherwise. The median site keeps 90 % of the days between its first and last reading, 24 of 50 keep more than 90 %, and all 18 upper Bulkley sites and 31 of 32 Nechako sites reach 365 kept days; a Nechako river site holds 1,437 of the 1,491 days of its record and an upper Bulkley creek 3,077 of 3,203. The word came from round 3's suggested wording ("say what they add (other sites, seasonal records)"), which was itself unmeasured, and the contrast with "year-round gauges" earlier in the same sentence makes the reader take the loggers as March-to-November deployments. (2) "add": the bullet is "What the holdout cannot say", and in present tense "the logger records add ... sites" reads as the holdout now including them; it does not, since scoring on the logger pool is #253 (open), and `research/station_temperature_fill.md:169,171` says no logger series was held out. The placement half of the sentence (2 of 45 on order 1 or 2, most on 5 to 8) holds. A fix: "The logger records (#215, #269) are a second pool for it once they are held out (#253), but few are on small streams either: ...", with no "seasonal", or a measured word for what they add (most record nearly every day of their span).
  - **Rule:** code-check.md "A proxy is not the property" (and the compression paragraph of "A guard's scope, escape hatches, and remedies": a reviewer's prescribed wording is an unexecuted claim)

## Notes (not findings)
- research/temperature_network_model.md:19 still calls them "the small-stream loggers of the Nechako and the upper Bulkley", 34 lines above the file's own measurement that 2 of 45 placed sites are on small streams. This is the series' name, the class accepted for the article's map sentence and to be raised with the owner; it is listed so that question covers this copy too.
- The new row's label "Daily discharge per segment" sits beside "Daily air temperature per segment", a real series of days. Its cell states the day-of-year 1981–2010 mean, and `wet_segment_daily()`'s own title is "Daily flow on FWA segments, by day of a common year", so the label holds.
- Round 3's enumeration has 47 rows (A1–A26, C1–C8, D1–D2, R1–R6, P1–P3, X1–X2), not 45.

## Enumeration

Round 3's rows walked again against the current tree (2449ed7f), then the sentences the round 3 fixes wrote. Line numbers at 2449ed7f; the article's did not move (the fix cut text inside line 574).

| # | where | claim | verdict now |
|---|---|---|---|
| A1 | Rmd:157-158 | `wet` gives water temperature at a few hundred stations; the article is about every reach | holds: guard Rmd:113 (`truth_stations` 200–500) |
| A2 | Rmd:158 | where the work starts, what it aims for, how it will be tested | holds: #223 open |
| A3 | Rmd:159-161 | GSDD can be computed at a few hundred stations | holds: guard Rmd:113 |
| A4 | Rmd:233 | chunk comment: few gauges sit on a small stream | holds: guard Rmd:237; bundle orders 6 7 2 6 8 8 5 3 5 5 3, 1 of 11 on order ≤2 |
| A5 | Rmd:327 | `wet` reads small-stream temperature loggers in the upper Bulkley and the Nechako | holds as the series' name (accepted) |
| A6 | Rmd:327-328 | a second set of records to test against, not drawn on this map | holds |
| A7 | Rmd:407-410 | caption: green, blue, purple, dashed | holds: CSV states; `building` gone from registry and CSV |
| A8 | Rmd:412-415 | alt: baseline, network, air and discharge at every reach feed the model | holds: guard Rmd:385 `feeds("model")` |
| A9 | Rmd:442-443 | `wet_segment_traits()` for every reach | holds |
| A10 | Rmd:443-444 | `wet_air_daily()` daily air temperature at every reach | holds |
| A11 | Rmd:450-451 | the model can draw on everything that feeds it | holds: edges CSV |
| A12 | Rmd:454-456 | weekly network models for the Nechako and Skeena; method and time step open | holds |
| A13 | Rmd:456-458 | Nechako scaled each week's change by discharge relative to its average, from PCIC's runoff | holds: extract lines 44-50, 57-61, 126-136 |
| A14 | Rmd:458-459 | Skeena left discharge out because that runoff does not cover the Skeena | holds: extract lines 56-59 |
| A15 | Rmd:460-461 | `wet_segment_daily()` gives the mean discharge on each day of the year at every reach | holds: R/wet_segment_daily.R |
| A16 | Rmd:461 | whether flow adds to air temperature is open | holds |
| A17 | Rmd:499-500 | chunk comment: mean over stations of a station's MAE, rounded to 5 | holds: report line 9 |
| A18 | Rmd:506-508 | chunk comment: the rule's pick, better of two, leak-free holds, every station scored | holds: report, guard Rmd:509-513 |
| A19 | Rmd:531-534 | the baseline's two are tested; a third goes through the same test | holds |
| A20 | Rmd:566 | heading "What is still uncertain?" | holds |
| A21 | Rmd:568-569 | own fit about 100 | holds: 97.5 |
| A22 | Rmd:569-571 | traits about 295, average settings about 415, 209 stations | holds (wording accepted) |
| A23 | Rmd:572 | where the network lands between those is what the test measures | holds |
| A24 | Rmd:573-574 | most reaches small, few gauges on one, gauges say least about them | holds: guard Rmd:237 |
| A25 | Rmd:574 | the small-stream loggers are a second pool to test on | replaced: sentence cut (F1 fixed); the bullet now ends at A24 and reads alone |
| A26 | Rmd:676 | cap 1,350 | holds: 1,338 |
| C1 | CLAUDE.md:81 | opens with a few hundred stations, about every reach | holds |
| C2 | CLAUDE.md:81 | no checklist, no PCIC scores | holds |
| C3 | CLAUDE.md:81 | every input to the network model in place, discharge among them | holds: `model`'s four feeds all `in_place` |
| C4 | CLAUDE.md:81 | the baseline's errors, rounded to 5, read from its report into the bundle | holds |
| C5 | CLAUDE.md:81 | revised when #223 and #219 have run | holds: both open |
| C6 | CLAUDE.md:81 | reads `data/checks/temp_baseline.txt` (`baseline`) | holds |
| C7 | CLAUDE.md:81 | cap 1,350 (1,200 until #326) | holds |
| C8 | CLAUDE.md:81 | never "scores" one model against another | holds: "scored" only in a chunk comment (Rmd:508) |
| D1 | data-raw/temperature_vignette_data.R:29-31 | `baseline` holds stations, pick, each run's GSDD MAE | holds |
| D2 | data-raw/temperature_vignette_data.R:76-77 | inputs include the baseline report | holds |
| R1 | research/temperature_network_model.md:3 | header dates | holds: now dates exactly the three parts the branch changed |
| R2 | research/temperature_network_model.md:19 | in place for gauges and the two logger series | holds (label noted above) |
| R3 | research/temperature_network_model.md:53 | untested until logger records are in | replaced: rewritten (F2 fixed); new text is N1 and N2 |
| R4 | research/temperature_network_model.md:24 | each input as a file, discharge included | holds now: row added (F3 fixed), see N3 |
| R5 | research/temperature_network_model.md:70 | most reaches are small streams with no station | holds |
| R6 | research/station_temperature_fill.md:169,171 | no logger series held out | holds: #253 open |
| P1 | planning/active/findings.md | Nechako and Skeena discharge use | holds |
| P2 | planning/active/findings.md | the baseline's figures and rounding | holds |
| P3 | planning/active/task_plan.md:3 | discharge at every segment, a 1981–2010 normal on each day of the year | holds now (fixed); #326's body still says "daily discharge", for the merge |
| X1 | README.md:46 | the steps are not all built yet | holds |
| X2 | inst/cartography/wet_temperature.csv | `building` class removed, no reference left | holds |
| N1 | research/temperature_network_model.md:53 | the logger records add seasonal sites (to the holdout) | **wrong: finding above**; most logger sites record nearly every day of their span, and none is held out yet (#253) |
| N2 | research/temperature_network_model.md:53 | 2 of the 45 placed sites on order 1 or 2, most on order 5 to 8, read 2026-12-15 | holds: 2 and 35 of 45 |
| N3 | research/temperature_network_model.md:24 | discharge row: 365 days, 1981–2010, routed PCIC or balance, `pick`; columns `linear_feature_id`, `doy`, `q_m3s`, `source`, `pick`; `segment_daily`; in place | holds: R/wet_segment_daily.R return value and roxygen |
| N4 | research/temperature_network_model.md:3 | "the daily observations and discharge rows and what the holdout cannot say 2026-12-15" | holds |
| N5 | planning/active/task_plan.md:3 | "(a 1981–2010 normal on each day of the year)" | holds |
| N6 | Rmd:573-574 | the small-streams bullet after the cut | holds: A24 alone, nothing left pointing at the cut sentence |

Final count: 53 rows checked (round 3's 47 and 6 written by the round 3 fixes); 50 holding; 1 wrong (N1); 2 replaced by the round 3 fixes (A25 cut, R3 rewritten as N1 and N2).

index, diff and changed files read from file
