# Backlog move 34: diagnostics and article bundles on the blended build (#291)

## Outcome

The diagnostics that `research/` cites, the article bundles, the Gosnell site reports and the group rebuild reports now read the refit with the zone adjustment blended across zone lines (province run `042b51cc4a`, 20 km band) and its live build (wet a1f0a66c, parts digest `7282f2f3…`). It covers batches 39 (#285) and 40 (#284) in one PR.

Two registered checks needed dated amendments, because their stop conditions name the stated baselines of one fit: the small-basin check (Amendment 4) and the licensed-use check (Amendment 2). Each states its baselines by province run, reproduces its tracked report on run `768876badf`, and ran twice on the refit with byte-identical output. `scripts/wb_share_snow.R` stays as #16's record, since the held-out shares are identical on both fits. The segment-discharge article now checks the gate's headwater arm, and its bundle records the gate's four MAEs and the band width.

What was learned:

- A data script that runs an article's committed recipe forces the order: commit the article first, then build the bundles.
- Report-writing scripts guarded by an uncommitted-tree check need a commit between each step.
- Five review rounds found only prose defects, every one a figure or provenance label left from the fit before blending, edited where a change was remembered rather than re-derived from the rerun report. The loop ended by enumerating every claim the branch's prose makes.

Split out: #334 (wording in hashed files, for the next province run) and #335 (station regulation statuses). #297 owns the runoff products report. Findings went to `research/monthly_error.md`, `water_balance_method.md`, `wally.md`, `segment_group.md`, `pcic_scenarios.md`, `pcic_channel_scale.md`, `chinook_sites.md`, `discharge_publish.md` and `runoff_products.md`.

## Measurement

- **Routed PCIC closer than the balance:** at 176 of 283 gauges (170 before).
- **Held-out annual MAE:** 27.3 % on the 283 gauges (27.2 % before), 27.5 % on all 315 (unchanged).
- **Gate:** kept by its headwater arm. Headwater gauges: adjusted 30.57 %, raw 30.69 %. Nested gauges: adjusted 17.80 %, raw 21.52 %.
- **Province pick:** routed PCIC on 3,219,925 segments, 66 % (3,213,337 and 65 % before).
- **Small basins:** the adjusted median is +16.5 % under 100 km² and −6.4 % above (+14.3 % and −6.7 % before). The contrast is +22.9 points, and the verdicts are unchanged.
- **Licensed use:** baselines 43.5 % in the dry zones and 93.7 % in zone 24; the verdict is still "not gauge side". Licensed use falls at least an order of magnitude short at every zone-24 gauge (Hedley Creek about 23×). The research note had said "two orders" before this branch.
- **WALLY:** province R² 88 % and RMSE 11.9 l/s/km² (87 % and 12.5 before); median RMSE over STEYX 2.09 (2.16 before).
- **Rebuilds:**
  - BULK and SALR resampled `identical()`, 0 differing rows; maximum difference 1.02e-12 and 9.24e-14.
  - The deliberate MORR drop differs at 3,341 watershed and 4,693 segment rows, by up to 340 m³/s.
  - BULK from the published `fit/`: 0 differing.
- **Article:** the rendered text diff shows only the intended edits and moved numbers; about 1,799 words against the 2,000 cap.
- **Tests:** `devtools::test()` passed 805, failed 0, skipped 5. The five are `wet_station_snap`'s live tests on a database without `fwa_indexpoint()`.

## Evidence

`data/logs/291/` (run logs, gitignored; moved to the main checkout after the merge), `data/logs/157/segment_group_BULK_drop-MORR_20260717.txt`, and the reports under `data/checks/` this branch committed.

## Owed

- [ ] On the bundle machine: set the old run aside in the shared `data/wb` as `_pre267/768876badf`, as #297's body expects, and move this worktree's `042b51cc4a` bundle in, once no session there is reading the old one. Copy back the refreshed `wb_term`, `gauge_div`, `departure` and `pcic_coverage` files without overwriting: the old `diagnose_20260717.rds`, `gauges_20260717.rds`, Gosnell series and coverage table go beside the run set aside. Move `data/logs/291/` into the main checkout before the worktree is removed, and remove Phase 5's second worktree
- [ ] On the machine with the full province run: remove this move's worktree. Move 28's own swap there is still owed and is not this move's

Closed by: the pull request for branch 291-backlog-move-34-diagnostics-and-article
