# Task: Backlog move 39: The air tree's segment point, pinned as the catchment tree's (#296)

**If we do it:** each air tree segment's point is made with the datum step pinned, as the catchment tree's is, so a segment's point, and so its cell near a cell edge, does not depend on which PROJ grids the database image ships. **If we never do:** about 2 % of segments, all south of 49.46° N, take a point up to about 2 m away on a database that holds the US Washington–Oregon HARN grid, and the air tree's cells depend on the image it was built on.

One batch, 41, one member, #283: `scripts/air_publish.R` makes each segment's `point_x` and `point_y` with `ST_Transform(..., 4326)`, leaving the NAD83 to WGS 84 step to the database's PROJ; the catchment tree (move 32) pins it with `ST_TransformPipeline(..., trait_point_pipeline, 4326)`, EPSG:1188's no shift.

## Decided at the gate

No plan gate in this pane: a running coordinator dispatched this `park review` (its plan gate reads this file and `review-plan.md`). Both gate questions the issue names are decided here as mechanism, each with its reason:

- **Where the one constant lives: where move 32 landed it, `scripts/segment_traits_lib.R`, untouched.** `scripts/air_publish.R` sources that file after `scripts/air_publish_lib.R` and passes `trait_point_pipeline` to the SQL and to the new point check. The air build's code list (`air_code_files`) gains `scripts/segment_traits_lib.R`, as `tests/testthat/test-air_publish_lib.R` derives from the `source()` line. Why: moving the constant to a third file edits `scripts/segment_traits_lib.R`, which is in `trait_code_files`, and so refuses the upload of the catchment tree, built at 930a3e36 on the machine with the full province run and not uploaded, until a catchment BUILD rerun there. Left where it is, nothing on the catchment side moves. The cost, named in the research file: a later edit to `scripts/segment_traits_lib.R` stales the air tree as well. Checked: the file sources standalone under `Rscript --vanilla` (40 objects, `trait_point_pipeline` among them), nothing at its top level touching a database or a file. The issue's Touches list names `scripts/segment_traits_lib.R`; this plan reads it and does not edit it.
- **Before the air tree's upload, with a BUILD rerun.** The air tree is built (b2de756e, parts md5 97d7eeea) and not uploaded: its report cannot read its live manifest, and its upload waits on the bucket policy for `air_temperature/*`, which is the owner's. So the first upload carries pinned points and no republish ever changes a published point. The BUILD needs the cube cached (1 h 19 min, per `research/air_temperature_segments.md`) and fwapg, both on the machine that holds the air tree, where this worktree is. The upload itself stays where it was, the owner's, outside this move. Should the tree be uploaded before this branch's BUILD, the same BUILD then makes the republish's tree, and its PUBLISH is still the owner's.
- **This database applies the grid** (probe 2026-12-06, on the machine that holds the air tree): of 2,000 LFRA midpoints, `ST_Transform(..., 4326)` and `ST_TransformPipeline(..., trait_point_pipeline, 4326)` differ at 889, by up to 2.26e-5 degrees. So the rebuild moves points, and the comparison below has something to count.
- **The count of segments whose cell moves comes from a committed script**, `scripts/air_point_compare.R <set-aside manifest.json>` → `data/checks/air_point_compare_2025.txt`, not from the build's report: the build's report holds no path and is byte-identical on a rerun, and a comparison with the previous tree is neither. The PR body names this substitution for the issue's "the BUILD's report would show how many". The script and its tested function (`scripts/air_point_compare_lib.R`) sit outside `air_code_files`: they read the tree and make nothing in it. The report can be rerun only while `_pre296` exists.
- **The air build gains a point check**, as the catchment tree's: the midpoint recomputed with sf (`st_line_sample(sample = 0.5)` on the line as WKB, then `st_transform(..., pipeline = trait_point_pipeline)`) at a seeded sample (`air_point_n <- 2000L`, `air_point_seed`, declared in the air lib), within 1e-7 degrees. It tests PostGIS against PROJ through sf on the same constant and geometry, not whether the constant is right; the research file says so, as the catchment file does.
- **What the build records about the point follows the catchment tree's precedent** (`scripts/segment_traits.R:291`, `:299`, `:377`): the report's `point:` line and the manifest's `provenance$point` take `trait_point`; the receipt's `settings$point` stays `"midpoint"`, as the catchment receipt's is, so the two trees' receipts agree. (Plan review item 16; the draft had changed the receipt too.)
- **NEWS:** a `# wet (development version)` heading with one bullet saying no function changed and the air tree's point is pinned (the practice of NEWS 0.7.2 and 0.7.3), and `Bump: patch` in the PR body.
- **No second BUILD for reproducibility**: the research file's "a second build wrote byte-identical parts" is scoped to the build it measured (b2de756e); the new check is seeded, so a rerun should match, but this move does not spend a second 1 h 19 min to show it.
- **Once the BUILD is committed, no file in `air_code_files` changes on this branch**: a fix to one after it (from `/code-check` or review) means rerunning the BUILD. So review converges on Phase 1 before Phase 2, and Phase 3 touches no file in that list.

- **The Plan review** (`review-plan.md`, 2026-12-06) changed these phases: the compare script moved into Phase 1 (the BUILD refuses an uncommitted script), the point check's place in the build and its signature, a named seed and size, the receipt left as the catchment's, origin/main merged before the BUILD, recovery after a refused BUILD, the station-check diff attributed, the catchment research line and CLAUDE.md's coupling line, the follow-up issue, the NEWS heading, and the upload's checkout.

## Phase 1: Pin the point in the air build, and the comparison, all committed before any BUILD

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 296 296-backlog-move-39-the-air-tree-s-segment-p --batch 41` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop
- [x] `scripts/air_publish.R`: `source("scripts/segment_traits_lib.R")` after the air lib (it defines only `trait_*` names at its top level; no clash, checked by the review); the lookup's SQL takes `ST_X/ST_Y(ST_TransformPipeline(ST_LineInterpolatePoint(ST_Force2D(geom), 0.5), <quoted trait_point_pipeline>, 4326))`, quoted with `DBI::dbQuoteString()` as `scripts/segment_traits.R:223-230` does; the header comment says the datum step is pinned, and its Needs line adds sf and that the build sources `scripts/segment_traits_lib.R`
- [x] `scripts/air_publish.R`: the report's `point:` line and the manifest's `provenance$point` carry `trait_point`; the receipt's `settings$point` stays `"midpoint"`
- [x] `scripts/air_publish_lib.R`: `air_code_files` gains `scripts/segment_traits_lib.R` (comment: the point's datum step); `air_point_n`, `air_point_seed`; `air_check_points(stored, recomputed)`, each a data.frame of `linear_feature_id, x, y`: compared is the number of sampled ids, differing counts a missing id or `!(d <= 1e-7)` (NA included), largest the largest difference; returns the list `air_check_line()` formats. No sf and no `trait_*` name in the lib (the test helper and data-raw source it alone)
- [x] `scripts/air_publish.R`: between the read-back (`rm(back)`, line 233) and `DBI::dbDisconnect(conn)` (line 244), sample `air_point_n` ids from `lookup` under `withr::with_seed(air_point_seed, ...)`, fetch them as WKB ordered by id, recompute with sf and `trait_point_pipeline`, `air_check_points()`; keep only its result, whose line joins the report's checks
- [x] `tests/testthat/test-air_publish_lib.R`: the code-list test passes with the new source line (derived, not edited); `air_check_points()` passes on equal points and fails on one point moved by 2.3e-5 degrees, on a missing id and on an NA; a test over `getParseData()` of `scripts/air_publish.R`: some `STR_CONST` holds `ST_TransformPipeline(`, none holds `ST_Transform(`, and the symbol `trait_point_pipeline` appears (comments cannot satisfy or break it)
- [x] `scripts/air_point_compare_lib.R` and `scripts/air_point_compare.R <set-aside manifest.json>`: the old tree read through `wet_catalog()` on the set-aside manifest, its `segment_cell` parts verified with `wet:::wet_catalog_verify()`, its `wet:::wet_catalog_digest()` required to equal the committed report's `tree parts md5 97d7eeea...`; the new tree read from `<WET_DATA_ROOT>/publish/air_temperature/fwa/v1/manifest.json`, likewise verified; refuse unless both hold the same `linear_feature_id`s. Report: both digests; segments compared; points moved over 1e-9 degrees and over 1e-7 (the set the point check would fail at); the largest shift in degrees and in metres (a named geodesic function, rounded to 0.01 m); the northernmost moved point's latitude; `cell_id` changed; `cell_status` changed; those by watershed group; the used-cell set's change. No path or time in it. A test of the comparison function on fixture frames (one shifted point that changes cell, one that does not, one unmoved) in `tests/testthat/test-air_point_compare_lib.R`
- [x] `data-raw/air_example_data.R` and `inst/air/` need nothing (the review read both: the example takes fixture points and its manifest has no `point`); say so in findings
- [x] `lintr` per file against `origin/main` (no new lints); `devtools::test()` with `NOT_CRAN=true`; `/code-check` on everything above to a clean verdict before Phase 2; commit

## Phase 2: Rebuild the air tree and count what moved

On the machine that holds the air tree, from this worktree, `WET_DATA_ROOT` naming the main checkout's `data/`, `WET_FWAPG_COMMIT=5d50cc1`, `WET_PGHOST=127.0.0.1`; logs under `<WET_DATA_ROOT>/logs/296/`.

- [x] `git fetch -q origin && git merge origin/main` right before the BUILD, so the build commit holds every `air_code_files` change on the default branch; tree clean (the BUILD refuses an uncommitted or untracked file under `R/`, `scripts/`, `data/checks/`)
- [x] Probe fwapg with `connect_timeout = 10` and the Docker volume's free space
- [x] Set the built tree's `segment_cell/` parts, `manifest.json` and `receipt.json` aside under `<WET_DATA_ROOT>/publish/_pre296/air_temperature/fwa/v1/` (a copy), and `wet:::wet_catalog_verify()` the copy's `segment_cell` parts through its manifest before the rerun: until a BUILD passes, it is the only copy of b2de756e's segment table
- [x] Rerun `scripts/air_publish.R` (BUILD); every check pass, the point check among them. On a refusal: `git restore data/checks/air_publish_2025.txt` before rerunning (the BUILD has already removed the manifest, receipt and parts)
- [x] Rerun `scripts/air_station_check.R` on the new tree; read its diff and attribute each change: the archive's station list can have grown since 2026-11-28 (its list md5 says), and only the station-versus-segment cell list can move with the point
- [x] Run `scripts/air_point_compare.R` on the set-aside manifest; read its counts against #283's (about 2 %, south of 49.46° N, up to 2.3e-5 degrees)
- [x] Commit the three reports and the logs' prefix in findings

## Phase 3: Say what changed (no file in `air_code_files`)

- [x] `research/air_temperature_segments.md`: the point bullet (the datum step pinned, the one constant both trees read, the HARN grid as the reason); the checks section gains the point check and says what it does not test; the province counts and the station-check sentence from the new reports; the comparison's counts and that it reruns only while `_pre296` exists; "a second build wrote byte-identical parts" and the Status line scoped to b2de756e; header date, issues (#283, #296) and Produced by (the compare script and its report)
- [x] `research/catchment_traits_segments.md:28`: drop "The air tree's points still take that step unpinned (#283)" for a sentence saying both trees read the one constant (not in `trait_code_files`, so the catchment upload is unaffected)
- [x] `CLAUDE.md`'s air and catchment paragraphs: the air point's datum step pinned through `trait_point_pipeline`; `scripts/air_point_compare.R`; and that an edit to `scripts/segment_traits_lib.R` now stales both trees
- [x] `NEWS.md`: the development heading and its one bullet
- [x] File a follow-up issue naming move 39 (placed nowhere in `planning/backlog.md`; the next `/backlog-sweep` places it; filed as #302): after the catchment tree's upload, say in `scripts/segment_traits_lib.R` that the air build reads its constant, and compare the two published trees' points segment for segment
- [x] `/code-check` on the phase's diff; commit

## Owed at the end (reported, done after merge)

- [ ] The air tree's upload stays the owner's, after the bucket policy for `air_temperature/*` opens; it then uploads this build (`WET_PUBLISH=1` from the default branch after the merge, where the committed report names this build and `git diff <built_at> HEAD -- <air_code_files>` is empty: check that diff before merging, after `git fetch`). Mark #283 done by hand once that upload holds the pinned points
- [ ] Delete `<WET_DATA_ROOT>/publish/_pre296/` by hand once the upload has verified

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- The pinned SQL: the build's point check passes at 2,000 sampled segments on the province (sf with the same pipeline, within 1e-7 degrees), and the parse test refuses an `ST_Transform(` string in `scripts/air_publish.R`.
- The check can fail: its unit test fails on one point moved by the grid's shift, a missing id and an NA; on the province, the compare report's count of points moved over 1e-7 degrees is the set the check would have failed at on the old tree.
- The code list: `tests/testthat/test-air_publish_lib.R`'s derived list equals `air_code_files` with `scripts/segment_traits_lib.R` in it.
- The catchment tree untouched: `files=$(Rscript --vanilla -e 'e <- new.env(); sys.source("scripts/segment_traits_lib.R", envir = e); cat(e$trait_code_files, sep = "\n")')`, then `git diff --name-only 930a3e36 HEAD -- $files` is empty at the PR.
- The air tree uploadable from the merge: `git diff --name-only <built_at> origin/main -- <air_code_files>` is empty before the merge.
- What moved: `data/checks/air_point_compare_2025.txt`, from the set-aside tree held to its committed digest and the new one; every other check of the build and the station check still pass.
