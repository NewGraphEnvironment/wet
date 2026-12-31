# Review round 3: guards and sentences, enumerated (#239)

Read at b4fce424; line numbers are from it. While this ran, the working tree gained the first network report and one uncommitted line in the rule file (`tkg_nearest_m <- 30104`), which matches the built network (30,103.9 m). The first build had finished, so the reader and the fits were tried on the real network, read-only, with simulated theta only.

## Checklist read

- `code-check.md`: the prose of all 14 H3 under "## Mechanisms" (table rows skipped, long lines cut at about 1,200 characters). The other headings by index line only.
- `code-check-r.md`: 9 headings read (long lines cut): `on.exit()` at top level; regenerated binaries; tests that silently do not run (opening); `$` partial match; zero-length `paste()`; `identical()` on two reader results; `sort()` and `order()` (opening); a global option; never name a durable artifact by a hash (opening). The rest by index line only, `match()` and NA and "Rscript reads a script as it runs" among them.
- `code-check-spatial.md`: 6 headings read (`st_as_binary()`; canonicalize geometry; geometry column; GeoPackage is SQLite; a name is not a key; a GDAL failure partway, opening). The rest by index line.
- `code-check-shell.md`, `code-check-python.md`: not read; no shell or Python here.

index, diff and changed files read from file: the index in part (the general file's section in full, the R file's headings, the spatial file's not printed); the diff file not read, because the six scripts and three tests were read whole from the tree.

## Set A: guards

Listed from the parse trees: 109 members (every `stop()`, each `stopifnot()` argument, `fail()`, and calls to `check()`, `same_code()`, `tkg_code_same()`, `file.remove()`), plus 19 found by reading that refuse or reuse without such a call. **Size 128, checked 128**: by reasoning, and by a probe where the table says so.

"holds" means the concrete bad input named is refused and no state of the same kind was found to slip past.

### `scripts/temp_kriging_network_lib.R`: 24 of 24 (frozen)

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 20, 23 | a segment twice; a `node` step to a segment not held, or to none | holds |
| 35, 38 | a station's segment, or the cut, not in the tree; two cuts | holds |
| 94, 98, 104 | a share that is 0, `NA` or infinite; a subset missing a path segment; a loop | holds |
| 116, 117, 150 | a station off the subset, listed twice, or off its segment (`NA` errors) | holds |
| 173 | two matrices in different orders | holds |
| 184, 190, 192 | no own-line table; other gauges; a segment that is not digits | holds |
| 209, 218 | a missing file; a recipe short of a part or with two values | holds |
| 241, 247 | an object with other or more stations; a matrix naming an unknown `pid` | holds; run on the real network |
| 263, 267, 273 | no report; a tag absent or twice; no cache | holds |
| 277 | key, recipe or content not the report's | holds (`net$checks` is outside the content md5: printed only) |
| 280, 284 | either network file edited; a distance file changed, added or gone | holds |

### `scripts/temp_kriging_network.R`: 27 + 3 of 30 (frozen)

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 35 | another SSNbler, or one with no commit recorded | holds |
| 41, 43, 70 | a gauge not in the frame; two stations on a segment; an unknown step method | holds |
| 80 | tree connection other than the frame's pairs | holds |
| 89 (extra), 102 | pilot tables absent (prints "not checked"); a pilot edge, role, step or value that differs, `NA` too | holds |
| 116 | a line missing, multi-part or out of order | holds |
| 148 (extra) | the key: code, frame, tree, lines, placement, SSNbler, SSN2 | holds |
| 154, 222 | the two `fail()` wrappers | hold |
| 169, 175, 183, 188 | a node error; other outlets; other edge relations; a station off its segment | hold |
| 196, 203 | an additive value off by more than 1e-9; an `ssn_check()` that is not TRUE | hold |
| 223 to 225, 227, 228 | recipe or stations; additive values; outlets and which pairs share a network; distances; connection | hold on a build and on a cached read. The `network` column is not compared here; `tkg_ssn()` compares it at every load |
| 232, 240, 247 | the two files edited during the run | holds, before the rename and before the report |
| 235 (extra), 239, 241, 245, 246 | reuse only of a finished network; checked before and after the rename; a rename that fails | holds |

### `scripts/temp_kriging_lib.R`: 24 + 4 of 28

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 14 | a rule with no full commit | holds |
| 40 | an object whose `pid`s or network numbers are another's | holds; passes on the real network |
| 59, 61, 62, 63, 67 | inputs that do not line up; a held-out row in training; a value not finite; no distances; too few stations | holds |
| **81**, 98 (extra, the retry) | a search that "did not converge" | **covers part: finding 1** |
| 86, 90, 103 | a row not predicted; a prediction not finite; a second error | holds |
| 122, 124 to 125 (extra) | a twice-failed fit: stops the real scores, counted in the recovery | holds |
| 147, 149, 161 | `tb_cv()`'s own three refusals | holds |
| 162 (extra) | reuse of a blocked fit only where the training set is the same | holds |
| 277, 284, 297 | a listed file missing, or moved between hash and load | holds |
| 271 to 294 (extra) | the code md5: 11 files, SSN2, gsdd | holds (R, sf and Matrix outside it, known since round 1) |
| 303 | code moved before a write | holds where it is called; **not called before the recovery's sets are kept: finding 4** |
| 311 | `WET_WORKERS` not a whole number | "2.5" is taken as 2 (probed); no result depends on it |
| 319, 320, 326, 330 | recovery report missing, not HEAD's, another frame, code, network or rule, or any of its 4 PASS words missing | holds |

### `scripts/temp_kriging_rule.R`: 4 + 5 of 9

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 47, 49, 55 | a pool or theta missing or twice; a z that is not finite; a share missing, `NA` or outside 0 to 1 | holds |
| 58, 59, 60 (extra: PASS lines 1, 2, 3, and the failed-fits line) | exactly ±3, and one theta alone failing | hold. The failed-fits line is per truth, as it says |
| 18 to 20 (extra) | the boundary test: network share under 1e-4, or a range past the longest distance | does what its comment says |
| 82 | a score missing or not finite | holds; **a tie is not refused or named: finding 2** |

### `scripts/temp_kriging_recover.R`: 11 + 5 of 16

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 37, 41 (extra, the pilot switch) | a pilot count that is not a number | "0.5" is read as 0, the full run: a crafted launch, named once |
| 43 | the old report left in place | removed, after the rule check |
| 51 (2), 58 | another frame or order; codes that do not give the related pairs | holds; run on the real frame |
| 64 | truth B's distance not the network's, `NA` too | holds |
| 77 (extra, the key), 157 to 160 (3 extra: sets, end-to-end sets, parity reused) | a kept result from other code, frame, network, seed or caches | the key holds; **what is kept under it is not checked against the code: finding 4** |
| 83 | a set not moved into place | holds |
| 152 | a station with no series | holds |
| 175, 181 | a worker on other code; no-network kriging off the regression by 1e-8, `NA` too | holds |
| 287 | code moved before the report | holds |

### `scripts/temp_kriging.R`: 19 + 2 of 21

| lines | claims to refuse; input tried | verdict |
|---|---|---|
| 36 (2) | another frame or order | holds |
| 50, 56 | stored scores of another run; statistics or verdict that do not print as the report's | holds |
| 59 (3) | another station or theta order; theta not the frame's fits | holds |
| 79 and 80 (extras), 82 | a cache of another frame, code, inputs, network or rule | holds |
| 89, 106, 123 | a station with no series; a worker on other code; the no-network parity | holds |
| 135, 273 | code moved before the scores, and before the report | holds. At 273 the message says "nothing was written", though the scores file was |
| 146 (3), 148 | a station-year missing, unmatched or with another `NA`; a GSDD off by 1e-10 | holds, on a cached rerun too |
| 174 (2) | a verdict the kriging changed | holds |

## Set B: sentences

**96 printed strings** (network 26, recovery 31, scores 30, the verdict's 5, `tkg_beside()`'s 4; blank lines left out, a table counted as one) and **53 header sentences or clauses**. **Size 149, checked 149.** The network report's were also read against the report the first build wrote: its counts add up (44 outlets, 209 stations, 21,736 pairs).

| source | strings | verdict |
|---|---|---|
| network, lines 262 to 269: title, key, content, frame, tree, md5s, builds | 7 | true, and from the recipe on a cached rerun |
| network, 271 to 281: lines by role, moved ends, gaps, outlets, sizes, moved stations | 8 with the gap lines | true with 0 gaps, with 0 moved ends (prints 0 mm) and as built |
| network, 283 to 289: the checks, and both forms of the pilot line | 7 | true. On a cached rerun the additive line is the build's own numbers |
| network, 291 to 295: pairs, nearest station | 4 | true |
| recovery, 253 to 266 with the three truths: identity, counts, shares, truth B's range, parity | 14 | true. The parity is on one simulated set, which the header says and the line does not |
| recovery, 268 to 281: known values, held-out theta, gains, covariances | 12 | true. `leak_z` prints `NaN` under truth C (0 over 0); no line reads it |
| recovery, 282 to 286: end to end, failed count, checks | 5 | **the end-to-end table leaves out station-years without saying so: finding 3** |
| the verdict's text | 5 | true at ±3 exactly and at 1 % exactly |
| scores, 236 to 247: identity, parities, counts | 12 | true from cache; the count is right with a station-year missing in one pool or both |
| scores, 250 to 253: scores by run | 4 | **"gap is to the benchmark" is over other station-years if one is missing: finding 3** |
| scores, 254 to 258: heading, interval, better of the two | 3 | true; a tie counts as not better |
| `tkg_beside()` | 4 | **a tie reads "beats": finding 2. The cost line mixes two sets of station-years if one pool lacks one: finding 3** |
| scores, 260 to 272: neighbours, theta, covariances, fits, breakdowns | 11 | true |
| header, network lib | 6 | true |
| header, network script | 10 | true ("the same report" needs the pilot's tables still in the database) |
| header, candidate's lib | 5 | true |
| header, rule | 4 | true; the rest is written at registration |
| header, recovery | 19 | **"scored on GSDD as the real run scores it" is not so for a missing GSDD: finding 3.** In the pilot the known coefficients are still drawn under seed 239 |
| header, scores | 9 | true; the third parity runs when the scores are made, not on a cached rerun |

One comment outside the headers is the wrong way round: `scripts/temp_kriging_network_lib.R:235` says `one` holds, per station, how far it is above the meeting point. `one[i, j]` is station j's distance, not i's (on SSN2's example, all 221 flow-connected pairs with a 0 have it on the upstream station's row). Every use adds or tests both sides. It changes no result and no printed line, so it is not worth a rebuild.

## Findings

**Neither frozen network file has a finding. No rebuild is needed.**

- **[severity: bug]** scripts/temp_kriging_lib.R:81, 97-101 — **1. SSN2's convergence code does not say the fit found the best covariance, and some fits miss it badly.** The check takes code 0 as a good fit. The code says only that the search stopped; the range has more than one optimum, so a fit can stop at one with no network part while a much better one exists. It is then neither retried nor counted, and shows as an ordinary fit on a boundary.
  - **Run:** the real network and traits, truth B, 24 simulated sets by 3 thetas, all stations in the fit. Each was fitted as the script does, and once more from `tkg_start()`'s values. All 72 returned code 0. In 2 of 72 the script's fit was worse than the other by more than 2 log-likelihood units: set 3 `rate`, −189.7 against −177.6, network share 0.001 against 0.89, range 25,872 km against 21 km; set 15 `eq0`, −363.4 against −357.0, share 0.001 against 0.73.
  - The other start is no cure alone: it was worse by more than 2 in 6 of 72. With only two starts compared, 2 in 72 is a lower bound.
  - **Why it matters:** the missed fits predict as the regression does, so the recovery and the real scores understate the network, fold by fold, with nothing in either report to show it. The model is described as fitted by REML, and these are not the REML estimates.
  - **Fix:** fit from both starts every time (or from a few fixed ranges) and keep the higher likelihood; count how often they disagree. It must be settled before the pilot and the registration, since it is part of the model. The network's files are not touched.
  - Inside an earlier fix: yes, round 1's convergence check.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/temp_kriging_rule.R:87 — **2. A tie is printed as a win.** `if (g >= 0) "beats"` at one decimal gives "it beats the regression by 0.0 blocked, and is worse than the regression by 0.0 leak-free".
  - **Run:** `tkg_beside()` with 293.9 against 293.9, and 298.04 against 298.0, printed exactly that. The state is reachable: where the fit finds no network the predictions are nearly the regression's (within 0.0003 of theta's spread in one truth C fit on the real network).
  - The baseline's rule calls scores equal at one decimal a tie. Compare the rounded values and say "equals". After registration this needs an amendment.
  - **Rule:** none

- **[severity: fragile]** scripts/temp_kriging_rule.R:89, 94-95; scripts/temp_kriging.R:166-171, 184-189; scripts/temp_kriging_recover.R:246, 282-284 — **3. When a station-year has no kriging GSDD, some printed numbers compare different station-years.**
  - `tkg_beside()`'s cost line takes leak-free less blocked. Each pool is read on its own station-years, so a year missing in one pool only moves both costs. **Run** on the stored baseline: the regression's cost is 4.1; with the only year of one of the 77 single-year stations missing in the leak-free pool alone, it prints between 0.9 and 5.5.
  - The kriging's `gap` in the scores table, and the `benchmark` column beside it at line 187, are against the benchmark on all station-years. The report counts the missing ones but does not say its kriging rows are read without them.
  - The recovery's end-to-end table uses `tb_statistic()`, which drops the station-year for every run and returns `left_out`, which is not printed. The header says these sets are scored "as the real run scores it"; the real run handles this case differently.
  - **How likely:** not seen. None of the 5,334 stored baseline predictions lacks a GSDD, nor did 75 simulated runs at the 15 coldest stations. The scoring script handles the state on purpose, so its sentences should hold in it.
  - **Fix:** read the cost line on station-years both pools have; print `left_out` under the end-to-end table; say in the scores table which station-years the kriging's rows use.
  - Inside an earlier fix: the cost and gap are beside round 2's count, not made by it.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** scripts/temp_kriging_recover.R:80-84, 183-187 — **4. The recovery keeps its sets with no check that the code is still the hashed code.** `tkg_code_same()` runs once, before the report. Rscript reads the script as it goes, so an edit made between the hash (line 33) and the point where the run block is read (after the caches load, under a minute here) can change `one_set()` or `one_e2e()`. The sets are then kept under the old code's key. The report is refused, but once the edit is undone the next run reads those sets as good.
  - Found by reading, not run; the window is short. It is the defect round 1 fixed in the network script by checking before the rename. The lib's comment (lines 269-270) says the files are hashed "again before a run writes", which is not so for the sets, and the refusal says "nothing was written".
  - **Fix:** call `tkg_code_same(code)` once after the workers' check (line 176), before any job. Everything a job runs has been read by then.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Checked beside the two sets

- On the real network: `tkg_network_read()` and `tkg_ssn()` pass in a few seconds; the stations are in the frame's order; 24 are alone; the upstream pairs give `related`; with no network part the kriging is the regression to 4e-13 in the one fold tried.
- Workers may open the object at once: `ssn_import(overwrite = FALSE)` leaves the existing `binaryID.db` alone.
- Private text in the six scripts and three tests: searched for login names, host names, home paths, local env files and private repositories; none found. The one database host is the public default.
