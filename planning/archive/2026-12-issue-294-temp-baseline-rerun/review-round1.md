# Code-check round 1, branch 294 (#276): findings

## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped); no "Rules that stand alone" sections were needed.
- code-check-r.md: read by heading: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". The rest not read (none matched a tool or shape this diff uses beyond these).
- code-check-shell.md: no headings read (the diff has no shell).
- code-check-spatial.md: no headings read (the diff touches no spatial code).

Index, diff and changed files read from file.

## The code token against what the guarded code reads

`tb_code_md5()` hashes `tb_code_files`: scripts/temp_baseline_lib.R, scripts/temp_baseline_rule.R, scripts/temp_baseline_recover.R, scripts/temp_baseline.R, scripts/temp_fill_validate.R, R/wet_temp_fill.R, R/wet_temp_gsdd.R, R/wet_donor_mean.R, R/wet_cv_folds.R.

| what scripts/temp_baseline.R or scripts/temp_baseline_recover.R reads | where it lives | in the token? | what holds it otherwise |
|---|---|---|---|
| tb_* helpers, `tb_recovery_first`, `tb_inputs_line`, `tb_code_loader` | lib | yes | |
| `tb_verdict`, constants | rule | yes | |
| `gsdd_year`, `fill_read_date`, `fill_files`, `fill_load` (via `tb_take()`) | scripts/temp_fill_validate.R | yes (whole file) | test derives the taken names from `tb_code_loader`'s body |
| `wet_fill_prepare`, `wet_a2s_run`, `wet_a2s_fit` | R/wet_temp_fill.R | yes | |
| `wet_temp_gsdd` (from `gsdd_year`) | R/wet_temp_gsdd.R | yes | |
| `wet_donor_mean` | R/wet_donor_mean.R | yes | |
| `wet_fwa_upstream` (`tb_upstream`) | R/wet_cv_folds.R | yes | |
| `wet_md5_text` (frame key and the token itself) | R/wet_climr_normals.R | no | a change moves the frame key and the token, so `tb_frame_read()` and `tb_recovery_first()` refuse: fails toward abort |
| installed `gsdd` package | library | no | scoring report prints its version; recovery's two PASS lines come from part 1, which computes no GSDD, so the gate does not depend on it (pre-existing) |
| installed `cd` version | library | no (name only) | `fill_files()` puts it in the air file's name; another version names an absent file and `fill_load()` stops: fails toward abort |
| water and air caches (two .rds) | data/temp_fill/ | no, by design | named with md5 in each report (`tb_inputs_line`). Not compared between the recovery report and the scoring run by `tb_recovery_first()`. Not a real hole: the recovery's PASS lines (`leak_ok`, `fires`) come from part 1 alone, which reads no cache (part 2, which does, decides nothing); and scripts/temp_baseline.R refits every frame station from the caches and stops unless the fits equal the frame's within 1e-12, so a cache other than the one the frame was built from is refused |
| validate_scores_20261203.rds | data/temp_fill/ | no | context only, prints beside the scores, decides nothing; not named by md5 |
| the frame rds | data/temp_baseline/ | no | `tb_frame_key()` recomputed on read, and checked against the recovery report's `frame:` line |

No input the gate depends on is left uncovered. The md5s in `tb_inputs_line()` are taken when the report is written, not when the caches were read, but `fill_read()` writes a cache only when it is absent and only on the read date (2026-12-03), so the two cannot differ now.

## Findings

- **[severity: bug]** scripts/temp_fill_validate.R:123-127 (with scripts/temp_edge_screen.R:24-25, unchanged on this branch) — `fill_inputs()` now calls `fill_files()`, `fill_read()` and `fill_load()`, but scripts/temp_edge_screen.R takes only `c("fill_read_date", "fill_inputs")` by `tb_take()` into a fresh environment whose parent is the global environment, so `v$fill_inputs("data/temp_fill")` stops with `could not find function "fill_files"`. Reproduced in the copy: `tb_take("scripts/temp_fill_validate.R", c("fill_read_date", "fill_inputs"), v); v$fill_inputs(tempfile())` gives exactly that error. The tracked report data/checks/temp_edge_screen.txt (which CLAUDE.md says is byte-identical on a rerun) can no longer be rerun, and the comment at scripts/temp_fill_validate.R:89-90 ("scripts/temp_edge_screen.R takes fill_inputs() from here by parse()") describes a take that no longer works. The new test at tests/testthat/test-temp_baseline_lib.R:538 takes all five names together, so it cannot see the break. Fix: take the four names temp_edge_screen.R now needs (or have it take `fill_files`/`fill_read`/`fill_load` too), and add a test that takes exactly what scripts/temp_edge_screen.R takes and calls `fill_inputs`.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** tests/testthat/test-temp_baseline_lib.R:563 (new test "the frame's helpers take their inputs as arguments") — calls `codetools::findGlobals()`, and `codetools` is not in DESCRIPTION. `tools:::.check_packages_used_in_tests(".", testdir = "tests/testthat")` in the copy prints `'::' or ':::' import not declared from: 'codetools'`, which R CMD check reports as a WARNING; the shared R-CMD-check workflow's `error-on` defaults to `"warning"`, so the PR's check goes red. The `skip_if_not_installed("codetools")` does not help: the check is static. Fix: add `codetools` to Suggests.
  - **Rule:** code-check-r.md "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"

- **[severity: fragile]** NEWS.md:3 — "Their scripts read that read's two caches and nothing else": scripts/temp_baseline.R also reads `validate_scores_20261203.rds` from the same read (line 182), for its context table. A one-word fix ("the archive and the cube are never read", or naming the scores file) keeps the sentence true.
  - **Rule:** none
