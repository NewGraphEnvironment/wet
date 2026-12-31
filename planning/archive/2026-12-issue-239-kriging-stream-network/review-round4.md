# Review round 4: the round 3 fixes, enumerated (#239)

Read at 312af2c9; line numbers are from it.

## Checklist read

- `code-check.md`: the prose of all 14 H3 under "## Mechanisms" (table rows skipped, long lines cut at 420 to 900 characters). The other headings not read beyond their index lines.
- `code-check-r.md`: 8 headings read, long lines cut: Rscript reads a script as it runs; a `function(...)` mock; `tolerance` is relative; `tryCatch(warning = )`; `data.frame()` recycles; `$` partial match; an uncaught error under `error`; numeric routines and `round()`. The rest by index line, as far as the index was shown.
- `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: not read; the diff has none of their code.

index, diff and changed files read from file: the index in part (its first page and the headings used); the diff and the six changed files in full.

## The set

**Size 60, checked 60.** "holds" and "true" mean in every state asked about, unless the row says otherwise. The states: a start missing, all missing, `network = FALSE`, no test rows, a fallback row bound with the others, `Inf` in `short`, a station with no year left, no missing year, 0-row frames, a rerun from cache.

### `scripts/temp_kriging_lib.R`

| # | lines | statement | verdict |
|---|---|---|---|
| 1 | 51-52 | the fit is the best of SSN2's own start and `tkg_starts` by restricted likelihood | true |
| 2 | 52-53 | a start that errors or does not converge is passed over | true (probed: own start failing, and all) |
| 3 | 53-54 | "When none is left the error has class `tkg_fit_failed`" | true, and **not the only way to that class: finding 2** |
| 4, 5 | 54-57 | `starts`; `short`, `Inf` where SSN2's own start gave none | true |
| 6 | 117-119 | "a fit that failed from every start is counted" | **not the only one counted: finding 2** |
| 7, 8 | 76-83 | starting sill and nugget as shares of the training variance; none given for SSN2's own | holds; the values are starts, not fixed |
| 9, 10 | 85, 87 | refuses a search that did not converge, or no finite likelihood | holds |
| 11 | 90 | four starts; one with `network = FALSE` | holds (one call counted) |
| 12 | 91-92 | errors caught start by start | holds |
| 13 | 93-96 | "no start gave a fit" | **false when the prediction is what failed: finding 2** |
| 14 | 97 | fails when all are bad | holds; the message is SSN2's own start's |
| 15 | 98-99 | highest kept; a tie goes to the first | holds; `-Inf` never wins, since one start is good by then |
| 16 | 101-107 | predicts from the kept model; no test row, no prediction | holds |
| 17 | 104 | a row not predicted is now a plain stop, not a counted failure | holds |
| 18 | 108 | a prediction that is not finite is a failure | holds, with 13's message |
| 19, 20 | 109-111 | covariance and boundary of the kept model | holds; `network = FALSE` gives sill 0, range `Inf`, boundary `FALSE` |
| 21, 22 | 112-113 | `starts` and `short` on every row | holds; a fallback row reads 1 and 0 and binds with the others; `NaN` cannot arise |

### `scripts/temp_kriging_rule.R`

| # | lines | statement | verdict |
|---|---|---|---|
| 23 | 7-8 | more than one peak; the search can stop on a low one and report that it converged | true (again here: one of 6 fits 1.17 short, all 4 starts converged) |
| 24, 25 | 8-10 | four starts, the highest kept; what a start gives | true |
| 26 | 10-11 | "a fit fails when all four do" | **not the only way: finding 2** |
| 27, 28 | 12-14 | the starts; the 0.5 margin | match `findings.md` and the test; the margin is used in both reports |
| 29, 30 | 31, 41-42 | the share that may fail, truth by truth | true |
| 31 | 69 | "Fits that failed from every start" | **as 26: finding 2** |
| 32 | 78 | the same station-years in both pools | true |
| 33, 34, 35 | 87-88 | a tie at one decimal reads "equals" | holds. It rounds the difference, so 298.0 and 298.0 can still read "by 0.1" when the two are 0.08 apart; that is a true difference |

### `scripts/temp_kriging_recover.R`

| # | lines | statement | verdict |
|---|---|---|---|
| 36, 37 | 177 | the code checked before any job; "all a job runs has been read by now" | true: the job functions are defined above, the run block is parsed whole, and the workers' files are compared at 173 |
| 38 | 234 | the pilot's `own_start_short` | holds; a failed fit counts as not short |
| 39 | 242 | the column, over the fits that did not fail | holds; `Inf` counts as short |
| 40 | 249 | `left_out` a set | holds |
| 41 | 282 | what `own_start_short` counts | true, with a start that gave none read as `-Inf` |
| 42 | 289 | "where a run has no GSDD" | **not only a run: finding 3** |
| 43 | 290 | fits and failed | true |

### `scripts/temp_kriging.R`

| # | lines | statement | verdict |
|---|---|---|---|
| 44 | 152-153 | the comment: the regression and "the benchmark in its gap" on the same years | true |
| 45, 46 | 159-160 | a year missing in either pool leaves both | holds; with none missing the 0-row frame keeps every row |
| 47 | 167-169 | the benchmark on those years | holds; with none missing it equals the stored one (difference 0) |
| 48 | 174 | the kriging's gap | holds |
| 49 | 191 | the benchmark by neighbours | holds; a station with no year left is dropped from the mean, though `stations` still counts it |
| 50 | 212 | the column | holds, from cache too: `short` is stored and the code is in the file's name |
| 51 | 253 | "the kriging's rows, and what is set beside them, are read on the other %d" | **false for two of the tables if a year is missing: finding 1.** True with none missing |
| 52, 53 | 273-274 | the heading and what the column counts | true |

### The two tests

| # | lines | statement | verdict |
|---|---|---|---|
| 54, 55, 56 | lib 145-194 | the best start kept; a failed one passed over; none stops or falls back | true. The mock's `predict` never fails, so finding 2's state is not reached |
| 57 | lib 196 | "the kept fit is the best SSN2 gives from the four starts" | the body compares it with SSN2's own start only; the other three are in the mocked test |
| 58 | lib 206 | the likelihood at the kept covariance is the one reported | true |
| 59, 60 | rule 30-37, 95-96 | the starts and boundary; the tie | true |

## The questions asked

- **Are the likelihoods comparable between the starts?** Yes. Each fit has the same rows, traits and method, and SSN2's `logLik()` is minus half its optimiser's value from one function; a start changes only where the search begins. Checked on the real network with simulated theta, one fold held out, 6 fits: `short` equals the difference in restricted log-likelihood worked out by hand from `tkg_cov_td()`, to the 4 digits printed (0 to 1.17). All 24 starts converged and every prediction was finite.
- **Stale sentences?** None in the six files: no `tkg_start()`, "tried once more", "two times" or `tries` is left. `planning/active/task_plan.md` still describes the one retry in Phase 2; `findings.md` records the change.
- **Does each fix close its round 3 finding?** 1 (the best fit): yes. 2 (ties): yes. 3 (missing years): the cost line, the gap, the neighbours' table and the recovery's count, yes; the sentence that explains it is too wide (finding 1) and the recovery's is a little narrow (finding 3). 4 (code checked before the sets are kept): yes.
- **Tests:** both files run from a copy of 312af2c9: 121 expectations, none failed, skipped or in error.
- **Private text** in the diff: read for login names, host names, home paths, local env files and private repositories; none found.

## Findings

None changes a number in the state seen so far (no missing GSDD, no failed prediction). The three are sentences or messages that are false in a state the code handles on purpose. All three files are in `tkg_code_files`, so they are cheapest to settle before the registration.

- **[severity: fragile]** scripts/temp_kriging.R:253 — **1. "what is set beside them" is not true of two tables when a station-year is missing.** The line says the kriging's rows and what is set beside them are read on the station-years that are left. In "Scores by run" the regression's rows, and in the five breakdown tables (`by_station`, line 165) every stored column, stay on all 889.
  - **Run:** this script's own statistic and report code on the stored baseline, with made-up kriging rows equal to the regression's less 3 °C-days, and one station's only year missing in the leak-free pool. The line printed "the other 888". The sub-drainage table then set the regression at 178.5 beside the kriging at 196.8 for 07E, although the kriging's rows were made from the regression's. "Scores by run" printed the regression at 293.9 where it is 295.2 on the kriging's years.
  - **Why it matters:** a reader told the columns share their years would read the 18 °C-days as the kriging's. No missing GSDD has been seen in the stored runs, so the state may never arise.
  - **Fix:** name what is on the other years (the gap, the lines beside the baseline, the neighbours' table) and say the stored runs' rows and columns stay on all of them; or read the breakdowns' stored columns on the kriging's years.
  - Inside an earlier fix: yes, round 3's finding 3.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** scripts/temp_kriging_lib.R:93-96, 102, 108; scripts/temp_kriging_rule.R:11, 69 — **2. A prediction that fails is reported as "no start gave a fit".** `fail()` is also called when `predict()` errors or returns a value that is not finite, after up to four starts have given a fit. The message, the recovery's line "Fits that failed from every start" and the rule's "a fit fails when all four do" are then false. The other converged starts are not tried; before this change a failed prediction did get the second start.
  - **Run:** SSN2's bundled example with `predict()` made to fail: all four starts fitted, and the error was `tkg_fit_failed`, "no start gave a fit: planted: predict".
  - **Why it matters:** in the real scores it stops the run and names the wrong cause; in the recovery it counts toward the 1 % limit under a wrong label. The rule's sentence is about to be registered. Not seen in practice: the 6 real-network fits here all predicted.
  - **Fix:** give the prediction its own message, and say in the rule and the printed line that a fit also fails when the kept one cannot predict.
  - Inside an earlier fix: yes, round 3's finding 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/temp_kriging_recover.R:289 — **3. The count also holds station-years where no run lacks a GSDD.** `tb_statistic()` leaves a station-year out when any run has no GSDD or when `gsdd_obs` has none, and here `gsdd_obs` comes from the simulated record. The line gives only the first cause. `data/checks/temp_baseline.txt` says "no GSDD in some series", which covers both.
  - Found by reading. Whether a simulated record ever lacks one is not known: the probe on the coldest station-years did not finish on the busy machine.
  - **Fix:** "where a run or the simulated record has no GSDD".
  - Inside an earlier fix: yes, round 3's finding 3.
  - **Rule:** none
