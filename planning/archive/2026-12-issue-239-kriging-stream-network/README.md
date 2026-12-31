# Kriging on the stream network (#239, move 23, carrying #223)

## Outcome

air2stream's three parameters were kriged along the stream network at the whole-station baseline's 209 held-out stations, beside its regression on catchment traits. The network adds little there: 4.1 °C-days of growing-season degree days in blocked cross-validation and 1.1 leak-free, both within noise. The holdout hides a station's near neighbours with it, so this is the answer for a drainage with no station, and not for a reach a few kilometres from one. Built on the way: one SSN object over the 44 outlets that hold a station, a fit that keeps the best of four starts because SSN2 can stop on a poor one and report that it converged, and a leak check worked out from each fit's weights. The findings are in `research/station_temperature_fill.md`, "Kriging on the stream network".

## Measurement

- **Scores** (GSDD mean absolute error by station, °C-days; `data/checks/temp_kriging.txt`): kriging 289.8 blocked and 296.9 leak-free, the regression 293.9 and 298.0, a station's own parameters 97.5. A 90 % interval on the gain: −0.7 to 9.1 and −3.3 to 5.7. Kriging is the better at 104 of 209 stations in each pool.
- **Recovery** (`data/checks/temp_kriging_recover.txt`; 50, 200 and 50 sets): passed its three lines, no fit failed, 32.7 hours on a busy machine. The expected leak is −0.9 to −1.9 % of the variance the traits leave in the pools known to leak and 0 in the leak-free one. A network that is there gains 0.7 to 0.8 % of that variance, and fitting one that is not costs 0.4 to 0.7 %.
- **Network** (`data/checks/temp_kriging_network.txt`): 49,076 lines, 44 outlets, 640 connected pairs, built two times from scratch and identical.
- **SSN2's own start** fell more than 0.5 log-likelihood units short of the best of 19 in 35 of 126 simulated fits, by 5.1 at worst; the four starts registered fell at most 0.4 short.

**Wrong turns.**
- The first pilot fitted from one start and understated the network. Stopped, no number of it used.
- The leak check's ability to fail was to be shown by simulation. The pilot showed it would take 1,500 to 6,000 sets, so the owner chose to have it worked out from the weights. The question put to them said the simulated check would still see a leak through the fitted covariance alone; at 50 sets it would not, and an exact check was added for it.
- The first write-up said the gauges are far apart. They are not (a median 30 km to the nearest on the network): the folds hide the near ones.

## Evidence

Run logs under `data/logs/239/` in the main checkout: `network_build_*`, `pilot_*`, `recover_*`, `score_*`, and the probes `exact*.R`, `starts*.R` and `nearest_training.R`. Nine review rounds, `review-round*.md` here; the ninth read the merge of v0.18.0.

## Owed

- Tick the roadmap's line "Kriging on the network" in #214's body once the pull request has merged

Filed from this work: #411 (the logger sites, and what a close neighbour is worth), #412 (an SSN object per region), #413 (the article's revision).

Closed by: the pull request for branch 239-backlog-move-23-kriging-on-the-stream-ne
