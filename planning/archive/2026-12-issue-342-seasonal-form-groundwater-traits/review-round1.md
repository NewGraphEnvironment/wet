## Checklist read

- code-check-python.md: in full.
- code-check.md, by heading: the prose of all 14 H3 sections under "Mechanisms", table rows skipped, and the start of "An assertion that matches an interpolated value cannot see the claim around it". The other headings (25) read in the index only.
- code-check-r.md, by heading: "A test from n random resamples...", "Numeric routines that err at their edge, and `round()`", "`tolerance` in testthat is RELATIVE...", "Rscript reads a script as it runs...", "`source()`ing a config into the render environment...", "`tempfile()` lives in the session tempdir...", "`system2(stdout = TRUE)` warns on a non-zero exit...", "A design matrix does not hold everything a formula says", "`deparse(body(f))` excludes formal defaults..." and the start of "Tests that silently do not run". The rest read in the index only; "`stats::aggregate()`...", "`sort()` and `order()`...", "`unlist()` prefixes...", "`c(name = x)`...", "`vapply(...)`..." and "`match()` treats NA..." touch this diff's shapes and were not read in full.
- code-check-spatial.md, by heading: the start of "FWA lookup area follows watershed codes...". The rest in the index only (no spatial call in this half).
- code-check-shell.md: the index only (no shell in the diff).

index, diff and changed files read from file (the seasonal half; the groundwater half was not reviewed).

## What each token covers

| token | computed from | what the guarded code reads that it does not cover | outcome |
|---|---|---|---|
| `code` (recovery report, scores cache) | the 11 files of `ts_code_files`, gsdd's version and commit | R, Rcpp and the compiler, cd's build | the three-parameter arm is held to the stored baseline at 1e-10 before a verdict; nothing holds the seasonal arm's compiled run |
| `frame` | every field of the frame, recomputed on read | the water and air caches: the frame's provenance holds no md5 of them | the recovery names their md5 and `ts_recovery_first()` does not compare it; both scripts hold each station's refit to the frame's own fit at 1e-12, so a changed cache stops the run |
| `inputs` (scores cache) | both caches' md5 | none | - |
| rule md5 at 8d7ac6f4 | the rule file | none | unchanged since that commit |
| `Recovery: PASS` | three checks | see the last finding: two of its arms cannot fail | - |

No token gap changes a number.

## Findings

- **[severity: bug]** research/station_temperature_fill.md, "It does better where nobody expected it" (also CLAUDE.md, NEWS.md and issue #401's body) - The gain outside the group, 15.9 blocked and 15.6 leak-free, "over the margin", rests on two stations' own seasonal fits in the training set. 08HA002 and 08MH149 have fitted swings of 29.5 and 19.0 °C (the next largest is 8.8; the median 2.6) and equilibrium intercepts of -4.2 and -16.8, with response rates near a3 = 0.005: parameters the record does not pin down. Both are regulated, with no glacier, so both are outside the group. Every other fold's regression trains on them, and they move other stations' predicted intercept by up to 1.9 °C and the swing's sine part by up to 2.7 °C. With those two left out of the seasonal form's training alone (all 889 station-years still scored, the three-parameter arm as reported):

  | set | reported, blocked / leak-free | two fits out of training |
  |---|---|---|
  | rest, 157 | 15.9 / 15.6 | 7.3 / 6.7 (standard error 7.3 / 7.4) |
  | rest, natural, 96 | 10.8 / 10.4 | -1.3 / -2.0 |
  | glacier, 52 | 5.2 / 4.6 | 5.3 / 9.5 |
  | glacier, natural, 40 | -9.7 / -6.4 | -13.9 / -10.6 |

  The gain outside falls under the margin and vanishes at the natural stations. **The registered verdict does not change** (the group is still under 10 in both pools) and the reported numbers are what the rule computes. What is wrong is presenting the outside gain as a finding, and as the reason for #401 ("may give up about 13 to 16 °C-days"), with an interval that resamples scored stations and cannot show this: it holds the training set fixed. Checked with an `lm()` of my own for the predictions (equal to the cached ones to 7e-13) and the branch's run and degree-day functions; as a control, the same code with every station in training gave the cached values at 56 station-years of 14 stations within 3e-10. This is a check made after the scores were seen, so it bounds the claim and is not a new test.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/station_temperature_fill.md, "Its parameters are hard to predict" (also #401's body) - "The regression explains 4 % of the variance of the seasonal form's equilibrium intercept held out, against 33 % for the three-parameter form's" is mostly the same two stations. Blocked, without them it is 29 % against 33 % (leak-free 25 % against 30 %). The rest of the bullet holds without them: the sine part stays at none (1 %), the cosine part goes from 11 to 14 %, and the slope is poorly predicted (4 % against 34 %). The reported 4 % is computed correctly; the comparison it is used for is not supported. Changes no verdict.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/station_temperature_fill.md, "It helps the season's total, not its days" (also #401's "What to be careful of") - "Daily RMSE is slightly worse for the seasonal form in both sets, by 0.01 to 0.05 °C" is true only as a mean over station-years, which is how `run_table()` (scripts/temp_seasonal.R:130) takes `rmse`. The GSDD gain it is set against is a mean over stations. Averaged over stations as the statistic is, the seasonal form's daily RMSE is **better** outside the group, by 0.015 (blocked) and 0.018 (leak-free), and worse in the group by 0.060 and 0.066:

  | seasonal less three-parameter, °C | over station-years (as printed) | over stations (as the GSDD error) |
  |---|---|---|
  | glacier, blocked / leak-free | +0.039 / +0.051 | +0.060 / +0.066 |
  | rest, blocked / leak-free | +0.021 / +0.013 | -0.015 / -0.018 |

  So for 157 of the 209 stations the sentence changes sign with the weighting, and the report's score tables put the two weightings side by side without saying so. #401 proposes a rule clause for "the season improves and the days do not" on this. Changes no verdict.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** research/station_temperature_fill.md, "Recovery, run first" - "so a real swing of 3 °C at the glacier stations, shared by them all, would have been seen" claims more than the recovery shows, and contradicts "The glacier stations cannot settle it" above it. The recovery made one noise draw per station; at 3 °C its gains were 15.8 and 20.0. Resampling its 52 stations, both pools reach 10 in 76 % of 10,000 resamples. Its standard error there is 8.5 °C-days, and the real scores' is 17.7, twice as wide, so in the real data a true gain of 16 would reach 10 roughly 6 times in 10 in one pool (normal approximation). What is supported: in the one simulation run, the rule took the form at 3 °C. Changes no number or verdict.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** scripts/temp_seasonal_recover.R:16-22 and 103-105, printed in data/checks/temp_seasonal_recover.txt "## Checks" - The "on neither set" half of check 2 and the "not outside" half of check 3 cannot fail for the set `rest`: both read `verdict$taken`, which `ts_verdict()` sets to `read & both & can`, and `can` is FALSE for `rest` whatever the scores (`ts_adopt`). In this run, at 6 °C the set outside, which has no seasonal term, beats the margin in both pools (26.5 and 25.0), as it does at 3 °C (11.1 and 10.8), and check 3 prints "taken in the group and not outside: PASS". The header's "so the pass is shown able to fail" holds for the group alone. The write-up does disclose the outside gains, and the group's own checks are real, so the PASS and the verdict stand.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked and right

- Headline gains recomputed from the cached GSDD without the branch's code: 5.19 / 4.58 in the group, 15.92 / 15.61 outside, -9.71 / -6.39 at the 40 natural group stations, 10.82 / 10.44 at the 96 natural others. Group sizes 52 and 157.
- Every run's GSDD error by set, and bias and RMSE by set, agree with the report. The 90 % intervals agree within 0.5 under another seed, but for the natural group stations' (within 0.7).
- Both forms' regression predictions in both pools equal an independent `lm()` to 7e-13. The three-parameter regression arm equals the stored baseline exactly at all 889 station-years in both pools.
- scripts/temp_seasonal.R rerun from its cache in a scratch clone: the report is byte-identical. Both test files pass there (15 tests, none skipped).
- The rule file is unchanged since 8d7ac6f4, which holds the rule and its test only and is older than the lib, the recovery and the scores.
- The simulated phase, 0.6, is typical of the real fits: 37 of the 52 group stations fall between 0.5 and 0.7.
- The write-up's table, intervals, own-fit gains (0.11 to 0.12, over station-years), medians of the swing and the recovery's quoted gains agree with the two reports.
- Calls into the baseline's lib and #325's forms match their signatures and column orders.
- Private text in the added lines: searched for host names, home paths, logins and addresses. One hit, a loopback address in a usage comment in scripts/temp_trait_candidates.R (the other reviewer's half); no other hit.

## Not checked

- The recovery was not rerun, and the 90-minute timing in CLAUDE.md was not measured.
- The two-stations check left the three-parameter arm as reported: dropping the same two from its training moves its predicted theta by at most 0.064, 0.016 and 0.11.
