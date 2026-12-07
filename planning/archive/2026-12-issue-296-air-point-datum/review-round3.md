# Code-check round 3 (#296)

## Checklist read

- code-check-python.md: in full (nothing in this diff is Python).
- code-check-r.md: read "`system2(stdout = TRUE)` warns on a non-zero exit…", "`tolerance` in testthat is RELATIVE…", "Postgres row order is never fixed…", "`identical()` on two reader results tests the reader, not the file", "`sort()` and `order()` collate by `LC_COLLATE`…", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL…", "`expect_false(identical(x, y))` cannot fail…", "`match()` treats NA as a matchable VALUE…", "`data.frame()` recycles a scalar…", "`vapply(..., USE.NAMES = FALSE)`…", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "`tempfile()` lives in the session tempdir…". 13 read, 123 not read.
- code-check-shell.md: none read (the diff has no shell; its one `system2("git", …)` call is covered by the R heading above). 77 not read.
- code-check-spatial.md: read "A shift measured on one grid is wrong when applied on another", "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step…", "sf and terra can link different GDALs…", "`sf::st_as_binary()` returns a LIST of raw vectors…". 4 read, 97 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "Do not edit files a long test run is reading". 15 read, 24 not read.

## What each token covers against what its guarded code reads

`air_code_files`, the upload guard (`git diff --name-only <built_at> HEAD -- air_code_files`):

| what the build reads | in the token? |
|---|---|
| `scripts/air_publish.R`, `scripts/air_publish_lib.R` | yes |
| `scripts/segment_traits_lib.R` (`trait_point_pipeline` for the SQL and the sf check, `trait_point` for the manifest and report) | yes, the new entry; the derivation test's `sourced` regex picks it up from the new `source()` line despite the trailing comment (the test passes in a copy) |
| wet functions the two scripts call, and what those call (`R/wet_air_daily.R`, `R/wet_catalog.R`, `R/wet_db_load.R`) | yes, derived by the test; the diff adds no new wet call |
| `inst/receipt/air_temperature_fwa_v1.yaml` | yes |
| `scripts/temp_baseline_lib.R` (named in segment_traits_lib.R's header) | no, and not needed: only `trait_*` functions call `tb_*` and the build calls none; nothing in segment_traits_lib.R runs at top level except the constants (checked: every top-level assignment is a `trait_*` name, so the source shadows nothing in air_publish.R) |
| installed packages: cd, crate (schemas), arrow, terra, now sf and withr | no: not repo files. sf/PROJ and R's RNG affect only the point check and which 2,000 segments it samples, not the tree's bytes |
| fwapg and its PostGIS/PROJ | no: data, named by `WET_FWAPG_COMMIT`. The pipeline is pure arithmetic (inverse aea, unitconvert), so it carries no grid choice for a PROJ version to change |

`tree parts md5` in the compare script: `wet_catalog_digest()` is the md5 of the manifest's `<key> <md5>` lines for every part, and `wet_catalog_verify()` then holds each `segment_cell` file the compare reads to its manifest md5 and size. So the chain report line -> manifest part list -> file bytes covers every byte the comparison reads. Not covered, and not read by it: the manifest's provenance, receipt and fit fields, and the `cell_daily` files (in the digest but not verified; the compare never opens them). No uncovered input found.

## Mutation table (run in a detached worktree copy, removed afterwards)

| mutation | tests failing |
|---|---|
| `air_check_points`: `sum(d > tol, na.rm = TRUE)` (drop the NA arm) | 1 (red) |
| `air_check_points`: x difference only | 1 (red, through the NA-y case) |
| `air_check_points`: y difference only | 1 (red) |
| `air_check_points`: tolerance 1e-3 | 1 (red) |
| `air_check_points`: `compared = sum(!is.na(i))` | 0 (code is right; `differing` still flags the missing id) |
| `air_publish.R` SQL: `st_transform(` lower case, no pipeline | 0 (finding 3) |
| `air_publish.R` SQL: `ST_Transform (` with a space | 0 (finding 3) |
| `apc_compare`: `same_cell <- both NA \| old == new` | 0 (finding 2) |
| `apc_compare`: per-group `cell_changed` from `moved` | 1 (red) |
| `apc_compare`: per-group `status_changed` from `moved` | 0 (code is right; untested) |
| `apc_compare`: per-group `segments` from `moved` | 0 (code is right; untested) |
| `apc_compare`: `cells_added` and `cells_removed` swapped | 0 (fixture is symmetric, 1 and 1; code is right) |
| `apc_compare`: `north` over all points | 1 (red) |
| `apc_compare`: drop the `old` sort | 0 (equivalent on this fixture: `old` is already sorted) |
| `apc_compare`: drop `anyNA(d)` stop | 0 (unreachable from conformed parts) |

Hand-computed probe of `apc_compare` (four segments: AAAA moved 2e-5 deg at 49.12 N in its cell; BBBB cell 300 -> NA, status own -> no_data, no move; CCCC cell 400 -> 401, status own -> moved, no move): n 4, moved 1/1, largest 2e-5 deg and 1.46 m (2e-5 x 111,320 x cos 49.12 = 1.457 m), cell_id changed 2, cell_status changed 2, cells added 1 ({401}), removed 2 ({300, 400}): all match. The per-group table held only AAAA (finding 1).

`apc_lines` writes the two md5s, counts and fixed text only: no path, time, host or locale-dependent value (`big.mark` explicit, `%g`/`formatC` deterministic).

## Findings

- **[severity: fragile]** scripts/air_point_compare_lib.R:39-46 (the `by_group` table) — The table lists only groups with a point moved (`g <- unique(old$watershed_group_code[moved])`), while `cell_changed` and `status_changed` are counted over every segment. A segment whose cell or status changed with no point moved (which in this comparison would mean something other than the datum step moved between the builds: the cube, the mask day, cd's rule) is counted in the report's totals and appears in no group row, so the report shows `cell_id changed: 2` above a table summing to 0 and never says where the 2 are. Probed: CCCC (cell and status changed, no move) and BBBB (cell to NA, no move) were absent from the table, with totals of 2 and 2. scripts/air_point_compare.R:1-4 says the report gives "segments whose cell or status changed, by watershed group", which the code does not do for this case. Take `g` from `moved | cell_changed | status_changed` (and retitle the table), or add a line counting cell and status changes with no point moved.
  - **Rule:** code-check.md "Verification that reads its own output" (a check's detect step and its explain step must use the same predicate, or the explanation comes back empty for a difference the detector found)

- **[severity: fragile]** tests/testthat/test-air_point_compare_lib.R:54-59 — The one-sided NA case the brief names (cell_id NA in one tree, a value in the other) is tested only for `status_changed`; `cell_changed` is asserted only for NA on both sides. Mutating `same_cell` to `(is.na(old) & is.na(new)) | old == new` leaves the suite green, and on one-sided NA that makes `cell_changed` NA, so the report would print `cell_id changed: NA`. The shipped code is correct (hand-checked: own -> NA counts as changed); the test does not reach the arm the `!is.na(...) & !is.na(...)` guard exists for. Adding `expect_identical(e$apc_compare(old, na)$cell_changed, 1L)` beside the existing `status_changed` line goes red under the mutation.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** tests/testthat/test-air_publish_lib.R:216-221 — The test that the build's SQL pins the datum step refuses only the exact text `ST_Transform(`. PostgreSQL folds unquoted function names, so `st_transform(` and `ST_Transform (` are the same call, and both left the test green when written into `q_point` in a copy (the pipeline symbol stays present through the `sprintf` arguments and the sf check). A string assembled from `paste0()`/`sprintf()` fragments also evades it. The runtime point check backstops it where it matters: on a database that applies the HARN grid, about 2 % of segments shift by up to 2.3e-5 deg, so about 40 of the 2,000 sampled are expected to fail at 1e-7. A case-insensitive pattern allowing whitespace (`grepl("st_transform\\s*\\(", strs, ignore.case = TRUE)`) closes the spellings the parse test can see.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" (ask the parse tree for a symbol rather than the file for text: there is always one more spelling)

## Notes (no finding)

- The point check matches the catchment tree's check (same SQL shape, same `st_line_sample(sample = 0.5)` and `st_transform(pipeline =)`), and the pipeline has no axisswap. The source CRS is east/north, so the spatial rule's authority-order trap (lat/lon or northing-first CRSs) does not apply. `point_x`/`point_y` are stored as float64 (`air_publish_lib.R:56`), so 1e-7 is reachable.
- `format(pt_ids, scientific = FALSE, trim = TRUE)` on the integer ids writes every digit; the ids are unique (sampled without replacement), and a missing or extra row in `geo` is caught (`stopifnot(nrow(mid) == length(sfc))`, and a missing id counts as differing).
- The new scripts are not in `scripts/discharge_publish_own.R`, so the discharge guards will read them as changed code. #270's `segment_traits*.R` set the precedent, and that list's header says an omission only forces a rebuild (fails safe).

index, diff and changed files read from file
