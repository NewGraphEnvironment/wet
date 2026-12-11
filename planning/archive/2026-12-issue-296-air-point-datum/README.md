## Outcome

Each air temperature tree segment's point (the midpoint that picks its ERA5-Land cell) is now taken to degrees by the datum step the catchment tree pins, `trait_point_pipeline` (EPSG:1188, no shift), which `scripts/air_publish.R` sources from `scripts/segment_traits_lib.R`, now in `air_code_files`. Left to PROJ, the database's PostGIS applied the US Washington–Oregon HARN grid, so the point, and near a cell edge the cell, depended on the database image (#283). The build gained a point check (sf from the line's WKB, seeded 2,000, within 1e-7 degrees), records `trait_point` in the manifest and report (the receipt keeps `"midpoint"`, as the catchment's does), and `scripts/air_point_compare.R` counts what the pin moved against the set-aside build. The air tree was rebuilt before its first upload, so no published point changes. Review learned that each guard must be run against both outcomes: the comparison first accepted the unpinned tree as "after", then, once held to its manifest's point label, refused a correct zero-move result by an equal-digest test (removed) and did not refuse a failed report (added). Findings: `research/air_temperature_segments.md` ("What pinning the point moved"); the follow-up (the constant's comment, and the two trees' points compared once both are published) is #302.

## Measurement

- The BUILD at cb9767d6 passed every check; parts md5 97d7eeea to 5d56e3b1; 2 h 51 min (1 h 19 min recorded before with the cube cached; this run likely refetched cube files).
- `data/checks/air_point_compare_2025.txt`: 92,881 of 4,907,441 points moved (1.89 %; 92,208 over 1e-7 degrees), all south of 49.4637 N, the largest 2.481e-5 degrees (2.27 m), in 17 watershed groups; 8 segments changed cell (FRCN 1, KETL 3, LFRA 2, PARK 1, SQAM 1), none changed status, no used cell added or removed. #283's sample said about 2 %, south of 49.46 N, up to 2.3e-5: the province's largest is a little over.
- Parts: `cell_daily` 76 of 76 byte-identical; `segment_cell` 229 of 246, the 17 changed being the comparison's 17 groups.
- The point check: 2,000 equal to sf, largest 8.5e-14 degrees; replayed on the old points, 37 of 2,000 differ (largest 1.876e-5), so it fires on the unpinned SQL.
- Station check: only the archive's growth moved it (342 to 344 stations; one more placed, one more not); the 14 stations in another cell than their segment's are the same 14.
- Review: six `/code-check` rounds (1 clean; 2: 1 finding; 3: 3; 4: 2, inside round 2's fix; 5: 2 prose; 6: 1 prose), ended by enumeration (`review-enumeration-phase1.md`, `review-enumeration-branch.md`).

## Evidence

`data/logs/296/air_publish_build_*`, `data/logs/296/air_point_compare_*`, `data/logs/296/air_station_check_*` in the main checkout's `data/`; the set-aside tree under its `data/publish/_pre296/`.

## Owed

- The air tree's upload stays the owner's, after the bucket policy for `air_temperature/*` opens; it then uploads this build (`WET_PUBLISH=1` from the default branch after the merge, where the committed report names this build and `git diff <built_at> HEAD -- <air_code_files>` is empty: check that diff before merging, after `git fetch`). Mark #283 done by hand once that upload holds the pinned points
- Delete `<WET_DATA_ROOT>/publish/_pre296/` by hand once the upload has verified

Closed by: the pull request for branch 296-backlog-move-39-the-air-tree-s-segment-p
