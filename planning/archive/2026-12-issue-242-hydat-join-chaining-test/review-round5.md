# Code-check round 5 (#227, #277): what load_all() and the script read, against round 4's fix

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows and evidence blocks skipped. Closest read: "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires". Headings under "Rules that stand alone" and "Security": none read in full (none names a tool or shape this fix uses).
- code-check-r.md, by heading: "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A `data-raw/` script must load the source tree, not the installed package". The rest (about 160 headings) not read.
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question", "git pathspec excludes: use the long form". The rest (about 95) not read.
- code-check-spatial.md: no heading applies to this fix (no spatial call changed). None read.

## 1. Enumeration: what pkgload 1.5.2's load_all() reads, and what the script reads through system.file()

Read from the installed pkgload 1.5.2 (`load_all`, `pkg_path`, `pkg_desc`, `create_ns_env`, `load_depends`, `load_imports`, `process_imports`, `insert_imports_shims`, `shim_system.file`, `load_data`, `load_code`, `find_code`, `source_many`, `source_one`, `register_s3`, `load_dll`, `library.dynam2`, `load_po`, `run_pkg_hook`, `setup_ns_exports`, `run_ns_load_actions`, `run_user_hook`, `setup_pkg_env`, `export_lazydata`, `populate_pkg_env`, `uses_testthat`, `insert_global_shims`, `has_compilation_db`) and pkgbuild's `compile_dll`, `needs_compile`, `sources`, `headers`. Probes ran in a detached worktree of HEAD, since removed.

| read by | file or setting | verdict |
|---|---|---|
| `pkg_path()` (rprojroot, upward from cwd) | the root `DESCRIPTION` | held (cwd must be the root anyway: the script `source()`s relative paths) |
| `pkg_desc`, `load_depends`, `load_imports`, `process_imports`, `export_lazydata`, `load_code` (Encoding), `has_compilation_db` | `DESCRIPTION` (Depends, Imports, LazyData, Encoding, Collate, Config/build/*) | held; Collate is the accepted tradeoff |
| `setup_ns_imports`, `process_imports`, `register_s3`, `load_dll`, `setup_ns_exports` | `NAMESPACE` | held |
| `load_data` | `R/sysdata.rda` | held when present (none today) |
| `load_data` | `data/*.rda`, `data/*.RData` (`\\.[rR][dD]a(ta)?$`) and `data/*.R` (`\\.[rR]$`), top level only | held: the fix's single regex matches exactly the union of pkgload's two (probed: `data/zz.R` refused; `data/zz.RDATA` matched by neither, so not loaded and not held) |
| `load_code` / `find_code` | `tools::list_files_with_type("R", "code")` | held (same call, same defaults; collation locale changes order only) |
| `run_pkg_hook`, `run_ns_load_actions` | `.onLoad`, `.onAttach`, load actions | inside the R code, held |
| `pkgbuild::compile_dll` (compile = NA) | `src/**` sources and Makevars | refused (`src/` stop) |
| `pkgbuild::compile_dll` via `needs_compile()` → `headers()` | `inst/include/*.h*` | **uncovered**: a header there alone makes `load_all()` run `R CMD INSTALL` (libs only), which runs a root `configure` / `cleanup`. Finding 1 |
| `R CMD INSTALL` from that compile | root `configure`, `configure.win`, `cleanup` | **uncovered** behind the same trigger. Finding 1 |
| `load_dll` / `library.dynam2` | `src/<lib>.so` named by `useDynLib` in NAMESPACE | NAMESPACE held (no useDynLib), src/ refused |
| `load_po` | `inst/po` | refused |
| `populate_pkg_env` | `tests/testthat/helper*.R` | off (`helpers = FALSE`) |
| `uses_testthat` / `attach_testthat` | existence of `tests/testthat`, then `library(testthat)` | an installed package: accepted |
| `run_user_hook` | `setHook()` from the user's session | accepted |
| `insert_imports_shims`, `insert_global_shims` | `system.file()` for wet → `inst/<path>`, else the top-level `<path>` | see the system.file rows |
| Rscript start-up (not load_all) | `./.Rprofile` and `./.Renviron` in the repo root | **uncovered**: the accepted list names `.Rprofile` outside the repo only. Finding 2 |
| Rscript itself | the file named by `--file=` | **uncovered** when it is not `scripts/station_hydat_join.R`. Finding 3 |
| `source()` in the script | `scripts/wb_fit_lib.R`, `scripts/station_sources_lib.R`, the rule file | held; none of them sources or reads another file at top level (grepped) |

The system.file() reads on the script's path (`wet_station_sources_path`, `wet_bcenv_manifest_path`, `wet_bcenv_stations`, `wet_station_regulation`, `wet_bcenv_days_key`). `wet_bcenv_read_key` and `wet_hydat` read no package file.

| file read | verdict |
|---|---|
| `inst/extdata/station_sources/bcenv_20261028.csv` (manifest; also hashed into the days key) | tracked, held by the directory diff |
| `inst/extdata/station_sources/bcenv_20261028_hydat.csv` | tracked, held |
| `inst/extdata/station_sources/regulation_20261028.csv` | tracked, held |
| `inst/extdata/station_sources/bcwatertool_20261028_hydat.csv`, `hakai_8318556d2baf_hydat.csv` (md5s checked by `wet_station_regulation`) | tracked, held |
| the shim's top-level fallback `extdata/station_sources/<f>` | used only when the `inst/` copy is absent, and a deleted tracked file shows in `git diff HEAD` → refused |
| untracked files in `inst/extdata/station_sources/` | not held (probed: an untracked `zz.csv` passes), but nothing on this path reads that directory by glob, only the five tracked names above. No effect |
| wet's cache: HYDAT sqlite, the bcenv hourly files, the days parquet | outside the repo; the release and days key are recorded. The days parquet is trusted by name once present, a #142 design this diff does not change |

Uncovered members that are not accepted tradeoffs: `inst/include` with root build scripts (finding 1), the repo-root `.Rprofile` (finding 2), and the script file Rscript actually runs (finding 3). Each is low reach; the caller may class 2 with the user's environment.

## 2. Round 4's fix, internally

- The `data/` regex `\\.([rR][dD]a(ta)?|[rR])$` is the union of pkgload's two patterns, character for character. No defect.
- `if (...) x` inside `c()`: FALSE gives NULL, which `c()` drops; `dir()` with no match gives `character(0)`. No defect.
- `git ls-files -- code`: a staged new R file and an intent-to-add one are listed by ls-files, but `git diff --name-only HEAD` then names them, so both are refused (probed). An untracked `data/zz.R` is refused (probed). Glob characters in a name can only make ls-files print other names, so `setdiff()` still flags the literal one. Every path starts with `R/`, `data/`, `scripts/` or a root file name, so no leading-`:` magic applies.
- `git diff --name-only HEAD -- ...`: rename detection prints only the new path, which is in `code` (it exists), so a rename is refused too. A deleted tracked R/ file is in neither list and passes the guard. In this tree it is harmless: no S3 registration, no duplicate top-level definition across R/ (parsed), and no `exists()`/`get0()` lookups, so a deletion can only error or change nothing. Not raised.
- The guard running after `load_all()` is accepted. But finding 1's `configure` runs during that `load_all()` and before `load_code()`, so the "stops before any output is written" argument covers the script's outputs only, not what a root build script writes.

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:53-55: the refusal covers `src/` and `inst/po`, but pkgbuild's `needs_compile()` also counts `inst/include/*.h*` (`headers()`). With one header there and no `src/`, it finds no DLL and returns TRUE, so `load_all(compile = NA)` runs `R CMD INSTALL` (libs component), and that runs a root `configure` (or `cleanup`) script. Probed in a detached worktree: an untracked `inst/include/x.h` alone printed "Re-compiling wet … R CMD INSTALL … DONE", and with an untracked executable root `configure` added, the configure ran (it wrote a marker file) during `load_all(helpers = FALSE)`. The guard holds neither path. The built library is never loaded (NAMESPACE has no `useDynLib`, and NAMESPACE is held), so the reach is whatever a root build script does on its own. It runs before `load_code()`, so it can write into wet's cache or other unguarded inputs. Unlikely by accident, but it is the same class as the `src/` stop, and it is missing from the stop's enumeration ("no src/ or inst/po here"). Fix: add `inst/include` and the root `configure`, `configure.win` and `cleanup` to the refusal, as the checklist's list does.
  - **Rule:** code-check-r.md "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script"
- **[severity: fragile]** scripts/station_hydat_join.R:5,22-64: `Rscript` sources `./.Rprofile` from the repo root (R_PROFILE_USER unset) into the global environment before line 1 runs, and `./.Renviron` likewise. Neither is tracked, gitignored or checked. The script reads several package objects unqualified from the search path, where the global environment comes first: `wet_bcenv_snapshot` (line 68), `wet_station_select` (line 88). Probed: a one-line untracked `.Rprofile` assigning `wet_bcenv_snapshot` made `print(wet_bcenv_snapshot)` after `load_all(helpers = FALSE)` print the `.Rprofile`'s value, and the committed-code guard does not see the file. For those two names the downstream checks would stop the run: an unknown snapshot has no manifest, and the candidate check is hard-coded. But any `.Rprofile` code (options, `trace()`, a masked helper) runs unguarded. The accepted tradeoff names ".Rprofile outside the repo", so the in-repo one is not covered by it. Low reach: the caller may class it as user environment. Fix: refuse when `file.exists(".Rprofile") || file.exists(".Renviron")` in the root, or qualify the two package reads (`wet:::wet_bcenv_snapshot`, `wet::wet_station_select`) and accept the rest.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** scripts/station_hydat_join.R:56-59: "this one" is held by the path `scripts/station_hydat_join.R`, not by the file Rscript is running. The checklist's own advice for long runs is to run a frozen copy (`cp scripts/x.R $TMPDIR/x_frozen.R && Rscript $TMPDIR/x_frozen.R`). A copy taken at an older commit, or an edited copy, run from a clean root passes the guard while executing other code, and writes the tracked table and report. The same happens with `Rscript <other checkout>/scripts/station_hydat_join.R` run from this root. Fix: compare the running file, `sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))`, by md5 with `scripts/station_hydat_join.R`, and refuse on a mismatch or when there is no `--file=` (an interactive `source()`).
  - **Rule:** code-check-r.md "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

No defect found inside round 4's own lines (section 2). Nothing else found in the branch diff beyond what rounds 1-4 recorded.

index, diff and changed files read from file
