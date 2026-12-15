## Outcome

The article "Stream Temperature per Segment: How We Get There" now says what `wet` gives and what is built: it opens on temperature at a few hundred stations, names the small-stream logger series in the upper Bulkley and the Nechako, marks catchment traits, air temperature at every reach and the baseline in place in its chain, adds discharge at every reach as an input to the network model (read with `wet_segment_daily()`, the mean discharge on each day of the year), says from the two reports how the Nechako network model used discharge and why the Skeena one did not, and quotes the baseline's errors from its tracked report (own parameters about 100, catchment traits about 295, the average of all stations about 415 degree days, 209 stations). The data script reads those figures into the bundle; nothing else in the bundle moved. Review found that the approved text's "a second pool to test on" for the loggers, in the small-streams bullet, did not hold: the sentence was cut and the placement measured (below).

## Measurement

- Logger sites by Freshwater Atlas stream order (both placement files joined to `fwa_stream_networks_sp`, 2026-12-15): of 45 placed sites, 2 are on order 1 or 2, 8 on order 3 or 4, 35 on order 5 to 8. So the logger series do not cover small streams any better than the federal gauges; the claim came from issue bodies, not from the placement. Recorded in `research/temperature_network_model.md`, "What the holdout cannot say".
- Body prose: 1,199 words before, 1,338 after; the cap went from 1,200 to 1,350 for the approved text.
- The baseline's figures rounded to 5 (97.5, 293.9, 412.8 blocked; 298.0 and 414.1 leak-free): 100, 295, 415. The approved 413 was the blocked figure to the unit; one rule over all three gives 415, which holds for both pools.

## Evidence

`data/logs/326/temperature_vignette_data*` (the bundle rebuild, in the main checkout).

Closed by: the pull request for branch 326-temperature-article-status
