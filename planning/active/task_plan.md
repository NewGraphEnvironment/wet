# Task: Backlog move 42: The shared point said in the catchment lib, and the two trees' points compared (#308)

**If we do it:** the file that holds the datum step both trees' segment points use says so, and a comparison of the two published trees shows each segment has one point in both; and the discharge research file's header names every issue it cites. **If we never do:** only `CLAUDE.md` and the research files say the lib is shared (since move 39's pull request, PR #306), and nobody has read the two published trees side by side; and that header's issue list stays one short.

Order: `planning/backlog.md`, move 42. One phase per batch (48, 57), one PR. The catchment tree and the air tree move 39 rebuilt were uploaded on 2026-12-15, which this move waited on.

Members: #302 (batch 48), #249 (batch 48: its last ask, the reader timed over HTTPS), #344 (batch 57).

## Decided at the gate

No plan gate in this pane: the plan was drafted by a parked-for-the-coordinator run (a mechanism fork is decided here, as the conventions say).

- **The comment goes in the lib** (not only in `CLAUDE.md` and the research files). #302 asks for it. What it changes: `scripts/segment_traits_lib.R` is in both `trait_code_files` and `air_code_files`, so each tree's next republish reruns its BUILD first; the live trees are untouched (a comment and a refactor change no output byte; the BUILDs wait for the next real change to either tree).
- **The comparison builds on move 39's point-comparison lib**: `apc_trees()` and its report lines go into `scripts/air_point_compare_lib.R` (tested by `tests/testthat/test-air_point_compare_lib.R`), and a new `scripts/segment_point_trees.R` reads both live trees. Neither is in `air_code_files` or `trait_code_files`: they read two trees and make nothing in either.
- **The NA fix goes through a lib function**: `trait_check_points(stored, recomputed)` in `scripts/segment_traits_lib.R`, matching by `linear_feature_id` as the air build's `air_check_points()` does (a missing row is an NA difference and counts once, so the script's `+ length(pt_ids) - nrow(geo)` term goes), `largest` taken with `na.rm = TRUE` (NA when all are NA), and the tolerance declared once as `trait_point_tol <- 1e-7` in the lib; `air_point_tol` is left alone. The review found the old line a hard error today (`trait_check_line` tests `x$differing == 0L` on NA), so the test asserts the count and the pass/FAIL line.
- **If the full comparison finds a difference, stop**: file an issue naming move 42, fix neither tree here, and report it as the move's result.
- **The reader's time over HTTPS is a measurement written into the research file, not a tracked report**: it varies with the connection, so a report could not be byte-identical.
- **The research files' publication wording** (#302's last bullet) is in batch 48's phase: the Status line of `research/air_temperature_segments.md`, the three "published once anonymous reads are opened" cells of `research/temperature_network_model.md`, and the sentence at `research/catchment_traits_segments.md` line 66.
- **Nothing is closed by hand**: the PR carries `Fixes #308`, `Fixes #302`, `Fixes #249` and `Fixes #344`.

## Phase 1: Batch 48, the shared point said in the catchment lib, and the two trees' points compared (#302, #249)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" origin 308 <branch> --batch 48` (T from `soul_published_tree`); anything but `FREE` for both members, build nothing of this batch and write the line under `## Open decisions`
- [x] Tests first: `trait_check_points()` counts a missing or NA difference once as a failure, passes on identical points, and gives the pass/FAIL line (`tests/testthat/test-segment_traits_lib.R`); a parse test of `scripts/segment_traits.R` (in the style of `test-air_publish_lib.R`'s point-SQL test) that `trait_check_points` is called and the inline `sum(!(d_pt` is gone, since the script needs fwapg and the province run and cannot run in this move; `apc_trees()` counts segments in one tree only, an exact (`!=`) difference count and the counts over each `apc_tol`, NA coordinates as differing, a changed watershed group, and refuses a repeated id (`tests/testthat/test-air_point_compare_lib.R`, `apc_lib()`). Prove each fails on the defect it guards (restore the old inline `sum(!(d <= tol))` and watch the NA test go red)
- [x] `scripts/segment_traits_lib.R`: the comment on `trait_point_pipeline` says the air build sources it and an edit to the file stales both trees (it is in `trait_code_files` and `air_code_files`), with the province's figures from `data/checks/air_point_compare_2025.txt` (92,881 segments, 1.9 %; north limit 49.4637° N; up to 2.481e-5 degrees, 2.27 m), cited to that report (a citation, not a parsing test); one sentence in the file header too (lines 1-7 say it is sourced after `temp_baseline_lib.R`, which the air build does not do) and the comment above `trait_code_files` (which is catchment-only); add `trait_point_tol` and `trait_check_points()` and use it in `scripts/segment_traits.R` in place of the line 354 count, dropping the missing-row term and taking `largest` with `na.rm = TRUE`
- [x] `scripts/air_point_compare_lib.R`: `apc_trees(air, catchment)` and its report lines (`apc_trees_lines()`); the header says the lib now serves two comparisons; `apc_compare()`'s stop-on-missing behaviour, `air_point_tol` and terra distances are not touched
- [x] `scripts/segment_point_trees.R`: reads `catchment/fwa/v1/segment_traits` and `air_temperature/fwa/v1/segment_cell` through `wet_catalog()` and duckdb (only `linear_feature_id`, `watershed_group_code`, `point_x`, `point_y`), as `read_tree()` in `scripts/air_point_compare.R` does: the digest of the whole catalog first (the air tree is 322 parts, `segment_cell` 246 of them), held to the `live parts md5` token of the tracked report's "The live build" line (`data/checks/air_publish_2025.txt`; the catchment report's path is the one `data/checks/segment_traits_*.txt`, the script stopping unless exactly one matches), the reports read from git at HEAD and refused if either holds a `FAIL`; then the filter to the dataset, then `wet_catalog_verify()` on the used parts (over HTTPS a HEAD request checking size and ETag, not a download: "held to its manifest md5" means that); writes `data/checks/segment_point_trees.txt` (no commit, path or time) before it exits non-zero on any difference, a segment in one tree only, or a changed group; run it and commit the report (expected: 4,907,441 segments in both, none differing)
- [ ] The catchment reader timed over HTTPS (the promise at `research/catchment_traits_segments.md` line 66, which #249's backlog entry carries; #249's body asks nothing of it): `wet_segment_traits()` on one segment and on one watershed group (BULK, 32,472 segments) and a second, smaller group from the published tree, asserting the segments returned are the ones asked for, each repeated (the first run counted separately, and saying whether it includes duckdb's `INSTALL httpfs`), written with its date and method but no machine, network or place into "Size and time", replacing the promise
- [ ] Research and `CLAUDE.md` wording for both trees being published: the Status line of `research/air_temperature_segments.md`, the cells at lines 18, 22 and 25 of `research/temperature_network_model.md` (the catchment rows and the air row), `research/catchment_traits_segments.md` (its Status line already says published); `Verified` headers dated the day written, `Issues` gaining #302 and #308, `Produced by` gaining `scripts/segment_point_trees.R`; `CLAUDE.md` names the new script and report beside the air and catchment paragraphs, says the lib comment and `trait_check_points()` exist, and lists both trees in "Published by wet" (line 111, which names only the discharge prefix); `research/README.md` rows only where a file's summary moves
- [ ] The PR body names the departures from the backlog row's touches (`scripts/segment_traits.R`, `tests/testthat/test-segment_traits_lib.R`, `research/temperature_network_model.md`, `research/README.md`) and carries `Fixes #308` with the three members' `Fixes`; row 42 of `planning/backlog.md` is ticked after the merge
- [ ] `devtools::test()` with the upload-guard tests (`test-air_publish_lib.R`, `test-segment_traits_lib.R`) green

## Phase 2: Batch 57, the discharge file's header (#344)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" origin 308 <branch> --batch 57`; anything but `FREE`, build nothing of this batch and write the line under `## Open decisions`
- [ ] `research/discharge_publish.md` line 3: add `#274` to the `**Issues:**` list in order, between `#266` and `#279`, and touch nothing else (the diff is that one token)

## Owed at the end (reported, done after merge)

- [ ] Each tree's next republish reruns its BUILD first (the lib is in both code lists: the catchment build needs fwapg and the province run, the air build cd and the cube): note both in the archive README's `## Owed`; nothing is rebuilt in this move, and the wired point check in `scripts/segment_traits.R` is first run by the catchment tree's next BUILD

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] The comparison reads both live manifests anonymously; its report names each tree's live parts digest, equal to the one the tracked live-build line names
- [ ] The comparison fails on a planted difference (a point nudged, a segment dropped from one tree, a changed watershed group, in test frames), and the report is byte-identical on a rerun
