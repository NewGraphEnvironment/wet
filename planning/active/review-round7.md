# Code-check round 7: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped), with "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies" and "One fact derived twice" read closely. No heading under "Rules that stand alone" applies to this diff; not read.
- code-check-r.md, by heading (7 read): "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "`readBin(size = 4)` returns NA for exactly 2^31, so it cannot read an unsigned 32-bit field"; "Numeric routines that err at their edge, and `round()`"; "A database driver's value is not a base R type — and it fails twice"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "Tests that silently do not run". The other headings (about 120) were not read: none names a tool, shape or pattern the diff uses beyond these.
- code-check-shell.md, by heading (1 read): "`aws s3 cp` cannot tell a missing key from a missing bucket". Others not read.
- code-check-spatial.md, by heading (2 read): "Test HTTP range support by a 206, not by `Accept-Ranges`"; "`sf::st_make_valid()` rewrites geometry that was already valid". Others not read.
- Probes ran read-only from a scratch directory, sourcing the rule file into `new.env(parent = baseenv())`. No file in the repository was edited except this one.
  - `NOT_CRAN=true` test_file: 18 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are a byte prefix of the file at a5e867c (cmp).
  - `codetools::findGlobals()` over every `rp_` function: no free name outside the file and base, and `parent.env(baseenv())` is the empty environment, so the "Code" clause holds.

## Findings

- **[severity: bug, conditional; toward pass, changes the value scored]** scripts/runoff_products_rule.R:211-225 (prose) and 392-407 (`rp_geo_fill()`): round 6's fix rounds the fill to float32, but no clause requires Q to be float32. The rule pins Q's shape (line 212: "[85, 6,838,900]") and the daily store's (line 308), not its dtype. float32 appears only in "As seen before registration" (line 326), which decides nothing.
  - Rounding the fill is right only for float32 data. If a store's `.zarray` declares `<f8` with a fill that is not a float32 value, the stored sentinel is the double itself, and the rounded fill no longer equals it.
  - Measured: `fill <- rp_geo_fill(-9999.9)`; `rp_geo_missing(c(1, -9999.9), fill)` is `FALSE FALSE`. With -9999.9 placed at 1990 in a series of yearly values, `rp_geo_mean()` returns 1595.837 instead of stopping. The sentinel is then scored as a flow, and `rp_depth_mm()` and `rp_error()` accept a negative value.
  - The plumbing check reads 5 reaches, so it does not cover a sentinel at any other matched reach.
  - Conditional: both stores were float32 when read on 2026-12-05. But the rule accepts any dtype, and a rewrite of a store (one more year, say) is when a dtype can move.
  - Fix: one clause, "the run stops unless Q's dtype is float32 in both stores (`<f4` or `>f4` in `.zarray`)". Or round the fill to Q's declared dtype.
  - **Rule:** code-check.md "One fact derived twice" ("a fact about another artifact is read from that artifact or the code stops on divergence") ; code-check.md "A guard that fails toward pass" ("What the guard reads").

- **[severity: fragile; fails toward stop]** scripts/runoff_products_rule.R:388-407. `rp_geo_fill()` tests "finite negative" before it rounds to float32, so a value that rounds to -0 or to -Inf passes the test and is returned.
  - Measured: `rp_geo_fill(-1e-50)` returns `-0x0p+0`; `rp_geo_fill(-3.40282357e+38)` and `rp_geo_fill(-1e39)` return `-Inf`. Calling `rp_geo_fill()` again on either errors.
  - So the comment's two claims are false at the edge of float32's range: "an error unless it is null, NaN or a finite negative number" and "Idempotent: rp_geo_fill(rp_geo_fill(x)) is rp_geo_fill(x)". So is the prose at lines 223-225, "rp_geo_fill() refuses any other, so a fill of 0 never…": here it returns a fill of zero.
  - Today `rp_geo_missing()`'s identity check catches both, so the run stops (measured: both error there). But a script that uses `rp_geo_fill()`'s value anywhere else, for example as a reader's nodata, gets a fill of 0 or -Inf from a function documented never to return one.
  - Realistic `.zarray` values (-9999, -FLT_MAX written as numpy writes it, NaN) are unaffected.
  - Fix: round first, then test the rounded value (`!is.finite(r) || r >= 0` on `r`), so the check and the comment cover what is returned.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": a comment stating a property is an unexecuted claim; execute it over the population) ; code-check-r.md "Numeric routines that err at their edge, and `round()`".

## Round 6's fixes, reviewed

- **Every Q chunk must exist (lines 225-227).** Under a conforming reader this closes round 6's finding 1, since the reader fetches the chunk the probe found. The text has two gaps, and both fail toward stop:
  - (a) It is stated on a status, "a fetch that does not answer 200". A reader's own fetch may not expose its status, and a GDAL `/vsis3/` or `/vsicurl/` read is a range GET that answers 206. So the clause is implementable only as a separate existence probe. The probe binds an object key, not the bytes decoded.
  - (b) The daily store's guard list (lines 307-312) does not name the clause. Under a null daily fill, an absent daily chunk at a checked reach reads as 0 (d = 0 stops the run), as arbitrary values (the plumbing bound fails, almost surely), or as NA (stops). No value scored moves.
  - Not a finding. Worth one clause, "the chunk-existence guard applies to both stores, by a probe of each chunk's key before the read", if the text is touched again.
- **Fill rounded to float32 after jsonlite (lines 219-222, 392-407).** It closes the parser ULP: tested, and the test fails without the rounding (`identical()` of the two parses is FALSE). It opens finding 1 (dtype) and finding 2 (the edge of float32's range).
- **`rp_geo_missing()` refuses a fill not as `rp_geo_fill()` returns it (line 413).** It closes round 6's finding 3: 0, Inf, unrounded -9999.9, an integer -9999L and a string each error. It does not depend on the caller.
- **One layer per streams file (lines 255-256).** Closed. A GeoPackage's aspatial or style table counts as a layer under `st_layers()`, so it stops the run (toward stop).

## The mechanism

Round 3's name is "a quantity the text names passes through a step a later script picks". That describes the instances. What produces them is this: the rule registers properties at checkpoints, not one path from the bucket's bytes to each scored number. Each fix then states its property in terms of something it assumes a neighbouring step holds fixed:

- float32 rounding assumes Q's dtype;
- the chunk clause assumes the probe and the read address one object, through a status the reader may not show;
- the fill guard in `rp_geo_fill()` assumed every caller routes through it, until round 6.

The enumeration is drawn from the nouns of the prose. A quantity that a fix assumes but does not name (dtype) never becomes a row, so the next round finds it one step over.

The termination that matches this walks the data flow backward, from each scored number to the bytes it came from. At every step, either a registered function performs it, or a registered check reads its output. And each fix lists the assumptions it adds, and each assumption gets a row.

## Enumeration check (round 6's 29 places)

Marked closed wrongly:

- **Row 2 (fill value): closed only for float32 stores.** The float32 rounding rests on Q's dtype, which no clause checks (finding 1). The edge of float32's range is open (finding 2).
- **Row 22 (daily store guards): partly.** The daily list omits dtype and chunk existence (finding 1, and gap (b) above).
- **Last row (absent Q chunk): closed for the yearly store by a probe, not by the read.** See gap (a) above.

Missed places:

- **30. Q's dtype, both stores** (reader, decode): finding 1.
- **31. Pairing a Q value with its time stamp** (reader orientation): rows 1 and 22 pin the decoded stamps of the `time` coordinate, which is read as its own array. Nothing registers that Q's first axis, as the reader delivers it, runs in the coordinate's index order.
  - A reader that presents the time axis bottom-up (a classic-raster view of a 2-D array, for example) keeps the shape and the stamps, and pairs each year with another year's value.
  - Covered only by the plumbing check. With the daily store flipped too, the two 30-year windows differ by about 2 years at each end (1954-1983 against Dec 1955 to Nov 1985). At a 20 % interannual spread, a reach's two means differ by about 1-2 %, so all five reaches passing the 0.5 % bound is unlikely, but not impossible. (This is an estimate, not a measurement.)
  - One clause would close it: "Q is read in index order on both axes; the value at time index t is paired with the stamp at index t."
- **32. Unit polygon validity** (transform): the distance from a gauge to a unit polygon, 0 inside, depends on whether a script runs `st_make_valid()` on `vpu-boundaries.gpkg`'s polygons. That gpkg was not opened before registration.
  - On an invalid polygon, a point inside can read as outside, so its distance is the distance to the boundary. A gauge more than 10 km inside such a unit would then read nothing from it, and become "no candidate" without a stop.
  - Conditional on invalid unit polygons near gauges. One clause would close it: "unit polygons are used as read, and an invalid one within the margin stops the run".

Rows 3-21 and 23-29 are not disputed. I re-read rows 16, 17 and 21 against `rp_xwalk_pick()` and `rp_geo_plumbing_pick()`, which are unchanged since round 5. The line references the amendment makes into the frozen text (35-37, 39-58, 41, 59-73, 75-79, 83-97) resolve to the clauses named. The byte-prefix test pins them.

index, diff and changed files read from file

/Users/airvine/Projects/repo/wet-267/planning/active/review-round7.md

## Triage (session, 2026-12-06)

Both findings are inside round 6's fix (the fill rounded to float32); rows 30-32 are new places. No BC reach and no GEOGLOWS discharge had been read, so each fix re-registers Amendment 1 (no Amendment 2).

- Q's dtype unregistered: fixed. Q must be float32 (`"<f4"` or `">f4"`, `rp_geo_dtype`) in both stores, else the run stops, so the rounded fill is the stored sentinel.
- `rp_geo_fill()` tested before rounding: fixed, it rounds first and tests the rounded value; -1e-50, -1e39 and -3.40282357e+38 are refused (tested), -FLT_MAX as written is accepted as float32's -FLT_MAX. With the old order restored, 3 expectations fail.
- The chunk clause rested on a status a reader may not expose: reworded. Each Q chunk read, in either store, is fetched whole by its key (a 200, not a range read) and Q is decoded from those copies; the daily store's guards now name it and the dtype.
- Place 31, a value paired with its stamp: Q's dimensions must be `["time", "river_id"]` (`_ARRAY_DIMENSIONS`), and the value at index t pairs with time's stamp at index t, time read as its own array, never re-sorted.
- Place 32, the unit polygons' validity: registered as read, none repaired (no `st_make_valid()` or buffer), the distance by `sf::st_is_within_distance()` on the projected polygons.

Enumeration rows added: 30 (Q dtype: `rp_geo_dtype`, both stores), 31 (value-stamp pairing: dimension order and index), 32 (unit polygons: as read, the one distance call); row 2 now holds for the dtype the rule fixes; row 22 gains dtype and chunk existence; the absent-chunk row is closed by the read itself (whole-object fetches decoded from the mirror), not a separate probe.
