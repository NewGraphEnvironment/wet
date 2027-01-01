# Station snapping on the FWA: the river's own segment, and what the fork's migrations change

**Verified:** 2027-01-01 (the refit takes the moved snaps, #393); 2026-12-29 (the fork's three migrations), 2026-12-28 (the river's own segment and the lake flag) · **Issues:** #393; #127; #341 (#361, #345; #361 from #351) · **Produced by:** `scripts/station_snap_compare.R` → `data/checks/station_snap_compare_20260717.txt`; `scripts/station_snap_sweep.R` → `data/checks/station_snap_sweep_20260717.txt`, HYDAT 2026-07-17, the fwapg fork's `db/migrations/` at 7e4327b tried in rolled-back transactions; run log `data/logs/393/snap_sweep*` · **Status:** measured; the database the refit is made on has the three migrations since 2026-12-29 (#393). On 2027-01-01 it also took fwapg's later change to `fwa_locatealong()` and `fwa_slicewatershedatpoint()` (its version 202612291625); the live snap tests pass on it, and the sweep below was not run again, so its counts are the database's of 2026-12-29

## A river's gauge goes on the river's own segment

**29 of BC's 1,867 matched gauges move from a side channel or a short connector to the river beside it, 7 of them among the 453 the water balance uses or tests on** [M, `scripts/station_snap_compare.R` → `data/checks/station_snap_compare_20260717.txt`, every BC HYDAT gauge with a drainage area]. The snap picks a stream by its upstream area, and the watershed lookup gives a side channel or connector the river's polygon, so it carries the river's area and can win by a fraction of a per cent. The flow routed down it is not the river's: at Quesnel River near Quesnel (08KH006), 0.28 m³/s where the river's segment has 221.

- **The rule** (the owner, 2026-12-28). An accepted snap off its watershed's own line (`wet_own_line_sql`, the test the published `pick` uses) moves to the nearest segment on the own line of a watershed with the same watershed code, within 500 m of the gauge and with an upstream area within 2 % of the one it had, where that segment is accepted too. Without one it stays. The two limits are `wet_station_snap()`'s `river_dist` and `river_dev`.
- **Why it looks past the five candidates.** `fwa_indexpoint()` offers one point per stream, and at Quesnel the river's nearest segment has no lookup polygon, so the river is not a candidate at all.
- **Why 2 % and not the snap's 10 %.** At Wapiti River above Mistanusk Creek (07GC001) the river's own candidate is below the creek, with 9 % more area.
- **8 of the 37 stay.** At 08GE001 (Klinaklini's West Channel, a channel by name), 08MH028 and 08PA004 the river's nearest matching segment is 630 to 780 m away, and at 08MF047, 08MF064, 08NH064 and 08NM162 it is 1.5 to 2.7 km away; 08NH093 has none within 3 km.
- **Nothing else changes.** Every other gauge keeps its segment, watershed, area and acceptance, and no accepted gauge is refused.

**The lake flag of a refused snap is `NA`** (#345). It was computed for the refused stream, `TRUE` at 20 gauges and `FALSE` at 378. At an accepted gauge it is unchanged but for 08NM050, which is on the Okanagan River now and reads `TRUE`, below Okanagan Lake.

**What the moves reach.** Nothing published changed with the move itself; the fit took it at the refit on HYDAT 2026-10-19 (#393). At the seven the balance reaches, its published flow differs by at most 2.2 % between the two segments (10BC001), because it reaches a segment through the lookup polygon; routed PCIC's is not close (0.014 against 40.7 m³/s at 07GC001).

| reader | gauges that move | what follows |
|---|---|---|
| the balance's stations file and fit, and every report and bundle read from them | 08KG003, 08KH006, 08MH141, 10BB002, 10BC001 (calibration); 07GC001, 08BB001 (test) | **taken** by the refit on HYDAT 2026-10-19 (#393): its stations file holds these seven on the river, 08KD006 by the tie-break (below) and `NA` for `lake` at the refused snaps. Routed PCIC's mean error at the 290 gauges it covers goes from 23.1 % to 22.3 % with the calibration gauges' moves alone ([water_balance_method.md](water_balance_method.md)) |
| the whole-station temperature baseline's frame | 08KH006, 08MH141, 08NM050 | stays as it is (the owner, 2026-12-20). `scripts/temp_baseline_traits.R` stops where its snap differs from the stations file, so the frame could not be rebuilt before the refit; rebuilding it on the new stations file, and whether the three then move, is an issue of its own |
| the departure site and donor reports | 08KD003, 08KG003, 08KH006 (Naver), 08NB006 (Swift), 08EE002 (Maxan and Gosnell, where only the count of PCIC sub-basins read moves, by one); in the donor test the six whose watershed code changes, which is all it reads of a snap that stays accepted: 08KH006, 08MH141, 10BB002 and 10BC001, held out, and 08NB006 and 08NJ007, in the box pools; six more of its gauges move and keep their codes | rerun in #341 |
| the air temperature station check | the archive stations among the 29 | rerun in #341 |
| `scripts/channel_scale_pilot.R`, `scripts/channel_temp_compare.R`, `scripts/departure_pcic.R` | those of the stations file and the frame | records of their runs, not rerun |
| the station regulation table, the logger sites | none | they use the picker as it was before this change, under their own registered rules (`scripts/station_regulation_lib.R`) |
| the articles' maps | none | `vm_catchments()` takes the measure on the snapped segment itself, equal at every gauge drawn |

## What the fork's migrations change: the answer

The fwapg fork holds three migrations, applied to the database the refit is made on (#393): `202610131654` (`fwa_watershedatmeasure()` stops reading hydrosheds and NHD outside BC), `202610240132` (`fwa_indexpoint()` breaks a tie between two segments of one stream) and `202611131236` (`fwa_named_streams` refilled). Together they move **one station's snap among the 490 swept: 08KD006** (Willow River above Hay Creek, a calibration station), from segment 703862843 to 703862887. Its fundamental watershed changes from 8483126 to 7713002 and its stored upstream area from 2,863.8 to 2,861.1 km². It is accepted either way. Every other station keeps its segment, watershed, area, acceptance and lake flag.

Two catchments that did not come back now do: 08KD006's, empty before, is 2,861.2 km² against HYDAT's 2,863, and 08LB050's (Mann Creek near Blackpool), an error before, is 287.5 km² on the same segment. The 482 that came back before are unchanged.

## What changes, by cause

| cause | where it shows | effect on wet |
|---|---|---|
| An exact tie between two segments of one stream now goes to the segment starting at the shared vertex; before, the query plan's row order decided | 76 tied streams at 64 stations, 36 of which now return the other segment. At 4 of them `fwa_locatealong()` could not place the old segment and measure. 3 ties are on the stream a station is snapped to. | 08KD006's snap moves. 08EC013 and 08LB050 are tied on their picked stream and already returned the segment the rule picks. |
| `fwa_watershedatmeasure()` no longer runs the border-crossing test that came before hydrosheds and NHD | 08LB050, where that test raised `line_interpolate_point: 2nd arg isn't within [0,1]` | Maps only (`scripts/vignette_map_lib.R`); 08LB050 is a test station. |
| The same change, for area outside BC | None of the 30 picked positions with an upstream border crossing changes area: this database holds the cross-border watershed polygons (2,053 of them), and its hydrosheds and NHD tables are empty | None. A database without those polygons would lose that area. |
| `fwa_named_streams` is refilled with merged lines | the same 11,681 rows by name, stream and group; 457,126 line parts become 24,797 | None: no wet code reads it. |

## What the migrations do not fix

- **110 of the 2,304 candidates** are still at a measure where `fwa_locatealong()` finds nothing. None is on the segment a station is snapped to. An earlier form of the tie-break, swept in October 2026 (md5 `98d84a33`), mended them by reading the measure from the geometry; the fork merged a smaller one that does not.
- **Six picked catchments:** no rows at 08DA011, 08HA066, 08HA067 and 08NE021 (test stations, their snaps refused) and at 08OA003 (calibration, accepted, 0.6 km²), and `more than one row returned by a subquery used as an expression` at 08HF011 (test, accepted, 25 km²). All six behave the same before. 07GC001 and 08MH141, on this list in October, come back since #341 moved them to their river's own segment.

wet's water balance does not cut catchments at the measure: it takes each gauge's fundamental watershed from the snap and sums upstream over FWA codes (`wet_upstream_sums()`). So these reach only a map, and no mapped station is among them.

## What the migrations mean for wet's outputs

A rerun of `scripts/wb_stations.R` on a migrated database changes 08KD006's `linear_feature_id`, `watershed_feature_id` and `upstream_area_km2`, beside the seven rows and 36 `lake` values the snap's own change moves (above). The refit takes both (#393). Before the tie-break, which segment of a tie came back depended on row order, so a stations file could differ between databases at a tie (`research/water_balance_method.md`, "Reproducing #15 and #18"); after it the rule decides.

## How it is checked

`scripts/station_snap_sweep.R` sweeps once on the database as it is and once with the two function migrations applied together by `wet:::wet_pg_trial()`, each on its own connection, and tries the table's refill apart, because it locks the table until its transaction ends. After the rollbacks another connection confirms that every function has the definition it had, compared by signature and md5: the arguments do not tell the two versions apart.

The live tests in `tests/testthat/test-wet_station_snap.R` pin 08KD006, 07EA001 (a tie on a candidate stream) and 08LB050. The helper asks the function itself whether it breaks ties, at 25 joints of the Willow River: the upper segment came back at 13 before and at 25 under the trial. The tests skip on a database without the migrations and run against them under `WET_FWAPG_TRIAL`. Under `WET_FWAPG_CURRENT=true` they fail instead of skipping, and a gate test reads the database's committed state, so a trial cannot satisfy it.
