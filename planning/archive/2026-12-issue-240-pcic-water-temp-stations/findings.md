# Findings — Backlog move 24: PCIC's water temperature at the stations (#240)

## Issue context

**If we do it:** PCIC's channel-scale water temperature is compared with station records at every station it reaches, in daily error and in degree days, beside the baseline. **If we never do:** the one existing process model has been compared at one site, and nothing says whether its future runs can show where streams are becoming warm enough.

Order: `planning/backlog.md`, move 24. Run `/planning-init <this issue>`: one phase, one PR. It waits on move 34, whose channel-scale rerun moves `research/pcic_channel_scale.md`, which this move edits. No answer from PCIC on how it would like bulk reads done had come by mid-December 2026, so how PCIC's paths are read is settled when this move is planned (the owner, 2026-12-14).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 24, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 26: PCIC's water temperature at the stations

**Why here:** it reuses the channel-scale pilot's fetcher and request log, and the baseline's truth set and breakdowns, so its numbers sit in one table with the baseline's (#219).

**Touches:** `scripts/channel_scale_pilot.R`, a new comparison script with its report under `data/checks/`, `research/pcic_channel_scale.md`.

**Decided at the gate:** the rule, registered in the script's header before any number; whether the pilot's cache already holds the temperature series, so that part needs no new request; one reader at PCIC at a time, each request logged.

| issue | title |
|---|---|
| #219 | PCIC's channel-scale water temperature at the gauges: daily error and degree days, beside the baseline |

## Measured while planning (2026-12-16)

- The pilot's cache (`<data root>/channel_scale/raw/services/`): 247 outlet listings; `water_temp` is listed at every one under PNWNAmet and under both SSPs for every CMIP6 GCM; the only temperature series cached are PNWNAmet's at the six sites (`PNWNAmet_historical_water_temp/`, two batches, 888 KB). The pilot's fetch log has two `PNWNAmet historical water_temp` requests.
- The baseline frame `edfbc29809` (209 stations; the one the tracked `data/checks/temp_baseline.txt` names on `main`): 168 stations have an outlet placed on their own segment, 168 distinct outlets (56 Fraser, 38 Columbia, 13 Peace, 61 coast by subid), of which 95 are already listed in the cache. Frame `df0de9be8a` (move 37's) also holds 209 stations and gave 168 with an outlet.
- Truth station-years at the stations with an outlet: 731, of which 18 at 15 stations are in 2012 or earlier, the end of PNWNAmet's run.
- `data/temp_baseline/scores_<frame>.rds` holds, per station-year and run, `n`, `rmse`, `bias`, `gsdd` and `gsdd_obs`, so the baseline's numbers on the paired station-years are read, not recomputed.
- Move 34 (#291) merged on 2026-12-16 (PR #338), so this move's wait on it is met; the tracked channel-scale report was named as the record of its build, not rerun.
- #322 (the lines saying no request until PCIC answers) is closed; `CLAUDE.md` says how PCIC's paths are read is settled when move 24 or 25 is planned.

## Measured while building (2026-12-17)

- PCIC's served domains (the `domain` attribute of the pilot's 346 NetCDFs, 247 outlets): subid prefixes 1-4 are `Fraser`, 6 `Okanagan`, 7, 8, 9 and 12 `BCCOAST`, 206 and 207 `Peace`, and prefix 5 mixes `Columbia` (56) and `Kettle` (6). Batching by prefix put Columbia and Kettle outlets in one batch, which hydromosaic answers with a 422; the lib batches by served domain, infers it from a prefix whose known outlets share one, and halves only where it cannot (prefix 5's unknown outlets).
- The scenario-basis parity rerun (Phase 2) matched the tracked report in every computed line. Its `bundle:` line differs because move 34 rebuilt `inst/vignette-data/monthly_values.rds` on `main` (18c1cbe6) after the report was written; move 25's rerun picks that up.
- Under decision 2a the paired pool is 7 natural stations on frame `df0de9be8a`, so pool 1 reads "too few to tell" by construction.

- The dry run (2026-12-17 07:37 UTC, no request): 168 outlets; 95 listings seeded from the pilot, 73 to request; served domains known at 95 outlets, inferred from the prefix at 68, unknown at 5 (prefix 5); 70 bulk batches (7 per run, 10 runs); at least 143 requests, up to about 220 with halving. The owner chose to fetch every run paced 10 s apart, with the repo URL in the user agent (`data/logs/240/channel_temp_dry.log`).
- PCIC's Columbia `water_temp` file (PNWNAmet) counts time in hours since 1950-01-01 00:00, 24 apart; the Fraser and coast files and every streamflow file the pilot read count days. Found when the first fetch's Columbia batch answered 200 with a file the reader refused.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| First fetch stopped: `bulk download failed for b5_3946c2e4ab3f` after three 200 answers of 2,611,208 bytes each; the retry loop deleted each body | A 200 that does not read is now kept as `.nc.bad` and stops the run, never asked again; one more request kept it; the cause was the hours time axis; `nc_read()` reads whole-day hours; the kept body moved into place. That batch cost 4 requests where 1 was needed |
