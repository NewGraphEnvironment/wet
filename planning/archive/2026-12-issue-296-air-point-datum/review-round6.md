# Code-check round 6 (#296): round 5's fixes, the merge of origin/main, and the branch's prose

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms`, in full, with the table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness, including its merge paragraph; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice).
- code-check-spatial.md: headings, for the datum and FWA rules ("A shift measured on one grid is wrong when applied on another", "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step…", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline…").
- code-check-r.md, code-check-shell.md, code-check-python.md: headings only; the diff under review is prose, a test comment and NEWS, with no new code.
- writing.md (index): "Check that each guard covers the set its sentence names", "A number says what it is of, in the sentence that carries it", "State the version a claim holds from…".
- index, diff and changed files read from file.

## Findings

### 1. [low] A rounded-down maximum is written as an upper bound

Rule: writing.md, "Check that each guard covers the set its sentence names" (at the precision written).

Mechanism: a report's maximum is rounded to fewer significant figures, and the rounding goes down. Then the prose writes it as a bound ("within X", "up to X"), so the true maximum lies just past the bound the sentence states. In each case below the report holds the unrounded figure.

Where it reaches:
- research/air_temperature_segments.md:41: "2,000 points equal to sf's within 8.5e-14 degrees". data/checks/air_publish_2025.txt has "largest difference 8.52651e-14", which is greater than 8.5e-14. The clearest of the four.
- research/air_temperature_segments.md:47: "by up to 2.48e-5 degrees (2.27 m)". The report has 2.481e-05, which is greater than 2.48e-5. The 2.27 m is `round(max(metres), 2)` in `apc_compare()`, so it too may sit just under the true maximum.
- research/catchment_traits_segments.md:28: "by up to 2.48e-5 degrees (2.27 m)", the same figures.
- tests/testthat/test-air_publish_lib.R:197, a comment: "(up to 2.48e-5 degrees on the province)".

It matters only at the stated precision. Fix by writing "the largest 8.5e-14" / "the largest 2.48e-5 degrees (2.27 m)", or by rounding the bound up (9e-14, 2.49e-5). The caller may also accept the four as ordinary 3-figure rounding. Nothing else in the branch's prose has this shape. "All south of 49.464° N" rounds up from 49.4637 (`formatC(…, digits = 4)`, so at most 49.46375), so it holds.

No other defect. Notes, not findings:
- The NEWS merge resolution is correct. `diff <(git show origin/main:NEWS.md) NEWS.md` adds only the development heading and its one bullet, placed above `# wet 0.11.1`; main's 0.11.1 entry is byte-identical, and nothing of main's was dropped. DESCRIPTION, R/ and inst/ do not differ from origin/main, so "No function changed" holds.
- The merge brought in main's additions since the branch point (ee38c4e1..origin/main). I grepped them for the invariant's old form (`ST_Transform`, `4326`, `air_`, `trait_point`, `midpoint`). None touches the air or catchment point; main's GEOGLOWS crosswalk pins its own datum step.
- The catchment file's header still reads "Verified: 2026-12-04". Its point paragraph now cites a 2026-12-07 measurement, by its report file, `data/checks/air_point_compare_2025.txt`. The sentence names its source, so a reader can date it.

## Claims

Sources: data/checks/air_publish_2025.txt (AP), air_station_check_2025.txt (AS), air_point_compare_2025.txt (APC), scripts/air_publish.R, scripts/air_publish_lib.R, scripts/air_point_compare*.R, scripts/segment_traits*.R, git log; plus the facts the brief gives as verified.

| # | File and place | Sentence (abridged) | Verdict |
|---|---|---|---|
| 1 | air research, header Verified | 2026-12-07 for the rebuild, its checks, the station check and the comparison; 2026-11-28 the first build and the fixture | Supported (all three reports changed on the branch; git log 569a243a, ed30e47a) |
| 2 | air research, header Issues | #283 and #296, the point's datum step, pinned in move 39 | Supported |
| 3 | air research, header Produced by | adds `scripts/air_point_compare.R` → APC, and `data/logs/296/` for the rebuild | Supported (the script writes `f_report`, APC) |
| 4 | air research, Status s1 | built at wet cb9767d6, the tracked report's build, point pinned, parts md5 5d56e3b1, crate 0.25.0, cd 0.6.13, every check passing | Supported (AP line 3 and the parts md5; `grep -c FAIL` gives 0) |
| 5 | air research, Status s1 tail | not yet published; needs anonymous reads | Supported (AP: "could not read … manifest.json") |
| 6 | air research, Status s2 | the build before, b2de756e (97d7eeea; built twice, first at e461b677, byte-identical), took the database's step | Supported (given; APC "before" line; commit 1987c799) |
| 7 | air research, point bullet s1 | midpoint, `ST_LineInterpolatePoint(geom, 0.5)` in BC Albers, then to degrees by EPSG:1188, no shift | Supported (air_publish.R `q_point`: `ST_TransformPipeline(…, trait_point_pipeline, 4326)`; the pipeline is inverse aea + unitconvert, so no datum shift) |
| 8 | air research, point bullet s2 | pinned as `trait_point_pipeline`, the catchment tree's constant, in `segment_traits_lib.R`, which the build sources and lists among the files that stale it; left to PROJ, PostGIS applies HARN where its image ships it, so the point and near an edge the cell depended on the image | Supported (air_publish.R:44 `source()`; `air_code_files` has the file; APC shows 8 cell changes) |
| 9 | air research, point bullet s3 | downstream end: 141,708 segments (2.89 %), the sizing probe, before the pin | Supported (pre-existing figure, now dated as before the pin) |
| 10 | air research, checks paragraph, added clause | the point recomputed with sf from the line at a seeded 2,000, within 1e-7 degrees | Supported (air_publish.R: seed 296, n 2000, tol 1e-7, `st_line_sample(0.5)` + `st_transform(pipeline =)`) |
| 11 | air research, checks paragraph, added sentence | tests PostGIS against PROJ through sf, same step, same line; not that the step is right | Supported (both sides use `trait_point_pipeline`; geometry is read from the same table) |
| 12 | air research, checks paragraph | each shown able to fail on a mutated fixture in test-air_publish_lib.R | Supported for the new check ("the point check passes equal points and fails a moved, missing or NA…") |
| 13 | air research, province paragraph s1 | 4,864,743 own … 1,133,649,801 values; 2,000 points equal to sf's within 8.5e-14 degrees | Counts supported (AP). **"within 8.5e-14" is not: AP gives 8.52651e-14 (Finding 1)** |
| 14 | air research, province paragraph s2 | each check turned red on mutated parts (the first build's table); the point check replayed on the old build found 37 of 2,000 off by more than 1e-7 | Supported (given; the semicolon clause sets the point check apart from the first build's table) |
| 15 | air research, province paragraph s3 | all 315 placed stations, 26,148,978 values; the list grew 342 → 344; 301 share the cell, 14 neighbouring, 47–1,463 m, the same 14 as before the pin | Supported (AS; 344 = 315 + 29; 301 + 14 = 315; the extra 83,277 values = 27,759 days × 3, one station; the 14-row block is identical to origin/main's, cells included; min 47 m, max 1,463 m) |
| 16 | air research, province paragraph s4 | given a neighbour's cell at one station's segment, it failed (the first build's table) | Supported (qualified as the first build's) |
| 17 | air research, new section s1 | the script compares b2de756e (set aside, parts verified, held to its committed report's digest) with cb9767d6, segment by segment | Supported (`read_tree()`: `wet_catalog_verify`, `report_md5(git_show(old_report_at))`; the new tree is held to HEAD's report, which names cb9767d6) |
| 18 | air research, new section s2 | of 4,907,441, 92,881 moved (1.9 %; 92,208 over 1e-7), all south of 49.464° N, up to 2.48e-5 degrees (2.27 m), in 17 groups | Counts and latitude supported (APC; 92,881 / 4,907,441 = 1.89 %; 49.4637 rounds at most to 49.46375; 17 table rows, each with moves > 0). **The "up to" bound is rounded down (Finding 1)** |
| 19 | air research, new section s3 | eight changed cell (FRCN, KETL, LFRA, PARK, SQAM), none changed status, used cells unchanged, so every cell_daily part is identical and 17 of 246 segment_cell parts changed | Supported (APC rows 1+3+2+1+1 = 8; status 0; cells 0/0; the part counts are given) |
| 20 | air research, new section s4 | reruns only while the set-aside copy exists | Supported (the script takes the set-aside manifest and refuses a missing file) |
| 21 | air research, Limits, stations | 14 of 315 placed stations | Supported (AS) |
| 22 | air research, Size, build s2 | a second build of b2de756e wrote byte-identical parts | Supported as given (the first build at e461b677, the second at b2de756e; commit 1987c799). Wording only: Status s2 says the same thing more fully |
| 23 | air research, Size, build s3 | the rebuild (cb9767d6) took 2 h 51 min; not built twice | Supported (given) |
| 24 | catchment research, header Issues | #283 and #296, the air tree's point pinned with the same constant | Supported |
| 25 | catchment research, point paragraph s2 | pinned because PostGIS applies HARN where its area meets the grid, sf does not: over every segment, on a database holding the grid, 92,881 (1.9 %) moved, south of 49.464° N, up to 2.48e-5 degrees (2.27 m), from APC, the air tree, whose midpoints are the same | Counts supported (APC). "Whose midpoints are the same" holds: segment_traits.R `q_seg` and air_publish.R `q_point` take the same expression over the same table, `fwa_stream_networks_sp`. "On a database holding the grid" is correctly qualified: the measurement is from the air tree's database, not the catchment build's. **The "up to" bound is rounded down (Finding 1)** |
| 26 | catchment research, point paragraph s3 | the air tree's points use the same constant from segment_traits_lib.R; that file is in the air build's code list, so an edit stales both trees | Supported (`air_code_files`; `trait_code_files` has segment_traits_lib.R) |
| 27 | CLAUDE.md, air paragraph, insert 1 | midpoint taken to degrees by `trait_point_pipeline`, sourced from segment_traits_lib.R; an edit stales both trees, #296 | Supported (as 8 and 26) |
| 28 | CLAUDE.md, air paragraph, insert 2 | the point recomputed with sf at a seeded 2,000 segments | Supported (as 10) |
| 29 | CLAUDE.md, air paragraph, insert 3 | `air_point_compare.R <set-aside manifest.json>` writes APC, what the pin moved between the set-aside build (held to its committed digest) and the build after, segment by segment; reruns only while that copy exists | Supported (the usage line in the script; as 17 and 20) |
| 30 | CLAUDE.md, catchment paragraph | "#283; the air build reads the same constant, #296" | Supported |
| 31 | NEWS, development entry | no function changed; the air point now takes the catchment tree's pinned step, so the point and its cell near an edge no longer depend on the database's PROJ grids; both trees make a segment's point the same way | Supported (no R/ change against origin/main; a pinned pipeline needs no grid; the two queries are identical, as 25). The 0.11.1 entry is main's, unchanged |
| 32 | test-air_publish_lib.R:197, comment | "about the shift the HARN grid makes (up to 2.48e-5 degrees on the province)" | "About" holds for the test's 2.3e-5. The "up to" figure is rounded down (Finding 1) |

Public-text scan: the branch's added lines carry no host name, machine label or env file. The one `127.0.0.1` (planning/active/task_plan.md) is the generic loopback address, already accepted in an earlier round.
