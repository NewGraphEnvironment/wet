# Code check, round 1 (#280, #274)

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md: by heading. Read "`paste()` with a zero-length argument returns length ONE, not zero" (the new `where` builder pastes a possibly empty `c()`), and checked the diff against the indexed rules on `nzchar(NA)`, "Postgres row order is never fixed unless the query fixes it", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words", "A `skip_if_not()` skips only its own `test_that()` block" and "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". About 150 headings not read in full (no shape of theirs in the diff).
- code-check-shell.md: no heading read in full (the diff has no shell).
- code-check-spatial.md: no heading read in full (the diff touches no spatial code).
- code-check.md: the prose of the `## Mechanisms` H3s "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property" and "Verification that reads its own output" read in full; the rest by index line ("Zero-length, empty, and unset are three different things" checked against the empty `where`).

## What was checked

- `where` for a no-time load with no groups and no `pick_only`: `paste(c(), collapse = " AND ")` is `""` (length one), and the `nzchar(where)` branch drops the `WHERE`; a timed load always carries the time term, so the stored subset string of a discharge load is unchanged (pinned by the new group-only discharge test).
- `subset` for a whole traits load: `keep` and `tb$values` are both `NULL`, `setequal()` is TRUE, so `subset` is `NA` and the comment carries no subset (tested).
- `tb$col` NA reaches no `if()` on the traits path: line 195 short-circuits on `"pick" %in% names(cols)`, and the `pick` duplicate check is skipped (no `pick` column).
- `wet_timebase()`'s other callers (`wet_segment_sources()`, `wet_segment_read()`, `wet_segment_db()`, `wet_segment_parts()`, `scripts/discharge_publish_lib.R`) only ever pass discharge datasets, so the new NA return reaches none of them.
- `wet_dataset_id_col()` gives the same column the old `_feature_id$` grep found for every discharge dataset (`segment_*` parts carry only `linear_feature_id`, `watershed_*` only `watershed_feature_id`), and is called after the air tree's refusal.
- `wet_parts_groups()` selects traits parts by their four-letter group code, so the roxygen's "the catchment traits' parts do too" holds; the named-group check reads `watershed_group_code`, which the traits carry.
- Key uniqueness: one row per FWA segment, one part per group, one scenario, forcing and source in the province tree's keys (`scripts/segment_traits_lib.R:341`), so the primary key on `(scenario, forcing, source, linear_feature_id)` cannot collide.
- Prose: CLAUDE.md, NEWS.md, both research files, the roxygen and `_pkgdown.yml` each hold against the code (table name, key, `catchment.wet_load`, group loads holding only those groups, months and doys unused, discharge filter, key, subset and comment unchanged, "tested on the bundled example tree").
- Ran, in a detached scratch worktree with `devtools::load_all()` against the local fwapg: `test-wet_db_load.R` (16 tests, 0 failed, 0 skipped, 0 errors, 87 expectations) and `test-wet_segment_traits.R` (0 failed, 0 skipped, 0 errors, 28 expectations).

## Clean

No issues found.

index, diff and changed files read from file
