# Review round 2b: the candidate, its rule, the recovery and the scores (#239)

Read at 7116a6f4. The round 1 fixes are in `diff_round1bfix`.

## Checklist read

- `code-check.md`: the prose of all 14 H3 under "## Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "An assertion that matches an interpolated value cannot see the claim around it". The other 21 headings not read beyond the index.
- `code-check-r.md`: 30 headings read, 112 not. Read in full: `on.exit()` at top level; silent tests; `skip_if_not()`; `$` partial match; zero-length `paste()`; `sort()` collation; global options; `identical()` on readers; tests under `R CMD check`; `USE.NAMES = FALSE`; `aggregate()`; `mad()`; design matrix; `match()` and NA; type-strict `identical()`; `unlist()` names; `[[` on atomic; zero-length `data.frame()`; `tolerance`; Rscript reads as it runs; undeclared `pkg::`; `sample.int()`; `system2()`; forked workers; `clusterApply()`; `c(name = x)`; `function(...)` mock; nested `tryCatch()`; all-NA `ifelse()`. In part: numeric edges.
- `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: none read beyond the index (no shell, GDAL, terra or Python in this part).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** scripts/temp_kriging_recover.R:216-219 (with `tkg_recover_verdict()`, scripts/temp_kriging_rule.R:58): **1. Pooled into truth B's share, the end-to-end sets' failed fits can hardly trip the 1 % line.** This is the fix for round 1's finding 2, and it closes only the "nothing says so" half.
  - An end-to-end set makes as many fits as a simulated set of truth B (504), and there are 3 of them against `tkg_n_sets`. So their share of truth B's fits is 3 / (sets + 3), whatever a set holds.
  - Run on the real frame's folds and related stations with `tkg_recover_verdict()`: with every end-to-end fit failed two times and no other, truth B's share is 0.0148 at 200 sets and 0.0074 at 400. At 400 sets the verdict reads "Fits that failed two times (at most 1 % of a truth's): PASS" and "Recovery: PASS". At 200 it takes 68 % of them failing to fail the line, at 100, 34 %.
  - 400 is one of the four set counts the plan's ladder can pick. In that case the "kriging" rows of the end-to-end table are regressions with no network part under a PASS. The count line beside the table does say so, but nothing refuses it. These are the only fits on refitted theta, which is what the real scores use.
  - Give the end-to-end sets a share of their own (a fourth entry of `failed`, held to the same 1 %), or fail on the larger of the two shares. The rule is not registered yet, so it can still change.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** scripts/temp_kriging.R:158, 247: **2. "station-years the kriging has no GSDD for: N" counts runs, not station-years.** `none` is unique over station, year and run, so a station-year missing in both pools counts as 2. The two pools' predictions are the same for 112 stations and close for the rest, so missing in both is the likely case.
  - Reproduced by running the script's code after the scores on the stored baseline with a made-up kriging, one station-year `NA` in both pools. The report said "station-years the kriging has no GSDD for: 2 (07EA004 2013 blocked kriging; 07EA004 2013 leakfree kriging)".
  - Count `unique(none[c("station_number", "year")])`, or print one count per pool.
  - **Rule:** code-check.md "One fact derived twice"

## The round 1 fixes

| fix | closes its finding? |
|---|---|
| `tkg_rule_held()` | yes. `""`, a short hash and `HEAD` are refused; both scripts call it after `tkg_load()` has brought in `held_md5()`. The pilot does not call it, as its header says |
| non-convergence counted as a failed try | yes. SSN2 0.4.0 passes `optim()`'s code through as `m$optim$convergence` (read in `use_gloglik()`; with `maxit = 5` it is 1). A fit with no network part also carries a 0, so parity and the fallback still run. 40 fits of 40 on the bundled network converged at the first try, with and without a network in the data, boundary fits among them |
| end-to-end failures in truth B's share, and the printed count | the count yes; the share no: finding 1 |
| caches' md5s in the recovery's key | yes. `in_line` is made before the key, and is `NULL` in the pilot, which makes no end-to-end set |
| `tkg_code_same()` before `temp_kriging.txt` | yes, on a cached rerun too |
| `tkg_ssn()`'s distance check | yes. The build stores `one + t(one)` from the same function, so the comparison is exact |

## What each token covers

| token | read by the guarded code and not covered |
|---|---|
| `code` | the versions of R, sf and Matrix; the two network files, which the network's key holds instead |
| `rule` | nothing found: the working file, which `tkg_load()` sources, is held to a full commit hash |
| recovery's PASS lines | the end-to-end fits: finding 1 |
| `recover_<key>` | nothing found: code (so the rule's constants and set counts), frame, network, seed, both caches |
| `scores_<frame>_<code>` | nothing found for the scores: its head adds inputs, network and rule. The parity with no network part is stated on a cached rerun from the run that made the cache |

## Traced and run

- `temp_kriging.R` from the stored baseline's checks to the report, with a made-up kriging and network: every name is defined, the baseline's rows and verdict print as the tracked report has them, and `tb_verdict()` lists the kriging under `other`.
- `temp_kriging_recover.R` from its set-up to the report, on 20 stations with a made-up network and predictor: parity, 3 sets a truth and one end-to-end set through the real refit and GSDD scoring, then the full path. The pilot path ran on 45 stations and prints its tables before it quits. With the sets on disk nothing is left to do, so a stopped run resumes.
- The 1e-8 parity bar is safe on the real traits: `tb_cv()`'s regression is within 7e-13 of theta's spread of a QR fit in both pools.
- The leak statistic is centred: 150 sets of truth A on the 209 real stations, regression, leak-free pool, gives z of -0.9, -0.1 and 0.4.
- Workers: the names each worker function reads are exported or made there in both scripts. `test-temp_kriging_lib.R`, `test-temp_kriging_rule.R` and `test-worker_exports.R` pass on a copy of HEAD, nothing skipped.
- Not run: a kriging fit on the real network, which is not built yet.
- Private text, this part's files: searched for home paths, host names and addresses, ports, tunnels, credentials and other repositories' issue numbers.
