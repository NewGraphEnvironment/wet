# Code-check round 9: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "A fix lands in one of two callers that share a harness" were read closely. No heading under "Rules that stand alone" applies to this diff, so none was read.
- code-check-r.md, by heading (6 read): "`$` on a list partial-matches, so a longer sibling key answers for a missing one" (rp_geo_zarray() and rp_geo_zattrs() read parsed JSON with `$`); "Numeric routines that err at their edge, and `round()`"; "`readBin(size = 4)` returns NA for exactly 2^31…"; "`identical(-0, 0)` is TRUE in R…"; "`match()` treats NA as a matchable VALUE…"; "Tests that silently do not run". About 120 others not read: none names a tool, shape or pattern the diff uses.
- code-check-spatial.md, by heading (2 read): "sf and terra can link different GDALs, so a probe through one says nothing about the other"; "`sf::st_make_valid()` rewrites geometry that was already valid". The others were not read.
- code-check-shell.md: no heading applies (the diff has no shell); none read.
- Probes ran read-only in a scratch directory, sourcing the rule file into `new.env(parent = baseenv())`. Five toy Zarr v2 stores were built there (uncompressed, `<f4`, one of two chunks present) and decoded with GDAL 3.13.0 `gdalmdimtranslate` to netCDF, then `ncdf4::ncvar_get()`, as the crosswalk script decodes river_id. No bucket was read. No file in the repository was edited except this one.
  - `NOT_CRAN=true` test_file: 19 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are a byte prefix of the file at a5e867c (cmp).

## Round 8's fixes, reviewed

- **Null fill refused (`rp_geo_fill(NULL)` errors; prose lines 233-238).** Closed. The fix assumes a decoder supplies the declared fill for a chunk it lacks. Measured on GDAL 3.13.0: fill -9999 gives `NA` through ncdf4 for every cell of the absent chunk, and fill "NaN" gives `NaN`. Both are missing under `rp_geo_missing()`, so `rp_geo_mean()` stops.
- **`rp_geo_missing()` rounds q to float32 (lines 453-463).** Closed. A positive flow cannot round onto a negative fill, so this makes no new false missing. The `!is.na(q32)` term is redundant (an NA q is already `!is.finite`), and harmless.
- **Negative values stop `rp_geo_mean()` and `rp_geo_daily_mean()`.** Closed, and accepted by the owner. The own-years mean (path B) has no function of its own, but its years are a subset of 1981-2010, which `rp_geo_mean()` has already passed. -0 is scored as 0.
- **`rp_geo_zarray()` and `rp_geo_zattrs()`.** The functions do what their comments say. `$` reads parsed JSON, but no `.zarray` key, blosc key or allowed `.zattrs` name is a prefix of another, so partial matching cannot answer for an absent key. A non-numeric shape errors inside `if()` (toward stop). The new assumption is which copy of the metadata the guard reads against which copy the decoder reads (finding 1). Nothing orders the guards before the yearly Q read for the daily store (finding 2).
- **river_id paired by index, both stores; the daily river_id equal by value and order.** Closed for Q. The guard pins river_id's values. It does not pin river_id's decode (finding 3, toward stop).
- **Provenance by md5 and chunk digest.** Closed as a registration. It ties the yearly `.zmetadata` and river_id between the crosswalk and the scoring run. It does not order the version check before Q is read. A real version change stops the run either way, which is correct, so this is not a finding.
- **Candidate distance as `sf::st_distance()`.** Closed. The narrowing clause is a property the rule states, not one it checks. The crosswalk's `st_is_within_distance(radius + 10)` on the same projected geometry meets it: both are GEOS planar distances, 10 m apart.

## Findings

- **[severity: fragile; toward pass; conditional on a store whose consolidated metadata differs from its arrays' own]** scripts/runoff_products_rule.R:211-218 (prose) and 464-491 (`rp_geo_zarray()`, `rp_geo_zattrs()`). The rule checks "Q's .zarray and .zattrs" without naming which copy it reads: the array's own `Q/.zarray` and `Q/.zattrs` objects, or their entries in the store's `.zmetadata`. A decoder reads one of them, by its own default. The plan mirrors both, and the provenance clause hashes `.zmetadata`.
  - GDAL's Zarr driver decodes from `.zmetadata` when the file is present. Measured on GDAL 3.13.0 with toy stores:
    - standalone `Q/.zattrs` clean and `.zmetadata`'s Q entry with `scale_factor: 10`: the values decode as `10, 20, NaN, NaN, 30, 40, …`, scaled by 10;
    - the reverse (`scale_factor` only in the standalone `.zattrs`): `1, 2, …`, unscaled.
  - So a script that runs `rp_geo_zattrs()` on the standalone object passes, and GDAL then scores ten times the flow. The same holds for `missing_value`, `add_offset`, the dtype and the fill.
  - A fill in `.zmetadata` that differs from the standalone one masks real values, toward stop: with the standalone fill NaN and `.zmetadata`'s fill 2, the value 2 decodes as `NA`.
  - This is round 7's mechanism again: the round 8 fix registered a property of "Q's metadata" and assumed the decoder reads the same object as the guard.
  - The copies can diverge when a store is appended to or rewritten without being reconsolidated. GEOGLOWS extends the retrospective, which is the same kind of event the dtype and attribute fixes guard against.
  - Fix, one clause: "Q's .zarray and .zattrs are read from the store's .zmetadata (the copy GDAL and xarray decode by); where the store also holds Q/.zarray or Q/.zattrs, the run stops unless each, parsed, is identical to its .zmetadata entry, in both stores".
  - **Rule:** code-check.md "Verification that reads its own output" ("Measure at the furthest downstream point… the row as the consumer's own client reads it") ; code-check.md "A proxy is not the property"

- **[severity: fragile, low; toward stop, after a discharge read if it fires]** scripts/runoff_products_rule.R:211-218 and 329-333. The fill clause has its timing: "Before any Q chunk is read… each store's fill value", and `rp_geo_zarray()` returns the fill. The `rp_geo_zattrs()` check, and the daily store's `rp_geo_zarray()` shape, dims and dtype checks ("The daily store has the yearly store's guards"), have none.
  - A script that reads the daily store only for the plumbing check, after the yearly values are decoded, would stop on a daily attribute outside `rp_geo_q_attrs` after discharge has been read. That forces an Amendment 2 rather than a re-registration.
  - It passes on the daily metadata as seen before registration (long_name, aggregation_method, units). So it is conditional on a store rewrite, the case the attribute list exists for.
  - Fix: "both stores' Q metadata pass rp_geo_zarray() and rp_geo_zattrs() before any Q chunk of either store is read".
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": a precondition evaluated ahead of the operation it guards)

- **[severity: fragile, low; toward stop]** scripts/runoff_products_rule.R:225-230. Round 8 pinned Q's decode (dtype, order, attributes, fill) and the river_id pairing by index. river_id's own decode is not pinned: its dtype, its `.zattrs` and its fill_value.
  - Through the crosswalk's route (GDAL, then ncdf4, which applies `scale_factor` and `add_offset` and masks `_FillValue`), river_id's attributes would rescale or mask the ids.
  - Every outcome found stops the run:
    - a rescaled coordinate holds no candidate LINKNO;
    - a masked id that is a candidate is missing from river_id;
    - a float32 river_id collapses ids above 2^24 into repeats ("no id twice").
  - No case was found that maps one LINKNO onto another, so no pick moves.
  - Fix, if the text is touched: "river_id's .zattrs hold only _ARRAY_DIMENSIONS, its dtype is an integer type, and the decoded ids are the stored integers".
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (the decode guard landed on Q, not on the coordinate it is paired with)

## The walk: from each number back to the bytes (round 8's tables, re-walked)

Key: R = registered (line), F = finding above, acc = an accepted tradeoff, — = nothing to register. Rows new this round are marked *.

### Path A: a reach's 1981-2010 depth

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| A1 | one version of the bucket | R 340-348 (md5s; yearly `.zmetadata` and river_id held to the crosswalk report) | Q chunks need no tie to the crosswalk (it reads none) | yes |
| A1a* | which metadata copy the guards read and the decoder uses | — | `Q/.zarray` and `.zattrs` are what the decoder reads | **Open, F1 (toward pass)** |
| A2 | `.zarray` dtype, shape, fill | R 211-216, `rp_geo_zarray()` | — | yes (from the copy read, A1a) |
| A3 | `.zarray` order, filters, compressor, separator | `rp_geo_zarray()` | the decoder honours `chunks` and blosc's header | yes. Chunks are not pinned: a script with a wrong chunk width fetches the wrong key, and the decoder reads the fill for an absent chunk, so missing, so a stop |
| A4 | `.zattrs` dims | `rp_geo_zattrs()` | — | yes (A1a) |
| A5 | `.zattrs` CF attributes | `rp_geo_zattrs()`, `rp_geo_q_attrs` | the decoder applies only the attributes checked | yes for the copy read; **F1** for the copy decoded |
| A5a* | when the metadata checks run | R 233 (fill only) | before any Q chunk is read | **Open, F2 (toward stop)** |
| A6 | fill parse and round | `rp_geo_fill()` | — | yes |
| A6a* | null fill refused | `rp_geo_fill()` | a decoder supplies the declared fill for an absent chunk | yes, measured: GDAL 3.13.0 gives NA (-9999) and NaN (NaN) |
| A7 | chunk fetch, whole, 200 | R 238-241 | — | yes |
| A8 | decode from fetched copies | R 240-241 + A6a | an absent chunk decodes as missing | yes |
| A9 | decoded float32 to double, fill test | `rp_geo_missing()` (q rounded to float32) | — | yes |
| A9a* | negative values | `rp_geo_mean()` | a real flow is never negative | acc |
| A10 | river_id index pairing | R 227-230 | — | yes |
| A10a* | river_id decode (dtype, attrs, fill) | — | ids reach R as stored | **Open, F3 (toward stop)** |
| A11 | time index pairing | R 218-221 | — | yes |
| A12 | stamp decode, UTC, calendar | R 221-226 | time's attributes are honoured; a wrong decode fails the stamp check | yes, toward stop |
| A13 | year = stamp's calendar year | R 222-223 | — | yes |
| A14 | missing test | `rp_geo_missing()` + negative stop | — | yes |
| A15 | 30-year mean | `rp_geo_mean()` | — | yes |
| A16 | DSContArea by LINKNO, m² | R 285-292; the scoring run takes it from the crosswalk table, held to its md5 (R 344-346) | the scoring run's canonical text is the crosswalk's (else a stop) | yes |
| A17 | depth | `rp_depth_mm()` | — | yes |
| A18 | consumer environment | R 350-354 | — | yes |

### Path B: the own-years error

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| B1 | complete years behind `cal$obs` | R 314-316 | — | yes |
| B2 | yearly values over those years | A1-A14 | a subset of 1981-2010, already passed (missing and negative) | yes |
| B3 | depth, `rp_error()` | R 316-319 | — | yes |

Path A's open rows carry over. Nothing new.

### Path C: the plumbing check (y against d)

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| C1 | reaches checked | `rp_geo_plumbing_pick()` | — | yes |
| C2 | y | path A | — | as A |
| C3 | daily metadata, decode, chunks | R 211-218 ("in both stores"), 329-333 | as A1a, A5a | **Open, F1, F2** |
| C4 | daily stamps | R 333-334 | — | yes |
| C5 | daily river_id: same values, same order | R 336-337 | — | yes |
| C6 | d, negatives, missing | `rp_geo_daily_mean()` | — | yes |
| C7 | bound, d ≤ 0 | R 324-338 | — | yes |

### Path D: each gauge's pick

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| D1-D3 | location, projection, lines' CRS and layers | R 243-252, 275-276 | — | yes |
| D4 | vertices projected, no densify | — | below 1 m on TDX lines | not stated (negligible, as round 8) |
| D5 | candidate distance | R 276-281, `sf::st_distance()` | a narrowing test keeps every line within the radius | yes (a stated property; the crosswalk meets it with radius + 10 m) |
| D6 | LINKNO in store river_id | R 290-292 + A10a | ids decoded as stored | **F3 (toward stop)** |
| D7-D9 | DSContArea, eligible, pick, report | `rp_xwalk_eligible()`, `rp_xwalk_pick()` | — | yes |

### Path E: eligibility

Steps D6-D8. Nothing new is open beyond F3, which fails toward stop.

### Path F: the unit set

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| F1-F4 | boundaries file, projection, distance as read, streams file | R 253-275 | — | yes, unchanged |

**Summary: the walk finds three open assumptions, all introduced next to round 8's fixes.**

- One toward pass (F1): the metadata guards may read a different copy from the one the decoder uses.
- Two toward stop. F2 is when the daily store's metadata is checked. F3 is river_id's own decode.
- Paths B, E and F hold nothing beyond what paths A and D carry.
- Round 8's other fixes (null fill, float32 q, negative stop, river_id pairing, provenance, distance) introduce no unregistered assumption that the walk or the probes found.

index, diff and changed files read from file

/Users/airvine/Projects/repo/wet-267/planning/active/review-round9.md

## Triage (session, 2026-12-06)

Finding 1 is inside round 8's fix (the metadata guard named no copy); 2 and 3 are places next to it. No BC reach and no GEOGLOWS discharge had been read, so each fix re-registers Amendment 1.

- F1, which copy of Q's metadata: fixed, `.zarray` and `.zattrs` are read from the store's consolidated `.zmetadata` (the copy GDAL decodes from), and for each such entry of Q and river_id the standalone object is fetched and must parse `identical()` to it, else the run stops.
- F2, when the metadata guards run: fixed, both stores' Q and river_id metadata pass their checks before any Q chunk of either store is read.
- F3, river_id's own decode: fixed, `rp_geo_zarray(dtype = rp_geo_rid_dtype)` (whole-number dtypes) and `rp_geo_zattrs(dims = "river_id", attrs = rp_geo_rid_attrs)` (no scale_factor, units or fill attribute), every river_id chunk fetched whole and present; tested, and the dtype guard removed fails 3 expectations.

Enumeration rows added: 38 (which metadata copy: `.zmetadata`, standalone copies identical), 39 (when: before any Q chunk of either store), 40 (river_id's decode: dtype, attributes, chunks).
