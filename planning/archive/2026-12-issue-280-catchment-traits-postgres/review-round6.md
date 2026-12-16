# Code check, round 6: the merge of origin/main into #280 (HEAD 95844435), the auto-merged interaction

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 headings, evidence blocks and table rows skipped). The merge-specific rule applied is "A fix lands in one of two callers that share a harness" (its paragraph on merging the default branch into a branch that changes an invariant).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read in full. Nothing in this round's scope (the auto-merged interaction) uses a tool, shape or pattern their headings name beyond what the earlier rounds covered on the branch's own diff. Unread: all headings in those three files.
- Index, diff and changed files read from file.

## What was checked

- **Main's added lines, grepped for the old forms of the invariants the branch changes.** The branch changes three: `wet_db_load()` refusing the catchment tree, the feature ID found by a `_feature_id$` pattern, and `wet_timebase()` erroring on `segment_traits`. `git diff <merge base> origin/main | grep '^+'` found them only in main's CLAUDE.md line ("does not load it yet (#274)") and the research/catchment_traits_segments.md header. The merge resolved both to the branch's wording. No R, script, test or data-raw file on main calls `wet_timebase()`, `wet_dataset_table()`, `wet_dataset_id_col()` or `wet_db_load()`, apart from the files the branch itself changed.
- **Main's new scripts.** `scripts/discharge_network_join.R` reads `discharge.wet_load.subset` and the table comment. The branch builds the subset string as `paste(c(...), collapse = " AND ")`, and for a discharge load it gives the same text as the old `sprintf` (the branch's new test pins the group-only case word for word). `scripts/station_hydat_join.R` holds every `R/` file to HEAD only, so the branch's R edits do not stale it. `scripts/geoglows_crosswalk.R` and `scripts/air_point_compare*.R` call nothing the branch changed.
- **Code-file lists.** `trait_code_files` (`scripts/segment_traits_lib.R`) and `air_code_files` (`scripts/air_publish_lib.R`) list `R/wet_db_load.R`, and `trait_code_files` also lists `R/wet_segment_monthly.R`. After this PR, then, a PUBLISH of either tree is refused until it is rebuilt. Both trees' reports already record their live build as uploaded (air at cb9767d6, catchment at 930a3e36), so no upload is owed against them; the refusal is the guard working. `publish_own` (`scripts/discharge_publish_own.R`) lists both changed files, so the discharge guards do not stale. The branch adds no file that any list should have gained. Its new helper `wet_dataset_id_col()` lives in `R/wet_db_load.R`, which every list already holds.
- **DESCRIPTION, NAMESPACE, man, _pkgdown.yml.** HEAD's DESCRIPTION and NAMESPACE equal origin/main's. roxygen2 run on a scratch copy of HEAD's `R/`, `man/`, DESCRIPTION and NAMESPACE (from `git archive`) changed nothing, so `man/` is in sync with both sides. Every export is in the `_pkgdown.yml` reference index: `wet_shape_flat`, `wet_shape_spline` and `wet_shape_daily` get there through `wet_shape_predict`'s Rd aliases.
- **Prose that main added about loading.** research/discharge_publish.md, research/README.md, README.md and the segment-temperature article make no claim that the catchment traits cannot be loaded.

## Clean

No issues found.

## Pre-existing (not the merge's)

None new. The stale publication sentences already known (research/air_temperature_segments.md:5, research/temperature_network_model.md ~18 and ~22, research/catchment_traits_segments.md:66) were not re-reported.

index, diff and changed files read from file
