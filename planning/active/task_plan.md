# Task: Backlog move 32: Catchment traits per segment (#270)

**If we do it:** a model fitted at stations can be run at every reach, because the traits it reads and the point it predicts at exist there, computed one way. **If we never do:** a prediction away from the stations has nothing to read, and each attempt computes the traits its own way.

Move 32 of `planning/backlog.md` carries one batch (37) with one member, #249: the whole-station baseline's eight catchment traits (`tb_traits` in `scripts/temp_baseline_lib.R`: `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, `log_area`, `glacier`, `lake_cover`) for every stream segment, with the point a prediction is made at, shown equal to the holdout frame's at every station of the frame, with the segments that have none listed by reason, published as wet's per-segment products are.

## What the exploration found (2026-12-03, at 13c53e4a)

- **The station recipe reads a polygon, not a point.** `wet_station_snap()` gives a station the fundamental watershed that `fwa_streams_watersheds_lut` holds for its segment, and `scripts/temp_baseline_traits.R` reads the province run's upstream means at that polygon (`data/wb/<key>/upstream/<CODE>.rds`: `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, `bc_fraction`, `coverage`, `upstream_area_m2`, with `wscode`, `localcode`, `area_m2`), and sums glacier and lake area over the polygons `wet:::wet_fwa_upstream()` calls upstream of it. So "the station recipe at every segment" is: the segment's polygon from the same lookup, then that polygon's eight traits. Segments that share a polygon share their traits, whichever point is published.
- **The five means already exist for every polygon** in the province run; only glacier and lake cover need accumulating for all of them. The stations' pairwise loop does not scale to about 3.2 million polygons; `wet_upstream_sums()` with `wet_upstream_irregular()` pairs is how the province run accumulates, and the upstream files carry the codes it needs.
- **The tree and the lookup, measured on a local fwapg holding the main-flow tree** (`whse_basemapping.fwa_stream_networks_mainflow_tree`, 4,510,368 segments in 246 watershed groups; columns `linear_feature_id`, `watershed_group_code`, `blue_line_key`, `source`, `upstream_area_ha`): 4,441,793 segments (98.48 %) have a lookup row whose polygon is on the segment's own line (`routed_own_line_sql` in `scripts/pcic_routed_lib.R`); 65,634 have a lookup row whose polygon is another line's (57,863 reattached side channel, 7,598 main flow, 173 followed); 2,941 have no lookup row (2,243 + 110 main flow, 584 reattached, 4 followed). `fwa_watersheds_poly` holds 3,245,453 polygons; `fwa_stream_networks_sp` 4,907,441 segments (the air tree's count).
- **The frame** is `frame_edfbc29809.rds` (209 kept stations, province run `768876badf`, glacier cache `glacier_ws_a2874d628d.rds`, lake cache `lake_ws_37795e2f7b.rds`; `data/checks/temp_baseline_frame.txt`). It is gitignored, so the build's machine needs a copy under its `data/temp_baseline/`.
- **A new published tree needs** (from `air_temperature/fwa/v1`, the newest): a crate schema at `inst/extdata/schemas/nge/<dataset ID>.yaml` in a crate release (the build fetches the schema at the installed crate's release tag and refuses otherwise); a receipt declaration `inst/receipt/<id with / as _>.yaml`; part keys `wet:::wet_part_parse()` accepts (`<unit>_<word>/scenario=/forcing=/source=<word>_<word>/part-<code>.parquet`; a tree ID is `<variable>/<network>/v<n>`); a BUILD that reads its parts back and checks them with code that did not make them; a tracked report with no time, host or path; `WET_PUBLISH=1` for the upload, refused without a committed report naming the tree's digest; anonymous reads opened on the prefix, a bucket-policy change made outside this repo.
- **The loader has no path for a table with no time column:** `wet:::wet_timebase()` stops on any timebase but `monthly` and `daily`, and `wet_db_load()` filters on that column.
- **The full province run is not on every machine:** a reduced bundle holds 335 polygons. `wb_key_dir()` reads `data/wb` literally, so a worktree reaches the run by a link or runs from the main checkout.
- Installed and current: crate 0.23.0 (its latest release), cd 0.6.13. Move 28 (the refit) and move 31 (the baseline on the logger pool) are open and unmerged; no pull request is open.

## Decided at the gate

No one approved this plan in the pane: it was drafted for the coordinator's plan gate, and reviewed before the park (`review-plan.md`; each phase says what the review changed). The stored-data and scope forks were offered with recommendations, and the owner answered each (a), below; the phases are written for those answers. Decided here, as mechanism (the plan, 2026-12-03):

- **The loader is its own issue, not this pull request** (the review). #249's "the published parts load by segment id for any watershed group" is met by the reader. `wet_db_load()` needs more than a time column removed (it requires exactly one `*_feature_id` column, and its primary key ends in the time column and `period`), and `R/wet_db_load.R` and `R/wet_catalog.R` are in `air_code_files`, so any edit to either refuses the upload of the air tree that is built and not yet uploaded. This move edits neither file; Phase 2 files the loader as an issue naming move 32, as #270's body says a second piece is filed.
- **Glacier and lake cover are accumulated with `wet_upstream_sums()` and `wet_upstream_irregular()` per basin,** held to the stations' pairwise test (`wet:::wet_fwa_upstream()`) at the frame's stations and at a seeded sample of polygons in every basin, irregular polygons among them. The owner accepted this second implementation (decision 6).
- **File names:** `scripts/segment_traits.R` (the backlog's name) and `scripts/segment_traits_lib.R`; library functions carry the prefix `trait_`; the reader is `wet_segment_traits()`; the report is `data/checks/segment_traits_<province run key>.txt`. The library keeps the frame's trait names throughout and renames nothing (decision 4).
- **Tolerances, declared in the library as `trait_tol`:** the five means and `upstream_area_m2 / 1e6` (the frame's `area_km2`) `identical()` to the frame's; `log_area` within a relative 1e-12 (another machine's `log10()` may differ in the last bit); glacier and lake cover equal when both are zero, otherwise `abs(a - b) <= 1e-9 * max(abs(a), abs(b))`. If the frame check fails because the run read is not the one the frame names (move 28 merged first), the build stops and reports; no tolerance is loosened.
- **Cover is published as computed:** no clamp; the report gives the count of polygons above 1 and the largest value.
- **No bypass of the schema guard:** the BUILD runs only against a released crate that holds the schema, so Phase 4 waits on the owner's crate release.
- The issue has one comment, the claim notice; it asks for nothing.

### Answered by the owner (#270's body, "Answered at the plan gate, 2026-12-03"), every one (a)

1. **Dataset ID, keys, family:** tree `catchment/fwa/v1`, dataset `catchment/fwa/v1/segment_traits`, parts `segment_traits/scenario=historical/forcing=ERA5-Land/source=wet_upstream/part-<GROUP>.parquet`, one per watershed group; table `catchment.fwa_v1_segment_traits`; crate source family `nge`. The key is 90 bytes, so no example tree is bundled under `inst/`: the reader's example and tests lay out a tree in a temporary directory from one small bundled file.
2. **Rows:** every segment of `fwa_stream_networks_sp` with a `trait_status`, first match: `no_watershed` (no lookup row; traits null), `other_line` (the lookup polygon is another line's; traits kept, flagged), `partial` (`bc_fraction` or `coverage` under 0.95; traits as computed), `no_value` (a trait not finite; traits as computed), `own`. The report counts the main-flow tree's segments by status.
3. **Point:** the segment's midpoint along its line, `point_x`, `point_y` in WGS 84 degrees, by the air tree's SQL.
4. **Columns:** `linear_feature_id`, `watershed_group_code`, `watershed_feature_id`, `trait_status`, `point_x`, `point_y`, `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`, `log_area`, `glacier`, `lake_cover`, `bc_fraction`, `coverage` (units in the schema's notes).
5. **Computed at:** the outlet of the lookup polygon (the station recipe); #249's body is reworded to say so.
6. **Recipe:** neither baseline file is edited; cover is accumulated by the new library and held to the stations' pairwise sum.
7. **Merge:** the pull request opens saying it waits on the owner for anonymous reads and the upload; the merge may go ahead with the upload owed and #249 open until it lands.

## Phase 1: The recipe for every polygon, and its checks, on a made-up basin

Needs open decisions 2, 5 and 6 (the review: the status set, its order and what is nulled are decision 2).

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 270 270-backlog-move-32-catchment-traits-per-seg --batch 37` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing, write the line under `## Open decisions` and stop
- [x] Read the owner's answers in the last `### Answered at the plan gate` subsection of #270's body, record each under "Decided at the gate" and take it out of `## Open decisions` (the heading goes with the last one); an answer other than (a) is folded into the phases it moves before they start, and 5(b) stops the build for a new plan. Where the body has no such subsection, ask the owner the decisions this phase needs before building on them
- [x] `tests/testthat/test-segment_traits_lib.R` first, failing: a made-up basin of about a dozen polygons with one irregular polygon (local code not under its watershed code), glacier and lake area on some, a pair with zero cover, one polygon partly outside BC, one with no covered area upstream; segments on their polygon's own line, a side channel, a connector in another stream's polygon, one with no lookup row. Expected upstream sums come from the brute-force oracle in `tests/testthat/helper-fwa-upstream.R`, not from `trait_ws()`
- [x] `scripts/segment_traits_lib.R`: `trait_ws()`, one basin's upstream frame with its glacier and lake area and irregular pairs to the eight traits, `bc_fraction` and `coverage` per polygon (`wet_upstream_sums()`; cover over the province run's `upstream_area_m2`; `log_area` as `log10(upstream_area_m2 / 1e6)`, the frame's formula); `trait_tol`
- [x] `trait_caches(conn, root)`: one function that presets `conn`, `gl_dir` and `out_dir` (under `root`) in an environment and takes only `q_glacier`, `gl_table`, `gl_key`, `f_gl` from `scripts/wb_small_basin.R` and `q_lake`, `lk_table`, `lk_key`, `f_lk` from `scripts/temp_baseline_traits.R` with `tb_take()`. Nothing at the library's top level touches a database, so the tests need none
- [x] `trait_status()`: the first-match dispatch of decision 2, with a test that holds its order (a row that meets two conditions gets the earlier status) and, per status, which columns may be null (`no_watershed`: all traits; every other status: each as computed; `no_value` is defined on `!is.finite()`)
- [x] The checks, each returning compared, differing and the largest difference, and each shown able to fail on a mutated copy of the fixture: `trait_check_frame()` (the polygon and the eight traits at every kept station of a frame, at `trait_tol`, with a test on a zero pair); `trait_check_pairwise()` (cover by the stations' pairwise sum at a seeded sample of polygons, the size and seed fixed in the library, plus polygons that have an irregular pair; dropping the irregular pairs turns it red); `trait_check_status()` (each row's status recomputed from columns fetched apart from the build's query: the segment's blue line, watershed key and code, and the polygon's code from the upstream file)
- [x] Glacier or lake area in a cache row whose polygon is in no basin of the run: a report line that passes only at zero

## Phase 2: The stored shape: the schema, the reader

Needs open decisions 1 to 4.

- [ ] In crate, first, so its release overlaps the work here: an issue for the schema, then a pull request adding `inst/extdata/schemas/nge/<dataset ID>.yaml` (every column's type, whether it is required, and a note that gives its unit, its rule and when it is null), the registry row, a decision file beside the air tree's saying why the ID and keys are what they are, and a NEWS line. Its merge and release are the owner's: say so in the pull request and in the report. Until the release the tests that conform skip without the schema, as the air tests do, or run against the branch's install in a scratch library
- [ ] A wet issue for the loader, naming move 32 and placed nowhere in `planning/backlog.md`: `wet_db_load()` for a dataset with no time column (the id column named, the key `(scenario, forcing, source, linear_feature_id)`, the `where` with no time term, one named no-time case in `wet:::wet_timebase()` in `R/wet_segment_monthly.R` with its stop kept for every other word), and that it lands after the air tree's upload or with an air BUILD rerun. Here, only a test that `wet_db_load()` stops on this dataset; no edit to `R/wet_db_load.R` or `R/wet_catalog.R`
- [ ] `inst/receipt/<tree ID with / as _>.yaml`: inputs `province_run` (the run's key), `fwapg` (`WET_FWAPG_COMMIT` with the stream table's and the lookup's row counts), `glacier` and `lake` (the caches' keys); settings `crate_version`, `point`, `min_frac`; summary `parts` and the dataset's rows
- [ ] `trait_conform()` and `trait_part_write()` in the library, on the air library's pattern: conform to the crate schema and stop if conforming changed a column or a null count; the dataset's own invariants (unique non-null key, status in the set, nulls only where the status allows); parts ordered by key, written to a temporary file and moved, typed explicitly, holding no time, host or path
- [ ] `R/wet_segment_traits.R`: `wet_segment_traits(segments, groups, catalog = NULL)` reads the dataset through duckdb, one row per segment in the order given, a segment the parts do not hold as a row of `NA` with `trait_status` `NA`; `groups` required, so only those parts are opened; roxygen with a runnable example
- [ ] The example and the tests' tree, by decision 1: under 1(a), one small bundled file and an internal helper in `R/` that lays it out as a tree with a manifest in a temporary directory; under 1(b), `data-raw/traits_example_data.R` writes `inst/tr/` with the library's writer. `tests/testthat/test-wet_segment_traits.R`: order kept, a missing segment, a missing group refused, a catalog of another tree refused
- [ ] `_pkgdown.yml` reference entry for the reader; `devtools::document()`; `pkgdown::check_pkgdown()`

## Phase 3: The build script

- [ ] `scripts/segment_traits.R`, BUILD by default and `WET_PUBLISH=1` for the upload, on `scripts/air_publish.R`'s pattern: refuses uncommitted `R/`, `scripts/`, `data/checks/`, `DESCRIPTION` or `inst/receipt/`; removes the old manifest and receipt first, so a refused build leaves no tree to publish; `WET_DATA_ROOT` for the tree, the caches and the frame (`tb_frame_read(dir = <root>/temp_baseline)`), and the province run found under `<root>/wb` by the library's own lookup (one complete run), since `wb_key_dir()` reads `data/wb` literally
- [ ] Inputs held before any part is written: one complete province run (`upstream/_complete`), refused when a segment's polygon is in none of its basins' files (a reduced bundle); polygon ids unique once the basins are bound; the frame; both cache keys equal to the frame's `provenance$glacier` and `$lake` and both files present, refused otherwise (the build does not run the province-wide intersections itself); the installed crate's schema equal to the one at its release tag, with no bypass; `WET_FWAPG_COMMIT`; the database probed with `connect_timeout = 10`; the tree table present, its row count read
- [ ] The traits for every polygon: `trait_ws()` per basin of the run, with that basin's irregular pairs refetched, bound into one table
- [ ] The segments, one watershed group at a time, ordered by the key's index with no other sort or aggregate in the database (its temporary space has run out before): the segment, its group, its lookup polygon, the own-line test, the midpoint by the air tree's SQL; joined to the polygon table in R, given a status, conformed, written, and read back from disk for every check after
- [ ] The checks, none through the code that made the parts: the row count against the stream table and no key twice; every main-flow tree segment with a row; the tree's counts with no lookup row and off their own line equal to `findings.md`'s (2,941 and 65,634) when the tree table holds 4,510,368 rows, and reported with the difference otherwise; `trait_check_status()` over every row; `trait_check_frame()` at every kept station of the frame the report names, read through `wet_segment_traits()` with every group passed (the frame has no group column), with those stations counted by status; one segment read from every part; `trait_check_pairwise()` in every basin, on polygons read back from the parts; the point recomputed with sf (`st_line_sample()` at half the line, in BC Albers, then to degrees) at a seeded sample of segments, within 1e-7 degrees
- [ ] The receipt, the manifest (`wet:::wet_receipt_write()`, `wet:::wet_manifest_write()`, the source's description and how to cite it: the Freshwater Atlas, the province run's inputs for the five means, the glacier and waterbody layers) and the tracked report: the build's commits and inputs, both cache keys beside the frame's, segments by status for all segments and for the tree by its `source` class, by watershed group, polygons with cover above 1 and the largest, each check's line, the tree's parts digest, the live-build line
- [ ] `trait_code_files`, the files whose change since the build's commit refuses the upload, with a test that derives the list from the calls the scripts make, as `tests/testthat/test-air_publish_lib.R` does, and also from the file argument of every `tb_take()` call (`scripts/wb_small_basin.R`, `scripts/temp_baseline_traits.R`)

## Phase 4: The province build, where the full province run is

- [ ] Before building: the member re-check of Phase 1, again; and the installed crate is a release that holds the schema. If it is not released, write that under `## Open decisions` as waiting on the owner's crate release and stop: #249's report waits on it
- [ ] Commit first, then touch nothing the run reads while it runs. Where the run is: one complete province run, the frame file the tracked frame report names and both cache files under the data root, an fwapg holding the main-flow tree and the lookup, room on the database's volume; the run's key recorded beside the frame's (`768876badf`)
- [ ] BUILD, its log under `data/logs/270/` in the main checkout, timed with `date -u` at start and end
- [ ] A second BUILD at the same HEAD, with the first report moved aside uncommitted (an untracked report under `data/checks/` trips the dirty guard, and a commit between the builds would move the commit line): the parts' digest and the report byte for byte the first's; then the report is committed
- [ ] Each check run on a mutated copy of the built parts turns red, each mutation chosen so the check named is the one tested (a trait moved at one frame station's segment; a status swapped from `own` to `other_line`; a point moved at a sampled segment; a row dropped), the table kept in `findings.md`
- [ ] Every line of the report reads `pass`
- [ ] The reader on the built tree: one segment, and a whole watershed group, each timed

## Phase 5: What is known, written down

- [ ] `research/catchment_traits_segments.md`, new, with its header line: what the product is, the recipe and why it reads a polygon, the status counts for all segments and for the tree, how many tree segments share a polygon with another, what the checks prove and what they do not (both sides read one province run; the frame's stations are few and are gauges on rivers), the alternative not taken (sums down the tree), size and time; a row in `research/README.md`
- [ ] `research/temperature_network_model.md`: the rows "One prediction site per segment" and "Catchment traits per segment" move to in place, naming the dataset and the reader; "Where results would live" names the third tree; its Verified date
- [ ] `CLAUDE.md`: a paragraph for the tree beside the air one (scripts, library, reader, report, receipt, schemas), saying `wet_db_load()` does not load it yet
- [ ] `NEWS.md`: one bullet under a development heading, no version change
- [ ] #249's body edited to what was built (the recipe as a polygon's traits, the row set and statuses decided, the dataset ID), and #270's body gains the plan's decisions

## Phase 6: Review, archive, pull request

- [ ] `lintr::lint_package()` compared with `origin/main` per file, linter and line; `devtools::test()`; `devtools::document()`; `pkgdown::check_pkgdown()`; `devtools::check()` (the review: a tarball path over 100 bytes shows only there)
- [ ] `/code-check branch`, at least three rounds, ending on an enumeration of each fact held in two places (the column list in the schema, the library's types, the reader and the example tree; the status set; the tolerance) with what holds each equal
- [ ] `/planning-archive`, the README carrying `## Measurement` and `## Evidence` (`data/logs/270/segment_traits_*`)
- [ ] `/gh-pr-push`: the body carries `Closes #270`, `Bump: minor` on its own line, and, by decision 7, that it waits on the owner for anonymous reads on the prefix and the upload, with the one command and what its first line must read

## Owed at the end (reported, done after merge)

- [ ] The upload (`WET_PUBLISH=1 Rscript scripts/segment_traits.R`), the owner's, once anonymous reads are opened on the tree's prefix; the report it rewrites is committed after it
- [ ] After the upload: the reader over HTTPS for one group, timed, the time added to `research/catchment_traits_segments.md`; the `traits` node of `inst/vignette-data/temperature_chain_nodes.csv` moves to `in_place` when the article is next revised; mark #249 done by hand once the upload has landed

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The recipe is the stations':** at every kept station of the frame the row read through `wet_segment_traits()` holds the frame's polygon and eight traits, at the declared tolerance; a trait moved at one station turns the line red.
- **The accumulation is right where no station sits:** the pairwise sum at a seeded sample of polygons in every basin, irregular ones included, equals the range sums; dropping the irregular pairs on the fixture turns it red.
- **Every segment is accounted for:** the row count equals the stream table's, every main-flow tree segment has a row, and the tree's counts with no lookup row and off their own line equal the ones measured apart from the build.
- **A status is what its rule says:** recomputed for every row from columns the build's query did not fetch.
- **The parts are what was computed:** every check reads the parts back from disk; a second build at the same commit is byte for byte the first.
- **The reader:** unit tests on the example tree, and one segment read from every part of the built tree.
