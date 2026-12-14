# Code-check round 1 (#227, #277)

## Checklist read

- code-check-python.md: in full (no `.py` in the diff; nothing applies).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, table rows skipped. Of the standalone rules, read "Documentation Staleness"; the rest not read.
- code-check-r.md, by heading: "`on.exit()` at a script's top level never fires"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"; "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`identical()` on two reader results tests the reader, not the file". 12 read; the remaining headings not read.
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question"; "A verification command can be shadowed by a shell function or alias". 2 read; the rest not read.
- code-check-spatial.md, by heading: "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions" (for `albers()`'s `sf::st_transform()`). 1 read; the rest not read.

Index, diff and changed files read from file.

## What each token covers

### Token 1: `scripts/station_hydat_join.R`'s guards (rule file md5 at d09d7c72; `git status --porcelain --untracked-files=no -- R scripts inst/extdata/station_sources` empty)

| Input the verdict reads | Covered by token 1? |
|---|---|
| `scripts/station_hydat_join_rule.R` (constants, `hj_*`) | yes, md5 against the registering commit |
| `albers()` in `scripts/station_sources_lib.R`, which the rule header names as the rule's distance | only as "committed", not held to the registering commit (finding 3) |
| the reference pool SQL, own-gauge exclusion, distance formula, `hydat_last` and baseline computation, all in the script body | only as "committed"; the script is not held to any commit |
| tracked R/ code the verdict runs (`wet_hydat_daily()`, `wet_station_select()`, `wet_bcenv_daily()` and its read-time rules, `wet_bcenv_stations()`, `wet_station_regulation()`) | committed at run time, but neither output names the commit (finding 2) |
| untracked files in R/ or scripts/ (sourced by `load_all()`) | **no**: `--untracked-files=no` hides them (finding 2) |
| HYDAT release | not by the guard; recorded in the table and report (`wb_hydat()` holds the file's VERSION) |
| provincial registry, regulation status, provincial days | recorded as md5s / days key (see token 2) |
| the provincial cache actually being present | **no**: a missing cache yields a verdict (finding 1) |
| installed packages (sf/PROJ for `albers()`, RSQLite, duckdb) | no (context; distances here are tens of km and a datum step moves both points alike, so not a finding) |

### Token 2: `wet_hydat_joins()`'s staleness check (snapshot, registry md5, `wet_bcenv_days_key()`, regulation md5)

| Input the verdict, or the reader's use of it, depends on | Covered by token 2? |
|---|---|
| provincial registry (`hydat_site`, `first`) | yes, md5 |
| regulation status (candidate "natural") | yes, md5 |
| hourly files and the build code of the stored days (`wet_bcenv_hours()`, `wet_bcenv_build()`) | yes: manifest md5 plus `wet_bcenv_reader` |
| read-time rules of `wet_bcenv_daily()`: `min_hours` (20), the negative-flow drop, `wet_bcenv_bound` and the median cap | **no** (finding 2; the code says they need no rebuild and no reader bump) |
| HYDAT release (gauge era, baseline set, reference pool and reference record) | no; `hydat_release` is recorded and never compared. The reader cuts at the live last federal day, so the continuation itself stays correct; only the verdict could move, and refusing on a caller's HYDAT would break every caller with another release. By design per "Decided in the plan" (the refused list names registry, days, regulation only) |
| `hydat_last` | recorded, not used (the cut is live) |
| rule commit | recorded, not compared (the reader has no constant to compare it with) |
| R/ code of the verdict (`wet_station_select()`, `wet_hydat_daily()`) | no |

## Findings

- **[severity: bug]** scripts/station_hydat_join.R:97 — the provincial days are read through `wet_station_daily(sources = "bcenv")`, which runs the read inside `wet_daily_try()`; a machine whose wet cache lacks the snapshot raises `wet_bcenv_unavailable`, an `error`, which `wet_daily_try()` turns into a `source "bcenv" skipped` warning and zero rows. Probed in a scratch worktree: with `wet_bcenv()` made to raise `wet_bcenv_unavailable`, `wet_station_daily("08NH0001", sources = "bcenv")` returned 0 rows and two warnings. The script then finds no provincial month, reads all ~1,561 pool gauges, gives both pairs `joined = FALSE`, "no reference spans both eras", and overwrites the shipped `inst/extdata/station_sources/hydat_join_20261028.csv` and the tracked report, exit 0. The candidate step never touches the cache (registry and regulation come from the package), so nothing stops it earlier. A failed read becomes a stored verdict that `wet_station_daily()` then honours, silently removing both joins. The script's own header says to run it only where the cache holds the snapshot, and the CLAUDE.md line advertises a byte-identical rerun, so a rerun on the other machine is the expected way to hit it. Fix: call `wet:::wet_bcenv_daily()` directly (no try wrapper), or check `wet:::wet_bcenv()` before the loop, and refuse a candidate with zero provincial days.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/wet_station_daily.R:243 (and the claims in CLAUDE.md:103, research/station_sources.md:187, scripts/station_hydat_join.R:15-17, data-raw/station_sources_snapshot.R header) — the staleness token `wet_bcenv_days_key()` is the manifest md5 plus `wet_bcenv_reader`, which by its own comment is bumped only when `wet_bcenv_hours()`/`wet_bcenv_build()` change what is stored. The verdict's provincial months were computed from days after `wet_bcenv_daily()`'s read-time rules (`min_hours = 20`, the `q_m3s >= 0` drop, `wet_bcenv_bound` and the median cap), and R/wet_bcenv_daily.R's header says those rules are "applied when the days are read, not stored, so changing one needs no rebuild". A change to `wet_bcenv_bound`, which `scripts/station_sources_bound.R` can remeasure, changes the days and the monthly ratios the verdict used, and the table stays "fresh". The text says "a rewrite of the registry, the reader or the regulation status means rerunning" and "wet refuses a join table built from others", which overstates what the token can see. Also, the HYDAT release and the R/ code of the verdict (`wet_station_select()`, `wet_hydat_daily()`) are not in any token (see table; the HYDAT release is by design). Fix either the guard (record the read-time constants in the table, e.g. a digest of `wet_bcenv_bound` and `min_hours`, and compare them) or the sentences ("the stored days' build", not "the reader").
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/station_hydat_join.R:40 — the committed-tree guard passes `--untracked-files=no`, so an untracked `R/*.R`, which `pkgload::load_all()` sources, or an untracked file under `scripts/` passes it. That is exactly the uncommitted code the guard exists to refuse. And neither output records the commit the run was made at (the table and report carry only `rule_commit`), so even a clean-tree run leaves no record of which code produced the verdict, and no later check can compare against it. Fix: drop `--untracked-files=no` for `R` and `scripts`. The output CSV is under `inst/extdata/station_sources`, so keep that path's untracked filter if a first run needs it, or check it separately. Record `git rev-parse HEAD` in the report (it is constant across a rerun at one commit, so byte identity holds).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-shell.md "Git plumbing calls whose default answers a different question"

- **[severity: fragile]** scripts/station_hydat_join.R:21,31-39 — the registered rule (scripts/station_hydat_join_rule.R header, "Reference") defines its distance as `albers()` in `scripts/station_sources_lib.R`, but the script holds only the rule file to the registering commit. `scripts/station_regulation.R:31`, the sibling that sources the same lib under a registered rule, holds both files (`rule_files <- c(".._rule.R", "scripts/station_sources_lib.R")`). An edit to `albers()`, for example pinning its datum step as #283/#296 did for the trees, would change "nearest first" under a rule that still reports as unamended. Fix: add `scripts/station_sources_lib.R` to the md5 check, as the regulation script does.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard's scope, escape hatches, and remedies"

Checked and clean: the reader's continuation (`wet_hydat_join_days()` needs a federal row; the cut uses the whole records; a stale-table conflict is re-raised through `wet_daily_try()`), `wet_hydat_joins()`'s NA-md5 path (a missing file reads as stale), `continues_hydat` on all three `wet_station_list()` branches and the empty template, the `git()` helper's status read, radix ordering, and the tests' mocks against the real callees' signatures.
