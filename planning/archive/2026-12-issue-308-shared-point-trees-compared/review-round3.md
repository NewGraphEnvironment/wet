# Code check, round 3 (#308)

## Checklist read
- code-check.md: the index in full; the full text of "One fact derived twice" (Mechanisms) and the headings the diff touches by name ("A guard's scope, escape hatches, and remedies", "Verification that reads its own output") by index line only. Not read in full: the other Mechanisms prose, the Rules that stand alone, Security and the Spreadsheets sections (about 420 KB in all; nothing in the diff uses them).
- code-check-r.md: the index in full; no section body read beyond the index lines for the `identical()`, `match()` NA, `paste()` zero-length and testthat `tolerance` headings, which the diff's tests and `apc_trees()` use (checked by running the tests and by reading the code, not by reading the section text).
- code-check-shell.md, code-check-spatial.md: index only (the diff has no shell and one sf/duckdb read path already covered by the air build).
- code-check-python.md: index only (no Python).

## Findings
## Clean
No issues found.

What was checked, so the round can be audited:
- The three test files (`test-air_point_compare_lib.R`, `test-segment_traits_lib.R`, `test-air_publish_lib.R`) pass on the checkout, run with `NOT_CRAN=true` and nothing written to `data/checks`: 0 failed, 0 errors, 0 skipped; 52, 106 and 39 passed.
- `apc_trees()` by reading: NA coordinates count as differing at every tolerance, a missing group on one side counts once and on both sides not at all, an empty overlap gives `largest_deg` NA and `apc_trees_ok()` FALSE; its test expectations were walked by hand against that.
- `trait_check_points()` is the same shape as `air_check_points()` (matched by id, a missing id and NA both differ once); the build script's call passes `pt_ids`-ordered stored rows and `geo`-ordered recomputed rows, matched by id, so the old row-order coupling and the `max(d_pt)` NA hazard are gone.
- Copies of one fact, each checked against its source: the datum-shift figures in the lib comment above `trait_point_pipeline` (92,881 of 4,907,441, 1.9 %, none north of 49.4637 N, 2.481e-5 degrees, 2.27 m) equal `data/checks/air_point_compare_2025.txt`; research's "49.464° N", "2.48e-5" and the test's "2.48e-5" are roundings of the same figures; no old "2.3e-5 / 49.46 / about 2 %" statement survives outside tests (where 2.3e-5 is a made-up move) and archives. `trait_point_tol` and `air_point_tol` are both 1e-7, as the comment says, and the printed label "within 1e-7 degrees" in `scripts/segment_traits.R` matches (a literal, not read from the constant; true today).
- `scripts/segment_traits_lib.R` is in `trait_code_files` and `air_code_files` (`scripts/air_publish_lib.R:29-34`); `scripts/air_publish.R` sources it for `trait_point_pipeline` (line 44) without `scripts/temp_baseline_lib.R`. `scripts/air_point_compare_lib.R` and `scripts/segment_point_trees.R` are in neither list, as the CLAUDE.md sentence and both headers say.
- `scripts/segment_point_trees.R`: every name it uses exists (`air_url`, `air_id`, `air_mask_day`, `trait_url`, `trait_dataset`, `wet:::wet_catalog_files/verify/digest`, `wet:::wet_sql_in`); the "live parts md5 <32 hex>$" pattern matches exactly one line in each tracked report (`data/checks/air_publish_2025.txt:360`, `data/checks/segment_traits_768876badf.txt:300`) and neither report holds FAIL; the two digests in `data/checks/segment_point_trees.txt` equal those lines; the whole-catalog digest is taken before the dataset is subset.
- Research figures against the live manifest read anonymously: BULK part 2,181,368 bytes and 32,472 rows, LKEL 163,776 bytes and 2,382 rows, equal to "2.2 MB / 32,472" and "164 KB / 2,382" in `research/catchment_traits_segments.md`. The reader timings (0.4-1.8 s) were not re-measured.
- Not a finding, outside the diff: `NEWS.md` line 56 (under 0.13.x, a released version) still says the catchment upload "waits on anonymous reads"; the branch's research now says the tree was published on 2026-12-15. Release notes are history and the diff does not touch them.
- Round 1's mechanism (two statements of one fact that disagree): no copy in this diff disagrees with its source.

index, diff and changed files read from file
