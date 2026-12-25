# Task: Backlog move 49: The catchment tree's area on segments measured further down their river (#378)

**If we do it:** a segment partway up a river reads its own upstream area in `wet_segment_traits()`, so area no longer jumps up and back down along the upper Bulkley, and the two answers the flow tables also need (whether a row says which area it carries, and how the case is counted after a rebuild) are settled. **If we never do:** 53,833 main-flow segments (1.2 %) keep the area at the outlet of a polygon coded below them, 7,415 of them more than double their own, with the documentation saying so.

Member: #373 (batch 63). One batch, one PR. "The case" below is `sla_class() == "downstream"`: a segment on its polygon's own line whose lookup polygon has a local code below its own. "The tree's area" is `upstream_area_ha` of `whse_basemapping.fwa_stream_networks_mainflow_tree`.

## Decided at the gate

No gate ran in this pane: these are mechanism, decided while planning on 2026-12-24. The owner's five answers are in the next section, each the one the phases were written for.

- **The rule is applied to `log_area` alone, through the functions move 47 left:** `sla_class()` and `sla_rule_area()`, the latter on the log10 values, so a row outside the case keeps its stored number bit for bit.
- **The area's own check restates the rule apart from the build:** local codes compared as C-order text, by `COLLATE "C"` in the check's own query and never by R's `<`, which follows the locale (equal to the database's ltree order on all 4,507,427 tree segments with a polygon, measured while planning), the own-line rule by `trait_own_line()`, the tree's area by its own query, the polygon's area read again from the province run's files.
- **"Every other row equals the live build" is a script of its own,** `scripts/segment_area_compare.R`, on the pattern of `scripts/air_point_compare.R`: the build cannot hold that check, since the live parts are gone after the upload and its report must rerun byte for byte. It is not named `segment_traits_*`, because two scripts take the one report that matches that pattern.
- **The earlier parts are set aside before the build** (312 MB, digest `e03da9dd748252dabf0fa53fac9da59c`), so undoing the change needs no rebuild. The copy is kept until the next move has uploaded the flow tables. The upload script at the head of `main` refuses the old tree, since ten listed files have changed since its build: an undo runs it from a checkout at 02341dad, where none had and the report names that tree (checked in review). With a new column, wet's earlier reader has to be released again too.
- **The main-flow tree is named by the count's md5** (`178f5c304b0db6c6f289eb91bcd3b1a9` on 2026-12-22), its query and the roll-up over watershed groups moved into `scripts/segment_lut_area_lib.R`, so the build and the count give one value for one tree (review; the two group lists are the same 246 today). **The lookup is named by an md5 of its own,** over segment and polygon ids: its row count, which the receipt holds today, does not change when a segment is given another polygon.
- **`scripts/segment_lut_area.R` takes the polygon's area from the province run** (`upstream_area_m2`) and gains a check that the published area is the rule's on every segment. Its tables then keep counting what the flow tables still do, which the next move needs, where keeping the old report as a record would leave nothing to count with.
- **The five gauges in the case are named in the lib** (08JB002, 08LE020, 08LF033, 08NE039, 08NL050) and held to the tree's area; the check also fails if the set of frame stations in the case is any other. The baseline stands, as the owner decided.
- **`scripts/segment_traits.R` sources the rule's lib; `scripts/segment_traits_lib.R` does not** (review). The traits lib is also sourced alone by the air build, two comparison scripts and the example's script, and by tests from another directory, where a `source("scripts/...")` inside it fails.
- **The air tree is not rebuilt.** Its code list already differs from its build (other listed files changed since), so this edit adds nothing to what its next upload needs.
- **No version is written here:** the NEWS bullet goes under the development heading, and the PR body carries the bump.

## Decided by the owner

Answered in #378's body under "Answered at the plan gate, 2026-12-25": (a) on all five.

1. **How a row shows its area is the segment's own** — (a) a new column, `area_source`, reading `polygon` or `mainflow_tree`. The other seven traits stay the polygon's and the help says so. A table already loaded into Postgres is dropped and loaded again.
2. **Which segments take the tree's area** — (a) all 53,833, the 362 new falls and the 812 estimates included, and the help says so.
3. **Correction or new version** — (a) a correction in place, `v1`. The written rule is changed to allow it; the earlier parts are kept until the flow tables are done.
4. **When the catchment tree is uploaded** — (a) when it is built and checked. Until the next move the two trees disagree on these segments, and the help says so.
5. **crate's release** — (a) this build merges and releases it once its review is clean and its checks are green.

## Phase 1: The schema in crate (batch 63, #373)

- [x] Before building: the backlog's members re-check for batch 63, as /planning-init step 4 gives it
- [x] Read the answers in #378's body; move each answered item from "Open decisions" to "Decided by the owner"; no answer differs from the one the phases were written for
- [x] In crate, an issue and a pull request for `nge/catchment/fwa/v1/segment_traits`: the `log_area` note (over the polygons, or the main-flow tree's own area where the polygon is coded further down the river); `area_source` directly after it (string: `polygon`, `mainflow_tree`, NA where `trait_status` is `no_watershed`); the description's sentences that segments sharing a polygon share their traits, and that the traits are those over everything upstream of the polygon's outlet; the registry row's columns; the schema's test
- [x] The same pull request revises the dataset's decision note, which says a redefined trait is a new version: why this is a correction inside `v1` (answer 3). `decisions/nge/20261012_dataset_id_keys.md` states the same rule for every dataset, so the exception is worded once, there, and the dataset's note points to it
- [x] Merged and released by answer 5; the release installed; wet's `DESCRIPTION` asks for it (`crate (>= <release>)`)

## Phase 2: The rule and its checks, tests first

- [x] Tests on the made-up basin (`tests/testthat/test-segment_traits_lib.R`), failing first: a segment in the case takes the tree's area and `mainflow_tree`; one of the same code, one off its line and one coded upstream keep the polygon's area bit for bit; a `partial` row in the case stays `partial`; `no_watershed` has no `area_source`; a segment in the case with no tree area, or one not above zero, is refused
- [x] `scripts/segment_traits_lib.R`: `trait_rows()` applies the rule, `trait_cols` and `trait_arrow_types` gain `area_source`, `trait_conform()` allows it null on `no_watershed` alone; the header and `trait_source_description`, which goes in the manifest, say what `log_area` is. Its sentence that the build holds the traits equal to the baseline's at every station is no longer true of the area at the five gauges
- [x] The test helper `trait_lib()` loads the rule's lib as well, since `trait_rows()` calls it
- [x] `trait_check_area()`: every row's `log_area` (within `trait_tol[["log_area"]]`) and `area_source` against the rule restated (see "Decided at the gate"), counting a missing row once. Red on a planted row of each kind: a row in the case left at the polygon's area, a row outside it moved, a swapped `area_source`
- [x] The frame check holds the five named gauges to the tree's area and the other 204 to the frame, and fails when the stations in the case are not those five
- [x] The one-polygon-one-set check leaves `log_area` out on rows whose `area_source` is the tree and keeps it on the rest; red when a row outside the case is moved, and when any other trait is moved on a row inside it
- [x] `scripts/segment_lut_area_lib.R`: the tree's md5 query and its roll-up move in, and its header no longer says it is in no tree's code list
- [x] `trait_code_files` gains what its test derives (the lib just named, and `R/wet_source_pick.R`, which that lib calls); the air list's test still passes

## Phase 3: The build, the count, the reader

- [x] Inputs first, since the count needs them too: a worktree of links as `CLAUDE.md` lays out for a script tied to a set-aside run, its data root holding one province run, the full `768876badf`; `wb/stations_20260717.rds` (md5 `e0f7d84a…`); the frame `df0de9be8a`; the glacier and lake caches; its own `publish/`, not a link. Check that `upstream/` is about 1.3 GB: a reduced bundle carries `_complete` too, so `trait_run_dir()` accepts one and the build stops only at the segments. The database is the one the count ran on, or gives the same tree md5
- [x] `scripts/segment_traits.R`: `q_seg` brings the local codes, their order and the tree's area; the apart query brings the segment's local code and the tree's area by itself; the tree's md5 is read by group on four connections; the lookup's md5
- [x] Its report gains the tree's md5 and the lookup's, the segments whose area is the tree's (53,833 when the tree's md5 is the count's, printed as unmeasured otherwise, as the 4,510,368 line does), their statuses (52,280 `own`, 1,553 `partial`), and the five gauges with both areas
- [x] The receipt and `inst/receipt/catchment_fwa_v1.yaml` name the main-flow tree and the lookup as inputs; the manifest's provenance names the tree
- [x] `scripts/segment_area_compare.R <set-aside manifest.json>` → `data/checks/segment_area_compare.txt`: the set-aside tree held to digest `e03da9dd…` as the report names it at a pinned commit, the new one to its report at HEAD. Every column but `log_area` and `area_source` identical on all 4,907,441 rows; `log_area` identical outside the case; the changed rows by size of change and by watershed group; the Bulkley's line (360873822). No path or time in it. Its comparison is a function in a lib of its own, `scripts/segment_area_compare_lib.R`, with a test: in a lib the build sources, a later fix to it would stale the built tree. Both files join the list of files no segment table reads (`scripts/discharge_publish_own.R`)
- [x] `scripts/segment_lut_area.R`: the polygon's area from the one complete province run under `WET_DATA_ROOT`, refused unless its key is the `province_run` the live catchment manifest names; the new check on the published area; words that say "published" where they now mean the polygon's outlet; the flow counts on the polygon's area. Run before the upload and before main is merged in: every number below the header lines equals the 2026-12-22 report's, on the same stations file and discharge build, and the new check is the one line that fails. Copy that report to the run logs, then `git checkout --` the tracked one: it holds a FAIL, and the build refuses a changed `data/checks/`. The tracked report changes only in Phase 5
- [x] `R/wet_segment_traits.R`: `wet_traits_cols`, the recipe (the area is the segment's own on 1.2 % of main-flow segments; the other seven traits stay the polygon's; segments on one polygon share those seven), `area_source`, the dips and the estimates that remain, the running-maximum caution kept only where it still holds. Worded to be true of a tree read before and after the upload
- [x] `R/wet_segment_monthly.R` and `R/wet_segment_daily.R`: the balance's flow is still the polygon's there, and the catchment tree's area is not, until the flow tables take the rule
- [x] The bundled example (`data-raw/traits_example_data.R`, `inst/extdata/traits_example.csv`): a segment in the case on a polygon another segment reads. `tests/testthat/test-wet_segment_traits.R` picks columns by name, not by position
- [x] `wet_db_load()`: a table loaded from the earlier parts is refused for its columns; its message says to drop the table and load again where the version is the same. Tested in `tests/testthat/test-wet_db_load.R`
- [ ] `devtools::document()`, `pkgdown::check_pkgdown()`, no lint added against `origin/main`, the test suite in parallel parts

## Phase 4: Review, then the province build

- [ ] Before building: the member re-check of Phase 1, again; and `origin/main` merged in, since any later change to a file in `trait_code_files` stales the build. If PR #337 has merged by then, its inputs cache is keyed on the flow readers' files this branch edits: rerun its reports or record them as that build's
- [ ] `/code-check branch`, its fixes committed, before the build
- [x] The earlier parts set aside before the first BUILD, which deletes what is in its tree: copied from the local tree of build 930a3e36 where there is one, else the live manifest, receipt and 246 parts downloaded; held to digest `e03da9dd…`; under `<WET_DATA_ROOT>/publish/_pre378/`
- [ ] BUILD twice at one commit. Between them, copy build 1's report and manifest out of the repo and `git checkout -- data/checks/segment_traits_768876badf.txt`, since the script refuses a changed report and each BUILD deletes the last tree. Parts digest and report byte-identical, every check passing, the case at 53,833
- [ ] Commit that report: the compare script and the upload both read it at HEAD
- [ ] `scripts/segment_area_compare.R`: 53,833 rows in the case, none changed outside it. Commit its report
- [ ] Each check run on a mutated copy of the parts as read back, never by a planted BUILD, which would delete the good tree and its report. The class read the other way round turns the area and frame checks red. It leaves the one-polygon check green, since those rows then agree with their polygon's others; that check is turned red by moving `log_area` on one row outside the case that shares its polygon

## Phase 5: The upload and what reads the live build

- [ ] With a new column, the pull request is not merged before the upload is verified
- [ ] Only on answer 4 (a): `WET_PUBLISH=1 Rscript scripts/segment_traits.R` from the build's checkout. If the harness refuses the write, hand the owner the bare command. Commit the live-build line it writes
- [ ] `scripts/segment_point_trees.R`: the new digest, every point still equal
- [ ] `scripts/segment_lut_area.R`: every check passes, its counts still the 2026-12-22 ones; its planted break still fails; a second run is byte-identical
- [ ] The Bulkley's five segments read 1,056.0 and 881.7 km² through `wet_segment_traits()` on the live tree
- [ ] Tell `NewGraphEnvironment/knowledge` of the new build, by an issue there: `data-raw/segment_low_flow_flag.R` sets each Bulkley segment's size class from `log_area` and records the build's digest

## Phase 6: What it means, where readers look

- [ ] `research/catchment_traits_segments.md`: the status and header, the `log_area` row, the recipe, "Segments measured further down their river" rewritten as built (the counts kept, the rule in the past tense), what the checks prove, the alternative not taken; what the compare found; the smallest areas (15 of these segments are under 0.001 km², against 377 elsewhere on the network)
- [ ] `research/temperature_network_model.md` (its traits row), `research/README.md`, `research/discharge_publish.md` (the flow tables still stand on the polygon's area; the trees disagree until they are rebuilt; its version rule, which says a column that changes meaning bumps the version, takes the same exception as crate's)
- [ ] `CLAUDE.md`, above the generated conventions: the catchment tree, the count, the compare script, and the paragraph on an area read through the lookup
- [ ] #379's and #374's bodies: what this settles for them (the row's mark, the rule's scope, the version, the upload, the count's new area source). `NEWS.md`, under the development heading
- [ ] Any file in `trait_code_files` left untouched since the build's commit

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (`/code-check branch`, before the province build)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The change is proved by three things that do not pass through the build's code: the area check on every row, the comparison with the set-aside parts, and the count's tables unchanged with its new check passing.
