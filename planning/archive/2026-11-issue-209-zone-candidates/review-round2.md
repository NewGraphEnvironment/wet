# Code review, round 2 (#209, branch diff 109f78eb...HEAD, with round 1's fixes)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped); the other headings not read.
- code-check-r.md: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are". The rest not read (about 129).
- code-check-spatial.md: "`terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0"; "terra: `focal(na.rm = TRUE)` drops NA cells from the vote, so where you fill NA around a filter changes its output"; "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre"; "GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master"; "terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters". The rest not read (about 94).
- code-check-shell.md: "Git plumbing calls whose default answers a different question". The rest not read (about 74).
- Index, diff and changed files read from file.

Also done: `terra::extract()` on a coordinate matrix checked again (terra 1.9.50) to return no ID column, so `[, 1]` in the isoline step is `iso_tin`. The shipped fit's `cv_aet-cfu.rds` read locally: no held-out value is at or below 0 (minimum 32.7 mm), so the 0 km row's literal `floored 0` is right for the one fit the rule pins. The report's numbers recomputed from its own table: step ratios, A1 to A4 at each width (40 km fails A4 on nested, 18.69 - 17.62 = 1.07), the pick at 20 km (lowest headwater MAE of the three passing), the gate arms, 64 bands read of 65 and their medians (43, 60, 103 mm from the rounded columns). The rule file and `scripts/wb_small_basin_rule.R` md5s on this tree equal the report's. Every number in NEWS.md, CLAUDE.md and research/*.md checked against the report (148 to 6 mm; 30.57 against 30.72; 17.80 against 17.62; +14.3 to +16.5 %; B' +4.1 %, -11.6 to +15.5 %, 40.4 to 34.5); the WALLY counts (280 of 315) against `data/checks/wally_compare_20260717.txt`; "only 3 zones" against findings.md's zones 08, 22 and 28. #263 exists and is the refit issue.

## What each token covers (after round 1's fixes)

| token | computed from | what the guarded code reads beyond it | disclosed? |
|---|---|---|---|
| `rule_md5`, held to 5c9b0174 | `scripts/wb_zone_candidates_rule.R` | `wb_gate()` (A3, T3): a score file, so covered by `score_code_md5`; `sb_verdict_traits()`: now held below | yes |
| `sb_rule_md5`, held to 9f5a0da5 | `scripts/wb_small_basin_rule.R` | `scripts/wb_small_basin.R`'s parsed statements (`score_b`, `held_out`, `fit_predict`): not held to a commit, covered by parity 3 reproducing the seven-trait line | parity 3 is in the header |
| clean-tree guard + `code_commit` | `R`, `scripts`, `data-raw`, `DESCRIPTION` (+ `data/checks` for the guard), now for the smoke test too | `NAMESPACE` (read by `load_all()`, generated from `R/`) | no; not a finding |
| `score_code_md5` = fit `code_md5` | the score files, stations file, decision files | `fits.rds` and `cv_aet-cfu.rds` contents: held by parity 1 | yes |
| `dist_key` | zone raster md5, `zc_cap_km`, lib md5 | terra/GDAL | yes |
| `terr_key` | DEM md5, layers.tif md5, lib md5 | terra/GDAL; the DEM's identity now held to `elev`, except at mask cells where the DEM is NA (finding 1) | packages yes |
| `sample_key` | layers md5, dist and terrain file md5s, widths, lib md5, `wet_ws_sample.R` + `wet_ws_fetch.R` (holds `wet_ws_geom()`), `sample_version` | `sample_group()` in the script; fwapg group extents and polygons | yes |
| upstream key | `sample_key`, `wet_upstream_means.R`, `wet_upstream_sums.R`, `wet_ws_fetch.R` (holds `wet_upstream_irregular()`); `wet_upstream_mean.R` is only cited in roxygen | stage-4 code; fwapg | yes |
| isoline key 5176108a9b | isoline md5 + the two sampling files' md5s + `"2"`, as `scripts/runoff_products_compare.R` builds it | nothing about the surface; an edit to the two R files refuses the right surface (fails closed) | not needed |

Round 1's five fixes read against the diff: (1) NEWS.md, research/monthly_error.md and research/water_balance_method.md now say blending raises the small gauges' median (+14.3 to +16.5 %) and that the trait regression was not scored; (2) CLAUDE.md puts the DEM and zone raster under `data/` and only the isoline surface under `WET_DATA_ROOT`, as the script reads them; (3) `held_md5()` holds `scripts/wb_small_basin_rule.R` to 9f5a0da5, which is its only commit; (4) the clean-tree guard runs before `only` is used, so the smoke test refuses a dirty tree; (5) the DEM is held to `layers.tif`'s `elev` on the mask, with the hole in finding 1.

## Findings

- **[severity: fragile]** scripts/wb_zone_candidates.R:184-187 — round 1's fix (5) takes `max(abs(mask(dem, bad) - elev), na.rm = TRUE)`, so a mask cell where the candidate DEM is NA gives an NA difference that is dropped, not counted. `scripts/wb_province.R` builds the analysis mask so that every mask cell has an elevation (`bad <- sum(is.na(lay)) > 0`, with the DEM among the layers), so an NA there can only mean a DEM other than the one the run read: for example a refetch with a tile missing, equal to `elev` wherever it has a value. That DEM passes, the report prints "the DEM equals its elev there (largest difference 0 m)", and slope and solar exposure over the missing area come from `zc_fill_mask()`'s neighbour fill instead of the surface (the fill count is printed, but nothing refuses it). The zone raster's check two lines below counts NA mismatches (`xor(is.na(hv), is.na(lv))`); the DEM check needs the same count (`global(is.na(mask(dem, bad, maskvalues = TRUE)) != bad, "sum")` equal to 0) beside the value check.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** research/monthly_error.md:3 — the provenance line says of `data/checks/wb_zone_candidates_20260717.txt` "(two runs byte-identical, `data/logs/209/`)". The two runs on record (planning/active/progress.md:82-84, `zc_full_4.log` and `zc_rerun.log`) were at 872afbbb and wrote the report committed at 6e12e53e. The tracked report was rewritten at 14a21953 by a run at d93397da: it differs from the pair's output in three lines (the new check B' rule line, the new DEM line, the code commit), and no second run of it is recorded in progress.md or the commit. The scores did not move, so no number is wrong; the sentence certifies byte-reproducibility of bytes that, on the record, were produced once. Either rerun from the caches at d93397da and log the pair, or say the pair was at 872afbbb. CLAUDE.md:43's "byte-identical on a rerun from its caches" is a description of the design and is not affected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Index, diff and changed files read from file.
