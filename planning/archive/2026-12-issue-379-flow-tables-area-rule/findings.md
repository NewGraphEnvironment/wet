# Findings — Backlog move 50: The flow tables on segments measured further down their river (#379)

## Issue context

**If we do it:** the water balance's flow on a segment partway up a river is the flow there, and routed PCIC's runoff there is over the area that flow drains. **If we never do:** 20,497 segments publish as their default a balance flow taken at the outlet of a polygon coded below them, 3,032 of them on an area more than double their own, with the documentation saying so.

Order: `planning/backlog.md`, move 50. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on move 49 (the catchment tree, whose gate settles whether a row says which area it carries) and on move 25 (whose coverage report this move reruns). It shares files with moves 44 and 45, `CLAUDE.md` among them, and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 50, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## What move 49 settled (2026-12-25, #378)

The owner's answers there hold for the flow tables too:

- **The row is marked by a column, `area_source`**, reading `polygon` or `mainflow_tree`, null where a segment has no polygon. The segment tables' schemas gain it in a crate release before the tables are made (crate 0.27.0 holds it for the catchment tree, optional, so earlier parts still conform). A table already loaded into Postgres is dropped and loaded again; `wet_db_load()` says so.
- **The rule covers all 53,833 segments**, the 362 new falls and the 812 estimates included, so the 600 and the 3 stand.
- **It is a correction inside `v1`**, not a `v2`: crate's note on dataset IDs says when a mended column stays in its version. `pick` keeps its name.
- **The catchment tree was uploaded when built**, so this work takes the note that the two trees differ out of `R/wet_segment_traits.R`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R` and `research/discharge_publish.md`. Its earlier parts are kept until these tables are done, then deleted.
- **The case is counted from the province run's areas**, not a published tree's, so `scripts/segment_lut_area.R` still counts what the flow tables do after either upload. It also checks the catchment tree's area against the rule.
- **The main-flow tree and the lookup are each named by an md5** (`sla_tree_sql`, `sla_lut_sql`, `sla_md5_all()` in `scripts/segment_lut_area_lib.R`). That lib is now in the catchment tree's code list as well, so an edit to it stales that tree's next upload.

## Batch 64: the flow tables on the same segments

**Why here:** #374 applies the same rule to the flow tables: the balance's flow at a segment in the case is taken over the main-flow tree's area, routed PCIC's `runoff_mm` is over that area too, and `pick` is made again. 20,497 segments publish the balance there, 14,874 of them on an area more than 5 % off; with the balance's depth of runoff kept, 600 would publish routed PCIC in its place and 3 the other way. It waits on move 49, whose gate settles whether a row says which area it carries and whose batch settles how the case is counted once the catchment tree has changed; and on move 25, whose coverage report refuses a live build other than the one its branch names and which edits the script this batch reruns. Two more of batch 63's answers carry over. If its tree was held, this batch uploads that tree before the flow tables, from a checkout where no file in `trait_code_files` has changed since its build, and takes that batch's steps after the upload; if it was uploaded, this batch takes the note that the trees differ out of both trees' help. And its answer on the 362 falls and the 812 areas sets which segments the rule covers here, and so the 600 and the 3.

What the build meets. The rebuilt province run holds no segment tables (move 48), so the monthly and the daily table are made first (13 minutes, then about 2.4 hours and 39 GB, by the zone-blending refit's record), with the rule in both. Four build and publish scripts make the lookup join themselves and all need the rule: `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, whose value checks remake the balance through the lookup, and `scripts/segment_group.R`. `scripts/segment_lut_area_lib.R` is on the list of files no segment table reads (`scripts/discharge_publish_own.R`), so a table script that sources it takes it off, or the list's test fails. The build and its receipt name the main-flow tree by its md5 and the lookup beside it, as batch 63's do. Where batch 63's answer marks the row, by a column or a status, or is a `v2`, the flow tables' schemas go in a crate release before the tables are made, since the build refuses a column or a schema the installed release does not hold. The watershed parts are per polygon and do not change: the batch shows it by comparing the 24 `watershed_monthly` parts' md5s with the live manifest's, since the build prints only a total.

After the upload, what read the build before it is rerun or kept as that build's record. The plan takes the list from three searches (what calls `wet_catalog()`, `wet_catalog_digest()`, `vd_published()` or a segment reader, or reads the table loaded in Postgres; what reads the bundles those write; and the prose that states the pick counts or what area `runoff_mm` is over), not from here. This pass's reading of them: the three bundles of the segment-discharge article, the article itself and the README's map; the Gosnell site's two departure reports and the comparison article's bundle; the coverage report, and its map, since the group table counts the picks; the network join; the group rebuild's three reports; the gauge comparison, which must equal the article's gauge table; and `data/checks/temp_baseline_own_line.txt`, `data/checks/wb_run_published_20260717.txt` and `data/checks/runoff_products_compare_20260717.txt`, which name the build or a bundle's md5 and can stay as records with that said. #374 expects the article's checks to meet the change at the gauges; read for this pass, they do not: they read only routed PCIC at the calibration gauges, whose flow does not use the area, and the published balance on three Bulkley segments, none in the case. The four scripts that work out routed PCIC's runoff at the gauges (`scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R` and the article's two data scripts) take the stations file's area, not the published `runoff_mm`, so its scores there stay as they are unless the plan changes that area, and then in all of them at once and before the tables are made: it would move 8 calibration gauges, 07FD004 the furthest, 6.3 %. `scripts/station_regulation.R` reads the build too, two of its stations in the case publishing the balance (HRB2634, 08LG0013): batch 51 reruns it and the station join in move 44, so this batch reruns them only if move 44 has merged first. PR #337's inputs read the published days, and its inputs cache is keyed on both segment readers' files, so if it has merged, this batch's help edits alone stale that cache, which move 45 reads, and its three reports: they are rerun or kept as its record, as batch 52's gate has it. Split from move 47, so it joins a move other than that one.

**Touches:** `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`, `inst/receipt/discharge_fwa_v1.yaml`, `scripts/segment_lut_area.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_lut_area.txt`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `man/figures/readme-pick.png`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_coverage.png`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `research/discharge_publish.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`; only if the row is marked or the answer is a `v2`, `tests/testthat/helper-discharge.R`, `DESCRIPTION` and what else names the tables' columns or dataset IDs, which the plan lists by a search; only if batch 63's tree was held, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_point_trees.txt`; only if it was uploaded first, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`; only if move 44 has merged first, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv` and `data/checks/station_hydat_join_20261028.txt`; only if PR #337 has merged, its three reports (`temp_flow_inputs`, `temp_flow_recover` and `temp_flow` under the checks folder)

**Decided at the gate:** the owner's: whether the balance keeps the polygon's depth of runoff over the new area, so its flow is today's scaled by area and 603 segments change their default source, or takes the segment's own depth, which nothing works out today, so it is new work with its own count; and the upload, which under batch 63's answer overwrites the published flows in place (undone only by building the old tables again) or lands beside them as a `v2`, with `pick` renamed `is_default` and the files that name the dataset IDs added to what this batch touches. Which older reports are rerun and which stay as the record of the build they read is the plan's.

| issue | title |
|---|---|
| #374 | Flow tables: give segments measured further down their river the main-flow tree's own area |

**Notes for the plan** (from the review of #377, not in `planning/backlog.md`): no existing guard catches one of the four scripts that work out routed runoff at the gauges being changed without the others. Taking the segment's own area at the 8 gauges moves routed PCIC's mean absolute error from 23.097 % to 23.145 %, and both print 23.1, the precision the bundle's guard compares at. Change the four together, or compare at more digits first.


## Read while planning (2026-12-26, at 6707a795)

### Where the tables take the area today

- `scripts/segment_output.R`: a balance row is its lookup polygon's row of the fit's `output/`, copied (`rows_b`, `bm$discharge_m3s`, `bm$runoff_mm`, `bm$coverage`); the area is the polygon's `upstream_area_m2` from the province run's `upstream/` (`s$area_m2`), used only for routed `runoff_mm` (`rows_r`), NA off the polygon's own line. `pick` is `wet_source_pick()` on annual flow. Its segment query already carries `own_line`; it carries no local code and nothing of the main-flow tree. Only a segment whose polygon is in a basin's output gets a row, so every row has a polygon.
- `scripts/segment_daily_output.R`: the balance's days are made per polygon (`q_day`) and reached through the lookup; `to_mm` is from the polygon's `upstream_area_m2` for both sources. Its guards run per polygon, before a segment is reached.
- `scripts/discharge_publish.R`: three column lists (`cols_seg`, `cols_day`, `cols_val`/`cols_dval`); "balance = fit output via lut" and "daily balance = output x shape via lut" remake the balance through the lookup at tolerance 0; the watershed parts are held to `output/` and the report prints their total only. The receipt's inputs are `province_run, fit, hydat_release, pcic_routed, pcic_routed_daily, fwapg`.
- `scripts/segment_group.R`: its own segment query and `wet_source_pick()` call, then balance rows copied from the polygon's.
- `scripts/segment_traits.R` and `scripts/segment_traits_lib.R` are the pattern: `q_seg` brings `sl`, `pl`, `poly_lower` and the tree's area; `trait_rows()` applies `sla_class()` and `sla_rule_area()` and refuses a segment in the case with no area above zero in the tree; `q_apart`, `trait_area_want()` and `trait_check_area()` restate the rule for the check; the tree's and the lookup's md5s are read by watershed group and rolled up by `sla_md5_all()`.
- `scripts/segment_lut_area.R`: its flow section reads the live monthly parts and scales the published balance flow by the two areas (`sla_picks()`) to count the picks that would change. After the upload the published flow is already scaled, so that section would scale it twice.

### What the build meets

- crate 0.27.0 holds `area_source` for the catchment tree only; `nge/discharge/fwa/v1/segment_monthly` and `segment_daily` have eight columns and no mark. `publish_part_prepare()` conforms every part to the installed schema.
- `wet_db_load()` already refuses a table whose columns are not the parts' and says to drop it and load again.
- `scripts/discharge_publish_own.R` lists `scripts/segment_lut_area_lib.R` among the files no segment table reads. That lib calls `wet_source_pick()` and `wet_md5_text()`.
- The live build: wet commit a1f0a66c, segment table built at 87aa0663, crate 0.24.0, arrow 25.0.1, duckdb 1.5.6, parts md5 `7282f2f303c3cdaa9e08cb494e5a7bd1`, 512 parts. Picked routed 3,219,925, picked balance 1,312,918, of 4,532,843 segments with a value.
- The count (`data/checks/segment_lut_area.txt`): in the case 20,497 segments publish the balance, 33,314 routed PCIC, 22 neither; 600 would publish routed PCIC and 3 would go the other way.
- The network join's tracked report reads a table loaded from a build of 2026-10-24, older than the live one, and has both parts.
- PR #337 is open. Move 44 (#341) has not merged. Moves 25 and 49 have.
- Installed first-party packages behind their releases that this work uses: `fresh` 0.63.1 (0.66.0 released), wet 0.7.3 (the branch is past 0.15.1).

### What reads the build

Callers of `wet_catalog()` with the discharge tree, `vd_published()`, a segment reader, or the loaded table, by search:

- rerun: `data-raw/segment_vignette_data.R`, `data-raw/segment_vignette_map.R`, `data-raw/monthly_vignette_data.R`, `data-raw/readme_figure.R` (reads the map bundle), `data-raw/chinook_sites_data.R`, `scripts/departure_site.R` (the ungauged site reads the published days at its mouth), `scripts/pcic_coverage.R` and its map, `scripts/discharge_network_join.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`
- move 44's unless it has merged: `scripts/station_regulation.R`
- records: `scripts/temp_baseline_own_line.R`, `scripts/wb_run_published.R`, `scripts/runoff_products_compare.R`, `scripts/channel_scale_pilot.R`
- other trees only (air or catchment): `scripts/air_point_compare.R`, `scripts/air_publish.R`, `scripts/air_station_check.R`, `scripts/segment_point_trees.R`, `scripts/segment_area_compare.R`, `scripts/segment_traits.R`
- `scripts/gauge_monthly_compare.R` and `scripts/pcic_routed_compare.R` read routed PCIC from the database and the held-out balance from the fit, over the stations file's area; neither reads the published balance at a gauge

Outside wet, a code search of the organisation finds the loaded table and the readers used in `knowledge` and `fresh`, and one more project's script calling the daily reader.

## Routed PCIC's flow does use the polygon's area (2026-12-26)

Found by the first review round of crate's schema change, and reproduced. The plan, `research/discharge_publish.md` and `data/checks/segment_lut_area.txt` say routed flow does not use the area. It does: between PCIC's outlets fwapg gives a segment the share `(A - sum(A upstream)) / A_local` of its sub-basin's local flow, `A` being the upstream area of the lookup's polygon (fwapg at 5d50cc1, `extras/pcic_crosswalk/sql/pcic_crosswalk07_segments.sql`). The days use the same shares. So on a segment in the case routed flow is, like the balance's, the flow at an outlet further down the river. Filed as NewGraphEnvironment/fwapg#68.

Measured on the 35,560 of the 53,833 segments that have routed weights (local database, read only):

| routed depth, mm a year | median | 95 % | 99 % | segments over 5,000 |
|---|---|---|---|---|
| over the polygon's area, as published | 529 | 3,354 | 5,054 | 386 |
| over the tree's area, as planned | 663 | 5,292 | 24,519 | 1,993 |
| flow and area both at the segment (estimate) | 556 | 3,491 | 5,477 | 519 |

- Published routed flow is over 5 % above the estimate at the segment on 20,961, over double it on 4,570, and over 5 % below on 387. The estimate moves the stored share by the difference of the two areas over the sub-basin's local area, clamped to 0-1.
- The default source: 600 to routed and 3 to the balance compares a scaled balance with an unscaled routed flow. With both at the segment it is 185 to routed and 263 to the balance.

## Errors that cost a retry

None yet.

## The two province runs' areas (2026-12-26)

`upstream_area_m2` is `identical()` on all 3,245,453 polygons between run `768876badf`, which the count reads, and the shipped run `042b51cc4a`, which the tables are made from, so the count's ratio check holds for both.

## Cut in review: how the default source is chosen in the case

The help of `wet_segment_monthly()` and the reports of `scripts/segment_output.R` and `scripts/segment_lut_area.R` each carried a sentence on it, found wrong in round 1 (it left out the segments that hold one of PCIC's outlets) and, reworded, in round 2 (it left out the segments with one source and those off their polygon's line). It is cut rather than worded a third time. The rule stands in `R/wet_source_pick.R`: every `pick` is as it was published before, made before the balance's flow is scaled.

## Planted faults in copies of the built parts (2026-12-27)

One fault at a time, put into rows read back from the built tree; no file was written. Monthly: drainage 700 (1,339,559 routed and 1,343,784 balance rows, 1,434 segments in the case). Daily: group BULK (10,963,505 rows of each source). "Compare" is `sfc_compare()` against the earlier build's part; the others are the BUILD's checks. As built, none is red.

| fault | red, monthly | red, daily |
|---|---|---|
| the mark swapped on a balance row, in the case or out of it | mark; compare mark | the same |
| the mark swapped on a routed row, in the case or out of it | mark; compare mark | the same |
| a balance flow scaled outside the case | depth, flow; compare flow | the same |
| a balance flow left unscaled inside it | depth, flow; compare flow | the same |
| a routed `runoff_mm` over the tree's area | depth; compare other | the same |
| a balance row missing | flow; compare one side, rows | the same |
| the pick made on the scaled flow | pick; compare other (42 segments) | no segment of the drainage would change |
| the class read the other way round | depth, mark, flow, pick; compare flow, mark | depth, mark, flow; compare flow, mark |

## The two builds, row by row (2026-12-27)

`data/checks/segment_flow_compare_20260717.txt`: 102,790,688 monthly and 2,886,046,240 daily rows paired, none in one build only; every column but `q_m3s` and `area_source` identical on every row, `pick` among them; no routed flow changed; 699,400 monthly and 19,637,000 daily balance rows scaled by the two areas' ratio. The 24 watershed parts and 247 fit files are byte for byte the earlier ones. From the local manifest, `scripts/segment_group.R BULK` gives 0 differing on every column and the count passes every check.

## The upper Bulkley on the live tree (2026-12-27)

Read through `wet_segment_traits()`, `wet_segment_monthly()` and a duckdb read of the live parts. The balance's mean annual flow over the segment's own area gives the row's `runoff_mm`, 143.974 mm, on all five; `area_source` reads `mainflow_tree` on the balance's rows and `polygon` on routed PCIC's, and routed PCIC is the default on each, as before.

| segment | area, km² | balance, m³/s | routed, m³/s |
|---|---|---|---|
| 17076630 | 1,056.0 | 4.818 | 5.686 |
| 17077857, 17077858, 17077989, 17078112 | 881.7 | 4.022 | 4.658 |

## What no md5 in the reports names (2026-12-26, from review)

Not faults in the build, which compares every value, but inputs a later reader could not tell had moved:

- Whether a segment outside the case is on its own line decides its `pick` and where routed `runoff_mm` is missing. No report or receipt carries an md5 of it; the case's own md5 covers the case alone.
- `scripts/segment_group.R` does not hold its database to the md5s of the main-flow tree and the lookup, though the manifest now carries both.
- The count (`scripts/segment_lut_area.R`) and the comparison of two builds do not check for a clean tree.

## What the readers of the build show (2026-12-27)

- The three bundles of the segment-discharge article and the comparison article's bundle are `identical()` to the committed ones in every value; only the build's names, dates and md5s moved, and the days and months remade from the fit now cover three gauges and twelve months, because the whole fit is at hand here. Both articles' text differs only in the `area_source` paragraph, the build, its date and that list of gauges.
- The province map's figure differs from the one rendered from `main` only in the order of its legend keys. Its map is the same pixel for pixel.
- The README's map, the gauge comparison and Gosnell's normals did not move.
- The loaded Postgres table holds 4,532,843 default rows, 20,497 of them marked `mainflow_tree`. `scripts/discharge_network_join.R` stopped on it, because a whole load's `subset` is missing and the report's table could not print a missing string: the branch that reads `discharge.wet_load` had never run. Fixed in the script.
- The three searches name no reader outside the plan's lists.
