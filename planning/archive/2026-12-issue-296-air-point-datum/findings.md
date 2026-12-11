# Findings — Backlog move 39: The air tree's segment point, pinned as the catchment tree's (#296)

## Issue context

**If we do it:** each air tree segment's point is made with the datum step pinned, as the catchment tree's is, so a segment's point, and so its cell near a cell edge, does not depend on which PROJ grids the database image ships. **If we never do:** about 2 % of segments, all south of 49.46° N, take a point up to about 2 m away on a database that holds the US Washington–Oregon HARN grid, and the air tree's cells depend on the image it was built on.

Order: `planning/backlog.md`, move 39. Run `/planning-init <this issue>`: one phase, one PR. Move 32 landed the constant (PR #287); it can start now.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 39, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 41: the air tree's segment point, pinned as the catchment tree's

**Why here:** `scripts/air_publish.R` is in the air build's code list, so the edit meets the air tree built and not uploaded: one air BUILD rerun before the upload, or one republish after it, and the report counts the segments whose cell moves. Each air tree segment's point (the midpoint that picks its ERA5-Land cell) is made through one constant both trees read. Today `ST_Transform(..., 4326)` applies the US Washington–Oregon HARN grid where the database holds it. Filed by move 32, so it joins a move other than that one; it was first folded into move 33, which was already built (PR #290, batch 38 alone, merged only after both trees' uploads), so it is a move of its own.

**Touches:** `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R`, `research/air_temperature_segments.md`, and the air build's two check reports for 2025 (its publish report and its station check)

**Decided at the gate:** where the one constant lives (`scripts/segment_traits_lib.R`, where move 32 landed it, or a file both builds read, which enters both code lists, so an edit to it refuses the catchment tree's upload while that tree is built and not uploaded); before the air tree's upload with a BUILD rerun, or after it with a republish.

| issue | title |
|---|---|
| #283 | Pin the air tree's segment point datum step, as the catchment tree does |



## #283 (the batch's one member)

## Problem

`scripts/air_publish.R` makes each segment's `point_x` and `point_y` (the midpoint that picks its ERA5-Land cell) with `ST_Transform(..., 4326)`, leaving the NAD83 to WGS 84 step to the database's PROJ. Where the database's PROJ holds the US Washington–Oregon HARN grid (`WO`, shipped by common PostGIS images' proj-data), it applies that grid to points whose area of use meets the grid's: about 2 % of segments, all south of 49.46° N, moved by up to 2.3e-5 degrees (about 2 m). Without the grid (sf on PROJ 9.5.1 with no network grids, for one), the step is EPSG:1188's no shift, as it is everywhere else in BC. So the published point depends on which grids the database image ships.

Found by #270's midpoint check: the Albers midpoints from PostGIS and sf agree to 2.3e-10 m over a 24,443-segment sample; only the transform differs.

## Proposed

Make the air tree's point as #270's catchment tree now does: `ST_TransformPipeline(..., trait_point_pipeline, 4326)` with the EPSG:1188 no-shift pipeline (one constant both trees read), so the two trees give one segment one point on any database.

`scripts/air_publish.R` is in `air_code_files`, so the edit refuses the upload of the air tree already built: land it before that upload with an air BUILD rerun, or after it with a republish. Cell assignment can move only for a segment whose point sits within 2 m of a 0.1° cell edge; the BUILD's report would show how many.

Relates to #270 and #237.



## Exploration, 2026-12-06

- The air tree is built and not uploaded: `data/checks/air_publish_2025.txt` names wet b2de756e, parts md5 97d7eeea, and cannot read its live manifest. The catchment tree likewise (`data/checks/segment_traits_*.txt`, wet 930a3e36), built on the machine with the full province run.
- `scripts/air_publish.R` lines 204-212: the point SQL, `ST_Transform(ST_LineInterpolatePoint(ST_Force2D(geom), 0.5), 4326)`. `scripts/segment_traits.R` lines 216-230: the pinned form, the pipeline quoted with `DBI::dbQuoteString()`; lines 340-353: its sf point check at a seeded 2,000 segments, 1e-7 degrees.
- `scripts/segment_traits_lib.R` sources standalone (`Rscript --vanilla`, `sys.source`): 40 objects, `trait_point` and `trait_point_pipeline` among them; its `tb_*` references are inside function bodies.
- `tests/testthat/test-air_publish_lib.R` "the upload guard's file list is what the build reads" derives sourced files from `source("scripts/...")` lines in `scripts/air_publish.R` and `scripts/air_publish_lib.R`, so a new source line enters the expected list by itself.
- `air_check_cells()` recomputes cells from the stored `point_x`/`point_y`, so it holds whatever the point is; `scripts/air_station_check.R` reads the stored point from the parts, so it reruns unchanged.
- Probe, this machine's fwapg: 2,000 LFRA midpoints, `ST_Transform` against `ST_TransformPipeline(..., trait_point_pipeline, 4326)`: 889 differ, largest 2.257e-5 degrees. The grid is applied here.
- Build time with the cube cached: 1 h 19 min (`research/air_temperature_segments.md`); run logs of the first builds under the main checkout's `data/logs/237/`.
- Move 33's pull request edits `R/wet_db_load.R`, in `air_code_files`, and merges only after both trees' uploads (`planning/backlog.md`), so it does not meet this rebuild.

## Phase 1, 2026-12-07

- `data-raw/air_example_data.R` and `inst/air/` need nothing: the example tree takes fixture points (`air_fixture_points()`), not the database's, and its manifest's source provenance carries no `point` (the plan review read both; unchanged here).
- Probe before the BUILD: on 3,000 LFRA segments, the pinned SQL's point against sf's `st_line_sample()` and `st_transform(pipeline = trait_point_pipeline)` from the line's WKB: differing 0, largest 7.8e-14 degrees.
- `air_check_points()` first counted an NA point as NA rather than as differing (`sum(!(d <= tol))` over NA): the unit test caught it; it is now `sum(is.na(d) | d > tol)`. The catchment build's own `chk_point` has the same expression, but there a missing id is counted apart and `pmax()` of two finite stored and recomputed points is never NA in practice; not touched (its file is in `trait_code_files`).
- Lints: `scripts/air_publish.R` 11 against origin/main's 11, the same classes; `scripts/air_publish_lib.R` 1 against 1; the new files carry only `object_usage_linter` on names the scripts source (`air_id`), as the build does.

- Code-check, Phase 1: round 1 Clean; round 2 found the compare script would accept the unpinned tree as "after" if run before the rebuild (now held to each manifest's point provenance, and equal digests refused; shown firing on the tree in place before the rebuild, writing nothing); round 3 found the per-group table missed changes with no point moved, a one-sided NA cell unasserted, and the parse test blind to `st_transform (` (all fixed). Round 2 also measured, on the old tree, the sf point check failing 37 of 2,000 (largest 1.88e-5 degrees), so it fires on the unpinned SQL.

## Phase 2, 2026-12-07

- The BUILD at cb9767d6 (crate 0.25.0, the old build's 0.22.0; cd 0.6.13; fwapg 5d50cc1) passed every check, the point check among them (2,000, largest 8.52651e-14). Only the point line, the `segment_cell` bytes (153,351,131 to 153,351,360), the new check line and the parts md5 (97d7eeea to 5d56e3b1) moved in its report; statuses, groups, cells used and every `cell_daily` line are unchanged. 2 h 51 min (05:56 to 08:47 UTC), against 1 h 19 min recorded with the cube cached.
- Part md5s, old manifest against new: `cell_daily` 76 of 76 identical; `segment_cell` 229 of 246, the 17 changed being the 17 groups the comparison lists.
- `data/checks/air_point_compare_2025.txt`: 92,881 of 4,907,441 points moved (1.89 %; 92,208 over 1e-7), northernmost 49.4637 N, largest 2.481e-5 degrees, 2.27 m; 8 cells changed (FRCN 1, KETL 3, LFRA 2, PARK 1, SQAM 1), no status changed, no used cell added or removed. #283 said about 2 %, south of 49.46 N, up to 2.3e-5 (its 24,443-segment sample): the province's largest is a little over.
- The point check's own sample (seed 296, 2,000) replayed against the old points: 37 differing, largest 1.876e-5, so on the old tree the build would have failed it (recounted from the two trees' parts, the new points standing for sf's, which agree to 8.5e-14).
- Station check: every change is the archive's (342 to 344 stations, list md5 38fd4a8c to f3697501): one more placed (315; 301 sharing their segment's cell, 26,148,978 values equal), one more not placed (10BE001, area ratio 0.88). The 14 stations listed in another cell are the same 14 with the same cells and distances: the pin moved none.
- Logs: `<WET_DATA_ROOT>/logs/296/air_publish_build_*`, `air_point_compare_*`, `air_station_check_*`.
- Set-aside: `<WET_DATA_ROOT>/publish/_pre296/air_temperature/fwa/v1/` (segment_cell, manifest, receipt).

## Errors Encountered

| Error | Resolution |
|-------|------------|
