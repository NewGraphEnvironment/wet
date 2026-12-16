# Code-check round 6: the merge of origin/main (v0.13.0) into #294, at 4e5e0789

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Particular attention to "A fix lands in one of two callers that share a harness" (its merge paragraph: grep main's added lines for the old form of an invariant the branch changes), "Written data outlives the fix" and "A guard's scope, escape hatches, and remedies". No `## Rules that stand alone` sections read: none applies to a NEWS/CLAUDE.md merge resolution.
- code-check-r.md: no full sections read; the merge touches no R code by hand, and both sides' R changes were reviewed on their own branches. Index read for the R CMD check / NEWS headings; none applies.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" (to pick the right diffs); otherwise index only.
- code-check-spatial.md: index only; nothing spatial in the merge.

## What was checked

1. **NEWS.md** (combined diff and the file as merged): one `# wet (development version)` heading above `# wet 0.13.0`; the branch's bullet appears once (count 1); main's 0.13.0 bullet is byte-identical to main's; the 0.12.1 and earlier sections are unchanged; heading order runs dev, 0.13.0, 0.12.1, 0.12.0, 0.11.3 ... with no duplicate heading. The branch's bullet says "No function changed", which still holds against 0.13.0: the branch changes no file under `R/`, `man/` or `NAMESPACE` (its only `tests/` file is `test-temp_baseline_lib.R`).
2. **Files both sides changed**: only `CLAUDE.md` and `NEWS.md` (intersection of `git diff --name-only` from the merge base to each parent). In `CLAUDE.md` main changed only the catchment-traits paragraph (its last sentence now describes `wet_db_load()` loading the traits); the branch changed the fill, baseline and water-temp-bc paragraphs. No sentence on either side refers to text the other changed; no line lost or duplicated (`git diff 4e5e0789^2 4e5e0789 -- CLAUDE.md` shows exactly the branch's three paragraphs; `git diff 4e5e0789^1 4e5e0789 -- CLAUDE.md` exactly main's one).
3. **DESCRIPTION / CITATION.cff / _pkgdown.yml**: main's values (0.13.0, 2026-12-16) with no change from the branch (`git diff 4e5e0789^2 4e5e0789` is empty for all three).
4. **Main's added lines against the branch's changed invariants** (the merge paragraph of "A fix lands in one of two callers that share a harness"): grepped main's `+` lines from the merge base for the old frame key, the October caches, `fill_inputs`, `2002_2025`, `temp_fill`, `temp_baseline`, `scores_` and the old station count. No hit carries an old form; the only "frame" hit is the unchanged phrase "the frame and both caches it names" in the catchment paragraph.
5. **Baseline code md5**: `tb_code_files` (scripts/temp_baseline_lib.R:322) names no file main changed (main's R changes are `R/wet_db_load.R` and `R/wet_segment_monthly.R`), so the tracked recovery report's code md5 is unaffected. Verified.
6. **Catchment build's upload guard**: `trait_code_files` (scripts/segment_traits_lib.R:194) holds `data/checks/temp_baseline_frame.txt`, which the branch changes (new frame df0de9be8a), and main's text now records the catchment tree as published at 2026-12-15 under frame edfbc29809. So on the merged tree `WET_PUBLISH=1` for the catchment tree is refused until the BUILD is rerun. That is the intended staleness and is already the first item under "Owed" in this archive's README, which anticipates a live build; not a defect. The derivation test in `tests/testthat/test-segment_traits_lib.R` ("the upload guard's file list ...") is unaffected: the branch's diff to `scripts/temp_baseline_lib.R` adds no reference to any `wet` function, and neither side changed `trait_code_files` or `trait_taken`.

## Clean

No issues found.

index, diff and changed files read from file
