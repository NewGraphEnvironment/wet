# Findings — Backlog move 45: The seasonal form, floodplain share and groundwater on the temperature baseline holdout (#342)

## Issue context

**If we do it:** we learn, each under a rule registered before any score, whether air2stream's seasonal form helps where glaciers or late snowmelt drive the water, and whether floodplain extent or groundwater upstream helps predict a reach's water temperature; what passes, the reach model starts from. **If we never do:** glacier-fed reaches keep the air-only form, which at gauges, on their own fits, misses by about 145 °C-days of growing-season degree days against about 116 elsewhere, and two candidate traits that bear on warming are never tested.

Order: `planning/backlog.md`, move 45. Run `/planning-init <this issue>`: one phase per batch, one PR, batch 54 first. It waits on the merge of PR #337 (#325, air2stream with discharge, whose forms and scores batch 54 reuses), and on moves 34, 37, 38, 40, 41, 42, 44 and 46 (`CLAUDE.md`; with 37, 38 and 46 the baseline's frame and holdout, which they rerun or correct first, and its research file), and on move 47 (batch 60, settled on 2026-12-22: the frame and its scores stand as they are; 5 of its 209 gauges, 08JB002, 08LE020, 08LF033, 08NE039 and 08NL050, read an area measured further down their river, none more than 0.2 % off, and #373 changes the published catchment tree and not the frame; a new trait computed by the same recipe has the same limit on those segments, `data/checks/segment_lut_area.txt`). Move 23 (kriging) waits on this move.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 45, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 54: the seasonal form at glacier and snowmelt streams

**Why here:** #331 tests air2stream's five-parameter seasonal form, which needs no discharge, where glaciers or late snowmelt drive the water. In #325's breakdown (seen after its run, so not a test) the seasonal term cut the air-only form's growing-season degree-day error at the 70 glacier stations from 144.9 to 135.7 °C-days. The five parameters are predicted from catchment traits and scored on data those numbers were not drawn from (the whole-station holdout's predicted parameters, or the logger pool), beside the three-parameter baseline in the group and outside it. It reuses #325's forms (`scripts/temp_flow_forms.R`, `scripts/temp_flow_lib.R`, read, not edited) and the baseline's frame and holdout as moves 37, 38 and 46 leave them. As PR #337 did, it is new scripts only, so no file the recovery report hashes changes and neither the recovery nor the baseline reruns.

**Touches:** `research/station_temperature_fill.md`, `research/README.md`, `CLAUDE.md`, and a new `scripts/temp_seasonal.R` with its rule, lib, test and report (named at the plan gate)

**Decided at the gate:** the rule registered before any score: the group (glacier share upstream, and the snowmelt date or not), the margin, the holdout; scored on predicted parameters or on the logger pool.

| issue | title |
|---|---|
| #331 | The seasonal form at glacier and snowmelt streams: does it beat air alone on the baseline holdout? |

## Batch 55: floodplain share and groundwater as baseline traits

**Why here:** #332 computes each station's upstream floodplain share (floodplain area over upstream area) from the published valley-bottom and floodplain layers, built from the national 30 m DEM and the Freshwater Atlas. #333 first finds a province-wide measure of groundwater contribution (a baseflow index from separating flow at the gauges and carried to segments, aquifer or surficial geology mapping, or a modelled baseflow share); a groundwater term in the equation comes later, only if the trait points that way. Each is an upstream-share trait computed by the recipe the catchment traits use, in one side table keyed to the baseline's frame (new scripts only, as batch 54), and scored on batch 54's holdout. Each issue closes once its rule is scored and its follow-up is filed as its own issue: for #332 the trait on every segment, in `wet_segment_traits()` and the published tree, if it passes; for #333 the groundwater term in the equation, if the trait points that way.

**Touches:** `research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, and a new `scripts/temp_trait_candidates.R` with its rules, side table and report (named at the plan gate)

**Decided at the gate:** the groundwater measure, picked once each candidate is read; which floodplain layer, and whether it covers every watershed group the frame holds; each trait's rule registered before any score; a trait that passes enters `wet_segment_traits()` and the published catchment tree only through its own issue (stored data, the owner's).

| issue | title |
|---|---|
| #332 | Floodplain extent upstream as a catchment trait: test it on the baseline holdout |
| #333 | Groundwater in the temperature model: a groundwater trait first, an air2stream term later |



## Planning session 2026-12-28: what was measured before the plan

Read-only probes on the machine that holds the baseline frame. Each number names what it was taken from.

### The frame and what #325 ran on

- The frame `data/checks/temp_baseline_frame.txt` names is `df0de9be8a`: 209 stations, 889 truth station-years, 71 folds, on the water and air caches read on 2026-12-03. Its scores (`data/checks/temp_baseline.txt`): benchmark 97.5, regression 293.9 blocked and 298.0 leak-free, the baseline `regression`.
- #325's three reports are on the earlier frame `edfbc29809` and the October caches, at 133 gauges with measured flow (`data/checks/temp_flow_20260717.txt`). Its scripts are not set up for the newer frame. Its breakdown by glacier cover (70 stations with some, 63 with none) is each gauge's own fit held out by year: `a2s_3` 144.9 and `a2s_5` 135.7 with some glacier, 116.3 and 115.4 with none. Over all 133: 131.4 and 126.0.
- So the hint is a gain of 9.2 °C-days at glacier stations, under #325's margin of 10, and it is from own fits. This move's test is on parameters predicted from traits, where the three-parameter regression misses by about 258 to 267 at stations with some glacier and 324 at those with none (`data/checks/temp_baseline.txt`, by glacier cover).

### The group, counted on the frame's stations

From `frame_df0de9be8a.rds` (`stations$glacier`, `stations$snowmelt_doy_50`, the truth table, the folds):

| group | stations | truth station-years | folds |
|---|---|---|---|
| any glacier upstream | 96 | 483 | 53 |
| glacier cover over 0.1 % | 84 | 427 | 46 |
| over 0.5 % | 66 | 303 | 36 |
| at least 1 % | 52 | 224 | 29 |
| over 2 % | 38 | 167 | 25 |
| over 5 % | 25 | 99 | 19 |
| over 10 % | 9 | 34 | 7 |

- Half the snow gone (`snowmelt_doy_50`): quartiles 117, 133 and 150; the tenth and ninetieth percentiles 107 and 162.
- Stations melting on or after day 135: 97, of which 27 have no glacier; day 140: 87, 21 with none; day 145: 64, 9; day 150: 50, 2; day 160: 27, 0.
- Glacier cover of at least 1 % or melt on or after day 150: 64 stations; with day 140: 98.
- Correlation of glacier cover with the melt date 0.50, of any glacier with it 0.62. Of the 50 stations melting on or after day 150, 48 have some glacier upstream; at day 135 it is 70 of 97.
- Among the 52 at 1 % or more: 40 natural, 11 regulated, 1 unflagged; 11 lake outlets; sub-drainages 08M 14, 08N 8, 08E 7, 08G 6, 08F 4, 08K 4, 08L 4, 08D 2, 08J 2, 08C 1.

### What the code already allows

- `tb_predict()` and `tb_cv()` (`scripts/temp_baseline_lib.R`) size their results from `ncol(th)`, so a five-column theta goes through them unchanged.
- `tf_fit_all(y, a, date, thetas)` (`scripts/temp_flow_forms.R`) with an empty `thetas` fits `a2s_3` (through `wet:::wet_a2s_fit()`) and `a2s_5` alone. `tf_run()` needs `tf_forms_compile()` run once per process (Rcpp).
- In `a2s_5` the multiplier on the day before is `1 - a3`, so any `a3` from `plogis()` is accepted by the run.
- `scores_df0de9be8a.rds` holds `scores`, `paired`, `summary`, `theta`, `cv` (per pool and method: `mean`, `sd`, `df`), `verdict` and `benchmark`: enough to hold a new script's three-parameter arm to the baseline's, station by station.
- The frame's `stations` table carries `linear_feature_id`, `watershed_feature_id`, `wscode`, `localcode`, `area_km2` and the eight traits, so a new upstream share needs no province run: only an area per fundamental watershed and `cover()`.
- `scripts/temp_baseline_traits.R` assigns `cover` once at its top level, so `tb_take()` can take it.

### The floodplain layers against the frame

- The catalogue's README (generated from its API on 2026-10-22, version 2.1.0) lists 23 watershed groups: DUNC, KOTL, LARL, SLOC, BOWR, FRAN, LCHL, LNTH, LSAL, MCGR, MORK, NECR, TABR, THOM, UFRA, UNTH, WILL, PARS, PCEA, PINE, BULK, KISP, MORR. One item per group, the whole network at stream order 2 and up, flood factor ff04; `floodplain` holds ff02, ff04 and ff06 as polygons split at the group boundary with `in_wsg`. It is a screening product: modelled from a 30 m DEM, not checked on the ground.
- On 2026-12-28 the collection endpoint answered 200 and the item listing timed out twice (40 s), so the live item count was not read: the build reads it.
- Measured on the Freshwater Atlas database (one query, 25 s): the fundamental watersheds upstream of each frame station, by watershed group. The polygons' summed area over the frame's `area_km2` has a median ratio of 1.000. The frame's basins touch 163 watershed groups, 23 of them published.
- Stations whose whole upstream area (99.9 % or more) is in published groups: 40. With any published area: 60. With none: 149. No station sits between 95 % and 99.9 %.
- The 40: 132 truth station-years, 14 folds; sub-drainages 08N 15, 08E 10, 08L 6, 08J 4, 07E 2, 08K 2, 07F 1.

### The logger pool

- 28 scored sites, 62 site-years, in the Nechako (19) and Upper Bulkley (9) (`data/checks/temp_baseline_loggers.txt`). Its rule fixes its inputs, and a run on other inputs is an amendment. Its verdict needs 10 sites; how many of the 28 have 1 % glacier upstream was not counted.

### Not measured in planning

- No five-parameter fit, prediction or score was made on the frame.
- No groundwater candidate's data was read; decision 5's options rest on what each needs, not on its values.
- The floodplain files' sizes were not read (the listing timed out).

### Errors that cost a retry

- The floodplain catalogue's item listing (`limit=100`) timed out at 40 s twice while the collection endpoint answered: read it in smaller pages, or with a longer limit, at build time.

## Plan review 2026-12-28: what its probes added

- `scripts/temp_flow_forms.R`'s fit and run functions need nothing from #325's lib or rule; `tests/testthat/test-temp_baseline_lib.R` already takes `cover` from the frame script.
- #325's recovery (`data/checks/temp_flow_recover.txt`, truth 'seasonal'): a 3 °C swing at equilibrium, own fits held out by year, gained 15.2 °C-days for the seasonal form over the three-parameter one (63.5 against 48.3). The margin is 10, so the bar is high before any parameter is predicted from traits.
- `tb_statistic()` reads only station-years in which every run passed to it has a GSDD, so a run added beside the deciding ones can shrink the set unless it is scored apart.
- `tb_predict()` stops when the training stations are no more than the coefficients, and drops a trait with no spread in the training rows without saying so.
- Rcpp is not in `DESCRIPTION`, and no existing test compiles a form.
- `scripts/discharge_publish_own.R` lists the files no segment table is built from, and `tests/testthat/test-publish_own.R` warns on a script left off; #325's scripts are not in it (0 matches for `temp_flow`).
- The review read routed PCIC as covering Peace, Fraser and Columbia only. That is the gridded product (`research/pcic_hydrology.md`, "Gridded runs"); routed PCIC had flow at 207 of the 209 stations on the earlier frame (`data/checks/temp_flow_inputs_20260717.txt`). The count on the current frame is taken in Phase 2's tabling step.
- `wet_segment_monthly()` with no `groups` reads nearly the whole 1.8 GB for many segments (`R/wet_segment_monthly.R`'s help).

## Build, 2026-12-28

### Phase 1: a smoke test scored 29 real station-years before the recovery passed

- The two scripts were tried on a cut-down copy (14 group stations, 15 others, one truth year each) to find bugs before the code hash fixed them. The scoring script's trial ran on real records, so five-parameter scores at 29 station-years were seen before the recovery report existed: the seasonal form lost by 46 in the group and by 85 outside, on a regression of nine coefficients trained on at most 28 stations, which says little about the full frame.
- The rule was registered before it (8d7ac6f4) and the recovery's settings were fixed in the plan; neither was changed after. The one fix the trial led to makes the cache directory. A later trial should run on simulated records.

### The floodplain layers: which groups matter most

- Taking, at each step, the group that completes the most stations: OKAN 57, SQAM 65, COWN 71, ALBN 75, CAMB 79, KETL 83, KITR 87, SHUL 91, DEAD 94, HOMA 97, LFRA 100. Asked for in NewGraphEnvironment/floodplains#157.

### Phase 2: what the candidates' sources say (read, no data fetched)

- Counts on the 209 stations: 196 have any HYDAT flow at release 20260717, 188 have at least 5 complete years (194 at least 3; median 50 among those with flow); 207 have routed PCIC's months at their segment (not 10AC005, 10CD004). Both measures pass the 100-station minimum.
- The Lyne and Hollick filter's published standard, Ladson et al. (2013, doi 10.7158/13241583.2013.11465417), is not in the group library and has no open copy. Its settings were read from CRAN's hydroEvents 0.13.0, `baseflowB()` ("after Ladson et al"): alpha 0.925, 3 passes, 30 days reflected at each end, the first pass starting at the measured flow and each later one at what the pass before left; and from an open paper that cites it: 0.925 and three passes (forward, backward, forward) are Nathan and McMahon (1990)'s, for daily flow (doi 10.1016/j.jhydrol.2024.131483, p. 2).
- GLHYMPS 2.0 (doi 10.5683/SP2/TTJNIU): CC BY 4.0, one zip of 2,595,563,951 bytes. The host's robots.txt lists its metadata API as not allowed; one metadata request was made in the same command that read it, and no more.
- The province's mapped aquifers: 1,166 polygons, Open Government Licence - British Columbia, "developed ground water aquifers in BC (that have been mapped)".

### Errors that cost a retry

- The degree-day call costs about 50 ms of processor time a station-year whatever is batched (gsdd's cost is per year), so scoring is minutes of processor time. On a machine at a load of 200 a `nice` process gets about a thirteenth of a core: do not `nice` the runs.

## Comments left as they stand in files a run is keyed on

Found in review round 3. Each file is hashed into its reports (and the two rule files are held to their registering commits), so a changed comment would mean another run; no score or verdict reads any of them. The right reading of each is here.

- `scripts/temp_trait_candidates_rule.R`: "the low month is in winter in the interior" does not hold at nine interior gauges (08EC004, 08EE003, 08EE013, 08LE108, 08LG010, 08NE039, 08NM165, 08NM174, 08NM248), where it falls between August and October. "Shows the most a flow-based groundwater trait could add" means that an index modelled for reaches is not expected to do better. Of the filter's passes only the first starts at the measured flow. "A weaker trait will not pass" is not exact: a planted column a little noisier than the one reported gained 11.9 in the blocked pool.
- `scripts/temp_seasonal.R` and its report: "the rule reads the first row's gains alone". It reads the first two rows, and only the first can adopt the form.
- `scripts/temp_trait_candidates_lib.R`: the side table is built in `scripts/temp_trait_candidates.R`, not in the lib; a later candidate also needs its name in the registered rule, by a dated amendment.
- `scripts/temp_trait_candidates.R`: a first run scores and caches the candidates before it looks at parity and the plants, and judges nothing until both hold.
- `scripts/temp_seasonal_recover.R`: the old report is removed once the code and the rule are checked, not when the run starts.
- `WET_WORKERS=2.9` runs as 2 in both libs; no result depends on it.
- `scripts/temp_seasonal.R` and `scripts/temp_trait_candidates.R`: each report prints more than its rule lists (the fitted swings, the held-out parameters and the recovery's power; the glacier row, the correlation with the parameters, the variance the eight traits explain and the candidates' correlation).
- `scripts/temp_seasonal_lib.R`: it is also loaded by the groundwater traits' lib and, through it, by `scripts/temp_holdout_sensitivity.R`. The run is linear in the swing's two parts only while the water stays above 0 °C and at one response rate, and a phase can come back as exactly −0.5.
- `scripts/temp_trait_candidates_rule.R`, for a later candidate: scores are printed under "no verdict" only when at least one candidate reaches 100 stations; when none does, the script stops with none. The plants are made at the start of a run and read before any candidate is judged, after a first run has scored them all.
