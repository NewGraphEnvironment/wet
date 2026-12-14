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
