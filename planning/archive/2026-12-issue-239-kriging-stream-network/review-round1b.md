# Review round 1b: the candidate, its rule, the recovery and the scores (#239)

Read at 4eb5e8e9, and line numbers are from it. HEAD moved to 04a76267 while this review ran; I read what that commit changed in this part (`tkg_ssn()` and its test). It closes finding 4. The other five stand: `scripts/temp_kriging.R`, the recovery script and the rule file did not change. The network build (`scripts/temp_kriging_network.R` and its lib) is the other reviewer's.

## Checklist read

- `code-check.md`: the prose of all 14 H3 under "## Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "An assertion that matches an interpolated value cannot see the claim around it" (its last lines cut off). The other 21 not read beyond the index.
- `code-check-r.md`: 34 headings read, 108 not. Read: silent tests; `skip_if_not()`; `$` partial match; `sample.int()`; zero-length `paste()`; `match()` and NA; nested `tryCatch()`; `USE.NAMES = FALSE`; `clusterApply()`; `sort()` collation; global options; `system2()`; design matrix; `c(name = x)`; numeric edges; p from n resamples; `identical()` on readers; tests under `R CMD check`; undeclared `pkg::`; zero-length column; `tolerance`; Rscript reads as it runs; `unlist()` names; unstable hashes; all-NA `ifelse()`; `deparse(body())`; `on.exit()`; `aggregate()`; `function(...)` mock; `OMP_NUM_THREADS`; type-strict `identical()`; `[[` on atomic; `data-raw/` load; Reproducibility.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" (first part); 78 not read (no shell in this part).
- `code-check-spatial.md`: "A relation between FWA watershed codes is not a place"; 102 not read beyond the index.
- `code-check-python.md`: none of 11 (no Python).

index, diff and changed files read from file

## What each token covers

| token | computed from | read by the guarded code and not covered |
|---|---|---|
| `tkg_code_files` md5 (`code`) | 11 files, and the SSN2 and gsdd builds | the versions of R, sf and Matrix. The two network files are covered by the network's key instead |
| `rule` (`held_md5()`) | the working rule file against `git show <commit>:<file>` | **whether there is a commit at all: finding 1** |
| `network` (the key) | the recipe: network code, frame, tree, lines, placement, SSNbler build | what the network holds. `tkg_network_read()` holds that to the network report's `content` line, but neither the recovery report, `recover_<key>` nor `scores_*` names it, and the network report need not be HEAD's copy |
| `net$files` | the files in `stations.ssn/distance/obs/` | the `.ssn`'s sites and edges, which `ssn_import()` reads: **finding 4**, closed at 04a76267 |
| `frame` | everything the frame holds, at 6 significant digits | nothing found |
| `recover_<key>` | `code`, frame key, network key, seed | **the water and air caches the end-to-end sets are made from: finding 3** |
| recovery's PASS lines | the simulated sets' rows and fits | **the end-to-end sets' failed fits: finding 2**; fits that did not converge: finding 5 |
| "committed" | the recovery report's blob against HEAD's | code and rule are compared as working files, as the baseline does; `temp_baseline.txt` and the network report need not be committed |
| `scores_<frame>_<code>` | name: frame and code; its head adds inputs, network and rule, and another run stops | the stored baseline file. The regression's GSDD is compared again on every run; the no-network parity (header, third bullet) only when the scores are made |

## Findings

- **[severity: bug]** scripts/temp_kriging_lib.R:9, scripts/temp_kriging_recover.R:42, scripts/temp_kriging.R:26: **1. An empty `tkg_rule_commit` passes the registration check.** `held_md5(tkg_rule_file, "")` runs `git show :scripts/temp_kriging_rule.R`, and `:<path>` is the file in git's index, so the working rule is compared with its own staged or committed copy and passes.
  - Run on this tree, it returned the rule's md5. In a throwaway repo it accepted a rule that was committed but never registered, and one that was edited and only staged; it refused only an unstaged edit.
  - Today only the `NA` in `tkg_nearest_m` stops the recovery. Once the two constants are filled in, a full recovery and then the real scores run on an unregistered rule, and the reports print "as registered at " followed by nothing. The plan has such a window: the rule is committed first and the constant set in the next commit.
  - `scripts/temp_fill_validate.R` cannot be edited (it is in `tb_code_files`), so the refusal belongs here: stop unless `tkg_rule_commit` is a full 40-character hash, before `held_md5()`, in both scripts.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** scripts/temp_kriging_recover.R:120-136, 214, 240: **2. Failed fits in the end-to-end sets are dropped without a word.** `one_e2e()` uses `fallback = TRUE`, so a fit that fails two times is replaced by one with no network part. The set keeps `fits`, but line 240 reads `$scores` only, and `failed` (line 214) is over the simulated sets alone.
  - The verdict line "Fits that failed two times (at most 1 % of a truth's)" and `failed` ("per truth, the share of the kriging's fits") therefore leave out truth B's end-to-end fits, about 504 a set. The kriging rows of the end-to-end table could be regression predictions with nothing saying so. These are also the only fits on refitted, not simulated, theta.
  - Add them to truth B's `failed`, or print their count beside that table.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** scripts/temp_kriging_recover.R:72, 145, 255: **3. The recovery's cache key leaves out the water and air caches.** The end-to-end sets take their air, observed days and season from the two `temp_fill` files, but `key` is over the code, frame, network and seed. If either file changes, the kept `e2e_*.rds` are reused and the report prints the new files' md5s above numbers made from the old ones. `scripts/temp_kriging.R` holds the same line in its cache's head. Put `in_line` in the key (it has to be computed before line 72), or keep it in each end-to-end set and compare.
  - Found by reading; not run, since the recovery may not be run here.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** scripts/temp_kriging_lib.R:26-32 (with `tkg_ssn_files()`, scripts/temp_kriging_network_lib.R:236): **4. (Closed at 04a76267, which compares SSN2's distances with `net$total` on each load.) The station-to-distance link in the `.ssn` was not checked.** SSN2 finds a station's row in the distance matrices by the `pid` in the sites file's `netgeom`. `tkg_network_read()` hashes the distance matrices only, and `tkg_ssn()` checks only that the station numbers are present. A sites file rewritten with other `pid`s would give each station another's distances with no error, while the simulation, the boundary test and "alone on its network" go on using `net$total`. Hash the sites file with the matrices, or have `tkg_ssn()` compare SSN2's distances with `net$total` once per load. The second needs no change to the network's two files.
  - Found by reading SSN2 0.4.0's `get_dist_object()` and `get_distjunc_matlist()`; not reproduced.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** scripts/temp_kriging_lib.R:79: **5. `converged` is recorded and never read.** SSN2 passes on `optim()`'s convergence code with no warning (`SSN2:::use_gloglik` holds none), so a fit stopped at the step limit is neither retried nor counted, and both reports' fit tables show it as an ordinary fit. All 25 fits I ran on the bundled example converged, so I have not seen it happen. Count `!converged` in the two fit tables.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** scripts/temp_kriging.R:135, 273: **6. The scoring report is written with no code check before it.** The lib (lines 255-256) says the files are hashed "again before a run writes", but `tkg_code_same()` runs only before the scores are saved. On a rerun from the cache it never runs. Rscript reads the script as it goes, so an edit made in that window can reach `temp_kriging.txt` under the old code's md5. Call it again before line 273.
  - **Rule:** code-check-r.md "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

## Checked and right

- Kriging by hand (generalised least squares on `tkg_cov_td()` at the fitted values), with MiddleFork04's rows shuffled and 5 of 45 stations left out, gives `tkg_predict()`'s means to 3e-14 and standard errors to 6e-14. So the row order, the `.missing` match, the nugget in the prediction variance and the normal interval hold.
- The retry works on the real `ssn_lm()`: with the first call made to fail, the second fits from `tkg_start()`'s values, with and without a network part. So does the fit on every station with nothing to predict.
- Held-out sets are `tb_cv()`'s in both pools. A blocked fit is reused only where the training set is identical. `up` and `t(up)` are the pools their names say.
- The leak statistic: below 0 means neighbours were used. Under truth A a held-out station's network part shares no draw with any unrelated station's, so its mean is 0 in the leak-free pool. The three truths have equal total variance, and `alt` replaces only the network part.
- `tkg_z()`, the gain and `share_of_floor` have the signs and units the reports state. The resampled interval's rows and columns are read the right way round, and `beside_of()` compares both candidates on the same station-years.
- Seeds do not overlap between truths, end-to-end sets and the pilot.
- `test-temp_kriging_rule.R`, `test-temp_kriging_lib.R` and `test-worker_exports.R` pass on a copy of HEAD, nothing skipped. SSN2 in `Suggests` is what the tests need.
- Not a finding: truth C's `leak_z` prints as `NaN` in the recovery table (its network part is 0, so the statistic is 0 over 0). No line reads it.
- Private text, this part's files: searched for home paths, host names and addresses, ports, tunnels, credentials and other repositories' issue numbers.
