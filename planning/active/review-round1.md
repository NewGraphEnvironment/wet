## Checklist read

- `code-check-python.md`: skipped (no Python in the diff).
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, plus "Test the cold/create path of idempotent code", "A preview flag is only safe if it previews", "Documentation Staleness", "An ordered dispatch" and "An assertion that matches an interpolated value". 19 of 39 H3 read, 20 not.
- `code-check-r.md`: "A replacement function on an `xml_missing` node", "`download.file(quiet = TRUE)`", "`on.exit()` at a script's top level", "A `data-raw/` script must load the source tree", "Regenerated binaries churn git", "Tests that silently do not run", "testthat counts an uncaught error", "A database driver's value", "`identical()` on two reader results", "`tryCatch(warning =)`", "`match()` treats NA", "`as.integer(\"NaN\")`", "`[[` on a named ATOMIC vector", "Postgres row order", "Rscript reads a script", "A range total", "A `pkg::` call in a test", "A `function(...)` mock", "A fetcher's test helper", "`tryCatch()` nests", "`c(name = x)`", "`read.delim()` quotes", "`curl`'s `timeout`", "Inside a dplyr verb". 24 of 136 read, 112 not.
- `code-check-shell.md`: "`timeout` is GNU coreutils", "A verification command can be shadowed". 2 of 77 read, 75 not.
- `code-check-spatial.md`: "`sources()` on a derived raster", "A raster's drawn footprint", "gdalcubes NetCDF variable order", "A GDAL failure partway through `st_read()`", "gdalwarp writes INTO", "GDAL caches a failed `/vsicurl/`", "THREDDS NCSS", "Test HTTP range support", "A label slice", "`align()` defaults". 10 of 101 read, 91 not.

index, diff and changed files read from file

## Guards where presence stands for content

| guard | what it checks | what the guarded code reads | not covered | state of the current cache |
|---|---|---|---|---|
| Listing cache (`<subid>.json.gz`; `n_listing_missing()`) | the file exists (columns are checked when stored) | every row: model, scenario, times, day count | the HTTP status behind it (a 404 is stored as `[]`, finding 2); who fetched it and when (finding 4) | 818 read: none empty, every streamflow row passes the day test, no duplicate outlet/model/scenario; no 404 in any of the three request logs |
| Gridded file (name carries run, variable, time, y, x; `gridded_cached()`) | the file exists under that name | days, calendar, values | days are checked only at download (since #169), so an older file is taken on its name; values are checked only for PNWNAmet, by the four-site parity (annual flow, two decimals) | all 886 Fraser-box files have the time axis their names give; the 24 CMIP5 1981 subsets are distinct |
| `fetch_guard()` (log times against the registration) | the earliest time in `logs/169/` | the same log | a missing or empty log passes while files stay cached; requests logged elsewhere (the grid probe, seeded listings); a request whose process died before logging it | the grid probe's three requests are after the registration |
| Pilot bulk cache (`dir.exists()` per run) | the run's directory exists | kept NetCDF ids and `.missing` markers | a data root with no pilot cache (finding 3) | present; all 74 missing markers match one outlet each |
| Glacier cache (exactly one `glacier_ws_<hash>.rds`) | one file of that name | glacier share per watershed | not tied to the database it was built from | decides nothing (reported only) |

`rule_registration()` compares the rule block only, by design.

The code that changed since the running fetch's commit (d91df09d), in `scenario_basis*.R`, the shared reader, `R/` and `tests/`, is line wrapping only, so the report at HEAD reads what the run is writing. I found nothing that would make the run's cache incomplete or unusable. `test-scenario_basis_lib.R`, run with the PCIC base set to a refusing address: 78 passed, 0 failed, 0 errors, 0 skipped.

## Findings

- **[severity: bug]** `scripts/scenario_basis.R:420-422` (cause at `scripts/scenario_basis_lib.R:86-95` and `R/wet_pcic_fetch.R:45-49`): the report's "requests logged: N, X MiB, Y minutes" line counts the paced wait as request time for gridded rows but not for listing rows. `paced_http_disk()` waits `pcic_pause` inside `wet_http_disk`, and `wet_pcic_fetch()` takes `t0` before calling it, so each gridded `secs` includes about 10 s of idle. Listings wait before their clock starts. Measured on the request log: 720 gridded rows average 12.55 logged seconds against 12.66 s end to end (about 0.1 s unaccounted), listing rows 0.15 logged against 10.27 s end to end. The tracked report would state about 150 gridded minutes where about 30 were spent on requests, and add them to listing minutes that mean something else. The rows already written cannot be corrected, so the fix is in the report line (drop the minutes, or say what each kind counts). The cache is not affected.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `scripts/scenario_basis_lib.R:135-153`, `scripts/scenario_basis.R:346` and `:387` (affects the running fetch: its cache is where this would show): a listing answered 404 is stored as `[]`, and the report cannot tell it from an outlet with no series. It counts in A for all 18 runs, and if the outlet's flag is NULL every run reads "lacks series the crosswalk places". The report neither counts 404 rows in the log nor names empty listings. The only guard is the stop at three 404s in a row, which is counted within one process: one or two isolated 404s never stop it, a restart resets the count, and after the stop a rerun takes the `[]` files as cached unless someone removes them. Today the cache holds no empty listing and the logs no 404, and `task_plan.md` has a manual check at resume. A report that printed the number of 404s in the log and of empty listings would make the check part of the output.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `scripts/scenario_basis_lib.R:209` and `:266`: the registered rule sets the listings against the pilot's bulk cache, but a run whose directory is missing is skipped and its verdict is unchanged. On a data root without `channel_scale/raw/services/` (another machine, a moved `WET_DATA_ROOT`) all 18 runs print "no bulk cache for this run" and can still read "runs as the job stands". `listing_seed()` also does nothing there. The pilot fetched only some runs, so a blanket stop would be wrong; stopping when the pilot's cache root itself is absent, or checking that the runs the pilot report names are present, would close it.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `scripts/scenario_basis.R:420-432`: the report's provenance ("first fetch", "requests logged") is read from `logs/169/` alone. About 320 of rule 4's 48,716 listings are seeded from the pilot's cache (fetched 2026-11-23, before the registration) or were already cached by the temperature comparison, and the report does not say so or give their dates. A listing holds no flow value, so the registration's purpose stands, but the report reads as though every input was fetched by the logged requests, and rule 4 compares hydromosaic as of two different dates.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: security]** `planning/active/task_plan.md:16,50,65,75,82` and `planning/active/progress.md:13,17`: tracked text in a public repo carries, in `task_plan.md`, the name of another repository of ours, paths to its internal tool scripts and a local configuration directory, and in `progress.md` the local checkout path. No host name or credential is among them. `progress.md` also names internal session commands (for example lines 14, 27, 54, 59). The project instructions keep these out of public text, and these files become the archive at merge. Reword them by what they do before the archive commit.
  - **Rule:** none
