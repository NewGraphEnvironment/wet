## Outcome

Move 32 (#270, batch 37, #249) built `catchment/fwa/v1`, the whole-station temperature baseline's eight catchment traits on every Freshwater Atlas segment, with the point a prediction is made at. The traits are the station recipe read at the polygon `fwa_streams_watersheds_lut` gives each segment (the province run's five upstream means, log upstream area, glacier and lake cover summed with `wet_upstream_sums()` and irregular pairs), with `bc_fraction`, `coverage` and a `trait_status` that flags segments rather than dropping them. `scripts/segment_traits.R` builds and checks it, `scripts/segment_traits_lib.R` holds the recipe and the checks, `wet_segment_traits()` reads it, and crate 0.24.0 carries the schema (crate#86, merged and released here at the owner's choice). The province build reproduces the frame's polygon and eight traits at all 209 stations. The smoke build's midpoint gap turned out to be PostGIS's PROJ applying the US Washington–Oregon HARN grid south of 49.46° N; the owner chose to pin EPSG:1188's no-shift step, and the air tree's point is #283. The six-round code check found the checks leaning on the producer more than they said: the frame report was missing from the upload guard, the status check called `trait_status()` itself, then read its shares from the parts, and the pairwise check divided by the producer's area. Each now reads a source apart from the build, and the research file says what each check shares. The loader is #274; the upload waits on anonymous reads for `catchment/*`. What is known: [`research/catchment_traits_segments.md`](../../../research/catchment_traits_segments.md).

## Measurement

- The province build, on the machine with the full province run (`768876badf`, fwapg 5d50cc1, crate 0.24.0): 246 parts, 4,907,441 rows, 326,710,801 bytes, in 5 min 29 s to 7 min 41 s over five builds. Every build gave parts md5 `e03da9dd748252dabf0fa53fac9da59c`, and the two at each of d577d6da and 930a3e36 gave byte-identical reports.
- Statuses, all segments / main-flow tree: no_watershed 369,217 / 2,941; other_line 96,431 / 65,634; partial 60,872 / 60,872; no_value 0 / 0; own 4,380,921 / 4,380,921. The tree's no_watershed and other_line counts equal the ones measured on the database before any code (2,941 and 65,634), and the frame's stations split 206 own and 3 other_line.
- Checks: frame 1,881 values, largest difference 1.1e-14; pairwise cover 15,084 values, 1.1e-14; midpoint 2,000 segments, 9.2e-14 degrees once pinned; status and shares on all 4,907,441 rows, 0 differing. Each turned red on a mutated copy (the table is in `findings.md`).
- The midpoint gap: over 24,443 sampled segments the Albers midpoints agree to 2.3e-10 m; the transform alone differs at 463 (1.9 %), up to 2.27e-5 degrees, all at latitude 48.42–49.46. That moved the published point from PostGIS's default to a pinned datum step, and filed #283 for the air tree.
- Cover above 1: 94 polygons, by float rounding alone (largest 1 + 8.9e-15). The report printed "largest 1" until build 1 showed it, and now prints the excess.
- 2,187,565 of the tree's 4,507,427 segments with a polygon (48.5 %) share it with another tree segment, at most 387 on one polygon. The reader takes 0.022 s for one segment and 0.166 s for BULK's 32,472 on a local copy.
- Wrong turns: the smoke build's tree-count FAIL was `identical()` on integer against double sums, not a count. The midpoint was first suspected of interpolating differently, which a probe ruled out before the transform was tested.

## Evidence

`data/logs/270/segment_traits_*` in the main checkout of the machine that holds the full province run (the smoke build, builds 1 to 5, the mutation run and the facts probe).

## Owed

- The upload (`WET_PUBLISH=1 Rscript scripts/segment_traits.R`), the owner's, once anonymous reads are opened on the tree's prefix; the report it rewrites is committed after it
- After the upload: the reader over HTTPS for one group, timed, the time added to `research/catchment_traits_segments.md`; the `traits` node of `inst/vignette-data/temperature_chain_nodes.csv` moves to `in_place` when the article is next revised; mark #249 done by hand once the upload has landed

Closed by: the pull request for branch 270-backlog-move-32-catchment-traits-per-seg
