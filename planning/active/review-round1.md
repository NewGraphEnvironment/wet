## Checklist read

- code-check-python.md: in full (no Python in this diff).
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and "Do not edit files a long test run is reading". The other 22 H3s not read.
- code-check-r.md: "Postgres row order is never fixed unless the query fixes it, …", "`match()` treats NA as a matchable VALUE, …", "`tolerance` in testthat is RELATIVE, …", "A database driver's value is not a base R type — and it fails twice", "`expect_false(identical(x, y))` cannot fail …", "`$` on a list partial-matches, …", "A value compared as `::text` in SQL …", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL …", "`data.frame()` recycles a scalar …", "`tryCatch(warning = )` DISCARDS the value …", "`vapply(..., USE.NAMES = FALSE)` …", "`identical()` on two reader results …", "A `skip_if_not()` skips only its own `test_that()` block", "Rscript reads a script as it runs, …" (the long ones to about 3,500 characters). 14 of 136 read, 122 not.
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone" and "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A point on a polygon edge can test outside on arm64 and inside on amd64", "A name is not a key: `GNIS_NAME` matches features all over BC", "A Freshwater Atlas main stem's downstream end …". 7 of 101 read, 94 not.
- code-check-shell.md: "A verification command can be shadowed by a shell function or alias". 1 of 77 read, 76 not (no shell in this diff).

index, diff and changed files read from file (the changed files in the worktree at HEAD, 20be3c05).

## What each token covers

| token in `scripts/temp_baseline_own_line.R` | computed from | read by the guarded code and not covered |
|---|---|---|
| frame key (`tb_frame_read()`, `own_line_frame`) | every field of the frame, whole numbers exact, others at 6 significant digits | nothing of the frame. The glacier and lake caches it names are read by file name with no md5; the recipe remade at the three gauges with `tolerance = 0` holds them there |
| `code$gauge` (`tb_recovery_first()`, `gs$code`) | `tb_code_files` | the installed packages' versions (cd's and gsdd's are held by `tbl_inputs_fixed()`); the fill's water and air caches, which the gauge report names by md5 and this script does not compare. The refits held to the frame at 1e-12 and the statistics held to the stored scores at 1e-12 catch a change that matters |
| `code$logger` (`tbl_code_same()`) | `tbl_code_files` | this script, `scripts/station_sources_lib.R`, `scripts/station_regulation_lib.R`, `R/wet_station_snap.R` (its defaults and `wet_snap_lake()`), the `wet_segment_monthly()`, `wet_catalog()` and `wet_station_monthly()` code. The report names no md5 for them. It is printed, and not compared with the md5 in the committed logger report; the two are equal today (recomputed at HEAD: `a67cac25…`, `13694155…`) |
| logger inputs md5 | the whole inputs file, held to the line in the committed logger report | nothing in it. `tbl_same_build()` and `tbl_gauges_same()` are not rerun; that file passed them in the run whose report names it |
| HEAD's copy of both reports (`tb_committed()`) | the blob at HEAD | nothing of the reports; only the statistics and the verdict text are then compared |
| published parts md5 | the live manifest's parts | the database: segment, lookup, upstream-area snapshot and main-flow tree rows. Only the 209 gauges' polygons and codes are held to the frame; the river segments' rows are not |

None of these gaps changes a result in the committed report, so none is a finding.

## Findings

- **[severity: bug]** research/station_temperature_fill.md:116 — "no score below moves by more than 0.02 °C-days" is false for scores printed below it. What the report supports is the two pools' seven rule statistics (largest shift 0.0189, gauge pool; 0.0184, logger pool). The same section's "Lake outlets are where traits fail" bullet (line 141) prints 408 °C-days at the 32 lake outlets and 278 elsewhere. The report gives 08NM050 `lake TRUE` at the river's own segment, where the frame has `FALSE`. Put there, it joins that class: from the stored scores and the report's 93.49 for it, the bullet becomes 33 outlets at about 398 °C-days (from 407.5) and 279.2 elsewhere (from 278.2). That is a 10 °C-day move in a printed score, 500 times the stated bound. `planning/active/findings.md` says the flag "enters a breakdown, never a score", so the fact was known and the research sentence dropped it. The daily RMSE columns below were not compared by the script at all. The same unscoped claim is in NEWS.md:3 ("no score moves by more than 0.02 °C-days"), where a gauge's own error moves by up to 2.47 (08KH006, leak-free regression, 199.25 to 196.78). Scope both to the pools' mean scores, and say the lake-outlet class changes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/station_temperature_fill.md:194 — "on stream order 1 or 2 one gauge (08LE108) and no logger site" is false by the frame's own segments, and this branch's report contradicts it. `data/checks/temp_baseline_own_line.txt`, "Where they sit", prints order 1 for 08KH006 and 08MH141 and order 2 for 08NM050. A query of all 209 frame segments returns four gauges on order 1 or 2: those three and 08LE108. The text it replaces said "of the gauges one creek (08LE108, order 2)", which holds because the other three are rivers; the shortening dropped "creek" and turned a true sentence into a false count. Restore the qualifier (one creek; the three off-line gauges are rivers on low-order segments).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- The committed report equals run 2's output byte for byte (timestamps and package chatter aside).
- The plant's 175.9429 at 08KH006 and the river arrangement's 175.94 there are a coincidence, not the plant leaking into the arrangement: recomputed separately, 175.9429 and 175.9415 blocked, 197.1434 and 196.7805 leak-free.
- The three are the only frame gauges on edge types 1100 and 1450, so NEWS's "whose segment is a side channel or a connector" names the whole set.
- The trait bound (largest 0.0077 of a standard deviation), the flows, the area ratios, the dropped arrangement's shifts, the 5 of 336 and 3 of 117 census, the logger's distances, areas and elevations, and the published parts md5 (also in `data/checks/discharge_publish_20260717.txt`) match their sources.
- No code list names the new script, as CLAUDE.md and the script's header say.
