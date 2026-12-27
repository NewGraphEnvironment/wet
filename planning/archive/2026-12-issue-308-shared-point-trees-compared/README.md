## Outcome

Move 42 (batch 48 and batch 57). `scripts/segment_traits_lib.R` now says in its header and on `trait_point_pipeline` that the air build sources the constant from it and that an edit to the file stales both published trees, with the province's measured shift (92,881 of 4,907,441 segments, 1.9 %, none north of 49.4637 N, up to 2.481e-5 degrees); its point check became `trait_check_points()`, which matches sampled segments by id and counts a missing or NA recomputed point once (the build script's inline count turned an NA into NA, and `trait_check_line()` then errored on it). `apc_trees()` and `scripts/segment_point_trees.R` read the two live trees side by side, each tree's parts digest held to the live build its tracked report names: 4,907,441 segments in both, none in one tree only, the same watershed groups, every `point_x` and `point_y` exactly equal. The catchment reader was timed over HTTPS and written into its research file in place of the promise; the research files, the network model's table and `CLAUDE.md` now say both trees are published; `research/discharge_publish.md`'s Issues list gained #274. The code-check loop ran three rounds: round 1 found one comment holding two figures for one quantity (fixed), rounds 2 and 3 were clean.

## Measurement

- The two published trees' points: 0 differing of 4,907,441 at every tolerance (exact, 1e-9, 1e-7 degrees); the report is byte-identical on a rerun. The comparison takes about 75 s (two manifests, 492 HEAD requests, 4.9 million rows read from each tree).
- The catchment reader over HTTPS, 2026-12-19: about 0.7 s for one segment, 0.8 s for the 32,472 segments of BULK, 0.4 s for the 2,382 of a small group (medians of three repeats in one R session); a first call in a fresh session, which includes DuckDB's `INSTALL httpfs`, 1.7 s. These vary with the connection, so no report tracks them; they are written into `research/catchment_traits_segments.md`.
- Each planted defect (the old inline count, an `apc_trees()` that ignores NA or exact inequality, the script's old inline count back) turned its tests red.

## Evidence

`data/checks/segment_point_trees.txt`; `review-round1.md` to `review-round3.md` and `review-verdict.md` in this directory.

## Owed

- Each tree's next republish reruns its BUILD first (the lib is in both code lists: the catchment build needs fwapg and the province run, the air build cd and the cube): note both in the archive README's `## Owed`; nothing is rebuilt in this move, and the wired point check in `scripts/segment_traits.R` is first run by the catchment tree's next BUILD

Departures from the backlog row's touches (`scripts/segment_traits.R`, `tests/testthat/test-segment_traits_lib.R`, `research/temperature_network_model.md`, `research/README.md`) are named in the pull request, which carries `Fixes #308`, `Fixes #302`, `Fixes #249` and `Fixes #344`; row 42 of `planning/backlog.md` is ticked after the merge.

Closed by: the pull request for branch 308-backlog-move-42-the-shared-point-said-in
