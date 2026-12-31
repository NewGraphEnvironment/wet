# Findings — Backlog move 23: Kriging on the stream network (#239)

## Issue context

**If we do it:** we learn what the stream network adds to a prediction of water temperature beyond catchment traits, on the same held-out stations as the baseline. **If we never do:** a network model is built with no measure of what the network adds over a regression on traits.

Order: `planning/backlog.md`, move 23. Run `/planning-init <this issue>`: one phase, one PR. The network check on every watershed group that holds a temperature station (NewGraphEnvironment/fwapg#19) closed on 2026-12-21, so it no longer waits on it. It starts after move 20, which changes the fits it reads, and move 31, which added the logger series; and after moves 37 and 38, which rerun the baseline on the screened fill and score it on the logger pool, the path this move is scored through; and after move 45 (#342), which settles the seasonal form and the traits this kriging predicts and is built from, and edits `research/station_temperature_fill.md`.

**What move 45 settled (PR #403, 2026-12-28):** neither the seasonal form nor a groundwater trait was taken. So the kriging predicts the three-parameter form's (`a2s_3`) parameters, at every station, from the baseline's eight catchment traits. #401 holds a test of the seasonal form on data not yet scored, and #332 the floodplain trait; this move waits on neither.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 23, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 25: kriging on the stream network

**Why here:** it reuses the baseline's frame, statistic and registered rule (#213), and adds the two things nothing builds yet: stations placed on the network, and an SSN object per basin.

**Touches:** `scripts/temp_baseline.R`, a new build script for the SSN objects, a check report under `data/checks/`, `research/station_temperature_fill.md`.

**Decided at the gate:** where the SSN build lives; how a basin with more than one outlet is handled (one of the two ways `research/temperature_network_model.md` lists); the tail-down part of the simulation, before any real score.

| issue | title |
|---|---|
| #223 | Network kriging of air2stream parameters: SSN2 on the whole-station holdout |

The issue's one comment is the claim notice (no ask). #223's body (read 2026-12-29, last edited 2026-12-15) carries the approach the plan follows: the same frame, scores and rule; the traits as fixed effects plus a tail-down covariance fitted with `SSN2` to each of the three transformed parameters; one SSN object per basin from the main-flow tree; both pools; recovery first, with a tail-down simulated part of its own. Its acceptance: the recovery logged before the first real score; a check report and the kriging's rows in `research/station_temperature_fill.md`, by pool, with the same breakdowns; the rule's outcome restated with this candidate beside the baseline. It has no comments.

## Planning probes, 2026-12-29 (read-only, on the build machine)

Each is a measurement the plan's decisions rest on; the build confirms them and hard-codes none.

### The frame and what is stored

- Frame `df0de9be8a` and `scores_df0de9be8a.rds` are under the main checkout's `data/temp_baseline/`; the fill's caches of the 2026-12-03 read are under `data/temp_fill/`.
- The frame's `stations` table carries, per station: `linear_feature_id`, `wscode`, `localcode`, `lon`, `lat`, `area_km2`, `fold`, the eight traits; the frame also holds `fit`, `truth`, `related`, `dropped`, `provenance`.
- `data/checks/temp_baseline.txt`: benchmark 97.5; blocked mean 412.8, regression 293.9, donor 308.2; leak-free mean 414.1, regression 298.0, donor 319.7; 889 station-years at 209 stations, none left out.

### The tree in the database

- `whse_basemapping.fwa_stream_networks_mainflow_tree`: 4,510,368 rows; columns `linear_feature_id`, `watershed_group_code`, `blue_line_key`, `source`, `upstream_area_ha`. It carries no parent.
- `fwapg.mainflow_tree_area` (the fork's area build): 4,510,368 rows; `linear_feature_id`, `downstream_id`, `downstream_method`, `depth`, `local_area_ha`, `shared_area_ha`, `upstream_area_ha`. `downstream_method` is `node` on 4,483,174 rows, `junction` on 93, `line` on 4, and empty on the 27,097 roots. All 28,712 steps on the stations' paths are `node`. Read whole in 6 s.
- The Freshwater Atlas draws each line from its downstream end (a line's first vertex is its lower end), so SSNbler needs every line reversed.
- 208 of the 209 stations' segments are in the tree; 08KH006's (702643498, a side channel) is not. The tracked own-line report gives the Quesnel's own segment for it, 702643531.

### What the 209 stations need

- With the three off-line gauges on their river's own segment (the placement the plan takes): paths down the tree hold 28,754 edges, and 20,328 tree segments flow into a path edge and are not one; together 49,082 lines. No two stations share a segment. (With only 08KH006 moved the paths hold 28,756 edges.)
- 44 outlets hold a station. Stations per outlet: 70 (Fraser), 21 (Columbia), 17 (Peace), 17 (Okanagan), 16 (Skeena), four with 4 (Stikine, Kettle, Campbell, Cowichan), six with 3, five with 2, and 24 with one.
- By first-level watershed code the stations are 70 (100), 45 (300), 19 (200), 16 (400), 16 (900), 15 (920), 10 (910), 8 (930), 4 (600), 3 (500), 2 (940), 1 (950); they sit in 98 watershed groups.
- Flow connection walked on the tree against the frame's 640 `related` pairs, under two placements. With only 08KH006 moved to the Quesnel's own segment: 630 pairs, all among the 640; the 10 the tree lacks are all 08NM050's (the gauge on a 12 m connector at Penticton) with 08NM065, 08NM116, 08NM143, 08NM160, 08NM165, 08NM172, 08NM174, 08NM232, 08NM241 and 08NM248. With all three off-line gauges on their river's own segment (08KH006 on 702643531, 08MH141 on 701621626, 08NM050 on 707355445, from the tracked own-line report): 640 pairs, the same 640. So the three go on the river's own segment, and the build holds the object's flow connection to `related`.
- 185 stations have another station on their network; 24 do not.

### The fork's pilot

- The fwapg fork's `newgraph` branch (7e4327b) holds a working SSN build for one basin, the Nechako, under `extras/mainflow_tree/ssn/`: `sql/ssn_subset.sql` (every site's path to the basin's mouth plus the segments that flow into a path edge, with each edge's share and additive function value worked out over the whole tree), `ssn_build.R` (lines reversed; `lines_to_lsn(check_topology = TRUE, snap_tolerance = 0.001, topo_tolerance = 1)`, the parallel path from 46,340 lines with 4 cores; `sites_to_lsn(snap_tolerance = 1)`; `updist_edges(calc_length = TRUE)`; `afv_edges(infl_col = "upstream_area_ha")`; `ssn_assemble`; `ssn_check`; `SSN2::ssn_create_distmat`), and its stops (node errors, outlets, one relationship per edge less the outlet, a site off its segment, an additive function value more than 1e-9 relative from the whole tree's).
- Its results: 3,169 path edges and 2,286 stubs, 5,455 lines; 2 minutes; peak memory 2.9 GB; additive function values within 3.9e-15 (relative) of the whole tree's. The fork's README also reports a 52,293-line basin (the Bulkley) through SSNbler's parallel path in 21 minutes.
- The pilot's tables are in the build machine's database: `fwapg.mainflow_tree_ssn_edges` (5,455 rows: `linear_feature_id`, `role`, node coordinates, `upstream_area_ha`, `downstream_id`, `share`, `afv_tree`) and `fwapg.mainflow_tree_ssn_sites` (23 rows). They were made by SQL that joins lines by their ends, not by `downstream_id`, so they are an independent check on `tkg_subset()` and `tkg_afv()`.
- The fork's pilot found SSN2's tail-down exponential model with a nugget predicted best on its sites, tail-up alone worst, and warned that with 22 sites the fitted ranges ran far beyond the basin.
- The fork pins an SSNbler fork build, `NewGraphEnvironment/SSNbler@1c49549`, because SSNbler 1.1.2 on CRAN reports false node errors on Freshwater Atlas lines. The build machine has exactly that build installed (1.1.2.9000, 1c49549), and SSN2 0.4.0.
- The fork has an open issue to publish each watershed group's SSNbler network files. It does not change what this move reads: those files are one watershed group each, and a station's path to its outlet crosses groups.

### SSN2, probed on its bundled example (MiddleFork04, 45 sites)

- A response set to `NA` is left out of the fit (`missing_index`) and predicted by `predict(model, newdata = ".missing", se.fit = TRUE, interval = "prediction", level = 0.9)`, which returns `fit`, `lwr`, `upr` and `se.fit` for those rows.
- A nugget-only `ssn_lm()` predicts what `lm()` predicts, to 2.6e-12.
- `SSN2::covmatrix()` returns a fitted model's covariance among the observed sites.
- `predict()`'s `df` is `Inf` by default, so `tb_interval()` reads a kriging prediction as normal.

### What the code allows

- `tb_verdict()` takes any further candidate in its scores, lists it under `other`, and never makes it the baseline; its text names the baseline, the two trait candidates and the gap, so the kriging's lines are added beside it.
- The stored scores hold `scores`, `paired`, `summary`, `theta`, `cv` (held-out theta by pool and method), `verdict` and `benchmark`.
- The Bayesian alignment check's scope lists the fill, `wet_temp_gsdd()` and the baseline's scripts; this move edits none of them, so it does not rerun.
- No open pull request in this repository touches these files (none is open).
- First-party packages the work calls are current on the build machine (cd 0.6.13, crate 0.28.0, fresh 0.67.0); the installed wet is older than the tree, which does not matter because every script loads the tree with `devtools::load_all()`.

## Plan review, 2026-12-29

The review's findings and what each changed are in `review-plan.md`. What it established, each checked again here:

- SSN2 0.4.0's tail-down exponential covariance is `m * de * exp(-h / range)`, with `h` the total stream distance and `m` 1 within a network (`SSN2:::cov_matrix.taildown_exponential`). It has no factor 3; the 3 is in the fork pilot's reference model, not in SSN2. So a correlation of 0.5 at distance d takes a range of d / ln 2.
- SSN2 sets the nugget on the diagonal to at least 1e-4 of the network variance (`SSN2:::cov_matrix.nugget_nugget`), so a hand-written covariance equals `covmatrix()` only on a fit clear of that floor, or with the same floor.
- A set of simulated fits under one truth is (71 folds + 97 leak-free refits) x 3 thetas = 504 kriging fits; truth A's two planted pools add up to 582 more. The seconds a fit takes on the real object are not measured yet: Phase 1's last checkbox measures them.
- The baseline's own "can fail" z for the nearest-stations mean in blocked CV is -7.8 to -8.5 at 1,600 sets over 209 stations (`data/checks/temp_baseline_recover.txt`), which scales to about -4 at 400 sets. Whether a tail-down fit shows that leak as strongly is unknown until the pilot.
- `tests/testthat/test-worker_exports.R` follows `makeCluster`, `clusterExport`, `clusterEvalQ` and `clusterApplyLB` only, over a fixed list of scripts.
- `scripts/temperature_bayesian_alignment_check.R` looks up five sentences of `research/station_temperature_fill.md`'s whole-station section word for word.
- `NEWS.md` opens at `# wet 0.17.3` with no development heading.
- Move 45's plan decided that a recovery that fails goes to the owner as it is and no setting is tuned to reach a PASS; this plan takes that over.

## Build, 2026-12-29

- **Six joining segments are left out, so the subset holds 49,076 lines, not 49,082.** The planning probe counted joining segments by `downstream_id` alone; six of them reach the path by a step that is not `node` (the tree routes them across a gap between two lines), where SSNbler sees no connection. All 28,754 path edges are as probed, on 44 outlets, with 640 connected pairs, and the fork's pilot subset comes back edge for edge.
- **One line's end is moved onto its node.** SSNbler reported one "Intersection Without Node", at the confluence of 710277111, 868144274 and 868144275 (Cowichan): 868144274's lower end is 0.125 mm off the node the other two share, and the two lines cross just short of it. The fork's README lists the same error and says its relationships and outlets are right. The build puts a lower end that is off the top of the segment it flows into by no more than SSNbler's 1 mm snap tolerance onto it, and the report says how many and how far.
- `SSN2::ssn_write(import = TRUE)` fails in SSN2 0.4.0 on the bundled example (`object 'ssn.tmp2' not found`); writing and then importing works. Only a test meets it.
- **The network as built** (key 8ea7af67e2, content 022b6ea4d98b7bb3254d99ac29f43b3f, `data/checks/temp_kriging_network.txt`): 49,076 lines, 44 outlets, 640 connected pairs, no node error; additive function values within 1e-14 and stream distances within 2e-12 (relative) of the walks by hand. 34 minutes and 3.6 GB for the main process on a busy machine; on an idle one the topology step took 5 minutes, not 21.
- **Truth B's distance:** the median nearest-station stream distance is 30,103.9 m, so `tkg_nearest_m` is 30104 and truth B's range 43.4 km.
- **A fit takes 0.25 to 0.40 s** on the real object (0.04 s with no network part), prediction included. A station alone on its network, and every station of a 3-station network held out together, are predicted. A set is about 1,086 fits under truth A, 504 under B, 213 under C, so with one start a fit 20 sets a truth is about 3 CPU hours.
- **SSN2's convergence code does not say the best fit was found** (review round 3, on the real network, simulated theta only). Of 72 fits under truth B, all returned code 0, and SSN2's own starting values gave a fit worse by more than 2 log-likelihood units than `tkg_start()`'s in 2 (by 12 and 6: a network share near 0 in place of 0.89 and 0.73); `tkg_start()`'s was the worse in 6. So one start understates the network. Decided here, before the pilot and the registration, as mechanism: a fit is made from several starts and the highest restricted likelihood is kept, with a count of how often the starts disagree. A pilot started with one start was stopped and its two files removed; no number from it is used.
- **Four starts, measured** (simulated theta, one fold held out, SSN2's own start and 18 fixed ones; the scripts are `starts.R` and `starts2.R` under the run logs). On 126 fits (14 sets of each truth) SSN2's own start fell short of the best of the 19 by more than 0.1 log-likelihood units in 41 and by up to 6.1; own + (3 km, 0.2) + (10 km, 0.8) + (100 km, 0.5) never by more than 0.07. On 126 fresh fits the four were short by more than 0.1 in 8, by 0.4 at worst, and SSN2's own by more than 0.5 in 35, by 5.1 at worst. The best fits' median range and network share under truth B were 42 km and 0.53, against 43.4 km and 0.50 simulated.
- **What the recovery costs with four starts:** 1.35 CPU seconds a fit, prediction included (three fits on the real network, truth B), spread over SSN2's own likelihood code with no one step to save. A set of each truth is about 1,803 fits, 0.68 CPU hours, so on 6 processes with the machine free 50 sets a truth take about 6 hours, 100 about 11 and 200 about 23. On the day of the pilot the wall time was about 9 times the CPU time, other work holding the machine, so a run is timed by its CPU seconds.
- **The pilot, 20 sets a truth, seed 2390** (`pilot_1.log`; simulated theta only; no fit failed). Kriging, z over the 20 sets for eq0, eq1, rate:

  | line | pool | pilot z | expected z at 100 / 200 / 400 sets |
  |---|---|---|---|
  | 1, no leak (truth A) | leak-free | 2.4, 0.3, −0.2 | 0 |
  | 2, the check can fail (truth A) | blocked | 2.0, −1.1, −0.5 | −1.0 / −1.5 / −2.1 |
  | 2 | removes upstream only | 2.2, −0.3, −0.3 | −0.5 / −0.7 / −1.0 |
  | 2 | removes downstream only | 2.2, −0.5, −0.4 | −0.6 / −0.8 / −1.2 |
  | 3, the network is found (truth B) | blocked | −2.9, −0.8, −0.4 | −4.2 / −5.9 / −8.4 |

  A z over 20 sets is itself off by about 1, so it cannot be scaled to 400 as the plan had it. The last column is exact instead: with a fit's covariance given, the prediction is a fixed weighting of the training thetas, so each statistic is a quadratic form in the simulated values and its mean and spread per set have closed forms. They were taken at covariances SSN2 fitted, and agree with 20,000 direct draws in each of the four pools and with the spread between the pilot's sets (`exact.R`, `exact2.R`, `exact3.R` under the run logs).
- **Line 3 can be met; line 2 cannot, on any rung of the plan's ladder.** The leak in the three planted pools is real and small: 2.0, 1.0 and 1.1 % of the variance the traits leave, against a spread of 19 % between sets. A z of −4 takes 1,481, 5,916 and 4,833 sets. With truth A's network share at 0.35 it takes 889, 3,570 and 2,912; at 0.45, 567, 2,331 and 1,863. Blocked CV alone at 0.45, the last rung, is expected at −3.4 with 400 sets, and 400 sets of every truth would take about 45 hours on 6 processes against the plan's 24. The baseline's own check ran 1,600 sets, on candidates that cost milliseconds.
- **The leak read from each fit's weights tells the pools apart at 20 sets.** Its expected value given the fit, as a share of the variance the traits leave: blocked −1.9 %, upstream only removed −1.0 %, downstream only −1.1 %, each more than 20 standard errors from 0 and negative for every fit looked at; leak-free 0, within 1e-16.
- **What the network can be worth here is small even when it is there.** Under truth B, half of what the traits leave is shared along the stream with a correlation of 0.5 at 30 km, and knowing that covariance exactly lowers the held-out squared error by 1.4 % of that variance in blocked CV and 1.0 % leak-free; with the covariance fitted, 1.0 % blocked. The folds keep near stations together, so the nearest training station on the same network is a median 109 km away, and only 13 of the 209 stations have one within 43 km.
- **The recovery passes** (`data/checks/temp_kriging_recover.txt`; 50, 200 and 50 sets of truths A, B and C). Where a network part is there (truth B, half of what the traits leave), the kriging's held-out squared error is 0.7 to 0.8 % of that variance under the regression's in blocked CV (z −3.2 to −4.2) and 0.3 to 0.4 % leak-free (z −1.7 to −2.0, read by no line). Where none is there (truth C), fitting one costs 0.4 to 0.7 %. So on these stations a true network of this strength gains about what an absent one costs. In degree days, end to end under truth B, the kriging is 2 °C-days under the regression in both pools, on 3 sets that range over about 50.
- **The real scores** (`data/checks/temp_kriging.txt`): the kriging misses a season's degree days by 289.8 °C-days blocked and 296.9 leak-free, 4.1 and 1.1 under the regression; a 90 % interval on the gain, from resampling the stations, runs from −0.7 to 9.1 and −3.3 to 5.7, and it is the better of the two at 104 of 209 stations in each pool. The covariance fitted on every station gives the network about half of what the traits leave in the intercept and slope and a fifth in the response rate, over 31 to 54 km. No station-year lacks a kriging GSDD, and no fit failed.
- **How near the nearest training station is, by pool** (`nearest_training.R` under the run logs: the network's distances and the frame's folds; 43 km is truth B's range). With every other station in training, 185 of 209 have one on their network, a median 30.1 km away, 112 within 43 km. In blocked CV 137, 109.4 km, 13. Leak-free 134, 124.8 km, 7. So the holdout hides the near stations with the one it predicts, and its scores do not say what a close neighbour is worth.
