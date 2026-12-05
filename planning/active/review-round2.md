# Code-check round 2 (branch review), #269

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md, by heading: "Read-back shape must match write-back shape"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "as.POSIXct on character infers ONE format for the whole vector"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "A library call that dispatches on a global option is not a pure function"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "A range total taken as the difference of two large running totals loses the small ranges"; "`read.delim()` quotes by default, so a `\"` in a field silently swallows rows"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA". About 130 other headings not read (tools and shapes the diff does not use).
- code-check-shell.md, by heading: none read in full; the diff's shell use is limited to `system2("aws", ...)` in `ubr_backup()`, covered by code-check-r.md's `system2` entry index line and code-check.md "A wrapper's exit is not the work". All other headings not read.
- code-check-spatial.md, by heading: none read (the diff adds no spatial code; placement CSVs are data). All headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen), table rows skipped; "Documentation Staleness" under Rules that stand alone.

Index, diff and changed files read from file.

## Probes (in a detached worktree, since removed)

- `ubr_pin()` rerun from the cache into a scratch directory: the manifest, clock table and registry are byte-identical (md5) to the tracked `inst/extdata/temp_loggers/ubr_20261204*.csv`; 310 runs; 739,419 of 744,065 readings put in UTC.
- `tests/testthat/test-wet_logger_daily.R` (157 pass) and `test-temp_loggers_ubr.R` (194 pass): 0 failed, 0 error.
- Round 1's fix 1: the refused-reading run cut and `ubr_pin()`'s `inside` check hold on the real data (the pin completes; per-site check passes for all 18).
- Round 1's fix 2 (C locale for `%p`): correct. Raw stamps probed for a 4-digit-year AM/PM form, the one shape the format list would misread by strptime's trailing-character rule (`%Y-%m-%d %H:%M` reading `... 1:30:00 PM` as 01:30): none in the 95 exports; the seven mixed-format 2019-20 exports carry `MM/DD/YY HH:MM:SS AM` and swapped-day `YYYY-DD-MM H:MM` rows, all parsed.
- `ubr_neighbour_clock()`'s `all.equal()` test of "same instants" (relative tolerance, so local and a fixed offset differing on under ~0.6 % of stamps would count as one): checked on every export rule 4 judged; identical() and all.equal() agree on all of them, so the shipped table is unaffected.
- Figures: report vs research vs NEWS vs CLAUDE.md. 744,065 / 739,419 / 4,646; 310 runs (254 / 18 / 38); 31,176 / 30,697 days, 432 hours, 47 deployment; 34 seasons at 11 sites, 19 at 10; 18 sites; 46 GMT-headed exports spanning a change, 38 local (all 15 GMT-08:00 among them), 8 fixed UTC-7, all 2019-20; 95 exports read; the 4,447 + 128 + 12 + 59 split of 4,646 (recomputed from `ubr_assign()`: 59 refused readings sit at a skipped or repeated local hour) — all match.

## Findings

- **[severity: fragile]** CLAUDE.md:62 — The paragraph now lists two series under "A series is a published package pinned at one version", but still says the manifest and registry are "both written by `data-raw/temp_loggers_nhg.R`". For `ubr` they are written by `data-raw/temp_loggers_ubr.R` (which the same paragraph names later). A reader re-pinning the Upper Bulkley series from this sentence runs the wrong script.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** NEWS.md:3 — "the 4,646 of 744,065 readings whose clock could not be settled are left out". Recomputed from `ubr_assign()` on the cache, 59 of the 4,646 belong to an export whose clock *was* settled as Pacific local time; they are left out because their stamp falls in the skipped or repeated hour, which `research/station_water_temperature.md` states correctly ("and 59 at a local export's skipped or repeated hour"). The NEWS sentence attributes all 4,646 to unsettled clocks.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement's count checked against its population)

- **[severity: fragile]** research/station_water_temperature.md, "The Upper Bulkley loggers", the three-clock bullet list — It reads as a complete account of which exports sit on which clock, but the settled clocks are 58 local, 14 at UTC-7 and 21 at UTC-8 (plus 2 left open). The UTC-7 bullet names only "the other 8, the 2019-20 season's exports", and the UTC-8 bullet names only Water Survey and `(PST)` exports. Outside those lists: 5 GMT-07:00 exports spanning no change (summer only, so -7 equals local time; harmless), 2 McQuarrie above North Road 2020-21 exports (no stated zone) put on UTC-8 by rule 4, and `bulkley-river-below-mcquarrie_2022-24.xlsx`. That last one has a `(PST/PDT)` header on a side sheet, spans the 2022 autumn change with one stamp an hour (no repeat), and rule 4 put it on UTC-7 from 28 equal of 49 overlapping readings (UTC-8: 2). Its clock-table run (2022-06-03 to 2024-10-24) holds the November 2022 to March 2023 readings at UTC-7. The rule is the registered decision and the code applies it as written, so this is not a code defect. But the research file's account of the clocks omits the one export whose stated zone and settled clock disagree across a winter, and its "Unresolved" list names only Maxan Creek.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a member list read as exhaustive, checked per member)

No code defects found: the reader, the clock table, Pacific time, the per-site readings, the report's series-aware branches and both round-1 fixes hold under the probes above.
