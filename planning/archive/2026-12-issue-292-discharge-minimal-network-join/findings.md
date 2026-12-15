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

## Releases cited (2026-12-07, `git log -S` on origin/main, then `git tag --contains`)

- fresh: "This preserves linear_feature_id (FWA provenance) from parent" in `R/frs_break.R` first at 09955673 (2026-04-05, fresh#84), first tag **v0.8.0**; fresh origin/main tag v0.60.1, line 692.
- link: `discharge_fill` in `R/lnk_discharge.R` first at 312e1955 (2026-10-06, link#305), first tag **v0.58.0**, which also brought `.lnk_discharge_fill_applied()` (the per-group gate). `q-wet-fill` in `inst/extdata/vocabulary.csv` first at ed9cade5 (link#414), first tag **v0.70.0** (the vocabulary row's own `since` column says 0.70.0). link origin/main tag v0.107.1.
- link's minimal build on the local fwapg (`fresh_default_minimal`): link 0.78.1 (193cb8aa), fresh 0.52.0, `cut-min`, `discharge_source` fwapg, `discharge_fill` FALSE, 241 groups, built 2026-11-02; 4,987,761 segments, matching link's `research/minimal_network.md`.

## Build state on the local fwapg (2026-12-07)

- `discharge.fwa_v1_segment_monthly` is loaded from the 2026-10-24 build (wet b4bbc50, table comment), not the live 2026-11-15 build; there is no `discharge.wet_load` (the load predates it). Its annual pick is still 4,532,843 rows, unique. Reloading it would change a shared database link's `default_tuned` reads, so the report names the build it read instead.

## Containment: the FWA's upstream measure overshoots the next segment's start

The first run's bound (segment upstream ≤ next FWA segment's downstream + 1 mm) failed 65,945 minimal segments. Probed (ADMS): each was a whole FWA line (`mdrm = drm`, `murm = urm`), and the FWA line's own `upstream_route_measure` exceeded the next segment's `downstream_route_measure` by 1.0–1.5 mm. The code-check rule "FWA `upstream_route_measure` misses the next segment's start" has both signs. The bound is now the higher of the two, + 1 mm.

## Decision 2 (a): the link issue

Filed NewGraphEnvironment/link#598, "A minimal-network bundle that reads wet's discharge with the main-stem fill" (2026-12-07). Found while drafting it: `default`'s `parameters_habitat_method.csv` puts all 188 of its rows on `cw` and its `rules.yaml` carries no `mad:`, while `default_tuned`'s puts all 246 groups on `mad`; since `.lnk_discharge_fill_applied()` fills only groups whose classification reads discharge, a `default_minimal` child changing only the two keys would fill a group only where a near-river pair reads discharge. The issue leaves the method-table choice to knowledge#348.

## The report

Two runs at bbfb99bd, `WET_MINIMAL_SCHEMA=fresh_default_minimal`, about 3.5 min each, byte-identical (`cmp`); logs `data/logs/292/discharge_network_join_run*.log` (worktree; move into the main checkout before removing it).

## The new subsection, claim by evidence (research/discharge_publish.md, "On a network cut from the FWA")

| claim | evidence |
|---|---|
| `frs_break_apply()` shortens a broken row in place and inserts the pieces above with its `linear_feature_id` copied | fresh `R/frs_break.R` origin/main step 2 (`UPDATE … SET geom`, lines 672–673) and step 3 (carry of writable columns minus segment id, measures, geom, lines 680–710) |
| link cuts both networks with `segment_id = "id_segment"` | link `R/lnk_pipeline_break.R:130–133`; `.lnk_pipeline_break_reassign_id()` renumbers only `id_segment`; link `research/minimal_network.md` "Parent attributes" corroborates |
| minimal build: link 0.78.1, `cut-min`, fresh 0.52.0, 4,987,761 segments, 241 groups | report part 2, run log row and "all groups" row |
| every key an FWA line, own blue line, within the line's measures ± 1 mm | report part 2 check line, totals `key_null`, `key_not_fwa`, `other_blue_line`, `below_start`, `above_end` all 0 |
| line top = higher of upstream measure and next segment's start; 3,124,152 seams, 136,746 over 1 mm apart, one over 10 mm (35.65 m gap) | report part 1 seams line |
| `cut-min` retired at 0.93.0 for `cut-min-2` | link `inst/extdata/vocabulary.csv` rows 16 and 29 |
| 4,907,441 FWA lines, 374,598 with no row; 1400 207,972 of 226,087; 1450 72,603; 1350 33,152; 1100 50,282; 1000 2,806 of 3,143,314 | report part 1 edge-type table |
| minimal: 4,979,466 with a row, 8,295 without | report part 2 |
| zeros: routed 7,042 of 3,154,131, balance 22,453 of 1,378,712; minimal 31,027 | report part 1 by source; part 2 `pick_zero` |
| link reads 0 as no value | link `R/lnk_discharge.R` `.lnk_discharge_sources()`: `nullif(q_m3s, 0) AS mad_m3s` |
| fill since link 0.58.0, edge 1250, only groups reading discharge | link `R/lnk_discharge.R` `.lnk_discharge_fill_applied()` (first at v0.58.0); `default_tuned/config.yaml` comment on edge 1250 |
| `q-wet-fill` at 0.70.0 with `discharge_source: wet` | vocabulary row 8: spec `discharge_source=wet;discharge_fill=true`, since 0.70.0 |
| no minimal bundle reads wet with the fill | link `default_minimal/config.yaml` sets neither key; filed link#598 |
| `discharge.wet_load` names the build, else the table comment | `R/wet_db_load.R` lines 30–38; report part 1 (absent here, comment read) |
| blended build moves the pick at 10,656 segments | `research/discharge_publish.md` line 33, from `data/checks/wb_refit_changes_20260717.txt` |
| `wet_db_load(months = 0, pick_only = TRUE)` | `R/wet_db_load.R:67` signature |
| `wet_segment_monthly()` reads nearly the whole tree for many IDs without a group; warns on a subset load | the section's paragraph above (2026-10-14 timing); `R/wet_segment_monthly.R:200` |

## Code-check round 1 (2026-12-07)

Four findings, all real, all fixed: (1) the claim "any network fresh cuts" is false under fresh's default `segment_id = "linear_feature_id"` (pieces get new ids); the key survives because link passes `"id_segment"`, and the carry dates from fresh 0.3.1, not 0.8.0 (the 0.8.0 commit only added the comment line). Probed both before rewriting. (2) the run-log query's ORDER BY left out four grouped columns. (3) a NULL segment measure counted as contained, and an empty streams table would print PASS over 0 rows. (4) "a millimetre or so either way" was unmeasured; part 1 now measures the seams.

## Code-check rounds 2 and 3 (2026-12-07)

Round 2: two prose findings, fixed — the seams sentence said the gap sat above "the line's top" (inside round 1's fix; it is above the upstream measure), and the zero counts came from a build older than live, unstated. Round 3, asked for the mechanism (sentences written from a picture of the peer code, not from the cited line read beside them): three findings, two inside round 1's fix — "since fresh 0.3.1" (NEWS says 0.3.0; 0.3.1 is only the first tag), "under fresh's default each piece gets a new id" (the bottom piece keeps its id: step 2 updates in place), and "every column" (only writable columns are carried). The release date and the default-behaviour sentence were each found short after one rewording, so both were cut rather than reworded a third time, and "every column" with them; the paragraph now says only what link's call does, read from fresh's code.

Passages cut, for the owner: the fresh release the carry dates from; what `frs_break_apply()` does under its default `segment_id`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `formatC(v, width = w)` with a vector `w`: "the condition has length > 1" | one `formatC()` per cell through `mapply()` |
| bigint counts printed with no separators | integer64 columns converted to numeric in `q()` |
