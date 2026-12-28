# Findings — Backlog move 44 (#341)

## Measured while planning (2026-12-27, throwaway probes; the build's reports replace these)

**Provisional daily flow archive** (`Parameter=6`, 610,828 rows, 298 stations, 2015-12-31 to 2026-12-02).
- 08MG022 is the only station whose every value is 0 (1,400 days). 14 others hold some zeros, the most 228 of 610 days (08EC014), and all read above 0 at some time.
- UTC-7 stations by stamp: 08:00 UTC at 18 (07E 1, 07F 11, 10B 5, 10C 1); 07:00 UTC at 20 (08N 19, 10D 1). The issue's 16 and 22 differ, 10D's stamp among them. No station carries both stamps.
- Day label against HYDAT 20260717's day at lags −1, 0, +1, by mean absolute log difference: lag 0 is best at all 271 stations compared (239 UTC-8, 19 UTC-7 at 07:00, 13 UTC-7 at 08:00). At 08:00 UTC-7 stations 80 to 100 % of days match within 0.5 % at lag 0. So no label is a day off.

**Five Mile Creek, 08NH0001.** Median daily ratio by year, the gauge (08NJ168 to 2015, then 08NH0001) over each reference:

| reference | 1983–2015 range | 2020 | 2021 | 2022 | 2023 | 2024 |
|---|---|---|---|---|---|---|
| 08NJ130 | 6.58–17.14 | 13.82 | 37.17 | 51.72 | 18.30 | 9.57 |
| 08NJ026 | 0.42–0.99 | 0.69 | 2.06 | 2.48 | 0.97 | 0.66 |
| 08NJ160 | 0.14–0.29 | 0.29 | 0.71 | 0.80 | 0.26 | 0.20 |
| 08NE087 | 0.83–1.83 | 1.33 | 4.06 | 4.66 | 1.36 | 1.13 |
| 08NH115 | 8.12–25.55 | 16.36 | 75.57 | 109.09 | 17.01 | 12.44 |

- All five agree, so the reference gauge is not the cause. The November 2021 atmospheric river is not the start: ratios are already high in August and September 2021.
- Monthly means in January to March 2022 are 7.63, 6.95 and 4.70 m³/s; the federal gauge's means for those months are 0.21, 0.20, 0.27 and its highest January day 0.85.
- Monthly test (the month's ratio above its 1983–2015 maximum for that calendar month): at most references in every month from January 2021 to April 2023 except June 2021 (2 of 5), and in October 2016 alone outside that span. From August 2021 to March 2023 it is every reference in all but April 2022 (4 of 5).
- The days are not marked: 360 of 362 in 2021 and 349 of 352 in 2022 are `provisional` (fully graded). The cause at the gauge (rating, shift or stage sensor) is not in the files read.

**The snap.** On the local database today's snap gives the shipped stations file's pick at 352 of 352 calibration rows. 453 accepted, 8 off their watershed's own line. Nearest own-line river segment with an area within 2 % of the pick's:

| gauge | set | snapped to (m away) | river segment (m away) | among the 5 candidates |
|---|---|---|---|---|
| 08KG003 Baezaeko | calibration | 700413029 (106) | 700413104 (110) | yes |
| 08KH006 Quesnel | calibration | 702643498 (117) | 702643531 (62) | no: the river's nearest segment has no lookup polygon |
| 08MH141 Coquitlam | calibration | 701621540 (61) | 701621626 (14) | yes |
| 10BB002 Kechika | calibration | 226010359 (554) | 226010490 (90) | yes |
| 10BC001 Coal | calibration | 31026202 (95) | 31026317 (91) | yes |
| 07GC001 Wapiti above Mistanusk | test | 187017911 (93) | 187017806 (166) | the river's candidate is below the creek, area 9 % larger |
| 08BB001 Taku | test | 69080419 (52) | 69080748 (327) | no |
| 08GE001 Klinaklini West Channel | test | 86106629 (217) | 86106710 (779) | no; a channel by name, stays |
| 08NM050 Okanagan at Penticton | baseline only | 707355669 (571) | 707355445 (19) | yes |

- Preferring any own-line candidate inside the snap's 10 % tolerance would move 07GC001 to below Mistanusk Creek. The 2 % limit is what stops that.
- Over all 2,269 BC HYDAT gauges with a drainage area: 1,867 accepted, 37 off their own line. With the same watershed code, 2 % and 500 m, 29 move: 7 of the 453; 10 other natural gauges (08EE002, 08FB001, 08GA009, 08KD003, 08NA004, 08NA005, 08NB006, 08ND004, 08NJ007, 08NJ008); 12 regulated (08HB001, 08LC003, 08LF060, 08MC016, 08MG025, 08MH044, 08NE098, 08NG036, 08NH053, 08NM050, 08NM163, 08NM227).
- 8 stay: 3 have the river beyond 500 m (08GE001 at 779, 08MH028 at 634, 08PA004 at 697), 4 have it 1.5 to 2.7 km away (08MF047, 08MF064, 08NH064, 08NM162), 1 has none within 3 km (08NH093). No gauge's nearest match has another watershed code.
- Published mean annual flow at the old and new segment, balance then routed (m³/s): 08KG003 2.315 / 2.315, 0.151 / 1.829; 08KH006 191.4 / 190.5, 0.276 / 221.4; 08MH141 6.038 / 6.083, 0.991 / 8.931; 10BB002 179.6 / 179.5; 10BC001 20.65 / 20.20 (2.2 %); 07GC001 56.12 / 56.12, 0.014 / 40.7; 08BB001 364.2 / 364.2, 1.53 / 288.1.

## What the edits stale

- `R/wet_station_daily.R`: `tf_inputs_code` (#325's inputs; `tf_inputs_read()` then refuses the cache) and `tbl_code_files` (the logger baseline's code md5). `R/wet_temp_daily.R`: `tbl_code_files`. Neither is in `tb_code_files`, `air_code_files` or `trait_code_files`; `scripts/discharge_publish_own.R` lists both as reaching no table.
- `R/wet_station_snap.R` is in none of those lists.
- Any file under `R/`, and the regulation and join tables: the donor cache's key.
- `scripts/departure_site.R`: the bundle refuses series made by another version, so all seven site runs and their snow runs.
- `scripts/temp_flow_inputs.R` reads whichever frame the baseline's report names, now a newer one than #325 ran on, so a rerun is not like for like. `tf_inputs_read()` already refuses the cache on its frame (edfbc29809 against df0de9be8a).
- 08JC017 (131.4 km², 10 baseline years) is in Naver's box and departure pool; 08NJ168 is in no site's box, only in the donor test.
- `scripts/station_regulation.R` compares with the status file at `a08f3207`, not with the one shipped now.

## Issue context

**If we do it:** each non-HYDAT station's regulation status reads the published flow as it ships; Five Mile Creek's two outlying provincial years are explained before anything reads the joined record; the readers' documentation says which stations' day stamps are UTC-7 and what hour each stamp is; and the departure scripts read the two joined gauges' own 1981–2010 baselines into recent years; a provisional discharge record that is 0 on every day is dropped, flagged or documented, so a caller can tell it from flow; and `wet_station_snap()`'s `lake` on a refused snap is `NA` or documented as the snapped candidate's; and a gauge named for a river is snapped to the river's own segment, not a side channel or connector the watershed lookup gives the river's area. **If we never do:** the statuses rest on the build before blending, the joined record carries two unexplained years, `wet_temp_daily()`'s documentation names only some of the UTC-7 basins and a comment gives 16 stations' stamps the wrong hour, a departure at Corkscrew or Five Mile Creek is read from donors alone, a level-only gauge's provisional record reads as a dry stream with nothing saying so, and a refused snap carries a `lake` flag computed for another stream with nothing saying so, and a few gauges keep reading a side channel's or a connector's routed flow.

Order: `planning/backlog.md`, move 44. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 51, 52, 56, 53. It waits on PR #337 (#325's pull request), whose inputs cache is keyed on `R/wet_station_daily.R`, and on moves 34, 37, 38, 40, 41 and 42 (`CLAUDE.md`; with 34 also the chinook sites bundle, the comparison article and `research/chinook_sites.md`), and on move 47 (batch 60's count of segments that take a polygon's area from further down their river, which the snap's area rule reads). **What the count settles here** (`data/checks/segment_lut_area.txt`): 11 of the 336 accepted calibration gauges and 2 of the 117 short-record ones sit on such a segment, 07FD004 the furthest off at 6.3 %, 08NP004 at 2.7 % and the rest under 1 %; it counts accepted snaps, not whether another area would accept or choose differently. The segments' published area changes in #373 and #374, not in the snap. Two regulation stations there publish the balance, HRB2634 and 08LG0013, so #374 can move their shares.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 51: station sources on the blended build

**Why here:** #335 reruns `scripts/station_regulation.R` from its WFS snapshot (no new request) on the blended build, whose regulation report still names the catalog digest of the build before it; a station moves only where its licensed share crosses 10 % of a `pick` that is the balance. #321 finds why 08NH0001's 2021 and 2022 provincial years, joined under 08NJ168, sit two to three times above every HYDAT year against the reference gauge (a rating change or gauge move, the reference gauge in the November 2021 atmospheric river, or the days' provincial status), before batch 53 reads the joined record as one series. The join table records the regulation table's md5, and `wet_hydat_joins()` refuses a joined number when it differs, so the join reruns once, after both. The donor test reads the regulation table too, so batch 53's donor report moves for this reason and for #316's, which the plan attributes apart. #335 was filed by move 34, so it joins a move other than that one.

**Touches:** `scripts/station_regulation.R`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `scripts/station_hydat_join.R`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `scripts/station_hydat_join_rule.R`, `tests/testthat/test-station_hydat_join_rule.R` (only under an amendment), `research/station_sources.md`, and a new `scripts/station_hydat_join_years.R` with its report under the checks folder (named at the plan gate)

**Decided at the gate:** a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days), never decided by the plan; the join's registered rule changes only by a dated amendment.

| issue | title |
|---|---|
| #335 | Station regulation statuses on the blended discharge build (from move 34) |
| #321 | Why 08NH0001's 2021 and 2022 provincial years sit far above every HYDAT year |

## Batch 52: the UTC-7 stations' day stamps and all-zero records in the readers

**Why here:** #317 names the basins UTC-7 covers in `wet_temp_daily()`'s documentation (the Peace, the Liard, and the Columbia and Kootenay basins), where it says "the Peace and parts of the Kootenays". #319 corrects the comment above `wet_provisional_daily()` in `R/wet_station_daily.R`, which says every daily flow stamp is 08:00 UTC, local midnight: at the 16 UTC-7 stations with flow in the Peace and the Liard it is 01:00 local standard time; and it measures whether those days' date labels match the day each mean covers. Both came from move 43's re-read and need one read of the archive's stamps by station. Their edits under `R/` land before batch 53 reruns the donor test, whose cache is keyed on every file there, so that cache is built once. #339 joins them: `wet_station_daily()` returns 08MG022's provisional discharge (Harrison River below Morris Creek, no HYDAT discharge) as 0 on every one of its 1,400 days, most likely a level-only gauge. The same read of the archive's provisional discharge by station counts the stations whose every day is 0, and the reader drops them, flags them in `status` or documents the case. #325's inputs script drops such a record itself, and on its pull request `R/wet_station_daily.R` keys that script's inputs cache, so once it merges any edit here, the comment fix included, stales #325's three reports and the cache move 45 reads: this batch follows that merge, and its plan says whether that filter stays. If #339 is documented or flagged, the text also goes where wet describes the provisional source.

**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, `CLAUDE.md`, `research/station_flow_departure.md`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt`, `research/station_temperature_fill.md` (the last eight only where the gate's choices reach them; the research file quotes the three reports' numbers on #325's branch), and a new `scripts/station_day_stamps.R` with its report under the checks folder, if the label check is kept as a script (named at the plan gate)

**Decided at the gate:** the owner's: an all-zero provisional record dropped, flagged in `status` or documented, since each changes or explains what `wet_station_daily()` returns; whether #325's input chain reruns on the archive as it then stands or its reports stay as #325's record; and, if the label check finds days labelled a day off, that fix, which changes what `wet_station_daily()` returns at those stations, goes to the owner too.

| issue | title |
|---|---|
| #317 | wet_temp_daily() documentation: the UTC-7 stations are the Peace, the Liard and the Columbia and Kootenay basins |
| #319 | Daily flow stamps at 16 UTC-7 stations are 01:00 local standard time; the comment says local midnight |
| #339 | wet_station_daily() returns an all-zero provisional discharge record as flow (08MG022) |

## Batch 56: the snap: the lake flag on a refused snap, and gauges off their watershed's own line

**Why here:** #345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the refused candidate's upstream area without reading `accepted`, so it can be `TRUE` or `FALSE` for a stream the gauge is not on. wet's analyses read `lake` only on accepted snaps, so no wet output moves; a caller outside wet reads it. #361: the snap keeps the candidate whose upstream area is closest to the gauge's, and a side channel or short connector that the watershed lookup gives the river's polygon carries the river's area, so it can win by a fraction of a per cent; at 08KH006, 08MH141 and 08NM050 the published flow there is routed PCIC on that channel (0.007 to 0.99 m³/s) where the river's own segment, 14 to 62 m away, reads 8.9 to 221. 5 of the 336 accepted calibration stations and 3 of the 117 test stations are off their watershed's own line. The batch decides how the snap treats such a candidate, leaves a gauge on a side channel by name where it is, and measures which stations move and what each move stales (with `scripts/station_snap_sweep.R` taught to compare two versions of the snap, or a new script: over the water balance's stations, the departure scripts, the temperature baseline's frame, the article bundles and maps, the air station check, and the channel-scale pilot, which is measured and not rerun; the station regulation table keeps its own copy of the picker under its registered rule, and the logger sites are placed with that copy, so neither moves). The snap takes each candidate's area through the lookup move 47's batch 60 counts, so this move waits on move 47. #361 was filed by move 46, so it joins a move other than that one. Both edits are under `R/`, so they land before batch 53 reruns the donor test, whose cache is keyed on every file there, as batch 52's edits do.

**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `research/station_snap.md`, `scripts/station_regulation_lib.R` (its comment's line reference), `research/station_sources.md`, and the comparison's report; only where the gate reaches them, `scripts/wb_stations.R`, `data/checks/stations_wb_20260717.txt`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`

**Decided at the gate (the owner's):** `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped candidate and means something only where `accepted`. For #361, the rule for a candidate off its watershed's own line, shown with the stations it moves (up to 8 of the 453 accepted), and whether the stations file and the fit are rebuilt in this move (a refit, which reruns every report the fit feeds) or the change rides the next HYDAT release's refit; the baseline's three gauges stay where move 46's gate left them (the owner, 2026-12-20) unless the owner reopens that answer.

| issue | title |
|---|---|
| #345 | wet_station_snap() sets lake on a snap it refused |
| #361 | Station snap can put a river's gauge on a side channel or connector |

## Batch 53: the joined gauges in the departure scripts

**Why here:** #316 has `scripts/departure_site.R` and `scripts/departure_donors.R` read the two HYDAT gauges the provincial station at their site continues (Corkscrew Creek, 08JC017 by 08JC0002; Five Mile Creek, 08NJ168 by 08NH0001) with `c("hydat", "bcenv")` where `wet_station_list()`'s `continues_hydat` names the gauge, each day counted once across a station's own and joined numbers. Both scripts' registered rules read HYDAT approved days only, so provincial days enter only by a dated amendment to each. The tracked reports whose box holds either gauge are rerun (Naver Creek's two site reports, their two snow reports and the donor report); where Naver's numbers move, the chinook sites bundle and the comparison article follow. The bundle refuses a site series made by another version of the site script, so an edit to it reruns all seven site runs and their snow runs. `scripts/departure_pcic.R` scores 1951–2012, before any provincial day, so it stays #122's record. It reads the join batch 51 checks, and rebuilds the donor cache once, after batches 52 and 56. Split from move 26, so it joins a move other than that one.

**Touches:** `scripts/departure_site.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`, `tests/testthat/test-departure_donors_rule.R`, `data/checks/departure_site_naver_bulk_20260717.txt`, `data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_naver_bulk_20260717.txt`, `data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data/checks/departure_donors_20260717_20261028.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `research/chinook_sites.md`, `research/station_sources.md`, `CLAUDE.md`

**Decided at the gate (the owner's, two registered rules):** provincial days admitted by a dated amendment to `scripts/departure_site.R`'s header rule ("HYDAT approved days only") and to `scripts/departure_donors_rule.R`, each day counted once across a station's own and joined numbers.

| issue | title |
|---|---|
| #316 | Read the joined HYDAT gauges in the departure scripts |



## Found while building, 2026-12-28 (not fixed here)

- `R/wet_temp_fill.R` (lines 84-85) still says UTC-7 is "the Peace and parts of the Kootenays". The file is in `tb_code_files`, so an edit stales the temperature baseline's recovery report; noted on #336, which edits that file.
- `DBI::dbConnect(RPostgres::Postgres())` crashes R inside a `parallel::mclapply()` fork on macOS; a PSOCK cluster whose workers load the package works.
- At 08NJ008 the balance's published flow falls from 820.3 to 775.4 m3/s (-5.5 %) between two segments whose snapped areas differ by 0.11 %. Not explained; it is not a balance gauge.
- `scripts/air_station_check.R` takes over 14 minutes and up to about 18 GB of memory. Rerun after the snap change, its report is byte-identical.
