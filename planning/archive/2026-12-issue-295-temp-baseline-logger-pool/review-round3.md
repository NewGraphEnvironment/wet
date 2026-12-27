## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). The other 25 H3s not read.
- `code-check-r.md`: 16 of 136 headings read, evidence blocks skipped, 120 not. Read: tests that silently do not run; `$` partial-matches; a database driver's value; zero-length `paste()`; `identical()` on two reader results; under `R CMD check` (its end cut); `sort()`/`order()`; a library call that dispatches on a global option; `vapply(USE.NAMES = FALSE)`; `match()` and NA; `unlist()` prefixes; `tolerance` is relative (its end cut); `data.frame()` recycles; Postgres row order; `tryCatch()` nests; `ifelse()` with an all-NA test.
- `code-check-shell.md`: 1 of 77 read (git plumbing calls, its first 30 lines), 76 not. The diff has no shell.
- `code-check-spatial.md`: 5 of 101 read (FWA main flow; FWA lookup area; a relation between FWA codes is not a place; a name is not a key, its end cut; a coordinate stored as an attribute), 96 not.

index, diff and changed files read from file (the index by its headings; the diff is byte-identical to the staged diff, whose files I read in the tree)

## The mechanism
M1 is closed: what is left unheld is named as unheld, or was checked today and holds. The defect this round is the next one along, **M3: an input pinned by md5 is taken as a right input.** `tbl_series_md5` fixes the placement file, and the rule says a placement cannot be checked ("has no drainage area to hold its placement to, so the leg that placed it is reported"). One of the placements it fixes is on the wrong stream (finding 1). Pinning it turns a data error into an amendment.

## M1: every input, and what holds it
| input | what holds it | verdict |
|---|---|---|
| Holders' logger files (both series) | manifest md5 per file and member, checked on every read (`wet_bcenv_check()`); manifest in `tbl_series_md5` | content |
| Site registries (coordinates, clock and day offsets, `nearest_hydat`), clock table | `tbl_series_md5` | content |
| Placement files (segment, leg) | `tbl_series_md5`; `registry_md5` inside | content, but wrong at one site that can be scored: finding 1 |
| Series versions | `tbl_series` against `wet_logger_versions` | rule |
| Logger day rules and constants | `R/wet_logger_daily.R`, `R/wet_temp_daily.R` md5s in `tbl_key()` and the logger code md5 | code, by design |
| Window | `tbl_window`, in the key | rule |
| Sites' air values | a checksum per year equal to the gauges' air cache's (`tbl_same_build()`), the cache's md5 in the rule; cd refuses or warns on a stale copy, and `tbl_strict()` stops on a warning | content. `tbl_same_build()` passes on the real cache (24 years, one checksum each, none NA) |
| cd (the cell picked, the reader) | version 0.6.13, installed and as reported | version; 26 commits carry it since its release, none touching `R/` (GitHub, today) |
| gsdd | version 0.3.0.9007, installed and as reported | version; its history shows one commit under that number, the one installed, since before the gauge run |
| Gauge frame (traits, fits, folds, related, truth) | `tbl_gauge_frame`, recomputed over its content on each read | content |
| Gauge scores | the frame, the air md5, gsdd, the gauge code md5, HEAD's copy of the report; stored statistics tied to their own scores | held but for the code, which the rule says it does not fix. `tbl_gauge_held()` passes: 293.9, 298.0, 97.5 |
| Gauges' water cache | not in the rule; its fits and truth years are in the frame key | enough |
| Province run's upstream means | the run's name, from the frame; `tbl_identity()` at two watersheds | name only; today the bundle gives all 209 gauges' five means, `bc_fraction` and `coverage` `identical()` to the frame |
| Glacier and lake caches | file names, from the frame | name only; today they give all 209 gauges' covers `identical()` to the frame |
| FWA tables (lut, polygons, stream order, own line) | nothing; the rule says so | stated. Today all 209 gauges' watersheds and codes equal the frame's |
| Functions taken from other scripts | both code lists, hashed around the load | code |
| sf/PROJ (the distance test) | nothing | no placed site is near the threshold: 0.02 and 0.42 km, then 2.42 km |
| Thresholds, bootstrap size and seed | the rule file | rule |
| R's optimiser and random generator | nothing | the fits are checked to 1e-10 within a run; the bootstrap decides nothing |

## M2: every sentence of the rule's header, and its verdict
| sentence | verdict |
|---|---|
| Pure functions, sourced after the gauge rule, `tb_verdict()` unchanged, tested, needs no data | true |
| "Registered in a commit of its own, with its test" | true only if committed that way: the staged set also holds the lib, the stub, a test helper and an edited gauge test |
| The script names the commit and refuses another version | in the draft body (`held_md5()`); the stub cannot score |
| Thresholds and pool are the owner's; dates | taken as given |
| Inputs: the series, every tracked file by one md5 | true (`tbl_series_md5_of()` equals it) |
| Kept days at `wet_temp_daily()`'s defaults over the window | true; the draft's `sources =` changes nothing for a logger id |
| Air: `tmean`, registry's coordinates, cd, the cube build | true |
| The frame names the run and caches; the report's scores for it | true |
| gsdd computed the gauges' GSDD | true (report line 4) |
| Segment read against the FWA held; code named by md5, not fixed | true |
| Sites: placed, `registry_md5`, distance in BC Albers, 0.5 inclusive | true |
| "kept as a gauge is (scripts/temp_baseline_traits.R)", then the own-line test | **false**: the gauge frame has no own-line test, and keeps three gauges that fail it: finding 2 |
| 95 % inside BC and on the grids; every trait; 365 kept days with air; hole in the air; a truth year | true (`min_frac`, `complete.cases()`, `fit_st`, `air_gap`, `n_years`) |
| No drainage area, so the leg is reported | true, but it hides finding 1 |
| First reason in this order; two sites on one segment enter | true |
| Truth: observed with no gap over 2 days; sd under 0.1 | true through the function it names; `truth_years()` also needs 1 March and 30 November themselves observed, which the words do not say (the gauge rule's words are the same) |
| Held out: candidates, frame fits, blocked, empty fold, leak-free | true |
| Run, benchmark, statistic, paired site-years, scored site | true |
| Outcomes 1, 2 and 3 | true, the one-pool case, the inclusive 50 and the floor included |
| Printed beside: series, order, tercile, site, gauges in range, interval, nearest gauge, shoulders | true |
| Seen: gauge scores | true |
| Seen: 45 of 50 placed; 35, 8 and 2 by order | the counts are the placement files'; the 2 are both trickles beside the named stream (finding 1) |
| Seen: two sites beside gauges; kept days and seasons; gauges per fold, none in 08KE | true |
| Seen: every segment on its own line, wholly inside BC and the grids | true (44 segments, both shares 1) |
| Seen: the run of `truth_years()` | not re-run (no logger temperature read); agrees with the tracked season counts |
| No logger site fitted, predicted or scored | nothing found against it in scripts, tests, research or archives |

## Findings
1. **[severity: bug]** inst/extdata/temp_loggers/nhg_15053907_placement.csv, row `NHG_01FW006`, fixed by scripts/temp_baseline_loggers_rule.R `tbl_series_md5` and the "Sites" paragraph — the rule registers a site on the wrong stream, and that site can be scored. "Glacier Creek above Nadina Lake" is placed by the leg "nearest" on an unnamed order 1 trickle of 0.25 km2 with no glacier, 15.1 m away and 21 m above its mouth. An order 5 stream of 128 km2, 3.4 % glacier, runs 24.2 m from the same coordinates, which are given to 4 decimals (about 10 m). The name, "above Nadina Lake", and the glacier both fit the larger one.
   - What it does: the site holds 714 kept days and one complete season, so it should be kept and scored, with log10 area -0.60 for about 2.11 and glacier cover 0 for 0.034. The smallest gauge in the frame is 5.3 km2 (0.73), so the regression, the baseline outcome 2 reads, extrapolates far outside its data. It also sets the low end of the "scored sites' range" for the gauge context line.
   - The other order 1 site, `NHG_01FW014` ("Nadina River above Nadina Lake"), is the same error: a 0.06 km2 trickle 78 m away. It has 301 kept days and drops as too short, so it scores nothing. The other two "nearest" sites (195 and 42 km2) look right.
   - The owner's decision that nearest-leg sites enter like any other is not in question; this is a wrong row in the file that decision uses. After the registering commit the fix is an amendment, after the scores if nobody looks. Before it: correct the row (the md5, the stream-order counts under "What was seen" and the series report move with it), or name the site in the rule as left out with this reason. Which one is the owner's to say. Correcting it needs the larger stream's watershed in the cut of upstream means; the one its point falls on is not there now.
   - Measured on the FWA in fwapg and the frame's glacier cache; no temperature read, no prediction made. The holder's site sheet (a PDF) was not opened, since it also summarises the readings. Not inside a round-1 or round-2 fix, though round 2's input pin now fixes the error in place.
   - **Rule:** code-check.md "A proxy is not the property"

2. **[severity: fragile]** scripts/temp_baseline_loggers_rule.R, "Sites" ("Of those left a site is kept as a gauge is (scripts/temp_baseline_traits.R)") — the first item of that list, the segment being on its watershed's own line, is not a test the gauge frame makes. `scripts/temp_baseline_traits.R` and `wet_station_snap()` have none, and 3 of the 209 kept gauges (08MH141, 08KH006, 08NM050) are off their watershed's own line by the same expression. No placed logger site fails it, so no score moves, but the locked text says the two pools were cut by one rule and they were not. Say the own-line test is the logger pool's own. Not inside a round-1 or round-2 fix.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found right
- The rule, lib and gauge lib test files pass in a clean worktree at HEAD with the staged files copied in (35, 132 and 192 results, none failed or skipped; worktree removed).
- On the real gauge frame: `tbl_inputs_fixed()`, `tbl_gauge_held()`, `tbl_gauges_same()` and `tb_recovery_first()` pass, and `tbl_identity()` holds 08EE013 and 08EE003.
- Nothing inside the round-1 or round-2 fixes was found wrong.
- No logger temperature was read, and no logger site was fitted, predicted or scored.
