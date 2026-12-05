# Code check, round 1 (#270): `git diff 05072d96...HEAD` (planning/ excluded)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); of `## Rules that stand alone`, read none in full (the headings were checked against the diff and none names a tool or shape it uses beyond those below). Headings not read in full: 23.
- code-check-r.md, by heading: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "Tests that silently do not run"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it". The index lines of "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "`on.exit()` at a script's top level never fires", "`identical()` on two reader results tests the reader, not the file", "`sort()` and `order()` collate by `LC_COLLATE`…", "Rscript reads a script as it runs…" were checked against the code (the diff handles each: `attr(x, "status")`, no top-level `on.exit`, md5 comparisons, `method = "radix"`). About 140 headings not read.
- code-check-shell.md: no section read in full; the diff's shell use is `system2("git"/"aws", shQuote(...))`, checked against the `system2` R heading above. All ~95 headings not read.
- code-check-spatial.md: no section read in full; the index lines for FWA (`fwa_streams_watersheds_lut`, side channels, main flow, measures) and `terra::project()` pipelines were checked against the build SQL and the sf check. All ~130 headings not read.

## The guard's tokens against what the guarded code reads

PUBLISH uploads only when (A) HEAD's committed report carries the line `tree parts md5 <wet_catalog_digest(cat_local)>` and `wet commit <built_at> `, fails no check, and (B) `git diff --name-only <built_at> HEAD -- trait_code_files` is empty. (B) is the token standing for "the code the build reads"; the BUILD's own `git status --porcelain -- R scripts data/checks DESCRIPTION inst/receipt` makes `built_at` a clean tree for those paths.

| What the build reads | Covered by | Verdict |
|---|---|---|
| `scripts/segment_traits.R`, `scripts/segment_traits_lib.R` (incl. the tree-count literals, the source description and citation, `trait_point_pipeline`) | B | covered |
| `scripts/temp_baseline_lib.R` (sourced whole) | B | covered |
| `scripts/wb_small_basin.R`, `scripts/temp_baseline_traits.R`, `scripts/pcic_routed_lib.R` (read by `tb_take()`) | B | covered |
| `R/` functions the scripts and taken assignments call, closed over bodies (`wet_catalog.R`, `wet_ws_fetch.R`, `wet_upstream_sums.R`, `wet_cv_folds.R`, `wet_climr_normals.R`, `wet_segment_traits.R`, `wet_segment_monthly.R`, `wet_db_load.R`, plus `wet_temp_fill.R`, `wet_donor_mean.R` from the whole sourced lib) | B | covered; checked by hand that no closure function has a formal default calling a wet function, and that no `.onLoad`, top-level `options()` or S3 dispatch exists in `R/` |
| Non-function objects in `R/` referenced by those functions | B (only when defined in a listed file) | covered today: the one constant a listed file reads from an unlisted file, `wet_air_id` (R/wet_air_daily.R), sits in `wet_db_load()`, which the build does not call. The test's derivation keeps functions only (`Filter(is.function, ...)`), so a constant added in another file and read by a closure function would not be derived. Latent, not a finding |
| `inst/receipt/catchment_fwa_v1.yaml` (via `system.file()` in `wet_receipt_write()`) | B | covered |
| **`data/checks/temp_baseline_frame.txt`** (tracked; `tb_frame_read()` reads it to pick the frame, which gates the caches and supplies the 209 stations checked) | none | **not covered**: finding 1 |
| `DESCRIPTION` (wet version written into the manifest and receipt) | BUILD dirty check only | not covered by B; the recorded version is `built_at`'s, which is true of the uploaded tree. Not a finding |
| Parts' bytes | A | covered |
| `receipt.json`, `manifest.json` bytes (provenance, sources, crate version) | A only indirectly: the report's `wet commit <built_at>` line plus the manifest's md5 of the receipt; BUILD deletes both at start and moves the manifest into place only after a passing report | adequate: the report, manifest and receipt come from one BUILD run |
| Untracked data: the province run under `wb/`, the frame rds, the glacier and lake caches, fwapg (`WET_FWAPG_COMMIT`) | named in the report and receipt; not re-read at PUBLISH | by design (the tree is uploaded as built). A changed province run changes `f_report`'s path at PUBLISH, which then refuses (fails closed) |
| Installed software: crate (conform, schema, receipt writer), arrow (parquet writer), duckdb, sf/PROJ, PostGIS/PROJ | crate version in the report; the schema held to its release tag at BUILD | by design; the uploaded bytes are the built ones |

## Findings

- **[severity: fragile]** scripts/segment_traits_lib.R:193 (with scripts/segment_traits.R:31, 86 and scripts/temp_baseline_lib.R:69–74) — `trait_code_files` omits `data/checks/temp_baseline_frame.txt`, a tracked file the build reads through `tb_frame_read()`. It decides which frame the build is held to: the build refuses unless the database's glacier and lake caches are that frame's (segment_traits.R:176), and the frame's stations are the "held equal to the baseline at every station" check the manifest's description promises. The header (line 31) says PUBLISH refuses unless "the files the build reads (trait_code_files) are unchanged since the build's commit", but if the frame report moves between the build and the upload (a rerun of the baseline frame landing on main, then merged here), the diff on `trait_code_files` is empty and the old tree uploads under a HEAD whose BUILD would check a different frame, possibly require other caches, and possibly FAIL. The derivation test cannot catch it, since it derives only code files from parsed calls. Fix: add `data/checks/temp_baseline_frame.txt` to `trait_code_files` (and to what the test derives, e.g. from `tb_frame_report`), or have PUBLISH compare the frame key in HEAD's frame report with the manifest's source provenance `frame`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other real issue found in the diff: the build SQL orders on the unique key, the PUBLISH guard and the BUILD's pre-run deletion fail toward refusal, `system2()` status is read from `attr(x, "status")`, the reader's checks and the example's duckdb dependency are guarded.

index, diff and changed files read from file
