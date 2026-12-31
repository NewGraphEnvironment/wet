## Outcome

Anyone can now read the Fraser's mean flow under two emissions pathways, by segment: `discharge_scenario/fwa/v1`, a tree of its own, published on 2026-12-31. It holds four periods (1981–2010, 2011–2040, 2041–2070, 2070–2099), six climate models and `ensemble`, their median, which is the default. The owner settled twelve points of its form on the day (`task_plan.md`; also in #398's body). `wet_segment_monthly()` gained `period` and `forcing`, `wet_db_load()` gained `forcing`, and `wet_catalog(tree = "discharge_scenario")` reads the manifest. crate 0.29.0 holds the schema. The coast, Columbia and Peace are #399. What the tree holds, its limits and its checks: [`research/pcic_scenarios.md`](../../../research/pcic_scenarios.md), "The Fraser's tree: what is stored".

## Measurement

- **The tree:** 14 parts, 5.71 GB, 727,818,728 rows, 999,751 segments in 69 watershed groups. 12,248 segments are off their polygon's own line and have no row, 102 on it have no value, and 11,806 take the main-flow tree's area.
- **The checks:** two builds at f758cece gave the same report byte for byte, with no failed check. Every row was read back and compared; the largest difference was 1.8e-12. At rule 5's 73 gauges the readers give the scenario report's 438 lines.
- **The time:** between about 2 and 3 hours a build on 3 workers of a busy machine; 11 minutes to upload.
- **One pathway loaded whole:** 51,987,052 rows in 19 minutes, 10 GB in the database with its indexes.
- **Two medians:** over all segments, subtracting the ensemble's rows and taking the median of the six models' own changes differ by a median of 1.9 points (RCP 4.5) and 2.4 (RCP 8.5) in the year's flow for 2070–2099, and by 20 and 24 at most. So the help page takes the median last.

**Wrong turns.**

- The first full build failed ten of its own checks, and the check was wrong, not the data. Arrow's writer caps a row group at 1,048,576 rows, so 11 of the 69 watershed groups take more than one, and the check expected one. No small trial reaches the cap. The writer and the check now share the number, with a test at a small cap.
- That build was first read as clean, because its wrapper ended in a command that succeeds whatever the build did. Read the build's own `rc` line and its count of failures.
- A reader refused a catalogue that had been filtered with `subset()`, which drops the attribute it was known by. `wet_air_daily()` and `wet_segment_traits()` still do; they are older than this branch and were not changed.
- `research/discharge_publish.md` said the bucket keeps no replaced versions. It does now, for 30 days. The header comment of `scripts/discharge_publish.R` still says otherwise, and waits for that tree's next build, since an edit would stale it.

**Review.** Eight rounds with 5, 8, 6, 2, 3, 0, 2 and 1 findings, all fixed. Rounds 1 to 6 read the code and the texts before the build that was published; rounds 7 and 8 read the build's report and the sentences that say it is published. Round 2 found three defects inside round 1's fixes, so the loop ended by enumeration: 1,080 states and 344 sentences in round 3, 70 claims in round 7 and 36 in round 8. No stored flow changed in any round.

**Tests.** 113 files, none failed, 5 skipped, all in `tests/testthat/test-wet_station_snap.R`. The files that later fixes touched were run again after them.

## Evidence

`data/logs/406/` in the main checkout: `build_*` (the builds and their reports), `full_load_rcp85.log`, `ensemble_change.log`, `publish.log`, `readback.log`. Report: `data/checks/scenario_publish_20260717.txt`.

## Owed

- The air and catchment trees' next uploads each need their build made again first, because code they list changed here

Closed by: the pull request for branch 406-backlog-move-55-the-fraser-s-scenario-fl
