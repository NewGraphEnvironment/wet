# Code check, round 2 (#227, #277)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); of the stand-alone rules, "Documentation Staleness". The other 30 or so stand-alone, Security and Spreadsheet headings were not read: no tool, shape or pattern they name is in the diff.
- code-check-shell.md: "Git plumbing calls whose default answers a different question" (the script shells out to `git status` and `git show`). Not read: the rest of the file (about 85 headings), none of whose tools the diff uses.
- code-check-r.md: from the index, "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "A `function(...)` mock hides arguments…", "`$` on a list partial-matches…", "`match()` treats NA as a matchable VALUE…", "Rscript reads a script as it runs…", "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script". About 150 headings not read.
- code-check-spatial.md: none read in full. The diff's only spatial step is `albers()`, which is held to the rule's commit and unchanged since then.

## Tabulation: what each token covers against what the guarded code reads

### `scripts/station_hydat_join.R`'s guard (rule-file and lib md5 at d09d7c72; `git status` over R/ and scripts/ with untracked files, and over inst/extdata/station_sources/ tracked only)

| What the script reads | Covered? |
|---|---|
| R/ (through `pkgload::load_all()`, untracked files included) | yes, but only while git lists untracked files: see finding 1 |
| scripts/station_hydat_join_rule.R | yes: md5 equal to the file at d09d7c72, and committed |
| scripts/station_sources_lib.R (`albers()`) | yes: md5 at d09d7c72, and committed (unchanged d09d7c72..HEAD, checked) |
| scripts/wb_fit_lib.R (`wb_release()`, `wb_hydat()`) | committed only, not held to a commit (HEAD not recorded: an accepted tradeoff) |
| the registry, regulation status, manifest, Tool and Hakai registries in inst/extdata/station_sources/ | yes: tracked and committed (untracked files there are allowed, because they are outputs, and the script reads none of them) |
| the stored provincial days (parquet in wet's cache) | the days key (manifest md5 and `wet_bcenv_reader`). The raw files are held to the manifest when the parquet is built. A parquet built by unbumped reader code is the existing convention, under the accepted code tradeoff |
| HYDAT | release not recorded beyond `hydat_release` (accepted) |
| data/ at the top level, which `load_all()` loads | not covered; empty in both checkouts on this machine, so not raised |

### `wet_hydat_joins()`'s token (snapshot, registry md5, `wet_bcenv_days_key()`, `wet_bcenv_read_key()`, regulation md5)

| What the verdict or the reader depends on | Covered? |
|---|---|
| the registry (`hydat_site`, `first`, lon/lat) | registry md5 |
| the shipped regulation status (whether the station is natural) | regulation md5 (and `wet_station_regulation()` holds that file to every registry's md5) |
| the stored days: manifest, grades, local-time offset, build | days key (the build code under the reader-bump convention) |
| read-time `min_hours` and the bound's values and names | read key. The reader and the script both call `wet_bcenv_daily()` at its defaults, so the key describes the days both read |
| read-time `q_m3s >= 0`, how `wet_bcenv_ratio()` parses a sub-drainage, the status mapping | not covered: code beyond constants (accepted) |
| HYDAT release, `wet_station_select()`, `wet_hydat_daily()` | not covered (accepted) |
| the rule file and `albers()` (scripts/, not shipped) | **not covered**: the table records `rule_commit` and nothing compares it. An amendment moves the script's `rule_commit` constant; if the script is not rerun, the old table is still accepted. The package cannot reach scripts/, and the convention that an amendment reruns the script is the only control. Reported as the brief asks; not raised as a finding |

The round 1 fixes check out: (1) the script now calls `wet_bcenv_daily()` directly and stops on zero rows, and the HYDAT side `wet_hydat_daily()` raises on a database error rather than returning zero rows. (2) The read key is recorded, checked, and both callers use the defaults. The mocked test passes (ran it in a detached worktree: the join tests 21 to 40 all pass, and so do test-wet_station_list.R and test-station_hydat_join_rule.R). (4) The lib is held to the rule commit. Fix (3) is the one that regresses one axis over:

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:47 — The committed-tree check `git status --porcelain -- R scripts` lists untracked files only under git's default `status.showUntrackedFiles=normal`. Porcelain output obeys that config: with `status.showUntrackedFiles=no` in a user's or the repo's config, an untracked `R/*.R`, which `load_all()` sources into the run, prints nothing, and the guard passes. So round 1's fix (3) holds only on machines without that setting. Proven in a detached worktree with an untracked `R/zz_probe.R` and the script's own lines: the default config gives `?? R/zz_probe.R` (1 line); with `GIT_CONFIG_KEY_0=status.showUntrackedFiles GIT_CONFIG_VALUE_0=no` it gives `character(0)`. On the same axis, an index entry flagged `--assume-unchanged` or `--skip-worktree` hides an edited tracked R/ or scripts/ file from `git status` (contrived: it needs a deliberate local flag). The fix is `--untracked-files=all` on the R/ and scripts/ call, so the answer no longer depends on config.
  - **Rule:** code-check-shell.md "Git plumbing calls whose default answers a different question" ; code-check.md "A guard that fails toward pass"

## Notes (not findings)

- scripts/station_hydat_join.R:7-8: the header still says the script reads the provincial days "through wet_station_daily(sources = \"bcenv\")". Round 1's fix replaced that call with `wet_bcenv_daily()`, and line 106's comment says why. The header now describes the route fix (1) removed.

index, diff and changed files read from file
