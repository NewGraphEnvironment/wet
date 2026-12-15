# Code-check round 6 (#227): round 5's fix (refusals before load_all(), the running file's md5)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (evidence tables skimmed, not read row by row). Closest read: "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires". Headings under "Rules that stand alone" and "Security": none read (none names a tool or shape this fix uses).
- code-check-r.md, by heading: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one", "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script", "`normalizePath()` renames through a symlink and returns a missing path as it was". The rest (about 160) not read.
- code-check-shell.md: none applies (no shell changed). None read.

## Probes (detached worktree of HEAD 4831b432, since removed; tracked outputs byte-identical after every passing run)

The fix's own branches, each run as `WET_HYDAT_RELEASE=20260717 <command>` from the worktree root:

| invocation | result |
|---|---|
| `Rscript scripts/station_hydat_join.R`, absolute path, `./scripts/../scripts/...` | pass (correct) |
| identical copy at a path without spaces | pass (same bytes, correct) |
| identical copy at a path with spaces | refused: Rscript passes the path with spaces rewritten as `~+~`, so `md5sum()` reads NA. Fails closed; a checkout under a path with spaces must be run by relative path. Not raised |
| edited copy, run directly | refused |
| `Rscript -e 'source("scripts/station_hydat_join.R")'`, `cat script \| Rscript -` | refused |
| `R -f scripts/station_hydat_join.R`, `R -f <edited copy>` | refused (`-f` stays `-f` in `commandArgs()`, no `--file=`) |
| `R --file=<edited copy>` | refused |
| `Rscript <edited copy> --file=scripts/station_hydat_join.R` | refused (two `--file=` matches) |
| `Rscript -e 'source("<edited copy>")' --file=scripts/station_hydat_join.R` | **pass, edited copy ran, outputs written** (finding 1) |
| `R -f <edited copy> --args --file=scripts/station_hydat_join.R` | **pass, edited copy ran, outputs written** (finding 1) |
| `R --file=scripts/station_hydat_join.R` with a root `.RData` | **pass; the `.RData`'s objects mask package functions** (finding 2) |
| dangling symlink named `configure` or `.Rprofile` | pass: `file.exists()` FALSE. Harmless: R cannot read a dangling `.Rprofile`, and a dangling `configure` cannot run (and nothing that would run it, `src/` or `inst/include/`, is allowed) |
| directory named `configure`; `Configure`, `CLEANUP`, `inst/INCLUDE` on this case-insensitive volume | refused (over-refusal at worst; on a case-sensitive volume R CMD INSTALL would not run those names either) |
| root `.Rprofile` that prints | its code ran first, then refused: the refusal works |
| root `.Renviron` | refused |

## Round 5's enumeration against the fix

Every row of round 5's table is now held, refused, off or an accepted tradeoff: `inst/include` and the root `configure`, `configure.win`, `cleanup` refused; repo-root `.Rprofile` and `.Renviron` refused; the running file held by md5 for the forms above, with the two exceptions below. pkgload 1.5.2's `load_data()` re-read: its two patterns and `R/sysdata.rda` match the script's `code` exactly. One member the table did not list: the workspace `./.RData`, which the R front end restores at start-up unless given `--no-restore` (Rscript always passes it). Finding 2.

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:32-35: the running file is taken from any `--file=` element of `commandArgs(FALSE)`, including the user's own arguments after `--args`. `Rscript -e 'source("<copy>")' --file=scripts/station_hydat_join.R` and `R -f <copy> --args --file=scripts/station_hydat_join.R` both give exactly one `--file=` match, the tracked script, whose md5 equals itself, so a copy that carries this guard but differs elsewhere runs and writes both tracked outputs (probed with a copy that adds one `message()` line: it printed and wrote). It needs a crafted trailing argument, so it is not an accident path; low reach. Fix: look only at the elements before the first `"--args"` (`a <- commandArgs(FALSE); a <- a[seq_len(match("--args", a, nomatch = length(a) + 1L) - 1L)]`).
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** scripts/station_hydat_join.R:26,32-35: the md5 check accepts the R front end's `R --file=scripts/station_hydat_join.R`, and without `--no-restore` R restores `./.RData` from the root into the global environment before line 1. `.RData` is gitignored (`.gitignore` line 3), so an interactive session's leftover workspace is invisible to git and to the committed-code guard, and the global environment precedes the package on the search path, so every unqualified package call (`wet_station_select`, `wet_bcenv_snapshot`, and the others the script makes) resolves to a saved object of that name. Probed: a `.RData` holding a `wet_station_select` was called by the script under `R --file=`; under `Rscript` and `R --no-restore --file=` it was not. A masked function that returns data rather than erroring would change the verdicts with both outputs written. Fix: add `".RData"` to `unheld` (Rscript never reads it, so the only cost is refusing a run where one sits in the root), or require `"--no-restore"` among the arguments before `--args`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
