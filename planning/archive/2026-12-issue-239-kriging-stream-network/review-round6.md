# Review round 6: the fixes of round 5, before the rule is registered (#239)

Read at 1dcccfb5; line numbers are from it.

## Checklist read

- `code-check.md`: the prose of the 14 H3 under "## Mechanisms", table rows skipped, long lines cut at 420 to 900 characters; the end of "A guard's scope, escape hatches, and remedies" cut. The rules outside "Mechanisms" by heading only (about 28).
- `code-check-r.md`: 4 headings read (`identical(-0, 0)`; `expect_false(identical(x, y))`; n random resamples; `$` partial match, in part). The first 60 or so others by index line, the rest not.
- `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: not read; the diff has none of their code.

index, diff and changed files read from file: the index in part; the diff, `scripts/temp_kriging_rule.R`, `scripts/temp_kriging_lib.R`, `scripts/temp_kriging_recover.R`, `review-round5.md` and the pilot's part of `findings.md` in full; the test file in part.

## The set

**Size 38: 13 sentences of the rule, 9 comments and strings of the recovery and the lib, 3 functions or call sites, 13 states. Checked 38.** "Run" means probed here.

### `scripts/temp_kriging_rule.R`

| # | lines | claim | verdict |
|---|---|---|---|
| 1 | 20-22 | line 2's statistic was seen to pass before registration | true |
| 2 | 21-22 | over 20 standard errors below 0 in each planted pool, on covariances fitted in the pilot's sets | true, and on every theta. Run again from the 20 sets' own fits: -20.5 to -28.1 over the nine |
| 3 | 22 | 0 in the leak-free pool | true (`findings.md`; `pilot_2_exact.log`: 0 on each theta) |
| 4 | 22-23 | "Also seen: the same with the network's share under truth A at 0.35 and 0.45" | **false as it reads: finding 1a** |
| 5 | 23 | "a trial of the recovery on 2 of the pilot's sets" | **2 sets of each truth, 6 of the 60: finding 1b**. That they are the pilot's own sets is true (run: set A1 is the same draw) |
| 6 | 11 | the list is what had been seen at registration | **leaves out the blind check's own run: finding 1c** |
| 7 | 51 | the expected value takes the fitted covariance as given | true |
| 8 | 51-52 | the simulated value is too noisy to see a small leak through the covariance alone | true (round 5's figures: about 6 to 8 % at 50 sets) |
| 9 | 52-54 | the recovery also stops unless every such refit is unmoved | true of one simulated set; **the scope is not stated: finding 2** |
| 10 | 53 | "every one of those stations" | true: the 97 `leaky` stations |
| 11 | 53 | "the fit and the prediction" | true: `identical()` is over mean, sd, df and the fits' rows |
| 12 | 54 | "every theta outside the training set is changed" | true (run) |
| 13 | 1-156 | the rest, top to bottom, against the code and `findings.md` | no other false sentence found |

### The recovery and the lib

| # | where | claim | verdict |
|---|---|---|---|
| 14 | recover 10-12 | "on one simulated set ... no leak-free fit may depend on a theta outside its training set" | true, and it states the scope. The other 112 stations reuse the blocked fits, which `tkg_cv()` does not count as leak-free fits |
| 15 | recover 29-31 | the pilot's projection is of the simulated z of lines 1 and 3 | true |
| 16 | recover 31 | in the leaky pools that z is read by no line | true: the verdict only asks that it is finite |
| 17 | recover 107-108 | one refit at each station with a related station in another fold, on the same set | true: same seed and call as `one_parity()` |
| 18 | recover 204 | the stop's message | true of what it counts |
| 19 | recover 296 | the report's line | **the scope is not stated: finding 2** |
| 20 | recover 208 | "parity held" also covers the blind check | true: "parity" is kept only after both |
| 21 | lib 223-224 | `tkg_blind()`'s comment | true as the definition of the check |
| 22 | test 314-327 | the comment on `peeks` | true: covariance from all 45 rows, weights on the training rows |

### Functions and call sites

| # | what | verdict |
|---|---|---|
| 23 | `tkg_blind()` | run: every theta outside the training set changes, none inside does |
| 24 | `one_blind()` | run through `tkg_cv()` with a recording predictor: it refits 97 stations, exactly `leaky`, and each training set is the one `one_blind()` builds |
| 25 | the call at recover 201-205 | every name it needs is exported or sourced on a worker; the workers are stopped before `stop()` |

### States

| # | state | what happens |
|---|---|---|
| 26 | the real predictor | run on SSN2's example: blind, TRUE |
| 27-29 | a predictor that reads the mean, the variance or the covariance with a trait over all rows | run: FALSE, caught |
| 30 | a predictor that reads one held-out value | run: FALSE, caught |
| 31 | the kriging's starts taken from every row's variance (one edit to `tkg_predict()`) | run: FALSE, caught |
| 32 | a predictor that reads only differences between left-out rows | the shift is one constant, so it can pass. Run: a slope fitted on the left-out rows alone passes; two others failed only through rounding. Not reachable here: a REML fit that reads left-out rows reads them with the training rows, and that moves. A bound of the check, not a finding |
| 33 | a fit that fails and falls back | run: TRUE, honestly. Failing on one side only would differ in `failed` and be caught |
| 34 | an honest fit that is not deterministic | would stop the run, so it fails toward a stop. It repeated bit for bit here |
| 35 | a rerun from cache | the check does not run again and the line is printed. True: `parity.rds` exists only after both checks passed |
| 36 | the key | the code md5, frame, network, seed and inputs line, the same as the sets'. A `parity.rds` from before this diff is under another key |
| 37 | the check fails | no `parity.rds`, no sets, no report; the old report is already removed, so nothing can be scored |
| 38 | a run killed between the two checks | `parity.rds` is absent, so both run again |

## Do the fixes close round 5

- **Finding 1 (a leak through the covariance):** closed. The false sentence is gone and the check catches such a leak (states 28, 29, 31). What is left is the scope, finding 2.
- **Finding 2 (what had been seen):** closed for the main fact, line 2's statistic, which I reproduced. The sentence added after it is not right: finding 1.
- **Finding 3 (the pilot's projection):** closed.

Private text in the diff: searched for home paths, email addresses, local hosts, machine names and local env files; none found.

I did not run the test file. The coordinator's log of it ends with no failure, but was written at 20:25, before this commit.

## Findings

No wrong number and no bug in the code. Both findings are sentences of the rule, so they cost nothing now and an amendment after registration.

- **[severity: fragile]** scripts/temp_kriging_rule.R:22-23 — **1. The "Also seen" sentence does not say what was seen.** Inside round 5's fix.
  - **a. "The same" at shares 0.35 and 0.45.** The sentence before it is about line 2's statistic passing at over 20 standard errors. What was worked out at those shares (`exact3.R`; `findings.md:111`) is the *simulated* leak: its mean, its spread per set, and how many sets a z of -4 would take (889 / 3,570 / 2,912 and 567 / 2,331 / 1,863). It came from new sets of its own, not the pilot's, and says line 2 as first planned could not be met there either. No standard error of the weights' leak was worked out at those shares.
  - **b. "2 of the pilot's sets"** is 2 sets of each truth, 6 of the pilot's 60 (`pilot_2_exact.log`). Line 16 counts "20 sets a truth".
  - **c. The blind check's own result is missing.** Lines 52-54 now make it a condition of the recovery, and it is running before the registration (`blind_check.log`, started 20:34, empty when I read it; an unregistered rule only lets the script run as a pilot). By the time the rule is registered its result will have been seen, as line 2's had.
  - **Why it matters:** the list lets a reader judge what the rule was written knowing.
  - **Fix:** for example: "Also seen: how many sets the simulated leak would take with the network's share under truth A at 0.35 and 0.45; a trial of the recovery on the first 2 of the pilot's sets of each truth; and the check with tkg_blind() below, on one set under the pilot's seed", with its outcome once it ends.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/temp_kriging_rule.R:52-54 and scripts/temp_kriging_recover.R:296 — **2. Neither the rule nor the report says the blind check runs on one simulated set.** Inside round 5's fix.
  - `one_blind()` draws one truth A set and checks 97 refits a theta. The recovery makes 97 leak-free refits a theta in *each* of truth A's 50 sets, 4,850 (counted in a pilot set: 291 rows over three theta), and that count is printed in the same report's table of fits.
  - The report's line, "each of the 97 leak-free refits a theta stays identical", and the rule's, which follows a paragraph about statistics over the sets, read as covering all of them. Only the recovery's header (line 10) says "on one simulated set".
  - **Why it matters:** the check itself is enough, since the code path does not depend on the draw. The registered claim is wider than what is tested.
  - **Fix:** add "on one simulated set" to both.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
