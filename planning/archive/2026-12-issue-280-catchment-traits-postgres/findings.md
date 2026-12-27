# Findings — Backlog move 33: The catchment traits in Postgres (#280)

## Issue context

**If we do it:** the catchment traits per segment load into Postgres in their own `catchment` schema, so fresh and SQL readers join them by segment. **If we never do:** they are read through `wet_segment_traits()` or duckdb only.

Order: `planning/backlog.md`, move 33. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 32 has merged: that move publishes the dataset, its reader and the example tree this move's test reads.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 33, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 38: the catchment traits in Postgres

**Why here:** one change to the loader serves the one dataset with no time column. `wet_timebase()` gains a named no-time case keyed on the unit word `segment_traits` (the tests rename the dataset's first part), its stop kept for every other word; the load drops its time term; the id column is named for the dataset rather than found by pattern; and a test runs on move 32's example tree. The table is `catchment.fwa_v1_segment_traits`, as `wet_dataset_table()` derives it, and each loaded part is recorded in `catchment.wet_load`. The loader is called `wet_db_load(conn, catalog, dataset, ...)`; a second load of the same parts replaces them, leaving the row count and the load table's rows unchanged. Move 32's test that the loader refuses this dataset flips, the loader's roxygen ("published discharge", a key with a time column) is rewritten, and the sentence move 32 writes in `CLAUDE.md` saying the loader does not load it yet is corrected. It was filed by move 32, so it joins a move other than that one. `R/wet_db_load.R`, `R/wet_segment_monthly.R` and `R/wet_catalog.R` are on the discharge publish guard's exclusions, so no segment table is rebuilt; but `R/wet_db_load.R` and `R/wet_catalog.R` are in the air temperature build's code list, and all three are in the catchment build's, so an edit to them refuses either tree's upload while it is built and not uploaded.

**Touches:** `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_traits.R`, `man/wet_db_load.Rd`

**Decided at the gate:** stored data, the owner's: the table's key (proposed: scenario, forcing, source and `linear_feature_id`); whether it lands after both the air and the catchment trees' uploads, or reruns both builds with it.

| issue | title |
|---|---|
| #274 | wet_db_load() for the catchment traits, a dataset with no time column |



## Member #274 (batch 38)

**If we do it:** the catchment traits per segment load into Postgres beside the discharge tables, so fresh and SQL readers can join them by segment. **If we never do:** they are read through `wet_segment_traits()` or duckdb only.

Filed by move 32 (#270), which publishes `catchment/fwa/v1/segment_traits` and its reader but leaves the loader alone. Placed nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it.

## Problem

`wet_db_load()` loads a dataset with a time column only. `wet:::wet_timebase()` (`R/wet_segment_monthly.R`) stops on any last word of the dataset ID but `monthly` and `daily`, and the load filters on that column (`month IN (...)` or `doy IN (...)`), keys the table on it and `period`, and requires exactly one `*_feature_id` column. `catchment/fwa/v1/segment_traits` has no time column and two id columns (`linear_feature_id`, `watershed_feature_id`), so it is refused before anything is fetched (a test in #270 holds that).

## Proposed approach

- One named no-time case in `wet_timebase()` for this dataset (its stop kept for every other word), the load's `where` with no time term, and the id column named for the dataset rather than found by pattern.
- The table keyed on `(scenario, forcing, source, linear_feature_id)`; `catchment.wet_load` records each loaded part, as `discharge.wet_load` does for the discharge tables (the load record sits in the table's own schema).
- `R/wet_db_load.R` and `R/wet_catalog.R` are in `scripts/air_publish_lib.R`'s `air_code_files`, so an edit to either refuses the upload of the air tree while it is built and not uploaded: land this after that upload, or rerun the air BUILD with it. The same holds for the catchment tree move 32 builds, whose code list names `R/wet_db_load.R`, `R/wet_segment_monthly.R` and `R/wet_catalog.R`.

## Done when

- `wet_db_load(conn, catalog, "catchment/fwa/v1/segment_traits", groups = ...)` loads one group's rows into `catchment.fwa_v1_segment_traits`; a second load of the same parts replaces them, leaving the row count and `catchment.wet_load`'s rows unchanged; and a test on the example tree holds it.



## Exploration (2026-12-05, at origin/main 283b6655)

- `R/wet_db_load.R`: `wet_timebase(dataset)` is called before any fetch; the filter is `<time col> IN (...)` plus `pick` and groups terms; the id column is `grep("_feature_id$", names(cols))`, refused unless exactly one; the key on create is `(scenario, forcing, source, <id>, <time col>, period)`; the `pick` duplicate check and the annual partial index already test for a `pick` column. The air tree is refused by prefix before `wet_timebase()`.
- `R/wet_segment_monthly.R`: `wet_timebase()` switches on the table name's last `_` word (`monthly`, `daily`) and stops otherwise. Its other callers (`wet_segment_sources()`, `wet_segment_read()`, `wet_segment_pg()`, `wet_segment_parts()`) receive only the discharge IDs their exported wrappers fix, so a no-time return reaches none of them. `scripts/discharge_publish_lib.R`'s `publish_part_prepare()` (lines 127, 145) calls it too, with discharge IDs only (found by the plan review).
- The traits parts (`wet_traits_cols`) carry `linear_feature_id` and `watershed_feature_id`, `watershed_group_code`, no `pick`, no `period`, no time column; one part per group, `code` = the group, so `wet_parts_groups()` already selects a group's part.
- The example tree (`wet:::wet_traits_example()`, from `inst/extdata/traits_example.csv`): groups AAAA and BBBB, forcing `ERA5-Land`, source `wet_upstream`, scenario `historical`.
- Live load tests use `local_fwapg()` (`tests/testthat/helper-fwapg.R`: skips on CI and without a database) and rename the dataset's variable to a throwaway `wet_test_<letters>` schema, dropped on exit.
- Code lists: `scripts/air_publish_lib.R`'s `air_code_files` names `R/wet_catalog.R` and `R/wet_db_load.R`; `scripts/segment_traits_lib.R`'s `trait_code_files` names `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`; `scripts/discharge_publish_own.R`'s `publish_own` (the discharge guards' exclusions) names `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, so no segment table is rebuilt.
- Both trees are built and not uploaded: `data/checks/air_publish_2025.txt` and `data/checks/segment_traits_768876badf.txt` end "could not read … manifest.json"; both manifests answered HTTP 403 to an anonymous GET on 2026-12-05.
- Docs naming the scope: `CLAUDE.md` (catchment paragraph: "`wet_db_load()` does not load it yet (#274)"), `research/catchment_traits_segments.md` (header Issues line), `research/discharge_publish.md` §Postgres (describes the discharge tables only).
- NEWS: the release commit renamed `# wet (development version)` to `# wet 0.9.0`, so the next bullet opens a new development heading.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Guard mutations (2026-12-05, Phase 1)

Each mutation applied to the branch's code, `test-wet_db_load.R` run in full with fwapg reachable, the files restored and checked with `cmp` after:

| mutation | red |
|---|---|
| 1 no-time case keyed on the last word `traits` | the unit test (`watershed_traits` admitted) |
| 2 keyed on the full ID `catchment/fwa/v1/segment_traits` | the unit test (`wet_test_x/`) and the live traits load |
| 3 the id column found by pattern again | the live traits load (two id columns) and the missing-column test |
| 4 the time term only when `keep` is partial | the group-only discharge subset, word for word |
| 5 `keep <- months` for a no-time dataset | the live traits load (whole load's subset `NA`) |
| 6 the missing-id stop removed | the missing-column test |

`diff` in this shell is a wrapper over `git diff`; compare with `cmp`.

## Verification (2026-12-05)

- `devtools::test()` in full, `NOT_CRAN=true`, fwapg at 127.0.0.1: 755 tests, 0 failed, 5 skipped (none in `test-wet_db_load.R` or `test-wet_segment_traits.R`, whose 16 and 6 tests all ran).
- `pkgdown::check_pkgdown()`: no problems. `devtools::document()`: only `wet_db_load.Rd` rewritten.
- lintr on the four changed files, against a worktree of origin/main, by file, linter and source line: the branch adds three `object_usage_linter` hits in `test-wet_db_load.R` on `wet_traits_cols` and `wet_traits_example`, which the installed wet (0.7.3) lacks, the same class main already carries in `test-wet_segment_traits.R`; a fourth, on a bare `skip_if_not_installed()` in a helper, fixed with `testthat::`.
