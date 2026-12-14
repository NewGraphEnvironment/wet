# Code check, round 4 (#227, #277)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. Stand-alone rules not read: none of their tools or shapes is in the diff.
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question" (the guard's `git ls-files`, `git diff` and `git show`). The other headings were not read; the diff uses none of their tools.
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires" (the script's `git()` helper). 1 read; the others were not read.
- code-check-spatial.md: none read. The fix touches no spatial code, and round 3 covered `albers()`.

## 1. Round 3's fix, probed

All probes ran in a detached worktree at ac594caa, using the guard's own lines (`scripts/station_hydat_join.R` lines 22-57) followed by a print.

- **Is `tools::list_files_with_type("R", "code")` the set `load_all()` sources from R/?** Yes. pkgload 1.5.2's `find_code()` calls this same function, with the same defaults (OS subdirectory `.OStype()`, so `R/unix/` on both sides; no recursion; dotfiles skipped). Only the collation locale differs, and that changes order, not membership. With a Collate field, `find_code()` drops any collate entry not in that list (`setdiff(collate, missing)`), so Collate can skip a file but never add one. This repo has no Collate, no R/ subdirectory, no `R/sysdata.rda` and no `src/`.
- **Index states.** Each of these was refused, naming the file:
  - a new R/ file staged with `git add` but not committed;
  - the same file after `git add -N`;
  - a staged edit to a tracked R/ file.
- **An R/ file matched by an exclude rule** (`core.excludesFile` set through `GIT_CONFIG_*`): refused. Round 3's finding is closed, because "untracked" is now `setdiff()` against `git ls-files` and does not depend on git's ignore configuration.
- **Case-only rename plus an edit on a case-insensitive disk** (`core.ignorecase=true`): `ls-files` prints nothing for the new spelling, so the guard refuses. It fails toward refusal.
- **Pathspec magic.** Every path starts with `R/` or `scripts/`, so no leading-`:` magic applies. A glob character in a name can only make `ls-files` print other names, and then `setdiff()` still flags the literal one.
- **Unusual names.** The `git()` helper passes the paths to `system2()` unquoted. `core.quotePath` quotes non-ASCII names in git's output. With a space or a non-ASCII byte in an R/ name, both effects lead to refusal, never a pass: the file reads as untracked. No R/ name has either today. Not raised.

## 2. Round 3's enumeration, re-walked

Rows the fix touches:

| Input | Now | Verdict |
|---|---|---|
| scripts/wb_fit_lib.R | in `code`: tracked and unchanged from HEAD | covered (HEAD not recorded: accepted) |
| Script body | in `code` | covered (same tradeoff) |
| Rule file and scripts/station_sources_lib.R | md5 against the registering commit, and in `code` | covered |
| R/ code the verdict runs, tracked | `git diff --name-only HEAD`, staged changes included | covered |
| Untracked R/ files, not ignored | `setdiff()` against `ls-files` | covered |
| Ignored R/ files | the same: git's ignore configuration no longer matters | covered (probed) |
| Tracked inst/extdata/station_sources files | `git diff HEAD` | covered |
| `--assume-unchanged`/`--skip-worktree`, data/, Collate, installed packages | unchanged | accepted tradeoffs (Collate cannot add a file, see 1) |

Members the table did not list, and which the fix's claim ("the files this run sources, by construction") also leaves out:

| Input | Check | Verdict |
|---|---|---|
| **tests/testthat/helper*.R**, which `load_all()` sources into the attached `package:wet` environment | none | **uncovered (finding)** |
| **NAMESPACE imports and DESCRIPTION Imports/Depends**, which `load_all()` reads to build the namespace's imports environment and attach packages | none | **uncovered (same finding)** |

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:22, 46-51. The check is built from R/ alone, but `pkgload::load_all()` sources more of the tree than R/:
  - **Test helpers.** With `helpers = export_all` (default TRUE) and testthat in use, `populate_pkg_env()` runs `testthat_source_test_helpers(find_test_dir(path), env = pkg_env)`. That sources every `tests/testthat/helper*.R` into the attached `package:wet` environment, after the namespace's objects are copied there, so a helper's definitions replace them.
  - **The script's two unqualified package names resolve there:** `wet_bcenv_snapshot` (line 60, the snapshot the whole run reads and records) and `wet_station_select()` (line 80, the baseline set that picks the candidates).
  - **Probed** in a detached worktree with an untracked `tests/testthat/helper-zz.R` that sets `wet_bcenv_snapshot` to another date and redefines `wet_station_select()`:
    - the guard passed;
    - the script saw the helper's snapshot, while `wet:::wet_bcenv_snapshot` kept the real one;
    - `wet_station_select()` ran the helper's body.
  - **A modified tracked helper** is missed the same way, because tests/ is in neither `code` nor the diff pathspec.
  - **NAMESPACE and DESCRIPTION** are not in the check either. `load_imports()` runs `process_imports()` on NAMESPACE, which fills the imports environment that R/ code searches before base. An uncommitted `importFrom(utils, head)` added to NAMESPACE passed the guard and landed in the imports environment (probed).
  - **Effect.** The run can go ahead on uncommitted code the guard exists to refuse, and write a table and report presented as byte-identical. This is round 3's mechanism one directory over: the set was taken from what the author had in mind (R/), not from what `load_all()` reads.
  - **Reach today: none.** The nine tracked helpers define only fixture functions and constants, none named like anything the script or its sourced libs use unqualified. NAMESPACE has no import lines.
  - **Fix, either of:**
    - call `pkgload::load_all(helpers = FALSE, quiet = TRUE)`, so no helper is sourced at all;
    - or add `list.files("tests/testthat", "^helper.*\\.[rR]$", full.names = TRUE)`, testthat's own helper pattern, to `code`.

    In both cases, add `"NAMESPACE"` and `"DESCRIPTION"` to `code`. Then correct the comment at lines 46-49 and the header at lines 15-16 to name what is held.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"; code-check.md "A proxy is not the property"

## 3. The rest of the branch diff

I found nothing beyond rounds 1-3. In the R/ join path (`wet_hydat_joins()`, `wet_hydat_join_days()`, the `wet_station_daily()` block and `continues_hydat` in `wet_station_list()`), the script's write path, and the `wet_bcenv_read_key()` / `wet_bcenv_min_hours` change, no defect is outside the accepted tradeoffs.

index, diff and changed files read from file
