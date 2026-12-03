# Code check, round 3: backlog sweep pass (#255)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped; "A guard's scope, escape hatches, and remedies", "One fact derived twice" and "A proxy is not the property" read further, since the findings rest on them). No heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` names a tool, shape or pattern this diff uses (planning markdown only); about 25 headings not read.
- code-check-r.md: no heading read; the diff changes no R code. The R scripts the prose describes were read as sources of truth, not reviewed.
- code-check-shell.md: no heading read; the diff changes no shell. The parser was run (`free`, `lanes`) to see what it computes for move 28.
- code-check-spatial.md: no heading read; no spatial code or data in the diff.

## Mechanism

Each of round 2's five defects is a claim about what a move reads, edits or waits on that was written from a secondary list instead of from the code that decides it: the plan report ("reads the shipped fit"), the file name of the exclusion list (taken for the guard), an issue's prose ("batch 33's rule"), and the Order table and section prose each restating the same gate or wait, with nothing holding them equal to each other or to the Moves table's `waits on` column. Round 2's own fixes carry the same shape one step on. The list of moves the publish guard catches (20, 26, 31) was built from #263's list of the 12 files already changed, which only holds files that exist and have moved. The guard's real scope is `git diff --name-only <seg_commit> HEAD -- R scripts` minus `publish_own` (`scripts/discharge_publish.R` lines 252-255), and that also lists files added since. And "only the observed and routed columns" shortened round 2's own finding, which named "obs_mm, routed_mm, segment and area". The parser cannot catch this class: `backlog_moves.sh lanes` reports `FREE 28 20`, `FREE 28 26`, `FREE 28 31` and `FREE 28 32`, because it compares Touches paths and the guard's coupling is not a shared path. So the prose sentence is the only control.

Places it reaches in this diff, each checked against the code or GitHub on 2026-12-02/03:

- Batch 32 / #266: the guard's description (the exclusions in `publish_own`, every other file under `R/` and `scripts/`, since the table's commit). **Holds** (`scripts/discharge_publish.R` lines 247-262; the daily check uses the daily report's commit, which the sentence folds in).
- Batch 32 / #266: "moves 20, 26 and 31 do". **Incomplete**: finding 1.
- Batch 32 / #266, batches 36 and 37 / #269, #270: traits "not zone layers, so they do not wait". **Holds.** #249 and #253 name the eight traits `scripts/temp_baseline_traits.R` reads (lines 168-169: `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, plus `bc_fraction`, `coverage`, `upstream_area_m2`; glacier and lake from fwapg). In `scripts/wb_province.R` these come from `layers.tif` and the snow normals. The zone shares are separate layers, built per group from `lay[["zone"]]` (lines 203-210) and accumulated column by column. #263 builds blending from distance on the same zone raster, so it changes neither the analysis mask (line 115) nor accumulated area. The listed traits leave out `bc_fraction` and `coverage`, which the frame uses to drop stations, but neither depends on zones either.
- Batch 27 / task_plan.md:64 / review-plan.md:16: `scripts/scenario_basis.R` and the bundle. **Conclusion holds, wording does not**: finding 2. `obs_mm` is the fit's stored `obs` (`data-raw/monthly_vignette_data.R` lines 91, 366). `routed_mm` is the published routed flow over `cal$upstream_area_m2` (lines 359-367). Both are unchanged by a refit on the same release and polygons. The script records the bundle's md5 (line 448) but refuses nothing on it.
- Singles, #245: "the rule `scripts/runoff_products_rule.R` registers". **Holds** (#245's body, "Scoring").
- Order row 32's gate against batch 32's Gate: **now agree** (both name the chinook sites bundle and site reports as optional).
- Batch 33: "the report reads the shipped fit's held-out balance", waits on 12 and 28. **Holds**, and the Moves row says `12, 28`.
- Batch 35: waits on move 20 for `research/station_water_temperature.md`. **Holds** (both Touches name it; move 31's row says `20`).
- Move 23's row (`20, 31`): move 31 edits `scripts/temp_baseline.R`, which batch 25 touches. **Holds.**
- The six filed bodies (#265-#270) against their draft files: identical apart from the draft's `Title:` header.

## Findings

- **[severity: fragile]** planning/backlog.md:609 and planning/active/sweep/umbrella_28.md:11 (live in #266) — "a move that merges between the tables and the BUILD and edits such a file (moves 20, 26 and 31 do)" names the moves whose edits make move 28's BUILD refuse, and leaves out move 32. Move 32 is free now (`backlog_moves.sh free` offers #270, and the Moves row waits on nothing). Its Touches add a new `scripts/segment_traits.R` and a reader, and neither is on `publish_own`. The guard's `git diff --name-only` lists an added file as changed, so move 32 merging between move 28's segment tables and its BUILD makes the BUILD refuse, the same as moves 20, 26 and 31 do. Moves 23 (`scripts/temp_baseline.R` and a new build script) and 24 (a new comparison script under `scripts/`) do the same whenever their outside waits clear. The list was built from #263's 12 already-changed files, not from the guard's scope. A move 28 plan that coordinates only with the three named moves still has its BUILD refused, and `lanes` reports all of these pairs FREE. Fix by stating the rule ("any move that adds or edits a file under `R/` or `scripts/` outside `publish_own`") and giving the moves as examples, with 32 among them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:549, planning/active/task_plan.md:64, planning/active/review-plan.md:16 — "`scripts/scenario_basis.R` reads only the observed and routed columns of `monthly_values.rds`". It also reads `station_number`, `station_name`, `linear_feature_id` and `area_km2` from `bundle$gauges` (line 176). It uses `area_km2` to make `q_obs` (line 196) and `linear_feature_id` to find each gauge's routed weights and outlet (lines 180-183). The conclusion still stands, because move 28's rebuild changes neither the snapped segments nor accumulated area. But "only" is a quantifier that is false as written, and a batch 27 plan reading it would not check the two columns it does not mention. Round 2's own finding listed "obs_mm, routed_mm, segment and area", and the fix dropped half of that. Fix: "reads the gauges' observed and routed flow, segment and area from `monthly_values.rds`, none of which move 28's rebuild changes".
  - **Rule:** none

index, diff and changed files read from file
