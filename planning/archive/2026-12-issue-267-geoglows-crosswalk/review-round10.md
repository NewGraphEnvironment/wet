# Code-check round 10: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. Read closely: "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "A fix lands in one of two callers that share a harness" and "One fact derived twice". No heading under "Rules that stand alone" applies to this diff, so none was read.
- code-check-r.md, by heading (5 read):
  - "`$` on a list partial-matches, so a longer sibling key answers for a missing one"
  - "`identical()` on two reader results tests the reader, not the file"
  - "`readBin(size = 4)` returns NA for exactly 2^31…"
  - "`match()` treats NA as a matchable VALUE…"
  - "Tests that silently do not run"
  - About 120 others were not read: none names a tool, shape or pattern the diff uses.
- code-check-spatial.md, by heading (1 read): "sf and terra can link different GDALs, so a probe through one says nothing about the other". The others were not read.
- code-check-shell.md: no heading applies (the diff has no shell), so none was read.
- Probes ran read-only in a scratch directory, sourcing the rule file into `new.env(parent = baseenv())`. Two toy Zarr v2 stores were built there (2 x 3, `<f4`, uncompressed) and decoded with GDAL 3.13.0 `gdalmdimtranslate` to netCDF, then `ncdf4::ncvar_get()`. No bucket was read, and no file in the repository was edited except this one.
  - `NOT_CRAN=true` test_file: 19 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are a byte prefix of the file at a5e867c (cmp).

## Round 9's fixes, reviewed

### F1: one copy of the metadata

What changed: `.zarray` and `.zattrs` are read from `.zmetadata`, and each standalone copy of Q's and river_id's must be `identical()` to its entry.

- Closed for the copy question: whichever object a decoder reads, it reads the same parsed description. That holds for GDAL with or without `.zmetadata` in the mirror, and for xarray with or without consolidated metadata.
- It assumes the decoder reads the bytes the guards parsed. For the yearly store this is held by the provenance clause: every read of `.zmetadata` must have the crosswalk report's md5. The daily store's `.zmetadata` is held to nothing, but a second, different read of it moves only d, which the plumbing check compares with y. That fails toward stop.
- It also assumes that one parse gives one description. It does not when an object repeats a name (finding 2).
- The crosswalk script implements the clause as written: it parses the mirrored `.zmetadata`, checks the standalone copies, and opens that same mirror with GDAL.

### F2: when the guards run

What changed: both stores' Q and river_id metadata pass their checks before any Q chunk of either store is read.

- Closed for the metadata.
- It assumes the store's other checks that read no Q value have the same timing. None of them is given a time (finding 1):
  - the decoded time stamps and time's calendar attribute, in both stores;
  - river_id holding no id twice;
  - the daily river_id being the yearly one, with the same values in the same order;
  - the provenance md5 hold.

### F3: river_id's decode pinned

What changed: `rp_geo_zarray(dtype = rp_geo_rid_dtype)`, `rp_geo_zattrs(dims = "river_id", attrs = rp_geo_rid_attrs)`, and every chunk fetched whole and present.

- Closed. river_id's `fill_value` is still not read. Through GDAL, then netCDF, then ncdf4, an id equal to the fill comes back as NA, and the crosswalk's `as_id()` stops on it. "No id twice" catches an absent chunk filled with one value. Both fail toward stop and are within the accepted "a decode that leaves no candidate stops".
- `rp_geo_zarray()` decides "this is Q" by `identical(dtype, rp_geo_dtype)` (a proxy). A Q call with a reordered dtype vector, `c(">f4", "<f4")`, skips the null-fill refusal there. `rp_geo_missing()` still refuses a null fill, so this fails toward stop, later. Negligible, and not a finding.
- Each test can fail. Mutating the `identical()` branch to always `TRUE` fails `expect_null`, and to always `FALSE` fails the Q fill expectation.

## Findings

### 1. Only the metadata checks have a time; the coordinate checks can stop the run after discharge is read

- **Severity:** fragile, medium if it fires. It fails toward stop, after discharge is read, so it would force an Amendment 2.
- **Where:** scripts/runoff_products_rule.R:219-228 ("In both stores, before any Q chunk of either store is read…"), 229-241 (time stamps, calendar, river_id repeats), 333-343 (the daily store) and 345-353 (provenance).
- **The gap.** Round 9's fix gave "before any Q chunk of either store is read" to the Q and river_id metadata only. The checks of decoded coordinate values carry no time:
  - "decoded time stamps are 1 January of each year 1940-2024" and time's calendar attribute, in both stores;
  - "the daily store's … decoded stamps are consecutive days from 1940-01-01 at 00:00 UTC";
  - "no id twice";
  - "its river_id is the yearly store's, the same values in the same order";
  - the provenance md5 hold.
- **Why it can fire.** None of these values had been decoded before registration ("no coordinate values decoded"). The daily store's are the likely ones: its time is "seconds since 1940-01-01", and its first stamp, its time of day and its river_id order against the yearly store are unread.
- **Why a script would order it this way.** It can index the daily Q chunks from the yearly river_id, fetch and decode them, and check the daily river_id and stamps afterwards. That ordering is natural when the plumbing check is written last, after the yearly scores. A stop there comes after yearly discharge has been read.
- **The mechanism.** This is round 9 F2 again, one step over: the fix registered timing for one class of check and assumed the neighbouring checks shared it.
- **Fix, one clause:** "every check of either store that reads no Q value passes before any Q chunk of either store is read: both stores' metadata, decoded time stamps and calendar, river_id's values (no repeats; the daily store's equal to the yearly's, in order) and the provenance md5s."
- **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits"); code-check.md "A fix lands in one of two callers that share a harness".

### 2. A repeated name in a parsed JSON object: the guard reads the first, GDAL decodes by the last

- **Severity:** fragile. It fails toward pass, and is conditional on metadata JSON that repeats a name.
- **Where:** scripts/runoff_products_rule.R:212-218 (parse and identity clause), and `rp_geo_zarray()` / `rp_geo_zattrs()` at 482-504.
- **The gap.** The rule parses every metadata object with `jsonlite::fromJSON(simplifyVector = FALSE)` and reads it with `$`. On an object that repeats a name, jsonlite keeps both entries and `$` returns the first. GDAL's JSON reader keeps the last.
- **Measured on GDAL 3.13.0.** The toy store's `Q/.zarray` held `"order": "C", "order": "F"`.
  - `rp_geo_zarray()` passed, reading "C", and returned the fill.
  - `gdalmdimtranslate` decoded the same chunk as `1 3 5 2 4 6`, against `1 2 3 4 5 6` without the repeat. GDAL took order "F", so values moved across reaches and years.
  - The same split applies to `dtype`, `fill_value`, `_ARRAY_DIMENSIONS`, and a repeated `"Q/.zarray"` key inside `.zmetadata`'s `metadata`.
- **Why the identity check does not catch it.** It compares two parses made by one parser, so the copies agree with each other while GDAL reads something else (code-check-r.md, "`identical()` on two reader results tests the reader, not the file").
- **How likely.** zarr-python writes each object from a Python dict, which cannot repeat a name, so this needs a hand-edited or non-standard writer. The plumbing check would probably stop a scrambled decode, but it reads only five reaches. This is the reader-choice mechanism the brief names, measured, and it is cheap to close.
- **Fix, one clause:** "the run stops if any parsed JSON object (`.zmetadata`, its `metadata` object, each `.zarray` and `.zattrs`, standalone or consolidated) repeats a name."
- **Rule:** code-check.md "Verification that reads its own output" (a reader resolves on the way in); code-check-r.md "`identical()` on two reader results tests the reader, not the file".

## The walk: from each number back to the bytes (round 9's tables, re-walked)

Key: R = registered, F = finding above, acc = accepted tradeoff. Rows new this round are marked *.

### Path A: a reach's 1981-2010 depth

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| A1 | one version of the bucket | R provenance (md5s; yearly `.zmetadata` and river_id held to the crosswalk report) | Q chunks need no tie to the crosswalk | yes |
| A1a | which metadata copy the guards read and the decoder uses | R 212-218: `.zmetadata`, standalone copies `identical()` | — | yes (closed) |
| A1b* | the decoder reads the bytes the guards parsed | R provenance (yearly: every `.zmetadata` read has the crosswalk's md5) | a second read of the daily `.zmetadata` moves only d | yes (yearly); daily fails toward stop through the plumbing check |
| A1c* | one parse is one description | — | no JSON object repeats a name | **Open, F2 (toward pass)** |
| A2 | `.zarray` dtype, shape, fill | `rp_geo_zarray()` | — | yes |
| A3 | order, filters, compressor, separator | `rp_geo_zarray()` | — | yes (chunks not pinned: absent chunk, then fill, then missing, then stop) |
| A4-A5 | `.zattrs` dims, CF attributes | `rp_geo_zattrs()` | — | yes |
| A5a | when the metadata checks run | R 219: before any Q chunk of either store | — | yes |
| A5b* | when the coordinate checks run (stamps, calendar, repeats, daily river_id, provenance hold) | — | before any Q chunk | **Open, F1 (toward stop, after discharge)** |
| A6, A6a | fill parse, round, null refused | `rp_geo_fill()` via `rp_geo_zarray()` | — | yes |
| A6b* | "this is Q" decided by `identical(dtype, rp_geo_dtype)` | `rp_geo_zarray()` | a Q call uses the default dtype | not stated; a reordered vector skips the refusal there and `rp_geo_missing()` stops later. Toward stop, negligible |
| A7-A8 | chunk fetch whole, decode from those copies | R 255-259 | — | yes |
| A9, A9a | float32 fill test; negatives stop | `rp_geo_missing()`, `rp_geo_mean()` | — | yes, acc |
| A10 | river_id index pairing | R 240-243 | — | yes |
| A10a | river_id decode: dtype, attributes, chunks | R 225-228, `rp_geo_rid_*` | — | yes (closed) |
| A10b* | river_id's `fill_value` | — | no LINKNO equals it | not pinned; a masked id gives NA, then `as_id()` or "no id twice" stops. Toward stop, acc |
| A11-A13 | time pairing, stamp decode, year | R 229-238 | — | yes (timing: F1) |
| A14-A18 | missing, mean, DSContArea, depth, environment | as round 9 | — | yes |

### Path B: own-years error

Path B is A over a subset of 1981-2010, so A's open rows carry over and nothing is new.

### Path C: the plumbing check

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| C1-C2 | reaches checked, y | `rp_geo_plumbing_pick()`, path A | — | yes |
| C3 | daily metadata: copy and timing | R 212-228 ("in both stores") | — | yes; JSON repeats: F2 |
| C4 | daily stamps | R 337-339 | checked before any Q chunk | **F1 (toward stop)** |
| C5 | daily river_id: same values, same order | R 339-341 | checked before any Q chunk | **F1 (toward stop)** |
| C6-C7 | d, negatives, missing, the bound | `rp_geo_daily_mean()` | — | yes |

### Path D: each gauge's pick

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| D1-D5 | location, projection, lines, units, distance | as round 9 | — | yes |
| D6 | LINKNO in the store's river_id | R 225-228 (river_id decode pinned) | — | yes; the crosswalk implements the identity check and the guards. A mis-decode only stops the run, since membership never chooses among candidates |
| D7-D9 | DSContArea, eligible, pick, report | `rp_xwalk_eligible()`, `rp_xwalk_pick()` | — | yes |

### Paths E and F

Nothing new is open in either.

## Summary

The walk finds two open assumptions, both next to round 9's fixes.

- **Toward pass, F2.** A repeated JSON name lets jsonlite's `$` and GDAL read different values from one object. It needs metadata no zarr-python writer emits, and GDAL's last-wins behaviour is measured.
- **Toward stop, F1.** The coordinate checks have no time, so a stop could come after discharge is read. The daily store's unread stamps and river_id order are the likely trigger.

Nothing else is open that could move a pick or a scored value. Round 9's three fixes close what they were written for: one copy of the metadata, the metadata's timing, and river_id's decode.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Finding 1 is round 9's F2 one step over (inside its fix); finding 2 is a new place. No BC reach and no GEOGLOWS discharge had been read, so both fixes re-register Amendment 1.

- F1, the checks that read no Q value had no time: fixed, one clause, every such check of either store (metadata, time's stamps and calendar, river_id's ids and order, the daily store's stamps and river_id, the provenance md5s) passes before any Q chunk of either store is read.
- F2, a JSON object repeating a name (jsonlite reads the first, GDAL the last): fixed, `rp_geo_json()` parses every Zarr metadata file and stops on a repeated name at any depth; tested (top level, nested, a repeated `.zmetadata` key, and an array of like objects passing); removing the check fails 3 expectations, removing the recursion 2.
- Not counted, as the round says (toward stop, accepted): river_id's fill not read; `rp_geo_zarray()`'s Q test by `identical(dtype, rp_geo_dtype)`.

Enumeration rows added: 41 (when the no-Q checks run), 42 (repeated JSON names, every metadata file).
