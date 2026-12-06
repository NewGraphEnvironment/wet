# Task: Backlog move 29: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read (#267)

**If we do it:** a global per-reach flow product that covers every BC river is scored against our gauges under the rule the other runoff products were, the text on terra's exact extract says what was measured, and the research file that ranks the comparison products is re-read. **If we never do:** GEOGLOWS stays unchecked at our gauges, three places keep stating an inferred cause as fact, and `research/runoff_prior_art.md` keeps statements last checked on 2026-09-26.

Batch 33, three members: #244 (GEOGLOWS v2 at the calibration gauges through a TDX-Hydro reach crosswalk), #258 (terra's exact extract on a projected CRS: say what was measured), #265 (re-verify `research/runoff_prior_art.md`). It waits on move 34 (#291), which rebuilds `inst/vignette-data/monthly_values.rds` on the blended fit that move 28 (#266) shipped, after the upload of move 28's BUILD, which is the owner's (the bundle on `main` is still the live build's, before blending: `research/discharge_publish.md`). The runoff products report holds that bundle to the fit's held-out annual, so the report is rebuilt once, on the blended fit, with all three products beside it.

## Decided at the gate

No plan gate in this pane: this park was launched for the coordinator's plan gate, so nothing below was approved by the owner. Mechanism choices are decided here (mechanism is a promoted class); the real forks are under `- **Answered at the plan gate, 2026-12-06 (#267's body, OWNER):** 1, the crosswalk and GEOGLOWS's scoring rule: the recommended set, as one set (1 km on EPSG:3005 from the HYDAT location; within 10 % of `A_FWA` inclusive; pick by |log ratio|, then distance; depth over the reach's own `DSContArea`; 1981–2010 with the gauge's own years reported; plumbing bound 0.5 %). 2, what the tracked reports carry from TDX-Hydro: per gauge the river id, the area ratio and the annual values, with attribution; the crosswalk table stays in the untracked cache. 3, one PR or two: two PRs, the first (Phases 3–4) starting now.
- **Decided at the resume (2026-12-06, mechanism):** PR 1 leaves `scripts/runoff_products_compare.R` untouched, so that script refuses the amended rule file until PR 2 moves its `rule_commit` (it fails closed with its own message); the `rule_commit` move, the byte-prefix assertion, the sanity line and the registered `sys.source()` into a base-parented environment go to PR 2. The crosswalk carries no zone (zones moved with blending; gauges and areas did not); the unmatched by zone go to the compare report. No BC reach was read before the registration commit.

## Open decisions

- **Phase 4 not built in this run (2026-12-06):** the headless run's budget ran out after the registration commit; the amendment took six review rounds, each of rounds 2–6 finding a defect inside the previous fix (all one mechanism, closed by an enumeration of 29 places in `review-round6.md`). Resume at Phase 4. Before any GEOGLOWS discharge is read, an edit to the amendment re-registers (no Amendment 2 needed); the crosswalk script must implement every stop the amendment lists (the enumeration's table is the checklist).

## Phase 1: Before building

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 267 <branch> --batch 33` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] The owner's answers are read from #267's body (`### Answered at the plan gate`), recorded under "Decided at the gate" and moved out of `## Open decisions`; the phases below follow decision 3 (PR 1 alone: Phases 3–4, then file PR 2's issue).
- [ ] For the rebuild (Phase 5 on): move 34 (#291) has merged, and the bundle is the blended fit's by a direct read, no run of the script: month-0 `wb_mm` of `inst/vignette-data/monthly_values.rds` equals the blended fit's `cv_ann`, and `cv$code_md5` equals `score_code_md5`. If not, stop before Phase 5 with the state under `## Open decisions`.
- [ ] `WET_DATA_ROOT` set to the main checkout's `data/`; `data/wb` and `data/hydz` reached by symlink; the blended fit's reduced bundle in the shared `data/wb` with `768876badf` set aside as `_pre267` (decided above), unless already done.

## Phase 2: The terra wording (#258)

- [ ] Re-measure, terra 1.9.50: per-polygon time of `terra::extract(exact = TRUE)` for 50 SALR FWA polygons on EPSG:3005 at 250 m, 1 km and 4 km cells, projected against the `"local"` label, and on lon/lat near 1 km; whether the projected cost is fixed per polygon; the speed-up per cell size; the fractions' agreement. Scratch script and table in `findings.md`.
- [ ] Reword the comment in `scripts/runoff_products_compare.R`'s `sample_group()` (lines 308–313): the measured per-polygon cost on a projected CRS and the label's speed-up by cell size; the cause left open; BC Albers is equal-area, so the planar fractions are the area fractions either way. Comment only: no stage key moves (no stage key holds the script's md5).
- [ ] Reword `research/runoff_products.md`, "Sampling on BC Albers with terra", the same way, citing this move's archived `findings.md` by its exact path; the "about 100 times" constant replaced by the measured range.
- [ ] Reword the `scripts/runoff_products_compare.R` bullet in `CLAUDE.md`; the `research/README.md` row's "terra's slow exact extract on a projected CRS" kept (still true).
- [ ] Grep for every other copy of the claim (`ellipsoid`, `100 times`, `exact extract`) outside `planning/archive/` and `planning/backlog.md` (records, not edited) and fix each.

## Phase 3: GEOGLOWS registered before any flow is read (#244)

- [x] Read GEOGLOWS v2's own documentation (the AWS registry entry, the model's docs, its paper) for: the bucket's retrospective stores are the uncorrected series; the model is not calibrated to gauges; the forcing (ERA5 runoff) and routing (RAPID). Each claim [S] with link and read date in `findings.md`; what cannot be confirmed is written as untested. Any skill against gauges they report (in Canada above all) goes under the amendment's "as seen before registration".
- [x] Append Amendment 1 after `rp_period_ratio()`, dated, with its reason and what had been seen: the product (yearly store, 1981–2010, depth); the crosswalk rule as answered (Open decision 1, distance on EPSG:3005); the units read (those holding a gauge); scoring under the same `rp_verdict()` and `rp_judge()`, no period test; what is reported, deciding nothing (the unmatched gauges by zone and reason, each matched gauge's area ratio and distance, the error over the gauge's own years, the plumbing check); the plumbing bound; "as seen before registration": the bucket's layout, the two stores' metadata, the licence file, the model table's schema and three rows of a unit outside BC (read 2026-12-05 while planning) and what the documentation showed; no BC reach and no discharge value read.
- [x] Functions and constants in the amendment: `rp_xwalk_area` (0.10), `rp_xwalk_radius_m`, `rp_xwalk_eligible()`, `rp_xwalk_pick()`, `rp_depth_mm()` (m³/s and m² to mm per year, 365.25-day years), `rp_geo_plumbing`, as answered.
- [x] Tests in `tests/testthat/test-runoff_products_rule.R`: each branch of the pick (none eligible, one, two with the area tie broken by distance), the boundaries (exactly 10 % eligible, 10.01 % not; exactly the radius is a candidate), the depth conversion against a hand value, and that lines 1–186 equal the file at a5e867c; restore the bug (`<=` to `<`, the tie order) and see them fail, then put it back.
- [x] `/code-check` on the amendment and its tests (six rounds, ended on an enumeration) and an independent read of the amendment text (`review-amendment-read.md`), then commit: the registration. (Moved to PR 2 by decision 3: `scripts/runoff_products_compare.R`'s `rule_commit` moves to it, with the byte-prefix assertion against a5e867c, the sanity line for the TerraClimate and isoline verdicts, and the registered `sys.source()` environment.)

## Phase 4: The crosswalk (#244)

- [ ] Probe the decoder on the local mirror's `river_id` or `time` only (terra's GDAL Zarr driver with blosc); record in `findings.md`. If it cannot decode blosc, stop and ask (decided above).
- [ ] `scripts/geoglows_crosswalk.R`: the rule guard as the compare script's (registering commit, byte prefix, md5 at the amendment's commit); the 315 calibration gauges (HYDAT 20260717 published location; accumulated FWA area, `cal$area_km2`); the units holding them; each unit's streams fetched once through `fetch()` into `raw/geoglows/`, logged to `logs/267/geoglows_fetch.tsv`; candidates, eligibility and pick by the rule's functions; the table cached under `<WET_DATA_ROOT>/runoff_products/`, keyed on the inputs' md5s, the rule's md5 and the script's, and identified by the md5 of a canonical text dump (not an RDS md5, which moves with R's version).
- [ ] Report `data/checks/geoglows_crosswalk_20260717.txt`: inputs and md5s, the rule commit, gauges matched and not by zone and reason, the area ratio's distribution, per gauge what Open decision 2 allows, the table's text md5; byte-identical on a rerun from cache. It reads no discharge.
- [ ] `/code-check` on the crosswalk script, then commit it and its report.

## Phase 5: GEOGLOWS scored and the report rebuilt (#244, #258)

- [ ] In `scripts/runoff_products_compare.R`: refuse when the TerraClimate or isoline raw files are missing; read the crosswalk table, held to the text md5 the committed crosswalk report names; fetch the yearly store's `Q` chunks for the matched river ids through `fetch()` (logged to `logs/267/`), index them by the store's `river_id`, take 1981–2010 from the decoded `time`; depth by `rp_depth_mm()`; the plumbing check against the daily store at a few matched reaches.
- [ ] Add GEOGLOWS to the report's sections: inputs (store md5s and the licence lines), 2 (gauges scored and not, with reasons), 4 (annual error beside the balance and routed PCIC at the same gauges), 8 (verdicts with stability), 9 (evidence per material disagreement, or "none" in a line), 10 (per gauge); the title line; attribution per Open decision 2; the header comment names GEOGLOWS, the crosswalk and the two fetch logs.
- [ ] Commit, then run on the blended fit from the first run's caches; `logs/243/runoff_products_fetch.tsv` gains no row; every GEOGLOWS discharge request in `logs/267/geoglows_fetch.tsv` is later than the registration commit's time. Run again and `cmp` the two reports. Commit the report.

## Phase 6: The research files on the rebuilt report (#244, #258, and #285's ask)

- [ ] `research/runoff_products.md`: every figure re-read against the rebuilt report (the balance moved with blending, so TerraClimate's and the isolines' verdicts and the four-term split may move); a GEOGLOWS section (what was read, the crosswalk, coverage, independence, access, attribution); its rows in the disagreement log, or a line saying none; the header's Verified date, Produced by (province run `042b51cc4a`, the amendment's commit, `data/logs/267/`) and Status.
- [ ] `research/README.md` (the runoff products row); `research/pcic_scenarios.md:38`; `research/water_balance_method.md:11`, read on `main` after move 34.
- [ ] `CLAUDE.md`: the `scripts/runoff_products_compare.R` bullet (three products, the amendment, the crosswalk table, both fetch logs) and a bullet for `scripts/geoglows_crosswalk.R`.

## Phase 7: The prior-art file re-read (#265)

- [ ] Re-read each claim tagged [S] in `research/runoff_prior_art.md` against its linked source (read date per section), each [I] against what wet now measures; mark those wet has since measured and point to where (the balance on CGIAR AET, the MOD16 challenger, climr's reference period, TerraClimate, the isolines and GEOGLOWS scored, the gauged-basin and nested-gauge practice in use).
- [ ] Revise in place: what is known now first; section dates where only part was re-read; no claim dropped to shorten it; GEOGLOWS's row carries a "Scored:" note like its neighbours'.
- [ ] Its row in `research/README.md`; soul's `research_check.sh` on the file; the Verified date moved only over what was re-read.

## Owed at the end (reported, done after merge)

- [ ] #285: a comment with this PR's link; its body's runoff products line ticked by hand once this PR has merged, if #285 is still open.
- [ ] Logs: `data/logs/267/` sits under `WET_DATA_ROOT` (the main checkout's `data/`); check the worktree's own `data/logs/` holds nothing before the worktree is removed, and move anything there into the main checkout's.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:
- The amendment: its tests reach every branch and boundary and fail with the bug restored; lines 1–186 byte-identical to a5e867c, asserted by both scripts; both scripts refuse any other rule version.
- Registration before reading: every GEOGLOWS discharge request in `logs/267/geoglows_fetch.tsv` is later than the registration commit's time, and no byte of the bucket is read except through the logged `fetch()`.
- The crosswalk: its report byte-identical on a rerun; every matched gauge's ratio inside 10 % recomputed from the cached table; the unmatched listed with a reason.
- The report: byte-identical on a second run from cache; `logs/243/` gains no row; the plumbing check inside its bound.
- The documents: every figure in `research/runoff_products.md` and each changed line in `CLAUDE.md`, `research/README.md`, `research/pcic_scenarios.md` and `research/water_balance_method.md` read against the rebuilt report (a claim-by-evidence list in `findings.md`); a grep for the old terra wording outside `planning/archive/` and `planning/backlog.md` finds none.
- The prior-art file: each re-read claim carries its source and read date; `research_check.sh` reports it current.
