# Code-check round 1 (#296): staged diff

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (fourteen), skipping the table rows; of the stand-alone rules, "Documentation Staleness" by index line only.
- code-check-r.md: read "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; the remaining headings (about 150) checked against the diff by index line only.
- code-check-spatial.md: read "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions"; the rest (about 120) by index line only.
- code-check-shell.md: no heading read in full (the diff has no shell; its one `system2("git", ...)` call is covered by the R rule above); about 115 by index line.

Index, diff and changed files read from file.

## The tokens against what the guarded code reads

### `air_code_files` (PUBLISH's `git diff --name-only <built_at> HEAD -- air_code_files`)

| What the BUILD reads | In the token? |
|---|---|
| `scripts/air_publish.R`, `scripts/air_publish_lib.R` | yes |
| `scripts/segment_traits_lib.R` (now sourced whole at line 44; the build uses only `trait_point` and `trait_point_pipeline`) | yes (new). Its top level is constants and `stats::setNames()` only: it sources no file and calls no wet function, so sourcing it brings in no other input. Every name it defines starts with `trait_`, so none shadows a name in air_publish.R or air_publish_lib.R. |
| wet functions the scripts call, and what those call (`R/wet_air_daily.R`, `R/wet_catalog.R`, `R/wet_db_load.R`) | yes. The diff adds no new wet call. |
| `inst/receipt/air_temperature_fwa_v1.yaml` | yes |
| sf, withr (the new point check), PostGIS's `ST_TransformPipeline`, PROJ in both | no. These are packages and machine context, as cd, crate and terra already were. The pinned pipeline is what makes the result independent of which PROJ grids each side ships. |

Derivation test (`test-air_publish_lib.R`, "the upload guard's file list is what the build reads"): it picks up `scripts/segment_traits_lib.R` through its `source("scripts/` scan of air_publish.R, and passes. It does not follow the `source()` closure into segment_traits_lib.R. If the air build later called a `trait_*` function that reaches a wet function in an R file outside the list, the test would miss it. No such call exists today, so this is not a finding.

### `tree parts md5` (scripts/air_point_compare.R `read_tree()`)

| What the compare reads | Covered by |
|---|---|
| Each manifest's part list (key, md5) | `wet_catalog_digest()`, md5 over the sorted `<key> <md5>` lines, held to the report: at `ee38c4e` for the set-aside tree (one `tree parts md5 97d7eeea…` line, which names build b2de756e) and at HEAD for the new tree. The regex is anchored, so the live-build line ("live parts md5 …") cannot match. |
| The segment_cell parquet bytes (columns read: linear_feature_id, watershed_group_code, cell_id, cell_status, point_x, point_y) | `wet_catalog_verify()` on those keys (size and md5 against the manifest), so the chain runs report digest → manifest list → file bytes |
| The manifest `id` (the dataset name comes from it) | Not in the digest. A different id leaves no segment_cell part, and the script stops. |
| cell_daily parts, receipt, provenance | Not read |

No input the compare reads is left uncovered.

## Other checks run

- In a detached scratch worktree with the staged diff applied, `test-air_point_compare_lib.R` (19 expectations) and `test-air_publish_lib.R` (39) pass, with no skips and no errors.
- The point check (`air_check_points`) counts a missing recomputed id, an NA and an Inf as differing. The sample can never be empty (2,000 out of about 4.9 M). If sf returned coordinates in the wrong axis order, the check would fail hard, not pass quietly.
- `q_geo` interpolates only integers (`format(pt_ids, scientific = FALSE)`). Both new queries end their `ORDER BY` on the unique id.
- `system2("git", ...)` in the compare script quotes its argument and reads `attr(, "status")`.
- `apc_compare` sorts with radix, refuses a repeated or missing id, a changed segment set, a changed group and an NA point. It compares cell_id NA-safely. `terra::distance(pairwise = TRUE)` returned the expected roughly 1.46 m in the test.
- The SQL-pin test checks the string constants for `ST_TransformPipeline(` and the absence of `ST_Transform(`. A `ST_TransformPipeline(` string cannot satisfy the absence check.

## Clean

No issues found.
