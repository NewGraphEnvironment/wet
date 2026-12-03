# Findings — Backlog move 32: Catchment traits per segment (#270)

## Issue context

### #270, the move

**If we do it:** a model fitted at stations can be run at every reach, because the traits it reads and the point it predicts at exist there, computed one way. **If we never do:** a prediction away from the stations has nothing to read, and each attempt computes the traits its own way.

Order: `planning/backlog.md`, move 32. Run `/planning-init <this issue>`: one phase, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 32, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 37: catchment traits per segment

**Why here:** the station recipe of the whole-station baseline (`scripts/temp_baseline_traits.R`) run once over every segment of the main-flow tree, with the prediction point, checked at every station of the holdout frame and published as wet's per-segment products are. It reads the province run's upstream means, so it runs where the full province run is, on move 28's run if that has merged and the shipped run otherwise; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28.

**Touches:** a new `scripts/segment_traits.R`, `inst/receipt/`, `research/temperature_network_model.md`, and the reader, the catalog and loader changes and the check report a new published tree needs (named at the plan gate)

**Decided at the gate:** stored data, the owner's: the dataset's ID, keys and schema, with crate's open rename of its source family in view; the point a prediction is made at (the segment's downstream end or its midpoint); whether the station recipe in `scripts/temp_baseline_traits.R` is called as it stands or made a shared function, which would clash with move 31.

| issue | title |
|---|---|
| #249 | Catchment traits and a prediction point for every stream segment |


### #249, the member (batch 37)

**If we do it:** a model fitted at stations can be run at every reach, because the traits it reads and the point it predicts at exist there. **If we never do:** a prediction away from the stations has nothing to read, and each attempt computes the traits its own way.

## Problem

The whole-station baseline (#213) computes eight catchment traits upstream of each temperature station: upstream means of elevation, easting, northing, the date half the snow has melted and peak snow water equivalent; log upstream area; and glacier cover and lake and reservoir cover as shares of upstream area (`scripts/temp_baseline_traits.R`). Any model that predicts from traits, the baseline's regression or a network model with traits as fixed effects, needs the same eight at every segment it predicts. And a network model fitted with SSN2 predicts at prediction sites, one per segment. Neither exists per segment, and no issue builds them (`research/temperature_network_model.md`, "What we can bring").

## Proposed approach

- **One row per segment of the main-flow tree,** keyed on `linear_feature_id`: the eight traits, computed upstream of the segment's downstream end by the station recipe (the province run's upstream means for the five averaged traits, accumulated area, the glacier and lake queries), and the point a prediction is made at, with its rule stated (the segment's downstream end or its midpoint; #216 uses the midpoint for air).
- **The same recipe as at the stations, shown to be:** at every station of the holdout frame, the segment's traits equal the frame's.
- **Coverage stated:** segments whose basin runs outside BC or off the trait grids are listed with their share, as the frame lists its dropped stations, not dropped silently.
- **Published as wet's per-segment products are:** parquet parts under a manifest; the dataset ID is set in this issue's plan.

## Out of scope

- New traits, or a choice among them: the eight are the baseline's.
- Prediction itself.

## Done when

- Every segment of the main-flow tree has a row, or is listed with the reason it has none, with counts.
- At every station of the holdout frame the traits match the frame's, in a check report under `data/checks/`.
- The published parts load by segment id for any watershed group.

Relates to #217, #213, #223, #214


## The tree and the lookup, measured 2026-12-03

On a local fwapg holding the main-flow tree (`whse_basemapping.fwa_stream_networks_mainflow_tree`, 4,510,368 rows in 246 watershed groups, every one of them in `fwa_stream_networks_sp`). One query, a join of the tree to the stream table, `fwa_streams_watersheds_lut` and `fwa_watersheds_poly`, grouped; it ran in 17 s. `own line` is `routed_own_line_sql` (`scripts/pcic_routed_lib.R`): the segment's blue line is its watershed key and its watershed code is the polygon's.

| tree `source` | lookup row | own line | no local code | segments |
|---|---|---|---|---|
| followed | no | no | no | 4 |
| followed | yes | no | no | 173 |
| mainflow | no | no | no | 2,243 |
| mainflow | no | no | yes | 110 |
| mainflow | yes | no | no | 7,598 |
| mainflow | yes | yes | no | 4,441,793 |
| reattached | no | no | no | 584 |
| reattached | yes | no | no | 57,863 |

So 4,441,793 (98.48 %) would read their own polygon's traits, 65,634 another line's, and 2,941 have no polygon. `fwa_watersheds_poly` holds 3,245,453 polygons. The tree table's columns are `linear_feature_id`, `watershed_group_code`, `blue_line_key`, `source`, `upstream_area_ha`; the fork's schema also holds `fwapg.mainflow_tree_area_polygons` (each polygon given to one tree segment), the basis of the alternative not taken.

## The station recipe, as read

- `wet_station_snap()` joins the snapped segment to `fwa_streams_watersheds_lut` for `watershed_feature_id` and takes `wscode` and `localcode` from that polygon.
- `scripts/temp_baseline_traits.R` reads `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, `bc_fraction`, `coverage`, `upstream_area_m2` at that polygon from the province run's `upstream/` files; `log_area` is `log10(upstream_area_m2 / 1e6)`; `glacier` and `lake_cover` are `sum(area of the cover in polygons upstream by wet:::wet_fwa_upstream()) / upstream_area_m2`, over cache rows with positive area and both codes present.
- Kept stations have `bc_fraction` and `coverage` of at least 0.95 and every trait present.
- The glacier query, its table check and cache key are `scripts/wb_small_basin.R`'s (`q_glacier`, `gl_table`, `gl_dir`, `gl_key`, `f_gl`); the lake query's are `scripts/temp_baseline_traits.R`'s (`q_lake`, `lk_table`, `lk_key`, `f_lk`). Both cache paths are built from `data/` literally.
- The frame: `frame_edfbc29809.rds`, 209 kept stations, run `768876badf`, caches `glacier_ws_a2874d628d.rds` and `lake_ws_37795e2f7b.rds` (`data/checks/temp_baseline_frame.txt`).

## What a published tree needs, as read from the air tree

- `wet:::wet_id_check()`: a tree ID matches `^[a-z][a-z_]*/[a-z][a-z0-9]*/v[0-9]+$`.
- `wet:::wet_part_parse()`: a part key is `<word>_<word>/scenario=<v>/forcing=<v>/source=<word>_<word>/part-<alphanumeric>.parquet`.
- `wet:::wet_dataset_table()`: `<variable>/<network>/v<n>/<word>_<word>` gives schema `<variable>` and table `<network>_v<n>_<word>_<word>`.
- `wet:::wet_timebase()` stops on any last word but `monthly` or `daily`; `wet_db_load()` refuses the air tree by its ID before that.
- `wet:::wet_receipt_write()` reads `inst/receipt/<id with / as _>.yaml` and computes the summary keys `parts` and `rows_<word>_<word>`.
- `wet:::wet_manifest_write()` names each dataset's schema at `crate/blob/v<version>/inst/extdata/schemas/nge/<dataset>.yaml`, so the source family's name is written into every manifest.
- `scripts/air_publish.R` fetches the schema at the installed crate's release tag and refuses a crate whose installed schema differs.
- Installed crate 0.23.0 holds `air_temperature/fwa/v1/{segment_cell,cell_daily}`, `discharge/fwa/v1/{segment_daily,segment_monthly,watershed_monthly}` and another package's `habitat/fwa/v1/segment`.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Smoke build, 2026-12-03 (a scratch copy with the released-schema check removed, on the unreleased crate branch; never published)

Run where the full province run is, log under `data/logs/270/segment_traits_smoke_20261203.log`. Its report was left untracked in that worktree (`data/checks/segment_traits_768876badf.txt`): move it aside before the real BUILD, or the dirty guard refuses. Whole province in about 4 min. Tree: 246 parts, 4,907,441 rows, 326,710,568 bytes.

- frame check: 209 stations x 9 fields, differing 0, largest 1.09e-14 (3 frame stations `other_line`, 206 `own`)
- status recomputed apart: 4,907,441 rows, differing 0; pairwise cover: 15,084, differing 0, largest 1.15e-14; shared polygons: 3,047,592, differing 0; one segment per part: 246, differing 0
- all segments: no_watershed 369,217, other_line 96,431, partial 60,872, no_value 0, own 4,380,921; main-flow tree: 2,941 / 65,634 / 60,872 / 0 / 4,380,921; 94 polygons with cover above 1
- **FAIL 1, a bug in the report line:** the tree counts equal the measured 2,941 and 65,634, but `identical()` compares integer sums with doubles. Fix: `all(tree_have == tree_measured)`.
- **FAIL 2, open:** the midpoint by sf against the parts differs at 45 of 2,000 sampled segments, by up to 1.88e-5 degrees. A probe over BULK's first 3,000 segments found the Albers interpolation equal to 2.3e-10 m and the reprojection to 8.5e-14 degrees, so the gap lies elsewhere. Suspect: PostGIS's PROJ (7.2.1) and sf's (9.5.1) choosing different NAD83 to WGS 84 operations in some area. Next: list the 45 ids and groups, compare in BC Albers without the transform; if only the transform differs, check the point in Albers, or pin the pipeline.
