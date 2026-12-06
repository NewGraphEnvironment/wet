# Claims check: `research/water_balance_method.md` section 0 and the header's Status sentence, on the blended refit (run 042b51cc4a)

Old values from `git show origin/main:data/checks/<file>`; new from the working tree. Line numbers are after the edits (every edit replaced text in place, so they equal the old ones). Figures from reports that were not rerun are grouped one row per line. Rule constants (2.0 / 1.0 / 3 points, ±20 %, 8 gauges, 0.01, k = 5, cut 0.2, 10 mm) are thresholds, not read from a report, and were not listed.

| Line | Claim as now written (short) | Report: line / row | Old -> new | Flag |
|---|---|---|---|---|
| 3 | Status: blocked-CV MAE all 27.5 % | wb_aet_compare: As shipped, `cfu` all | 27.5 -> 27.5 | unchanged |
| 3 | Status: headwater 30.6 % | wb_aet_compare: As shipped, `cfu` head | 30.7 -> 30.6 | MOVED |
| 3 | Status: 315 gauges | wb_aet_compare: stations line | 315 | unchanged |
| 3 | Status: CGIAR alone 32.6 % all | wb_aet_compare: `cgiar` all | 33.0 -> 32.6 | MOVED |
| 3 | Status: CGIAR alone 36.7 % headwater | wb_aet_compare: `cgiar` head | 37.4 -> 36.7 | MOVED |
| 3 | Status: zone adjustment kept by #47's gate; pooled zones none | wb_validation: GATE line (now PASS, headwater arm); pooled zones 'none' | kept -> kept | unchanged (arm now headwater; sentence names no arm) |
| 17 | 57 ECCC normals, MAP 1.035, MAT −0.08 °C | climr_eccc.txt | — | Not rerun |
| 21 | 3,000 mm cap, 513 / 584 cells, 45,879 cells in 36 passes, 835 cells | #16; wb_inputs.txt; province run's ex_filled_cells.txt | — | Not rerun |
| 26 | 352 natural stations | stations_wb_20260717.txt | — | Not rerun |
| 27 | 336 snapped, median ratio 1.000, 309 on 2025-10-14 | wb_validation: stations line (336), area median 1.000; #43 | 336 -> 336; 1.000 -> 1.000 | unchanged |
| 28 | 315 calibrated, 94 folds, 238 headwater, 77 nested | wb_validation: stations / folds lines | unchanged | unchanged |
| 53 | MOD16 covers 91.5 % of the grid | wb_aet_compare: MOD16 cover line (1 − 208815.4 / 2442250) | 91.5 -> 91.5 | unchanged |
| 53 | basin median MOD16 share 0.99 | wb_aet_compare: Upstream MOD16 share quartiles | 0.99 -> 0.99 | unchanged |
| 64 | `cfu` and `fu` 0.7 points apart on headwater MAE | wb_aet_compare: head, `fu` − `cfu` (31.3 − 30.6) | 0.9 -> 0.7 | MOVED (see note 4) |
| 66 | no eligible challenger beats `cfu` on headwater; (d) prints fail | wb_aet_compare: head column; (d) line "-> fail" | holds | unchanged |
| 72 | `cgiar` row | wb_aet_compare: As shipped `cgiar` | 37.4/33.0/19.5/70.1/38.4 -> 36.7/32.6/20.0/67.5/38.4 | MOVED |
| 73 | `lc` row | wb_aet_compare: `lc` | 49.4/42.7/22.1/63.6/68.0 -> 48.6/42.2/22.4/67.5/68.0 | MOVED |
| 74 | `tc` row | wb_aet_compare: `tc` | 33.0/29.0/16.6/72.7/34.8 -> 32.7/28.9/17.3/72.7/34.8 | MOVED |
| 75 | `fu` row | wb_aet_compare: `fu` | 31.6/27.9/16.5/72.7/32.0 -> 31.3/27.8/16.8/71.4/32.0 | MOVED |
| 76 | `cfu` row | wb_aet_compare: `cfu` | 30.7/27.5/17.6/70.1/30.7 -> 30.6/27.5/17.8/71.4/30.7 | MOVED |
| 77 | `mod16` row | wb_aet_compare: `mod16` | 35.5/31.1/17.6/70.1/39.2 -> 34.7/30.7/18.1/70.1/39.2 | MOVED |
| 78 | `cmod16` row | wb_aet_compare: `cmod16` | 34.0/30.4/19.0/68.8/34.7 -> 33.6/30.1/19.4/66.2/34.7 | MOVED |
| 79 | `fu` ω = 3.5 row | wb_aet_compare: `fu35` | 29.0/26.5/19.0/66.2/27.6 -> 28.9/26.5/19.0/66.2/27.6 | MOVED |
| 81 | no challenger meets (a) | wb_aet_compare: (a)-(c) choose: cfu | holds | unchanged |
| 81 | 94 outer folds chose `cfu`, both stages | wb_aet_compare: "variant chosen by the outer folds" | 94 -> 94 | unchanged |
| 81 | nested selection 30.6 % headwater | wb_aet_compare: (d) line, stages 1 and 2 | 30.7 -> 30.6 | MOVED |
| 81 | `cfu` alone nested and two-stage, 30.6 % | wb_aet_compare: Transparency lines | 30.7 -> 30.6 | MOVED |
| 82 | #15: 31.2 vs 38.1, nested 32.3 (2025-10-14) | fit_20251014 record, #15 archive | — | Not rerun |
| 82 | before #47 nested selection 32.5 % (#91) | #91 archive README | — | Not rerun |
| 82 | since #47 nested selection reads 30.6 % | wb_aet_compare: (d) line | 30.7 -> 30.6 | MOVED |
| 84 | Greata P 743 mm, observed 50 mm | wb_aet_compare: Greata line | unchanged | unchanged |
| 88 | zone 17 mean error cgiar/cfu/mod16/cmod16 | wb_aet_compare: Detail z17 | +55.8/+47.5/+107.6/+48.2 -> +50.4/+44.3/+101.1/+43.6 | MOVED |
| 89 | zone 23 mean error | wb_aet_compare: Detail z23 | +55.7/+19.8/+44.7/+43.2 -> +55.4/+21.3/+42.4/+43.4 | MOVED |
| 90 | zone 24 mean error | wb_aet_compare: Detail z24 | +213.7/+92.8/+154.4/+153.0 -> +213.4/+93.7/+154.2/+153.1 | MOVED |
| 91 | basins < 100 km² MAE | wb_aet_compare: Detail <100km2 | 55.0/40.4/50.3/47.6 -> 53.7/40.4/49.2/47.3 | MOVED |
| 92 | Greata upstream AET 281/499/419/419 mm | wb_aet_compare: Detail G_aet | unchanged | unchanged |
| 94 | gauge implies AET about 693 mm (743 − 50) | wb_aet_compare: Greata line | unchanged | unchanged |
| 94 | #15 measured 0.01–0.05 at mouths | #15 | — | Not rerun |
| 98 | `lc` worst in zone 17, +389.7 % | wb_aet_compare: Detail `lc` z17 | +404.7 -> +389.7 | MOVED |
| 98 | conifer 441 vs 276 mm, ratios 0.63/0.45/0.31/0.25 | #15 write-up 05ef399c | — | Not rerun |
| 100 | Greata mouth cell P 428 vs 614 mm | #15 | — | Not rerun |
| 101 | ω = 3.5: 19.0 % nested, 66.2 % within ±20 % | wb_aet_compare: `fu35` nested, nes_in20 | unchanged | unchanged |
| 101 | against `cfu`'s 17.8 % and 71.4 % | wb_aet_compare: `cfu` nested, nes_in20 | 17.6/70.1 -> 17.8/71.4 | MOVED |
| 101 | so it fails (c) | 19.0 − 17.8 = 1.2 > 1.0; 71.4 − 66.2 = 5.2 > 3 | holds | unchanged |
| 102 | 218 headwater basins ≥ 80 % MOD16 | wb_aet_compare: Headwater MAE line n | 218 | unchanged |
| 102 | `cfu` 31.5, `mod16` 36.0, `cmod16` 34.8 | wb_aet_compare: Headwater MAE, >= 80 % MOD16 | 31.6/36.8/35.2 -> 31.5/36.0/34.8 | MOVED |
| 108 | TerraClimate gap 117 coastal cells | #15 write-up 05ef399c | — | Not rerun |
| 109 | 9 tiles, 12 by bbox, 180 granules, 3.9 GB, 14 min | #18 run | — | Not rerun |
| 113 | raw P − AET Peace 0.77, Skeena 0.68, Nass 0.64, Hope 0.93 | #43 archive README | — | Not rerun |
| 115 | kept by the headwater arm | wb_validation: GATE line "PASS - adjustment kept"; wb_refit_accept R1 (c) gate arm | margin -> headwater | REWORDED |
| 115 | 30.57 % adjusted against 30.69 % raw, headwater | wb_validation: GATE line (MAE 30.57 % vs 30.69 %) | 30.72/30.69 -> 30.57/30.69 | MOVED |
| 115 | 17.8 % against 21.5 % on nested | wb_validation: headline `nested` MAE 17.8; raw `nested` MAE 21.5 | 17.62/21.52 -> 17.8/21.5 | MOVED (precision drops to one decimal, note 3) |
| 115 | 2 of 20 flip, both `fu35`; 0.40 point (2025-10-14); 1.41 points, 19.0 vs 24.6 (2026-07-17) | wb_gate_main_stems.txt | — | Not rerun (note 5) |
| 121 | pooled zones 02, 04, 05, 06, 09, 11, 12, 16, 17 | wb_validation: pooled zones line; wb_pooled_test line 4 | same set (order printed differs) | unchanged |
| 122 | 110 test gauges after the screens | wb_pooled_test: obs_ge_10mm 110 | 110 | unchanged |
| 123 | 39 decision gauges | wb_pooled_test: decision gauges | 39 | unchanged |
| 123 | `none` 46.2 % | wb_pooled_test: none decision | 46.5 -> 46.2 | MOVED |
| 123 | `other` 76.3 % | wb_pooled_test: other decision | 80.2 -> 76.3 | MOVED |
| 123 | bootstrap interval +9.0 to +54.1 | wb_pooled_test: paired bootstrap 95 % interval (+8.99 to +54.10) | +9.1/+62.3 -> +9.0/+54.1 | MOVED |
| 124 | all 110: `none` 42.5 % | wb_pooled_test: none all test gauges | 43.5 -> 42.5 | MOVED |
| 124 | all 110: raw 41.6 % | wb_pooled_test: raw | 41.6 | unchanged |
| 124 | all 110: `other` 52.6 % | wb_pooled_test: other all test gauges | 55.3 -> 52.6 | MOVED |
| 124 | adjustment no better than raw on short records | 42.5 vs 41.6 | holds | unchanged |
| 126 | forced `other` 41.6 % headwater | wb_validation: Transparency 'other', headwater MAE | 42.0 -> 41.6 | MOVED |
| 126 | against `none`'s 30.6 % | wb_validation: headline headwater MAE | 30.7 -> 30.6 | MOVED |
| 134–146 | snow table (0.866→0.880; 0.856→0.874; 0.859; 0.708→0.727; 0.673→0.717; 0.622→0.511; 70.1→66.4 (241); −14.8→−12.7; −76→−16 (19); 123→70 of 3,780) | wb_share_snow_20260717.txt, wb_share_snow.txt | — | Not rerun (note 6) |
| 148 | Jan–Apr bias +8 to +16 → 0 to +11; +0.05 vs +0.01; +0.003 | wb_share_snow_20260717.txt | — | Not rerun |
| 150 | 6.6e-14, 5e-15, 8.4e-15 | wb_upstream_identity.txt, wb_share_snow_20260717.txt | — | Not rerun |
| 152 | #70: 0.939 vs 0.874 | #70 | — | Not rerun |
| 165 | share blocked CV 0.8735 / 0.9389 / 0.9187 | wb_share_donor: RULE blocked CV | unchanged | unchanged |
| 166 | share leak-free 0.8735 / 0.9353 / 0.9209 | wb_share_donor: RULE leak-free | unchanged | unchanged |
| 167 | monthly flow blocked CV 0.744 / 0.821 / 0.815 | wb_share_donor: `all` row, monthly NSE | 0.727/0.813/0.810 -> 0.744/0.821/0.815 | MOVED |
| 168 | short-record 110: 0.772 / 0.837 / 0.812 | wb_share_donor: Short-record line (0.7724/0.8365/0.8122) | unchanged | unchanged |
| 170 | donor 0.9389 vs #70's 0.9388 | wb_share_donor; #70 | unchanged | unchanged |
| 173 | peak outside May–June share NSE 0.725 to 0.892 | wb_share_donor: peak other months, share NSE | unchanged | unchanged |
| 173 | monthly NSE 0.501 to 0.767 | wb_share_donor: peak other months, monthly NSE regression / donor | 0.494/0.753 -> 0.501/0.767 | MOVED |
| 174 | Liard 19 gauges 0.785 to 0.911 | wb_share_donor: WSC area 10 share NSE | unchanged | unchanged |
| 174 | regression −74 % and −80 % in Feb, Mar | wb_share_donor: area 10 regression Feb, Mar | −73.6/−80.4 -> −73.5/−80.4 | unchanged (−73.5 kept as −74, note 7) |
| 174 | donor winter within 4 % | wb_share_donor: area 10 donor Feb, Mar | −2.3/−3.8 -> −0.7/−2.2 | unchanged (still true) |
| 175 | zones under 0.75: 27, 28, 29, 10, 11; zone 27 0.511 → 0.942 | wb_share_donor: every zone, share NSE | unchanged | unchanged |
| 176 | 241 May–June peak gauges | wb_share_donor: peak table n | 241 | unchanged |
| 176 | donor 57.3 % below the gauge | wb_share_donor: donor, share below | 57.7 -> 57.3 | MOVED |
| 176 | regression 66.4 % | wb_share_donor: regression, share below | 66.4 | unchanged |
| 176 | donor median peak-month error −6.2 % | wb_share_donor: donor median error | −6.2 | unchanged |
| 176 | from −14.0 % (regression) | wb_share_donor: regression median error | −12.7 -> −14.0 | MOVED |
| 176 | same peak month 85.9 % (from 75.9 %) | wb_share_donor: same peak month | unchanged | unchanged |
| 177 | zones 17, 06, 16, 26 share NSE; zones 01, 02 under 0.005; lake outlets 0.760 to 0.867; zones 10 and 17 lower | wb_share_donor: share NSE columns | unchanged | unchanged |
| 178 | leak 0.0036 (0.9389 to 0.9353); regression 0.8735 both | wb_share_donor: RULE lines | unchanged | unchanged |
| 179 | 08NM240/241 April 0.096 and 0.053 | #102 review | — | Not rerun |
| 184 | up to 27 % off the gauge, fry migration | wb_shape_daily: 08EE013 fry migration from_months err% 26.8 | unchanged | unchanged |
| 188 | 315 gauges, 94 folds; observed-month medians 0.899/0.977/0.982/0.980, +0.083; held-out 0.833/0.896/0.909/0.907; weights 0.795/0.752/0.741 | wb_shape_daily: body (only header and window table changed) | unchanged | unchanged |
| 190 | leak 0.9824 to 0.9818 | wb_shape_daily | unchanged | unchanged |
| 191 | leaders by zone, lake outlets, peak-other, largest gains | wb_shape_daily: Leader by group | unchanged | unchanged |
| 192 | sensitivities 0.9829, 0.9812, 0.9789, 0.9799, 0.9736, 0.0005 | wb_shape_daily | unchanged | unchanged |
| 193 | fry migration 26.8 → 16.8 (Buck), 5.6 → −2.9 (Quick); spawning 3.0 → 5.5, −0.5 → −2.3; migration 0 | wb_shape_daily: window table, from_months / shape_a err% | unchanged | unchanged |
| 193 | Buck Creek held-out low-flow windows +213 to +248 % | wb_shape_daily: 08EE013 spawning / fry migration shape_b err% (+247.5, +212.5) | +208/+242 -> +213/+248 | MOVED (note 7) |
| 193 | Buck Creek migration −28 % | wb_shape_daily: 08EE013 migration shape_b err% (−28.1) | −29 -> −28 | MOVED |
| 193 | Quick −9 to −18 % | wb_shape_daily: 08EE004 shape_b err% (−9.3, −16.1, −17.5) | −10/−18 -> −9/−18 | MOVED (note 7) |
| 194 | free doy curve 0.909, within-month donor 0.9091 | wb_shape_daily | unchanged | unchanged |
| 203 | raw row 28.4 / 30.7 / 21.5 / 45.4 | wb_validation: Raw P − AET all/headwater/nested | unchanged | unchanged |
| 204 | headline row | wb_validation: Adjusted blocked CV, all/headwater/nested MAE, all in20, NSE_shr | 27.5/30.7/17.6/52.7/0.94 -> 27.5/30.6/17.8/53.3/0.94 | MOVED |
| 205 | leave-one-out row | wb_validation: Adjusted LOO | 25.4/28.5/16.1/56.8/0.95 -> 25.4/28.4/16.0/55.9/0.95 | MOVED |
| 206 | in-sample row | wb_validation: Adjusted in-sample | 21.7/24.0/14.6/59.4/1.00 -> 21.7/24.0/14.6/60.3/1.00 | MOVED |
| 207 | forced `other` row | wb_validation: Transparency 'other' | 35.9/42.0/17.0/54.6/0.94 -> 35.7/41.6/17.5/55.6/0.94 | MOVED |
| 209 | median monthly-flow NSE 0.82 under blocked CV | wb_validation: headline `all` NSE_mon | 0.81 -> 0.82 | MOVED |
| 212 | on headwater gauges it beats raw by a little | wb_validation: GATE line | ties -> beats | REWORDED |
| 212 | 30.57 % against 30.69 % | wb_validation: GATE line | 30.72/30.69 -> 30.57/30.69 | MOVED |
| 212 | own zone (n = 151) 28.5 → 27.9 | wb_validation: "headwater stations, blocked CV MAE, raw -> adjusted" | 28.5→28.3 -> 28.5→27.9 | MOVED |
| 212 | pooled in fold (n = 87) 34.4 → 35.2 | same line | 34.4→34.9 -> 34.4→35.2 | MOVED |
| 212 | nested 17.8 % against 21.5 % | wb_validation: headline / raw `nested` MAE | 17.6/21.5 -> 17.8/21.5 | MOVED |
| 212 | in-sample 21.7 % | wb_validation: in-sample `all` MAE | 21.7 | unchanged |
| 213 | Chapman 16.1 %, 77.8 %, 0.92, 45 gauges | wb_validation: Metrics paragraph (from the paper) | unchanged | unchanged |
| 213 | in-sample 21.7 %, 20 fitted zone levels | wb_validation: in-sample all MAE; 29 zones − 9 pooled | unchanged | unchanged |
| 214 | > 10,000 km² 14.8 % (raw 21.5 %) | wb_validation: area_class >10000 headline / raw MAE | 14.8/21.5 -> 14.8/21.5 | unchanged |
| 214 | mouth ratios range 0.82–1.12 | wb_output: major-river table ratio | 0.81–1.13 -> 0.82–1.12 | MOVED |
| 214 | Peace 0.94 | wb_output: 07FD002 | 0.93 -> 0.94 | MOVED |
| 214 | Stikine 1.00 | wb_output: 08CE001 | 0.99 -> 1.00 | MOVED |
| 214 | Nass 0.83 | wb_output: 08DB001 | 0.81 -> 0.83 | MOVED |
| 214 | Skeena 0.82 | wb_output: 08EF001 | 0.81 -> 0.82 | MOVED |
| 214 | Thompson 1.12 | wb_output: 08LF051 | 1.13 -> 1.12 | MOVED |
| 214 | Fraser at Hope 1.01 | wb_output: 08MF005 | 1.02 -> 1.01 | MOVED |
| 214 | PCIC VIC-GL through `wet` 0.93 | wb_output: 2477 m3/s / 2656.4 | 0.93 | unchanged |
| 214 | Columbia 1.04, 86 % in BC | wb_output: 08NE049 ratio, in_bc | 1.04/0.86 | unchanged |
| 215 | < 100 km² 40.4 % (raw 37.1 %) | wb_validation: area_class <100 km2 headline / raw MAE | unchanged | unchanged |
| 215 | dry zones 15, 17, 23, 24; 40 gauges | wb_validation: zone n (19 + 4 + 8 + 9) | 40 | unchanged |
| 215 | dry zones score 42.8 % | no row in wb_validation; derived from the zone rows (old 42.84; new 43.48 ± 0.05 from rounded zone MAEs, so 43.4 or 43.5) | 42.8 -> ? | UNSOURCED (left as written, note 1) |
| 215 | zone 24 alone 93.7 % | wb_validation: headline zone 24 MAE | 92.8 -> 93.7 | MOVED |
| 215 | raw mean error +62.7 / +47.5 / +21.5 / +93.1 | wb_validation: Raw zones 15, 17, 23, 24 mean% | unchanged | unchanged |
| 217 | 22,041 watersheds (0.7 %) without output | wb_output: annual NA 22041 of 3245453 | unchanged | unchanged |
| 239 | fingerprint 40,524,444 rows, 3,377,037 segments, sum 179854603.510890 | pcic_routed_compare: table line | unchanged | unchanged |
| 240 | coverage 290 of 315; 25 without; Liard 19, 08M 2, 08N 3, 09A 1 | pcic_routed_compare: calibration gauges line; sub-drainage list | unchanged | unchanged |
| 240 | balance at the 25: 25.8 % | pcic_routed_compare: "balance at these, held out" | 27.0 -> 25.8 | MOVED |
| 240 | 47 groups with no routed segment; SKGT 1 of 6,935 | segment_output: By watershed group | unchanged | unchanged |
| 241 | MAE 23.1 vs 27.6 | pcic_routed_compare: `all` mean abs | unchanged | unchanged |
| 241 | median 13.1 vs 17.9 | pcic_routed_compare: `all` median abs | 18.0 -> 17.9 | MOVED |
| 241 | within ±20 % 64 vs 54 | pcic_routed_compare: `all` +-20 % | unchanged | unchanged |
| 241 | bias +2.5 vs +8.9 | pcic_routed_compare: `all` bias | +9.0 -> +8.9 | MOVED |
| 241 | routed closer at 61 % | pcic_routed_compare: `all` routed closer % | 59 -> 61 | MOVED |
| 241 | headwater (218) 26.9 vs 31.0 | pcic_routed_compare: headwater | unchanged | unchanged |
| 241 | nested (72) 11.7 vs 17.4 | pcic_routed_compare: nested | 17.2 -> 17.4 | MOVED |
| 241 | 1,000–10,000 km² 11.0 vs 21.6 | pcic_routed_compare: 1,000-10,000 km2 | 22.3 -> 21.6 | MOVED |
| 241 | better in the Peace (19.0 vs 21.0) | pcic_routed_compare: Peace mean abs | level 19.0/19.2 -> better 19.0/21.0 | REWORDED |
| 241 | level in the Fraser (27.2 vs 27.4) | pcic_routed_compare: Fraser mean abs | better 27.2/28.4 -> level 27.2/27.4 | REWORDED |
| 241 | Columbia 24.6 vs 33.1 | pcic_routed_compare: Columbia | 32.7 -> 33.1 | MOVED |
| 241 | coast 19.2 vs 25.1 | pcic_routed_compare: Coast | unchanged | unchanged |
| 241 | median better and closer at > half the gauges, all four basins | pcic_routed_compare: medians 11.9/17.1, 17.3/23.2, 13.0/16.1, 11.1/14.9; closer 64/61/62/60 | holds | unchanged |
| 242 | #103 period figures (−19.5 → −11.5, +18.7 → +15.8, 279 gauges, 40 %, 15 %) | #103 archive findings.md | — | Not rerun |
| 243 | 7 gauges under 20 %; named gauges; 97 vs 490 mm; Nechako −9 % to −29 % | pcic_routed_compare: 7-gauge table; routed r_err | unchanged (routed side) | unchanged |
| 243 | 283 left: routed 21.5 % | pcic_routed_compare: "without them (283 gauges)" | 21.5 | unchanged |
| 243 | 283 left: balance 27.3 % | same line | 27.2 -> 27.3 | MOVED |
| 244 | 178 gauges: annual 25.3, routed 26.3 | pcic_routed_compare: older annual table block | unchanged | unchanged |
| 244 | 178 gauges: balance 30.2 | pcic_routed_compare: balance (held out) | 30.3 -> 30.2 | MOVED |
| 244 | 175 left: 25.1, 25.2 | pcic_routed_compare: "without the gauges ... (175 left)" | unchanged | unchanged |
| 244 | 175 left: balance 30.5 | same line | 30.4 -> 30.5 | MOVED |
| 244 | tie between the two PCIC products | 25.1 vs 25.2 | holds | unchanged |
| 244 | 112 gauges: routed 18.1 % | pcic_routed_compare: "gauges routed scores that the annual table does not" | 18.1 | unchanged |
| 244 | 112 gauges: balance 23.5 % | same line | 23.3 -> 23.5 | MOVED |
| 244 | Hope gridded 2,477 m³/s, 0.93 | wb_output: PCIC VIC-GL line; data/basin/100_report.txt | unchanged | unchanged |
| 245 | routed r_err Stuart −2.5, Tsilcoh −0.4, 08KC001 −12.0, Muskeg +23.9, Nation −14.4 | pcic_routed_compare: per-gauge r_err | unchanged | unchanged |
| 245 | balance Stuart +4.1 | pcic_routed_compare: 08JE001 b_err | +2.7 -> +4.1 | MOVED |
| 245 | balance Tsilcoh +16.6 | 08JE004 b_err | +18.0 -> +16.6 | MOVED |
| 245 | balance 08KC001 +27.2 | 08KC001 b_err | +25.8 -> +27.2 | MOVED |
| 245 | balance Muskeg +26.1 | 08KC003 b_err | +24.3 -> +26.1 | MOVED |
| 245 | balance Nation +6.1 | 07ED001 b_err | +2.3 -> +6.1 | MOVED |
| 245 | routed closer at four of five, the balance only at Nation | per-gauge |r_err| vs |b_err| | holds | unchanged |
| 245 | 08KC001 4,227 km², SALR 1,794 (#28) | pcic_routed_compare km2; #28 | unchanged | unchanged |
| 255–259 | 4,538,224 lut rows; 96,431 off line; 58,705; 301 of 455; 203 of 390; 8,126; 7,218; 29,600 (counted at #57) | #57 | — | Not rerun |
| 259 | 72,242 off own line with both, none flips | segment_output: own_line FALSE | unchanged | unchanged |
| 260 | 3 of 290 fall to the balance, closer at 2 | pcic_routed_compare: pick section | unchanged | unchanged |
| 260 | pick 23.0, routed 23.1, balance 27.6 (290) | pcic_routed_compare: pick table | unchanged | unchanged |
| 260 | all 315: pick 23.2 % | pcic_routed_compare: pick, every gauge (315) | 23.3 -> 23.2 | MOVED |
| 260 | all 315: balance 27.5 % | pcic_routed_compare: balance, every gauge (315) | 27.5 | unchanged |
| 260 | 3 far-low side-channel gauges keep routed | pcic_routed_compare: per gauge 08KG003, 08MH141, 08KH006 pick rt | unchanged | unchanged |
| 261 | 4,907,441 FWA segments | segment_output: FWA segments | unchanged | unchanged |
| 262 | 369,217 no lut row; 50,280 type 1100 (#57); basin 999 60 watersheds | segment_output; #57 | unchanged | unchanged |
| 263 | 3,374,133 both, 2,904 routed only, 1,155,806 balance only | segment_output: both sources line | unchanged | unchanged |
| 264 | routed picked 3,219,925 | segment_output: picked routed | 3,213,337 -> 3,219,925 | MOVED |
| 264 | 71.0 % of segments with a value | segment_output: picked routed % | 70.9 -> 71.0 | MOVED |
| 264 | balance picked 1,312,918 | segment_output: picked balance | 1,319,506 -> 1,312,918 | MOVED |
| 264 | 157,112 under the cut | segment_output: "of them under the cut" | 163,700 -> 157,112 | MOVED |
| 264 | 4.7 % of segments with both | derived: 157,112 / 3,374,133 (segment_output) | 4.9 -> 4.7 | MOVED |
| 264 | Fraser 49,526 | segment_output: By basin, 100 flipped | 54,398 -> 49,526 | MOVED |
| 266 | Nechako groups 0.4 % of all flips | segment_output: "their share of all flipped segments" | 0.4 | unchanged |
| 266 | LEUT 1.5 % | segment_output: Nechako LEUT flip % | 1.5 | unchanged |
| 266 | UEUT 1.6 % | segment_output: UEUT flip % | 1.7 -> 1.6 | MOVED |
| 266 | UNRS 0.5 % | segment_output: UNRS flip % | 0.6 -> 0.5 | MOVED |
| 266 | LNRS 0.3 % | segment_output: LNRS flip % | 0.3 | unchanged |
| 267 | GUIC 71.4 % | segment_output: groups > half, GUIC flip % | 72.7 -> 71.4 | MOVED |
| 267 | the one group where more than half flip | segment_output: "Groups where more than half ... (1)" | holds | unchanged |
| 267 | 08LG056 19 mm vs 55 observed | fwapg's older table, #57 | — | Not rerun |
| 268 | 1000: 4.9 % | segment_output: edge_type 1000 flip % | 5.1 -> 4.9 | MOVED |
| 268 | 1200: 4.7 % | segment_output: edge_type 1200 flip % | 5.1 -> 4.7 | MOVED (sentence split from "and of", note 2) |
| 268 | 1250: 0.6 % | segment_output: edge_type 1250 | 0.6 | unchanged |
| 268 | 1410: 11.4 % | segment_output: edge_type 1410 | 11.8 -> 11.4 | MOVED |
| 268 | 1400: 9.5 % | segment_output: edge_type 1400 | 10.9 -> 9.5 | MOVED |
| 268 | 1450: 5.1 % | segment_output: edge_type 1450 | 5.3 -> 5.1 | MOVED |
| 269 | order 1: 5.2 % | segment_output: order 1 flip % | 5.4 -> 5.2 | MOVED |
| 269 | order 7: 0.9 % | segment_output: order 7 flip % | 0.9 | unchanged |
| 271 | 0.97–1.02, median 1.003 (#103) | #103 | — | Not rerun |
| 282 | dry interior 42.8 % over 40 gauges, zone 24 92.8 % | wb_gauge_diversion (dry, 24 rows); subsection's Produced by | — | Not rerun (note 1) |
| 289 | #45's correction rule: 42.8, 27.5, 30.7 + 0.5, 17.6 + 1.0, 3 points, 0.03 | #45's findings, registered against the replaced fit | — | Not rerun (note 8) |
| 292–312 | #45 term diagnosis: 193 gauges / 192 basins, 174 basins, 1.00, 0.99–1.01, 1 %; zone table; P/AET ratios; r = 0.32 / −0.04; ω; 8 of 8; ECCC stations and ratios | wb_term_diagnose_20260717.txt; #45 write-up | — | Not rerun |
| 316–325 | #50 plateau P: R 1.18, 1.51, 1.63, D 1.09, 1.07–1.14, 0.98–1.28, 1.19, 1.20, 1 of 42, 29 %, 21 %, 1.00, 1.01, 0.91, 1.12, 1.61/1.51/1.16, file facts | wb_plateau_p.txt | — | Not rerun |
| 328–338 | #53 gauge side: 117,945 rows; zone 24 9 gauges 92.8 %, 0, 0.5; dry 40, 42.8 %, 1, 1.2; 0–2 mm, 26–245 mm; Greata +386 %, 243 vs 50; 14 %; 11 / 9 / 10 / 8 groundwater; 8.5 vs 49 mm | wb_gauge_diversion_20260717.txt | — | Not rerun |
| 340 | small basins +14.3 % median, raw +1.9 % | wb_small_basin_20260717.txt | — | Not rerun (note 9) |
| 340 | blending at 20 km raises small median to +16.5 % | wb_zone_candidates_20260717.txt | — | Not rerun |
| 346 | 946da43, 353721a, twelve unsuffixed reports, 24 of 24 basins | other release, tag `aet-15-record` | — | Not rerun |
| 367 | CGIAR about 33 % (37 % headwater) | wb_aet_compare: `cgiar` all / head (32.6 / 36.7) | 33.0/37.4 -> 32.6/36.7, rounds the same | unchanged |
| 367 | `cfu` about 28 % (31 % headwater, also nested selection) | wb_aet_compare: `cfu` all / head; (d) headwater (27.5 / 30.6 / 30.6) | rounds the same | unchanged |
| 367 | in sample 22 % | wb_validation: in-sample all MAE 21.7 | unchanged | unchanged |

## REWORDED clauses

1. Line 115 ("The gate"). Old: "**On the shipped fit** `cfu` is kept by the margin arm: 30.72 % adjusted against 30.69 % raw on headwater gauges, 17.62 % against 21.52 % on nested ones". New: "**On the shipped fit** `cfu` is kept by the headwater arm: 30.57 % adjusted against 30.69 % raw on headwater gauges, 17.8 % against 21.5 % on nested ones". The new GATE line reads PASS, and `wb_refit_accept` R1 (c) gives the gate arm as headwater.
2. Line 212 ("Skill of the shipped fit"). Old: "On headwater gauges it ties raw (30.72 % against 30.69 %, "The gate")". New: "On headwater gauges it beats raw by a little (30.57 % against 30.69 %, "The gate")".
3. Line 241 (routed against the balance, by basin). Old: "routed's mean is better in the Fraser (27.2 against 28.4), level in the Peace (19.0 against 19.2), and better in the Columbia (24.6 against 32.7)". New: "routed's mean is better in the Peace (19.0 against 21.0), level in the Fraser (27.2 against 27.4), and better in the Columbia (24.6 against 33.1)". The Fraser gap is now 0.2, the size the old text called level in the Peace.

## Notes for the rewrite (nothing below was edited)

1. **The dry-zone 42.8 % (line 215) is stale and has no row to read again.** It is the 40-gauge MAE over zones 15, 17, 23 and 24. The new zone rows of `wb_validation` give 43.48 ± 0.05 (only 43.4 or 43.5 is possible), and no tracked report prints it on the new fit. Line 215 now reads 42.8 % beside zone 24's new 93.7 %. Line 282 and line 289 keep 42.8 / 92.8 because they belong to #45 and #53, whose reports were not rerun.
2. Line 268: "5.1 % of single-line main flow (1000) and of construction main flow (1200)" had to become two figures (4.9 % and 4.7 %), because the two no longer agree.
3. Line 115: the nested pair is now given to one decimal (17.8 against 21.5), because the new `wb_validation` GATE line prints only the headwater pair to two decimals. `wb_refit_accept` R1 (c) has nested 17.80. Raw is unchanged at 21.52, which only the old copy of the report prints.
4. Line 64 (#89's reasoning): the incumbent was set after seeing `cfu` and `fu` 0.9 points apart. On the refit they are 0.7 apart. The sentence is in the present tense, so the new value went in, but the paragraph is #89's history and you may want it to keep 0.9 as what was seen.
5. Line 115: `wb_gate_main_stems.txt` (not rerun) says 2 of 20 variants change arm under #47's rule, both `fu35`, scored on the old run. On the refit `cfu` itself moved from the margin arm to the headwater arm. In the new `wb_aet_compare` only `fu35` is still marked adjusted*, at 28.9 against 27.6 raw.
6. The snow table (lines 134–146) is from `wb_share_snow_20260717.txt`, not rerun, and it now disagrees with the rerun donor report on figures they share. The regression's monthly-flow NSE is 0.727 in the snow table and 0.744 in the donor report. The regression's May–June peak-month error is −12.7 % in the snow table (line 144) and −14.0 % in the donor report (line 176).
7. Rounding of .5 values: −73.5 is kept as −74 (line 174); +212.5 → +213, +247.5 → +248 and −17.5 → −18 (line 193), each rounded half away from zero.
8. Line 289 is #45's correction rule, with thresholds fixed against the replaced fit (42.8, 27.5, 30.7, 17.6). It was left as registered.
9. Line 340: the +14.3 % small-basin median is the replaced fit's, from `wb_small_basin`. The new `wb_validation` gives +16.5 % for < 100 km² under the headline, which equals the blended candidate's figure quoted in the same sentence.
10. Not figures, but now stale and outside what I was asked to edit: the opening paragraph (line 11) says the pooled-zone test names run `962a9cc2c4`. The new `wb_pooled_test` names `042b51cc4a`. Section 0's item 9 (line 38) still says "Each zone's coefficients apply up to a hard boundary."
