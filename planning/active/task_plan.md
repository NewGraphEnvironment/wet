# Task: Retrain the stream temperature models on every station we can use (#428)

**If we do it:** our stream temperature model learns from about 690 stations across BC instead of 209, with far more on small creeks. That gives us the best version we can build of the model that predicts every stream in the province. **If we never do:** everything we predict keeps resting on 209 federal gauges, mostly on rivers, while the records to do better sit unused.

What the issue asks for: the stations we hold, 372 new ones from the Pacific Salmon Foundation (PSF) Stream Temperature Database, and the days PSF's copy adds at our federal gauges; air2stream retrained, and a simpler statistical model trained on the same stations; each site and its neighbours hidden in turn and its growing-season degree days predicted; rivers and small creeks reported apart; the way of choosing written down before any score; both models scored with and without the PSF stations, and one chosen for every stream in BC. Results name PSF, with its citation, and whoever collected each record. No PSF record is published.

## Decided at the gate

Nobody approved a plan in this pane: the phases were drafted on 2027-01-02, reviewed the same day (`review-plan.md`) and parked for the coordinator's plan gate. What follows is mechanism, decided in the plan, each with its reason; the builder corrects any the code disproves and says so in the final report. The counts behind it are in `findings.md`.

- **The tracked baseline is not touched.** Nothing in `tb_code_files`, `tbl_code_files`, `tkg_code_files`, `ts_code_files` or `trait_code_files` is edited. The work is four new scripts that take those functions as they stand. Before any new score, the new code given the 209 gauges alone must return the tracked 293.9 and 298.0 °C-days, or it stops.
- **Days from 2002-01-01 to 2025-12-31.** It is the baseline's window, the published air ends there, and 2026 is the season #401 keeps for a test nobody has seen. A later read of the federal archive adds no day inside it: at the 300 gauges both reads hold, all 540,729 shared days are equal. So the pinned read (2026-12-03) is used.
- **Who can train:** a site on a reach of its own line, at least 95 % of its basin inside BC and on the trait grids, all eight traits, 365 days with air, which an air2stream fit needs, and a sensor that does not read one value: a site whose only complete seasons `truth_split()` drops does not train (08LG048, 4.0 °C on all 586 days). Measured while planning: 269 sites we hold and 345 of PSF's, 614 in all, where the issue counts about 690. The issue counted a complete season as enough, counted 2026, and did not ask for traits. The report lists how many are left out and by which reason.
- **Fourteen gauges we hold have no reach,** because the federal drainage area and the Freshwater Atlas differ by over 10 % or there is none. Several are small creeks, which we lack most. Each is placed on the stream its name gives, as the loggers were, and read by eye against the atlas; one that is a reservoir, a diversion or on no stream of its name stays out with its reason.
- **Our own record first.** PSF's days fill only days we lack at a gauge, only where the two agree on the days both hold (84,214 days in the window at 155 stations). They enter the training fits and training rows only. All four runs are run and scored on the series made from our own days, since 6 filled days fall inside 4 tracked seasons and would move the truth. So the gauges' test stays the tracked 889 seasons and its numbers read beside every earlier one.
- **The test sites are the same for all four runs** (two models, each with and without PSF's stations and days): the 209 gauges, the 28 logger sites, PSF's stations with a complete season (228, 637 seasons), and any newly placed gauge with one.
- **Hidden two ways, as the baseline is:** every site in the same drainage group (the first four characters of its federal number, or of the nearest federal station's for the others); and those plus every site up- or downstream. Both are needed, because every earlier temperature result is stated both ways.
- **Small creeks are stream orders 1 and 2;** rivers are the rest. The order is read at the station table's reach, never the frame's, which is a side channel at three gauges on large rivers. 69 test sites are on small creeks, in 9 drainage groups, and two groups hold 54 of them (27 each). So a small-creek score is mostly two places, and the report says so beside the number.
- **air2stream is the baseline's own:** three settings predicted from the eight traits by least squares. The nearest-stations and population means are printed beside it and decide nothing. No kriging, no seasonal form.
- **The simpler model is one regression on days,** with `mgcv`, and this is all of it. It is not tuned, and it is not fitted to real data before the rule is committed:

  ```r
  mgcv::bam(
    t_mean_c ~ te(a7, doy, k = c(6, 8)) + s(a30, k = 6) +
      s(elev, k = 5) + s(log_area, k = 5) + s(lake_cover, k = 5) + s(glacier, k = 5) +
      s(snowmelt_doy_50, k = 5) + s(swe_max, k = 5) + te(e_km, n_km, k = 4) +
      ti(a7, log_area, k = 4) + ti(a7, lake_cover, k = 4) + ti(a7, glacier, k = 4) +
      s(site, bs = "re") + s(site, a7, bs = "re"),
    data = d, discrete = TRUE, nthreads = 1)   # method is bam()'s default, fREML
  ```

  - `a7` and `a30` are the means of the day's air and the 6 or 29 days before it, `doy` the day of the year. They are made from the full air series, from 2002-01-01, before it is cut to a station's record: 8 PSF test seasons begin under 29 days after their record does.
  - It trains on the days of 1 March to 30 November with `as.integer(date) %% 5 == 0`, predicts every day, and is floored at 0 °C, as air2stream's run is.
  - Each station has its own offset and slope while training, set to nothing when predicting, so thousands of days at one station do not count as thousands of places. The terms to exclude are taken from the fit's own `smooth` list (class `random.effect`), never typed: with `discrete = TRUE` the slope is labelled `s(a7,site)`, and a wrong label keeps some station's slope with no error.
  - It answers part of #330; the stream network is not in it.
- **How the model is chosen,** registered before any score. The score is the one every earlier test used: each site's mean miss in degree days over its seasons, averaged over sites. Steps 1 and 3 count each site once. By group means the mean over drainage groups of the mean over their sites. Differences are not rounded, and exactly 10 counts as 10.
  1. Both models train on all stations, unless PSF's make a model's own miss 10 °C-days worse or more, both ways of hiding. Then that model is taken without them.
  2. Each model on the training set step 1 gave it: air2stream stays unless the simpler model misses by at least 10 °C-days less, both ways of hiding, and both counting each site once and counting each drainage group once. The second count keeps two crowded drainages from deciding for the province.
  3. And the simpler model must not be worse by 10 °C-days or more on rivers or on small creeks, either way of hiding.
  4. So one model always comes out. If the simpler one wins on one kind of stream only, air2stream stays, and the final report says what that gives up, in degree days.
  Ten is the margin the owner set for the baseline, and every temperature test since has used it.
- **The scores are printed with what they rest on:** a 90 % range on each difference from resampling whole drainage groups, and the distance from test sites to the nearest one left in training, as a median and in bins. With PSF's stations the nearest is a median 34 km off at all test sites and 13 km at small creeks.
- **No PSF station is named, placed or quoted in this repository.** The tracked reports hold counts and scores by source, stream order and basin size, no class under 5 sites and no drainage group by name. Collectors come from `organization` in `stations.csv`, never from the free text in `credit`. PSF's files are read from a private directory named by `WET_PSF_DIR`, each held to an md5; tests use made-up stations. The fitted models stay beside the caches and are not published: the issue asks for a choice, not a release.
- **Nothing here waits on another branch.** Our sites' reaches and groups come from the station table already built for #425, copied beside this work's caches and held to its md5; its code is not needed. That download's page has an example model; its scores were not read while planning and are not to be read before the rule is registered, nor the `test_*.parquet` files and README beside that table.
- **What was already seen** is listed in the rule's header: the tracked scores at the gauges and loggers, and the counts in `findings.md`. No model has predicted a PSF station.

## Phase 1: The rule, alone

- [x] Read "Answered at the plan gate" in #428's body, if it is there, and record what it answers
- [x] `git fetch` and merge `origin/main` if it moved
- [x] Copy `station.parquet` and `manifest.json` of #425's built table to `<WET_DATA_ROOT>/temp_retrain/`, held to the md5 in `findings.md`; every script reads the copy, since that build can be made again
- [x] `scripts/temp_retrain_rule.R` and `tests/testthat/test-temp_retrain_rule.R`: the margin, the two ways of hiding, the two ways of counting, the groups, the simpler model's call and days as written above, and a verdict function from scores to a choice and its text. Tests, on made-up scores: each condition failing alone keeps air2stream; exactly 10 counts; a training set 10 worse is dropped for that model alone; a split between rivers and creeks; a missing or repeated score stops
- [x] The header holds the rule in words, the inputs by md5, and what was seen before it. Committed by itself, before any other script of this issue; the scoring script names that commit and refuses another version

## Phase 2: The stations

Run where the pinned reads, the built station table and PSF's files are, with an fwapg that holds the main-flow tree (`WET_PG*`); `WET_DATA_ROOT` names the main checkout's `data/`, `WET_PSF_DIR` PSF's files.

- [x] Tests first, `tests/testthat/test-temp_retrain_lib.R` (skipped where `scripts/` is not shipped), on made-up stations: who can train, one reason at a time and the first that applies; a fill never replaces our own day and never makes a test season; a site's group and connected sites; what each way of hiding leaves out; the simpler model gives one prediction whichever station label it is handed; the 30-day mean at a record's first day
- [x] `scripts/temp_retrain_lib.R` (`trn_*`), which only defines. It takes, and does not copy: `tb_predict()`, `tb_theta()`, `tb_theta_inv()`, `tb_run()`, `tb_score()`, `tb_statistic()`, `tb_frame_read()`, `tb_take()`; `tbl_fold()`, `tbl_related()`, `tbl_distance_km()`, `tbl_segments_sql()`, with `routed_own_line_sql` from `scripts/pcic_routed_lib.R` (the station table has no watershed codes and no stream order), `tbl_same_build()`; `truth_years()`, `gsdd_year()`, `fill_files()`, `fill_load()`, `truth_split()`, `stuck_sd`. `trn_code_files` lists what a score rests on, derived by a test as the other lists are
- [x] `scripts/temp_retrain_inputs.R`: one table of sites and one of days, cached under `<WET_DATA_ROOT>/temp_retrain/`, keyed on the inputs and code
  - the 209: traits, fits, groups and seasons as the frame holds them. Loggers: the stored logger inputs. Other gauges: the built station table, and nine of eighteen placed by name with the parts `scripts/temp_loggers.R` uses (`stream_of()`, `rg_sql_snap`, `rg_snap_pick()`), the drainage area passed as `NA`, or they are refused again
  - PSF: `choice` is `new place`, `placed`, `doubt` empty, `clock_doubt` not TRUE. A clock marked assumed is kept (38 of the 345, 21 of the small-creek test sites). The kept days, no cleaning of our own on top. Traits from the published tree by reach; group from the nearest federal station
  - air for PSF's stations and the newly placed gauges from the same cube and cd version as the gauges' air, at each station's own coordinates. Time ten stations first
  - each station's own air2stream fit, with and without the filled days
- [x] Checks that stop it: the new air is the gauges' build (`tbl_same_build()`); the 209 by 209 part of the connected pairs is the frame's; a gauge's fit without fills is the frame's; no day is both ours and PSF's; every PSF station used is one its files call usable; no site is on a list twice
- [x] Report `data/checks/temp_retrain_inputs.txt`, byte-identical on a rerun, no path, host or PSF station in it: sites by source, by stream order and by basin size; who is left out, by reason; days filled; test sites and seasons by source and stream order; the fourteen gauges, each with where it went or why not; collectors with their station counts
- [x] A fresh reading of the scripts, its findings fixed (the branch gets `/code-check branch`); commit the report before any score

## Phase 3: The scores

- [x] `scripts/temp_retrain.R`, refused unless the rule is as registered and the inputs report is committed and names this code. It fits each distinct set of left-out sites once (about 73 and 106 a training set), on `WET_WORKERS` processes (4), `bam()` on one thread. One fit took 7 processor seconds on 213,000 rows, so about an hour of processor time in all
- [x] Gates before any score is printed:
  - the 209 alone give 293.9 and 298.0 °C-days again
  - leak check, both models, on a sample of test sites with at least two on small creeks: changing the days of the hidden site and of everything hidden with it changes no prediction there, to the last bit; changing one training site's does. The check makes the air2stream fits again from the changed days and never reads the cached ones
  - every test season has a prediction from all four runs
- [x] `WET_TRN_PLANT=leak` leaves one neighbour in and must be stopped by the leak check in each model on its own
- [x] Both models fitted once on all of the training set the rule gives each, saved under `<WET_DATA_ROOT>/temp_retrain/`, their md5s in the report: the retrained models
- [x] Report `data/checks/temp_retrain.txt`, byte-identical on a rerun from cache: the rule's outcome in its own words; the four runs, each way of hiding, counted by site and by drainage group; rivers and small creeks apart; the 209 gauges alone, beside 293.9 and 298.0; the loggers; PSF's stations; the range on each difference; each site's own fit as the floor; daily error; bias; the miss by distance to the nearest training site; small creeks without the two crowded drainages
- [x] The report names PSF and its citation, and the collectors
- [x] A fresh reading before the scores; the branch gets `/code-check branch`

## Phase 4: What it says, and the pull request

- [x] `research/station_temperature_fill.md`, one section: the answer first (which model, how far off on rivers and on small creeks, what PSF's stations changed), then the table, what the small-creek number rests on, and what it does not say. Its row in `research/README.md`. Credit in the section: Porter, M., Bayly, M., Robinne, F.-N., Bryan, K., Belton, K., Peacock, S., Connors, K. and Honka, L. (2027). Pacific Salmon Foundation Stream Temperature Database, Version 1.0. Pacific Salmon Foundation and M.J. Bayly Analytics Ltd. https://streamtemperature.psf-staging.ca, accessed 2027-01-01; and the collectors
- [x] `CLAUDE.md`, above the conventions marker: the scripts, the run order, the two environment variables, what stales a run
- [x] `scripts/discharge_publish_own.R` lists the new scripts; `tests/testthat/test-worker_exports.R` the scoring script; `mgcv` in `Suggests` if a test reaches it
- [ ] `NEWS.md`, one bullet under a development heading, naming PSF; the pull request body carries `Bump: patch` (no function is exported)
- [x] #428's body: the counts as measured, where they differ from the issue's
- [ ] A search of the whole branch diff for PSF station ids, names and coordinates, its patterns kept outside the repository: nothing found
- [ ] Tests, lintr per file against `origin/main`, `pkgdown::check_pkgdown()`, `devtools::check()`; `/code-check branch`
- [ ] `/planning-archive`, `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] The roadmap's line on this result (#214), in wording the owner has seen
- [ ] If the simpler model is chosen, or PSF's stations help, say so on #427, whose map trains on public stations with air2stream

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the rule by made-up scores with known answers, committed before any score; the new code by returning the tracked baseline's numbers from the 209 alone; the hiding by predictions that do not move when the hidden sites' days do, and a planted leak that is caught; the reports by identical reruns; that the baseline's record is untouched, by no file in its code lists being in the branch's diff; that no PSF record is here, by a search of the diff.
