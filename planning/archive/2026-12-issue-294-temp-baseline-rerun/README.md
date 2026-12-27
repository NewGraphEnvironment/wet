# Move 37: the temperature baseline rerun on the pinned, screened fill (#294)

## Outcome

Batch 44 (#276): the whole-station water temperature baseline's scripts (frame, recovery, scores) and the Skeena comparison now read only the water and air caches of the archive read of 2026-12-03, through `scripts/temp_fill_validate.R`'s `fill_files()` and `fill_load()` (its `fill_inputs()` split into `fill_files()`, `fill_read()` and `fill_load()`), each report naming the two files and their md5s; `fill_read()` refuses to write either cache off the read date (review round 3). The recovery-first check became `tb_recovery_first()`, the frame script's upstream read, cover sum and truth-year split take their inputs as arguments (for move 38's logger frame), a test derives `tb_code_files`' scripts from what the scoring scripts source and take, and `scripts/temp_baseline_frame_compare.R` compares two frames. The rerun moved nothing the rule reads: the frame keeps the same 209 stations and 889 truth years, the recovery passes with every figure as before, and every statistic and the verdict (regression, not close) are as before. The Skeena comparison is the real change: with the screen on, 16 of 17 sites fall inside the network model's interval, the one outside (08EE012) because its screened refit puts the departure's persistence on its cap and carries a departure back across a year before its record (#336, filed, not fixed here). Batch 50 (#312): `CLAUDE.md`'s archive station count and the research index row from the 2026-12-14 re-read. Findings: `research/station_temperature_fill.md` ("GSDD against the Skeena network model", "A station with no record").

## Measurement

- Frame `df0de9be8a` against `edfbc29809`: identical stations, truth years, every station column, related pairs and own `a1`–`a3`; `rho` within 3.1e-9 and `sigma` within 1.5e-8. The truth set gains 10DA001's 6 years (the cube's corrected north edge), dropped at 54 % of its basin inside BC. The key moved through the dropped table and those last bits.
- Recovery: PASS twice, the report identical but for its frame, code and inputs lines (19 min, then 17 min under the round-3 code).
- Scores: last printed digits only (bias by 0.01, one sub-drainage row by up to 0.05); two runs byte-identical, twice.
- Skeena: site means in their interval 17 → 16 of 17; correlation 0.997 → 0.996; mean |C − D| 23 → 28; A → B +10 → +11.5. 08EE012's 2015, wholly before its record, is 2,019 °C-days screened against 1,254 unscreened (daily GSDD), `rho` 0.999 against 0.936.
- The research file's unreported figures (−0.49, −2.2 to 7.5, 19 stations, 17.8 and 3.1, 586 days) recomputed from the new frame: all hold.
- A wrong turn: the first test of `fill_load()` used the result of `expect_message()` as the value (it returns the condition); and the review found `scripts/temp_edge_screen.R`, which took `fill_inputs()` without the helpers it now calls, broken by the split.

## Evidence

`data/logs/294/` in the main checkout: `traits_pass*`, `cut_*`, `frame_compare.log`, `recover*.log`, `score_*.log`, `parity*`, `research_figures.R`, `devtools_test_*.log`.

## Owed

- Where the full province run is: copy `frame_<new key>.rds` into `<WET_DATA_ROOT>/temp_baseline/` there, then rerun the catchment build's BUILD (`scripts/segment_traits.R`) on the merged tree: its frame check against the new frame passes, and its report says what differs from the live build (the manifest's `frame` provenance is expected to; the parts are not). Then `CLAUDE.md`'s catchment paragraph, `research/catchment_traits_segments.md` and `data/checks/segment_traits_768876badf.txt` name the new frame. Whether to republish the manifest is the owner's, as every upload is.
- Tell move 23 (kriging) and move 38 (logger pool) that the frame and `scores_<key>.rds` they score against are the new key.

Closed by: the pull request for branch 294-backlog-move-37-the-temperature-baseline
