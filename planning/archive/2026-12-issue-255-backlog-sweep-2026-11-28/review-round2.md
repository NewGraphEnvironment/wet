# Code check, round 2: backlog sweep pass (#255)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped). No other heading names a tool, shape or pattern this diff uses (planning markdown only); about 40 headings not read.
- code-check-r.md: no heading read; the diff changes no R, roxygen, testthat or data-layer code.
- code-check-shell.md: no heading read; the diff changes no shell, and the parser was not run this round (round 1 ran it).
- code-check-spatial.md: no heading read; no spatial code or data in the diff.

## Round 1's fix

`planning/active/review-plan.md` line 11 now reads "that repository" and names nothing; `review-round1.md`'s finding describes the repository without naming it. A scan of every added line on the branch for private repositories, hosts, ports, tunnels and clients found no new hit (the checkout path in progress.md's Resume block has 38 precedents in `planning/archive/` on main; `knowledge` is a public repository).

## What was checked against its source

- Every path in the Touches of batches 14, 22, 25, 27 and 32 to 37 exists in the tree, except the four marked "a new" (`R/wet_zone_soft.R`, `scripts/geoglows_crosswalk.R`, `data-raw/temp_loggers_ubr.R`, `scripts/segment_traits.R`). Batch 32's ten per-variant validation reports are the ten tracked `wb_validation_aet-*_20260717.txt`; `scripts/wb_map.R` writes `research/wb_runoff_annual.png`.
- Member bodies read with gh against their batches: #261 (batch 14), #247 (batch 22), #263 (batch 32), #244, #258, #265 (batch 33), #248 (batch 34), #251 (batch 35), #253 (batch 36), #249 (batch 37), and the singles #76, #215, #217, #232, #245, #246, #252. Each Touches covers what its members say they edit.
- Tree claims that hold: `research/station_temperature_fill.md` line 23 and `scripts/temp_fill_validate.R` line 37 state the 59.95 edge; `wet_station_snap()` breaks its own ties (lines 130-132); the Bayesian alignment check's `scope` holds `R/wet_temp_fill.R`, `scripts/temp_fill_validate.R` and all five baseline scripts; `zc_zone_soft()`/`zc_zone_dist()` are in `scripts/wb_zone_candidates_lib.R`; `scripts/wb_fit_accept.R` line 39 refuses a release not after the shipped one; `scripts/runoff_products_compare.R` reads `cv_aet-cfu.rds` and `monthly_values.rds`; `research/runoff_prior_art.md` is Verified 2026-09-26 with "Scored:" notes on the TerraClimate and isoline rows only (commit 57dbdb93) and ranks GEOGLOWS; the short-record article's 800-word cap is in the `.Rmd` itself (line 470), so batch 34's Touches is complete; the comparison article links the Maxan article (PR #204 merged); #249 names eight traits.
- GitHub state: #181 closed not planned, #183, #184, #206 completed (PR #262); PR #234 (move 17, station_sources.md consolidated) merged 2026-11-26; crate#68 ("Rename the source family nge to newgraph") and cd#161 open; #189 carries no label.
- Waits: 28 waits on 12 (`research/water_balance_method.md`); 29 on 12 (`research/README.md`, `CLAUDE.md`) and 28 (the fit); 31 on 20 (`station_water_temperature.md`, `station_temperature_fill.md`, `temperature_bayesian_alignment.md`, and `R/wet_temp_daily.R`); 23 on 31 (`scripts/temp_baseline.R`, `research/station_temperature_fill.md`).

## Findings

- **[severity: fragile]** planning/backlog.md:548-549 (batch 27's Gate) — "`scripts/scenario_basis.R` reads the shipped fit" is not what the script does. It sources `scripts/wb_fit_lib.R` only for `wb_release()` and `wb_report()` (line 98) and reads no fit file; what it reads that move 28 rewrites is the article bundle `inst/vignette-data/monthly_values.rds` (lines 173-174: the gauges' `obs_mm`, `routed_mm`, segment and area, none of them the balance). The batch 27 plan will look for a fit dependency that is not there and miss the one that is. Same claim in task_plan.md's "Existing rows that change" and review-plan.md O1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:605-608 (batch 32) and planning/active/sweep/umbrella_28.md line 11 (live in #266) — The publish guard is described as `scripts/discharge_publish_own.R` refusing "segment tables older than the files they read", and the rerun as clearing "the publish guard's list (`scripts/discharge_publish_own.R`)". That file is the exclusion list (`publish_own`); the guard is in `scripts/discharge_publish.R` (lines 220-262), and by its own header it compares every file under `R/` and `scripts/` not on that list with the table's commit, deliberately not the files a table reads. The difference matters for this move: moves 20, 26 and 31 are free or will be while move 28 runs, and each edits files #263's body names as not on `publish_own` (`R/wet_temp_daily.R`, `R/wet_temp_fill.R`, `R/wet_logger_daily.R`, `R/wet_station_daily.R`, `R/wet_station_list.R`, `scripts/temp_loggers.R`). Any of them merging between move 28's segment tables and its BUILD makes the BUILD refuse, though no table reads those files. "Leaving only files that change during the chain" covers it only for a reader who knows those files count.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:710 (Singles, #245) — "then scored under batch 33's rule". The rule #245's body names is the one `scripts/runoff_products_rule.R` registers (#243, batch 31, move 27, done). Batch 33 amends it for GEOGLOWS's TDX-Hydro reach crosswalk, which does not apply to estimates per FWA watershed. A session starting #245 from this line is pointed at the wrong batch and at an eligibility rule that is not its own.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:158 (Order row 32's gate) — The row's gate reads "the article bundles rebuilt or left on the old build", while batch 32's own Gate makes only "the chinook sites bundle and site reports" optional and its Touches list `segment_values.rds`, `segment_map.rds` and `monthly_values.rds` as rebuilt. The Order table is what a coordinator reads first; it widens a gate the section narrows, so the segment-discharge article's bundles can be read as optional after a republish.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:668 and :682 (batches 36 and 37) with the Moves rows for moves 31 (`waits on` 20) and 32 (`waits on` —) — Both sections, and umbrella_28's "after it merges they run on the new ones", say these moves run "on the run move 28 makes once that merges" / "after move 28 merges the frame is rebuilt where the new full run is", but neither move waits on 28, so `next` and `free` offer move 32 now and move 31 as soon as move 20 merges. If either runs first, its frame or published traits rest on the run move 28 replaces, and nothing rebuilds them: move 28's Touches carry neither `data/checks/temp_baseline_frame.txt` nor a traits tree. Either add 28 to their `waits on` or say plainly that running before 28 is fine and why (the traits' inputs do not change with the zone shares).
  - **Rule:** code-check.md "A proxy is not the property"

No other defect found. The remaining prose claims of the new Verified paragraph, batches 14, 22, 25, 29 and 32 to 37, the Singles lines and the six filed bodies agree with the tree and with GitHub as read on 2026-12-02/03.

index, diff and changed files read from file
