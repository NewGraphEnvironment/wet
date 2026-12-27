# Code-check round 2 (#276, move 37)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped); of the 28 other headings, read "Documentation Staleness" by its index line; 27 not read in full.
- code-check-r.md (read by heading): "`on.exit()` at a script's top level never fires", "`$` on a list partial-matches", "`system2(stdout = TRUE)` warns on a non-zero exit", "Rscript reads a script as it runs", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`tryCatch()` nests its handlers", "`identical()` on two reader results tests the reader, not the file", "`tolerance` in testthat is RELATIVE", by their index lines and the diff's use of each; the rest (about 140) not read, as the diff uses none of their tools.
- code-check-shell.md (read by heading): none applicable (the diff holds no shell); about 100 headings not read.
- code-check-spatial.md (read by heading): none applicable; about 110 headings not read.

Index, diff and changed files read from file.

## The token against what the guarded code reads

The gate is `tb_recovery_first()` in `scripts/temp_baseline.R`: it accepts a score when the committed recovery report's `code:` equals `tb_code_md5()` of `tb_code_files` (lib, rule, recover, baseline, `scripts/temp_fill_validate.R`, `R/wet_temp_fill.R`, `R/wet_temp_gsdd.R`, `R/wet_donor_mean.R`, `R/wet_cv_folds.R`), its `frame:` equals the frame key, and both PASS lines are present.

| what the scoring path reads | covered by the token? | note |
|---|---|---|
| `scripts/temp_baseline_lib.R` (and `lib_md5` before `source()`) | yes | |
| `scripts/temp_baseline_rule.R` | yes | |
| `gsdd_year`, `fill_read_date`, `fill_files`, `fill_load` from `scripts/temp_fill_validate.R` | yes (whole file) | the new test derives the scripts/ members from the two scoring scripts and the loader; passes |
| wet's R code reached through `load_all()` | yes, for every `wet_*` object reached (walk test; `wet_md5_text` by design) | test passes on HEAD; fill_load/fill_files reach no wet object |
| the frame (`frame_<key>.rds`, via the frame report's `frame:` line) | yes, frame key over every field | frame provenance does not name the caches |
| water and air caches | no | md5s printed in all three reports, not compared by the gate; scoring refits own fits and stops unless they equal the frame's within 1e-12 (accepted in round 1). Verified the printed md5s equal the files now |
| installed cd version | no (only through the air file's name) | another version names an absent file and `fill_load()` stops: fails toward abort |
| `validate_scores_20261203.rds` | no | context table only, decides nothing (accepted in round 1) |
| gsdd and other installed packages | no | pre-existing; the PASS lines come from part 1, which calls no GSDD |
| the recovery report itself | committed at HEAD (`tb_committed()`, blob vs HEAD) | |

Checked at HEAD: `tb_code_md5()` = `0cbdd469…`, the `code:` line of the recovery and score reports; frame `df0de9be8a` in all three; cache md5s match. No input that decides the PASS verdicts or the scores is uncovered beyond what round 1 accepted.

Round-1 fixes: `scripts/temp_edge_screen.R` now takes the five names and the test takes that script's own list and calls `fill_inputs()` (green); codetools reached through `utils::getFromNamespace()` (no undeclared `::`); NEWS now names the validation scores. `tests/testthat/test-temp_baseline_lib.R`: 22 blocks, 0 failed, 0 errors, 0 skipped (`NOT_CRAN=true`). `scripts/temp_baseline_frame_compare.R edfbc29809` run read-only in the copy: PASS, output as findings.md records.

Prose: every figure in the Skeena section and the "A station with no record" section was checked against the four reports and #336, and the figures no report prints (−0.49, −2.2 to 7.5, 19, 17.8, 3.1, 586 days at 4.0) recomputed from frame `df0de9be8a`: all match. The "3 unscreened" and "−77 unscreened" figures were recomputed with `screen = FALSE` on the pinned read (C − D at 08EE012 3.2; 2015 −76.6): match. The bayesian-alignment anchors resolve to the lines the rows name, and its check report reads PASS.

## Findings

- **[severity: fragile]** NEWS.md:3 — "The whole-station water temperature baseline, its recovery run and the comparison with the Skeena network model are run again on … the fill as it now ships, which screens a reading beside a gap". Only the Skeena comparison runs on the screening fill. The baseline and recovery fit each station through `wet:::wet_fill_prepare()` with no screen (scripts/temp_baseline.R:113, scripts/temp_baseline_recover.R:162, scripts/temp_baseline_traits.R), which #276's decision 4 keeps on purpose, and the frame comparison shows `a1`–`a3` identical to October's at all 209 stations. A reader of the release note takes the baseline's scores to rest on the screen. Say the Skeena comparison runs on the screening fill and the baseline on the same unscreened fit as registered.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/station_temperature_fill.md:103 — "(rerun on the archive read of 2026-12-03: every score as before)". Not every score printed is: data/checks/temp_baseline.txt moved in its last digits (gsdd_bias −7.09 → −7.10, 1.22 → 1.21, −26.73 → −26.74, −23.80 → −23.81; the 08H row's benchmark 81.32 → 81.37 and four other cells; three subgroup benchmarks by 0.01). What holds, as the commit message and findings.md say, is every statistic in the rule, the verdict and its margins, and every figure the section quotes. Narrow the sentence to that.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:69 — "`tb_code_files`, which a test derives from what the scoring scripts source and take". The new test derives only the list's `scripts/` members (`grep("^scripts/", l$tb_code_files)`); its four `R/` files are held by the other test's reachability walk, which checks that every reached object lies in a listed file rather than deriving the list. A reader may take an `R/` file added to the list, or one the walk misses, as caught by the derivation. Say the test derives the scripts the list names.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found.
