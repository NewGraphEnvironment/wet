# Code check, round 2 (#280, #274)

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md: by heading, against the index lines whose shape the diff uses: "`paste()` with a zero-length argument returns length ONE, not zero", "A database driver's value is not a base R type — and it fails twice", "Postgres row order is never fixed unless the query fixes it", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". The rest (about 150) not read in full: no shape of theirs in the diff.
- code-check-shell.md: no heading read in full (the diff has no shell).
- code-check-spatial.md: no heading read in full (no spatial code in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` read, table rows skipped; "Rules that stand alone" by index line.

## What was checked, beyond round 1

- Rollback of a refused traits load: the schema creation, the first-time `dbCreateTable`, the scenario `DELETE`, the COPYs and the `wet_load` record all run inside one `dbWithTransaction()`; Postgres DDL is transactional, so a refusal (named group with no rows, row count, primary key) leaves both tables as they were.
- A traits load whose `groups` name a group with no part: with at least one other named group having a part, `wet_parts_groups()` keeps that part, the load runs, and the named-group check refuses after the record is written, so the record rolls back with the rows; with no named group having a part, the load stops before the transaction opens. No `wet_load` row survives either way.
- Type round-trip through RPostgres 1.4.10's COPY path, probed in a TEMP table on the local fwapg: doubles (`0.1+0.2`, `pi*1e-7`, a 17-digit negative), integer NA, character NA and the empty string all come back `identical()`. The crate 0.24.0 schema declares `linear_feature_id` and `watershed_feature_id` as `integer` (as in the discharge schemas), the rest double or string, so the created table's column types match the example's.
- Existing tables from an earlier wet: the discharge key, filter string (`month IN (...) AND pick AND watershed_group_code IN (...)`, the same text as the old `sprintf`), subset, comment and partial index are unchanged; `wet_dataset_id_col()` returns the one `*_feature_id` column each discharge schema carries (`watershed_monthly` carries only `watershed_feature_id`). No earlier wet could create `catchment.fwa_v1_segment_traits` (it refused the tree).
- `wet_timebase()`'s NA return reaches no other caller with the traits ID (`wet_segment_*` readers and `scripts/discharge_publish_lib.R` pass discharge IDs only); `catchment.wet_load` has no other reader in `R/`.
- Whether the tests can pass with the feature broken: a primary key holding a time column or `period`, a key on `watershed_feature_id`, a non-NA subset for a whole load, or `months` not ignored each fail the new traits test; the refusal test for a missing feature ID column would fail under the old grep (the call would reach `dbQuoteIdentifier(NULL, ...)`, whose error does not name `linear_feature_id`).
- Staleness of pending uploads: `R/wet_db_load.R` is in `air_code_files` and both changed R files are in `trait_code_files`, so after this merge both trees' `WET_PUBLISH=1` would refuse; neither changed on main since the builds (b2de756e, 930a3e36). The plan's decision 2 (a) already holds the merge until both uploads, so this is not a finding.
- Prose: CLAUDE.md, NEWS.md, both research files, the roxygen (table names, key, `<id>` by unit, `catchment.wet_load`, group loads, months and doys ignored) and `_pkgdown.yml` hold against the code; the new example is inside `\dontrun{}`, and the research file says the province tree is not yet uploaded.

## Clean

No issues found.

index, diff and changed files read from file
