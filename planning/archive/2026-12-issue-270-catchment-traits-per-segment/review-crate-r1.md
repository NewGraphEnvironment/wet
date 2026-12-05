# Review, crate branch catchment-fwa-v1-segment-traits (b1e48cc), round 1

Scope: `git diff origin/main...HEAD` in /Users/airvine/Projects/repo/crate-270, read against wet's
`scripts/segment_traits_lib.R` (committed 413a131b, plus the uncommitted part constants and
`trait_conform()`), `scripts/temp_baseline_traits.R`, `scripts/wb_province.R`,
`R/wet_upstream_means.R`, `R/wet_snow_normals.R`, `scripts/pcic_routed_lib.R`, and the sibling entries
on crate main. Probes: the new test file and `test-crt_registry_integrity.R` run in a scratch
worktree (11 and 841 passes, no failures); the registry row's `canonical_cols` equals the YAML's
column names in order (`identical()` TRUE); a mutated registry row (one column dropped, two swapped)
was run against the integrity tests; fwapg on 127.0.0.1 queried for FWA polygons outside BC; issues
crate#68, crate#85, wet#249 and wet#270 exist with matching titles; the Hive key values
(`historical`, `ERA5-Land`, `wet_upstream`) match `trait_scenario`, `trait_forcing` and `trait_source`.

- **segment_traits.yaml:105-107 (`coverage` note), :55-58 (`partial`), :21-25 (description): "on
  the trait grids" says the wrong thing.** `coverage` is `wet_upstream_means()`'s `w__ / a__`. The
  cover comes from `wet_ws_sample()` on `layers.tif`, which `scripts/wb_province.R` masks to "one
  analysis mask: a cell counts only where every one of these layers has a value". Those layers are
  the water balance's own: climr precipitation and temperature, CGIAR AET, the DEM and the BC
  Hydrologic Zones raster (`zone`). The zones layer covers BC only, so the mask stops at the border
  even where the DEM and ERA5-Land go on past it. The snow layers are filled onto the mask and cannot
  move it. **Misreading:** for a cross-border basin, a reader takes `elev`, `e_km` and the snow means
  as covering the whole upstream area wherever the DEM and ERA5-Land reach, and takes `coverage` < 1
  as a gap in those grids. In fact the means leave out everything outside the balance's mask, and
  `coverage` tracks `bc_fraction`. **Fix:** say what sets the footprint, in the wording the sibling
  `watershed_monthly` uses ("Share of the upstream area the balance's inputs cover"). For example:
  "Share of the upstream area on the water balance's analysis mask (cells where every one of its
  layers has a value, the BC hydrologic zones among them, so it stops at the BC border); the five
  means are over this part." Use the same words in `partial` and the description. The decision's
  line "The other six come from the DEM and the Freshwater Atlas" (`20261203_catchment_traits_fwa.md`:33)
  needs the same qualifier: `e_km` and `n_km` are the 30″ grid's cell centres, and the five means'
  footprint is the balance's mask.

- **segment_traits.yaml:22-24 (description): the parenthetical calls all five means 1981-2010
  normals.** It reads "area-weighted means over the part of the upstream area on the trait grids
  (1981-2010 normals on a 30-arcsecond grid)". Only `snowmelt_doy_50` and `swe_max` are normals.
  `elev` is the GLO-90 DEM resampled to the grid, and `e_km` and `n_km` are cell-centre coordinates.
  **Misreading:** a reader thinks `elev` is some period's mean, or that all five come from one
  climate product. **Fix:** "(on one 30-arcsecond grid: the DEM, the cell centres' BC Albers
  coordinates, and the 1981-2010 ERA5-Land snow normals)". The decision's "The traits are 1981-2010
  normals and accumulated areas" (:24) has the same slip. Elevation and position are neither.

- **segment_traits.yaml:56-58 (`partial`): "each trait as computed" hides NA means.**
  `wet_upstream_means()` sets every mean to NA where `w__` is 0, that is where `coverage` is 0. fwapg
  holds FWA polygons whose interior point is outside BC: 266 polygons, 26,486 km², in nine border
  groups (LIAR, UPLR, FLAT, KOTL, ALSE, TATR, YUKN, ATLL, TESL). A headwater polygon there has
  `coverage` 0 because the mask is BC-only. Segments read at such polygons are `partial`, with `elev`
  through `swe_max` NA and `log_area`, `glacier` and `lake_cover` present. The note leads a reader to
  expect NA only under `no_watershed`. `no_value` is no help here: `partial` is tested first, so in
  practice `no_value` is reached only by a non-finite trait at coverage ≥ 0.95. **Fix:** "partial:
  ... each trait as computed, the five means NA where coverage is 0."

- **segment_traits.yaml:60 (`own`): "reads its own polygon, whole" overstates.** `own` needs only
  `bc_fraction >= 0.95` and `coverage >= 0.95` (`trait_min_frac`), not 1. **Misreading:** a reader
  takes `own` to mean the means cover the entire upstream area, and filters on it expecting
  `coverage == 1`. **Fix:** "own: the segment reads its own polygon, at least 95 % of the upstream
  area is inside BC and on the mask, and every trait is finite."

- **inst/extdata/crate_registry.csv:12, tests: the integrity guard would not catch a mismatch here.**
  `test-crt_registry_integrity.R:95` checks only `setdiff(from_registry, from_schema)`, by design,
  because bcfp's row lists a subset. A row that drops a schema column or reorders columns passes.
  Probed: dropping `coverage` from the row and swapping the first two names, the integrity file ran
  with 0 failures. The row is exact today, so this is not a defect. But the brief's premise, that the
  integrity tests hold the row to the YAML in order, is false. **Fix (optional):** add one
  expectation to `test-crt_catchment_traits.R`: `expect_identical(strsplit(entry$canonical_cols,
  ",")[[1]], cols)`. Wet's `trait_conform()` already holds its `trait_cols` to the conformed names,
  so the YAML order is guarded on wet's side. The registry row is not.

- **segment_traits.yaml:92-96 (`swe_max`), :86-90 (`snowmelt_doy_50`): the cap and the coast fill.**
  `wet_snow_normals()` caps each ERA5-Land 0.1° cell's 1981-2010 **mean** at 3,000 mm (perennial snow
  on glacier cells), before the bilinear resample to 30″. "each cell capped at 3,000 mm" reads as a
  cap on each year's peak, or on the published grid. `wb_province.R` also fills mask cells that
  ERA5-Land leaves empty (the sea edge) from their neighbours, by repeated 3 × 3 means; neither note
  says so. **Misreading:** a reader assumes coastal snow values are ERA5-Land's own. **Fix:** "...
  each ERA5-Land cell's 30-year mean capped at 3,000 mm (glacier cells' perennial snow), resampled
  bilinearly to the 30″ grid, and filled from neighbouring cells where ERA5-Land has none (the
  coast)". The fill sentence fits once in the description if the notes are to stay short. Low.

- **segment_traits.yaml:67 (`point_x`): not yet verifiable on wet's side.** Wet has no code yet that
  makes this dataset's point: `scripts/segment_traits.R` does not exist, and the lib only passes
  `seg$point_x` through. The note copies air's wording, and air's query is
  `ST_LineInterpolatePoint(ST_Force2D(geom), 0.5)` on the BC Albers geometry. When the build is
  written, hold it to that query, or reuse it, so the two datasets' points agree. Nothing to change in
  crate now.

What else was checked, without findings:
- Types and wet's arrow types agree: int32 ids, utf8 group and status, float64 for the rest.
- `required: true` with NA allowed matches the siblings.
- The `trait_status` order and the `other_line` rule match `trait_status()` and
  `routed_own_line_sql`.
- The 95 % threshold equals `trait_min_frac`.
- `log_area` is `log10(upstream_area_m2 / 1e6)` over the accumulated FWA polygon area.
- `glacier` and `lake_cover` are cache area summed over `FWA_Upstream` divided by the province run's
  upstream area, with lakes plus manmade waterbodies, unclamped.
- `e_km` and `n_km` are lon/lat cell centres projected to EPSG:3005, divided by 1000.
- One part per watershed group, and the Hive keys are not declared as columns.
- The decision's structure and headings match `20261127_air_temperature_fwa.md`.
- The NEWS bullet's form matches the 0.22.0 air entry.
- The CLAUDE.md line is in place.

## Resolution (2026-12-03)

All six folded at crate 41d06d6: the coverage mask named as the water balance's analysis mask (BC hydrologic zones among its layers, so it stops at the border) in the description, `partial` and `coverage`; the parenthetical says which means are normals; `partial` says the five means are NA at coverage 0; `own` says 95 %; `swe_max` says the cap is on each ERA5-Land cell's 30-year mean; the registry row now held to the YAML's order by the new test. The point (last bullet) is held in wet's build to the air tree's SQL. The same wording fixed in wet's reader docs and library comments.
