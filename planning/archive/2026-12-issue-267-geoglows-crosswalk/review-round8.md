# Code-check round 8: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "One fact derived twice" were read closely. No heading under "Rules that stand alone" applies to this diff, so none was read.
- code-check-r.md, by heading (7 read): "`readBin(size = 4)` returns NA for exactly 2^31…"; "Numeric routines that err at their edge, and `round()`"; "`identical(-0, 0)` is TRUE in R…"; "A database driver's value is not a base R type…"; "`sort()` and `order()` collate by `LC_COLLATE`…"; "`match()` treats NA as a matchable VALUE…"; "arrow in R: …" (heading only matched; section not applicable). About 120 others not read: none names a tool, shape or pattern the diff uses.
- code-check-spatial.md, by heading (6 read): "`sf::st_make_valid()` rewrites geometry that was already valid"; "A point on a polygon edge can test outside on arm64 and inside on amd64"; "Test HTTP range support by a 206, not by `Accept-Ranges`"; "A shift measured on one grid is wrong when applied on another"; "`terra::project()` given only a CRS lets GDAL and PROJ choose…"; "sf and terra can link different GDALs…". The others were not read.
- code-check-shell.md, by heading (1 read): "`aws s3 cp` cannot tell a missing key from a missing bucket". The others were not read.
- Probes ran read-only in a scratch directory, sourcing the rule file into `new.env(parent = baseenv())`. One toy Zarr store was built there (no bucket was read). No file in the repository was edited except this one.
  - `NOT_CRAN=true` test_file: 18 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are a byte prefix of the file at a5e867c (cmp).
  - Round 7's fill fix is caught by the tests: b94d5626's `rp_geo_fill()` returns `0`, `-Inf`, `-Inf` for -1e-50, -1e39 and -3.40282357e+38, and the new expectations require an error.

## Round 7's fixes, reviewed

- **Q float32 via `rp_geo_dtype`, both stores (lines 211-214, 316-317, 363).** This closes round 7's finding 1. Once the dtype is pinned, the float32-rounded fill is the stored sentinel. It leaves open how a decoded float32 value reaches `rp_geo_missing()` (finding 2).
- **`rp_geo_fill()` rounds, then tests (lines 404-421).** Closed. -0, -Inf, denormals and -FLT_MAX behave as the comment says. Idempotence holds for every finite negative float32 and for NaN, and the tests fail on the old order.
- **Whole-chunk fetches, decoded from those copies (lines 230-233, 317-318).** The fetch side is closed. The decode side rests on an assumption the clause does not check (finding 1).
- **Q's dimensions and pairing by index (lines 212-218).** Closed for time. The river_id axis did not get the same clause (finding 4).
- **Unit polygons as read, distance by `sf::st_is_within_distance()` (lines 254-257).** Closed as a registration. What GEOS does with an invalid polygon is now the library's, not the script's; that is recorded in the walk, not as a finding.

## Findings

- **[severity: fragile; toward pass; conditional on a null fill_value]** scripts/runoff_products_rule.R:230-233 and 316-318. "Q is decoded from those fetched copies" is checked only where the chunks are fetched, not where they are decoded.
  - The 200 guard covers the chunks the script's own index arithmetic chose to fetch. The decoder computes its chunks from `.zarray`.
  - If the two disagree, the decoder reads a chunk the mirror does not hold. An off-by-one (1-based `match()` index against 0-based chunk keys) or a hard-coded chunk length is enough.
  - Under a null fill, that absent chunk decodes to a value the reader supplies, which is the defect round 6 found, moved from the bucket to the local mirror.
  - The crosswalk script (untracked, out of scope here) already decodes through `gdalmdimtranslate` over a local mirror, so the scoring script is likely to do the same.
  - Measured on GDAL 3.13.0 with a toy store (dtype `<f4`, fill_value null, one of two chunks present): `gdalmdimtranslate` to netCDF, then `ncdf4::ncvar_get()`, returns 0 for every cell of the absent chunk. It raises no error and writes no `_FillValue`.
  - A matched reach in such a chunk is scored as a flow of 0: depth 0, error -100 %, nothing stops. The plumbing check reads 5 reaches and does not cover the others.
  - Fix, one clause, either of:
    - "a null fill_value stops the run": any absent chunk then decodes as missing, and `rp_geo_mean()` stops;
    - "the decoder reads only objects whose keys are in the fetched set (each fetched chunk decoded on its own, or a decode that refuses an absent chunk)".
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits")

- **[severity: fragile; toward pass; conditional]** scripts/runoff_products_rule.R:233-236 and 425-431 (`rp_geo_missing()`). The fill is rounded to float32, but nothing registers that Q's values reach `q == fill` as exact float32-to-double conversions. A sentinel other than the declared fill is scored as a flow.
  - Measured: `f <- rp_geo_fill(-9999.9)`. A sentinel that reaches R as float32's shortest decimal text ("-9999.9", as numpy prints it, read back with `as.numeric()`) gives `rp_geo_missing(c(1, -9999.9), f)` = `FALSE FALSE`. With that sentinel at 1990, `rp_geo_mean()` returns 1595.837 instead of stopping.
  - Its sibling: a negative value that is not the declared fill passes too. Examples are a `missing_value` the store declares beside a NaN fill, or a second sentinel. Measured: `rp_geo_mean()` with -9999 at 1990 and fill NaN returns 1595.867. `rp_depth_mm()` and `rp_error()` then accept a negative mean.
  - The rule already reasons that a fill must be negative so that it cannot be a flow. It does not say the converse: a negative decoded value is not a flow.
  - Conditional on a fill that float32 cannot represent exactly, or an undeclared sentinel. -9999 and NaN, the likely fills, are exact.
  - Fix: in `rp_geo_missing()`, round `q` to float32 before comparing (`readBin(writeBin(q, raw(), size = 4), "double", size = 4)`), so the test no longer depends on how the value got there. And add "a present value below 0 stops the run".
  - **Rule:** code-check.md "A guard that fails toward pass" ("What the guard reads": ask what the producer writes for missing) ; code-check.md "One fact derived twice"

- **[severity: fragile; toward pass for scaling, toward stop for masks; conditional on the store's attributes]** scripts/runoff_products_rule.R:211-236. Q's `.zattrs` are registered only for `_ARRAY_DIMENSIONS`. A decoder that applies CF attributes and one that does not give different values from the same chunks.
  - Measured with the toy store, Q's `.zattrs` given `"scale_factor": 10` and `"missing_value": 2`: through `gdalmdimtranslate` and `ncdf4::ncvar_get()`, the cells read `10, NA, 30`. A plain Zarr decode (zarr-python without CF decoding, or blosc and `readBin`) gives `1, 2, 3`.
  - So the scored value depends on which decoder the script picks. Under GDAL's route, "missing" also stops being the rule's definition (fill_value only), because `missing_value` masks too.
  - Seen before registration: yearly Q has no attributes, and daily Q has `long_name`, `aggregation_method` and `units`. Open only if a rewrite of a store adds CF attributes, the same kind of event round 7's dtype fix guarded against.
  - Fix: "the run stops unless each store's Q `.zattrs` hold only `_ARRAY_DIMENSIONS`, `long_name`, `units` and `aggregation_method`". Or name the keys that stop it: `scale_factor`, `add_offset`, `missing_value`, `_FillValue`, `valid_min`, `valid_max`, `valid_range`, `_Unsigned`.
  - **Rule:** code-check.md "A guard that fails toward pass" ("What the guard reads") ; code-check.md "Verification that reads its own output" ("a reader resolves, defaults or canonicalizes on the way in")

- **[severity: fragile, low; toward stop through the plumbing check]** scripts/runoff_products_rule.R:221-223 and 318-319. Round 7 registered pairing by index for the time axis ("paired with time's stamp at index t … never re-sorted") and not for river_id, which has only "Reaches are found by the store's own river_id coordinate".
  - "The same river_id coordinate as the yearly store's" (daily store) does not say whether it means the same sequence or the same set.
  - Suppose a script re-sorts or de-duplicates the coordinate through something that orders it (`table()` names, a sorted unique) without reordering Q's columns. In one store, the scored values belong to other reaches, and the area still comes from the model table by LINKNO.
  - If the daily store is mis-paired the same way, the plumbing check agrees with the wrong reach (toward pass). If it is not, the check almost surely stops the run.
  - It is a no-op if the store's ids are already ascending, which nobody has read.
  - Fix: one clause, "the value at index i along Q's river_id dimension is paired with river_id[i], read as its own array, never re-sorted; the daily store's river_id is identical to the yearly store's, element by element".
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (round 7's fix added the behaviour to one axis of the pair)

- **[severity: fragile, low; toward stop]** scripts/runoff_products_rule.R:211-218. Of the `.zarray` fields a decode reads, the rule pins `dtype`, `shape` and `fill_value`. It does not pin `order` (C or F), `chunks`, `filters`, `compressor` or `dimension_separator`, and the chunk keys and the in-chunk layout follow from those.
  - A standard decoder honours all of them. A hand decode from the fetched copies (blosc, then `readBin`) that assumes C order and 5000-wide chunks scrambles values across reaches and years if either differs. The plumbing check would then stop the run almost surely.
  - Fix: "`order` is "C" and `filters` is null in both stores, else the run stops". Or name the decoder.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ("a fact about a third party's behaviour — read it from the artifact")

- **[severity: fragile, low; no wrong pick, an unrecorded input]** scripts/runoff_products_rule.R:207-236 and 241-275. Nothing registers that the objects read are one version of the bucket.
  - The crosswalk (river_id, model table, hydrography) and the scoring run (Q, time, river_id again, the daily store) read at different times. The `.zarray` is read before its chunks.
  - A regeneration that keeps the shape and the stamps passes every guard and changes the values scored. The report then cannot say which version it scored.
  - The crosswalk script already hashes the river_id chunks it mirrored. The rule asks for no such record.
  - Fix: "the report prints the md5 or ETag of every object read, and the run stops if one object read twice (river_id by the crosswalk and the scoring) differs".
  - **Rule:** code-check.md "A guard that fails toward pass" ("Provenance, and repair": capture the stamp at the start)

- **[severity: fragile, negligible; either direction at a float edge]** scripts/runoff_products_rule.R:265-267 and 389. "Lines … that pass within rp_xwalk_radius_m" names no distance function for lines, though the units clause names `sf::st_is_within_distance()`.
  - A script may take the candidate set from one computation and `dist_m` from another. The crosswalk does: `st_is_within_distance()` for the set, `st_distance()` for `dist_m`.
  - The two can disagree only within rounding of exactly 1,000 m, and `rp_xwalk_pick()` re-applies `dist_m <= radius` anyway. Recorded for completeness.
  - Fix, if the text is touched: "one distance, `sf::st_distance()` on the projected geometries, defines both".
  - **Rule:** code-check.md "One fact derived twice"

## The walk: from each number back to the bytes

Key: R = registered (line), F = finding above, — = nothing to register. "Open" means an assumption is not registered.

### Path A: a reach's 1981-2010 depth (`rp_depth_mm(rp_geo_mean(q, year, fill), DSContArea)`)

| # | Step | Registered by | Assumption the clause makes about a neighbour | Registered? |
|---|---|---|---|---|
| A1 | which bucket objects: one version | — | `.zarray`/river_id/chunks/model table read at different times are one version | **Open, F6** |
| A2 | `.zarray` dtype, shape, fill | R 211-228, 363 | — | yes |
| A3 | `.zarray` order, chunks, filters, compressor, separator | — | the decoder honours them | **Open, F5** |
| A4 | `.zattrs` dims | R 212-213 | — | yes |
| A5 | `.zattrs` CF attributes | — | none present, or the decoder ignores them | **Open, F3** |
| A6 | fill parse and round | R 223-230, `rp_geo_fill()` | dtype float32 (now R) | yes |
| A7 | chunk fetch, whole, 200 | R 230-233 | the fetch list equals the chunks the decoder reads | **Open, F1** |
| A8 | decode from the fetched copies | R 233 | an absent chunk is never read (null fill) | **Open, F1** |
| A9 | decoded float32 to R double | — | exact conversion, no text round trip | **Open, F2** |
| A10 | river_id index pairing | R 221-223 ("found by") | index i pairs with river_id[i], not re-sorted | **Open, F4** |
| A11 | time index pairing | R 216-218 | — | yes |
| A12 | stamp decode, UTC, calendar | R 215-221 | — | yes |
| A13 | year = stamp's calendar year (start of year) | R 218-219 | 1940-2024 stamps on data from 1940 pin the start-of-year label | yes, by the stamp range |
| A14 | missing test | `rp_geo_missing()` | the only sentinel is the fill | **Open, F2** |
| A15 | 30-year mean | `rp_geo_mean()` | — | yes |
| A16 | DSContArea by LINKNO, m² | R 268-275 | LINKNO and river_id share an id space; m² inferred | yes (stated as inferred) |
| A17 | depth | `rp_depth_mm()` | — | yes |
| A18 | consumer environment | R 324-328 | — | yes |

### Path B: the own-years error (deciding nothing)

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| B1 | complete years behind `cal$obs` | R 305-306 | recomputed by the stated rule | yes |
| B2 | yearly values over those years | A1-A14 | every 1981-2010 value present (`rp_geo_mean()` passed) | yes |
| B3 | depth, `rp_error()` | R 307-309 | — | yes |

The open rows of path A carry over. Nothing new.

### Path C: the plumbing check (y against d)

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| C1 | reaches checked | `rp_geo_plumbing_pick()`, area = DSContArea (line 362) | — | yes |
| C2 | y | A1-A15 | — | as in path A |
| C3 | daily dtype, shape, dims, chunks, pairing | R 316-322 | the same as A3, A5, A7-A10 | **Open, F1, F3, F4, F5** |
| C4 | daily stamps | R 320-321 | a stamp is the start of its day (a shift of one day moves d far under 0.5 %) | — (negligible) |
| C5 | daily river_id "the same" | R 318-319 | sequence, not set | **Open, F4** |
| C6 | d | `rp_geo_daily_mean()` | — | yes |
| C7 | bound and d ≤ 0 | R 310-322 | — | yes |

### Path D: each gauge's pick (river_id, ratio, distance)

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| D1 | gauge location | R 242-244 | — | yes |
| D2 | projection | R 245-251, constants | — | yes |
| D3 | lines' CRS, layer count | R 245-246, 263-264 | — | yes |
| D4 | densify before projecting | — | vertices only, no `st_segmentize()` | not stated. Below 1 m on dense TDX lines; for units, the 10 km margin absorbs it. Not a finding |
| D5 | candidate distance | R 265-267, `rp_xwalk_pick()` | the set and `dist_m` from one distance | **Open, F7** (negligible) |
| D6 | LINKNO is one feature, in the table and the store | R 271-275 | — | yes |
| D7 | DSContArea | A16 | — | yes |
| D8 | eligible, pick, ties | `rp_xwalk_eligible()`, `rp_xwalk_pick()` | numeric id, radix | yes |
| D9 | "no eligible reach" report | R 281-283, `rp_xwalk_pick()` | — | yes |

### Path E: eligibility

Steps D6-D8. Nothing open. `rp_xwalk_eligible()` refuses a non-finite or non-positive DSContArea, toward stop.

### Path F: the unit set

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| F1 | boundaries file: CRS, layer, key, repeats | R 252-264 | — | yes |
| F2 | polygons projected by vertex | R 253 ("projected as the lines are") | — | yes |
| F3 | distance, no repair | R 254-257 | GEOS's answer on an invalid polygon (library behaviour, not a script's choice) | registered as read |
| F4 | streams file present | R 262-263 | — | yes |

**Summary:** the walk found seven open assumptions.

- Three can move a scored value toward pass: F1 (null fill and a sparse mirror), F2 (the value's path to the fill test, and negative values) and F3 (CF attributes). Each is conditional on a store property not yet read.
- F4 and F5 fail toward stop, except where both stores are mis-decoded the same way.
- F6 is provenance. F7 is negligible.
- Nothing is open in paths B, E and F beyond what path A carries.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Finding 1 is inside round 7's fix (the whole-chunk clause held at the fetch, not the decode); the rest are places round 7's mechanism reaches that no row named. No BC reach and no GEOGLOWS discharge had been read, so each fix re-registers Amendment 1.

- F1, a null fill lets the decoder fill a chunk it lacks (GDAL gives 0): fixed, a null fill stops the run (`rp_geo_fill(NULL)` errors), in both stores; with a NaN or negative fill an absent chunk decodes as missing and stops `rp_geo_mean()`.
- F2, how a value reaches `q == fill`: fixed, `rp_geo_missing()` rounds `q` to float32 before comparing (a -9999.9 sentinel as a double is missing; tested), and `rp_geo_mean()` and `rp_geo_daily_mean()` stop on any negative value, so a sentinel no fill names is never scored (tested).
- F3, Q's attributes: fixed, `rp_geo_zattrs()` allows only `rp_geo_q_attrs` (`_ARRAY_DIMENSIONS`, `long_name`, `standard_name`, `units`, `aggregation_method`), units `m3 s-1` where given, dimensions `["time", "river_id"]`; `scale_factor` and `missing_value` stop (tested).
- F4, river_id pairing: registered, values at index j along river_id pair with river_id[j], never re-sorted; the daily store's river_id is the yearly store's, same values and order.
- F5, decode fields of `.zarray`: fixed, `rp_geo_zarray()` holds zarr_format 2, shape, float32, order C, no filters, compressor null or blosc, separator `.` or `/`, and returns the fill (each tested).
- F6, one version of the bucket: registered, every object read named with its md5 (a store's chunks by count and a digest of key and md5 lines); the scoring run takes river_id and DSContArea from the crosswalk table held to its text md5, and stops unless the `.zmetadata` and river_id chunks it reads have the crosswalk report's md5s.
- F7, the distance: registered, `sf::st_distance()` between projected point and line, at most the radius; a script may narrow only by a test keeping every line within the radius.

Each new guard was removed in turn (null fill, float32 rounding of q, the negative stop, the attribute list, order C) and the tests failed each time; restored, 19 blocks pass; lines 1-186 remain a5e867c's bytes.

Enumeration rows added: 33 (`.zarray` decode fields), 34 (`.zattrs` attributes), 35 (river_id pairing, both stores), 36 (bucket version: md5s, crosswalk to scoring), 37 (candidate distance function); row 2 now: no null fill; row 4: negative values stop.
