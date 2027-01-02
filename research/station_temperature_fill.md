# Gap-filled water temperature at stations, and GSDD

**Verified:** 2026-12-03 (the fill's held-out skill and the screen), 2026-12-15 (the Skeena parity), 2026-12-15 (stations with no record), 2026-12-17 (the logger sites), 2026-12-15 (discharge forms), 2026-12-28 (the seasonal form and groundwater traits, whose own headers say what made them), 2026-12-31 (kriging on the stream network, as those), 2027-01-02 (both models on every station, as those) · **Issues:** #40, #213, #253 (the logger sites), #325 (discharge forms), #331 (the seasonal form), #333 (groundwater), #428 (every station), #222 and #247 (the screen and the cube's edge, from move 20, #236; its baseline rerun is #276, which found #336) (from #36; air from cd#116's `cd_extract_daily()`; the method's model is NewGraphEnvironment/knowledge `research/stream_temperature.md`) · **Produced by:** `scripts/temp_fill_validate.R` → `data/checks/temp_fill_validate.txt` (archive read 2026-12-03, cd 0.6.13, the screen's rule `scripts/temp_edge_rule.R`, registered at e9ed8b02, Amendment 1 at 147e69e1), `scripts/temp_edge_screen.R` → `data/checks/temp_edge_screen.txt`, `scripts/temp_fill_parity.R` → `data/checks/temp_fill_skeena_parity.txt`; the Skeena parity and the whole-station holdout read the same archive and cube (`fill_files()`, `fill_load()`); gsdd 0.3.0.9007; design spikes and the pre-registered rule in `planning/archive/2026-10-issue-40-*/findings.md`; the whole-station holdout from `scripts/temp_baseline_traits.R` → `data/checks/temp_baseline_frame.txt`, `scripts/temp_baseline_recover.R` → `data/checks/temp_baseline_recover.txt` and `scripts/temp_baseline.R` → `data/checks/temp_baseline.txt`, its rule in that script's header (registered at 914259d6) and its runs in `planning/archive/2026-11-issue-213-*/`; the discharge forms from `scripts/temp_flow_inputs.R`, `scripts/temp_flow_recover.R` and `scripts/temp_flow.R` → `data/checks/temp_flow_*.txt`, rule registered at b71536b0, runs in `planning/archive/2026-12-issue-325-*/`

## The method

`wet_temp_fill()` writes daily mean water temperature as `W = S + u`.

- **`S` is air2stream run open-loop.** It uses the three-parameter form, ΔS = a1 + a2·A − a3·S, on daily air temperature, floored at 0 °C. It is fitted per station by least squares over the observed days, which is how air2stream is calibrated. On a long gap the fill falls back to `S`.
- **`u` is the departure from `S`.** It is an AR(1) process, u_t = ρ·u_{t−1} + b·ē_t + ε, run through a Kalman filter and RTS smoother.
  - Every observed day pins `u`, so the fill restarts from each observation.
  - The smoother also uses the observation at the far end of a gap, so the fill meets it without a jump.
  - The interval is the smoothed variance. It is narrow beside observations and widest mid-gap.
- **ē_t is the mean one-step departure error of the other stations in the same pool,** taken from a first fit with b = 0 and clipped at 4σ. `b` is fitted once at least 180 of the station's observed days have a peer error.
  - The recommended pool is the WSC sub-drainage (`substr(station_number, 1, 3)`).
  - The Skeena network model's shared weekly term was still correlated at about 0.9 over 300 km, so a basin-sized pool fits.

**Why `S + u` and not one recursion.** The first form, as planned, put the air2stream recursion itself in the Kalman state and fitted it by its one-step likelihood. That likelihood rewards persistence: a3 came out at 0.02–0.13, so the recursion drifted over a long gap. At the 18 08E stations with at least 1000 days, it only tied open-loop on a whole missing season (RMSE 1.28 vs 1.27 °C). Without peers it lost (1.69). Splitting `S`, fitted to the level, from `u`, fitted to persistence, gave 0.99 on the same holdouts.

**Guards found on real data:**
- A station reading a constant 4.0 °C (08LG048, 2024–2025, likely a stuck sensor) fitted σ ≈ 10⁻²¹⁶, and the smoother divided 0 by 0. Now ρ ≤ 0.999 and σ ≥ 0.01 °C.
- An air series with a hole longer than 3 days that overlaps a station's calendar leaves the station unfilled, with a warning.
- cd's daily cube covers −140.05 to −113.95 °E and 47.95 to 60.05 °N (read from its 2025 `tmean` file on 2026-12-03, cd 0.6.13). For a point outside it `cd_extract_daily()` warns and returns NA cells, so the validation drops each station whose air is all NA and names it.

## Held-out skill at the stations

Measured 2026-12-03 on the archive read that day (`scripts/temp_fill_validate.R` → `data/checks/temp_fill_validate.txt`), with the screen for days beside a gap (below) on, as `wet_temp_fill()` ships.

**Truth set:** 1,005 station-years at 258 stations in which 1 Mar – 30 Nov is observed, with no gap longer than 2 days. These are year-round ECCC gauges, mostly rivers, not seasonal creek loggers.

**Holdouts.** Each truth station-year was hidden in four shapes, one at a time, with its sub-drainage peers left in:
- the whole season;
- the shoulders (1 Mar – 15 May and 1 Oct – 30 Nov), which is what a seasonal logger misses;
- 30 days in July;
- 7 days in July.

The station was refitted without the hidden days; 3,787 holdouts were scored. Daily RMSE is on observed hidden days only. GSDD is `wet_temp_gsdd()` on the year with the fill in place, against the observed year.

**Methods compared:**
- `open`: S alone, the issue's baseline;
- `forward`: S plus the departure carried forward, b = 0;
- `smooth`: both ends of the gap, b = 0;
- `full`: `wet_temp_fill()`, with the screen;
- `linear`: a straight line across the gap.

| holdout | open | forward | smooth | full | linear | full 95 % coverage | GSDD MAE open → full (°C-days) |
|---|---|---|---|---|---|---|---|
| season (903) | 1.29 | 1.30 | 1.29 | **1.12** | — | 0.93 | 129 → 130 |
| shoulders (918) | 1.14 | 1.11 | 1.00 | **0.84** | — | 0.94 | 82 → 64 |
| 30 days (983) | 1.43 | 1.09 | 0.90 | **0.77** | 1.19 | 0.91 | 33 → 13 |
| 7 days (983) | 1.31 | 0.72 | 0.55 | **0.49** | 0.65 | 0.89 | 8.2 → 2.2 |

Mean daily RMSE is in °C. Each step adds something: the smoother on short gaps, and the peers on every shape. Open-loop runs cold in July and August (−0.59 and −0.33 °C); the fill takes that to −0.21 and −0.09.

**The pre-registered rule fails on whole seasons.** The rule, fixed before the first run, needed three things on the season holdout:
1. the median paired RMSE difference below 0: it is −0.16 °C, a pass;
2. full better in at least 60 % of station-years: it is 83 %, a pass;
3. a lower GSDD mean absolute error: 130.3 against open's 128.8 °C-days, a **fail**.

So, as the rule says: **for a whole missing season, the fill is closer day by day but its GSDD is no better than open-loop air2stream.** It ships for the short gaps and shoulders, where it wins on every measure. The GSDD loss is concentrated in the Peace (07E, 07F) and in 08F, 08G, 08L and 09A; in ten of the other eleven sub-drainages the fill's GSDD is better, and in 10A (one station, no peers) equal.

**A GSDD score has to use `wet_temp_gsdd()` itself.** The first run took it from `gsdd_vctr()` with `complete = FALSE`, which made the truth NA at 403 of 897 station-years, those still above 4 °C at the end of November, and wrongly said PASS.

**Intervals.** Coverage is 0.89–0.94 against a nominal 0.95. The interval is plug-in (no parameter uncertainty) and per day, so summing `t_lo_c` or `t_hi_c` does not bound GSDD.

**Peers.** A fitted peer in the same sub-sub-drainage observed that year is a proxy for one on the same stem. With one, 7-day RMSE is 0.48; without, 0.53. The gain from peers is not mainly from same-stem neighbours.

## Days beside a gap

The fill restarts from every observed day, so the last one before a gap sets where it begins, and a reading that is not water there (a logger lifted out of the stream, which the archive's −1…35 °C range cannot catch in summer) is carried into the gap. Simpson Creek at the mouth (08EE012) read 15.5 °C on 24 August 2020 after 9.6 °C the day before, with air steady and its 16 peers in 08E barely moved, and then stopped for a month; without a screen the fill entered the gap at 14.6 °C.

**How often** (`scripts/temp_edge_screen.R` → `data/checks/temp_edge_screen.txt`, rule-free, on the archive read 2026-12-03): 1,244 runs of at least 3 missing days inside the records of the 255 fitted stations, 2,064 edges with a testable change. A day's change in departure from open-loop air2stream, in its station's own spread, is beyond 4 on 6.1 % of days before a gap and 4.8 % after, against 2.7 % of other days: about twice the base rate, and concentrated (47 of 170 stations; 08JC002 alone 15 of its 70 edges).

**The screen.** Registered before any screened fill was scored, in `scripts/temp_edge_rule.R` at e9ed8b02 (the owner's constants): the last observed day before a gap of at least 3 days is tested by its change in departure from the day before, the first after it by its change into the next day; it is dropped when that change is beyond 4 of the station's spread (the scaled MAD of its other one-day changes) while the pool's peers observed on the same two days moved by a median of less than 1 of theirs. A day with no peer is kept. The flags come once from every station's first fit, the flagged stations are fitted again without those days, and each dropped day is filled with its gap where `from` and `to` reach it and returned as read where they do not. Amendment 1, dated in the rule file after the first scored run (from code review), keeps the days of a station the drop would leave short of `min_days`; on the archive it keeps none. `wet_temp_fill(screen = TRUE)` runs it, lists what it dropped in the attribute `screened`, and is held to the rule file's reference flagger by test.

**What it drops and what it costs.** On the stations' whole records it drops 63 days at 29 of 255 stations (08JC002 9, 08DB001 and 08MC018 6 each), Simpson Creek's 24 August 2020 among them, and not its neighbours. On the validation's holdouts, paired by station-year, the screen moves mean daily RMSE by −0.001, 0.000, +0.003 and +0.004 °C (season, shoulders, 30 days, 7 days) and GSDD mean absolute error by −0.22, −0.13, +0.17 and +0.03 °C-days, inside the registered margins of 0.01 °C and 1 °C-day on every shape, so it ships on by default. Its cost on clean gaps: it dropped a real reading beside the hidden days in 7 to 34 of the 903 to 983 station-years per shape, and the fill missed those readings by 1.1 to 1.9 °C on average.

The peer test assumes the pool's peers share the day's weather: two peers with independent noise can give a median z over 1 and keep a planted jump.

## GSDD against the Skeena network model

`hill_etal2025Spatialstream`: 17 stations, 2015–2024, a weekly Stan network model whose GSDD holds each day at its week's predicted mean and runs `gsdd_vctr(complete = TRUE)` on each calendar year. The comparison runs in steps that change one thing at a time:
- A: ours, `wet_temp_gsdd()` over Mar–Nov;
- B: ours under their rule;
- C: ours held at weekly means;
- D: theirs.

Of the days in the Mar–Nov windows, 36 % are filled, by the fill as it ships.

- **By site:** 16 of our 17 site means (C) lie in their 95 % intervals. The correlation is 0.996 and the mean |C − D| is 28 °C-days.
  - The GSDD rule moves the values +11.5 (A → B) and the weekly step −0.6 (B → C).
  - The one outside, 08EE012 (Simpson Creek at the mouth), is 108 above, 3 unscreened: its record begins in May 2016, and the screened refit carries its first departure back across all of 2015 (#336).
  - Neither window nor time step explains a difference; what is left is the models.
- **By year:** within ±40 °C-days in 2015–2018 and 2020–2022. Larger in three years:
  - **2024: +191, above their interval.** 95 % of our 2024 days are observed. Their GSDD comes from model estimates on every week, observed ones included (`predict()` in `predict-air2stream-gsdd.R`), so the difference is between those estimates and the 2024 observations.
  - **2023: −92, below their interval.** 79 % observed, so mostly the same comparison of estimates with observations, and **unresolved** for the filled fifth.
  - **2019: +80**, inside their interval.
  - 2015 (−19; −77 unscreened, through 08EE012) is 86 % filled, so it compares our fill with their model: **unresolved**.
  - C → D also carries their air (ERA5-Land hourly to weekly) and their observation snapshot (`realtime_raw_20250521`), which this does not separate.

## A station with no record: a whole station held out

**Verified:** 2026-12-15, and 2026-12-31 (kriging, below) · **Issues:** #213, #276 (rerun on the 2026-12-03 read: its rule's statistics and verdict unchanged), #223 (kriging) · HYDAT 2026-07-17, province run `768876badf`, frame `df0de9be8a`

**The answer.** Hide a station's whole record, predict its three air2stream parameters from its catchment, and run the model on its own air temperature. The best of three predictions misses a growing season's degree days by about 295 °C-days; the station's own parameters miss by 97, and the population's mean parameters by 413. Each is the mean, over 209 held-out stations, of the station's mean absolute GSDD error over its complete seasons. Catchment traits recover about a third of what a record gives, and the gap that is left, about 200 °C-days, is twice the width of the band the cutthroat thresholds turn on (800 to 900 degree days). Traits alone cannot place a reach on one side of that band.

**What was held out.** The 258 stations and 1,005 station-years of the fill's validation, less 49 stations:
- 18 with fewer than 365 observed days, which `wet_temp_fill()` does not fit;
- 19 that do not snap to the Freshwater Atlas within 10 % of their gross drainage area, or have none (lake and reservoir level gauges, diversions, small creeks);
- 10 with less than 95 % of the basin inside BC, where the trait grids end;
- 08LG048, whose sensor reads 4.0 °C on all 586 days;
- 07FA008, a 2024 station not in the pinned HYDAT release.

That leaves 209 stations and 889 station-years: 136 natural, 67 regulated and 6 unflagged in HYDAT; 135 headwater and 74 nested; 32 lake outlets; 96 with a glacier upstream.

**Three sit off the river's own line** (2026-12-19, #351, `data/checks/temp_baseline_own_line.txt`): 08KH006 and 08MH141 on side channels, 08NM050 on a 12 m connector. The snap matches upstream area, so their polygon and traits are the river's: at its own segment each trait differs by under 0.01 of a standard deviation, and no verdict changes. (08NM050 would join the lake outlets below, 408 °C-days at 32 becoming 398 at 33.) The flow published by default there (`pick`, routed PCIC) is not the river's; the water balance's is, within 1 % (#361).

**What is predicted.** Not `a1`, `a2`, `a3` themselves but the equilibrium intercept `a1 / a3`, the equilibrium slope `a2 / a3` and the response rate `a3` on the logit scale, turned back before the run. Three candidates:
- the population mean, which is what a model with no covariates gives a new site;
- a least-squares regression on eight traits: upstream means of elevation, easting, northing, the date half the snow has melted and peak snow water equivalent; log upstream area; and glacier cover and lake and reservoir cover as shares of upstream area;
- the inverse-distance mean of the 5 nearest stations in trait space (`wet_donor_mean()`), called the nearest-stations mean below.

**Two pools.** In blocked cross-validation the stations of one WSC sub-sub-drainage are held out together. The leak-free pool also removes every station upstream or downstream of the held-out one, 461 pairs that blocked cross-validation leaves in training, at 97 of the stations.

**The rule, fixed before any score** (header of `scripts/temp_baseline.R`; thresholds the owner's). The population mean is the baseline unless a trait candidate beats it by at least 10 °C-days in both pools. The baseline is close to the own-parameter benchmark when within 50 °C-days of it in both pools, half the width of the cutthroat band.

| | GSDD error, blocked | GSDD error, leak-free | daily RMSE, blocked | daily RMSE, leak-free |
|---|---|---|---|---|
| own parameters (the benchmark) | 97.5 | | 1.25 | |
| population mean | 412.8 | 414.1 | 2.38 | 2.39 |
| regression on traits | **293.9** | **298.0** | 1.94 | 1.96 |
| nearest-stations mean | 308.2 | 319.7 | 1.94 | 2.07 |
| regression, and kriging on the stream network (#223) | 289.8 | 296.9 | 1.92 | 1.97 |

GSDD error is as above, in °C-days; daily RMSE is the mean over station-years, in °C, on the observed days of 1 March to 30 November.

**The rule's outcome.** Baseline: regression. It and the nearest-stations mean both beat the population mean by more than 10 °C-days in both pools, and the regression has the lower leak-free score. Its gap to the benchmark is 196.4 °C-days blocked and 200.5 leak-free, about twice the benchmark's own error: **not close**. Kriging came later and is set beside the baseline, never in its place (rule 4): it is 4.1 °C-days under the regression blocked and 1.1 leak-free ("Kriging on the stream network", below).

**What the scores show.**
- **The traits carry about a third of the signal.** Held out, the regression explains 30 % of the variance in the equilibrium intercept, 33 % in the slope and 19 % in the response rate (leak-free). The population mean also runs cold, by 118 to 122 °C-days on average; the regression's mean error is within 8.
- **Neighbours on the same stream help the nearest-stations mean more than the regression.** Removing them costs the nearest-stations mean 11.5 °C-days and the regression 4.1.
- **Lake outlets are where traits fail.** At the 32 lake outlets the regression misses by 408 °C-days leak-free, against 278 elsewhere; the benchmark is the same at both (102 and 97). Lake cover as a share of the basin does not capture a lake at the gauge.
- **Regulated stations are worse** (376 against 260 at natural ones, benchmarks alike); **glacier-fed stations are not** (267 against 324 without a glacier, though their benchmark is worse, 111 against 86).
- **By sub-drainage** the regression's leak-free error runs from 159 (08O, 3 stations) to 398 (08J, 9). In 07F (7 stations) and 08G (16) it loses to the population mean: 344 against 145, and 326 against 291.

**Beside the hidden-season score above.** On the 822 station-years both score, the station's own parameters miss GSDD by 119 °C-days when fitted to the whole record and by 130 when that season is hidden (means over station-years). So the benchmark here is in-sample by about 11 °C-days.

**Recovery, run first** (`data/checks/temp_baseline_recover.txt`). Parameters were simulated on the real traits, folds and network, from known trait relationships plus a network-shared part plus noise, 1,600 times.
- The regression is unbiased and its error reaches the floor the simulation set (1.286 against 1.246 for the intercept, leak-free). In the leak-free pool the nearest-stations mean is biased by 2 to 5 % of each parameter's spread (0.5 to 4 % in blocked cross-validation), and the population mean by under 1 % in both. Each candidate's 90 % interval holds the simulated value 89.6 to 90.2 % of the time.
- Replacing only the held-out station's network part changes no candidate's leak-free error (largest |z| 1.0, in Monte Carlo standard errors). The same test on three pools known to leak (blocked cross-validation, and pools that remove only upstream or only downstream neighbours) shows the nearest-stations mean using its neighbours (z −4.1 to −8.5), so the check can fail. It rests on that candidate: the regression shows the blocked leak only faintly.
- End to end on five simulated sets, through the fit and the GSDD scoring, the refit returns the simulated parameters to about a tenth of their spread at the median station.
- The simulation gives each departure its observed spread: drawn from a fitted `rho` at or above 0.99 (19 stations) it runs to 17.8 °C where the observed one is at most 3.1, the refit sends `a3` toward 0, and one such station ruins a mean or a regression. The real fits hold no such station, but `a1 / a3` is fragile wherever `a3` is poorly identified.

**On the real fits each candidate's interval holds the station's own parameters** 87 to 94 % of the time at a nominal 90 %. The intervals stop at the parameters: none is carried to daily temperature or GSDD.

**Limits.**
- The stations are gauges, mostly rivers (the logger sites are below), and the 49 dropped are not a random draw: lake-level gauges, small creeks and transboundary rivers are under-represented.
- The simulation tests the path, not the size: it draws the three parameters independently, though at the real fits the intercept and slope offset each other (correlation −0.49).

### Kriging on the stream network: what a station's neighbours add

**Verified:** 2026-12-31 · **Issues:** #223, #239 · **Produced by:** `scripts/temp_kriging_network.R` → `data/checks/temp_kriging_network.txt`, `scripts/temp_kriging_recover.R` → `data/checks/temp_kriging_recover.txt` and `scripts/temp_kriging.R` → `data/checks/temp_kriging.txt`; the rule in `scripts/temp_kriging_rule.R`, registered at c8a2739d before any station's own parameters were predicted with a network part

**Very little, where the stations close by are hidden too.** The regression on traits misses a season's degree days by 293.9 °C-days blocked and 298.0 leak-free. With the stations around the held-out one weighted by their distance along the stream, it is 289.8 and 296.9. A 90 % interval on that gain, from resampling the stations, runs from 0.7 worse to 9.1 better blocked, and from 3.3 worse to 5.7 better leak-free. Kriging is the better of the two at 104 of the 209 stations in each pool. The gap to a station's own parameters stays at 192 and 199 °C-days.

**What was fitted.** Each of the three transformed parameters on its own, with `SSN2::ssn_lm()`: the eight traits, plus a covariance that falls off exponentially with distance along the stream, up- or downstream (tail-down), and a nugget. Stations that share no outlet do not covary. The network is one SSN object over the 44 outlets that hold a station, each outlet's tree a network of its own: 185 stations share a network with another and 24 are alone on theirs. SSN2's search can stop on a poor fit and report that it converged, so each fit is the best of four starts.

**What the neighbours are worth, by pool.** Leaving out the stations up- and downstream costs the kriging 7.1 °C-days and the regression 4.1.

**The intercept and slope do vary along the stream; the response rate may not.** Fitted on every station, the network carries 53 % of what the traits leave in the equilibrium intercept and 52 % in the slope, and its correlation falls to 0.37 over 46 and 31 km. The response rate's share, 20 %, is about what a fit gives on simulated stations with no network part (a median of 24 %).

**The holdout hides the near stations with the one it predicts.** On the whole frame the nearest station on the same network is a median 30 km away, and 112 stations have one within 43 km. A fold holds a sub-sub-drainage, so it takes most of those out together:

| | a training station on its network | median distance to the nearest | within 43 km |
|---|---|---|---|
| every other station | 185 of 209 | 30 km | 112 |
| blocked | 137 | 109 km | 13 |
| leak-free | 134 | 125 km | 7 |

These are from the network's distances and the frame's folds (`planning/archive/2026-12-issue-239-*/findings.md`). So the scores say what the network adds in a drainage with no station, and not what a station a few kilometres away would.

**By group** (deciding nothing), leak-free:

| | stations | regression | kriging |
|---|---|---|---|
| another station on its network | 185 | 304.2 | 303.4 |
| alone on its network | 24 | 249.8 | 247.1 |
| lake outlets | 32 | 407.5 | 396.3 |
| not a lake outlet | 177 | 278.2 | 279.0 |
| natural | 136 | 260.3 | 260.6 |
| regulated | 67 | 375.5 | 372.9 |
| a glacier upstream | 96 | 267.2 | 265.9 |
| none | 113 | 324.2 | 323.3 |

**Recovery, run first.** On simulated stations, 50 to 200 sets of each of three truths, it passed its three checks and no fit failed.
- The leak-free pool shows no leak, simulated or worked out from each fit's weights, and no leak-free fit changes when the values it leaves out do. In three pools known to leak, the leak worked out from the weights is 0.9 to 1.9 % of the variance the traits leave, 29 to 41 standard errors from 0. That is too small to see between simulated sets, which is why it is worked out.
- Where a network part is there (half of what the traits leave, a correlation of 0.5 at 30 km), the kriging finds it: its squared error is 0.7 to 0.8 % of that variance under the regression's in blocked cross-validation. Where none is there, fitting one costs 0.4 to 0.7 %. So on these stations a network as strong as the simulated one is worth about what fitting an absent one costs, and a small gain here is what a real network would give.

**What it does not say.**
- What the network is worth beside a station: both pools hide the close ones.
- What it adds outside the gauge network. The logger sites are a second pool (#411).
- What a joint model of the weekly or daily series would gain (#217). Kriging here moves three parameters, not the days.

### The logger sites: places outside the gauge network

**Verified:** 2026-12-17 · **Issues:** #253, #295 · **Produced by:** `scripts/temp_baseline_loggers.R` → `data/checks/temp_baseline_loggers.txt`, its rule in `scripts/temp_baseline_loggers_rule.R` (registered at 20845f71, before any logger site was scored)

**The gauge score holds there, narrowly.** The gauge-trained candidates predicted the Nechako and Upper Bulkley logger sites, which never train. The regression misses GSDD by 245.9 °C-days blocked and 250.4 leak-free, 48.0 and 47.5 less than at the gauges; the registered margin is 50 either way, in both pools. A 90 % interval from resampling the sites runs from 88 to 8 less (blocked), so other sites could have fallen outside the margin, on the side of a smaller miss.

| | blocked | leak-free |
|---|---|---|
| own parameters | 90.3 | |
| population mean | 327.9 | 333.5 |
| regression on traits | 245.9 | 250.4 |
| nearest-stations mean | 245.1 | 245.0 |

**Scored:** 28 of 50 sites, on 62 complete seasons. Six sites could not be placed on a stream (four of them lake sites), two sit beside a gauge already in the frame, and 14 have no complete season.

**What it does not show.**
- **Small streams.** No placed site is on stream order 1 or 2; the scored basins run from 16 to 47,000 km², and the regression's miss does not rank by size: 279, 218 and 242 from the smallest third to the largest blocked, 265, 216 and 269 leak-free.
- **Other regions.** The sites are in two basins, several on one river.
- **A better baseline.** Read on these sites alone the gauge rule would name the nearest-stations mean, by under 6 °C-days; the baseline stays the gauges' regression, and it is still not close to a site's own parameters.

For 17 of the 28 the nearest gauge the baseline trains on is neither upstream nor downstream of the site, nor on its watershed.

## Does discharge explain the miss? air2stream's flow forms at the gauges

**Not by enough to change the form.** Held out a year at a time at 133 stations, the best form with flow beats the best form without it by 0.7 °C-days of GSDD error on measured flow, and loses by 5.4 or more on modelled flow. The rule asked for 10 on both, so the reach model (#214) starts from the three-parameter form `wet_temp_fill()` already fits (`data/checks/temp_flow_20260717.txt`).

**The forms** are air2stream's five (Toffolon and Piccolroaz 2015, eqs. 7–9 and Table 2), with θ = Q/Q̄ the discharge over its mean and δ = θ^a4: dW/dt = (1/δ){a1 + a2·A − a3·W + θ[a5 + a6·cos(2π(t/ty − a7)) − a8·W]}. Two have no flow: `a2s_3`, the fill's, and `a2s_5`, which adds the seasonal term. Three have flow: `a2s_4` (δ only), `a2s_7` (θ only) and `a2s_8` (both).

**The test**, registered before any fit (header of `scripts/temp_flow.R`, at b71536b0). Each truth year's 1 March – 30 November is hidden, every form is refitted on the station's other days and the hidden season is scored, as the fill's own season holdout is. The statistic is the baseline's: the mean over stations of each station's mean absolute GSDD error. A flow form had to beat the better of `a2s_3` and `a2s_5` by 10, so the seasonal term cannot take credit for flow. Flow comes in three versions:
- the gauge's measured daily flow;
- its day-of-year normal, which separates what losing year-to-year flow costs;
- the published `segment_daily` normal at its segment. At three water-balance calibration gauges the balance's days are rebuilt from the fit's held-out shares and shape, since the published days there are the gauge's own.

| GSDD MAE, °C-days, held out | none | measured | gauge normal | segment (pick) |
|---|---|---|---|---|
| `a2s_3` | 131.4 | | | |
| `a2s_5` | 126.0 | | | |
| `a2s_4` | | 128.3 | 132.6 | 134.3 |
| `a2s_7` | | 128.5 | 130.6 | 131.5 |
| `a2s_8` | | 125.3 | 130.3 | 132.1 |

**What flow does do.**
- It improves the days more than the season's total: daily RMSE falls from 1.30 °C (`a2s_3`) to 1.12 (`a2s_8`, measured), while GSDD error falls 6.
- Most of its in-sample gain does not survive a held-out year. Fitted to the whole record, `a2s_8` on measured flow misses by 101.4 against `a2s_3`'s 116.8 on the same years. Held out, the gap is 6.
- A normal carries little of it. On the gauge's own normal or the segment's pick, every flow form scores between 130.3 and 134.3, within 3 of `a2s_3`'s 131.4 either side and worse than `a2s_5`.
- By group (deciding nothing): where any glacier lies upstream, the forms with θ help on measured flow (`a2s_8` 128.4 and `a2s_7` 131.9 against `a2s_5`'s 135.7, 70 stations), and `a2s_4` does not (142.6). At lake outlets (`a2s_8` 155.2 against 125.9, 19 stations) and regulated rivers (140.3 against 133.3, 43), every flow form on measured flow does worse.

**Checks.**
- In sample, `a2s_3` reproduces the whole-station baseline's benchmark, 97.5 on its 889 truth years.
- The runs read the baseline's earlier frame, `edfbc29809`, and the archive as read on 2026-10-07 with air from cd 0.6.1. #276's frame above, `df0de9be8a`, holds the same stations, truth years and own `a1`–`a3` (`planning/archive/2026-12-issue-294-*/README.md`), so these scores stand beside its benchmark. The three reports are that run's record, on `wet_station_daily()` as at v0.16.1; its edits since (#341) stale the run's inputs key and change no number here, and the scripts are not set up to rerun on the newer frame.
- Held out, `a2s_3` equals the fill's hidden-season open loop, as scored on that October read, to 0.1 in the mean (131.6 and 131.6). Single years differ by up to 1.5 °C-days, because the two score a season's missing days differently.
- The recovery (`data/checks/temp_flow_recover.txt`) simulated 30 stations on their real air and flow. It found flow where it drove the water (by 23.0), found none where it did not, and credited a seasonal truth to `a2s_5`.

**Limits.**
- At the three gauges off the river's own line (above, #351), the pick, routed PCIC, is not the river's flow (#361); the measured flow is the gauge's own.
- 780 station-years at 133 stations are read. A station whose record is little more than its truth year leaves under 365 days once that season is hidden, and drops out (59 years).
- The seasonal form beats the three-parameter one by 5.3 held out, under the 10 that would move the reach model to it.
- Step 3 of #325, the discharge form's parameters predicted from traits, was to run only if flow helped; it does not, so it is not done.

## The seasonal form at a station with no record

**Verified:** 2026-12-28 · **Issues:** #331 (from #342; its hint came from #325, above) · **Produced by:** `scripts/temp_seasonal_recover.R` → `data/checks/temp_seasonal_recover.txt`, then `scripts/temp_seasonal.R` → `data/checks/temp_seasonal.txt`; the rule in `scripts/temp_seasonal_rule.R`, registered at 8d7ac6f4 · frame `df0de9be8a`

**Not taken where glaciers feed the stream.** With its parameters predicted from catchment traits, air2stream's seasonal form (`a2s_5`) beats the three-parameter form (`a2s_3`) by 5.2 °C-days of GSDD error (blocked) and 4.6 (leak-free) at the 52 stations with at least 1 % glacier cover upstream. The rule asked for 10 in both pools. The reach model starts from the three-parameter form there, as it does everywhere else.

| GSDD error, °C-days | stations | own parameters | predicted, blocked | predicted, leak-free |
|---|---|---|---|---|
| glacier cover 1 % or more: three-parameter | 52 | 116.2 | 245.0 | 252.3 |
| glacier cover 1 % or more: seasonal | 52 | 98.6 | 239.8 | 247.7 |
| every other station: three-parameter | 157 | 91.3 | 310.0 | 313.1 |
| every other station: seasonal | 157 | 84.0 | 294.1 | 297.5 |

**The test.** Each station's own fit of each form gives its parameters; the baseline's regression on its eight traits predicts them at stations held out, in the baseline's two pools. The seasonal term is predicted as two parts of its swing at equilibrium (its cosine and sine), so a swing of zero needs no phase. The group and the margin are the owner's, and only the group could adopt the form.

**What the scores show.**
- **The glacier stations cannot settle it.** A 90 % interval over resampled stations runs from −26 to 32 °C-days (blocked). At the 40 natural stations among them the seasonal form is worse, by 9.7 blocked and 6.4 leak-free.
- **With two stations' fits out of the training, the gain outside the group falls under the margin.** At the 157 other stations the gain is 15.9 blocked and 15.6 leak-free (interval 4 to 27), over the margin. The interval holds the training set fixed, and two stations in it, 08HA002 and 08MH149, have fitted swings of 29.5 and 19.0 °C where the next largest is 8.8 and the median 2.6. With the two left out of both forms' training, and every station still scored, the gain is 9.3 and 9.0; left out of the seasonal form's alone it is 7.3 and 6.7. At the 96 natural stations it goes from 10.8 and 10.4 to 3.3 and 2.8, or −1.3 and −2.0. The group's stays under the margin both ways (1.1 and 4.8, or 5.3 and 9.5). The rule did not let the other stations adopt the form, because #325 had already settled the reach model's form, on 133 gauges taken together and their own fits, and #401 asks whether a test on data not yet scored is worth making.
- **The days do not improve with the season in the group.** Averaged over stations, as the GSDD error is, daily RMSE is worse for the seasonal form in the group by 0.06 to 0.07 °C and better outside it by 0.01 to 0.02. The report's tables average it over station-years, where it is worse in both, by 0.01 to 0.05.
- **The swing is hard to predict.** The regression explains 11 % of the variance of the swing's cosine part held out and none of its sine part (blocked). It explains 4 % of the seasonal form's equilibrium intercept against 33 % of the three-parameter form's, mostly for the same two stations: 29 % against 33 % without them. The swing is as large outside the group as in it: a median of 2.6 °C in both.

**Recovery, run first.** All 209 stations were simulated once on their own air from known parameters. With no seasonal term the rule did not take the form in the group; with a swing of 6 or 3 °C in the group alone it did, and at 1.5 it did not. That is one draw, and at 3 °C the gain's standard error is 8.5 °C-days where the real scores' is 17.7, so a true swing of 3 °C could still have been missed. The recovery's checks also ask that the form is not taken outside the group, which the rule makes certain, so they show nothing there. A swing in the group alone gave the *other* stations a gain (11 at 3 °C, 25 to 26 at 6), because one regression trains on every station and the three-parameter form's parameters are bent by the group's: a gain outside the group is not proof of a seasonal signal there.

**Limits.**
- Before the recovery had passed, a trial of the script scored 29 of the real station-years to find bugs. The rule was registered before it and nothing in the rule or the recovery's settings changed after.
- The logger sites were not scored: their rule fixes its inputs.
- The scores without the two fits were made after the scores were seen, in review (`scripts/temp_holdout_sensitivity.R` → `data/checks/temp_holdout_sensitivity.txt`). They bound what the gains show and are not a test.

## Groundwater as a ninth trait

**Verified:** 2026-12-28 · **Issues:** #333 (from #342) · **Produced by:** `scripts/temp_trait_candidates.R` → `data/checks/temp_trait_candidates.txt`; the rule in `scripts/temp_trait_candidates_rule.R`, registered at 672d2980 after the seasonal form's scores and before any candidate entered a fit · frame `df0de9be8a`, HYDAT 2026-07-17, discharge build digest 1ae9e657

**Neither measure passes.** Added to the baseline's eight traits, a gauge's own baseflow index and the published low-flow share change the held-out GSDD error by under 1 °C-day. The rule asked for a gain of 10 in both pools.

| | stations | eight traits, blocked / leak-free | with the measure | gain | 90 % interval, blocked |
|---|---|---|---|---|---|
| the gauge's baseflow index | 188 | 289.3 / 292.5 | 290.3 / 293.4 | −0.9 / −0.9 | −8 to 7 |
| the published low-flow share | 207 | 295.9 / 300.1 | 295.1 / 299.3 | 0.8 / 0.8 | −6 to 8 |

GSDD error in °C-days, the regression's, as in the whole-station holdout above; each row's two arms are fitted on the same stations.

**What it means for the reach model.** Neither enters it. The baseflow index reads the gauge's own record, and a modelled index is not expected to do better, so carrying one to reaches is not worth building for this regression. The mapped measures below were not tested, and the owner's gate was to compute one only if a flow-based one passed; nor is a groundwater term in the equation pursued (#333). The result does not show that groundwater has no effect on these streams:
- **The filter's slow flow is not groundwater alone.** The eight traits already explain 75 % of the index's variance: it follows basin size (correlation 0.72) and lake cover (0.55). What is left after them does not lower the error over the 188 gauges.
- **At the 128 natural gauges the index gains 7.5 blocked and 7.2 leak-free** (interval −0 to 16), under the margin and read after the fact. A dam changes a river's slow flow for other reasons.
- **The low-flow share is a model's, and mostly winter's.** Its lowest month falls between December and April at 156 of the 207 stations and in August or September at 47.
- **At three gauges the low-flow share is not the river's.** The frame's segments of 08KH006, 08MH141 and 08NM050 are side channels or a connector, where routed PCIC's flow is not the river's (#351, above). With the river's own segment at the three the gain is 0.5 in both pools, not 0.8 (`data/checks/temp_holdout_sensitivity.txt`).
- **The test sees only a large effect.** A planted column that lifted the explained variance of the equilibrium intercept from 0.33 to 0.57 held out gained 13 to 15 and passed; a column of noise gained nothing.
- **The gauges are not chosen for groundwater.** None was checked for being spring-fed, and most are on rivers.

**The candidates, read before any was tested.** What each measures, and what it cannot tell apart; nothing but listings and metadata was fetched.

| candidate | what it is | what it cannot tell from groundwater | stations of the 209 with it | resolution | terms and access |
|---|---|---|---|---|---|
| the gauge's baseflow index | slow flow over total flow, from filtering the gauge's own HYDAT days | snowmelt, glacier melt, lake storage, a dam's releases | 188 (at least 5 complete years; 196 have any flow) | the gauge's whole basin; exists at gauges only | HYDAT, already pinned here |
| the published low-flow share | the lowest monthly mean over the annual mean, from routed PCIC's published 1981–2010 months | the same, and it is a model's flow, not a measured one | 207 (none at 10AC005 and 10CD004, in the far north) | the segment | published by wet |
| PCIC's gridded baseflow share | VIC-GL's `BASEFLOW` over `BASEFLOW` + `RUNOFF`, accumulated upstream | how the model splits its soil water, which is set by calibration | 132 at most (Fraser 70, Columbia 45, Peace 17) | 1/16° | PCIC's robots.txt disallows the path; read only under the paced reader |
| the province's mapped aquifers | 1,166 polygons of developed aquifers (`WHSE_WATER_MANAGEMENT.GW_AQUIFERS_CLASSIFICATION_SVW`) | an aquifer nobody has drilled from no aquifer: only developed ones are mapped | not counted: the layer was not fetched | polygons from geology, hydrology and topography | Open Government Licence - British Columbia; the WFS host serves no robots.txt |
| permeability, GLHYMPS 2.0 | the permeability of the ground at and near the surface, from geological maps (doi 10.5683/SP2/TTJNIU) | whether there is water to move, and where it comes out | all, by its global extent | geological map polygons | CC BY 4.0; one zip of 2.6 GB; the host's robots.txt does not allow its metadata API |

The first two were tested (the owner's choice, 2026-12-28): they need no new download, and the first reads the gauge's own flow, which no modelled baseflow index is expected to better. The mapped ones were to be computed only if either passed, so they are not.

## Trained on every station we can use: which model, and what PSF's stations add

**Verified:** 2027-01-02 · **Issues:** #428 · **Produced by:** `scripts/temp_retrain_inputs.R` → `data/checks/temp_retrain_inputs.txt` and `scripts/temp_retrain.R` → `data/checks/temp_retrain.txt`; the rule in `scripts/temp_retrain_rule.R`, registered at 04f087fb before either model met the new stations, its Amendment 1 at ad58f050 before any score

**air2stream stays the model for a stream with no record, now trained on 631 stations instead of 209.** At a place hidden with its whole drainage it misses a growing season's degree days by 307 °C-days on average: 306 on rivers and 314 on small creeks (stream orders 1 and 2). The Pacific Salmon Foundation (PSF) Stream Temperature Database is what brings the creeks that close. Without its stations the miss on creeks is 347.

| mean miss in degree days, °C-days, blocked / leak-free | sites | air2stream, our stations | air2stream, PSF's too | simpler model, our stations | simpler model, PSF's too | own fit |
|---|---|---|---|---|---|---|
| all | 474 | 312.9 / 316.9 | **307.1 / 307.6** | 322.8 / 324.8 | 310.9 / 312.1 | 90.4 |
| rivers | 403 | 307.0 / 311.7 | **305.9 / 306.4** | 298.8 / 301.1 | 306.6 / 308.1 | 94.5 |
| small creeks | 71 | 346.5 / 346.7 | **314.1 / 314.1** | 459.0 / 459.1 | 335.2 / 334.6 | 67.4 |
| each drainage group counted once | 73 groups | 263.4 / 269.3 | **269.0 / 270.3** | 274.1 / 274.9 | 302.7 / 307.5 | 97.5 |

Each number is the mean over sites of a site's mean absolute error over its seasons. Blocked hides the site's drainage group, leak-free hides every site connected to it as well. "Own fit" is air2stream with parameters fitted to the site's own record, which a place with no record does not have.

**The two models.** air2stream is the baseline above, its three parameters predicted from eight catchment traits. The simpler model is one regression on days (`mgcv::bam()`): smooth terms for the last 7 and 30 days of air, the day of year, the same eight traits and where the basin is. It was written down whole with the rule and not tuned.

**How the choice fell.** The rule let the simpler model replace air2stream only if it missed by at least 10 °C-days less, counted by site and by drainage group, both ways of hiding, and was not 10 worse on either class of stream. It misses by 4 more by site, 34 to 37 more by drainage group, and 21 more on small creeks. By site the two are close: a 90 % interval on that difference, from resampling drainage groups, runs from 17 less to 24 more.

**What PSF's stations change.**
- **Small creeks gain.** air2stream's miss falls by 32 °C-days (90 % interval 4 to 51 blocked), and 69 % of the creeks do better. Nearly all the creeks tested are PSF's, so without them there would be almost nothing to test on either.
- **The sites we already hold do not.** There the change is 4 worse blocked and 2 better leak-free, with intervals of about 15 to 20 either way. At the 209 gauges alone it is 10 and 4 worse.
- **The simpler model gains most on creeks and loses on our sites.** With PSF's stations its miss falls by 124 on creeks, though the interval takes in no gain, and rises by about 30 at the sites we hold. Trained on our stations alone it misses by less than air2stream at the 209 gauges (282 against 294 blocked), which decides nothing under the rule.

**What the small-creek number rests on.**
- **Two drainages.** 54 of the 71 creeks are in two drainage groups. At the 17 elsewhere air2stream misses by 436 °C-days, so 314 is not a figure for creeks across BC.
- **The smallest basins are worst.** Under 5 km² the miss is 344, against 254 over 1,000 km².

**What it does not say.**
- **It is not close to a record.** A station's own fit misses by 90. Predicted from traits it is more than three times that.
- **A station nearby does not help.** With one left in the training within 10 km the miss is 322, and with none within 50 km it is 270 or less: the model takes nothing from a neighbour but its part in the regression.
- **The places are where people put sensors.** They are not a random draw of BC's streams.
- **2026 was not read.** It is kept for the seasonal form's test (#401).
- **Two Nechako loggers share 170 days.** NHG_01FW011 and NHG_01FW013, about 100 km apart, hold the same daily means from 2023-06-28 to 2024-01-26, and which one they belong to is not known. One of the 474 test sites is touched, outside its scored season, and every run alike.

**Before any score**, the run gave the baseline's 293.9 and 298.0 again from its 209 gauges alone, and at four hidden sites, two small creeks and two rivers, no prediction moved when the days hidden with the site did. With one neighbour left in on purpose, both models' predictions moved in all 16 cases.

**Who trains.** 286 of the 353 sites we hold: the 209 gauges, 33 more gauges and all 44 placed loggers; nine gauges were placed by the stream of their name. 345 of PSF's stations: those at a place we do not hold, with neither their place nor their clock in doubt, all eight traits over at least 95 % of their basin, and a year of days. PSF's database also fills 81,012 days at 140 of our gauges, which train and are never scored. No PSF station is named or placed here, and the fitted models are kept with the caches.

**Credit.** Porter, M., Bayly, M., Robinne, F.-N., Bryan, K., Belton, K., Peacock, S., Connors, K. and Honka, L. (2027). Pacific Salmon Foundation Stream Temperature Database, Version 1.0. Pacific Salmon Foundation and M.J. Bayly Analytics Ltd. https://streamtemperature.psf-staging.ca, accessed 2027-01-01. The records used were collected by the Government of British Columbia, Fisheries and Oceans Canada, the BC Conservation Foundation, Resilient Waters, Living Lakes Canada, the Elk River Watershed Alliance, the Slocan River Stewardship Society, Environment and Climate Change Canada, the Friends of the Lardeau River, the Pacific Salmon Commission, the Slocan Lake Research Centre and the Slocan River Streamkeepers Society.

## Using it

- **Seasonal loggers** need `from` and `to` over the growing season, such as `from = "YYYY-03-01"`, `to = "YYYY-11-30"`. Shoulder fills are anchored on one side only. That is the `shoulders` holdout: 0.84 °C, with GSDD within 64 °C-days on average.
- **A whole missing season** is better left to open-loop for GSDD: the fill is no better there.
- `wet_temp_gsdd()` uses gsdd's defaults: Mar–Nov, 5/4 °C, a 7-day mean, and `complete = TRUE` inside `gsdd::gsdd()`. A season cut by a missing day is NA.

## Not done

- No hierarchical fit: each station is alone, and a sparse one is fitted only from 365 observed days.
- No seasonal hysteresis term. The monthly bias above is small enough not to need one at the gauges, air2stream's seasonal form beats the three-parameter one by 5.3 °C-days held out, under the margin that would adopt it (#325), and with its parameters predicted from traits it is not taken where glaciers feed the stream (#331).
- The fill's validation is at ECCC gauges only; loggers were held out of the whole-station tests alone.
- The interval has no parameter uncertainty.
- At a station with no record: no joint network model of the series (#217; kriging the three parameters adds little in a drainage with no station, #223), no interval on GSDD, and on stream orders 1 and 2 a test that rests on two drainages (#428).
- No groundwater trait: neither measure tested helps the baseline (#333). No floodplain trait: the published floodplain layers cover the whole basin of 40 of the 209 stations, and the rule needs 100 (#332).
- No discharge in the model: air2stream's flow forms do not beat it by the registered margin at the gauges (#325), so neither the fill nor the baseline takes flow.
