# Code review, round 2 (branch for #308)

## Checklist read

- code-check-python.md: in full (nothing in this diff uses Python; no finding applies).
- code-check-r.md: headings read, not the whole file: "`match()` treats NA as a matchable VALUE" (full section), and by index line only the sections on testthat, `identical()`, `sum`/NA handling, `paste()`, `system2()` and duckdb, none of which turned up a defect. The remaining headings of the 300 KB file I did not open.
- code-check-shell.md: index only for the `git show` / `system2` rows; `report_live_md5()` checks the exit status through `attr(x, "status")` and reads the output as lines, so no further section was opened.
- code-check-spatial.md: index only; the diff does no raster, GDAL or terra work, and the one sf call (the point recomputed) is unchanged.
- code-check.md: Mechanisms "A guard that fails toward pass" read in full, plus the index lines of the other Mechanisms; I did not read the rest of the 420 KB file.

## Probes made

Run in a detached worktree copy of HEAD, removed afterwards; nothing in the checkout was edited and no script that writes data/checks was run.

- The three changed test files pass as they stand (test-air_publish_lib.R 39, test-air_point_compare_lib.R 52, test-segment_traits_lib.R 106 passing; none failing, erroring or skipped).
- Planted defects in `apc_trees()`, `apc_trees_ok()` and `trait_check_points()`, each run against its test file. The test fails (1 to 4 failures) for each of these:
  - exact inequality of the points dropped;
  - the `is.na(d)` term dropped from `differs`;
  - `na.rm` added to the `over` count;
  - the group condition, the `only_air` condition or the `only_catchment` condition dropped from `apc_trees_ok()`;
  - `only_catchment` forced to 0;
  - the duplicate-id check or the NA-id check dropped from `apc_trees()`;
  - `trait_check_points()` with the NA term dropped (this one errors as well, in `trait_check_line`), with its tolerance changed in value or in comparison, with `compared` taken from the wrong frame, or with the unguarded `max(d)`.
- Mutations that survive, none a defect in the shipped code:
  - Dropping `cmp$both > 0L` from `apc_trees_ok()`. It only matters for two empty frames, which the script cannot reach, because it refuses a tree with no `segment_cell` part.
  - Dropping `na.rm = TRUE` from the `group_changed` sum. It only matters for an NA `watershed_group_code`, which no test carries. The expression as written is correct for NA codes: one-sided NA counts as differing, both NA as equal.
- Edge inputs to `apc_trees()`:
  - Integer against double ids match correctly.
  - A NaN id is caught by `anyNA`.
  - Repeated group codes are not a key and are not refused.
  - A NaN or NA coordinate counts as differing at every tolerance, and the largest difference then reads from the other pairs.
  - Two empty frames give `ok` FALSE, through the `both > 0L` term.
- Can `scripts/segment_point_trees.R` pass while a tree is not the one its report names? I found no path. The whole manifest's digest is held to the `live parts md5` of the report as committed at HEAD. The report is refused if it holds a FAIL or does not name exactly one md5. The dataset's parts are verified by a HEAD request, size and ETag against the manifest. Only the four columns are read, from the same hrefs. The report is written before the non-zero exit, as the header says. A failed `git show` stops the script. The two live md5s printed in data/checks/segment_point_trees.txt equal those in the "The live build" lines of data/checks/air_publish_2025.txt (line 360) and data/checks/segment_traits_768876badf.txt (line 300).
- Wiring in scripts/segment_traits.R: `geo` is ordered by id and `mid` follows `sfc`, which follows `geo`, so the recomputed frame's ids line up with its points. `back[match(pt_ids, ...)]` gives an NA row for an id the stored table lacks, which `trait_check_points()` counts once (NA difference). `compared` is `length(pt_ids)` as before. I could not run the script here (it needs fwapg and the province run).
- Round 1's merged datum-shift comment above `trait_point_pipeline` in scripts/segment_traits_lib.R: its figures agree with data/checks/air_point_compare_2025.txt (92,881 of 4,907,441 = 1.9 %; northernmost moved point 49.4637 N; largest 2.481e-05 degrees, 2.27 m). The matching research text in research/catchment_traits_segments.md ("all south of 49.464° N", "2.48e-5") is consistent with it.
- Prose claims checked against the reports:
  - 4,907,441 segments in both trees, none in one only, none with a changed group, none differing, largest difference 0: data/checks/segment_point_trees.txt.
  - "published on 2026-12-15" for both trees: the research Status lines, and the commit "Record the live air-temperature and catchment-trait builds" dated 2026-12-15.
  - Both trees' files in `air_code_files` and `trait_code_files`: scripts/air_publish_lib.R line 33 and the test that derives the trait list.
  - The CLAUDE.md, research/README.md and research/temperature_network_model.md edits say what the code and reports say.
- Not checkable here: the HTTPS reader timings (research/catchment_traits_segments.md, 2026-12-19), which the text states are not tracked by any report, and the "byte-identical on a rerun" of the new report, which needs the network and a write to data/checks.

## Findings

## Clean
No issues found.

index, diff and changed files read from file
