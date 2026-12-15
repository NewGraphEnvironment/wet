# Findings — Backlog move 37: The temperature baseline rerun on the screened fill (#294)

## Issue context

**If we do it:** the whole-station temperature baseline, its recovery and the Skeena comparison are scored again on the fill as it now ships, so the network kriging (move 23) and the logger pool (move 38) can be scored against them; and the two pointers to the station water temperature findings agree with the findings file. **If we never do:** `scripts/temp_baseline.R` keeps refusing to score, and the research file's whole-station figures keep describing a fill that no longer ships. `CLAUDE.md` keeps an archive station count from 2026-10-03 that the findings file has since re-measured.

Order: `planning/backlog.md`, move 37: one phase per batch, one pull request. Batch 44's phases are the `## Plan` in #276's body, from move 31's plan gate (2026-12-04), read against the code as it now stands; where that plan says the pull request names move 31, it names move 37. Its dependencies (moves 34's `CLAUDE.md` and `research/README.md` edits, 36, 39 and 43) have merged or no longer hold it (`planning/backlog.md` at 7c041ab3).

- Batch 44, #276: rerun the whole-station temperature baseline and the Skeena comparison on the screened fill. Decided at the gate (umbrella): the plan in the member's body; the gauge pool rescored under the rule as registered, or under a dated Amendment 3; landing after the catchment tree's upload or rerunning its BUILD.
- Batch 50, #312: `CLAUDE.md`'s station count and the research index row lag the findings file. Figures from move 43 (#318, merged 2026-12-15), posted on #312: the archive read on 2026-12-14 holds 344 stations, to 2026-12-02, `tidyhydat` 1.0.1.

## What the code holds today (read 2026-12-15, at 0444c783)

- The October caches are read by name in `scripts/temp_baseline_traits.R:51-52`, `scripts/temp_baseline_recover.R:157-158`, `scripts/temp_baseline.R:119-120` (`water_2002_2025.rds`, `air_2002_2025.rds`) and `:192` (`validate_scores.rds`), and `scripts/temp_fill_parity.R:32-33`.
- `scripts/temp_fill_validate.R:89-121`: `fill_read_date <- "20261203"` and `fill_inputs(dir, read_date = fill_read_date)`, which drops stations whose air is all NA and keeps water at the stations with air; the air cache's name carries the installed cd version (`cd0.6.13`). The comment at `:86-88` says the October caches stay as #213 read them. `scripts/temp_edge_screen.R:24` already takes both with `tb_take()`.
- `tb_code_files` (`scripts/temp_baseline_lib.R:322`): the lib, the rule, the recovery and scoring scripts, `scripts/temp_fill_validate.R`, `R/wet_temp_fill.R`, `R/wet_temp_gsdd.R`, `R/wet_donor_mean.R`, `R/wet_cv_folds.R`. Not `scripts/temp_baseline_traits.R` or `scripts/temp_fill_parity.R`.
- The catchment build takes `q_lake`, `lk_table`, `lk_key`, `f_lk` from `scripts/temp_baseline_traits.R` (`trait_taken`, `scripts/segment_traits_lib.R:163`), reads the frame through `tb_frame_read()`, holds its province run to the frame's (`scripts/segment_traits.R:374`) and writes the frame's key into its manifest's provenance (`:299`). Its tree was uploaded 2026-12-15 (commit 02341dad).
- The alignment check (`scripts/temperature_bayesian_alignment_check.R`) anchors `stuck_sd <- 0.1` and `min_frac <- 0.95 ...` in the traits script, holds `97.5` and `298.0` °C-days to `data/checks/temp_baseline.txt`, and its `scope` lists the four baseline scripts, the lib and `scripts/temp_fill_validate.R`.
- On the machine that holds the validation's pinned caches: `data/temp_fill/water_2002_2025_20261203.rds`, `air_2002_2025_20261203_cd0.6.13.rds`, `validate_scores_20261203.rds` (cd 0.6.13 installed); the old frame `frame_edfbc29809.rds`, its scores, the lake cache and the 237-watershed cut `upstream_bundle_768876badf/` under `data/temp_baseline/`; `data/wb/768876badf/upstream/` (25 files) is the water balance's reduced bundle, not the cut. #213 placed its cut at its worktree's own `data/wb/768876badf/upstream/`.
- The two water caches are the same stations and days (measured 2026-12-15, read-only): 303 stations and 541,664 station-days in both, `t_mean_c` equal under `all.equal()` (last bits only). The archive's 344 stations (move 43's read) are the archive now, not the cache, which was read for 2002–2025. The air caches differ only in 10DA001 (Petitot River below Hwy 77, 59.99° N), which has air now from the cube's corrected north edge (#247). No station's air is all NA in either; 08NHX18 has water and no air in both. So the truth set gains only 10DA001's years, and its watershed must be in the cut, since the "watersheds needed" stop comes before the 95 % rule (`scripts/temp_baseline_traits.R:168-182`).
- At the 897 station-years both validation runs share, the hidden-season `open` GSDD error moved by up to 4.3 °C-days (`validate_scores.rds` against `validate_scores_20261203.rds`, the review's measurement): the stations' own fits can move by last bits.
- Folds are `substr(station_number, 1, 4)` (`R/wet_cv_folds.R:37`); adding a station can change `nesting`, `leak_up`, `leak_down` at shared stations, never a fold label; `related` is pairwise, so `related[shared, shared]` cannot change.
- `fill_inputs()` reaches `wet_temp_daily()` (`scripts/temp_fill_validate.R:109`, `R/wet_temp_daily.R`), not in `tb_code_files`; the lib test (`tests/testthat/test-temp_baseline_lib.R:454-479`) walks only `gsdd_year` from the validation script today, so taking `fill_inputs` whole into the scoring path would turn it red: hence the three-way split.
- `NEWS.md` has no development heading (its first line is `# wet 0.12.0`).

## Phase 1 code (2026-12-15)

- The members check for batch 44 printed `FREE #276`. Decision 1 is answered (a) in #294's body by the owner.
- The alignment check ran with the books (they are on this machine: 20 quotes checked) and failed only on nine `file:line` anchors the edits moved; with them updated it passes, and with `MD=research/temperature_network_model.md` too. Its coverage still reads 28 formals and constants, so the new defaults (`fill_files()`'s and `fill_read()`'s `read_date`, `tb_recovery_first()`'s `f_recover`) needed no row.
- Lint against origin/main, per file, linter and line: the branch adds one `object_usage_linter` on `tb_frame_key` in the comparison script (sourced, as in the other baseline scripts) and one `indentation_linter` on the traits report's new line (the `lines <- c(` block's standing style); the other two were fixed.
- The logger sites: 45 placed (28 of 32 Nechako, 17 of 18 upper Bulkley), on 44 segments, 44 watersheds through `fwa_streams_watersheds_lut` (`data/logs/294/logger_watersheds.txt`).
- The machine with the full province run still holds `768876badf`'s whole `upstream/` (with `_complete`), so the cut is made there.

## The frame (2026-12-15)

- First pass on the old cut: 1,005 truth station-years at 258 stations (October 999 at 257), 238 of 257 snapped stations accepted; it stopped on one watershed the 237-watershed cut lacked (10DA001's). The new cut is the union of those 238 and the logger sites' 44 (280; two shared), cut where the full province run is, from `768876badf`'s whole `upstream/` (all 280 found, 12 basin files and `_complete`), kept beside the old as `data/temp_baseline/upstream_bundle_768876badf_294/`; every row of the old cut is identical in it (`data/logs/294/cut_compare.log`).
- Frame `df0de9be8a` (`data/logs/294/traits_pass2.log`): kept 889 station-years at 209 stations, as `edfbc29809`. The truth gains 10DA001's 6 years and the one stuck year is unchanged (08LG048 2025); 10DA001 is dropped, 54 % of its basin inside BC. The water balance's snapped stations shared go from 146 to 147 (10DA001, on the same segment).
- `scripts/temp_baseline_frame_compare.R edfbc29809` (`data/logs/294/frame_compare.log`): PASS. The same 209 stations and 889 truth years; every `stations` column identical, `nesting`, `leak_up`, `leak_down` and `n_years` included; `related` identical; `a1`, `a2`, `a3` and `n_obs` identical at every station, `rmse_open` identical at 148 and within 4.4e-16 at the rest, `rho` within 3.1e-9 and `sigma` within 1.5e-8 (relative 3.9e-8). So the key moved through the dropped table (10DA001) and the departure's last bits, not the stations the candidates are scored on.

## The Skeena comparison (2026-12-15)

- `scripts/temp_fill_parity.R` on the pinned caches, the fill screening by default (`data/logs/294/parity.log`): 16 of 17 sites' C inside their 95 % interval (October 17 of 17); correlation of site means 0.996 (0.997); mean |C − D| 28 (23); mean steps A→B 11.5 (10), B→C −0.6 (−0.3), C→D −13 (−6.4). By year 2015 moves from −76.6 to −19.1 against theirs and 2016 from 10.3 to 17.8; the other years within 4.
- The one site out is 08EE012 (Simpson Creek at the mouth): C 1,473 against their 1,365 (interval 1,310–1,418), +108 (October +3). Attributed with the same fill run both ways (`data/logs/294/parity_attr.R`, `parity_ee012.R`): screened against unscreened, 08EE012 2015 is 2,019 against 1,254, 2016 1,589 against 1,460, 2020 1,402 against 1,458; elsewhere 08EC013 2021 +80 and nothing else over 5. The screen drops 08EE012's reading on 2020-08-24 (z 24.8); the refit's `rho` lands on the cap, 0.999 (0.936 unscreened), and the record begins 2016-05-13, so all of 2015 is filled from the departure carried back across the year (March 2015 fills at 5.5 °C, against 0.9 unscreened). `a1`–`a3` barely move. Filed as #336; nothing in this move changes the fill.

## The recovery (2026-12-15)

- `scripts/temp_baseline_recover.R` on frame `df0de9be8a`, code `0cbdd469` (`data/logs/294/recover.log`, 19 min): PASS for the leak-free check and for its ability to fail. Every line of the report but the frame, the code and the new inputs line is identical to October's: the simulation reads the frame's traits, folds, related pairs and own fits, which are identical at `a1`–`a3`, and the departure's last bits do not reach the printed precision.

## Errors Encountered

| Error | Resolution |
|-------|------------|
