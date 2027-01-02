# Task: A first estimate of growing-season degree days for every reach in the Skeena (#427)

**If we do it:** every stream reach in the Skeena gets a first estimate of its growing-season degree days, with the error stated, so any species' requirement can be laid over it afterwards. **If we never do:** the method stays tested at stations only, and nobody can look at a reach between them.

The pieces for a prediction at any reach are built: catchment traits, daily air temperature, and degree days from a daily series. They have been run together at stations to score the method, never over a whole region. #214 is the roadmap to every reach in BC.

What the issue asks for: train on every public station we can use; predict air2stream's three settings at each reach from its catchment traits, run it on that reach's air, and sum the season's degree days; keep the degree days and their error, no classes and no species; one example figure with the cutthroat lines of 800 and 900 degree days; a check at the Skeena's own stations, each hidden in turn; and the time and disk the run took.

## Decided at the gate

Nobody approved a plan in this pane: the phases were drafted on 2027-01-01, reviewed the same day (`review-plan.md`; each phase says what the review changed) and parked for the coordinator's plan gate. What follows is mechanism, decided in the plan, each with its reason; the builder corrects any the code disproves and says so in the final report. The measurements behind it are in `findings.md`.

- **The method is the baseline's, unchanged:** the least-squares regression of air2stream's three settings on the eight traits (`tb_predict("regression", ...)`), the candidate the baseline's rule chose. No kriging (it gains 1 to 4 °C-days of about 295) and no seasonal form (not taken). Nothing in `tb_code_files`, `tbl_code_files`, `tkg_code_files`, `trait_code_files` or `air_code_files` is edited.
- **A Skeena reach is a Freshwater Atlas segment whose watershed code starts 400:** 272,621, in 15 watershed groups, three of which hold one reach each. Coastal streams of those groups that do not drain to the Skeena are not in it.
- **Which reaches cannot be predicted, first reason that applies:** it is a line drawn through a lake or reservoir, not a stream (about 26,000); it has no watershed polygon; its polygon is another line's, so the traits are not its own (side channels mostly); under 95 % of its basin is inside BC or on the trait grids. Each reach has one status, and the counts add up to 272,621.
- **Who trains:** the 209 scored gauges exactly as the frame holds them, traits and fits included (three of them sit off their polygon's own line). One rule, in place of a count, decides the gauges and loggers added to them. A station with at least 365 observed days with air (what `wet_temp_fill()` needs), on a reach of its own line, with at least 95 % of its basin inside BC and on the grids, whose sensor does not read one value (a standard deviation under 0.1 °C in any calendar year with 30 or more observed days from March to November), and not beside a gauge already in (0.5 km, the logger rule's distance). That adds up to 16 gauges and up to 42 logger sites: about 267 in all, where the issue says about 256. The issue counted the 28 loggers with a complete season; a fit needs only the days. The report lists every station left out and why.
- **All of them train, unless that is worse.** Fixed before any score: if the larger set misses the 209 gauges' degree days by 10 °C-days or more above what the 209 alone do, in both pools, the map trains on the 209, and the final report tells the owner. Ten is the baseline rule's own margin. Both are printed either way, and the baseline's tracked scores do not change.
- **Basin size is used as it is, and the two shares are held.** Most reaches drain less than any scored station, so the regression runs past its data there. Left alone, size makes the smallest streams cooler (by about 250 degree days at under 0.1 km² and 160 at 0.1 to 1 km²) than treating them as the smallest gauged stream, which is the direction the small gauges ask for: the nine under 20 km² are already predicted 160 too warm. This is decision 2. Lake and glacier cover are held at the largest among the sites that train (1,666 reaches), because a small basin that is mostly lake otherwise reads up to 4,700 degree days, more than any season on record at a station. Each reach says which of its traits are past the stations' range (`beyond`).
- **The error is worked out for each reach, and tested at hidden stations.** Fixed here so the builder invents none of it:
  - 200 standard normal triples and 200 chi-squares, drawn once from one seed, serve every reach and station, so the worker count changes nothing. A draw of the settings is the prediction plus its `sd` times a t-distributed triple with the fit's `df`, correlated as the residuals of that same fit are (`tb_predict()` returns no correlation, so it is worked out from the same training rows).
  - Each draw is run and summed, and then gets the signed own-fit error of a whole station drawn at random from the 209: one of its seasons' errors for a single year, its mean error for the ten-year average. At a hidden station the draw leaves out its test group, so its own record never enters.
  - The range is the 5th to 95th percentile, no lower than 0. The typical miss is the mean distance of the draws from the estimate. An estimate outside its own percentiles widens the range to itself and is counted.
  - In a probe the range held 91 % of the hidden gauges' seasons, both ways of hiding, each gauge counting the same. So none is adjusted, unless the check finds under 85 % or over 95 % in either way of hiding. Then one factor, fixed now, multiplies both distances from the estimate and the typical miss: the one that brings the worse of the two ways to 90 %. Seasons and averages are judged apart, averages on the 79 gauges with 5 seasons or more.
  - It is tested on basins of 5.35 km² and up only. Below that, nothing tests it, and every place that gives the error says so.
- **Degree days by a compiled copy of gsdd's rule.** Calling `gsdd` once a reach and year takes hours for the Skeena; the compiled sum takes seconds and agreed with it to 5e-13 on 60 reach-years. A test holds the two together on made-up seasons, and the run on a seeded sample.
- **A place is a row in a table.** `scripts/temp_reach_regions.csv` holds the region's name and watershed code, so another region is a row and not a rewrite. A region's stations are those whose reach has its code, never those of a station prefix: 08EG016, the Kloiya River, is numbered with the Skeena's gauges and flows to the sea by itself, so the Skeena has 16 scored gauges and not 17.
- **`beyond` is an addition to the issue's "degree days and their error, and nothing else":** one column saying which traits are past the stations' range, without which a reader cannot tell a tested reach from a guessed one.
- **What was already seen.** The stored scores of the 209, by basin size and at the Skeena's gauges, and the range's probe were read while planning. The script's header lists them, as the logger rule does.
- **It does not wait for the temperature download (#425).** The stations' days and air come from the pinned reads the baseline was scored on and the logger inputs already stored. If #425 has merged by then, its station table gives the extra gauges' reaches; if not, `wet_station_snap()` does, with 08NM240 placed on its own creek by hand, since matching by area puts it on the neighbour.

## Open decisions

1. **Which years should the map show?** Averaging a station's years hardly shrinks the miss when it is hidden (from about 294 to 280 degree days), because the method is wrong about a place the same way every year.
   - (a) Recommended: the average of the last ten years, 2016 to 2025, on the map, with each year's own number kept in the table. You can look at a hot year or a cool one later without another run.
   - (b) the average only. The table is a tenth the size; a single year needs a new run.
   If not answered: the average on the map and each year in the table, as (a).
2. **How should the map treat the smallest streams, where we have no thermometers?** About 79 of every 100 Skeena reaches we could predict drain less than 5 km², smaller than any stream the method has been tested on. The stations say smaller streams run cooler.
   - (a) Recommended: show them, and let them keep getting cooler as they get smaller. They are drawn paler and marked as past what the stations can test, and their error could not be tested either. They can be hidden later from the same files.
   - (b) show them, but treat each one as if it were our smallest gauged stream. They come out about 160 to 250 degree days warmer than under (a), which is more than the gap between the two trout lines. Changing later takes a new run of minutes.
   - (c) leave them blank. The map shows about 49,000 larger reaches and counts the rest as not predicted. They can be added later by a new run.
   If not answered: they are shown, cooler with size, and marked, as (a).
3. **Do you see the map before anyone else can?** This repository is public, so anything sent to it can be seen even before it is merged, and a first version stays in its history.
   - (a) Recommended: yes. The build sends you the figures as pictures, with a short summary, and waits for your yes. Until then the figures and everything that says what the map shows stay private; the method and the check at the stations go up as they are finished. The table and the map layer are not uploaded anywhere. You can change any of it before it is seen.
   - (b) no. It all goes up with the rest, and the table is published on our public bucket beside the air and catchment files. A public file can be deleted later, but not taken back from those who have it.
   If not answered: you see it first and nothing is uploaded, as (a).

## Phase 1: The parts, as functions tested on made-up data

What the review changed here: the map's functions are written now, so the check's report does not go stale when they are; the one predict function that holds the shares is used by both; what the taken functions depend on is named.

- [ ] Read "Answered at the plan gate" in #427's body, if it is there, and move what it answers from "Open decisions" into "Decided at the gate"
- [ ] `git fetch` and merge `origin/main` if it moved; see whether #425 has merged
- [ ] Tests first, `tests/testthat/test-temp_reach_lib.R` (skipped where `scripts/` is not shipped):
  - the compiled sum against `wet_temp_gsdd()` on made-up seasons: never warm, warm from 1 March, still warm on 30 November, two warm spells, a dip between 4 and 5 °C, a value at exactly 4 and 5, below zero, a leap year; the compiled run against `wet:::wet_a2s_run()`
  - a reach's status: each reason alone, two at once (the first wins), and none
  - who trains: each rule's drop, with its reason; a logger beside a gauge; the 209 never dropped
  - the predict function: shares held at the largest of the rows that train, size treated as decision 2 says; `beyond` names the right traits; with nothing to hold it is `tb_predict()`
  - the draws: with no spread and no own-fit error the range closes on the estimate; their correlation is the one asked for; the hidden station's group is not among the own-fit errors; the same answer on 1 and 2 workers
  - how often a range holds, each gauge counting the same, and the factor, on made-up misses with known answers
- [ ] `scripts/temp_reach_lib.R` (`trc_*`), which only defines, the map's tables and checks included. It takes, and does not copy: `tb_predict()`, `tb_theta()`, `tb_theta_inv()`, `tb_cv()`, `tb_statistic()`, `tb_frame_read(dir = )`, `tb_take()` from `scripts/temp_baseline_lib.R`; `tbl_fold()`, `tbl_related()`, `tbl_near()`, `tbl_distance_km()`, `tbl_segments_sql()` from `scripts/temp_baseline_loggers_lib.R`, with `tbl_near_km` from `scripts/temp_baseline_loggers_rule.R`; `gsdd_year()`, `fill_read_date`, `fill_files()`, `fill_load()` from `scripts/temp_fill_validate.R` and `stuck_sd` from `scripts/temp_baseline_traits.R`, by `tb_take()`. The package is loaded first, since several of them call it. Every data path is built from `WET_DATA_ROOT`, never the default `data/`
- [ ] The compiled code is held in the lib and built with Rcpp on each worker, since a compiled function does not travel. Workers run through `clusterEvalQ()` and `clusterApplyLB()`, the calls `tests/testthat/test-worker_exports.R` follows, and the script is added to that test's list
- [ ] `trc_code_files`, what the check rests on (its script, the lib and the files it takes from), derived by a test as the other lists are; the region table

## Phase 2: The check at hidden stations

What the review changed here: the method scored is the map's own, shares held and all; the 209 by 209 part of the related pairs is rebuilt and compared; the loggers' stored fits are named; the Skeena's gauges are chosen by their water, not their number.

The rules above (who trains, the 10 °C-day margin, the shares held, size, the draws, the 85 to 95 % bounds and the factor) are committed in the script's header, with what was already seen, before any score is read.

- [ ] `scripts/temp_reach_check.R`: builds the training set and hides each scored station in turn, both ways the baseline does (its whole test group; and those up- and downstream of it too), the added gauges and loggers in the same groups and related pairs
  - loggers: fits, traits, groups and related gauges from the stored logger scores (`temp_baseline/loggers/scores_df0de9be8a_30d764041e.rds`, its md5 in the report), so no province run is needed
  - added gauges: days and air from the pinned reads, traits from the published tree
  - watershed codes, which the published tree does not carry, from fwapg by `tbl_segments_sql()`; the related pairs of all sites built again in one matrix, its diagonal FALSE, and the run stops unless its 209 by 209 part is the frame's
- [ ] Before anything else, the unchanged functions trained on the 209 give the tracked scores again, 293.9 and 298.0 °C-days at the gauges (`tb_cv()`) and 245.9 and 250.4 at the loggers (`tbl_cv_test()`), or the run stops. Then the map's own predict function, holding the shares inside each fold, is scored on the 209 alone and on all; the 10 °C-day rule and the range read those
- [ ] Report `data/checks/temp_reach_skeena_check.txt`, byte-identical on a rerun, holding no time, host or path:
  - what it rests on: the frame, the pinned reads' md5s, both published trees' digests (held to the ones their tracked reports name), the versions of gsdd and cd
  - the training set by kind, and every station left out with its reason
  - the miss at the 209 gauges, and at the 28 logger sites, trained on the 209 and on all
  - the range: how often it holds the observed season, over the 209, by basin size, at the loggers, and in the Skeena; the same for the average of years; the factor, if one was needed
  - whether a larger stated error goes with a larger miss, by thirds. In the probe it hardly did, and the report says so if it still does not
  - **the Skeena:** each of its 16 scored gauges and its scored logger sites, hidden, with the estimate, the range, what was measured, the miss and its direction, basin size and whether it is below a lake; its other gauges with why they are not scored; the average miss and lean
- [ ] `/code-check`; commit the report before the map is run

## Phase 3: The run over the Skeena

What the review changed here: the map has a report of its own; the sample made again covers the settings and the range too; reaches with no estimate at a gauge are named; what says what the map shows is kept back with the figures.

- [ ] `scripts/temp_reach.R`, refused unless the check's report is committed as it stands and names the code in `trc_code_files`: traits and air of every reach from the published trees; watershed codes, lake and reservoir lines, stream order and lines from fwapg (`WET_PG*`), the md5 of what was read in the report. It predicts each distinct set of polygon, basin size and air cell once (about 184,000), and runs 2015 (to settle) to 2025 on `WET_WORKERS` processes (4)
- [ ] Two tables under `<WET_DATA_ROOT>/temp_reach/skeena/`, parquet with fixed order and types, no time or host inside:
  - `reach`: `linear_feature_id`, watershed group, `status`, `gsdd` (the 2016 to 2025 average), `gsdd_lo`, `gsdd_hi`, `gsdd_miss` (the typical miss), `beyond`
  - `reach_year`: `linear_feature_id`, `year`, `gsdd`, `gsdd_lo`, `gsdd_hi` (decision 1)
- [ ] The map layer, `reach.gpkg`: the same columns on the Freshwater Atlas lines, its timestamp pinned, written from `reach` as read back
- [ ] Checks that read the written files and do not pass through the code that made them, each stopping the run: one row a reach, and the 272,621 reaches and 26,078 lake lines accounted for; 200 seeded reaches made again through `wet_segment_traits()`, `wet_air_daily()`, a plain `stats::lm()` fit, `wet:::wet_a2s_run()` and `wet_temp_gsdd()`; the range and typical miss of 20 of them made again in plain R; none negative; the layer's values equal the table's. `WET_TRC_PLANT=<check>` puts one fault in a copy for each, and each stops on its own check
- [ ] The estimate at each scored Skeena gauge's reach, beside what was measured there, labelled as not hidden (that gauge trained). 08ED001 has none: its reach is a line through a lake
- [ ] Report `data/checks/temp_reach_skeena_map.txt`: reaches by status; the estimate and typical miss by stream order and basin size; how many are past the stations' range, and in which trait; how many ranges were widened to their estimate; the lowest and highest estimates looked at one by one (with the shares held the highest should be near 2,700, and any above the highest season measured at a station, 4,476, is a fault); the files' md5s. A second run gives the same files and report
- [ ] Time and disk: processor seconds, clock time, peak memory and file sizes, from the log, with the same for all of BC worked out from the count of distinct sets and air cells in the published trees. In the research page, not in the report, so the report stays the same on a rerun

## Phase 4: The figures

- [ ] `scripts/temp_reach_map.R`, from the written files: one figure of two maps side by side, degree days and typical miss, by continuous colour; and the one example, the 800 and 900 lines laid over the map. Towns and rivers named, stations marked, the basin set off from its surroundings, reaches past the stations' range paler (decision 2), colours from `inst/cartography/wet_temperature.csv`
- [ ] The example's caption says the lines are from Colorado's cutthroat trout (Coleman and Fausch 2007, the passage read again in the paper) and counts the reaches whose whole range falls on one side of them: with a range several hundred degree days wide that may be few, and it is the figure's point
- [ ] Every figure of the error, and every caption, says it is untested below 5.35 km²
- [ ] Each figure read at the width it is published at, against the cartography checklist
- [ ] Decision 3 as answered: under (a), send the figures as images, a short summary, and where the layer is, and wait for the yes. Until it comes, nothing that says what the map shows is pushed: the figures and their script, the map's report, the research page and the news line. They are committed on a local branch of their own; the method, the tests and the check's report go up. The pull request waits for the yes

## Phase 5: Documents and the pull request

- [ ] `research/temperature_reach_estimate.md`: the answer first (what the map says, how far off it is, where it was checked), what it cannot say, the method in a paragraph, the time and disk, and what BC would take; its row in `research/README.md`; one line each in `research/station_temperature_fill.md` and `research/temperature_network_model.md` pointing at it
- [ ] `CLAUDE.md`, above the conventions marker: the scripts, the region table, what stales a run
- [ ] `NEWS.md`, one bullet under a development heading; the pull request body carries `Bump: patch` (no function is exported)
- [ ] Tests, lintr per file against `origin/main`, `pkgdown::check_pkgdown()`, `devtools::check()`; `/code-check branch`
- [ ] `/planning-archive`, `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] The roadmap's line on this estimate (#214), in wording the owner has seen

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the compiled sum by agreement with gsdd on made-up and real seasons; the hiding of stations by giving the tracked baseline's scores again; the range by how often it holds a hidden season; the map by 200 reaches made again through the package's own functions, by checks each shown to fail on a planted fault, and by two identical runs; that the baseline's record is untouched, by no file in its code lists being in the branch's diff.
