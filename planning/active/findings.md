# Findings — Backlog move 42: The shared point said in the catchment lib, and the two trees' points compared (#308)

## Issue context

Move 42 of `planning/backlog.md`: batch 48 (#302, #249's last ask) and batch 57 (#344). Full body at issue #308; members' bodies at #302, #249 and #344 (none has comments).

## Explored at the park (2026-12-19)

- Both live manifests answer anonymously (HTTP 200). `air_temperature/fwa/v1`: 246 `segment_cell` parts, 153 MB, 4,907,441 rows. `catchment/fwa/v1`: 246 parts, 327 MB, 4,907,441 rows.
- One group probed (BULK, 32,472 segments): the two trees' `point_x` and `point_y` are `DOUBLE` in both, and a join on `linear_feature_id` gives 0 differing, largest difference 0. So exact equality is the expectation, and the report counts at `apc_tol` (1e-9, 1e-7) and at 0.
- `scripts/segment_traits.R` line 354 counts `sum(!(d_pt <= 1e-7))`; with one NA in `d_pt` the sum is NA. The air build's `air_check_points()` (`scripts/air_publish_lib.R:226`) counts `sum(is.na(d) | d > air_point_tol)`.
- The lib is in `air_code_files` (`scripts/air_publish_lib.R:33`) and in `trait_code_files`; `tests/testthat/test-air_publish_lib.R:223` and `test-segment_traits_lib.R:353` derive the lists from the scripts' calls.
- Province figures for the comment: `data/checks/air_point_compare_2025.txt` gives largest shift 2.481e-05 degrees, 2.27 m, northernmost moved point 49.4637 N; 1.9 % of segments moved (to be read from that report's line when written, not from #302's text).
- `research/temperature_network_model.md` lines 18, 22 and 25 say "published once anonymous reads are opened"; `research/air_temperature_segments.md` line 5 says "not yet published"; `research/catchment_traits_segments.md` line 66 promises the time over HTTPS. The catchment file's Status line already says published on 2026-12-15.
- `research/discharge_publish.md` line 3's Issues run `#266, #279, #291, #292`; #274 goes between #266 and #279.

## Errors Encountered

| Error | Resolution |
|-------|------------|
