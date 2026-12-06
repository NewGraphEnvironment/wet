# Code-check round 6: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check.md: the prose of the `## Mechanisms` H3s, without the table rows. I read "A guard that fails toward pass" in full ("What the guard reads", "Where the guard sits", "Defaults and normalisers"). Nothing else was read (the brief limited it).
- What I read: lines 186-461 of scripts/runoff_products_rule.R; the staged test diff; review-round5.md (findings, triage, enumeration); review-round4.md; review-round3.md's 25-row table; and findings.md's Zarr metadata lines (39-40: no attributes on yearly `Q`; daily `Q` has long_name, aggregation_method and units).
- Probes ran read-only, in a fresh `new.env(parent = baseenv())`. No worktree was needed, and no file was edited except this one.
  - `NOT_CRAN=true` test_file: 18 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are identical to a5e867c's 186 lines.

## Findings

- **[conditional; changes the value scored]** scripts/runoff_products_rule.R:220-224 (prose) and 369-374 (`rp_geo_missing()`): a null fill_value lets the reader decide what an absent chunk holds.
  - Round 5's fix accepts a null fill. Under it, "missing" is only NA, NaN or infinite.
  - In Zarr v2, a chunk with no object in the store reads as the fill_value. With a null fill, the spec gives no value for it, so what comes back depends on the reader:
    - GDAL's Zarr driver gives 0 (no nodata);
    - zarr-python v2 leaves the `np.empty` buffer uninitialised, so the values are arbitrary;
    - some readers give NA.
  - So a matched reach in an absent chunk is scored as a flow of 0 or as garbage, or else stops the run. Which happens is decided by a reader that has not been picked yet.
  - With any fill the rule accepts other than null, an absent chunk reads as missing and the run stops, so only null is open.
  - Not measured. The reader behaviour above is from my knowledge of GDAL's and zarr-python's chunk loading, and it is conditional on (null fill) × (an absent chunk holding a read reach). Yearly `Q` has 1,368 chunks of 85 × 5,000.
  - Fix: decide it now. Either "a null fill_value stops the run" (xarray writes NaN for float data, so a null fill is the odd case), or "every chunk object holding a read reach must exist in the bucket, else the run stops".
  - Rule: code-check.md "A guard that fails toward pass" ("What the guard reads": ask what the producer writes for missing).

- **[conditional; whether a run stops]** scripts/runoff_products_rule.R:217-219 and 352-367. The registered text says "a JSON number … as rp_geo_fill() reads it", but `rp_geo_fill()` takes a value that has already been parsed. The JSON-text → double step is unregistered, and the float32-exactness test makes that step decide.
  - Measured with the common float32 sentinel −FLT_MAX:
    - `jsonlite::fromJSON("-3.4028234663852886e+38")` gives `-0x1.fffffep+127`, and `rp_geo_fill()` accepts it;
    - R's own parser (`-3.4028234663852886e+38` as a literal, and so `as.numeric()` of the token) gives `-0x1.fffffe0000001p+127`, one ULP off, and `rp_geo_fill()` refuses it ("not null, NaN or a negative float32").
  - So the same .zarray stops the run under one parse and passes under the other.
  - It fails toward stop, and before any discharge is read. But a stop here forces an amendment once the fill is known, which is the post-data choice the rule exists to prevent.
  - Fix: register the parser ("the .zarray is parsed with `jsonlite::fromJSON()`, a JSON number to the nearest double"). Or compare against float32 tolerantly: accept `x` when its float32 rounding is finite and negative, and compare `q` with that rounded value.
  - Rule: code-check.md "A guard that fails toward pass" ("Defaults and normalisers": a normaliser not named hands its form to the check).

- **[low; where the guard sits]** scripts/runoff_products_rule.R:369-397. The fill's validity is checked only in `rp_geo_fill()`. The functions that use the fill, `rp_geo_missing()`, `rp_geo_mean()` and `rp_geo_daily_mean()`, accept any numeric fill, including the ones round 5 meant to rule out.
  - Measured: `rp_geo_mean(q, yr, 0)` with a real 0 flow in 1990 stops with "lacks". That is the zero-flow-as-missing defect round 5 fixed, still reachable at the point of use.
  - The staged test passes `Inf` straight to `rp_geo_mean()`, a fill `rp_geo_fill()` refuses.
  - A script that hands over the parsed `.zarray` value, or a reader's nodata, without calling `rp_geo_fill()` gets round 5's behaviour back with the file byte-identical. The prose binds scripts to `rp_geo_fill()`, but nothing enforces it.
  - Fix: have `rp_geo_missing()` require that `fill` is NULL, NaN, or a value `rp_geo_fill()` would return (for example, `stopifnot(identical(rp_geo_fill(fill), fill))` for a non-NULL fill), and drop the `Inf` case from the test.
  - Rule: code-check.md "A guard that fails toward pass" ("Where the guard sits").

## Enumeration check

- **Rows 2 and 22 (fill value): not closed.**
  - Closed on these: the string forms, 0 and positive fills, non-finite fills, and float32 exactness of the parsed value.
  - Open on these: the JSON → double parse (finding 2), and an absent chunk under a null fill (finding 1).
  - Not enforced at the comparison (finding 3).
- **Row 28 (unit key, missing streams file): closed for the boundaries file.**
  - The key field, layer count, repeated number and missing file each stop the run.
  - A number written oddly (string with leading zeros, or a real) misses its file, and so stops too.
- **Missed place 29: the streams files' own layer.** The registered layer rule ("more than one layer stops the run") applies only to vpu-boundaries.gpkg. For `streams_<n>.gpkg`, nothing registers which layer holds the lines, or that more than one layer stops the run.
  - `sf::st_read()` takes the first layer, with a warning. Another reader may take all layers, or a named one.
  - The candidate set, and so which gauges match, would then rest on that default.
  - Conditional: the files are expected to hold one layer, but none has been opened.
  - Fix: one clause, "each streams file must have one layer, else the run stops".
- Rows 1, 3-21 and 23-27 are not disputed. I did not re-derive them this round.
  - Row 10 is consistent in prose and comment ("0 inside it").
  - `rp_xwalk_pick()` and `rp_geo_plumbing_pick()` are unchanged since round 5.

/Users/airvine/Projects/repo/wet-267/planning/active/review-round6.md

## Triage (session, 2026-12-06)

All three findings are inside round 5's fix (the fill value); place 29 is new.

- Absent chunk under a null fill: fixed, every Q chunk holding a read reach must exist in the bucket (a fetch not answering 200 stops the run), so no reader supplies an absent chunk's values, whatever the fill.
- Parser decides float32 exactness: fixed by removing the exactness test. The fill is parsed by `jsonlite::fromJSON()` and rounded to float32, so two parsers one double ULP apart give one fill (tested on -FLT_MAX), and a raw float32 sentinel equals it (tested on -9999.9).
- Fill checked only in `rp_geo_fill()`: fixed, `rp_geo_missing()` refuses a fill that is not as `rp_geo_fill()` returns it (0, Inf and an unrounded -9999.9 each tested through `rp_geo_mean()`).
- Place 29, the streams file's layer: fixed, one layer per streams file, else the run stops.

## How the loop ended: the enumeration

Rounds 2–6 each found a defect inside the previous round's fix, all one mechanism (round 3's naming): a quantity the text names passes through a step a later script picks. The candidate set is taken by construction: every quantity the amendment's prose names that a script reaches through a reader, join, sort, transform, aggregation or environment, walked in the order the text names them. 29 places:

| # | Quantity | Step a script could pick | Registered by |
|---|---|---|---|
| 1 | yearly Q shape, time, year of a value | reader, decode | shape and 1 January 1940–2024 stop; year = stamp's calendar year, UTC |
| 2 | fill value, both stores | reader, parse, compare | `rp_geo_fill()` (jsonlite, float32, null/NaN/negative), `rp_geo_missing()` |
| 3 | river_id unique | join | repeat stops |
| 4 | 30-year mean | aggregation | `rp_geo_mean()` |
| 5 | depth | arithmetic | `rp_depth_mm()` |
| 6 | gauge location source, datum | reader | STATIONS of HYDAT `rp_release`, NAD83 |
| 7 | gauge location missing | reader | stops |
| 8 | projection of gauge and lines | transform | `rp_xwalk_lonlat` → `rp_xwalk_albers`, `sf::sf_project()` |
| 9 | lines' CRS | reader | must declare EPSG:4326 |
| 10 | units read | transform, filter | EPSG:4326, same projection, 10 km to the polygon (0 inside) |
| 11 | candidate distance | geometry | line distance, radius included |
| 12 | LINKNO as several features or files | join | stops |
| 13 | model table missing LINKNO | join | stops |
| 14 | model table repeated LINKNO | join | stops |
| 15 | DSContArea units | reader | m², stated as inferred |
| 16 | eligibility, pick, id type, collation | sort | functions, numeric ids, radix |
| 17 | "no eligible reach" report | sort | the pick's order |
| 18 | gauge zone | aggregation | `cal$zone`, largest blended share, ties first |
| 19 | observed runoff and balance | reader | lines 1–186 and the compare script's guard |
| 20 | own-years error | aggregation | unweighted mean, depth over DSContArea, `cal$obs` |
| 21 | plumbing reaches and formula | sort, aggregation | `rp_geo_plumbing_pick()`, formula |
| 22 | daily store guards | reader, decode | shape, river_id, days from 1940-01-01 UTC, fill, `rp_geo_daily_mean()` |
| 23 | binding token: names, base shadowing | environment | `rp_` prefix test |
| 24 | binding token: closure environment | environment | environment-identity test |
| 25 | byte prefix | — | test |
| 26 | consumer's environment | environment | `sys.source()` into a base-parented environment |
| 27 | calendar attribute | decode | standard/gregorian/proleptic_gregorian or absent |
| 28 | unit number key, missing streams file | join | VPUCode or vpu, one layer, stops |
| 29 | streams file's layer | reader | one layer, stops |
| — | absent Q chunk | reader | every chunk must exist (200), else stop |

None open. What remains is the scripts' obligation to implement these, which Phase 4's crosswalk script and PR 2's scoring code carry, and which a change before any discharge is read re-registers rather than amends.
