# Findings — Backlog move 59: A stream network object for a region (#419)

## Issue context

**If we do it:** anyone fitting a stream temperature model starts from one file that holds the network, the stations and a place to predict at on every segment. **If we never do:** each builds their own, and no two are the same.

Order: `planning/backlog.md`, move 59. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 59, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 76: A stream network object for a region

**Why here:** the same library as the kriging's network, sourced and not edited, so it can run beside move 58

#412 builds one SSN object for a region: every segment of the main-flow tree, the stations on it, and a prediction site at each segment's
published midpoint. Whoever fits a network model of stream temperature then starts from a file, and everyone starts from the same one.

What the build meets, read for this pass.

- **The library is sourced, not edited.** `scripts/temp_kriging_network_lib.R` is in the kriging network's key, so an edit there stales the gauge scores. It
  takes the stations' paths to their outlets; a whole region needs every segment, which is new code beside it.
- **Size sets the region.** 49,076 lines took 34 minutes and 3.6 GB on a busy machine. The Bulkley's basin holds 52,293 segments and 11
  temperature stations, and has run clean through the network check, so it is close in size to what has been
  built. SSN2's distance matrices grow with the square of the sites, so what one model can hold in memory is measured and
  reported with the object.
- **65,634 of the tree's segments carry another stream's catchment traits,** side channels above all, flagged `other_line` in the published traits. Their
  prediction sites are kept and carry the flag, so a model can leave them out.
- **The fwapg fork has open work on the same files:** each watershed group's network, checked there, published on the public bucket,
  with no stations or prediction sites. The plan reads it first, so that the two do not publish one network in two forms.
- **What is checked:** additive function values against the whole tree's, distances against a walk by hand, flow connection against the
  tree, and the region built two times from scratch with the same result. How a region with more than one outlet is held is the plan's
  to propose; the kriging's network made each outlet a network of its own.
- **SSNbler is the fork's build,** as the kriging's network is: the released one reports false errors on these lines.

Split from move 23, so it joins a move other than that one. Members: #412.

**Touches:** a new `scripts/ssn_region.R`, a new `scripts/ssn_region_lib.R`, a new `tests/testthat/test-ssn_region_lib.R`, a new `data/checks/ssn_region.txt`, `tests/testthat/test-worker_exports.R`, `scripts/discharge_publish_own.R`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- Which region first? The Bulkley is the article's example and close in size to what has been built. A larger basin has more stations and may not
  fit in memory as one model.
- Is the object published, and from here or beside the network files the fwapg fork means to publish? A yes is an issue of its own, and this batch
  ends with the object built and checked. Once others build on a published file, its form is hard to change.

| issue | title |
|---|---|
| #412 | An SSN object per region, with a prediction site on every segment |


The issue has one comment, the claim notice; it asks for nothing. Its member #412 has no comment. #412's acceptance: one region built two times from scratch, identical, with a tracked report of its checks; and the row in `research/temperature_network_model.md` says what is in place.

## What the exploration found (2027-01-01)

### The kriging network's code, which the region's build stands beside

- `scripts/temp_kriging_network_lib.R` (287 lines) only defines and sources nothing. Reusable as it stands: `tkg_down()` (the row each row flows into, NA at an outlet and at a gap), `tkg_outlet()`, `tkg_afv()` (takes any table with `linear_feature_id`, `downstream_id` and `upstream_area_ha`, and counts each confluence's total over the whole tree), `tkg_distance()` and `tkg_connected()` (pairs of sites, a loop over pairs), `tkg_md5_text()`, `tkg_md5_files()`, `tkg_ssn_one_way()`, `tkg_ssn_files()`, `tkg_root()`.
- `tkg_subset(tree, at)` walks every site's path to its outlet, so handed a whole region it would follow the Bulkley's mouth down the Skeena to the sea. A region needs its own rule for where it ends: new code, `ssr_region()`.
- `tkg_distance()` matches paths pair by pair. Among 28 observation sites that is nothing; between 28 and 52,293 prediction sites it is 1.5 million path matches, so the region's walk goes down the tree once per observation site (`ssr_above()`), and is tested against `tkg_distance()` on a toy tree.
- `scripts/temp_kriging_network.R` holds, in the script and not the library, the rules the region's build restates: the read-only connection, the tree's md5 (`md5_bin()`), one single line per segment, a lower end within 1 mm of its node moved onto it, lines reversed to the direction of flow for SSNbler, a site kept 1 % off either end of its segment, `lines_to_lsn(use_parallel = TRUE, no_cores = 4)` (past 46,340 lines only the parallel path can run), the outlet and relationship checks, and the build into `<key>.part` moved into place after the checks.
- The network's key is over `tkg_network_files`, the two kriging network files. The region's build edits neither. Its own key includes `scripts/temp_kriging_network_lib.R` because it calls it.
- `data/checks/temp_kriging_network.txt`: network `8ea7af67e2`, network code `859c7e515ff4f4a5bb75c9424e395793`, SSNbler 1.1.2.9000 (`NewGraphEnvironment/SSNbler@1c49549`), SSN2 0.4.0; 49,076 lines, 44 outlets, 209 stations; additive function values within 1e-14 of the whole tree's and distances within 2e-12 of the walk by hand.

### The Bulkley, measured read-only in the database the kriging's network was built from

| what | value |
|---|---|
| main stem (`blue_line_key` 360873822) watershed code | `400.431358` |
| main-flow tree segments under it | 52,293 |
| of them with more than one line | 0 |
| watershed groups | BULK, KISP, MORR, ZYMO |
| of them in `fwapg.mainflow_tree_area` | 52,293 |
| with no downstream segment | 0 |
| whose downstream segment is outside the region | 1 (the mouth) |
| whose step to a downstream segment inside the region is not `node` | 0 |
| tree segments outside the region that flow into it | 0 |
| rows of `fwapg.mainflow_tree_area` | 4,510,368 |
| `downstream_method` over the whole tree | node 4,483,174; junction 93; line 4; none 27,097 |

`fwapg.mainflow_tree_area` holds `linear_feature_id`, `downstream_id`, `downstream_method`, `depth`, `local_area_ha`, `shared_area_ha`, `upstream_area_ha`. `whse_basemapping.fwa_stream_networks_mainflow_tree` holds `linear_feature_id`, `watershed_group_code`, `blue_line_key`, `source`, `upstream_area_ha`.

The fork's own check of the Bulkley (its README's table of subsets): 52,293 lines, SSNbler's parallel path, 21 minutes, 2.8 GB peak, 1 outlet, additive function values 1.9e-07 to 1.

### Sites in the Bulkley

- Gauges: the segment-temperature article's bundle (`inst/vignette-data/temperature_values.rds`, built at commit a7485a2d on HYDAT 2026-07-17) lists 11 temperature stations under the main stem, three of them first read in January 2025. That snap predates the snap's move of a gauge off its watershed's own line to the river, so a segment may differ today; the plan reports the bundle beside the build and holds nothing to it.
- Loggers: `inst/extdata/temp_loggers/ubr_20261204_placement.csv` places 17 of 18 Upper Bulkley sites on the main-flow tree (16 in BULK, the Morice at Walcott in MORR); the one not placed has no candidate on its named stream. Two logger sites share segment 17107483 (Buck Creek above and below Bessemer); segment 17094080 holds a gauge and a logger (Buck Creek at Houston), and so does 17093621 (the Bulkley near Houston). The kriging build refuses two stations on one segment; the region's must not.
- The pinned archive read is `water_2002_2025_20261203.rds` under `<WET_DATA_ROOT>/temp_fill/`, named by `fill_files()` in `scripts/temp_fill_validate.R`; `scripts/temp_baseline_traits.R` line 53 shows how it is taken with `tb_take()`.
- `wet_station_snap()` makes temporary tables, which a read-only session refuses (tried on 2027-01-01: "cannot execute CREATE TABLE in a read-only transaction"), so the snap takes a plain connection of its own, as `scripts/temp_baseline_traits.R` snaps.

### Prediction sites and the published midpoint

- `catchment/fwa/v1/segment_traits` carries `point_x`, `point_y` (degrees: half the segment's length in BC Albers, then the pinned no-shift step `trait_point_pipeline`), `watershed_group_code` and `trait_status`. `trait_check_points()` and `trait_point_tol` (1e-7 degrees) in `scripts/segment_traits_lib.R` are the catchment build's own check of a recomputed point; that file only defines.
- `scripts/segment_point_trees.R` (lines 26 to 47) shows how a live tree's parts digest is held to the "live parts md5" its tracked report names: the catchment tree's is `9e1dbd86c6d8a9e4d032401185249c1e` in `data/checks/segment_traits_768876badf.txt`.
- `wet_segment_traits(segments, groups)` reads the parts over HTTPS through duckdb and takes the groups that hold the segments.

### SSN2 and SSNbler, as installed

- `SSN2::ssn_create_distmat(ssn.object, predpts, overwrite, among_predpts, only_predpts)`; `SSNbler::ssn_assemble(edges, lsn_path, obs_sites, preds_list, ssn_path, import, check, afv_col, overwrite, verbose)`; `SSNbler::sites_to_lsn(sites, edges, snap_tolerance, save_local, lsn_path, file_name, overwrite, verbose)`.
- For `predpts = "preds", among_predpts = FALSE` SSN2 0.4.0 writes, per network, `distance/obs/dist.net<k>.RData`, `distance/preds/dist.net<k>.a.RData` and `distance/preds/dist.net<k>.b.RData`; `tkg_ssn_files()` hashes `distance/obs` alone.
- No node of the Bulkley takes more than two segments (18,949 with one inflow, 16,672 with two), so `ssn_assemble()`'s stop on a confluence of more than two edges does not fire.
- A matrix among 52,293 prediction sites is 52,293² × 8 bytes = 21.9 GB; between 28 observation sites and 52,293 prediction sites, 11.7 MB each way.
- The kriging's network directory is 156 MB on disk; its 3.6 GB was memory.

### The fwapg fork's open work on the same files

- Its open issue on publishing: each watershed group's SSNbler-ready network files (253 groups, about 9.8 GB), on the public bucket the per-segment trees are served from, with a manifest of sizes and md5s, pilot regions first (the Skeena and Bulkley groups). Edges only: no stations, no prediction sites. Last updated 2026-12-15; nothing uploaded.
- Its Nechako pilot (`extras/mainflow_tree/ssn/`) is the recipe the kriging's network follows: the sites' paths and the segments joining them, 5,455 lines of the basin's 209,531, eight outlets in the whole basin.
- One open pull request there changes the SSNbler check scripts' lock and exit handling, not the network or its files.

### Guards a new script meets

- `tests/testthat/test-publish_own.R` warns, and a discharge BUILD stops, on a file under `R/` or `scripts/` changed since the segment tables' commit that `scripts/discharge_publish_own.R` does not list and no table script reaches. The two new scripts go on the list. Seen and left alone: the kriging's six scripts are not on it either.
- `tests/testthat/test-worker_exports.R` counts each script's `clusterApplyLB()` calls; a script with none has no row.
- The installed wet where this was drafted is 0.15.1 against a released 0.18.1. Every script here loads the source tree.
