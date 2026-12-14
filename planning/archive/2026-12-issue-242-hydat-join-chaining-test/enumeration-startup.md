# What R reads before scripts/station_hydat_join.R's first line, and how each launch route is held

From `?Startup` (base R, `Startup.Rd`), R 4.x on this machine, read 2026-12-14:

| Read at startup | Where | Verdict |
|---|---|---|
| `<R_HOME>/etc/Renviron`, `Renviron.site` (`R_ENVIRON`), `Rprofile.site` (`R_PROFILE`) | the R installation | accepted tradeoff (the R installation) |
| `R_ENVIRON_USER`, `R_PROFILE_USER` when set | the user's environment | accepted tradeoff (user environment) |
| `.Renviron.<arch>` then `.Renviron` in the working directory | the repo root | refused before `load_all()` |
| `.Rprofile` in the working directory | the repo root | refused before `load_all()` (its code has already run; accepted) |
| `~/.Renviron`, `~/.Rprofile` when the working directory holds none | home | accepted tradeoff (user environment) |
| `.RData` in the working directory, unless `--no-restore` | the repo root | refused before `load_all()` |
| `.Rhistory` | the repo root | not code |
| `R_DEFAULT_PACKAGES`, `R_LIBS*` | the user's environment | accepted tradeoff (installed packages) |

Launch routes, probed 2026-12-14 at 78f4414f (an edited copy prints a marker line):

| Route | Result |
|---|---|
| `Rscript scripts/station_hydat_join.R` | runs; both outputs byte-identical |
| `R --no-restore --file=scripts/station_hydat_join.R` | runs; byte-identical |
| `R --file=scripts/station_hydat_join.R` with a `.RData` present | refused (`.RData`) |
| `Rscript -e 'source("<copy>")' --file=scripts/station_hydat_join.R` | refused (the running file is not the tracked script) |
| `R -f <copy> --args --file=scripts/station_hydat_join.R` | refused (the user's `--file=` after `--args` is not read) |
| `Rscript <copy>` | refused (md5) |
| a `.Renviron.x86_64` present | refused |

## R's input options (`R --help`, `Rscript --help`, 2026-12-14)

R's front end takes its input from exactly one of `-f FILE`, `--file=FILE`, `-e EXPR` or stdin; when `-f` and `--file=` are both given, the last wins. Rscript passes R one `--file=` (or `-e`), and puts the caller's words after `--args`. The guard reads R's own arguments only (before `--args`) and requires exactly one `--file=`, no `-f` and no `-e`, and that file's md5 equal to the tracked script's. Probed at aebd0966:

| Route | Result |
|---|---|
| `Rscript scripts/station_hydat_join.R` | runs; byte-identical |
| `R --no-echo --no-restore --file=scripts/station_hydat_join.R` | runs; byte-identical |
| `R -f scripts/station_hydat_join.R` | refused (`-f`) |
| `R --file=scripts/station_hydat_join.R -f <copy carrying the guard>` | refused (`-f`) |
| `R -f <copy> --args --file=scripts/station_hydat_join.R` | refused |
| `R CMD BATCH scripts/station_hydat_join.R` | refused (`-f`) |
| `Rscript -e 'source(...)'`, stdin | refused (no `--file=`) |
| `.renviron.` (case variant) present | refused (`ignore.case`) |

A copy that does not carry the guard cannot be stopped by it: the tracked script never runs, so nothing of it can refuse. That is outside what a script can hold about itself.

## Closed set (round 8, c1cfcd71)

Round 8 found options that take the next word as their value (`--max-ppsize`, `--min-nsize`, `--min-vsize`, `--max-connections`, `--encoding`) and `--interactive`, none in the list above: the list was R's grammar written out one axis at a time. The guard now allows a closed set instead: R's own arguments (before the first `--args`) are the R binary, exactly one `--file=` whose md5 is the tracked script's, and flags from `--no-echo`, `--no-restore`, `--no-restore-data`, `--no-restore-history`, `--no-save`, `--vanilla`, `--no-site-file`, `--no-init-file`, `--no-environ`, `-q`, `--quiet`, `--silent`, `--slave`; any other option is refused. An interactive session quits first, since a top-level `stop()` does not halt one. Probed: `Rscript` and `Rscript --vanilla` run byte-identical; `--max-ppsize`, `--min-nsize`, `--max-ppsize --args -f <copy>`, `-f <copy>`, `--encoding=latin1` and `--interactive` (with a copy on stdin) are refused.
