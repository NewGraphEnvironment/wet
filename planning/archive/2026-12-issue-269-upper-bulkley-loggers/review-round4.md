## Checklist read

- code-check-python.md: read in full (nothing in this diff is Python).
- code-check.md: every H3 under `## Mechanisms` (a guard that fails toward pass; a fixture that cannot reach the failure mode; a proxy is not the property; verification that reads its own output; a guard's scope, escape hatches, and remedies; a fix lands in one of two callers that share a harness; restore the bug and prove the guard fires; a shared working tree; a wrapper's exit is not the work; zero-length, empty, and unset; the probe is broken before the world is; written data outlives the fix; serialization loses meaning silently; one fact derived twice).
- code-check-r.md, by heading: as.POSIXct on character infers ONE format; as.POSIXct on a Date; `match()` treats NA as a matchable VALUE; `nzchar(NA)` is TRUE; `paste()` with a zero-length argument; `sort()` and `order()` collate by `LC_COLLATE`; `on.exit()` at a script's top level; a `data-raw/` script must load the source tree; `ifelse()` with an all-NA test; `[[` on a named ATOMIC vector; `tryCatch()` nests its handlers; `tryCatch(warning = )`; `system2(stdout = TRUE)`; `tolerance` in testthat is RELATIVE; Rscript reads a script as it runs; `sub()` takes one replacement; `read.delim()` quotes by default; `testthat::test_file()` and `NOT_CRAN`.
- code-check-shell.md and code-check-spatial.md: headings scanned; none applies to this diff's code (no shell, no spatial reads beyond the albers helper the pin sources).
- index, diff and changed files read from file.

## Probes (in a detached worktree of 92a8f30e, removed after)

- `wet_logger_site_readings("ubr", <all 18 sites>)` with the clock: no stop from round 3's new duplicate check, though the aggregated file holds 145,653 NA-valued readings the pin's twin check does not see (they are put in UTC too); 739,415 valued readings in UTC, as the report says.
- `Rscript scripts/temp_loggers.R ubr` at HEAD rewrites `data/checks/temp_loggers_ubr_20261204.txt` byte for byte (cmp identical), so the round-3 changes to R/ and the report agree.
- `test-wet_logger_daily.R` (158 pass) and `test-temp_loggers_ubr.R` (194 pass) under `NOT_CRAN=true`, no fail, error or skip.
- Every figure in research's "The Upper Bulkley loggers" checked against the report, the pin's log (`ubr_pin_7.log`) or the cache: 744,065 / 739,415 / 4,650 left out, split 4,447 (below McQuarrie, 2021-04-20 to 2021-10-30) + 128 (Maxan, May to October 2021) + 12 (Buck above Bridge 1) + 59 at a skipped or repeated hour + 4 twins (Houston 2, below Bessemer 2), by classifying every left-out reading; 309 runs = 254 local + 17 at -7 + 38 at -8; 95 raw exports read (96 members, Book1.csv refused); 14 files at -7 = 8 + 5 + 1; below McQuarrie 2022-24 at -7 by 28 of 49 against 2; 432 hours days (337 at the side channel), 47 deployment; 34 seasons at 11 sites, 19 at 10; 17 placed; half-hour stamps only at ubr-below-bulkley-lk in 2018-2020; the side channel's 12 h step; first and last stamps 2016-07-21 and 2025-12-31 as written. NEWS's 4,650 of 744,065 and 18 sites match.
- The data-raw section's claim that `wet:::` after `load_all()` reaches the installed namespace does not hold here: after `devtools::load_all()`, `wet:::wet_logger_id` is the source tree's (the installed wet has no such function), so the pin's `wet:::` calls read the branch's code.

## Clean
No issues found.
