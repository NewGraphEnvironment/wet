# Task: Backlog move 55: The Fraser's scenario flows published (#406)

**If we do it:** anyone can read mean flow for 2011–2040, 2041–2070 and 2070–2099 on every stream segment of the Fraser,
beside the 1981–2010 normals. **If we never do:** those flows stay an unpublished build that only its own report describes.

Order: `planning/backlog.md`, move 55, batch 69. Member: #398. One pull request.

Move 51 built the flows and kept them: PCIC's twelve gridded CMIP5 runs (six models under RCP 4.5 and RCP 8.5), accumulated
over the Fraser's 644,710 polygons for four periods, one kept accumulation per run and period (48, and PNWNAmet's), checked in
`data/checks/scenario_output_20260717.txt`. No per-segment table was written. This move chooses the stored form, has crate
name it, teaches the loader and the readers to read it, builds the tree, and uploads it if the owner says so. No request to
PCIC is made by any phase.

## Decided at the gate

Nobody approved a plan in this pane: it was parked for the coordinator's plan gate on 2026-12-30. The stored-data questions
are the owner's and stand under "Open decisions". What follows is mechanism, decided in the plan (2026-12-30), each with its
reason. The plan's review ran the same day (`review-plan.md`); each phase ends with what it changed.

- **One pull request.** The form, the readers, the build and, if answered, the upload are one piece: Phase 4 reads the
  built tree through the readers, so the two are proved together. The schema is a second pull request, in crate.
- **The plan is written for the recommended answers.** "What another answer changes" says what each other answer moves. Two
  of them (the scenarios inside the published tree) do not fit these phases and send the plan back to its gate.
- **`scripts/scenario_output.R` and its lib are not edited** unless the last period's years or the flow under partial
  coverage change. The new script reads the kept accumulations and holds each to the line the tracked scenario report gives
  it, so that report stays move 51's record.
- **The new script names the release its reference reports carry (20260717) as a constant,** not the shipped release, which
  the refit (move 53) moves.
- **The gauges' segments come from the gauge bundle as rule 5 read it,** `inst/vignette-data/monthly_values.rds` at md5
  278cf650bbdf3e8b626b80c2744275c3, which the working copy has today. Once the refit makes the bundle again, the script
  reads that copy out of git history (the last commit whose file has the md5) into a temporary file and holds it to the md5.
- **The kept accumulations are read, never made.** A missing one, or one whose key is not the scenario report's, stops the
  build. Making one would need PCIC's files and could hide a change in the code under them.
- **`wet_segment_sources()` keeps its one argument and its rows for today's datasets,** so `scripts/pcic_routed_lib.R`
  (which both flow tables are built from, and which must not be edited) and the tests' mock read what they read. A second
  small lookup gives the dataset a scenario lives in; a scenario it does not know falls through to today's dataset, where
  each store's own error names it, as the tests expect.
- **The reader takes one period and one forcing a call,** so `wet_segment_monthly()` keeps its five columns and its stop on
  a second row for a segment, month and source. `period` and `forcing` are added after `catalog`, both `NULL` by default,
  in `wet_segment_monthly()` and in `wet_segment_read()`, whose callers pass eight arguments by position.
- **`forcing` left out means the tree's default forcing,** `ensemble` under answer 5 (a) to (d): the reader opens that part
  alone and stops if a row it read is not the default, so the claim is checked on every read.
- **The loader's rule for the default row goes by the catalogue's tree ID** (`attr(catalog, "id")`): one default per segment,
  month and scenario in today's tree, as now, and per period too in the scenario tree. Adding the period for both would let
  two sources of different periods each be the default in today's tree, which a test already refuses. The tests rename a
  dataset's variable to a throwaway schema, and the tree ID survives that.
- **The loader gains `forcing`,** the forcings whose parts are fetched and loaded, recorded in the table comment as a
  subset like `groups`. Without it a load of one pathway fetches all seven parts and writes 364 million rows to get the
  52 million default ones, because a part's code (`100`) is not a watershed group.
- **One part a pathway and forcing,** holding the four periods of the Fraser (code `100`), written and checked a period at
  a time, sorted by watershed group so a one-group read prunes. The forcing key is the model as PCIC spells it; the run's
  member is in the manifest's provenance.
- **The check of a row's flow reads the polygons' upstream area from the shipped province run's files,** as the published
  flow tables' check does, not from the accumulation that wrote the row. The script stops where that run is not on the
  machine.
- **Monthly and annual values only.** No scenario days are built: the accumulations hold monthly depths.
- **The tests get a made-up scenario tree of their own,** from a new `tests/testthat/helper-scenario.R`. The shared
  discharge fixture, `tests/testthat/helper-discharge.R` and `inst/extdata/discharge_manifest.json` are left alone.
- **The documentation calls the tree published only once it is live.** Built and not uploaded, `wet_catalog()`'s help
  names three published trees and says the scenario tree is read from a manifest named by path or by option; the README
  says nothing of it.
- **The crate work is done in crate's own checkout,** on a branch from its default branch, by crate's own review and
  release steps.
- **No first-party install is planned** beyond that release. crate (0.28.0) and cd (0.6.13) are current. fresh and link
  are behind their releases and nothing here uses them.

## Open decisions

1. **Where do the scenario flows go, and under what name?** Today's flows are one tree, `discharge/fwa/v1`, with one list of files, replaced whole at each upload.
   - (a) Recommended: a tree of their own, `discharge_scenario/fwa/v1`. Readers find it at a second address and, in Postgres, a second table (`discharge_scenario.fwa_v1_segment_monthly`). Today's flows are not touched, this move waits on no other, and the tree can be deleted if it is wrong.
   - (b) a tree of their own, named `discharge_projection/fwa/v1`. As (a) with the other word, which readers then type.
   - (c) new `scenario=` parts of today's monthly dataset. One address and one table for past and future, as the keys were first sized for. Every later upload of today's flows must carry these parts or it deletes them, this move waits for move 53's upload, and the live build's identity changes in every record that names it.
   - (d) a dataset beside today's in the same tree. A second table, and the same sharing of uploads as (c).
   If not answered: a tree of their own named `discharge_scenario/fwa/v1`, as (a), built here and uploaded nowhere.
2. **What are the two pathways called?** Readers type the name, so changing it later breaks their code. The routed CMIP6 half (batch 70) keeps `ssp245` and `ssp585`.
   - (a) Recommended: `rcp45` and `rcp85`, as PCIC spells them in its run names.
   - (b) `rcp4.5` and `rcp8.5`, as they are written in prose. A dot then sits in every address and query.
   If not answered: `rcp45` and `rcp85`, as (a).
3. **What is the source called?** It is PCIC's gridded runoff, added up over the Freshwater Atlas by wet. Today's two are `pcic_routed` and `wet_balance`.
   - (a) Recommended: `pcic_gridded`. It says whose model made the water, beside `pcic_routed`.
   - (b) `wet_gridded`. It says who added it up, and hides that the runoff is PCIC's.
   If not answered: `pcic_gridded`, as (a).
4. **Is the last period 2070–2099 or 2071–2099?** The fwapg fork builds no later period until this is settled, and batch 70 takes the same years.
   - (a) Recommended: 2070–2099, as built. Every period is a 30-year mean. The year 2070 is counted in both 2041–2070 and 2070–2099, which the labels show.
   - (b) 2071–2099. No year is shared and the last mean is over 29 years. Twelve accumulations are made again from files already kept, with no request to PCIC, and move 51's report is made again with new numbers for that period.
   If not answered: 2070–2099, as (a).
5. **Is each model published, what is the ensemble's number, and which row does a reader get by default?** Rows are for the four periods without the segments question 7 leaves out; sizes are estimates at the bytes a row of today's monthly table. The default row is the same kind in every month, so where it is a median its twelve months need not add up to its year: each month's median can be a different model's.
   - (a) Recommended: each model's rows and an ensemble row, the six models' median, which is the default. About 728 million rows, 8 GB. A reader gets one number without choosing a model, and the lowest and highest are in the models' rows. Loading one pathway whole into Postgres is 364 million rows, the default rows alone 52 million.
   - (b) as (a), with the ensemble row the six models' mean. One model far from the rest moves a mean more than a median.
   - (c) no model's rows: the median, the lowest and the highest as three rows a pathway, the median the default. About 312 million rows, 3.5 GB. Which model is which is not published, and adding the models later is another build and upload.
   - (d) the median alone. About 104 million rows, 1.2 GB. How far the models disagree is not published.
   - (e) each model's rows alone, about 624 million, 7 GB, with one model named as the default. No basis is offered for which model.
   If not answered: each model and the ensemble's median, the median the default, as (a).
6. **Is a change from 1981–2010 published beside the flow?** A change is always within one run, against that run's own 1981–2010, which is published in the same file. No run has a month of zero 1981–2010 runoff on any polygon, so a percent would have a value on every row.
   - (a) Recommended: no. The reader subtracts, and the documentation shows how. Nothing stored can disagree with the flows.
   - (b) a column of change in flow (m³/s). On the ensemble's row it is the median of the six models' changes, which is not the change in the median flow, so the column and a reader's own subtraction differ there.
   - (c) (b) and a column of change in percent.
   - (d) rows of its own, in a second table of the tree. The flow table stays as in (a), and a reader who wants the change reads another table, which is built, checked and loaded apart.
   If not answered: no change is stored, as (a).
7. **Are rows published for the 12,248 segments off their polygon's own line?** These are side channels and connectors. The value they would carry is the flow of the line their polygon belongs to, a river's flow on its side channel.
   - (a) Recommended: no row. Those segments read as missing, 1.2 % of the Fraser's.
   - (b) rows that carry the line's flow and are never the default. A reader who asks for the default gets nothing there, and one who asks by model gets the line's flow.
   If not answered: no row, as (a).
8. **Where part of the upstream area lies outside PCIC's cells (5,239 segments), which flow is published?** The share covered is published on every row either way. Two of the 73 gauges the runs were scored at are among them, each more than 99.4 % covered, so the two answers differ there by under 0.6 %.
   - (a) Recommended: the covered part's depth of runoff over the whole upstream area, as built and as today's balance does it. The uncovered part is taken to yield like the rest.
   - (b) the mean over the whole area, the uncovered part yielding nothing, as the check that cleared these runs scored them. Flows on those segments are lower, and move 51's report is made again.
   If not answered: the covered depth over the whole area, as (a).
9. **Which half takes the segments at the Fraser's edge where the two halves disagree?** A review query on 2026-12-30 counted three, in no report: two with a polygon in the Fraser's basin and a routed outlet in another PCIC domain, one the other way round. The build counts them again first.
   - (a) Recommended: the basin decides. The two are published here and batch 70 leaves them out, so nothing published here is withdrawn later. The third gets no scenario flow from either half unless batch 70 takes it.
   - (b) the outlet's domain decides. The two are left out here and wait for batch 70, which has no date. The third is as in (a).
   If not answered: the basin decides, as (a); a recount that is not three comes back as a question before anything is written.
10. **Who merges and releases the schema in crate?** It is a new schema file for the new tree. No published schema's columns change; the notes of today's monthly schema stop promising scenario parts in that dataset.
    - (a) Recommended: this build merges it and cuts the crate release once its review is clean and its checks are green, as the owner answered for the catchment tree's schema on 2026-12-25. Undone by a later release. No data changes.
    - (b) the pull request waits for the owner. The readers are built meanwhile, and the tree is not.
    If not answered: the pull request is opened in crate and left unmerged, and this build stops before Phase 4.
11. **Is the Fraser uploaded now, alone?** An upload writes a new prefix in the public bucket and changes nothing already there. It is undone by deleting that prefix.
    - (a) Recommended: yes, in this move, once the checks pass, the report naming the tree is committed and the prefix is open (question 12). The published description says that the Fraser's boundary with the coast and the Columbia has not been checked.
    - (b) built and reported here, uploaded with batch 70. #398 stays open and the next backlog pass places the upload there. Batch 70 has no date.
    - (c) built and reported here, uploaded on the owner's later word.
    If not answered: the tree is built and reported, and nothing is uploaded, as (c).
12. **Who opens the new prefix to anonymous reads?** The bucket's policy lists the prefixes anyone may read. Adding this one makes every file under it readable by anyone who has its address; listing stays closed. It is undone by taking that line out of the policy.
    - (a) Recommended: the owner, or a session the owner names, before the upload. The policy is kept outside this repository.
    - (b) this build changes the policy itself, with the owner's word for that one change.
    If not answered: the policy is not changed, and nothing is uploaded.

## What another answer changes

- **1 (b):** the name, everywhere it is written. **1 (c) or (d):** these phases do not hold. The work becomes an edit to
  `scripts/discharge_publish.R`, which empties its tree at each build and writes the historical scenario alone, with the 33 GB
  of historical parts beside the new ones, after move 53's upload, and a search of the tracked reports for the live build's
  digest. The plan goes back to its gate to be redrawn.
- **2 (b), 3 (b):** the names in the schema, the part keys and the readers' lookup.
- **4 (b):** Phase 4 first edits `scripts/scenario_output_lib.R` (the last period's years) and `scripts/scenario_output.R`
  (a period counts as built at twice its years' files, not 60) and `tests/testthat/test-scenario_output_lib.R` (its period
  names, its 30 years a period, its count of files and of the year 2070), makes the twelve accumulations, and makes
  `data/checks/scenario_output_20260717.txt` again. That script is then run with `WET_HYDAT_RELEASE=20260717`, and if the
  refit has made the gauge bundle again, after an edit that reads the bundle as rule 5 read it from git history, held to
  its md5.
- **5 (b):** the statistic, in the build, its check and every description. **5 (c), (d):** the ensemble's parts alone, made
  from the accumulations, so their check recomputes them from the accumulations by another path; the lowest and highest
  are forcings of their own under (c). **5 (e):** no ensemble part; the default is the named model's rows, and `forcing`
  left out means that model.
- **6 (b), (c):** the columns join the schema and the build, empty on 1981–2010 rows, with a check of each against the rows
  it is made from. **6 (d):** a second dataset of the tree, with its schema, parts and checks; that is a second piece of
  work, filed as its own issue naming move 55.
- **7 (b):** the rows are written with the default off, the schema says "at most one default", and the loader's and the
  build's checks say the same.
- **8 (b):** `so_segment()` multiplies the depth by the coverage, a test holds it to `wet_upstream_mean()`'s total-area mean
  as the scenario build's identity check does, and move 51's report is made again as under 4 (b).
- **9 (b):** the two segments get no row, and the completeness check counts them out.
- **10 (b):** Phase 4 waits. **11 (b), (c), 12 unanswered:** Phase 5 is owed.

## Phase 1: Batch 69, the answers recorded and what they stand on read

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] Read the owner's answers in #406's body (its last `### Answered at the plan gate`), write each under "Decided at the
      gate" with its date, and take it out of "Open decisions". An unanswered question takes its "If not answered" line.
      Under 1 (c) or (d), stop here: the plan returns to its gate
- [ ] Tell the two issues that wait on the answers, by editing their bodies: the fwapg fork's issue on the CMIP6 runs (the
      last period's years) and cd's exploration of future climate (the pathway names, the periods, the six models)
- [ ] A new `scripts/scenario_publish_lib.R` (`sp_*`), tests first in `tests/testthat/test-scenario_publish_lib.R`: the
      tree's ID, bucket and address, the release its references carry, and the reads below.
      `scripts/discharge_publish_own.R` gains it in the same commit, so `tests/testthat/test-publish_own.R` does not warn
- [ ] The database is still the one the published flow tables were built on: `sfl_segments()` and `so_hold_inputs()` against
      `data/checks/segment_output_20260717.txt`, and the Fraser's polygons and irregular pairs by `so_basin_md5()` against
      the scenario report's line. The local database was migrated after the scenario build, and whether these still hold
      has not been read. If one does not, stop and write it under "Open decisions"
- [ ] The 48 kept accumulations of the twelve runs under `<WET_DATA_ROOT>/scenario_output/` are each the one the scenario
      report names: the key made again from the report's files md5, the polygons' md5 and the accumulation code's md5, with
      `so_version` equal to the version the report prints and `so_code_md5()` as the code stands equal to its md5; each
      file's `watershed_feature_id` identical to the polygons'. No file of PCIC's is read and no accumulation is made
- [ ] The Fraser's edge counted from `pcic.segment_weights`, the lookup and the polygons, the domain by the sub-basin's
      number (`domain_of()`), no CMIP6 run read: segments with a polygon in the basin and an outlet in another domain, and
      the reverse. Two and one are expected. Another count goes under "Open decisions" before anything is written
- [ ] Made again by the lib's functions, for the report: the two counts the park made by hand (2 of rule 5's 73 gauges
      not wholly covered; no polygon-month of zero 1981–2010 depth in any run), and that coverage is identical across the
      twelve runs. Each read's output is kept under `<WET_DATA_ROOT>/logs/406/` and its result written to `findings.md`

Changed by the plan's review: the polygons' md5 is recomputed, not taken from the report; `so_version` is held to the
report; PNWNAmet's accumulation is not held, since the tree reads 48; the own-list gains the lib here; the reads have a
stated artifact.

## Phase 2: Batch 69, the schema in crate

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] Read how crate took the catchment tree's schema (its registry row, YAML, decision record, tests and news), and its
      open issue on renaming the source family `nge`: if that has landed, the new schema sits under the new family
- [ ] In crate, an issue and a pull request for the new tree's `segment_monthly`: the columns of today's monthly dataset
      (`linear_feature_id`, `watershed_group_code`, `month`, `runoff_mm`, `q_m3s`, `coverage`, `area_source`, `period`,
      `pick`), with notes that say what each is here. The description names the keys (`scenario` by answer 2, later
      `ssp245` and `ssp585`; `forcing` a model as PCIC spells it or `ensemble`; `source` by answer 3), that a part holds
      several periods, and the periods by answer 4 with the shared year if there is one
- [ ] `pick` there: exactly one row is the default per segment, month, scenario and period, by answer 5. The ensemble row
      takes the statistic over the six models for `runoff_mm` and `q_m3s`, each month and the year apart, so its twelve
      months need not add up to its year, though each model's do; its `coverage` and `area_source` are the segment's,
      the same in every model
- [ ] The limits a published set states, in the description: these runs have no glacier model, so change at glacier-fed
      sites lacks glacier retreat; a change is within one run, against its own 1981–2010, never the other pathway's or the
      historical run's; nothing scores a change, only the runs' 1981–2010 flow was scored; six models with one run each,
      whose range is not a probability; segments off their polygon's own line have no row (answer 7); the flow under
      partial coverage (answer 8); the Fraser's boundary with the coast and the Columbia has not been checked
- [ ] In the same pull request, today's `discharge/fwa/v1/segment_monthly` notes stop promising projection partitions
      (`scenario` "historical, ssp245, ssp585", "A projection partition holds several periods"): wording only, and only
      under answer 1 (a) or (b)
- [ ] crate's review clean and its checks green; merged and released by answer 10; the release installed; wet's
      `DESCRIPTION` asks for it (`crate (>= <release>)`). Under 10 (b) or no answer, Phase 3 goes on and Phase 4 waits

Changed by the plan's review: two limits added from `research/pcic_scenarios.md`; what the ensemble row carries in its two
columns that are not numbers to average; where the wait falls.

## Phase 3: Batch 69, the loader and the readers

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] Tests first, on a made-up scenario tree written to a temporary directory by `tests/testthat/helper-scenario.R` (two
      segments, two pathways, two models and the ensemble, two periods): `tests/testthat/test-wet_catalog.R`,
      `test-wet_db_load.R`, `test-wet_segment_monthly.R`, `test-wet_segment_daily.R`. Each new stop is shown to fire by
      breaking the tree. Every test that passes today still passes unedited, the mock of `wet_segment_sources()` and the
      two tests of an unknown scenario among them
- [ ] `R/wet_catalog.R`: the tree's ID and manifest address, `wet_catalog(tree = )` takes its name, option
      `wet.scenario_catalog_url` overrides it; the documentation's layout section stops saying "later `ssp245` and
      `ssp585`" of today's tree
- [ ] `R/wet_segment_monthly.R`: `wet_segment_sources()` gains the new dataset's row (the one new source) and is otherwise
      as it is; a second lookup gives the dataset a scenario lives in, by timebase (`historical`: today's; the two
      pathways: the new tree's monthly dataset, and no daily one). An unknown scenario reads today's dataset and gets the
      store's own error
- [ ] `wet_segment_monthly()` and `wet_segment_read()` gain `period` and `forcing` after `catalog`. For a scenario of the
      new tree `period` is needed and must be one the tree holds; `forcing` left out is the tree's default forcing, and
      named is that model's. Both stores filter on the period; the parts read opens the one part of that forcing, and the
      Postgres read filters on `forcing`. A default read stops if a row is not the default. For `historical` both are
      left out and the read is today's, value for value
- [ ] From parts, the catalogue read is the scenario's own tree's, and a catalogue of another tree is refused; the three
      errors that tell a reader to load with `wet_catalog()` name the scenario's tree
- [ ] `R/wet_segment_daily.R`: a pathway has no days, and asking for them says so
- [ ] `R/wet_db_load.R`: the default-row check is per period where the catalogue's tree ID is the scenario tree's, and as
      it is elsewhere (the test that loads two default rows for a segment and month into today's table still refuses);
      `forcing` names the forcings to fetch and load, recorded as a subset; the documentation says which rule holds
      where, and that the annual default of a pathway needs a period (the recipe fresh joins by gives four rows a
      segment without one). Tests load under a throwaway schema, never `discharge_scenario` in a shared database
- [ ] The documentation of `wet_segment_monthly()` shows a change worked out: six reads by forcing, each less its own
      1981–2010, then the median; and says the default row's own difference is not that number
- [ ] `devtools::document()`; `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`,
      `man/wet_segment_daily.Rd`; lints compared per file against `origin/main`; `pkgdown::check_pkgdown()`
- [ ] The three R files are in other code lists, and the tests that derive those lists still pass:
      `scripts/air_publish_lib.R` and `scripts/segment_traits_lib.R` (each tree's next upload then needs its build made
      again first), `scripts/temp_trait_candidates_lib.R` and `scripts/temp_flow_lib.R` (their reports stand as records
      of the code before). `scripts/discharge_publish_own.R` already leaves the three out of the flow tables' guard

Changed by the plan's review: `wet_segment_sources()` keeps its signature (its three other callers were found); where the
two arguments go; how a read finds the default forcing and what both stores filter; the loader's key and its `forcing`;
the error texts; the worked change in the documentation; this phase no longer waits on crate's release.

## Phase 4: Batch 69, the tree built and checked

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] Only under answer 4 (b) or 8 (b): the edits and the rebuilt scenario report that "What another answer changes" lists,
      committed before anything below
- [ ] `scripts/segment_flow_check_lib.R` and `tests/testthat/test-segment_flow_check_lib.R`: `sfc_check_depth()` and
      `sfc_check_mark()` scale a row to the segment's own area only where the source is `wet_balance`. The sources whose
      flow is scaled become a named set that the new source joins; today's two sources check exactly as they do. The file
      is left out of the flow tables' guard already; read what else sources it (`scripts/discharge_publish.R`,
      `scripts/segment_lut_area.R`) and say in the commit that neither result moves
- [ ] A receipt declaration named for the tree's ID under `inst/receipt/`: the inputs (the accumulations by the scenario
      report's files and code md5s, the polygons' md5, the fwapg commit from `WET_FWAPG_COMMIT`, the lookup's and the
      main-flow tree's md5s, the province run whose areas the check read), the settings (crate's release, the ensemble's
      statistic, the rule for segments off their own line) and the summary (`parts`, `rows_segment_monthly`)
- [ ] `scripts/scenario_publish_lib.R`, tests first: one accumulation to its rows (`so_segment()`, then long, the segments
      answer 7 and answer 9 leave out dropped, `period` set, the default by answer 5); the ensemble rows; the conform to
      crate's schema; the part writer (a period at a time, sorted by watershed group, segment, period, month); the code
      list `sp_code_files`, which a test derives from what the script sources and calls
- [ ] A new `scripts/scenario_publish.R`, laid out as `scripts/segment_traits.R`: BUILD by default, which first removes the
      last manifest and receipt so a build that refuses leaves nothing publishable. It refuses an uncommitted tree, a
      database that is not the segment report's, an accumulation that is not the scenario report's (Phase 1's reads) and
      a gauge bundle that is not rule 5's. It writes
      `<WET_DATA_ROOT>/publish/<tree>/segment_monthly/scenario=/forcing=/source=/part-100.parquet`, fourteen parts under
      answer 5 (a), then `receipt.json`, `manifest.json` (the source's description carries the limits, its citation
      PCIC's) and `data/checks/scenario_publish_20260717.txt`, which holds no time, host or path.
      `scripts/discharge_publish_own.R` gains it, and `tests/testthat/test-worker_exports.R` its count of worker calls
      (the segment readers it calls each start workers)
- [ ] The checks read the written parts back, a period at a time, and do not pass through the code that wrote them. Every
      model row: the flow is the depth over the area the area rule gives, restated by
      `scripts/segment_flow_check_lib.R` with the polygons' codes and upstream areas from the shipped province run's
      files (`sfc_polygons()`), within `sfc_tol`; `area_source` by the same rule; the depth and the coverage are the
      accumulation's at the lookup's polygon; the accumulation's upstream area is that run's within `sfc_tol`; the twelve
      months' volumes are the year's
- [ ] The ensemble's rows are the statistic of the six model rows as read back, by a formula written out in duckdb (for
      the median, half the sum of the third and fourth smallest), not by `so_ensemble()`: identical, or within a
      tolerance the report states
- [ ] Exactly one default per segment, month, scenario and period, and it is the row answer 5 names
- [ ] Complete and no more: the expected segments are taken by the check's own query of the database (a polygon in the
      Fraser, on its own line, less answer 9's), and their count is held to the scenario report's: 1,011,999 with a value
      less 12,248 off their line, 999,751, less answer 9's. Each has 13 rows a period in every part and no other segment
      has any. Each row's `watershed_group_code` is the segment's group in the database. The rows and bytes of each part
      are printed, each under S3's 5 GB single PUT
- [ ] At rule 5's 73 gauges, read from the parts by the bundle's segments: the default row's 1981–2010 year is the report's
      `base m3/s` at three decimals; and from the six model rows, the median, lowest and highest of the six models' own
      changes in each period and pathway are the report's `d m3/s` and its three percents at the precision printed. A
      gauge whose segment answer 7 leaves out is counted in the report and held from the accumulation instead
- [ ] The built tree read as a reader would, from its local manifest: `wet_catalog()`, `wet_catalog_verify()` over every
      file, `wet_segment_monthly(catalog = )` at the 73 gauges equal to the parts as read back, and one pathway's default
      rows loaded with `wet_db_load(forcing = )` under a throwaway schema, counted and dropped
- [ ] `WET_SP_PLANT` breaks one thing a run (a segment dropped, a value moved, a period's label swapped, a second default,
      a wrong watershed group) and each stop fires, reported under `<WET_DATA_ROOT>/logs/406/`
- [ ] BUILD run twice at one commit: the report byte-identical and the parts' digest the same. The report committed. Run
      logs under `<WET_DATA_ROOT>/logs/406/`

Changed by the plan's review: the flow check's lib is edited, since its scaled branch is named for one source; the
polygons' areas have a stated, independent source; the gauge check says which printed numbers it holds and reads the
bundle; the tree is read through the readers before any upload; the watershed group is checked; the expected set is the
check's own; the receipt's declaration comes before the first build; the worker test is not conditional.

## Phase 5: Batch 69, the upload (only under answer 11 (a), with the prefix open by answer 12)

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] PUBLISH (`WET_PUBLISH=1`) refuses unless the committed report names this tree's digest and no file in
      `sp_code_files` has changed since the build's commit. It uploads each part as one PUT whose md5 S3 checks, then the
      receipt and the manifest, removes any key under the prefix the manifest does not name, reads the public manifest
      anonymously, verifies every file, and rewrites the report's live-build line
- [ ] If the session's permissions refuse the upload, the owner is handed the one command, and the phase waits for it
- [ ] The report it leaves modified is committed
- [ ] Read back from the live tree: `wet_catalog(tree = )`, `wet_catalog_verify()`, and `wet_segment_monthly()` at one of
      the 73 gauges, 1981–2010, the year, the default forcing, equal to the report's `base m3/s` for that gauge at three
      decimals; and its six model reads for one later period, whose changes' median is the report's `d m3/s`
- [ ] `wet_catalog()`'s help and the README now say the tree is published

Changed by the plan's review: the read-back named a gauge the scenario report does not hold and a number it does not
print; it now names numbers the report prints.

## Phase 6: Batch 69, the records

- [ ] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [ ] `research/pcic_scenarios.md`: the stored form and each answer with its date, what is built or published and where,
      the limits, the counts Phase 1 made; its status line and "What is left"
- [ ] `research/discharge_publish.md`: scenarios live in a tree of their own and why, the default row's rule per tree, the
      `ensemble` forcing as the statistic answer 5 chose (it reads "an ensemble mean" today), and its naming and layout
      sections no longer promise projection partitions in today's dataset; `research/README.md`
- [ ] `CLAUDE.md`: the new script and lib, the tree, the readers' two new arguments, the loader's rule and its `forcing`,
      "Published by wet" only if live, and that an edit to the three R files stales the air and catchment trees' next
      uploads
- [ ] `NEWS.md`: a bullet under the development heading, which says the tree is published only if it is; the pull request
      body carries `Bump: minor`
- [ ] #398's body rewritten to what was decided and built; #399's told the form batch 70 takes

## Owed at the end (reported, done after merge)

- [ ] If the tree was built and not uploaded: the upload, on the owner's word, with the prefix opened first; then the
      help's and the README's sentences, and #398 marked done by hand once the tree is live
- [ ] Anything this build wrote under the worktree's own `data/` is in the main checkout's `data/` before the worktree is
      removed
- [ ] The air and catchment trees' next uploads each need their build made again first, because code they list changed here

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The schema:** crate's own tests and checks, and every written part conforms to it in the build.
- **The readers and the loader:** tests on the made-up tree, each new stop shown to fire; every test of today's read and
  load passing unedited on the shared discharge fixture; the built tree read through them in Phase 4.
- **The tree:** the build's checks, each reading the parts back by a path other than the one that wrote them, with the
  areas from the province run; the planted breaks; the gauge table held to move 51's report; two builds identical.
- **The upload:** the anonymous verify of every file, and a reader's read equal to a number the scenario report prints.
- **No request to PCIC:** the script sets PCIC's address to one that refuses, as `scripts/scenario_output.R` does, and reads
  no gridded file.
