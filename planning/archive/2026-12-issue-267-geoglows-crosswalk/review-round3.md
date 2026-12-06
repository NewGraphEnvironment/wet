# Code-check round 3: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: read in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, skipping the table rows and evidence blocks. None of the stand-alone, Security or Spreadsheet sections was read (none applies).
- code-check-r.md, read by heading (7):
  - "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"
  - "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"
  - "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…"
  - "Numeric routines that err at their edge, and `round()`"
  - "A `skip_if_not()` skips only its own `test_that()` block"
  - "`identical()` on two reader results tests the reader, not the file"

  About 165 headings were not read.
- code-check-spatial.md, read by heading (5):
  - "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step…"
  - "A shift measured on one grid is wrong when applied on another"
  - "A relation between FWA watershed codes is not a place"
  - "A GeoPackage is a SQLite database, and that leaks in three ways"
  - "`pdist::pdist()` loses centimetres at projected coordinates"

  About 120 headings were not read.
- code-check-shell.md, read by heading (1): "Git plumbing calls whose default answers a different question". About 105 headings were not read.

Probes, all in the detached worktree `/tmp/rv267r3`, which has since been removed:

- The staged test file passes: 16 blocks, 0 failed, 0 errors, 0 skipped, `NOT_CRAN=true`.
- A planted closure-environment change leaves the binding test green (finding 1).
- `sf_proj_pipelines()` on the two strings (with `+type=crs`) gives `unitconvert` then `aea` with accuracy 0 m: the projection alone.
- `codetools::findGlobals()` was run over the five registered functions. Their free `rp_` names are all bound in lines 1-186. Their other free names are base functions and `::`, all non-`rp_`.

## Tokens against what they guard

| token (test) | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| byte prefix (test lines 87-99) | the bytes of `a5e867c:scripts/runoff_products_rule.R` against the first `length(a)` bytes of the working file | the registered text of lines 1-186, as bytes | Nothing within its own claim. It skips without the commit (accepted). |
| binding equality and `rp_` prefix (test lines 161-188) | `ls(e1)` of the sourced blob. Each non-function is compared with `identical()`; each function by `deparse()`; every added name must start with `rp_` | Each registered function reads (a) its formals and body, (b) the free names its environment resolves: five `rp_` bindings, plus base functions and `::`, (c) **its closure environment**, through which (b) is looked up, and (d) its attributes | (c) and (d). `deparse()` drops the environment, so `environment(rp_inside) <- list2env(list(rp_within = 0), parent = environment(rp_inside))` appended to the file leaves every name, every deparse and every prefix unchanged. It moves `rp_verdict(rep(10,5), rep(-15,5))` from "not material" to "unresolved". Finding 1. |
| projection (test lines 223-237) | `sf_project()` of two points under the pinned strings, against values recorded on PROJ 9.5.1; the six projection parameters grepped in both the strings and EPSG:3005's | the gauge and reach-line vertices projected by the crosswalk script | Nothing within the strings' claim. Whether the script passes longitude first, and projects only those two inputs, is prose (accepted: the script does not exist). The unit polygons are **not** among the inputs the pin covers (finding 4). |

## Findings

- **[severity: fragile]** tests/testthat/test-runoff_products_rule.R:176-185: the binding test compares a function by `deparse()`. That drops the function's environment and its attributes, and the environment is where `rp_inside` and `rp_verdict` resolve `rp_within`, `rp_material` and the other bindings.
  - Measured with the plant in the table above, appended to the staged file. "nothing the amendment appends rebinds a name the registered text defines" stayed green, and so did the byte-prefix test. The behaviour fixtures caught this one plant (8 failures in 4 blocks), but they are not the token the amendment's "verdicts are the same under both versions" (line 204) rests on.
  - This is round 2's finding 6 one axis over: the token covers the names a function reads but not the frame it reads them in.
  - Fix: compare each function with `identical(get(n, e1), get(n, e2), ignore.environment = TRUE)` and assert `identical(environment(get(n, e2)), e2)`. Measured: TRUE for all five on the staged file, FALSE for `rp_inside` under the plant.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** scripts/runoff_products_rule.R:211-218 and 278-282 (`rp_geo_mean()` at 354-358): "present and finite" defines a missing value as NA/NaN. The stores' declared `fill_value` was not recorded before registration (the "as seen" paragraph lists shape, chunks, dtype and codec only), and whether a missing cell arrives as NaN or as a finite sentinel depends on the reader.
  - A reader that applies the fill value (GDAL's Zarr driver, xarray) returns NaN, and the run stops.
  - A reader that returns raw chunk values returns, for example, -9999 or 0. That passes `is.finite()`, enters the 30-year mean and is scored. The daily store's "every day … present and finite" has the same gap.
  - Which reader to use is an unregistered choice that decides whether the run stops or which value is scored, and it can be made after seeing data.
  - Fix: record `Q`'s `fill_value` from both stores' metadata, and register that a value equal to it counts as missing (so the run stops), whatever the reader.
  - **Rule:** code-check.md "A guard that fails toward pass" ("What the guard reads": ask what the producer writes for "missing" before trusting a null check)

- **[severity: bug]** scripts/runoff_products_rule.R:253-261 (with lines 39-41 of the registered text): the amendment scores "per hydrologic zone (cal$zone)" on the blended fit and says lines 39-58 "apply as written". Line 40-41 defines the zone as "cal$zone, the zone holding most of its basin". The two readings agreed while `z<k>` was an indicator, because the upstream mean of an indicator is the area share, so the argmax is the majority zone. On the blended fit, `cal$zone` (`scripts/wb_cv_lib.R:68`) is the argmax of the blended shares, and that need not be the majority zone.
  - Worked case: a basin 55 % in zone A, its A part all within the transition band of B, and its B part beyond 10 km of A. Blended share A is about 0.28 and B about 0.72, so `cal$zone` is B while most of the basin is in A.
  - This was not measured: the machine reviewed holds only run 768876badf. findings.md already notes that blending changed `cal$zone`.
  - Which zone a gauge enters changes the zone verdicts of GEOGLOWS and of the other two products. The text gives two binding definitions and does not say which governs.
  - Fix: say that on a blended fit the zone is `cal$zone`, the argmax of the blended shares, which need not be the zone holding most of the basin.
  - **Rule:** code-check.md "A proxy is not the property" (a name kept after the thing it named changed), and agent-operations §3, "A share is not robust to an unresolved definition until you measure the spread"

- **[severity: fragile]** scripts/runoff_products_rule.R:225-233: the pinned projection covers "the gauge and the reach lines". The unit filter ("units of vpu-boundaries.gpkg within rp_xwalk_radius_m of a gauge") is a second geometric test against the same radius, and the rule leaves three things about it open:
  - the polygon file's CRS is not required (the lines must declare EPSG:4326; the boundaries need not);
  - the transform used for the boundaries is not pinned;
  - whether the filter can drop a unit whose lines are candidates is not said.

  It can drop one wherever a stream line lies outside its own unit's polygon, as with a generalised boundary or a coastal outlet, or wherever an unpinned transform moves a boundary across the radius. That would lose a candidate and could change a gauge's pick or status. Likely rare.
  - Fix: register the filter as a read-saving superset that cannot change the candidates, for example units within 10 × the radius, with the run stopping if a candidate lies outside every unit read. Alternatively, pin the boundary file's CRS and the transform as for the lines.
  - **Rule:** code-check-spatial.md "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step…"

- **[severity: fragile]** scripts/runoff_products_rule.R:215-216, 234-242 and 279-280: three lookups assume their key is unique, and none says so or stops:
  - the store's `river_id` ("reaches are found by the store's own river_id coordinate");
  - the model table's `LINKNO`;
  - one `LINKNO` per feature in, and across, the `streams_<n>.gpkg` files read.

  With a repeat, the result depends on the script's join. `match()` or `merge(all.x)` silently takes one row. `which()` or a full merge passes duplicates on, and then `rp_xwalk_pick()`'s `!anyDuplicated(river_id)` or `rp_geo_mean()`'s `!anyDuplicated(year)` stops the run. For a multi-part reach, a script that collapses its features to the minimum distance proceeds where one that passes them raw stops. So whether a run stops, and which row's value is used, is the script's choice. Likely absent in GEOGLOWS's data, but unasserted.
  - Fix: one sentence: "the run stops if river_id repeats in either store, LINKNO repeats in the model table, or the lines read hold a LINKNO more than once".
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ("Ask what an id is unique *within*")

Not raised as findings (negligible, or a script bug rather than a choice), but listed in the table below: the daily stamps' "00:00" names no time zone, and a gauge with no HYDAT location would read "no candidate" rather than stopping.

## Mechanism

**The shared assumption:** that naming a quantity in the registered text fixes its value. Each of the nine earlier findings, and each above, sits on a step between a noun the rule registers and the number a script will compute. That step is a reader, a join, a sort, a transform, an aggregation or the frame code is evaluated in, and its default is left to whoever writes the script, after data. The guards show the same thing: "the text above is unchanged" was taken to fix "the verdicts are unchanged", first through the bytes (4), then through the names (6), then through the code without its environment (finding 1). The remedy each time was to register the step, or to stop the run, never to name the noun again.

| where an input reaches a match, a scored value or a stop | state |
|---|---|
| yearly store: shape, time decoding, the year of a value | closed (lines 212-215) |
| yearly store: how a missing value is represented (`fill_value`) | **open** (finding 2) |
| yearly and daily stores: `river_id` unique | **open** (finding 5) |
| 30-year mean of a reach: years, averaging, missing years | closed (`rp_geo_mean()`) |
| depth: area and seconds per year | closed (`rp_depth_mm()`, DSContArea) |
| gauge location: source and datum | closed (lines 223-231) |
| gauge location missing (NA) reads "no candidate" | open, negligible (all 315 are already snapped from these coordinates) |
| datum step and projection for gauge and lines | closed (pinned strings, test; pipeline measured as the projection alone) |
| reach lines' CRS | closed (must declare EPSG:4326) |
| unit polygons: CRS, transform, superset of the candidates | **open** (finding 4) |
| candidate distance: planar metres on the projection, radius included | closed |
| a LINKNO with several features, or in two units | **open** (finding 5) |
| model table: LINKNO missing (stops), LINKNO repeated | missing closed; repeat **open** (finding 5) |
| DSContArea units | closed by statement (m², inferred from three rows outside BC) |
| eligibility, pick order, id type and collation | closed (`rp_xwalk_eligible()`, `rp_xwalk_pick()`, `is.numeric`, radix) |
| report for "no eligible reach" | closed ("by the pick's order") |
| gauge's zone | **open**: two definitions on the blended fit (finding 3) |
| observed runoff and held-out balance | closed by the compare script's existing hold of `monthly_values.rds` to the fit |
| own-years error: years, averaging, area, against what | closed (lines 267-272) |
| plumbing check: reaches, area, formula, bound | closed (`rp_geo_plumbing_pick()`, comment at line 316, lines 273-276) |
| daily store: shape, `river_id`, stamps, completeness, d ≤ 0 | closed (lines 278-283), except the stamps' time zone (UTC is CF's reading; a local-zone decode stops in DST), open and low, and `fill_value` (finding 2) |
| binding token: names, base-name shadowing | closed (equality and the `rp_` prefix) |
| binding token: closure environments and attributes | **open** (finding 1) |
| byte-prefix token | closed for its claim |

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Finding 1 is inside round 2's fix (the binding test), so the loop ends only on an enumeration.

- Closure environment unguarded (inside round 2's fix): fixed, `identical(ignore.environment = TRUE)` plus each function's environment identical to the one the file was sourced into; the planted `environment(rp_inside) <- ...` fails it.
- `fill_value` unregistered: fixed, a value equal to Q's declared fill value, or NA/NaN, is missing and stops the run, in both stores; `rp_geo_mean(q, year, fill)` takes it, with no default, and a test shows a raw -9999 refused.
- Two zone definitions on a blended fit: fixed, line 41 is read as `cal$zone` computes it (largest blended share, ties to the first zone column) for all three products; one reading on an indicator fit.
- Unit filter unpinned: fixed, the boundaries must declare EPSG:4326, are projected as the lines are, and units are read within `rp_xwalk_unit_m` (10 x the radius) of a gauge.
- Repeated ids: fixed, a repeated `river_id` in a store, `LINKNO` in the model table, or `LINKNO` as more than one feature across the streams files stops the run.
- Daily stamps' time zone: fixed, UTC.

## Enumeration of the mechanism's reach after the fixes

Mechanism (round 3): a quantity named in the registered text passes through an unregistered step (reader, join, sort, transform, aggregation, environment) whose default a later script picks. The set is round 3's table, 25 places, each re-read against the amended text:

| # | Place | Now |
|---|---|---|
| 1 | yearly store shape, time, year of a value | closed |
| 2 | stores' fill_value | closed (fix above) |
| 3 | stores' `river_id` unique | closed (fix above) |
| 4 | 30-year mean | closed, `rp_geo_mean()` |
| 5 | depth | closed, `rp_depth_mm()` |
| 6 | gauge location source and datum | closed |
| 7 | gauge location missing | closed: registered, a gauge without one stops the run |
| 8 | projection of gauge and lines | closed, pinned strings |
| 9 | lines' CRS | closed, must declare EPSG:4326 |
| 10 | unit polygons: CRS, transform, margin | closed (fix above) |
| 11 | candidate distance | closed, line distance in the pinned projection, radius included |
| 12 | LINKNO across features and files | closed (fix above) |
| 13 | model table missing LINKNO | closed |
| 14 | model table repeated LINKNO | closed (fix above) |
| 15 | DSContArea units | closed by statement, m², inferred from data before registration, stated as inferred |
| 16 | eligibility, pick, id type, collation | closed, functions and tests |
| 17 | "no eligible reach" report | closed |
| 18 | gauge zone | closed (fix above) |
| 19 | observed runoff and balance source | closed by the compare script's existing guard (lines 1–186's sources) |
| 20 | own-years error | closed |
| 21 | plumbing reaches and formula | closed, `rp_geo_plumbing_pick()` |
| 22 | daily store guards | closed, including UTC and fill value |
| 23 | binding token: names, base shadowing | closed, `rp_` prefix test |
| 24 | binding token: closure environment | closed (fix above) |
| 25 | byte prefix | closed for its claim |
