# Chapman, Kerr & Wilford (2018): the BC Water Tools method, and what a reimplementation must decide

**Verified:** 2027-01-01 (section 0's figures read again against the fit on HYDAT 2026-10-19, #393; lines drawn on a report not rerun name July's fit or an earlier one); 2026-12-24 (section 0's #76 bullet, the shipped run made again, #370); 2026-12-15 (section 0's report list, the snow shares' scope, the dry interior and small basins, against the reports #291 reran on the refit); 2026-12-04 (section 0, every figure read again against the blended refit's tracked reports, #266; the figures from reports not rerun are the fit before blending, and their lines say so; subsections carrying their own older date were not re-read in full); sections 1–7 2026-10-14 (the paper and its companions, not re-read; their statements about what `wet` does checked 2026-12-03) · **Issues:** #5 (found), #11 (built and validated), #15, #18, #43, #81, #83, #89 (the AET and its rule), #47 (the gate), #16, #102, #70 (shares and the daily shape), #58, #57, #103, #163 (routed PCIC and the pick), #45, #50, #53, #176, #199 (the dry interior and small basins); #263, #266 (zone-line blending shipped), #291 (the diagnostics on it); #393 (the refit on HYDAT 2026-10-19), #389 (the gauges' own area); #261 rewrote section 0 around what ships, its history moved to those issues' archive READMEs · **Produced by:** desk research (sections 1–7); `scripts/wb_inputs.R`, `wb_stations.R`, `wb_province.R`, `wb_validate.R`, `wb_aet_compare.R`, `wb_gate_score.R`, `wb_pooled_test.R`, `wb_shape_daily.R`, `wb_output.R`, `wb_term_diagnose.R`, `wb_plateau_p.R`, `wb_gauge_diversion.R`, `pcic_routed_compare.R`, `segment_output.R`, `wb_refit_accept.R`, `wb_fit_accept.R`, `wb_gauge_area_compare.R`, `wb_release_changes.R`, `wb_map.R` (section 0). **Status:** built. The shipped fit (HYDAT 2026-10-19) subtracts `cfu`, CGIAR AET floored by a Fu–Budyko AET, chosen by a rule fixed before scoring (#15) and re-decided on each release; blocked-CV MAE on annual runoff 27.4 % (30.5 % headwater) at 315 gauges, against 32.6 % (36.7 %) with CGIAR alone. The zone adjustment, blended across zone lines over a 20 km band (#266), is kept by #47's gate, pooled zones get none, and the monthly shares and the daily shape come from donor gauges.

Legend: **[S]** stated in the source cited · **[I]** inferred · **[U]** unknown or not published. Sources are listed at the end; all are online.

---

## 0. As built in `wet` (#11), and what the validation showed

The shipped fit is on HYDAT 2026-10-19, province run `47d09f623f`, annual AET `cfu`, the zone adjustment kept, blended across zone lines over a 20 km band (#263, #266), and pooled zones `none` (#393). Every figure in this section is read from that fit's tracked reports (`data/checks/*_20261019.txt`, `stations_wb_20261019.txt`, `climr_eccc.txt`) unless a line names another source. The refit's chain reran the validation and its ten per-variant reports, the AET comparison, the pooled-zone test, the daily shape, the donor-share breakdown, the output, the routed comparison, the segment table, the daily segment table and the publish BUILD; what is published is in `research/discharge_publish.md`.

Only the reports the refit wrote describe the shipped fit: those with `20261019` in their name, and `wb_province_run.txt`. `side_channel_flow.txt`, made after it, reads the tables published from that fit. Two it did not rerun describe inputs it still reads, unchanged: `climr_eccc.txt` and `wb_inputs.txt`. Every other report under `data/checks/` stands on the fit, build, release or inputs of its own day, whether or not it names them, and a line here drawing on one made on an earlier fit says so. Some of them, not all. On the 2026-07-17 fit (province run `042b51cc4a`, called July's fit here): the small-basin, term, gauge-diversion and WALLY reports, the monthly gauge comparison, the coverage report, the runoff-products report, the three group rebuild reports, the depth report, the network join, the report on lookup areas (`segment_lut_area.txt`) and the station regulation report, which read the tables published from it. On the fit before blending (run `768876badf`): the gate's main-stem record, the snow-share report (#16's record, whose guard refuses a refit) and the candidates' report. The channel-scale report reads the build before blending; the plateau report reads no fit; the temperature baseline's frame report reads run `768876badf`'s upstream means. The refit moves little: no figure in the skill table below changes by more than 0.3 points from July's, and the annual depth of runoff changes by a median 0.01 mm over the province ("Accepting the next refit", below), so a July line still describes the shipped fit closely.

The pipeline holds one fit per HYDAT release (`data/wb/stations_<release>.rds`, `data/wb/<key>/fit_<release>/`, `scripts/wb_fit_lib.R`); `WET_HYDAT_RELEASE` names the release, read from wet's per-user cache and checked against the file's `VERSION` (`wet:::wet_hydat()`), and the shipped fit is `wb_shipped_release`. `fit_20251014` (#15's frozen record) is reproduced at a tag ("Reproducing #15 and #18", below).

### Inputs, all on CGIAR's 30″ grid over BC

- **P and T:** climr 1981–2010 monthly normals. The reference map is downscaled onto a Copernicus GLO-90 DEM, shifted by the mean of the MSWX-blend anomalies over 1981–2010.
  - Averaging the anomalies first matches climr's per-year point average within 0.1 % (#11).
  - Against 57 ECCC 1981–2010 WMO normals: MAP ratio median 1.035, MAT difference median −0.08 °C (`data/checks/climr_eccc.txt`, the 30 observed years alone since #51).
  - The ClimateNA series was tried first. Its 1° anomalies are NA over Haida Gwaii and northern Vancouver Island, which blanked about 160 k land cells.
- **AET:** CGIAR Soil-Water Balance v3 (CC0), annual and monthly, with no land-cover ratio. The annual AET that ships is `cfu`, `max(CGIAR, Fu–Budyko)` ("The annual AET, and how it is chosen", below). The monthly shares do not use AET since the donor shares ship ("Monthly shares", below).
- **Zones:** the extended BC Hydrologic Zones (43 features, 29 in BC).
- **Snow, for the monthly shares and the daily shape only:** cd's ERA5-Land annual `snowmelt_doy_50` (calendar day by which half the year's melt has happened) and `swe_max` (peak SWE), averaged per 0.1° cell over 1981–2010 (`wet_snow_normals()`, `cd_baseline()`'s definition) and resampled bilinearly. `swe_max` is capped at 3,000 mm per cell: ERA5-Land's glacier points carry 5,000–10,000 mm of perennial snow (513 cells of cd's BC extent over 5,000 mm, #16; 584 capped in the grid's crop, `data/checks/wb_inputs.txt`). Mask cells ERA5-Land has no cell for (the coast) are filled from neighbours: 45,879 cells for each layer in 36 passes (the province run's `ex_filled_cells.txt`, gitignored; not re-read). `snowmelt_doy_50` is a calendar-year statistic, so on maritime cells whose melt straddles the new year it is bimodal (835 cells melt before day 60 in at least a fifth of years, #16); it is used as published.
- **Input caches** are keyed on their content, parameters and builder code: since #19 the four pre-#15 builders (CGIAR, climr, DEM, zones raster) hash a method-version constant into their cache names, as #15's and #18's builders do; since #23 the CGIAR crop is also keyed on its figshare archives' md5s and the DEM on its GLO-90 tiles' ETags, and rebuilt under those keys both held the same bytes (#163).

### Stations

- 352 natural HYDAT stations with ≥ 10 complete years in 1981–2010.
- 336 snapped to FWA within ±10 % area (median ratio 1.000). HYDAT 2026-07-17 adds no years to the window but revises gross drainage areas, so more snap than on 2025-10-14 (309; #43). HYDAT 2026-10-19 snaps the same 336, and no daily flow of 1981–2010 differs between the two releases at any of them (#393).
- 315 calibrated on: basin ≥ 95 % in BC and on the grid. They fall in 94 blocked folds (WSC sub-sub-drainages); 238 are headwater gauges and 77 nested.
- A gauge's observed depth is its flow over the area above the gauge: the area at its polygon's outlet, or, at 12 of the 315 whose polygon is measured further down the river, the main-flow tree's area at the gauge's segment (`gauge_area_m2` in the stations file, #389). The two differ by at most 6 % (07FD004, 338.9 against 318.8 km²). Scored on July's release with and without it (`data/checks/wb_gauge_area_compare_20260717.txt`): the 12 gauges' mean error falls from 22.9 % to 21.9 %, all gauges' from 27.45 % to 27.41 %. The predictors stay the polygon's.

### Choices where the paper is silent (section 7)

The item numbers refer to section 7.

- **2:** the gauge period matches the 1981–2010 normal.
- **3, 5:** a different ET product and land cover, with no land-cover ratio.
- **7:** area-weighted catchment integration on one analysis mask.
- **8:** the residual is fitted as obs − pred and added.
- **9:** zone intercept + P per zone, applied through zone-share-weighted upstream means, so fit and application agree exactly. Zones with fewer than 8 dominant gauges are pooled and get no adjustment ("Pooled zones", below). Each zone's coefficients are blended across its edges: its weight falls off linearly from 1 inside it to 0 at 10 km outside, so the transition is 20 km wide, and a cell's share of each zone is that zone's weight over the sum of weights (`wet:::wet_zone_soft()`), so fit and application still agree exactly (#263, #266; a hard boundary until then).
- **10:** cells stay signed; the output is floored at 0.
- **11:** no final adjustment to the gauges.
- **12:** blocked CV and leave-one-out are reported separately from in-sample.
- **13–15:** the shares that ship are the donor gauges' observed shares. The regression they replaced was OLS on shares, floored at 0 and renormalised, pooled over the province.
- **16:** predictors per watershed, as upstream means. The shares' static predictors are elevation, easting, northing, `snowmelt_doy_50` and `swe_max`.
- **20:** 365.25 days a year, February 28.25, so months sum to the year.

### The annual AET, and how it is chosen

**The question.** CGIAR's AET comes from a soil bucket driven by WorldClim P, so it is capped by that P. In dry country climr's P is higher, and P − AET overshoots. #15 scored four alternatives under the same blocked CV, and #18 two more:
- **`lc`:** Chapman's land-cover ratio on CGIAR, using the Table 3 class values, NRCan 2020 land cover and nothing fitted;
- **`tc`:** TerraClimate 1981–2010 AET;
- **`fu`:** Fu–Budyko AET from climr P and Hargreaves PET (climr Tmax/Tmin), ω = 2.6 (ω = 1.5, 2.0 and 3.5 are scored for transparency only);
- **`cfu`:** max(CGIAR, `fu`), i.e. CGIAR constrained from below by the Budyko demand;
- **`mod16`:** MOD16A3GF v061 (NASA LP DAAC; Penman–Monteith on MODIS land cover, LAI and albedo with GMAO meteorology), which estimates ET without a precipitation field, so it is the independent AET #15 lacked. Its 2001–2020 mean per 500 m pixel (a pixel counts with at least 10 valid years) is put on the 30″ grid in two steps, as the land cover is. Codes 65529–65535 (unclassified, urban, permanent wetland, snow/ice, barren, water, fill) take `cfu`, weighted by area; MOD16 covers 91.5 % of the analysis grid, and a calibration basin's median MOD16 share is 0.99;
- **`cmod16`:** max(CGIAR, `mod16`).

**The rule** (#15's, fixed before any variant was scored; stage 2 is #18's, fixed before scoring; the incumbent is #89's). `scripts/wb_aet_compare.R` re-decides the AET on each release's fit. Scores are as shipped under blocked CV. Stage 1 sets `cfu` against `cgiar`, `lc`, `tc` and `fu`; stage 2 sets stage 1's winner against `mod16` and `cmod16`. A challenger replaces the incumbent only if all four hold:
- (a) headwater MAE at least 2.0 points below the incumbent's;
- (b) all-station MAE no higher;
- (c) nested MAE at most 1.0 point higher, and nested within ±20 % at most 3 points lower;
- (d) a fully nested selection, in which each outer fold picks the variant by the same rule on an inner CV, beats the incumbent's as-shipped headwater MAE.

**What ships.** Without a recorded decision only `cfu` ships, and only when the rule picks it. Any other winner, or one that would ship raw under a fixed pooled variant, gets no winner file, and the report says DECISION TO USER. The user records the AET to ship in `<fit>/aet_decision.txt` (the variant, then who decided and why). It is hashed into the fit's scores, recorded in `fits.rds`, and copied into each later release's fit; a fit that should have one and does not is refused (#81). `fit_20251014` and tag `aet-15-record` keep `cgiar` as stage 1's incumbent, as #15 ran it, and are not rerun.

**Why `cfu` is the incumbent** (#89, registered before any release after 2026-07-17 was scored, and applied also to 2026-07-17's own rescore after its scores were seen). #15 chose `cfu` with `cgiar` as the incumbent. On 2026-07-17 `cfu` and `fu` were 0.9 points apart on headwater MAE when the rule was written (0.7 on the blended refit), and `cfu` is the cell-wise maximum of CGIAR and `fu`, so the two differ mainly where CGIAR exceeds `fu` (zone 17). Under `cgiar` as the incumbent a later release could rank `fu` first on a sub-point difference, sending the decision to the user for a difference that means nothing; the AET inputs are fixed climatologies, and a new HYDAT release changes only revised gauge flows and a few calibration gauges. With `cfu` the incumbent a challenger must beat it by #15's bar. Rejected: freezing `cfu` and no longer re-deciding per release (it drops the check at each refit, and `aet_winner.txt` is read across the chain, so removing it is a wider change); a bigger margin for `fu` alone (a special case for one pair, where an incumbent bar covers every pair the same way).

**Disclosed.** The incumbent was changed after seeing that `cfu` and `fu` are close. It cannot change the 2026-07-17 result, since no eligible challenger beats `cfu` on headwater MAE at all. It favours the status quo, and (d) leans that way most: it compares the nested selection with `cfu`'s as-shipped headwater MAE, which is itself post-selection, because the pooled variant and the gate were decided on `cfu`'s fit; #18 accepted the same lean for stage 2. So a run can print (d) as failing while `cfu` wins, as the shipped report does.

**Scores on the shipped fit** (`data/checks/wb_aet_compare_20261019.txt`; blocked-CV MAE on annual runoff, as shipped, 315 gauges):

| AET | Headwater | All | Nested | Nested within ±20 % | Raw headwater |
|---|---|---|---|---|---|
| `cgiar` | 36.7 % | 32.6 % | 20.0 % | 66.2 % | 38.3 % |
| `lc` | 48.5 % | 42.1 % | 22.4 % | 67.5 % | 67.9 % |
| `tc` | 32.7 % | 28.9 % | 17.3 % | 72.7 % | 34.8 % |
| `fu` | 31.2 % | 27.7 % | 16.8 % | 71.4 % | 32.0 % |
| **`cfu`** | **30.5 %** | **27.4 %** | 17.8 % | 70.1 % | 30.7 % |
| `mod16` | 34.7 % | 30.6 % | 18.1 % | 70.1 % | 39.2 % |
| `cmod16` | 33.6 % | 30.1 % | 19.4 % | 64.9 % | 34.7 % |
| `fu` ω = 3.5 (transparency) | 28.9 % | 26.5 % | 19.0 % | 66.2 % | 27.6 % |

- **Stage 1 and stage 2 keep `cfu`.** No challenger meets (a). The nested selection chose `cfu` in all 94 outer folds of both stages and scores 30.5 % headwater, equal to `cfu` as shipped, so (d) prints fail while `cfu` wins; `cfu` alone under the nested procedure, and the two-stage nested selection, also score 30.5 %.
- **The record of each decision.** #15 chose `cfu` on the 2025-10-14 fit, at 31.2 % headwater against `cgiar`'s 38.1 %, and 32.3 % under its nested selection; #18 kept it; #81 re-decided it on 2026-07-17 under `cgiar` as the incumbent, and #91 rescored it under `cfu`. Their tables, fold counts and nested scores are in the #15, #18, #81, #89 and #91 archive READMEs. Before #47's gate the nested selection read 32.5 % on 2026-07-17 (#91); since #47 it equals `cfu` as shipped, 30.5 % on the shipped fit. Each fold still decides its own gate, now under #47's rule.

**Where it helps** (mean error as shipped; Greata Creek 08NM173, P 743 mm, observed 50 mm):

| | `cgiar` | `cfu` | `mod16` | `cmod16` |
|---|---|---|---|---|
| zone 17 | +50.4 % | +44.4 % | +101.1 % | +43.6 % |
| zone 23 | +55.4 % | +21.3 % | +42.4 % | +43.4 % |
| zone 24 | +213.4 % | +93.6 % | +154.2 % | +153.1 % |
| basins < 100 km², MAE | 53.7 % | 40.4 % | 49.2 % | 47.2 % |
| Greata upstream AET | 281 mm | 499 mm | 419 mm | 419 mm |

At Greata the gauge implies an AET of about 693 mm. The Budyko floor raises AET a little in the wet north too, which moves the already-low Skeena and Nass further down (#15 measured 0.01–0.05 at the major-river mouths).

**What the variants say, and who is wrong where:**
- **The overshoot is a mismatch between two products, not a defect in either.** CGIAR is internally consistent: its AET is capped by its own P, which is lower than climr's in the dry interior. Attribution: ours. The model paired a P with an AET computed from a different P. A Budyko floor, computed from climr's own P and demand, removes much of the mismatch.
- **Chapman's land-cover step makes it worse (`lc`),** everywhere and most in zone 17 (+389.7 %). The Table 3 values are Canada-wide means from Liu et al. (2003). The majority-cell CGIAR means in BC are higher (conifer 441 mm against 276 mm; this and the ratios that follow from #15's write-up, 05ef399c, not re-read), so the ratios fall below 1 almost everywhere: conifer 0.63, shrub 0.45, barren 0.31, snow/ice clamped at 0.25. This lowers AET, where the interior needs more. Chapman's ratios were "adjusted within the model" (tuned to gauges) and never published.
  - Attribution: **unresolved.** Table 3 as published cannot reproduce what their calibration did. This is a reason their product cannot be checked without its code.
- **TerraClimate helps (`tc`) but stays P-capped.** Its AET comes from its own bucket on its own P. At the Greata mouth cell that P is 428 mm, against climr's 614 mm (#15).
- **ω = 3.5 wins on headwater raw and loses the nested basins** (19.0 % MAE and 66.2 % within ±20 %, against `cfu`'s 17.8 % and 70.1 %, so it fails (c)). A per-cell Budyko at high ω over-evaporates large, snow-fed basins, where P and demand are out of phase. It is never eligible.
- **MOD16 is better than CGIAR and worse than the Budyko floor on headwater basins**, and the gap fill does not explain it: on the 218 headwater basins at least 80 % MOD16, `cfu` scores 31.4 %, `mod16` 36.0 % and `cmod16` 34.8 %. Where it runs below CGIAR, flooring by CGIAR (`cmod16`) helps. In the dry interior MOD16 leaves most of the overshoot. Two readings fit: MOD16 under-evaporates water-limited terrain (theirs), or climr's P, or the gauges, are off there (ours, or withdrawals). **Attribution: unresolved. [I]** The Budyko floor is built from climr's own P, so it absorbs a P bias by construction; MOD16 cannot. That MOD16's independence from P was not enough is weak evidence that part of the zone 24 residual is on the P or gauge side, not the ET side ("The dry interior", below).
- **The Budyko floor is annual only.** The monthly shares never used it (#16, #102).

**Mechanics** (all in `scripts/wb_province.R`; checked when built, in #15 and #18, and not re-run):
- **One analysis mask,** taken from the #11 layers only, so no variant moves the CGIAR baseline.
- **Land-cover fractions and MOD16.** Codes are resampled nearest onto a 1″ grid aligned with the 30″ grid, then block-averaged. A single average warp from NRCan's Lambert grid treats a lon/lat cell as an axis-aligned box: in western BC that put cells off by up to 0.3, where the two-step method is within 0.009 on the same 40 cells. The two-step reprojection is tested against an exact polygon-overlap oracle on a sheared stripe; a one-step average warp fails that test.
- **Gap fill.** TerraClimate has no cell on 117 coastal cells of the grid (#15's write-up, 05ef399c); those take CGIAR's AET.
- **MOD16 granules.** The tiles are the 9 sinusoidal tiles the grid reaches, not CMR's loose bounding-box match, which returns 12. Granules are listed through CMR and downloaded with `curl` and an Earthdata netrc: 180 granules, about 3.9 GB, in 14 minutes (2026-09-28).

### The gate

**The rule** (#47, registered in `scripts/wb_gate_rule.R` in its own commit before any score; scored by `scripts/wb_gate_score.R` → `data/checks/wb_gate_main_stems.txt` from both fits' stored `cv_aet-<AET>.rds`, no refit). Keep the zone adjustment if it beats raw P − AET on headwater gauges (blocked-CV MAE). Otherwise keep it unless it is worse there by more than 1.0 point (#83's acceptance margin) and no better on nested gauges. `fits.rds` records the deciding arm (`gate_arm`: headwater, margin, nested or dropped) beside the strict headwater `gate_pass`. The main stems, which the adjustment corrects most, are measured only by nested gauges: a headwater-only gate could drop the adjustment over a tie while the main stems read low without it. Raw P − AET on the shipped fit reads Peace 0.77, Skeena 0.68, Nass 0.64 and Fraser at Hope 0.93 of observed (#43's output run; the #43 archive README).

**On the shipped fit** `cfu` is kept by the headwater arm: 30.52 % adjusted against 30.65 % raw on headwater gauges, 17.8 % against 21.5 % on nested ones (`data/checks/wb_validation_20261019.txt`); July's fit by the same arm (30.57 % against 30.69 %), and the fit before blending kept it by the margin arm (30.72 % against 30.69 %). When the rule was written it was scored on every variant of both fits then shipped (`data/checks/wb_gate_main_stems.txt`, not rerun): 2 of 20 changed, both `fu35`, which cannot win: on `fit_20251014` it lost on headwater gauges by 0.40 point (kept by the margin), on the 2026-07-17 fit before blending by 1.41 points but scored 19.0 % against raw's 24.6 % on nested gauges (kept by the nested arm). The owner chose to ship the rule with the two flips. On the shipped fit, as on July's, `fu35` is the one variant kept by the nested arm. The per-fit override it replaced (`adjust_override.txt`) is retired, and a fit holding one is refused.

**Disclosed.** Both fits' headwater and nested MAEs, adjusted and raw, were public before the rule was written, so it was not written blind to them; the margin is #83's, set for another purpose.

### Pooled zones

Zones with fewer than 8 calibration gauges whose largest zone share is theirs are pooled: on the shipped fit zones 02, 04, 05, 06, 09, 11, 12, 16 and 17. A pooled zone gets no adjustment (variant `none`), fixed by #43's test on gauges no fit uses (`scripts/wb_pooled_test.R` → `data/checks/wb_pooled_test_20261019.txt`, a rule pre-registered and amended before any score):
- The test gauges are natural, with 1–9 complete years, and never in a fit: 112 after the screens, each predicted from fits leaving out the calibration gauges in its sub-sub-drainage.
- On the 41 whose dominant zone is pooled, `none` scores 45.8 % against `other` (one fitted level for all pooled zones, #11's pre-set specification) 76.7 %; the paired bootstrap 95 % interval of the difference is +10.83 to +54.35 points. `none` is fixed, outside the calibration set, so the headline carries no selection caveat.
- On all 112 test gauges: `none` 42.4 %, raw 41.6 %, `other` 53.2 %. On short records the adjustment is no better than raw, the same message as the gate.

On the calibration gauges, forcing every fold to `other` gives 41.5 % headwater against `none`'s 30.5 % (`data/checks/wb_validation_20261019.txt`, transparency).

### Monthly shares

**Snow predictors** (#16). Before them the 12 share regressions saw only the same month's P, T and AET plus elevation and location, so nothing told them when a snowpack melts. Under blocked CV the balance flattened the freshet: at the gauges whose flow peaks in May or June it was below the gauge in the peak month at about 70 % of them (#65).

**Rule, fixed before any snow score** (`scripts/wb_validate.R`, committed in 598d013 and made exact in 837ac0b): keep `snowmelt_doy_50` and `swe_max` as static predictors if the blocked-CV median per-gauge share NSE rises by at least 0.01. Per gauge, NSE is the 12 held-out shares against the observed ones, at gauges with observed runoff of at least 10 mm, over the gauges both specifications score. It does not depend on the annual balance, so every AET variant of a fit gives the same outcome. A specification with the melt date alone is reported and decides nothing. The 3,000 mm cap on `swe_max` was decided after probing the predictors (no outcomes) and before the rule ran.

**Result: kept** on the fit before blending (`data/checks/wb_share_snow_20260717.txt`, 315 gauges; not rerun since; the shipped fit's validation keeps the snow predictors again, 0.8558 → 0.8735) and on 2025-10-14 (median share NSE 0.866 → 0.880; `wb_share_snow.txt`, the #16 archive README). The held-out shares are identical on July's fit (#291) and the median gain is the same on the shipped one, so the share rows below hold; the monthly-flow and peak-month rows, and the monthly errors in the bullets under them, scale the shares by the annual balance and are the fit before blending's:

| regression shares, base → snow | fit before blending |
|---|---|
| median share NSE | 0.856 → 0.874 (+0.018) |
| melt date alone (not deciding) | 0.859 |
| median monthly-flow NSE | 0.708 → 0.727 |
| zones 27–29 share NSE | 0.673 → 0.717 (41 gauges) |
| zone 27 alone | 0.622 → 0.511 (12) |
| May–June peak gauges: below the gauge in the peak month | 70.1 % → 66.4 % (241) |
| their median peak-month error | −14.8 % → −12.7 % |
| WSC area 10 (Liard) January error | −76 % → −16 % (19) |
| held-out gauge-months with zero predicted flow | 123 → 70 of 3,780 |

- **Where it helps:** the January–April bias shrinks (median monthly error +8 to +16 % → 0 to +11 %), the Liard's winter is much less starved, and gauges peaking outside May–June gain more share NSE than those peaking in it (+0.05 against +0.01; zone 29 gains more still). Most of the gain needs both predictors: the melt date alone adds +0.003.
- **Where it does not:** the freshet stays flattened at most May–June gauges, and zone 27 gets worse on both fits. A linear share model with province-wide coefficients cannot give each zone its own snow response.
- **The annual balance did not move.** The snow layers are filled onto the analysis mask after it is fixed. Every non-snow upstream mean agrees with the run before #16 to a relative 6.6e-14 (`data/checks/wb_upstream_identity.txt`, #16's two runs), and every AET variant's held-out annual to 5e-15 (#16); the residual was summation order, not snow (#76). On the fit before blending `cfu`'s held-out annual, raw P − AET and gate equal those of the fit set aside before #16 to 8.4e-15 (`data/checks/wb_share_snow_20260717.txt`).

**Donor shares** (#102). #70 had measured, without deciding anything, that a donor mean of the training gauges' shares beats the #16 regression at the monthly scale (0.939 against 0.874). That number was known, so the guard against a lucky pick was to fix every setting of the candidates in advance, not to widen the margin.

**Rule, fixed in `scripts/wb_validate.R`'s header (a8ca570) before any candidate was coded or scored:** on the static share predictors #16 ships (`elev, e_km, n_km, snowmelt_doy_50, swe_max`), three candidates:
- `regression`, the incumbent;
- `donor`, the inverse-distance mean of the observed monthly shares of the k = 5 nearest training gauges, each predictor scaled by its SD, using #70's weighting (`wet_donor_mean()`, shared with the daily shape);
- `blend`, the equal-weight mean of the two.

A candidate ships if its median per-gauge share NSE beats the regression's by at least 0.01 in two pools: the shipped fit's blocked CV, and a leak-free pool in which each held-out gauge's upstream and downstream training gauges are removed and every method is refitted. If both candidates pass, the higher blocked-CV median ships. There is no "kept on both fits" clause, because #81 retired the 2025-10-14 fit. Two choices were made at the plan gate (airvine, 2026-10-19): the months only (#70's within-month shape stays the daily method, refitted on the new months), and a symmetric leak test.

**Result: donor ships** (`data/checks/wb_share_donor_20261019.txt`, 315 gauges; every AET variant gives the same outcome).

| median per-gauge NSE | regression | donor | blend |
|---|---|---|---|
| share, blocked CV (the rule) | 0.8735 | **0.9389** | 0.9187 |
| share, leak-free (the rule) | 0.8735 | **0.9353** | 0.9209 |
| monthly flow, blocked CV | 0.744 | 0.821 | 0.816 |
| share, short-record test gauges (112, not deciding) | 0.778 | 0.842 | 0.824 |

The donor scores 0.9389 here against #70's free curve at 0.9388. The two differ in what they average: here the gauges' monthly-volume shares, with an exact-match branch; there, day-of-year shares summed to months.

- **Where it helps most:**
  - Gauges that peak outside May–June: share NSE 0.725 to 0.892, monthly NSE 0.501 to 0.767.
  - The Liard (WSC area 10, 19 gauges): 0.785 to 0.911. Its winter months, which the regression left −74 % and −80 % low in February and March, now run within 4 %.
  - Zones 27–29, three of the five zones where the regression scored under 0.75 (with 10 and 11). Zone 27 goes from 0.514 to 0.942.
  - The freshet: at the 241 May–June peak gauges, 57.3 % are below the gauge in the peak month (66.4 % under the regression), the median peak-month error is −6.2 % (from −14.0 %), and 85.9 % have the same peak month (from 75.9 %).
- **Where it does not:** the regression scores higher in four of the 29 zones: 17 (4 gauges, 0.887 to 0.824), 06 (3 gauges, 0.937 to 0.879), 16 (6 gauges, 0.933 to 0.917) and 26 (13 gauges, 0.884 to 0.882). Zones 01 and 02 gain under 0.005. Lake outlets gain (0.760 to 0.867) but stay the weakest of the report's non-zone groups (zones 10 and 17 score lower).
- **Leak.** Removing related gauges costs donor 0.0036 (0.9389 to 0.9353); the regression reads 0.8735 in both pools, to four decimals.
- **What a donor publishes.** At a calibration gauge, the donor's nearest match is the gauge itself at distance 0, so the published months there are the gauge's own observed shares times the modelled annual (a gauge keeps its own shares when its upstream means differ from it only in their last bits, #158). The one exception is 08NM240 and 08NM241, two gauges on one fundamental watershed with identical predictors: their watershed publishes the mean of the two gauges' shares (April 0.096 and 0.053, #102's review). Watersheds near a gauge in predictor space get almost the same shape. The annual is unchanged everywhere, and `pick` does not move.
- **Held-out months are stored (#68).** `cv_aet-<AET>.rds` holds `cv_share` (what ships, the donor's) and `cv_shares` (the regression on all three snow specifications), with `obs_share`, `zone` and `lake`, so a breakdown reads stored months and refits nothing.

### Daily shape within the month

A monthly product gives a window that starts or ends inside a month that month's mean on every day, which the monthly-flow article measured at up to 27 % off the gauge in the chinook salmon fry-migration window (Jul 15 – Sep 7, late July running below July's mean). #70 gives the balance a shape within the month, on a 365-day common year (29 February folded into 28, `wet_flow_window()`'s `doy` convention): `q[d] = Q[m(d)] · n[m(d)] · w[d]`, with `Q` the published monthly means, `n` the common-year day count and the weights `w` of each month summing to 1, so every calendar month's mean stays the published value (decided at the plan gate: the monthly product is kept, and the shape adds only where the water falls within the month). Observed `w` at a gauge is its day-of-year mean flow (`wet_station_doy()`, the same complete years as `wet_station_monthly()`) divided by its month's total.

**Rule, fixed in the header of `scripts/wb_shape_daily.R` (commit 44ce054) before any candidate was coded:** in the shipped fit's blocked CV folds, per gauge, the NSE of the 365 daily flows laid on the gauge's *observed* monthly means (each series scaled by its mean) against the record; the candidate with the highest median ships if it exceeds flat's by at least 0.01. Observed months, because the held-out months carry the same between-month error into every candidate and would swamp the within-month term. Candidates: `flat` (the incumbent, 1/n), `spline` (a periodic cubic through the monthly means at mid-month, floored, normalised within each month), `donor` (the inverse-distance mean of the weights of the k = 5 nearest training gauges in the space of the five static share predictors, scaled by their SD) and `basis` (the first 6 principal components of the training gauges' ratio to flat, their scores regressed on the static predictors and the 12 monthly shares; the issue's parametric candidate, generalised, since one freshet family cannot cover coastal gauges with no freshet). Fixed sensitivity settings are reported and cannot ship.

**Result: donor ships** (`data/checks/wb_shape_daily_20261019.txt`, 315 gauges, 94 folds, on the donor monthly shares). Median NSE on observed months: flat 0.899, spline 0.977, donor 0.982, basis 0.980; donor's gain over flat is +0.083. On the held-out months (what the product gives): flat 0.833, spline 0.896, donor 0.909, basis 0.907. On the weights alone, where flat scores 0: donor 0.795, spline 0.752, basis 0.741. `fit_20261019/shape_daily.rds` holds the donor fit on all 315 gauges, stamped with the fit's `code_md5` and the shape code's own md5; the script hashes nothing in `scripts/wb_score_md5.R`'s list, so it stales no fit.

- **Leak.** Removing a held-out gauge's upstream and downstream training gauges from its donor pool moves donor from 0.9824 to 0.9818; basis does not move. The gain is not nested gauges copying their river.
- **Where donor does not lead (the report's "Leader by group" lines):** donor has the highest median in 17 of the 29 zones, spline in 9 (zones 01, 04, 09, 11, 13, 14, 15, 17 and 26; zone 09 by 0.0001 and zone 17 by 0.0027) and basis in 3 (zones 16, 19 and 27, by 0.0010, 0.0021 and 0.0051). Zone 11 (2 gauges) is the one place donor is below flat, by 0.088; everywhere else it gains. Spline also leads at lake outlets (by 0.0154, 19 gauges) and at gauges peaking outside May–June (by 0.0057, 74 gauges). Donor's largest gains over flat by zone: 29 +0.212, 28 +0.162, 06 +0.156, 27 +0.127, 02 +0.121.
- **Sensitivities:** donor k = 8 scores 0.9829 and k = 3 0.9812; basis with 4 or 8 components 0.9789 and 0.9799; basis on the static predictors plus annual P and T 0.9736. A different k is a new rule in a new issue; the gain over k = 5 is 0.0005.
- **Chinook salmon life history timing windows** (Buck Creek 08EE013, Bulkley at Quick 08EE004, from the record's own months with the held-out donor weights): fry migration at Buck Creek from 26.8 % over the gauge to 16.8 %, at Quick from 5.6 % to −2.9 %; spawning 3.0 % → 5.5 % and −0.5 % → −2.3 %; migration unchanged at 0. With the held-out balance's own months the errors are the balance's, not the shape's: Buck Creek is +213 to +248 % in the low-flow windows and −28 % in migration, and Quick −9 to −18 %.
- **The free day-of-year curve, measured and set aside.** #70 proposed a day-of-year hydrograph carrying the whole shape. The donor mean of the training gauges' doy shares with no month constraint scores a median 0.909 against the record's 365 shares, equal to the within-month donor on the held-out months (0.9091), so the months-only choice loses nothing at the daily scale.
- Published in `segment_daily` for both sources (#99): the balance's published months laid on this shape, beside routed PCIC's days; layout and checks in `research/discharge_publish.md`.

### Skill of the shipped fit

Annual runoff; percentages are mean absolute error (`data/checks/wb_validation_20261019.txt`). The share column is the median per-gauge NSE of the 12 monthly shares.

| Model | All 315 | Headwater (238) | Nested (77) | Within ±20 % | Share NSE |
|---|---|---|---|---|---|
| Raw P − AET, no fitting | 28.4 % | 30.7 % | 21.5 % | 45.4 % | — |
| **Adjusted, blocked CV (headline)** | **27.4 %** | **30.5 %** | 17.8 % | 53.0 % | 0.94 |
| Adjusted, leave-one-out | 25.4 % | 28.4 % | 16.0 % | 55.9 % | 0.95 |
| Adjusted, in-sample | 21.7 % | 24.0 % | 14.6 % | 60.0 % | 1.00 |
| (transparency) every fold forced to `other` for pooled zones | 35.6 % | 41.5 % | 17.5 % | 55.9 % | 0.94 |

The leave-one-out and in-sample share columns are optimistic: a gauge's donor shares draw on its nearest other gauges (leave-one-out) or on its own (in-sample). The median monthly-flow NSE is 0.82 under blocked CV.

**What the numbers say:**
- **The adjustment helps only a little out of sample, and mostly on the main stems.** On headwater gauges it beats raw by a little (30.52 % against 30.65 %, "The gate"): with their own zone in the fold (n = 151) 28.5 % raw → 27.9 % adjusted, pooled in the fold (n = 87) 34.3 % → 35.1 %. On nested gauges it is 17.8 % against 21.5 %. Most of the in-sample gain (21.7 %) does not transfer to ungauged basins.
- **Chapman's published figures:** MAE 16.1 %, 77.8 % within ±20 %, monthly NSE 0.92. They come from 45 gauges in two plains zones, and are likely in-sample or near it. Our in-sample 21.7 %, over 20 fitted zone levels, is the comparable number.
- **Large rivers are good.** Basins over 10,000 km² score 14.8 % (raw 21.5 %). At the major-river mouths (`data/checks/wb_output_20261019.txt`) the ratio of modelled to observed flow is 0.82–1.12: Peace 0.94, Stikine 1.00, Nass 0.83, Skeena 0.82, Thompson 1.12, Fraser at Hope 1.01 (PCIC VIC-GL through `wet`: 0.93), Columbia at Birchbank 1.04, although only 86 % of its basin is in BC.
- **The error is concentrated.** Basins under 100 km² score 40.4 % (raw 37.2 %), a bias that comes in with the zone adjustment ("The dry interior", below). The semi-arid interior plateaus (zones 15, 17, 23, 24; 40 gauges) score 43.4 % (from the fit's stored held-out scores, `cv_aet-cfu.rds`), zone 24 alone 93.6 %, where raw P − AET runs +62.6 %, +47.5 %, +21.5 % and +93.1 % by mean error.
- **Zone steps, removed.** Until #266 each zone's coefficients applied up to a hard boundary, so the annual map stepped where hydrologic zones meet (a median 148 mm change in the adjustment between neighbouring cells across a zone line). The shipped fit blends them across a 20 km band (item 9 above), the candidate #199 scored under its registered rule; the refit that took it, on July's release, was accepted by `scripts/wb_refit_accept.R` ("Accepting the next refit", below): headwater MAE 30.57 % against 30.72 %, nested 17.80 % against 17.62 %, and that median change 6.27 mm against 147.65 mm over 21,739 pairs (`data/checks/wb_refit_accept_20260717.txt`; the earlier fit's nested 17.62 % from `data/checks/wb_zone_candidates_20260717.txt`). On the map ([wb_runoff_annual.png](wb_runoff_annual.png)), in the three 1-degree blocks where it fell most, the mean absolute difference in runoff between horizontally neighbouring cells across a zone line went from 738, 685 and 435 mm to 48, 77 and 29 mm (from the two fits' `runoff_annual.tif`, measured by a script kept with #266's run logs, not a tracked report).
- **No output.** 22,041 watersheds (0.7 %), on small coastal islands that the 30″ inputs do not cover (`data/checks/wb_output_20261019.txt`).

### Accepting the next refit

**Verified:** 2027-01-01 (applied to HYDAT 2026-10-19, #393) · **Produced by:** `scripts/wb_fit_accept.R <shipped> <new>`; rule written before any release after 2026-07-17 was scored (#83, from #43 and #81).

#43's acceptance rule compared the two fits with the pooled variant chosen inside each fold, and named the 2026-07-17 fit, which passed it: headwater blocked-CV MAE on the 209 headwater gauges common to both fits, 30.90 against 31.18 (`data/checks/wb_fit_accept_20260717.txt`, which stays its record). #43's own pooled-zone test then fixed `fit_20260717` to `none`, so its stored scores no longer have that form, and #81 lets each release re-decide its AET. The rule for every later release, pre-registered here:

- **Each fit as it ships.** For the fit's shipped AET, under its own decision files, the held-out error of what it ships: the blocked-CV adjusted prediction (`cv_v` in `cv_aet-<AET>.rds`), or raw P − AET (`raw_v`) when its gate dropped the adjustment. This is the same choice `scripts/pcic_routed_lib.R` makes. The decision files are `pooled_variant.txt` and `aet_decision.txt`. Nothing is rescored for the comparison.
- **The new fit's chain is complete first.** AET decided, pooled-zone test run, `wb_validate.R` rerun, so its `fits.rds`, scores and winner are current under its decision files. The script refuses either fit whose scores, `fits.rds` or winner are stale, or whose scores do not use its pooled-zone test's outcome (`pooled_test.txt`: the fixed variant, or the nested choice when the test was uninformative). That file names no release, so it must agree with the tracked report the test wrote for that release (`data/checks/wb_pooled_test_<release>.txt`).
- **Unchanged from #43.** Mean |err_pct| on the headwater calibration gauges common to both fits (observed ≥ 10 mm), each fit against its own release's observed runoff. The new fit ships unless it is more than 1.0 point worse. A new fit that passes with its headwater gate failing goes to the user.
- **An AET switch is reported, not refused.** It can only come from a user-recorded `aet_decision.txt`, and comparing shipped fits makes the two AETs comparable. Two steps can still stop on it, and the user handles each case as it comes up (#85):
  - `wb_fit_accept.R` refuses a fit whose pooled-zone test ran under another AET than it ships, and accepts one whose test ran under the new AET. The test's report records the AET it ran under, and the test does not rerun on its own.
    - To rerun it, remove only `pooled_test.txt` and run `wb_pooled_test.R`, then `wb_validate.R <AET>`. Removing `pooled_variant.txt` as well would stale `fits.rds`.
    - If `pooled_variant.txt` comes back changed, rescore every variant and compare again first. The file is untracked; the sign is a changed OUTCOME line in the tracked report's git diff, or `wb_validate.R` saying the winner was chosen under other code.
  - `discharge_publish.R` refuses any AET but cfu until the manifest's `wet_balance` description, the README and `research/discharge_publish.md` are rewritten for the AET chosen.

The old side is always `wb_shipped_release` and the new side a later release.

**HYDAT 2026-10-19 ships** (#393; `data/checks/wb_fit_accept_20261019.txt`): 30.52 % on both fits over the same 238 headwater gauges, +0.00 points, the gate passing on both. July's fit was first made again under the new province run and today's code, so that both sides carry the gauges' own area. Two things follow:
- **The release moved no score.** The two releases' daily flows in 1981–2010 are the same at every gauge the balance uses: 97,992 station-months at the 336 calibration gauges and 7,427 at the 119 test gauges, 0 days different. The new release adds later months and two test gauges.
- **What moved the published fit is the gauges' own area** ("Stations", above): headwater 30.57 % to 30.52 %, all gauges 27.45 % to 27.41 %, nested 17.80 % both.

Against the tables built from July's fit (`scripts/wb_release_changes.R` → `data/checks/wb_release_changes_20261019.txt`): of 3,223,412 watersheds none is lost or gained, the annual depth changes by a median 0.01 mm, by more than 1 % at 14,808 (0.46 %) and by more than 10 % at 1,390 (0.04 %), 17.7 mm at most; no printed ratio at the seven major rivers moves; and the default source changes at 27 of 4,532,843 segments, 21 to the balance and 6 to routed PCIC.

**A refit on the release already shipped** (#263, #266; verified 2026-12-04). `scripts/wb_fit_accept.R` takes only a later release, so a refit that changes the method on the same release is accepted by `scripts/wb_refit_accept.R`, under the rule registered alone in `scripts/wb_refit_accept_rule.R` (0d696b28) before the province run it judged, with no threshold of its own (the owner's choice at #266's plan gate):
- **R1, the fit as built is the candidate that was judged.** The new run's zone shares within 1e-9 of the candidates' cached 20 km shares in every group they sampled, every other value of the run identical to the old run's, each polygon's share sums within 1e-9 of the old run's; then, under `cfu` and `none`, the refit's held-out headwater, nested and small-gauge MAE, the small gauges' median error, the step statistic and the gate arm print as the candidates' report printed its 20 km line. The candidate's verdict then stands for the fit.
- **R2, the decisions are made again by their own rules.** The AET comparison must pick `cfu` and the pooled-zone test must fix `none`; otherwise nothing ships and the decision goes to the owner.
- **R3, reported.** The later-release rule above, each fit as it ships, on the headwater gauges of both.

On the blended refit (`data/checks/wb_refit_accept_20260717.txt`, verdict ships): largest share difference 0, largest share-sum difference 3.64e-12, every other value identical; headwater 30.57 %, nested 17.80 %, small 40.42 %, small median +16.5 %, step 6.27 mm and gate arm headwater, each equal to the candidates' line; `cfu` and `none` chosen again; R3 30.72 % to 30.57 % on 238 headwater gauges. `--changes` records what moved (`data/checks/wb_refit_changes_20260717.txt`): annual runoff at 80.4 % of watersheds with a value (median absolute change 13.44 mm), and the month-0 pick at 10,656 of 4,532,843 segments, 8,622 of them to routed PCIC.

### Routed PCIC against the balance, and the segment pick

**Routed PCIC is closer than the balance at the calibration gauges it covers** (#58; `scripts/pcic_routed_compare.R` → `data/checks/pcic_routed_compare_20261019.txt`).
- Table scored: `pcic.discharge_monthly`, run PNWNAmet historical 1981–2010 (#103), built at NewGraphEnvironment/fwapg 5d50cc1 (fwapg#25, with fwapg#24's Nechako Reservoir placement; adopted in #163). Fingerprint: 40,524,444 rows, 3,377,037 segments, sum 179854603.510890. Each gauge's annual mean is the mean of the 12 monthly means on its snapped segment, in mm over the area above the gauge. The earlier tables scored (the 1951–2012 run, fwapg 7c30f58's build) are in the #58, #103 and #163 archive READMEs.
- Coverage: 290 of 315 gauges. The 25 without it are mostly the Liard (10A–10C, 19), plus 08M (2), 08N (3) and 09A (1); the balance scores 25.6 % there. Groups with no routed segment at all (47, `segment_output_20261019.txt`, by watershed group): 35 in the Liard (FWA 200-692231); the Hay's HAYR, KCHL and SHEK (200-893458); the Yukon headwaters' ATLL, GLAR, JENR, SWIR, TESR, TUTR and UJER (800); KUSR (960); and the Alsek's TATR (990). The Skagit (SKGT) has 1 routed segment of 6,935.
- At the 290: mean absolute error 22.3 % against the balance's 27.6 %; median 13.0 % and 17.8 %; within ±20 % 64 % and 54 %; bias +3.5 % and +8.8 %. Routed is closer at 61 %. Headwater (218) 26.3 against 30.9; nested (72) 10.4 against 17.4; 1,000–10,000 km² 10.1 against 21.6; over 10,000 km² (19) 7.0 against 12.9. By basin, routed's mean is better in the Peace (19.0 against 20.7), the Fraser (24.7 against 27.4), the Columbia (24.6 against 33.1) and on the coast (19.2 against 25.1). Its median is better, and it is closer at more than half the gauges, in all four.
- **The gain over July's comparison (23.1 %) is the gauges' snaps, not a better model.** The routed table is the same one. 08KH006, 08KG003 and 08MH141 moved off side channels onto their river (#361) and 08KD006 moved to the segment starting at its tied vertex (#393); over the 19 largest gauges 08KH006, the Quesnel, is the whole change, 11.8 % to 7.0 %. The gauge's area cannot move this score, since observed and routed depths are over the same area.
- The period barely moves the annual scores (#103): on the 1951–2012 run routed's bias was about a point lower overall. By month it moves more. At the 279 gauges left without the far-low ones, routed's median monthly error in March–April went from −19.5 % to −11.5 %, and in July–August from +18.7 % to +15.8 % (measured on fwapg 7c30f58's builds; the per-month table is in the #103 archive's `findings.md`, made by its `period_probe.R`). So the period was about 40 % of routed's spring shortfall and about 15 % of its summer excess. The rest is the seasonal shape the segment-discharge article attributes to PCIC's model (#67).
- 4 gauges carry under 20 % of observed flow on their segment: Ansedagan 08DB013 (fwapg#8) and three small creeks. Without them (286 left), routed scores 21.4 % and the balance 27.1 %. Attribution, by fwapg's older annual table (no routing, no placement): at 08NE039 Big Sheep Creek it is far low too (97 against 491 mm), so the shortfall is PCIC's runoff; at the three with no annual value (08DB013, 08DB014, 08EE028), unresolved. Three more were on this list until their snaps moved off side channels (08KH006, 08KG003, 08MH141), so their shortfall was the snap (ours, fixed). The four Nechako reservoir-lake gauges (08JA014/015/016/028), far low on fwapg 7c30f58's build, read −9 % to −29 % since fwapg#24's rebuild, so their shortfall was placement (theirs, fixed).
- **PCIC's gridded run through fwapg** (`fwa_stream_networks_discharge`, gridded VIC-GL runoff and baseflow accumulated on the FWA without routing, centroid-sampled over fwapg's stored upstream area; no report of its own). At the 178 gauges both PCIC products score: annual 25.2 %, routed 25.5 %, balance 30.1 %, a tie between the two PCIC products, as without 08NE039, the one far-low gauge among them (24.9 %, 25.2 % and 30.2 %). What routed adds over the older table is coverage: 112 gauges the older table never scored (coast, order 8+ rivers), where routed scores 17.2 % and the balance 23.5 %. At Fraser at Hope the gridded run through `wet`'s own accumulation gives 2,477 m³/s, 0.93 of observed (`data/basin/100_report.txt`, `data/checks/wb_output_20261019.txt`).
- **Near Prince George** (five calibration gauges: those within 30 km of SALR, and its outlet gauge 08KC001, as `data-raw/segment_vignette_data.R` chose them until #71; per-gauge lines of the same report): routed is closer at four of the five: Stuart 08JE001 −2.5 % (the balance +4.1 %), Tsilcoh 08JE004 −0.4 % (+16.6 %), 08KC001 −12.0 % (+27.2 %) and Muskeg 08KC003 +23.9 % (+26.1 %); the balance is closer only at Nation 07ED001 (−14.4 %, the balance +6.1 %). No gauge measures the SALR median itself: 08KC001's basin is 4,227 km², of which SALR is 1,794 (#28).
- Not like for like: PCIC does not publish its calibration gauges, so its errors may be partly in sample, while the balance's are held out. Both cover 1981–2010. Observed flow is each gauge's complete years within 1981–2010, at least 10 of them.

**Per-segment flow carries both estimates, with routed PCIC the default where it is not far low** (#57; `scripts/segment_output.R` → `data/checks/segment_output_20261019.txt`).
- Table: per basin, `linear_feature_id, month, runoff_mm, q_m3s, coverage, area_source, source, period, pick`. Both sources are stored where both have a value. The balance reaches a segment through `fwa_streams_watersheds_lut`, so every segment of a fundamental watershed carries that watershed's value, but for `q_m3s` on the 53,833 segments measured further down their river, which is taken over the segment's own area after the pick is made, with the watershed's depth of runoff kept (#374; how far that depth is from the segment's own, #388: `research/discharge_publish.md`); routed varies per segment.
- The pick (`wet_source_pick()`):
  - routed, unless its mean annual flow is under 0.2 × the balance's at the watershed's outlet (`routed_far_low`, #58's far-low cut, here against the balance rather than observed flow); then the balance;
  - only a segment on its watershed's own line can fall to the balance (`routed_own_line_sql`: `blue_line_key = watershed_key` and the watershed's own code);
  - whichever has a value where only one does;
  - one pick per segment, for all 13 months.
- Why only on its own line. The balance reaches a segment through the lut, and off the watershed's own line that is another line's flow. Of the 4,538,224 segments with a lut row, 96,431 are off their own line (counted at #57):
  - 58,705 side channels (secondary-flow edge types). 301 of 455 sampled type-1100 segments, and 203 of 390 type-1350, share a watershed with main flow on another blue line (LFRA, MFRA, UFRA, THOM, BULK).
  - 8,126 sitting in another code's watershed, mostly network connectors (7,218 of type 1410, almost none in a lake). Example: the Deadman River's connection in Kamloops Lake is in the Thompson's watershed.
  - 29,600 waterbody connections off the main line (mostly 1450, inside lakes and double-line rivers).
  Routed there was called the line's own water here until #420; it is made with the other line's polygon area, and what it is was measured (below). Its `runoff_mm` is NA there, because the lut watershed's accumulated area is another line's. Review caught this in two steps: a first version flipped side channels, and a second exempted them by edge type and missed the connections. The report counts the full set: 72,242 segments off their own line have both sources, and none flips.
- **What a segment off its own line carries, and what its flow is** (#420, 2027-01-02; `scripts/side_channel_flow.R` → `data/checks/side_channel_flow.txt`, which has every table). No published flow on them is known to be theirs, and nothing held here settles what a side channel's is. What to publish on side channels is #433, and on connectors #434.
  - *Routed PCIC on a side channel* is made from a share of the local runoff by the polygon's area (fwapg), and here the polygon is the river's. Of the 44,315 with a routed value on both channels, 36,265 are below the nearest river segment's, 5,370 within 1 % of it, 2,519 above it, and 161 are zero on both. Of the 31,697 whose entering streams have a known routed flow, 28,013 are above what enters, 722 within 1 % of it, 854 below it, and 2,108 are zero on both. Neither comparison says whether a value is right.
  - *Connectors read far more than they carry.* A connector takes a stream across another's polygon. Of the 6,514 with a flow above zero entering from streams anywhere above and a default, the default is at least twice that flow at 5,284 and at least ten times at 3,515. That flow is the published part of a connector's water: it leaves out the land the tree gives to the segments passed through, over 5 % of the area above at 3,956 of 6,566 connectors and over half at 1,777. With that land at the streams' own depth of runoff, the default is still at least twice the flow at 5,150 and ten times at 3,008.
  - *The default is the balance, the other line's whole flow,* at 24,184 of the 96,431: 15,723 side channels, 2,671 connectors, 5,784 waterbody connections and 6 others.
  - *A share by width* can be measured for 21,432 of the 61,606 side channels (34.8 %), since a width needs a river polygon. Half of those shares are between 21 % and 43 % with flow going as width, and between 6 % and 37 % as width squared.
  - *The estimates disagree.* Where a side channel has two or more, the largest is ten times the smallest or more at 26,980 of the 36,280 where none is zero. A width counts as one estimate, and both its shares are in the spread.
  - *One gauge measures a side channel:* 08GE001, the Klinaklini's West Channel, beside 08GE002 on the main one. It took 4.7 % of the two together over 1977 to 1984 (6.9 % in August, 1.3 % in March), falling from 10.6 % of August's flow in 1977 to 1.0 % in 1983. Routed PCIC there is 1.2 % of the river's, the water entering 1.4 %, and the width shares 25 % and 10 %. No estimate is near it, and its share moved tenfold in six years, which no fixed rule follows.
  - Not measured: the water from the land between the channels, until fwapg settles which channel it drains to (NewGraphEnvironment/fwapg#53).
  - Widths are bank to bank at 5 points a segment, and give a median of 0.9994 of the atlas database's mapped width on 185,157 main-flow segments. That table itself cannot give a share: its mapped widths are main flow only, and its modelled ones come from the river's upstream area.
- At the gauges, decided against the held-out balance: 3 of the 290 routed covers fall to the balance, and it is closer at 2. Mean absolute error is 22.2 % for the pick, 22.3 % for routed and 27.6 % for the balance; at all 315 gauges, 22.5 % for the pick and 27.4 % for the balance.
- Province: 4,907,441 FWA segments.
  - 369,217 have no lut row (mostly edge types 1400/1450, also 50,280 side channels of type 1100, counted at #57), so neither source has a value. Basin 999's 60 watersheds hold no segment.
  - 3,374,133 have both sources, 2,904 routed only and 1,155,806 balance only (mostly basin 200's Liard, the Yukon headwaters in 800 and the Alsek in 990).
  - Routed is picked on 3,219,910 (71.0 % of segments with a value), the balance on 1,312,933. 157,127 of those have routed flow under the cut, 4.7 % of segments with both (Fraser 49,534).
- Where it flips (shares of segments with both sources):
  - **Nechako Reservoir groups, 0.4 % of all flips** (LEUT 1.5 %, UEUT 1.6 %, UNRS 0.5 %, LNRS 0.3 %). Before fwapg#24's rebuild PCIC's tree routed the reservoir out through the Cheslatta and the FWA's reservoir segments carried almost none of its runoff (placement in fwapg#6's crosswalk, theirs; fixed); the #163 archive README holds the counts.
  - **GUIC (Guichon Creek), 71.4 %,** the one group where more than half flip. PCIC's runoff (theirs): its outlets are placed and carry PCIC's own flow, and fwapg's older unrouted table is as low at 08LG056 (19 mm against 55 observed).
  - **Elsewhere, on own lines, by edge type:** 4.9 % of single-line main flow (1000), 4.7 % of construction main flow (1200), 0.6 % of double-line river main flow (1250), 11.4 % of network connectors (1410), 9.5 % of 1400 and 5.1 % of waterbody connections (1450).
  - **By stream order:** 5.2 % at order 1, falling to 0.9 % at order 7.
- Definitions that differ between the sources:
  - Routed annual is the unweighted mean of 12 monthly means (#58), so its 12 monthly depths sum to 0.97–1.02 of its annual (median 1.003, measured on fwapg 7c30f58's build at #103 and not re-read). The balance's sum exactly.
  - Routed `runoff_mm` is over wet's accumulated area of the segment's watershed, and its `coverage` is NA.
  - `bc_fraction` is not carried.
- Both sources' rows are 1981–2010: routed is read from fwapg#25's 1981–2010 run, built from hydromosaic's daily series.
- Projections: hydromosaic serves CMIP6 streamflow under SSP2-4.5 and SSP5-8.5, daily 1950–2100, on the same `subid`s as the historical run (fwapg#25). Of the 18 runs, 16 go through fwapg's crosswalk as it stands and TaiESM1's two have no coast series (#241). None is built: what each run lacks and what the scenarios build on are in `research/pcic_scenarios.md` and `research/pcic_channel_scale.md`.
- What the segment-discharge article says: `pick`'s rule (routed PCIC where it has a value, except where it is under a fifth of the balance on a segment's own line; a segment off its own line keeps routed; whichever has a value where only one does, so the balance in the Liard), and no advice beyond it.

### The dry interior

**Verified:** 2026-12-15 (#45's and #53's reports rerun on the refit from cache, every registered verdict unchanged, #291); 2026-10-07 (#45, #50, #53: each report reproduced byte-identical from cache when made; #45's rerun by #209, every value unchanged, 2026-11-29) · **Produced by:** `scripts/wb_term_diagnose.R` → `data/checks/wb_term_diagnose_20260717.txt`, `scripts/wb_plateau_p.R` → `data/checks/wb_plateau_p.txt`, `scripts/wb_gauge_diversion.R` → `data/checks/wb_gauge_diversion_20260717.txt`, each under a rule pre-registered and amended before any value it judges was computed (deviations in each issue's archive `findings.md`).

**The question.** In the semi-arid interior (zones 15 Fraser Plateau, 17 Northern Thompson Plateau, 23 Okanagan Highland, 24 Southern Thompson Plateau) our runoff is a small remainder of P − AET, and the balance overshoots: 43.4 % held out over the 40 gauges, zone 24 alone 93.6 %. The checks below ran on July's fit, which scored 43.5 % and 93.7 % (42.8 % and 92.8 % on the fit before blending), and are not rerun on this one. The overshoot could come from climr's P, the `cfu` AET or the gauges. Three checks, one term each.

**Verdict, after all three: no term is named, and no lever is chosen.**
- The ET side is least likely: three AET products and PCIC leave the overshoot.
- P is modestly high at the plateau gauges, but not by enough, and part of the gap to PNWNAmet is PNWNAmet's.
- Licensed diversions above the gauges are ruled out: 0–2 mm/yr against overshoots of 26–289 mm in zone 24.
- **What remains** for zone 24: P between the ridge-top gauges (the dry gauges sit at 1,360–1,970 m) and the basins they drain, which no observation tests, and how the model partitions P in small, steep, low-runoff basins. Zone 24's error is concentrated in a few basins with very low observed runoff (Greata 50 mm, Camp 128 mm), where any absolute error is a large percentage. Unlicensed use and groundwater lost before the gauge remain unseen.
- A precipitation correction would be built only if climr were shown high there, and would be scored under the rule fixed in #45's findings, against the shipped fit under the same blocked CV. Its numbers were set on 2026-10-07 on the fit then shipped (run `962a9cc2c4`; the fit before blending, run `768876badf`, has the same values): (a) dry-zone MAE at least 10 points below 42.8 %; (b) all-station MAE no higher than 27.5 %; (c) headwater MAE at most 0.5 point above 30.7 %, nested MAE at most 1.0 point above 17.6 % and nested within ±20 % at most 3 points lower; (d) no major-river mouth ratio moving away from 1 by more than 0.03; (e) a fully nested selection beating the baseline's dry-zone MAE. The correction must come from precipitation observations or another P product, never fitted to the gauges it is scored on.

**Which term is off, against PCIC** (#45). The test compares both terms with PCIC VIC-GL's own split, used as a reference and not as an input, corroborated by inputs that do not depend on climr: TerraClimate P, MOD16 ET, the implied Fu ω under Hargreaves and under PCIC's PET, and ECCC normals.
- **The reference holds up.** PCIC PREC, EVAP, RUNOFF, BASEFLOW and PET_NATVEG (1981–2010) were taken as upstream area-weighted means at July's calibration gauges, which are the shipped fit's: 193 gauges in 192 basins with PCIC over ≥ 95 % of the basin. Its runoff reproduces fwapg's stored MAD (median ratio 1.00, p10–p90 0.99–1.01, 174 basins), and its water balance closes to within 1 %.
- **Registered verdicts** (raw runoff):

| Zone | Basins | Ours, raw | PCIC | Verdict |
|---|---|---|---|---|
| 15 Fraser Plateau | 17 | +68 % | +2 % | compensating |
| 17 Northern Thompson Plateau | 4 | +47 % | −31 % | PCIC not a usable reference |
| 23 Okanagan Highland | 8 | +4 % | −5 % | no material gap |
| 24 Southern Thompson Plateau | 8 | +66 % | +17 % | compensating |
| all four, pooled | 37 | +39 % | +6 % | compensating |

- "Compensating" means our P exceeds PCIC's by more than 1.5 times our runoff gap, and our AET exceeds PCIC's EVAP by enough to offset more than half of that difference. The two models reach similar runoff through very different splits.

| Median per basin | climr P / PCIC P | TerraClimate P / PCIC P | our AET / EVAP | ΔP (mm) | ΔA (mm) | runoff gap (mm) |
|---|---|---|---|---|---|---|
| zone 15 | 1.43 | 1.20 | 1.48 | 152 | 138 | 52 |
| zone 24 | 1.61 | 1.15 | 1.65 | 302 | 199 | 131 |
| 155 basins in other zones | 1.15 | 0.93 | 1.63 | 135 | 203 | −25 |

- **Post hoc, outside the registered rule. [I]** The dry zones differ from the rest in P, not AET: our AET runs 1.44–1.65 times PCIC's EVAP in every group, climr's P 1.36–1.61 times PCIC's in the dry zones against 1.15 elsewhere. Across the 37 dry basins our runoff error correlates with the relative P difference (r = 0.32) and not with the AET difference (r = −0.04). The P products order the same way on the plateaus: climr > TerraClimate > PNWNAmet. In zone 24 the implied Fu ω exceeds 5 under both PETs at half the basins; Greata Creek's is 14–21, so almost all of climr's P would have to evaporate, which makes P (or the gauge) the likelier term there. Attribution of our gap: leaning ours on P, unresolved. Disagreement with PCIC: ours in zones 15 and 24; theirs in 17 and 23, where PCIC is further from the gauges.
- **Why the decomposition cannot settle it.** `cfu` is Fu–Budyko AET at 8 of 8 zone-24 basins, and Fu rises with P, so a high P raises our AET as well, and ΔA partly echoes ΔP. PCIC's calibration gauges are not published, so its closeness to the gauges may be partly in sample. ECCC barely tests plateau P: most ECCC normal stations in the dry zones are valley stations, well below the gauge basins (median basin elevation about 1,350–1,550 m; #45's write-up, d623f6c2, not re-read). Within 500 m of the basins zone 15 has 6 stations (median climr/ECCC 1.05) and zone 17 has 1; zones 23 and 24 have none. In the valleys climr runs high at Princeton (1.37), Spences Bridge (1.26), Beaverdell North (1.19) and Hedley (1.17).

**Plateau precipitation** (#50). Is climr's precipitation too high on the dry plateaus? The observations are the River Forecast Centre's own: ASWS precipitation gauges (the daily archive to WY 2011, hourly PC after) and snow courses (the survey nearest April 1, a lower bound on winter P). All three products are taken at each site, over 900–2,100 m in PCIC's domain; the dry zones are compared with the interior zones east of the Coast Mountains.
- **Registered verdict: not decided.** No correction issue follows.
  - The gauge sites do show #45's gap: climr ÷ PNWNAmet at the dry gauge sites, over the contrast sites, is R = 1.18 (zone 15: 1.51; zone 24: 1.63).
  - The relative test is inconclusive. D(climr), the dry median of climr ÷ gauge over the contrast median, is **1.09**, from 13 dry and 46 contrast gauges (leave-one-out range 1.07–1.14; bootstrap 90 % interval 0.98–1.28), against registered bands of ≥ 1.15 "high" and ≤ 1.05 "not high". Two conditions push it toward "high" (unstable): without the PRISM-input gauges, 1.19; without the evaporation-flagged site-years, 1.20.
  - No lower-bound violation for climr: its winter P is below the April 1 SWE at 1 of 42 dry snow courses (2 %); PNWNAmet's at 29 % and TerraClimate's at 21 %. No product reaches the registered "low" (≥ half).
  - No in-situ undercatch signal: the pillow catch factor is 1.00 at the median in both groups.
- **Post hoc, outside the registered rule. [I]** On the long-record gauges the dry-zone excess is PNWNAmet's deficit, not climr's surplus: on the same gauge-years (WY ≤ 2011–2012; 7 dry, 29 contrast), D(climr) is 1.01 and D(PNWNAmet) 0.91. The newer gauges (WY ≥ 2012) give D(climr) 1.12; they add zone 24 (Trout Creek West, Greyback) and Coast Mountains lee-side sites that fall in zone 15 by the polygons (McGillivray Pass, Bralorne, North Tyaughton). The products' P/SWE ratios rise from contrast to dry courses: climr ×1.61, TerraClimate ×1.51, PNWNAmet ×1.16; melt and sublimation confound this ratio, but the most independent product sides with climr. So #45's lean to climr's plateau P is weakened: at the points where P is observed, climr runs about 9 % (up to about 20 %) higher relative to the contrast zones, far short of the 25–40 % #45's basin ratios implied if PNWNAmet were right. Attribution of the climr–PNWNAmet gap: unresolved by the rule; post hoc, both, leaning theirs. Zone 24 itself is thin: 3 gauges (climr ÷ gauge 1.09–1.34, median 1.25) and 11 snow courses; a P error of the size needed to explain its overshoot is not ruled out there, and not supported by the gauges that cover the rest of the dry interior.
- Also found here: #51. Two older scripts averaged climr's 1961–1990 reference row into their 1981–2010 means (fixed).
- **Facts about the River Forecast Centre files** (measured 2026-10-07, snapshot md5s in the report):
  - The ASWS daily archive (`catalogue.data.gov.bc.ca/…/download/daily.csv`; the older `daily_asp_archive.csv` link is 404) runs to WY 2011. Its `P` is max(0, ΔAccumP): it matches the floored change on 79 % of days, and its yearly sum is 0.97 × the floored increments and 1.08 × the net change. It still holds 419 negative values, the lowest −872 mm, which are reset artefacts.
  - The hourly `PC_Archive.csv`, `PC.csv`, `SW_Archive.csv` and `SW.csv` are wide, one column per station, with a time column labelled `DATE(UTC)`. The current files repeat no archive hours, and the two carry different station sets.
  - 1,011 daily-archive rows at 4A29P (1984–1990) are dated year-day-month. Where the day is ≤ 12 they parse silently to the wrong date.

**The gauge side** (#53). Do the dry-zone gauges read low because water is taken out above them? A depleted gauge would make the balance look like it overpredicts.
- **HYDAT cannot answer it.** `wet_station_select()` keeps only `REGULATED = 0`, so every calibration gauge is already "natural" to HYDAT, and its station remarks for these gauges are operational (ice, missing record). The test uses BC's water rights: licensed surface-water points of diversion (a 117,945-row WFS snapshot, paged and held to the server's count, licensee fields not requested), and BC dams, which carry no reservoir volume, so they are reported only.
- **How it works.** Each licence-purpose's annual quantity is counted at its PODs upstream of a gauge, weighted by the share of that gauge's own complete years in which it was in force; upstream means FWA codes, with points in the gauge's own reach tested by stream position. Storage and instream purposes are counted separately. Licences cancelled and reissued under the same POD, purpose and priority are counted once, and so are rows the view repeats per licensee. **L** is the licensed consumptive depth in mm/yr over the gauge's FWA area; a gauge is flagged when L ≥ 10 % of its observed runoff. A flag with obs in its denominator selects low-flow gauges, which carry the largest percentage errors, so the deciding test is a **naturalized rescore**: no gauge is dropped, each one is scored against obs + f·L, and L is permuted within zones as the null, backed by a drop test with an obs-matched null and leave-one-out stability.
- **Registered verdict: not gauge side** on both fits (the rule ran on run `962a9cc2c4`, set aside before #16; rerun on `768876badf` by #291 it gave every number and the verdict as tracked; on the fit before blending zone 24's MAE was 92.8 %, the dry zones' 42.8 %, and returning every licensed m³ lowered them 0.5 and 1.2 points), stable under every leave-one-out run and every sensitivity (D thresholds 0.05 and 0.20; core consumptive purposes only; without m3/sec licences; Current licences only, and without replacement removal; storage counted as a flag; zone 15 scored on raw error).

| | gauges | MAE | flagged (D) | MAE fall if every licensed m³ were returned (f = 1) |
|---|---|---|---|---|
| zone 24 | 9 | 93.7 % | 0 | 0.6 points |
| dry zones | 40 | 43.5 % | 1 (Ambusten Creek, zone 17) | 1.4 points |

- Licensed use above the zone-24 gauges is 0–2 mm/yr; the overshoot is 26–289 mm. Even the full entitlement, used all year with no return flow, is at least an order of magnitude short at every zone-24 gauge. Greata Creek (+386 % held out: 243 mm against 50 mm observed) has only domestic licensed use (purpose 01A), plus a storage licence at 14 % of its annual runoff volume; storage moves water in time and removes only what evaporates from the reservoir. No calibration gauge outside the dry zones is flagged; three are flagged for storage only (Greata, and two in zone 28).
- **Post hoc, outside the registered rule. [I]** The "natural" gauges WSC kept are largely the ones without much licensed use above them, and some names say so (Anderson Creek above Diversions, Coldstream Creek above Municipal Intake); where in the zone the licensed volume sits instead was not measured. Groundwater licences sit upstream of 11 dry gauges (9 marked hydraulically connected; 10 and 8 in force over the gauges' years); the largest, at Hedley Creek, comes to 8.5 mm/yr, still far below its 49 mm overshoot.

**Small basins.** On July's fit (`scripts/wb_small_basin.R` under its Amendment 4, #291; the shipped fit's median is the same +16.5 %) the balance's +16.5 % median at gauges under 100 km² comes in with the zone adjustment (raw P − AET is +1.9 %); against PCIC the raw terms compensate, and catchment traits held out are undecided: every verdict as on the fit before blending, where the median was +14.3 % (#176; `research/monthly_error.md`, "By basin size"). Of the two candidates #199 scored, zone-line blending passed at 20 km and ships (#266), and the trait regression did not enter: with slope and solar exposure added the trait check stays undecided on the fit it was scored on.

### Reproducing #15 and #18 (tag `aet-15-record`, #81)

**Verified:** 2026-10-24 (the run set aside by #76 and the worktree links; the recipe not rerun since); 2026-10-15 · **Issues:** #81 · **Produced by:** the recipe below (its run logs were not kept; the reports are tracked).

#15 was decided at 946da43, under a layout and a province run that no longer exist. Since #81, current code refuses release 20251014 (`scripts/wb_cv_lib.R`), so the unsuffixed reports #15 and #18 cite are never overwritten. The record is tag `aet-15-record` (353721a, v0.4.7), where the whole recipe reproduces byte for byte. All twelve unsuffixed reports (`data/checks/wb_validation.txt`, the ten `wb_validation_aet-*.txt` and `wb_aet_compare.txt`) came back unchanged, and every `fit_20251014` file was identical. Before that, #43 had reproduced the 2025-10-14 fit exactly under the per-release layout (stations, monthly, the held-out predictions of all ten AETs and 24 of 24 output basins identical).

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
- province run `e675918817` (`upstream/`, `ex_filled_cells.txt`), set aside since #76 at `data/wb/_pre76/e675918817` on the machine that ran it; the tag's `wb_key_dir()` wants exactly one complete run under `data/wb`, so the worktree links only that run and the stations file, not the whole directory;
- `fit_20251014/`, which stays on that machine.

HYDAT 2025-10-14 (`s3://fresh-bc/hydat/20251014/`, md5 `da00052022aa1533b80f9fab7cb8b4d0`) is needed only to rebuild the stations file with `scripts/wb_stations.R`. Copy it by hand to `tools::R_user_dir("wet", "cache")/hydat/20251014/Hydat.sqlite3`, which `wet:::wet_hydat()` reads. That rebuild also snaps against the live fwapg, whose segments may have changed since, so it is not guaranteed to reproduce the stations file's bytes (since #76 an exact tie between two candidates goes to the lower `linear_feature_id`; within a stream fwapg's `fwa_indexpoint()` returns one segment, and it broke a tie by row order until fwapg#41's migration, which sends it to the segment starting at the shared vertex: 08EC013 and 08KD006 each sit exactly as far from two segments of one stream in different watersheds, NewGraphEnvironment/fwapg#39). On a database with that migration, as the one wet snaps on has been since 2026-12-29, 08KD006's snap moves and 08EC013's does not (#127, [station_snap.md](station_snap.md)). When the province run is re-keyed again, keep `e675918817` (never delete it), or the recipe has nothing to read.

### What this says about the BC Water Tools

Their accuracy figures are in-sample, and after the undocumented "final adjustment to measured flows" they are near 0 % at the gauges. They are not a measure of skill at ungauged sites. On the shipped fit the open reimplementation's out-of-sample skill for this method family, province-wide, is about 33 % MAE on annual runoff (37 % for headwater basins) with the CGIAR AET Chapman used, and about 27 % (31 % headwater, also under a fully nested selection of the AET) with that AET floored by a Fu–Budyko demand (`data/checks/wb_aet_compare_20261019.txt`); in sample it is 22 %. Scoring their values waits on the Province's release (#245), and should use stations held out of *their* fit where possible.

### Follow-ups

- #14: transboundary upstream area.
- #263 and #44: zone-line blending at 20 km is refitted, built and live (#266, "Skill of the shipped fit", zone steps). The articles, site reports and diagnostics were moved onto it by #291 (#284, #285); the comment wording in the hashed files went in with the refit on HYDAT 2026-10-19 (#334, #393).
- Zone 24's overshoot, and small basins: what remains is in "The dry interior" above.
- Zone 27's shares are worse with the snow predictors under the regression; the donor shares that ship raise it to 0.942.
- #76: the province run reproduces to the bit, done in code, and 08KD006's snap no longer depends on row order, its database change made for #393. The fetches return polygons in id order and the upstream sums add them in id order, so shuffled Fraser and Columbia fetches sum to identical values (on the same software; PostGIS, GEOS, PROJ, terra and GDAL each set last bits too). `scripts/wb_upstream_order.R` replays two runs' stored row orders through the sums. Two runs from scratch under it (key `92b893c4da`, 2026-10-24) were identical in every sample and upstream file, and `768876badf`, rerun under #163's rekeyed inputs, equalled it in every file. `fit_20260717` was refit under that run with its decision files carried over: every decision came out identical and every number within 1.3e-12 relative of the fit made under `e675918817`. July's run `042b51cc4a` was made again from scratch on 2026-12-24 (#370), with its fit: its 246 samples, `fits.rds` and the watershed balance are identical to those published from the original (built 2026-12-05, live from 2026-12-15 to 2026-12-27; `data/checks/wb_run_published_20260717.txt`), and every report the scoring chain writes came out byte-identical but for a code commit. The software was the refit's (R 4.5.2, terra 1.9.46, GDAL 3.8.5, sf 1.1.2). The shipped run `47d09f623f` has a new key because hashed comments changed (#334); its samples and upstream files equal `042b51cc4a`'s.
- An upstream note to climr on the ClimateNA coastal gap: drafted, not posted.
- rspatial/terra#2195: `rasterize(filename = )` with an integer datatype writes NA as 0 (worked around in `scripts/wb_inputs.R`).

## 1. Citation and companion sources

**Verified:** 2026-10-14 (sections 1–7: the paper, the 2012 paper, `nr-bcwat` and the tool reports as read then; not re-read since)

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
