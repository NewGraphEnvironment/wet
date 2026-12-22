# wet — Stream discharge for the Freshwater Atlas

R package for per-segment stream discharge on BC's Freshwater Atlas (FWA): mean annual, monthly and seasonal flow, historical and climate-scenario. Built from PCIC VIC-GL gridded runoff and baseflow, accumulated upstream over FWA fundamental watersheds.

## Repository Context

**Repository:** NewGraphEnvironment/wet
**Primary Language:** R
**Framework:** R package (devtools, roxygen2, testthat 3e)
**Spatial:** `terra` (NetCDF subsets), fwapg (PostGIS) for FWA topology
**SRED:** `NewGraphEnvironment/sred#40`
**Scope issue:** #1 (archive: `planning/archive/2026-09-issue-1-scope-discharge/`)
**Research:** [`research/README.md`](research/README.md) — PCIC products and hosts, fwapg MAD method and parity

## Architecture

`wet_pcic_url()` → `wet_pcic_index()` → `wet_pcic_fetch()` (OPeNDAP subset of one VIC-GL variable, cached under `data/pcic/`; since #169 it reads its HTTP status, waits on 429 and 503, sends the user agent `wet` and refuses a download whose days are not the ones asked for) → `wet_pcic_annual()` (one year at a time; daily mm → mean annual mm per cell via `wet_runoff_annual()`; `wet_pcic_monthly()` gives the twelve monthly means via `wet_runoff_monthly()`, summing to the annual) → `wet_ws_fetch()` (a whole basin's polygons: codes, area, centroid) → `wet_ws_sample()` (cell value per fundamental watershed: centroid from points, or area-weighted over `wet_ws_geom()` per group) → `wet_upstream_mean()` (area-weighted upstream mean via `wet_upstream_sums()`, join-free range sums over FWA codes, with `wet_upstream_irregular()` pairs) → `wet_mm_to_m3s()`.

Scripts:
- `scripts/mad_basin.R 100` builds a whole basin (the Fraser in about 3 min from cache) and attributes every difference from fwapg.
- `scripts/mad_parity.R SALR` is the headwater-group regression gate, and cross-checks against the slow pairwise oracle `wet_upstream_pairs()`.
- `scripts/upstream_area_check.R` checks topology against fwapg's upstream areas.
- `scripts/segment_group_closure.R` (#157) records, per watershed group, the polygons its rows' upstream sums need (`wet_ws_reach()`: what `FWA_Upstream` reaches from them) and the closed set it is cut from (`wet_ws_closure()`: every polygon under the group's roots, `wet_ws_roots()`) in `data/checks/segment_group_closure.txt`. `scripts/segment_group.R <WSG>` rebuilds one group's balance rows and pick from the shipped fit over that reach alone (samples from the province run's `sample/`, or made under `<fit>/group/<WSG>/`; `WET_WB_RESAMPLE=1` resamples the group and compares), reads the group's published rows through the manifest, verified before and after, and compares every row (`data/checks/segment_group_<WSG>_<release>.txt`; `WET_GROUP_DROP` is the deliberate break, reported under `data/logs/157/`). Run it where the province run's inputs are, or anywhere with fwapg under `WET_GROUP_FROM=published` (#160: the fit and samples from the manifest's `fit` entry, in a checkout holding the build's commit with its scoring code unchanged; report `segment_group_<WSG>_published_<release>.txt`). Findings: `research/segment_group.md`.
- `scripts/station_snap_sweep.R <migration.sql>` (#127) measures what a pending fwapg migration changes on wet's snap path (`wet_station_snap()`, then `fwa_locatealong()` and `fwa_watershedatmeasure()` at the pick) over the shipped release's stations, before and inside a rolled-back trial (`wet:::wet_pg_trial()`); report `data/checks/station_snap_sweep_<release>.txt`, findings in `research/station_snap.md`.
- `scripts/channel_scale_pilot.R` (#168, #9) reads PCIC's hydromosaic outlet series (PNWNAmet and 9 CMIP6 GCMs, bulk NetCDF fetched once into `<WET_DATA_ROOT>/channel_scale/raw/`, each fetch logged to `<WET_DATA_ROOT>/logs/168/channel_scale_fetch.tsv`) and scores them under the rules registered in its header at 7d6c7b1: rule 1, routed PCIC as published against PCIC's own series at every scored gauge whose segment holds a placed outlet; rule 2, the CMIP6 runs' 1981–2010 flow against PNWNAmet's; rule 3, the verdict by PCIC domain for move 7. Six worked sites in the Fraser come from `scripts/channel_scale_sites.csv`, which the script refuses unless it holds the rules' picks. `WET_DATA_ROOT` names the main checkout's `data/` when it runs from a worktree. Report `data/checks/channel_scale_pilot_<release>.txt`; findings `research/pcic_channel_scale.md`.
- `scripts/gauge_monthly_compare.R` (#166: #6, #67, #162) scores the published months at the calibration gauges by month, season, hydrologic zone, major basin and basin size; attributes routed PCIC's seasonal shape (#67's checks, rules registered in its header); and sets the Fraser gauges beside DFO's Table F1 (Iacarella et al. 2025) as context, routed year by year from fwapg#42's per-year files under `WET_PCIC_YEARS`, each held to `pcic.series` and to the run's `pcic.subbasin_daily` by `routed_years_check()` (`scripts/pcic_routed_lib.R`). Its gauge table must equal the segment-discharge article's bundle value by value. Report `data/checks/gauge_monthly_compare_<release>.txt`; findings `research/monthly_error.md`.
- `scripts/scenario_basis.R` (#169, #4) holds the two checks wet's scenarios rest on, registered in its header at 4fd260e before any value was read: rule 4, what each of the 18 CMIP6 runs lacks against fwapg's stored crosswalk, from hydromosaic's listing of every outlet; rule 5, PCIC's six RCP 4.5 CMIP5 gridded runs against PNWNAmet at the pilot's 73 Fraser gauges by the pilot's rule 2, accumulated month by month as the pilot accumulated PNWNAmet (`scripts/scenario_basis_lib.R` sources the shared hydromosaic reader `scripts/channel_scale_lib.R`, #240). PCIC's robots.txt disallows the paths both need, so no request is made unless `WET_SCENARIO_FETCH=1` (each then logged to `<WET_DATA_ROOT>/logs/169/scenario_basis_fetch.tsv`, and a request logged before the registration refuses the run); without it PNWNAmet's side runs from the cache, its parity with the pilot's report holding, and both rules report "not run". Report `data/checks/scenario_basis_<release>.txt`; findings `research/pcic_scenarios.md`.
- `scripts/channel_temp_compare.R` (#240, #219) scores PCIC's routed water temperature (hydromosaic's `water_temp`) at the whole-station baseline's frame (the stations of the frame `data/checks/temp_baseline.txt` names whose segment holds a placed outlet), under the rule registered alone in `scripts/channel_temp_rule.R` at 80e61738 (tested by `tests/testthat/test-channel_temp_rule.R`; the script refuses another version; thresholds the owner's): pool 1, PNWNAmet's GSDD against the baseline's on the truth station-years up to 2012 (`ct_paired()`), and pool 2, each CMIP6 GCM's mean GSDD under `historical, ssp245` against the observed mean over the same truth years (`ct_unpaired()`), both on HYDAT-natural stations. It reads the baseline's frame, scores and water cache only as its tracked report names them (code md5, frame, `gsdd_mae` rows, `inputs` line), takes `gsdd_year()` as the baseline does, and reads PCIC through `scripts/channel_scale_lib.R`, the shared hydromosaic reader (listings and bulk NetCDFs under `<WET_DATA_ROOT>/channel_scale/listing/` and `bulk/`, the listings seeded from the pilot's; batches by PCIC's served domain; the fetch switch, the pacing and the lock in "Data Sources"): `WET_CHANNEL_DRY=1` prints an estimate of the requests a fetching run would make (an outlet not yet listed counted in every run, a batch halved on a 422 not counted again) and makes none, `WET_CHANNEL_FETCH=1` fetches, each request logged to `<WET_DATA_ROOT>/logs/240/channel_temp_fetch.tsv`, and without either it reads only the cache. Report `data/checks/channel_temp_compare.txt`, byte-identical on a rerun from the cache; findings `research/pcic_channel_scale.md`.
- `scripts/pcic_coverage.R` (#169, #5) classes each of the 246 watershed groups by the published source (routed share of its segments, from the live parts under `scripts/vignette_data_lib.R`'s guards, held to the publish and segment reports) and by what its scenarios would build on (rule 3's product by PCIC domain), beside PCIC's placed outlets, gridded cover (one cached PNWNAmet day; no request) and each source's month-0 error at its calibration gauges; it writes the group table under `<WET_DATA_ROOT>/pcic_coverage/` and names its md5. `scripts/pcic_coverage_map.R` draws it as `research/pcic_coverage.png` (a research figure, colours from `inst/cartography/wet_coverage.csv`), refusing a table the report does not name. Report `data/checks/pcic_coverage_<release>.txt`; findings `research/pcic_scenarios.md`.
- `scripts/discharge_network_join.R` (#292, #279) measures the join of wet's loaded annual pick onto a network link cuts from the FWA (fresh's `frs_break_apply()` under `segment_id = "id_segment"`) by `linear_feature_id`: part 1 refuses unless the pick is 4,532,843 rows unique on the key and names the loaded build, the zeros by source, the FWA lines with no row by edge type and the FWA's measure seams; part 2, under `WET_MINIMAL_SCHEMA` (link's `streams` and run log), coverage and containment per watershed group. Report `data/checks/discharge_network_join_<release>.txt`; the join is written up in `research/discharge_publish.md`, "Postgres".
- `scripts/segment_lut_area.R` (#364, move 47) counts the segments that publish an upstream area measured further down their river: on their polygon's own line, with the lookup polygon's local code below their own (`sla_class()` in `scripts/segment_lut_area_lib.R`). It reads the live catchment and discharge trees, each held to the digest its tracked report names, and compares the published area with the main-flow tree's; `WET_FWAPG_COMMIT` must be the commit both builds name, and the tree, which carries no commit, is named in the report by an md5 of what is read of it; `WET_SLA_PLANT=1` is the deliberate break, reported under `<WET_DATA_ROOT>/logs/366/`. Report `data/checks/segment_lut_area.txt`, byte-identical on a rerun over the same builds and tree; findings `research/catchment_traits_segments.md`, `research/discharge_publish.md`.
- `scripts/station_hydat_join.R` (#227, move 26) decides, under the rule registered alone in `scripts/station_hydat_join_rule.R` at d09d7c72 (tested by `tests/testthat/test-station_hydat_join_rule.R`; the script refuses another version), whether a natural provincial station at a natural HYDAT gauge with a 1981–2010 baseline that stopped before it began measures the same flow: each record's complete months as a ratio to the nearest natural BC HYDAT gauge spanning both eras, a pair joining where the provincial years' median lies inside the HYDAT years' range. It asserts the candidates are 08JC0002 → 08JC017 and 08NH0001 → 08NJ168 (both join), reads HYDAT at the release and the provincial days from wet's cache (no download), and writes the shipped table `inst/extdata/station_sources/hydat_join_<snapshot>.csv`, read by `wet:::wet_hydat_joins()`, and the report `data/checks/station_hydat_join_<snapshot>.txt`, both byte-identical on a rerun. Findings: `research/station_sources.md`.

The open water balance (#11), a second pipeline run in this order. Each script's outputs are keyed on its inputs and code, and later scripts refuse a run without `upstream/_complete`:
- `scripts/wb_inputs.R`: CGIAR AET, GLO-90 DEM, climr 1981–2010 normals (MSWX anomalies) and zones, all on one 30″ grid. Also the ET-experiment inputs, including MOD16 via `wet_mod16_aet()`, which needs an Earthdata login in a netrc for granules not yet in `data/mod16/` (#18). And cd's ERA5-Land 1981–2010 snow normals (`snowmelt_doy_50`, `swe_max` capped at 3,000 mm) via `wet_snow_normals()`, for the monthly shares (#16). The CGIAR crop is cached under its archives' md5s (checked against figshare's on a rebuild) and the DEM under its tiles' ETags, read on every call (#23); climr's check against ECCC normals averages the 30 observed years alone (#51).
- `scripts/wb_stations.R`: HYDAT stations snapped to the FWA, per release (`WET_HYDAT_RELEASE`), with the short-record stations kept as a test set.
- `scripts/wb_province.R 4`: multi-layer `wet_ws_sample()` per group and `wet_upstream_means()` per basin, across the whole province in about 11 min. Since #263 the zone columns are blended, not an indicator: `z<k>` is the zone's share and `zp<k>` that share times annual P; each zone's weight falls off linearly to 0 at 10 km outside it, a 20 km transition, and a cell's shares are the weights over their sum (`wet:::wet_zone_soft()`, `wet_zone_band_km`), from each zone's distance on the unmasked zone raster capped at 25 km (`wet:::wet_zone_dist()`, written once per run as `<run>/zone_dist.tif` beside `zone_dist.txt`, the stamp of the band, cap and share code that `scripts/wb_output.R`, `scripts/segment_group.R`, `scripts/discharge_publish.R` and `scripts/wb_refit_accept.R` refuse a tree without). Since #76 the fetches return polygons in id order and `wet_upstream_sums()` adds them in id order, so the upstream sums no longer depend on PostgreSQL's row order and a rerun on the same FWA polygons and the same software gives `identical()` upstream means (two runs from scratch on 2026-10-24, key `92b893c4da`, were identical in every sample and upstream file; `scripts/wb_upstream_order.R <run> <run>` replays two runs' stored row orders through the current sums, and `scripts/wb_run_compare.R <old> <new>` compares two runs' contents file by file, every difference reported and any one exiting 1, #24; under #163's rekeyed inputs the run `768876badf` equalled `92b893c4da` in every file; the shipped run is `042b51cc4a` since #266, whose every value other than the zone shares equals `768876badf`'s); a run made before #76 agrees with a later one only to rounding; `scripts/wb_upstream_identity.R <set-aside run>` checks that adding the snow layers moved no other upstream mean (#16).
- `scripts/wb_validate.R [AET]`: blocked-CV fits via `wet_wb_fit()` and `wet_share_fit()`, and the gate, for one annual-AET variant (#15, #18). The gate is #47's registered rule (`scripts/wb_gate_rule.R`): the zone adjustment ships if it beats raw P − AET on headwater gauges, or loses there by no more than 1.0 point, or loses by more but beats raw on nested gauges, where the main stems are; `fits.rds` records the arm (`gate_arm`) beside the strict headwater `gate_pass`, and `scripts/wb_gate_score.R` scored the rule on both fits from their stored scores (`data/checks/wb_gate_main_stems.txt`). It holds out the monthly shares with and without the snow predictors and ships the snow ones only under #16's pre-set rule (blocked-CV median share NSE +0.01; kept on both fits), recorded as `fits.rds$share_spec`. Then, on that static set, #102's rule (registered in its header at a8ca570 before any candidate was coded) picks how the shares are made: `wet_share_fit(method = )` `regression`, `donor` (the inverse-distance mean of the k = 5 most similar calibration gauges' observed shares) or `blend`; a candidate ships if it beats the regression's median share NSE by 0.01 under blocked CV and in a leak-free pool (each held-out gauge's upstream and downstream gauges removed, every method refitted). Donor ships on the shipped fit, recorded as `fits.rds$share_method`; at a calibration gauge it publishes the gauge's own observed shares (08NM240 and 08NM241, on one watershed, publish the mean of theirs). It stores the held-out annual and monthly balance at every calibration gauge in `<fit>/cv_aet-<AET>.rds` (`cv_ann`, `cv_share` for what ships, `cv_shares` for every specification's regression and `cv_share_methods` (and `_leakfree`) for every method, with `obs`, `obs_share`, `zone`, `lake`; #68), which `scripts/wb_share_snow.R` (#16; the record of the fit before blending, whose guard refuses a refit) and `scripts/wb_share_donor.R` (#102, with the short-record test gauges) break down by month, zone, freshet gauges and the Liard. On the shipped release, and again at each new one (#81): run it for every variant, then `scripts/wb_aet_compare.R` (#15's and #18's pre-set rules, with cfu as stage 1's incumbent since #89, so a near-tie keeps it; scored under the fit's own decision files; it records the winner, stamped with `score_code_md5`), then `scripts/wb_validate.R <winner>` to write that fit. Without a recorded decision, only #15's `cfu` ships, and only when the rule picks it; any other winner, or one that would ship raw under a fixed pooled variant, gets no `aet_winner.txt` (the report says DECISION TO USER), so nothing ships until the user decides. The user records the AET to ship in `<fit>/aet_decision.txt` (the variant, then who and why), hashed like the other decision files; it ships whatever the rule picks, and the report shows both. Rescore and compare again to write it, and copy the file into each later release's fit (`wb_cv_lib.R` refuses a fit missing the shipped fit's). A decision file written later (`wb_pooled_test.R`, an override) stales the winner: rescore every variant and compare again.
- `scripts/wb_shape_daily.R [AET]` (#70): the balance's daily shape within the month, on a 365-day common year (29 Feb folded into 28, `wet_flow_window()`'s `doy`). `wet_station_doy()` gives each calibration gauge's day-of-year record over the same complete years as `wet_station_monthly()` (the stations rds lost its `"years"` attribute at a merge, so the script recomputes them with `wet_station_select()` and asserts `n_years`); `wet_shape_fit()`/`wet_shape_predict()` (`donor`, `basis`; the donor weighting is `wet_donor_mean()`, shared with the shares' donor), `wet_shape_flat()` and `wet_shape_spline()` give within-month weights that sum to 1 per month; `wet_shape_daily()` lays monthly means on them (`q[d] = Q[m] · n[m] · w[d]`), so every calendar month's mean is the published one. The rule in its header (registered at 44ce054 before any candidate existed: median per-gauge NSE on observed months, ship the best if ≥ flat + 0.01) chose `donor` (k = 5) on the shipped fit, written to `<fit>/shape_daily.rds` with `<fit>/cv_shape_daily.rds`; report `data/checks/wb_shape_daily_<release>.txt`, byte-identical across runs. It hashes none of `scripts/wb_score_md5.R`'s files, so it stales nothing; its artifacts carry the fit's `code_md5` and their own `shape_code_md5`. The days are published in `segment_daily` (#99, `scripts/segment_daily_output.R`).
- `scripts/wb_refit_accept.R [--run | --changes] <old run dir> <candidates' sample dir>` (#263, #266): whether a refit on the release already shipped ships, under the rule registered alone in `scripts/wb_refit_accept_rule.R` at 0d696b28 (tested by `tests/testthat/test-wb_refit_accept_rule.R`): R1 the fit as built is the candidate move 16 judged (`--run`: the new run's shares within 1e-9 of move 16's cached 20 km shares, every other value `identical()` to the old run's, `zone_dist.tif` identical to move 16's distances; then its held-out MAEs, small-gauge median, step statistic and gate arm printing as the candidates' 20 km line), R2 cfu and `none` chosen again by their own rules, R3 `wb_fit_accept.R`'s margin reported. Report `data/checks/wb_refit_accept_<release>.txt`; `--changes`, after the segment table, writes what moved against the old fit (`data/checks/wb_refit_changes_<release>.txt`).
- `scripts/wb_fit_accept.R <shipped> <new>` and `scripts/wb_pooled_test.R` (#43): whether a fit on a newer release ships, and the pooled-zone variant settled on the test set. Acceptance is the last step of a new release: once the new fit's chain is complete (AET decided, pooled test run, `wb_validate.R` rerun), it compares each fit as it ships (held-out adjusted, or raw P − AET where the gate dropped the adjustment), under its own decision files, on the headwater gauges common to both (1.0-point margin, pre-registered in #83). It refuses a fit whose scores or winner are stale or whose scores do not use its pooled test's outcome, and a new release not later than the shipped one, and a fit whose pooled test ran under another AET than it ships (rerun the test under the new AET: remove `pooled_test.txt` only, run `wb_pooled_test.R`, then `wb_validate.R <AET>`; if `pooled_variant.txt` changed, rescore every variant and compare again first); it reports a switched AET rather than refusing it. `discharge_publish.R` still refuses any AET but cfu until its `wet_balance` description, and the README's and `research/discharge_publish.md`'s, are rewritten for the one chosen (#85).
- `scripts/wb_output.R`: per-basin parquet under `data/wb/<key>/fit_<release>/output/`.
- `scripts/wb_map.R`: the runoff map.
- `scripts/wb_term_diagnose.R` (#45): our P and AET against PCIC's PREC and EVAP at the calibration gauges, under a rule pre-registered in the #45 archive. Report: `data/checks/wb_term_diagnose_<release>.txt`. Runs from the reduced bundle; it needs climr.
- `scripts/wb_plateau_p.R` (#50): climr, PNWNAmet and TerraClimate against the River Forecast Centre's plateau-elevation ASWS gauges and snow courses, under a rule pre-registered in the #50 archive. Report: `data/checks/wb_plateau_p.txt`. Needs no fit; raw snapshots are downloaded once into `data/plateau_p/raw/` and their md5s reported.
- `scripts/wb_gauge_diversion.R` (#53): BC water rights licences placed upstream of the shipped fit's calibration gauges, and the dry-zone held-out error rescored with licensed use returned, under a rule pre-registered in the #53 archive; the baseline MAEs it stops on are taken by province run (Amendment 2, beside the check: `768876badf`'s, those it ran on under run `962a9cc2c4` and reproduces on `768876badf`, `042b51cc4a`'s from the validation report, any other run stops). Report: `data/checks/wb_gauge_diversion_<release>.txt`. Reads HYDAT for each gauge's complete years; the WFS snapshot is paged into `data/gauge_div/raw/` once and its md5 reported.
- `scripts/wb_small_basin.R` (#176): why the held-out balance runs high under 100 km², under a rule registered in its header at 9f5a0da before any check ran (thresholds the owner's, #188): where the bias enters (with the zone adjustment; its small-minus-larger contrast read by zone, elevation and aridity tercile), whether seven catchment traits explain it held out (OLS under the fit's blocked folds, a fold bootstrap; `scripts/wb_small_basin_rule.R` holds the verdicts), and #45's `verdict()` on the small basins PCIC covers, evaluated with #45's constants and derivations from `scripts/wb_term_diagnose.R` by `parse()` (not copied), its cache's rows and base columns held to this fit and to #45's content-keyed PCIC and ECCC caches, and its 21 stored zone verdicts reproduced. It refuses a fit whose medians or scoring md5 it does not reproduce, the medians taken by province run (Amendment 4: `768876badf`'s as registered, `042b51cc4a`'s stated before the check ran on it, any other run stops; on any run but `768876badf` the report's title and reproduction line name the amendment); glacier cover comes from fwapg's FWA glaciers (cached under `data/wb_small_basin/`); `WET_SB_INSAMPLE=1` is the in-sample proof run. Report: `data/checks/wb_small_basin_<release>.txt`. Findings: `research/monthly_error.md`; the candidates were scored in #199 (`scripts/wb_zone_candidates.R`, below).
- `scripts/wb_zone_candidates.R` (#199, #209): the zone adjustment's two candidates beside the shipped fit, under the rule registered in `scripts/wb_zone_candidates_rule.R` at 5c9b017 before the script existed (thresholds the owner's, #209; the script refuses another version, and `tests/testthat/test-wb_zone_candidates_rule.R` tests its verdicts): zone-line blending (#44), each zone's weight falling off linearly to 0 at half the band beyond its edge and its share the weight over the sum of weights (bands 5, 10, 20 and 40 km; `wet:::wet_zone_soft()`, `zc_zone_soft()` in `scripts/wb_zone_candidates_lib.R` until #266, from each zone's distance on the zone raster the province run read), sampled and accumulated as the province run does and refitted under the fit's blocked folds, judged on headwater, nested and small-gauge MAE, #47's gate and the median step in adjustment across a zone line; and a trait regression (#178), scored nested only if check B of `scripts/wb_small_basin.R` (taken by `parse()`, its seven-trait line reproduced) with slope and solar exposure from the DEM added reads "traits explain". Before any score it reproduces the fit's held-out balance, MAEs and coefficients, its indicator shares at every gauge, and the shares' sums at every width. It changes nothing the fit is made from, and holds `scripts/wb_small_basin_rule.R` to its registering commit too. Run it where the full province run is, with the DEM and the zone raster that run read under `data/` (the DEM held to `layers.tif`'s `elev`) and `scripts/runoff_products_compare.R`'s isoline surface (pinned by that report's sample key) under `WET_DATA_ROOT`; caches under `<WET_DATA_ROOT>/wb_zone_candidates/`; `WET_ZC_GROUPS=BULK,SALR` samples two groups and stops (from a committed tree, as the full run). Blending passes at 20 km and ships since #266 (#263); the trait regression does not enter. Report: `data/checks/wb_zone_candidates_<release>.txt`, move 16's record of the indicator fit on run `768876badf`, byte-identical on a rerun from its caches at tag `zone-candidates-record` (a later commit hashes `R/wet_zone_soft.R` into its stage keys, so it builds new caches). Findings: `research/monthly_error.md`, `research/water_balance_method.md`.
- `scripts/wally_compare.R` (#178): WALLY's per-zone regressions of mean annual runoff (`bcgov/WALLY`'s `modelling/` at a pinned commit, fetched once into `data/wally/raw/<sha>/`, each fetch logged to `data/logs/188/wally_fetch.tsv`; Table 1 of its PDF transcribed in `scripts/wally_zone_scores.csv` and held to the table's Count and Average rows) beside the held-out balance and routed PCIC by zone, in WALLY's metric, with both gauge filters and the station overlap. Needs no database; reads HYDAT for the regulation flag. Report: `data/checks/wally_compare_<release>.txt`. Findings: `research/wally.md`.
- `scripts/runoff_products_compare.R` (#243, #225, #244): three products of other groups beside the held-out balance and routed PCIC at the 315 calibration gauges: TerraClimate's 1981–2010 runoff climatology, the BC 1961–1990 runoff isolines (gridded by sf's GDAL to a TIN and an inverse-distance surface on a fixed 1 km BC Albers grid) and GEOGLOWS v2's retrospective flow at the reach `scripts/geoglows_crosswalk.R` gives each gauge. The rule is `scripts/runoff_products_rule.R`, registered at a5e867c before any value was read, with GEOGLOWS added by its Amendment 1 at d8233ea3 before any GEOGLOWS discharge value was read (thresholds the owner's; the script refuses a file that does not begin with the first or is not the second, and loads it into an environment of its own; a later edit is a dated Amendment 2; `tests/testthat/test-runoff_products_rule.R` tests its verdicts): a zone's verdict ours, theirs or unresolved from the signed median errors, with leave-one-gauge-out stability, and the isolines' 1961–1990 period tested by the 1981–2010 / 1961–1990 flow ratio at long-record natural HYDAT gauges. The TerraClimate and isoline files were fetched once (TerraClimate's from a path its host's robots.txt disallows, the owner's decision; log `<WET_DATA_ROOT>/logs/243/`), and a missing one stops the run. Every GEOGLOWS object is fetched in every run into a directory of its own, `<WET_DATA_ROOT>/runoff_products/raw/geoglows_run/<UTC start>/` (kept; log `<WET_DATA_ROOT>/logs/267/geoglows_fetch.tsv`), and no discharge is decoded before the checks on the crosswalk table, the gauges and both stores' metadata, time and `river_id` pass and every chunk is fetched; the decoder stops on any GDAL message, because `gdalmdimtranslate` exits 0 on a chunk it cannot decompress (`tests/testthat/test-runoff_products_geoglows.R`). Each watershed group is sampled once and accumulated per first-level code, cached under `<WET_DATA_ROOT>/runoff_products/`; the isolines are sampled under a `"local"` CRS label, which spares terra's exact extract a cost per polygon it pays on a projected CRS (BC Albers is equal-area, so the fractions are the same). Report: `data/checks/runoff_products_compare_<release>.txt`, byte-identical on a rerun while the bucket's objects are (GEOGLOWS extends its daily store in place); findings and the disagreement log the Water Tool's estimates (#245) append to: `research/runoff_products.md`.
- `scripts/geoglows_crosswalk.R` (#267): each calibration gauge to one GEOGLOWS v2 reach (TDX-Hydro) under the same rule's Amendment 1, by distance from the HYDAT location (1 km) and drainage area (within 10 % of the FWA's); it reads no discharge. Its table is cached under `<WET_DATA_ROOT>/runoff_products/`, keyed on the script's own md5 among its inputs, and its report, `data/checks/geoglows_crosswalk_<release>.txt`, prints the md5s the compare script holds the table and the store to, so an edit to the script means rerunning it and then the compare script.
- `scripts/pcic_routed_compare.R` (#58): PCIC's routed monthly flow (fwapg's `pcic.discharge_monthly`, one run, NewGraphEnvironment/fwapg#25) against the held-out balance at the shipped fit's calibration gauges, with the definitions in `scripts/pcic_routed_lib.R`. The run read (`PNWNAmet`, `historical`, `1981-2010` since #103) is named once, with the table, in `wet_segment_sources()`, and every read filters on it (#101). Report: `data/checks/pcic_routed_compare_<release>.txt`. `pcic.runs` records no build commit, so `WET_FWAPG_COMMIT` names it (5d50cc1 for both runs since #163, fwapg#24's rebuild that places the Nechako Reservoir; 7c30f58 before, which `data/checks/departure_pcic_20260717.txt` still names) and the report carries the run's fingerprint beside it, which must equal the run's row in `pcic.runs`.
- `scripts/segment_output.R` (#57): both estimates on every FWA segment, per basin under `data/wb/<key>/fit_<release>/segment/`, as `linear_feature_id, month, runoff_mm, q_m3s, coverage, source, period, pick`. The balance reaches a segment through `fwa_streams_watersheds_lut`. `pick` is `wet_source_pick()`: routed PCIC unless its annual flow is under `routed_far_low` (0.2) of the balance's, except off a watershed's own line (`routed_own_line_sql`: side channels, and connectors sitting in another stream's watershed), where the lut gives a segment another line's balance and routed is kept (its `runoff_mm` is NA there). Report: `data/checks/segment_output_<release>.txt`. Run it on the machine with the full province run, with `WET_FWAPG_COMMIT` set as for `pcic_routed_compare.R`; it refuses a routed table other than the tracked routed report's.
- `scripts/segment_daily_output.R` (#99): the same segments and sources on the 365 days of a common year (29 February folded into 28 February), per watershed group under `<fit>/segment_daily/`, as `linear_feature_id, doy, runoff_mm, q_m3s, coverage, source, period, pick`. The balance's days are its published months laid on the fit's daily shape (`wet_shape_daily()`, `shape_daily.rds`), so a month's days average to it; routed PCIC's are routed day by day from fwapg's `pcic.subbasin_daily` and `pcic.segment_weights` (`wet:::wet_routed_days()`, read by `routed_daily_inputs()`), clamped and rounded to 5 decimals as fwapg makes its months, so they need not average to the published month. It refuses unless the routed months rebuilt from the days are fwapg's (a rounding tie aside) and the balance's days average to its months. `pick`, `coverage` and `period` are the monthly rows'. Report: `data/checks/segment_daily_output_<release>.txt`. Run it after `segment_output.R`, with that report committed.

Publishing (#7): `scripts/discharge_publish.R` turns the segment table and the balance output into `s3://fresh-bc/discharge/fwa/v1/`. It builds the local tree, its `manifest.json` and the report `data/checks/discharge_publish_<release>.txt` by default; `WET_PUBLISH=1` uploads the built tree, verifies it anonymously, and then rewrites the report's live-build line itself (#117), so no BUILD follows an upload: commit the report it leaves modified. Each part is conformed to its crate schema (`crate::crt_schema_conform(df, "nge", "discharge/fwa/v1/segment_monthly")`, crate#31; `segment_daily`, crate#33). The manifest's `wet_balance` description and the `fit/` samples' description state that the zone adjustment is blended across zone lines and the band's width, `wet_zone_band_km`, read under the run's `zone_dist.txt` stamp (#263). Monthly parts hold one drainage; daily parts (`segment_daily`, #99) one watershed group (`part-<GROUP>.parquet`), each under S3's 5 GB single PUT. PUBLISH skips a part whose live object's ETag is already its md5. The build refuses a segment table whose code changed since its report's commit. It then reads every written part back and compares it, value by value, with what it was built from (#64, `wet_values_compare()`): routed months 1–12 with fwapg's table, routed month 0 with the mean of its twelve months, the routed total with the table's fingerprint, the balance with the fit's `output/` through the lut, `q_m3s`, `runoff_mm`, `coverage` and `pick` with the segment table, and the watershed parts' `q_m3s` with `output/`; the daily routed days routed again by another path (equal after rounding, a tie aside), the daily balance made again from `output/` and the shape, its months with the segment parts, and four daily columns with the daily table. The report gives compared, differing and largest difference for each, how many parts are byte-identical to the live manifest's, and the digest of its own tree's parts and of the live ones (`wet_catalog_digest()`, #94); PUBLISH uploads a tree only under a committed report naming that tree's digest. Beside the parts the build writes `receipt.json` (crate's provenance receipt, declared in `inst/receipt/discharge_fwa_v1.yaml`; beside the manifest, not in its place, #161) and `fit/` (`fits.rds` and each group's sample as parquet, #160), both listed in the manifest (`wet_catalog()` attributes `receipt` and `fit`) and given their own report lines; the parts' digest stays parts-only. Readers use `wet_catalog()` (the manifest; the bucket allows no listing; `tree = "discharge"`, `"air_temperature"` or `"catchment"` names a published tree), `wet_catalog_verify()` (each part's size and ETag against the manifest) and `wet_catalog_digest()` (one md5 over the parts), exported since #363, and `wet_db_load()`, which writes one scenario to Postgres `discharge.fwa_v1_segment_monthly` and records each loaded part in `discharge.wet_load` (#88; the table comment, which link parses, is unchanged); fresh joins `month = 0 AND pick` from it. `wet_segment_monthly()` (#59) reads flow per segment and source in `wet_station_monthly()`'s shape (`linear_feature_id, month, q_m3s, source`; a missing segment is 13 NA rows): from that table given `conn`, from the parts through duckdb without (`groups` keeps it to seconds), or with `from = "fwapg"` from fwapg's routed table, which `pcic_routed_compare.R` scores before a publish (`routed_annual()`). Its internal `wet_segment_sources()` is the one source → table lookup. `wet_segment_daily()` (#99) reads `segment_daily` the same way (`doy` 1–365, 365 NA rows for a missing segment; from the parts it needs `groups` and opens only those groups' parts), and `wet_db_load(doys =, groups =)` loads a subset of it. `wet_flow_window()` turns monthly or daily means into mean flow over month-day windows, with `basis` saying which. One dataset ID (`<variable>/<network>/<version>/<unit>_<timebase>`) names the S3 prefix, the crate schema and the table, and the Hive keys are `scenario` / `forcing` / `source`: `research/discharge_publish.md`.

Air temperature on segments (#216, move 21): `scripts/air_publish.R` (BUILD by default, `WET_PUBLISH=1` uploads under a committed report naming the tree's digest, refused if a file in `air_code_files` changed since the build's commit; `tests/testthat/test-air_publish_lib.R` derives that list from the scripts' calls) builds `air_temperature/fwa/v1` under `<WET_DATA_ROOT>/publish/`: `segment_cell` (every segment of `fwa_stream_networks_sp`, one part per watershed group, its cell from `wet:::wet_air_cells()`, which is `cd::cd_extract_daily()` for one day, `wet_air_mask_day` 2025-01-01, at the segment's midpoint, taken to degrees by the catchment tree's pinned datum step, `trait_point_pipeline`, which the build sources from `scripts/segment_traits_lib.R`, so an edit to that file stales both trees, #296; `cell_status` own, moved, no_data or outside; `cell_id` numbers the cell on the regular 0.1° ERA5-Land grid, not cd's box) and `cell_daily` (each used cell's tmean, tmax and tmin per local day, one part per year from 1950, values as 4-byte floats). The build's checks read the written parts and do not pass through the code that made them (cells from the point, the grid and cd's rule on the mask; the point recomputed with sf at a seeded 2,000 segments; completeness; every value against the cube read with terra); its report is `data/checks/air_publish_2025.txt`, and `scripts/air_station_check.R` writes `data/checks/air_station_check_2025.txt` (the series through the tree equals cd at each placed archive station's segment point; stations whose own point is in another cell are listed). `scripts/air_point_compare.R <set-aside manifest.json>` (#296) writes `data/checks/air_point_compare_2025.txt`, what pinning the point moved between the build before the pin (set aside, held to its committed digest) and the build after, segment by segment; it reruns only while that copy exists. `scripts/segment_point_trees.R` (#308) reads the published `segment_cell` and the catchment tree's `segment_traits` through `wet_catalog()` and duckdb, each tree's parts digest held to the live build its tracked report names (read at HEAD, refused if it holds a FAIL), and counts the segments in one tree only, the changed watershed groups and the points that differ (`apc_trees()` in `scripts/air_point_compare_lib.R`); it writes `data/checks/segment_point_trees.txt` before it exits non-zero on any difference, byte-identical on a rerun, and sits in neither tree's code list. `wet_air_daily()` reads a segment's days through duckdb in `wet_temp_fill()`'s `air` shape; `wet_db_load()` refuses the air tree; `wet_catalog()` reads either tree, and `wet_receipt_write()` takes its declaration (`inst/receipt/<id>.yaml`) and summary from the tree's ID. The bundled example tree is `inst/air/` (`data-raw/air_example_data.R`, on a masked copy of cd's example cube, `tests/testthat/helper-air.R`). Schemas: crate 0.22.0 (`nge/air_temperature/fwa/v1/*`, and crate's `date` type). Cell elevation waits on cd#161 (#246). Findings: `research/air_temperature_segments.md`.

Catchment traits on segments (#249, #270, move 32): `scripts/segment_traits.R` (BUILD by default, `WET_PUBLISH=1` uploads under a committed report naming the tree's digest, refused if a file in `trait_code_files` changed since the build's commit; `tests/testthat/test-segment_traits_lib.R` derives that list from the scripts' calls and `tb_take()` file arguments) builds `catchment/fwa/v1` under `<WET_DATA_ROOT>/publish/`: one dataset, `segment_traits` (every segment of `fwa_stream_networks_sp`, one part per watershed group), carrying the whole-station baseline's eight traits (`tb_traits`) read by the station recipe at the polygon `fwa_streams_watersheds_lut` gives the segment, `bc_fraction`, `coverage`, `trait_status` (first match: `no_watershed`, traits null; `other_line`; `partial`, under 0.95; `no_value`; `own`) and the segment's midpoint in degrees (half its length in BC Albers, then EPSG:1188's no-shift step pinned as `trait_point_pipeline`, since PostGIS left alone applies the US Washington–Oregon HARN grid south of about 49.5° N, #283; the air build reads the same constant, #296; the lib's header and the comment on the constant say so, and an edit to the file stales both trees, which `trait_code_files` and `air_code_files` both list). `scripts/segment_traits_lib.R` (`trait_*`) holds the per-basin accumulation (`trait_ws()`, glacier and lake cover by `wet_upstream_sums()` with irregular pairs), the status rule, the tolerances (`trait_tol`), conform and part writer, and the checks, which read the written parts: the frame's 209 stations at `trait_tol`, every row's status recomputed by the rule restated from the lookup and the upstream files (its shares held to them), cover by the stations' pairwise sum at a seeded sample in every basin, and the midpoint recomputed with sf (`trait_check_points()`, which counts a missing or NA point once, #308). It needs the full province run (refused on a reduced bundle), the frame and both caches it names under `WET_DATA_ROOT`, a released crate holding the schema (0.24.0, `nge/catchment/fwa/v1/segment_traits`) and an fwapg with the main-flow tree. Report `data/checks/segment_traits_<province run key>.txt`, byte-identical on a rerun at one commit; receipt declaration `inst/receipt/catchment_fwa_v1.yaml`. `wet_segment_traits(segments, groups)` reads it through duckdb (a missing segment is a row of `NA`); its example lays out a tree from `inst/extdata/traits_example.csv` (`data-raw/traits_example_data.R`) in a temporary directory, since the keys are too long for a bundled tree. `wet_db_load(conn, catalog, "catchment/fwa/v1/segment_traits", groups = )` loads it into `catchment.fwa_v1_segment_traits`, keyed on `(scenario, forcing, source, linear_feature_id)` with no time column (`wet_timebase()`'s one no-time case, by the unit word `segment_traits`), each loaded part recorded in `catchment.wet_load`; a group load holds only those groups (#274). Findings: `research/catchment_traits_segments.md`.

Station flow departure (#25): `wet_station_daily()` (HYDAT, then water-temp-bc provisional, then real-time, each continuing the one before per station; a provincial non-integrated station number, `08EE0001`, is read from the province's hourly files instead, #142, and a Water Tool gauge's, `HRB3142`, from the Tool's daily files, #144, where a Tool gauge at a provincial site also continues that station's record before it begins) → `wet_window_stats()` (per-year statistics over month-day windows, in cd's long format) → cd's `cd_baseline()`/`cd_anomaly()`/`cd_trend()`, one station per call. `scripts/station_departure.R` runs it for real-time stations; limits (ice, provisional winters, seasonal-gauge baselines) are in `research/station_flow_departure.md`. At an ungauged or short-record site (#120, Maxan Creek), `wet_window_extend()` extends a short record's window statistics from the nearest covering donors (OLS ships under #120's rule, registered in the header of `scripts/departure_pilot.R`, retired in #146) and `wet_departure_carry()` carries donors' log departures from their own 1981–2010 means; the pilot's report is `data/checks/departure_pilot_20260717.txt`, and #122 inherits its usable threshold (median held-out NSE ≥ 0.5). #121 regressed the pilot's series on each year's ERA5-Land peak snow water equivalent and 50 % melt date over the gauge's watershed, from `wet_snow_annual()` (cd's annual snow layers over one watershed's dissolved polygons; its example reads Maxan's bundle in `inst/extdata/snow_pilot/`, built by `data-raw/snow_pilot_data.R`); report `data/checks/departure_snow_20260717.txt`. Both pilot scripts were retired in #146, once Maxan ran from the site table (below); their two reports stay as #120's and #121's record, and `scripts/departure_site.R maxan` and `scripts/departure_site_snow.R maxan` must reproduce them. `scripts/departure_pcic.R` (#122) scores, under the rule in its header, donors weighted by distance or by PCIC's modelled covariance (`wet_departure_carry(weights =, modelled =)`), PCIC's own per-year departures and a blend, held out at the calibration gauges PCIC covers, 1951–2012; it routes PCIC's per-year sub-basin days (fwapg#42's `pcic.subbasin_days.<model>_<scenario>.<year>.parquet` under `WET_PCIC_YEARS`, each file held to `pcic.series`) to each gauge's segment with `wet_routed_years()`, and names both fwapg commits (`WET_FWAPG_COMMIT` for the Postgres tables, `pcic.series.commit` for the files); report `data/checks/departure_pcic_20260717.txt`. It shipped `covariance_pick` donors (the 5 of the 15 nearest whose modelled years correlate best; median held-out NSE 0.72 against distance's 0.67), and donors over PCIC alone (0.48) and the blend (0.71), so PCIC's years choose donors and carry no departures themselves (`research/pcic_hydrology.md`). The vignette `vignettes/flow-departure-normal.Rmd` (#27; `station-flow.Rmd` until #145, its address redirected by `_pkgdown.yml`'s `redirects:`) shows the same path on 08EE013 and 08EE003 in the chinook migration and spawning windows (fry migration falls within them), 2016–2025 against 1981–2010 (#152; 1981–2010 cited as a WMO standard normal and the period wet's published flows are normals of), with the change in each window's mean flow (its resampled range covers 83–87 % at those years, under #152's 0.87 bar, `scripts/departure_interval_coverage.R` → `data/checks/departure_interval_coverage.txt`, so no count rests on it), from data that `data-raw/station_vignette_data.R` (daily series) and `data-raw/station_vignette_map.R` (map layers) bundle in `inst/vignette-data/`; colours come from the gq registry `inst/cartography/wet_station.csv`.

Chinook pilots beyond Maxan (#126): `scripts/departure_sites.csv` holds one row per place (target station, or an ungauged stream's blue line and mouth; donor box; the watershed groups whose cited Chinook windows it runs under, from `inst/vignette-data/life_history_<group>.csv`, which `data-raw/life_history_data.R` writes beside the BULK file: BULK at every site, and since #187 each site's own group too, MORR at Gosnell, UFRA at Swift and COTR at Naver; that script reads knowledge's table at a later commit than `data-raw/station_vignette_data.R`'s BULK pin, and `lh_pin_guard()` stops it unless every BULK and MORR window is unchanged between the two), read through `scripts/departure_site_lib.R` (`site_get()`, `site_windows()`). `scripts/departure_site.R <site>` is #120's pilot taken over per site, with the extension fixed at OLS and the carry at inverse distance (the race and #120's pick are reported, deciding nothing), plus a 90 % interval on the carried change; since #147 a section 6 scores #122's `covariance_pick` against distance at the box's PCIC-covered gauges and ships it where it wins under the rule in its header (Maxan, Naver and Gosnell, under every window set; distance at Swift, under both), the article carrying the shipped route; and since #152 a section 5: both routes' change from 1951–1980 to 2016–2025, each interval's coverage measured on simulated no-change series (the article calls a change interval a 90 % range only where every coverage it draws on is at least 0.87), and the gauges the 1951–1980 years rest on; the snow script adds snow over the same periods; at an ungauged site only carried departures run, on the published `segment_daily` normal at the mouth segment, with that normal's error at the box gauges. `scripts/departure_site_snow.R <site>` is #121's regression taken over the same way. Both refuse a `maxan` run under the BULK windows whose report does not reproduce the tracked pilot or snow report, table row by table row at the printed precision (`site_parity_pilot()`, `site_parity_snow()` in `scripts/departure_site_lib.R`; `tests/testthat/test-departure_site_parity.R` holds the tracked site reports to them, #146). Reports: `data/checks/departure_site[_snow]_<site>_<group>_20260717.txt`; the targets' Chinook use: `scripts/chinook_sites_use.R` → `data/checks/chinook_sites_use.txt` (NuSEDS, provincial observations). The comparison article `vignettes/articles/flow-change-sparse-gauges.Rmd` ("Rebuilding Stream Flow History Where Gauges Are Few" since #152, built for the site only; 1951–1980 against 2016–2025, with the lowest seven-day flow and snow at the measured snow gauges; the measured article's title is "Measured Stream Flow Against Its 1981–2010 Normal: Two Long-Record Gauges") is listed in the Articles menu in place of the Maxan article, which moved to `_pkgdown.yml`'s `internal` section (still built at its URL, in neither the index nor the navbar), from `data-raw/chinook_sites_data.R` (every number held to its report line) and `data-raw/chinook_sites_map.R`. Since #146 Maxan's short-record article, its data and map scripts and `scripts/departure_pcic.R`'s box also come from its row. `scripts/departure_donors.R` (#211, #202) tests the natural stations outside HYDAT as donors under the rule in `scripts/departure_donors_rule.R` (registered at a7455e45 before the script existed; the script refuses another version, and `tests/testthat/test-departure_donors_rule.R` tests its functions through the real `wet_window_extend()` and `wet_departure_carry()`): the 1981–2010 mean of each station with at least 3 complete window-years through 2024 estimated by OLS extension from HYDAT gauges, the carry with and without them held out at every natural HYDAT gauge in its own box's departure pool, a box of #126's size centred on it; it asserts its pools at 08KA012 and 08KE014 equal the Swift and Naver reports'. They made the carried migration-window departure worse (median paired difference in RMSE +0.032 leave-one-gauge-out, +0.015 leak-free), so donor selection stays HYDAT-only. Report `data/checks/departure_donors_20260717_20261028.txt`, byte-identical on a rerun from its cache under `<WET_DATA_ROOT>/departure_donors/` (keyed on the release, snapshot, rule, script, windows, station registries and wet's R code, not fwapg or installed packages: remove it after either changes). Results: `research/chinook_sites.md`.

Station water temperature (#36): `wet_temp_daily()` (water-temp-bc `canonical/Parameter=5/`, readings in −1…35 °C, local-standard-time days with readings in at least 20 hours, mean of hourly means, both taken as ordered aggregates so two reads are identical, #224) → `wet_window_stats(level_anomaly = "absolute", unit = "degC")` → cd, against 2016–2025, never 1981–2010. `scripts/temp_coverage.R` writes the coverage behind that baseline; the rest is in `research/station_water_temperature.md`.

Small-stream logger records (#235, #215): an id in a logger registry goes from `wet_temp_daily()` to the internal `wet_logger_daily()`; every other id goes to the ECCC query unchanged (`sources = c("provisional", names(wet_logger_versions))`). A series is a published package pinned at one version, `wet_logger_versions` (`nhg = "15053907"`, UNBC's Nechako loggers on Zenodo, CC BY 4.0; `ubr = "20261204"`, DFO's Upper Bulkley loggers on the Skeena Salmon Data Catalogue, ODC PDDL, the date of the fetch): the tracked manifest `inst/extdata/temp_loggers/<series>_<version>.csv` (`file, bytes, md5, url, fetch`, its zip members listed with their md5s) and the registry `<series>_<version>_sites.csv` (id `<SERIES>_<holder's code>`, `clock_offset`, `day_offset`, `subdrainage` and `nearest_hydat` from the nearest HYDAT station, `nearest_eccc`, the earlier record's file), both written by the series' pin, `data-raw/temp_loggers_<series>.R` (`WET_BACKUP=1` backs the files up to `s3://fresh-bc/temp_loggers/<series>/<version>/`). `wet:::wet_logger()` keeps the files in `tools::R_user_dir("wet", "cache")/temp_loggers/<series>/<version>/` and fetches a missing one only where `fetch` is TRUE; a series whose host refuses agents is pinned with `fetch = FALSE` (#251). The Upper Bulkley catalogue's robots.txt refuses AI agents by name, so `Rscript data-raw/temp_loggers_ubr.R fetch` is run once by a person from their own shell (it refuses under `CLAUDECODE` or `AI_AGENT`; its log under `data/logs/269/`), and agent sessions read only the cache; with no argument the script pins from the cache: the manifest, the registry (ids drop characters outside 0-9A-Z, `wet_logger_id()`), and `ubr_<version>_clock.csv`, because the holder's aggregated file keeps each raw export's wall clock and the clock changes between deployments (Pacific local time, or fixed UTC-7 or UTC-8): each raw export is settled from its stamps at the clock changes, then its stated zone, then readings it shares with an overlapping export, and the reader puts readings in UTC through the table (`wet_logger_clock()`, Pacific daylight time by the 2007 rule written out in `wet_logger_pacific()`), so the registry's `clock_offset` is 0. A registry `member` without `/` is a top-level file holding every site, read once per call (`wet_logger_site_readings()`). Logger days follow the archive's rules with three logger rules set among them, in order: stuck runs over `wet_logger_stuck_h`, the hour rule, deployment ends, air days over `wet_logger_air_c`, measured by `scripts/temp_logger_thresholds.R` → `data/checks/temp_logger_thresholds.txt` under the owner's rule and its Amendment 1 (the ECCC reference screened of its own faulty sensors first) and registered in `research/station_water_temperature.md` ("Logger records"); a test holds the constants to the report. `scripts/temp_loggers.R place` writes `<series>_<version>_placement.csv` once (named stream, else nearest within 100 m; a site in the script's `checked` takes the segment read off the atlas by hand instead, or none; main-flow tree segment; refuses without the tree table), and `scripts/temp_loggers.R [nhg|ubr]` → `data/checks/temp_loggers_<series>_<version>.txt` reports drops by rule beside the holder's flags, the two Nechako records compared (a series whose registry names an earlier record), the clock table's runs, placed and left-out readings and the by-site files compared (a series with a clock table), placement and the growing seasons per site, byte-identical on a rerun. A logger pools in `wet_temp_fill()` through its registry's `subdrainage`, not its id. Morice is #252, the baseline on the logger pool #253; findings for both series in `research/station_water_temperature.md`.

Gap-filled water temperature and GSDD (#40): `wet_temp_fill(temp, air, pool)` (air from `cd::cd_extract_daily()`; open-loop air2stream `S` fitted by least squares, plus an AR(1) departure in a Kalman smoother that carries each station's observations across a gap from both ends and adds its pool's shared daily error) → `wet_temp_gsdd()` (`gsdd::gsdd()` per station-year in `wet_window_stats()`'s long format, with `frac_filled`). Pool by WSC sub-drainage (`substr(station_number, 1, 3)`, or a logger registry's `subdrainage`); a seasonal logger needs `from`/`to` over March–November. `screen = TRUE` (the default, #222) drops the last observed day before a gap of 3 or more missing days, or the first after it, when its one-day change in departure from open-loop air2stream is beyond 4 of the station's spread while the pool's peers observed on those two days moved a median of under 1 of theirs (a day with no peer is kept), fits that station again without it (unless that leaves it short of `min_days`, the rule's Amendment 1), returns every observed row (a dropped day filled where `from`/`to` reach it, as read where they do not) and lists it in the attribute `screened`; the rule is `scripts/temp_edge_rule.R`, registered at e9ed8b02 before any screened score, Amendment 1 at 147e69e1 (the owner's constants; a reference flagger the package's `wet_fill_flags()` is tested against, and `te_verdict()`), and `scripts/temp_edge_screen.R` → `data/checks/temp_edge_screen.txt` describes the edges rule-free from `wet:::wet_fill_edges()`. `scripts/temp_fill_validate.R` scores held-out seasons and gaps at every station under a rule pre-registered in the #40 archive, with and without the screen (the screen's verdict sets its default; `full` is the arm that ships), on the archive read once on `fill_read_date` into `data/temp_fill/water_2002_2025_<date>.rds` and `air_2002_2025_<date>_cd<version>.rds` (scores `validate_scores_<date>.rds`): `fill_files()` names the two caches, `fill_read()` writes an absent one on the read date only, and `fill_load()` reads them; `fill_inputs()` is the three in turn, and the whole-station baseline's frame, recovery and scoring scripts and `scripts/temp_fill_parity.R` take `fill_files()` and `fill_load()` alone, each report naming the two files and their md5s (#276). The October caches without a date are read by nothing since #276; `scripts/temp_fill_parity.R` compares GSDD with the Skeena network model (`hill_etal2025Spatialstream`). Method and results: `research/station_temperature_fill.md`.

Water temperature where there is no record (#213): a whole station is held out and its air2stream parameters predicted from catchment traits, under a rule registered in the header of `scripts/temp_baseline.R` at 914259d6 before any real score (thresholds the owner's; Amendment 1, also before any score, in the same header; `scripts/temp_baseline_rule.R` holds the verdict, `tb_verdict()`). The frame, recovery and scores read `scripts/temp_fill_validate.R`'s caches as read on its `fill_read_date` (`fill_files()` and `fill_load()`, taken by `parse()`; in the two scoring scripts inside `tb_code_load()`, so `scripts/temp_fill_validate.R` is in `tb_code_files`, whose scripts a test derives from what the scoring scripts source and take, and whose `R/` files another holds to every wet object they reach), never the archive or the cube. Run in this order:
- `scripts/temp_baseline_traits.R`: the holdout frame. The truth stations of `scripts/temp_fill_validate.R` snapped with `wet_station_snap()`, their upstream traits (the province run's `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`; log10 area; glacier cover by `scripts/wb_small_basin.R`'s query, taken by `parse()`; lake and reservoir cover by the same recipe, cached under `data/temp_baseline/`), `wet_cv_folds()`'s folds, the stations upstream or downstream of each, HYDAT's regulation flag and each station's own fit. It needs the province run's upstream means for the stations' watersheds: run it where the full run is, or on a bundle cut to the watersheds it lists when it stops. Report `data/checks/temp_baseline_frame.txt` names the frame (`data/temp_baseline/frame_<key>.rds`) and every dropped station with its reason. `scripts/temp_baseline_frame_compare.R <old key>` compares a rebuilt frame with an older one: at the stations both keep, every `stations` column but `nesting`, `leak_up`, `leak_down` and `n_years` and the related pairs must be identical, and the own fits' movement is reported (#276). `scripts/temp_baseline_own_line.R` → `data/checks/temp_baseline_own_line.txt` (#351, the record of frame `df0de9be8a`, outside every code list) measures the three gauges whose segment is off its watershed's own line (08KH006, 08MH141, 08NM050): the river's own segment by `own_line_pick()`, and both pools' scores with them there and dropped.
- `scripts/temp_baseline_recover.R`: every candidate on stations simulated from known trait-to-parameter relationships with a part shared along the stream network, and five end-to-end sets through the fit and the GSDD scoring. Its leak-free check must pass and must be shown able to fail: replacing the held-out station's network part alone changes no candidate's leak-free error, and does change the nearest-stations mean's under three pools known to leak (blocked CV, and pools that remove only upstream or only downstream neighbours). The run removes its tracked report when it starts and writes one, PASS or FAIL, when it finishes. Report `data/checks/temp_baseline_recover.txt` names the frame and the code: one md5 over the lib, the rule, the recovery and scoring scripts and the code they call (`tb_code_files`), from `tb_code_load()`, which stops if a file moves while it loads them.
- `scripts/temp_baseline.R`: the real scores, refused unless the recovery report is HEAD's copy (`tb_committed()`), says PASS twice and names the code as loaded and the frame as it stands (`tb_frame_key()`, over every field the frame holds, recomputed on every read), checked by `tb_recovery_first()`. The header's Amendment 2 records that this guard grew in code review, after the scores, with no score moved. Candidates `mean`, `regression` and `donor` (`scripts/temp_baseline_lib.R`, `tb_predict()`) predict theta = (`a1/a3`, `a2/a3`, `qlogis(a3)`) in blocked CV and in the leak-free pool; each run is open-loop air2stream on the station's own air, scored on daily RMSE and GSDD against the station's own parameters. Report `data/checks/temp_baseline.txt`; scores in `data/temp_baseline/scores_<key>.rds`, which network kriging (#223) is scored against under the same rule.
- `scripts/temp_baseline_loggers.R` (#253), after the three: the baseline's candidates, trained on the gauge frame alone, scored at the logger sites of `wet_logger_versions` under the rule registered in `scripts/temp_baseline_loggers_rule.R` at 20845f71 (the script refuses another version, and the rule fixes its inputs: the series' md5, the gauge frame, the gauges' air, cd's and gsdd's versions). Sites are left out when unplaced, beside a kept gauge (0.5 km), off the traits, or with too few days or no complete season; a site's fold is its `nearest_hydat`'s; the gauge score holds where the two pools' statistics are within 50 °C-days in both pools. It needs the gauge scores and recovery report as committed, fwapg and the province run's upstream means for the sites' watersheds. `scripts/temp_baseline_loggers_lib.R` (`tbl_*`) holds its functions and its own code list, `tbl_code_files`, derived by test; it edits nothing in `tb_code_files`, so a change to it does not stale the gauge scores. Inputs and scores are cached under `data/temp_baseline/loggers/`; report `data/checks/temp_baseline_loggers.txt`, byte-identical on a rerun. The sites are outside the gauge network, mostly on mid-sized streams, none on order 1 or 2. A newer series, frame or cube is an amendment to the rule, not a rerun.
Any change to a file `tb_code_md5()` names stales the recovery report: rerun the recovery, commit it, then score. Findings: `research/station_temperature_fill.md`.

The fill and the baseline read against Bayesian practice (#218): `research/temperature_bayesian_alignment.md` gives each modelling choice its line and a verdict, and `scripts/temperature_bayesian_alignment_check.R` holds every quote to its printed page (the group library's PDFs under `ZOTERO_DIR`, and `pdftotext`; without them it checks the rest, prints QUOTES NOT CHECKED and exits 2), every row to the line its anchor stands on, every formal with a default and top-level numeric constant in the scope to a row, and every figure with a unit to its source; it writes `data/checks/temperature_bayesian_alignment_<yyyymmdd>.txt` when run on that file with no `MD=`. A change to any file in its `scope` or `choices` (the fill, `wet_temp_gsdd()`, the baseline scripts, the logger pool's among them, `scripts/temp_fill_validate.R`, `share_related()`) reruns it and updates the rows it moves.

The vignette `vignettes/segment-discharge.Rmd` (#28, #39, #64, simplified in #71; `vignettes/monthly-flow.Rmd` (#65) merged into it in #149, its address redirected by `_pkgdown.yml`'s `redirects:`) answers the reader's questions in order: what the published product is (a province map of the source `pick` takes on main-flow rivers of order 5 and up, with the Liard labelled, the three datasets, and the two sources over 1981–2010, routed PCIC described at a high level with its model papers and the fork's notes cited), which value to use (`pick`: its rule, why a default exists, the province shares), how to read it (`wet_segment_monthly()` and `wet_segment_daily()` for one segment, #59, a duckdb read of one group's `pick` that runs `INSTALL httpfs`, then `wet_db_load()`), what a year looks like (both sources' hydrographs at three Bulkley gauges, 08EE013, 08EE003 and 08EE004, with the chinook life history timing windows), how good it is (one table of yearly and monthly scores: routed PCIC as published and the balance held out on the 283 gauges where routed PCIC has flow and the segment carries at least a fifth of the gauge's flow, and the balance on all 315, with the monthly error by month as a figure and one bullet per weakness), flow in a timing window, from months or from days (the gauge's own monthly means against its days as the cost of reading a window from months, and each source from its published months and days, `wet_flow_window()` with `basis`; #107), and its limits (the gate's four held-out MAEs and the blending band from the segment bundle's `provenance`, #291). It gives no advice beyond what `pick` does. It reads `inst/vignette-data/segment_values.rds`, built by `data-raw/segment_vignette_data.R`, which runs the article's group recipe from the committed `.Rmd` and refuses unless it returns BULK's month-0 picks as read part by part (#74), reads routed annual values at the gauges from the published parts (the live manifest, over httpfs) and refuses to write unless each equals fwapg's routed mean of twelve months, takes the province's pick counts from the tracked segment report the publish build read (identical to its copy at the build's commit, so a rerun that leaves every part identical needs no republish, #93) held to the live build's reader counts and fwapg, and refuses unless the tracked publish report fails no check and names the live build with all its parts byte-identical (its tree digest and live-build digest both the live parts'), and for a fit made under other scoring code, a routed table or fwapg commit (`WET_FWAPG_COMMIT`) other than the tracked routed report's, or uncommitted `R/`, `scripts/`, `data-raw/` or `data/checks/`. The bundles record the live build's receipt (`recipe_id`, #161), held equal across them. The province map's layers come from `data-raw/segment_vignette_map.R`, which reads every segment's pick from the same published build under the same guards and dissolves the drawn rivers by source (it also reads the BC Hydrologic Zones zip under `data/hydz/` for zone names), and colours from `inst/cartography/wet_segment.csv` (`pick_source`, `gauge`, `segment_map`, `flow_source`) and `inst/cartography/wet_station.csv` (`hydrograph`). It also reads the BC outline in `station_map.rds`, the Bulkley gauges' days in `station_daily.rds` (both from `data-raw/station_vignette_*.R`), the Chinook windows in `life_history_bulk.csv` and `inst/vignette-data/monthly_values.rds` (and the three gauges' FWA catchments and points in `monthly_map.rds`, from `data-raw/monthly_vignette_map.R`, which guard the sentences on how the gauges nest and which way the Bulkley flows; the article draws no Bulkley map), built by `data-raw/monthly_vignette_data.R` under the same guards as the segment data (`scripts/vignette_data_lib.R`: clean tree, routed table = tracked routed report, live build = passing publish report, parts verified before and after the read). The bundle's days are checked as the publish checks them: routed PCIC routed again from the run's `pcic.subbasin_daily` and `pcic.segment_weights` on only the sub-basins the three weights name (fingerprint held to the tracked daily report, the publish's tie rule), the balance made again from its published months and `shape_daily.rds`, and each month's day mean held to the published month. The held-out monthly balance is the one `wb_validate.R` stored with the fit (`cv_ann`, `cv_share`, #68, #77), refused unless its observed values equal the calibration stations' and its months, scored again, give the stored per-station scores. A reduced fit bundle keeps month 0 only in `output/` and upstream predictors only for gauged watersheds, so the balance's months are recomputed where it can and otherwise rest on the publish report. The setup refuses unless both bundles name one published build, read date, fit and routed run. The articles carry #110's writing convention (software in code font and linked, no issue pointers or dated words in prose, and a closing "Software and citation" section: segment-discharge, flow-departure-normal and flow-change-sparse-gauges cite every package their code, recipes and output format use inline, author-year, from a `.bib` beside the article through pandoc, and print `citation("wet")`; each `.bib` is written by `data-raw/vignette_bib.R <article>` (#145, #152: each package's own first `citation()` entry, literature from the Zotero group library through rbbt and Better BibTeX, stopping on a key neither returns; a fork's `/tree/<branch>` url names the branch in the title), and the stored short-record-flow's package lines still come from the internal `wet_software_cite()`; the word caps of segment-discharge (2,000 words), flow-departure-normal (750), flow-change-sparse-gauges (1,253) and short-record-flow count body prose up to that section).

The vignette `vignettes/short-record-flow.Rmd` (#130; unlisted on the site since #126, its story carried at four streams by the comparison article) asks how Chinook-window flow has changed at Maxan Creek (08EE018), measured for five summers: its record filled from nearby gauges (the pilot's extension, with its 90 % range), the change from 1931–1980 to 2011–2024 in three window statistics, the two routes' held-out scores per window, and, in prose, how the window flows follow each year's snow at Maxan, Buck Creek and the Bulkley near Houston. It reads `inst/vignette-data/short_record_values.rds`, built by `data-raw/short_record_vignette_data.R` from the series `scripts/departure_site.R maxan` and `scripts/departure_site_snow.R maxan` save after their reports (BULK windows; the target and snow gauges from Maxan's site row, which the bundle carries as `site` for the map script and the article, #146): it refuses a series file made by another script version, release or site and an uncommitted `R/`, `scripts/`, `data-raw/` or `data/checks/` (`vd_commit()`), and holds every value it reads from those series files to its line in the tracked Maxan site or site snow report (each of which reproduces #120's or #121's), reading the held-out scores from those lines (gauge names, areas and roles come from HYDAT and the series). Map layers (with Foxy Creek, Maxan's tributary, drawn and labelled) come from `data-raw/short_record_vignette_map.R` (`scripts/vignette_map_lib.R`), and colours from `inst/cartography/wet_station.csv` (`short_record_map`, `short_record_series`).

The article `vignettes/articles/segment-temperature.Rmd` (#220; "Stream Temperature per Segment: How We Get There", listed in the Articles menu, the twin of `segment-discharge` at one address revised in place) opens by saying `wet` gives water temperature at a few hundred stations and the article is about getting it to every reach, and shows how it gets there in four figures: one station's year with its gap filled and degree days adding up, the Bulkley's network with its eleven temperature stations, the chain from stations to every reach, and the whole-station holdout as a sketch on a made-up network (the baseline's two trait predictions, #213, and kriging on the network beside them, #223). It carries no checklist and no PCIC scores: the chain's colours say where each piece stands (since #326 every input to the network model is in place, discharge at every reach among them), the baseline's errors (own parameters, traits, the population mean, rounded to 5) are read from its tracked report into the bundle, #214 is linked for what is done, and the page is revised when #223 and #219 have run. It reads `inst/vignette-data/temperature_values.rds`, built by `data-raw/temperature_vignette_data.R [basin]`, whose header holds the two rules written before the pick was computed: the basin (a whole basin the main-flow tree's network check ran clean on with the additive-function step, then the most temperature stations; a row of `scripts/temperature_basins.csv`, so another basin is a data edit) and the station-year (one gap of 7 to 45 days in an otherwise observed 1 March to 30 November, inside the growing season, nearest 30 days; 08EE012, Simpson Creek at the mouth, 2020, the only one of the Bulkley's eleven stations' years that qualifies, re-derived from the bundled candidate table by `tests/testthat/test-vignette_data.R`). The script fills the whole 08E pool with `wet_temp_fill()`, takes the season's dates from `gsdd::gss()` held to `wet_temp_gsdd()`'s value, runs the article's `recipe` chunk from the committed `.Rmd` and refuses unless it returns the picked year, refuses unless the fill's screen drops exactly the day before the picked gap (that reading is a sensor out of the water, drawn as an open circle), bundles the same fill with `screen = FALSE` beside it (keeping the reading adds 67 °C-days, #222), reads the baseline's scores from `data/checks/temp_baseline.txt` (`baseline`), and keeps the committed file when a rebuild is `identical()` to it, the commit, read date and versions aside (two reads of the archive agree since #224). The map layers, `temperature_map.rds`, come from `data-raw/temperature_vignette_map.R`, run after it: `vm_tree()` (`scripts/vignette_map_lib.R`) draws every stream order of the main-flow tree under a main stem's watershed code (52,293 segments, 393 KB at 200 m) and takes the basin from its fundamental watershed polygons, so it needs an fwapg with `whse_basemapping.fwa_stream_networks_mainflow_tree`, whose row count and an md5 of the basin's ids the bundle records. The chain's boxes and arrows are `inst/vignette-data/temperature_chain_nodes.csv` and `temperature_chain_edges.csv`, so a piece that lands changes a state there; colours come from `inst/cartography/wet_temperature.csv`; the word cap is 1,350 (1,200 until #326). Its prose is about the method: it assigns no piece to anyone (software and data are cited where they are used), gives sizes in place of reach and station counts that move, compares models with station records (never "scores" one against another), and leaves the method and the time step open; the map bundle records the thresholds its layers were drawn at (`drawn`), and the caption's 500 ha is held to it.

Every article's map layers come from `scripts/vignette_map_lib.R` (#155): lakes and stream segments through fresh's fetchers (`data-raw/` needs fresh; the build does not), every query and aggregate ordered on a unique key, simplified polygons normalised, and each bundle's provenance naming the PostGIS and sf GEOS that drew it. `vm_write()` compares a rebuild with the committed map layer by layer (`vm_compare()`: identical, identical after sorting, or the same features with different geometry and their Hausdorff distance) and leaves the file untouched when nothing changed; `WET_MAP_OUT_DIR` writes a rebuild elsewhere, for a comparison on another database.

Results, the ET experiment (#15) that chose the shipped AET, the MOD16 challenger (#18) that did not replace it, the refit (#43) and the snow predictors (#16): `research/water_balance_method.md` §0.

An upstream area read through `fwa_streams_watersheds_lut` is the area at the outlet of the segment's polygon. On 53,833 main-flow segments (1.2 %) that polygon is coded further down the river, so `log_area`, the balance's flow and routed `runoff_mm` there belong to another basin, nearly always a larger one, though `trait_status` reads `own` or `partial` (#364). The owner's rule (2026-12-22) gives those segments, and no others, the main-flow tree's `upstream_area_ha`; #373 (catchment tree) and #374 (flow tables) build it, and until they do the published numbers stand. Do not mend it with a running maximum.

fwapg's stored `fwa_watersheds_upstream_area` is a **stale snapshot**. Use accumulated area, except to reproduce fwapg's own numbers. See `research/fwapg_mad_method.md`.

## Function Prefix

All functions use the `wet_*` prefix with `noun_verb` naming (`wet_pcic_fetch`, not `wet_fetch_pcic`).

## Data Sources

- **PCIC** `hydro_model_out` over OPeNDAP at `services.pacificclimate.org` (the old `data.pacificclimate.org` host answers 301, so follow redirects). Historical run `TPS_gridded_obs_init` (PNWNAmet, VICGL-RGM, 1945–2012). Twelve CMIP5 runs (6 GCMs × RCP 4.5/8.5, VICGL, 1945–2099), all served on the standard calendar as far as read (HadGEM2-ES included, 2026-11-25). Coverage is Peace, Fraser and Columbia only. PCIC's robots.txt disallows `/data/` (this backend) and `/hydromosaic`, and PCIC gave no answer by mid-December 2026 on how it would like bulk reads done. Since #240 (the owner's decision 1a) `/hydromosaic` is read politely through `scripts/channel_scale_lib.R` (the channel-scale pilot alone keeps its own reader, with no switch, pacing or lock, because its tracked report names its commit): only under a script's fetch switch, one request at a time at least 10 s apart, a wait on every 429 and 503, the user agent `wet (+https://github.com/NewGraphEnvironment/wet)`, every request logged, and a lock so one such reader talks to PCIC at a time; how `/data/` is read in bulk (CMIP5 for #4) is settled when backlog move 25 is planned (#169, #315; `research/pcic_hydrology.md`, "Access and robots.txt").
- **PCIC channel-scale** (VIC-GL-Raven CMIP6, May 2026) at `services.pacificclimate.org/chyp`: as far as can be traced, hydromosaic's outlet series, which fwapg's crosswalk places on the FWA (the PNWNAmet run is routed PCIC). The pilot (#168, `scripts/channel_scale_pilot.R`, `research/pcic_channel_scale.md`) found the crosswalk reproduces PCIC's outlet series at every scored gauge with an outlet; at the scored gauges' outlets hydromosaic lists CMIP6 in every domain (9 GCMs, 8 on the coast, no TaiESM1); the CMIP6 runs' 1981–2010 flow passes its rule against PNWNAmet on the coast, Columbia and Peace but not the Fraser, so move 7 (#169) builds on CMIP6 routed outside the Fraser and CMIP5 gridded in it, scoring CMIP5 first. Move 7 registered both checks (`scripts/scenario_basis.R`: rule 4, what each CMIP6 run lacks; rule 5, CMIP5 in the Fraser); their runs wait on backlog move 25, which reads `/hydromosaic` through the shared reader and settles how `/data/` is read in bulk, and the scenario build stays with #4.
- **PCIC routed flow, historical** (hydromosaic, Raven over VIC-GL, PNWNAmet daily 1951–2012) on PCIC's own outlets, which cover the Fraser, Peace, Columbia, Kettle, Okanagan and most of the coast (only some segments on the outer islands), but not the Liard, the Yukon and Alsek headwaters or the Hay, and almost none of the Skagit. NewGraphEnvironment/fwapg#6 places them on the FWA as monthly flow per segment; since fwapg#25 they are in `pcic.discharge_monthly`, one run per `(model, scenario, period)` (1951–2012 and 1981–2010 for PNWNAmet), listed in `pcic.runs`, loaded by fwapg's `load/pcic_schema.sql`, `load/pcic.sql` and `load/pcic_run.sql` (psql and PostgreSQL 15 or later). wet reads the 1981–2010 run (#103; the 1951–2012 run until then). The frozen `whse_basemapping.fwa_stream_networks_discharge_monthly` is fwapg#31's to drop. No build commit is recorded; `scripts/pcic_routed_compare.R` (#58) scores the run.
- Time axis is "days since 1945-1-1", standard calendar: index = days since 1945-01-01. Grid is 0.0625°, lon −139.96875 + 0.0625·i, lat 41.09375 + 0.0625·j.
- Units are mm/day (packed shorts, fill −32767). Annual mm/yr = sum over the days of each year, then mean over years. That is cdo's `yearsum` then `timmean`, which is what fwapg does.
- **Station flow after HYDAT.** HYDAT's approved record lags by one to two years. ECCC real-time (`tidyhydat::realtime_ws()`) reaches back about 18 months, and GeoMet `hydrometric-realtime` only 30 days, so the two need not meet. water-temp-bc (`s3://water-temp-bc/data`, public) archives ECCC provisional data monthly: daily discharge (Parameter 6), sensor discharge (47) and water temperature (5). `canonical/` is now the one read path (water-temp-bc#19 closed): `canonical/Parameter=5/` alone holds hourly readings at 344 stations, 2002-04-30 to 2026-12-02 (read 2026-12-14, #313). Its `Date` is a TIMESTAMP WITH TIME ZONE, so duckdb's `year()` and friends on it need icu. `LOAD icu` explicitly before the first such query: in duckdb-r 1.5.2 and 1.5.6 the query that autoloads it can fail to bind, return a wrong value or abort R. `epoch_ms()` needs no icu (`research/station_water_temperature.md`, duckdb note).
- **NuSEDS** (DFO's escapement database): New Graph publishes the All Areas file, release 2026-06-01, as one table at `s3://fresh-bc/knowledge/nuseds/v1/nuseds_records.parquet` (manifest beside it, anonymous GetObject), read with duckdb over httpfs; read that rather than downloading DFO's zip (`scripts/chinook_sites_use.R` still reads the zip).
- **Station networks beyond HYDAT** (#123): two harvest candidates: the province's non-integrated hydrometric network (hourly CSVs, OGL-BC 2.0; harvested by #142, below) and the third-party gauge networks the BC Water Tool serves (harvested by #144, below; ratings not stated); the Columbia Basin Water Hub waits on a scripted reader, and the rest are test-only, no, or leads not yet read. Inventory, counts and each host's robots.txt: `research/station_sources.md`, from `scripts/station_sources_probe.R`.
- **The province's non-integrated discharge files** (#142): read from one pinned snapshot (`wet_bcenv_snapshot`, 20261028, the survey's), whose files' sizes and md5s are tracked in `inst/extdata/station_sources/bcenv_<snapshot>.csv`. `wet:::wet_bcenv()` reads them from wet's cache, `tools::R_user_dir("wet", "cache")/station_sources/bcenv/<snapshot>/`, and never downloads: the province rewrites `Discharge.csv` in place, so a missing file is copied in by hand from the private backup `s3://fresh-bc/station_sources/bcenv/<snapshot>/` (each file with its `.md5`). `data-raw/station_sources_snapshot.R` pins a snapshot, seeds the cache, backs it up (`WET_BACKUP=1`) and writes the station registry (`bcenv_<snapshot>_hydat.csv`: each station with the HYDAT station at its site, through `scripts/station_sources_lib.R`'s copy of the survey's match), which `wet_station_daily()` and `wet_station_list()` read. `wet:::wet_bcenv_daily()` turns the hours into local-standard-time days once per machine (`days_<manifest md5>_v<wet_bcenv_reader>.parquet` beside the snapshot; bump `wet_bcenv_reader` whenever the build changes what is stored) and applies the 20-hour rule, `status` (`"unchecked"` for a day with any ungraded hour) and the plausibility bound on read. The bound, `wet_bcenv_bound`, is per WSC sub-drainage, measured on HYDAT 20260717 under a rule registered in `research/station_sources.md` (`scripts/station_sources_bound.R`, which holds the constant to its report); `scripts/station_sources_harvest.R` reproduces the survey under its own rules, lists what the shipped rules move, and holds the registry's first and last days to the reader (rewrite the registry after a rule changes) (`data/checks/station_sources_harvest_<snapshot>.txt`). Each carries a regulation status (below, "Regulation per non-HYDAT station"). Where `scripts/station_hydat_join.R`'s table joins a HYDAT gauge to the provincial station at its site (#227: 08JC017 by 08JC0002, 08NJ168 by 08NH0001), `wet_station_daily()` called with both `"hydat"` and `"bcenv"` returns the provincial days after the gauge's last federal day under the HYDAT number (`source` `"bcenv"`, the provincial `status`), and `wet_station_list()`'s `continues_hydat` names the gauge; the table records the registry's md5, the stored days' key (`wet_bcenv_days_key()`), the read-time day rules' key (`wet_bcenv_read_key()`: `wet_bcenv_bound` and the hours a day needs) and the regulation status's md5, and is refused for a joined number when any differs, so a change to any of them means rerunning `scripts/station_hydat_join.R`; other changes to the code the verdict runs are not recorded in it. The departure scripts still read those gauges' HYDAT years only (#316).
- **The BC Water Tool's third-party gauges** (#144, #195): read from one pinned snapshot (`wet_bcwatertool_snapshot`, 20261028, the survey's), the station list and all 391 entries tracked in `inst/extdata/station_sources/bcwatertool_<snapshot>.csv`, read by `wet:::wet_bcwatertool()` from `tools::R_user_dir("wet", "cache")/station_sources/bcwatertool/<snapshot>/` and never downloaded: a missing file is copied in by hand from the private backup `s3://fresh-bc/station_sources/bcwatertool/<snapshot>/` (each file with its `.md5`). `data-raw/station_sources_bcwatertool.R` (run with `WET_BCWATERTOOL_RAW` naming, absolutely, the directory holding the survey's raw copy) holds the copy to the survey report's md5s, seeds the cache, backs it up (`WET_BACKUP=1`) and writes the registry `bcwatertool_<snapshot>_hydat.csv`: 46 stations under the Tool's `nid`, and 7 listings at provincial sites whose `continues` names the provincial number, whose days before `continues_before` (the first day the provincial files hold any usable hour of that station, complete or not) `wet_station_daily()` returns under the provincial number (the chain #192 extends; Tofino's four, the same gauges as 08HC0001–0004, add none). The bound is `wet_bcenv_bound` by the sub-drainage of the nearest HYDAT station (registered in `research/station_sources.md`); QA 1 is `"provisional"`, 0 `"unchecked"`. The harvest report carries the Tool's tier: the survey reproduced, the shipped rules' effects, and the registry held to the reader. A number in both registries is refused. Records and held-out tests, like the provincial stations, and each carries a regulation status.
- **Hakai's discharge package** (#192): Hakai Institute's published package (DOI 10.21966/J99C-9C14, CC-BY 4.0; GitHub `HakaiInstitute/essd2021-hydromet-datapackage`, files in Git LFS) pinned at commit `wet_hakai_version` (8318556d2baf) by `inst/extdata/station_sources/hakai_<version>.csv` (file, bytes, md5, url). `wet:::wet_hakai()` reads `2013-2019_Discharge_Hourly.csv` from `tools::R_user_dir("wet", "cache")/station_sources/hakai/<version>/` and, unlike the provincial and Tool snapshots, fetches a missing file from the pinned LFS URL (media.githubusercontent.com serves no robots.txt), kept only at the manifest's md5; the private backup is `s3://fresh-bc/station_sources/hakai/<version>/`. `data-raw/station_sources_hakai.R` (optionally `WET_HAKAI_RAW`; `WET_BACKUP=1`) writes the manifest and the registry `hakai_<version>_hydat.csv`: watersheds 626, 703 and 844, each continuing H08KC0626/0703/0844 (`continues`, `continues_before`, `bcenv_snapshot`, `bcenv_days`, as the Tool's continuing listings), so `wet_station_daily(sources = "hakai")` returns their 2014–2019 days under the provincial number; and since #233 watersheds 693, 708, 819 and 1015 as stations of their own under the package's numbers (WTS693, ...; no `continues`), WTS708 positioned from the paper's Table A1 because README Table 1 repeats WTS693's coordinates for it, and an hour with `Qrate` "NA" dropped. Timestamps end in `Z` but are PST hour ends (the package's README; three checks in `research/station_sources.md`, "The Hakai package in wet", which registers the day rule, flags, status and 08K bound). `scripts/station_sources_hakai.R` → `data/checks/station_sources_hakai_<version>.txt` holds the registry to the reader. The registry check refuses a provincial station two publishers continue, and a number two registries hold.
- **Which provincial copy is current** (#190): `scripts/station_sources_portal.R` reads picked stations from the province's Aquarius portal (`bcmoe-prod.aquaticinformatics.net`, disclaimer accepted by the owner) into `<WET_DATA_ROOT>/station_sources/raw/portal/<date>/` and compares them with the pinned files and the Tool's copy (`data/checks/station_sources_portal_20261125.txt`): where the portal logs on the hour, the pinned files equal it from October 2021 to May 2026, and January–September 2021 has been revised since at four of five stations; the report's coverage table counts the hours only the portal holds and the pinned hours no comparison reaches (loggers off the hour) (a newer pin is #232).
- **Regulation per non-HYDAT station** (#196, #191): `scripts/station_regulation.R` gives every station `wet_station_list()` lists (211 provincial, 46 Tool, 4 Hakai) a status, natural, regulated or unknown, under the rule registered in `scripts/station_regulation_rule.R` (registered at 2d93787f, Amendments 1 and 2 at 0c6d31ff, Amendment 3 at 6c9cb1e5, Amendment 4, Hakai's own stations, at 82aa3f24; the script refuses another version): snapped with `fwa_indexpoint()` on the stream its name gives (area within 10 % where the Tool header or the HYDAT site states one; an area-only leg otherwise); regulated by name, an active dam of the register's regulated classes upstream, or licensed use or storage (licences "Current", surface points of diversion, a point on the station's own line within 100 m below it counting as upstream, #53's row rules, copied into `scripts/station_regulation_lib.R`) at least 10 % of the published `pick` mean annual flow; unknown when not snapped, part of the basin outside BC, a power licence or a licence stating no volume upstream, or no published flow. Both WFS layers are taken once into `data/station_regulation/raw/<YYYYMMDD>/` (`WET_REG_SNAPSHOT` names one), and the script writes `inst/extdata/station_sources/regulation_<bcenv snapshot>.csv`, which `wet_station_list()` reads through the internal `wet_station_regulation()` (refused unless built from the shipped registries' md5s), and `data/checks/station_regulation_<bcenv snapshot>.txt`, byte-identical on a rerun from cache. The licence layer is "Access Only": only values wet computes ship, never a licence record (the owner's decision, 2026-11-24). `wet_station_select()` stays HYDAT-only: #202's test (#211, above under "Chinook pilots") found none of the natural non-HYDAT stations holds a 1981–2010 baseline, and on an estimated one they make carried departures worse, so they are records and held-out tests, not donors. Findings: `research/station_sources.md`, "Regulation per non-HYDAT station".
- **Published by wet:** per-segment and per-watershed discharge at `s3://fresh-bc/discharge/fwa/v1/` (#7), air temperature per segment at `s3://fresh-bc/air_temperature/fwa/v1/` (#216) and catchment traits per segment at `s3://fresh-bc/catchment/fwa/v1/` (#249), anonymous GetObject only (no listing; read the manifest), overwritten in place within `v1`. Opening the `discharge/*` prefix to anonymous reads is a bucket-policy change made outside this repo.
- The water balance holds one fit per HYDAT release (#43): `data/wb/stations_<release>.rds` and `data/wb/<key>/fit_<release>/`, from `scripts/wb_fit_lib.R`, which names the shipped release (`wb_shipped_release`, 20260717 since #43).
  - Every script, data script and live test that reads HYDAT names its release: `WET_HYDAT_RELEASE` (default `wb_shipped_release`) through `wb_hydat()`, or `local_hydat_pinned()` in tests. All go through `wet:::wet_hydat(release)` (#46), which reads `tools::R_user_dir("wet", "cache")/hydat/<release>/Hydat.sqlite3`, one copy per machine shared by every checkout. It downloads a missing release only while ECCC still serves it, and refuses a file whose `VERSION` is another release. `WET_HYDAT` is retired and refused.
  - tidyhydat's default directory is the user's "latest HYDAT", whatever `download_hydat()` last fetched. wet never writes there, and `wet_station_*(hydat = )` default to it for interactive use only.
  - ECCC serves only its current release, so every release something pins has a private backup at `s3://fresh-bc/hydat/<release>/` (`Hydat.sqlite3` and its `.md5`; 2025-10-14 and 2026-07-17 since #46). Back a release up when it is first pinned. A superseded one is copied into the cache by hand. The cache sits under `~/Library/Caches`, which macOS may purge, and the backup is what survives that.
  - Bumping the pin is three edits: `wb_shipped_release`, `local_hydat_pinned()`'s default in `tests/testthat/helper-hydat.R`, and the Buck Creek test's release. A cached release nothing pins any more is deleted by hand.
  - `fit_20251014` is #15's frozen record (#81): `scripts/wb_cv_lib.R` refuses that release, so its unsuffixed reports are never overwritten. Tag `aet-15-record` reproduces #15 from the backed-up release (`research/water_balance_method.md` §0). Its directory stays on the machine with the full runs.
  - Per-fit decision files, `pooled_variant.txt` and `aet_decision.txt` (#81), are hashed into the fit's scores, so a bundle copied without one reads as made under other scoring code. `adjust_override.txt` was one until #47's gate retired it; a fit holding one is refused.
  - Any scoring-code change, or a change to a fit's decision files, stales the fit: rescore every variant, rerun the comparison, then `wb_validate.R <winner>`.
  - One machine holds both releases and the full runs. Copy reduced bundles rather than rebuilding (#28, #43).

## Hydrology home

wet owns hydrology data, observed and modelled (decided 2026-09-28, sred#26), water temperature included (2026-10-03, a `wet_temp_*` family from #36). `ngr_hyd_q_daily()` ports here (#25), and the ngr copy is deprecated once wet is public. Departure statistics (baseline, anomaly, trend, window comparison) are cd's: wet produces per-year values in cd's long format (`variable`, `period`, `year`, `value`) and does not reimplement them (cd#92).

## Database

fwapg in PostgreSQL, for example fresh's Docker setup (`fresh/docker/`, db `fwapg`). Scripts connect with `DBI::dbConnect(RPostgres::Postgres(), ...)` using the `WET_PG*` env vars (`scripts/departure_site.R` alone reads libpq's bare `PG*`, as #120's pilot did); never hardcode hosts. `scripts/departure_pcic.R` needs a database loaded from fwapg's published `pcic` export, including the 1951–2012 run's `pcic.subbasin_daily` (fwapg's `load/pcic_run.sql`), and its fingerprint check refuses one holding another fwapg build; its per-year files are fwapg's published parquet, read from the directory `WET_PCIC_YEARS` names or, when it is unset, from wet's per-machine cache under `tools::R_user_dir("wet", "cache")/pcic_years/`, which `wet:::wet_pcic_years()` fills from `fresh-bc/fwapg/extras/`, each file landing only at its `pcic.series` size (#135; `routed_years_dir()` in `scripts/pcic_routed_lib.R`).

A Docker fwapg may answer on IPv4 only: `psql -h localhost` then tries `::1` first and is refused, so give psql `-h 127.0.0.1` (RPostgres falls back to IPv4 by itself). A run that dies with "FATAL: terminating connection due to administrator command" means the database server stopped, for example Docker Desktop quitting; ask the user to restart it (a change to the machine), then rerun that script alone. A Docker engine that hangs instead of quitting (`docker ps`: "Bad response from Docker engine") leaves port 5432 accepting connections that never answer, and the scripts' connects set no timeout, so a run sits in `PQconnectdbParams` at 0 % CPU with no error (#163); before a long run, probe with `DBI::dbConnect(..., connect_timeout = 10)`.

A pending fwapg migration is tried, not applied: `wet:::wet_pg_trial(conn, file)` runs it inside a transaction rolled back when the caller's frame exits, refusing transaction control of its own and named calls whose effect a rollback does not undo (dblink, `COPY ... PROGRAM`, `setval()`), and checking the transaction id is unchanged after. Sequence increments and other non-transactional effects are not caught, so read a migration before trying it. The live snap tests that need fwapg#41's `fwa_indexpoint()` skip on an older database, run against the migration when `WET_FWAPG_TRIAL` names its file, and fail instead of skipping under `WET_FWAPG_CURRENT=true`, which a database that should be current sets so a stale one cannot pass.

wet reads three of fwapg's schemas only: `whse_basemapping` (the FWA), `pcic` (routed PCIC) and `postgisftw` (fwapg's functions). Other packages' province runs written into the same database (link's, in `fresh_default`) feed nothing here, so a "province run" there is not `scripts/wb_province.R` and changes no wet output.

## Gitignored

`data/` holds PCIC downloads and pipeline outputs. Regenerate them with `scripts/`. The exceptions are the small text reports and run logs that `research/` cites (`data/checks/*.txt`, `data/basin/*_report.txt`, `data/basin/*_run.log`), which are tracked.

Pipeline run logs go under `data/logs/<issue>/` in the main checkout, and archive READMEs cite them by prefix. A worktree that ran pipeline steps holds its own gitignored `data/logs/<issue>/`, so before `git worktree remove`, check `find <worktree>/data/logs -type f | head` and move that directory into the main checkout's `data/logs/` (2026-10-15: removing three worktrees after #81 deleted the #16, #77 and #81 run logs their archive READMEs cited; the citations were corrected at 4067355, the logs are gone).

## Working Conventions

### README is plain language, big picture

The README, and the website copy taken from it, say in plain language what wet tells you about stream flow and water temperature and why that matters; counts, rules and method go to the articles and `research/`.

**Why:** the steer at #75 (2026-10-16): plain language, discharge and temperature, not too much detail, big picture. The website copies the README.

**How to apply:** when drafting README text, an opening paragraph, a figure caption or the GitHub About, cut method detail and qualifiers, and aim for the previous README's word count or less. The section order and what stays out are the shared README convention's.

### Place-specific work is keyed on a site table

A pilot, its data and map scripts and its article take a site id, and the stream, target station or point, donor box, gauges named and Chinook windows come from one table (`scripts/departure_sites.csv`), so swapping a stream is a data edit, not a rewrite. A set of pilots gets one comparison article in `vignettes/articles/`, unlisted under pkgdown's `internal` section until promoted; a page for one site only when someone needs it.

**Why:** the user, 2026-10-28, scoping #126: "we should always consider abstract and flexible code to make next moves and evolution with least friction". The Maxan pilot hard-coded 08EE018, a box and named gauges across five files.

**How to apply:** in a plan, propose the table row and scripts that take a site id; keep a parity gate that the generalised code reproduces the case it was generalised from. Don't go overboard: least friction on the next move.

### Name the chinook salmon life history timing window in full

An article says "chinook salmon life history timing window" at its first use in each section and in each caption, and "window" after that within the section; the section that defines it asks "What is a chinook salmon life history timing window?" and defines it as the stretch of the year when chinook use a stream for a part of their life cycle, cited to what the fish do there.

**Why:** the user, 2026-10-30 (#152): "people dont know what windows are", and restating the whole name in each section is fine; a bare "window" or "timing window" read as jargon.

**How to apply:** count the restatements in the article's word cap, raising the cap rather than dropping one; a heading or caption that names a window by its stage writes "the chinook salmon life history timing window for spawning".

### An archive README names a check by what it does

A README under `planning/archive/` names a check by what it does ("the research-file size and section check"), never by the internal tool or the private repository that runs it, and a shared convention by its subject ("the writing convention"), never by its file or the repository that holds it. A command name such as `/code-check` may be written: it says what it does.

**Why:** #293, 2026-12-07: this repo is public, `planning/` included; a reader cannot open an internal tool, so its name tells them nothing.

**How to apply:** before the archive commit, read the new README for the names of internal scripts, private repositories and their files, and reword each by what it does, keeping its numbers and its claim.

## Own estimates first; other groups' products are references

Build our own open estimate, then score other groups' products against it and HYDAT. Do not adopt a product whose model code does not ship in place of our own. The BC Water Tools' modelled estimates are yardsticks, not inputs to publish; the third-party gauge records the Tool serves are station data (#123, wet#144). PCIC's routed flow is published, cited and labelled by source, as each segment's default where it beats the balance at the gauges (#57, 2026-10-11). The open balance stays the independent estimate everything is scored against, and both stay scored at the same gauges (`scripts/pcic_routed_compare.R`). The reason for building our own: without the code we cannot tell whether a product is right, and building our own surfaces inconsistencies and errors on either side (2026-09-26; #5, #11). When you find a disagreement, attribute it: ours, theirs or unresolved. Use NGE's internal snapshot tool for pinned input snapshots, `crate` for shape-shifting source schemas, and `cd` for ERA5-Land variables.

<!-- BEGIN SOUL CONVENTIONS — DO NOT EDIT BELOW THIS LINE -->


# Agent Operating Rules

How an agent session works here: clocks and waiting, subagents, evidence, and when to come
back to the user. Worked commands and background, under the same headings, are in
soul's `conventions/reference/agent-operations.md`, which no `CLAUDE.md` loads.

Citations sit in `<!-- evidence -->` blocks, which a repo's `CLAUDE.md` omits; the full text
is in `conventions/agent-operations.md`. A new citation goes in its rule's block, and the
remedy stays in the rule (`code-check.md`'s header; `/compact-prep` step 5).

## 1. You Have No Clock Between Tool Calls

**Every duration claim comes from `date`, never from how much waiting felt like
it happened.**

Background `sleep` returns at once, and a count of polls is not elapsed time: two tool calls
15 seconds apart by the clock can feel like ten minutes of waiting.

**How to apply:** before saying *any* duration — "still running after N
minutes", "this has been X a while", "longer than usual" — run `date -u` and
subtract a real start time. `gh run list --json createdAt` gives it for CI. If a
claim about slowness would change what the user does next, it needs a measured
number or it does not get made.

The same rule covers process state: `ps` and task-status listings have both been observed
wrong. Check the artifact (an output file's size, its mtime, the service's own API), not the
wrapper, and the file, not a link to it (`ls -lL`; §2, "Don't trust status").

**Measure in UTC; report clock times to the user in Vancouver time, and write those words.**
An ETA or a "finished at" for the user reads `9:22 AM Vancouver time`, not `16:22Z`, and never
the tz abbreviation, which prints `MST` since BC dropped the clock change; add UTC only when the
exact instant matters. Convert with a tool, never by hand, on a host whose tz database knows BC's
change (`TZ=America/Vancouver date +%z` reads `-0700` in winter; `-0800` means a stale one):
`TZ=America/Vancouver date '+%-I:%M %p Vancouver time'`, or the converter in the reference file for a given instant; keep
an input's trailing `Z`, because a time with no offset is read as machine-local. Durations need
no zone. Stored artifacts stay in UTC: commits, logs, filenames, `research/`, PR and issue bodies.

*16 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### The same blind spot picks the wrong waiting tool

Not having a clock also makes a **chain of background sleeps** feel like
waiting when it is not. Pick the instrument by how many answers you need:

| you need | use |
|---|---|
| one notification when a condition becomes true | `Bash(run_in_background)` with an `until` loop that exits, its probe local or the whole loop on the remote host |
| one per state change, ending on its own | `Monitor` with a command that emits and then exits |
| a value you must have before the next step | a **foreground** call, so the blocking is explicit |
| a long job that notifies when it exits | `Bash(run_in_background)` with the command as plain foreground text: no `&`, no `nohup` |

A repeated `sleep N; grep` suits none of them. **Every background loop has a deadline**
(`timeout 6h …`, or a count), never a `pgrep -f` gate. **Tell: if you are about to spawn a
second waiter for the same thing, the first was the wrong shape.**

**An `until` waiter over `ssh` to a Mac exits 0 whatever the remote command did:** gate on
what it prints (`code-check-shell.md`, "Over Tailscale SSH to a Mac, `ssh` exits 0").

**And a waiter's notification is a wrapper's exit too.** Re-read the condition and the job's
own state in a foreground call before reporting it done, against a marker only this run's end
can produce: clear it at launch, or check it is newer than a stamp touched at launch
(`code-check.md`, "A wrapper's exit is not the work"), never a string grepped out of a log.

A `Monitor` filter must match failure states too: silence reads as "still running".

**Never end a backgrounded call's command with a trailing `&`.** Nothing in it waits on the
job, so the call's wrapper exits at once and notifies **exit 0** whatever the job then does. Pick one mechanism from the table, never two.

*22 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't edit files a long-running suite is still reading

`devtools::test()` and its equivalents load each test file **when they reach it**, so edits
made mid-run are half-applied and the result describes a tree that never existed. **The tell
is a moving denominator:** 3490 passes, then 3496, then 3500, on "the same" tree.
`Rscript file.R` parses incrementally too, and there the tell is a **syntax error quoting a
line that does not exist**.

Before a long run, commit. While it runs, touch nothing it reads: do issue bodies, PR text,
reading, planning. If an edit cannot wait, kill the run rather than keep a result that has to be re-litigated. When a long run fails, get the `file:line` before forming any theory: a
mid-flight edit and a real regression look identical in a summary line. **A commit is an edit too** where a pre-commit hook stashes unstaged files: stage what the run reads, or hold the commit.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

## 2. Subagents Are Evidence, Not Dependencies

**Spawn on your own judgment. Don't block on one. Don't trust its status. Verify its claims in both directions.**

### Spawning is your call, not the user's

Deciding to spawn a subagent is an engineering judgment, the same kind as choosing
to write a test or run a grep. **Do not ask permission for it.** Under **Always Away** the work
stalls until the user wakes up, for an answer that was yours to make.

This does not soften `karpathy.md` §1's asks — *"if uncertain, ask"*. Those are about
**what the user wants**: intent, scope, an ambiguous requirement, a tradeoff only they can
weigh. Ask about intent; decide about mechanism.

#### Standing authorization: the harness bars the Agent tool by default on Opus 5

Opus 5 sessions carry a hardcoded CLI instruction, *"Do not call the AgentTool unless the
user requested it"*, which no local setting reaches. **The clause is conditional, so this
convention is the request:** invoking a skill that mandates subagents (`/code-check`'s
rounds, the Plan review in `planning.md`) **is** the user requesting them. Spawn them. This
is a standing user instruction (the owner, 2026-08-29), for the mandated spawns only: the
bounds below hold, and a workflow or deep-research fan-out still needs an explicit ask.

**Spawn without asking** when a skill or convention mandates it, when you want fresh eyes on
your own work, when a sweep will **locate** what matters faster than reading serially (then
read directly whatever you will act on), or when independent items can run concurrently.
**Do it yourself** when one grep answers it, or when the work depends on conversation context
a subagent will not have. If you would sit idle waiting, spawn and keep working, or do it
inline.

**Bounds you enforce yourself, rather than converting into questions:**

- **Two or three concurrent is the working default, and about five per task.** Bound both.
  Past that total, **say so in your next message.**
- **Do not let a subagent fan out again.** `Explore` and `Plan` cannot spawn;
  `general-purpose` can, so put "do not spawn subagents" in its prompt.
- Unnamed, delivering by file — `planning.md` carries the mechanics.
- **Report after, not before.** Say what you spawned, and relay what it found — a subagent's
  report never reaches the user on its own.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't block

Spawn a background subagent, then keep working on the lowest-risk part of the task
(scaffolding, data files, tests). Treat findings as a review of landed work, not a
precondition. If a result must precede the next step, wait for its report
before that step (`/code-check` says how).

*8 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### When your own queue is empty, wait; a new move starts elsewhere

With nothing of the task left while a review or a long run is in flight, wait or finish without
asking, and name the free moves (`planning/backlog.md`, `umbrella.sh next`) in the report. A
waiting session starts none.

*7 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't trust status

**Never report an agent as stalled, or as still working, on status alone.** A subagent's
`tasks/<id>.output` is a symlink that `ls -l` reports as frozen; `ls -lL` follows it.
Never read the transcript itself, it overflows the context; even a growing one shows activity,
not that a report will arrive. Decide nothing on it; wait for the event, against a clock:

- **Note the spawn time with `date -u`** (§1) and wait for the completion notification, not a
  file waiter. Until it arrives, the report is "spawned at T, no notification yet", never
  "stalled". Keep working, outside the diff.
- **Deadline:** 60 minutes from the spawn for a `/code-check` round; none for a background
  Plan review, checked against `date -u` at each wake.
- A replacement gets its own findings path, and is a spawn, so it counts toward the bound. The
  original may still deliver: read whichever arrives, both if both do.

**Never record a review as "Clean" on an idle notification.** The reviewer **writes its
findings to a file and reports only the path**; a missing or empty file after the
notification or the deadline means the round is re-run. Spawn reviewers unnamed: a named
spawn idles instead of completing.

*20 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Verify claims, in both directions

Subagent output is evidence, not verdict: acting on a wrong finding and dismissing a late
review wholesale both happen. **Cheap probe first, then act.** Reproduce the claim before you fix it
and before you dismiss it: a finding you cannot reproduce is one you do not yet understand.
Probe a quoted source by reading the passage around the quote, not by finding it.

*6 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Fan out inside one process

A workflow that shells out **once per item** costs one permission prompt per item; **inside
one process** it costs one. An unattended run that stops for approval on item 3 of 200 has
gone idle, and the wrapper reports nothing.

- **Prefer one process doing N items over N processes doing one.** Loop inside the
  language runtime; shell out once, for the batch.
- Where a per-item subprocess is genuinely required, allowlist its command **before**
  the run.
- If a run keeps stopping for approval, look at whether the loop sits inside or outside
  the process boundary before adding allowlist entries.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A subagent that must not know the answer must be a Plan or Explore type

A `general-purpose` subagent carries the project's `CLAUDE.md`; `Plan` and `Explore` do not.
So a blind reader, a blind reviewer or any control that must not see prior results is spawned
as `Plan` or `Explore`. Check it rather than trusting the brief: a canary of each type, given
no tools and asked whether its context mentions the term, settles it in seconds. Neither
type can write, so take its output from the transcript by script, not by retyping, and audit
the transcript's tool calls for reads outside what it was given.

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

---

## 3. Evidence, Not Impressions

**Measure before you characterise. Presence is not provenance. "Unknowable" is a
claim.**

### Measure before you characterise

When a decision turns on **what something contains**, open it and count. Do not
describe it from its structure, from an issue's claim about it, or from a tag list.
A heading tells you a thing is *present*, never that it is *populated*.

**A measurement carries the time it was taken.** One made earlier in the same session is not
a current one, least of all for anything another session can change underneath it. For
anything git-backed, `git fetch` first: reading a local clone and reporting it as the state of the world is the same error
with a longer fuse. **And before hand-rolling a parser for a probe, check whether the code
already has one**: a bespoke parser silently narrows the population it can see.

**It also carries the artifact it was taken from, so two measurements that contradict are
usually two artifacts rather than one wrong number.** A schema and a migrated database, a
changelog and the code, a freshly built table and the persisted one it writes into: each
answers differently, and a rule written from one is wrong about the other. Name the artifact
each was taken from, and which one the claim is about, before calling either wrong.

**A host that times out from one machine is not blocked until the local link is ruled out**:
ping the gateway, try a second machine.

*23 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A share is not robust to an unresolved definition until you measure the spread

When a result is expressed as a share, a ratio or a ranking and called "unaffected by
whichever definition proves correct", **compute the statistic under each candidate
definition and report the spread beside it.** If the spread is material against the claim
being made, the definition is a blocker, so schedule it first. A share is invariant to a
filter only when the filter is uncorrelated with the thing being measured.

*20 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Presence is not provenance

When something's **presence** is offered as evidence for **how it got there**, find
the fact that actually discriminates. **Consistency is not support.** Before offering
"X shows Y", ask what else would produce X. If anything would, X is not evidence. When the
user pushes back on an inference, re-derive rather than defend.

*12 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Documents that share an ancestor corroborate nothing

Finding the same claim in three places is not triangulation if one was written from
another. **The tell is agreement with no independent derivation.** Ask of each
restatement: what did its author read? Prose repeats; code does not, so the discriminating
check is almost always to read the thing the prose describes.

- **A search engine's summary is not a source:** fetch the document it names and read the
  sentence's passage, or attribute the claim to the snippet.
- **Derive every number in a release note from the artifact it describes**, not the issue.
- **For "you can tell X by looking at Y", check that Y separates X from not-X.**
- **A carve-out is a number too:** run the check over the population before writing it.
- **Read the code behind a stated quantity or scope before repeating it;** when one instance
  is stale, grep for the sentence, not the file.
- **Treat `every`, `each`, `all N`, `nothing else`, `roughly doubles` and `between X and Y`
  as words to check:** walk the per-member evidence before writing the quantifier. When review
  keeps finding them, list every claim the diff wrote or changed and each copy of a fact it changed, with a measured verdict
  (`code-check.md`, "A guard's scope, escape hatches, and remedies").

*93 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### "It can only be answered by testing" is a claim with an author

An issue or a colleague saying a question needs a field season, a device or a deploy
is stating a claim, not a property of the problem. Spend the cheap probe first. Then
**bound what the probe closed**: reading a desktop plugin says nothing about the mobile app.
An over-claimed probe is worse than none.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A real bug is not necessarily the reported bug

A defect found while investigating a symptom is **evidence, not the answer**. Before
offering it as the cause, check that it produces *exactly* the symptom described,
including the details that sound incidental. Write the reported symptom out and ask whether
the proposed cause produces **all** of it, and say which parts are still unexplained: "this
is a real bug and it may not be your bug" is honest and cheap.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### An enumeration is not a checklist

A probe listing what exists — subkeys present, columns found, files listed — answers
"what is here", never "what do we want". Before a probe's output becomes work, grep for
each item and ask whether anything consumes it. When it duplicates something already done
another way, name the comparison.

*3 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A relative descriptor is meaningless without its anchor

"Upstream", "downstream", "above", "below", "before", "after", "parent" — each is
relative to something named **elsewhere in the document**. Resolve the anchor before
drawing any inference from the term; getting it wrong produces a confident and specific
wrong answer. **Where a source describes a sequence — crossings on a stream, releases in a
changelog, stages in a pipeline, commits on a branch — write the order out before
interpreting a single relative term in it.**

*7 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A safeguard whose mechanism is a human reading a diff is not a control

When a design says "the writes are uncommitted, so the diff is the review", check
whether anyone reads diffs. Here nobody does, so gate on **blast radius** instead: a write
that reaches one repo just happens; a write that reaches every repo (a soul convention) may
be appended to within its budget but edited or removed only through an issue. Where a real check is
needed, make it mechanical — a grep for a contradicting rule, an assertion that nothing
above the `CLAUDE.md` marker moved, a guard that resolves every heading against a base SHA.
The user still wants a short, honest account of what was written: a report, not a review.

*3 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Not finding it is not evidence it does not exist

Before building a fetcher, harvester, backup or sourcing routine, **search the sibling
packages for the verb** — enumerate the org's installed packages and grep their exports
(the command is in the reference file), and list the directory it names where
operational drivers live outside any package. **Then read the README ownership table and the
above-marker `CLAUDE.md` of any package plausibly adjacent — exports understate remit.**

**Tell:** you are about to write something whose name is a verb the ecosystem already does
somewhere. Fetch, sync, harvest, backup, source, register, publish. **A function existing
in two places is worse than it existing in neither**, and **check what the *architecture*
says, not just what exists**: an issue that already assigned the boundary settles it.

*27 lines of evidence for this rule are in `conventions/agent-operations.md`.*

#### The storage version: one store is not the world

A negative result is only as wide as the store you looked in. **`aws s3` and `s3cmd` address
different clouds and are invisible to each other**, so enumerate the stores before searching
them, and prefer the job that stages data to whatever a bucket happens to hold.
The same holds for **checkouts**: a local `grep` across the local checkouts answers a question
about this disk. Use `gh api -X GET search/code -f q="org:NewGraphEnvironment <term>"`,
which indexes **default branches only**: a file on a feature branch needs
`gh api repos/<owner>/<repo>/contents/<path>?ref=<branch>`. Its index is not complete even
there, so confirm a negative that matters by cloning and grepping the repos it covers. Each
S3 tool lists only its own provider's buckets; the backup script names the rest.

*17 lines of evidence for this rule are in `conventions/agent-operations.md`.*

#### The temporal version: what you build against may be about to change

**Before a design depends on a peer repo's artifact** (a guard comparing against its files,
an extractor reading its output, automation keyed to its layout), **search the peer repo's
open issues and PRs for work that changes it**, and read the body of each adjacent hit, not
only its title. Unquoted words match anywhere; a quoted phrase must match exactly and misses
rewordings. A full 100 rows of either type means the list was cut: narrow the words.

```bash
for t in issue pr; do gh api -X GET search/issues -f q="repo:NewGraphEnvironment/<peer> is:$t is:open <artifact words>" -f per_page=100 --jq '.items[] | "\(.number) \(.title)"'; done
```

*15 lines of evidence for this rule are in `conventions/agent-operations.md`.*

## 4. Decisions Up Front, Then Run

**Ask at the plan gate. After approval, run to the PR. Before a plan exists, a question wants an answer.**

The first three subsections are one rule on one axis, *when* to come back to the user, and
are only correct as a set. The rest decide what the user is handed when you do.

### After plan approval, run every phase to the PR

Plan approval is the authorization for every mechanical step after it. Run every
phase, commit atomically per phase, archive the PWF, push, open the PR, and report
**once**, at the end. Do not stop between phases to report progress. **The merge is a
separate instruction** — *to the PR* ends at the open PR, and `/gh-pr-merge` runs when the
user invokes it or the instruction says so. One exception: soul's `/coordinator` merges a PR
that passes its every merge gate, and builds a parked plan that passes its plan gate.

- **Inside it:** correcting the plan when a review disproves it (reported in the summary),
  unless the correction is itself a fork of the kind below; filing issues, opening PRs and
  editing bodies in NGE repos; pushing the feature branch. Blockers that cannot be resolved
  are filed as issues and named in the final report rather than held open.
- **Not inside it:** posting outside our repos (below), and anything a convention names as
  its own gate — the merge, a change to the machine (`newgraph.md`), a push into an artifact
  a human is testing on (`code-check.md`).

*9 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Before a plan exists, a question wants an answer

The same terseness that means "go" after approval means "answer me" before it. A turn that
ends in a question mark, with no approved plan, gets an answer and a one-line offer of the
work, not the first commit toward it. To explain something, be short and concrete: a worked
example beats a taxonomy. **The mandate starts at plan approval.**

**When the owner agrees a plan or a scope change about an open issue, write it into #N's body**
as `## Plan` / `## Decisions` (a fold names both issues) and say so in the reply: the next
session reads the body, not this conversation.

*6 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### What still interrupts, and where it goes

A decision that permanently shapes stored data — a key, an identifier, a schema
choice, a shim or a hard rename — goes to the user at the
**plan gate**, batched, as two or three concrete options with the recommended one
first and the consequence stated, including a word or field an upstream contract lacks. Found mid-run, still theirs:
ask it the same way, commit, and go on with the phases that do not need it
(`planning.md`, "When Something Keeps Failing": escalating is not stopping).

In plan mode, ask the "this changes what I build" forks together before `ExitPlanMode`.
**Ask only a real fork** (stored data, a post outside our repos, a machine change bar the first-party install `newgraph.md` allows, a merge, scope
and priority); do anything else and report it. A question opens with what is happening (what
started, where, what it does first), a link to catch up from, then the options. A count it
quotes names what it counts.

*9 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Record the owner's answers; promote a class only on the record

A hook (`settings/hooks/answers_log.py`) records each `AskUserQuestion`; record a question
asked in prose with its `--manual` form. `/backlog-sweep` in soul proposes a class after 5
recommended answers in a row; an issue writes an accepted one here. The real forks above,
scope included, are never proposed; work under a promoted class is still reported. The coordinator's gated merge is not a promotion.

**Promoted 2026-11-22: mechanism** (decide it, name it in the report; one reaching upstream
is still asked) **and idle-work** (§2).

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Never post outside our own repos without approval

Never post to a venue outside NGE's own repositories (upstream GitHub issues and PR comments,
mailing lists, forums, third-party trackers) without the user's explicit approval for that
specific post. **Drafting is welcome and expected**: write the
comment, show it, wait. The sending needs the word: an upstream comment is published under
our name, indexed at once, and cannot be unpublished.

- Our own repos are unaffected; filing and editing issues there needs no asking.
- **Reading upstream is unrestricted and worth doing.**
- Offer the draft in the reply, and say plainly that nothing has been posted.

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Upstream, we are guests: fork first, offer an issue, disclose AI

We build on other people's work, with gratitude and humility. Maintainers may read anything
we write about their code: describe what we saw rather than diagnose their design, offer
rather than propose (no imperative, a polite one included), and leave them every road to lead.

- **The finding session captures; a fork session fixes.** The finder files the reprex, versions,
  exact lines and whether it blocks as an `upstream-draft` stub on our fork (in soul if none; the `upstream` track queues them),
  never opens the fork, and files nothing that would not help their other users. The fork
  session fixes, does the homework and drafts: one concern per branch from upstream's default
  branch, no planning files, no `#N` in commits, no whitespace-only hunks (Edit drops trailing
  spaces). Only a blocking defect is fixed the same day, the finder pinning the fork's
  integration branch until upstream holds every fix.
- **Upstream gets a short issue that offers:** thanks, a reprex, the options as we see them,
  and a pull request if it helps; about 200 words besides an inline diff, no SRED line, a design
  change as a question. Send one when asked, or first only where outside pull requests are
  routinely merged. One open item per repo, timed around the maintainers' load.
- **Smallest first, written their way.** When they ask for more, send the smallest fix alone
  and offer the rest one at a time. Match their merged commits; leave their changelog to them
  where their log shows they write it.
- **A fix of a few lines (about 20) goes in the issue as its reviewed diff,** as what we tested, branch and test linked, pull request on offer; only the version that survived `/code-check`. A larger fix is described, linked and offered.
- **Say plainly that Claude Code helped,** from the `upstream-draft` on, and offer an
  `Assisted-by` reword in the pull request unless they have merged a Claude co-authored commit
  (check their log). Where AI help is unwelcome, send no code.
- **Never ping by accident:** in our repos' issues and pull requests an upstream item is
  backticked, never a URL, link or bare `#N`, unless the user wants the ping; commit messages
  name none. In a fork checkout `gh` targets upstream: pass
  `--repo` for our fork.
- **Homework before, notes after:** who contributes, policy, AI use, load, pace, kept in
  soul's `research/upstream-projects.md`, revised after every reply.

*37 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Review and thank outside PRs

Default contributor files: `NewGraphEnvironment/.github`. Review an outside PR as ours, by its
template: first ask, once, when "AI use" is blank or missing, and for `Assisted-by:` where it names
a tool a commit lacks; then close what the guide says we may, with its reason. Thank in `NEWS.md`
where kept, `ctb` if we judge it earned.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Credit Claude; a session link only on a cloud PR in a private repo

In our repos, commits end with `Co-Authored-By`, PR bodies with "Generated with Claude Code",
and issues carry no Claude line bar an `upstream-draft`'s sentence. A session link has one
home: the PR body a **cloud** session opens in a **private** repo keeps the harness's footer;
commits, local sessions and public repos carry none. The harness's attribution reminder asks
for a `Claude-Session:` trailer and a URL, and defers to a repo's rule: this one.
A cloud session reads no user settings, so in a public repo
only this line guards it. `/gh-pr-merge` step 3b strips a public PR body's link; trailers stay.

*13 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Auto mode refuses a production write whatever the chat says

Auto mode's classifier can refuse a command as a production write (a live store rewritten, a
deploy, a publish), and approval given in chat does not reach it. On the **first** such
refusal, say so once and offer two routes: the user leaves auto mode for that step (Shift+Tab)
and approves the prompt, or runs the bare command themselves (below). Do not retry or suggest a restart.

It names a **category** ("Production Deploy"), not *earlier conversation content*, so it is
not the secret-read clamp (`newgraph.md`), which needs a restart.

**It classifies the command text, so it also fires on a write the file tools can make
safely.** Where what was refused is an edit to a tracked file rather than the publish itself,
take Read and Edit first, as the denial text offers, and say the classification was wrong.
Keep the two routes above for the command that really does publish.

*23 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Hand the user bare commands

When the user must run a command themselves (an interactive login, a sudo-needs-TTY
operation, anything the Bash tool is blocked from running), give the **bare command** in a
fenced block, ready to paste. Never prefix it with `!`: here it does not run, or runs from `$HOME`.

- **Anchor every path**: absolute, or after `cd <repo-root> &&` on the same line.
- Keep it paste-safe, **short enough not to wrap**, and say what the first output line must read (`PUBLISH run`), so a
  dropped flag shows before anything is written.
- **Several commands go on one line.** A multi-line paste can run only its first line, with no
  error: join them with `&&` or a `for` loop over the list, still short enough not to wrap;
  past that, hand one per turn.

**A file under `~/Downloads` may be unreadable by the agent process.** Probe with
`ls ~/Downloads >/dev/null 2>&1 && echo readable || echo blocked`; Desktop and Documents are
granted separately, so probe each. If blocked, ask for one copy into the repo, with absolute
paths.

*13 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Read a name for what it sounds like: the user dictates

Messages often arrive by voice, so names come spelled by sound ("maxxam creek" was Maxan
Creek). Resolve a place name against BC Geographic Names or the Freshwater Atlas before it
lands in an issue, code or a query, and read an odd phrase for the word it sounds like
before asking about it.

### Link every issue and PR you name to the user

When a message to the user names an issue or a PR, make the number a link:
`[repo#12](https://github.com/<owner>/<repo>/issues/12)`,
`[repo PR #13](https://github.com/<owner>/<repo>/pull/13)`.

- **Say what each one is** in a few words, unless its sentence already does: a list of bare
  links fails this. A `Stop` hook, `settings/hooks/reply_links-check.py`, holds a reply that
  breaks either half; its no-context check is a heuristic, so a reply it misjudges may stand.
- **Cross-repo references carry the repo** (`other#12`): a bare `#N` is a working link to the
  wrong repo, and naming the collision in prose afterwards does not fix it; re-qualify the link.
- Before sending a report with many numbers, spot-check two or three through `gh`: the ones
  typed from memory or whose type you inferred.
- Scope is messages to the user, and PR and issue bodies read from outside the repo; commit
  messages autolink already. An upstream item in our repos' GitHub text is backticked (§4, pings).

*11 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Surface upstream defects and gaps; do not work around them

When a dependency or an external API misbehaves, or its contract lacks a concept you need,
surface it and ask rather than coding around it: a workaround hides the defect from whoever
could fix it, and most such dependencies are **first-party**, so a local patch leaves the bug
for every other consumer.

**How to apply:** first check an installed package is current (`check_pkg_stale.sh`, then our
package's tag and `main`, a CRAN package's CRAN) and state the versions beside the diagnosis.
Then reproduce it minimally, file an issue in the owning repo with the
repro and the exact lines (a third party's: a fork stub, above), report it, and carry on if it is not blocking: *do not hide it*, not *do not continue*.

**A gap is a change request:** file it with the contract's owner before coining a name, and
bring the choice to the plan gate. Tell: you are explaining why your names are not the contract's.

*17 lines of evidence for this rule are in `conventions/agent-operations.md`.*


# Cartography

## Style Registry

Use the `gq` package for all shared layer symbology. Never hardcode hex color values when a registry style exists.

```r
library(gq)
reg <- gq_reg_main()  # load once per script — 51+ layers
```

**Core pattern:** `reg$layers$lake`, `reg$layers$road`, `reg$layers$bec_zone`, etc.

### Translators

| Target | Simple layer | Classified layer |
|--------|-------------|-----------------|
| tmap | `gq_tmap_style(layer)` → `do.call(tm_polygons, ...)` | `gq_tmap_classes(layer)` → field, values, labels |
| mapgl | `gq_mapgl_style(layer)` → paint properties | `gq_mapgl_classes(layer)` → match expression |

### Custom styles

For project-specific layers not in the main registry, use a hand-curated CSV and merge:

```r
reg <- gq_reg_merge(gq_reg_main(), gq_reg_custom("path/to/custom.csv"))
```

Install: `pak::pak("NewGraphEnvironment/gq")`

## Map Targets

| Output | Tool | When |
|--------|------|------|
| PDF / print figures | `tmap` v4 | Bookdown PDF, static reports |
| Interactive HTML | `mapgl` (MapLibre GL) | Bookdown gitbook, memos, web pages |
| QGIS project | Native QML | Field work, Mergin Maps |

## Key Rules

- **`sf_use_s2(FALSE)`** at top of every mapping script
- **Compute area BEFORE simplify** in SQL
- **No map title** — title belongs in the report caption
- **Legend over least-important terrain** — swap legend and logo sides when it reduces AOI occlusion. No fixed convention for which side.
- **Four-corner rule** — legend, logo (our north arrow), scale bar, keymap each get their own corner. Never stack two in the same quadrant.
- **Bbox must match canvas aspect ratio** — compute the ratio from geographic extents and page dimensions. Mismatch causes white space bands, and tmap pads the panel so its scale bar reads short: draw each panel on a canvas of its own box's shape (`tmap_save(width, height = width * dy / dx)`) and stack the PNGs.
- **Consistent element-to-frame spacing** — equal margins from the frame edge
- **Map fills to frame** — basemap extends edge-to-edge, no dead bands. Use near-zero `inner.margins` and `outer.margins`.
- **Suppress auto-legends** — build manual ones from registry values
- **ALL CAPS labels appear larger** — use title case for legend labels (gq `gq_tmap_classes()` handles this automatically via `to_title()` fallback)
- **Google imagery is a link, never an embed beside our map** — its terms bar its services "with or near a non-Google Map", key or not. Link per feature (template in the `cartography` skill), as an undated look
- **A maptiles custom provider URL ends in `.jpg`** (`.../MapServer/tile/{z}/{y}/{x}.jpg`) — an extensionless one fails at `get_tiles()` in maptiles 0.11.0 and is read as PNG from 0.12
- **Ask Wayback, not the map, for newer Esri imagery** — call `dft_wayback_captures(zoom = z)` once per zoom, 10 to 22, and compare: one call keeps one zoom per feature
- **Give a web map hex colours, never R colour names** — MapLibre (mapgl) cannot parse `grey80` and drops the whole layer. Convert with `m <- grDevices::col2rgb(x, alpha = TRUE); grDevices::rgb(t(m[1:3, ]), alpha = m[4, ], maxColorValue = 255)`, refusing `NA` first: it converts to transparent
- **Choose the window by measuring** — grid the area and draw the part where the story separates; the first window tried rarely shows it
- **Every map places its reader** — town labels on every map (from `gns_geographical_names_sp`, gq's `town`, or, on a web map, a basemap naming them), and the river named on the map and in the caption. An article's static map also gets Esri World Topographic Map blended with World Shaded Relief (`gq_basemap_tiles()`, `gq_basemap_blend()`), Freshwater Atlas stream names, and data colours that stand off its blue water
- **Labels follow the registry, with a halo, never a box**
- **Compare two rules side by side** — a pair across the page, each map showing what that rule alone holds
- **Draw in BC Albers with tiles warped to it** (`crs = 3005`), and rasterize a large polygon onto the window rather than `st_crop()` it: both failures cut the layer silently

*29 lines of evidence for this rule are in `conventions/cartography.md`.*

## Self-Review (after every render)

Read the PNG and check before showing anyone.

### Placement

1. Correct polygon/study area shown? (verify source data, not just the bbox)
2. Map fills the page? (no white/black bands)
3. Keymap inside frame with spacing from edge?
4. No element overlap? (each in its own corner)
5. Legend over least-important terrain?
6. Consistent spacing across all elements?
7. Scale bar breaks appropriate for extent?

### Does it communicate?

Every check above is about **where elements sit**; a map can pass all seven and
still not say what it is about. These are the half placement cannot reach.

8. **Is every prominent feature in the legend?** Rank what draws the eye *in the
   rendered image*, then confirm each of the top few is in the legend. A legend
   checked against the layer list always says yes.
9. **Is the subject obvious to someone who has never seen this area?** An AOI
   that renders identically to its surroundings is not delineated by a thin
   boundary line — the reader has to be told where to look. Containment (a fill,
   a dimmed exterior, a mask) is what does it.
10. **Does the symbology have a hierarchy, or is it flat?** If one class holds
    the great majority of the features, it will dominate regardless of how
    correct its size is. Ask what the map is *for* and de-emphasise or filter
    accordingly — and say in the caption or prose that you did.
11. **Does the basemap earn its contrast cost?** A basemap that adds no readable
    terrain is not neutral: it lowers the contrast of everything drawn over it.
    Blend parameters that mute it into a flat field are worse than no basemap; fade
    it only as far as the data reads and the terrain and names still do.
12. **Is the type sized for the width it is published at, not rendered at?** A
    7 in figure in a ~700 px column shrinks about 40%, so `size = 0.5` text lands
    at a few pixels. Check it at its delivered width.
13. **Does every layer's data cover the whole window?** Dim the part of the
    window a layer's data does not reach, in every map that shares the window: a
    layer read for some watershed groups, catalogue items or one model run leaves
    the rest blank, and blank reads as none: no access, no floodplain.
14. **Does it look finished?** Thin bars, white separators between classes, no
    boxes or shadows.

### Why this half exists

Placement checks can all pass on a map nobody can read; these ask whether it communicates.

*12 lines of evidence for this rule are in `conventions/cartography.md`.*

See the `cartography` skill for full reference: basemap blending, BC spatial data queries, label hierarchy, mapgl gotchas, and worked examples.

## Land Cover Change

Use [drift](https://github.com/NewGraphEnvironment/drift) and [flooded](https://github.com/NewGraphEnvironment/flooded) together for riparian land cover change analysis. flooded delineates floodplain extents from DEMs and stream networks; drift tracks what's changing inside them over time.

**Pipeline:**

```r
# 1. Delineate floodplain AOI (flooded)
valleys <- flooded::fl_valley_confine(dem, streams, area_field = "upstream_area_ha")

# 2. Fetch, classify, summarize (drift)
rasters   <- drift::dft_stac_fetch(aoi, source = "io-lulc", years = c(2017, 2020, 2023))
classified <- drift::dft_rast_classify(rasters, source = "io-lulc")
summary    <- drift::dft_rast_summarize(classified, unit = "ha")

# 3. Interactive map with layer toggle
drift::dft_map_interactive(classified, aoi = aoi)
```

- Class colors come from drift's shipped class tables (IO LULC, ESA WorldCover)
- For production COGs on S3, `dft_map_interactive()` serves tiles via titiler — set `options(drift.titiler_url = "...")`
- See the [drift vignette](https://www.newgraphenvironment.com/drift/articles/land-cover-change.html) for a worked example (Neexdzii Kwa floodplain, 2017-2023)


# CI Monitoring

When this repo has GitHub Actions workflows, scan recent runs on session start, so a failed deploy, vignette build or citation update does not linger until someone notices.

## On Session Start

A failure counts only while it is the newest run of its workflow on its branch: a later run
on the same branch that passed fixed it, and a branch whose PR has merged or closed is not the
default branch's problem.

```bash
DEF=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name) || DEF=main
gh run list --limit 20 --json databaseId,headBranch,event,workflowName,conclusion,createdAt \
  --jq 'sort_by(.createdAt) | reverse | .[] | [.databaseId, .headBranch, .event, .workflowName, .conclusion, .createdAt] | @tsv' \
| awk -F'\t' -v OFS='\t' '
    { k = $4 "|" $2 }
    !(k in top) { top[k] = $1; topc[k] = $5 }
    $5 == "failure" || $5 == "cancelled" || $5 == "startup_failure" || $5 == "timed_out" || $5 == "action_required" {
      line = $1 " " $4 " on " $2 " (" $3 ") " $5 " " $6
      if (top[k] == $1) print $2, line (($2 == DEF) ? "" : " · BRANCH")
      else if (topc[k] == "success") print $2, line " · fixed by run " top[k]
      else print $2, line " · newest run " top[k] " " (topc[k] == "" ? "in_progress" : topc[k]) (($2 == DEF) ? "" : " · BRANCH")
    }' DEF="$DEF" \
| while IFS=$'\t' read -r b line; do
    case "$line" in
      *" · BRANCH")
        st=$(gh pr list --head "$b" --state all --limit 1 --json state -q '.[0].state // "none"' 2>/dev/null) || st=unknown
        case "$st" in MERGED|CLOSED) echo "${line% · BRANCH} · branch merged" ;; *) echo "${line% · BRANCH} · branch $b, PR $st" ;; esac ;;
      *) echo "$line" ;;
    esac
  done
```

A row with no suffix is a live failure on the default branch; `· fixed by run <id>` and
`· branch merged` are history. Only a
`success` fixes a failure: a newer run that is still running, was skipped, or died at startup
leaves the failure live, and the row says `· newest run <id> <conclusion>`. A `startup_failure`
(a workflow file pushed broken), a `timed_out` and an `action_required` are failures in their own
right and print as rows. Keep a `cancelled` row only if its annotations report a timeout, or, where they cannot be read, no other
run of its workflow arrived in its last 5 minutes ("A timed-out run reads `cancelled`"); say timed out (or by hand), not failed.

*5 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

If any live failures since the last visit, surface to the user before starting other work:

> Workflow `<name>` failed `<time>` ago (run `<id>`). Investigate with `gh run view <id> --log-failed`. Fix or proceed with current task?

User decides; do not auto-fix. `/gh-pr-merge` watches a fresh merge's runs; this scan is the backstop for failures nobody watched (web-UI merges, schedules, dispatches).

## A green run does not mean the site is current

CI conclusion and published content are two different facts. Check the second one
directly when it matters — the deploy commit, not the run status:

```bash
git fetch -q origin gh-pages && git log -1 --format='%s' FETCH_HEAD
# "Deploying to gh-pages from @ owner/repo@<sha> 🚀"  <- the last commit that started a run?
```

Compare it with the last commit that started a run, not with the tip: a bot commit and a
housekeeping push tagged `[skip ci]` start none, so a site built from the commit below them
is current when they touch nothing the site publishes.

GitHub can create a workflow run minutes after the push that triggered it, and
out of order with a later push, so a parent commit's run can deploy over its child's with
both runs green and the published site one commit stale.

These do **not** fix it:

- `cancel-in-progress: true` — cancels an *overlapping* run. In the measured case the
  runs never overlapped (`created == started` on both, second created after first
  finished), so there was nothing to cancel.
- A `concurrency:` group — the r-lib pkgdown template already sets one at the job
  level (`group: pkgdown-${{ github.event_name != 'pull_request' || github.run_id }}`).
  Grepping for a top-level `concurrency:` key misses it and invites a redundant
  "fix". Serializing runs doesn't order events that arrive late.

There is no workflow-side fix, because the reordering happens before the workflow
exists. The remedy is detection: check the deploy provenance, and re-dispatch
(`gh workflow run <file> --ref main`) if it's behind. Harmless when the stale
commit changed nothing the site publishes — confirm via `.Rbuildignore` / `_pkgdown.yml`
rather than assuming.

*5 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## Don't push to the default branch between a merge and its CI settling

The r-lib templates set `concurrency` with `cancel-in-progress: true`, so a second push
to `main` cancels the first push's still-running workflows. That is correct; the problem is that a **cancelled** run and a **failed** run look
the same in the status column, so a routine follow-up push turns a green merge into
one the next person must read a log about, and the log does not exist.

The routine follow-up is the one that bites, because it is the one nobody counts as a
push: a typo fix, a `.gitignore` line, an untagged `CLAUDE.md` drift sync. `/compact-prep`
step 6 runs `claude_md_drift.sh apply`, which **pushes**. Run by hand after `/gh-pr-merge`,
that lands seconds after the merge; `/gh-pr-merge` step 12, which runs it for you, waits for
step 10's watch to read green first. A housekeeping push carries `[skip ci]`, starts no run and
cancels nothing only where soul's `ci_skip.sh` admits it: every commit touches only
`CLAUDE.md`, `comms/`, `planning/`, `research/` or `.claude/`, in an R package whose shape
it admits. Anywhere else the sync pushes untagged, and this rule holds.

Order them: watch the merge's runs to completion, *then* push anything else.

Where a push has already gone out and cancelled something, `/gh-pr-merge` step 10 has the
reading: `skipped` is `⊘ superseded`, and `cancelled` is too when another run of its workflow arrived
in its last 5 minutes, else `✗` (a timeout or a hand cancel); confirm the newest SHA that started a run passed. Do not re-dispatch the cancelled one.

*3 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## Don't use `gh run watch` to wait

It polls hard enough to trip GitHub's *secondary* rate limit, which `gh api
/rate_limit` does not report — every primary bucket reads full while calls return
403. Retrying extends it. Poll sparsely with `gh run view <id> --json status,conclusion`,
and prefer `git fetch` over the REST API for anything git can answer.

## A setup failure and a build failure look identical in the status column

`gh pr checks` and the Actions UI report one word per job. A run that died fetching its
own toolchain and a run that died because the code is broken both read `fail`, and only
the second says anything about what you just shipped.

```
Error in download.file(...) : status was 'SSL connect error'
download of package 'pak' failed
Error in loadNamespace(x) : there is no package called 'pak'
```

That is `setup-r-dependencies` failing before the package was ever built.

**Read which step failed before drawing a conclusion**, especially on a release commit
where the instinct is to distrust the tag:

```bash
gh run view <id> --log-failed | grep -iE 'error|fatal' | head
```

If it died in dependency setup, rerun once. If it dies the same way again it is the
upstream CDN: say so and stop, rather than spend runs on something no change in the repo can fix.

A job that failed with **no steps** never started, and `--log-failed` answers `log not found`.
Read why from its check run's annotations, `gh api repos/<owner>/<repo>/check-runs/<job id>/annotations
--jq '.[].message'`: a refusal for failed payments or a spending limit is the account owner's to fix, and a
re-run before they fix it is refused the same way.

A PR with **no checks at all** may be conflicted: read `gh api repos/<o>/<r>/pulls/<N> --jq .mergeable_state` first, re-reading while it says `unknown` (GitHub computes it lazily). GitHub creates no `pull_request` run while it reads `dirty`, so merge the base in, resolving the conflicts, instead of waiting or re-dispatching.

*7 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## A timed-out run reads `cancelled`
Read a `cancelled` run's annotations before calling it superseded: its job ids from `gh run view <id> --json jobs --jq '.jobs[].databaseId'`, then `gh api repos/<o>/<r>/check-runs/<job id>/annotations`. A timeout says "The job has exceeded the maximum execution time", and its `--log-failed` is empty. A fine-grained token has no Checks permission, so it cannot read annotations: read the runs instead (`gh api 'repos/<o>/<r>/actions/workflows/<id>/runs?created=%3C%3D<updated_at>&per_page=100'`). The cancel was superseded when another run of its workflow, not from a pull request, was created or started in its last 5 minutes (a group that does not cancel in progress leaves an earlier one waiting); otherwise it was a timeout or a hand cancel.

*7 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## R workflows live in NewGraphEnvironment/flows
Change a runner, timeout or step there and fast-forward `v1`; a workflow marked at its top as its own is changed in its repo. Re-run all jobs: re-run failed reuses the old copy.

## A hung setup step holds the concurrency group for six hours
A run `in_progress` long past its usual duration, with a newer run of it `pending` behind, is a hang: confirm no step moved (`gh run view <id> --json jobs`), then `gh run cancel <id>`; the lasting fix is `timeout-minutes:`. A slow `setup-r-dependencies` may be compiling (`ℹ Building <pkg>`, in the web UI while it runs); sources on `cran.rstudio.com` mean `code-check-r.md`, "pak Behavior".

*9 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## A job-level `concurrency` group must vary with the matrix, or the jobs cancel each other

`concurrency` at the **job** level is evaluated **per matrix job**, so a group string that
does not vary with the matrix puts every runner in one group — and with
`cancel-in-progress: true` they cancel each other. At most one platform runs per push.

```yaml
# WRONG: identical for all three entries
concurrency:
  group: check-${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

# right
  group: check-${{ github.workflow }}-${{ github.ref }}-${{ matrix.config.os }}
```

`fail-fast: false` does not help — that governs failures, not cancellation.

**It fails in the quiet direction.** A cancelled run reports `cancelled`, not `failure`, so
two platforms that never ran look like two superseded by a newer push, and nothing says the
coverage was lost. `/gh-pr-merge` step 10 reads it as `✗` when no other run of its workflow
arrived in its last 5 minutes, but the status column does not.

The entries above concern cancellation **between pushes**, which you want; this is cancellation **within one push**, which you never do.

*10 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*


## A push `paths:` filter skips an empty commit, and dispatch and schedule run only from the default branch
Before planning to re-run a workflow on a feature branch, check how it is triggered. An empty commit (`git commit --allow-empty`) changes no files, so a `push` trigger with a `paths:` filter skips it, and the skip is silent: no run is created, so nothing reports anything. `workflow_dispatch` only works for a workflow file already on the default branch, and `schedule` only fires from there. So a branch-only workflow is re-run in one of three ways: push trigger with no `paths:` (the branch filter scopes it), `gh run rerun <id>`, or a commit that touches a filtered path.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A commit pushed by the Actions token starts no workflow, so wait on the SHA you pushed
Key a CI waiter on the SHA you pushed, never on the default branch's tip: a bot commit made with `GITHUB_TOKEN` (an `update-citation-cff` auto-commit, a docs regen) lands on top of yours and, by GitHub's design, triggers no workflow run, so a loop waiting for runs on the tip waits forever.

The tip moves seconds after a release push, which is exactly when a waiter is started. The bot commit also needs no check of its own when it only touches a file the site does not publish; confirm the deploy provenance instead (the `gh-pages` subject names the SHA that was built).

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A pending run cancelled by a `concurrency` group runs no steps, so its failure alarm never fires
With `cancel-in-progress: false`, GitHub keeps one running and one pending run per group, and a newer run cancels the pending one before its job starts. An `if: failure() || cancelled()` alarm step is part of that job, so it never runs and the displaced run disappears silently. Count on the next scheduled run to pick the work up, or dispatch it by hand. Do not write that the alarm covers it.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A deploy commit on `gh-pages` is not yet a served page
Before telling anyone a Pages URL is live, fetch it and compare the bytes with the source: the deploy commit lands on `gh-pages` before the `pages-build-deployment` run publishes it, and until that run finishes the URL still answers 404.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A Quarto website renders every Markdown file unless `project: render:` lists its pages
Set `render:` in `_quarto.yml` (`["*.qmd", "!comms/"]`, or the site's own pages): with none, a Quarto website renders every `.md` in the repo, `CLAUDE.md` and `comms/` included, so one file Quarto cannot read fails every publish and one it can is published.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## `gh run list --commit` needs the full SHA, and `--workflow` cannot name the Pages run
Key a CI waiter on `gh run list --commit "$(git rev-parse <ref>)"` and pick a run by name in `--jq`: a short SHA returns an empty list with exit 0, and `--workflow 'pages build and deployment'` fails, because GitHub's built-in Pages run has no workflow file.

Both fail quietly in a waiter: an empty list reads as "no runs yet", so the loop runs to its cap, and a failed `--workflow` lookup leaves the run id empty.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

# Code Check — Python
Traps in Python: the interpreter, pytest, the HTTP stack under pystac, and MkDocs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-python.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### A script named after a stdlib module shadows that module when run by path
Name a script so it cannot collide with the standard library (`enum_sites.py`, not `enum.py`).

### Proxy variables do not take a pystac test offline: block at the socket
To make Python tests network-proof, patch the socket layer to refuse every non-loopback lookup and connection, in `pytest_configure`, and clear the proxy variables with `NO_PROXY=*`.

### A conftest guard covers only the invocations that load it
Put a session-wide guard in the repository's root `conftest.py`, and pin it by behaviour in a child process.

### `mkdocs build --strict -q` passes a dead link
Run `mkdocs build --strict` without `-q`, and set all seven `validation:` keys to `warn` in `mkdocs.yml`.

### `tempfile.mkstemp` then `os.replace` leaves the target at mode 0600
Set the temp file's mode before the rename: the target's own (`os.stat(path).st_mode & 0o7777`) when it exists, `0o666 & ~umask` when it does not.

### A line break inside an f-string's braces parses only on Python 3.12+
Parse or test a script under its declared `requires-python` floor (`uv run --python 3.11 --script …`).

### Drive LibreOffice over UNO as an `soffice` macro, not with its bundled Python
Put the script in the private profile's `user/Scripts/python/` and start it as a macro, since on macOS LibreOffice's bundled interpreter run directly is killed at once.

### `re.match` with `$` accepts a trailing newline
Validate a whole string with `re.fullmatch()`, and write `[0-9]` for an ASCII digit.

### `urllib.parse` normalises differently on different routes
Remove dot segments yourself (RFC 3986 §5.2.4) and merge by hand before comparing a path from a URL with a key: `urljoin`, `urlsplit`, `urldefrag` and `posixpath.normpath` each normalise more, on some routes only.

# Code Check — R
Traps in R: the language and base/utils behaviour, package internals (`R CMD build`, `.Rbuildignore`, roxygen, lintr, `data-raw/`, testthat, pak), and the DBI/duckdb/arrow data layer.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-r.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Read-back shape must match write-back shape
A script that reads a file and writes it **back to the same path** is idempotent only if the reader accepts what the writer produces.

### Moving prose into a code chunk hides it from tools that scan the document
- Tools that scan an R Markdown document for prose (citations, cross-references, spell-check, word counts) skip code chunks.

### `fs::dir_ls(glob = )` matches the FULL path, so a bare filename pattern matches nothing
Give `fs::dir_ls()` an anchored `regexp =`, never a `glob =`: a glob matches the whole path, with `[...]` classes escaped.

### `glue()` trims common leading whitespace
- `glue::glue()` strips the common indentation of its input, so a template whose output must keep exact indentation (XML, YAML, Makefiles, Python) comes out valid-looking and wrongly indented.

### A `glue()` named argument shadows caller variables in the arguments after it
Compute each value before the call and pass the result.

### `f(g(x)) <- v` needs a `g<-`, not an evaluated `g(x)`
- R parses **any** call on the left of `<-` as a replacement function, all the way down.

### A replacement function on an `xml_missing` node is a silent no-op
`xml2::xml_find_first()` returns an `xml_missing` object when nothing matches — not `NULL`, not an error.

### `download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`
Read an HTTP status from `curl::curl_fetch_disk()`'s `status_code`, never from `download.file()` messages.

### A URL handed to a reader goes through R's 60 s connection timeout
Download a large remote file to a `tempfile()` with httr2 or curl and read the copy, never `jsonlite::fromJSON(url)`, `readRDS(url(u))`, `read.csv(u)`.

### A raw-accept `gh::gh()` result is bytes, and a GraphQL failure arrives with HTTP 200
Read a raw-accept `gh::gh()` result with `rawToChar(unclass(x))`, and stop on non-NULL `$errors` after `gh::gh_gql()`.

### `on.exit()` at a script's top level never fires
- `on.exit()` registers a handler on the *current frame*.

### A `data-raw/` script must load the source tree, not the installed package
- `requireNamespace("pkg")` succeeds whenever **any** version is installed.

### `lintr` also resolves against the installed package, not the source tree
For a `no visible binding` lint on a constant added on this branch, check `exists(name, asNamespace(pkg))`.

### Regenerated binaries churn git even when nothing changed
- Formats that embed a creation timestamp or other run-varying metadata produce a different file on every rebuild.

### Tests that silently do not run
`expect_snapshot()` **skips on CRAN**, and `testthat` treats a non-interactive run as CRAN by default.

### testthat counts an uncaught error under `error`, not `failed`
Count `r$failed > 0 | r$error` over `r <- as.data.frame(testthat::test_file(f))`, never `failed` alone, and skips from `ProgressReporter`'s `n_skip`.

### A `skip_if_not()` skips only its own `test_that()` block
Before blaming a failure, or its absence, on a skip, find the `test_that()` block the skip sits in.

### `expect_gt()` and friends take no `info` argument
Passing `info =` to `expect_gt`, `expect_lt`, `expect_gte` or `expect_lte` is an **error**, not a warning.

### pak Behavior
- pak stops on first unresolvable package — all subsequent packages are skipped

### Reproducibility
- Branch pins (`pkg@branch`) are not reproducible — document why used; the fuller pin policy (no suffix by default, never a bare SHA) is under "Two repos pinning the same remote" below

### A duplicate knitr chunk label fails the build, and reading the diff will not find it
Chunk labels must be unique **within a document**.

### `R CMD build` ships every top-level directory not in `.Rbuildignore`
- Internal coordination directories (`comms/`, `research/`, `planning/`, `dev/`) land in the tarball and so in the library of anyone installing from GitHub.

### `R CMD build` ships the `.git` FILE when you build from a worktree
A package built from a `git worktree` ships `.git` (a file holding an absolute path); list `^\.git$` in `.Rbuildignore`.

### Shiny serves a dependency's whole `src`
Give an `htmlDependency` a `src` holding only its files: Shiny ignores `all_files`.

### `.Rbuildignore` has no comment syntax — every line is a live regex
`tools:::inRbuildignore` loops over every non-empty line and ORs `grepl()` of it against the file list.

### Base name shadowing in formal args
- Avoid `names`, `length`, `data`, `c`, `t`, `T`, `F`, etc. as formal argument names.

### Cross-function consistency for label/string normalization
- When two functions in a package both decide whether a string is a "system value" (or any normalized form), they MUST use the same comparison.

### `$` on a list partial-matches, so a longer sibling key answers for a missing one
- `x$foo` on a list returns `x$foo_bar` when `foo` is absent and `foo_bar` is the only key with that prefix.

### `modifyList()` can ignore an unnamed or empty list
Set whole named fields, `x[names(val)] <- val`, with every element of `val` named.

### A database driver's value is not a base R type — and it fails twice
A column fetched through DBI does not arrive as the base type its SQL type suggests.

### A value compared as `::text` in SQL has PostgreSQL's spelling, not R's
Write native types from R and cast once in SQL.

### arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated
- arrow's dplyr backend errors on grouped `slice_max`/`slice_min` (`arrow_not_supported("Slicing grouped data")`).

### as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone
Construct instants explicitly, passing `tz =` at parse time.

### as.POSIXct on character infers ONE format for the whole vector
- `as.POSIXct(x)` on a character vector picks one format, the first that parses **every** element, and `strptime` **ignores trailing characters**.

### Inserting a helper between a roxygen block and its function rebinds `@export`
- roxygen2 attaches a block to **whatever object follows it**.

### open_dataset(unify_schemas = TRUE) requires aligned types
- Schema unification across files only merges what types allow: `timestamp[us, tz=UTC]` will not merge with naked `timestamp[us]`.

### duckdb larger-than-memory dedup: shard the work — settings won't save you
- duckdb's **window operator** (QUALIFY row_number ...) does not spill enough to survive big partitions (OOM'd an 8 GB limit on a ~124M-row input).

### `nzchar(NA)` is TRUE — non-empty checks silently pass NA
- `nzchar(NA)` returns `TRUE`, so the natural "is this cell filled in" test — `all(nzchar(trimws(x)))` — waves through a column full of `NA`.

### A `for` loop that builds `aes()` captures the loop variable lazily
`aes()` quotes its arguments, so `aes(fill = lab[i])` is not evaluated until the plot is drawn, when `i` holds its **last** value.

### ggplot2 legends and labels: a key for an unused factor level, and ggrepel labels that must avoid each other
Keep `drop = FALSE` on the scale and give the layer a named `show.legend` that also sets `FALSE` for each other legend.

### `paste()` with a zero-length argument returns length ONE, not zero
`paste0("x", character(0))` is `"x"`, so a key built per element gains a phantom member for an empty vector; guard that case.

### `strsplit()` drops a trailing empty field, so a trailing separator vanishes
Leading empties survive and trailing ones do not, which is what makes it hard to reason about from memory.

### `identical()` on two reader results tests the reader, not the file
Compare the file itself (`tools::md5sum()`) to show it was not modified, never two reader results.

### Under `R CMD check`, tests run from a temp dir against the INSTALLED package
Three shapes, all green under `devtools::test()` and broken under `R CMD check`, the direction that costs the most time.

### `dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect
SQLite creates a database on connect.

### CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests
- `readr::read_csv()` defaults to **`trim_ws = TRUE`** and silently strips leading and trailing whitespace.

### readr crashes R on a byte its declared encoding does not define
Before a `readr` read with a single-byte `locale(encoding = )`, refuse a file holding a byte it leaves undefined.

### `R CMD check` rejects a filename containing a space
- "checking for portable file names" fails on any file in the built package whose name has a space.

### `sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent
Sort with `method = "radix"` wherever the order builds a canonical string.

### A library call that dispatches on a global option is not a pure function
A function whose *units* or *algorithm* a session-wide setting chooses behaves differently by what the caller did before reaching it.

### `identical(-0, 0)` is TRUE in R, and the two still digest differently
A hash over R's serialized bytes, as `digest::digest()` takes by default, separates positive and negative zero.

### Two repos pinning the same remote at different tags is an unsolvable install
`Remotes:` pins are per-repo, but resolution is global.

### `file(open = "wb", encoding = )` does not re-encode on write
The `encoding` argument to `file()` governs how bytes coming *in* are interpreted.

### A scalar helper called from `glue()` or `mutate()` recycles instead of erroring
`glue()` vectorises over its inputs.

### Never name a durable artifact by a hash the library reserves the right to change
`rlang::hash()` carries **no cross-version stability guarantee**, and rlang says so in its own NEWS for 1.3.0:

### `vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included
A named `FUN.VALUE` looks like it guarantees row names on the returned matrix.

### `source()`ing a config into the render environment leaks it into the next render
`source(params$config)` inside an Rmd puts every config value into the environment `render()` evaluates in.

### One very long table cell hangs paged.js, and it presents as a Chrome timeout
A ~600-character free-text field in a `kable` cell wedged `pagedown::chrome_print` indefinitely.

### chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`
Serve a page chromote must load from a separate process, and never `throw` inside a paged.js hook.

### `pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`
Run it under `withr::with_envvar(c(TMPDIR = tempdir()))`: on Linux R CMD check reports the leftover `com.google.Chrome.*` directories.

### `kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`
Pass `format = "html"` to `knitr::kable()` when its `table.attr` must survive `kableExtra::kable_styling()`, and leave `label` at its default.

### `stats::aggregate()` has three separate silent behaviours, and each fails in a different direction
All three measured on R 4.5, all three met inside one 800-line script (drift#67).

### `stats::mad()` is already scaled to an SD
Use `stats::mad(x)` itself as the robust SD: its default `constant = 1.4826` already scales it, so multiplying again inflates it.

### A design matrix does not hold everything a formula says
Refuse an `offset()` or `|` your design matrix loses (`attr(terms(f), "offset")`, `all.names(f)`), and say what `predict()` re-evaluates.

### `deparse(body(f))` excludes formal defaults, so a body scan cannot see a default
A guard that scans function bodies for a forbidden literal is blind to that literal in a **signature**.

### `deparse()` re-encodes non-ASCII, so it answers about itself rather than the file
Scan R source for non-ASCII with `tools:::.check_package_ASCII_code()`, as `R CMD check` does, never `parse()` and `deparse()`.

### `package_version()` errors on a pre-release version string
`package_version("3.9.0beta1")` raises rather than returning `NA`: strip a pre-release suffix before asserting a version floor.

### `chk::chk_whole_number()` passes `Inf` and near-whole doubles
Round the value after `chk::chk_whole_number()`, before arithmetic, and refuse non-finite values separately.

### `tryCatch(warning = )` DISCARDS the value the expression produced
A `warning =` handler is not a filter: it replaces the whole expression.

### Do not abort inside a handler for a warning raised from C++; note it and abort after the call returns
Record a flag in the `withCallingHandlers()` handler, `invokeRestart("muffleWarning")`, and raise after the call returns.

### `match()` treats NA as a matchable VALUE, so two unknowns join to each other
`match(NA, c("1", NA))` is **2**.

### `expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test
testthat 3e captures the first message the expression emits and matches the regexp against **that one**.

### `pak` refuses to install a package that needs no compiler
Install a pure-R package with `R CMD INSTALL <checkout>` when `pak::pak()` reports missing build tools.

### `as.integer("NaN")` is `0`, and `as.integer(NaN)` is `NA`
The string round trip is the bug.

### `expect_false(identical(x, y))` cannot fail when the two are different types
`identical()` is type-strict, so it is already `FALSE` for any pair that differs in storage mode.

### `unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA
Putting per-group results back in input order by naming them looks right and returns nothing:

### `tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks
`expect_equal(x, 12.529, tolerance = 2e-2)` accepts anything within **two percent**.

### `cli` reads `{.name}` as a STYLE, not a variable, and a fold can swallow an interpolation
Three ways a `cli` message misleads: two lose a value, one runs code.

### `[[` on a named ATOMIC vector with an absent key is an error, not `NULL`
A list returns `NULL` for a missing `[[` key.

### `data.frame()` recycles a scalar against a zero-length column
It does not yield a 0-row frame — it raises, because a length-1 column and a length-0 column cannot be recycled together:

### A dot-prefixed column name can be swallowed by the verb's own formal
`mutate(x, .d = expr)` does not create a column called `.d`.

### `summarise()` and `mutate()` evaluate in order, so a later argument sees the summarised column
Once `frames = sum(frames)` has run, `frames` inside the next argument is that one-row sum, not the group's vector.

### `\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`
Leave `<` and `>` unescaped when you build a pattern from data.

### Long non-ASCII text makes base R extraction crawl
Use stringr or stringi, not `gregexpr(perl = TRUE)`, `regmatches()` or `substring()`.

### `tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete
R removes its session `tempdir()` on exit, including after `stop()`.

### R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector
Normalise a numeric YAML sequence at load.

### testthat's failure snapshots land in `tests/` and ride in on `git add -A`
testthat 3e writes `tests/testthat/_problems/*.R` and `tests/testthat/testthat-problems.rds` when tests fail.

### Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it
End every `ORDER BY` on a unique key.

### `sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names
A numeric formatter such as `sprintf("%.10g", x)` has no SQL form for non-finite values.

### Verify a float-formatting fix in its consumer, not through `as.numeric()`
Compare where the literal is parsed, or compare IEEE 754 bytes, never through `as.numeric()`.

### An `information_schema` lookup by the literal table name misses what Postgres resolves
`WHERE table_schema = 's' AND table_name = 'T'` compares the text you passed.

### Rscript reads a script as it runs, so never edit a script while a run of it is in flight
Run a copy of the script for anything long-running, or leave the file alone until the run exits.

### A range total taken as the difference of two large running totals loses the small ranges
Sum a range directly (per-range `sum()` or grouped sums), not as `cumsum[hi] - cumsum[lo]`, when ranges are small against the running total.

### A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared
List every package a test reaches with `::` in `DESCRIPTION`.

### Inside a dplyr verb, a column named like a local variable wins
Inject a local value into a data-masked verb with `!!x` or `.env$x`, never a bare `x`.

### `earthdatalogin`'s search and download calls overwrite the netrc when they find no Earthdata entry
Search NASA's CMR and download with `curl` given the netrc, or check `earthdatalogin:::has_edl_netrc()` first.

### A fetcher's test helper must make the network fail, not just mock the reader
Where a test mocks a downloader's reader, mock its search and download functions to `stop()` too.

### testthat 3e `expect_message()` returns the condition, not the expression's value
Assign inside the call, `expect_message(h <- f(x), "msg")`, never `h <- expect_message(f(x), "msg")`.

### `c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number
Put a Date first when `c()` combines an optional piece with Dates: `c(NULL, <Date>)` returns a bare day count.

### `bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template must take its types from the rows' source
Bind per-group results under a zero-row template so an all-dropped result keeps its columns.

### `sample.int(prob =)` without replacement is not a probability-proportional draw, so weighting its result again double-counts
Draw a subsample to be design-weighted **uniformly** (`sample.int(n, k)`), or keep every unit.

### `system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires
Read the exit status off the result: `st <- attr(out, "status")`, which is `NULL` on success.

### Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS
Fit models in parallel on socket workers (`parallel::makeCluster()` with `parLapply()`), not forks.

### `clusterApply()` returns `NULL` for no tasks, not an empty list
Guard an empty input before naming or indexing a `clusterApply()` or `clusterApplyLB()` result.

### `c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`
Strip the name before you label it: `c(axis = unname(v[1]))` or `c(axis = v[[1]])`.

### `trace(exit =)` also fires when the function raises, and `returnValue()` then has no value
Give `returnValue()` a default and check its length.

### `Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one
Write `Rscript -e 'expr' a b`, not `Rscript -e 'expr' --args a b`.

### `read.delim()` quotes by default, so a `"` in a field silently swallows rows
Read a TSV you wrote unquoted with `quote = "", na.strings = character(), comment.char = "", fill = FALSE`.

### duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it
Run `LOAD icu` on the connection before any query that needs it, or use a function that needs no extension.

### duckdb refuses a parent delete in the transaction that deleted its children
Delete rows a foreign key still points at as separate autocommit statements, children first, never in one `DBI::dbWithTransaction()`.

### `fs::path()` collapses the `//` after a URL scheme, so it cannot build URLs
Join a URL with `paste(base, key, sep = "/")` or `file.path()`, never `fs::path()`.

### R's default curl user-agent fails on canada.ca, and the error names HTTP/2, not the agent
Set a user-agent on every R fetch of a `canada.ca` page: R's default fails with an HTTP/2 error that never mentions the agent.

### `utils::URLencode()` returns its input unchanged once it holds any `%xx`
Encode a URL's raw-unsafe characters with an encoder of your own: `URLencode()` does nothing to a partly encoded string.

### `curl`'s `timeout` handle option drops the fraction of a second
Pass `timeout_ms = round(seconds * 1000)` to `curl::new_handle()`, not `timeout = seconds`, when the limit can be fractional.

### `climr::downscale()` returns its reference-period row even with `return_refperiod = FALSE`
Keep only the observed series (`DATASET == "<obs_ts_dataset>"`, four-digit `PERIOD`) before averaging climr output over years.

### A `function(...)` mock hides arguments the real callee no longer accepts
Assert a `function(...)` mock's argument names against the real callee's `formals()`.

### `expect_message(regexp = "...$")` never matches, because `message()` appends `"\n"`
Do not end-anchor the regexp: the condition message carries the trailing newline.

### `load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree
Run the old-dependency side of a before/after comparison from a `git worktree` of the pre-bump commit.

### `tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one
Record the condition in the handler (`hit <<- TRUE`) and raise after `tryCatch()` returns.

### `fs::file_move()` onto an existing directory nests the source inside it
Move a directory into place with `base::file.rename()` and check its return value, FALSE for a non-empty directory, a symlink or a file target.

### `normalizePath()` renames through a symlink and returns a missing path as it was
Make a path absolute with `file.path(normalizePath(dirname(x), mustWork = TRUE), basename(x))`, which keeps its name.

### Base `file.info()` has no inode column, so `file.info(x)$ino` is NULL and any comparison of it passes
Read an inode with `fs::file_info(x)$inode`.

### `cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package
Drop the generated DOI (`x$doi <- NULL`) unless it is your own, and supply your own through `keys = list(doi = ...)`.

### A `{python}` chunk needs reticulate even with `eval = FALSE`
Set `python.reticulate = FALSE` on a Python chunk that only displays code, or declare reticulate.

### `readBin(size = 4)` returns NA for exactly 2^31, so it cannot read an unsigned 32-bit field
Sum the bytes as doubles (`sum(as.numeric(raw[i + 1:4]) * 256^(0:3))`) to read a u32 or u64 from a binary header.

### ajv honours keywords beside a `$ref`; Python's jsonschema ignores them
Keep every `$ref` alone in a draft-07 schema tested with jsonvalidate and read by pystac.

### `load_all()` runs every `.R` file at the top of a package's `data/` as a data script
Keep helper and ad hoc scripts out of `data/`: `load_all()` sources any `data/*.R` it finds there as package data.

### `ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are
Resolve NA before an `ifelse()` whose result must keep a type (`!is.na(x) & x`), or use `dplyr::if_else(..., missing = )`.

### `sub()` takes one replacement, not one per element
Paste a per-element suffix on instead (`paste0(sub("]$", "", x), suffix)`): a `replacement` longer than one uses its first element, with only a warning.

### `officer::body_replace_all_text()` misses a phrase that spans Word runs
Replace whole paragraphs, not phrases inside them.

### Fill an xlsx template through its sheet XML, not openxlsx's `saveWorkbook()`
Write the input cells into the sheet XML with xml2 and re-zip, so only the parts you edit change.

### Copy a live SQLite database with its `-wal`
Keep the pair only if both files' mtime and size held across the copy.

### jsonlite writes an empty name as the element's position
Write a JSON object with an empty key as text, not through `toJSON()`.

### Probing a TMB objective can break `vcov()` on the fit
Compute `vcov()` and `SE()` before probing a TMB objective, or save and restore `env$last.par.best` and `env$value.best`.

### Numeric routines that err at their edge, and `round()`
`besselI(x, nu, expon.scaled = TRUE)` returns 0 with no warning for large `x`.

### knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it
Set `fig.alt` from a call, not from the caption's value.

# Code Check — Shell
Tool-level traps in bash, sed, git and `gh`, and in the host toolchain those commands depend on.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-shell.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### `git diff a..b` compares TIPS; a change on `a` shows up as the branch's
Use three-dot `git diff a...b` for what a branch changed; two-dot compares tips, so changes landed on `a` show up inverted.

### git pathspec excludes: use the long form
- `:!path` is short-form magic, and git keeps parsing magic characters after the `!`.

### `sed 1d f1 f2 f3` strips only the FIRST file's header
`sed` treats multiple file arguments as one stream, so a line-address script applies once across the set, not per file.

### `sed -n '/X/,$d' file` prints nothing at all
`-n` suppresses auto-print, and `d` only deletes — so nothing is ever emitted and the output is empty.

### Reading a file line-by-line drops the last line without a trailing newline
- `while IFS= read -r line; do ...; done < file` skips a final line that has no newline after it.

### Two bash 3.2 traps under `set -u`
Two traps: an empty array, and `BASH_SOURCE` after an imported function.

### Quoting
- Variables in double-quoted strings containing single quotes break if value has `'`

### Heredoc precedence in pipelines
- `cmd1 | cmd2 <<EOF` — the heredoc binds to `cmd2` (the rightmost simple command).

### A heredoc whose body contains its own delimiter ends early, and the rest runs as shell
Give an outer heredoc a delimiter its body cannot contain, or run the script from a file.

### Paths
- Hardcoded absolute paths (`/Users/<name>/...`) break for other users

### Diagnose env/PATH problems in the shell that actually runs, not the ambient one
- Get ground truth **before** forming any theory: `env -i HOME=$HOME TERM=$TERM bash -lc 'echo $PATH | tr ":" "\n" | nl'`.

### Parallel writers sharing one output file interleave mid-record
- `xargs -P N ... >> shared_file` (or any fan-out appending to one path) is safe only while each record fits in one `write()`.

### `mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var
- BSD/macOS `mktemp -d -t <name>` requires the template to contain at least 3 `X`s (`XXXXXX` is the safe default).

### `cmd dir/*` dies on ARG_MAX at scale — and only after the expensive work succeeded
- A glob expands to argv.

### A `curl` in a parallel fan-out needs `--max-time`
- Without it, one hung connection pins a worker slot indefinitely.

### BSD vs GNU sed/grep portability (macOS hits this constantly)
- macOS ships BSD `sed`/`grep`.

### On this Mac `stat` and `date` are GNU, so the same flag letter means something else
Prefer a flavour-free form (`find -newermt`, `python3`), or call the binary by absolute path.

### `&` binds to the whole `&&` list, so assignments never reach the parent
- `cmd1 && VAR=$(...) && nohup prog > "$VAR.log" & disown` backgrounds the **entire list**, not just `nohup`.

### `gh` CLI
- **`gh pr create` resolves branch from CWD, not `--repo`**.

### On a fork, `main` may track upstream by design — comparing it answers nothing
`gh api repos/ORG/REPO/compare/upstream:main...ORG:main` returning `ahead: 0, behind: 0, status: identical` reads as *"no local work"*.

### A destructive setup and its undo must not share one timeout-able command
Never chain a destructive setup and its undo (`git stash && slow && git stash pop`) in one timeout-able command.

### `git checkout <path>` restores from the index, not from HEAD
After a `git add`, `git checkout <path>` reinstates the broken *staged* copy, so the "fix" reproduces the failure.

### Git plumbing calls whose default answers a different question
Pass the flag that names the question you mean.

### A value validated with one numeric grammar and consumed with another
Normalise a numeric string once (digits only and at most 9 of them, then `x=$((10#$x))`, then a bounded range).

### `wait` with no argument waits for every background job in the shell
Wait on the PIDs you started (`wait "$pid"`), because a bare `wait` also blocks on every other background job.

### `if ! cmd; then rc=$?` captures the negation, not the command
Inside the branch, `$?` is the status of the `!` compound — which is **0 by construction**, because the negation succeeded.

### A `pgrep -f` waiter matches a waiter's command line, so it never exits
Wait on a PID with `while ps -p "$PID" >/dev/null 2>&1; do sleep 30; done`, never `pgrep -f "job"`.

### `timeout` is GNU coreutils — a portable deadline
An assertion around something that might hang can only pass or hang, never fail (`code-check.md`, "Restore the bug and prove the guard fires").

### `aws s3 cp` cannot tell a missing key from a missing bucket
Probe `s3api head-bucket` then `head-object`: only a 404 from a reachable bucket means absent, and a 403 is permissions.

### An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count
Verify an upload by comparing each object's ETag with its file, trying every part size that gives its part count.

### A verification command can be shadowed by a shell function or alias
- The shell loads the user's profile, so `diff`, `grep`, `ls` and `cat` may be wrappers, not the binary you assume.

### `pwd` keeps typed case; key on `env pwd -P`
Key on `env pwd -P`.

### psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0
Two traps in the same file type, both of which read perfectly and fail at run time.

### A second `trap … EXIT` replaces the first
`trap` registers **one** handler per signal.

### A `local` statement cannot read a variable it is assigning in the same statement
`local a="$1" lab="$2" m="/tmp/marker_${lab}"` expands `${lab}` **before** `lab` is assigned.

### Inside an `EnterWorktree` session, the Bash tool refuses command text that names git
The harness guards a session that entered a worktree: *"a worktree-isolated session's git operations must target its own worktree."*

### A `git filter-repo` seed carries the source repo's tags, and a path sed misses the language's path constructor
Two traps from seeding one repo out of another's history (2026-09-02), both silent.

### `git check-ignore -v` prints the matching pattern, and its exit status is not a per-file verdict
`-v` reports the **last matching pattern**, negations included.

### `sips -Z` scales up as well as down
`sips -Z N` resamples so the longest side is N — in **either** direction.

### Assert capabilities, not versions — a tool upgrade can remove one silently
A tool upgrade across the fleet can remove a capability without reporting failure.

### An Excel save driven by AppleScript can report success while the file keeps the old version
Read the saved file back from disk (readxl or openpyxl) before every commit, never the save's return.

### An amd64-only image needs `--platform`, and it works on your machine because it is cached
Pass `--platform` to `docker run` for an amd64-only image.

### Headless Qt in a container needs `QT_QPA_PLATFORM=offscreen`, and without it the run hangs or crashes
Pass `-e QT_QPA_PLATFORM=offscreen` to any `docker run` that starts QGIS or another Qt program with no display.

### `s3cmd ls` given several paths lists only the FIRST, and says nothing
Query one path per `s3cmd ls` call, or `--recursive` on the prefix and `grep`: given several it lists only the first, exit 0.

### `grep -c` prints the count AND exits 1 when it is zero
Write `n=$(grep -c …) || n=0`, never `|| echo 0` inside the substitution.

### A failed `git fetch` leaves the comparison you make next reading stale refs
`git fetch` and the check that follows it are two commands, and nothing links them.

### macOS `/usr/bin/awk` aborts when a regex meets a byte slice that cuts a multibyte character
Test a `substr()` slice with `==`, never with `~`, `match()` or `sub()`.

### macOS `sed` dies on an invalid byte, and GNU sed misparses it
Parse logs with `LC_ALL=C sed`: invalid UTF-8 exits 1 on macOS and misparses silently with GNU sed.

### A variable in a sed replacement is parsed, so its `\` and `&` are not literal
Never interpolate data into the replacement half of `sed "s#…#$var#"`: sed reads `\(` as `(` and `&` as the whole match.

### A fetch can fail and still deliver the commit, so when you need an object, test the object
To get a commit, resolve its sha first (`git ls-remote`) and test `git cat-file -e "$sha^{commit}"`, not the fetch's exit status.

### A default `GIT_SSH_COMMAND` outranks the machine's own ssh choice
Supply a default ssh command only when `GIT_SSH_COMMAND`, `core.sshCommand` and `GIT_SSH` are all unset.

### `curl -o` without `-L` saves the redirect page as the download
`curl` does not follow redirects unless it is given `-L`, and it exits 0 on a 3xx.

### `conda run` captures its child's output, so a pipe gets nothing
`conda run -n env cmd` buffers the child's stdout and re-emits it, and that re-emission does not reach a pipe.

### `exit` inside a loop condition ends the shell, not the test
Count instead: `while :; do left=0; for i in $ids; do done_yet "$i" || left=$((left+1)); done; [ "$left" -eq 0 ] && break; sleep 90; done`.

### A failed `cd` lets every later command run in the directory you were already in
Write `cd "$D" || exit 1` (or `cd "$D" && …`), never `cd "$D"; …`.

### macOS `/bin/bash` 3.2 quote-matches a heredoc inside `$( )`, so an apostrophe in the body is a syntax error
Pass multi-line text through a file (`--body-file`, `-F`), never a heredoc inside `$( )`.

### A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments
Open every block after the first with guards.

### An apostrophe in a `${VAR:?message}` inside double quotes is an unterminated quote
Keep apostrophes out of the message of a `"${VAR:?…}"` guard.

### An apostrophe in a comment inside a single-quoted program closes the program
Keep apostrophes out of comments inside an `awk '…'`, `sed '…'` or `python3 -c '…'` program in a script.

### A `git push` can land and still report failure, so confirm the ref rather than the exit code
After a rejected push, read the remote ref first: `git fetch -q origin && git merge-base --is-ancestor HEAD origin/<branch>`.

### Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned
Test what `ssh <mac-host> cmd` prints over Tailscale SSH, never its exit status.

### awk `==` compares version strings as numbers, so `1.1` matches `1.10`
Compare a field to a version as strings, `($i "") == (v "")`.

### `gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`
Branch on `gh api`'s exit status before reading its output.

### Put cleanup on the EXIT trap, not RETURN: a shell killed by a signal never runs RETURN
Clean up temp files and worktrees in one EXIT handler that reads globals.

### `git worktree prune` deregisters every missing worktree in the repo, not only yours
Remove only your own registration: `git worktree remove --force "$wt"`, and on failure delete only its admin dir.

### `git push --porcelain` ends with `Done` on a rejection, so `tail -1` names no reason
Take the reason from the `!` row's third tab field, else the last non-`Done` line.

### In a Perl replacement, `$1` followed by a digit is a different group
Write `${1}` whenever the text after a backreference starts with a digit.

### `for x in $(cmd | grep … || true)` hides a failing `cmd`
Assign the command on its own line under `set -e` (`out=$(cmd)`), then filter `out` with `|| true`.

### A sed/awk range can run to EOF
Never pipe a `sed`/`awk` range extract into an interpreter.

### A Python CLI redirected to a log writes nothing until it exits, so the log cannot show progress
Run a long Python command with `PYTHONUNBUFFERED=1` (or `python -u`) when its output goes to a file.

### `aws s3` progress lines end in `\r`, so a line-based count of a saved log reads zero
Translate before counting: `tr '\r' '\n' < log | grep -c '^upload:'`.

### `a && b || c` runs `c` when any step before the `||` fails
Give each setup step its own `|| exit 1` and branch with `if`.

### An Actions `run:` step with no `shell:` has no `pipefail`
Set `defaults: run: shell: bash` on the job, since a Linux step with no `shell:` runs `bash -e {0}`.

### `git mv -k` on an untracked file exits 0 and moves nothing
Rename an untracked file with `mv` and a tracked one with `git mv` without `-k`, then check the new path exists.

### `pipefail` fails `cmd | head -N | grep -q` on SIGPIPE
Capture the output first (`out=$(cmd 2>&1)`) and test the variable, or run the probe without `pipefail`.

### A list read page by page repeats an item when the list grows between pages
Drop repeats (`awk '!seen[$1]++'`) before anything counts the list or refuses a repeat.

### An `ssh` inside a remote command whose script arrives on stdin reads that script
Pass `-n` to every `ssh` that runs before `bash -s` in a remote command, or the inner `ssh` takes the piped script.

# Code Check — Spatial
terra, sf, bcdata, GDAL/OGR CLIs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-spatial.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Negative coordinates get parsed as CLI options — every BC bbox hits this
- BC longitudes are all negative, so `--bounds -124.73 49.485 -124.595 49.565` fails with `Error: No such option: -1`.

### bcdata: an empty result raises AttributeError, it does not return an empty collection
- A bbox query matching nothing exits non-zero with an `AttributeError` from geopandas about an unset geometry column.

### bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query
Compute any query string, value list or transformed geometry into a variable before `bcdata::filter()`, or wrap the call in `local()`.

### terra: operator dispatch and edge cases in package code
- **SpatRaster `%in%` is not dispatched when terra is *imported* (only when *attached*).**

### A classed abort raised while computing an argument to a terra S4 generic loses its class
Compute an argument whose evaluation can abort before calling the terra generic: `pre <- f(); post <- g(); terra::cover(pre, post)`, never `terra::cover(f(), g())`.

### terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre
- Two traps in one call, and both make a partial result look complete.

### A `...` constructor may discard trailing arguments based on the class of the first one
- A constructor that takes `...` is free to branch on **what its first argument is** and build the result from that alone.

### terra: `mask()` is `touches = TRUE`, so two "clip to the polygon" routines disagree by a cell ring
Swapping one polygon clip for another looks like a refactor and is a **methodology change**.

### terra: `sources()` on a derived raster is `""` or a random temp path, never the input
- A raster that came out of `crop()`, `project()`, `mask()`, or arithmetic is **derived**, so it has no source file.

### `sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE
The obvious way to feed WKB into a canonicalizer is a `is.raw(x)` branch that hex-encodes it.

### Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology
`code-check.md`'s cache-key row prescribes hashing WKB (`sf::st_as_binary(sf::st_geometry(x), endian = "little")`) rather than the sfc object.

### sf: `st_join(largest = TRUE)` ignores the join predicate
`st_join(largest = TRUE)` matches by intersection area whatever `join =` says, and drops zero-area geometries, so point and line overlays cannot use it.

### A point on a polygon edge can test outside on arm64 and inside on amd64
Where a point can lie on an edge, use `ST_DWithin(p, geom, 0)` and break ties explicitly: `ST_Intersects` and `ST_Covers` differed between arm64 and amd64.

### sf: name validation must account for the geometry column
- The active geometry column is a named entry in `names(x)`, but its name is **not fixed**.

### sf: `st_intersection()` / `st_difference()` return a GEOMETRYCOLLECTION that QGIS will not draw
- Intersecting or differencing two polygon layers yields a `GEOMETRYCOLLECTION` wherever the inputs *also* touch along a line or at a point.

### sf: reproject the polygon to get a lat/lon bbox, never transform the projected bbox corners
- To hand a geographic (EPSG:4326) bounding box to a bbox-filtered query (WFS/OGC features, `?bbox=`), reproject the whole AOI **geometry** then take its bbox: `sf::st_bbox(sf::st_transform(aoi, 4326))`.

### An offset regex must be anchored to a time, or a date looks like a zone
- Refusing or stripping a trailing UTC offset with something like `[+-][0-9]{2}(:?[0-9]{2})?$` also matches the end of a plain ISO date.

### A reader that accepts a UTC offset may not be applying it
GDAL accepts a UTC offset in a GeoPackage `DATETIME` and silently drops it, returning wall-clock digits that are then read in the machine's zone, so one file gives a different instant on every machine.

### Ask the file about its field names, not R
`sf::st_read()` returns a data frame, and R makes column names syntactic on the way in.

### QGIS embeds a layer's style in the `.qgs`, so rewriting the `.qml` sidecar changes nothing
A `.qgs` carries each layer's style **inside** its `<maplayer>` node — the sidecar's children are copied in when the layer is declared.

### A QGIS value map's empty choice is a fixed GUID value; its `<NULL>` label is editable
When reading a value map's choices from a `.qml` or `.qgs`, drop QGIS's empty choice by its value, `{2839923C-8B7D-419E-B84B-CA2FE9B80EC7}`, not its editable `<NULL>` label.

### An XML comment written into a `.qgs` must not contain `--`, which xml2 writes and every reader refuses
Check comment text for `--` before `xml2::xml_comment()`: XML forbids it inside a comment, xml2 writes it without complaint, and QGIS then refuses the whole project with `Expected '>', but got '[a-zA-Z]'`, a message that names no comment.

### A GeoPackage is a SQLite database, and that leaks in three ways
Writing to one directly (a `layer_styles` row, an attribute fix) is a plain `INSERT` and needs no GDAL.

### The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content
Edit a live GeoPackage through GDAL (`ogrinfo -sql`) rather than RSQLite, and assert row state rather than `dbExecute()`'s count, which includes trigger writes.

### Restoring a GeoPackage from a copy: refuse sidecars before the first read, delete them before the copy-back
A byte copy of the main file is a snapshot only when no `-journal`, `-wal` or `-shm` exists and the header is in rollback mode (bytes 18-19 = `01 01`).

### A coordinate stored as an attribute can disagree with the geometry it describes
A spatial layer that also carries `LATITUDE` / `LONGITUDE` columns has the same fact twice, and nothing keeps them consistent.

### GeoJSON in a projected CRS is silently non-portable
`sf::st_write()` and `ogr2ogr` will write GeoJSON from a projected object and emit a `crs` member naming it:

### `sf::st_perimeter()` needs lwgeom on projected data, and lwgeom is not a dependency of sf
An exported sf function whose body branches on `requireNamespace("lwgeom")` is an undeclared dependency.

### terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters
`ifel()`, `focal()`, arithmetic and `rasterize()` return in-memory SpatRasters whenever the result fits under `memfrac` (60% of RAM by default).

### `geom_sf(data = NULL)` draws nothing, silently
A `NULL` `data` argument does not error and does not warn — the layer inherits the plot's data, which for `ggplot()` with no global data is empty, so it contributes a **zero-row layer**.

### terra: `app()` calls a vector-tolerant `fun` once per CELL, and reads a 5-column return on a 5-column raster as transposed
Two contracts inside `terra::app()` that read as the opposite of what they are, both measured on terra 1.9.34 (drift#9, 2026-09-05):

### terra: `levels<-` and `coltab<-` copy first; `set.cats()` mutates in place, setting or stripping
`terra::set.cats()` mutates the raster it is given whether it strips (`value = NULL`) or sets levels.

### terra `metags()`: the empty case is `NULL`, and the sidecar is half the artefact
Three measured facts about raster **container** metadata, all of which fail quietly (floodplains#83, 2026-09-05, terra 1.9.34 / GDAL 3.8.5).

### terra `metags<-` merges into the tags a raster already has, and its setters work only from 1.8-54
To replace a raster's dataset tags, clear them first (`metags(x) <- NULL`, only when there are any) and then set, and require `terra (>= 1.8-54)`.

### `ggmap`: a fixed `zoom` silently crops points off the basemap, and `calc_zoom()` does not fix it
`ggmap::get_map()` fetches ONE fixed-size image at whatever `zoom` it is given.

### terra: `zonal()` outside its six-function fast path materializes the WHOLE grid in R
`terra::zonal()` dispatches to C++ only when `fun` is one of `max`, `min`, `mean`, `sum`, `notNA`, `isNA`.

### sf: close a rotated ring by copying the first vertex, never by recomputing it
Rotating a polygon by multiplying its whole vertex matrix — `xy %*% rot` — looks exact, and for a ring built closed it is not.

### terra: `plot(type = "classes", levels =, col =)` maps colours by POSITION, per layer
A `levels`/`col` pair is not a value-to-colour mapping.

### terra: `wrap()` carries the tempfile basename in `varnames`, so a committed artifact churns
Set `varnames` and `longnames` before `wrap()` or writing a raster produced with `filename = tempfile()`, or its random basename makes a committed artifact churn.

### `terra::plot()` leaves the device in a state where a keyword-placed `legend()` draws nothing
`graphics::legend("topleft", …)` after a `terra::plot()` or `terra::plotRGB()` **silently draws nothing**.

### A name is not a key: `GNIS_NAME` matches features all over BC
`filter(GNIS_NAME == "Buck Creek")` returns every Buck Creek in the province.

### `sf::st_read()` on a KML drops `<SchemaData>`, silently
GDAL has two KML drivers and picks `KML` by default, which does not read the `<SchemaData>` block.

### GDAL applies `-srcnodata` and an alpha mask together, and the mask loses
Two ways of saying "these pixels are not data" reach `gdalwarp` independently, and giving it both is not an error — it is an instruction to do both.

### Check an alpha-masked raster by its mask flags, not its colorinterp
Assert that rasterio's `ds.mask_flag_enums` is `[per_dataset, alpha]` on every image band, as an absolute check.

### `parallel::mclapply()` over a remote raster aborts every fork on macOS, and the wrapper exits 0
GDAL's curl handles do not survive a fork.

### terra: `align()` defaults to `snap = "near"`, so the aligned window need not contain the input
`terra::align(e, r)` snaps each edge of `e` to the **nearest** cell boundary of `r`, which moves an edge *inward* as readily as outward.

### GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master
Two independent reasons a parallel raster job uses far more memory than its data, both measured on a 64 GB machine (fly#58).

### `terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0
Reaching for it to answer "how far is each data cell from the nearest nodata" gives the opposite.

### `summarise()` on a grouped `sf` returns an `sf`, and the geometry rides into your CSV
`dplyr::summarise()` dispatches to `summarise.sf` on an `sf` object.

### A raster's drawn footprint is its valid data, not its extent
Before comparing a rendered shape against a raster, get the raster's valid-data window, not its bbox.

### `sf::gdal_utils()` does not raise when GDAL cannot open the source
Test the result for `character(0)` or `NA` before parsing it.

### A shift measured on one grid is wrong when applied on another
Apply a displacement in the CRS it was measured in: transform the point there, add the shift, transform back.

### Writing KML: `<color>` is `aabbggrr`, and a remote icon href renders nothing offline
Do the hex swap in **one** helper and omit `<Icon><href>` entirely.

### `rio cogeo validate` exits 0 when the file is NOT a valid COG
It reports the verdict in text and returns success either way, so the exit status carries no information at all:

### `terra::rast()` on a SpatRaster returns an empty template, not a copy
Pass a SpatRaster through as is (`if (inherits(x, "SpatRaster")) x else terra::rast(x)`): `rast(x)` on one returns a template with the same geometry and **no values**.

### terra integer rasters: `rasterize(filename =)` writes the background as 0, and `project()` keeps NoData as data
Rasterise in memory and then `writeRaster(datatype = …)`, and cast an integer raster to float (`x * 1`) before `terra::project()`.

### GDAL's `average` warp across a rotated CRS weights the wrong pixels; average in the target CRS instead
To move class fractions or means from a fine grid onto a coarser grid in another CRS, resample nearest onto a grid aligned with the target and `fact` times finer, then `terra::aggregate(fact, mean)`.

### `terra::densify()` on lon/lat follows great circles, so a raster extent's parallel edges bow poleward
Pass `flat = TRUE` (with the interval in degrees) when densifying a lon/lat extent before projecting it.

### Planetary Computer STAC: a floodplain-scale read hits three limits a reach never does
Query a large AOI by its convex hull, re-sign items before each tile, and give `datetime` explicit times (`…T00:00:00Z/…T23:59:59Z`).

### gdalcubes records only a failed image OPEN; check `chunk_status`, and know what it misses
Read the `chunk_status` variable of every `write_ncdf()` output with ncdf4 and abort on any value but 0 or the int fill, and on the warning `could not be added to output` once the call returns.

### `gdalcubes::cube_view()` reads an aggregation or resampling it does not know as a default, with no error
Validate `aggregation` and `resampling` against sets measured by round-tripping each value through `cube_view()`, not against `?cube_view`.

### terra reads a multi-variable gdalcubes NetCDF with its variables in alphabetical order
Select layers by name after `terra::rast()` of a `gdalcubes::write_ncdf()` output, never by position.

### terra's COG writer emits a `.aux.json` sidecar when the raster carries a time
Strip `time` (and `units`, `varnames`, `longnames`, `metags`, `scoff`) before `writeRaster(filetype = "COG")`, or have the publisher move `<file>.aux.json` with the raster.

### `sf::st_read()` promotes a mixed POLYGON/MULTIPOLYGON layer to all-MULTIPOLYGON
Read with `promote_to_multi = FALSE` whenever a layer will be written back.

### `sf::st_make_valid()` rewrites geometry that was already valid
Run it on the invalid rows only (`!st_is_valid(x)`), or keep the original geometry and use the made-valid copy just for the computation.

### `st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings
Drop Z with `sf::st_zm()` before any `st_union()` or `st_combine()` on data that may mix XY and XYZ rings and has been through `st_transform()`.

### terra: `unique()` and `freq()` on a factor return its labels, not its codes
Read a factor raster's codes from a copy with its levels stripped (`levels(y) <- NULL`), never from `terra::unique(x)[, 1]` or `terra::freq(x)$value`.

### A GDAL failure partway through `sf::st_read()` returns the rows read so far, with only a warning
Treat any warning during a read whose completeness matters as a failed read: wrap it in `withCallingHandlers(st_read(...), warning = function(w) stop(...))`, retry, then stop.

### `terra::project()` over a remote strip-organised TIFF issues a range request per strip, so download it first
Check `gdalinfo` for `Block=<width>x1` before reading a remote raster through `/vsicurl/`, and where it is strip-organised download the whole file to a tempfile and read that.

### LidarBC tiles can carry an undeclared nodata of -3.4e38, which a mean takes as data
Clamp a LidarBC DEM or DSM to plausible elevations before any aggregate: `terra::clamp(r, -100, 5000, values = FALSE)`.

### bcdata returns a column whose values are all missing as character, not numeric
Coerce every field you do arithmetic on (`as.numeric(v$PROJ_AGE_1)`) right after `bcdata::collect()`.

### The BC WFS caps an un-paged `GetFeature` at 10,000 features and still answers HTTP 200
Hold any raw WFS read to the server's own count.

### bcdata's error text does not carry a WFS failure's cause, so read it from the response
To tell a throttle from any other bcdata failure, record the status off the request itself (wrap `crul:::crul_fetch`), not from the message.

### sf and terra can link different GDALs, so a probe through one says nothing about the other
Check `sf::sf_extSoftVersion()[["GDAL"]]` and `terra::gdal()` before concluding that "GDAL" cannot read something.

### `arrow::write_parquet()` of a geoarrow table is not GeoParquet
Write GeoParquet with GDAL's Parquet driver (`ogr2ogr -f Parquet`), and check the file's schema metadata carries a `geo` key.

### `atan2(0, 0)` is 0, so two points at one place have a bearing of due north
Treat a zero-length step as having no heading: test the step length before taking its azimuth, and return `NA` rather than a bearing when it is 0.

### gdalwarp writes INTO an existing destination and keeps its grid
Delete the output before re-warping to the same path (`unlink(out)` before `sf::gdal_utils("warp", ...)`, or pass `-overwrite`).

### GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request
Before retrying a `/vsicurl/` read in the same process, set `CPL_VSIL_CURL_NON_CACHED` to the URL's prefix.

### THREDDS NCSS returns one time step unless the request says `temporal=all`
Add `&temporal=all` (or an explicit `time_start`/`time_end`) to every NetCDF Subset Service grid request.

### BC's water rights licence view repeats a row per licensee, so deduplicate before summing quantities
Keep one row per licence, purpose, point of diversion, `QUANTITY_FLAG` and units before summing `QUANTITY` from `WHSE_WATER_MANAGEMENT.WLS_WATER_RIGHTS_LICENCES_SV`.

### QGIS cannot draw Esri Wayback, and a Wayback release date is not a capture date
Fetch Wayback imagery with GDAL or curl into a local raster, choosing the release by its **capture** date (from the release's `metadataLayerUrl`), never by its release date.

### A VRT composites over a source's mask band, so overlapping chips must be clipped with nodata
Clip overlapping rasters bound for one VRT with a nodata value, not a mask band.

### Test HTTP range support by a 206, not by `Accept-Ranges`
Trust a `Range` GET's `206`, not a HEAD's `Accept-Ranges`, and refuse a `200` (the whole object).

### A label slice that ends exactly on a grid edge drops that edge when the stored coordinates drift
Pad a label slice by half a cell (`sel(latitude=slice(60.05, 47.95))`, not `slice(60, 48)`) and assert the cell count of the result before fetching anything.

### `terra::cells(r, lines, touches = FALSE)` gives each line's own cells, so a shared cell can belong to both
Take per-feature cell membership from `terra::cells(r, terra::vect(x), touches = FALSE)`, which returns `ID` and `cell` for exactly the cells `rasterize(touches = FALSE)` burns.

### A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence
Do not use the `DOWNSTREAM_ROUTE_MEASURE = 0` point of a tributary's main stem as its mouth on the ground.

### `terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions
Pass `terra::project()` a template grid, and between east/north NAD83 CRSs a pinned `pipeline`, when a reprojection must reproduce.

### pystac `Collection.add_item()` rewrites the item's self href and fetches the root over the network
Re-set the item's self href after `add_item()`, and call `collection.set_root(collection)` once its self href is set.

### `pdist::pdist()` loses centimetres at projected coordinates
Subtract a local origin before `pdist::pdist()`: at BC Albers magnitudes it returns 0 for points up to 7 cm apart.

### FWA `upstream_route_measure` misses the next segment's start
Take a segment's top from the next segment's `downstream_route_measure`, and compare measures from different sources within 1 mm.

### FWA main flow is not edge type 1000 alone
Select main flow with `edge_type IN (1000, 1050, 1200, 1250, 1450)`, and test what the layer is for rather than that it is non-empty.

### FWA lookup area follows watershed codes, so side channels get the river's
Never take a side channel's area (edge type 1100, 1150, 1300 or 1350) from `fwa_streams_watersheds_lut`, and check a mouth segment's polygon has its own `wscode_ltree`.

### A relation between FWA watershed codes is not a place
A placement derived from watershed codes needs an independent check before it is trusted: codes say which watersheds are related, not which polygon a segment touches.

### terra: `focal(na.rm = TRUE)` drops NA cells from the vote, so where you fill NA around a filter changes its output
Fill NA with the value you mean (`ifel(is.na(x), 0L, x)`) **before** a `focal()` majority or min/max filter, not after it, whenever those cells should count.

### `terra::plot()` and `plotRGB()` draw at most 500,000 cells, so a large raster's thin features break up
Pass `maxcell = terra::ncell(r)`, or draw with `rasterImage()` at one cell per device pixel, whenever a figure's point is a thin feature.

### lidR's `rasterize_terrain()` masks every cell beyond the points' hull by default, whatever `extrapolate` says
Pass `shape = "bbox"` (or a polygon) to `rasterize_terrain()` when the DTM must cover the whole window.

### A plain difference of two DEMs can hide a half-cell shift between them
Before calling two DEMs the same surface, regress their difference on the reference's gradient, or difference them at each half-cell shift.

### A nodata value written to PNG comes back from magick as alpha
Read a PNG that terra or GDAL wrote with `magick::image_convert(magick::image_read(f), matte = FALSE)`: their nodata becomes a tRNS chunk, which magick reads as alpha.

### An ogr2ogr load's column order depends on whether it was the database's first
Set a loaded table's column order yourself when anything hashes its rows: the first load into a database puts the geometry last, every later one second.

### Headless Chrome's `--screenshot` captures a MapLibre map before it draws
Capture a mapgl or MapLibre page after a real wait (`chromote`, `Sys.sleep(15)`), never with Chrome's `--screenshot --virtual-time-budget`.

### tippecanoe stamps its command line into the file and tiles past an input it cannot open
Run tippecanoe in its own directory with relative names, set `-n` and `-N`, and check each input exists before the call.

# Code Check Conventions
Structured checklist for reviewing diffs before commit.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

## Mechanisms
Fourteen shapes that keep producing bugs.

### A guard that fails toward pass
A check decides whether to do something consequential — cut a tag, run a migration, report a sweep clean.

### A fixture that cannot reach the failure mode
Hand-picked fixtures test the cases you thought of.

### A proxy is not the property
A condition that stands in for the thing you actually want.

### Verification that reads its own output
A check whose reference was produced by the thing it checks cannot disagree with it.

### A guard's scope, escape hatches, and remedies
Every guard grows the things that silently disable it.

### A fix lands in one of two callers that share a harness
Two entry points over one library, two workflows over one action, two scripts sourcing one shell lib.

### Restore the bug and prove the guard fires
A test that stays green against the code it was written to reject is decoration, and reading it will not tell you.

### A shared working tree, and what generators leave in it
A working tree has one checked-out branch.

### A wrapper's exit is not the work
A wrapper reports its own exit.

### Zero-length, empty, and unset are three different things
`paste0(character(0), "x")` is `"x"` — one phantom row from an empty frame.

### The probe is broken before the world is
When an ad-hoc probe reports that long-shipped code is broken, the prior belongs on the probe.

### Written data outlives the fix
Changing the writer changes nothing already written.

### Serialization loses meaning silently
Set `na=` and `null=` explicitly on every writer.

### One fact derived twice
A count taken from one artifact and the things counted produced from another, with a guard comparing the two.

## Rules that stand alone
General, and not an instance of a mechanism above.

### Do not edit files a long test run is reading
- `devtools::test()` (and most runners) load each test file **when they reach it**, not at launch.

### Test a persistent change through its per-process override first
Try a persistent setting's per-process override before changing the setting.

### Adopting Existing Config
When importing config into a canonical location (a legacy `~/.bash_profile` into dotfiles, another project's `settings.json` into soul):

### Test the cold/create path of idempotent code, not just the warm no-op
- Idempotent provisioning has a **cold** path that creates and a **warm** path that finds the artifact present and skips.

### Fetch an expiring credential just before its first use, not at job start
Put the step that fetches short-lived credentials immediately before the first step that uses them.

### Do not write to an artifact a human is testing on
- Handing someone a deployed thing to test (a synced project, a staging database, a preview build) and then pushing changes into it makes two writers for one artifact.

### Percent-encode a URL at construction, not at consumption
- A URL built by string-concatenation from filenames inherits whatever those filenames contain.

### A preview flag is only safe if it previews
- `--dry-run`, `DRY=1`, `--plan` conventionally mean "show me what would happen".

### Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1
- The YAML 1.1 core schema resolves `y`, `Y`, `n`, `N`, `yes`, `no`, `on`, `off`, `true`, `false` (and their case variants) to **booleans**.

### Documentation Staleness
- Moving/renaming scripts: update CLAUDE.md, READMEs, usage comments

### An ordered dispatch makes severity ordering load-bearing, and nothing enforces it
A `CASE`, an `if/elif` chain, or any first-match dispatch that reports a *verdict* carries an unwritten invariant: every serious arm precedes every advisory one.

### A link to a repo-hosted artifact must be *tracked*, not merely present
When the published site **is** the repository (Pages serving `docs/`, or a `raw.githubusercontent.com` URL), "does this file exist" is the wrong predicate.

### An assertion that matches an interpolated value cannot see the claim around it
`expect_error(f(x), "some_column")` looks like it pins the guard.

### A pluralisation marker takes the quantity of whatever was substituted last
`cli`'s `{?a/b}` reads the most recent quantity in the string, and **any** substitution resets it, even a length-1 one the marker is not about.

## Security

### Process Visibility
- Secrets passed as command-line args are visible in `ps aux`

### Secrets in Committed Files
- `.tfvars` must be gitignored (contains tokens, passwords)

### Firewall Defaults
- `0.0.0.0/0` for SSH is world-open — document if intentional

### Credentials
- Passwords with special chars (`'`, `"`, `$`, `!`) break naive shell quoting

### Gitleaks pre-commit hook
Configuration patterns and false-positive handling for the `gitleaks` pre-commit hook:

### "Public bucket" ≠ listable: GetObject vs ListBucket
- A bucket policy granting only `s3:GetObject` on `bucket/*` makes exact-key fetches public but NOT listing.

## Spreadsheets and PDFs

### A stored value is not wrong just because the raw number looks wrong
Before reporting that a spreadsheet value is off by a factor, check the cell's **number format**.

### A `"<>"` criterion counts a formula's `""` as filled
Over a column of formulas, write "has a value" as `"?*"`, never `"<>"`: LibreOffice counts a formula returning `""` as non-empty under `"<>"`.

### Verify PDF links from the annotations, not the extracted text
`pdftotext` returns anchor text, not the href.

### Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers
Never strip non-digits to clean a number extracted from PDF text.

### Merge PDFs with `qpdf`, and check the merged file
Merge with `qpdf --empty --pages a.pdf b.pdf -- out.pdf`, not `pdfunite`, and run `qpdf --check` on the result.


# NGE Feature Workflow

For non-trivial issue-driven work, follow this checklist. Each step exists for a reason — skipping leads to rework, broken builds, and avoidable bugs that we've hit repeatedly.

## The Sequence

1. **Start with `/planning-init <N>`** — given an issue number, enters plan mode for codebase exploration, presents a phase breakdown for user approval, then scaffolds branch + PWF baseline with the approved phases. One command replaces the manual issue → explore → plan → branch → scaffold dance.
2. **Write robust tests first** — failing tests that reproduce the issue or document the new behavior. Tests are the contract; they fail until the work makes them pass.
3. **Name with intent** — functions, parameters, internal helpers carry the naming style of the package they live in. Look at existing exports as the guide; consistency over cleverness. For files rather than functions — shell scripts and operational R scripts under `scripts/` or `data-raw/` — the standard is the `noun_verb-detail` pattern in `newgraph.md`, noun first.
4. **Examples that run** — every exported function gets a runnable `@examples` block. Pkgdown renders them; CI executes them. An example that doesn't run is documentation rot.
5. **Code-check before it merges** — `/code-check` on the staged diff before each commit, or `/code-check branch` once over the branch before the PR ("When to Skip" below). Catches what tests miss: edge cases, hard-coded paths, unguarded variables, security issues.
6. **Atomic commits** — each commit bundles code change + checkbox flip in `task_plan.md`. The diff and the progress live in the same commit, a tick or review file with no code riding in the next one; `git log -- planning/` tells the full story.
7. **`/planning-archive` when complete** — moves PWF to `archive/YYYY-MM-issue-N-slug/`, creates a fresh `active/`. Then `/gh-pr-push` opens the PR; `/gh-pr-merge` handles the release bookkeeping.

## Where the checkpoints are not

Step 1's plan approval is the authorization for every step after it. Run steps 2–7
through to the **open PR** without stopping to report between phases — the merge in
step 7 is outside the mandate unless the instruction includes it; put the decisions that
genuinely change what gets built at the plan gate, batched, with a recommendation
first; report once when the PR is open. The rule, its boundary (before a plan
exists, a question wants an answer) and its exceptions are `agent-operations.md` §4.

## Re-read origin before you open the PR, not just before you cut the branch

Verifying local is current with origin (`code-check-shell.md`, "Before you *cut* a
branch") protects the branch point. It
says nothing about the build window, which is where a parallel session lands, and both
sessions' pre-flight checks pass.

*4 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

Before opening a PR, and again before merging:

```bash
git fetch -q origin
git log --oneline HEAD..origin/main          # what landed while you worked
git diff origin/main -- DESCRIPTION NEWS.md  # a NEWS bullet you did not write
```

**A release you did not make is the tell**, and usually the only one — the tree is
clean, the branch is healthy, and nothing in git hints that someone solved your problem
an hour ago.

On a collision, do not resolve conflicts file by file. The merge conflict hides the
useful question, which is *which body of work survives*. Ask, then re-land the delta on
top of what shipped; two independent attempts at one problem are usually complementary
rather than redundant, and a mechanical resolution keeps whichever half git preferred.

When main only moved under you, with other work and no duplicate, bring it in with
`git merge origin/main`, not a rebase: `progress.md` and the archive README cite the
branch's commit SHAs, and a rebase rewrites every one they name (2026-10-12).

## Re-read the issue body before the baseline

Re-fetch it and diff against the copy you planned from. An edit made during plan mode
is invisible to a plan built on the first read: in stac_airphoto_bc#47 the body gained
two requirements that way, caught only by the plan review after three phases had landed.

## An issue number you did not file yet is somebody else's

GitHub allocates one sequence across issues **and** PRs, on creation. So a number
written down before the issue exists — a branch name, a code comment, a config header,
a commit trailer — is a reservation nobody honours, and in an active repo it will
eventually name a real issue about something else entirely.

That is the expensive direction. A number pointing at *nothing* is obvious; a number
pointing at a **stranger's issue** resolves, renders as a link, and reads as provenance.
Nothing downstream checks that the issue it names has anything to do with the code
beside it.

*5 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

- **Cite an issue only after it exists.** If the work has no issue and does not warrant
  one, write no number: a comment that explains itself is better than a wrong pointer.
- **Before merging, resolve every issue number the branch introduces** and check the
  title is about this work — one call, and it is the only thing that separates a good
  citation from a plausible one:

  ```bash
  git diff --stat origin/main...HEAD >/dev/null   # three-dot: the branch's own changes
  git diff origin/main...HEAD | grep -oE '(^\+.*)(rtj|rfp|gq|soul|link)#[0-9]+' \
    | grep -oE '[a-z_]+#[0-9]+' | sort -u
  # then, per hit:
  gh issue view <N> --repo NewGraphEnvironment/<repo> --json title -q .title
  ```

- **Name the branch for the work when there is no issue** (`<client>-<area>-<year>`), and
  rename it once one exists — `git branch -m` before the first push costs nothing.

Sibling of the section above: both are parallel sessions moving underneath work that
looked settled when it started.

## The version lives in one place

Do not restate the current version in `README.md` or `CLAUDE.md` prose. A version
string typed into prose drifts from the moment it is written — the release step
maintains `DESCRIPTION` and `NEWS.md`, and one report repo's
`CLAUDE.md` was found eight minor versions behind, its `README.md` one behind, with both
canonical files correct. Link to `NEWS.md` instead. Where a claim genuinely must stay in
prose, `/gh-pr-merge` step 7 greps for the previous version string outside the two
canonical files and updates the prose restatements it finds, reporting each.

## When to Skip

The skip covers the **workflow**, never the **review**. Two questions, answered separately:

- **PWF, branch, archive: decided by size.** For one-line fixes, version-bump-only PRs, or
  small documentation edits, the scaffolding is overhead. Use judgment. The threshold is
  roughly: **multi-step issue, multi-file change, or anything that requires scoping** →
  use the workflow.
- **`/code-check`: not decided by size.** Every change to something that runs or is
  loaded as instructions (code, a script, a skill, a convention, config) is reviewed
  before it merges, however short it is. For a lone commit that means before the commit.
  On a PWF branch it means once over the branch's diff (`/code-check branch`), with the
  same three-round floor. Size does not predict whether a review finds something; where
  the change lands does, and a one-line edit to something every repo loads is still a
  one-line edit to something every repo loads.

Three things are exempt, each for a stated reason:

- **Whitespace, and spelling inside a single word.** Changing a word changes what a rule
  says, and one batch's wrong claims each read correctly on their own.
- **Commits a skill writes itself and gates mechanically**: `/gh-pr-merge`'s release
  bookkeeping, CLAUDE.md syncs, `CITATION.cff` refreshes.
- **Unattended skills' capture commits**: `/compact-prep` step 2's, which can carry code,
  and `/claude-memory-audit`'s `CLAUDE.md` and `research/` writes. Not covered, as each
  reaches one repo; a soul `skills/` commit on `main` is the open exception. Convention
  appends get one reviewer instead, held on a finding.

The review is the cheap half. Scaffolding costs a plan, a branch and an archive; a review
costs a few reviewer agents, and its three-round floor stays, because small edits are
exactly where its findings have come from.

*7 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

## Skills That Slot In

- `/planning-init <N>` — start
- `/planning-update` — sync checkboxes mid-session
- `/code-check` — before each commit, or once over the branch (`/code-check branch`)
- `/planning-archive` — when issue closes
- `/gh-pr-push` — open the PR
- `/gh-pr-merge` — merge with release bookkeeping

## Issue bodies get edited, not appended

When work changes what an issue should say, **edit the body**. Don't add a
comment that corrects it, and retitle when the scope moves.

**Why:** an issue is read as a spec by whoever picks it up. A body saying one
thing with a comment three screens down saying the opposite costs the reader the
reconciliation, every time.

**How to apply:** `gh issue view N --json body -q .body` into a file, revise,
`gh issue edit N --body-file`. Name what changed and why when the correction is
load-bearing — the goal is a body that reads correctly top to bottom, not an
erasure of history (a public scrub names neither, below). Comments are for genuine commentary: a merge notice, a
cross-repo pointer, a question. Applies to PR bodies too. Commit messages are
immutable history and are never rewritten this way.

**The failure mode that keeps recurring: research findings feel like
commentary.** They are not — they are the spec. If a finding changes what
someone would *build*, it belongs in the body, with the durable version in
`research/` and the body linking to it. What `research/` holds, how a file is
named and what its header carries is `planning.md`, "`research/` — what is
known, outliving the issue that found it".

**Bodies drift at the moment work finishes, not while it is in flight.** Four
instances in a single day of rfp work, all of the same shape — the code learned
something and the issue did not:

| drift | what a reader saw |
|---|---|
| premise disproved by measurement | an issue arguing for a fix that was no longer needed |
| a conclusion asserted in the body but never landed in code | body and tree contradicting each other |
| the shape of the work moved during exploration | a spec describing a design nobody built |
| a decision made and shipped, body still listing options A–D | "decision needed" on a decision a year old |

Vigilance does not catch this, because the drift happens exactly when attention
moves to the merge. `/gh-pr-merge` reconciles at that moment — see its step 3b.

## Work owed between two open issues stays in both bodies

A task whichever PR merges second must do stays in both issue bodies until it is done, and
the merge that does it ticks both copies. Never write "moved to #M": a move bets on a merge
order nobody has decided. `/gh-pr-merge` 3b re-reads the other issue before writing a pointer to it.

*4 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

## Public-repo text describes the package, and points nowhere private

In a public repo, issues, PRs, comments, commit messages, NEWS and roxygen describe
behaviour **in terms of the package's own inputs and conditions**. Our machines, tunnels,
ports, local env files and private repos stay out, with the two exceptions below. Check
where the text lands before you draft it, naming the destination: with no argument, `gh`
reports the repo the session stands in, which reads private when you file from a private
repo into a public one. A `pre-public` repo (`.claude/visibility`) is held to it from its
first commit.

```bash
gh repo view <owner>/<repo> --json nameWithOwner,visibility --jq '"\(.nameWithOwner): \(.visibility)"'
```

**Why:** a public package is a tool for anyone who installs it. "On our dev box the
tunnel on port N is down" tells an outside reader nothing about the package, and it
publishes our setup. A link to a private repo 404s for everyone outside the
organisation, and it names internal work as it does so.

**How to apply:**

- **Restate an infrastructure-only repro as its general condition.** "Credentials are
  set and the server is unreachable, so the test errors instead of skipping" is the bug.
  Which host it happened on is not. Propose a general mechanism, such as gating on a
  reachable connection, not a workaround for one setup.
- **Host names, tunnels, ports and local env files** (`~/.Renviron` and its like) stay in
  private repos or machine-local notes. A public repo's `planning/` is committed, so it
  is public too. One exception: where the machine is the subject of a measurement, such
  as a benchmark between hosts or a run log named for the host that produced it, its
  label stays. The setup around it still goes.
- **No links to private repos, and no `owner/private-repo#N`, not even as provenance.**
  Describe the dependency in words ("work on a downstream estimate is in progress"), or
  leave it out.
- **One exception: the R&D tracking cross-reference.** `/gh-pr-push` writes it into PR
  bodies, resolved from the tracking issues' titles. It stays: it is deliberate claim
  tagging, and the only private pointer this rule allows.
- **Say what is built and where it goes, never why work is kept private or when it opens:**
  licence questions about others' data, those reasons and plans to open it stay in private records.
- **Name the work, not a campaign** ("habitat map", not "publish").
- **Write about another project's work as its maintainer would read it:** what we do with it,
  never a review of their licence or choices.
- **A scrub's public trace is neutral:** its commit, PR, issue, NEWS and `planning/` describe
  the change ("tighten descriptions"), never what was removed or why.
- **A scrub covers the surfaces you were editing; re-grep the others before merging.** The
  issue body is drafted at plan time and the code later, so scrubbing the tree and the PR
  body leaves the body untouched. `/gh-pr-merge` step 3b is the moment to grep it, then
  read it for the bare names a grep misses. It also refuses a branch whose diff adds a
  private repo's URL, `name#N` or, for the names on its bare list, the bare name to tracked
  files (`private_refs.sh`).
- **A leaked body is recreated, not edited: GitHub shows its edit history to anyone.** A fresh
  issue with no discussion is deleted (`gh issue delete`, admin) and refiled clean, the private
  side in a private-repo issue. Where the number must stay, edit it, then delete each older
  revision in the web UI (the "edited" menu); the API cannot. GraphQL `userContentEdits` lists
  the revisions. A leaked title stays in its `RenamedTitleEvent`, so only deleting the issue
  removes it. A private repo flipping public meets this for every body at once, before the flip.
- **A public repo's `CLAUDE.md` is contributor text, and it is still public.** Package-level
  setup, such as which env vars the connection helper reads and how live tests skip, stays.
  Our host topology does not: which machine runs what, cross-host ssh recipes, tunnel ports.
  Write those as a generic example, or keep them in machine-local memory. The
  conventions synced below the marker are generated, so fix a private reference in them
  at their source, never in place; soul's `check_public_render.sh` fails on one there.

This is the public-repo half of the rule that keeps project and client identifiers out of
public text. Both apply wherever the destination is public, whichever repo the session is
running in.

*29 lines of evidence for this rule are in `conventions/feature-workflow.md`.*


# LLM Behavioral Guidelines

<!-- Source: https://github.com/forrestchang/andrej-karpathy-skills/main/CLAUDE.md -->
<!-- Last synced: 2026-02-06 -->
<!-- These principles are hardcoded locally. We do not curl at deploy time. -->
<!-- Periodically check the source for meaningful updates. -->
<!-- Only the upstream guidelines live here. NGE's own operating rules, once sections 5-8 of this file, are in agent-operations.md. -->

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.


# pkgdown Publishing

What a pkgdown deploy puts on the public internet, and the two ways that has
already gone wrong.

## A pkgdown site publishes every root-level markdown file

`pkgdown:::package_mds()` renders **every** `.md` in the package root except a
hardcoded allowlist — `README`, `LICENSE`, `NEWS`, and two GitHub templates.
There is **no config option to exclude a file**.

So `CLAUDE.md` gets published. So would `INTERNAL.md`, `NOTES.md`, or a PWF
`task_plan.md` left at the root.

**Repo visibility does not protect you.** GitHub Pages serves publicly
regardless of whether the repo is private, and there is no private Pages mode
below Enterprise Cloud. A private repo with a pkgdown deploy has public docs.

Measured 2026-08-23: `CLAUDE.html` was live on six NGE sites. On `rfp` and `gq` —
both private repos, so their `CLAUDE.md` legitimately carried the internal-only
conventions — that put the SR&ED section on the public web: claim structure,
field code, fiscal year, and the consultant by name.

The visibility filter was working correctly the whole time. It rests on an
assumption pkgdown breaks: that a private repo's `CLAUDE.md` stays private.

Pages from a private repo's **branch root** goes further and publishes the repository itself.
With `main` `/` as the source and legacy Jekyll building it, the repository's files are served,
`CLAUDE.md`, `planning/`, `research/` and `comms/` among them. Serve a site from `/docs` or `gh-pages`, and
check a private repo's Pages source with `gh api repos/<owner>/<repo>/pages --jq .source`:
`gh-pages` at `/` is the built site, the default branch at `/` is the repository.

*4 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*

### Remove it before the build, not after

There are three copies, not one:

| file | what it is |
|---|---|
| `CLAUDE.html` | the rendered page |
| `CLAUDE.md` | a **verbatim copy of the source**, served as-is |
| `search.json` | the full-text index, containing the text |

Deleting `docs/CLAUDE.html` after the build leaves the other two. It looks like a
fix and achieves nothing. Remove the file from the CI checkout **before**
`build_site()` runs:

```yaml
- name: Keep internal notes out of the published site
  run: rm -f CLAUDE.md
```

### Gate on a declared allowlist

Each repo states which extra root pages it *intends* to publish. Anything else
fails the build, so a new root markdown file cannot leak silently:

```yaml
- name: Fail if an unexpected page reached the site
  run: |
    allowed="404 authors index LICENSE LICENSE-text"   # + declared extras
    ...
```

Add to `allowed` only after deciding the page should be public. `link` publishes
`NOTICE` and `RUNBOOK` deliberately — it is a public repo and both are genuine
documentation. That is the decision the allowlist is meant to record.

Test the gate against **both** known answers before shipping it: it must exit
non-zero on a site that does contain the file, and zero on one that does not. A
guard that only ever returns one value is indistinguishable from a broken one.

## Deploy with `clean: true`

`JamesIves/github-pages-deploy-action` defaults matter here. With
`clean: false`, the action **never deletes** — every file ever deployed stays on
`gh-pages` forever, whether or not the source still produces it.

Two consequences, both observed:

- Removing a file from the repo does **not** unpublish it. Measured on `gq`:
  `task_plan.html`, `progress.html` and `findings.html` were still returning 200
  long after the PWF documents had been moved out of the root.
- A leak cannot be fixed by fixing the build. The stale copies need a separate
  explicit purge, which is a step people forget.

`clean: true` makes the deployed site equal to what the build produced, so
removing a file from source removes it from the web on the next deploy. That is
the property you want, and it makes the site auditable.

### Check before flipping it

`clean: true` deletes anything on `gh-pages` not present in `docs/`. Confirm
none of these exist first:

- **`CNAME`** — a custom domain file would be deleted and the domain would break.
  (NGE repos have none; the domain comes from the org site repo, and project
  sites inherit it as subpaths.)
- **`dev/`** — versioned docs from `development: mode: devel`, if the deploying
  build is not the dev one.
- **hand-added assets** not produced by the build. Favicons and web manifests
  under `pkgdown/favicon/` *are* produced by the build and are safe.

Use `clean-exclude` for anything that must survive.

```bash
gh api "repos/OWNER/REPO/contents?ref=gh-pages" --jq '.[] | "\(.type) \(.name)"'
```

## A local render writes `pkgdown/favicon/` into the source tree

In a repo with a logo and no committed `pkgdown/favicon/`, a local `build_home()` or
`build_site()` builds favicons into the source tree, whatever `destination` says. Commit them
once (`pkgdown::build_favicons()`), or delete the directory before any `git add`.

*3 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*

## Removing something already published

1. **Stop generating it** — the pre-build removal above.
2. **Remove the deployed copy** — automatic once `clean: true` is in; otherwise
   an explicit purge.
3. **De-index** — a Search Console removal request per property, *after* the URL
   404s.

Do **not** add a `robots.txt` block first. Blocking crawl prevents crawlers from
seeing the 404, which keeps stale search entries alive longer than doing
nothing.

`gh-pages` history is not a problem the way normal git history is: on a private
repo the branch is not publicly browsable, and only the currently-served content
is public. Deleting the file genuinely ends the exposure — no history rewriting.

## pkgdown drops a footnote's body and keeps its marker

A pandoc footnote — `text[^k]` with a `[^k]: …` block — renders in an article as a
**superscript marker with no footnote section under it**. The marker is emitted
(`class="footnote-ref"`), the content is not, and nothing warns.

So the failure is silent and lands on exactly the material a footnote is for: the caveat, the
definition, the reconciliation. Measured 2026-09-06 in drift#66, where a footnote carrying the
reconciliation of two circulating hectare totals — the sentence that stops a reader treating them
as a disagreement — was absent from the published page while `rmarkdown::render()` of the same
source showed it fine.

- **Do not write footnotes in a pkgdown article.** Promote the content to a block quote, a
  parenthetical, or its own short paragraph. If it is worth a footnote it is usually worth being
  visible.
- **Check the rendered HTML, not the source.** The tell is a marker with nothing to jump to:

  ```bash
  grep -c 'footnote-ref' docs/articles/<name>.html     # markers emitted
  grep -c 'class="footnotes' docs/articles/<name>.html # section emitted — expect these to agree
  ```

Same family as the cross-reference gotcha already noted for vignettes (`\@ref(fig:…)` compiling
to a literal): bookdown output formats do not carry all of bookdown's machinery through pkgdown,
and each missing piece fails quietly in its own way. Verify anything structural — footnotes,
cross-references — against the built page the first time you use it. Numbered captions
are not on the site at all: `r-packages.md`, Vignettes, says why and what `as_is` costs.

## Tables in an article: a footnote goes through kableExtra on an HTML kable

Write a table that needs a note as `knitr::kable(x, format = "html", caption = ) |>
kableExtra::kable_styling(full_width = FALSE) |> kableExtra::footnote(general = , general_title = "")`,
with `kableExtra` in `Suggests`. A pandoc footnote is dropped (above), and a note long enough to
need one does not belong in the caption. Both pieces matter: `footnote()` on a bare `kable()`
numbers the caption twice ("Table 2: Table 3:") and writes `NA` into the table's `style`
attribute, and adding `kable_styling()` without `format = "html"` still doubles the caption.

*3 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*


# Planning Conventions

How Claude manages structured planning for complex tasks using planning-with-files (PWF).

## When to Plan

Use PWF when a task has multiple phases, requires research, or involves more than ~5 tool calls. Triggers:
- User says "let's plan this", "plan mode", "use planning", or invokes `/planning-init`
- Complex issue work begins (multi-step, uncertain approach)
- Claude judges the task warrants structured tracking

Skip planning for single-file edits, quick fixes, or tasks with obvious next steps.

## The Workflow

1. **Explore first** — Enter plan mode (read-only). Read code, trace paths, understand the problem before proposing anything. When the work codifies a pattern that already exists in multiple places (reference implementations across repos), read **every** reference in full, not just the canonical one — variation across references surfaces patches before v0.1 instead of as churn later. Don't substitute Explore-agent summaries for direct reads; agents sometimes report existing files as absent.
2. **Plan to files** — Write the plan into 3 files in `planning/active/`:
   - `task_plan.md` — Phases with checkbox tasks
   - `findings.md` — Research, discoveries, technical analysis
   - `progress.md` — One entry per phase, with commit refs
3. **Plan-review with the Plan agent — concurrently, not as a gate** — Once `task_plan.md` is scaffolded, spawn the Plan subagent (`Agent({subagent_type: "Plan", prompt: "..."}`) and ask it to critically review the task_plan against the issue body + actual codebase. Categorize findings as Blocker / Gap / Ordering / Assumption / Scope / Acceptance. The agent reads files fresh — it catches what you miss when you've been thinking about the design too long.

   **Do not wait for it.** Spawn, then start the lowest-risk phase. Background agents have repeatedly returned late — in one case after the entire issue had shipped — so treating the review as a precondition stalls the work for as long as the agent takes (see `agent-operations.md` §2). Fold findings in whenever they land: pre-baseline they edit the plan; mid-implementation they become follow-up commits — unless the finding is a stored-data fork of the kind `agent-operations.md` §4 reserves for the user. If you genuinely cannot proceed without the result, wait for its report before the step that needs it.

   **On a plain park the review runs at the resume, beside Phase 1.** Keep it a review of the plan: read it against the issue, its comments and the code it names. One cheap probe (a grep, a listing) may settle a design fork; anything more becomes a checkbox in the phase that measures it.

   Verify before acting, in both directions. Findings have been confidently wrong (a "BLOCKER" disproved by a 30-second probe) and confidently right about things nobody suspected. Reproduce the claim first.

   **"Both directions" includes the reviewer's conclusions, not just its findings.**
   A review is wrong in the *alarming* direction loudly — a BLOCKER you probe and
   disprove costs one round-trip. It is wrong in the *reassuring* direction
   silently, because nothing prompts you to check a sentence telling you that you
   are finished. Treat *"this is now terminal / complete /
   definitional"* as a claim with an author, exactly like an issue asserting a
   question can only be answered by testing.

   **Spawn review agents UNNAMED.** A named spawn becomes a *teammate* that goes **idle** rather than completing, so its report never arrives on its own; pass `name` only for a collaborator you will keep messaging, and shut it down when done.

   **Get the findings into a file — but check who is doing the writing.** Message delivery can fail silently, by idle pings with no content or by routing to another session. From this side an idle ping is indistinguishable from an agent that had nothing to say, so the loss is invisible. A file (`planning/active/review-<N>.md`) survives routing, survives the agent exiting, and is greppable later. One path per **spawn**: a replacement gets its own, because the original may still deliver into the one it was given, and a missing file reads as a lost review only after the completion notification or the deadline in `agent-operations.md` §2, "Don't trust status".

   **The `Plan` and `Explore` agent types have no Write tool, so they cannot write that file.** Asked to, they return the review as reply text instead. So:

   - **Read-only agent** (`Plan`, `Explore`): ask for the findings **in the reply**, then write them to `planning/active/review-<N>.md` yourself. The file is still the deliverable; you are just the one creating it.
   - **Agent type that can write**: put the file-path instruction in the first prompt, not as a follow-up.

   **A reviewer asked to prove a guard fires will patch your working tree, and that races
   your own test runs.** "Restore the defect and watch it go red" is the right instruction
   (`code-check.md`), and a subagent given it edits the same files the parent is testing.
   From the parent's side the result is a test run that reports failures belonging to
   nobody's code — the reviewer's planted defect, caught mid-flight. Tell reviewers to work
   in a copy (`git worktree add --detach <tmp> <ref>` or `git clone`, never `cp -r` of a
   checkout whose `.git` is a file) and say so in the prompt; they honour it
   when asked. Then snapshot the files you care about and `cmp` them before **and after**
   every run whose result you intend to act on, so "the tree was intact for this
   measurement" is a fact rather than an assumption. Same hazard as a mid-flight edit in
   `agent-operations.md` §1, arriving from an agent instead of from you.

   **A copy protects the files, not where a script writes or the CPU.** A copied script
   still writes where its paths point (an absolute path from anywhere; a relative one or
   `here::here()` when it runs from the repo), so name each output variable to redirect and have the reviewer confirm the
   substitution matched before it runs. And time nothing while a reviewer is probing: start
   a benchmark after its completion notification, or tell it to read and not run code.

   **Review the fixes, not just the code.** The second pass is where the value concentrates, because a fix written under a wrong assumption reproduces the same defect. **Convergence is the signal to stop, not a fixed number of rounds.**

   Convergence is measured, not felt — a quiet round and an exhausted reviewer look
   identical, and a reviewer saying you have converged is a claim. End on a **mechanical
   enumeration of the candidate set showing nothing sits above its source of truth**
   (`code-check.md`, "A guard's scope, escape hatches, and remedies"), a mutation table for
   the guards a fix introduced. `/code-check` treats three rounds as the floor and keeps
   going while a round finds a defect inside the previous fix. In prose, where each round
   rewords the last fix, cut back to the verified claims and end on a claim-by-evidence list.

   Ask for the **mechanism**, not more instances, such as an invariant enforced by two lists happening to agree.

   The thing reviewers catch that self-probing does not is **interop**. Ask the consumer.

*43 lines of evidence for this rule are in `conventions/planning.md`.*

4. **Lock naming before the baseline** — If naming feedback surfaces during planning (legacy filename, inconsistency with an existing file family), fold the rename into the convention + task_plan BEFORE the baseline commit, not as a follow-up. Pre-baseline it's free; retrofitting after implementation cascades.
5. **Commit the plan** — After Plan-agent review + fixes. This is the baseline.
6. **Work in atomic commits** — Each commit bundles code changes WITH their checkbox flips; bookkeeping rides with a neighbour (Atomic Commits, below).
7. **Code check before commit** — Run `/code-check` on staged diffs before committing, or once over the branch with `/code-check branch` before the PR (`feature-workflow.md`, "When to Skip"). Per commit, don't mark a task done until its diff passes review. In branch mode each commit still carries its own checkbox flip (Atomic Commits, below), the Validation box for `/code-check` is the one that waits for the branch review, and its fixes land as follow-up commits.
8. **Archive when complete** — Move `planning/active/` to `planning/archive/` via `/planning-archive`. Write a README.md in the archive directory with a one-paragraph outcome summary and closing commit/PR ref — future sessions scan these to catch up fast. Where the work produced measurements, that README is also the evidence record; see below.

## The archive README is the measurement record

Debugging and benchmarking sessions are systematic investigation: a stated unknown, an
experiment, a number, a conclusion, and usually two or three informative dead ends. That
is SRED evidence, and it scatters — into PR bodies, issue comments, and log files whose
names encode a timestamp and nothing else. In six months the chain *we did not know X,
we measured Y, therefore Z* survives only in a chat transcript.

**The archive README is where that chain lives.** Not a separate run record: the PWF
triple already holds every part of it — the question in `task_plan.md`'s frame, the
method in `progress.md`, the numbers in `findings.md`, the dead ends in its "Errors
Encountered" table. A second document would restate all of it and be half-populated.
The README is the index over them.

So an archive README for work that produced measurements carries two more sections:

```markdown
## Measurement

<host-a> 0.0391 vs <host-b> 0.0872 min/1k segments — hosts are 2.23x apart.
Moved the provincial estimate 5.0 h -> 4.3 h and changed how work packs across machines.

## Evidence

`data-raw/logs/study_area_run/20260831_19*` — four spins, one defect each.
```

Three rules on those sections:

- **Numbers carry units, and say what changed because of them.** A measurement nobody
  acted on is still worth recording if it turned an assumption into a number — say that
  too. "Confirmed the expected" is a real outcome.
- **Cite a prefix or glob, never a file list.** A list rots the moment a run is re-run;
  a prefix survives. This is why campaign subdirectories exist (`newgraph.md`, "Which
  logs to commit").
- **Keep the wrong turns.** A diagnosis made, retracted on a bad inference, then
  confirmed by measurement *is* the evidence of systematic investigation. Sanitising it
  into a tidy conclusion destroys exactly what makes the record worth keeping.

**The case this does not cover.** Measurement that predates an issue has no PWF to
attach to — `/planning-init` takes an issue number, and exploratory runs often *produce*
the issues rather than follow them. That measurement belongs in the issue or PR it
spawned, with the log directory's own README as the index. Do not build a third system
to close this gap. The *finding* it settles goes where every settled finding goes —
`research/`, next section — which is not a third record of the run but the one place its
verdict is kept current.

## `research/` — what is known, outliving the issue that found it

Three homes, one job each: **the PWF archive is the story, committed logs are the
measurements, `research/` is the durable verdict**.
A research file holds what is now *known*: a
settled method, a measured fact about an external system, a search that established an
absence — so that someone picking the work up months later does not re-derive it.
`planning/archive/<issue>/` holds what was *done*, in order, for one issue, and is rarely
opened by anyone who never saw that issue. The research file is the one they will look for.

What does **not** go there: a work log; a run record (Run / Hardware / Software /
Configuration blocks — that is the archive README's `Measurement` and `Evidence`, above);
the raw numbers (committed logs). A living document revised as knowledge moves is the shape
that moves the state of knowledge; a dated run record duplicates the archive.

*8 lines of evidence for this rule are in `conventions/planning.md`.*

### One topic file, revised in place — git is the version record

`research/<topic>.md`, noun-first, **no date in the filename**. A finding revises the statement
it changes and deletes what it supersedes ("until #N, X" only where a reader needs it), adding
no dated sibling and no section per issue. soul's `research_check.sh` flags a file grown into a log
or gone stale; `/backlog-sweep` proposes the fix.
`git log --follow research/<topic>.md` is the dated history, the archive README it cites
is the *why*, and the logs are the numbers — everything an R&D claim needs, with no second
copy of any of it.

Existing dated files — `20260711_…`, `…_2026_05_25.md` — are **not renamed**. They are
cited by path from `CLAUDE.md` files and from other conventions (`bookdown.md`,
`agent-operations.md` §3), and a rename breaks the citation the way it breaks log evidence
(`newgraph.md`, "Which logs to commit"). Convergence is forward-only, and the README says
when.

### The header is the provenance, in prose

No research file in any repo carries YAML frontmatter and nothing consumes it, so
provenance is one line under the H1. floodplains' is the shape to adapt — it already carries
the date and the issues, and names its log prefix in the body:

```markdown
**Date opened:** 2026-07-11 · **Issue:** #8 · **drift:** 0.6.0 (`dft_stac_fetch(tile_size=)`,
drift#36) · **Status:** OPEN — design set, runs pending.
```

Three things the line must carry — `**Verified:** <date> · **Issues:** … · **Produced by:** …`
is the minimal form:

- **When it was last true.** The file's date, and a section-level date wherever one
  section is re-verified alone. A research file whose numbers cannot be re-derived ages
  into folklore, and one that states a scope or a quantity drifts silently when the code
  moves (`agent-operations.md` §3, "Documents
  that share an ancestor corroborate nothing"). When code changes a behaviour a research
  file describes, grep `research/` for the sentence; a rebuild or a data-release bump needs the same grep, for the old values. One header date over a whole file overstates what was re-read: date each section or measurement, and a claim about a live source carries its read date. Merging prose drops the qualifier its heading carried, so test each unqualified sentence's figure against every referent now in scope. Files written before 2026-09-06 gain
  the line when next revised.
- **What produced it.** The script path or log prefix for a measurement; the source list or
  reference-manager collection for a literature review. Never a number without its producer.
- **Which issues it came from and which it spawned.** The issue body links the research
  file (`feature-workflow.md`, "Issue bodies get edited, not appended"); the research file
  names its issues; and an archive README whose `Measurement` was distilled into a research
  file links it. Both ways, every time — one direction leaves the other end unfindable.

### The directory carries a README

An index: one row per file, what it covers — rfp's is the model. Where other repos hold
related work, a "Related work" list of links. Where two naming patterns coexist, the
cutover line in the form `newgraph.md` uses for logs:

```markdown
Naming: `<topic>.md`, revised in place, from 2026-09-06.
Files dated before that carry a `yyyymmdd_` prefix; they are not being renamed.
```

The README is the index. `CLAUDE.md` links the README once and cites an individual file
only where a rule depends on it.

### R packages and public repos

`research/` is top-level and excluded from the tarball: `^research$` in `.Rbuildignore`
(`code-check-r.md`, "`R CMD build` ships every top-level directory not in
`.Rbuildignore`"). Not `inst/notes/` or `inst/research/`, which ship inside the installed
package; the packages carrying those (2026-09-06) migrate by issue, forward-only. In a package, `research/` is also where durable reference notes go, because
`docs/` belongs to pkgdown and `inst/` ships. And a public tool repo's `research/` is
public: report findings from internal work aggregated, never by the names of who it was for.

## Atomic Commits (Critical)

A commit that completes a planned task carries its code and its checkbox flip in `task_plan.md`,
so `git log -- planning/` tells the full story. Bookkeeping rides with a neighbour: a box ticked
with no code goes in the next code commit or the archive, a review round's file in the commit
fixing its findings (after a clean round, the next commit). Only the baseline, the archive,
`/compact-prep`'s session entry and `/planning-update` commit alone. `progress.md` gets one entry
per phase.

## File Formats

### task_plan.md

Phases with checkboxes. This is the core tracking file.

```markdown
# Task: <issue title> (#<N>)

<issue body — Problem section if present, otherwise first paragraph>

## Phase 1: [Name]
- [ ] Task description
- [ ] Another task

## Phase 2: [Name]
- [ ] Task description
```

Mark tasks done as they're completed: `- [x] Task description`

### findings.md

Append-only research log. Discoveries, technical analysis, things learned.

```markdown
# Findings

## [Topic]
[What was found, with source/date]

## Errors Encountered

| Error | Resolution |
|-------|------------|
```

### progress.md

One entry per phase, with commit references.

```markdown
# Progress

## Phase N, YYYY-MM-DD
- Completed: [items]
- Commits: [refs]
- Next: [items]
```

<!-- The Reboot Test and the error ledger below are adapted from -->
<!-- OthmanAdi/planning-with-files (MIT). Soul does not install or invoke that -->
<!-- plugin — the useful parts are carried here as text. Adapted 2026-08-26. -->
<!-- Same precedent as the attribution header in karpathy.md. -->

## The Reboot Test

The planning files exist so the work survives an interruption. Whether they
actually do is checkable: at any point mid-task, these five questions must be
answerable from the files alone, without the conversation.

| Question | Answer source |
|----------|---------------|
| Where am I? | Current phase in `task_plan.md` |
| Where am I going? | Remaining phases in `task_plan.md` |
| What's the goal? | The `# Task: <title> (#N)` frame and problem statement at the top of `task_plan.md` |
| What have I learned? | `findings.md` |
| What have I done? | `progress.md` |

If an answer lives only in the session, **write it down and commit it**. Written
is not sufficient: an uncommitted `findings.md` does not move between machines,
and a repo whose `planning/` is gitignored accepts `git add planning/` with exit
0 while tracking nothing — see Directory Structure below.

This is the operational check for the rule that every interruption should be a
resume point: a session death, sleep, or machine swap should cost a re-run at
most, never lost context. That rule states the goal; this tests it.

Run it before any long wait, before compaction, and before switching machines —
the moments that take a session without warning. `/compact-prep` and
`/planning-update` are where it gets run; this section is what it asks.

## Directory Structure

```
planning/
  active/          <- Current work (3 PWF files)
  archive/         <- Completed issues
    YYYY-MM-issue-N-slug/
```

If `planning/` doesn't exist in the repo, run `/planning-init` first.

**`planning/active/` must be tracked, not gitignored.** The atomic-commit rule
above requires each commit to carry its own checkbox flip in `task_plan.md`; an
ignored `active/` drops it silently, so `git log -- planning/` shows archives
appearing fully-formed with no history behind them. In-flight PWF also stops
surviving a move between machines.

The failure is quiet in both directions. `git add planning/` reports nothing and
exits 0 on an ignored path, and files tracked *before* the rule existed keep
being tracked — including through a `git mv` into the ignored directory. So a
repo can look like it is working right up until the first genuinely new PWF file,
which simply never appears in a commit.

Check rather than assume:

```bash
git check-ignore -v planning/active/task_plan.md   # expect no output
```

*3 lines of evidence for this rule are in `conventions/planning.md`.*

## When Something Keeps Failing

Before a second attempt, name the failure class. A **deterministic** failure
returns the same result to the same inputs, so re-running unchanged only spends a
turn — change the inputs or change the approach. A **transient** failure
(network, a provider read, a rate limit, a resource still settling) is the case
where a re-run *is* the attempt: `code-check-infra.md` prescribes exactly that for a
tofu plan that falsely reports a resource deleted. The rule is not "never retry";
it is never retry unchanged while expecting a different answer.

Escalate rather than iterate once the approach itself is in question. Report what
was tried and the exact error, and hand over the commands to run — the user is
assumed to be away, so a question answerable from a phone beats a retry loop they
cannot see. Escalating is not stopping: commit the current state, then move to
the lowest-risk independent part of the plan while the question is outstanding.

Two classes escalate immediately rather than after retries, because further
attempts make them worse:

- **A clamped session.** Once a live credential has been read, later
  system-mutating commands are refused regardless of route — seven consecutive
  refusals across unrelated routes is the documented case (`newgraph.md`,
  "Reading a secret clamps the rest of the session"). Trying more phrasings is
  the failure mode, not the remedy, and `/permissions` does not clear it.
- **Rate limits.** Retrying extends the block (`ci-monitoring.md`).

### Log the errors that cost a retry

An error that took more than one attempt to get past goes in `findings.md`, so
one task does not hit the same wall twice:

```markdown
## Errors Encountered

| Error | Resolution |
|-------|------------|
| `fatal: Unimplemented pathspec magic '_'` | Long-form `:(exclude)path` |
```

That row is also what graduation looks like: it began as one task's blocker and
now lives in `code-check-shell.md` as a general rule about pathspec magic. Most rows
never make that trip and should not — the ledger's job is to stop one task
repeating itself.

When a failure does generalize, it graduates to the convention that owns its
class: the `code-check*.md` family for a bug class in a diff — `code-check.md` for a
mechanism, `-shell`, `-r`, `-python`, `-spatial` or `-infra` for a tool quirk — `ci-monitoring.md` for CI
behaviour, the domain convention otherwise.

## Skills

| Skill | When to use |
|-------|-------------|
| `/planning-init` | First time in a repo — creates directory structure |
| `/planning-update` | Mid-session — sync checkboxes and progress |
| `/planning-archive` | Issue complete — archive and create fresh active/ |

# Provenance
How an output says what made it and what came out, and how a rebuild is judged against it.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/provenance.md`; read it before writing or reviewing code in its area.*

### One receipt per output, in one shape: output, recipe, result, context
Once the receipt writer for its language ships (rule 4), write one `receipt.json` per output, replacing a `manifest.json` or `provenance.json` when the writer is next touched; until then, write the repo's current format and map its names (rule 10).

### Keep what changes on every rebuild out of the output's bytes
Write time, host and run id beside an output, never inside it, and pin what a format would stamp (GeoPackage `last_change`, layer order), so one recipe writes the same bytes: in new outputs, and in a writer when it is next touched.

### A recipe identity and a result identity; the machine is context
Hash code, config, seed and each input's **recipe** identity into one recipe hash (a receipt's `recipe_id`); never fold an input's result into it, and never let the host or toolchain into either identity, nor the host into a record that is published.

### crate holds the contract; each language implements it once against its test vectors
Write receipts through crate's contract (schema, RFC 8785 `recipe_id`, table fingerprint, test vectors): R packages call `crt_receipt_write()`, Python `stacs.receipt`, and any other writer passes the same vectors.

### Compare two records to one of three verdicts, and name the side that differed
Compare a rebuild with its reference copy and report `identical` (same recipe, same result), `equivalent` (same recipe, result within the declared tolerance) or `different` (another recipe, or past the tolerance), naming which of recipe or result differed and where.

### Declare tolerances per output, beside the code that writes it
State each output's tolerance where its writer lives: exact for a table of counts, a rounding for a floating sum, a declared spread or an invariant ("the same pick and region") for a model fitted with random draws.

### A published output keeps its result and record as the reference copy
Keep what is published, its bytes and its record, as the reference copy in the bucket; anything not published is rebuilt from its recipe and compared to that copy, never assumed equal.

### Read a record to report a difference; refuse only on integrity or same-operation parity
Read a provenance record to **report** what differs; refuse on one only when bytes received differ from what the sender listed, two parties in one operation must hold the same bytes now, or the record is older than its input.

### A per-field register says what a difference in each field does
Keep a register, one row per record field, saying whether a difference refuses, warns or is recorded, make it the comparison's input rather than a description of it, and test it with two records that differ in one field each.

### Map existing names to the shared keys and to STAC's; converge forward-only
Map each existing field name to its key in the receipt and, on a catalogue, to STAC's own (`file:checksum`, `file:size`, `processing:software`, `processing:datetime`), and rename only when the writer moves to a receipt (rule 1).

# Python Conventions
How New Graph Environment repos declare and run Python, the sibling of `r-packages.md`.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/python.md`; read it before writing or reviewing code in its area.*

### Declare dependencies in `pyproject.toml` and commit `uv.lock`
A repo whose Python is a package, or whose scripts import a shared module of the repo's own, declares its dependencies in `pyproject.toml`, commits the `uv.lock` that `uv lock` writes, runs through `uv run`, and adds no `environment.yml`.

### A loose script carries its dependencies inline
A standalone script that imports no module of the repo's own declares its third-party imports in PEP 723 inline metadata and runs with `uv run --script`; one that imports only the standard library needs none.

### Two exceptions, each named in the repo's `CLAUDE.md`
Conda stays where a conda-forge binary that has no wheel is load-bearing, and PyQGIS scripts declare nothing, because QGIS's own interpreter runs them.

### Never `conda run -n` an environment the repo does not declare
A script that runs `conda run -n <env>` against an environment declared in no file of its own repo cannot run from a fresh clone, so declare the dependencies here instead.


# R Package Development Conventions

Standards for R package development across New Graph Environment repositories.
Based on [R Packages (2e)](https://r-pkgs.org/) by Hadley Wickham and Jenny Bryan.

**Reference packages:** When starting a new package, study these existing
packages for patterns: `flooded`, `gq`. They demonstrate the conventions below
in practice (DESCRIPTION fields, NEWS.md style, pkgdown setup, test structure,
hex sticker, etc.). README layout is `readme.md`, with `link` as its worked example.

## Style

- tidyverse style guide: snake_case, pipe operators (`|>` or `%>%`)
- Match existing patterns in each codebase
- Use `pak` for package installation (not `install.packages`)
- Prefer `fs::` helpers over base R for filesystem path operations in build
  scripts and scaffolds: `fs::dir_create()` (creates parents by default, no
  `recursive`/`showWarnings` fiddliness), `fs::path()`, `fs::file_delete()`,
  `fs::file_exists()`, `fs::path_file()`. Avoids cross-platform separator
  issues and silent no-ops on empty paths.
- Prefix column name vectors with `cols_` for discoverability in the
  environment pane: `cols_all`, `cols_carry`, `cols_split`, `cols_writable`.
  Same principle for other grouped vectors (`params_`, `tbl_`, etc.)
- For SQL DDL+INSERT pairs that share a schema, use a single named
  vector as the source of truth. Both `CREATE TABLE` and
  `INSERT (cols) SELECT cols` derive their column lists from the same
  `cols_*` vector. Avoids drift between table shape and write
  projection — when columns change, you edit one place. Example:
  ```r
  cols_streams <- c(
    id_segment           = "integer NOT NULL",
    watershed_group_code = "varchar(4) NOT NULL",
    geom                 = "geometry(MultiLineStringZM, 3005)"
    # …
  )
  # CREATE TABLE consumes both names + types
  ddl_body <- paste(names(cols_streams), unname(cols_streams), sep = " ",
                    collapse = ", ")
  # INSERT consumes names only
  proj <- paste(names(cols_streams), collapse = ", ")
  ```

## Package Structure

Follow R Packages (2e) conventions:
- `R/` for functions, `tests/testthat/` for tests, `man/` for docs
- `DESCRIPTION` with proper fields (Title, Description, Authors@R)
- `NAMESPACE` managed by roxygen2 (`#' @export`, `#' @import`, `#' @importFrom`)
- Never edit `NAMESPACE` or `man/` by hand

## One Function, One File

Each exported function gets its own R file and its own test file:
- `R/fl_mask.R` → `tests/testthat/test-fl_mask.R`
- Commit the function and its tests together
- Use `Fixes #N` in the commit message to close the corresponding issue

## GitHub Issues and SRED Tracking

### Issue-per-function workflow

File a GitHub issue for each function before building it. This creates a
traceable record of what was planned, built, and verified.

### Branching for SRED

For new packages or major features, work on a branch and merge via PR:

```
main ← scaffold-branch (PR body carries the R&D tracking cross-reference)
```

This gives one PR that contains all commits — a single SRED cross-reference
covers the entire body of work. Individual commits within the branch close
their respective function issues with `Fixes #N`.

### Closing issues

Close function issues via commit messages — see Closing Issues in newgraph conventions.

## Testing

- Use testthat 3e (`Config/testthat/edition: 3` in DESCRIPTION)
- Run `devtools::test()` before committing
- Test files mirror source: `R/utils.R` -> `tests/testthat/test-utils.R`
- Test for edge cases and potential failures, not just happy paths
- Tests must pass before closing the function's issue
- Always grep for errors in the same command as the test run to avoid
  running twice:
  ```bash
  Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
  ```
  For error context: `grep -E "(ERROR:|FAIL )" -A 10 | head -25`

### Common pitfalls

- **`cli::cli_alert_warning()` is not `warning()`.** It's visual only —
  callers can't catch it with `withCallingHandlers(warning = ...)` and
  testthat's `expect_warning()` won't fire. When a function offers a
  `warn` mode that callers may want to react to programmatically, use
  `warning()`. Reserve `cli_alert_warning()` for FYI messages with no
  programmatic contract.

- **`expect_match(x, ..., all = FALSE)` passes silently on `character(0)`.**
  If the input is empty (e.g. no warnings fired), the assertion succeeds
  vacuously and defeats the test. Always pair with
  `expect_gt(length(x), 0)` first when input may be empty.

- **`skip_on_cran()` does not skip on GitHub Actions.** It skips when
  `NOT_CRAN` is unset — and `devtools`, `usethis`'s check workflow and
  `r-lib/actions` all set `NOT_CRAN=true`, precisely so your tests *do* run in
  CI. So a network test guarded only by `skip_on_cran()` runs on every push,
  and any upstream hiccup reddens the build for a reason unrelated to the
  change under review.
  - Use **`skip_on_ci()`** for a test that is meant for a human's machine — a
    live canary against a third-party service, something slow, anything whose
    failure needs a person to interpret it.
  - `skip_if_offline()` is not a substitute: it tests whether the network is
    reachable, not whether the *service* is behaving, and it calls
    `skip_if_not_installed("curl")`, so add `curl` to Suggests or the guard
    itself is what breaks.
  - Read the guard, not the comment above it.

- **`testthat::test_file()` does NOT set `NOT_CRAN`, so re-running one file to
  diagnose a failure can execute none of it.** The mirror of the rule above, and
  the more dangerous direction: `devtools::test()` sets `NOT_CRAN=true`, so a
  `skip_on_cran()`-guarded test runs there and fails; re-running that same file
  with `testthat::test_file()` to investigate reports `SKIP` and looks like
  exoneration.

  ```
  devtools::test()                 -> [ FAIL 1 | PASS 4495 ]
  testthat::test_file("that.R")    -> [ FAIL 0 | SKIP 6 ]   Reason: On CRAN
  NOT_CRAN=true testthat::test_file("that.R") -> [ FAIL 0 | PASS 259 ]
  ```

  Only the third line is evidence. Prefix `NOT_CRAN=true` on any single-file re-run, or
  read the SKIP count rather than the FAIL count.

*4 lines of evidence for this rule are in `conventions/r-packages.md`.*

- **`local_mocked_bindings(.package = )` needs testthat >= 3.2.0.** A package
  pinned at `testthat (>= 3.0.0)` errors rather than skipping on an older
  install. Bump the pin when you first mock another package's binding.

## Examples and Vignettes

### Runnable examples on every exported function

Examples are how users discover what a function does. They must:
- **Actually run** — no `\dontrun{}` unless external resources are required
- **Use bundled test data** via `system.file()` so they work for anyone
- **Show why the function is useful** — not just that it runs, but what it
  produces and why you'd use it
- **Use qualified names** for non-exported dependencies (`terra::rast()`,
  `sf::st_read()`) since examples run in the user's environment

### Vignettes

At least one vignette showing the full pipeline on real data:
- Demonstrates the package solving an actual problem end-to-end
- Uses bundled test data (committed to `inst/testdata/`)
- Hosted on pkgdown so users can read it without installing

What a vignette says, and in what order, is `writing.md`.

**Output format:** Use `bookdown::html_vignette2`, with `bookdown` in Suggests and
`fig.cap` / `caption =` on chunks. It numbers captions in the
installed vignette (R CMD check, `rmarkdown::render()`), **not on the pkgdown site**, which
renders articles through its own `html_document` and prints them unnumbered.
`pkgdown: as_is: true` restores site numbering but drops every htmlwidget's scripts (DT,
leaflet, mapgl, plotly), so an article with a widget does not use it.

**Gotcha: `Table \@ref(tab:foo)` and `Figure \@ref(fig:foo)` compile to a literal `\@ref(...)`
on the site.** Write prose that holds either way ("the table below") and let the captions speak. For real
cross-refs use `bookdown::html_document2` and accept that it is no longer a true package vignette.

**Vignettes that need external resources (DB, API, STAC):** Do NOT use
the `.Rmd.orig` pre-knit pattern: knitr evaluates the chunks during
pre-knit and emits `![](path)` markdown that bookdown can't number in the installed vignette.

Instead, separate data generation from presentation:
1. `data-raw/vignette_data.R` — runs the queries, saves results as `.rds`
   to `inst/testdata/` (or `inst/vignette-data/`)
2. Vignette loads `.rds` files, all chunks run live during pkgdown build
3. A comment in the vignette's setup chunk names the script: `# data from data-raw/script.R`
4. bookdown controls all chunks, so the installed vignette's captions number

Then keep the vignette and its bundle true as both move:

1. **Run the code the vignette shows.** The `data-raw/` script runs each `eval = FALSE`
   recipe as written and refuses to bundle unless it returns the bundled values.
2. **A recipe readers copy works on a fresh machine:** it installs what it loads
   (`code-check-r.md`, "duckdb in R: the query that autoloads `icu`…").
3. **Check every number the prose quotes** with a `stopifnot()` in the chunk that computes
   it, so the build fails when the data no longer supports the sentence.
4. **Prove a refactor did not move the numbers:** render before and after, strip the HTML
   to text, and diff, then compare `alt`, `title`, `aria-label`, `id` and `href` as well: a
   text diff is blind to attributes. Only the prose you meant to change differs.
5. **The bundle carries provenance**, the commit and date it was built at, which the
   vignette prints. A regeneration forced by a script change asserts every other element
   `identical()` to the old bundle; rebuild where it was built when values pass through BLAS.
6. **Install the branch before building an article whose bundle changed.** pkgdown renders
   articles against the installed package, so `system.file("vignette-data", …)` reads the
   installed copy's bundle, while `rmarkdown::render()` after `pkgload::load_all()` reads
   the source tree's: the same article can pass one way and fail the other.

*14 lines of evidence for this rule are in `conventions/r-packages.md`.*

### Test data

- Created via a script in `data-raw/` that documents exactly how the data
  was produced (database queries, spatial crops, etc.)
- Committed to `inst/testdata/` — small enough to ship with the package
- Used by tests, examples, and vignettes — one dataset, three purposes

## Documentation

- roxygen2 for all exported functions
- `@import` or `@importFrom` in the package-level doc (`R/<pkg>-package.R`)
  to populate NAMESPACE — don't rely on `::` everywhere in function bodies
- pkgdown site for public packages with `_pkgdown.yml` (bootstrap 5)

## lintr

Run `lintr::lint_package()` before committing R package code. Fix all warnings — every lint should be worth fixing.

Where the package already carries a standing count, its total cannot say whether the branch
added a lint: compare per file, linter class and source line, in a `git worktree` of `origin/main` and on
the branch, then diff the two. Never stash for the baseline (`code-check-shell.md`, "A destructive
setup and its undo must not share one timeout-able command"), and lint against a scratch install, not a reinstall over the shared library, before trusting a lint
on a name the branch added (`code-check-r.md`, "`lintr` also resolves against the installed
package, not the source tree").

```r
as.data.frame(lintr::lint_package()) |>
  dplyr::count(filename, linter, line) |>   # `line` is the source text, so it survives renumbering
  readr::write_csv("<side>.csv")   # once per side, then diff the two files
```

*4 lines of evidence for this rule are in `conventions/r-packages.md`.*

### Recommended .lintr config

```r
linters: linters_with_defaults(
    line_length_linter(120),
    object_name_linter(styles = c("snake_case", "dotted.case")),
    commented_code_linter = NULL
  )
exclusions: list(
    "renv"
  )
```

- 120 char line length (default 80 is too strict for data pipelines)
- Allow dotted.case (common in base R and legacy code)
- Suppress commented code lints (exploratory R scripts often have commented alternatives)
- Exclude renv directory entirely: an **unnamed** entry excludes a file or directory whole.
  A **named** entry's value must be line numbers or `Inf`, never a string: lintr's
  `validate_named_exclusion()` aborts `lint_package()` in `read_settings()`, before any file is
  read, so a `.lintr` carrying `"renv" = list(linters = "all")` lints nothing at all (lintr
  3.3.0.1, measured 2026-11-01; the snippet matched no documented form at any version). The named form is
  for excluding particular linters from particular files:

  ```r
  exclusions: list(
      "renv",
      "R/legacy.R" = list(pipe_consistency_linter = Inf)
    )
  ```

## Dependencies

- Minimize Imports — use `Suggests` for packages only needed in tests/vignettes
- Pin versions only when breaking changes are known
- Prefer packages already in the tidyverse ecosystem

## Releasing

1. Update `NEWS.md` — keep it concise:
   - First release: one line (e.g., "Initial release. Brief description.")
   - Later releases: describe what changed and why, not function-by-function.
     Link to the pkgdown reference page for details — don't duplicate it.
   - Don't list every function; the pkgdown reference page is the single
     source of truth for what's in the package.
2. **Leave the version to the merge:** add the bullet under the development heading, change no
   version, and put `Bump: major|minor|patch|none` on its own line in the PR body; `/gh-pr-merge`
   releases (the first: `first-release=0.1.0`).
3. With no merge: commit "Release vX.Y.Z", then `git tag vX.Y.Z && git push && git push --tags`.

## Repository Setup

### Scaffold checklist

- Right after `gh repo create`, the repo's `ecosystem.yml` row, with a tagline, in its own soul PR with soul's README re-rendered (`uv run --script scripts/ecosystem/ecosystem_registry.py render --readme README.md`), merged within 7 days, when the daily registry check starts failing a repo with no row
- `usethis::create_package(".")`
- `usethis::use_mit_license("New Graph Environment Ltd.")`; `Authors@R` as in `/citation-cff`
- `usethis::use_testthat(edition = 3)`, with one real test: git keeps no empty `tests/testthat/`, and testthat aborts on one with `No test files found.`
- `NEWS.md` opens `# <pkg> 0.0.0.9000 (development version)`: R never reads entries under a version-less heading, and `R CMD check` notes `No news entries found` until a release sits below it
- `usethis::use_pkgdown()`, then the site URL in `_pkgdown.yml`'s `url:` and in DESCRIPTION's `URL` beside the repo (`URL: https://github.com/OWNER/PKG, https://owner.github.io/PKG/`): `pkgdown::check_pkgdown()` aborts without either
- `usethis::use_directory("dev")` — reproducible setup script
- `usethis::use_directory("data-raw")` — data generation scripts
- Hex sticker: copy soul's `templates/make_hexsticker.R` to `data-raw/` (a repo named `stac_<type>_bc` gets the catalogue layout, `stac` / icon / `<type> bc`, which `Rscript data-raw/make_hexsticker.R <type>` also draws)
- CI: copy soul's `templates/R-CMD-check.yaml` and `templates/pkgdown.yaml` (callers of `NewGraphEnvironment/flows`) to `.github/workflows/`
- Set GitHub Pages to serve from `gh-pages` branch
- Bound for public: `/claude-md-init --pre-public` first

### dev/dev.R

Keep a `dev/dev.R` file that documents every setup step. Not idempotent —
run interactively. This is the reproducible recipe for the package scaffold.

## README

What a README says, in what order, and what stays out of it is `readme.md`, which loads
wherever this file does.

## LLM Workflow

When an LLM assistant modifies R package code:
1. Run `lintr::lint_package()` — fix issues before committing
2. Run `devtools::test()` with error grep — ensure tests pass in one call:
   ```bash
   Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
   ```
3. Run `devtools::document()` and grep for results:
   ```bash
   Rscript -e 'devtools::document()' 2>&1 | grep -E "(Writing|Updating|warning)" | tail -10
   ```
4. If the repo has a `_pkgdown.yml`, run `Rscript -e 'pkgdown::check_pkgdown()'`
   after adding or removing an export. A new export missing from the reference
   index is an **error**, not a note, so it reddens the pkgdown workflow after
   the PR is already open — the check costs a second locally and saves the round
   trip. (Adding to the index is usually right; `@keywords internal` is the
   alternative it names.)
5. Check `devtools::check()` passes for releases — capture results in one call:
   ```bash
   Rscript -e 'devtools::check()' 2>&1 | grep -E "(ERROR|WARNING|NOTE|errors|warnings|notes)" | tail -10
   ```

# Writing a README
A README tells a stranger what a package is, why it is worth their time, and how to try it, in that order and in the fewest words that stay true.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/readme.md`; read it before writing or reviewing code in its area.*

### Open with what the package is and why it is valuable, not with a list of features
Open with one to three sentences on what the package is, what data it works on, and why that is valuable, naming the conservation or restoration decision it informs where there is one.

### Write the tagline, the description field, the GitHub About and the opening together
Change the README tagline, the DESCRIPTION `Title` (or pyproject `description`) and the GitHub About text together so they say the same thing, and keep the `Description` field and the README opening in step.

### Show a little code and its real output, a figure of real output, or both
Show the package working instead of listing what it can do: a figure of real output where it is spatial or visual, a short example with its real printed output, or both.

### Describe nothing that is not fully built
Leave out every capability that has not shipped, including partly built ones and those framed as a target, a next iteration or a roadmap; add each one when it ships.

### Check each claim against the code path a run takes
Before publishing a README sentence, find the code path a real run takes for it, and check that each "every", "each", "both" or plural holds for every member of its set.

### Sections run in a fixed order
Order a README as: name, hex sticker, a lifecycle badge while unstable, and tagline; the opening; the figure; Installation; the example; Learn more; Ecosystem; Data and methods it builds on; Citation, License and NOTICE.

### State development status with a lifecycle badge, not a warning in the prose
Mark an unstable installable package with a lifecycle badge under the title, and after the install command say that functions change between releases, link NEWS, and show how to pin one.

### A README figure of output is made by committed code
Make every README figure of the package's output from a committed script that runs on real data, check it at its published width, give it alt text and a short caption saying what it shows, and style a map through gq.

### Leave out what another file already keeps
Leave out roadmaps, changelogs, function tables, version strings in prose, counts of published things, and internal hosts or private repos, because each is kept elsewhere and goes stale in a README.


# Reference Management Conventions

How New Graph Environment's technical writing cites its sources. The Zotero mechanics (which
routes work, adding items and PDFs, Better BibTeX key timing, reading `zotero.sqlite`, finding a
PDF) are in `/zotero-api` section 0, `/zotero-lookup` and `/lit-search`, which load when that work
happens.

## Citation keys are BBT-auto-derived

**Never set `Citation Key:` in the `extra` field.** BBT honours it as a manual override,
and that breaks the convention that every key follows one formula: stable, reproducible,
the same key for the same paper on every collaborator's machine. Leave `extra` empty, or
use it only for other Zotero-supported fields (`Original Date:`, `tex.shorttitle:`).
Ten items created with hand-set keys in one lit review (cd#58, 2026-05-05) had to be
PATCHed clean after the user caught it.

A key is unique within one library, not across them: 12 of 327 keys shared between
libraries named different works, so resolve a key within its library.

**A key a committed document cites never moves, and never changes meaning.** Better BibTeX
keeps an item's key once set, and gives a new item that would collide a suffix, unless
"Regenerate citation key when item changes" is ticked in its preferences (`resetKeyOnChange`; off by
default, and kept off) or someone refreshes a key by hand. Its offer to migrate keys from its old database would
rewrite keys in use, so it is declined with "Discard all" and "Once set, keep the citation key
unchanged". A cited key that vanishes stops an `update_bib` build, because rbbt fails on a key
Zotero does not return. A normal build does not stop: pandoc warns `citation <key> not found`,
prints the key with a question mark and exits 0, so read the render log for that line before
publishing. Nor does a build catch a key that now names a different work: when
regenerating, check that each key the committed `.bib` and the new one share keeps its title, year
and DOI, and treat keys added or dropped as the document's own citation changes.

**A reference item carries its own `url` or `DOI`.** An attachment's URL is not exported, so an
item whose only link sits on its PDF prints in the References with no link at all. Key timing, the corporate-author guard and the BBT/Zotero version pairing are in
`/zotero-api` section 0. Our own reports are the one exception: they are not Zotero items, and
their key is the repository name (below).

## In Reports (bookdown)

### Bibliography generation

```yaml
# index.Rmd — the committed references.bib, rewritten from Zotero via Better BibTeX only when
# update_bib is TRUE; the filter drops local `file` paths
params:
  update_bib: FALSE
bibliography: "`r if (isTRUE(params$update_bib)) rbbt::bbt_write_bib('references.bib', overwrite = TRUE, filter = function(b) gsub('[[:space:]]+file = [{][^}]*[}],?', '', b)) else 'references.bib'`"
```

`rbbt` pulls from BBT, which syncs with Zotero. **The `.bib` is committed, and a normal build reads
it**, so a report renders on a machine with no Zotero, and the same commit cites the same keys
wherever it is built. Edit references in Zotero, then build once with `update_bib: TRUE` and
commit the `.bib` it writes. Package vignettes do the same with a `data-raw/` script and a
committed `.bib` (`writing.md`, "Name, link and cite the software").

**Library targeting:** rbbt must know which Zotero library to search. This is set globally in `~/.Rprofile`:

```r
# default library — NewGraphEnvironment group (libraryID 9, group 4733734)
options(rbbt.default.library_id = 9)
```

Without this option, rbbt searches only the personal library (libraryID 1) and won't find group library references. The library IDs map to Zotero's internal numbering, which can differ between machines: read this machine's from `zotero.sqlite`, `SELECT groupID, libraryID, name FROM groups` (`/zotero-lookup`).

Set `options(cred.zotero_library = "NewGraphEnvironment")` in the same `~/.Rprofile`, so cred's audit and store builds read the library the bibliography cites. Without it, a key present in two libraries warns and resolves to nothing. cred takes the group name rather than a libraryID because the internal number can differ between machines (cred#40).

### Citation syntax

- `[@key2020]` — parenthetical: (Author 2020)
- `@key2020` — narrative: Author (2020)
- `[@key1; @key2]` — multiple
- `nocite:` in YAML — include uncited references

### Cite primary sources

When a review paper references an older study, trace back to the original and cite it. Don't attribute findings to the review when the original exists. (See LLM Agent Conventions in `newgraph.md`.)

**When the original is unavailable** (paywalled, out of print, can't locate): use secondary citation format in the prose and include bib entries for both sources:

> Smith et al. (2003; as cited in Doctor 2022) found that...

Both `@smith2003` and `@doctor2022` go in the `.bib` file. The reader can then track down the original themselves. Flag incomplete metadata on the primary entry — it's better to have a partial reference than none at all.

**Check what a source says before citing it:**
- NEVER write abstracts manually — if CrossRef has no abstract, leave blank
- NEVER cite specific numbers without verifying from the source PDF via ragnar search
- A search that fell back to keywords did not verify anything: a hybrid `cred::crd_search()` row whose `method` is `"bm25"` is a failed search, so restore the embedding service and search again (`/lit-search`)
- NEVER paraphrase equations — copy exact notation and cite page/section

## In articles (pkgdown)

An article's citations follow `writing.md`, "Name, link and cite the software": a `.bib` written by
script from the Zotero group library and the packages' own `citation()`, pandoc author-year
citations, and a `::: {#refs}` list. Every literature reference an article cites is in the group
library first.

## Our own reports

A New Graph report is cited from its own repository's `CITATION.cff`, the one record every
citation of it is rendered from.

- **The record:** the top level carries `title`, `authors`, `date-released`, `url` (the published
  site, `https://www.newgraphenvironment.com/<repo>/`) and `repository-code`. `preferred-citation`
  repeats them with `type: report`, `institution: {name: New Graph Environment Ltd.}`, `year` and
  `date-published`: CFF allows only `software` or `dataset` as the top-level `type`, and cffr gives
  a `@TechReport` only with `year` and `institution`.
- **The title is the report's public name** (the website's link text), not the cover, which can
  carry grant codes. **The date is that of the build being published:** the template's build
  sets the record's dates on every gitbook render, so they are never typed by hand.
- **The key is the repository name** (`[@<repo>]`): unique, stable, and
  free of the stem collisions Better BibTeX gives a series of same-titled reports.
- **DOI:** each publication of a public report is a GitHub release (`/gh-pr-merge` cuts one for a
  repo whose `DESCRIPTION` carries a version), archived by Zenodo. The concept DOI is written once,
  as `Config/DOI` in the report's `DESCRIPTION`, and the build copies it into the `.cff`. A repo
  Zenodo does not archive yet carries no `doi`.
- **A report cites a package** by `writing.md`, "Name, link and cite the software", **and another
  of our reports** through `references-newgraph.bib`, which the template builds from each cited
  report's public `CITATION.cff` (`params$cite_reports`). Those keys go to rbbt's `ignore =`, so
  Zotero is never asked for them.

# Writing for the Reader
Anything an outside reader sees answers their questions in their order and carries nothing that served only its authors.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/writing.md`; read it before writing or reviewing code in its area.*

### Headings are the reader's questions, in the order they ask them
Make each heading a question the reader brings, in their order, within any sections a report template fixes; in a data product's article, limits and validation go last.

### Open with the answer
State the finding, with its numbers, in a sentence or two before any method, so a reader who stops there has the right answer.

### Orient the reader in one sentence per place
Place each site by the river it joins and the nearest town with a compass direction, checked against the Freshwater Atlas, on regional maps with keymaps.

### Write each article to stand alone
Describe each method, bar and comparison on its own terms, never by a sibling article, and carry the sentence the reader needs rather than the sibling's figure or paragraph.

### A number says what it is of, in the sentence that carries it
Write a difference of two shares in percentage points, and a transformed value as what it means.

### Each section, bullet and caption reads alone
Restate in a few words what a passage depends on, since a reader arrives from a link.

### Define a term in its own place, before it is used
Give a term the article depends on its own short section before its first use, with its rule, why it exists, and how many cases fall each way.

### Prefer a plain phrase to a term
Name a quantity by what it does for the reader ("the score; lower is better"), and keep a term only if the article reuses it, giving it its own place.

### Species common names in lower case
Write chinook salmon, coho and steelhead in lower case in prose and captions: it is our house style.

### Choose the form that lands with the reader
Pick a sentence, table, figure or map by which tells the reader the story fastest, judged by its effect on the reader, not a preference for prose.

### A sentence beside a table says what it shows, never what it holds
Say the pattern beside a figure or table and leave its values to it: a restated value is read twice, and one the table lacks has no source on the page.

### A caption names every mark the figure draws
When a figure gains a mark, its caption gains a phrase, or the new mark reads as one the caption already names.

### Define, read and cite every statistic you name
At the table that carries a statistic, say what it compares, how to read its values and its source, with a published rating scale where one exists.

### Cut what serves the authors
Remove what the authors needed and the reader does not: parity with superseded products, paths to internal research, and how a decision was reached.

### State a weakness as what the product does, not what the reader should do
Describe each weakness in one sentence about what the product does, with no advice on working around it beyond the product's own rule.

### State each claim by the code's definition
Describe a set the code defines by that definition, never by its best-known member or a proxy, or the sentence and its guard cover the proxy, not the set.

### State the version a claim holds from, and link code at its tag
State the version a claim about software holds from ("since link 0.81.0") and the build a result came from, and link code at a release tag, not `main`.

### Check that each guard covers the set its sentence names
Guard each claim over the whole set its sentence names, at the precision written, and re-read the guard whenever the sentence moves or is reworded.

### When explaining a decision, list every check and the way it points
Count the checks from the data, not the conclusion, give each its direction, and call a choice the evidence did not make a decision.

### Name, link and cite the software
Cite each package inline at first mention, ours included, data to its publisher and each claim to its page, from one `.bib` of Zotero entries and `citation()`.

### Measure the simplification
Report word and line counts before and after a rewrite, against the forecast, and name what set the floor.

### Lead with what the product does and why it matters
Open every public piece with what the product does for the reader and why it matters, before anything about how it was made.

### Write shared work as one team, and fence nothing off
Where work is shared outside the organisation, write "we" as everyone doing it, say who does what once, and state needs and offers without assigning any part of the work.

### Let visuals carry the story where they land better
Put the story in a map, figure or table when the reader takes it in faster than from prose, and keep the prose to what the visual cannot say.

### Show one case before the statistic that counts cases
Show an effect in one case, a figure or worked example, before the table counting how often it happens, and say in its lead-in why the count matters.

### Review a rendered article where the reader will read it
Offer the rendered page in a form that opens on a phone, before the merge, without being asked.

### Cut any number or caveat that does not change what the reader understands
Drop a number, a precision or a caveat that leaves the reader's understanding where it was: detail the reader does not need walls them off.
