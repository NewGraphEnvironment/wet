Title: Backlog move 28: Ship zone-line blending, the refit and republish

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
