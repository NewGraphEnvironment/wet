# Review round 5 (#296): the whole branch, code, reports and prose

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". About 150 headings not read.
- code-check-shell.md: no heading read (the diff has no shell; its one `git show` goes through `system2()`, covered under code-check-r.md).
- code-check-spatial.md, by heading: "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions" (the pipeline axis-order caveat; the target here is EPSG:4326, but the source is east/north and the build's own check came out at 8.5e-14 against PostGIS while the replay on the old points found 37 of 2,000 off, so sf returned lon/lat). About 110 headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (tables skipped).

## Findings

- **[severity: fragile]** research/catchment_traits_segments.md:28 — the sentence this diff edited keeps "about 2 % of segments, all south of 49.46° N, moved by up to 2.3e-5 degrees (about 2 m)", while the comparison this branch commits measured the same shift over the whole population: largest 2.481e-5 degrees (2.27 m), northernmost moved point 49.4637 N (data/checks/air_point_compare_2025.txt), which research/air_temperature_segments.md:47 now states. The 2.3e-5 and 49.46 come from #270's 24,443-segment sample (planning/archive/2026-12-issue-270-*/README.md: "up to 2.27e-5 degrees, all at latitude 48.42–49.46"), so the catchment file states a sample's maximum as the population's, and the two research files now give different maxima for one shift on one FWA build and one pinned constant. **Mechanism:** a sample's figure carried forward as the population's (a compression that drops "over a sample"), left standing beside the population measurement that supersedes it. **Where it reaches:** research/catchment_traits_segments.md:28 (free to edit: research/ is in no code list); tests/testthat/test-air_publish_lib.R:198, the comment "one point moved by the HARN grid's largest shift" over a 2.3e-5 plant (the test still discriminates; only the comment is wrong); scripts/segment_traits_lib.R:20-21, the constant's comment ("up to 2.3e-5 degrees", "south of 49.46 N"), frozen by the accepted decision until #302, whose body lists only the "the air build reads it" sentence, not this figure. Either qualify the catchment sentence as the sample's or give the population's figure, and add the lib comment's figure to #302's body. research/README.md:21 ("south of 49.5° N") and CLAUDE.md ("south of about 49.5° N") hold.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:3 — "both trees give one segment one point" is written as a fact; it holds by construction (identical `ST_LineInterpolatePoint(ST_Force2D(geom), 0.5)` and one `trait_point_pipeline` in scripts/air_publish.R and scripts/segment_traits.R:223-224), but it has not been measured: the two trees were built on different databases, and #302's body records the comparison as still to do ("count the segments that differ (expected: none)"). A release note reader takes it as checked. Say what the code guarantees ("both trees make a segment's point the same way, with one constant") until #302 counts it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found. Checked and holding:

- Every number in the prose against its source: 92,881 moved = the per-group rows' sum; 92,208 over 1e-7; 1.9 % (92,881 / 4,907,441 = 1.89 %); 17 groups; 8 cells in FRCN 1, KETL 3, LFRA 2, PARK 1, SQAM 1; northernmost 49.4637 < 49.464; 2.48e-5 deg, 2.27 m; 8.5e-14; status counts unchanged in data/checks/air_publish_2025.txt (own 4,864,743, moved 41,734, no_data 962, outside 2), consistent with "none changed status"; 13,613 used cells unchanged.
- The two manifests, read with `wet_catalog()`: cell_daily 76 of 76 parts identical by md5, segment_cell 229 of 246, the 17 differing being exactly the 17 groups the comparison lists; row counts equal in all 322; no part missing either side.
- The station report: the 14 "station cell" lines identical to origin/main's, 47 to 1,463 m; 315 + 29 = 344, 314 + 28 = 342, 301 + 14 = 315; "FAIL" absent from both reports.
- Old figures (97d7eeea, 300 of 314, 342, "midpoint along its line", "still take that step unpinned") left nowhere in research/, CLAUDE.md, README.md, vignettes/ outside the deliberate "build before" sentences.
- No file in air_code_files changed between cb9767d6 and HEAD, nor on origin/main since the merge base, so the upload guard holds for the committed build after a merge (NEWS.md will need its heading merged with origin/main's new `# wet 0.11.1`).
- scripts/segment_traits_lib.R defines only `trait_*` names at top level and calls nothing, so sourcing it after air_publish_lib.R overrides no air name.
- Both test files pass (`NOT_CRAN=true`, test-air_point_compare_lib.R 23 passed, test-air_publish_lib.R 39 passed, 0 failed, 0 errors).
- No host, machine label, port or env file in tracked text; planning/active/task_plan.md's `WET_PGHOST=127.0.0.1` is the loopback address the repo's own CLAUDE.md already gives as generic advice.

index, diff and changed files read from file
