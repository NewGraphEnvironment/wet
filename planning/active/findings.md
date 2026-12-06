# Findings — Backlog move 29: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read (#267)

## Issue context

**If we do it:** a global per-reach flow product that covers every BC river is scored against our gauges under the rule the other runoff products were, the text on terra's exact extract says what was measured, and the research file that ranks the comparison products is re-read. **If we never do:** GEOGLOWS stays unchecked at our gauges, three places keep stating an inferred cause as fact, and `research/runoff_prior_art.md` keeps statements last checked on 2026-09-26.

Order: `planning/backlog.md`, move 29. Run `/planning-init <this issue>`: one phase per batch, one PR. It starts once moves 12 and 28 have merged: move 12 edits `research/README.md` and `CLAUDE.md`, and the runoff products report reads the shipped fit, which move 28 replaces, so the report is rebuilt once, on that fit, with all three products beside it. It also waits on move 34, which rebuilds `inst/vignette-data/monthly_values.rds` on the blended fit (the report holds that bundle to the fit's held-out annual), and the rebuild reads #285's ask for the runoff products research statement and its date, which the report names.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 29, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 33: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read

**Why here:** one runoff products report, rebuilt once, serves all three. #244 scores GEOGLOWS v2's uncorrected retrospective flow through a crosswalk to TDX-Hydro reaches, under the rule `scripts/runoff_products_rule.R` registers, with its rows in the disagreement log. #258 rewords the comment in `scripts/runoff_products_compare.R`, which moves the report's code line, so the report is rebuilt once for both. #265 re-reads the file whose ranked list includes GEOGLOWS.

**Touches:** `scripts/runoff_products_compare.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `research/runoff_products.md`, `research/runoff_prior_art.md`, `research/README.md`, `CLAUDE.md`, `data/checks/runoff_products_compare_20260717.txt`, a new `scripts/geoglows_crosswalk.R`

**Decided at the gate:** the crosswalk's eligibility rule (the reach's drainage area within 10 % of the gauge's accumulated FWA area) and its tests, registered before any flow is read, as a dated amendment to the registered rule; GEOGLOWS in the existing script or its own; the attribution its licence asks for.

| issue | title |
|---|---|
| #244 | Score GEOGLOWS v2's retrospective flow at the calibration gauges, through a TDX-Hydro reach crosswalk (backlog move 27) |
| #258 | Say what was measured about terra's exact extract on a projected CRS, not an inferred cause |
| #265 | Re-verify research/runoff_prior_art.md against the products and inputs as they stand |



## Read while planning (2026-12-05)

- **Waits.** Moves 12 (#189) and 28 (#266) have merged. Move 34 (#291) is open: batch 40 rebuilds `inst/vignette-data/monthly_values.rds` on the blended fit after the upload of move 28's BUILD, which is the owner's. `scripts/runoff_products_compare.R` holds that bundle's month-0 `wb_mm` to the fit's `cv_ann`, so on the blended fit it stops until the bundle is rebuilt.
- **#285** (a member of move 34) lists `scripts/runoff_products_compare.R` among the diagnostics that read the fit before blending, and asks for each research statement with its date, a rerun only where the statement would change. Move 34's body says that report is move 29's.
- **The rule file** (`scripts/runoff_products_rule.R`, registered at a5e867c) has no amendments ("(none)"); its amendment clause asks for a dated text appended below, the script's `rule_commit` moved, and the verdict under each version since the first score.
- **The terra claim** stands in three places: `scripts/runoff_products_compare.R:308-313`, `research/runoff_products.md` ("Sampling on BC Albers with terra"), and the compare script's bullet in `CLAUDE.md`. `research/README.md`'s row says "terra's slow exact extract on a projected CRS", which stays true. terra installed: 1.9.50.
- **`research/pcic_scenarios.md:38`** says no report scores GEOGLOWS v2 yet: not in the batch's Touches, added to the plan.
- **`research/runoff_prior_art.md`**: 131 lines, Verified 2026-09-26, sections 0 to 4, "Measured after the survey" and "Open questions"; GEOGLOWS is rank 3 in §2's table ("Needs a TDX-to-FWA reach match"), TerraClimate and the isolines carry "Scored:" notes from #243.

## GEOGLOWS v2 on the public bucket (read 2026-12-05, anonymous)

- `s3://geoglows-v2/`: `hydrography/` (125 processing units, `vpu=<n>/`: `streams_<n>.gpkg`, `catchments_<n>.parquet`, `streams_mapping_<n>.gpkg`, `nexus_<n>.gpkg`, `lakes_<n>.gpkg`), `hydrography-global/` (`vpu-boundaries.gpkg`, 1.87 GB), `retrospective/` (`daily.zarr`, `hourly.zarr`, `monthly-timeseries.zarr`, `yearly-timeseries.zarr`, `return-periods.zarr`, ...), `tables/` (`v2-model-table.parquet`, 245 MB), `licenses.md`.
- `retrospective/yearly-timeseries.zarr`: `Q` [85, 6,838,900] (time × river_id), chunks [85, 5000], float32, blosc lz4; `time` "days since 1940-01-01" (85 years, 1940–2024). No attributes on `Q`.
- `retrospective/daily.zarr`: `Q` [31,746, 6,838,900], chunks [31,047, 50], float32, blosc zstd; attributes `long_name` "Discharge at catchment outlet", `aggregation_method` "mean", `units` "m3 s-1"; `time` "seconds since 1940-01-01".
- `tables/v2-model-table.parquet` columns: `LINKNO`, `DSLINKNO`, `strmOrder`, `USContArea`, `DSContArea` (m²), `TDXHydroRegion`, `VPUCode`, `TopologicalOrder`, `LengthGeodesicMeters`, `TerminalLink`, `musk_k`, `musk_x`. Three rows of unit 102 read (order-2 reaches, `USContArea` about 11 km²). No BC reach and no discharge value read.
- `licenses.md`: the model is CC BY 4.0; TDX-Hydro (stream lines and catchments) CC BY-SA 4.0; ECMWF IFS and ERA5 CC BY 4.0, with five statements ECMWF requires attached to use of its product.
- `https://geoglows-v2.s3.amazonaws.com/robots.txt`: 404.

## GEOGLOWS v2's own documentation (read 2026-12-06, Phase 3)

Read through a web-fetch subagent; each line quotes the page. [S] = stated on the page; untested = not stated on any page read.

- **Bias correction [S]:** "This process is still in experimentation and is not currently being applied to the data accessed by the end-users." (http://training.geoglows.org/rfs/bias-correction/bias-correction/). So the served retrospective is the uncorrected simulation; SABER correction is a separate step run by GEOGLOWS's team. That `yearly-timeseries.zarr` in particular is uncorrected is inferred from this, not stated: no page read names that store.
- **Calibration:** no page says "calibrated" or "uncalibrated". The nearest [S]: "RFS does not assimilate observed streamflow data into its initial calculation." (same page). Calibration to gauges is untested.
- **Forcing [S]:** "The retrospective simulation is derived from ERA5 climate reanalysis data" and "provides daily average streamflow beginning on 1 January 1940" (https://registry.opendata.aws/geoglows-v2/); "Historical runoff data is provided by ERA5" (http://training.geoglows.org/rfs/model-formulation/model-formulation/). geoglows.ecmwf.int/about says a "40-year simulated historical flow", which disagrees with the 85 years the store holds (1940–2024); the store is what is read.
- **Routing [S]:** "routed through the river network using the RAPID model", said of the forecast chain, with "ERA-5 retrospective historical data are run over the same domain" (https://geoglows.ecmwf.int/about). That the retrospective run used RAPID is inferred.
- **Hydrography [S]:** "based on hydrography derived from TDX-Hydro digital elevation data" (http://training.geoglows.org/rfs/datasets/hydrography/). `USContArea`: "The total drainage area upstream of the most upstream point."; `DSContArea`: "The total drainage area upstream of the most downstream point." (same page; units not stated there; the model table's values are in m², by their size, read while planning).
- **Yearly values [S]:** "Flows are reported as the average that occurred over the following interval (hour, day, month, or year)." and "All values are in cubic meters per second." (http://training.geoglows.org/rfs/datasets/retrospective/). `Q` is not defined on any page; `daily.zarr`'s own attributes call it "Discharge at catchment outlet" (read 2026-12-05).
- **Bucket name:** the registry names `geoglows-v2-retrospective`; the bulk-download page and the bucket itself serve `s3://geoglows-v2/retrospective/`. The bucket read is `geoglows-v2`.
- **Skill against gauges:** no numbers on any page read, and nothing on Canada or BC. The 2022 paper (doi:10.1111/jfr3.12859) answered 403; Hales et al. 2023 (doi:10.1016/j.jhydrol.2023.130279) and Sanchez Lozano et al. 2025 (doi:10.1016/j.envsoft.2024.106235) are named on http://training.geoglows.org/publications/ and were not read. GEOGLOWS's skill in BC is untested before this move.

## Decisions taken at the resume (2026-12-06)

- **PR 1 leaves `scripts/runoff_products_compare.R` untouched (decision 3), so it refuses the amended rule file until PR 2 moves its `rule_commit`.** The guard fails closed with its own message ("an amendment is dated in the rule file and this commit moved with it"); the tracked report stays the report its code made. Phase 3's last item (the `rule_commit` move, the byte-prefix assertion and the sanity line) moves to PR 2.
- **The crosswalk carries no zone.** `cal$zone` is the argmax of the zone shares, which blending changed (042b51cc4a differs from 768876badf only in the zone shares), while the gauge set and `cal$area_km2` are the same in both runs. So the crosswalk table and report hold no value that moves with the fit, and the unmatched gauges by zone are reported in the compare report (PR 2), by the fit it scores. The crosswalk report gives them by reason and by area class.
- **No BC reach is read before the registration commit:** `vpu-boundaries.gpkg` and every unit's streams are fetched after it.

## Errors Encountered

| Error | Resolution |
|-------|------------|
