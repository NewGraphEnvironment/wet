# Chapman, Kerr & Wilford (2018): the BC Water Tools method, and what a reimplementation must decide

**Verified:** 2026-11-13 (the main-stem gate, #47; routed PCIC and the pick rescored on fwapg 5d50cc1's rebuild, which places the Nechako Reservoir, fwapg#24; `fit_20260717` refit under province run `768876badf`, rekeyed inputs identical to `92b893c4da`'s, #163); 2026-10-24 (`fit_20260717` refit under the reproducible province run `92b893c4da`, #76); 2026-10-20 (the daily shape published in `segment_daily`, #99); 2026-10-18 (routed PCIC and the pick rescored on its 1981–2010 run, #103); 2026-10-17 (the daily shape, #70); 2026-10-14 (the rest) · **Issues:** #5 (found), #11 (built and validated), #15 (ET experiment), #18 (MOD16 challenger), #39 (scored against fwapg across PCIC's coverage), #43 (refit on HYDAT 2026-07-17; pooled zones settled), #45 (dry-interior term diagnosis), #58 (scored against PCIC routed flow, replacing fwapg's annual table), #16 (snow predictors for the monthly shares), #70 (the daily shape within the month), #103 (routed PCIC over 1981–2010), #47 (the main-stem gate) · **Produced by:** desk research (sections 1–7), the #11 build and the #15, #18 and #45 experiments (section 0): `scripts/wb_inputs.R`, `wb_stations.R`, `wb_province.R`, `wb_validate.R`, `wb_aet_compare.R`, `wb_output.R`, `wb_term_diagnose.R`, `pcic_routed_compare.R`, `wb_share_snow.R`, `wb_shape_daily.R`. Reports: `data/checks/wb_*.txt`, `stations_wb.txt` and `climr_eccc.txt`. **Status:** built. The shipped model uses CGIAR AET constrained from below by a Fu–Budyko AET. A rule fixed before scoring chose it (#15). Blocked-CV MAE on annual runoff was 27.7 % (31.2 % headwater) on the 2025-10-14 fit, against 33.1 % (38.1 %) with CGIAR alone (section 0). Since #43 the shipped fit is on HYDAT 2026-07-17: 27.5 % (30.7 % headwater) at 315 gauges, pooled zones settled on gauges no fit uses, and the zone adjustment kept by a recorded decision ("Refit on HYDAT 2026-07-17") until #47's gate, which also scores the main stems through the nested gauges, kept it by its own margin ("The main-stem gate"). MOD16 was scored against it under a second pre-set rule (#18) and does not replace it. Since #16 the monthly shares also use ERA5-Land snow (melt date and peak SWE), kept by a third pre-set rule: held-out median share NSE 0.856 → 0.874 on the shipped fit.

Legend: **[S]** stated in the source cited · **[I]** inferred · **[U]** unknown or not published. Sources are listed at the end; all are online.

---

## 0. As built in `wet` (#11), and what the validation showed

### Inputs, all on CGIAR's 30″ grid over BC

- **P and T:** climr 1981–2010 monthly normals. The reference map is downscaled onto a Copernicus GLO-90 DEM, shifted by the mean of the MSWX-blend anomalies over 1981–2010.
  - Averaging the anomalies first matches climr's per-year point average within 0.1 %.
  - Against 57 ECCC 1981–2010 WMO normals: MAP ratio median 1.03, MAT difference median about 0 °C (`data/checks/climr_eccc.txt`).
  - The ClimateNA series was tried first. Its 1° anomalies are NA over Haida Gwaii and northern Vancouver Island, which blanked about 160 k land cells.
- **AET:** CGIAR Soil-Water Balance v3 (CC0), annual and monthly. No land-cover ratio. Since #15 the annual AET that ships is `max(CGIAR, Fu–Budyko)` (below, "The ET experiment"). The monthly shares still use CGIAR's monthly AET.
- **Zones:** the extended BC Hydrologic Zones (43 features, 29 in BC).
- **Snow (#16), for the monthly shares only:** cd's ERA5-Land annual `snowmelt_doy_50` (calendar day by which half the year's melt has happened) and `swe_max` (peak SWE), averaged per 0.1° cell over 1981–2010 (`wet_snow_normals()`, `cd_baseline()`'s definition) and resampled bilinearly. `swe_max` is capped at 3,000 mm per cell: ERA5-Land's glacier points carry 5,000–10,000 mm of perennial snow (513 cells of cd's BC extent over 5,000 mm; 584 capped in the grid's crop, `data/checks/wb_inputs.txt`). Mask cells ERA5-Land has no cell for (the coast) are filled from neighbours: 45,879 cells for each layer in 36 passes (the province run's `ex_filled_cells.txt`, gitignored). `snowmelt_doy_50` is a calendar-year statistic, so on maritime cells whose melt straddles the new year it is bimodal (835 cells melt before day 60 in at least a fifth of years); it is used as published.

### Stations

- 352 natural HYDAT stations with ≥ 10 complete years in 1981–2010.
- 309 snapped to FWA within ±10 % area (median ratio 1.000).
- 290 calibrated on: basin ≥ 95 % in BC and on the grid. They fall in 93 blocked folds (WSC sub-sub-drainages); 218 are headwater gauges and 72 nested.

### Choices where the paper is silent (section 7)

The item numbers refer to section 7.

- **2:** the gauge period matches the 1981–2010 normal.
- **3, 5:** a different ET product and land cover, with no land-cover ratio.
- **7:** area-weighted catchment integration on one analysis mask.
- **8:** the residual is fitted as obs − pred and added.
- **9:** zone intercept + P per zone, applied through zone-share-weighted upstream means, so fit and application agree exactly. Zones with fewer than 8 dominant gauges are pooled.
- **10:** cells stay signed; the output is floored at 0.
- **11:** no final adjustment to the gauges.
- **12:** blocked CV and leave-one-out are reported separately from in-sample.
- **13, 14:** OLS on shares, floored at 0 and renormalised.
- **15:** monthly regressions pooled over the province.
- **16:** predictors per watershed, as upstream means. Since #16 the shares' static predictors are elevation, easting, northing, `snowmelt_doy_50` and `swe_max`.
- **20:** 365.25 days a year, February 28.25, so months sum to the year.

### Skill with CGIAR AET, as built in #11 (`data/checks/wb_validation_aet-cgiar.txt`)

Annual runoff; percentages are mean absolute error. This table is the #11 model. The model that ships since #15 is scored in the next section.

| Model | All 290 | Headwater | Nested | Within ±20 % | Monthly NSE on shares (median) |
|---|---|---|---|---|---|
| Raw P − AET, no fitting | 34.7 % | 39.8 % | 19.4 % | 47 % | — |
| **Adjusted, blocked CV (headline)** | **33.1 %** | **38.1 %** | 17.9 % | 50 % | 0.87 |
| Adjusted, leave-one-out | 32.3 % | 37.8 % | 15.5 % | 54 % | 0.88 |
| Adjusted, in-sample | 22.6 % | 25.5 % | 13.8 % | 58 % | 0.88 |
| (transparency) every fold forced to one fitted "other" level for pooled zones | 39.1 % | 46.4 % | 16.9 % | 52 % | 0.87 |

**Pooled zones (decided in #43).** Zones with fewer than 8 dominant gauges are pooled.
- **The pre-set specification** gave them one fitted "other" level. Under it the gate **fails**: headwater blocked CV 46.4 % against raw 39.8 %. The level's ~+170 mm intercept lands on dry pooled zones (17, 06, 04).
- **The "none" variant** (no adjustment for pooled zones) was added **after** seeing that result. An inner blocked CV on each fold's training stations then chose between the two, and all 93 folds (and the all-station fit) chose "none". The gate passes: 38.1 % against 39.8 %.
- **This was mildly optimistic.** Nesting guards the choice between the candidates, not the decision to offer "none". Which result decides what ships was left to the maintainer; flipping to raw P − AET is one line (`keep_adjust`).
- **Settled in #43 on gauges no fit uses** (see "Refit on HYDAT 2026-07-17" below): "none" is fixed by a pre-registered test on short-record gauges, so the caveat is retired.

**What the numbers say:**
- **The adjustment helps only a little out of sample, and only where a zone has its own coefficients.** Headwater stations under blocked CV (`data/checks/wb_validation.txt`):
  - with their own zone in the fold (n = 118): 34.1 % raw → 30.9 % adjusted;
  - pooled (n = 100): 46.4 % → 46.6 %.

  Most of the in-sample gain (22.6 %) does not transfer to ungauged basins.
- **Chapman's published figures:** MAE 16.1 %, 77.8 % within ±20 %, monthly NSE 0.92. They come from 45 gauges in two plains zones, and are likely in-sample or near it. Our in-sample 22.6 %, over 20 fitted zone levels, is the comparable number.
- **The error is concentrated.** Basins under 100 km² run at about 59 % MAE raw. The semi-arid interior plateaus (zones 15, 17, 23, 24) run +56 % to +234 % raw: CGIAR AET, capped by its own WorldClim P, is far too low next to climr's P there. Example: Greata Creek has P 746 mm and AET 281 mm, against 50 mm observed. The #15 experiment below addresses this.
- **Against routed PCIC near Prince George, the balance runs high at every gauge, and routed PCIC is closer at most** (#58, on the shipped 2026-07-17 fit; measured by `data-raw/segment_vignette_data.R` at wet 7b83959, and shown in `vignettes/segment-discharge.Rmd` until #71 replaced the Salmon River maps with a province map of the picked source; commits up to 6be3e11 reproduce the numbers; from a71cf36 (#71) the script no longer computes them).
  - Five calibration gauges are used: those within 30 km of SALR plus its outlet gauge 08KC001.
  - On SALR the balance gives a median 1.23 times routed PCIC per order ≥ 3 segment.
  - Held-out balance error at those gauges: +2 % to +26 %.
  - Routed PCIC, on its 1951–2012 run: 08JE001 Stuart −0.1 %, 08JE004 Tsilcoh +4 %, and 08KC001, which drains the group, −6.5 % (the balance +26 %). It is off at 07ED001 Nation (−12 %, the balance +2 %) and 08KC003 Muskeg (+31 %, the balance +24 %).
  - On the 1981–2010 run (#103, `data/checks/pcic_routed_compare_20260717.txt`): Stuart −2.5 % (the balance +2.7 %), Tsilcoh −0.4 % (+18.0 %), 08KC001 −12.0 % (+25.8 %), Nation −14.4 % (+2.3 %) and Muskeg +23.9 % (+24.3 %). Routed is still closer at four of the five, Muskeg now by 0.4 points; the balance is closer only at Nation.
  - Before #58 the same gauges were scored against fwapg's older annual table (#28, #43): it was within 5 % at the two small basins and 14–25 % low at the large ones. No gauge measures the SALR median itself: 08KC001's basin is 4,227 km², of which SALR is 1,794.
- **Routed PCIC is closer than the balance at the calibration gauges it covers, and ties fwapg's older annual table where that table had values once the far-low gauges are set aside** (#58; `scripts/pcic_routed_compare.R` → `data/checks/pcic_routed_compare_20260717.txt`; verified 2026-10-11; rescored on the 1981–2010 run 2026-10-18, #103; rescored on fwapg 5d50cc1's rebuild, which places the Nechako Reservoir, 2026-11-13, #163).
  - Table scored: `pcic.discharge_monthly`, run PNWNAmet historical 1981–2010, built at NewGraphEnvironment/fwapg 5d50cc1 (fwapg#25, with fwapg#24's Nechako Reservoir placement). Fingerprint: 40,524,444 rows, 3,377,037 segments, sum 179854603.510890. Until #163 it was fwapg 7c30f58's build of the same run (sum 178918222.786650), whose Nechako Reservoir segments carried almost none of the reservoir's runoff; the rebuild was found loaded on the machine with the full runs during #163's chain and adopted there. Until #103 it was the 1951–2012 run (sum 178035348.248310): first the frozen `whse_basemapping.fwa_stream_networks_discharge_monthly` (fwapg 341b078, loaded on m1 from fwapg#9's published `fwa_stream_networks_discharge_monthly.csv.gz`, sha256 b45c5230…26b7), and since #101 the same rows in `pcic.discharge_monthly`. Each gauge's annual mean is the mean of the 12 monthly means on its snapped segment, in mm over wet's accumulated area.
  - Coverage: 290 of 315 gauges. The 25 without it are mostly the Liard (10A–10C, 19), plus 08M (2), 08N (3) and 09A (1). Groups with no routed segment at all (48): 35 in the Liard (FWA 200-692231); the Hay's HAYR, KCHL and SHEK (200-893458); the Yukon headwaters' ATLL, GLAR, JENR, SWIR, TESR, TUTR and UJER (800); KUSR (960); and the Alsek's TATR (990). The Skagit (SKGT) has 1 routed segment of 6,935.
  - At the 290: mean absolute error 23.1 % against the balance's 27.6 %; median 13.1 % and 18.0 %; within ±20 % 64 % and 54 %; bias +2.5 % and +9.0 %. Routed is closer at 59 %. Headwater (218) 26.9 against 31.0; nested (72) 11.7 against 17.2; 1,000–10,000 km² 11.0 against 22.3. By basin, routed's mean is better in the Fraser (27.2 against 28.4; 30.7 on fwapg 7c30f58's build, when 7 of the 11 far-low gauges were Fraser's), level in the Peace (19.0 against 19.2), and better in the Columbia (24.6 against 32.7) and on the coast (19.2 against 25.1). Its median is better, and it is closer at more than half the gauges, in all four.
  - The period barely moves the annual scores (#103). On the 1951–2012 run routed scored 24.1 % (median 13.0 %, bias +0.2 %, closer at 59 %). With the 1981–2010 run, whose table total is 0.5 % higher, its bias rose about a point overall: by 3.8 points in the Columbia, while it fell by 3.9 in the Peace. By month it moves more. At the 279 gauges left without the far-low ones, routed's median monthly error in March–April went from −19.5 % to −11.5 %, and in July–August from +18.7 % to +15.8 % (the per-month table is in the #103 archive's `findings.md`, made by its `period_probe.R`). So the period was about 40 % of routed's spring shortfall and about 15 % of its summer excess. The rest is the seasonal shape the segment-discharge article attributes to PCIC's model (#67).
  - 7 gauges carry under 20 % of observed flow on their segment: side channels (08KH006 Quesnel, 08KG003, 08MH141), Ansedagan 08DB013 (fwapg#8) and three small creeks. Without them (283 left), routed scores 21.5 % and the balance 27.2 %. On fwapg 7c30f58's build there were 11: the four Nechako reservoir-lake gauges (08JA014/015/016/028) read routed flow of about zero, and on the rebuild they read −9 % to −29 % of observed, so their shortfall was placement (theirs, fwapg#24, fixed). Attribution, by fwapg's older annual table (no routing, no placement): where it is not far low (08KG003, 08MH141), the shortfall is placement or wet's snap, unresolved between the two; at 08NE039 Big Sheep Creek it is far low too (97 against 490 mm), so the shortfall is PCIC's runoff; at the four with no annual value (08DB013, 08DB014, 08EE028, 08KH006), unresolved.
  - Against fwapg's older annual table (`fwa_stream_networks_discharge`, gridded VIC-GL accumulated without routing) at the 178 gauges both PCIC products score: annual 25.3 %, routed 26.3 %, balance 30.3 %. Without the far-low gauges (175 left): 25.1 %, 25.2 % and 30.4 %, a tie between the two PCIC products. One of the three set aside, 08NE039, is far low in both PCIC products, so that one is PCIC's runoff rather than placement. What routed adds over the older table is coverage: 112 gauges the older table never scored (coast, order 8+ rivers), where routed scores 18.1 % and the balance 23.3 %. Routed is also closer than the balance where both PCIC products score (26.3 % against 30.3 % at the 178; 25.2 % against 30.4 % at the 175).
  - Not like for like: PCIC does not publish its calibration gauges, so its errors may be partly in sample, while the balance's are held out. Since #103 both cover 1981–2010 (routed covered 1951–2012 before). Observed flow is each gauge's complete years within 1981–2010, at least 10 of them.
  - Superseded: #39's scoring against the older annual table (183 gauges, 30.3 % against 25.3 %; the 18 large-river gauges it skipped scored 14.0 % for the balance) and the 2025-10-14 fit's figures. Those numbers stand in git history and the #39/#43 archives.
  - What the segment-discharge article says (#42's job-by-job guidance, revised in #58 and #57, cut to what `pick` does in #64 and #71): routed PCIC where it has a value, except where it is under a fifth of the balance on a segment's own line (26.8 % of those segments were in the Nechako Reservoir groups until fwapg#24's rebuild, 0.4 % since, which the article's bundle reads since #165, so the article no longer names the Nechako); a segment off its own line (side channels, connectors and waterbody connections) keeps routed; whichever has a value where only one does, so the balance in the Liard.
- **Per-segment flow carries both estimates, with routed PCIC the default where it is not far low** (#57; `scripts/segment_output.R` → `data/checks/segment_output_20260717.txt`, the gauge scores in `data/checks/pcic_routed_compare_20260717.txt`; verified 2026-10-11; rebuilt on fwapg 5d50cc1's routed table 2026-11-13, #163).
  - Table: per basin, `linear_feature_id, month, runoff_mm, q_m3s, coverage, source, period, pick`. Both sources are stored where both have a value. The balance reaches a segment through `fwa_streams_watersheds_lut`, so every segment of a fundamental watershed carries that watershed's value; routed varies per segment.
  - The pick (`wet_source_pick()`):
    - routed, unless its mean annual flow is under 0.2 × the balance's (`routed_far_low`, #58's far-low cut, here against the balance rather than observed flow); then the balance;
    - only a segment on its watershed's own line can fall to the balance (`routed_own_line_sql`: `blue_line_key = watershed_key` and the watershed's own code);
    - whichever has a value where only one does;
    - one pick per segment, for all 13 months.
  - Why only on its own line. The balance reaches a segment through the lut, and off the watershed's own line that is another line's flow. Of the 4,538,224 segments with a lut row, 96,431 are off their own line:
    - 58,705 side channels (secondary-flow edge types). 301 of 455 sampled type-1100 segments, and 203 of 390 type-1350, share a watershed with main flow on another blue line (LFRA, MFRA, UFRA, THOM, BULK).
    - 8,126 sitting in another code's watershed, mostly network connectors (7,218 of type 1410, almost none in a lake). Example: the Deadman River's connection in Kamloops Lake is in the Thompson's watershed.
    - 29,600 waterbody connections off the main line (mostly 1450, inside lakes and double-line rivers).
    Routed there is the line's own water. Its `runoff_mm` is NA there, because the lut watershed's accumulated area is another line's. Review caught this in two steps: a first version flipped side channels, and a second exempted them by edge type and missed the connections. The report now counts the full set: 72,242 segments off their own line have both sources, and none flips.
  - At the gauges, decided against the held-out balance: 3 of the 290 routed covers fall to the balance, and it is closer at 2. Mean absolute error is 23.0 % for the pick, 23.1 % for routed and 27.6 % for the balance; at all 315 gauges, 23.3 % for the pick and 27.5 % for the balance. On fwapg 7c30f58's build 7 fell to the balance (the four Nechako reservoir-lake gauges among them), with routed at 24.2 %; on the 1951–2012 run: 22.9 %, 24.1 % and 27.6 %; 23.2 % and 27.5 %. Three far-low gauges keep routed because they snapped to a side channel (edge type 1100): 08KG003 and 08MH141, which #58 attributes to placement or the snap, and 08KH006, which it leaves unresolved.
  - Province: 4,907,441 FWA segments.
    - 369,217 have no lut row (mostly edge types 1400/1450, also 50,280 side channels of type 1100), so neither source has a value. Basin 999's 60 watersheds hold no segment.
    - 3,374,133 have both sources, 2,904 routed only and 1,155,806 balance only (mostly basin 200's Liard, the Yukon headwaters in 800 and the Alsek in 990).
    - Routed is picked on 3,213,337 (70.9 % of segments with a value), the balance on 1,319,506. 163,700 of those have routed flow under the cut, 4.9 % of segments with both (Fraser 54,398). On fwapg 7c30f58's build: 3,154,131 (69.6 %), 1,378,712 and 222,906 (6.6 %; Fraser 113,604); fwapg#24's rebuild moved the picks of 59,206 segments, all but a few dozen in the Nechako Reservoir groups, with every balance row unchanged (#163, `data/logs/163/chain163_d.log` on the machine that ran it).
    - Moving routed from its 1951–2012 run to 1981–2010 (#103) moved 4,733 picks: 3,013 to routed and 1,720 to the balance, 0.10 % of segments with a value (the #103 archive's `pickmove.R`, run on m4 against the set-aside table). On the 1951–2012 run the counts were 3,152,838, 1,380,005 and 224,199.
  - Where it flips (shares of segments with both sources):
    - **Nechako Reservoir groups, 0.4 % of all flips** (LEUT 1.5 %, UEUT 1.7 %, UNRS 0.6 %, LNRS 0.3 %) since fwapg 5d50cc1 (#163). On fwapg 7c30f58's build they were 26.8 % (LEUT 97.4 %, UEUT 99.1 %, UNRS 98.3 %, LNRS 97.1 %): PCIC had 487 outlets there, 4 placed, 479 `broken_chain` and 4 `no_candidate`, and PCIC's tree routes the reservoir out through the Cheslatta, so the FWA's reservoir segments carried almost none of its runoff. Attribution: placement in fwapg#6's crosswalk (theirs; fixed by NewGraphEnvironment/fwapg#24's rebuild).
    - **GUIC (Guichon Creek), 73 %.** PCIC's runoff (theirs): its outlets are placed and carry PCIC's own flow, and fwapg's older unrouted table is as low at 08LG056 (19 mm against 55 observed).
    - **Elsewhere, on own lines, by edge type:** 5.1 % of single-line main flow (1000) and of construction main flow (1200), 0.6 % of double-line river main flow (1250), 11.8 % of network connectors (1410), 10.9 % of 1400 and 5.3 % of waterbody connections (1450).
    - **By stream order:** 5.4 % at order 1, falling to 0.9 % at order 7.
  - Definitions that differ between the sources:
    - Routed annual is the unweighted mean of 12 monthly means (#58), so its 12 monthly depths sum to 0.97–1.02 of its annual (median 1.003; 0.93–1.02 on the 1951–2012 run). The balance's sum exactly.
    - Routed `runoff_mm` is over wet's accumulated area of the segment's watershed, and its `coverage` is NA.
    - `bc_fraction` is not carried.
  - Since #103 both sources' rows are 1981–2010: routed is read from fwapg#25's 1981–2010 run, built from hydromosaic's daily series. Its rows were 1951–2012 before.
  - Projections: hydromosaic serves streamflow from 9 CMIP6 GCMs × SSP2-4.5 and SSP5-8.5, daily 1950–2100, on the same `subid`s as the historical run, so fwapg#6's crosswalk carries them unchanged (fwapg#25). Not built: add projection rows when a report needs them.
- **Large rivers are good.** Basins over 10,000 km² score 21 % raw MAE. At the major-river mouths (`data/checks/wb_output.txt`) the ratio of modelled to observed flow is 0.86–1.17:
  - Fraser at Hope 1.05 (PCIC through `wet`: 0.93), Thompson 1.17.
  - Columbia at Birchbank 1.05, although only 86 % of its basin is in BC.
  - Stikine 1.05, Peace 0.94, Skeena 0.86, Nass 0.86.
- **Zone steps.** The annual map ([wb_runoff_annual.png](wb_runoff_annual.png)) shows straight-edged steps where hydrologic zones meet. The method applies each zone's coefficients up to a hard boundary (§7 item 9). Blending each zone's coefficients across a band 20 km wide passed the rule registered for it in #199: headwater MAE 30.57 % against 30.72 %, nested 17.80 % against 17.62 %, and the median change in adjustment between neighbouring cells across a zone line 6 mm against 148 mm (`data/checks/wb_zone_candidates_20260717.txt`). The refit and republish that would ship it is #263.
- **No output.** 22,041 watersheds (0.7 %), on small coastal islands that the 30″ inputs do not cover.

### Refit on HYDAT 2026-07-17 (#43)

**Verified:** 2026-10-06 · **Produced by:** `scripts/wb_stations.R`, `wb_validate.R`, `wb_fit_accept.R`, `wb_pooled_test.R`, `wb_output.R` on m4 (logs `data/logs/43/` there) · **Reports:** `data/checks/*_20260717.txt`; rules pre-registered in `planning/archive/2026-10-issue-43-refit/findings.md`.

Since #43 the pipeline holds one fit per HYDAT release (`data/wb/stations_<release>.rds`, `data/wb/<key>/fit_<release>/`, `scripts/wb_fit_lib.R`). `WET_HYDAT_RELEASE` names the release, read from wet's per-user cache and checked against the file's `VERSION` (`wet:::wet_hydat()`, #46; `WET_HYDAT`, the path used before #46, is refused), and the shipped fit is `wb_shipped_release`.

- **The 2025-10-14 fit is reproduced exactly under the new layout.** Rebuilt from HYDAT and fwapg, `stations` and `monthly` are identical, and held-out predictions are identical for all ten AETs. #15 reproduces (cfu), and 24 of 24 output basins match. That fit stays as `fit_20251014`.
- **HYDAT 2026-07-17 adds no years.** The window is fixed at 1981–2010. It revises gross drainage areas: 336 stations snap within ±10 % against 309, giving 315 calibration gauges (29 new, 4 dropped). AET cfu was carried, not re-picked, until #81 re-decided it on this release (below).
- **Acceptance** (pre-registered: not more than 1.0 point worse): headwater blocked-CV MAE on the 209 headwater gauges common to both fits, 30.90 against 31.18. Passes.
- **The headwater gate fails by 0.03 point.** Adjusted scores 30.72 against raw 30.69.
  - On the same 209 gauges the old fit's raw (30.67) already beat its adjusted (31.18). The old gate passed on its full headwater set of 218. Nine of those fall outside the common 209: either dropped by this release (4 gauges are dropped in all) or now nested under its new upstream gauges.
  - Without the adjustment the main stems read low: Peace 0.77, Skeena 0.68, Nass 0.64, Fraser at Hope 0.93 of observed.
  - The user kept the adjustment through a recorded per-fit override with a 0.1-point tie tolerance (`adjust_override.txt`). #47's gate replaced it ("The main-stem gate", below).
- **Pooled zones, settled on short-record gauges** (natural, 1–9 complete years, never in a fit). There were 110 after the screens, each predicted with its sub-sub-drainage's calibration gauges held out.
  - On the 39 whose dominant zone is pooled, "none" scores 46.5 % against "other" 80.2 % (paired bootstrap of the difference +9 to +62 points). "none" is fixed; the variant now sits outside the calibration set, and the caveat is retired.
  - On all 110 test gauges: none 43.5 %, raw 41.6 %, other 55.3 %. On short records the adjustment is no better than raw, the same message as the gate.
- **Shipped (HYDAT 2026-07-17, cfu, adjustment kept, pooled zones "none"):** blocked-CV MAE 27.5 % on 315 gauges (headwater 30.7 %, nested 17.6 %). Major rivers 0.81–1.13 of observed: Peace 0.93, Stikine 0.99, Nass 0.81, Skeena 0.81, Thompson 1.13, Fraser at Hope 1.02, Columbia at Birchbank 1.04.

### The ET experiment (#15): which annual AET to subtract

**Verified:** 2026-09-28 · **Produced by:** `scripts/wb_validate.R <variant>`, `scripts/wb_aet_compare.R` → `data/checks/wb_aet_compare.txt` and `data/checks/wb_validation_aet-*.txt`. Run logs: `data/logs/2026092[78]_*`.

**The question.** CGIAR's AET comes from a soil bucket driven by WorldClim P, so it is capped by that P. In dry country climr's P is higher, and P − AET overshoots. Four alternatives were scored under the same blocked CV:
- **`lc`:** Chapman's land-cover ratio on CGIAR, using the Table 3 class values, NRCan 2020 land cover and nothing fitted;
- **`tc`:** TerraClimate 1981–2010 AET;
- **`fu`:** Fu–Budyko AET from climr P and Hargreaves PET (climr Tmax/Tmin), ω = 2.6;
- **`cfu`:** max(CGIAR, `fu`), i.e. CGIAR constrained from below by the Budyko demand.

MOD16 was deferred here, because it needed an Earthdata login. #18 scored it against the shipped AET; see "MOD16 as a challenger (#18)" below.

**The rule, fixed before any variant was scored** (`planning/archive/…issue-15…/task_plan.md`). Scores are as shipped under blocked CV. A variant replaces CGIAR only if all four hold:
- (a) headwater MAE at least 2.0 points lower;
- (b) all-station MAE no higher;
- (c) nested MAE at most 1.0 point higher, and nested within ±20 % at most 3 points lower;
- (d) a fully nested selection, in which each outer fold picks the variant by the same rule on an inner CV, also beats CGIAR's headwater MAE.

`fu` at ω = 1.5, 2.0 and 3.5 was scored for transparency only.

| AET | Shipped as | Headwater | All 290 | Nested | Nested within ±20 % | Raw headwater |
|---|---|---|---|---|---|---|
| CGIAR (#11) | adjusted | 38.1 % | 33.1 % | 17.9 % | 72 % | 39.8 % |
| `lc` land-cover ratio | adjusted | 44.1 % | 37.1 % | 16.0 % | 76 % | 69.2 % |
| `tc` TerraClimate | adjusted | 33.5 % | 29.0 % | 15.3 % | 82 % | 35.4 % |
| `fu` Fu–Budyko | adjusted | 32.0 % | 28.1 % | 16.3 % | 75 % | 32.8 % |
| **`cfu` max(CGIAR, Fu)** | adjusted | **31.2 %** | **27.7 %** | 17.4 % | 71 % | 31.6 % |
| `fu` ω = 3.5 (transparency) | raw | 28.9 % | 27.6 % | 23.5 % | 39 % | 28.9 % |

**Result.** `cfu` passes (a) to (c) with the lowest headwater error. `tc` and `fu` pass too. Under the fully nested selection it scores 32.3 % headwater against CGIAR's 38.1 %, so it passes (d). 87 of 93 outer folds chose `cfu` and 6 chose `fu`. It ships.

The selected number (31.2 %) is optimistic by about a point; the nested 32.3 % is the honest estimate for an ungauged basin.

**Where it helped** (mean error as shipped; `data/checks/wb_aet_compare.txt`):

| Zone | CGIAR | `cfu` |
|---|---|---|
| 17 | +56 % | +48 % |
| 23 | +57 % | +20 % |
| 24 | +231 % | +102 % |
| Basins < 100 km², MAE | 61 % | 44 % |

Greata Creek (P 743 mm, observed 50 mm) goes from 462 mm to 243 mm.

**What it cost.** At the major-river mouths the modelled-to-observed ratio moves by 0.01–0.05 (`data/checks/wb_output.txt`, the #11 run against this one):

| River | #11 | `cfu` |
|---|---|---|
| Fraser at Hope | 1.05 | 1.04 |
| Thompson | 1.17 | 1.14 |
| Columbia at Birchbank | 1.05 | 1.04 |
| Stikine | 1.05 | 1.00 |
| Peace | 0.94 | 0.93 |
| Skeena | 0.86 | 0.83 |
| Nass | 0.86 | 0.85 |

The Budyko floor raises AET a little in the wet north too, which moves the already-low Skeena and Nass further down.

**What the variants say, and who is wrong where:**
- **The overshoot is a mismatch between two products, not a defect in either.** CGIAR is internally consistent: its AET is capped by its own P, which is lower than climr's in the dry interior. Attribution: ours. The model paired a P with an AET computed from a different P. A Budyko floor, computed from climr's own P and demand, removes much of the mismatch.
- **Chapman's land-cover step makes it worse (`lc`),** everywhere and most in zone 17 (+345 %). The Table 3 values are Canada-wide means from Liu et al. (2003). The majority-cell CGIAR means in BC are higher (conifer 441 mm against 276 mm), so the ratios fall below 1 almost everywhere: conifer 0.63, shrub 0.45, barren 0.31, snow/ice clamped at 0.25. This lowers AET, where the interior needs more. Chapman's ratios were "adjusted within the model" (tuned to gauges) and never published.
  - Attribution: **unresolved.** Table 3 as published cannot reproduce what their calibration did. This is a reason their product cannot be checked without its code.
- **TerraClimate helps (`tc`) but stays P-capped.** Its AET comes from its own bucket on its own P. At the Greata mouth cell that P is 428 mm, against climr's 614 mm.
- **ω = 3.5 wins on headwater raw and loses the nested basins** (23.5 % MAE, 39 % within ±20 %). A per-cell Budyko at high ω over-evaporates large, snow-fed basins, where P and demand are out of phase. The pre-set rule would have refused it, and it was never eligible.
- **Still unresolved.** Zone 24 (Southern Thompson Plateau) remains at +102 %. #45 tested the second and third candidates against PCIC; see "Which term is off in the dry interior (#45)". The candidates are:
  - licensed withdrawals and groundwater losses at "natural" gauges in the Okanagan (licensed surface water ruled out by #53);
  - climr P possibly high on the interior plateaus (the ECCC check is province-wide, median ratio 1.03);
  - the per-cell Budyko at ω = 2.6 still under-evaporating there.

**Mechanics** (all in `scripts/wb_province.R`; the numbers are in the PWF archive):
- **One analysis mask.** It is taken from the #11 layers only, so no variant moves the CGIAR baseline. The CGIAR report reproduces #11's byte for byte apart from its run-key line. The new run's upstream means match #11's to within 6e-16 relative.
- **Land-cover fractions.** Codes are resampled nearest onto a 1″ grid aligned with the 30″ grid, then block-averaged. A single average warp from NRCan's Lambert grid treats a lon/lat cell as an axis-aligned box. In western BC that put cells off by up to 0.3; the two-step method is within 0.009 on the same 40 cells.
- **Gap fill.** TerraClimate has no cell on 117 coastal cells of the grid; those take CGIAR's AET.

### MOD16 as a challenger (#18)

**Verified:** 2026-09-28 · **Produced by:**
- `wet_mod16_aet()` and `scripts/wb_province.R` (run adc88b19c8, reproduced as 962a9cc2c4 when #19 re-keyed the input caches);
- `scripts/wb_aet_compare.R` stage 2 → `data/checks/wb_aet_compare.txt`;
- `data/checks/wb_validation_aet-{mod16,cmod16}.txt`.

**The question.** MOD16A3GF v061 (NASA LP DAAC; Penman–Monteith on MODIS land cover, LAI and albedo with GMAO meteorology) estimates ET without a precipitation field, so it is the independent AET #15 lacked.
- **mod16:** its 2001–2020 mean per 500 m pixel (a pixel counts with at least 10 valid years), put on the 30″ grid in two steps, as the land cover was.
- **Gaps:** codes 65529–65535 (unclassified, urban, permanent wetland, snow/ice, barren, water) take the shipped `cfu`, weighted by area. MOD16 covers 91.5 % of the analysis grid by area, and the calibration basins are mostly MOD16 (median 0.99 of the basin).
- **cmod16:** max(CGIAR, `mod16`).

**The rule, fixed before scoring** (`planning/archive/…issue-18…/task_plan.md`):
- It is #15's (a)–(d), with `cfu` as the incumbent and `mod16` and `cmod16` as the eligible challengers.
- (d) is judged against `cfu`'s as-shipped headwater MAE.
- #15's stage is re-run first and must reproduce its published result, or the comparison stops. It reproduced exactly. (#81 retired this precondition: the comparison now runs on the shipped release, and #15 is reproduced at tag `aet-15-record`.)

| AET | Shipped as | Headwater | All 290 | Nested | Nested within ±20 % | Raw headwater |
|---|---|---|---|---|---|---|
| **`cfu` (incumbent)** | adjusted | **31.2 %** | **27.7 %** | 17.4 % | 71 % | 31.6 % |
| `mod16` | adjusted | 36.3 % | 31.4 % | 16.5 % | 75 % | 40.5 % |
| `cmod16` max(CGIAR, MOD16) | adjusted | 34.6 % | 30.4 % | 17.7 % | 69 % | 36.3 % |
| CGIAR (reference) | adjusted | 38.1 % | 33.1 % | 17.9 % | 72 % | 39.8 % |

**Result.** Both challengers fail (a): they are 5.1 and 3.4 points above `cfu`, where the rule needs 2 below. In the nested selection all 93 folds chose `cfu`. **`cfu` stays.**
- **The gap fill does not explain it.** On the 200 headwater basins at least 80 % MOD16, `mod16` scores 37.5 % against `cfu`'s 31.9 %.
- **(d) is strict here.** `cfu` alone scores 33.2 % under the nested procedure, because each fold picks its own gate. A challenger therefore had to beat `cfu`'s nested score by about two points. It did not come close on (a), so this did not decide anything.

| Zone (mean error, as shipped) | CGIAR | `cfu` | `mod16` | `cmod16` |
|---|---|---|---|---|
| 17 | +56 % | +48 % | +108 % | +48 % |
| 23 | +57 % | +20 % | +45 % | +44 % |
| 24 | +231 % | +102 % | +166 % | +165 % |
| Basins < 100 km², MAE | 61 % | 44 % | 55 % | 52 % |

At Greata Creek the upstream AET is 281 mm with CGIAR, 419 mm with MOD16 and 499 mm with `cfu`. P is 743 mm and the gauge reports 50 mm, which implies about 693 mm.

**What it says, and who is wrong where:**
- **MOD16 is better than CGIAR and worse than the Budyko floor on headwater basins.** It is the best of the three on nested basins (16.5 % MAE, 75 % within ±20 %). Where it runs below CGIAR, flooring by CGIAR (`cmod16`) helps.
- **In the dry interior MOD16 leaves most of the overshoot.** Two readings fit:
  - MOD16 under-evaporates water-limited terrain (theirs);
  - climr's P, or the gauges, are off there (ours, or withdrawals).
- **Attribution: unresolved. [I]** The Budyko floor is built from climr's own P, so it absorbs a P bias by construction; MOD16 cannot. That MOD16's advantage over CGIAR, and its independence from P, were not enough is weak evidence that part of the zone 24 residual is on the P or gauge side, not the ET side.

**Mechanics:**
- The two-step reprojection is tested against an exact polygon-overlap oracle on a sheared stripe; a one-step average warp fails that test.
- The tiles are the 9 sinusoidal tiles the grid reaches, not CMR's loose bounding-box match, which returns 12.
- Granules are listed through CMR and downloaded with `curl` and an Earthdata netrc. That is 180 granules, about 3.9 GB, in 14 minutes.
- The province run reproduces #15's layers exactly, and its upstream means within 5.4e-14 after matching by watershed id. Row order is not stable between runs, because the watershed query has no ORDER BY.

### Reproducing #15 and #18 (tag `aet-15-record`, #81)

**Verified:** 2026-10-24 (the run set aside by #76 and the worktree links; the recipe not rerun since); 2026-10-15 · **Issues:** #81 · **Produced by:** the recipe below, run on m4 (its run logs were not kept; the reports are tracked).

#15 was decided at 946da43, under a layout and a province run that no longer exist. Since #81, current code refuses release 20251014 (`scripts/wb_cv_lib.R`), so the unsuffixed reports #15 and #18 cite are never overwritten. The record is tag `aet-15-record` (353721a, v0.4.7), where the whole recipe reproduces byte for byte. All twelve unsuffixed reports (`data/checks/wb_validation.txt`, the ten `wb_validation_aet-*.txt` and `wb_aet_compare.txt`) came back unchanged, and every `fit_20251014` file was identical.

```bash
git worktree add --detach ../wet-aet15 aet-15-record
cd ../wet-aet15 && mkdir data/wb && M=<main checkout>/data/wb
ln -s $M/stations_20251014.rds data/wb/ && ln -s $M/_pre76/e675918817 data/wb/
export WET_HYDAT_RELEASE=20251014
for v in cgiar lc tc fu cfu fu15 fu20 fu35 mod16 cmod16; do Rscript scripts/wb_validate.R $v; done
Rscript scripts/wb_aet_compare.R && Rscript scripts/wb_validate.R
git diff --exit-code -- data/checks
```

It reads, besides the code at the tag:
- `data/wb/stations_20251014.rds`, which is hashed into the scores, so a rebuilt copy whose bytes differ stales them;
- province run `e675918817` (`upstream/`, `ex_filled_cells.txt`), set aside since #76 at `data/wb/_pre76/e675918817` on m4; the tag's `wb_key_dir()` wants exactly one complete run under `data/wb`, so the worktree links only that run and the stations file, not the whole directory;
- `fit_20251014/`, which stays on m4.

HYDAT 2025-10-14 (`s3://fresh-bc/hydat/20251014/`, md5 `da00052022aa1533b80f9fab7cb8b4d0`) is needed only to rebuild the stations file with `scripts/wb_stations.R`. Copy it by hand to `tools::R_user_dir("wet", "cache")/hydat/20251014/Hydat.sqlite3`, which `wet:::wet_hydat()` reads. That rebuild also snaps against the live fwapg, whose segments may have changed since, so it is not guaranteed to reproduce the stations file's bytes (since #76 an exact tie between two candidates goes to the lower `linear_feature_id`, but fwapg's `fwa_indexpoint()` returns one segment per stream and breaks a tie within a stream by row order: 08EC013 and 08KD006 each sit exactly as far from two segments of one stream in different watersheds, NewGraphEnvironment/fwapg#39). fwapg#41's migration sends such a tie to the segment starting at the shared vertex; on it 08KD006's snap moves and 08EC013's does not (#127, [station_snap.md](station_snap.md)). When the province run is re-keyed again, keep `e675918817` (never delete it), or the recipe has nothing to read.

### The AET re-decided on HYDAT 2026-07-17 (#81)

**Verified:** 2026-10-15 · **Issues:** #81 (from #15, #18, #43; spawned #83, "Accepting the next refit" below) · **Produced by:** `scripts/wb_validate.R <variant>` for all ten variants, then `scripts/wb_aet_compare.R`, on `fit_20260717` → `data/checks/wb_aet_compare_20260717.txt` and `data/checks/wb_validation_aet-*_20260717.txt`. The run logs were not kept.

Until #81 the AET was chosen only on `fit_20251014`, and newer fits carried it. Now the comparison runs on the shipped release, under #15's and #18's rules (since #89 with `cfu`, not `cgiar`, as stage 1's incumbent: "The AET incumbent since #89" below). Each variant is scored as the fit ships it: pooled zones fixed to `none` (#43's pooled test) and the 0.1-point gate override. The nested selection applies both inside each fold. Both decisions were made on `cfu`'s own fit, so this form leans toward `cfu`; the report says so.

| AET | Headwater 2026-07-17 (2025-10-14) | All | Nested | Nested within ±20 % |
|---|---|---|---|---|
| `cgiar` | 37.4 % (38.1) | 33.0 % | 19.5 % | 70 % |
| `lc` | 49.4 % (44.1) | 42.7 % | 22.1 % | 64 % |
| `tc` | 33.0 % (33.5) | 29.0 % | 16.6 % | 73 % |
| `fu` | 31.6 % (32.0) | 27.9 % | 16.5 % | 73 % |
| **`cfu`** | **30.7 % (31.2)** | **27.5 %** | 17.6 % | 70 % |
| `mod16` | 35.5 % (36.3) | 31.1 % | 17.6 % | 70 % |
| `cmod16` | 34.0 % (34.6) | 30.4 % | 19.0 % | 69 % |

315 gauges (238 headwater), 94 folds. `cfu` is the only variant kept by the override (its gate fails by 0.03 point); every other eligible variant passes its gate.

- **Stage 1 chooses `cfu` again.** With `cgiar` as the incumbent (the rule until #89; these numbers are in `data/checks/wb_aet_compare_20260717.txt` as of 07a4c09, before #91's rescore with `cfu` the incumbent), the nested selection scores 31.5 % headwater against `cgiar`'s 37.4 %, and passes. Its folds chose `cfu` 68 times and `fu` 26 times. On 2025-10-14 the split was 87 to 6, so `fu` is closer on this release.
- **Stage 2 keeps `cfu`.** Neither MOD16 variant meets (a), and the nested selection (32.5 %) does not beat `cfu` as shipped (30.7 %).
- **The shipped fit is unchanged.** `cfu`'s held-out predictions and the fit itself are identical to those before #81; only the scoring md5 moved. The province output and the published parts are unchanged too (`data/checks/discharge_publish_20260717.txt`).

**What ships, from now on.** Without a recorded decision only `cfu` ships, and only when the rule picks it. Any other winner, or one that would ship raw under a fixed pooled variant, gets no winner file, and the report says DECISION TO USER. The user records the AET to ship in `<fit>/aet_decision.txt` (the variant, then who decided and why). It is hashed into the fit's scores, recorded in `fits.rds`, and copied into each later release's fit; a fit that should have one and does not is refused.

### The AET incumbent since #89

**Verified:** 2026-10-16 · **Issues:** #89 (from #15, #18, #81, #85), run on the shipped fit in #91 · **Produced by:** `scripts/wb_aet_compare.R`; rule written before any release after 2026-07-17 was scored.

#15 chose `cfu` with `cgiar` as the incumbent, and #81 kept that incumbent at every release. On 2026-07-17 `cfu` and `fu` are 0.9 points apart on headwater MAE (30.7 % and 31.6 %), and both clear `cgiar` (37.4 %) by #15's 2.0-point bar. `cfu` is the cell-wise maximum of CGIAR and `fu`, so the two differ mainly where CGIAR exceeds `fu` (zone 17). In the nested selection `fu` already wins 26 of the 94 outer folds. A later release could rank `fu` first on a sub-point difference, and that sends the decision to the user and starts the switch path (#81, #85) for a difference that means nothing. The AET inputs are fixed climatologies; a new HYDAT release changes only revised gauge flows and a few calibration gauges.

The rule, registered here before any release after 2026-07-17 was scored, and applied also to 2026-07-17's own rescore after its scores were seen (Disclosed, below):

- **Stage 1 is `cfu` against `cgiar`, `lc`, `tc` and `fu`.** #15's thresholds are unchanged, now measured from `cfu`: (a) headwater MAE at least 2.0 points below `cfu`, (b) all-station MAE no higher, (c) nested MAE at most 1.0 point higher and nested within ±20 % at most 3 points lower, and (d) a fully nested selection beating `cfu`'s as-shipped headwater MAE.
- **Stage 2 is unchanged.** Its incumbent is stage 1's winner, which stays `cfu` unless a challenger clears that bar; #18 registered it with `cfu` as the incumbent.
- **What ships is unchanged.** A winner other than `cfu` still goes to the user (#81). A challenger that clears the bar is a real gap worth a human decision.
- **#15's record stays as it was.** `fit_20251014` and tag `aet-15-record` keep `cgiar` as the incumbent, and are not rerun.

Rejected: freezing `cfu` and no longer re-deciding per release (it drops the check at each refit, and `aet_winner.txt` is read by `wb_validate.R`, `wb_output.R`, `segment_output.R`, `discharge_publish.R`, `pcic_routed_lib.R`, `wb_fit_accept.R` and `wb_share_snow.R`, so removing it is a wider change); a bigger margin for `fu` alone (a special case for one pair, where an incumbent bar covers every pair the same way).

Disclosed: the rule was changed after seeing that `cfu` and `fu` are close. It cannot change the 2026-07-17 result, since no eligible challenger beats `cfu` on headwater MAE at all (`fu` is 0.9 points behind, `tc` 2.3, `cmod16` 3.3; the transparency-only `fu35` is never eligible). It favours the status quo. (d) leans that way most: it compares the nested selection with `cfu`'s as-shipped headwater MAE (30.7 %), which is itself post-selection, because the pooled variant and the gate override were decided on `cfu`'s fit; `cfu` alone under the nested procedure scores 32.5 %. #18 accepted the same lean for stage 2. So a run with `cfu` the incumbent can print (d) as failing while `cfu` wins, and the 2026-07-17 numbers above (fold counts, the 31.5 % nested selection) were made under `cgiar` as the incumbent; #91's rescore under this rule rewrote `data/checks/wb_aet_compare_20260717.txt` (below).

**Checked in a sandbox** (copies of `fit_20260717`'s ten scores on m4, re-stamped for the new code; logs `data/logs/89/` on m4). The shipped scores keep `cfu`: every outer fold picks it, and (d) prints fail (32.5 % against 30.7 %) while `cfu` wins. A synthetic `fu` 1.5 points better than `cfu` (`cfu`'s held-out predictions shrunk toward the observed runoff) keeps `cfu` under this rule, and goes to the user under the old one (`fu` chosen in 69 folds, `tc` in 25). One 2.5 points better passes (a)–(d) (nested 29.8 % against 30.7 %) and goes to the user. The old code on the same sandbox reproduced the tracked report byte for byte. A synthetic `fu` shrinks every error alike, so it never tests (b) or (c) as the binding condition.

**Run on the shipped fit** (#91, 2026-10-16, m4, logs `data/logs/91/`). The real rescore matched the sandbox: every outer fold chose `cfu` (94 of 94), the nested selection scored 32.5 % headwater against `cfu`'s 30.7 % as shipped, so (d) prints fail while `cfu` wins, and the as-shipped table is unchanged. All ten variants' held-out scores, the ten per-variant reports, the fit, the province output and the published parts are unchanged; only the scoring md5 moved (`a80b045a…`).

### Accepting the next refit (#83)

**Verified:** 2026-10-15 · **Issues:** #83 (from #43, #81) · **Produced by:** `scripts/wb_fit_accept.R <shipped> <new>`; rule written before any release after 2026-07-17 was scored.

#43's acceptance rule compared the two fits with the pooled variant chosen inside each fold, and named the 2026-07-17 fit. #43's own pooled-zone test then fixed `fit_20260717` to `none`, so its stored scores no longer have that form, and #81 lets each release re-decide its AET. The rule for every later release, pre-registered here:

- **Each fit as it ships.** For the fit's shipped AET, under its own decision files, the held-out error of what it ships: the blocked-CV adjusted prediction (`cv_v` in `cv_aet-<AET>.rds`), or raw P − AET (`raw_v`) when its gate dropped the adjustment. This is the same choice `scripts/pcic_routed_lib.R` makes. The decision files are `pooled_variant.txt` and `aet_decision.txt` (and `adjust_override.txt` until #47 retired it). Nothing is rescored for the comparison.
- **The new fit's chain is complete first.** AET decided, pooled-zone test run, `wb_validate.R` rerun, so its `fits.rds`, scores and winner are current under its decision files. The script refuses either fit whose scores, `fits.rds` or winner are stale, or whose scores do not use its pooled-zone test's outcome (`pooled_test.txt`: the fixed variant, or the nested choice when the test was uninformative). That file names no release, so it must agree with the tracked report the test wrote for that release (`data/checks/wb_pooled_test_<release>.txt`).
- **Unchanged from #43.** Mean |err_pct| on the headwater calibration gauges common to both fits (observed ≥ 10 mm), each fit against its own release's observed runoff. The new fit ships unless it is more than 1.0 point worse. A new fit that passes with its headwater gate failing goes to the user.
- **An AET switch is reported, not refused.** It can only come from a user-recorded `aet_decision.txt`, and comparing shipped fits makes the two AETs comparable. Two steps can still stop on it, and the user handles each case as it comes up (#85):
  - `wb_fit_accept.R` refuses a fit whose pooled-zone test ran under another AET than it ships, and accepts one whose test ran under the new AET. The test's report records the AET it ran under, and the test does not rerun on its own.
    - To rerun it, remove only `pooled_test.txt` and run `wb_pooled_test.R`, then `wb_validate.R <AET>`. Removing `pooled_variant.txt` as well would stale `fits.rds`.
    - If `pooled_variant.txt` comes back changed, rescore every variant and compare again first. The file is untracked; the sign is a changed OUTCOME line in the tracked report's git diff, or `wb_validate.R` saying the winner was chosen under other code.
  - `discharge_publish.R` refuses any AET but cfu until the manifest's `wet_balance` description, the README and `research/discharge_publish.md` are rewritten for the AET chosen.

The old side is always `wb_shipped_release` and the new side a later release, so #43's report (`data/checks/wb_fit_accept_20260717.txt`) stays its record.

### Which term is off in the dry interior (#45)

**Verified:** 2026-10-07 · **Issues:** #45 · **Produced by:** `scripts/wb_term_diagnose.R` → `data/checks/wb_term_diagnose_20260717.txt`. The rule was pre-registered, then amended before any PCIC value was computed, in `planning/archive/…issue-45…/findings.md`. Reproduced byte-identical on m1 and m4.

**The question.** In the semi-arid interior our runoff is a small remainder of P − AET. Does the overshoot there come from climr's P or from the cfu AET? The test compares both terms with PCIC VIC-GL's own split, used as a reference and not as an input. Corroboration comes from inputs that do not depend on climr:
- TerraClimate P;
- MOD16 ET;
- the implied Fu ω under Hargreaves and under PCIC's PET;
- ECCC normals.

**The reference holds up.**
- PCIC PREC, EVAP, RUNOFF, BASEFLOW and PET_NATVEG (1981–2010) were taken as upstream area-weighted means at the shipped fit's calibration gauges: 193 gauges in 192 basins with PCIC over ≥ 95 % of the basin.
- Its runoff reproduces fwapg's stored MAD (median ratio 1.00, p10–p90 0.99–1.01, 174 basins), and its water balance closes to within 1 %.

**Registered verdicts** (raw runoff, shipped fit 2026-07-17):

| Zone | Basins | Ours, raw | PCIC | Verdict |
|---|---|---|---|---|
| 15 Fraser Plateau | 17 | +68 % | +2 % | compensating |
| 17 Northern Thompson Plateau | 4 | +47 % | −31 % | PCIC not a usable reference |
| 23 Okanagan Highland | 8 | +4 % | −5 % | no material gap |
| 24 Southern Thompson Plateau | 8 | +66 % | +17 % | compensating |
| all four, pooled | 37 | +39 % | +6 % | compensating |

**Result: no single term is named, and no lever is chosen.**
- "Compensating" means our P exceeds PCIC's by more than 1.5 times our runoff gap, and our AET exceeds PCIC's EVAP by enough to offset more than half of that difference.
- The two models reach similar runoff through very different splits.

| Median per basin | climr P / PCIC P | TerraClimate P / PCIC P | our AET / EVAP | ΔP (mm) | ΔA (mm) | runoff gap (mm) |
|---|---|---|---|---|---|---|
| zone 15 | 1.43 | 1.20 | 1.48 | 152 | 138 | 52 |
| zone 24 | 1.61 | 1.15 | 1.65 | 302 | 199 | 131 |
| 155 basins in other zones | 1.15 | 0.93 | 1.63 | 135 | 203 | −25 |

**What it says, and who is wrong where.** This bullet is post hoc, outside the registered rule. **[I]**
- **The dry zones differ from the rest in P, not AET.** Our AET runs 1.44–1.65 times PCIC's EVAP in every group. climr's P runs 1.36–1.61 times PCIC's in the dry zones, against 1.15 elsewhere.
- **The P difference tracks the error.** Across the 37 dry basins, our runoff error correlates with the relative P difference (r = 0.32) and not with the AET difference (r = −0.04).
- **The P products order the same way on the plateaus:** climr > TerraClimate > PNWNAmet.
- **In zone 24 the implied Fu ω exceeds 5 under both PETs at half the basins.** Greata Creek's is 14–21: almost all of climr's P would have to evaporate. That makes P (or the gauge) the likelier term there, as #18 suggested.
- **Attribution of our gap: leaning ours on P, unresolved.**
- **Disagreement with PCIC:** ours in zones 15 and 24; theirs in 17 and 23, where PCIC is further from the gauges.

**Why the decomposition cannot settle it.**
- `cfu` is Fu–Budyko AET at 8 of 8 zone-24 basins, and Fu rises with P. A high P therefore raises our AET as well, and ΔA partly echoes ΔP.
- PCIC's calibration gauges are not published, so its closeness to the gauges may be partly in sample.
- ECCC barely tests plateau P: most ECCC normal stations in the dry zones are valley stations, well below the gauge basins (median basin elevation about 1,350–1,550 m).
  - Within 500 m of the basins: zone 15 has 6 stations (median climr/ECCC 1.05) and zone 17 has 1; zones 23 and 24 have none.
  - In the valleys climr runs high at Princeton (1.37), Spences Bridge (1.26), Beaverdell North (1.18) and Hedley (1.17).

**What would decide it.** Precipitation observed at plateau elevation: the River Forecast Centre's automated snow weather stations and snow courses, scored against climr, PNWNAmet and TerraClimate. A precipitation correction is built only if climr is high there. Done in #50 ("Plateau precipitation" below): not decided. climr is at most modestly high at the plateau gauges, and part of the gap is PNWNAmet's.

The rule it would then be scored under is fixed in #45's findings:
- dry-zone MAE at least 10 points below the shipped 42.8 % (zones 15/17/23/24, 40 gauges; 24 alone 92.8 %);
- no loss overall (27.5 %), headwater (30.7 %, +0.5 point allowed) or nested;
- no major river moved more than 0.03 away from its observation;
- a fully nested selection.

### Plateau precipitation (#50)

**Verified:** 2026-10-07 · **Issues:** #50 (from #45) · **Produced by:** `scripts/wb_plateau_p.R` → `data/checks/wb_plateau_p.txt`. The rule was pre-registered, then amended after a blind review, before any product value was computed at a site. Three deviations and one correction are recorded in `planning/archive/…issue-50…/findings.md`. The report reproduces byte-identical from cache.

**The question.** Is climr's precipitation too high on the dry plateaus, where #45 found climr P 1.43–1.61 × PNWNAmet against 1.15 elsewhere? The observations are the River Forecast Centre's own:
- **ASWS precipitation gauges:** the daily archive to WY 2011, hourly PC after.
- **Snow courses:** the survey nearest April 1, a lower bound on winter P.

All three products are taken at each site, over 900–2,100 m in PCIC's domain. The dry zones (15/17/23/24) are compared with the interior zones east of the Coast Mountains.

**Registered verdict: not decided.** No correction issue follows.
- **The gauge sites do show #45's gap.** climr ÷ PNWNAmet at the dry gauge sites, over the contrast sites, is R = 1.18 (zone 15: 1.51; zone 24: 1.63).
- **The relative test is inconclusive.** D(climr), the dry median of climr ÷ gauge over the contrast median, is **1.09**, from 13 dry and 46 contrast gauges.
  - Leave-one-out range 1.07–1.14; bootstrap 90 % interval 0.98–1.28.
  - The registered bands were ≥ 1.15 "high" and ≤ 1.05 "not high".
  - Two conditions push it toward "high" (unstable): without the PRISM-input gauges, 1.19; without the evaporation-flagged site-years, 1.20.
- **No lower-bound violation for climr.** climr's winter P is below the April 1 SWE at 1 of 42 dry snow courses (2 %); PNWNAmet's at 29 % and TerraClimate's at 21 %. No product reaches the registered "low" (≥ half).
- **No in-situ undercatch signal.** The pillow catch factor is 1.00 at the median in both groups: peak SWE rarely exceeds the gauge's accumulation to the peak.

**What it says.** This bullet is post hoc, outside the registered rule. **[I]**
- **On the long-record gauges the dry-zone excess is PNWNAmet's deficit, not climr's surplus.**
  - On the same gauge-years (WY ≤ 2011–2012; 7 dry, 29 contrast), D(climr) is 1.01 and D(PNWNAmet) 0.91.
  - The newer gauges (WY ≥ 2012) give D(climr) 1.12. They add zone 24 (Trout Creek West, Greyback) and Coast Mountains lee-side sites that fall in zone 15 by the polygons (McGillivray Pass, Bralorne, North Tyaughton).
- **The products' P/SWE ratios rise from contrast to dry courses: climr ×1.61, TerraClimate ×1.51, PNWNAmet ×1.16.** Melt and sublimation confound this ratio. Still, the most independent product sides with climr, which points again at PNWNAmet running low on the dry plateaus.
- **So #45's lean to "climr's plateau P" is weakened.**
  - At the points where P is observed, climr runs about 9 % (up to about 20 %) higher relative to the contrast zones.
  - That is far short of the 25–40 % #45's basin ratios implied if PNWNAmet were right.
  - Part of #45's climr–PNWNAmet gap is PNWNAmet's.
- **Attribution of the climr–PNWNAmet gap:** unresolved by the rule; post hoc, both, leaning theirs.
- **Zone 24 itself is thin:** 3 gauges (climr ÷ gauge 1.09–1.34, median 1.25) and 11 snow courses. A P error of the size needed to explain its +93 % held-out runoff error is not ruled out there. It is not supported by the gauges that cover the rest of the dry interior.

**What would decide it.** Two candidates remain for zone 24's overshoot:
- P between the ridge-top gauges and the basins they drain (the dry gauges sit at 1,360–1,970 m);
- the gauge side: withdrawals, storage and diversions on the Okanagan and Thompson plateau creeks, which #45 left unresolved.

The cheaper of the two is the gauge side: flag the regulated and diverted calibration basins in zones 23/24 and rescore without them (#53). Done in #53 ("Gauge side in the dry interior" below): not gauge side.

Also found here: #51. Two older scripts average climr's 1961–1990 reference row into their 1981–2010 means.

**Facts about the River Forecast Centre files** (measured 2026-10-07, snapshot md5s in the report):
- The ASWS daily archive (`catalogue.data.gov.bc.ca/…/download/daily.csv`; the older `daily_asp_archive.csv` link is 404) runs to WY 2011.
  - Its `P` is max(0, ΔAccumP): it matches the floored change on 79 % of days, and its yearly sum is 0.97 × the floored increments and 1.08 × the net change.
  - It still holds 419 negative values, the lowest −872 mm, which are reset artefacts.
- The hourly `PC_Archive.csv`, `PC.csv`, `SW_Archive.csv` and `SW.csv` are wide, one column per station, with a time column labelled `DATE(UTC)`. The current files repeat no archive hours, and the two carry different station sets.
- 1,011 daily-archive rows at 4A29P (1984–1990) are dated year-day-month. Where the day is ≤ 12 they parse silently to the wrong date.
- Pillow peak SWE rarely exceeds the gauge's accumulation to the peak: the catch factor is 1.00 at the median, so no undercatch shows in situ.

### Gauge side in the dry interior (#53)

**Verified:** 2026-10-07 · **Issues:** #53 (from #45, #50) · **Produced by:** `scripts/wb_gauge_diversion.R` → `data/checks/wb_gauge_diversion_20260717.txt`. The rule was pre-registered, then amended after a blind review, before any licence or dam was joined to a gauge. One deviation (code-check rounds 1–3: licensee repeat rows) is recorded in `planning/archive/…issue-53…/findings.md`. The report reproduces byte-identical from cache.

**The question.** Do the dry-zone gauges read low because water is taken out above them? A depleted gauge would make the balance look like it overpredicts. Zone 24 (Southern Thompson Plateau) is at +92.8 % held out and the dry zones at 42.8 % on the shipped fit.

**HYDAT cannot answer it.** `wet_station_select()` keeps only `REGULATED = 0`, so every calibration gauge is already "natural" to HYDAT, and its station remarks for these gauges are operational (ice, missing record). The test therefore uses BC's water rights:
- licensed surface-water points of diversion: a 117,945-row WFS snapshot, paged and held to the server's count, licensee fields not requested;
- BC dams, which carry no reservoir volume, so they are reported only.

**How the test works.**
- **Accounting.** Each licence-purpose's annual quantity is counted at its PODs upstream of a gauge, weighted by the share of that gauge's own complete years in which it was in force. Upstream means FWA codes, with points in the gauge's own reach tested by stream position.
  - Storage and instream purposes are counted separately.
  - Licences cancelled and reissued under the same POD, purpose and priority are counted once, and so are rows the view repeats per licensee.
- **L** is the licensed consumptive depth in mm/yr over the gauge's FWA area. A gauge is flagged when L ≥ 10 % of its observed runoff.
- **The blind review's main point.** A flag with obs in its denominator selects low-flow gauges, which carry the largest percentage errors, so dropping flagged gauges can lower MAE with no diversion effect at all. So the deciding test is a **naturalized rescore**: no gauge is dropped, each one is scored against obs + f·L, and L is permuted within zones as the null. It is backed by a drop test with an obs-matched null, and leave-one-out stability.

**Registered verdict: not gauge side.** It is stable under every leave-one-out run and every sensitivity:
- D thresholds 0.05 and 0.20;
- core consumptive purposes only;
- without m3/sec licences;
- Current licences only, and without replacement removal;
- storage counted as a flag;
- zone 15 scored on raw error.

| | gauges | MAE | flagged (D) | MAE fall if every licensed m³ were returned (f = 1) |
|---|---|---|---|---|
| zone 24 | 9 | 92.8 % | 0 | 0.5 points |
| dry zones | 40 | 42.8 % | 1 (Ambusten Creek, zone 17) | 1.2 points |

- **Licensed use above the zone-24 gauges is 0–2 mm/yr. The overshoot is 26–245 mm.** Even the full entitlement, used all year with no return flow, is two orders of magnitude short.
- **Greata Creek** (+386 % held out) has one domestic licence, plus a storage licence at 14 % of its annual runoff volume. Storage moves water in time; it removes only what evaporates from the reservoir.
- **No calibration gauge outside the dry zones is flagged.** Three are flagged for storage only (Greata, and two in zone 28).

**What it says.** This bullet is post hoc, outside the registered rule. **[I]**
- The "natural" gauges WSC kept are largely the ones without much licensed use above them, and some names say so (Anderson Creek above Diversions, Coldstream Creek above Municipal Intake). Where in the zone the licensed volume sits instead was not measured.
- **Attribution of the zone-24 overshoot: not the gauge side, as far as licensed water shows.** Unlicensed use and groundwater lost before the gauge remain unseen. Groundwater licences sit upstream of 11 dry gauges (9 marked hydraulically connected; 10 and 8 in force over the gauges' years). The largest, at Hedley Creek, comes to 8.5 mm/yr, still far below its 49 mm overshoot.
- **What is left for zone 24.** After #45, #50 and #53:
  - the ET side is least likely (three AET products and PCIC);
  - P is modestly high at the plateau gauges but not by enough (#50);
  - licensed diversions are ruled out (#53).
  
  The remaining candidates are P between ridge-top gauges and the basins they drain, which no observation tests, and how the model partitions P in small, steep, low-runoff basins. Zone 24's error is concentrated in a few basins with very low observed runoff (Greata 50 mm, Camp 128 mm), where any absolute error is a large percentage.

### Snow predictors for the monthly shares (#16)

Before #16 the 12 share regressions saw only the same month's P, T and AET plus elevation and location, so nothing told them when a snowpack melts. Under blocked CV the balance flattened the freshet: at the gauges whose flow peaks in May or June it was below the gauge in the peak month at about 70 % of them (#65).

**Rule, fixed before any snow score (`scripts/wb_validate.R`, committed in 598d013 and made exact in 837ac0b):** keep `snowmelt_doy_50` and `swe_max` as static predictors if the blocked-CV median per-gauge share NSE rises by at least 0.01. Per gauge, NSE is the 12 held-out shares against the observed ones, at gauges with observed runoff of at least 10 mm, over the gauges both specifications score. It does not depend on the annual balance, so every AET variant of a fit gives the same outcome. The shipped fit's outcome is #16's. A specification with the melt date alone is reported and decides nothing. The 3,000 mm cap on `swe_max` was decided after probing the predictors (no outcomes) and before the rule ran.

**Result (`data/checks/wb_share_snow_20260717.txt`, `wb_share_snow.txt`): kept on both fits.**

| | shipped fit 2026-07-17 (315 gauges) | 2025-10-14 (290) |
|---|---|---|
| median share NSE, base → snow | 0.856 → 0.874 (+0.018) | 0.866 → 0.880 (+0.014) |
| melt date alone (not deciding) | 0.859 | 0.869 |
| median monthly-flow NSE | 0.708 → 0.727 | 0.725 → 0.743 |
| zones 27–29 share NSE | 0.673 → 0.717 (41 gauges) | 0.620 → 0.714 (32) |
| zone 27 alone | 0.622 → 0.511 (12) | 0.635 → 0.448 (10) |
| May–June peak gauges: below the gauge in the peak month | 70.1 % → 66.4 % (241) | 71.8 % → 68.7 % (227) |
| their median peak-month error | −14.8 % → −12.7 % | −14.6 % → −13.0 % |
| WSC area 10 (Liard) January error | −76 % → −16 % (19) | −75 % → −11 % |
| held-out gauge-months with zero predicted flow | 123 → 70 of 3,780 | 93 → 54 of 3,480 |

- **Where it helps:** the January–April bias shrinks (median monthly error +8 to +16 % → 0 to +11 % on the shipped fit), the Liard's winter is much less starved, and gauges peaking outside May–June gain more share NSE than those peaking in it (+0.05 against +0.01 on the shipped fit; zone 29 gains more still). Most of the gain needs both predictors: the melt date alone adds +0.003.
- **Where it does not:** the freshet stays flattened at most May–June gauges (66 % still below in the peak month), and zone 27 gets worse on both fits (by 0.11 and 0.19 share NSE, 10–12 gauges). Zone 28 and 29 improve, so the zones-27–29 aggregate rises. Zone 27 is not separated out here; a linear share model with province-wide coefficients cannot give each zone its own snow response.
- **The annual balance did not move.** The snow layers are filled onto the analysis mask after it is fixed. Every non-snow upstream mean agrees with the run before #16 to a relative 6.6e-14 (`data/checks/wb_upstream_identity.txt`), and every AET variant's held-out annual to 5e-15. The residual is summation order, not snow (#76). All annual metrics in the 13 validation reports are unchanged, and `wb_aet_compare.R` reproduces #15. So the decision files `fit_20260717` carries (the pooled variant, the adjustment override) rest on the same numbers.
- **Held-out months are stored (#68).** `cv_aet-<AET>.rds` holds `cv_share` (what ships: since #102 the donor's) and `cv_shares` (the regression on all three specifications), with `obs_share`, `zone` and `lake`, so the breakdown above reads stored months and refits nothing.

### Daily shape within the month (#70)

The monthly product gives a window that starts or ends inside a month that month's mean on every day, which the monthly-flow article measured at up to 27 % off the gauge in the Chinook fry-migration window (Jul 15 – Sep 7, late July running below July's mean). #70 gives the balance a shape within the month, on a 365-day common year (29 February folded into 28, `wet_flow_window()`'s `doy` convention): `q[d] = Q[m(d)] · n[m(d)] · w[d]`, with `Q` the published monthly means, `n` the common-year day count and the weights `w` of each month summing to 1, so every calendar month's mean stays the published value (decided at the plan gate: the monthly product is kept, and the shape adds only where the water falls within the month). Observed `w` at a gauge is its day-of-year mean flow (`wet_station_doy()`, the same complete years as `wet_station_monthly()`) divided by its month's total.

**Rule, fixed in the header of `scripts/wb_shape_daily.R` (commit 44ce054) before any candidate was coded:** in the shipped fit's blocked CV folds, per gauge, the NSE of the 365 daily flows laid on the gauge's *observed* monthly means (each series scaled by its mean) against the record; the candidate with the highest median ships if it exceeds flat's by at least 0.01. Observed months, because the held-out months carry the same between-month error into every candidate and would swamp the within-month term. Candidates: `flat` (the incumbent, 1/n), `spline` (a periodic cubic through the monthly means at mid-month, floored, normalised within each month), `donor` (the inverse-distance mean of the weights of the k = 5 nearest training gauges in the space of the five static share predictors, scaled by their SD) and `basis` (the first 6 principal components of the training gauges' ratio to flat, their scores regressed on the static predictors and the 12 monthly shares; the issue's parametric candidate, generalised, since one freshet family cannot cover coastal gauges with no freshet). Fixed sensitivity settings are reported and cannot ship.

**Result (`data/checks/wb_shape_daily_20260717.txt`, 315 gauges, 94 folds): donor ships, and again on #102's months.** The numbers here are the rerun on the donor monthly shares (#102, 2026-10-19); where #70's run on the regression's months differs, it is in brackets. Median NSE on observed months: flat 0.899, spline 0.977, donor 0.982, basis 0.980 (0.971; basis regresses on the shares, so it moved, and nothing else did); donor's gain over flat is +0.083. On the held-out months (what the product gives): flat 0.833, spline 0.896, donor 0.909, basis 0.907 (0.777, 0.832, 0.849, 0.836). On the weights alone, where flat scores 0: donor 0.795, spline 0.752, basis 0.741 (0.680). `fit_20260717/shape_daily.rds` holds the donor fit on all 315 gauges, stamped with the fit's `code_md5` and the shape code's own md5; nothing in `scripts/wb_score_md5.R`'s list changed, so the fit's scores and decisions stand.

- **Leak.** Removing a held-out gauge's upstream and downstream training gauges from its donor pool moves donor from 0.9824 to 0.9818; basis does not move. The gain is not nested gauges copying their river.
- **Where donor does not lead (the report's "Leader by group" lines, computed, not read off the table):** donor has the highest median in 17 of the 29 zones, spline in 9 (zones 01, 04, 09, 11, 13, 14, 15, 17 and 26; zone 09 by 0.0001 and zone 17 by 0.0027) and basis in 3 (zones 16, 19 and 27, by 0.0010, 0.0021 and 0.0052; at #70, donor 19 and basis zone 16 alone). Zone 11 (2 gauges) is the one place donor is below flat, by 0.088; everywhere else it gains. Spline also leads at lake outlets (by 0.0154, 19 gauges) and at gauges peaking outside May–June (by 0.0057, 74 gauges). Donor's largest gains over flat by zone: 29 +0.212, 28 +0.162, 06 +0.156, 27 +0.127, 02 +0.121.
- **Sensitivities:** donor k = 8 scores 0.9829 and k = 3 0.9812; basis with 4 or 8 components 0.9789 and 0.9799 (0.9715 and 0.9700); basis on the static predictors plus annual P and T 0.9736. A different k is a new rule in a new issue; the gain over k = 5 is 0.0005.
- **Chinook windows (Buck Creek 08EE013, Bulkley at Quick 08EE004, from the record's own months with the held-out donor weights):** fry migration at Buck Creek from 26.8 % over the gauge to 16.8 %, at Quick from 5.6 % to −2.9 %; spawning 3.0 % → 5.5 % and −0.5 % → −2.3 %; migration unchanged at 0. With the held-out balance's own months the errors are the balance's, not the shape's: on #102's months Buck Creek is +208 to +242 % in the low-flow windows and −29 % in migration, and Quick −10 to −18 % (on the regression's months, +150 to +178 %, −37 %, and −13 to −22 %). Held out, the donor months make Buck Creek's late-summer error larger.
- **The issue's free day-of-year curve, measured and set aside.** #70 proposed a day-of-year hydrograph carrying the whole shape. The donor mean of the training gauges' doy shares with no month constraint scores a median 0.909 against the record's 365 shares, and aggregated to months its NSE against the observed shares is **0.939, against 0.874 for the regression's held-out shares (`cv_share` until #102)**: at the monthly scale a donor shape beats the #16 share regression. Reported, deciding nothing here; #102 took it up, and the donor's months now ship ("Monthly shares from donor gauges (#102)" below).
- Published on 2026-10-20 in `segment_daily` for both sources (#99): the balance's published months laid on this shape, beside routed PCIC's days; layout and checks in `research/discharge_publish.md`.

### Monthly shares from donor gauges (#102)

**Verified:** 2026-10-19 · **Issues:** #102 (from #70's free-curve measurement; daily follow-up #99) · **Produced by:** `scripts/wb_validate.R` (rule and outcome), `scripts/wb_share_donor.R` (`data/checks/wb_share_donor_20260717.txt`), run on m4 (logs `data/logs/102/`)

#70 had measured, without deciding anything, that a donor mean of the training gauges' shares beats the #16 regression at the monthly scale (0.939 against 0.874). That number was known, so the guard against a lucky pick was to fix every setting of the candidates in advance, not to widen the margin.

**Rule, fixed in `scripts/wb_validate.R`'s header (a8ca570) before any candidate was coded or scored:** on the static share predictors #16 ships (`elev, e_km, n_km, snowmelt_doy_50, swe_max`), three candidates:
- `regression`, the incumbent;
- `donor`, the inverse-distance mean of the observed monthly shares of the k = 5 nearest training gauges, each predictor scaled by its SD, using #70's weighting (`wet_donor_mean()`, now shared with the daily shape);
- `blend`, the equal-weight mean of the two.

A candidate ships if its median per-gauge share NSE beats the regression's by at least 0.01 in two pools: the shipped fit's blocked CV, and a leak-free pool in which each held-out gauge's upstream and downstream training gauges are removed and every method is refitted. If both candidates pass, the higher blocked-CV median ships. There is no "kept on both fits" clause, because #81 retired the 2025-10-14 fit. Two choices were made at the plan gate (airvine, 2026-10-19): the months only (#70's within-month shape stays the daily method, refitted on the new months), and a symmetric leak test.

**Result: donor ships** (315 gauges; every AET variant gives the same outcome, the annual of every variant is identical to before, and #16's median reproduces to 0.873517978845096).

| median per-gauge NSE | regression | donor | blend |
|---|---|---|---|
| share, blocked CV (the rule) | 0.8735 | **0.9389** | 0.9187 |
| share, leak-free (the rule) | 0.8735 | **0.9353** | 0.9209 |
| monthly flow, blocked CV | 0.727 | 0.813 | 0.810 |
| share, short-record test gauges (110, not deciding) | 0.772 | 0.837 | 0.812 |

The donor scores 0.9389 here against #70's free curve at 0.9388. The two differ in what they average: here the gauges' monthly-volume shares, with an exact-match branch; there, day-of-year shares summed to months.

- **Where it helps most:**
  - Gauges that peak outside May–June: share NSE 0.725 to 0.892, monthly NSE 0.494 to 0.753.
  - The Liard (WSC area 10, 19 gauges): 0.785 to 0.911. Its winter months, which the regression left −74 % and −80 % low in February and March, now run within 4 %.
  - Zones 27–29, three of the five zones where the regression scored under 0.75 (with 10 and 11). Zone 27 goes from 0.511 to 0.942.
  - The freshet: at the 241 May–June peak gauges, 57.7 % are below the gauge in the peak month (66.4 % under the regression), the median peak-month error is −6.2 % (from −12.7 %), and 85.9 % have the same peak month (from 75.9 %).
- **Where it does not:** the regression scores higher in four of the 29 zones: 17 (4 gauges, 0.887 to 0.824), 06 (3 gauges, 0.937 to 0.879), 16 (6 gauges, 0.933 to 0.917) and 26 (13 gauges, 0.884 to 0.882). Zones 01 and 02 gain under 0.005. Lake outlets gain (0.760 to 0.867) but stay the weakest of the report's non-zone groups (zones 10 and 17 score lower).
- **Leak.** Removing related gauges costs donor 0.0036 (0.9389 to 0.9353); the regression reads 0.8735 in both pools, to four decimals.
- **The daily shape on the new months (`wb_shape_daily.R` rerun).** The rule picks donor again: 0.9824 on observed months, unchanged, because that score does not use the held-out months. On the held-out months, which is what the product gives, the within-month donor now scores 0.909 (0.849 on the regression's months). That equals #70's free 365-day curve (0.9091). So the months-only choice loses nothing at the daily scale against the curve #99 was to weigh.
- **What a donor publishes.** At a calibration gauge, the donor's nearest match is the gauge itself at distance 0, so the published months there are the gauge's own observed shares times the modelled annual. The one exception is 08NM240 and 08NM241, two gauges on one fundamental watershed with identical predictors: their watershed publishes the mean of the two gauges' shares (April 0.096 and 0.053). Watersheds near a gauge in predictor space get almost the same shape. The annual is unchanged everywhere: month 0 is byte-identical in all 24 basins, and `pick` does not move.
- **Published** on 2026-10-19 as build 8ca2dee (manifest built 22:34Z): 20 of 67 parts identical to 94deeb5 (the routed ones), every value check passing, and the BUILD rerun after the upload 67 of 67 identical to it. The monthly-flow article was rewritten on it: the Bulkley calibration gauges now carry their own monthly pattern, and at 08EE003, which no fit uses, the balance is +379 % and +470 % in the two late-summer Chinook windows.

### The main-stem gate (#47)

**Verified:** 2026-11-13 · **Produced by:** `scripts/wb_gate_rule.R` (the rule, registered in its own commit before any score), `scripts/wb_gate_score.R` → `data/checks/wb_gate_main_stems.txt`, from both fits' stored `cv_aet-<AET>.rds` (no refit) · run logs `data/logs/163/` on the machine with the full runs.

Before #47 the zone adjustment shipped only if it beat raw P − AET on headwater gauges. The main stems, which the adjustment corrects most, are measured only by nested gauges, so the gate could drop the adjustment over a headwater tie while the main stems read low without it: on `fit_20260717` it failed by 0.03 point (Peace 0.77, Skeena 0.68 of observed raw), and the user kept it through a per-fit override.

- **The rule.** Keep the adjustment if it beats raw on headwater gauges (blocked-CV MAE). Otherwise keep it unless it is worse there by more than 1.0 point (#83's acceptance margin) and no better on nested gauges. `fits.rds` records the deciding arm (`gate_arm`: headwater, margin, nested or dropped) beside the strict headwater `gate_pass`; the override file is retired, and a fit holding one is refused.
- **Disclosed.** Both fits' headwater and nested MAEs, adjusted and raw, were public before the rule was written, so it was not written blind to them; the margin is #83's, set for another purpose.
- **Scored on every variant of both fits.** 2 of 20 change, both `fu35`, a transparency variant that cannot win: on `fit_20251014` it loses on headwater gauges by 0.40 point (kept by the margin), on `fit_20260717` by 1.41 points but scores 19.0 % against raw's 24.6 % on nested gauges (kept by the nested arm). Both were dropped before. The shipped `cfu` on `fit_20260717` is kept by the margin (30.72 against 30.69 headwater; nested 17.6 against 21.5). Every other variant beats raw on headwater gauges on both fits. The owner chose to ship the rule with the two flips.

### What this says about the BC Water Tools

Their accuracy figures are in-sample, and after the undocumented "final adjustment to measured flows" they are near 0 % at the gauges. They are not a measure of skill at ungauged sites. The open reimplementation suggests that out-of-sample skill of this method family, province-wide, is about 33 % MAE on annual runoff (38 % for headwater basins) with the CGIAR AET Chapman used, and about 28 % (31 %; 32 % under a fully nested selection) with that AET floored by a Fu–Budyko demand (#15). Our release comparison (#5) should score their values at stations held out of *their* fit where possible.

### Follow-ups

- #14: transboundary upstream area.
- #15: the ET experiment. Done; see "The ET experiment" above.
- #18: MOD16 as a challenger. Done; `cfu` stays. See "MOD16 as a challenger (#18)" above.
- The Budyko floor is annual only. The monthly shares still regress on CGIAR's monthly AET (see #16 for the monthly predictors).
- Zone 24 (Southern Thompson Plateau) runs at +93 % held out on the shipped 2026-07-17 fit (+102 % on 2025-10-14). The candidates are listed in "The ET experiment" above. MOD16, which is independent of P, left +166 % there (#18). Against PCIC (#45), the evidence leaned to climr's plateau P without a registered verdict. Against plateau-elevation observations (#50), climr is at most modestly high relative to the interior (D 1.09, not decided), and part of #45's gap is PNWNAmet's. Licensed diversions above the gauges are ruled out (#53): 0–2 mm/yr against overshoots of 26–245 mm. What remains is P between the ridge-top gauges and the basins they drain, and how the model partitions P in small basins with very low observed runoff.
- The pre-#15 input caches (CGIAR, climr, DEM, zones raster) are keyed on content and parameters but not on their builder code, as #15's two new builders now are (#19). Since #23 the CGIAR crop is also keyed on its figshare archives' md5s and the DEM on its GLO-90 tiles' ETags; rebuilt under those keys, both held the same bytes (#163).
- #16: snow predictors for the monthly shares. Done; kept. See "Snow predictors for the monthly shares (#16)" above. Zone 27 is worse with them. Published with #77: build acb820f, uploaded 2026-10-15.
- #70: the balance's daily shape within the month. Done; donor ships. See "Daily shape within the month (#70)" above. Published in `segment_daily` (#99).
- #102: how the monthly shares are made. Done; the donor gauges' shares ship. See "Monthly shares from donor gauges (#102)" above.
- #76: the province run should reproduce to the bit. Done in code: the fetches return polygons in id order and the upstream sums add them in id order, so shuffled Fraser and Columbia fetches sum to identical values (on the same software; PostGIS, GEOS, PROJ, terra and GDAL each set last bits too). `scripts/wb_upstream_order.R` replays two runs' stored row orders through the sums. Two runs from scratch under it (key `92b893c4da`, 2026-10-24) were identical in every sample and upstream file. `fit_20260717` was refit under that run with its decision files carried over: every decision came out identical (the AET `cfu`, donor shares, the snow specification, the adjustment kept) and every number within 1.3e-12 relative of the fit made under `e675918817`; the balance output and the segment table moved by at most 7.2e-11 relative, which is rounding, and the publish build passes every check.
- Small basins (#176): the balance's +14 % median at gauges under 100 km² comes in with the zone adjustment (raw P − AET is +1.9 %); against PCIC the raw terms compensate, and catchment traits held out are undecided. See `monthly_error.md`, "By basin size". Of the two candidates #199 scored, zone-line blending passes at 20 km but raises the small gauges' median from +14.3 % to +16.5 %, and the trait regression did not enter: check B with slope and solar exposure added stays undecided.
- An upstream note to climr on the ClimateNA coastal gap: drafted, not posted.
- rspatial/terra#2195: `rasterize(filename = )` with an integer datatype writes NA as 0 (worked around in `scripts/wb_inputs.R`).

## 1. Citation and companion sources

- **[S] Citation.** Chapman, A.R., B. Kerr and D. Wilford. 2018. "A Water Allocation Decision-Support Model and Tool for Predictions in Ungauged Basins in Northeast British Columbia, Canada." *JAWRA* 54(3): 676–693. https://doi.org/10.1111/1752-1688.12643
  - Paper No. JAWRA-17-0084-P. Received 2017-06-21, accepted 2018-02-26.
  - Title as printed in the PDF metadata and on the first page. The `nr-bcwat` knowledge-transfer (KT) doc drops ", Canada" from the title.
- **[S] Open access.** The article is open access under CC BY-NC-ND (footnote 1, p. 1). There is a free PDF at https://www2.gov.bc.ca/assets/gov/environment/air-land-water/water/northeast-water-strategy/chapman_et_al-2018-jawra.pdf (18 pp.; downloaded HTTP 200). The Wiley page returns 403 to scripts.
  - Note: the ND clause forbids adaptations of the text. It says nothing about reimplementing the method.
- **[S] Precursor paper.** Chapman, Kerr & Wilford 2012. "Hydrological Modelling and Decision-Support Tool Development for Water Allocation, Northeastern British Columbia." Geoscience BC *Summary of Activities 2011*, Report 2012-1, pp. 81–86. https://cdn.geosciencebc.com/pdf/SummaryofActivities2011/SoA2011_FullVolume.pdf (PDF pp. 88–93).
  - It gives two details the JAWRA paper omits: how the ET adjustment works, and the monthly predictors (see §2 and §3).
  - It also cites a pilot study: Chapman & Kerr 2011 (Horn River and Liard basins). **[U]** I did not locate it.
- **[S] KWT watershed report.** The Elk River report (2022-02-01) is public as an attachment to an IAAC filing: https://iaac-aeic.gc.ca/050/documents/p80087/155090E.pdf. Its "Accuracy" note (p. 34) reads: "water balance approach … 143 watersheds with hydrometric gauges … calibrated using streamflow measurements from the Water Survey of Canada, and validated using a leave-one-out cross validation … Mean error = 4.3%, Median Error = 0.3%, Mean Absolute Error = 14.8%, Watersheds within +/- 20% = 79%."
  - The report's "Hydrologic Variability" page (pp. 35–36) states that KWT variability percentiles come from **PCIC VIC `hydro_model_out`** (Jan 2014 release, downloaded 2018-01-15).
    - Historical period: 1976–2006.
    - Futures: CGCM3, GFDL 2.1 and HadCM A2.
    - Outside PCIC coverage it uses Livneh et al. 2015 (UC).
    - The percentiles are "scaled using the hydrology estimates on page 3", i.e. the water-balance MAD.
  - **[I]** This is directly relevant to `wet`: KWT already rescales PCIC VIC to the Chapman-style MAD.
- **[S] Tool-specific reports.** No per-region methods report was found for the Omineca, Cariboo, Kootenay or Northwest tools. Each tool's report carries a one-paragraph accuracy note (as in the KWT example). **[U]** Whether Foundry or the Province holds internal methods reports.
- **[S] Independent gauge inventory for the same zones.** Ahmed, A. 2015. *Inventory of Streamflow in the Omineca and Northeast Regions*. BC MoE, EcoCat report 48460: https://a100.gov.bc.ca/pub/acat/public/viewReport.do?reportId=48460
  - It gives 1981–2010 normals per natural (or minor-regulation) WSC station.
  - It comes with per-hydrologic-zone datasheets (zones 3, 4, 6, 7, 8, 12, 13) and a summary `.xlsx`.
  - Obedkoff's regional "Streamflow in …" series (2000–2003) and the newer "Inventory of Streamflow" series (2017–2020) are also on EcoCat. **[U]** I did not locate the Obedkoff 2000 Omineca–Peace PDF itself; the for.gov.bc.ca "bib47546" hit is an unrelated restoration document.

## 2. Annual model

- **[S] Precipitation (P) and temperature.** From ClimateWNA (Wang et al. 2012), which is PRISM-based and "scale-free" (DATA section, p. 6).
  - The paper **does not state the ClimateWNA version or the normal period.**
  - The `nr-bcwat` file `client/src/constants/model-information.js` records it per tool:

    | Tool | ClimateWNA version | Normal period |
    |---|---|---|
    | NEWT | 4.62 | 1961–1990 |
    | KWT | 4.62 | 1961–1990 |
    | Cariboo | 4.62 | 1961–1990 |
    | OWT (Omineca) | 4.72 | 1961–1990 |
    | NWWT (Northwest) | 4.72 | 1971–2000 |

  - **[I]** Those values are partly placeholder (see §6).
- **[S] ET source.** CGIAR-CSI Global Soil-Water Balance (Trabucco & Zomer 2010), p. 6.
  - PET: modified Hargreaves (Droogers & Allen 2002) on WorldClim 1950–2000, 1 km.
  - A monthly soil reduction factor gives AET. It uses a linear stress function with a fixed 350 mm maximum soil water, and the vegetation coefficient is fixed at 1 (an "agronomic crop"), p. 8.
- **[S] Land-cover adjustment of AET.**
  - JAWRA p. 8 says the AET "was adjusted" using measured AET by cover type, collected in Table 3 (26 settings: barren 126±32 mm, coniferous 276±71, deciduous 492±86, shrub 195±51, snow/ice 51±7, water 350–643, etc.).
  - The 2012 paper (p. 83) gives the mechanism: the land cover was rasterised "to values numerically equivalent to the ratio of the actual evapotranspiration for the land cover or vegetation type to that of the estimated agronomic evapotranspiration rate", i.e. **AET_adj = AET_CGIAR × ratio(class)**. The ratios "were adjusted within the model", i.e. tuned during calibration.
  - **[U]** The final ratios per class are not published.
- **[S] Land cover data.** Land Cover Circa 2000 (Canada 2009), with gaps filled by BC VRI and Baseline Thematic Mapping (pp. 8–9).
- **[S] Other inputs.**
  - DEM: Geobase (Canada 2000).
  - Nominal resolution: **600 m**; the inputs range from 100 to 1,000 m (p. 6).
  - Tools: gvSIG/SEXTANTE, Systat 13, and R for leave-one-out cross-validation (LOOCV).
- **[S] Water balance.** RO_pred = P − ET per cell, annual mm (Eq. 1, p. 4). Groundwater is assumed to be net zero. The cell values are integrated over each gauge's FWA-delineated catchment.
- **[S] Residual adjustment** (Eqs. 2–3, p. 5).
  - RO_resid = RO_pred − RO_obs.
  - The residual was regressed on the candidate predictors: mean elevation, drainage area, mean annual T, mean annual P, UTM northing and UTM easting (Table 2 correlation matrices). Tests: p ≤ 0.05, K–S normality, visual check of homoscedasticity.
  - The regression is fitted **separately per Obedkoff (2000) hydrologic zone**:

    | Zone | n | Predictors | Adj. R² | SEE |
    |---|---|---|---|---|
    | Southern Interior Plains (Peace) | 18 | UTM easting + mean annual P | 0.72 | 39 mm |
    | Northern Interior Plains (Liard) | 27 | UTM northing + mean annual P | 0.51 | 32 mm |

  - The coefficients were applied to gridded P, northing and easting, and RO_adj = RO_pred + RO_resid_regress.
  - **[U]** The regression coefficients are not published.
  - The KT doc's instruction "for each region, take the variable with the highest correlation" is a simplification: the paper used two predictors per zone.
  - **[S]** The UTM axes in Fig. 5 are labelled "Z10N" for the whole study area.
- **[S] A third, undocumented step.** The Table 4 note (p. 11) reads: "a final dataset after adjustment to measured flows".
  - After that step, errors at the gauges fall to near zero (mean 0.2%, median 0.0%), with a few outliers remaining: 07FD004 +6.0, 10CC001 +5.6, 10ED004 +6.2.
  - **[U]** The method is not described anywhere.
  - **[I]** Because some residual remains, this looks like a spatial or interpolated correction toward gauges rather than per-station forcing. It also means the delivered grid is gauge-conditioned near gauges.
- **[S] Accuracy** (Table 5, p. 11; the minus signs are lost in text extraction, so read from the rendered page):

  | Stage | MBE | MAE | ME (median) | Within ±20% |
  |---|---|---|---|---|
  | Raw P − ET | 1.2% | 24.9% | −7.1% | 62.5% |
  | Adjusted | 5.5% | 16.1% | 3.7% | 77.8% |

  - Observed vs modelled annual runoff: r² = 0.96.
  - The error is E = 100·(pred − obs)/obs (Eq. 4).
  - **[S]** The prose (p. 9) calls 1.2% and 3.7% "ME", which contradicts Table 5 (1.2 is the MBE; 3.7 is the median). The Eq. 4 text also mislabels the abbreviations. Trust the table: `nr-bcwat` NEWT = mean 5.5 / median 3.7 / MAE 16.1 / 77.8.
  - **[U]** Whether Table 5 is in-sample or LOOCV. LOOCV is described as used "to test" (p. 6), but the table is not labelled.
- **[S] Pattern in the errors.** Under-prediction in high-elevation and high-P basins, attributed to ClimateWNA under-estimating mountain precipitation (p. 9).

## 3. Monthly model

- **[S] Response.** The percentage of mean annual runoff in each month: RO-MONTH = 100·(monthly obs mm / annual obs mm) (Eq. 5, p. 6).
- **[S] Candidate predictors.**
  - 2018: mean watershed elevation, drainage area, mean monthly T, mean monthly P, UTM northing, UTM easting.
  - 2012: **grid cell** elevation, northing, easting, monthly T and monthly P, with no drainage area.
- **[S] Fitting.** One regression per month (12 in total), p ≤ 0.05, with variables kept only where significant. The model is fitted **for the whole study area, not per zone** ("across the study area", p. 6).
- **[S] Fit statistics.**
  - Adjusted R²: August 0.46 (SEE 2.6 "mm") up to January and February 0.82 (SEE 0.3 "mm"). Most months are 0.60–0.82.
  - Fit is judged by Nash–Sutcliffe (NS) and Spearman's rank correlation (rs) between the modelled and observed 12-month series per station: median NS 0.92 (85% ≥ 0.8), median rs 0.98 (91% ≥ 0.9) (p. 9, Table 4).
  - Some stations fit poorly: 07FD004 NS −0.42, 07FD001 0.09, 07FD009 0.25.
  - In 2012 the adjusted R² ranged 0.50–0.76 and the median NS was 0.94.
- **[S] Application.** The coefficients are "applied to the gridded data of adjusted annual runoff (RO_adj)" to give unit runoff for each month.
- **[U] Summing to 100%.** How (or whether) the 12 shares are forced to sum to 100%, and how negative predictions are handled: nothing is stated.
- **[I] Scale.** The regression is fitted on watershed means but applied to cells. That cannot work for drainage area as a cell attribute, so either area was never significant or the monthly split is computed per upstream watershed (see §7).
- **[S] What `nr-bcwat` stores.**
  - Per fundamental watershed: `q01…q12` and `qyr` in mm.
  - MAD m³/s = qyr/1000 × upstream_area_m² / (365.25·86400).
  - Monthly m³/s uses the calendar days of each month, with February = 28 (`database_initialization/queries/bcwat_watershed_data.py`, Cariboo and KWT rollups).
  - The KT doc says fundamental-watershed values are the "average" of the intersected grid, and the upstream value is the "average value of the monthly hydrology of the upstream watershed segments". **[U]** Whether that average is area-weighted.

## 4. Stations

- **[S] Selection rules** (p. 9): unregulated flows, at least 5 years of record. Excluded: large main-stem rivers arising outside the study area (Peace, Liard), lake outlets, and drainages with man-made controls. The same rules appear in the KT doc, Step 1.
- **[S] Record periods.** Each station's full period of record was used; Table 4 gives from/to years, which span 1944–2009 (e.g. 07FB005 1978–2001, 07GD004 1993–2009). The periods are **not aligned to the ClimateWNA normal.**
  - Catchments range from 38 to 43,200 km².
  - Only 2 are under 100 km², and 16 are under 500 km².
  - Catchments were delineated from the 1:20k FWA.
- **[S] The station list is published.** Table 4 (pp. 10–11) lists all 45 stations with area, years, measured mm, raw/adjusted/final mm and % error, NS and rs. They are in BC, Alberta and the NWT.
- **[S] 2012 had more stations.** The 2012 version used **53** stations (Table 1 there, with record lengths).
  - The 8 in 2012 but not 2018: 07FC002, 07FD011, 07FD013, 07GD001, 07GD002, 07GD003, 07JF004, 10BE009.
  - **[U]** Why they were dropped.
- **[S] Station tables in the data release.** For the other tools, `nr-bcwat` migrates `nwwt|owt.fdc_wsc_stations_in_model` (station_number, excluded, exclusion_reason, geometry), so the release should carry per-tool station lists with exclusion reasons.
  - The flow-duration-curve tables (`fdc`, `fdc_distance` with `candidate` and 12 monthly distances, and `fdc_physical`) indicate that OWT and NWWT flow-duration curves come from analogue stations picked by physical similarity. **[I]**

## 5. Region boundaries

- **[S] Provincial layer.** `WHSE_WATER_MANAGEMENT.HYDZ_HYDROLOGICZONE_SP`.
  - Catalogue record: "Hydrology: Hydrologic Zone Boundaries of British Columbia", id `329fd234-8835-4d44-9aaa-97c37bfc8d92`, Open Government Licence – BC. Available through WMS/WFS at openmaps.gov.bc.ca.
  - It has 29 zones, fields `HYDROLOGICZONE_NO` and `HYDROLOGICZONE_NAME`.
  - Zone 6 SOUTHERN INTERIOR PLAINS and zone 4 NORTHERN INTERIOR PLAINS are the two zones Chapman used. Also relevant for the plains: zone 7 Southern Rocky Mountain Foothills and zone 3 Northern Rocky Mountains.
- **[S] Extended version.** Catalogue record "BC Hydrologic Zones", id `481d6d4d-a536-4df9-9e9c-7473cd2ed89e`, OGL-BC. Zip download: `bc_hydrologic_zones.zip`.
  - Contents: shapefile, BC Albers, 43 features, DBF dated 2021-03-19, fields `HYDZN_NO` and `HYDZN_NAME`, plus US HUC6 fields.
  - The record describes the zones as "defined previously by Obedkoff and others" and "extended into the neighbouring province, territories, and states" for the 2020 RFFA project.
  - **[I]** This extended version is the one to use, because the calibration gauges lie in Alberta and the NWT.
- **[S] Also available.** `WHSE_WATER_MANAGEMENT.HYDZ_ANNUAL_RUNOFF_LINE` (Normal Annual Runoff isolines, 1961–1990; OGL-BC), a legacy Obedkoff-era product and a useful reference surface, though not an independent one: it was drawn from Water Survey of Canada gauges. Scored at the calibration gauges in `runoff_products.md`.

## 6. Coverage by tool

- **[S] Tools and dates** (news releases):
  - NEWT (Northeast), 2012–2016: Chapman & Kerr 2016, water.bcogc.ca/newt.
  - Northwest Water Tool (NWWT), 2014-09-24: "123 hydrometric stations in B.C., the Yukon and Alaska".
  - Omineca (OWT), 2015-06-17: the release gives the **same** "123 stations in B.C., the Yukon and Alaska".
  - Cariboo, 2016-06-14: "119 long-term hydrometric stations".
  - Kootenay-Boundary (KWT), 2018: 143 stations. Variability and futures come from PCIC and UC VIC.
- **[S] Tools in the `nr-bcwat` watershed module.** Regions 3 = Cariboo, 4 = KWT, 5 = NWWT, 6 = OWT (`get_watershed_region_by_id.py`: `region_id IN (3,4,5,6)`). `swp` and `nwp` (regions 1–2) come from a `bcwmd` schema. **[U]** What those two are.
  - **NEWT is not a region in `nr-bcwat`.** It is only the fall-through default in `Methods.vue`. **[I]** The northeast may not be in the new tool's watershed data.
- **[S] Per-tool metrics in `model-information.js`** (n / mean / median / MAE / % within ±20% / climate normal / ClimateWNA version):

  | Tool | n | Mean | Median | MAE | Within ±20% | Normal | ClimateWNA |
  |---|---|---|---|---|---|---|---|
  | OWT | 104 | 0.0 | 0.0 | 13.0 | 76 | 1961–90 | 4.72 |
  | NWWT | 123 | 0.0 | 0.0 | 13.0 | 76 | 1971–2000 | 4.72 |
  | NEWT | 45 | 5.5 | 3.7 | 16.1 | 77.8 | 1961–90 | 4.62 |
  | KWT | 143 | 4.3 | 0.3 | 14.8 | 79 | 1961–90 | 4.62 |
  | Cariboo | 104 | 0.0 | 0.0 | 13 | 76 | 1961–90 | 4.62 |

  - SWP and NWP are copies of NEWT.
  - A `// TODO: update … once we get it` comment covers KWT, SWP, NWP and Cariboo.
  - **[I] Reliability of the table:**
    - KWT matches the Elk report exactly, so it is real.
    - Cariboo is a copy of OWT's numbers, and 104 contradicts the 119 in the release.
    - OWT's 104 contradicts the release's 123.
    - Mean and median of exactly 0.0 alongside MAE 13% is unusual: it is consistent with metrics computed after a bias correction, but that is speculation.
- **[S] A display bug.** `Methods.vue` reads `regionMethodsData.climateDriverYears`, but the constant key is `cwnaDriverYears`. **[I]** The climate years therefore render blank.
- **[S] One method across tools?** Methods.vue says every tool used "similar methods to those described in" Chapman 2018, with ClimateWNA 4.72 drivers. **[U]** Per-tool variants: the zones used, the ET source (the WorldClim-based CGIAR product is global, so probably the same), the number of monthly regressions, and whether each tool had the "final" gauge adjustment. KWT adds PCIC-scaled daily percentiles and OWT/NWWT add analogue-station flow-duration curves; those are extra products, not variants of the MAD model.

## 7. Where the method is silent or ambiguous, and a reimplementation must choose

1. **ClimateWNA version and normal period.** Not in the paper; `nr-bcwat` gives 4.62 or 4.72 and 1961–90 or 1971–2000 by tool. ClimateWNA has since been superseded by ClimateNA (v7+). Choose a version and a normal, and say that the choice shifts P.
2. **Gauge period vs climate normal.** Gauges used their full record (1944–2009) against a 30-year normal. Options: (a) full record, (b) only years inside the normal with a minimum-years rule, (c) the 1981–2010 station normals from Ahmed 2015. This choice alone moves observed mm.
3. **ET product.** CGIAR soil-water balance "2010" was v1 (Hargreaves, WorldClim 1950–2000). What is available now is Global High-Resolution Soil-Water Balance **v3** (figshare 7707605, CC0 confirmed via the figshare API on 2026-09-26, 2019, annual and monthly AET), and Global-AI/PET v3 is Penman–Monteith on WorldClim 2.1 (1970–2000). **[I]** v1 may no longer be obtainable, so matching the published ET exactly is probably impossible.
4. **Land-cover AET ratio per class.** Table 3 gives ranges, not the ratios used, and the ratios were "adjusted within the model". Choose: the class midpoint ÷ the regional mean CGIAR AET, or fit the ratios to gauges (which moves ET calibration into the fit).
5. **Land cover source.** Land Cover Circa 2000 plus BC VRI/BTM infill. A modern equivalent is NRCan 2015/2020 30 m or ESA WorldCover; the class crosswalk to Table 3 is ours to write.
6. **Grid resolution and resampling.** 600 m nominal. How ClimateWNA was generated per cell (DEM-driven at 600 m?) and how the 1 km CGIAR grid was resampled are not stated.
7. **Catchment integration.** Mean of cell values in the FWA catchment: area-weighted, cell-centre, or touches? This is the same question `wet` already answers for PCIC.
8. **Residual sign convention.** Eq. 2 defines resid = pred − obs, but Eq. 3 *adds* the regressed residual. Taken literally that doubles the error. Either the regression was fitted to obs − pred, or Eq. 3 should subtract. Pick obs − pred and add it.
9. **Residual regression specification.**
   - Stepwise or best-subset? Model selection is described only as "p ≤ 0.05".
   - Units of the UTM predictors: a single zone (Z10N) extended across the study area, or zone-correct? Using BC Albers is the saner choice and changes the coefficients.
   - Residual regression in mm or in %?
   - Region assignment of a gauge whose catchment straddles zones: by outlet, centroid or majority area?
   - Zones with too few gauges: pool them, or skip the adjustment?
   - How the adjustment surface is blended across zone boundaries: nothing is said, and a hard step is implied.
10. **Is the adjustment surface clipped?** The regression is applied to gridded P, E and N with no limits stated. Extrapolation beyond the calibration range, and a negative RO_adj in dry cells, are unhandled.
11. **The "final … adjustment to measured flows" step** (Table 4 note). Undocumented. Choose: none (report the Eq. 3 surface); inverse-distance or kriged residual correction; or per-catchment forcing upstream of gauges. This decides whether modelled values at gauges are predictions or restatements of the gauges, which matters for comparing against their release.
12. **Error metric conventions.**
    - Eq. 4 is written with RO_pred even for the adjusted model.
    - MBE and ME are mislabelled in the prose.
    - Whether reported metrics are in-sample, LOOCV, or post-"final".
    - For our evaluation: report LOOCV and in-sample separately, and never post-forcing.
13. **Monthly response and form.** Linear in percent? The SEE is reported in "mm" although the response is a percentage. Also: ordinary least squares on shares, or a compositional/logit transform?
14. **Monthly: forcing the shares to sum to 100.** Not stated. Options: renormalise the 12 predictions, predict 11 months and take the residual, or fit a compositional model. Also a floor for negative winter shares.
15. **Monthly: one regression for the study area, or one per zone?** The paper implies the whole area. With 100+ stations across mixed regimes (coast, interior, plains) a single set of 12 regressions will not hold, and the other tools presumably changed this. **[U]** How.
16. **Monthly: where the predictors are evaluated.** Per grid cell (2012 wording) or per upstream watershed (2018 lists drainage area)? Drainage area forces a per-watershed application. Choose per-watershed (upstream means), since the shares are properties of the catchment rather than of a cell.
17. **Monthly predictor definitions.** Monthly T and P for the same month only, or lagged months (snowmelt depends on winter P)? The paper implies the same month only.
18. **Mean vs median elevation.** The residual analysis lists mean elevation, but Fig. 5 plots median elevation.
19. **Upstream accumulation.** `nr-bcwat` says "average of upstream segments". Area-weighted or not? It must be area-weighted to conserve volume; `wet_upstream_mean()` already does that.
20. **Unit conversion.** Annual uses 365.25 days; monthly uses calendar days with February = 28. The sum of monthly volumes therefore ≠ the annual volume by about 0.07%. Choose one convention.
21. **Lakes, glaciers and groundwater.** "Net zero" groundwater is justified only for plains shale. Lake evaporation (ET for the water class is 350–643 mm) and glacier melt are unaddressed for the NW, Kootenay and Cariboo regimes.
22. **Regulation and diversions.** Excluded from calibration, and the output is "natural". A comparison against their release must use natural flow on both sides.
23. **Station screening details.** "Unregulated" by the HYDAT regulation flag or by judgement? Minimum 5 years complete, or counting partial years? The seasonal-only gauges common in the NE: are they allowed?

## Sources

- Chapman et al. 2018 PDF: https://www2.gov.bc.ca/assets/gov/environment/air-land-water/water/northeast-water-strategy/chapman_et_al-2018-jawra.pdf. Cited pages: Eqs. 1–5 on pp. 4–6, DATA on pp. 6–9, Table 3 on p. 8, Tables 4–5 on pp. 10–11, Limitations on p. 14.
- Chapman et al. 2012, Geoscience BC SoA 2011 pp. 81–86: https://cdn.geosciencebc.com/pdf/SummaryofActivities2011/SoA2011_FullVolume.pdf
- `nr-bcwat` (GitHub `bcgov/nr-bcwat`, main):
  - `documentation/knowledge_transfer_documentation.md`, section "Process for adding a new region to the framework"
  - `client/src/constants/model-information.js`
  - `client/src/components/watershed/report/Methods.vue`
  - `database_initialization/queries/bcwat_watershed_data.py`
  - `database_initialization/queries/bcwat_obs_data.py` (the `region_query`)
  - `backend/queries/watershed/get_watershed_region_by_id.py`
- KWT Elk River report: https://iaac-aeic.gc.ca/050/documents/p80087/155090E.pdf (accuracy note p. 34; PCIC variability pp. 35–36)
- News releases:
  - NWWT: https://news.gov.bc.ca/releases/2014FLNR0228-001419
  - OWT: https://archive.news.gov.bc.ca/releases/news_releases_2013-2017/2015FLNR0127-000891.htm
  - Cariboo: https://archive.news.gov.bc.ca/releases/news_releases_2013-2017/2016FLNR0122-001030.htm
  - KWT: https://news.gov.bc.ca/releases/2018FLNR0205-001541
- BC Data Catalogue:
  - https://catalogue.data.gov.bc.ca/dataset/hydrology-hydrologic-zone-boundaries-of-british-columbia
  - https://catalogue.data.gov.bc.ca/dataset/bc-hydrologic-zones
  - https://catalogue.data.gov.bc.ca/dataset/hydrology-normal-annual-runoff-isolines-1961-1990-historical
- Ahmed 2015, Omineca and Northeast inventory: https://a100.gov.bc.ca/pub/acat/public/viewReport.do?reportId=48460
- CGIAR soil-water balance v3: https://figshare.com/articles/dataset/Global_High-Resolution_Soil-Water_Balance/7707605
