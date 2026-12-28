# PCIC's channel-scale output on the FWA

**Verified:** 2026-12-17 ("Water temperature at the stations", #240); 2026-12-15 (the balance at the six sites read from the blended build, #291; the report not rerun); 2026-11-23 · **Issues:** #9 (the pilot PCIC suggested), #168 (backlog move 6, which ran it), #240 and #219 (backlog move 24: water temperature at the stations); feeds #169 (move 7: #4 scenarios, #5 coverage) · **Produced by:** `scripts/channel_temp_compare.R` → `data/checks/channel_temp_compare.txt` for "Water temperature at the stations" (its own provenance there); otherwise `scripts/channel_scale_pilot.R` → `data/checks/channel_scale_pilot_20260717.txt`, HYDAT 2026-07-17, fwapg 5d50cc1's `pcic` schema, the published build then live (512 parts, parts digest d554e3aa…), hydromosaic's series fetched on 2026-11-23. The rules were registered in the script's header at 7d6c7b1 (01:46:50 UTC), before the first fetch the script logged (01:47:59 UTC); the listing probes made while planning read no flow value. Amendments made after the numbers were seen are listed in the script's header, below the rule block: rule 3's CMIP6 listing check (coded at first as all 9 GCMs at every outlet, which read the coast as having no CMIP6; the rule's words give the coast's verdict below), its reading at the scored gauges' outlets only, the site table's check, and the confluence rule's test, which turned out to fire mostly on ordinary confluences. Two runs from the cache gave a byte-identical report (`data/logs/168/`).

## Verdict

By the registered rules, move 7 builds:

| domain | gauges with an outlet | rule 1 (crosswalk) | rule 2 (CMIP6 historical) | CMIP6 GCMs | builds on |
|---|---|---|---|---|---|
| Fraser | 73 | 100 % pass | fail: median 0.082 of observed flow from PNWNAmet's | 9 | CMIP5 gridded |
| Coast | 74 | 100 % pass | pass: 0.026 | 8 (no TaiESM1) | CMIP6 routed through fwapg's crosswalk |
| Columbia | 70 | 100 % pass | pass: 0.037 | 9 | CMIP6 routed through fwapg's crosswalk |
| Peace | 27 | 100 % pass | pass: 0.019 | 9 | CMIP6 routed through fwapg's crosswalk |

- **The crosswalk reproduces PCIC.** At all 244 scored gauges whose segment holds a placed outlet, routed PCIC as published matches PCIC's own PNWNAmet outlet series over 1981–2010. Annual flow agrees within 1e-4 at 242 of them; the largest difference is 0.12 % (08LE031, where the two networks disagree above the outlet). This settles what `monthly_error.md`'s check 1 rested on: at those 244 gauges, the scores of routed PCIC are scores of PCIC's own outflow (at the other 39 scored gauges the segment holds no outlet, and routed flow is the outflow of the outlets above plus an area share of the sub-basin's remaining runoff, the arithmetic rule 1 checks at the headwater).
- **In the Fraser the CMIP6 runs' historical flow is not PNWNAmet's.** The median of the 9 GCMs' 1981–2010 annual flow runs a median 7.3 % of observed flow below PNWNAmet's at the Fraser gauges (the absolute difference's 90th percentile is 36 %), against 2.0 % on the coast, 3.3 % in the Columbia and 1.5 % above in the Peace. The seasonal shape holds better: share NSE drops 0.036 against PNWNAmet's in the Fraser, inside rule 2's 0.05.
- **This pilot left the Fraser's fallback unscored.** Rule 3 sends the Fraser to CMIP5 gridded, which this pilot did not fetch (decision 3). Move 7 (#169) registered that score as its rule 5, and it passed when run on 2026-12-25 (`pcic_scenarios.md`).

## What the product is

- The portal (`services.pacificclimate.org/chyp`) reads PCIC's `bbox-server` collections, keyed on PCIC's sub-basin outlets (`subid`). Its code names no hydromosaic path, series variable or CSV download, so the identity of the portal's product and hydromosaic rests on the shared `subid` network, runs and variables, not on a traced download.
- hydromosaic (`/hydromosaic` on `services.` and `beehive.pacificclimate.org`) serves daily streamflow, water temperature and saturated dissolved oxygen at those outlets: PNWNAmet, 1950–2012, and 9 MBCn-corrected CMIP6 GCMs under `historical, ssp245` and `historical, ssp585`, 1950–2100, all on the standard calendar.
- fwapg's crosswalk (`extras/pcic_crosswalk`) places those outlets on the FWA, and wet publishes its PNWNAmet run as routed PCIC. Scaling PCIC's output to the whole network, #9's question, is already done for the PNWNAmet run; for a CMIP6 run it is the same job with `MODEL` and `SCENARIO` set.
- hydromosaic lists CMIP6 streamflow at every scored outlet in the Peace and Columbia, where PCIC's July 2026 correspondence said those domains were still to be added. Whether those series are the released product or an earlier run is PCIC's to say.
- On the coast TaiESM1 has no series at any of the 74 outlets scored; the other 8 GCMs are complete.
- The historical half of each SSP's series is its own: `historical, ssp585` differs from `historical, ssp245` before 2015 (by up to 720 m³/s on a day at the six sites), though their 1981–2010 annual flows agree within about 3.5 % at the six sites. Why is PCIC's to say (correcting each scenario on its own with MBCn would do it); either way a change signal is taken against the same scenario's 1981–2010.

## The six sites

All in the Fraser. The headwater and the confluence were chosen by rules registered with the others; the confluence's segment turned out to be that of a scored gauge, 08MB006 Big Creek above Groundhog Creek.

| site | station | area km² | HYDAT | PCIC raw | routed published | balance published | wet's accumulation |
|---|---|---|---|---|---|---|---|
| headwater (SALR, interior) | – | 10.0 | – | 0.08 (rebuilt) | 0.08 | 0.13 | 0.10 |
| Salmon River near Prince George | 08KC001 | 4,227.5 | 27.41 | 24.11 | 24.11 | 33.60 | 20.45 |
| Quesnel River at Likely (lake outlet) | 08KH001 | 5,963.1 | 129.61 | 127.18 | 127.18 | 104.99 | 134.18 |
| confluence (BIGC) | 08MB006 | 1,019.0 | 6.04 | 6.92 | 6.92 | 9.13 | 7.23 |
| Fraser River at Hope (regulated) | 08MF005 | 216,659.4 | 2,663.59 | 2,590.73 | 2,591.08 | 2,701.66 | 2,476.28 |
| Lillooet River near Pemberton (glacier) | 08MG005 | 2,076.2 | 122.10 | 116.29 | 116.29 | 86.95 | 99.58 |

Annual flow, 1981–2010, m³/s. "balance published" is the build the pilot read (parts digest d554e3aa…), before the zone adjustment was blended across zone lines. Since the blended build of 2026-12-15 it reads 0.13, 33.85, 105.00, 9.32, 2,671.77 and 88.43 in the order above (read on 2026-12-15, #291, and the same on the build of 2026-12-27); routed is unchanged, and no rule reads the balance. "wet's accumulation" is PCIC's gridded PNWNAmet runoff plus baseflow accumulated over FWA watersheds (centroid sampling, accumulated area), unrouted.

- At every site rule 1 holds: at an outlet's own segment the published flow is PCIC's series; at the interior headwater it is rebuilt exactly from the raw series of the outlets around it and the segment's area share (0.361).
- At Hope the networks disagree above the outlet and routed reads 0.014 % above PCIC's own. PCIC sits 2.7 % below HYDAT there, despite the regulated record.
- The confluence rule took fwapg's own test for a tributary's flow landing on the segment above its junction. The test fires at 110 Fraser junctions, but at 96 of them the step is another line joining at the upper segment's top, an ordinary confluence whose flow steps up where it should. The pick is one: Big Creek's segment at 08MB006, where a creek joining at its top carries the step. So the site shows an ordinary confluence, not the mismatch it was meant to show, and its published flow is the outlet's series. The same reading inflates the count fwapg's `sql/qa.sql` holds under 1,000.

## Change signals and water temperature

Reported, deciding nothing (`data/checks/channel_scale_pilot_20260717.txt` has every GCM).

- The headwater's series are its sub-basin outlet's (3.69 m³/s, against the segment's 0.08), so its change signals and water temperature describe that larger catchment.
- Median annual change over the 9 GCMs, 2070–2099 against 1981–2010: from −0.2 % (Quesnel, SSP2-4.5) to +19.8 % (Salmon, SSP5-8.5); every site shows more flow in March and April and less in July to September.
- PNWNAmet water temperature at the six outlets peaks at 12.7 °C (the confluence) to 26.7 °C (Salmon) in August. Of the five gauged sites, water-temp-bc has daily means on the same days only at Hope, 409 days in 2002–2012: PCIC runs 0.50 °C warm, RMSE 3.06 °C. The section below scores it at every frame station it reaches.

## Water temperature at the stations

**Verified:** 2026-12-17 · **Issues:** #240, #219 · **Produced by:** `scripts/channel_temp_compare.R` → `data/checks/channel_temp_compare.txt`, under the rule registered alone in `scripts/channel_temp_rule.R` at 80e61738 (07:20 UTC) before any PCIC water temperature at a frame station was read for it; first request 13:29 UTC; thresholds the owner's. Series downloaded from `services.pacificclimate.org/hydromosaic` on 2026-12-17, cited as "Terms" in `research/pcic_hydrology.md` records (Pacific Climate Impacts Consortium, University of Victoria; hydromosaic outlet series, VIC-GL and Raven's thermal wrapper).

PCIC's routed daily water temperature (`water_temp`) was read at the whole-station baseline's frame (`df0de9be8a`, #213): the 168 of its 209 stations whose segment holds a placed outlet, one outlet each. The 41 without one are 39 whose sub-basin's outlet sits on another segment (the nearest placed outlet downstream drains 0.99 to 1.98 times the station's area at 38 of them, and 870 times at 08DB013) and the two Liard stations, which PCIC does not cover. Every verdict reads HYDAT-natural stations; regulated ones are scored and printed apart, since PCIC's runs are naturalized.

| | the rule's statistic | verdict |
|---|---|---|
| Pool 1: PNWNAmet against the baseline, 2002–2012 | 18 station-years at 15 stations, 7 natural. GSDD mean absolute error by station on the natural ones: PNWNAmet 567.7 degC-days, the baseline (regression) 248.3 blocked and 260.7 leak-free | too few to tell (a verdict needs 10 natural stations) |
| Pool 2: 9 CMIP6 GCMs (`historical, ssp245`), each station's observed mean GSDD against the GCMs' means over the same truth years | 66 natural stations with 3 or more truth years: 0.091 inside the GCMs' range, median bias +147.7 degC-days | not close enough (too few stations inside the GCMs' range; the median bias is outside the band) |

- **Daily, pool 1.** PNWNAmet's RMSE on the baseline's days at the natural station-years is 3.46 °C (bias 0.03 °C), against the leak-free baseline's 1.83 °C on the same 1,917 days, both pooled over days. Over every day PNWNAmet and a natural station share, it is 2.82 °C (17 stations, 9,286 days, 2002–2012).
- **Pool 2 by GCM** (median over natural stations of the GCM's mean minus the observed mean): from +21.7 (NorESM2-LM) to +459.5 degC-days (TaiESM1); every GCM runs warm in degree days at the median station.
- **Pool 2 by domain** (median bias at natural stations, deciding nothing): coast −435.6 (35 stations), Fraser +446.3 (19), Peace −17.3 (6), Columbia −73.9 (5), Kettle +441.4 (1). The warm and cold domains partly cancel in the province-wide median, and the share inside is under 0.7 in every domain (at most 0.400, Columbia).
- **Regulated stations** (pool 2, 29): 0.207 inside, median bias −87.9 degC-days.
- **PCIC's time axes.** PNWNAmet's `water_temp` files count hours since 1950-01-01 in the Peace, Columbia, Kettle and Okanagan domains and days in the Fraser, and the coast file is labelled days while its values step by 24, so it counts hours; the coast outlets' listings carry the same end, 3461-12-25. The shared reader reads such a file as hours, holding it to the listing's start and count, and the report counts it (one file, 61 listings). A note to PCIC is drafted for the owner; nothing has been sent.
- **The rule's record.** Its "known before registration" list gives the baseline's daily RMSE as 1.94 °C in both pools; `data/checks/temp_baseline.txt` prints 1.94 blocked and 1.96 leak-free. Nothing in the rule reads it, and the rule file stays as registered.
- **Cost.** 225 requests (185 answered 200, 40 answered 422), 516.9 MiB, through the shared reader (`scripts/channel_scale_lib.R`), at least 10 s apart; 3 of the 200s were one Columbia batch's answers, discarded and asked again by a retry loop the reader no longer has. The answers are cached under `<data root>/channel_scale/listing/` and `bulk/`, and a rerun reads them with no request.

## Crosswalk flags

Share of PCIC's outlets by flag, from `pcic.fwa_crosswalk` (#9's "what share needs flags"):

| domain | outlets | placed | no candidate | no series | broken chain | demoted |
|---|---|---|---|---|---|---|
| Fraser | 12,387 | 98.7 % | 0.4 % | 0.0 % | 0.8 % | 0.1 % |
| Coast | 14,605 | 93.9 % | 5.5 % | 0.2 % | 0.3 % | 0.1 % |
| Columbia | 11,033 | 49.4 % | 47.8 % | 0.0 % | 2.8 % | 0.1 % |
| Peace | 10,691 | 63.2 % | 36.3 % | 0.0 % | 0.5 % | 0.0 % |

Almost all unplaced Columbia and Peace outlets are `no_candidate`: no usable FWA stream within 150 m. This pilot did not map where they are.

## What move 7 builds on

**Verified:** 2026-12-25 (both checks run, #241); 2026-11-25 (#169; `pcic_scenarios.md`).

- **First check:** what each CMIP6 run lacks against the crosswalk fwapg stores, which its job needs (it refuses a run whose crosswalk differs from the stored one). Move 7 registered it as rule 4, read from each outlet's listing; run on 2026-12-25 (#241), it finds 16 of the 18 runs matching the stored crosswalk and TaiESM1's two lacking the whole coast (`pcic_scenarios.md`).
- **Cost:** 2,194 CMIP6 outlet series took 798 MiB and 35 minutes of transfer here, one request at a time. At that pace a whole CMIP6 run (48,688 outlets with series) is about 17 GiB and 13 hours. fwapg's job fetches three batches at once, and its research puts a CMIP6 run's fetch at about 1.5 h.
- **The Fraser:** CMIP5 gridded by the rule, scored first against PNWNAmet at the same gauges: move 7's rule 5, whose PNWNAmet side reproduces this pilot's accumulation at four of its six Fraser sites; the CMIP5 score passed under both pathways on 2026-12-25 (`pcic_scenarios.md`).
- Done by hand in this pilot: starting the database and writing the site table. Everything else ran from the script.
