# Code-check round 7 (#227): round 6's fix (R's own arguments only; `.RData` and `.Renviron.<arch>` refused) and the startup enumeration

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped). Closest read: "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies". Headings under "Rules that stand alone" and "Security": none read (none names a tool or shape this fix uses).
- code-check-r.md, by heading: "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`fs::dir_ls(glob = )` matches the FULL path, so a bare filename pattern matches nothing". The rest (about 160) not read.
- code-check-shell.md: none applies (no shell changed). None read.

## Probes (detached worktree of HEAD 5a8e90d7, since removed; R 4.5.2 on this machine; tracked outputs byte-identical after every full run)

| invocation | result |
|---|---|
| `WET_HYDAT_RELEASE=20260717 Rscript scripts/station_hydat_join.R` | runs; both outputs byte-identical (correct) |
| `Rscript -e 'print(commandArgs(FALSE))' a b`, and without `a b` | `--args` is inserted only when trailing words exist, always after `-e expr` / `--file=` (fix's assumption holds) |
| `R --file=<copy> --file=scripts/station_hydat_join.R`, `Rscript --file=scripts/station_hydat_join.R <copy>` | refused (two `--file=` before `--args`) |
| `R`/`Rscript` with `-e` and `--file=` together, in either order | R itself refuses: "cannot use -e with -f or --file" |
| `Rscript --file=scripts/station_hydat_join.R -f <copy>` | Rscript takes `-f` as the file name, fails to open it |
| `R -f <copy> --file=scripts/station_hydat_join.R` | the tracked script runs (R keeps the last input option); legitimate |
| **`R --no-echo --no-restore --file=scripts/station_hydat_join.R -f <copy>`** (also with `--args x` after) | **the copy runs and passes the guard** (finding 1) |
| `.Renviron.` (trailing dot) in a scratch directory | read by R: this build's `R_ARCH` is empty, so `.Renviron.<arch>` is `.Renviron.`; the fix's pattern matches it |
| **`.renviron.` in the worktree root** (case-insensitive volume) | **R read it (probed in a scratch directory: its variable was set), and the script ran to completion and wrote both outputs** (finding 2) |
| `.renviron`, `.rdata` | `file.exists(".Renviron")`/`(".RData")` TRUE on this volume (refused); R restores `.rdata` as `.RData` |

## Enumeration against ?Startup and rounds 5 and 6

Read `tools::Rd_db("base")[["Startup.Rd"]]`. Every startup read it names is in the enumeration's table: site/user environ and profile files, the working directory's `.Renviron.<arch>`/`.Renviron`, `.Rprofile`, `.RData` (`--no-restore-data` or `--no-restore`), `.First` (only from a profile or `.RData`, both covered), `.First.sys`/`defaultPackages`/`R_DEFAULT_PACKAGES` (accepted), `R_HISTFILE`/`.Rhistory` (not code), and `--vanilla`, which only reads less. Round 5's and round 6's rows are all held, refused or accepted. `R CMD BATCH` (uses `-f`, no `--file=`) and `R < script` are refused. Two gaps, below: the launch-route table has no row for `-f` given beside `--file=`, and the `.Renviron.<arch>` refusal is case-sensitive where R's open is not.

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:34-37: the running file is taken from the `--file=` elements alone, but R's front end also takes `-f <path>` and keeps whichever input option comes last. `R --no-echo --no-restore --file=scripts/station_hydat_join.R -f <copy>` gives exactly one `--file=` before `--args` (the tracked script, whose md5 equals itself), and R runs the copy. Probed with a copy carrying this guard plus a marker line after it: the marker printed. A copy without the early `quit()` would write both tracked outputs, the same reach as round 6's finding 1. Rscript cannot produce this shape (it reads `-f` as a file name), but `R --file=` is an accepted route in the enumeration. Fix: refuse when `"-f" %in% args` (R's own arguments, after the `--args` cut), or take the running file from the last of `-f <path>` / `--file=<path>` and require exactly one input option.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** scripts/station_hydat_join.R:30: `dir(".", "^[.]Renviron[.]", all.files = TRUE)` is a case-sensitive regex over directory entries, while R opens `.Renviron.<R_ARCH>` through the filesystem, which on a case-insensitive volume (this one) also opens `.renviron.`, `.RENVIRON.` and so on. On this build the file is `.Renviron.` (empty `R_ARCH`). Probed: R read a `.renviron.` into its environment, and with one in the worktree root the script passed the refusal and wrote both outputs. The other names are safe because `file.exists()` goes through the filesystem. Low reach: it needs a crafted name. Fix: `dir(".", "^[.]renviron[.]", all.files = TRUE, ignore.case = TRUE)`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
