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

## Errors Encountered

| Error | Resolution |
|-------|------------|
