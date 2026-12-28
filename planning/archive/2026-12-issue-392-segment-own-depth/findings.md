# Findings — Backlog move 52: A segment's own depth of runoff, measured (#392)

## Issue context

**If we do it:** we know how far the published depth of runoff is from a segment's own, on the 53,833 segments partway up a river, and whether the flow there needs it. **If we never do:** that flow stands on an assumption nobody has measured.

Order: `planning/backlog.md`, move 52. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 52, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** move 50, ticked in `planning/backlog.md` first.

## Batch 66: A segment's own depth of runoff, measured

**Why here:** it needs no province run and nothing outside this file; its answer tells batch 67 which climate to fit 11 gauges on, and both batches whether their rebuild has a further issue to take in

#388 measures how far the balance's depth of runoff at a segment's polygon is from the segment's own, on the 53,833 main-flow
segments whose polygon is measured further down their river. Since move 50 the flow published there is the polygon's depth over the
segment's own area, which assumes the depth upstream is the same. The batch reports the difference by basin size and by
how far apart the two areas are. It changes nothing published: a yes to carrying the segment's own depth, with what that does to
`runoff_mm`, `coverage`, the monthly shares and the daily shape, is its own issue naming this move. The next pass places that issue
with or ahead of the first of batches 67 and 68 to rebuild the tables, so they are built once.

What the measurement meets, read for this pass. `fwapg.mainflow_tree_area_polygons` gives a polygon to one segment at most, so the
polygons above a segment come from walking `downstream_id` in `fwapg.mainflow_tree_area` upstream. 53,288 of its 3,245,453
polygons are given to no segment, and 1,116 count in part at other segments (`shared_ha`), so each walk is held to the
tree's own `upstream_area_ha` before a depth is worked out from it. The published build's `fit/`
holds the fit and every watershed group's sample of the layers it reads, so the measurement can run
from those and a database that holds the tree, with no province run. The tree gives a whole polygon to the highest segment
lying in it, and 812 of the segments take a share of a polygon by length, an estimate, so the report keeps those apart. The rule
that draws the sample of segments is written before any depth is read. The 11 accepted calibration gauges and two short-record
test gauges on these segments today are measured whether the sample draws them or not, since batch 67 needs them, and so is
segment 702643531, where move 44's recommended snap would put 08KH006. Split from move 50, so it joins a move
other than that one. Members: #388.

**Touches:** a new `scripts/segment_depth.R`, a new `scripts/segment_depth_lib.R`, a new `tests/testthat/test-segment_depth_lib.R`, a new `data/checks/segment_depth_20260717.txt`, `scripts/discharge_publish_own.R`, `research/discharge_publish.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's, twice): at the plan, before any depth is read, how large a difference is worth rebuilding the flow tables for;
once the numbers are in, whether the tables should carry the segment's own depth, shown with what that would change
in the published columns.

| issue | title |
|---|---|
| #388 | Water balance: a segment's own depth of runoff where its polygon is measured further down the river |


## Read while planning (2026-12-28; no depth was read)

- **The walk can cover the whole case.** `fwapg.mainflow_tree_area` (4,510,368 segments) and `mainflow_tree_area_polygons` (3,245,453 polygons, 53,288 of them, 842,833 ha, given to no segment) were read once, in about 60 s. Each tree segment is pointed at the nearest segment of the case at or below it by pointer jumping (11 rounds), local areas are summed there, and the sums are passed down the 4,151 levels among the case's segments in about 1 s. The result equals `upstream_area_ha` on all 53,833, largest difference 4.9e-15 relative.
- **Shares.** `local_area_ha` is a segment's polygons' `area_ha - shared_ha` plus its own rows of `fwapg.mainflow_tree_area_shares` (`share_ha`, 1,898 rows), to 2.3e-10 ha on every segment. 812 of the case hold such a share.
- **Polygon areas.** `area_ha` is `ST_Area(geom)` exactly in the two groups checked (BULK, SALR; 25,557 polygons), so the tree's hectares and the province run's areas are one measure.
- **Samples.** BULK's sample holds 20,970 polygons and all are in the tree's polygon table. The published `fit/` is `fits.rds` and 246 group samples, 1,462 MB, with `aet_cfu`, the monthly climate, `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, the zone shares, `cover` and `in_bc`. `shape_daily.rds` is not among them.
- **The fit.** Annual AET `cfu`, the zone adjustment kept, monthly shares and daily shape both `donor`, on the same five predictors. A donor within 1e-9 of the median distance is taken alone (`R/wet_donor_mean.R`), so a polygon at a calibration gauge publishes the gauge's own shares and a segment above it would not.
- **The control.** 20,371 of the case's 20,491 lookup polygons have a tree segment that carries the polygon's own codes; on 16,439 of them such a segment is also given that polygon by the lookup.
- **Cover above the segments** (samples' `cover` walked down the tree): none on 37 of the case, under 0.5 on 235, under 0.95 on 622. Every polygon walked has a row in its group's sample.
- **Sizes for the first question.** `data/checks/segment_lut_area.txt`: 20,497 of the case publish the balance by default, 33,314 routed PCIC, 22 neither; the area gap's quartiles are 3.2, 14.7 and 48.6 %. `data/checks/wb_validation_20260717.txt`: held-out mean absolute error 30.6 % on headwater gauges, 17.8 % on nested ones. The last build took about 7.3 hours and 45 minutes more to upload.

## Met while building (2026-12-28)

- **A forked child cannot use the database client on macOS.** `parallel::mcparallel()` around a query aborted R in the child, which took the parent's temporary directory with it. A new process (`callr::r_bg()`) reads the tree's tables beside the segments instead.
- **`arrow::open_dataset()` failed in the script** ("Attempted to register factory for scheme 'file'"), and reads the schema no better than `arrow::ParquetFileReader`, which the script uses.
- **ADMS and ATNA have no segment whose default is the balance,** so the trial counts none and gives no verdict.
- **Time.** On a busy machine: the reads by group 2 to 3 minutes, the sums above 73,977 segments 1 minute, the sums at the polygons by basin 24 minutes on two workers, the published rows 4 minutes, the rest 3.5 minutes. The first three sets are cached.
