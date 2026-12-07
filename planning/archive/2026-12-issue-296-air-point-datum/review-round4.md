# Code-check round 4 (#296)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped).
- code-check-r.md, by heading (6 read): "`tolerance` in testthat is RELATIVE…", "Postgres row order is never fixed…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "A database driver's value is not a base R type…", "`$` on a list partial-matches…", "Under `R CMD check`, tests run from a temp dir…". The other headings were not read (none names a tool or shape this diff uses beyond those).
- code-check-spatial.md, by heading (3 read): "`terra::project()` given only a CRS lets GDAL and PROJ choose…", "A shift measured on one grid is wrong when applied on another", "sf and terra can link different GDALs…". Others not read.
- code-check-shell.md, by heading (1 read): "Git plumbing calls whose default answers a different question". Others not read.

Probes, all in a detached worktree copy with the staged diff applied (removed after):
- `scripts/air_point_compare.R` with the set-aside manifest refused as expected: the new tree passed its digest hold (HEAD's report still names the unpinned tree) and stopped at its manifest point (`"midpoint"`, not `trait_point`). No report was written.
- `test-air_point_compare_lib.R` (23 expectations) and `test-air_publish_lib.R` (39) under `NOT_CRAN=true`: 0 failed, 0 errors, 0 skipped.

## What each token covers against what the guarded code reads

### `air_code_files` (PUBLISH's stale-code guard) against what BUILD reads

| read by BUILD | in the token |
|---|---|
| scripts/air_publish.R, scripts/air_publish_lib.R | yes |
| scripts/segment_traits_lib.R (`trait_point`, `trait_point_pipeline`; its top level evaluates only constants and arrow types, no file or database) | yes (new) |
| R/wet_air_daily.R, R/wet_catalog.R, R/wet_db_load.R | yes |
| inst/receipt/air_temperature_fwa_v1.yaml | yes |
| the rest of R/ (evaluated by `load_all()`) and DESCRIPTION (`packageVersion("wet")`) | no; earlier behaviour, and the build's dirty check covers both |
| the database, PostGIS's PROJ, sf's PROJ, cd and the cube, crate | no; toolchain and inputs, recorded in the manifest or accepted. With the step pinned, PostGIS's PROJ grids no longer reach the points |

Nothing the diff adds to the build sits outside the token. The derivation test picks up `scripts/segment_traits_lib.R` through its `source("scripts/` regex (the trailing comment does not stop it). That it does not follow wet calls inside that file is accepted.

### The compare's holds (`read_tree()`) against what they mean to separate

| token | computed from | what it leaves out |
|---|---|---|
| "tree parts md5" held to a report | each part's key and md5 as listed in the manifest (`wet_catalog_digest()`) | the manifest's provenance (point, wet_commit, receipt); **the report's own check verdicts** (finding 2) |
| manifest `source_provenance$cd_daily$point` | `trait_point`, the description string | `trait_point_pipeline`, the string the build actually used. A later edit to the pipeline that leaves the description alone keeps the label and still passes the hold. PUBLISH catches that edit through `air_code_files`; the compare, run once on the set-aside copy, does not. Recorded here, not filed as a finding |
| `old$md5 != new$md5` | the two parts digests | the manifests. So equal digests do not mean "one build" (finding 1) |
| segment_cell bytes | `wet_catalog_verify()` against the manifest's md5s | nothing the compare reads (cell_daily is not read) |

## Mechanism behind R2 and R3

Each check was written against the one state its author had in mind, and its token was never tested against both known answers. In R2 the digest-to-report hold was satisfied by both the pinned tree and the unpinned one. In R3a the group table and the totals counted different populations. In R3b the fixture never reached the one-sided NA cell. In R3c the parse test matched only one spelling. That is code-check.md "A proxy is not the property", tested as "A guard that fails toward pass" asks: one case that must fire and one that must not. Where this diff reaches it:

1. The compare's digest hold: fixed in R2; finding 2 is the same hold one axis over (the report's verdicts).
2. The compare's point-label hold: it separates set-aside from rebuilt; the label stands for the description, not the pipeline (table above).
3. The equal-digest refusal: finding 1.
4. The build's sf point check: a check on the same constant through two engines. Accepted; it fires on the old SQL.
5. `air_check_points()`: its tests cover a moved point, a missing id, an NA and a point inside the tolerance. Clean.
6. `apc_compare()`'s per-group table and totals: the R3a fix uses one predicate, `moved | cell_changed | status_changed`. Clean.
7. The parse test: an accepted backstop.
8. The `air_code_files` derivation test: tabulated above. Clean.
9. `apc_lines()`'s hardcoded "the build of b2de756e" label: it holds, because ee38c4e's report names wet commit b2de756e and the old tree is held to that report's digest.

## Findings

- **[severity: fragile]** scripts/air_point_compare.R:68 — `if (old$md5 == new$md5) stop("the two trees are one build: rebuild, and commit its report, before comparing")`. The parts digest covers only the parts' keys and md5s, not the manifest, so equal digests do not mean "not rebuilt". By the time this line runs, both trees have passed their report holds and their point-label holds (`"midpoint"` and `trait_point`). So both trees are different builds, and equal digests here can only mean the rebuild moved no point and changed no cell. That happens on a database whose PROJ does not ship the HARN grid: there the pinned pipeline is the operation PROJ chose anyway, every part comes out byte for byte the same, and so does the digest. In that one reachable case the line refuses a correct comparison whose answer is "0 moved". Its remedy is wrong too: it tells the user to rebuild, which changes nothing. The point-label hold is what tells the builds apart, so this line adds no protection. It does not bite on the machine named for this run, where the grid applies and points move.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/air_point_compare.R:37-41, 66-67 — `report_md5()` takes the "tree parts md5" line from the report at HEAD (and at `old_report_at`) and checks nothing else in it. The PUBLISH guard reading the same report also refuses any `FAIL` line (scripts/air_publish.R:83-84); the compare does not. BUILD writes the manifest, naming `point = trait_point`, before it writes the report (air_publish.R:340 then 415), and stops on a FAIL only after both exist (417). So a rebuild whose new sf point check failed leaves a tree, a manifest and a report. That point check is the property test that the pinned SQL is what PostGIS ran. Once that report is committed (the next BUILD's dirty check on data/checks forces commit or discard), the tree passes every compare hold. The compare would then write a report headed "the datum step pinned" for a tree whose own point check failed. A fix: refuse a report holding a `FAIL` line, as PUBLISH does.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

Index, diff and changed files read from file.
