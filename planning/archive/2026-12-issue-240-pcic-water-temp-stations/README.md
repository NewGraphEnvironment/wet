## Outcome

Backlog move 24 (batch 26, #219): PCIC's routed water temperature (hydromosaic's `water_temp`, VIC-GL with Raven's thermal wrapper) was read at the 168 stations of the whole-station baseline's frame whose segment holds a placed outlet, and scored under a rule registered alone before any value was read (`scripts/channel_temp_rule.R`, thresholds the owner's, decision 2a). PNWNAmet against the baseline on the paired station-years up to 2012 reads "too few to tell" (7 natural stations; a verdict needs 10), and on those 7 its degree-day error is more than twice the baseline's. The 9 CMIP6 GCMs under `historical, ssp245` are "not close enough" in degree days to trust a change over time at the stations. Hydromosaic is now read through one shared reader, `scripts/channel_scale_lib.R` (fetch switch, one request at a time 10 s apart, waits on 429 and 503, a user agent naming wet and its repository, a lock, every request logged; the owner's decision 1a and pacing), which `scripts/scenario_basis_lib.R` sources and move 25 will. Learned on the way: PCIC's PNWNAmet `water_temp` files count time in days (Fraser), hours (Peace, Columbia, Kettle, Okanagan), or hours under a days label (the coast, whose listings carry the same end date, 3461-12-25); the reader takes all three, holding each to the listing. Findings: `research/pcic_channel_scale.md` ("Water temperature at the stations"); the access decision: `research/pcic_hydrology.md` ("Access and robots.txt").

## Measurement

- Pool 1 (PNWNAmet, paired, natural stations): GSDD mean absolute error by station 567.7 degC-days against the baseline's 248.3 blocked and 260.7 leak-free; daily RMSE 3.46 °C against the leak-free baseline's 1.83 °C on the same 1,917 days, both pooled over days.
- Pool 2 (CMIP6, 66 natural stations with 3 or more truth years): 0.091 of stations have their observed mean GSDD inside the GCMs' range (the rule needs 0.7); median bias +147.7 degC-days (needs within ±50); every GCM's median bias is warm, +21.7 to +459.5; by domain the coast runs cold (−435.6) and the Fraser warm (+446.3).
- Cost: 225 requests, 516.9 MiB. The dry run's estimate was 143; it counts an unlisted outlet in every run and does not count halving, and the reader's retry loop discarded three readable-on-fix answers of one Columbia batch before it was changed to keep an unreadable answer and stop.
- Wrong turns kept: the first fetch stopped on that Columbia batch (hours, not days); the second on a day-check "gap" (the coast's mislabelled axis); the third on the coast listing's end date carrying the same mislabel. Review rounds 2, 3 and 4 found the research text comparing unlike RMSE statistics, misattributing the pilot's 1,754 422s (1,260 domain mixing, 494 TaiESM1 at the coast) and counting the pilot's two portal requests as hydromosaic's.

## Evidence

`data/logs/240/` in the checkout that ran the fetch: `channel_temp_dry.log`, `channel_temp_fetch_run*.log`, `channel_temp_rerun*.log` (`rerun5_C` under `LC_ALL=C`), `scenario_basis_parity.log`, and the request log `channel_temp_fetch.tsv`.

Closed by: the pull request for branch 240-backlog-move-24-pcic-s-water-temperature
