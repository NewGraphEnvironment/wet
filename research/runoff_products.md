# Other groups' runoff products at the calibration gauges, and the disagreement log

**Verified:** 2026-12-19, every figure against the rebuilt report; the TerraClimate file's access paragraph 2026-11-27 · **Issues:** #243 (backlog move 27), #225; #244, #267 and #299 (GEOGLOWS v2); #258 (the terra cost); #245 (the BC Water Tool's modelled estimates) appends to the log · **Produced by:** `scripts/runoff_products_compare.R` → `data/checks/runoff_products_compare_20260717.txt`, on the blended fit (HYDAT 2026-07-17, province run `042b51cc4a`), under the rule `scripts/runoff_products_rule.R`, registered at a5e867c before the script or any product value existed, and its Amendment 1, registered at d8233ea3 before any GEOGLOWS discharge was read (thresholds the owner's, 2026-11-27 and 2026-12-06); GEOGLOWS's reaches from `scripts/geoglows_crosswalk.R` → `data/checks/geoglows_crosswalk_20260717.txt`. Run logs: `data/logs/243/`, `data/logs/299/`; fetch logs: `data/logs/243/`, `data/logs/267/`. Two runs, each fetching GEOGLOWS afresh, gave byte-identical reports. · **Status:** TerraClimate runoff, the isolines and GEOGLOWS v2 scored; the Water Tool's estimates open.

## The answer

At the 315 calibration gauges, **TerraClimate's runoff runs a median 33 % below observed mean annual runoff** (middle half −46 to −13 %; 23 % of gauges within ±20 %), where the held-out balance is −2 % and routed PCIC −3 % (at its 283 gauges). Under the rule that is "theirs" province-wide and in 13 hydrologic zones (one more unstable), "unresolved" in the Northern Interior Plains, and "ours" in the Southern Thompson Plateau (zone 24), where the balance runs +36 % and TerraClimate −13 %. Most of TerraClimate's shortfall is its precipitation: over the 315 gauges, the median of its precipitation's difference from climr's is −202 mm, and of its AET's from ours −85 mm.

**The 1961–1990 runoff isolines are a median +2 % from observed** at the 292 gauges they cover (middle half −14 to +18 %; 61 % within ±20 %), against the balance's −3 % at the same gauges: not material province-wide or in 17 zones (two more unstable; 7 have too few gauges). They are "ours" in the Southern Thompson Plateau, where the balance's +36 % is the outlier, "ours" but unstable in the Southern Hazelton Mountains (zone 9), and "theirs" in Western Vancouver Island (zone 29: isolines −22 %, balance +6 %), where too few long-record gauges give a period ratio to test whether 1961–1990 explains it.

**GEOGLOWS v2's flow is a median 20 % below observed** at the 217 gauges matched to one of its reaches (middle half −41 to +3 %; 32 % within ±20 %), where the balance is −4 % and 53 % of gauges within ±20 %. The two medians are 17 points apart, under the rule's 20, so province-wide the verdict is "not material". That is a statement about medians, not a pass: GEOGLOWS runs high in the dry interior and low in the wet mountains, and the two offset. It is "theirs" in six zones, high on the Fraser Plateau (+45 %) and low in the Lower Kootenay and Lower Columbia basins, the eastern and central South Coast Mountains and Eastern Vancouver Island (−25 to −45 %).

So the isolines, drawn from the same gauges for an earlier period, match the gauges better than the held-out balance does. TerraClimate and GEOGLOWS, which use no gauge, miss them more. TerraClimate's monthly shape is off too (median per-gauge share NSE 0.55 against the balance's 0.94 and routed PCIC's 0.89, at the 283 gauges routed PCIC shares).

## TerraClimate runoff

- **What was read.** `TerraClimate_19812010_q.nc`, the 1981–2010 climatology of TerraClimate's runoff (variable `q`, 12 monthly layers, mm per month), at its own 1/24° lattice with no resampling. Annual runoff is the sum of the months. It covers every calibration basin: none is dropped by the rule's 95 % coverage, lake outlets included.
- **Plumbing.** At the 314 gauges TerraClimate covers wholly, its annual runoff is a median 0.7 % from the province run's `ppt_tc − aet_tc` (TerraClimate's precipitation and AET resampled to the 30″ grid), inside the rule's 5 % bound. So the sampling reads the file as the province run read its siblings.
- **Where the gap comes from.** At each gauge TerraClimate's gap to the held-out balance splits exactly into four terms: precipitation (`ppt_tc − p_yr`), AET (`−(aet_tc − aet_cfu)`), TerraClimate's storage and fill (`q − (ppt_tc − aet_tc)`), and the balance's zone adjustment (`−(cv_ann − (p_yr − aet_cfu))`). Precipitation is the largest term in every zone judged "theirs" (a median −126 to −1,404 mm) but the Northern Rocky Mountains, where the zone adjustment is as large. TerraClimate's lower AET offsets part of it (+29 to +147 mm), and its storage term is under 10 mm. On the south coast and western Vancouver Island (zones 25–27, 29) the zone adjustment also raises the balance by a median 140 to 629 mm: our own unadjusted P − AET is low there too, and the adjustment, fitted to other gauges, corrects it. That part of the gap is the gauges' information, which a gauge-free product cannot have.
- **Independence.** TerraClimate uses no gauge, so each "theirs" is a fair test of it against observed flow. It also has no glacier or groundwater terms (`runoff_prior_art.md`, rank 5).
- **Access.** The file's host serves THREDDS's default robots.txt, which disallows `/thredds/fileServer/`, `ncss`, `dodsC`, `wcs`, `wms`, `cdmremote` and the generated catalogs (read 2026-11-27). The runoff climatology is served only there. The owner chose one logged fetch (2026-11-27), as `wet_terraclimate_aet()` had already fetched the AET and precipitation climatologies from the same path: 86,671,480 bytes, md5 `691e6bfe3d37e0b377f61ccf3607b3e6`, logged in `data/logs/243/runoff_products_fetch.tsv`. No other TerraClimate request was made.

## The 1961–1990 runoff isolines

- **What was read.** `WHSE_WATER_MANAGEMENT.HYDZ_ANNUAL_RUNOFF_LINE` from the BC WFS (OGL-BC; no robots.txt on the host): 66 lines at nine levels from 50 to 4,000 mm, held to the server's count. No two lines of different levels touch or cross.
- **Two surfaces.** The lines are densified to 1 km (31,474 points) and gridded by sf's GDAL (3.8.5) on a fixed 1 km BC Albers grid, as a TIN that does not extrapolate beyond its triangulation and as inverse distance (power 2, 50 km radius, 12 points). The verdict is the TIN's. Inverse distance is a median 0.0 % from it at the scored gauges (middle half −2.0 to +1.7 %), and gives the same verdict in every zone but two whose TIN verdict is unstable (zones 7 and 23), marked "surface-dependent".
- **Flat triangles.** Where the TIN's three vertices sit on one level, it is flat (measured as TIN cells within 0.001 mm of a level). That holds over a median 20 % of a basin's area, more than half of it at 95 gauges, and nearly all of it in the Kootenay basins (zones 19–21), where the surface is the level of the line around them. Inverse distance has the same bias, so their agreement cannot show it.
- **Coverage.** 23 gauges fall below 95 % cover: 21 in the north (six in the Stikine's drainage, five in the Skeena's and the Nass's, eight in the Liard's, and the Finlay and the Alces in the Peace's) and two in the Flathead near the border.
- **Not independent.** The isolines were drawn from Water Survey of Canada gauges, so they are not an independent test of the balance at those gauges. `water_balance_method.md` called them "independent" until this was scored.
- **The period.** The isolines describe 1961–1990, and observed flow is from complete years in 1981–2010. At 121 natural BC gauges with at least 20 complete years in each period, mean annual flow over 1981–2010 is a median 0.985 of that over 1961–1990, and each zone with three or more such gauges is within 0.95 to 1.03. Scaled by it, no zone's isoline verdict changes. Western Vancouver Island has two such gauges, so its "theirs" stays untested.

## GEOGLOWS v2

- **What was read.** GEOGLOWS v2's retrospective simulation, from its public bucket `s3://geoglows-v2/`: ERA5 runoff routed on the TDX-Hydro network, as each year's mean flow per reach, averaged over 1981–2010 and divided by the reach's own drainage area. The yearly means agree with the same store's daily flow within 0.002 % at the five reaches checked, spread from the smallest drainage area to the largest.
- **Which reach.** A reach product needs one reach per gauge. The crosswalk takes the reach within 1 km of the gauge whose drainage area is nearest the gauge's, if it is within 10 %. That matches 217 of 315 gauges; 89 have reaches near but none close in area, and 9 have none within 1 km. The gauges left out are not a random sample: none of the 10 in zones 5 and 6 and one of the nine in zone 7 is scored.
- **The two drainage maps differ by region.** TDX-Hydro's areas are about 0.86 of the Freshwater Atlas's at the Peace's gauges (07E, 07F) and 1.15 to 1.18 of them in the Nass and Stikine (08C, 08D), medians over the candidates nearest in area, and that is why most gauges there go unmatched. Elsewhere the median is within 10 % but in the Skeena (08E, 1.10). Which map is right there was not looked into.
- **High in the dry interior, low in the wet mountains.** [M, post hoc, outside the rule] Cut into quarters by observed runoff, from the report's section 10: the driest quarter (20 to 347 mm) runs a median +37 %, the wettest (1,287 mm and more) −49 %. The dry north-east is the exception: all five gauges in the Northern Interior Plains are in the driest quarter and run low, a median −35 %. In the mountains and the interior behind them, both ends are what smoothed mountain precipitation would give, ERA5's grid being about 31 km [I]; no precipitation was compared.
- **The years matter little.** Over each gauge's own complete years the province median is −21 %. The largest move in a zone with a verdict is the Fraser Plateau's, +45 to +61 %.
- **Independence.** By its documentation GEOGLOWS assimilates no observed flow. No page names the yearly store, so that its flow is not bias-corrected is inferred from the statement that the correction "is not currently being applied to the data accessed by the end-users" (read 2026-12-06).
- **Access and attribution.** The bucket is open and is read by key. Model output CC BY 4.0; TDX-Hydro CC BY-SA 4.0; the ERA5 runoff CC BY 4.0, © European Centre for Medium-Range Weather Forecasts (the bucket's `licenses.md`). The per-gauge values in the report are averages and unit conversions of that output. The daily store is extended in place, so its md5 lines in the report hold for the day it ran.
- **A trap in the hydrography.** The bucket's streams files (`hydrography/vpu=<n>/streams_<n>.gpkg`) declare EPSG:3857 and its unit boundaries EPSG:4326.

## Sampling on BC Albers with terra

**Measured 2026-12-19** (terra 1.9.50, 50 fundamental watersheds in the Salmon River's group, median 0.13 km²; the table and script are in `planning/archive/2026-12-issue-299-geoglows-scored/findings.md`). On a projected CRS, terra's exact extraction (`extract(exact = TRUE)`, which `wet_ws_sample(method = "area")` calls) costs about 57 to 91 ms per polygon on top of its work per cell, whatever the cell size, the polygon's size or the raster's extent. With raster and polygons labelled `"local"` (the same coordinates) that cost goes, so the gain depends on how many cells a polygon holds: 3 times at 10 m cells (1,900 per polygon), 20 times at 50 m, 90 times at 250 m and about 180 times at 1 km and 4 km (one to three per polygon). On lon/lat near 1 km the call took 0.3 ms per polygon. Why terra pays the cost is not established; only the times were measured.

The two ways give the same cells and fractions within 1.1 × 10⁻⁷ at 1 km. BC Albers is equal-area, so planar fractions are its area fractions either way, and the script samples the isolines under the label. The province run samples on lon/lat and is not affected.

## Disagreement log

One row per material disagreement under the rule (a zone with at least 5 scored gauges, or the province, whose product and balance medians differ by more than 20 points, one of them outside ±20 %). Errors are median annual error over observed, %. Report sections: verdicts in 8, evidence in 9. On the fit before blending the Upper Kootenay and Lower Columbia basins (zones 19 and 22) also had TerraClimate rows; there the medians are now 19 and 18 points apart, and the verdict "not material", unstable.

| Product | Where | Product | Balance | Verdict | Evidence |
|---|---|---|---|---|---|
| TerraClimate runoff | BC (315 gauges) | −33.0 | −2.4 | theirs | precipitation term's median −202 mm; gauge-free |
| TerraClimate runoff | 01 Northern Coast Mountains | −38.4 | −12.1 | theirs | precipitation −467 mm; the zone adjustment adds 202 mm to the balance |
| TerraClimate runoff | 03 Northern Rocky Mountains | −39.5 | +7.6 | theirs | precipitation −138 mm; the zone adjustment adds 139 mm to the balance |
| TerraClimate runoff | 04 Northern Interior Plains | −64.7 | −32.9 | unresolved | both low; 5 gauges |
| TerraClimate runoff | 05 Northern Central Uplands | −33.8 | −6.9 | theirs | precipitation −147 mm |
| TerraClimate runoff | 07 Southern Rocky Mountain Foothills | −38.4 | −5.2 | theirs | precipitation −196 mm |
| TerraClimate runoff | 08 Nechako Plateau | −25.6 | +12.2 | theirs | precipitation −126 mm |
| TerraClimate runoff | 10 Central Coast Mountains | −31.1 | −11.1 | unstable (theirs) | precipitation −624 mm |
| TerraClimate runoff | 13 Upper Fraser Basin | −43.7 | −14.0 | theirs | precipitation −282 mm |
| TerraClimate runoff | 14 Northern Columbia Mountains | −34.8 | −4.7 | theirs | precipitation −151 mm; the zone adjustment adds 139 mm to the balance |
| TerraClimate runoff | 20 Central Kootenay Basin | −42.9 | −12.1 | theirs | precipitation −173 mm; the zone adjustment adds 111 mm to the balance |
| TerraClimate runoff | 21 Lower Kootenay Basin | −22.6 | +12.1 | theirs | precipitation −346 mm |
| TerraClimate runoff | 24 Southern Thompson Plateau | −12.5 | +36.4 | ours | the balance's dry-interior overshoot (`monthly_error.md`) |
| TerraClimate runoff | 25 Eastern South Coast Mountains | −59.3 | +9.0 | theirs | precipitation −546 mm; the zone adjustment adds 302 mm to the balance |
| TerraClimate runoff | 26 Central South Coast Mountains | −55.1 | −1.4 | theirs | precipitation −1,017 mm; the zone adjustment adds 465 mm to the balance |
| TerraClimate runoff | 27 Western South Coast Mountains | −53.6 | −8.5 | theirs | precipitation −1,404 mm; the zone adjustment adds 140 mm to the balance |
| TerraClimate runoff | 29 Western Vancouver Island | −43.3 | +6.1 | theirs | precipitation −1,126 mm; the zone adjustment adds 629 mm to the balance |
| Runoff isolines | 09 Southern Hazelton Mountains | +10.7 | −24.5 | unstable (ours) | drawn from the gauges |
| Runoff isolines | 24 Southern Thompson Plateau | −8.2 | +36.4 | ours | drawn from the gauges; period ratio 0.968 |
| Runoff isolines | 29 Western Vancouver Island | −21.9 | +6.1 | theirs (period untested) | drawn from the gauges; two long-record gauges, no ratio |
| GEOGLOWS v2 | 08 Nechako Plateau | −13.4 | +26.1 | unstable (ours) | 7 gauges; −50 mm against the balance; own years −13.1 |
| GEOGLOWS v2 | 09 Southern Hazelton Mountains | −37.4 | −10.0 | unstable (theirs) | 5 gauges; −145 mm against the balance; own years −41.4 |
| GEOGLOWS v2 | 15 Fraser Plateau | +44.6 | −4.6 | theirs | 19 gauges; +76 mm against the balance; own years +60.9 |
| GEOGLOWS v2 | 18 Upper Columbia Basin | −33.7 | −8.8 | unstable (theirs) | 12 gauges; −179 mm against the balance; own years −34.4 |
| GEOGLOWS v2 | 21 Lower Kootenay Basin | −27.0 | −1.3 | theirs | 8 gauges; −289 mm against the balance; own years −31.0 |
| GEOGLOWS v2 | 22 Lower Columbia Basin | −38.6 | −7.6 | theirs | 12 gauges; −390 mm against the balance; own years −38.6 |
| GEOGLOWS v2 | 23 Okanagan Highland | +29.1 | +3.2 | unstable (theirs) | 7 gauges; +68 mm against the balance; own years +33.9 |
| GEOGLOWS v2 | 25 Eastern South Coast Mountains | −42.8 | +9.0 | theirs | 16 gauges; −552 mm against the balance; own years −42.9 |
| GEOGLOWS v2 | 26 Central South Coast Mountains | −44.5 | −1.4 | theirs | 11 gauges; −1,074 mm against the balance; own years −44.8 |
| GEOGLOWS v2 | 28 Eastern Vancouver Island | −24.5 | +11.5 | theirs | 12 gauges; −350 mm against the balance; own years −24.8 |
