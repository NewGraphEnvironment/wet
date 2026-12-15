# Code-check round 4: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: read in full.
- code-check.md: the prose of the fourteen H3s under `## Mechanisms`, without the table rows or evidence blocks. I read in full "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "Restore the bug and prove the guard fires". I skimmed the rest. None of the stand-alone, Security or Spreadsheet sections applies.
- code-check-r.md, read by heading (6):
  - "`sort()` and `order()` collate by `LC_COLLATE`…"
  - "`system2(stdout = TRUE)` warns on a non-zero exit…"
  - "Numeric routines that err at their edge, and `round()`"
  - "`identical(-0, 0)` is TRUE in R…"
  - "`match()` treats NA as a matchable VALUE…"
  - "A `skip_if_not()` skips only its own `test_that()` block"

  About 165 headings were not read.
- code-check-spatial.md, read by heading (4):
  - "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step…"
  - "A shift measured on one grid is wrong when applied on another"
  - "FWA lookup area follows watershed codes…"
  - "A GeoPackage is a SQLite database…"

  About 120 headings were not read.
- code-check-shell.md: no heading applies (the diff has no shell). About 105 headings were not read.

All probes ran in a detached worktree, `/tmp/rv267r4`, holding the staged files. It has since been removed, and the repo's status is unchanged.
- The staged test file passes: 16 blocks, 0 failed, 0 errors, 0 skipped, run with `NOT_CRAN=true`.
- `scripts/runoff_products_rule.R` at a5e867c is 186 lines and 10,095 bytes.

## Tokens against what they guard

| token (test) | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| byte prefix | the a5e867c blob's bytes against the first `length(a)` bytes of the working file | the registered text of lines 1-186 | Nothing within its claim. The test skips without the commit (accepted). |
| binding equality, closure environment and the `rp_` prefix | `ls()` of the blob sourced into `e1`. Functions are compared with `identical(ignore.environment = TRUE)` plus `environment(b)` identical to `e2`; non-functions with `identical()`; every added name must start with `rp_` | Each registered function reads its code and attributes, its closure environment, and the free names that environment resolves: the `rp_` bindings, then base functions through the parent chain | (a) **The consumer's environment.** `scripts/runoff_products_compare.R:43` uses `source()`, so the rule lands in `globalenv()`, not in a fresh environment as `rp_env()` gives it. There, every function's base calls (`order`, `match`, `mean`, `log`, `abs`, `which`, `unique`, …) and its `rp_` constants resolve through whatever the consumer and `wb_cv_lib.R` define. Today nothing collides: `findGlobals` over all ten functions against every top-level assignment in `wb_cv_lib.R`, `wb_fit_lib.R`, the compare script and `R/` finds no overlap. The only consumer `rp_` name is `rp_dir`. The future crosswalk and scoring scripts are unguarded. (b) The parent chain beyond `e2`, and the binding type (active or locked). The amendment cannot reach either: every top-level expression from line 187 on is an `<-` to an `rp_` name, checked by parsing. |
| projection pin | `sf_project()` of two points under the pinned strings, plus the six parameters grepped | the gauge, line and unit-polygon vertices | Nothing within the strings' claim. The distance a unit is measured to is not pinned (finding 2). |

## Findings

- **[severity: bug]** scripts/runoff_products_rule.R:370-373 (registered prose at 217-220 and 295). `rp_geo_mean()` errors on fully valid data whenever `fill` is a numeric `NaN` or `NA`. The test `any(q[i] == fill)` is then `NA`, so `if (FALSE || FALSE || NA)` raises "missing value where TRUE/FALSE needed".
  - Measured: `rp_geo_mean(as.numeric(1940:2024), 1940:2024, NaN)` and the same call with `NA_real_` both stop with that message. With `"NaN"` (character) the call returns 1995.5.
  - The registered rule makes `fill` "Q's declared fill_value (read from its .zarray)". The Zarr v2 spec writes a float NaN fill as the JSON string `"NaN"`, and NaN is the usual fill for float data written by xarray. `jsonlite` returns it as the character `"NaN"`, so that run proceeds. A script that coerces the fill to numeric to compare with float data (`as.numeric("NaN")`), or that reads it through a Zarr or GDAL reader, gets `NaN`, and every reach stops the run.
  - So whether the run stops turns on an unregistered reader and coercion step. That is round 3's mechanism, inside round 3's own fix.
  - The function also accepts a character fill of any value. A non-spec string fill such as `"-9999.0"` would then never equal `as.character(q)` (`"-9999"`), so the raw sentinel would enter the mean.
  - The daily store's "not the store's fill_value" (line 295) has no function, and with a NaN fill it carries the same choice.
  - Fix: require `is.null(fill) || (is.numeric(fill) && length(fill) == 1)`. Test equality only for a finite fill (`!is.null(fill) && is.finite(fill) && any(q[i] == fill)`), since `is.finite()` already refuses a NaN, NA or infinite cell. Register that the spec strings `"NaN"`, `"Infinity"` and `"-Infinity"` are read as those numbers, for both stores.
  - **Rule:** code-check.md "A guard that fails toward pass" ("What the guard reads"; "Defaults and normalisers")

- **[severity: fragile]** scripts/runoff_products_rule.R:329 against 236-240. The prose reads the units "within rp_xwalk_unit_m of a gauge": a distance to the unit polygon, which is 0 for a gauge inside it. The constant's comment says "from a gauge to a unit's boundary".
  - Read literally, as a distance to the polygon's boundary line (`st_boundary()`), a gauge more than 10 km inside its own processing unit is beyond the margin from that unit. The unit holding it, and every line near it, is then not read, and the gauge becomes "no candidate".
  - The two readings give different matched sets, and the code text offers the second. Which one a script implements is decided after data.
  - Fix: one phrase in both places, for example "distance from the gauge to the unit polygon (0 inside it)".
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": a comment stating a property is an unexecuted claim, and one worded differently from the rule is true of another case)

## Enumeration check

Disputed rows:
- **Row 2 (stores' fill_value) and row 22 (daily store guards, fill value): not closed.** See finding 1. The registered function stops on a numeric NaN or NA fill and passes a character one, so the reader and the coercion still decide whether the run stops.
- **Row 10 (unit polygons: CRS, transform, margin): not closed.** The distance the margin applies to is ambiguous between prose and comment (finding 2).
  - Separately, the prose's justification ("so that the units read hold every line within the radius") is asserted, not checked. Round 3's suggested stop (a run stops if a candidate lies outside every unit read) was not taken.
  - This is deterministic, so no later choice enters. If the claim is false for some line, the candidate is lost silently, and the rule's text says it cannot be.
- **Rows 23-24 (binding token): closed for the test's sourcing only.** The consumer sources the rule into `globalenv()` (`runoff_products_compare.R:43`), which the test's `environment(b)` assertion does not model. Today there is no collision (token table). Where and how the crosswalk and scoring scripts source the rule is an unregistered step, and a later script picks its default.

Missed places:
- **The consumer's evaluation environment** (as under rows 23-24). The free base names of the amendment's functions (`order`, `match`, `mean`, `log`, `which`, `unique`, `duplicated`, `floor`, `abs`) and their `rp_` constants resolve in the script's global environment. A later script's helper named `mean` or `match`, or a reassigned `rp_xwalk_radius_m`, changes the picks or the scored values with the file byte-identical. Low today, because nothing collides. Closing it would be one registered sentence ("sourced into a fresh environment, `sys.source(..., envir = new.env(parent = baseenv()))`"), or a check in the consumer.
- **The stores' CF `calendar` attribute** (lines 212-215, 292-294; the "as seen" paragraph records only the units). Decoding "days since" and "seconds since" depends on the calendar. For the yearly store a wrong calendar makes the 1 January check stop the run, which is safe.
  - For the daily store, a `noleap` series decoded as standard still passes "consecutive days from 1940-01-01". Its calendar-year grouping then drifts by about 17 days by 2010 and moves `d` in the plumbing check.
  - Low: ERA5-driven output is almost surely standard or proleptic Gregorian. Unregistered all the same.

Rows 1, 3-9, 11-21 and 25 hold as marked.
- Row 18: `wb_cv_lib.R:68` is `max.col(ties.method = "first")`, as the prose says.
- Row 20: the own-years definition matches `wet_station_select()`'s complete years.
- `wet_station_monthly()` gives `cal$obs` on 365.25 days, as `rp_depth_mm()` assumes.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Finding 1 is inside round 3's fix (the fill value), so the loop still ends only on an enumeration.

- A numeric NaN fill errored on good data and a string fill passed (inside round 3's fix): fixed. `rp_geo_fill()` reads the `.zarray` fill_value (a number, null, or "NaN"/"Infinity"/"-Infinity", any other string refused); `rp_geo_missing()` treats NA, NaN and infinite values as missing and compares with the fill only when it is finite; `rp_geo_mean()` and the new `rp_geo_daily_mean()` refuse a non-numeric fill. A first draft of `rp_geo_missing()` mixed `!`, `|` and `&&` and returned `logical(0)` with a NULL fill; caught by the tests and rewritten as explicit steps.
- Unit margin measured to two different things: fixed, "the distance from the gauge to the polygon, 0 inside it" in prose and comment, and "a line of an unread unit is not a candidate".
- Consumer's environment: fixed, registered that the applying scripts `sys.source()` the file into `new.env(parent = baseenv())`.
- Calendar attribute: fixed, absent or standard/gregorian/proleptic_gregorian in both stores, else the run stops.
- The daily mean had no function: `rp_geo_daily_mean()`, mean of the 30 calendar years' daily means, every day present; a test shows it differs from the all-days mean.

## Enumeration after round 4's fixes

Round 3's 25 rows, re-read: rows 1, 3–9, 11–21 and 25 hold (round 4 confirmed). Rows 2 and 22 (fill value) now closed by `rp_geo_fill()`/`rp_geo_missing()`; row 10 (unit margin) closed by one wording; rows 23–24 (bindings) closed for the consumer too, by the registered `sys.source()` into a base-parented environment. Added: 26, the consumer's environment (closed, as 23–24); 27, the stores' calendar (closed). 27 places, none open.
