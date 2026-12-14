# Code check, round 3 (#227, #277)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. Stand-alone rules not read: no tool, shape or pattern they name is in the diff.
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question" (the script's `git status` and `git show` calls). Not read: the other headings, none of whose tools the diff uses.
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one" (`wet_daily_try()`); "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one" (`hit$bcenv_read` on an older table). 4 read; the others not read.
- code-check-spatial.md: none read. The only spatial step is `albers()` (`sf::st_transform()` 4326 to 3005), held to the rule's commit and used only to rank gauges a few km apart, where a datum step moves every point alike.

## The mechanism

Every round-1 and round-2 finding has one shape: **a guard whose coverage was declared by hand, from what the author had in mind, rather than derived from the code path the verdict runs, so its view of the inputs is a proxy for the property "every input of the verdict is the one recorded".** The try wrapper assumed "zero rows" meant "no days" (absence read as a value); the staleness token listed the stored days but not the rules applied on read; the md5 check listed the rule file but not the lib the rule names; the committed-tree check took `git status`'s view of the tree as "what `load_all()` sources", and that view depends on git configuration (first `status.showUntrackedFiles`, round 2).

Where that mechanism reaches: (1) the md5 list of scripts held to the registering commit; (2) the committed-tree check; (3) the staleness token in `wet_hydat_joins()`; (4) the zero-row and missing-file paths in the script and the reader; (5) the prose listing what triggers a rerun (CLAUDE.md, the script header, research/station_sources.md, the roxygen of `wet_hydat_joins()`).

The guard in (2) is still a proxy after round 2: `git status --porcelain --untracked-files=all` lists untracked files that are not ignored. An R/ file matched by any exclude rule (a `.gitignore`, `$GIT_COMMON_DIR/info/exclude`, or the user's `core.excludesFile`) is sourced by `load_all()` and printed by neither call. That is the finding below.

## Enumeration

### (a) Inputs of the join verdict (`scripts/station_hydat_join.R` and what it calls)

| Input | Check or record | Verdict |
|---|---|---|
| Rule constants and `hj_*` (scripts/station_hydat_join_rule.R) | md5 equal to the registering commit's | covered |
| `albers()` (scripts/station_sources_lib.R) | md5 equal to the registering commit's | covered |
| The rest of that lib (sourced, nothing else used; no name collides with the script's) | md5 as above | covered |
| scripts/wb_fit_lib.R (`wb_release()`, `wb_hydat()`) | committed-tree check | accepted tradeoff (HEAD not recorded) |
| Script body: reference-pool SQL, own-gauge exclusion, distance formula, `hydat_last`, candidate assertion | committed-tree check | accepted tradeoff (HEAD not recorded) |
| R/ code the verdict runs (`wet_station_select()`, `wet_hydat_daily()`, `wet_hydat_connect()`, `wet_bcenv_daily()` beyond its constants, `wet_bcenv_stations()`, `wet_station_regulation()`, `wet_regulation_of()`, `wet_bcenv_cap()`/`wet_bcenv_ratio()` code) | committed-tree check | accepted tradeoff; but see the finding: an *ignored* file in R/ escapes the check |
| Untracked, not ignored, files in R/ (sourced by `load_all()`) | `--untracked-files=all` | covered (round 2 fix) |
| **Ignored files in R/ (sourced by `load_all()`, via `tools::list_files_with_type("R", "code")`)** | none: `git status` without `--ignored` omits them | **uncovered (finding)** |
| Index flags `--assume-unchanged`/`--skip-worktree` on tracked R/ or scripts/ files | none | accepted tradeoff |
| DESCRIPTION `Collate` (load order only; `load_all()` unions it with every file in R/) | none | uncovered, no effect on which code loads; not raised |
| Top-level data/ (`load_all()` loads it) | none | accepted tradeoff |
| HYDAT file at the release (gauge eras, `hydat_last`, baseline set, pool, reference record) | `wb_hydat()` holds the file's VERSION to the release; `hydat_release` recorded | accepted tradeoff (recorded, not compared) |
| Provincial registry `bcenv_<snap>_hydat.csv` (`hydat_site`, `first`, lon/lat) | `bcenv_registry_md5`, compared by `wet_hydat_joins()`; tracked, committed-tree check | covered |
| Regulation status `regulation_<snap>.csv` (natural or not) | `regulation_md5`, compared; `wet_station_regulation()` holds it to all three registries' md5s | covered |
| Manifest and hourly files behind the stored days | `bcenv_days` (manifest md5 + `wet_bcenv_reader`), compared; files held to the manifest when the parquet is built | covered |
| Build code of the stored days (`wet_bcenv_hours()`, `wet_bcenv_build()`, local-time offset) | `wet_bcenv_reader` bump convention | accepted tradeoff (code) |
| Read-time `min_hours`, `wet_bcenv_bound` (names and values) | `bcenv_read`, compared; script and reader both call `wet_bcenv_daily()` at its defaults, which are those constants | covered |
| Read-time `q_m3s >= 0`, sub-drainage parsing, cap median rule (per station, so independent of which other stations are read) | none | accepted tradeoff |
| `utc` (FALSE in both) and `cache_dir` (content keyed by the days key) | by construction | covered |
| A missing provincial cache | `wet_bcenv_daily()` raises; `nrow(pd) == 0` stops | covered (round 1 fix) |
| A HYDAT read error | `wet_hydat_daily()` raises (no try wrapper in the script) | covered |
| Snapshot | `bcenv_snapshot`, compared | covered |
| `rule_commit` | recorded, not compared by the package | accepted tradeoff |
| Installed packages (sf/PROJ for `albers()`, duckdb, RSQLite) | none | uncovered, environment; a datum step moves points a few km apart alike, so the ranking and the 10 m precision of `reference_km` do not move; not raised |

Rerun check: the script at HEAD in a detached worktree (HYDAT 20260717, snapshot 20261028) rewrote both outputs byte for byte (`git status` empty after).

### (b) Inputs of `wet_station_daily()`'s join path

| Input | Check or record | Verdict |
|---|---|---|
| Join table present for `snapshot` | missing file reads as no joins | by design (documented); the shipped table's presence and pairs are tested ("the shipped join table is valid…") |
| Table provenance vs package: snapshot, registry md5, days key, read key, regulation md5 | compared for every asked number in the table; a missing column or file reads as stale and is refused | covered |
| `joined` values, a gauge or a station joined twice | refused | covered |
| `hydat_release`, `rule_commit`, `hydat_last` | recorded, not compared; the cut is live | accepted tradeoff |
| Provincial days read for the join | `wet_bcenv_daily(read, snapshot)` at defaults, the days the read key and days key describe | covered |
| The cut (last federal day) | live from `out`, the federal sources' whole records | covered |
| A failed HYDAT read | the gauge has no federal row, so `wet_hydat_join_days()` continues nothing (warned by `wet_daily_try()`) | covered |
| A missing provincial cache, or another non-conflict error in the block | `wet_daily_try()` warns `source "bcenv" skipped`, zero rows | by design (warned), the reader's existing degrade |
| A stale table | `wet_registry_conflict`, re-raised after `wet_daily_try()` returns | covered |
| `wet_station_list()`'s `continues_hydat` | `wet_hydat_joins(snapshot)` checks every row's provenance | covered |
| Federal-only calls for gauges not in the table | the table is read, nothing else; no cache touched | covered |

### The round 1 and round 2 fixes

- Direct `wet_bcenv_daily()` and the zero-row stop: no defect found.
- `wet_bcenv_read_key()` / `wet_bcenv_min_hours`: deterministic (`%.17g`, names included, `wet_md5_text()`); both callers use the defaults; the test mocks the constant and the key moves. The three test files pass under `NOT_CRAN=true` (259, 84 and 48 expectations, no failure, no skip).
- Lib md5 loop: no defect found (`system2(stdout = file)` returns the status; arguments hold no spaces).
- `--untracked-files=all`: closes `status.showUntrackedFiles`, but the same config-dependence remains through exclude rules (finding below).

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:46-48 — The committed-tree check still answers "untracked and not ignored", not "every file `load_all()` sources is committed". `git status --porcelain --untracked-files=all -- R scripts` prints nothing for a file in R/ matched by an exclude rule: the repo's `.gitignore`, the shared `info/exclude`, or the user's `core.excludesFile`. `load_all()` sources it anyway, because pkgload's `find_code()` lists R/ with `tools::list_files_with_type("R", "code")` and ignores git. Probed in a detached worktree: with an untracked `R/zz_probe.R` the default config prints `?? R/zz_probe.R`. With `core.excludesFile` set through `GIT_CONFIG_*` to a file holding `R/zz_*`, the script's exact call printed nothing, `--ignored` printed `!! R/zz_probe.R`, and `load_all()` defined the probe's object in the namespace. So the run would go ahead on uncommitted code the guard exists to refuse, and write a "byte-identical" table and report. Round 2's fix was meant to make the check independent of git's config, and this is the same dependence one setting over. Reach today: none of the repo's, the shared exclude file's or this machine's global patterns match an R/*.R name. The only one that could, the global `._*`, names dotfiles, which `list_files_with_type()` skips. scripts/ is not affected, because the script sources only three named, tracked files there. Fix: check the property directly. For every path `tools::list_files_with_type("R", "code")` returns (and `R/sysdata.rda` if present), require that it is tracked (`git ls-files --error-unmatch`) and unmodified. Or add `--ignored` to the R/ call and count `!!` lines too.
  - **Rule:** code-check-shell.md "Git plumbing calls whose default answers a different question" ; code-check.md "A guard's scope, escape hatches, and remedies"

No other uncovered member that is not an accepted tradeoff.

index, diff and changed files read from file
