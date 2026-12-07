# Findings — Backlog move 35: Mean annual discharge on link's minimal network (#292)

## Issue context

**If we do it:** habitat thresholds tuned on link's minimal network are tuned on wet's discharge, the discharge link's tuned bundle classifies on, so a tuned floor carries no change of discharge source between tuning and use. **If we never do:** the tuning keeps reading fwapg's discharge on the minimal network, and the nine Skeena watershed groups fwapg leaves empty stay out of any tuning on flow.

Order: `planning/backlog.md`, move 35. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 28 has merged: that move revises the publish research file and the values a reader takes.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 35, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

### Batch 42: mean annual discharge on link's minimal network

**Why here:** one decision on where the join lives. link's minimal network is the full network with fewer cuts and keeps every FWA segment end, so each of its segments lies inside one FWA segment and could take that segment's published mean annual value. knowledge has an open retune of its published flow thresholds on wet's discharge on the minimal network, rebuilding its flows with link's main-stem fill, which reads what this decides. The member was asked for at a plan gate in link, so it closes only on the owner's word.

**Touches:** `research/discharge_publish.md`, and the table or reader the gate picks (named at the plan gate)

**Decided at the gate:** the owner's, since it may add stored data: a published table keyed to the minimal network's segments, a documented join onto them, or nothing in wet while knowledge rebuilds its flows by link's join (a published table reads the uploaded build, so it waits on move 28's upload too); the main-stem fill link applies, kept in link or described here.

| issue | title |
|---|---|
| #279 | Mean annual discharge on link's minimal network, so thresholds are tuned on the discharge link classifies on |

### #279 (the member)

knowledge tunes its habitat thresholds on link's minimal network (`cut-min`) and reads discharge from fwapg there. link's `default_tuned` bundle reads wet's discharge (`discharge.fwa_v1_segment_monthly`, `scenario = 'historical'`, `month = 0`, `pick`) on the full network. Where both value a location they agree closely (bull trout rearing P10: 0.075 m³/s from wet, 0.076 from fwapg), so the gap is coverage: wet values the nine Skeena groups that fwapg leaves empty. Proposed: make wet's mean annual discharge readable on the minimal network's segments; a published table keyed to them, or a documented join, is open.

## Exploration (2026-12-06, read-only)

- link `research/minimal_network.md` at link origin/main a3e0b879, "Parent attributes": 5,546,370 full and 4,987,761 minimal segments; every full segment lies in one minimal parent but 96 (straddles of 1 m or less); "Discharge is per FWA segment and neither network crosses an FWA segment boundary, so a full segment and its parent read the same value."
- link `R/lnk_discharge.R` (origin/main): `.lnk_discharge_sources()$wet$rel` is the annual pick with `nullif(q_m3s, 0)`; the fill's lookups run over `whse_basemapping.fwa_stream_networks_sp` joined by `linear_feature_id`, so the fill is per FWA line.
- link `inst/extdata/vocabulary.csv`: `q-wet-fill` (since link 0.70.0) names wet's annual pick with river-polygon main stems (edge 1250) filled from the nearest valued line upstream on the same stream line, else downstream, else the largest value on any line upstream.
- knowledge's open retune issue ("Retune the published flow thresholds on wet's discharge, on the minimal network"): first task is a link run on wet's discharge on the minimal network with link's main-stem fill, then its evidence build on it.
- wet: `research/discharge_publish.md` "Postgres" gives the annual-pick query keyed on `linear_feature_id`; `wet_segment_monthly()` reads per `linear_feature_id`.
- Move 28 (PR #288) merged 2026-12-06; the blended build's upload is owed (#263); the live manifest still names the 2026-11-15 build.
- No database holding link's minimal build was reachable from the planning session; whether one is reachable is a build-time check (part 2 of the planned script).

## Plan review (2026-12-06)

`review-plan.md`: 17 findings. Probed before folding: fresh's `R/frs_break.R` (origin/main) line 692 carries `linear_feature_id` from the parent; link's `default_minimal/config.yaml` sets no discharge key; link's vocabulary retires `cut-min` at 0.93.0 for `cut-min-2`; `research/water_balance_method.md` gives the 369,217 FWA segments with no lut row; no open link issue asks for a minimal bundle on wet's discharge.

## Errors Encountered

| Error | Resolution |
|-------|------------|
