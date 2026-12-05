## Outcome

Batch 35 of move 31 (#269), the first of the three pull requests decision 8 (a) cut the move into: DFO's Upper Bulkley River small-stream water temperature loggers (Skeena Salmon Data Catalogue, ODC PDDL) read by `wet_temp_daily()` as series `ubr`, version `20261204` (#251). The owner fetched the catalogue once by hand (its robots.txt refuses AI agents by name); the pin (`data-raw/temp_loggers_ubr.R`, no argument) reads only the cache and writes the manifest, the 18-site registry and a per-site clock table. The holder's aggregated hourly file keeps each raw export's wall clock, and the clock changes between deployments (Pacific local time, or fixed UTC-7 or UTC-8): each export is settled from its own stamps at the clock changes, then its stated zone, then readings it shares with an overlapping export (decision 12, corrected in the build when HOBOware's header offset turned out to be the offset at export, not the clock). wet puts readings in UTC through the table (`wet_logger_clock()`, the 2007 Pacific rule written out in `wet_logger_pacific()`); a reading no rule settles is left out. The reader now takes a top-level file holding every site, read once per call, and ids drop characters outside 0-9A-Z. The gauge baseline's rerun (Phases 4 and 7's gauge half) is written into #276's body and the logger pool's rule and scores (Phases 5, 6 and 7's logger half) into #253's, each its own pull request naming move 31. Findings: `research/station_water_temperature.md`, "The Upper Bulkley loggers".

## Measurement

- 95 raw exports read; 93 settled (58 local, 14 at UTC-7, 21 at UTC-8), 2 open. The clock table holds 309 runs (254 local, 17 at UTC-7, 38 at UTC-8).
- 739,415 of the aggregated file's 744,065 readings with a value put in UTC; 4,650 left out: 4,447 from one export no rule settles (Bulkley River below McQuarrie Creek, April to October 2021), 128 another unsettled export also holds (Maxan Creek below Foxy Creek, summer 2021), 12 where overlapping exports put a stamp at different instants, 59 at a local export's skipped or repeated hour, and 4 in two pairs the clocks put at one instant.
- 30,697 kept site-days; 34 complete growing seasons at 11 sites and 19 needing only their shoulders filled at 10; 17 of 18 sites placed; the holder's by-site files equal the aggregated file at every reading. The Nechako report is byte-identical before and after.
- Wrong turns kept: the first clock draft read every HOBOware header offset as the clock; stamps that skip and repeat at the clock changes showed most exports are in local time. Branch review round 1 found refused readings swallowed into runs (128 at Maxan) and the AM/PM parse depending on the locale; round 3 found two readings at one instant. Each moved the figures above, which are the final ones.
- Phase 1's staged `/code-check` ran 10 rounds (one mechanism: a guard checked the script's text form while the effect landed in another system's canonical form); the branch review ran 4 rounds, ending clean with no defect inside an earlier fix. Phase 2's guards each went red with their defect restored but one, an equivalent mutation (`findings.md`). Full suite on the merged tree: 751 tests, 0 failed, 5 skipped.

## Evidence

`data/logs/269/` in the main checkout (moved from the worktree after merge): `ubr_fetch*`, `ubr_pin_*`, `temp_loggers_*`, `ubr_backup*`, `devtools_test*`.

## Owed

- Before the worktree is removed, move `data/logs/269/` and the new caches under `data/temp_baseline/` into the main checkout's `data/`

Closed by: the pull request for branch 269-backlog-move-31-the-upper-bulkley-logger
