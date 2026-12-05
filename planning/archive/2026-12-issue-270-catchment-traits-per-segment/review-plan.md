# Plan review of #270 (backlog move 32: catchment traits per segment), 2026-12-03

Blockers raised: 2
Owner forks: 4

A Plan reviewer read the drafted plan against #270, #249, the backlog's batch 37 and the code at 13c53e4a, and ran four read-only counts on a local fwapg. Each finding was probed before it was folded or declined. Claims of the plan it confirmed by reading: the station's polygon comes from `fwa_streams_watersheds_lut`; the upstream files carry `wscode`, `localcode` and `area_m2`; the tree ID, part key, table name and receipt summary rules accept the names of decisions 1(a) to 1(c); `wet:::wet_timebase()` and `wb_key_dir()` behave as written. Not verified by anyone: that fwapg's SQL `FWA_Upstream` equals `wet:::wet_fwa_upstream()` on irregularly coded polygons (the pairwise check with irregular polygons in its sample is what tests it).

## Blocker

- **The BUILD cannot run before crate's release, and the draft said both things.** Confirmed: `scripts/air_publish.R` fetches the schema at the installed crate's release tag and stops otherwise. Folded: Phase 4 opens with the released schema or a stop; the "branch build" owed item is gone; no bypass (Decided at the gate).
- **A bundled example tree cannot fit R's 100-byte tarball path.** Confirmed by counting: the 1(a) key is 90 bytes, 102 under `wet/inst/tr/`; the air tree's is 97. Folded into decision 1 as the owner's (the stored key, or an example built in a temporary directory), and `devtools::check()` added to Phase 6. Counted as an owner fork.

## Gap

- **The loader change was under-specified** (one `*_feature_id` column required; a primary key ending in the time column and `period`). Confirmed in `R/wet_db_load.R`. Folded with the scope finding below: the loader is its own issue.
- **Editing `R/wet_catalog.R` and `R/wet_db_load.R` stales the built, not yet uploaded air tree** (`air_code_files`). Confirmed. Folded: this move edits neither.
- **How `WET_DATA_ROOT` reaches the caches was not said**; the taken code builds its paths from `data/` literally and needs `conn`. Confirmed. Folded: `trait_caches(conn, root)` in Phase 1, the run and the frame under the root in Phase 3.
- **No rule for cache keys that differ from the frame's.** Folded: refused in Phase 3.
- **#270's third gate item was decided, not offered.** Folded: open decision 6. Owner fork.
- **Decision 2 lacked the count that separates its options.** Confirmed by a count: the lookup holds 4,538,224 rows and 369,217 of 4,907,441 segments have none. Folded into 2(a).
- **The file-list test as copied would miss the `tb_take()` files.** Folded into Phase 3.

## Ordering

- **Phase 1 needs decisions 2, 5 and 6**, not none. Folded: its heading, the renaming point (only `trait_conform()` and the reader), and what to do when the issue body holds no answers.
- **Phase 4 depends on the crate release.** The first blocker.

## Assumption

- A relative tolerance is undefined at zero (glacier cover is 0 at 113 kept stations). Folded: `trait_tol`'s definition and a test on a zero pair.
- `identical()` on `log_area` assumes one math library. Folded: area identical, `log_area` at 1e-12.
- "Traits null exactly where the status says" would stop on a polygon with no covered area upstream. Folded: nullability per status; `no_value` on `!is.finite()`.
- Cover above 1 is plausible over every polygon. Folded: published as computed, counted in the report.
- Another province run: the frame's may be gone. Folded: stop and report, loosen nothing.
- A frame station can be `other_line`. Folded into decisions 2(b) and 2(c), and "every kept station of the frame the report names" in place of a count.
- Cache rows in no basin. Folded: the line passes only at zero.
- Checked on the local database and fine: no polygon with a null code, every lookup polygon present, no zero area, no empty geometry, 24 basins.

## Scope

- **The loader is separable.** Accepted: its own issue naming move 32, as #270's body says a second piece is filed; here only a test that `wet_db_load()` stops on the dataset.

## Acceptance

- `trait_check_status()` could not fail on `own` against `other_line` from the row alone. Folded: recomputed from columns fetched apart.
- "The status counts add up" cannot fail. Folded: the tree's counts held to the ones measured during exploration.
- A second BUILD byte for byte was unreachable as written (the dirty guard, the commit line). Folded: Phase 4's procedure.
- The pairwise sample might meet no irregular polygon. Folded: they are added to it.
- Phase 4's mutations must each test the check named. Folded.
- The fixture's expected values need an independent source. Folded: the oracle in `tests/testthat/helper-fwa-upstream.R`.
- The frame has no group column. Folded: every group passed; one segment read from every part.

## Owner forks the review raised

- What a segment's traits are computed at: the lookup polygon's outlet against #249's "upstream of the segment's downstream end". Open decision 5.
- The recipe as it stands or a shared function. Open decision 6.
- Merging with the tree built and not uploaded. Open decision 7.
- The stored key against the example tree's path length. Open decision 1.

## Files the plan names

```
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_lib.R
scripts/wb_small_basin.R
scripts/wb_fit_lib.R
scripts/wb_province.R
scripts/pcic_routed_lib.R
scripts/air_publish.R
scripts/air_publish_lib.R
R/wet_segment_traits.R
R/wet_upstream_sums.R
R/wet_upstream_means.R
R/wet_ws_fetch.R
R/wet_cv_folds.R
R/wet_station_snap.R
R/wet_catalog.R
R/wet_db_load.R
R/wet_segment_monthly.R
R/wet_air_daily.R
inst/receipt/
tests/testthat/test-segment_traits_lib.R
tests/testthat/test-wet_segment_traits.R
tests/testthat/test-air_publish_lib.R
tests/testthat/test-wet_db_load.R
tests/testthat/helper-fwa-upstream.R
data-raw/air_example_data.R
data-raw/traits_example_data.R
data/checks/temp_baseline_frame.txt
research/catchment_traits_segments.md
research/temperature_network_model.md
research/air_temperature_segments.md
research/README.md
inst/vignette-data/temperature_chain_nodes.csv
planning/backlog.md
_pkgdown.yml
DESCRIPTION
NEWS.md
CLAUDE.md
```
