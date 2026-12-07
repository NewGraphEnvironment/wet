## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows and evidence blocks skipped. Also "Documentation Staleness" from the stand-alone rules. Not read: the other stand-alone rules and the Security and Spreadsheets sections (none apply to this diff).
- code-check-r.md, by heading: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "Numeric routines that err at their edge, and `round()`"; "`identical()` on two reader results tests the reader, not the file". The rest were not read (about 165 headings), because none names a tool or shape this diff uses.
- code-check-spatial.md, by heading: "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions"; "A shift measured on one grid is wrong when applied on another"; "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence"; "FWA lookup area follows watershed codes, so side channels get the river's". The rest were not read (about 120 headings).
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question". The rest were not read (about 105 headings).

Index, diff and changed files read from file.

## Tokens against what they guard

| token (test) | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| byte prefix (test lines 87-99) | the bytes of `a5e867c:scripts/runoff_products_rule.R` against the first `length(a)` bytes of the working file | the registered text, lines 1-186 (186 lines and 10,095 bytes at a5e867c, ending `}\n`, measured) | nothing within its own claim. It says nothing about behaviour; that is the binding test's job. It skips when the commit is absent (accepted). |
| binding equality (test lines 161-181) | `ls(e1)` after sourcing the a5e867c blob, each value compared with `identical()` and each function with `deparse()` | the registered functions read those bindings, and they also read free names resolved in the same environment: `abs`, `length`, `is.null`, `is.na`, `anyNA`, `any`, `all`, `is.finite`, `stopifnot`, `vapply`, `sprintf`, `seq_along`, `::` | every free name that the registered text uses but does not bind (finding 1) |

The line ranges cited in lines 1-186 were checked against the file at a5e867c, and all four hold:

- 35-37 are the coverage threshold and the area-weighted basin mean.
- 59-73 are the period test and the period gauges.
- 39-58 are the error, within, zone, the two medians and the verdict.
- 75-79 are the stability rule.
- 83-97 are the reported list; its first item is 83-85.

The round-1 fixes were checked:

- `rp_geo_mean()` stops on a missing or non-finite year.
- `rp_geo_plumbing_pick()` matches its prose. Its rank formula was recomputed by hand for n = 8, 9 and 10.
- `is.numeric()` is in the `stopifnot()`.
- The "by the pick's order" prose agrees with `cand[ord[1]]`.

The binding test is the one fix that falls short of the property (finding 1). The file's 15 tests pass on the staged tree with `NOT_CRAN=true` (0 failed, 0 errors, 0 skipped).

## Findings

- **[severity: fragile]** tests/testthat/test-runoff_products_rule.R:161-181 (the claims at scripts/runoff_products_rule.R:192 and 203-205): the binding-equality test compares only the names the registered text binds. The registered functions also resolve free names, `abs`, `length`, `is.na`, `is.null`, `any`, `vapply` and others, in the environment the whole file is sourced into. An appended binding of any of those names changes the TerraClimate and isoline verdicts, and the test stays green.
  - Measured in a detached worktree: appending `abs <- function(x) 0` left this test passing (0 failed). It moved `rp_verdict(rep(80, 5), rep(0, 5))` from "theirs" to "not material".
  - The older behaviour tests caught that particular plant, but they are fixtures, not the token that stands for "verdicts unchanged".
  - Nothing collides today (every appended name is `rp_*`), so the amendment's claims hold. The guard is narrower than the property it is cited for, and a later amendment is where it would be relied on.
  - Fix: also assert `intersect(setdiff(ls(e2), ls(e1)), unique(unlist(lapply(<registered functions in e1>, codetools::findGlobals))))` is empty. Simpler: assert every appended name matches the amendment's prefixes.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/runoff_products_rule.R:222-223: the crosswalk fixes the gauge's datum (NAD83, EPSG:4269) and the CRS for distances (EPSG:3005). It does not fix how TDX-Hydro's lines get there, and their CRS was never read. PROJ, sf and PostGIS each choose that datum step. This repo has already met PostGIS applying a US HARN grid south of about 49.5° N (#283, which pinned `trait_point_pipeline`). The step moves metre-class distances between versions and machines, so a reach near 1,000 m can be a candidate on one machine and not on another, and the distance tie-break can flip. A later script can pick a transform after seeing which gauges match. The effect is small and rare, but it is an unregistered choice that decides which gauges are scored. Fix: name the operation (for example "lines and gauge transformed with sf's default PROJ operation, logged by `sf_proj_pipelines()`"), or pin a pipeline as #283 did.
  - **Rule:** code-check-spatial.md "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions"

- **[severity: fragile]** scripts/runoff_products_rule.R:260-263: the reported error over the gauge's own complete years says only "the reach's yearly values over those years against observed". It does not say:
  - whether the yearly values are averaged first (and if so, unweighted) and then scored once, or scored year by year and summarised;
  - which area the depth is taken over (DSContArea, as in the main score, or A_FWA).

  There is a second point: `cal$obs` is not a mean of yearly values. In `wet_station_monthly()` it is the day-weighted mean of the twelve monthly means over the complete years, so "against observed" names a quantity built differently from the reach side. This line decides nothing, so it is low, but it leaves a choice open after data.
  - **Rule:** none

- **[severity: fragile]** scripts/runoff_products_rule.R:264-269: the plumbing check stops the run, but the daily store has none of the yearly store's guards. Four things are open:
  - no stated shape or time-stamp check;
  - no statement that reaches are found by its own `river_id`;
  - no rule for a missing or non-finite day: "each calendar year's mean of the daily values" leaves `na.rm` to the script;
  - no outcome when d = 0. Then 100·|y − d|/d is NaN or Inf, and `NaN > rp_geo_plumbing` is NA.

  Because this check decides whether a run proceeds, each is a choice a later script makes. Fix: the run stops unless every daily value in 1981-2010 at the checked reaches is finite and d > 0, with daily.zarr's time decoded and checked as yearly's is.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Triage (session, 2026-12-06)

- Binding test misses base names an appended line could shadow (inside round 1's fix): fixed, the test now also holds every name the amendment adds to the `rp_` prefix; a planted `abs <- function(x) 0` fails it. The amendment's prose says the same.
- Datum step unpinned: fixed. A first try with `st_transform(pipeline =)` from EPSG:4326 returned NaN, and the NAD83 → EPSG:3005 reference asked PROJ for a HARN grid (the #283 behaviour). Pinned instead as two PROJ strings on one unnamed GRS80 datum, `rp_xwalk_lonlat` → `rp_xwalk_albers` through `sf::sf_project()`, the projection alone; a test pins the origin, a point near Vancouver to the millimetre and EPSG:3005's parameters; a wrong ellipsoid fails it.
- The own-years error left two choices: fixed, the unweighted mean of the reach's yearly values over those years, depth over DSContArea, against `cal$obs`, with the leap-year weighting difference named.
- The daily store had none of the yearly store's guards: fixed, shape, shared `river_id`, consecutive days from 1940-01-01, every 1981–2010 day finite, and d ≤ 0 stops the run.
