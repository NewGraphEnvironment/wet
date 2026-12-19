## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check-r.md: 48 of 136 headings read in full, those whose index line names what the diff uses (curl status and timeout, `system2()`, `on.exit()`, `identical()`, `sort()`/radix, `match()` and NA, `vapply()`, `paste()` with zero length, `ifelse()`, Date and POSIXct, `$` partial matching, driver values, jsonlite, `tempfile()`, `source()`, testthat counts, skips and installed-package runs, `tolerance`, rounding, among them); 88 not read.
- code-check-shell.md: 9 of 77 read (git diff ranges, mktemp, curl, S3 absence and ETags, shadowed commands, capabilities not versions, fetch status); 68 not read.
- code-check-spatial.md: 15 of 101 read (two GDALs, `gdal_utils()`, chunk status, NetCDF variable order, label slices at an edge, remote reads, FWA codes and areas, among them); 86 not read.
- code-check.md: the prose of all 14 mechanisms, and 9 other headings (files a run reads, cold path, expiring credentials, URL encoding, stale documentation, ordered dispatch, assertions on interpolated values, secrets in files, bucket listing); the other 16 not read.

## Tokens against what they guard

| Token | Computed from | Guarded code reads | Not covered |
|---|---|---|---|
| Rule file at a5e867c (byte prefix) and d8233ea3 (equality) | the whole file's bytes | `rp`, `rp0` | nothing; the 8-digit md5 held to the crosswalk report is a second check on the same bytes |
| Crosswalk table, canonical text md5 (32 digits) | station, area, lon, lat, status, river_id, reach area, ratio, distance, unit | status, river_id, reach area, ratio, distance | `n_cand`, `area_class`, `x`, `y`, which the script does not read |
| Gauges md5 (8 digits), then line-by-line equality with this fit | station, FWA area, HYDAT lon and lat to 17 digits | the pick's inputs on the gauge side | nothing the pick uses; zone and observed flow are not in it and do not enter the pick |
| The md5s the crosswalk report prints for the yearly store | `.zmetadata`, `.zgroup`, `.zattrs`, Q's and river_id's `.zarray` and `.zattrs`, the river_id chunk | Q's shape, chunks, dtype, fill; the reach order | the `time` chunk and time's standalone files (time's stamps are checked by value, its metadata is in `.zmetadata`); Q's chunks; the whole daily store (its river_id is held to the yearly store's by value) |
| Second fetch | yearly `.zmetadata`, river_id of both stores | what pairs a Q chunk with a reach | Q's chunks of both stores, both `time` arrays, the daily `.zmetadata`. The comment at lines 667-668 ("a store rewritten while this run fetched stops here") is true of those three objects only. A daily append does not move the chunk read (time chunk 0 ends 2024-12-31), and a changed daily grid would fail to decompress or meet the plumbing check, so no wrong value follows |
| `score_code_md5`, and the bundle held to the fit by value | the scoring code and decision files | `cv`, `g0`, zones | unchanged by this diff |

## Amendment 1, clause by clause (script line)

- Versions: GEOGLOWS has no first-version verdict, the others given once and said so: 797-798, compared at 765-767.
- Product, uncorrected and inferred: 820-821. Metadata from the fetched `.zmetadata` by `rp_geo_json()`: 569-570. Standalone objects fetched and the same: 575-579.
- Q's and river_id's `.zarray` and `.zattrs`, both stores: 580-584. Shape [85, 6,838,900]: 631 with 581; daily [days, 6,838,900]: 632 with 581, 645.
- Time: length and units 586-590, calendar 591-593, yearly stamps 640-643, daily stamps 644-647. river_id whole numbers and unique 649-650, the daily store's the same in order 651-653.
- Values paired by index: 656, 658-660, 606-615. Fill read by `rp_geo_fill()` through 581 and printed at 788-789.
- Every check that reads no discharge, and every Q chunk with a 200, before any Q decode: 625-672 precede 675; non-200 stops at 140.
- Missing, negative, 30 years present, unweighted mean: 676. Depth over DSContArea: 688.
- Crosswalk: unmatched gauges not scored 253, 703; the second kind reported with ratio and distance 861-864; one reach may serve two gauges 656, 675.
- Scores: fit named by province run and scoring md5 799-800; `err_period = NULL` 755; per zone and province-wide, no minimum province-wide 751-763; balance and routed PCIC beside 892-893; no NSE for GEOGLOWS.
- Reported: unmatched by zone and reason 854-864; area ratio and distance 1018-1021; own complete years per gauge 689-691, 1021, and by zone 754, 961, the years held to the observed runoff 517-526.
- Plumbing: reaches 657, daily mean 679, d of 0 or less 680, bound 682-686, reported 874-877.
- Provenance: every object with its md5, chunks by count and digest 783-790, 825-826; table held 224-250; yearly `.zmetadata` and river_id held 633-638; every object fetched in the run into its own directory 531-541.
- Code: `sys.source()` into a base-parented environment 88-89; no `rp_` function or constant is read from elsewhere.

## Probes

Small, in a scratch directory; no discharge chunk was fetched, opened or decoded.

- `read_q()` on the stores' real metadata, time and river_id with made-up Q chunks in their own grids and codecs (daily 31047 x 50 zstd, yearly 85 x 5000 lz4): the first, a middle and the last reach, 1981-2010, returned the written values exactly in both stores.
- A made-up NaN and a made-up negative in a window both stop `rp_geo_mean()`; a 0 does not.
- The rule's first-version functions and constants are identical under the amended file. `gdalmdimtranslate` on the path is 3.13.0, the GDAL terra links.
- The two `runoff_products` test files pass in a clone: 27 blocks, none failed, errored or skipped.
- findings.md's rehearsal claim holds: 260 gauges' balance errors moved, no other per-gauge column did.

## Clean
No issues found.

index, diff and changed files read from file
