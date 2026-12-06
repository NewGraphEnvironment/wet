# Code-check round 11: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. Read closely: "A guard that fails toward pass" (especially "Where the guard sits"), "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "A fix lands in one of two callers that share a harness". No heading under "Rules that stand alone" applies to this diff, so none was read.
- code-check-r.md, by heading (4 read):
  - "`$` on a list partial-matches, so a longer sibling key answers for a missing one"
  - "`identical()` on two reader results tests the reader, not the file"
  - "A URL handed to a reader goes through R's 60 s connection timeout" (`rp_geo_json()` hands its argument to `jsonlite::fromJSON()`)
  - "Tests that silently do not run"
  - About 120 others were not read: none names a tool, shape or pattern the diff uses.
- code-check-spatial.md, by heading (1 read): "sf and terra can link different GDALs, so a probe through one says nothing about the other". The others were not read.
- code-check-shell.md: no heading applies (the diff has no shell), so none was read.
- Probes ran read-only in a scratch directory, sourcing the rule file into `new.env(parent = baseenv())`. Toy Zarr v2 stores (Q 2 x 3 `<f4`, uncompressed, `.zmetadata` plus standalone copies) were decoded with GDAL 3.13.0 `gdalmdimtranslate` to netCDF, then `ncdf4::ncvar_get()`, beside `rp_geo_json()` and `rp_geo_zarray()` on the same files. No bucket was read, and no file in the repository was edited except this one.
  - `NOT_CRAN=true` test_file: 20 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 are a byte prefix of the file at a5e867c (cmp).
  - Mutations, in a scratch copy: `rp_geo_json()` without its recursion fails 2 expectations; without its repeat check, 3.

## Round 10's fixes, reviewed

### F2: `rp_geo_json()`, a repeated JSON name refused

What it assumes a neighbouring step does: that a repeated name is the only way jsonlite (yajl) and GDAL (json-c) read one metadata file differently. Probed on the toy store, each case run through both readers:

| case | `rp_geo_json()` / guard | GDAL decode |
|---|---|---|
| `"order": "C", "order": "F"` (round 10's case) | stops: repeats the name | — |
| `"order": "C", "order": "F"` (escaped spelling of the same name) | stops: repeats the name | — |
| `"order": "C", "order\u0000x": "F"` (NUL escape in a name) | stops: jsonlite truncates the name to `order`, so it repeats | — |
| a raw NUL byte after `"order": "C"` | stops (lexical error) | stops (JSON parsing error) |
| `"order\ud800": "F"` after `"order": "C"` (lone surrogate) | reads C | reads C (the names differ in both) |
| block comment hiding `, "order": "F"` | reads C | reads C |
| `// c` then CR, `, "order": "F"`, then LF | reads C | reads C (both end a line comment at LF only) |
| `// comment` ended by LF | reads C | reads C |
| a raw CR, then `, "order": "F"` | stops: repeats the name | reads F, but the guard has stopped |
| `#` comment, UTF-8 BOM inside `.zmetadata`, bare `NaN`, trailing content | stop | stop |

- No case was found where the two readers resolve one name to different values and the guard passes. The fix closes what it was written for.
- The repeat check skips empty names (`n[nzchar(n)]`). No guard and no GDAL lookup reads an empty name, so a repeated `""` moves nothing.
- With `simplifyVector = FALSE`, every JSON object reaches R as a list (`simplifyDataFrame` and `simplifyMatrix` follow `simplifyVector`), so the walk visits every object, and arrays of like objects pass, as the test holds.
- What it assumes about its argument: that `path` is the fetched copy the decoder opens. `jsonlite::fromJSON()` also takes a URL (and fetches it itself) or JSON text, and the prose does not say which copy is parsed. The crosswalk script passes its local mirror copies. For the yearly store a second, different fetch would also have to get past the md5 hold against the crosswalk report; for the daily store a divergent copy moves only d. Recorded in the walk (A1d), not a finding: it needs the bucket rewritten between two reads of one run.

### F1: every check that reads no Q value, before any Q chunk

What it assumes a neighbouring step does: that every stop the scoring run can make without a Q value is a "check of either store". Two are not (finding 1):

- The crosswalk table held to the canonical text md5 the committed crosswalk report prints. It is in the Provenance paragraph, but it is a check of a local table, not of a store. The parenthetical's "the provenance md5s" can be read either way.
- A Q chunk of the daily store answering other than 200. Fetching it is reading a Q chunk, so it cannot precede "any Q chunk"; but nothing orders it before the yearly values are decoded.

The rest of the clause holds: the metadata, time's stamps and calendar (both stores), river_id's repeats, the daily river_id's values and order, and the yearly `.zmetadata` and river_id md5s can all be checked from the crosswalk table and the coordinate arrays alone. The plumbing reaches (`rp_geo_plumbing_pick()`) need only the table's river_id and DSContArea.

## Findings

- **[severity: fragile, low; toward stop, after discharge is read if it fires]** scripts/runoff_products_rule.R:220-224 (the timing clause), 252-256 (the 200 clause) and 354-362 (provenance). The clause gives its time to "every check of either store that reads no Q value". Two stops that read no Q value sit outside or at the edge of that scope:
  - The crosswalk table's md5 hold. It decides which reaches are read, so a script naturally reads the table first, and the plan's Phase 5 bullet puts the hold first. But the registered text does not, and a crosswalk rerun on another machine (another sf or GEOS) leaves a table whose md5 is not the committed report's. A script that checks provenance at the end stops after every yearly value is decoded.
  - A daily-store Q chunk that does not answer 200. A script that scores the yearly store and then reads the daily store for the plumbing check stops after the yearly values are decoded. The daily store is dense, so a 404 needs a chunk zarr did not write (an all-fill chunk) or a store rewrite.
  - This is round 10's F1 one step over: the fix gave the time to one named class (checks of a store) and assumed the neighbouring no-value stops share it.
  - Fix, one clause: "every check that reads no GEOGLOWS discharge value, the crosswalk table's md5 included, passes, and every Q chunk the run reads in either store has been fetched with a 200, before any Q value of either store is decoded."
  - Accepted-tradeoff scale: a stop before any value, unless a script orders these after the yearly decode; low.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits"); code-check.md "A fix lands in one of two callers that share a harness"

No other finding.

## The walk: from each number back to the bytes (round 10's tables, re-walked)

Key: R = registered, F = finding above, acc = accepted tradeoff. Rows new this round are marked *.

### Path A: a reach's 1981-2010 depth

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| A1 | one version of the bucket | R provenance (md5s; yearly `.zmetadata` and river_id held to the crosswalk report) | Q chunks need no tie to the crosswalk | yes |
| A1a | which metadata copy the guards read and the decoder uses | R: `.zmetadata`, standalone copies `identical()` | — | yes |
| A1b | the decoder reads the bytes the guards parsed | R provenance (yearly) | a second read of the daily `.zmetadata` moves only d | yes; daily toward stop through the plumbing check |
| A1c | one parse is one description | R: `rp_geo_json()` refuses a repeated name at any depth | yajl and json-c differ only by a repeated name | yes (closed); probed: escaped and NUL-escaped repeats stop, raw NUL, BOM, `#`, bare `NaN`, trailing content stop in both, comments and lone surrogates read alike |
| A1d* | `rp_geo_json()` parses the fetched copy the decoder opens | — (the function also takes a URL or JSON text) | `path` is the mirror's copy | not stated; the crosswalk passes local copies, and a divergent second fetch needs a rewrite inside one run (yearly: also the md5 hold). Negligible |
| A2-A3 | `.zarray` dtype, shape, fill; order, filters, compressor, separator | `rp_geo_zarray()` | — | yes; `$` partial matches only on an absent key with a longer sibling, and every such case found stops (GDAL refuses a missing order or compressor; a wrong separator leaves the chunk absent, then fill, then missing) |
| A4-A5 | `.zattrs` dims, CF attributes | `rp_geo_zattrs()` (allow list, read by name) | — | yes |
| A5a | when the metadata checks run | R: before any Q chunk of either store | — | yes |
| A5b | when the coordinate checks run (stamps, calendar, repeats, daily river_id, store md5s) | R: before any Q chunk of either store | — | yes (closed) |
| A5c* | when the no-value stops outside "either store" run (the crosswalk table's md5) | — | the table is checked when read | **Open, F1 (toward stop, after discharge)** |
| A6, A6a | fill parse, round, null refused | `rp_geo_fill()` via `rp_geo_zarray()` | — | yes |
| A6b | "this is Q" by `identical(dtype, rp_geo_dtype)` | `rp_geo_zarray()` | a Q call uses the default dtype | acc (toward stop) |
| A7-A8 | chunk fetch whole, 200, decode from those copies | R 252-256 | — | yes |
| A7a* | when a chunk's 200 is known, against the other store's decode | — | both stores' chunks fetched before either is decoded | **Open, F1 (toward stop, after discharge)** |
| A9, A9a | float32 fill test; negatives stop | `rp_geo_missing()`, `rp_geo_mean()` | — | yes, acc |
| A10 | river_id index pairing | R 240-243 | the script's index arithmetic is right | stated, not re-read from the decode; a script error, not a choice the rule leaves open. A wrong chunk index leaves the decoder an absent chunk, which stops; a wrong column inside a fetched chunk does not, and the plumbing check catches it only where the two stores' reads differ |
| A10a | river_id decode: dtype, attributes, chunks | R, `rp_geo_rid_*` | — | yes |
| A10b | river_id's `fill_value` | — | no LINKNO equals it | acc (toward stop) |
| A11-A13 | time pairing, stamp decode, year | R | time's attributes honoured | yes: any shift of origin or unit breaks "1 January of each year 1940-2024" (leap placement differs between origins), so a decode that ignores them stops |
| A14-A18 | missing, mean, DSContArea, depth, environment | as round 9 | — | yes |

### Path B: own-years error

Path B is A over a subset of 1981-2010, so A's rows carry over and nothing is new.

### Path C: the plumbing check

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| C1-C2 | reaches checked, y | `rp_geo_plumbing_pick()` (table only), path A | — | yes |
| C3 | daily metadata: copy, parse, timing | R ("in both stores"), `rp_geo_json()` | — | yes |
| C4-C5 | daily stamps; daily river_id, same values and order | R, timed before any Q chunk | — | yes (closed) |
| C5a* | daily Q chunks' 200 against the yearly decode | — | fetched before the yearly values are decoded | **F1 (toward stop)** |
| C6-C7 | d, negatives, missing, the bound | `rp_geo_daily_mean()` | — | yes (stops after daily values are read, inherent to the check) |

### Path D: each gauge's pick

| # | Step | Registered by | Assumption | Registered? |
|---|---|---|---|---|
| D1-D5 | location, projection, lines, units, distance | as round 9 | — | yes |
| D6 | LINKNO in the store's river_id | R (river_id decode pinned, metadata parsed by `rp_geo_json()`) | — | yes; membership never chooses among candidates, so a mis-decode only stops |
| D7-D9 | DSContArea, eligible, pick, report | `rp_xwalk_eligible()`, `rp_xwalk_pick()` | — | yes |

### Paths E and F

Nothing new is open in either.

## Summary

- Round 10's two fixes close what they were written for. `rp_geo_json()` holds against every parser divergence probed; no case lets jsonlite and GDAL read one name differently while the guard passes.
- The walk finds one open item, two instances, toward stop (F1): the no-value stops outside "checks of either store" (the crosswalk table's md5) and the daily store's chunk 200s have no time against the yearly decode. Either can force an Amendment 2 only if a script orders it after the yearly values are decoded.
- Nothing open in the walk can move a pick or a scored value. The one row that could (A10, a script's index error inside a fetched chunk) is a script defect against a pairing the rule already states, not a choice the rule leaves open.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

F1 is inside round 10's fix (the timing clause named "checks of either store"), toward stop only. No BC reach and no GEOGLOWS discharge had been read, so the fix re-registers Amendment 1.

- F1: fixed, one clause. Every check that reads no GEOGLOWS discharge value, the crosswalk table's md5 included, passes, and every Q chunk the run reads in either store has been fetched with a 200, before any Q value of either store is decoded.
- A1d (negligible): registered all the same, `rp_geo_json()` parses the fetched local copy the decoder opens.

## How the loop ended: the enumeration

Rounds 8-11 walked every path from a number the rule scores or decides on back to the bucket's bytes: reach depth (A), own-years error (B), plumbing y against d (C), the pick (D), eligibility (E), the unit set (F). Round 11's re-walk (the table above) left four rows open: A1d, A5c, A7a and C5a. None could move a pick or a scored value; A5c, A7a and C5a were toward stop, after discharge. The clause and the words above close each one, checked against the text at this commit:

| Row | Open assumption | Closed by (rule text) |
|---|---|---|
| A1d | `rp_geo_json()` parses the copy the decoder opens | "parsed by rp_geo_json() from the fetched local copy the decoder opens" |
| A5c | the crosswalk table's md5 is checked before decoding | "the crosswalk table's md5 included) passes ... before any Q value of either store is decoded" |
| A7a | both stores' chunks are fetched before either is decoded | "every Q chunk the run reads in either store has been fetched with a 200, before any Q value of either store is decoded" |
| C5a | the daily chunks' 200 comes before the yearly decode | the same clause |

The other rows of paths A-F are registered (rounds 8-11's tables). Nothing open in the walk moves a pick or a scored value. The amendment's review ends here. The crosswalk script's review is a later round on this branch.
