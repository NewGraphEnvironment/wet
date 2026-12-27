# Code review, round 1 (#378)

## Checklist read

- index: the headings of the R, shell, spatial and general parts read from file, their first sentences mostly from the project instructions' copy of the same index; Python skipped (no Python in the diff)
- code-check.md: the prose of all 14 H3 under "## Mechanisms" (table and evidence rows skipped); the 27 other H3 by heading only
- code-check-r.md: the sections, in full or cut at a line length, of: a database driver's value; a value compared as `::text`; `sort()` and `order()` collate; `match()` treats NA; `tolerance` is relative (with its `Inf <= Inf` paragraph); Postgres row order; `$` partial-matches; `paste()` zero-length; a library call on a global option; `identical(-0, 0)`; `data-raw/` loads the source tree; tests that silently do not run; `skip_if_not()`; regenerated binaries. About 120 others by heading only
- code-check-spatial.md: the FWA sections (route measure, main flow edge types, lookup area, codes are not a place); the rest by heading only
- code-check-shell.md: by heading only (no shell in the diff)
- index, diff and changed files read from file

## What each token covers

| token | computed from | read by the guarded code and not covered |
|---|---|---|
| main-flow tree md5 (`sla_tree_sql`) | per segment: source, `upstream_area_ha`, local and shared area; every polygon placed on a segment | tree rows whose segment is not in the stream table (the build fails on those by its own line). The gate `case_same_tree` also rests on the lookup and on both local codes, which it does not cover: finding 3 |
| lookup md5 (`sla_lut_sql`) | per segment: its id and polygon id | the polygon's and the segment's codes, blue line and watershed key. Those are the Freshwater Atlas's own, named by the fwapg commit only. The count report does not print this md5, but holds the lookup to the published polygon on every segment |
| parts digest | key and md5 of every part | the manifest's own text and the receipt. The compare script reads only parts, and verifies each against the manifest |
| province run key (count script) | the directory's name | the content of the upstream files. The new area check holds it to 1e-12 on every polygon a `polygon` row reads; after the upload, about 3,100 of the 20,491 polygons in the case are read by no such row (findings.md: 17,386 are), so their outlet areas are held to nothing |

## What was run

- The eight test files the diff touches or bears on, with the crate copy and the local database: no failure, skip or error.
- `document()` on an exported copy: every `man/*.Rd` as committed.
- The build's own query, `trait_rows()`, `trait_conform()`, the four-worker read and the checks, taken from the script and run in memory over the whole province, with the set-aside tree's polygon traits in place of the province run (still being copied) and no part written: 53,833 rows in the case (52,280 `own`, 1,553 `partial`); tree md5 `178f5c30...` as in the 2026-12-22 report; area, shared, status and frame checks with 0 differing. The five gauges hold.
- `sac_compare()` of that result with the set-aside tree: 0 rows differ in another column, 0 outside the case; the size table and quartiles are the 2026-12-22 report's; the Bulkley's five read 1,056.04 and 881.67 km2.
- Falls: 4,053 before, 1,773 after, 362 added.
- Not run: the count script, the compare script, the parts writer in the build, the upload path. Glacier and lake cover and the pairwise check were not recomputed.

## Findings

- **[severity: bug]** R/wet_segment_traits.R:40 (and man/wet_segment_traits.Rd:62): "362 of the 1,773 are where a segment with the tree's area meets one with its polygon's" is false. 479 of the 1,773 are at such a meeting: 350 with the tree's area below and 129 above. 362 (339 and 23) is the number the rule adds; the other 117 meetings already fell before it. The research file says it correctly ("It adds 362, each where ..."). Say that 362 of them are new, each at such a meeting. The file is in `trait_code_files`, so fix it before the build.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** R/wet_segment_traits.R:54-56 (and man/wet_segment_traits.Rd:79): "`"own"` means the polygon is on the segment's own line, not that its outlet is at the segment: `area_source` says that" is false for `polygon`. That value says which area the row holds, not that the outlet is at the segment. Of the 4,328,641 rows reading `own` and `polygon`, 1,335,801 are beyond one per polygon, so they share a polygon with another such row and at least that many cannot be at its outlet. A reader would take `polygon` as "the area is at this segment". Say that `mainflow_tree` marks the segments whose polygon is coded further down the river. Same constraint: fix before the build.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** scripts/segment_traits.R:401 and 443-446: `case_same_tree` takes the tree's md5 alone as standing for everything the 53,833 / 52,280 / 1,553 counts depend on, but the case is decided by the lookup and the local codes. findings.md names two open fwapg issues that would change the lookup. A database with a mended lookup and the same tree then prints "counted apart ... FAIL" and holds the manifest back, though the build is right. It fails closed, so nothing wrong is published. Gate on `lut_md5` as well (on this database it is `1b725daa5a92306c20615d4275861e60`), and print the counts as unmeasured otherwise.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** scripts/segment_traits_lib.R, `trait_equal()` as the new `trait_check_area()` and scripts/segment_lut_area.R:343 use it: for `log_area` an infinite published value equals any number, since `abs(a - b) <= tol * pmax(1, abs(a), abs(b))` is `Inf <= Inf`. Probed: rows holding `-Inf` and `Inf` against wanted 1.5 and 2 give "compared 2, differing 0, largest difference 0 -> pass". `log10()` of a zero area is `-Inf`, so this is the value a zeroed area would take. `trait_equal()` predates the branch, and `trait_rows()` refuses a bad tree area, so today's build does not reach it; but the check is meant to stand apart from the build, and the count script has only this. Require both sides finite in the `log_area` and `cover` arms.
  - **Rule:** code-check-r.md "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"

No security issue found. Private-text check of the added lines outside `planning/` (home paths, host names, ports, tunnels, local env files, credentials): the only hits are the scripts' existing environment-variable defaults for a local database.
