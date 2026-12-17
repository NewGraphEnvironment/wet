# Code-check round 7: the merge of origin/main (v0.13.1) into #294, at 9972f22c

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, `|` rows and evidence blocks skipped; applied "A fix lands in one of two callers that share a harness" (its merge paragraph: grep main's added lines for the invariant's old form), "A guard's scope, escape hatches, and remedies" and "One fact derived twice". The 30-odd headings under "Rules that stand alone", Security and Spreadsheets and PDFs not read (no matching tool or shape).
- code-check-shell.md: read "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" (every comparison below is from the merge base or against a named parent); the rest not read (no shell in the diff).
- code-check-r.md: no headings read; the merge changes no R code (the only R files main changed are four `scripts/` files, checked below against the hashed lists rather than for R traps).
- code-check-spatial.md: no headings read (nothing spatial in the diff).

## Checks

1. **The resolution.** `git show --remerge-diff` shows only NEWS.md conflicted; the resolution drops the three markers and adds one blank line. The merged NEWS.md has one `# wet (development version)` heading, at the top, above `# wet 0.13.1`; the branch's bullet appears exactly once (`grep -c` = 1). `git diff 33f396ea 9972f22c -- NEWS.md` adds only the development heading, the branch's bullet and a blank line; main's 0.13.1 and older sections are byte-identical to origin/main's. `git diff b7c6cc68 9972f22c -- NEWS.md` adds only main's 0.13.1 section. `git diff 33f396ea 9972f22c -- DESCRIPTION CITATION.cff` is empty, so the version stays at main's 0.13.1.
2. **Files both sides changed** since the merge base f2e660bf: CLAUDE.md, NEWS.md, research/README.md. CLAUDE.md: the branch's hunks are lines 67, 69-70, 72 and 100 (the logger, fill, baseline and archive-count paragraphs); main's are lines 36, 44-45, 77 (water balance diagnostics, the segment-discharge article's limits) and 3493 (below the conventions marker). research/README.md: branch line 14-15, main lines 19, 22, 26. Every hunk is disjoint, and a word diff of main's changes shows none refers to the temperature fill, the baseline, its caches or the archive's station count, so nothing was lost or duplicated and no sentence on one side refers to text the other changed.
3. **Main's added lines against the branch's invariants.** `git diff f2e660bf 33f396ea | grep '^+'` for `edfbc29809`, `df0de9be8a`, `fill_inputs`, `fill_files`, `fill_load`, the cache names, `validate_scores`, `temp_baseline`, `temp_fill`, `tb_code`, `upstream_bundle` and `306`: the two `306` hits are a table value in a water balance report and a KISP row in the coverage report, not a station count; the rest are in main's archive and backlog text (#291's review round 8, #329's findings, `planning/backlog.md`). #329's findings cite `scripts/temp_baseline_lib.R:323` and line 322 for `tb_code_files` and `R/wet_temp_fill.R`, and on the merged tree they are still lines 322-323. None states an old frame key, an undated cache or the old station count.
4. **The hashed code lists.** Main changed no file in `tb_code_files` (the lib, the rule, the recovery and scoring scripts, `scripts/temp_fill_validate.R` and four `R/` files), so the recovery report and the scores stay current on the merged tree. It changed none of the files `scripts/temperature_bayesian_alignment_check.R`'s `scope` and `choices` name either (`scripts/wb_cv_lib.R` included), so `data/checks/temperature_bayesian_alignment_20261215.txt` stays current. Main changed `scripts/wb_small_basin.R`, which is in `trait_code_files`. That stales the catchment tree's upload on main whatever this branch does, and the branch's owed BUILD rerun covers it (accepted tradeoff). `scripts/temp_baseline_traits.R` takes `q_glacier`, `gl_table`, `gl_dir`, `gl_key` and `f_gl` from that file with `tb_take()`. Main's change touches none of those five assignments, and each still appears once at top level, so the glacier cache key and the frame are unchanged. The frame report records only the two caches' md5s, not `wb_small_basin.R`'s.

## Clean

No issues found.

index, diff and changed files read from file
