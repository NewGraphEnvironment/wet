# Findings — Backlog move 28: Ship zone-line blending, the refit and republish (#266)

## Issue context

**If we do it:** the published balance loses its straight-edged steps where hydrologic zones meet, at no measured cost in accuracy at the gauges. **If we never do:** the balance keeps zone-line steps (a median 148 mm change in the adjustment between neighbouring cells across a line), and #44 stays open.

Order: `planning/backlog.md`, move 28. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 12 has merged: both edit `research/water_balance_method.md`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 28, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 32: ship zone-line blending, the refit and republish

**Why here:** #263 ships the candidate move 16 named under its registered rule (blending at a 20 km band). One province run (a new run key), one rescore of every AET variant, one refit, one set of outputs and segment tables and one publish carry it; #44 closes when the blended balance is published. The publish guard (`scripts/discharge_publish.R`) refuses a BUILD when any file under `R/` or `scripts/` outside the exclusions in `scripts/discharge_publish_own.R` has changed since the segment tables' commit. Rerunning every segment table clears that, but any move that merges between the tables and the BUILD and adds or edits such a file (moves 20, 26, 31 and 32 each would) means the tables are rebuilt again. Move 29 reads the fit this replaces and waits on it. Moves 31 and 32 read only trait layers of the province run, which are not zone layers, so they do not wait; once this has merged they run on its run.

**Touches:** `scripts/wb_province.R`, a new `R/wet_zone_soft.R`, `scripts/wb_zone_candidates_lib.R`, `scripts/wb_zone_candidates.R`, `tests/testthat/test-wb_zone_candidates_lib.R`, `scripts/wb_fit_accept.R`, `scripts/wb_fit_lib.R`, `scripts/discharge_publish.R`, `scripts/discharge_publish_own.R`, `README.md`, `research/discharge_publish.md`, `research/water_balance_method.md`, `research/wb_runoff_annual.png`, the refit chain's tracked reports under `data/checks/` (province run, AET comparison, pooled test, validation and the ten per-variant validation reports, daily shape, output, segment, daily segment and publish), and the segment, monthly and chinook sites bundles under `inst/vignette-data/`.

**Decided at the gate:** how a refit on the same HYDAT release is accepted (`scripts/wb_fit_accept.R` takes only a later release, and the candidates were scored under cfu alone); the band (20 km named, 5 and 10 km also passed); how move 16's registered record stays reproducible once `zc_zone_soft()` and `zc_zone_dist()` leave the library whose md5 keys its caches; the chinook sites bundle and site reports rebuilt on the new build or left on the old one; the upload is the owner's.

| issue | title |
|---|---|
| #263 | Ship zone-line blending at 20 km: refit and republish the balance (from move 16) |
| #44 | Blend the zone adjustment across hydrologic zone boundaries |


## Member issues, as read 2026-12-03

- #263 (open, no comments): the chain, the scores table of the five bands, its two gate decisions (how the refit is accepted; the band), and the note from the last segment rerun that a BUILD refuses the tables until they are rebuilt.
- #44 (open, no comments): the blending issue; scored by move 16, waits on #263; done when the map has no steps.

## What the exploration found

- Three places build zone cells: `scripts/wb_province.R:203-211`, its copy at `scripts/segment_group.R:249-275`, and the grid at `scripts/wb_output.R:122-131`. The issue lists the first only; the other two must change or the group rebuild and the map keep the indicator.
- The candidates computed shares per crop from an 8-byte distance raster made on the unmasked zone raster, then masked (`scripts/wb_zone_candidates.R:265-276`); a zone with weight in a crop but no cell in it keeps a column.
- `scripts/wb_zone_candidates_rule.R:14-15` ships nothing and leaves acceptance to this gate.
- `scripts/wb_fit_accept.R:39` refuses a same-release pair and would write over the 2026-07-17 acceptance record.
- `scripts/wb_pooled_test.R:33` runs once per fit and rewrites `pooled_variant.txt`, whose md5 is in the scoring md5 (`scripts/wb_score_md5.R:37-40`): a changed second line stales every variant.
- The tracked pooled-zone report names an older run (`962a9cc2c4`): it was carried across run keys before. Here the shares change, so the test is run again.
- `data-raw/chinook_sites_data.R:469` holds the chinook bundle to the live build the Gosnell report read.
- The merge commit of move 16 (045eb580) is where the path log reads db2992e5, the candidates report's code commit; at 07ac2218 it reads 8ea48962 (the release commit).
- 31 tracked reports under `data/checks/` name run 768876badf or its scoring md5 (`grep -l`), the chain's among them.

## The grid check's bar (Phase 5, 2026-12-04)

`runoff_annual.tif` against the raw balance plus move 16's `width_adj()`, floored: 4.87e-4 mm, 3.4e-6 relative, against a bar of 1e-6. terra stores intermediate rasters as 4-byte floats by default; with `terraOptions(datatype = "FLT8S")` the same arithmetic meets the reference to 9.1e-13 mm, and the tif equals that arithmetic rounded to 4 bytes exactly. The relative error peaks where raw and the adjustment cancel (167 mm and -166 mm to 1.01 mm). The grid is the fit's.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Full suite on m1 at Phase 1 (2026-12-03): 1 failure, `test-wet_station_daily.R:291` (live: Buck Creek's sources lack `realtime`) | A live test of ECCC's real-time service, no file this branch touches; not a regression of the move |
