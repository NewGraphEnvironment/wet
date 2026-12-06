# Code-check round 12: scripts/geoglows_crosswalk.R and Amendment 1's two re-registrations (#267)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. Read closely: "A guard that fails toward pass" ("Where the guard sits", "Provenance, and repair"), "A proxy is not the property" (its "fetch the authoritative copy" sentence), "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Written data outlives the fix", "One fact derived twice". No heading under "Rules that stand alone" applies, so none was read.
- code-check-r.md, by heading (10 read): "`download.file(quiet = TRUE)` never tells you the HTTP status", "A URL handed to a reader goes through R's 60 s connection timeout", "`on.exit()` at a script's top level never fires", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "`identical()` on two reader results tests the reader, not the file", "`sort()` and `order()` collate by `LC_COLLATE`", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "`curl`'s `timeout` handle option drops the fraction of a second", "`readBin(size = 4)` returns NA for exactly 2^31", "`ifelse()` with an all-NA test returns a logical vector". About 115 others not read: none names a tool, shape or pattern the diff uses.
- code-check-spatial.md, by heading (9 read): "A GeoPackage is a SQLite database, and that leaks in three ways", "The same leak reaches R and OGR SQL", "`sf::st_read()` promotes a mixed POLYGON/MULTIPOLYGON layer", "`sf::st_make_valid()` rewrites geometry that was already valid", "`st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings", "A GDAL failure partway through `sf::st_read()` returns the rows read so far", "sf and terra can link different GDALs", "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step", "`pdist::pdist()` loses centimetres at projected coordinates". The others were not read.
- code-check-shell.md: no heading applies (the diff's shell is two `system2()` calls, covered by the R heading), so none was read.
- Probes, read-only, in a scratch directory; nothing in the repository was edited but this file, and no Q chunk was read, decoded or fetched:
  - `NOT_CRAN=true` test_file: 22 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 of the rule are a byte prefix of the file at a5e867c (cmp); the last commit touching the rule is 38c4320e, the script's `amend_commit`.
  - The two cached tables (keys 22d0eac052 and 7f6c0a5bbd, before and after b322e938) are `identical()` on the ten canonical columns.
  - vpu-boundaries.gpkg (read with sf, s2 off): no unit spans more than 180 degrees of longitude, so no antimeridian wrap reaches the projection; every gauge lies inside 704, 705, 801 or 804 in lon/lat except four coastal small basins (08GA047, 08HB048, 08HE007, 08HF013), 1.8-8.6 km from 704 and all "no candidate". Every gauge's own unit is among the units read.
  - For the 217 matched reaches, the streams files' DSContArea equals the model table's exactly (read-only SQLite on the GeoPackages).
  - The mirror's `.zmetadata` agrees with the "As seen before registration" paragraph: Q `<f4`, fill "NaN", river_id `<i4` in one chunk (fill null), time's calendar "proleptic_gregorian". The fetch log and run logs agree with its timeline (first run 17:47Z stopped on the `.zarray` order; streams_704 fetched 18:00Z, read and stopped on its CRS, before 38c4320e at 18:02Z; streams_705 onward fetched after it).

## Findings

- **[severity: fragile, low; moves no pick and no value]** scripts/geoglows_crosswalk.R:206-215 and 323-325, 349-352, against the rule's Provenance (scripts/runoff_products_rule.R:363-366) and metadata clause (211-222). The run reads six bucket objects the report does not name with an md5:
  - The four standalone copies it fetches and parses: the store's root `.zgroup` and `.zattrs` (GDAL opens the store by `.zgroup`), `river_id/.zarray` and `river_id/.zattrs`. Provenance registers that "every bucket object a run reads is named in its report with its md5", excepting only a store's chunks of one array. The "Inputs" block names nine: vpu_boundaries, model_table, zmetadata, the river_id chunk digest and five streams files.
  - Q's `.zarray` entry: line 214 reads its shape from `.zmetadata`, but the loop at 206 fetches no standalone `Q/.zarray`. The metadata clause registers that "for each such entry of Q and river_id the standalone object ... is fetched too", and the run stops unless the two are the same. The shape check decides nothing in this script.
  - Fix: add the four standalone keys (and `Q/.zarray` if line 214 stays) to `inputs` by bucket key. Or drop lines 214-215, which the scoring run repeats under the full Q checks.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": a rule stated in a comment is not an enforced rule)

- **[severity: fragile, low; toward stop in every path found but one, which the plumbing check catches]** scripts/runoff_products_rule.R:367-371 with scripts/geoglows_crosswalk.R:109-117. The tie the Provenance paragraph claims, "so the reaches matched and the store scored are one version", rests on the scoring run's `.zmetadata` and river_id md5s equalling the crosswalk report's.
  - `get_key()` never refetches a key already in the mirror, and the scoring run is planned to use the same mirror (task_plan Phase 5: "through `fetch()`"). It will then read the crosswalk's own copies of `.zmetadata` and `river_id/0`, so the hold passes by construction whatever the bucket now holds.
  - Its Q chunks are new keys, fetched weeks later from the live bucket. Nothing ties the Q chunks to the river_id they are paired with by index.
  - The silent path: the yearly store is rewritten with river_id reordered and the same shape, dtype and compressor, while the daily store is not. The daily river_id, fetched fresh, still equals the mirror's yearly river_id, and each yearly value is paired with the wrong reach. Only the plumbing check (5 reaches, 0.5 %) would see it.
  - Every other rewrite probed stops: a new year changes Q's chunk size, so the decode under the mirror's metadata fails; a changed compressor or fill fails the decode or the guard; a daily store rewritten the same way breaks the "same river_id" stop.
  - This is round 11's row A1 ("Q chunks need no tie to the crosswalk"), whose assumption holds only if both are read from one bucket version.
  - Fix, before any Q value is read (a re-registration, or a sentence the scoring run implements): the scoring run checks each live object's single-part ETag (= md5) for `.zmetadata` and `river_id/0` with a HEAD, against the report's md5s, in the same run that fetches the Q chunks; or it refetches both rather than reading the mirror.
  - **Rule:** code-check.md "A proxy is not the property" ("at an irreversible write, every guard reads the live target, its ETag or an explicit 404, never ... a local file ... standing in for the live object"); code-check.md "Verification that reads its own output"

No other finding. No script choice the amendment leaves to nobody moves a pick (enumeration below). The rule guard (byte prefix at a5e867c, bytes equal at 38c4320e, clean tree over `code_paths` and data/checks) fails toward stop on every path: `git show` failure stops, a short or different file stops, and an untracked report stops (run 5's log shows it firing).

## Re-registrations reviewed (what each assumes a neighbouring step reads)

- `rp_geo_meta_same()`: the decoder (GDAL, `USE_ZMETADATA` default) reads `.zmetadata`, so the standalone copy matters only as a check that it describes the same object, and an object's name order carries no meaning. The comparison keeps array order (dimensions), separates `{}` from `[]` (named versus unnamed `list()`) and integer from double, and keeps `null` members. Every divergence it admits is one neither reader can see. Closed.
- `rp_xwalk_merc_lonlat()`: `st_coordinates()` returns EPSG:3857 metres east and north as stored, with no axis swap, and the closed form gives WGS 84 lon/lat, which the next step takes as GRS80 lon/lat under the existing one-datum clause. The test holds it to PROJ's EPSG:3857 inverse within 1e-8 degrees. vpu-boundaries stays EPSG:4326-only (`proj_sfc(merc = FALSE)`), as registered. Closed.

## Terminating enumeration: Amendment 1's crosswalk clauses against the script

| # | Clause (rule line) | Script line(s) | Status |
|---|---|---|---|
| C1 | location from STATIONS LATITUDE/LONGITUDE of HYDAT rp_release (271) | 66 (release = rp_release), 170-179 | done |
| C2 | a gauge without one stops (272) | 174-177 (not in STATIONS), 180-182 (NA) | done |
| C3 | not the FWA snap (273) | 171 (HYDAT only) | done |
| C4 | NAD83 taken as one datum with WGS 84; sf_project rp_xwalk_lonlat -> rp_xwalk_albers, longitude first (280-284) | 183 (gauges), 139 (lines, polygons) | done |
| C5 | distances in metres on BC Albers (273-274) | 187-188, 154, 269, 273 | done |
| C6 | a streams file declares 4326 or 3857, any other stops (274-279) | 132-135, 267 (`merc = TRUE`) | done |
| C7 | 3857 to lon/lat by rp_xwalk_merc_lonlat() (276-278) | 138 | done |
| C8 | 4326 coordinates as read (275) | 137 | done |
| C9 | units: vpu-boundaries.gpkg declares 4326 else stop, projected as the lines are (285-287) | 238, 245 (`merc = FALSE`) | done |
| C10 | within rp_xwalk_unit_m by st_is_within_distance on polygons as read, none repaired (287-291) | 246 (no make_valid or buffer) | done; line 249's stop for a gauge with no unit is an extra stop, toward stop, which did not fire |
| C11 | a line of an unread unit is not a candidate (291-292) | 260 (loop over `units` only) | done |
| C12 | unit number from the one field named VPUCode or vpu, case aside (292-293) | 240-242 (the file's field is `VPU`) | done |
| C13 | stops: more than one layer; neither or both fields; a number twice; a streams file not in the bucket (293-296) | 122-126 and 239; 241; 243; 261 via 104 | done |
| C14 | each streams file holds one layer (296-297) | 263 | done |
| C15 | candidates by st_distance, projected point to projected line, radius included (298-301) | 273, 282 | done |
| C16 | narrowing only by a test keeping every line within the radius (301-303) | 269 (radius + 10 m) | done |
| C17 | river_id is LINKNO (303-304) | 264-265, 272 | done |
| C18 | DSContArea of the model table by LINKNO, m2, km2 = /1e6 against cal$area_km2 (305-309) | 285-292, 165 | done (the streams files' own DSContArea is the same at all 217 picks) |
| C19 | stops: LINKNO missing from the model table or the store's river_id; the model table holds a LINKNO twice; a LINKNO more than one feature across the files read (309-312) | 289-291; 294-297; 288; 278-279 | done |
| C20 | eligible by rp_xwalk_eligible(), bound included (313-314) | 303 (inside rp_xwalk_pick) | done |
| C21 | pick by |log ratio|, then distance, then river_id (315-317) | 303 | done |
| C22 | no candidate or none eligible: not scored; the second reported with ratio and distance of the first by the pick's order (318-320) | 303-307, 374-381 | done |
| C23 | one reach may serve two gauges (321) | no de-duplication; 372 counts them (0) | done |
| R1 | `.zarray` and `.zattrs` read from `.zmetadata`, parsed by rp_geo_json() from the local copy the decoder opens (211-217) | 201-202; GDAL opens `file.path(mirror, zs)` at 224-225 | done |
| R2 | a repeated JSON name stops (216-217) | rp_geo_json() at 202 and 208 | done |
| R3 | each standalone copy of a river_id entry fetched; stop if absent or not the same (218-223) | 206-210 | done for river_id |
| R3q | the same for each Q entry read (218-220) | 214 reads Q/.zarray's entry; no standalone fetch | **open, finding 1** |
| R4 | river_id passes rp_geo_zarray(dtype = rp_geo_rid_dtype) and rp_geo_zattrs("river_id", rp_geo_rid_attrs) (235-237) | 212-213 | done |
| R5 | every river_id chunk fetched whole and present (237-238) | 216-220 (200 required, 104) | done |
| R6 | Q is [85, 6,838,900] (239) | 214-215 | done (shape only; the other Q checks are the scoring run's) |
| R7 | river_id holds no id twice (245-247) | 235 | done |
| R8 | river_id index pairing, never re-sorted (247-249) | 232 (`ncvar_get` in index order), used for membership only at 294 | done |
| P1 | every bucket object read named in the report with its md5 (363-364) | 323-325, 350 | **open, finding 1** (root `.zgroup`, `.zattrs`, `river_id/.zarray`, `river_id/.zattrs` not named) |
| P2 | a store's chunks of one array: count and md5 of "key md5" lines, radix, newline-joined (364-366) | 194-197, 324, 351-352 | done |
| P3 | each chunk's md5 in the fetch log (366) | 102-103 | done (river_id/0 at 17:47:59Z) |
| P4 | the table identified by its canonical text md5, printed by the committed report (367-369) | 315-322, 382 | done: the text carries station, area_km2, lon, lat, status, river_id, area_reach_km2, ratio, dist_m and unit, everything the scoring run takes; DSContArea is carried as km2, recovered x 1e6 within an ulp |
| P5 | the report prints the `.zmetadata` and river_id chunk md5s the scoring run holds to (369-371) | 323-324, 350 | done |
| P6 | so the matched reaches and the scored store are one version (371) | 109-117 (mirror never refetched) | **open, finding 2** (a registered-text gap the scoring run inherits) |
| K1 | sys.source into new.env(parent = baseenv()), and every rule name called from there (373-377) | 64-65; every `rp_*` use is `rp$` (grep: the only bare `rp_` names are the local `rp_dir`) | done |
| G1 | rule guard: byte prefix at a5e867c; equal at the amendment's commit; clean tree (script's own guard) | 50-62, 69-71 | done, fails toward stop |

Open rows: R3q and P1 (finding 1) and P6 (finding 2). Neither can move a pick or the crosswalk table's text. P6 matters to the scoring run, which is not built yet.

## Not findings, recorded

- The matched ratios differ by processing unit, systematically. The median DSContArea / A_FWA at the 217 picks is 1.011 in 704, 1.079 in 705, 0.910 in 801 and 0.928 in 804. The nearest-in-area ratio is about 0.86 for 07E and 07F, and about 1.15 to 1.18 for 08C and 08D.
- That is why 89 gauges have no eligible reach, most of them in the Peace and the north coast. The streams files' DSContArea equals the model table's, and the joins are right (704 centres on 1.0), so this is the product's area by TDX-Hydro region, not the script. It may deserve a sentence in the research file.
- `system2()` passes the mirror and temp paths unquoted (224-225). A data root containing a space would stop the GDAL step, toward stop.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Neither finding can move a pick or the table's text; both are fixed. No GEOGLOWS discharge value had been read, so finding 2's fix re-registers Amendment 1.

- F1, provenance listing: fixed in the script. The root `.zgroup` and `.zattrs`, `river_id/.zarray` and `.zattrs`, and `Q/.zarray` and `.zattrs` are each fetched on their own and held to their `.zmetadata` entry by `rp_geo_meta_same()`. Each is listed in the report with its md5. Q's metadata passes `rp_geo_zarray()` and `rp_geo_zattrs()` here as well; the scoring run checks it again.
- F2, the one-version tie read from the mirror: fixed in the rule. The scoring run fetches the yearly store's `.zmetadata` and river_id chunks again from the bucket, in the run that fetches the Q chunks and not from an earlier copy, and stops unless their md5s are the crosswalk report's. PR 2 implements it.

Enumeration rows R3q, P1 and P6 are closed by these; the other 36 rows of the table above were registered and implemented as read.
