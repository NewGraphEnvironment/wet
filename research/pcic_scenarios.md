# What wet's scenarios can be built on, and which product covers which watershed group

**Verified:** 2026-12-31 ("The Fraser's tree: what is stored", against the build and the live tree, #398); 2026-12-28 (the Fraser's scenario flows built, #382); 2026-12-27 (both reports and the map rerun on the build of that day: the group table and the map identical, the rules' results the same, #374); 2026-12-25 (rules 4 and 5 run, and the coverage report rerun after them, #241); 2026-12-15 (the coverage report on the blended build, #291); 2026-11-25 · **Issues:** #169 (backlog move 7, which registered the rules), #241 (backlog move 25, which ran them), #4 (scenario period means), #5 (coverage), #382 and #385 (backlog move 51, which built the Fraser), #398 and #406 (backlog move 55, which stored it); from #168 (`pcic_channel_scale.md`) · **Produced by:** `scripts/scenario_basis.R` → `data/checks/scenario_basis_20260717.txt` (rules registered at 4fd260e); `scripts/pcic_coverage.R` → `data/checks/pcic_coverage_20260717.txt`; `scripts/pcic_coverage_map.R` → `pcic_coverage.png`; `scripts/scenario_output.R` → `data/checks/scenario_output_20260717.txt`, made twice from the cache at a2af5639, byte-identical and with no request; `scripts/scenario_publish.R` (BUILD and PUBLISH) → `data/checks/scenario_publish_20260717.txt`, made twice at f758cece, byte-identical, before the upload. HYDAT 2026-07-17, fwapg 5d50cc1's `pcic` schema; the coverage report the published build 79ce4296, live until 2027-01-02 (a1f0a66c before #374) (rerun by #291: classes, shares and counts unchanged from build a0318b7, the balance error moving at 130 of the 147 groups with a scored gauge; rerun by #241: the group table identical, its md5 unmoved). The scenario-basis report was made twice from the cache at b824bbe1, byte-identical and with no request; the fetch behind it ran 2026-12-19 to 2026-12-25 (`pcic_hydrology.md`, "Access and robots.txt"). Run logs: `data/logs/169/`, `data/logs/241/`, `data/logs/385/` and `data/logs/406/` (main checkout). **Status:** coverage measured; both checks run; the Fraser's scenario flows built, checked and published; the rest of the province not built.

## Where things stand

Move 6 chose, by its registered rule 3, CMIP6 routed (PCIC's VIC-GL-Raven channel-scale runs through fwapg's crosswalk) on the coast, Columbia and Peace, and CMIP5 gridded (PCIC's VIC-GL runs) in the Fraser, scored first. The owner kept that answer (2026-11-25). The two checks that stood between it and a build have run, and it holds:

- **Rule 4:** 16 of the 18 CMIP6 runs have a series at every outlet fwapg's crosswalk expects one, so they go through its job as it stands. TaiESM1's two runs have none at any of the 14,577 such outlets on the coast, and all of them elsewhere.
- **Rule 5:** the Fraser passes on CMIP5 gridded under both pathways. The six models' median 1981–2010 annual flow is a median 3.1 % of observed flow from PNWNAmet's under RCP 4.5 and 3.0 % under RCP 8.5, where the limit is 5 %.

**The Fraser is built and published.** Its flows for 1981–2010 and three later periods are at `s3://fresh-bc/discharge_scenario/fwa/v1/`, for each model and for the six together (#382, #398; below). In them the seasons move far more than the year does: by 2070–2099 under RCP 8.5 the median gauge has 11.5 % more flow in the year, more than twice as much in each month from December to April, and less than half as much in July and August. The coast, Columbia and Peace are #399.

## Which product covers which watershed group

![Two maps of BC's 246 watershed groups. Left: the published 1981–2010 flow, routed PCIC and the balance on most of the province, routed on part along the coast and islands, and the balance alone in the Liard, the far northeast and the northwest corner. Right: what scenarios would build on, CMIP5 gridded through the Fraser basin, CMIP6 routed across the north, Skeena, Peace and Columbia, part or mixed along the coast, and none in the Liard and the northwest.](pcic_coverage.png)

*Each of BC's 246 watershed groups by the published 1981–2010 source (left; routed PCIC "on" a group where it has a value on 95 % or more of the group's segments, "on part" from 5 % to 95 %) and by the product its scenarios would build on under rule 3 (right; one product where routed PCIC covers 95 % of the group and 95 % of its segments lie in that product's PCIC domains). Dark lines are rivers of stream order 7 and up. The breaks were fixed before the table was read.*

| | groups |
|---|---|
| routed PCIC and the balance (routed on 95 % or more) | 154 |
| routed on part (5–95 %) | 44 |
| the balance alone (under 5 %) | 48 |
| scenarios on CMIP6 routed | 87 |
| scenarios on CMIP5 gridded (the Fraser) | 67 |
| part or mixed | 44 |
| no PCIC product | 48 |

- **Routed PCIC reaches most of the province.** 198 groups have routed flow on at least part of their segments. The 48 with the balance alone are the ones PCIC's routed network does not reach: the Liard basin (the Dease, Kechika, Fort Nelson, Muskwa and Prophet among it), the Hay and Petitot, the Yukon and Alsek headwaters (Atlin, Teslin, Tatshenshini) and the Skagit.
- **The groups "routed on part" are mostly the coast and its islands** (39 of the 44), where PCIC's network places only some segments (`pcic_channel_scale.md`: on the coast 5.5 % of outlets have no FWA stream within 150 m).
- **PCIC's gridded runs cover 138 groups at all and 110 at 95 % or more of their area**: the Peace, Fraser and Columbia, with cells along each divide spilling into the next group (Babine Lake's group lies 22 % on gridded cells). This is the PNWNAmet run's cells with values; that the CMIP5 runs share the domain is PCIC's statement, not measured here.
- **By PCIC domain**, the groups with routed segments: the coast 87, the Fraser 70, the Peace 27 and the Columbia 18; 47 have none.
- **The calibration gauges** (315) lie in 147 groups. The report gives each group's mean absolute percent error of month-0 runoff for routed PCIC (at the 283 gauges where it carries at least a fifth of observed flow) and the balance (held out, at all), as the segment-discharge article scores them.

The CMIP6 count per group is by domain, from the pilot's listings at its scored gauges' outlets (9 GCMs, 8 on the coast, where TaiESM1 has no series). Rule 4 finds the same at every outlet of the crosswalk that has a series.

**Not in the table, because no report scores them yet:** the BC Water Tool's modelled estimates (not released; #245). Already scored elsewhere: routed PCIC (`pcic_routed_compare`, `gauge_monthly_compare`), the balance (held out, and `gauge_monthly_compare`), PCIC's gridded PNWNAmet run through fwapg (`water_balance_method.md` §0), WALLY (`wally_compare`, by zone), TerraClimate runoff, the BC 1961–1990 runoff isolines and GEOGLOWS v2 (`runoff_products_compare`, by zone, `runoff_products.md`). The coverage report names that report for all three (#355).

## Rule 4: what each CMIP6 run lacks

As registered: for every outlet of `pcic.fwa_crosswalk`, a run has a series where its listing's streamflow row passes the day test (days from start to end, both counted, equal to `num_times`; starting by 1951-01-01; ending by 2012-12-31 for PNWNAmet and 2099-12-31 for a GCM). Per run, A is the outlets of the stored crosswalk's series set (48,688: every outlet not flagged `no_series`) with no series for the run, and B the outlets outside it with one. Each run is typed "runs as the job stands", "runs on the stored crosswalk" (B only), "lacks series the crosswalk places" or "lacks series at unplaced outlets only", by domain and flag, with whether its outlets with no series pass the 100 at which fwapg's job stops. The listings are a proxy for what a bulk request returns, so they are held to the pilot's bulk cache where both exist.

Run on 2026-12-25 over the listings of all 48,716 outlets:

| runs | A (missing) | B (extra) | verdict |
|---|---|---|---|
| 8 GCMs × SSP2-4.5 and SSP5-8.5 (16 runs) | 0 | 0 | runs as the job stands |
| TaiESM1 × SSP2-4.5 and SSP5-8.5 (2 runs) | 14,577, all on the coast (13,718 of them placed on a segment) | 0 | lacks series the crosswalk places |

- **TaiESM1 has no coast.** The 14,577 are every coast outlet in the series set. It is whole in the Fraser, Columbia and Peace. Its outlets with no series pass the 100 at which fwapg's job stops, and the job has no setting that leaves a domain out, so using TaiESM1 inland needs a change to the job.
- **The 28 outlets with no PNWNAmet series have none for any run.** Their listings are empty, so every run but TaiESM1 has exactly the crosswalk's outlets.
- **No listed series fails the day test**, PNWNAmet's listings agree with the crosswalk at every outlet, and the listings agree with the pilot's bulk cache wherever both exist.

## Rule 5: CMIP5 gridded in the Fraser

Rule 5 accumulates RUNOFF + BASEFLOW as the pilot's "wet's accumulation" did (centroid sampling, `wet_upstream_mean(..., "total")` with the irregular pairs, over the Fraser's polygons), month by month with `wet_pcic_monthly()`, at the pilot's 73 Fraser gauges with an outlet. Its parity check holds: PNWNAmet's twelve months summed give the pilot's annual flow at four of its six Fraser sites to two decimals (Salmon River 20.45 m³/s, Quesnel River 134.18, Fraser at Hope 2,476.28, Lillooet River 99.58). Every gauge's accumulated area equals the bundle's, and PNWNAmet's monthly shares reach a median NSE of 0.90 against the observed shares.

The Fraser passes if the median over the 73 gauges of |median over the six GCMs' annual flow − PNWNAmet's| / observed flow is at most 0.05, and the median share NSE of the six GCMs' median month falls no more than 0.05 below PNWNAmet's. RCP 8.5 is scored too where its 1981, 1993 or 2005 differ from RCP 4.5's by more than the packing step. Run on 2026-12-25, it passes on both:

| six GCMs against PNWNAmet, 1981–2010 | annual flow difference (limit 0.05) | change in share NSE (limit −0.05) | |
|---|---|---|---|
| RCP 4.5 | 0.031 | −0.009 | pass |
| RCP 8.5 | 0.030 | −0.009 | pass |
| the pilot's nine CMIP6 GCMs in the Fraser, for reference | 0.082 | −0.036 | fail |

- **The two pathways differ before 2006.** For every GCM, RCP 8.5's 1981, 1993 and 2005 differ from RCP 4.5's by far more than the packing step (up to 62 mm in one cell on one day), although the CMIP5 historical experiment runs to 2005. That is why RCP 8.5 was scored, and why a change is taken against the same run's own 1981–2010, never the other pathway's.
- **The runs sit slightly low:** the median signed difference in annual flow is −1.6 % of observed flow under RCP 4.5 and −1.7 % under RCP 8.5.
- **Glaciers do not decide it.** The CMIP5 runs carry no glacier model and PNWNAmet's does; without the 11 gauges more than 5 % glacier the annual difference is 0.033 and 0.032.
- **One model alone can miss the limit:** ACCESS1-0 under RCP 8.5 is 0.067 from PNWNAmet. The rule scores the six together, so this decides nothing. Alone, the 12 runs range from 0.019 (CCSM4 under RCP 8.5) to that 0.067.

Rule 5 is not rule 2 verbatim, in three ways the report states: its year is the twelve months' total, where the pilot took the plain mean of twelve monthly mean flows; its PNWNAmet side is the gridded run accumulated unrouted, where the pilot's was the routed outlet series; and its two sides are different models (VICGL against VICGL-RGM), so a fail could have been model structure, not forcing. The CMIP6 row above is therefore a reference, not a like-for-like comparison.

## The Fraser's flows on CMIP5 gridded

`scripts/scenario_output.R` accumulates PCIC's twelve gridded CMIP5 runs (six models under RCP 4.5 and RCP 8.5) over the Fraser's 644,710 polygons for 1981–2010, 2011–2040, 2041–2070 and 2070–2099, and takes each to the basin's 1,012,101 segments as the water balance's flow is taken: the depth over the covered area, the flow over the whole upstream area, and the main-flow tree's area on the segments measured further down their river (11,806 with a value). Every change is within one run, against its own 1981–2010, and "the six models" below is their median. The accumulations are kept; the per-segment table is the published tree (below).

**It matches what came before it.** The 1981–2010 files are the ones rule 5 scored; PNWNAmet by this path gives the pilot's flow at four of its six sites (the other two are not compared); PNWNAmet's upstream sums agree with `wet_upstream_mean()` at every polygon (June) and with the slow pairwise join over one headwater group (SALR, all twelve months), both within 1e-9; the main-flow tree, the lookup and the segment count are the published flow tables'.

**The seasons move far more than the year does.** Median over rule 5's 73 gauges of the six models' median change, percent:

| pathway | period | year | Jan | Feb | Mar | Apr | May | Jun | Jul | Aug | Sep | Oct | Nov | Dec |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RCP 4.5 | 2011–2040 | +1.2 | +17 | +18 | +27 | +33 | +8 | −1 | −12 | −20 | −17 | +5 | +15 | +16 |
| RCP 4.5 | 2041–2070 | +0.6 | +34 | +43 | +84 | +54 | +12 | −13 | −34 | −40 | −29 | +4 | +31 | +30 |
| RCP 4.5 | 2070–2099 | +6.0 | +59 | +82 | +134 | +118 | +17 | −15 | −35 | −46 | −24 | +14 | +51 | +55 |
| RCP 8.5 | 2011–2040 | +0.9 | +21 | +22 | +39 | +34 | +10 | −9 | −22 | −28 | −16 | +1 | +15 | +24 |
| RCP 8.5 | 2041–2070 | +6.5 | +71 | +77 | +129 | +86 | +18 | −15 | −37 | −41 | −24 | +18 | +63 | +71 |
| RCP 8.5 | 2070–2099 | +11.5 | +177 | +245 | +330 | +149 | +8 | −40 | −59 | −56 | −39 | +22 | +119 | +166 |

- **More water in winter and early spring, less in summer.** By 2070–2099 under RCP 8.5 all six models give more flow in each of December to March at 71 or more of the 73 gauges, and less in July at 67 and in August at 64. In August 2011–2040 they already agree on less at 47 gauges under RCP 4.5 and 59 under RCP 8.5. Each percentage is of that month's own 1981–2010 flow, so a large one can be a small volume.
- **The year's flow rises a little, and the models often disagree on its sign.** All six agree at 17 to 22 of the 73 gauges in the last period and under RCP 8.5 in 2041–2070, and at 7 or fewer in the other three cases. The gap between the lowest and highest model at a gauge has a median of 14 to 30 points.
- **Over all segments the rise is larger:** the median segment gains 19.1 % by 2070–2099 under RCP 8.5 and 10.2 % under RCP 4.5, where the median gauge gains 11.5 % and 6.0 %.
- **The pathways do not separate in 2011–2040.** RCP 8.5's change is then the smaller one (+1.9 % on the median segment, against +3.7 %), a difference of under 2 points, where the gap between the lowest and highest model at a gauge has a median of 14 and 17.
- **More of the glacier-fed gauges fall than rise.** At the 11 gauges more than 5 % glacier the median change in the year's flow is below zero in every period and pathway, though 2 to 5 of them rise in each. Chilko River near Redstone (08MA001) falls under every model in every period and pathway, the six models' median by 10 to 28 %. The runs hold no glacier, so neither the melt a shrinking glacier adds nor its later loss is in these numbers. Whether that is why these gauges differ was not tested.

**Limits.**

- Rule 5 scored these runs' 1981–2010 flow. Nothing scores a change.
- Six models with one run each: their range is not a probability.
- The year 2070 is in both of the last two periods.
- 5,239 segments have part of their upstream area outside PCIC's cells, 12,248 are off their polygon's own line and carry that line's flow, and 102 have no value. The published tree leaves the last two out (below).

## The Fraser's tree: what is stored

`scripts/scenario_publish.R` writes the flows as a tree, `discharge_scenario/fwa/v1/segment_monthly` (#398, #406), from the accumulations above. It makes no accumulation and asks PCIC for nothing. The report is `data/checks/scenario_publish_20260717.txt`.

**Published 2026-12-31**, from wet f758cece with crate 0.29.0: 14 parts, 5.71 GB, tree parts md5 4f88e376ab5cdfda8d2044c4e1d20103. The manifest is `https://fresh-bc.data.a11s.one/discharge_scenario/fwa/v1/manifest.json` (the bucket's own address answers too: [`discharge_publish.md`](discharge_publish.md), "Where"); the prefix allows no listing, and a missing file answers 403. Every file's size and md5 were checked against the manifest by anonymous requests, which download none of it.

The stored form is the owner's, each point settled on 2026-12-31:

| question | answer |
|---|---|
| Where it lives | A tree of its own, beside the historical one (`discharge_publish.md`, "Scenarios: a tree of their own") |
| `scenario` | `rcp45` and `rcp85` |
| `source` | `pcic_gridded` |
| `period` | `1981-2010`, `2011-2040`, `2041-2070`, `2070-2099`; the year 2070 is in both of the last two |
| `forcing` and the default | Each of the six models, and `ensemble`, their median, which is the default. The median is taken of each month and of the year apart, so an ensemble row's twelve months need not add up to its year |
| Change | Not stored. A reader subtracts the same scenario and forcing's 1981–2010. The ensemble's medians subtracted are not the median of the models' changes (below) |
| A segment off its polygon's own line | No row (12,248 segments) |
| Part of the upstream area outside PCIC's cells | The covered part's depth over the whole upstream area, with `coverage` saying how much was covered |
| The Fraser's edge | A segment belongs where its polygon does |

**Counts.** Of the 1,012,101 segments with a polygon in the Fraser, 999,751 have rows: 12,248 are off their polygon's own line and 102 have no value. They lie in 69 watershed groups. Each has 13 rows a period, so a part holds 51,987,052 rows and the 14 parts 727,818,728.

**Two medians.** The change a reader gets by subtracting the ensemble's rows is not the median of the six models' own changes, which the table of changes above uses. For the year's flow in 2070–2099 against 1981–2010, over the 999,751 segments, the two differ by a median of 1.9 points under RCP 4.5 and 2.4 under RCP 8.5, by more than 5.9 and 8.4 at one segment in twenty, and by 20 and 24 at most. They have opposite signs at 34,618 segments and 23,118. For a change, read the six models and take the median last.

**The edge.** Three routed segments have a polygon on one side of the Fraser's divide and a PCIC outlet on the other: 831798080 (watershed group TAKL, a coast outlet), 832673613 (FRCN, a Columbia outlet) and 868144510 (SKGT, a Fraser outlet). All three are off their polygon's own line, so none has a scenario flow, here or in a routed half that keeps the same rule.

**How it is read.** `wet_segment_monthly(NULL, segments, scenario = "rcp45", period = "2041-2070")` returns the default; `forcing = "CanESM2"` a model; `wet_db_load()` loads one pathway, with `forcing` to choose the models. The historical tree reads as it did, but for one case: a table loaded for some watershed groups, asked for a scenario it does not hold, stops instead of giving missing values.

**How it is checked.** Each part is read back from disk and held to the accumulation it came from and to the area rule restated by other SQL, with the polygons' areas read from the water balance's province run. The ensemble is worked out again from the model parts in duckdb. The 73 gauges of rule 5, read through `wet_segment_monthly()`, must give the scenario report's flows and changes as printed. Five faults put in on purpose (a segment dropped, a value moved by one part in a billion, two periods' labels swapped, a second default, a wrong watershed group) are each seen by the check that names it.

**What is left** is the coast, Columbia and Peace from the routed CMIP6 runs, with the check of how the two generations differ where they meet (#399). Until it has run, how the Fraser's flows meet those of the basins around it is unchecked, and the tree's description says so.

## The readers this needed

`wet_runoff_monthly()` and `wet_pcic_monthly()` give a gridded run's mean monthly totals, the twelve summing to `wet_pcic_annual()`'s. `wet_pcic_fetch()` now reads its HTTP status (it waits on 429 and 503, stops on anything but 200), sends a user agent naming wet, and refuses a download whose days are not the ones asked for, which covers a run on a 360-day calendar; PCIC's HadGEM2-ES and CanESM2 RCP 8.5 files read on the standard calendar (`pcic_hydrology.md`).

## Wrong turns

- This file, `pcic_channel_scale.md` and `water_balance_method.md` said until 2026-12-25 that CNRM-ESM2-1 has series at outlets where PNWNAmet has none, and rule 4's registered text says it still. That misread fwapg's note, which says 3 of PNWNAmet's 28 empty outlets were tried for that model and were empty too, and the other 25 were not tried. Rule 4's listings show all 28 empty.
- The coverage map's first render sorted both legends alphabetically and left the rivers, the most prominent lines, out of the legend; caught by the self-review at the published width.
- A tracked report printed this machine's absolute paths before its tracked run; caught before the commit, and the reports name paths under the data root instead.
