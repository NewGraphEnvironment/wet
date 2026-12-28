## Checklist read

- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", without table rows; also "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" (the opening part). 21 headings not read in full, taken from the index.
- `code-check-r.md`: 29 sections, long ones without their evidence blocks and cut at about 2,600 characters: read-back shape; tests that silently do not run; `on.exit()` at top level; `$` partial matching; database driver values; `::text` in SQL; `paste()` zero length; `identical()` on reader results; `sort()` and `order()` collation; global options; durable names by hash; `vapply()` dimnames; `match()` and NA; `expect_false(identical())`; `tolerance`; `data.frame()` recycling; long non-ASCII text; `tempfile()`; Postgres row order; Rscript reads as it runs; difference of running totals; fetcher's test helper; `system2()`; `clusterApply()`; `c(name = x)`; `read.delim()`; `function(...)` mocks; `ifelse()`; numeric routines and `round()`. 110 not read beyond their heading.
- `code-check-spatial.md`: 11 sections (`extract()` beyond the raster; `sources()`; lat/lon bbox; terra results in memory; GDAL's memory per process; a GDAL failure partway through a read; THREDDS time steps; label slice at a grid edge; `terra::project()` given only a CRS; FWA main flow; FWA lookup area) and "A relation between FWA watershed codes is not a place". 91 not read beyond their heading.
- `code-check-shell.md`: 3 sections (parallel writers; git plumbing; the one-at-a-time lock). 75 not read beyond their heading; the diff holds no shell script.

index, diff and changed files read from file

## What each token covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| `so_files_md5()` | the contents of a run and period's 60 files, md5s sorted | which file is which year or variable (harmless: the depth is a sum over variables and a mean over years) |
| `so_code_md5()` | eight files of `R/`, held by a test to every wet function the accumulation reaches | terra, GDAL and PROJ versions, which project and extract the centroids |
| `so_basin_md5()` | id, both codes, area, lon and lat per polygon, in order; the irregular pairs | `watershed_group_code`, which the accumulation does not read |
| `so_key()`, `so_cache()` | run, period, the three above, `so_version` | the bodies of `so_monthly()` and `so_accumulate()`, and `so_months`: covered only by raising `so_version` by hand (finding 2) |
| `so_hold_files()` | a run's 1981-2010 files against rule 5's report | the 2011-2099 files: nothing outside the build holds them (finding 1) |
| `so_hold_inputs()` | md5s of the tree, the lookup and the ids in the case | `own_line` off the case (it feeds the "off line" count only); the polygons' geometry and codes (printed as an md5, held to no reference; the parity at four sites and the segment count bear on them) |
| `so_hold_bundle()` | the bundle's whole file | nothing |
| the commit line | a clean `R/`, `scripts/`, `inst/vignette-data/` | the three reference reports under `data/checks/` (finding 4) |

## Findings

- **[severity: fragile]** `scripts/scenario_output_lib.R:87-95`, `scripts/scenario_output.R` (the build) — `so_size_bands()` and `so_size_out()`, written to name a file that is not whole, are called only by their test. The script never calls them, so a short later-period file is accumulated with no message. For 2011-2099 there is no reference md5, and the reader's checks are the HTTP status, the NetCDF signature and the time axis. None of the three sees missing data. Reproduced offline on a made-up one-year classic NetCDF cut to a quarter of its bytes: `wet_is_netcdf()` is TRUE, all 365 days read back as the ones asked for, and `wet_runoff_monthly()` gives the right January to March, 0.03 mm for April and exactly 0 (not NA) from May to December. That would read as a large drop in flow. The coverage mask does not move, so the one-mask check in the report passes too. Not checked: whether PCIC's files are laid out this way, or whether curl would always refuse a transfer that ends early. The plan makes the size check a step by hand in Phase 3, so the report cannot show it was made. Taking the bands from the 720 files of 1981-2010 and stopping on `so_size_out()` for every later file before it is accumulated closes it.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `scripts/scenario_output.R:145` and `:174`, `scripts/scenario_output_lib.R:156` and `:177` — the identity and the pairwise join are run on a fresh accumulation of PNWNAmet that `one_check()` makes for itself, not on the cached one the build reads, and the two are never compared. The cache key does not move when `so_accumulate()` or `so_monthly()` changes and `so_version` is not raised. Reproduced in a copy: a line added to `so_accumulate()` multiplying June by 1.5 leaves `so_key()` identical. After such an edit the build reads every old accumulation from the cache, both checks pass on the new code, and the report prints "within 1e-09" over 644,710 polygons for numbers it did not use. Only the annual parity at four sites reads the cached values. The same holds after a terra, GDAL or PROJ upgrade. `one_check()` already holds the fresh accumulation, so comparing it with PNWNAmet's cached one (`identical()`, or within `tol`) makes the checks speak for the cache.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `scripts/scenario_output.R:275`, `:318`, `:326`, `:331`, `:335`, `:343` — the report is wrong when only some later periods are cached, which the fetch order (2099, then year by year) produces for hours. Reproduced by running the script's own change and report code on made-up flows with 1981-2010 and 2011-2040 built: the 2011-2040 rows are printed, and the last line still says "the later periods are not built". The change tables also drop the periods that are missing with no line, because "not built" is printed only when every one is missing. The "Runs and periods" table does say which are missing. Printing the "not built" line per pathway and period, and naming the missing ones in the closing line, fixes both. The full and the baseline-only reports are right.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `scripts/scenario_output.R:36` — the clean-tree check covers `R`, `scripts` and `inst/vignette-data`, but the build's outside references are the working copies of three reports under `data/checks/` (`scenario_basis`, `channel_scale_pilot`, `segment_output`). An uncommitted edit to one changes what every `so_hold_*()` check and the parity compare with, and the gauges' glacier column, while the report names a commit that does not hold it. The stated purpose of the check is that "the recorded commit can rebuild the report". Checking those three files by name avoids tripping on this script's own report.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: security]** `planning/active/findings.md:36` — a private fact by kind: a machine's disk figure, in a file committed to a public repo.
  - **Rule:** none

## Checked and found right

- The statistics: `so_change()`, `so_ensemble()` (row sort, NA last, odd and even counts), `agree()` with NA, `change_of()`'s shapes at 73 gauges and over the segments. The change and report code ran on made-up flows for a partly built set, and the ensemble equalled `apply()` with `median` and `min`. `change_of()` would return a vector for a single place; no call has one.
- Units: 365.25 and `wet_month_days()` for the flows, as `scripts/wb_output.R` and `scripts/segment_output.R` convert; 365 days and the total-area mean for the parity only, as rule 5 did.
- The match from polygons to segments, and `sfl_ratio()` and `sfl_flow()` on the 13-column matrix.
- The box, the four sites and the glacier cut are `scripts/scenario_basis.R`'s; the oracle's 4,587 polygons are all of SALR's in the database.
- The fetch: the cache is probed before the paced transport is installed, 2099 is asked for first, and a restart asks only for what is not cached. The build and its workers point PCIC's base at an address that refuses.
- The report's row counts follow from 1,011,999 segments with a value.
- The unit tests for the lib, the worker exports and the publish exclusions: 175 pass, 0 fail, 1 warning about files this branch does not touch.
- Private text: searched for host names, home paths, network names and logins; none found in the changed files. The one private fact found is the disk figure above.
