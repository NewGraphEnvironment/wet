# Review round 5: the leak read from the weights, and the rule before it is registered (#239)

Read at 0a881042; line numbers are from it.

## Checklist read

- `code-check.md`: of the 14 H3 under "## Mechanisms", the prose of the first 5 (through "A guard's scope, escape hatches, and remedies", that one in part, long lines cut at 420 characters). The other 9 and the rules outside "Mechanisms" by index name only.
- `code-check-r.md`: 5 headings read (a design matrix; numeric routines that err at their edge; `tolerance` is relative; n random resamples; `$` partial match, in part). About the first 100 of the rest by index line, the others not.
- `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: not read; the diff has none of their code.

index, diff and changed files read from file: the index in part (first 420 lines); the diff and the six changed files in full, with `scripts/temp_baseline_lib.R`, `findings.md`, `task_plan.md` and rounds 3 and 4.

## The set

**Size 74: 30 sentences of the rule, 14 strings and comments of the two scripts and the lib, 22 states, 8 token inputs. Checked 74.** "Run" means probed here; the rest is by reading.

### (a) `scripts/temp_kriging_rule.R`

| # | lines | sentence | verdict |
|---|---|---|---|
| 1 | 7-8 | registered before any station's own theta was predicted with a network part | true. The fork's pilot predicted mean July-August water temperature at 22 logger sites, not theta; every run here used simulated theta |
| 2 | 8-9 | decides nothing new about the baseline | true (`tb_verdict()`, unchanged) |
| 3 | 12 | baseline scores seen | true |
| 4, 5 | 13-14 | the fork's pilot: best model; ranges far beyond the basin | true, read in the fork's README |
| 6, 7 | 15-16 | cost of a fit; own start against the best of 19 | true (`findings.md`) |
| 8 | 16-18 | a pilot of 20 sets; expected value and spread | true, **but the list leaves out what was seen of line 2's new statistic: finding 2** |
| 9 | 18 | "They set the number of sets" | true of B (-5.9 at 200). No figure in `findings.md` gives 50 for A or C |
| 10 | 18-19 | the leak is 1 to 2 % of the floor's variance | true: 2.0, 1.0, 1.1 % |
| 11 | 19 | lost in the noise at any number that can be run | true: 1,481 sets at best for -4, about 200 fit in 24 hours |
| 12 | 19-20 | line 2 reads the weights | true |
| 13, 14 | 22-25 | question; 209 stations, 889 station-years | true |
| 15, 16 | 26-28 | theta; the model | true |
| 17 | 28-29 | two networks do not covary | true (`tkg_cov_td()`) |
| 18 | 29 | every held-out prediction refits the covariance | true for each training set; 112 leak-free stations share the fold's fit, on the same set |
| 19, 20 | 30-33 | pools; statistic | true |
| 21 | 35-37 | rule 1, the recovery first | true, and enforced (`tkg_recovery_first()`) |
| 22, 23 | 38-40 | rules 2 and 3 | true |
| 24 | 42-44 | the leak statistic, simulated | true |
| 25 | 44-46 | expected = -2 x covariance, from the weights | true with the weights held; derivation below |
| 26 | 46-47 | a network part is independent of every station not up- or downstream | true. Run: over the 209 stations no covariance is above 0 outside the related pairs, and none is 0 inside them |
| 27 | 47-48 | a pool that leaves those out gives 0 | true, exactly 0 |
| 28 | 48-49 | a leak only through the fitted covariance "would be seen by the simulated value alone" | **false at 50 sets: finding 1** |
| 29 | 74-77, 86-92 | set counts, the 1e-8, the columns' meaning | true. `expected_max` covers the 97 stations read; at the other 112 no related station is outside the fold |
| 30 | 117-120 | printed lines 1 and 2 | true of what the code tests |

### (a) The scripts' and the lib's sentences

| # | where | sentence | verdict |
|---|---|---|---|
| 31 | recover 15-18 | `leak_z` | true |
| 32 | recover 19-20 | `expected`, share of the floor; weights checked first | true |
| 33 | recover 28-29 | the pilot "prints each PASS line's z and what it would be at 50, 100, 200 and 400 sets" | **no longer so for line 2: finding 3** |
| 34 | recover 274 | sets by truth | true: "A 50, B 200, C 50" |
| 35 | recover 286-287 | held-out theta, the three columns taken out | true |
| 36, 37 | recover 290-292 | `z`, `expected`, `expected_z`, `expected_max` | true |
| 38 | recover 292-293 | weights within 1e-6 | true from cache too: a kept set passed the stop under the same code |
| 39 | recover 293-294 | 0, and no `expected_z` | true: prints `NaN` |
| 40 | recover 307 | a run or the simulated record has no GSDD | true (`tb_statistic()`) |
| 41, 42 | lib 185-188 | the weights; SSN2's least nugget | true: SSN2's source has the same 1e-4, and run on the real network |
| 43 | lib 199-203 | the expected value; the stop | true |
| 44 | lib 279-282 | `known`, `expected`, `expected_max`, NA without | true |

`scripts/temp_kriging.R` has no changed string.

### (b) States

| # | state | what happens |
|---|---|---|
| 45, 46 | a reused blocked fit in the leak-free or a planted pool | takes the blocked fit and the fold's training set. No leaky station is reused in the leak-free pool; in a planted pool some are, and it is right |
| 47 | a fit of its own | found by `first == i`, one row a theta |
| 48, 49 | a failed fit, fallen back | its row holds sill 0, range `Inf`, the nugget. Run on the real network: the weights give its prediction to 1e-14 |
| 50, 51 | a nugget under SSN2's least | 0.2 % of the 16,620 truth A fits in the pilot. Run on the lowest (nugget/sill 1e-9): 4e-15 |
| 52, 53 | range near 0; range very large | run at 29.5 m, 3.4e18 m, 1e-3 m and 1e12 m: finite, and right to 1e-14 where SSN2 fitted it |
| 54 | a sill near 0 | run at 4.9e-6: 2e-15 |
| 55 | a trait with no spread in training | `solve()` would stop; not reachable with these traits and folds |
| 56 | the pilot's equal counts | named by truth; the projections divide by `pilot` |
| 57 | a pilot of 1 set | no spread, so the verdict stops on a z that is not finite, as before |
| 58 | one leaky station | matrices keep their shape |
| 59 | `tkg_z()` on zeros | `NaN`; only the leak-free pool, where nothing reads it |
| 60 | `tkg_z()` on a constant other than 0 | `-Inf`; refused as not finite |
| 61 | a rerun from cached sets | same rows, same report; sets made before this diff are under another key |
| 62, 63 | truths B and C | `expected*` are `NA` through `rows` and `tab`; left out of the report's table and of `leak`, which is truth A alone. No warning |
| 64 | `tkg_cv()` ignores `related`, reusing the blocked fit | run on SSN2's example: the leak-free expected leak is far from 0, so line 1 fails |
| 65 | `tkg_cv()` ignores `related`, own fits | run: stops, the weights do not give the prediction |
| 66 | the covariance fitted with the held-out theta, honest weights | run: expected leak 0. Only the simulated z could show it: finding 1 |

### Tokens: the code md5 and the sets' key against what the added code reads

| # | added input | covered by |
|---|---|---|
| 67 | `net$total` | the network's key, in the sets' key |
| 68, 69 | `up`, `area`, `x`, `fold`, `related`; the own fits behind `known` | the frame's key |
| 70 | `tb_net_weights()` | `scripts/temp_baseline_lib.R`, in `tkg_code_files` |
| 71 | `tkg_share`, `tkg_seed`, set counts, the 1e-8 | the rule file, in `tkg_code_files` |
| 72 | `tkg_weights()`, `tkg_leak_expected()` | the lib, in `tkg_code_files` |
| 73 | SSN2's 1e-4 | SSN2's version, in the md5 |
| 74 | the rule commit | the lib, so setting it moves the md5 and the pilot's sets are not reused |

## The questions asked

- **The derivation.** Write y = m + u + e and alt = m + u' + e, with u' drawn apart. Then (p - y)^2 - (p - alt)^2 = -2(p - m - e)(u - u') + u^2 - u'^2. u' is independent of p, m and e; u is independent of m and e; u and u' have mean 0 and one variance. So the mean is -2 E[pu] = -2 cov(p, u). It needs p to depend on the training thetas alone. With p = w'y and w held, it is -2 w'c. w comes from the same thetas, so in a leaky pool -2 w'c is not quite the statistic's mean; the rule says it takes the covariance as given, and the report says "given each fit's own weights". In the leak-free pool p is independent of u whatever w is, so 0 is exact.
- **Are the planted pools real defects?** Yes. If `tkg_cv()` ignored `related`, line 2 would still pass, as it should (every pool then leaks), and line 1 would fail or the run would stop (states 64, 65).
- **Does line 2 show that line 1 can fail?** It shows it for the half that reads the weights. The two use different measures: made-up planted pools with `expected_z` -30 and `expected_max` 1e-9 pass line 2, though line 1's 1e-8 would not refuse them (run). Real leaks are about a million times that, so this is a note, not a finding. Nothing shows that the simulated half can fail.
- **Do the three lines support "the leak-free pool shows no leak"?** Yes, for a leak through the training stations' values: weights that reproduce SSN2's prediction put nothing on a related station. They do not support it for a leak through the fitted covariance (finding 1). By reading, the code has no such leak: every row outside `train` is `NA` before the fit.
- **Tests:** from a copy of 0a881042, the rule's file: 54 expectations, none failed. The lib's file, and its new test alone, did not finish in the time I gave them (100 s for the new test) on this busy machine, so I have not seen them pass.
- **Private text** in the diff: searched for home paths, login names, email addresses, local env files and local hosts; none found.

## Findings

No number is wrong and no state breaks the code. Two findings are sentences of the rule, so they are settled before the registering commit or need an amendment. All three files are in `tkg_code_files`.

- **[severity: fragile]** scripts/temp_kriging_rule.R:48-49 — **1. The rule says the simulated value would see a leak that acts only through the fitted covariance. At 50 sets it could not.**
  - **Run:** the simulated leak's spread between the pilot's 20 truth A sets, leak-free pool, is 14 to 17 % of the floor's variance by theta (`findings.md` works out 19 %). Over 50 sets, |z| reaches 3 only at a mean leak of about 6.5 % (8 % at 19 %). The whole leak in blocked CV, the worst planted pool, is 2.0 %.
  - The header says as much 30 lines earlier: a leak of 1 to 2 % "is lost in the noise between sets at any number that can be run". And a covariance fitted with the held-out theta gave an expected leak of exactly 0 (state 66), so neither half of line 1 would catch one of that size.
  - **Why it matters:** it is the rule's only statement of what the new check cannot see, and it tells the reader that gap is covered. `task_plan.md:26` says the same ("which line 1's simulated z still covers").
  - **Fix:** say that such a leak is not tested below about 6 to 8 % of the floor's variance, and that what rules it out is the code: rows outside the training set are `NA` before the fit.
  - Inside an earlier fix: no, new in this diff.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/temp_kriging_rule.R:12-20 — **2. "What had been seen when it was registered" leaves out that line 2's new statistic had already been seen to pass.**
  - `findings.md:112` (section 4 of `exact2.R` in the run logs) gives the expected leak from fitted covariances over the pilot's 20 sets: each planted pool more than 20 standard errors from 0, and the leak-free pool 0. Those are the results lines 1 and 2 now ask for. The header names the expected value and spread, but only as the reason the simulated check fails.
  - The trial now running prints `expected_z` and `expected_max` themselves, under the pilot's seed, before the registration. The runs at truth A network shares of 0.35 and 0.45 are not listed either.
  - **Why it matters:** the list exists so a reader can judge what the thresholds were chosen knowing. As it stands, line 2 reads as an open test.
  - **Fix:** add a line: the leak from the fits' weights, on the pilot's sets, was already over 20 standard errors below 0 in the three pools and 0 in the leak-free one; then the trial, and the other two shares.
  - Inside an earlier fix: no, new in this diff.
  - **Rule:** none

- **[severity: fragile]** scripts/temp_kriging_recover.R:28-29, 235-239 — **3. The pilot projects a z that line 2 no longer reads.** The header says the pilot prints each PASS line's z and what it would be at 50 to 400 sets. `at_n()` still scales `d$z`, the simulated leak. Line 2 now reads `expected_z`, which is printed once and not projected.
  - Found by reading. In the first pilot those columns for `eq0` in the planted pools run from +3 to +10, the wrong side of line 2's -3, so someone reading the trial by the header would take line 2 as failing. Console output only; no report carries it.
  - **Fix:** say in the header that the projection is of the simulated z, which lines 1 and 3 read, or project `expected_z` for the planted pools.
  - Inside an earlier fix: no; the line was right until this diff moved line 2.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
