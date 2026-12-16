# Claims this move changed (#291)

One row per sentence or cell that rests on a report this move reran or a value it read, with the figure before, the figure now and the line it is read from. `gmc` = `data/checks/gauge_monthly_compare_20260717.txt`, `sb` = `wb_small_basin_20260717.txt`, `gd` = `wb_gauge_diversion_20260717.txt`, `wally` = `wally_compare_20260717.txt`, `val` = `wb_validation_20260717.txt` (all under `data/checks/`).

| file | claim | before | now | source |
|---|---|---|---|---|
| vignettes/segment-discharge.Rmd | open water balance: adjustment fades across the band | (absent) | 20 km | segment bundle `provenance$zone_band_km` (`wet:::wet_zone_band_km`, under `wb_zone_check()`) |
| vignettes/segment-discharge.Rmd | limits: adjustment vs raw, headwater | "kept within a margin", loses | 30.6 % against 30.7 % | bundle `gate_mae`, held to val:17 (30.57 vs 30.69) |
| vignettes/segment-discharge.Rmd | limits: nested | (absent) | 17.8 % against 21.5 % | bundle `gate_mae`, held to val:76 and val:33 |
| vignettes/segment-discharge.Rmd | rendered scores (computed in chunks from the bundles) | 170 of 283; 27.2 / 27.5 %; NSE 0.82/0.81; −3 % (Jun) to +10 % (Apr); zone 24 93 % | 176; 27.3 / 27.5 %; 0.83/0.82; −4 % (Sep) to +8 % / +7 % (Apr); 94 % | segment and monthly bundles (rendered text diffed against main's) |
| README.md | example: balance months at Quick | 118 45 50 48 86 220 303 203 109 106 98 87 62 | 119 34 28 28 85 281 334 205 119 86 93 81 46 | live build, `wet_segment_monthly()` run 2026-12-15 |
| research/discharge_publish.md | the live build | a0318b7, d554e3aa, 768876badf, 33.36 GB, fit/ 1.44 GB | a1f0a66c, 7282f2f3, 042b51cc4a, 33.35 GB, fit/ 1.46 GB, segment_daily 31.47 GB | live manifest and receipt, read 2026-12-15 |
| research/discharge_publish.md | annual-pick rows in the live build | 3,213,337 routed, 1,319,506 balance | 3,219,925 / 1,312,918 | `data/checks/discharge_publish_20260717.txt` (its tree is live) |
| research/monthly_error.md | balance's worst month; seasons | April +10 %; no season over 6 % | April +8 %; no season over 7 % | gmc:29 (Apr +8.1), gmc:36 (MAM +6.2) |
| research/monthly_error.md | small basins: adjusted median, traits | +14.3 %; +2.7 %, interval to +15.6 % | +16.5 %; +3.0 %, interval −4.2 to +9.8 % | sb:8, sb:68 |
| research/monthly_error.md | zone 08 / 25 / 28 by season | +12 to +27; +50 winter, +36 spring; +45 summer, +69 Jul–Aug | +10 to +29; +41, +30; +32, +36 | gmc:49, gmc:66, gmc:69 |
| research/monthly_error.md | zone 24 by season | +47 to +62 % | unchanged | gmc:65 |
| research/monthly_error.md | under 100 km² by season; above 10,000 km² | +14 to +31; Jul–Aug −20 % | +14 to +33; autumn −16 %, Jul–Aug −21 % | gmc:74, gmc:77 |
| research/monthly_error.md | small/larger medians, contrast | +1.9/+14.3, −15.1/−6.7, +21.0 | +1.9/+16.5, −15.1/−6.4, +22.9 | sb:8, sb:12 |
| research/monthly_error.md | traits: MAE, cost, area alone | 33.7, 0.2 points; +3.8 %, 34.9 % | 33.1, 0.4 points; +5.5 %, 34.6 % | sb:68–69 |
| research/monthly_error.md | slope-and-solar line | the fit before blending | kept, says which fit | `wb_zone_candidates_20260717.txt` (a record, not rerun) |
| research/monthly_error.md | size table, balance monthly NSE | 0.64, 0.82 | 0.63, 0.83 | gmc:124–125 |
| research/monthly_error.md | monthly NSE gap at small basins | 0.20 | 0.19 | gmc:124 (0.63 − 0.44) |
| research/monthly_error.md | Fraser August, balance median APE | 0.33 | 0.37 | gmc:212 |
| research/water_balance_method.md | dry zones, zone 24 held-out MAE | 42.8 %, 92.8 % | 43.5 %, 93.7 % | gd:41, gd:40; val zone rows |
| research/water_balance_method.md | licensed-use table, fall at f = 1 | 0.5, 1.2 points | 0.6, 1.4 points | gd step 2 lines |
| research/water_balance_method.md | zone 24 overshoot range | 26–245 mm | 26–289 mm | gd:183–191 (cv − obs) |
| research/water_balance_method.md | Greata +386 %, 243 against 50 mm; Hedley 49 mm | | unchanged | gd:189, gd:186 |
| research/water_balance_method.md | small basins paragraph | +14.3 %, not rerun | +16.5 %, every verdict as before | sb:8, sb:59, sb:72 |
| research/water_balance_method.md | acceptance numbers for a P correction | 42.8, 27.5, 30.7, 17.6 | kept, said to be set on the fit before blending | #45's findings |
| research/water_balance_method.md | snow-share rows | "every figure is that fit's" | share rows hold for both fits; flow rows the old fit's | `cv_shares` identical() on both fits (findings) |
| research/wally.md | province-wide R², RMSE; RMSE/STEYX | 87 %, 12.5; 2.2 | 88 %, 11.9; 2.1 | wally:139, wally:132 |
| research/wally.md | median zone R² 60 %, 1 of 25 | | unchanged | wally:130–133 |
| research/segment_group.md | rebuild parity; the break | at most 1.2e-12; 3,449 / 4,825 / 336 m³/s | at most 1.0e-12, resampled identical(); 3,341 / 4,693 / 340 m³/s | segment_group_{BULK,SALR}:19,51–61; `data/logs/291/segment_group_BULK_drop-MORR_20260717.txt` |
| research/chinook_sites.md | Gosnell's normal: digest | d554e3aa | 7282f2f3, same values | departure_site_gosnell_bulk:193 |
| research/pcic_channel_scale.md | balance at six sites | the build read | names it; the live build's six values | live build, read 2026-12-15 (findings) |
| research/pcic_scenarios.md | coverage report's two stale lines | "still prints them" | the report names runoff_products_compare | pcic_coverage:33–35 |
| research/README.md | small-basin median | +14 % | +16.5 % | sb:8 |
| CLAUDE.md, NEWS.md | the amendments, the article's limits, the scores quoted | | as above | as above |

## The enumeration (Phase 6's grep, 2026-12-15), 56 hits

Each hit is one of: a line this move wrote naming both fits (headers, the amendments, `monthly_error.md` 11/33/35, `water_balance_method.md` 11/134/136/289/296/337/347/379, `wally.md` 3, `segment_group.md` 3/57, `pcic_channel_scale.md` 42, `chinook_sites.md` 115, `discharge_publish.md` 24, `research/README.md` 26, CLAUDE.md 44/45); a record that names its fit: `water_balance_method.md` 150 (#16's identity check), `station_temperature_fill.md` 103 (the temperature frame, move 37), `catchment_traits_segments.md` 3 (the catchment build), `runoff_products.md` 3 (#297 reruns it), `scripts/wb_zone_candidates*.R`, `scripts/wb_refit_accept*.R`, `scripts/runoff_products_rule.R`, `scripts/wb_share_snow.R`; or an unrelated figure matching the pattern (`chinook_sites.md` 94 and 140, "+14 %" and "+10 %" are window changes; `water_balance_method.md` 382, #76's record; CLAUDE.md 35/36/46 name run `768876badf` as move 16's record and the zone check). None is a stale figure.
