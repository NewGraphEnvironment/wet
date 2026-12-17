# Task: Backlog move 38: The temperature baseline on the logger pool (#295)

**If we do it:** the whole-station temperature baseline is scored on the small-stream logger sites as a second pool beside the gauges, the kind of stream most reaches with no station are. **If we never do:** the baseline is known only on year-round gauges, mostly on rivers.

(The issue's words. #253's finding of 2026-12-15 shows the logger sites are mostly mid-sized streams outside the gauge network, not small streams; this plan says what the pool tests by placement, and Phase 3 rewords the issue bodies, NEWS and the research text to match.)

Order: `planning/backlog.md`, move 38 (batch 45, one member: #253, "Score the whole-station temperature baseline on the small-stream logger pool"). One pull request, naming move 38. Its phases are #253's `## Plan` (Phases 5, 6 and 7, the logger half, written at move 31's plan gate on 2026-12-04), read here against the code at origin/main 20703008 (v0.13.2, after move 37 merged), renumbered 1 to 3, and revised by this plan's review (`planning/active/review-plan.md`).

## Decided at the gate

Carried from move 31's plan gate (2026-12-04, the owner's decisions there, numbered as in #253's body):

- **4.** The gauge baseline's own fit stays as its rule registers it: `wet:::wet_fill_prepare()`, no screen, at gauges and logger sites alike.
- **5.** The logger pool gets its own script, lib, rule file and report (`scripts/temp_baseline_loggers.R`, `scripts/temp_baseline_loggers_lib.R`, `scripts/temp_baseline_loggers_rule.R`, `data/checks/temp_baseline_loggers.txt`); the gauge rule file stays as registered.
- **6.** No logger phase edits a file `tb_code_files` names. What both frames compute is taken from `scripts/temp_baseline_traits.R` with `tb_take()`. A logger phase that finds it needs a `tb_code_files` edit stops and writes it under `## Open decisions`. Two comments go stale under this and stay so (no builder "fixes" them): the user list in `scripts/temp_baseline_lib.R`'s header and the who-takes-what list in `scripts/temp_fill_validate.R` (lines 92–94).
- **7.** Upstream means the cut lacks are cut from the full province run by the recipe in `planning/archive/2026-11-issue-213-temp-baseline-whole-station/progress.md` (Phase 2); where the build cannot reach that run it reports the list and stops that phase.
- **9.** The logger pool's thresholds as drafted (Phase 1 below).
- **10.** The pool is both series, scored once.
- **Which sites enter** is the gate's rule text: every placed site, less those beside a kept gauge. So Buck Creek above and below Bessemer Creek, two sites on one segment (17107483) with the same traits and predictions, both enter; the report lists them.

Decided in this plan (mechanism, each with its reason):

- **The 0.5 km test is measured, inclusive, not read from the registry.** Distance in BC Albers from the registry's coordinates to each gauge the frame keeps, `<= 0.5` km, boundary tested; not the registry's rounded `eccc_km`, which names the nearest station of the whole ECCC archive. Measured: the two Upper Bulkley sites at 08EE003 (0.02 km) and 08EE013 (0.42 km) drop by it, the frame keeping both gauges. Nadina Lake (0.498 km from 08JB007, which the frame keeps) and Skins Lake Spillway (beside 08JA023, which the frame drops as not snapped) are unplaced and drop as that.
- **The rule's text lives in the rule file's header**, with its functions, and the logger script refuses a rule file other than its registering commit's blob, as `scripts/departure_donors.R` and `scripts/station_hydat_join.R` hold theirs; the script's own header points to it. So Phase 2's edits to the script cannot move the rule.
- **The logger pool's code md5 is its own**: `tbl_code_files` is every script the logger script sources or takes and every `R/` file the objects it reaches live in, less those in `tb_code_files`; derived by tests reusing `tests/testthat/test-temp_baseline_lib.R`'s two walks (scripts, `:488`; R objects, `:440`), with a planted take turning it red; hashed before and after loading, as `tb_code_load()` and `tb_code_same()` do. The report names both md5s. `tb_code_files` is not touched.
- **FWA codes are the fundamental watershed's**: `wscode_ltree` and `localcode_ltree` of the `fwa_streams_watersheds_lut` polygon, as `wet_station_snap()` gives the gauges', read with the segment's `stream_order` and `edge_type` in one query.
- **Stream order is printed in two bins**, 1–4 and 5 and over (2 sites were on order 1 or 2 when this was decided, too few for a bin of their own; none is since the two placements were settled).
- **Sites whose fold holds no gauge train on every gauge** in the blocked pool (the three Nechako sites whose `nearest_hydat` is in 08KE); the report counts them. A site's fold comes from its nearest HYDAT station, which may lie in another sub-sub-drainage than its catchment; that limit goes into the research text.
- **The run** is where the validation's pinned caches and the gauge frame are, from a worktree with `data/temp_baseline`, `data/temp_fill`, `data/wb`, `data/wb_small_basin` linked to the main checkout's (as #213 ran); the cut of upstream means is made where the full province run is.

Answered by the owner at the plan gate, 2026-12-17 (#295's body):

- **1. The transfer outcome's wording:** option a. The registered rule says the gauge score "holds at sites outside the gauge network", with the scores by stream order printed beside it, not "on small streams" as the gate drafted it.

Answered by the owner during the build, 2026-12-17:

- **2. Two Nechako sites on the wrong stream** (found by review round 3): option a, correct both rows before the rule is registered. NHG_01FW006 moves from a 0.25 km² trickle to the 128 km² stream 24 m from its coordinates, leg "checked" in `scripts/temp_loggers.R`, the Nechako series report rerun, its watershed added to the cut of upstream means. **NHG_01FW014 is left unplaced instead** (review round 4): the question told the owner it had the same error, which was wrong. Its nearest sizeable stream is an unnamed tributary of the lake (51 km², 329 m); the Nadina River above the lake, named on the atlas, is 799 m away; the point settles neither, and the site is too short to be scored under any placement. After both, 44 sites are placed: 36 on stream order 5 to 8, 8 on order 3 or 4 and none on order 1 or 2; every one was listed against its stream before the rule was registered.

Corrected at the build:

- **The registering commit's sha goes into the script only.** The script holds the rule file to that commit's blob, so the rule file cannot also carry the sha, as Phase 1 first said; `scripts/departure_donors.R` and `scripts/station_hydat_join.R` hold theirs the same way.
- **Only two watersheds were cut:** the 280-watershed cut move 37 made covered the logger sites as first placed; two more, at the streams near the two corrected sites, were added from the same full province run (282; one of them unused; the 280 rows unchanged).
- **The rule fixes its own inputs** (the series versions, the gauge frame, the window, the air and the versions of cd and gsdd), which the script holds (review rounds 1 and 2).

## Phase 1: The logger pool's rule, registered before any logger score

A commit of its own: the rule file (header and functions) and the script's stub, with no script able to score. Its sha is written into the script in the next commit.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/wet 295 295-backlog-move-38-the-temperature-baseline --batch 45` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] `scripts/temp_baseline_loggers_rule.R`: the header that registers the rule, the thresholds and the verdict. The rule:
  - **Sites.** Every site of every series in `wet_logger_versions` that its placement file places (the placement's `registry_md5` equal to the current registry's), on the placement's `linear_feature_id`, less a site within 0.5 km inclusive (BC Albers, from the registry's coordinates) of a station the gauge frame keeps (that place is already scored as the gauge); kept as a gauge is: its segment has a fundamental watershed (`fwa_streams_watersheds_lut`) on the segment's own line, at least 95 % of the basin inside BC and on the trait grids, every trait present, enough record for `wet:::wet_fill_prepare()` to fit it (365 kept days with air; a site dropped for a gap in its air is reported under that reason), and at least one truth year. A logger has no drainage area to hold its placement to; the leg that placed it is reported. Every other site is listed with its reason.
  - **Truth.** The gauge frame's truth-year filter on the site's kept days (`truth_years()` of `scripts/temp_fill_validate.R`: 1 March to 30 November observed, no gap longer than 2 days; then the season-sd test at `stuck_sd`, `truth_split()` of `scripts/temp_baseline_traits.R`).
  - **Held out.** A logger site never trains. Each candidate (`mean`, `regression`, `donor`) is fitted on the gauge frame's stations and predicts the site in two pools: blocked, without the gauges of the WSC sub-sub-drainage of the site's `nearest_hydat` (its first four characters; with no gauge there, every gauge trains); leak-free, without those and without the gauges upstream or downstream of it by FWA codes. The report counts the sites whose nearest gauge is not upstream or downstream of them.
  - **Run, benchmark, scores, statistic.** As the gauge rule: open-loop air2stream on the site's own daily air over the calendar `wet:::wet_fill_prepare()` gives it; the benchmark is the site's own parameters from that preparation; the statistic is the mean over sites of the site's mean absolute GSDD error over its truth years, on the site-years in which the observed year and every run have a GSDD. A scored site is one with at least one such site-year.
  - **Outcomes.** (1) The gauge rule's verdict (`tb_verdict()`, 10 and 50 °C-days) read on the logger pool's scores and the logger benchmark, reported; the baseline stays the one the gauge pool names. (2) Transfer: the gauge score holds at sites outside the gauge network when the absolute difference, unrounded, between the gauge baseline's logger-pool statistic and its gauge-pool statistic is at most 50 °C-days in both pools (exactly 50 holds); in one pool only is reported as that, and does not hold. (3) With fewer than 10 scored sites the report prints the scores and no verdict.
  - **Printed beside the rule, deciding nothing.** The scores by series; by stream order (1–4, 5 and over) and by upstream-area tercile of the scored sites; the gauge pool's statistic at the gauges whose upstream area is inside the scored sites' range; a bootstrap interval on the transfer difference, resampling scored logger sites with the gauge statistic held fixed (`tbl_boot_n`, `tbl_boot_seed`); daily RMSE on the observed days of the shoulders-only seasons (not a truth year, and every missing 1 March to 30 November day in 1 March to 15 May or 1 October to 30 November).
  - Constants: `tbl_near_km`, `tbl_transfer`, `tbl_min_sites`, `tbl_boot_n`, `tbl_boot_seed` (names used nowhere else in the alignment check's scope). `tbl_verdict(logger_scores, logger_benchmark, gauge_scores, gauge_benchmark, n_sites)`, pure, calling `tb_verdict()` unchanged for both pools' verdicts.
- [x] `tests/testthat/test-temp_baseline_loggers_rule.R`: each outcome, each threshold on its boundary (50 holds, 10 sites gives a verdict, 9 none), the one-pool case, a gauge baseline other than the logger pool's own; a restored defect (the transfer read on one pool) turns a test red
- [x] `scripts/temp_baseline_loggers.R`: a header pointing to the rule file, and a body (under `if (sys.nframe() == 0L)`) that stops with "not built" until Phase 2
- [x] `scripts/temp_baseline_loggers_lib.R`, with tests in `tests/testthat/test-temp_baseline_loggers_lib.R` on made-up data:
  - `tbl_cv_test(x, th, fold, x_new, fold_new, related_new, pool)`: the held-out prediction of sites that never train, by `tb_predict()`; blocked trains on rows with `fold != fold_new[i]`, leak-free on those less `related_new[i, ]`. For a training row passed as a new site it returns `tb_cv()`'s mean, sd and df for that row to `all.equal(tolerance = 1e-10)`, in both pools and for every candidate; a site whose fold no training row has trains on every row; inputs that do not line up are refused
  - the logger's fold from `nearest_hydat`; `related_new` between sites and gauges from FWA codes (`wet:::wet_fwa_upstream()`, both directions); the near-gauge test at its boundary; the shoulders-only season test; the report's writer, so the dry run can read its sections
  - it restates no constant the scope already holds: `stuck_sd` and `min_frac` taken by `tb_take()` from `scripts/temp_baseline_traits.R`; every `wet:::wet_fill_prepare()` call passes `365, 0.1^2` literally by position, as the alignment check requires of a scope script
- [x] Correct the two Nechako placements before the rule is registered (decision 2): `scripts/temp_loggers.R`, the placement file, `data/checks/temp_loggers_nhg_15053907.txt`, `research/station_water_temperature.md`
- [x] `/code-check` on the diff; the registering commit; then the commit that writes its sha into the script

## Phase 2: The logger frame and its scores

- [x] Before building: the member re-check, as in Phase 1
- [x] `scripts/temp_baseline_loggers.R`, the body, in the rule's order:
  - the rule file held to its registering commit; `tbl_code_files` hashed before and after loading; the gauge pool's recovery guard (`tb_recovery_first()`: the recovery report is HEAD's copy, PASS twice, names the code as loaded and the gauge frame `df0de9be8a`); the gauge scores from `data/temp_baseline/scores_<frame>.rds`, refused unless their `frame` and `code` are the run's, `data/checks/temp_baseline.txt` is HEAD's copy (`tb_committed()`) and their statistics are its, and `tb_verdict()` on them names the stored baseline;
  - sites from the registries and placement files; water through `wet_temp_daily()` over the gauges' window (2002–2025), warnings as errors, every placed site returning rows, no NA `t_mean_c`; air from `cd::cd_extract_daily()` at the registry's coordinates, `tmean`, under the cd version the tracked gauge report's inputs line names (0.6.13); both cached under `data/temp_baseline/loggers/` by a key over the registries, manifests, placement files, `R/wet_logger_daily.R`, `R/wet_temp_daily.R` and cd's version;
  - each placed site's fundamental watershed, its FWA codes, `stream_order` and `edge_type` from its placement segment (one read of fwapg, cached under the same key); its eight traits by `upstream_read()` and `cover()` taken from `scripts/temp_baseline_traits.R` (upstream means from the province run the gauge frame names, `768876badf`, asserted; `upstream_read()` given `data/temp_baseline/loggers/` so its `watersheds_needed.txt` does not overwrite the gauge list), the glacier and lake caches the frame's provenance names; its fold; its related gauges;
  - identity checks on the trait path: the two Upper Bulkley sites on 08EE013's and 08EE003's own segments, run through the logger path before the distance drop, give those gauges' codes, traits and related rows in the frame exactly; `related` rebuilt for the gauges by the logger's both-directions builder equals `fr$related`;
  - kept and dropped sites with reasons; each kept site's own fit; truth years; shoulders-only seasons;
  - predictions by `tbl_cv_test()` on θ from `fr$fit`, after asserting that every gauge passed through it gets the stored `tb_cv()` mean, sd and df to `1e-10`;
  - scores by `tb_score()` and `tb_statistic()`; the verdict by `tbl_verdict()`; the context tables;
  - the report `data/checks/temp_baseline_loggers.txt`, naming the gauge frame, both code md5s, the logger key and each series' version, byte-identical on a rerun
- [x] `tbl_code_files` in the logger lib and the tests that derive it (scripts and R objects; a planted take turns them red), now that the script body exists
- [x] A dry run on made-up sites before any real site is scored: a test drives the script's functions on a toy frame and three toy sites and reads the report's sections
- [x] The upstream means: the first real pass stops and lists the logger sites' watersheds where that machine's bundle lacks them; cut them from the full province run (decision 7), as move 37 cut its 280; the next pass writes the frame
- [x] The real run, twice, byte-identical; commit the report. A site-year left out is counted in it
- [x] Hold three of the report's numbers to another path: one site's benchmark GSDD error from an open-loop run of the parameters `wet_temp_fill(screen = FALSE)`'s own fit reports for it, against `wet_temp_gsdd()` of its observed days; one site's leak-free training set listed by hand from the frame; the transfer difference recomputed from the two tracked reports

## Phase 3: Research, the alignment check and the pointers

- [x] Before building: the member re-check, as in Phase 1
- [x] `research/station_temperature_fill.md`, "A station with no record": the logger pool under its own heading (the rule and where it is registered, sites kept and dropped, scores, the transfer outcome, what it does and does not show: the sites are in two basins, mostly mid-sized streams outside the gauge network by stream order, a truth year needs a complete season, and a site's fold comes from its nearest HYDAT station). New text repeats none of the alignment check's figure literals drawn from this file. The header's Verified line and issues
- [x] The alignment check: a `registry`, `registry_values` and `choices` entry (anchor the whole of one line) for each top-level numeric constant in the three new files (the thresholds, the bootstrap's size and seed, any window year); a `choices` entry and a row in `research/temperature_bayesian_alignment.md` for each new modelling choice (the fold from `nearest_hydat`, the both-directions related test, the near-gauge test, the transfer statistic); the logger rule, lib and script in `scope`; a figure with a unit stated in both research files, or in the network-model file without its unit. Then `Rscript scripts/temperature_bayesian_alignment_check.R` where the books and `pdftotext` are, passing with the quotes checked, and again with `MD=research/temperature_network_model.md`; commit its dated report
- [x] `research/temperature_network_model.md` ("What the holdout cannot say" and the stations row) and `research/README.md`: the logger pool's result where they name the logger series or say skill off the gauge network is untested
- [x] `CLAUDE.md`: "Water temperature where there is no record" (the logger rule file, lib, script and report, where they run and in what order) and the alignment check's scope sentence (the logger files)
- [x] `NEWS.md`; #253's and #295's bodies edited to what was built, each saying "sites outside the gauge network, mostly mid-sized streams" where they say small streams

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the rule's tests on every outcome and boundary, with a restored defect turning one red; `tbl_cv_test()` reproducing `tb_cv()`'s mean, sd and df for training rows to 1e-10 in both pools and every candidate, in a test and again in the real run against the stored gauge predictions; the trait path reproducing two gauges' frame rows exactly and the frame's related matrix; `tbl_code_files` derived by test with a planted take caught; the dry run reading the report's sections; the real run twice, byte-identical; three of the report's numbers held to another path; the alignment check passing with quotes checked on both files.
