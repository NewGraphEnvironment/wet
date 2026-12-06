# Code-check round 1: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (tables and evidence blocks skipped). The other sections' headings were read from the index only (not read: 27).
- code-check-r.md, by heading: "Tests that silently do not run"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…"; "`sort()` and `order()` collate by `LC_COLLATE`…"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`identical()` on two reader results tests the reader, not the file"; "`tolerance` in testthat is RELATIVE…"; "A `skip_if_not()` skips only its own `test_that()` block" (7 read; the rest not read: about 160).
- code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (no shell scripts, no spatial calls in the diff); 0 read.

Probes run: the a5e867c blob is 186 lines and 10,095 bytes, and HEAD's copy of the rule file is byte-identical to it; the rule test file passes (11 blocks, 0 failed, 0 skipped, `NOT_CRAN=true`); no name the amendment defines matches one defined in lines 1-186; `rp_xwalk_pick()` run on character, double and integer64 ids (below); 365.25 confirmed in `scripts/wb_cv_lib.R:48-51`.

## What the byte-prefix token covers

The token is the bytes of `scripts/runoff_products_rule.R` at a5e867c, read with `git show`, compared as a byte prefix of the working-tree file.

| what the guarded code reads (the compare script `source()`s the file; the tests `sys.source()` it) | covered by the token? |
|---|---|
| bytes of lines 1-186 (text and code as registered) | yes |
| bytes of lines 187+ (the amendment's prose, constants, functions) | no: nothing in this diff guards them; deliberately left to the later `rule_commit` move |
| the **bindings** lines 1-186 create, as they stand after the whole file is sourced | no: appended code can rebind `rp_within`, `rp_verdict()` and the rest without changing a byte of the prefix (finding 4) |
| a git that can read the registering commit (full history, git on PATH) | no: any non-zero exit, a shallow clone included, is a skip |
| `scripts/` present | no: under R CMD check it is absent (`^scripts$` in `.Rbuildignore`) and the test skips; accepted convention |

## Findings

- **[severity: bug]** scripts/runoff_products_rule.R:203-205 and 211-226: the prose leaves open what happens when the picked reach has no usable value in the store. That covers a `river_id` missing from `yearly-timeseries.zarr`, and one with fewer than 30 finite 1981-2010 values ("all 30 required"). "All 30 required" says that reach cannot be scored. It does not say whether the gauge then goes unscored, or whether the next eligible reach in the `rp_xwalk_pick()` order is taken. `rp_xwalk_pick()` takes no input that says whether a reach is in the store, so the code cannot settle it either. The two readings score different gauge sets, so the later script can choose between them after seeing which verdict each gives. That is the opening a pre-registration must close. The amendment also states that the candidates' LINKNO is "the store's river_id". It says nothing about the hydrography's reaches all being in the store, and it records that no BC reach had been read, so this case has not been ruled out. One sentence fixes it: "a matched reach whose Q is missing, or lacks any of the 30 years, leaves the gauge unscored, reported under its own reason". Alternatively, pass store membership into the pick as an eligibility condition.
  - **Rule:** code-check.md "A guard that fails toward pass" (the "Defaults and normalisers" paragraph: a fallback that fires when an input is missing proceeds on a choice no rule made)

- **[severity: fragile]** scripts/runoff_products_rule.R:236-241: the plumbing check stops the run, but the prose does not fix which reaches it reads or what it measures against. (a) "the three at its quartiles between, in the order of the matched gauges' DSContArea" does not say which element is a quartile when the count is not 4k+1: rounding, a `quantile()` type, or the nearest rank. (b) It does not say how ties are handled when two gauges match one reach (nested gauges within 1 km and 10 % can share a reach), or whether the order is over gauges or over distinct reaches. (c) "a difference above rp_geo_plumbing %" names no denominator (the yearly mean or the daily-derived mean). No code implements any of these choices. Because this check decides whether a run publishes at all, the reach choice can be made after seeing which reaches pass. Fix the positions, for example `ceiling(c(.25,.5,.75) * n)` over distinct matched reaches sorted by DSContArea then river_id, and fix the denominator. Better still, register a function for both, as was done for the pick.
  - **Rule:** code-check.md "A guard that fails toward pass" (Defaults that decide)

- **[severity: fragile]** scripts/runoff_products_rule.R:269-283: the prose says "then the smallest river_id", but `rp_xwalk_pick()` accepts any id type and orders it with `order(..., method = "radix")`. A character id is ordered as text. Measured: `rp_xwalk_pick(c("9","10"), c(10,10), c(102,102), 100)$river_id` returns `"10"`, while the same call with numeric ids returns `9`. The ids can arrive as strings, for example when a zarr or parquet int64 is read as text to avoid integer64. In that case the registered code picks a different reach than the registered prose names. The `stopifnot()` refuses NA ids and duplicate ids but does not refuse a non-numeric id. Every test fixture uses integer ids, so the suite cannot reach this case. Adding `is.numeric(river_id)` to the `stopifnot()` closes it. bit64's integer64 is classed numeric, orders correctly for positive ids and is not caught by `is.numeric`, so it would need `|| inherits(river_id, "integer64")`.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" (a fixture must mirror production in types)

- **[severity: fragile]** tests/testthat/test-runoff_products_rule.R:87-99 (with the claim at scripts/runoff_products_rule.R:190-192): the byte-prefix test stands in for the amendment's claim that "TerraClimate's and the isolines' verdicts are the same under both versions". The bytes of lines 1-186 are not what the verdicts depend on. They depend on the bindings left after the whole file is sourced. An appended `rp_within <- 25`, or a redefined `rp_verdict()`, leaves the prefix test green and changes both products' verdicts. Today no name collides (checked: the amendment defines only `rp_geo_*`, `rp_xwalk_*` and `rp_depth_mm`), so nothing is wrong yet. The guard is a proxy, though, and the next amendment is where it would be relied on. A test covering the property would source the a5e867c blob into one environment and the current file into another, then assert `identical()` for every name the old environment defines.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/runoff_products_rule.R:224-226 (prose) against 277-280 (code): for a gauge with candidates but none eligible, the prose reports "the area ratio of its candidate nearest in area", while the code reports the first candidate in log-ratio order (`ord[1]`). The two readings differ. Against 100, a reach of 50 is nearer on the linear scale (|diff| 50 against 90) and a reach of 190 is nearer on the log scale (0.642 against 0.693). The reach the prose names and the reach the code reports are then different reaches. This is reported only and decides nothing, so it is low. Writing "nearest in |log ratio|, as the pick ranks them" would make the prose and the code agree.
  - **Rule:** none

No other disagreement between the prose and the code was found. Each of the following matches its prose: the radius with its bound included (`<=`), eligibility with its bound included, the pick order (log ratio, then distance, then id, all within the eligible set), the "no candidate" and "no eligible reach" statuses, and the 365.25-day year in `rp_depth_mm()` (`scripts/wb_cv_lib.R`). The statement that lines 1-186 are the file at a5e867c holds byte for byte.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

- Picked reach missing from the store or short of 30 years: fixed, both stop the run (`rp_geo_mean()`, the LINKNO check in the prose).
- Plumbing check left open: fixed, `rp_geo_plumbing_pick()` and the formula; its tests include a rank at an even .5 so half-even `round()` fails them.
- Character river ids: fixed, `is.numeric()` in `rp_xwalk_pick()` and `rp_geo_plumbing_pick()`, with a test.
- Byte prefix as a proxy for unchanged verdicts: fixed, a test sources the registered text and the whole file and holds every original binding identical (a planted `rp_within <- 25` fails three blocks).
- "Nearest in area" against the code: fixed, the prose now says "by the pick's order".
