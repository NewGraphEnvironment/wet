# Findings — Backlog move 48: The shipped province run and its fit made again, and the discharge build's code check (#371)

## Issue context

**If we do it:** the province run and fit the published flows came from exist again, shown equal to what is published, so a flow rebuild, a group rebuild from the full run or a change to how segments take their area starts from them; and the discharge build stops only for code its tables are made from. **If we never do:** no published value is wrong; the next flow rebuild stops for want of its inputs, or starts from an older run whose zone shares are not the published ones, and a build after that stops for files no table reads.

Order: `planning/backlog.md`, move 48. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 61, 62. It waits on no move, and no move waits on it unless the owner answers so at that move's gate: move 47, if the flow tables change now, or move 44, if batch 56 rebuilds the stations file and the fit there, then needs batch 61 first. It shares `CLAUDE.md` with moves 25, 44, 45 and 47, and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 48, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 61: the shipped province run and its fit made again

**Why here:** #370: the full province run behind the shipped fit, `042b51cc4a`, was removed with the worktree it was built in. The key worked out on 2026-12-22 from today's code and the cached inputs' names is still `042b51cc4a`, so a rerun of `scripts/wb_province.R 4` (about 19 min from an empty directory, by the first run's log) should land on it, as long as no file the key hashes changes first (#334's wording edits are such a change and stay out). The fit directory went with the run, which the issue did not list: a flow rebuild also needs `fits.rds`, `aet_winner.txt`, `pooled_variant.txt`, `shape_daily.rds` and `output/`, and the diagnostics and article bundles read `cv_aet-cfu.rds`. No scoring file has changed since, so the scoring chain is run again (about 11 min with the daily shape) and held to the published `fits.rds`; copying the held one back would prove nothing about the run.

The run is made in a directory of its own, after the software versions are compared with those the refit's archive records (the key hashes file names and code, not the database's polygons or the software). Before anything moves, `scripts/wb_refit_accept.R --run` holds `sample/`, `upstream/` and the rasters to the older run and to move 16's cached shares, and a new script holds every group's sample, the fit and `output/` to the published ones. `identical()` is expected; a difference within 1e-9 relative is attributed and reported; the chain's tracked reports should come back byte-identical.

Then it moves into the main checkout in one step with the older run's move, once nothing is found running against `data/wb`, because the scripts stop when they find two complete runs. The older run, `768876badf`, is set aside and never deleted: the temperature baseline's frame and the catchment tree are checked on it, and the scripts that need it stop, fail or build on the wrong run once the shipped one is in its place. So the batch tries once, and writes in `CLAUDE.md`, how such a script is pointed at the set-aside run, with no edit to `scripts/segment_traits_lib.R`. The monthly and daily segment tables are not made again here: the next flow rebuild makes both. `CLAUDE.md` says what each place holds, and its rule on removing a worktree names province runs and built trees as well as run logs.

**Touches:** `CLAUDE.md`, `research/water_balance_method.md` (its line on which reruns reproduced), and a new `scripts/wb_run_published.R` with its report under the checks folder (named at the plan gate); only if a rerun moves them, `data/checks/wb_output_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt` and the validation report of each variant

**Decided at the gate:** none expected, since each step has a published value to meet. A sample, a coefficient or an output value further from the published one than 1e-9 relative goes to the owner with its size, before anything is moved into the main checkout.

| issue | title |
|---|---|
| #370 | The shipped province run (042b51cc4a) has to be made again before the next flow rebuild |

## Batch 62: the discharge build's code check

**Why here:** #368: the discharge build stops when a file under `R/` or `scripts/` has changed since a segment table's commit, but for those on the list in `scripts/discharge_publish_own.R`, which the work since the zone adjustment candidates was not added to. Measured on 2026-12-22 at 01ae2839: 37 files, the same for the monthly and the daily table, and none is sourced by the three table scripts or what they source, nor holds a function they call, directly or through another function under `R/`. The batch repeats that trace on the tree it is built on, since the open moves and PR #337 add scripts of their own, reads by eye what a trace cannot see (a function called by a built name, code run when the package loads), and adds the files that pass, batch 61's new script among them, grouped by the work they belong to; a file that fails stays off. The plan decides how a file added or changed since the tables' commits that is neither reached nor listed is caught before a build; a check over every file would also name 91 unchanged since, among them the scripts that make the run and the fit, where a change should stop a build. As a test that fails, it would turn PR #337 and moves 23, 44, 45 and 47 red once they bring main in, since each adds scripts and none lists `scripts/discharge_publish_own.R` among its files; so it reports without failing, or the batch adds the line to each open move's umbrella and Touches. The tables were removed with the run, so the next flow rebuild makes them again whatever the list says; the list then decides whether a later change to an unrelated file stops the build after it.

**Touches:** `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`

**Decided at the gate:** none for the owner.

| issue | title |
|---|---|
| #368 | The discharge build's code check stops on 37 files no segment table is known to read |


## Exploration (2026-12-23, at dcd81429)

- **The key's files:** none of the sixteen code files `scripts/wb_province.R` hashes has changed since 01ae2839, where the backlog pass computed `042b51cc4a` (`git diff --quiet 01ae2839 HEAD` over them). The new script is in neither that list nor `scripts/wb_score_md5.R`'s `score_files_for()`, which is an explicit list, so committing it moves neither the key nor the scoring md5.
- **The scoring md5** hashes `pooled_variant.txt` (and `aet_decision.txt` if present) from the fit directory, found through `wb_key_dir()`: the fit is made with the older fit's `pooled_variant.txt` copied in, as the refit did.
- **`wb_key_dir()`** lists only the direct children of `data/wb` with `upstream/_complete`, so a run under `data/wb/_pre266/` is not found; two direct children stop every script that calls it.
- **The refit's chain** (`planning/archive/2026-12-issue-266-zone-line-blending/progress.md`, Phases 3 and 4): smoke run, full run 14.6 min, `wb_refit_accept.R --run`; pass A (ten variants, `wb_aet_compare.R`, `wb_validate.R cfu`, `wb_pooled_test.R`), pass B (ten variants and cfu again), `wb_refit_accept.R`, `wb_shape_daily.R cfu`, then `wb_output.R`. Its software: R 4.5.2, terra 1.9.46, GDAL 3.8.5, sf 1.1.2.
- **The publish-list count** on this tree: 37 files changed since 87aa0663 and since fd6df743 outside `publish_own` (and the daily script), the same 37 as the backlog pass listed.
- **The published fit's reader:** `scripts/segment_group.R` under `WET_GROUP_FROM=published` reads the manifest's `fit` attribute (`role` `fits` and `sample`, keys `fit/sample/part-<G>.parquet`) and fetches with `wet:::wet_part_fetch()`; a published sample reads back `identical()` to its rds once read with `arrow::read_parquet()` and `as.data.frame()`.
- **Scripts that find the run by `data/wb` under the working directory** (`wb_key_dir()`): among them `temp_baseline_traits.R`, `temp_baseline_loggers.R`, `temp_baseline_own_line.R`; `scripts/segment_traits_lib.R`'s `trait_run_dir()` does the same under `<WET_DATA_ROOT>/wb`. Pointing one at the set-aside run therefore means a working directory (or data root) whose `wb/` holds only that run.
- **First-party installs:** on the machine this plan was drafted on, twelve first-party packages are behind their published versions, none of them read by the chain (it runs under `devtools::load_all()`, and crate and cd are current). On the machine that runs the chain, nothing is installed before the run.

## A walk over code with `all.names()` misses default arguments (review rounds 1 and 2, 2026-12-24)

- `all.names(body(f))` and `all.names()` on a `function` expression both leave out the formals, so a function named only as a default (`g <- function(f, load = source)`) is invisible to a trace built on them. Collect the names from the formals as well.
- A trace that knows a list of ways to load a script passes every other way in silence. Listing every mention of a loader in the 16 traced scripts showed one form in use, so the trace follows that form, stops on another use of a known loader, and counts any string that is a whole path under `scripts/` or `R/`, which needs no list of functions.
