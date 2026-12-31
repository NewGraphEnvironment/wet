# Findings — Backlog move 55: The Fraser's scenario flows published (#406)

## Issue context

**If we do it:** anyone can read mean flow for 2011–2040, 2041–2070 and 2070–2099 on every stream segment of the Fraser, beside the 1981–2010 normals. **If we never do:** those flows stay an unpublished build that only its own report describes.

Order: `planning/backlog.md`, move 55. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 55, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 69: The Fraser's scenario flows published

**Why here:** the flows are built and kept, so what is left is one stored form, a crate release that names it, and one loader and reader change, which batch 70 builds on

#398 publishes what move 51 built: mean flow for 1981–2010, 2011–2040, 2041–2070 and 2070–2099 on the Fraser's 1,012,101
segments, from PCIC's twelve gridded CMIP5 runs (six models under two pathways). The accumulations are kept, one per run and
period, on the machine that made them, so no answer at the gate needs a request to PCIC; a last period of 2071–2099 would be one
accumulation a run made again from the files already there, a mean of 29 years where `scripts/scenario_output.R` counts a period
built only at 30. No per-segment table was written, so the step from polygon to segment is run once the form is chosen.

What the build meets, read for this pass.

- **A crate release comes first.** The published schema asks for exactly one default row per segment, month and scenario. It
  names the scenarios `historical`, `ssp245` and `ssp585`, no RCP pathway, and the sources `pcic_routed` and `wet_balance`,
  neither of them a gridded run wet accumulates. It already lets a partition hold several periods, and names `ensemble` as a
  forcing.
- **The loader and the readers.** `wet_db_load()` refuses a second default row for a segment and month in one scenario, whatever
  its period. `wet_segment_monthly()` stops on a second row for a segment, month and source, and asks for both of today's
  sources unless told otherwise, stopping where a scenario lacks one, so a new source needs a rule per scenario or the
  historical read breaks. Several models need the reader changed, and the loader too if each model has a default row. Its source
  lookup, `wet_segment_sources()`, is the daily reader's too.
- **The published tree.** `scripts/discharge_publish.R` empties its local tree at each build and writes the historical scenario
  alone, and one manifest lists the whole tree. So new partitions, or a new dataset in that tree, need the historical parts, 33
  GB, beside them, and they change the live build's digest, which the plan searches the tracked reports for; the two Gosnell
  site reports are run again after any such upload. A tree of its own avoids both, and needs a variable name, a name in
  `wet_catalog(tree = )`, a receipt declaration, and probably the bucket opened to anonymous reads of it.
- **An upload deletes what its own build does not hold.** With a tree of its own this batch shares nothing with move 53's upload
  of the historical flows. In the published tree, move 53's or move 54's upload would delete the scenario parts, since today's
  build holds the historical scenario alone. Under that answer this batch builds and uploads after move 53, on that live build,
  and every later build of the tree carries the scenario parts.
- **`scripts/scenario_output.R` reads July's release and today's gauge bundle.** It finds its reference reports by the shipped
  release, which the refit's first pull request moves: from then on it is run with `WET_HYDAT_RELEASE=20260717`. It also holds
  `inst/vignette-data/monthly_values.rds` to the md5 rule 5's report names, and the refit's second pull request makes that bundle
  again. From then on it needs the bundle as rule 5 read it too, and it refuses one that is not committed: so it runs in a
  checkout that holds that bundle, or is edited to read it from elsewhere. Rule 5's report is not made again.
- **The Fraser's edge.** This half takes the segments whose polygon is in the Fraser's basin; batch 70's goes by the PCIC domain
  of a segment's outlet. The segments where the two disagree are counted here, from the polygons and the stored crosswalk, with
  no CMIP6 run, so no flow published here is withdrawn later.
- **What a published set says of itself:** these runs have no glacier model, so change at glacier-fed sites lacks glacier
  retreat; and each change is within one run, against its own 1981–2010, never the other pathway's or the historical run's.
- **Other records.** `R/wet_catalog.R` and `R/wet_db_load.R` are in the air and catchment trees' code lists, and
  `R/wet_segment_monthly.R` in the catchment tree's, so an edit stales each tree's next upload. All three are in the code list
  of `scripts/temp_trait_candidates_lib.R`, and `R/wet_catalog.R` and both segment readers key the inputs of
  `scripts/temp_flow_inputs.R`; both reports then stand as records of the code before.

cd's open exploration of future climate asks to share scenario names, periods and models, so the answers here are told there. If
the owner wants the Fraser and batch 70 published at once, this batch settles the form and builds the readers, #398 stays open,
and the next pass places its upload with batch 70. The last period's years are told to the fwapg fork before it builds a period
of its own. Named by move 51, so it joins a move other than that one. Members: #398.

**Touches:** `scripts/scenario_output.R`, `scripts/scenario_output_lib.R`, `tests/testthat/test-scenario_output_lib.R`, `tests/testthat/test-worker_exports.R`, `data/checks/scenario_output_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_monthly.R`, `tests/testthat/test-wet_segment_daily.R`, `DESCRIPTION`, `research/pcic_scenarios.md`, `research/discharge_publish.md`, `research/README.md`, `README.md`, `CLAUDE.md`; only if the shared test tree gains a scenario, `tests/testthat/helper-discharge.R`, `inst/extdata/discharge_manifest.json`; only if the answer is new partitions or a new dataset in the published tree, `scripts/discharge_publish.R`, `scripts/discharge_publish_lib.R`, `tests/testthat/test-publish_report_live.R`, `inst/receipt/discharge_fwa_v1.yaml`, the publish report under the release then shipped, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, and the records that name the live digest, which the plan lists by a search; only if it is a tree of its own, a new `scripts/scenario_publish.R`, a new `scripts/scenario_publish_lib.R`, a new `tests/testthat/test-scenario_publish_lib.R`, a new `data/checks/scenario_publish_20260717.txt` and a receipt declaration named for that tree's ID

Gate (the owner's):

- Where do the scenarios go: into the published tree, as new parts of today's dataset or a dataset beside it, or into a tree of
  their own? In the published tree they share its uploads: every later upload has to carry them or it deletes them, and this
  batch waits for move 53's. A tree of their own leaves today's flows alone, can be deleted if it is wrong, and needs a name and
  probably the bucket opened to anonymous reads of it, both of which are asked here too.
- What are they called? Anyone who reads them types the names of the two pathways and of the source, so a later change breaks
  their code.
- Is the last period 2070–2099, as built, which shares the year 2070 with the one before, or 2071–2099, which shares none and
  averages 29 years?
- Is each model published (631 million rows over the four periods) or the ensemble alone (105 million, one row a pathway)? The
  ensemble alone hides how far the models disagree beyond the statistic chosen, and adding the models later is another build and
  upload. If the ensemble is published, which statistic: the scenario report gives the median, lowest and highest of the six.
- Which row does a reader get who asks for one: the ensemble's, or one model's? The schema allows one default per segment, month
  and scenario.
- Is a change published beside the flow, or left for the reader to work out? As a column of today's dataset it rewrites every
  historical part too, and every database that has loaded them drops the table and loads it again. In flow or in percent, which
  has no value where the baseline is zero.
- Are rows published for the 12,248 segments off their polygon's own line, side channels among them, each carrying that line's
  flow?
- Where part of the upstream area lies outside PCIC's cells (5,239 segments), is the flow the covered depth over the whole area,
  as built, or the mean over the whole area, as the check that cleared these runs scored it?
- Which product takes the segments at the Fraser's edge where the two halves disagree, shown with the count?
- The Fraser alone now, saying its boundary with the coast and the Columbia has not been checked, or at once with batch 70,
  which has no date?
- The upload. A tree of its own is undone by deleting it; the published tree comes back only from a copy kept first.

| issue | title |
|---|---|
| #398 | Publish the Fraser's scenario flows: the stored form, then the upload |


## Read while planning (2026-12-30, at eb215ca9)

### What is kept, and where the build reads it

- `scripts/scenario_output.R` keeps one accumulation per run and period under `<WET_DATA_ROOT>/scenario_output/`,
  named `<run>_<period>_<first 12 of its key>.rds`: 49 files, 1.8 GB, on the machine that made them. Each holds a row per
  polygon: twelve monthly depths, `coverage` and `upstream_area_m2`. The key is `so_key()`: run, period, the files' md5 of
  md5s, the polygons' md5, the md5 of the `R/` files in `so_code_files`, and `so_version`.
- `data/checks/scenario_output_20260717.txt` names, per run and period, the files' md5 of md5s; the polygons' md5
  (0d752d0c…); the accumulation code's md5 (07eadf1a…, version 1); and the three md5s of the database's main-flow tree,
  lookup and segments further down their river. So a second script can find and hold each kept accumulation without
  `scripts/scenario_output.R` being run.
- That report's counts, the same for every run and period: 1,011,999 segments with a value of the Fraser's 1,012,101;
  none with an annual flow of zero; 11,806 scaled to the main-flow tree's area; 12,248 off their polygon's own line;
  5,239 under full coverage. Rows: 13 a segment, so 13,155,987 a run and period, 631,487,376 for the twelve runs over
  four periods, 105,247,896 for one row a pathway.
- Without the 12,248: 999,751 segments, 12,996,763 rows a run and period, 623,844,624 for the models, 103,974,104 for
  the ensemble, 727,818,728 together. This assumes all 12,248 have a value, as the report's column counts them.
- `so_segment()` gives `runoff_mm`, `q_m3s`, `coverage` and `area_source` per segment in today's balance's form;
  `so_ensemble()` gives median, lowest and highest over the models; `so_change()` the change and its percent.
- `scripts/scenario_output.R` reads the shipped release (`wb_release()`) to find its three reference reports, and holds
  `inst/vignette-data/monthly_values.rds` to the md5 on rule 5's bundle line (278cf650…, which the file on `main` has
  today). The shipped release on `main` is still 20260717. Both move with the refit.

### The schema, the loader and the readers as they stand

- crate 0.28.0's `nge/discharge/fwa/v1/segment_monthly`: `pick` is "exactly one row per segment, month and scenario";
  `period` "A projection partition holds several periods"; the description names scenarios `historical, ssp245, ssp585`,
  forcings `PNWNAmet`, a GCM, `climr`, `ensemble`, and sources `pcic_routed, wet_balance`. The keys are described, not
  declared: they are not columns, and a part is conformed before it is written.
- crate's decision record for dataset IDs says the 2026-10-12 design expected CMIP6 projections as more partitions of the
  same shape, and that a redefined column is a new version. A tree of its own is a departure from that expectation; it
  changes no published column.
- `wet_part_parse()`: the scenario and forcing values match `[A-Za-z0-9][A-Za-z0-9._-]*`, the source `[a-z]+_[a-z]+`, the
  code `[A-Za-z0-9]+`. `wet_id_check()`: a tree's variable is `[a-z][a-z_]*`. `wet_dataset_table()` takes the variable as
  the Postgres schema. So `discharge_scenario/fwa/v1/segment_monthly`, `rcp45`, `rcp4.5`, `pcic_gridded`, `ACCESS1-0` and
  `ensemble` all parse, and none needs a parser change.
- `wet_db_load()`: deletes the scenario's rows and loads its parts in one transaction; refuses more than one picked row
  per feature and month in the scenario, whatever the period; the primary key already ends in `period`.
- `wet_segment_read()`: stops on a second row for a source, segment and month; with no `source` asks for every source
  `wet_segment_sources()` lists for the store, and stops where the catalogue has no part for one. `wet_segment_sources()`
  takes the dataset, not the scenario, and is read by the daily reader and by `scripts/pcic_routed_lib.R`.
- `wet_catalog(tree = )` knows `discharge`, `air_temperature` and `catchment`, each with an option that overrides its
  manifest's address.
- `wet_manifest_write()` and `wet_receipt_write()` take any tree ID; the receipt's declaration is found by the ID with
  `/` as `_` under `inst/receipt/`, and its summary may name `parts` and `rows_<unit>_<timebase>`.

### Who else names the files this move edits

| file | named by | what an edit does |
|---|---|---|
| `R/wet_catalog.R`, `R/wet_db_load.R` | `air_code_files` (`scripts/air_publish_lib.R`) | the air tree's next upload is refused until its build is made again |
| `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R` | `trait_code_files` (`scripts/segment_traits_lib.R`) | the same for the catchment tree |
| the same three | `ttc_code_files` (`scripts/temp_trait_candidates_lib.R`) | its caches are made under other code; the report stands as a record |
| `R/wet_catalog.R`, both segment readers | `tf_inputs_code` (`scripts/temp_flow_lib.R`) | the inputs cache reads as made under other code; already so since the station reader moved |
| the three, and `R/wet_segment_daily.R` | `publish_own` (`scripts/discharge_publish_own.R`) | none: the flow tables' guard leaves them out |

A new file under `scripts/` is seen by the flow tables' guard, which compares every file under `R/` and `scripts/` with
the commit a table was built at, unless `publish_own` lists it. So the two new scripts join that list.

No test holds a tracked report to the md5 of today's code for these lists (searched the tests that name them): the tests
derive each list from what its scripts source and call.

### How a tree of its own was published before

`scripts/segment_traits.R` and `scripts/air_publish.R`: BUILD by default, which removes the last manifest and receipt
first; `WET_PUBLISH=1` uploads under a committed report naming the tree's digest, refused if a file in the code list
changed since the build's commit; each file one PUT with its md5; keys the manifest does not name deleted; the public
manifest read anonymously and every file verified; the report's live-build line rewritten. Anonymous reads of each prefix
were opened in the bucket's policy outside this repository (the discharge prefix on 2026-10-13,
`research/discharge_publish.md`, "Evidence").

### The Fraser's edge

The review of the last backlog pass counted, by a read-only query that no report holds: three segments where the
polygon's basin and the routed outlet's PCIC domain disagree. Two have a polygon in the Fraser's basin and an outlet in
another domain; one is outside the basin with an outlet in the Fraser's. The domain is by the sub-basin's number
(`domain_of()`, `scripts/scenario_basis_lib.R`). Phase 1 counts them again into the report.

### Other work this touches, read today

- The fwapg fork's open issue on the CMIP6 runs builds no period after 1981–2010 until the last period's years are
  settled here, and lists 2070/2099 as its last.
- cd's open exploration of future climate asks that the two share scenario names, periods and models where they can. It
  names SSP2-4.5 and SSP5-8.5; it has chosen no source.
- crate has an open issue on renaming the source family `nge`, which wet passes to `crt_schema_conform()`. No pull
  request is open for it.
- No pull request is open in wet. Move 53 (the refit) is stopped before its first pull request.

### Not known at the park

- Whether the local database, migrated after the scenario build, still gives the three md5s the segment report names.
- The bytes of a part. Estimated only: `research/discharge_publish.md` gives today's monthly dataset as 102,790,688 rows
  in 1.16 GB, about 11.3 bytes a row, so a part of 51,987,052 rows is near 0.6 GB and fourteen near 8 GB.
- Whether the province run whose upstream areas the flow check reads is on the build's machine under its data root.

### Counted at the park, read-only, from the kept accumulations (2026-12-30)

Not in any report; Phase 1 makes each again by the lib.

- No polygon-month of zero 1981–2010 depth in any of the twelve runs: 644,656 of the 644,710 polygons have a value in
  each, and none of their twelve months is zero. So a percent change has a value on every row.
- Coverage is identical across the twelve runs' 1981–2010 accumulations. 5,131 polygons are partly covered.
- Of the gauge bundle's gauges on a Fraser polygon, two are not wholly covered: 08JD006 and 08JE001, the lower at
  0.9946. Both are among rule 5's 73. So question 8's two answers differ at two scored gauges, by under 0.6 %.

### What the plan's review found in the code (2026-12-30)

- `scripts/segment_flow_check_lib.R` scales a row to the segment's own area only where the source is `wet_balance`
  (`sfc_check_depth()`, `sfc_check_mark()`), and `sfc_rule()` takes the polygons' codes and upstream areas from the
  province run's files (`sfc_polygons()`).
- `wet_segment_sources()` is called by the reader, by `scripts/pcic_routed_lib.R` with the dataset alone, and by the
  reader's tests, whose mock takes one argument. Two tests expect each store's own error for an unknown scenario.
- `wet_segment_read()` is called with eight arguments by position, by the daily reader and by both readers' tests.
- The loader's and the reader's tests rename the dataset's variable to a throwaway schema; `attr(catalog, "id")` is not
  renamed.
- The Fraser at Hope (08MF005) is not one of rule 5's 73 gauges. The scenario report prints, per gauge, pathway and
  period, the six models' median 1981–2010 annual flow and the median, lowest and highest of the six models' own changes.
- The gauges' segments are read from `inst/vignette-data/monthly_values.rds`, which holds 13 rows a gauge.

### Stale first-party installs (2026-12-30)

crate 0.28.0 and cd 0.6.13 are current. Ten other first-party packages are behind their releases, fresh and link among
them, and this move uses none of them. The installed wet is 0.15.1; the scripts load the source tree.

## Phase 1, read on 2026-12-31 (UTC) by scripts/scenario_publish_lib.R (logs `phase1_*` under `<WET_DATA_ROOT>/logs/406/`)

- **The database is the published flow tables'.** The main-flow tree, the lookup and the segments measured further down
  their river have the segment report's three md5s, so the migration made after the scenario build moved none of them.
  The Fraser's 644,710 polygons and 676,496 irregular pairs have the scenario report's md5.
- **All 48 kept accumulations are the ones the scenario report names:** each key made again from the report's lines, the
  accumulation code as it stands at the report's md5 and version, each file's polygons the first's, in order.
- **The Fraser's edge is the three segments expected:** 831798080 (TAKL; outlet in the coast's domain) and 832673613 (FRCN;
  the Columbia's) have a polygon in the basin, and 868144510 (SKGT) is outside it with an outlet in the Fraser's.
  **All three are off their polygon's own line** (edge types 1200 and 1450, order 1). So answer 7 gives the two in the basin
  no row, answer 9 leaves them to this half, and no segment at the edge has a scenario flow from either half.
- **The park's counts, made again:** no polygon-month of zero depth in any of the 48; coverage and upstream area identical
  across the 48; 5,131 polygons partly covered and 644,656 with a value; two of rule 5's 73 gauges not wholly covered,
  08JD006 (0.9946) and 08JE001 (0.9999).
- The fwapg fork's issue on the CMIP6 runs and cd's exploration of future climate carry the answers in their bodies.

## Phase 4's design, settled while reading (2026-12-31), before the build script is written

- **Segments published:** those with a lookup polygon in the Fraser, on its own line, whose polygon has a value: 999,751
  (the scenario report's 1,011,999 less 12,248), in 69 watershed groups. NATR has 2.
- **Order in a part:** watershed group, segment, period, month, one row group a watershed group, written group by group
  with the four periods' values held as matrices (`so_segment()` over the kept segments). Fourteen tasks, one a part.
- **The ensemble** is `so_ensemble()`'s median, `(third + fourth smallest) / 2` of six, over `runoff_mm` and `q_m3s` in each
  of the 13 months and each period. The check's duckdb formula is the same expression over `list_sort()`, so it can be held
  to identical. Read the six model parts a watershed group at a time.
- **The flow check's lib:** `sfc_scaled <- c("wet_balance", "pcic_gridded")`, used in `sfc_check_depth()` and
  `sfc_check_mark()` only. `sfc_compare()` keeps its one name.
- **What the check stands on:** `sfc_sql` run for every watershed group and `sfc_rule()` with the province run's
  `upstream/100.rds` (`watershed_feature_id`, `wscode`, `upstream_area_m2`). It gives the expected segments, their polygon,
  the case and the ratio, apart from `sfl_segments()`. The run is named by a setting, and its key is held to the segment
  report's (042b51cc4a).
- **Months are held exactly** to the accumulation's depths, the year to `sfc_tol` (it is summed by another path).
- **A trial** (`WET_SP_GROUPS`) builds some watershed groups under the logs, and `WET_SP_PLANT` runs there on one part a
  plant, so the five breaks are shown in one session without five province reads of the lookup.
- **The loader's check in the build** loads one pathway's default rows for month 0. The whole of one pathway's default (52
  million rows) is loaded once, apart from the build, and dropped.
- **The 73 gauges** are all on their polygon's own line and none is in the case, so every one is read from the parts. They
  lie in 43 watershed groups.
- **PCIC's citation form** for these runs: "Pacific Climate Impacts Consortium, University of Victoria, (January 2020).
  VIC-GL BCCAQ CMIP5: Gridded Hydrologic Model Output. Downloaded from <Permalink> on <Date>."
- **The code list** is derived in its test by `walk_reach()` from the build script, with the receipt declaration and the
  three reference reports added.

## Phase 4's library, tested on a made-up basin (2026-12-31)

- `scripts/scenario_publish_lib.R` holds the rows, the ensemble, the part writer, the checks on written parts, the gauge
  comparison and the five plants; `scripts/segment_flow_check_lib.R` names its scaled sources (`sfc_scaled`). No result of
  `scripts/discharge_publish.R` or `scripts/segment_lut_area.R` moves: neither reads a `pcic_gridded` row.
- A flow moved by one part in 1e9 in one month is seen by the depth check, not by the volume check, whose tolerance is 1e-9
  of the year's volume.
- The tests that need crate's schema skip on crate 0.28.0; they were run against crate's branch.
- The Fraser also borders the Peace and the Skeena (crate#104's third and fourth reviews), where the owner's answer 11 named
  the coast and the Columbia. The published text says "the basins around it" and names none.

## The first trial of the build (2026-12-31): SALR and CHWK, all five plants

`WET_SP_GROUPS=SALR,CHWK WET_SP_PLANT=all`: 14 parts, 10,509,408 rows, every check passes (largest depth difference 6.8e-13), one
pathway's annual defaults load and compare equal. Every plant is seen, by the check that names it: a segment dropped by the
rows' check, a value moved by one part in 1e9 by the depth check, two periods' labels swapped by the depths' check, a second
default by the default check, a wrong watershed group by the group check. About 11 minutes at load near 100, most of it reading
the accumulations.

## Testing and running the build (2026-12-31)

- `walk_reach()`, the tests' tracer, cannot follow `scripts/segment_flow_check_lib.R`: its functions have an argument named
  `source`. A code-list test for a script that sources it uses `walk_scripts()` and `walk_wet()`.
- `wet_segment_monthly()` has no default for `conn`: a read from the parts passes `NULL` first.
- testthat 3.3.2's `local_mocked_bindings()` replaces a package constant (`wet_scenario_id`) as well as a function, so a
  Postgres test can stand a throwaway schema in for the tree's.
- `tests/testthat/test-publish_own.R` can outlast 170 s on a busy machine: run its blocks apart with `test_file(desc = )`.
- On a busy machine `sfl_segments()` over the province takes about 4.5 minutes on 3 workers and one accumulation about 5 s to
  read; a two-group trial of `scripts/scenario_publish.R` took about 11 minutes.

## Round 1's three bugs: where each fix goes

- **The subset, per scenario** (`wet_segment_pg()`, `R/wet_segment_monthly.R`): read `subset` for this dataset and scenario from
  `<schema>.wet_load`, not from the table comment, which names the last load alone. A table loaded before `wet_load` existed has
  no such record: there the comment still answers. Test: `rcp45` with `months = 0`, then `rcp85` whole, and the read of `rcp45`
  warns; and the other order, where a whole `rcp45` must not warn. The help's sentence on the comment changes with it.
- **The stop for a forcing** (same function, `by_groups`): the exemption is for a source with no segment in the loaded groups.
  In this tree every model has the same segments, so a forcing with no rows stops whatever `groups` was. Test: a load with
  `groups` and `forcing = "ensemble"`, then a read of another model.
- **The source description** (`sp_source_description`, `scripts/scenario_publish_lib.R`): the segment's own area is used only
  where the polygon is coded further down the river than the segment, the words of crate's schema.
- Fragile: `scripts/scenario_publish.R` reports "no published build" only on a 404, and stops or says so on any other error;
  `CLAUDE.md` says which of the three `R/` files stales which tree (`R/wet_segment_monthly.R` the catchment tree's alone).

## Kept from the build, not acted on (2026-12-31)

- **The ensemble's change is not the median of the models' changes.** Over the GUIC trial's 6,232 segments, 2070-2099 against
  1981-2010, the ensemble's own difference has a median of +25.9 % under RCP 8.5 where the median of the six models' changes is
  +28.7 %, up to 7.2 points apart; under RCP 4.5, +15.4 % against +17.4 %, with 7 segments of opposite sign. For
  `research/pcic_scenarios.md` in Phase 6.
  Measured again over the whole tree (999,751 segments, the year, log `ensemble_change.log`): the two differ by a median of 1.9
  points under RCP 4.5 and 2.4 under RCP 8.5, at most 20.4 and 23.9, with opposite signs at 34,618 and 23,118 segments.
- **The three segments at the Fraser's edge have no row:** 831798080 (TAKL), 832673613 (FRCN) and 868144510 (SKGT) are all off
  their polygon's own line. For #398's body in Phase 6.
- **Two older readers refuse a filtered catalogue:** `wet_air_daily()` and `wet_segment_traits()` test the catalogue's `id`
  attribute, which base `subset()` drops, as the scenario reader did before round 4. Older than this branch and not changed
  here: named in the pull request.
- **Read a build by its `rc` line and the report's FAIL count,** not by the exit of a wrapper that ends in `tail`.
- **The bucket keeps versions now.** `research/discharge_publish.md` said versioning was suspended, as read on 2026-10-24; it is on,
  and a replaced version goes after 30 days. The header comment of `scripts/discharge_publish.R` (line 31) still says there is no
  versioning. That file is in the discharge build's code list, so the comment is left for that tree's next build.
