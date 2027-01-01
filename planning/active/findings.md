# Findings — Backlog move 58: The seasonal form's rule, the kriging at the logger sites, and the temperature article revised (#418)

## Read for the plan, 2027-01-01 (tree at 8f31e28b)

### Batch 73, the seasonal form's rule

- `scripts/temp_seasonal_rule.R` is the pattern: constants, `ts_verdict()` and its text, nothing read. Its rule let only the glacier set adopt the form; the new rule takes all stations as one set.
- `scripts/temp_seasonal_lib.R` holds the five-part parameters (`ts_theta()`), the prediction in both pools (`ts_predict()`), the scoring and the code list. The rule commit it names is the old rule's; the scoring move will need a lib of its own to name the new rule's commit.
- The seasonal run's stored scores hold every station's own fits of both forms (`own`), so the swing of every training fit is known without fitting anything: `sqrt(swing_cos^2 + swing_sin^2)`, as `scripts/temp_holdout_sensitivity.R` computes it. 08HA002 and 08MH149 are the two over any limit between 8.8 and 19.0 °C.
- `scripts/temp_holdout_sensitivity.R` leaves the two out by refitting the regression on the kept training rows (`predicted(form, pool, keep)`); its two variants are "out of the seasonal form's training alone" and "out of both forms'".
- The frame's truth years run 2005 to 2025. A 2026 season at a frame station is scored under parameters predicted from the same fits as before, so it is a new season and not a new place; the plan's rule says so and adds the logger sites as the new places.
- The scores by station-year average daily RMSE differently from the scores by station; the research file records that the two disagree in sign outside the glacier group. The rule names the average over stations, as the degree-day statistic is.
- `scripts/discharge_publish_own.R` lists the seasonal form's four files in one group; its test (`tests/testthat/test-publish_own.R`) needs every listed file to exist and none to be reached from the three table scripts.

### Batch 74, the kriging at the logger sites

- `tkg_predict()` fits on the rows `train` marks and predicts at rows of the same SSN object, so a site must be a row of the network. A site never trains, so every fit reads gauge rows alone.
- `tkg_network_read(root, report, code_files)` takes the report and the code files as arguments, so a second network with its own report and build script is read by the same reader. `tkg_network_key()` refuses a recipe whose names are not the seven it knows.
- The first build's steps (the SSNbler calls, the checks) are top-level code in `scripts/temp_kriging_network.R`, not functions of the lib, so a second build repeats them in its own script. Move 59 builds a third network from the same lib; it had no branch on origin when this was read.
- The first network: 49,076 segments, 44 outlets, 209 stations, SSNbler at the fork's pin, distances within 2e-12 of the walk by hand. The tail-down exponential reads total stream distance only (`tkg_cov_td()`), so the additive function values do not enter a fit.
- The logger pool's stored scores hold the frame of sites (traits, fold, related gauges, series, truth) and each run's predicted parameters, so the kriging can be scored from them with no province run. None of the 28 scored sites shares a segment with another or with a gauge (read from the stored scores and the first network's station table).
- The logger pool's related gauges are by watershed codes and include a gauge on the site's own watershed; flow connection on the network is by the main-flow tree. The two can differ at a site, which the second network's report counts.
- `tkg_recovery_first()` holds the recovery report to the frame, the kriging's code, the first network's key and the rule. The new script calls it with those four as they stand and holds the second network to the first separately.
- `scripts/temp_kriging.R` checks that the kriging with no network part gives the stored regression (1e-8 of the spread) and that the regression scored again gives the stored degree days (1e-10); the new script makes the same two checks against the logger pool's stored runs.
- `tkg_weights()` gives a fit's weights from its covariance and any distance matrix, and the recovery already holds them to SSN2's prediction within 1e-6 of the spread. It is an independent check of a site's prediction.
- `tests/testthat/test-worker_exports.R` counts each script's worker calls by name; a new script with workers is added to its table.
- The temperature alignment check's scope names the baseline's and the logger pool's files only. This branch edits none of them, so it is not run again.

### Batch 75, the article

- The page says the third prediction "goes through the same test" and that where the network lands "is what the test measures"; the process model's temperatures "can be compared". Those are the sentences that change.
- The bundle's `baseline` element is read from `data/checks/temp_baseline.txt` by one pattern per row. `names(v)` is held by `tests/testthat/test-vignette_data.R`.
- The bundle script runs the article's recipe from the committed page, reads the archive and the air cube through caches under `data/temperature_vignette/`, and snaps the pool's stations on the database. It keeps the committed file when only dates and versions move.
- The committed bundle was built 2026-12-15 on HYDAT 2026-07-17. The snap changed since (a snap off its watershed's own line goes to the river); the one 08E gauge that moved, 08EE002, is not one of the bundle's eleven stations, so `stations` should come out identical. The plan checks it.
- The installed `wet` is 0.15.1 and the tree is later, and an article build reads the installed package's bundle, so the branch is installed into a scratch library before the build.
- Every box of the chain that is an input is already `in_place`.

### Probed for the Plan review, 2027-01-01

- The article's body is 1,338 words by its own counting rule, against a cap of 1,350.
- All 28 scored logger sites' segments are rows of the main-flow tree's area table (one read-only count).
- Over all 209 stations, with the two largest swings out of the seasonal form's training, the seen gain is 6.8 blocked and 7.4 leak-free (the sensitivity report's two sets weighted by their stations); the daily error over stations is higher for the seasonal form by about 0.003 to 0.004 degC.
- The kriging's leak-free score, 296.9, is 6.9 from its blocked score rounded to 5, so the page's rounding guard cannot carry it as a second level.
- The logger pool's stored parameters hold 42 predicted sites, of which 28 are scored.
- `scripts/discharge_publish_own.R` names none of the kriging's six scripts on main; its test warns on an unlisted file and does not fail.
- Nothing in the repository links to the page's "How will it be tested?" anchor.

## Errors that cost a retry

(none yet)

## Issue context

**If we do it:** we know whether the stream network's small gain holds outside the gauges, the seasonal form can be tested fairly on 2026, and the article says what was found. **If we never do:** the gain is known at the gauges only, a 2026 score could be seen before its rule is written, and the page shows a test still to run.

Order: `planning/backlog.md`, move 58. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 58, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 73: The seasonal form's rule, registered before the 2026 air

**Why here:** dated: cd's 2026 air is due near the end of February 2027, and the rule must come first; built first in the move, since it waits on nothing in it

#401 asks whether air2stream's seasonal form should replace the three-parameter form at reaches with no record, on data that has not
already pointed at the answer. That data is the 2026 season at the gauges, whose water is in the archive at 154 of the 209 stations
(read 2026-12-29), and the logger sites. The air comes with cd's daily cube for 2026, due near the end of February 2027.

This batch writes the rule and its test, and registers them in a commit of their own before that air is published. It scores nothing:
no 2026 season, and no logger site under the seasonal form. The rule takes all stations as one
set, and says how the two sources are read together, so that the logger
sites, which could be scored today, cannot settle the margin. `scripts/temp_seasonal_lib.R` is reused and not edited. Two stations
train the seasonal form with swings of 29.5 and 19.0 °C where the next is 8.8, and leaving them out takes the gain under the margin, so
the rule has to say what is done with such a fit.

Scoring the seasonal form at the logger sites is an amendment to their own rule, `scripts/temp_baseline_loggers_rule.R`. It is written
with the scoring, so that file is not edited here. This batch is built first in its move, and its questions are asked first: it waits on nothing.

#401 stays open when this batch lands, and the next pass places the scoring. Filed by move 45, so it joins a move other than that one.
Members: #401.

**Touches:** a new `scripts/temp_seasonal_reach_rule.R`, a new `tests/testthat/test-temp_seasonal_reach_rule.R`, `scripts/discharge_publish_own.R`, `research/station_temperature_fill.md`, `CLAUDE.md`

Gate (the owner's):

- How large a gain, in °C-days of a season, is worth changing the form at every reach? The earlier test used 10.
- What is done with a station whose own fit is extreme: left out of the training by a stated limit, held to that limit, or kept?
- If the season's total improves and the daily temperatures do not, does the reach model change form?

Once a 2026 score has been seen, none of these can be changed without weakening the test.

| issue | title |
|---|---|
| #401 | The seasonal form at every reach: test it on seasons and sites not yet scored |

## Batch 74: The kriging at the logger sites

**Why here:** it needs a second network with the sites on it, and a rule before any score

#411 reads the kriging where the baseline was read a second time: the 28 small-stream logger sites that never train. At the gauges the network
took 4.1 °C-days off the regression's miss in blocked cross-validation and 1.1 leak-free, and a 90 % interval on each includes zero.

What the run meets, read for this pass.

- **The network has to hold the sites.** `tkg_predict()` predicts at rows of the network's own station table, and the built network
  holds the 209 gauges alone. Its key covers `scripts/temp_kriging_network.R` and `scripts/temp_kriging_network_lib.R`, so
  editing either stales the gauge scores and the recovery. So a new script builds a second network from the same library and leaves both files alone.
- **The recovery names the first network,** and the scoring guard refuses another. The recovery took about 11 hours on six processes. The
  plan shows that the gauges' stream distances in the second network are identical to the first's, and says in its rule
  that the recovery then stands, or it runs the recovery again.
- **The network takes one station a segment.** No two of the 28 scored sites share one. Of the other placed sites, two sit on a gauge's segment and
  one on a scored site's, so the network holds the scored sites and not every placed one.
- **The rule comes first,** committed before any site is predicted. A rule file of its own is the cheaper way: an amendment to
  `scripts/temp_baseline_loggers_rule.R` means the logger report and the alignment check are run again, and the report's script stops
  unless the one complete province run it finds is the one the baseline's frame names.
- **What it cannot say** is what a close neighbour is worth: at 17 of the 28 the nearest training gauge is neither up- nor downstream, nor on
  the site's watershed.

Split from move 23, so it joins a move other than that one. Members: #411.

**Touches:** a new `scripts/temp_kriging_loggers.R`, a new `scripts/temp_kriging_loggers_lib.R`, a new `scripts/temp_kriging_loggers_rule.R`, a new `tests/testthat/test-temp_kriging_loggers_rule.R`, a new `tests/testthat/test-temp_kriging_loggers_lib.R`, a new `data/checks/temp_kriging_loggers.txt`, `tests/testthat/test-worker_exports.R`, `scripts/discharge_publish_own.R`, `research/station_temperature_fill.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`; only if the rule is an amendment, `scripts/temp_baseline_loggers_rule.R`, `scripts/temp_baseline_loggers.R`, `tests/testthat/test-temp_baseline_loggers_rule.R`, `data/checks/temp_baseline_loggers.txt`, `research/temperature_bayesian_alignment.md` and a new dated report of the alignment check

Gate (the owner's):

- Is a second test added, one that hides a station and keeps its neighbours? A yes tells us whether a new station helps the reaches near it,
  which nothing measured so far says. It adds a second test and delays the article. A no leaves that question open, and it can be asked again later.

| issue | title |
|---|---|
| #411 | Kriging on the stream network at the logger sites |

## Batch 75: The temperature article revised with what the network adds

**Why here:** last in the move, so the page is revised once, with batch 74's answer

#413: `vignettes/articles/segment-temperature.Rmd` shows kriging on the network as a test still to come, and it has been run. The page then says
what the network added, in the reader's words, with the numbers read from `data/checks/temp_kriging.txt` into the bundle as the
baseline's are, and batch 74's answer where it has one. It also says that PCIC's modelled water temperature has now been compared with
the stations (`data/checks/channel_temp_compare.txt`).

- **The chain has little left to move.** In `inst/vignette-data/temperature_chain_nodes.csv` every input is `in_place` already; what is not
  is PCIC's model, drawn as a comparison, and the network model with the degree days it gives. So the change is in the text, the
  holdout figure's caption and the last section.
- **The bundle's script refuses a changed recipe or year,** and keeps the committed file when nothing but dates moves. Adding the kriging's scores is a
  new element beside `baseline`. Every other element stays identical only under `WET_HYDAT_RELEASE=20260717`, the release the page's
  numbers stand on, since move 53 moves the default and the map's script holds the bundle to its release.
- **The page's own rules hold:** it is about the method, assigns no piece to anyone, compares models with station records and never
  one with another, and leaves the method and the time step open. The word cap is 1,350.

Split from move 23, so it joins a move other than that one. Members: #413.

**Touches:** `vignettes/articles/segment-temperature.Rmd`, `vignettes/articles/segment-temperature.bib`, `data-raw/temperature_vignette_data.R`, `inst/vignette-data/temperature_values.rds`, `inst/vignette-data/temperature_chain_nodes.csv`, `tests/testthat/test-vignette_data.R`, `CLAUDE.md`

Gate: none.

| issue | title |
|---|---|
| #413 | The segment-temperature article revised with what the stream network adds |

