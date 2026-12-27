## Checklist read

- code-check-python.md: not read in full; the diff and the merged files hold no Python, and its index names no tool this merge uses.
- code-check-r.md: index only; no heading's tool or shape is new in the merge's interaction with the branch (main's `wet_db_load()` and `wet_timebase()` changes were read against every caller the branch touches).
- code-check-shell.md: index only (no shell in the diff).
- code-check-spatial.md: index only (no spatial code in the diff).
- code-check.md: `## Mechanisms` prose read for "A guard that fails toward pass" and "A fixture that cannot reach the failure mode"; the other twelve H3s by their index lines only.

index, diff and changed files read from file

## What was checked

- Files main brings into the branch (`git diff 8d11e8ef 53f15604 --stat`, 25 files): CITATION.cff, CLAUDE.md line 57, DESCRIPTION, NEWS.md, R/wet_db_load.R, R/wet_segment_monthly.R, _pkgdown.yml, man/wet_db_load.Rd, #280's archive, planning/backlog.md, research/catchment_traits_segments.md, research/discharge_publish.md, tests/testthat/test-wet_db_load.R, tests/testthat/test-wet_segment_traits.R.
- Code interaction: none of the branch's changed code (data-raw/segment_vignette_data.R, scripts/pcic_coverage.R, wb_gauge_diversion.R, wb_share_snow.R, wb_small_basin.R, vignettes/segment-discharge.Rmd) calls `wet_db_load()` or `wet_timebase()`; `wet_timebase()`'s new early return fires only for `segment_traits`, so `wet_segment_monthly()` and `wet_segment_daily()` are unchanged for discharge. `wet_db_load()`'s signature and default dataset are unchanged, so the article's `eval = FALSE` recipe still holds; the discharge subset string is the same (`month IN (0) AND pick ...`).
- Bundle guards: no test or vignette ties a bundle's `wet_commit` to the current `R/` tree, so main's R changes do not stale `inst/vignette-data/`.
- Prose: the merged tree was grepped (outside planning/) for "does not load", "not yet published/loaded" and "#274": CLAUDE.md line 57 now says `wet_db_load()` loads the traits (main's text, no stale "does not load it yet" left); research/catchment_traits_segments.md (published 2026-12-15) and research/README.md's rows agree; research/discharge_publish.md's added "no time column" paragraph sits under the branch's rewritten Postgres section without contradicting it.
- No conflict markers in the merged tree; NEWS layout as intended, DESCRIPTION 0.13.0 from main.

## Clean

No issues found.
