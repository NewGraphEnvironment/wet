# Findings — Backlog move 47: The catchment tree's manifest and catalogue checks exported, and segment area on double-line rivers (#366)

## Issue context

**If we do it:** a reader outside wet can name the catchment tree's manifest and check its parts through exported functions, so a change inside wet cannot break it unannounced; and the double-line river segments that take a river polygon's area from downstream of them are counted province-wide, with the owner deciding how they take their area in both trees that read the watershed lookup. **If we never do:** knowledge's low-flow script keeps reaching three internals through `wet:::`, and some double-line river segments keep an upstream area, and where the balance is the source a flow, taken from downstream of them, with nothing saying so.

Order: `planning/backlog.md`, move 47. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 59, 60. It waits on no move. Moves 44 and 45 wait on it: batch 60's count decides part of the snap's rule (move 44) and whether the baseline's frame changes (move 45). It shares `CLAUDE.md` with move 25, and whichever merges second brings main in; a republish of the discharge tables in this move, if the gate chooses it, also touches the PCIC coverage report move 25 reruns (batch 60).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 47, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 59: the catchment tree's manifest and the catalogue checks, exported

**Why here:** #363: a reader that checks the catchment tree's manifest before it reads (knowledge's segment low-flow script) reaches three internals through `wet:::`: `wet_traits_catalog_url`, the manifest's URL; `wet_catalog_verify()`, each part's size and ETag against the manifest's md5; and `wet_catalog_digest()`, the md5 of the sorted key and md5 lines. `wet_catalog()` is exported, and its default URL is the discharge tree's, so a caller names the catchment tree's manifest through an internal or by typing its URL, as `?wet_db_load`'s example does. The air tree's URL, `wet_air_catalog_url` in `R/wet_air_daily.R`, is internal in the same way, so the gate settles both trees' names together. The batch exports the three as they behave now (or gives `wet_catalog()` a way to name the tree), each with an example that runs and a place in the reference index, or says in the help that they stay internal. Both files are in the published trees' build checks (`R/wet_catalog.R` in the catchment and air trees' code lists, `R/wet_segment_traits.R` in the catchment tree's), so the edit lands before each of those two trees' next BUILD or reruns it. The discharge build's guard already counts other files changed since its tables were made, so the edit adds no rerun there. Once PR #337 merges, the edit to `R/wet_catalog.R` also stales #325's inputs cache, which `scripts/temp_flow_lib.R` keys on that file: any rerun of that chain comes after this batch, and whether it reruns stays batch 52's gate. The departure donor cache is keyed on every file under `R/`, and move 44, whose donor rerun builds it, waits on this move, so it is built once.

**Touches:** `R/wet_catalog.R`, `R/wet_segment_traits.R`, `NAMESPACE`, `man/wet_catalog.Rd`, `tests/testthat/test-wet_catalog.R`, `_pkgdown.yml`, and new help pages (named at the plan gate); only where the gate reaches it, `R/wet_air_daily.R`

**Decided at the gate (the owner's, since another repository reads them):** the URL and both helpers exported as they are, a promise to that reader that only a deprecation undoes; a way for `wet_catalog()` to name the tree in place of the URL; or all three left internal and said so, which exporting later undoes. Whether the air tree's URL is named the same way. Whether the edit waits for each tree's next BUILD or reruns them.

| issue | title |
|---|---|
| #363 | Export the catchment-tree manifest URL and the catalogue verify and digest helpers |

## Batch 60: segment area on double-line rivers

**Why here:** #364: along the upper Bulkley above the Morice, the catchment tree's upstream area does not grow steadily downstream. Measured by the sweep in the published BULK part: five double-line main-flow segments (17076630, 17077989, 17078112, 17077858, 17077857) read 1,103 km², among segments reading 1,050 to 1,056 below and 886 above, because the stream-to-watershed lookup gives them a river polygon of the Bulkley coded downstream of their own local code. The issue's four 886 km² segments are the river's own area there, so the outliers read high, not low, and a running maximum taken downstream would keep the wrong values. Every reader of the lookup meets the same polygon: the catchment traits; the discharge segment table (the balance, routed `runoff_mm`'s area, and `pick`); the daily table, the publish's value checks and the one-group rebuild, which each read it themselves, so a rule in the segment table's script alone fails the publish; the snap and the station regulation rule's copy of its picker; and the logger pool, which gives each logger site its polygon by it. The batch takes its list of readers from a search for the lookup's name, not from this text. The batch counts the case province-wide first (the segments, the area gap, and how many are a frame gauge's, a placed logger site's or an accepted snap's segment), then the owner decides how such a segment takes its area: from its own codes, from the fwapg fork's main-flow tree, or the lookup as it stands, documented; a change to the lookup itself is the fwapg fork's to make. A rule that changes a frame gauge's segment changes the baseline's frame, which move 45 scores on, and the snap's area rule (move 44's batch 56) reads this count: both moves wait on this one. An edit to `scripts/segment_traits_lib.R` stales both the catchment and the air trees' code lists. A rebuild of the catchment tree passes its own checks only on the province run the baseline's frame is on (`768876badf`; the shipped fit is on `042b51cc4a`, which differs from it in the zone shares alone): it is built where that run is still held, or the frame is first rebuilt on the shipped run, and the report then takes that run's name. Any change to the frame, by that rebuild or by a rule that changes a frame gauge's segment, reruns what batch 58 lists (the recovery, the baseline, the logger pool and the Bayesian alignment check) and needs a dated amendment to the logger pool's registered rule, which fixes the frame, so it is the owner's. A republish of the discharge tables leaves every output that read the build before it to be rerun or named as that build's record. The plan takes that list from two searches, not from this text: the scripts, articles and README that call `wet_catalog()`, `wet_catalog_digest()`, `vd_published()`, `wet_segment_monthly()` or `wet_segment_daily()`, or read the table loaded from the build in Postgres, and what reads the bundles they write under the vignette data folder, the README's figure among them. Move 25 reruns one of them, the PCIC coverage report, which refuses to run until the publish report on its branch is the live build's, so a republish here goes after move 25 merges, or move 25 brings it in first. A republish of the catchment or the air tree reruns `scripts/segment_point_trees.R`, which expects one catchment report under the checks folder, so a report under a new run's name replaces the old one.

**Touches:** `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `CLAUDE.md`, and a new measuring script with its report (named at the plan gate); only where the gate's choices reach them, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `data/checks/segment_traits_768876badf.txt` (or the report under the rebuilt run's name), `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, the files batch 58 lists for a frame change, the outputs those two searches find for a discharge republish, `data/checks/segment_point_trees.txt`, and the air tree's build report

**Decided at the gate (the owner's, once the count is in):** the area such a segment takes, shown with how many segments change and by how much; a rebuild of the catchment tree (and of the air tree, if `scripts/segment_traits_lib.R` changes) and of the discharge segment tables, monthly and daily, each overwriting a published tree in place, in this move, with the reruns a republish needs, or as its own issue; for the catchment tree, which province run it is built on, and so whether the frame is rebuilt first; a frame change, with the reruns and the amendment to the logger pool's rule it needs; a lookup defect reported to the fwapg fork.

| issue | title |
|---|---|
| #364 | Segment areas dip on four double-line river segments of the upper Bulkley |


## The count, measured while planning (2026-12-22)

Read-only, from fwapg (`fwa_stream_networks_sp`, `fwa_streams_watersheds_lut`, `fwa_watersheds_poly`, `fwa_stream_networks_mainflow_tree`) and the published parts (catchment tree built 2026-12-04T22:59:28Z, discharge tree built 2026-12-05T01:46:19Z). A probe, not the record: Phase 2's script is.

- 4,510,368 main-flow tree segments. The lookup's polygon equals the published `watershed_feature_id` on every one that has a polygon.
- On their polygon's own line: 4,387,945 with the same local code, **53,833 whose polygon is coded downstream of them**, 15 whose polygon is coded upstream. Off their line or with no polygon: 68,575 (65,634 and 2,941, the tracked report's counts).
- The 53,833 are 20,620 km in all 246 groups on 20,491 polygons; 52,280 read `own`, 1,553 `partial`.

| segments | n | km | >1 % | >5 % | >10 % | >25 % | >50 % | >100 % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| all in the case | 53,833 | 20,620 | 46,477 | 37,102 | 30,996 | 20,971 | 13,156 | 7,415 |
| double-line river (1250) | 8,457 | 2,569 | 4,095 | 1,681 | 968 | 440 | 168 | 48 |
| line through a lake or wetland (1200) | 6,197 | 1,238 | 5,826 | 4,952 | 4,283 | 3,123 | 2,244 | 1,547 |
| single line (1000) | 18,389 | 9,872 | 16,799 | 13,853 | 11,804 | 8,423 | 5,736 | 3,536 |
| wetland (1050) | 6,794 | 1,456 | 6,054 | 4,688 | 3,777 | 2,321 | 1,390 | 777 |
| other edge types | 13,996 | 5,484 | 13,703 | 11,928 | 10,164 | 6,664 | 3,618 | 1,507 |

The gap is the published area over the tree's, less one, in absolute value; 97 segments read low (under 0.99 of the tree's), the rest high or level.

- Control, segments whose codes match: 38,113 of 4,387,945 differ by more than 1 % and 19,611 by more than 5 %. The tree routes side channels and cut-offs that codes do not, so the tree is a different estimate there, not a correction. The rule touches the case only.
- Basins over 1,000 km² by the published area: 3,685 segments in the case, 441 more than 5 % off (3,600 and 371 by the tree's area, as the report sizes basins).

## Why it happens

The fork's `load/fwa_streams_watersheds_lut.sql` matches a segment to a polygon by both codes, then, where none matches, takes the polygon the segment's midpoint lies in. A polygon spanning several local codes carries its lowest, so segments above that code read the upstream area at the polygon's outlet.

## The candidate areas

- **The tree's `upstream_area_ha`** is itself a placement rule, with limits its own research file states: where a reach has no polygon of its own codes, the whole polygon goes to the highest segment lying in it, and 1,898 segments get a share by length, an estimate. How many are in the case is not counted yet. It is the area draining through the segment's downstream end along the tree. Positive on every segment in the case. The Bulkley five read 1,056.0 and 881.7 km², in line with their neighbours, against 1,103.4 published.
- **Own codes** (`FWA_Upstream` summed at the segment's codes, irregular pairs left out): 1,056.0 and 881.6 at three of the Bulkley five, but over the Skeena within 1 % of the tree on 37 % of 1,434 segments, and zero on 444. In one coast basin (920), within 1 % on 25 % of 295, zero on 122. Not usable as a rule.

## Checked against the fork's own count, and along the lines

- The fork's open issue on the lookup, and its research on the tree, give 71,402 tree segments on a polygon of their own stream at another local code. Reproduced exactly: 53,848 on their own line (the 53,833 and the 15) and 17,554 off it (17,481 reattached side channels, 73 followed).
- Places where area falls by more than 1 % going downstream, between neighbouring own-line main-flow segments: 4,053 on 2,485 lines as published; 1,773 on 1,345 lines with the tree's area on the case; none with the tree's area throughout. The Bulkley's line (360873822): 6, 0 and 0. So the rule mends the Bulkley. Place by place it mends 2,642 of the 4,053, leaves 1,411 and adds 362 where a segment with the tree's area meets one that keeps the published area (counted after review round 1).

## Flow on the affected segments

- 20,497 publish the balance as `pick` (7,858 km); 14,874 of them are more than 5 % off the tree's area, 8,472 more than 25 %.
- 22 have neither source.
- 33,314 publish routed PCIC, whose flow does not depend on this area; their `runoff_mm` does.
- At the balance scaled to the tree's area, 600 of the 2,246 segments whose routed flow was far below the balance would go back to routed, and 3 would go the other way.

## The readers the moves after this one wait on

- Frame gauges in the case, 5 of 209: 08JB002 (gap 0.06 %), 08LE020 (0.12 %), 08LF033 (0.01 %), 08NE039 (0.19 %), 08NL050 (0.16 %).
- Logger sites, 2 of 44 with a tree segment: NHG_01FW022 (0.13 %), NHG_01NE003 (5.2 %; 47.7 against 45.3 km²).
- Accepted calibration snaps, 11 of 336: 07FD004 is 6.3 % off, 08NP004 2.7 %, the other nine under 1 %. The accepted test stations are not counted yet.

## The count, by its script (2026-12-22)

`scripts/segment_lut_area.R` → `data/checks/segment_lut_area.txt`. It gives the probe's numbers above unchanged but one, the basins over 1,000 km², which the probe sized by the published area and the report by the tree's; none of decision 2's moved and nothing goes back to the owner. What it adds:

- **How the tree came by its area in the case** (the rule and the polygon are recorded per polygon, in `fwapg.mainflow_tree_area_polygons.method` and beside it): 37,135 segments hold no polygon and carry only what flows in from above, the Bulkley five among them; 15,687 were given the lookup's own polygon, moved up the line to the highest segment lying in it; 199 another polygon; 812 a share by length, an estimate; none a polygon of their own codes. Of the 812, 788 are published at more than double.
- **Where the polygon's code sits on the ground:** below the segment on its line for 52,764, above it for 578 on 256 lines, on no segment of the line for 491. On the 578 the FWA's local codes run out of order along the line, so "measured further down the river" is true by code and not by place; their gaps are small (quartiles −0.1 %, 0.2 %, 1.2 %) and they hold 55 of the 97 segments that read low.
- Accepted short-record test stations in the case: 2 of 117 (08DA009 0.6 %, 10BB001 0.1 %). Stations outside HYDAT with a regulation snap: 16 of 204, four of them over 5 % (08MB0001 27 %, 08LF0011 24 %, 08NK0012 8.5 %, 08NM0060 8.1 %).
- Tree segments by source: 4,451,744 main flow, 58,447 reattached, 177 followed.

## Who reads the lookup

From a search for its name in `R/`, `scripts/` and `data-raw/`, and one for scripts that take `watershed_feature_id` or the area from `wet_station_snap()`. "Counted" says whether the report counts what the rule would change there.

| reader | what it takes | under the rule | counted |
|---|---|---|---|
| `scripts/segment_traits.R`, `scripts/segment_traits_lib.R` | the polygon's traits and upstream area, for the catchment tree | `log_area` changes on the case; the build's checks (the frame's 209 stations, status restated from the lookup) must know the rule | yes, all of it |
| `scripts/segment_output.R`, `scripts/segment_daily_output.R` | the polygon's balance, and its area under routed PCIC's `runoff_mm` | the balance's flow, routed `runoff_mm` and 603 picks change | yes |
| `scripts/discharge_publish.R`, `scripts/segment_group.R` | the same join again, to check the written parts and to rebuild one group | the checks must make the area by the rule too, or they refuse the new rows | the same segments |
| `R/wet_station_snap.R` | each candidate's stored area, to choose the stream and accept the snap | nothing: the owner left the baseline and its snaps as they are | accepted snaps, by name; not whether another area would accept or choose differently |
| through the snap: `scripts/wb_stations.R`, `wb_output.R`, `temp_baseline_traits.R`, `departure_site.R`, `departure_site_snow.R`, `departure_snow_lib.R`, `departure_donors.R`, `departure_pcic.R`, `air_station_check.R`, `station_snap_sweep.R`, `vignette_map_lib.R`, `data-raw/chinook_sites_data.R`, `temperature_vignette_data.R` | the gauge's polygon, its upstream means or the ground above it | nothing | the frame, calibration and test gauges by name |
| `scripts/temp_baseline_loggers_lib.R`, `temp_baseline_loggers_rule.R` | a logger's polygon and upstream area | nothing (decision 4); two sites listed | yes, by name |
| `scripts/temp_baseline_own_line.R` | the segment's own-line test | nothing: a record of one frame | no |
| `scripts/station_regulation_lib.R` | its own copy of the snap, and the published `pick` flow at the segment | a station whose pick is the balance changes its shares with the flow: HRB2634 (1.6 %) and 08LG0013 (0.2 %) | yes, by name |
| `scripts/pcic_routed_compare.R`, `scripts/runoff_products_compare.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R` | the balance and routed PCIC at calibration gauges | the gauges' balance is the polygon's, so a rebuilt flow table no longer equals it at the 11 gauges in the case; the bundles' equality checks need the rule | yes, by name |
| `scripts/channel_scale_pilot.R`, `scripts/scenario_basis.R` | gauge polygons, and six worked sites | nothing: records of their runs; none of the six sites is in the case | gauges only |
| `scripts/mad_basin.R`, `scripts/mad_parity.R` | the join fwapg's own MAD uses | nothing: they reproduce fwapg's numbers | no |
| `scripts/departure_donors_rule.R`, `R/wet_source_pick.R` | named in a comment | nothing | no |

No wet code calls `fwa_upstreamtrace()` or `fwa_downstreamtrace()`, the two database functions that also read it.

## What constrains a rebuild

- The catchment build checks its traits at the frame's 209 stations against the frame, `log_area` within a relative 1e-12, so the tree's area at the five gauges fails that check unless the frame takes it too or the check names them.
- `log_area` is one trait of eight. The five means and the two covers stay the polygon's whatever the area rule, and cover is a share of the polygon's upstream area.
- The older province run, `768876badf`, is still held complete (24 basins). The full run behind the shipped fit, `042b51cc4a`, was looked for on 2026-12-22 and is not in any checkout that runs the province run: a flow rebuild makes it again first (`scripts/wb_province.R`) and holds it to the published `fit/` samples.
- `R/wet_catalog.R` is in the catchment and air trees' code lists and `R/wet_segment_traits.R` in the catchment tree's, so Phase 1 makes each tree's next upload need a BUILD. Both needed one already: since the live builds, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R` and `R/wet_db_load.R` changed in the catchment tree's list, the last two in the air tree's. Neither has an upload pending.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A gap table came out empty: the loop variable `g` was read as the column `g` inside `data.table` | Named the thresholds apart from any column |
