# Task: Backlog move 31: The Upper Bulkley logger series, and the baseline on the logger pool (#269)

**If we do it:** a second small-stream logger series is in wet, and the whole-station temperature baseline is scored on the logger sites as well as the gauges, so its error is known on the kind of stream most reaches with no station are. **If we never do:** every baseline score comes from year-round gauges, mostly on rivers.

Move 31 of `planning/backlog.md` carries two batches, one member each: batch 35 is #251 (the Upper Bulkley River logger series, DFO Pacific Region's monitoring data on the Skeena Salmon Data Catalogue, fetched once by hand by the owner) and batch 36 is #253 (the whole-station baseline, #213, scored on the logger sites as a second pool).

## What the code holds today, and how it shaped the phases

Read on 2026-12-04 at `72ce51af` (v0.8.0, move 20 merged). The plan review of the same day checked each line; `planning/active/review-plan.md` holds its findings.

- **No Upper Bulkley file is on any machine**, and no agent session may request one: the catalogue's robots.txt refuses AI agents by name (`research/station_water_temperature.md`, "The series"). File names, columns, site codes and the readings' clock are unknown until the owner's fetch. So the fetch script is Phase 1, its command goes to the owner at once, and every later Upper Bulkley step reads only the cache.
- **The logger machinery is written for one Zenodo series** (`R/wet_logger_daily.R`): `wet_logger_manifest()` requires every top-level URL to hold `/records/<version>/`; a registry `member` is read through `wet_logger_members()`, which unzips; `wet_logger_read()` accepts one header and stops on a repeated timestamp; `wet_logger_sites()` requires `station_number` to equal `<SERIES>_<toupper(code)>` and holds one `clock_offset` per site; `wet_temp_daily()` reads every series' registry on every call, ECCC ids included. `scripts/temp_loggers.R` hard-codes the earlier Nechako record (`prior <- "6426024"`), the two-record comparison, the flag legend and "(UTC)".
- **The baseline cannot score as it stands.** Move 20 changed `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R`, both in `tb_code_files`, so `data/checks/temp_baseline_recover.txt` names code that no longer exists and `scripts/temp_baseline.R` refuses (#276). The three baseline scripts read the October caches by name (`water_2002_2025.rds`, `air_2002_2025.rds`, `validate_scores.rds`); the fill's validation reads pinned ones (`fill_inputs()`, `fill_read_date`).
- **The gauge rule's own fit is `wet:::wet_fill_prepare()`, with no screen** (`scripts/temp_baseline.R`, its header's A1). Without the screen a station's open-loop fit does not depend on which other stations are prepared with it, which is why the three scripts can prepare different station sets and agree.
- **The gauge recipe needs what a logger lacks.** `scripts/temp_baseline_traits.R` snaps a station from its HYDAT coordinates and gross drainage area and folds it by the first four characters of its number. A logger has a placement row (`linear_feature_id`, and the leg that placed it) and its registry's `nearest_hydat`, `nearest_eccc`, `eccc_km` and `subdrainage`, each from the nearest station in a straight line: two Nechako River sites carry sub-drainage 08K.
- **`tb_cv()` defines both pools by training rows alone** (`fold != fold[i]`, and `& !related[i, ]`), so a site that never trains can be predicted by the same expression. The blocked pool predicts a fold's stations in one call, so a one-row prediction can differ from it in the last bit.
- **Upstream means.** The checkout that holds the validation's caches holds upstream means cut to the 237 watersheds October's gauge frame needed. The pinned read adds a station, and no logger watershed is in the cut.
- **Move 32's branch reads this move's files.** It takes `q_lake`, `lk_table`, `lk_key` and `f_lk` from the top level of `scripts/temp_baseline_traits.R` with `tb_take()` into an environment that presets `conn` and `out_dir`; it lists that file among the files whose change refuses its upload; it reads the frame through `tb_frame_read()` and compares the frame's `provenance$glacier` and `provenance$lake`.
- **The Bayesian alignment check** (`scripts/temperature_bayesian_alignment_check.R`) anchors each choice to a `file:line`, holds every top-level numeric constant in its `scope` to one row, fails on a constant assigned twice in the scope, and carries literal figures from `data/checks/temp_baseline.txt`. No test runs it.
- The Nechako series today: 32 sites, 28 placed (24 by the stream's name, 4 by the nearest stream), 2 beside ECCC temperature stations, 30 complete growing seasons at 22 sites, 31 sites with 365 kept days (`data/checks/temp_loggers_nhg_15053907.txt`).
- Installed and current: cd 0.6.13, gsdd 0.3.0.9007. The installed wet is behind `main`; the scripts load the source tree, and the branch is installed before any pkgdown build.

## Decided at the gate

No plan gate was held in this pane (parked for the coordinator's plan gate, 2026-12-04). The owner's decisions from earlier moves, then the mechanism decisions this plan makes; the owner's answers to the plan's forks are under `## Answered at the plan gate`.

Already decided by the owner:

- The owner runs the catalogue fetch once by hand (user agent `wet`, each request logged); the files are pinned with `fetch = FALSE` and backed up privately; agent sessions read only the cache (move 19's decision 1, 2026-11-27).
- A logger site's id is `<SERIES>_<holder's site code>`, upper case (move 19's decision 2).
- The baseline's thresholds, 10 and 50 °C-days, are the owner's (2026-11-25).

Decided by this plan (mechanism), each with its reason:

1. **Series code `ubr`; version the fetch's UTC start date, `yyyymmdd`.** A catalogue dataset can be rewritten in place, so the pin is the copy fetched that day, as the provincial and Water Tool snapshots are named. The digits-only version check accepts it.
2. **One script, two modes.** `Rscript data-raw/temp_loggers_ubr.R fetch` is the owner's and the only code that requests the catalogue; `Rscript data-raw/temp_loggers_ubr.R` pins from the cache and requests nothing. The script's body runs only when it is the script run (`if (sys.nframe() == 0L)`, as `data-raw/life_history_data.R`), so tests source its functions.
3. **Report names** follow the series' pattern: `data/checks/temp_loggers_ubr_<version>.txt`; the fetch log is `<WET_DATA_ROOT>/logs/269/ubr_fetch.tsv`.
4. **The gauge baseline's own fit stays as its rule registers it**: `wet:::wet_fill_prepare()`, no screen, at gauges and logger sites alike. The first draft fitted with the screen on; the review showed that would make a station's fit depend on the stations prepared with it and change the registered rule's text after its scores exist. The rerun changes the inputs (the pinned caches) and nothing in the rule.
5. **The logger pool gets its own script, lib, rule file and report**: `scripts/temp_baseline_loggers.R`, `scripts/temp_baseline_loggers_lib.R`, `scripts/temp_baseline_loggers_rule.R`, `data/checks/temp_baseline_loggers.txt`. The gauge rule file stays as registered. The batch's Touches list named the gauge rule file and its test; the new rule file and `tests/testthat/test-temp_baseline_loggers_rule.R` take their place.
6. **No logger phase edits a file `tb_code_files` names.** Every such edit belongs to the gauge rerun (Phase 4), before its recovery run. The logger code that calls the lib lives in the logger lib; what both frames compute is made top-level functions of `scripts/temp_baseline_traits.R` (not in `tb_code_files`) that the logger script takes with `tb_take()`. A logger phase that finds it needs a `tb_code_files` edit stops and writes it under `## Open decisions`.
7. **Upstream means the cut lacks** are cut from the full province run by the recipe in `planning/archive/2026-11-issue-213-temp-baseline-whole-station/progress.md` (its Phase 2 notes); the build does the cut where it can reach that run and otherwise reports the list and stops that phase.

## Answered at the plan gate

Answered by the owner in #269's body ("### Answered at the plan gate, 2026-12-04"), each as option (a):

8. **How the move is cut: three pull requests.** This branch carries batch 35 (#251: Phases 0 to 3); the gauge baseline's rerun is built under #276 as its own pull request; #253 follows both as its own pull request naming move 31. Phases 4 to 7 are written into #276's and #253's bodies ("Owed at the end"), not built here.
9. **The logger pool's thresholds: as drafted** in Phase 5 (the gauge rule's 10 and 50 °C-days on the logger pool; transfer holds when the absolute difference between the logger-pool and gauge-pool statistics is at most 50 °C-days in both pools; no verdict under 10 scored sites; nearest-stream sites enter like any other; a bootstrap interval printed beside the difference, deciding nothing).
10. **The pool: both series, scored once**, after the Upper Bulkley series is in.
11. **A site code with characters outside `0-9A-Z`:** `station_number` drops those characters (`UB-12a` becomes `UBR_UB12A`), `code` keeps the published form, and two sites that then collide stop the pin.

12. **The Upper Bulkley clock, which changes between deployments within a site: a clock table** (asked 2026-12-04 during Phase 2, answered the same day; `findings.md`, "The clock"). wet reads the holder's aggregated hourly file with a tracked per-site, per-period offset table built from each raw file's stated zone over its dates; a period whose file states no zone is tested against neighbouring stamped deployments and the Houston gauges and left out where the test does not settle it. The registry keeps one row per site; the clock table is a new tracked file beside it. Options declined: the raw files read per deployment, the whole series read as UTC-8 with the error reported, and only the proven UTC-8 periods.
    - **Corrected in the build, 2026-12-04** (`findings.md`, "The clock"): a HOBOware header's offset turned out to be the offset at export, not the clock; most files are in Pacific local time, as their stamps' skip and repeat at the clock changes show. The table therefore holds `local` periods beside fixed `-7` and `-8` ones, each settled from the file's own stamps first and its stated zone second. Every reading in a `local` period's fall-back 01:00 hour is dropped (two instants share that stamp). The registry's `clock_offset` is 0 for the series, since the table puts its readings in UTC.

A fork met during the build is written under a new `## Open decisions` heading here.


## Build order

- Under decision 8 (a): Phases 0, 1, 2, 3, then the pull request. Phases 4 to 7 are not built; "Owed at the end" writes them into #276 and #253.
- Under 8 (b) or (c): Phases 0, 1, 4, 5, then 2 when the fetch is in the cache, then 6, 3 and 7. Under 10 (b), Phase 6 does not wait for Phase 2.
- **While the fetch is not in the cache**, build every phase the order allows that does not read it. When none is left: commit, push, write the command into #269's body under "Owed by the owner", report it, and stop. The build restarts from `progress.md`'s resume block once `<cache>/temp_loggers/ubr/<yyyymmdd>/_complete` exists.

## Phase 0: The worktree's inputs

Under decision 8 (a) this branch builds no baseline phase, so the links to `data/temp_fill`, `data/temp_baseline`, `data/wb`, `data/wb_small_basin` and the pinned caches' md5 check belong to the gauge rerun and are written into #276's plan with Phase 4.

- [x] Logs go to `data/logs/269/` in this worktree (moved to the main checkout before the worktree is removed)
- [x] Probe the database with `DBI::dbConnect(..., connect_timeout = 10)`; it must hold the main-flow tree table (`scripts/temp_loggers.R place` refuses without it)

## Phase 1: The fetch script, and its command to the owner (batch 35)

Nothing here reads an Upper Bulkley file or sends a request.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 269 269-backlog-move-31-the-upper-bulkley-logger --batch 35` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [x] `data-raw/temp_loggers_ubr.R`, mode `fetch`, in base R, curl and jsonlite, with no `devtools::load_all()`. Constants at the top: the catalogue's host, the dataset's name (`upper-bulkley-water-temperature-monitoring-data`), a 10 s delay, user agent `wet`. In order:
  - the one function that sends a request refuses when `CLAUDECODE` or `AI_AGENT` is set, saying a person runs it from their own shell;
  - the version is an unfinished fetch's directory when one exists (no `_complete` in it), else today's UTC date; a finished fetch of any date stops the run (the files are fetched once);
  - read `/robots.txt` and keep it; stop unless the group that applies to user agent `wet` (that group when the file names it, else `User-agent: *`) allows each path before that path is requested, and wait its `Crawl-delay` when that is longer than 10 s;
  - the listing: `/api/3/action/package_show?id=<name>` where robots allows it, kept as `package_show.json`; where it does not, the dataset's own page (`/dataset/<name>`), kept as `dataset.html`, its resource links taken from it; where neither is allowed, stop having requested only robots.txt, and say so;
  - from the listing, before any download: the resource table (name, URL, id), a resource on another host listed and not requested, and a stop when two resources would land under one file name;
  - download each resource once into `<cache>/temp_loggers/ubr/<version>/`, to a partial file moved into place; a file already there is not requested again, so a run cut short resumes; record the effective URL after redirects and refuse one off the catalogue's host;
  - stop on any HTTP status but 200, read from `curl::curl_fetch_disk()`;
  - log every request (UTC time, URL, effective URL, status, bytes, md5) to `<WET_DATA_ROOT>/logs/269/ubr_fetch.tsv` and to `fetch_log.tsv` beside the files; write `_complete` last;
  - print `FETCH run: <n> resources listed` first and `FETCH done: <n> files in <dir>` last
- [x] The functions take the downloader as an argument, so tests pass a fake that writes a file and returns a status (libcurl reports status 0 for a `file://` URL, measured, so no test can pass through the real one). Tests in `tests/testthat/test-temp_loggers_ubr.R`, skipped where `data-raw/` is absent: an off-host resource is listed and not requested; a name clash stops before the first download; a robots file that disallows the API falls back to the page, and one that disallows both stops; a resumed run requests only the missing file and keeps the first run's version across a date change; a non-200 stops; an off-host redirect is refused; the real request function refuses under either agent variable
- [x] Mode with no argument stops with "run `fetch` first" while the cache holds no finished fetch (Phase 2 writes the rest)
- [x] `/code-check`, commit, push. Write the command into #269's body under "Owed by the owner" as `cd <the wet checkout> && Rscript data-raw/temp_loggers_ubr.R fetch`, with its expected first line and what to send back (its last line); the build's report gives the same command with the checkout's absolute path

## Phase 2: The Upper Bulkley series from the cache (batch 35)

Starts when `<cache>/temp_loggers/ubr/<version>/_complete` exists.

- [x] Before building: the batch 35 re-check of Phase 1, run again
- [x] Look before writing: the listing, each file's header and first rows, the site coordinates file, any readme. Write what was found into `findings.md` (files, columns, site codes, time step, time format, flags, years) before any code reads it
- [x] The site id, by decision 11 where a code holds a character outside `0-9A-Z`; `wet_logger_sites()`'s id check changes with it (it compares `station_number` with the code as the rule makes it). Files with no site code at all stop this phase with the question under `## Open decisions` (an invented code is the owner's)
- [x] The readings' clock, from evidence written into the report: what the files, the listing or the program's data report state; whether an hour is stamped twice or missing at the clock changes; and the hour of the daily maximum on open-water days against the ECCC archive's at the Upper Bulkley's stations. `clock_offset` is the fixed UTC offset that evidence gives. Stamps in daylight time, or an offset that changes between deployments, fit neither the registry (one offset a site) nor the reader (it refuses a repeated timestamp): stop this phase and write what was found under `## Open decisions`
- [x] `R/wet_logger_daily.R`: `wet_logger_manifest()` holds a `fetch = TRUE` URL to `/records/<version>/` as now and accepts any `https` URL on a `fetch = FALSE` row; a registry `member` with no `/` is a top-level file read as it is. The Nechako manifests and registry still pass, unchanged
- [x] `wet_logger_read()`: a second format, told by its header; a file in neither is still refused. Where one file holds every site, the reader takes the site's code and `wet_logger_daily()` reads the file once per call. The holder's flags, if any, are read into `flag` and `pass` and reported beside the rules, not used in their place
- [x] `data-raw/temp_loggers_ubr.R` with no argument: holds every cached file to the fetch log's bytes and md5; writes the manifest `inst/extdata/temp_loggers/ubr_<version>.csv` (every top-level file `fetch = FALSE`, its URL as fetched) and the registry `ubr_<version>_sites.csv` with the Nechako registry's columns (sub-drainage and day offset from the nearest HYDAT station, the nearest ECCC temperature station and its distance, first and last reading, the licence and credit line from the listing), refusing an id shaped like a HYDAT number or held by the ECCC archive. With `WET_BACKUP=1` it backs the files up to `s3://fresh-bc/temp_loggers/ubr/<version>/` and checks each object's size and ETag; the build runs that, and where the write is refused it reports the bare command and goes on, since neither file depends on it
- [x] **One commit** holds `ubr` in `wet_logger_versions`, its manifest and its registry: with the entry and no files, every `wet_temp_daily()` call stops. No test runs between
- [x] `scripts/temp_loggers.R`: the series-specific parts keyed on the series (an earlier record and its manifest, a flag legend, the clock's label), so `place ubr` and the `ubr` report run and `Rscript scripts/temp_loggers.R nhg` leaves `data/checks/temp_loggers_nhg_15053907.txt` byte for byte. Then `Rscript scripts/temp_loggers.R place ubr` and `Rscript scripts/temp_loggers.R ubr`, twice, the second run byte-identical. Where by-site and aggregated files both exist, the report says how their readings compare
- [x] Tests (`tests/testthat/test-wet_logger_daily.R`, `helper-temp-loggers.R`): a `fetch = FALSE` file missing from the cache raises `wet_logger_unavailable` naming the backup, with the downloader mocked to `stop()`; a top-level member; the second format read, refused when its header moves, and split by site; ids unique across series; `wet_temp_daily(sources = "ubr")` routes a `UBR_` id. Live tests skip where the cache holds no Upper Bulkley file
- [x] `R/wet_temp_daily.R` roxygen (the series, `sources`), `devtools::document()`, `pkgdown::check_pkgdown()`, `devtools::test()`, lintr against a worktree of `origin/main`

## Phase 3: What is known about the series (batch 35)

- [x] `research/station_water_temperature.md`: the Upper Bulkley row (holder, licence, sites, years, step, read as `"ubr"`), a short "The Upper Bulkley loggers" subsection from the report (clock and its evidence, days kept and dropped by rule, placement, sites beside gauges, seasons), the header's Verified line and issues
- [x] `CLAUDE.md`, "Small-stream logger records": the second series, `fetch = FALSE`, the fetch mode and who runs it, the report
- [x] `NEWS.md`: one bullet under the development heading; no version change
- [x] #251's body edited to what was built; #269's body gains the plan's decisions

## Phase 4: The gauge baseline on the pinned caches (batch 36; under decision 8 (a), #276's)

**Not built on this branch:** under decision 8 (a) this phase is written into #276's body under `## Plan`, and its boxes stay open here as the record of what was carried.

Every edit to a file `tb_code_files` names is here, and is code-checked, before the recovery run. Each report is committed before the next step reads it.

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 269 269-backlog-move-31-the-upper-bulkley-logger --batch 36` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [ ] Read decision 8's answer. Read #276's state (its `in-flight` label, an open pull request naming it); held by another session, write that under `## Open decisions` and build nothing of this phase. Under (c), only the recovery checkbox below is built, on the frame and caches as they stand
- [ ] `scripts/temp_baseline_traits.R`, `scripts/temp_baseline_recover.R` and `scripts/temp_baseline.R` read the validation's pinned caches: `fill_inputs` and `fill_read_date` taken together from `scripts/temp_fill_validate.R` with `tb_take()` (each is assigned once at its top level; the default argument resolves when both are in one environment), and `validate_scores_<date>.rds` for the hidden-season context (it still holds `shape`, `method` and `gsdd_err`). After it `grep -n "2002_2025.rds\|validate_scores.rds" scripts/temp_baseline*.R` prints nothing. The comment at `scripts/temp_fill_validate.R` that says the October caches stay is corrected in this same step, never later (the file is in `tb_code_files`)
- [ ] `scripts/temp_baseline_traits.R`: what a logger frame also needs becomes top-level functions assigned once (the upstream-means read with its "watersheds needed" stop, the cover sum, the truth-year filter with `stuck_sd` left where it is). Unchanged: `q_lake`'s text byte for byte (it is in `lk_key`), `lk_table`, `lk_key` and `f_lk` as single top-level assignments with `conn` and `out_dir` their only free variables, `tb_frame_read(dir = )`, and the frame's `stations` columns and `provenance`
- [ ] `scripts/temp_baseline_lib.R`: the "recovery first" block of `scripts/temp_baseline.R` as one function, unchanged in what it refuses, called there. The lib still names no wet object from an R file outside `tb_code_files` (the existing test in `tests/testthat/test-temp_baseline_lib.R` goes red if it does; adding a file to the list to quiet it is the wrong fix). A test derives `tb_code_files` from what `scripts/temp_baseline.R` and `scripts/temp_baseline_recover.R` source and take
- [ ] `devtools::test()`; `/code-check` on this phase's diff; commit
- [ ] The watersheds: run the frame script to its stop, add the placed logger sites' watersheds (their placement segments through the stream-to-watershed lookup), and cut the union from the full province run (decision 7). Under 10 (a) the Upper Bulkley sites need a second cut after Phase 2
- [ ] `Rscript scripts/temp_baseline_traits.R`. Check: at every station in both the old frame (`edfbc29809`) and the new, the eight traits, the segment and the fold are identical; the new frame report names the same province run, HYDAT release, glacier cache and lake cache; stations gained or lost are listed with the reason. A difference in any of the first set stops the build with what differs under `## Open decisions`. Commit `data/checks/temp_baseline_frame.txt`
- [ ] `Rscript scripts/temp_baseline_recover.R`. It is a simulation on a new frame, so PASS twice is an outcome, not a given: a FAIL stops the build with the report committed and the question under `## Open decisions`; `seed`, `n_sim` and `z_max` are never changed to get a PASS. Commit `data/checks/temp_baseline_recover.txt`
- [ ] `Rscript scripts/temp_baseline.R`, twice, the second run byte-identical. Commit `data/checks/temp_baseline.txt`; write what moved against October's report (baseline regression, not close), and why, into `findings.md`

## Phase 5: The logger pool's rule, registered before any logger score (batch 36; under 8 (a), #253's)

**Not built on this branch:** under decision 8 (a) this phase is written into #253's body under `## Plan`, and its boxes stay open here as the record of what was carried.

A commit of its own: the rule's header and its functions, with no script able to score. Its sha is written into the header in the next commit, as #213's was.

- [ ] Before building: the batch 36 re-check of Phase 4, run again; read decision 9's answer, and write the thresholds below as answered, with the date
- [ ] `scripts/temp_baseline_loggers.R`: the header that registers the rule, and a body (under `if (sys.nframe() == 0L)`) that stops with "not built" until Phase 6. The rule, as drafted:
  - **Sites.** Every site of every series in `wet_logger_versions` that its placement file places, on the placement's `linear_feature_id`, less a site within 0.5 km of an ECCC water temperature station the gauge frame keeps (that place is already scored as the gauge), kept as a gauge is: its segment has a fundamental watershed, at least 95 % of the basin is inside BC and on the trait grids, every trait is present, it has enough record for `wet:::wet_fill_prepare()` to fit it (365 kept days with air), and at least one truth year. A logger has no drainage area to hold its placement to; the leg that placed it is reported. Every other site is listed with its reason.
  - **Truth.** The gauge frame's truth-year filter on the site's kept days (1 March to 30 November observed, no gap longer than 2 days, the season's daily means not stuck). A season that needs its shoulders filled is not a truth year.
  - **Held out.** A logger site never trains. Each candidate (`mean`, `regression`, `donor`) is fitted on the gauge frame's stations and predicts the site in two pools: blocked, without the gauges of the WSC sub-sub-drainage of the site's `nearest_hydat` (its first four characters); leak-free, without those and without the gauges upstream or downstream of it by FWA codes. The report counts the sites whose nearest station is not upstream or downstream of them.
  - **Run, benchmark, scores, statistic.** As the gauge rule: open-loop air2stream on the site's own daily air over the calendar `wet:::wet_fill_prepare()` gives it; the benchmark is the site's own parameters from that preparation; the statistic is the mean over sites of the site's mean absolute GSDD error over its truth years, on the site-years in which the observed year and every run have a GSDD.
  - **Outcomes.** (1) The gauge rule's verdict (`tb_verdict()`, 10 and 50 °C-days) read on the logger pool's scores, reported; the baseline stays the one the gauge pool names. (2) Transfer: the gauge score holds on small streams when the absolute difference between the baseline's logger-pool statistic and its gauge-pool statistic is at most 50 °C-days in both pools; in one pool only is reported as that, and does not hold. (3) With fewer than 10 scored sites the report prints the scores and no verdict.
  - **Printed beside the rule, deciding nothing.** The scores by series; by upstream-area tercile of the scored sites; the gauge pool's statistic at the gauges whose upstream area is inside the logger sites' range; a bootstrap interval over sites on the transfer difference; daily RMSE on the observed days of the seasons that need only their shoulders filled.
- [ ] `scripts/temp_baseline_loggers_rule.R`: the thresholds and `tbl_verdict(logger_scores, gauge_scores, benchmark, n_sites)` as pure functions that call `tb_verdict()` unchanged. `tests/testthat/test-temp_baseline_loggers_rule.R`: each outcome, each threshold on its boundary, the one-pool case, the too-few-sites case; a restored defect (the transfer read on one pool) turns a test red
- [ ] `scripts/temp_baseline_loggers_lib.R`, with tests in `tests/testthat/test-temp_baseline_loggers_lib.R` on made-up data:
  - `tbl_cv_test(x, th, fold, x_new, fold_new, related_new, pool)`: the held-out prediction of sites that never train, by `tb_predict()`; blocked trains on rows with `fold != fold_new[i]`, leak-free on those less `related_new[i, ]`. For a training row passed as a new site it returns `tb_cv()`'s prediction for that row to `all.equal(tolerance = 1e-10)`, in both pools and for every candidate; a site whose fold no training row has trains on every row; inputs that do not line up are refused
  - the logger's fold from `nearest_hydat`; `related_new` between sites and gauges from FWA codes (`wet:::wet_fwa_upstream()`, both directions); the report's writer, so the dry run can read its sections
  - it restates no constant the scope already holds (`stuck_sd`, `min_frac`, `r2`, `seed`, `n_sim`): each is taken from where it is assigned
- [ ] `/code-check` on the diff; the registering commit; then the commit that writes its sha into the header

## Phase 6: The logger frame and its scores (batch 36; under 8 (a), #253's)

**Not built on this branch:** under decision 8 (a) this phase is written into #253's body under `## Plan`, and its boxes stay open here as the record of what was carried.

- [ ] Before building: the batch 36 re-check, run again; read decision 10's answer. Under (a) this phase waits for Phase 2
- [ ] `scripts/temp_baseline_loggers.R`, the body, in the rule's order:
  - the recovery guard of Phase 4 (the recovery report is HEAD's copy, PASS twice, names the code as loaded and the gauge frame);
  - sites from the registries and placement files; water through `wet_temp_daily()` over the gauges' window; air from `cd::cd_extract_daily()` at the registry's coordinates; both cached under `data/temp_baseline/` by a key over the registries, manifests, placement files, `R/wet_logger_daily.R` and cd's version;
  - each placed site's fundamental watershed and FWA codes from its placement segment (one read of fwapg, cached under the same key), its eight traits by the functions taken from `scripts/temp_baseline_traits.R`, its fold, its related gauges;
  - kept and dropped sites with reasons; each kept site's own fit; truth years;
  - predictions by `tbl_cv_test()`, after asserting that every gauge passed through it gets its stored `tb_cv()` prediction to `1e-10`;
  - scores by `tb_score()` and `tb_statistic()`; the verdict by `tbl_verdict()`; the context tables;
  - the report `data/checks/temp_baseline_loggers.txt`, naming the gauge frame, the code, the logger key and each series' version, byte-identical on a rerun
- [ ] A dry run on made-up sites before any real site is scored: a test drives the script's functions on a toy frame and three toy sites and reads the report's sections
- [ ] The real run, twice, byte-identical; commit the report. A site-year left out is counted in it
- [ ] Hold three of the report's numbers to another path: one site's benchmark GSDD error from an open-loop run of the parameters `wet_temp_fill()`'s own fit reports for it, against `wet_temp_gsdd()` of its observed days; one site's leak-free training set listed by hand from the frame; the transfer difference recomputed from the two tracked reports

## Phase 7: What is known about the baseline (batch 36; under 8 (a), split between #276 and #253)

**Not built on this branch:** under decision 8 (a) this phase is written into #276 (gauge half) and #253 (logger half)'s body under `## Plan`, and its boxes stay open here as the record of what was carried.

- [ ] `research/station_temperature_fill.md`, "A station with no record": the gauge figures from the rerun reports, and the logger pool under its own heading (the rule and where it is registered, sites kept and dropped, scores, the transfer outcome, what it does and does not show: the sites are in two basins, and a truth year needs a complete season). The header's Verified line and issues; no section left describing the October run
- [ ] The alignment check: update every `file:line` anchor the edits moved; a `choices` entry with its anchor and a row for each new constant; both logger files and the logger lib in `scope`; the script's `figures` literals taken from the rerun `data/checks/temp_baseline.txt`. Then `Rscript scripts/temperature_bayesian_alignment_check.R` where the books and `pdftotext` are, passing with the quotes checked, and again with `MD=research/temperature_network_model.md`; commit its dated report
- [ ] `research/temperature_network_model.md` and `research/README.md`: any sentence that names the baseline's figures or the logger series, found by grepping for the old values (the frame key, 209, 889, 293.9, 298.0, "32 sites")
- [ ] `CLAUDE.md`: "Water temperature where there is no record" (the pinned caches, the logger script, lib, rule file and report, the order they run in) and the fill section's sentence that #213's scripts still read the October caches
- [ ] `NEWS.md`; #253's and #276's bodies edited to what was built

## Owed at the end (reported, done after merge)

- [x] Under decision 8 (a): write Phases 4 and 7's gauge half into #276's body and Phases 5, 6 and 7's logger half into #253's as `## Plan`, with decisions 4 to 7 above and decisions 9 and 10; `planning/backlog.md` says batch 36 is carried by those two issues, by the split rule in its header
- [x] (not applicable: decision 8 was answered (a)) Under 8 (b): after the merge, mark the baseline half done in #276's body by hand and leave it open for the Skeena comparison
- [x] Tell move 32's session (or its pull request) when the gauge frame's key changes and `scripts/temp_baseline_traits.R` moves, so its frame check and upload guard are rerun on the merged tree (move 32 merged as v0.9.0 before this branch's PR, so the note is in #276's `## Plan`, where the change will happen)
- [x] The segment-temperature article still says small-stream loggers are not in wet; its wording is the owner's, so it is reported, not edited
- [ ] Before the worktree is removed, move `data/logs/269/` and the new caches under `data/temp_baseline/` into the main checkout's `data/`

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **No agent request reaches the catalogue.** The request function refuses under either agent variable (tested); every other path reads the cache; the manifest's rows are `fetch = FALSE`, and a test with the downloader mocked to `stop()` shows a missing file raises `wet_logger_unavailable`. The fetch log holds only the owner's run.
- **The widened reader did not move the Nechako series.** Its manifests, registry and placement are untouched, and its report is byte-identical after `scripts/temp_loggers.R` changes.
- **The Upper Bulkley series loads under the registered logger rules.** `wet_temp_daily(sources = "ubr")` returns days; the report gives drops by rule, the clock's evidence and placement, and is byte-identical on a rerun.
- **The gauge rerun changed inputs, not the recipe.** Traits, segments and folds are identical at every station in both frames, under the rule's text as registered; the recovery says PASS twice on the new frame and code; the scores report names both.
- **The logger path is the gauge path.** `tbl_cv_test()` returns `tb_cv()`'s prediction at every gauge to `1e-10`, in a unit test and on the real frame before any logger is predicted.
- **The rule preceded the scores.** `git log` shows the registering commit before any commit that touches `data/checks/temp_baseline_loggers.txt`, and the rule file is unchanged after it (or carries a dated amendment).
- **The guards fire.** For each new guard (the agent refusal, the clash stop, the off-host redirect, the format refusal, the id collision, the recovery guard through its function, the too-few-sites outcome) the defect is restored once and the test or run goes red; the table is in `findings.md`.
- **The prose matches the reports.** Every figure in the research files is found in a tracked report, and the alignment check passes with its quotes checked.
