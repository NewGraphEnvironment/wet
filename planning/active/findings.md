# Findings — Backlog sweep 2026-12-26 (#384)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#14
#67
#76
#111
#113
#118
#124
#137
#140
#214
#215
#217
#223
#232
#239
#245
#246
#252
#316
#317
#319
#321
#325
#330
#331
#332
#333
#334
#335
#336
#339
#341
#342
#345
#361
#374
#379
#382
#384

## What was measured (2026-12-26, at 6707a795)

- **Unplaced:** #382 (and #384, this sweep). No issue was left open in a ticked batch, and no open move's member has left its umbrella's table.
- **#382's numbers:** the checks' are in `data/checks/scenario_basis_20260717.txt`; the transfer cost (17 GiB a run, and 13 hours at one request at a time; about 1.5 hours as fwapg's job fetches) is in `research/pcic_channel_scale.md`.
- **The CMIP5 cache:** 720 files, 60 for each of the 12 runs (two variables, 30 years), 10.61 GiB. The three later periods are 89 calendar years, so 2,136 files, about 31 GiB at the same size.
- **fwapg's crosswalk job** (its working branch): it takes `MODEL`, `SCENARIO` and `YEARS`; it fetches with `xargs -P 3`, waiting only after a failed try, with no lock; it stops above 100 outlets with no series, which TaiESM1's 14,577 on the coast pass. It reads `beehive.pacificclimate.org`, whose robots.txt disallows every path to every agent (`research/pcic_hydrology.md`).
- **Several periods in one scenario:** `wet_db_load()` stops on more than one picked row per segment and month within a scenario (its primary key does carry `period`); `wet_segment_read()` stops on a second row for one source, segment and month, whatever the period or model. `research/discharge_publish.md` leaves `pick` per period undecided until a projection is built.
- **crate 0.27.0's `segment_monthly` schema:** says a projection partition holds several periods, and names the scenarios `historical`, `ssp245` and `ssp585` and the sources `pcic_routed` and `wet_balance`; it says one `pick` row per segment, month and scenario.
- **Code lists:** `R/wet_catalog.R` and `R/wet_db_load.R` are in `air_code_files` and `trait_code_files`, `R/wet_segment_monthly.R` in `trait_code_files`; PR #337's inputs cache is keyed on `R/wet_catalog.R` and `R/wet_segment_monthly.R`.
- **Move 50:** both moves it waits on have merged; it is claimed. When the claims were read it had no branch; its plan has since been written in its own worktree, uncommitted, with nothing built.
- **PR #337:** open, last changed 2026-12-15. It shares only `CLAUDE.md` with move 51 and move 50.
- **Singles waiting outside the file:** cd's cell elevation (#246) is still open, and no single has changed since the last pass. The others were not asked again.
- **Peer repositories** (open issues and pull requests, on "scenario" and "CMIP6" in the fwapg fork, crate and knowledge, "scenario" alone in fresh, link and cd): the fork has one open question that bears (routing PCIC's flow on the FWA instead of placing its outlets) and nothing for running the CMIP6 runs; cd has an open exploration of future climate that asks to share names, periods and models; the rest do not bear.
- **Research check:** seven files flagged by words alone, the seven the last passes settled.
- **From the Plan review, each probed:** `scripts/discharge_publish.R` stops on any changed file under `R/` or `scripts/` that is not in `scripts/discharge_publish_own.R`, so new scripts are listed there; it empties the local tree at each build and writes `scenario=historical`; `publish_forcing` in `scripts/discharge_publish_lib.R` holds one forcing per source; `wet_catalog_digest()` covers every part, so a new part changes the digest `vd_published()` holds; `wet_segment_read()` asks for both sources by default and stops where a scenario lacks one.

## Umbrella body, move 51

Title: `Backlog move 51: Scenario flows per segment, from PCIC's gridded runs in the Fraser and its routed runs elsewhere`

~~~~markdown
**If we do it:** wet publishes mean flow per Freshwater Atlas segment for 2011–2040, 2041–2070 and 2070–2099 beside its 1981–2010 normals, each change taken within one model run. **If we never do:** wet publishes 1981–2010 normals only.

Order: `planning/backlog.md`, move 51. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on move 50 (#379), for the owner's answer on depth of runoff there, the flow tables' `area_source` column and the code that applies the area rule. It shares `CLAUDE.md` with moves 44 and 45 (and `research/README.md` with 45), and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 51, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 65: scenario flows per segment

**Why here:** #382 builds what move 25's two checks cleared: mean flow per segment for 2011–2040, 2041–2070 and 2070–2099, annual and monthly, each as a value and as a change from the same run's own 1981–2010. PCIC's gridded CMIP5 runs serve the Fraser (six models under two pathways) and its routed CMIP6 runs the coast, Columbia and Peace (nine models under two pathways, TaiESM1 with nothing on the coast). It waits on move 50 for three things: the owner's answer on whether a flow on a segment measured further down its river keeps its polygon's depth of runoff, the flow tables' `area_source` column, and the code that applies the area rule. The Fraser's flows need all three; the routed half needs them only for its depth of runoff and the column.

It is probably more than one pull request, in two halves that can be built apart. The Fraser half needs nothing from fwapg: 2,136 more gridded files (about 31 GiB, one request at a time at least 10 s apart, under the shared reader's lock, by the transport in `scripts/scenario_basis_lib.R`), accumulated month by month as `scripts/scenario_basis.R` does. The rest needs fwapg's crosswalk job run for up to 18 runs, about 17 GiB and 13 hours of transfer each. That job reads another of PCIC's hosts, whose robots.txt refuses every agent, three batches at once with no pause and no lock, so how it should read them is the owner's to settle before the first request. No issue in the fwapg fork carries that work, so the plan files one there, and reads the fork's open question on routing PCIC's flow on the FWA instead, which could replace the job if PCIC publishes gridded runoff for the CMIP6 runs. One session reads from PCIC at a time.

What the build meets, read for this pass. `wet_db_load()` refuses a scenario with more than one default row per segment and month, and `wet_segment_monthly()` stops on a second row for a segment, month and source. So several periods in one scenario need both changed, and several models need the reader changed, and the loader too if each model has a default row. The reader also asks for every source it knows, and stops where a scenario lacks one, so a new source needs a rule per scenario or the historical read breaks. crate's schema allows several periods in a projection's partition, but says one default row per segment, month and scenario, and names neither an RCP pathway nor a source for gridded runoff wet accumulates, so a crate release comes first in either half. The published dataset has one manifest, rewritten whole from one local tree, so new partitions, or a new dataset in the same tree, need the historical parts, 33 GB, in the tree that publishes them, and `scripts/discharge_publish.R` empties that tree at each build and writes the historical scenario alone. They also change the live build's digest with no historical value moved, so what batch 64 reruns or keeps as a record is gone through again. A separate tree avoids that, but needs its own variable name and probably the bucket opened to anonymous reads of it. `R/wet_catalog.R` and `R/wet_db_load.R` are in the air and catchment trees' code lists, and `R/wet_segment_monthly.R` in the catchment tree's, so an edit stales each tree's next upload; `R/wet_catalog.R` and `R/wet_segment_monthly.R` also key PR #337's inputs cache, if that has merged. cd's open exploration of future climate asks to share names, periods and models, so the answers here are told there. Split from move 25, so it joins a move other than that one. Members: #382.

**Touches:** a new `scripts/scenario_output.R`, a new `scripts/scenario_output_lib.R`, a new `tests/testthat/test-scenario_output_lib.R`, a new `data/checks/scenario_output_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_monthly.R`, `DESCRIPTION`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`; only if the shared test tree gains a scenario, `tests/testthat/helper-discharge.R`, `inst/extdata/discharge_manifest.json`; only if the answer is new partitions or a new dataset in the published tree, `scripts/discharge_publish.R`, `scripts/discharge_publish_lib.R`, `tests/testthat/test-publish_report_live.R`, `inst/receipt/discharge_fwa_v1.yaml`, `data/checks/discharge_publish_20260717.txt`, and the records that name the live digest, which the plan lists by a search; only if it is a separate tree, a new `scripts/scenario_publish.R`, a new `data/checks/scenario_publish_20260717.txt` and a receipt declaration named for that tree's ID

**Decided at the gate:** the owner's: new `scenario=` partitions of the published dataset, a new dataset in the same tree, or a separate tree with its own variable name and bucket access; in any of them, the scenario names the Fraser's CMIP5 pathways take beside the CMIP6 ones, and the `source` name for a gridded run wet accumulates, which is neither of today's two; the period labels, since 2070–2099 and 2041–2070 share a year; whether each model's rows are published or the ensemble's alone, and its statistic (the median and the range over models); how a change is stored (a column, rows of its own, or worked out on read; in flow or in percent); the default source per period; whether TaiESM1 is used in the Columbia and Peace, which needs fwapg's job changed for it, or left out everywhere; how fwapg's job reads PCIC; whether the Fraser is built and published first or everything at once, which would make this move wait on fwapg's job; and the upload. How the two generations differ where the Fraser meets the coast and the Columbia is measured before the second of the two is published, and a Fraser published alone says that check has not been run.

| issue | title |
|---|---|
| #382 | Scenario period means per segment: build on CMIP6 routed, and CMIP5 gridded in the Fraser |
~~~~

## Patch to `planning/backlog.md`

Move 51's umbrella is `#9001` until step 7 files it.

~~~~diff
--- a/planning/backlog.md
+++ b/planning/backlog.md
@@ -282,6 +282,23 @@
 open on either schema but its open rename of the source family the schema IDs carry; knowledge has open work on a script that
 reads the catchment tree and records its build · re-listed before writing (2026-12-24 UTC): the same 42 issues open, PR #337 not
 merged · #377
+
+**Verified:** 2026-12-26 against 39 open issues · **Produced by:** a read of every open issue the file did not place
+(#382, filed on 2026-12-26 by move 25 to build the scenarios its two checks cleared, and split from it, so it joins a move
+other than that one) and its comments · its premises read against `origin/main` at 6707a795: `data/checks/scenario_basis_20260717.txt`
+gives the checks' numbers and `research/pcic_channel_scale.md` the transfer cost; the 1981–2010 files of all 12 CMIP5 runs are cached (720 files, 10.6 GiB), and the three later
+periods are 2,136 more, about 31 GiB at the same size; fwapg's crosswalk job takes a model and a scenario already, still
+fetches three batches at once with no pause between requests, and stops at more than 100 outlets with no series, so
+TaiESM1 stops it; what #382 does not say, read for this pass: the loader refuses a scenario with
+two default rows for one segment and month, and the segment reader one with two rows from one source, so neither takes
+several periods in a scenario as it stands, which the batch says · since the last
+pass, moves 49 (PR #381) and 25 (PR #383) merged, so nothing move 50 waits on is left; it is claimed, and its plan is written with nothing built; PR
+#337 (#325) is open, unchanged since 2026-12-15, so moves 44 and 45 still wait on it and move 23 on move 45 · the singles
+that wait on something outside this file: nothing seen to have moved · the research check (the same seven files flagged as the last
+pass found, by words alone, each settled by an earlier pass: no issue) · open issues and pull requests across the
+organisation on scenarios and PCIC's routed runs: the fwapg fork has none for running the CMIP6 runs through its job, and an
+open question on routing PCIC's flow on the FWA instead, which could replace that job if PCIC publishes gridded runoff for those runs; cd has an open exploration of future
+climate that asks to share scenario names, periods and models with wet; crate has none · #384
 
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
@@ -351,6 +368,7 @@
 | - [x] 48 | #371 | 61, 62: the shipped province run and its fit made again, the discharge build's code check (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/376 | S | — | opus |
 | - [x] 49 | #378 | 63: the catchment tree's area on segments measured further down their river (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/381 | N | — | opus |
 | - [ ] 50 | #379 | 64: the flow tables on the same segments (1 issue) | open | D | 25, 49 | fable then opus |
+| - [ ] 51 | #9001 | 65: scenario flows per segment, from PCIC's gridded runs in the Fraser and its routed runs elsewhere (1 issue) | open | J | 50 | fable then opus |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
 (labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.
@@ -423,6 +441,7 @@
 | 62 | #371 | the discharge build's code check: #368 | 1 | — | likely | the next flow rebuild's other prerequisite: once the tables are made again, the list decides whether a later change to an unrelated file stops the build |
 | 63 | #378 | the catchment tree's area on segments measured further down their river: #373 | 1 | the owner's: whether a row says which area it carries (a column or a status, or the help alone), one answer for both trees; the shares and means left at the polygon's outlet beside an area at the segment; the 362 new falls and the 812 estimated areas, accepted or left as published; a correction inside `v1` or a `v2` beside it, one answer for both trees; when to upload, since the two trees disagree until batch 64's | — | the rule is decided and its functions are written; this tree is the smaller of the two builds and waits on nothing, so the shared answers are settled here |
 | 64 | #379 | the flow tables on the same segments: #374 | 1 | the owner's: whether the balance keeps its polygon's depth of runoff with the new area; the upload, which changes the default source on 603 segments if that depth is kept | — | one rebuild of the monthly and daily tables, one upload and one round of the reruns a republish needs |
+| 65 | #9001 | scenario flows per segment: #382 | 1 | the owner's, all stored data: a new dataset or new partitions of the published one, and the scenario names the Fraser's older pathways take; the source name for a gridded run wet accumulates; the period labels; which rows are published, each model's or the ensemble's alone, and its statistic; how a change is stored; the default source per period; whether TaiESM1 is used inland or left out; the Fraser first, or the whole province at once; how fwapg's job reads PCIC; and the upload | — | one stored form and one loader and reader change serve both products; it follows batch 64, whose answer on depth of runoff, area column and code the scenario flows take; PR #337 shares `CLAUDE.md` alone, so whichever merges second brings main in |
 
 ### 1. Province inputs and run comparison
 
@@ -1671,7 +1690,56 @@
 by area and 603 segments change their default source, or takes the segment's own depth, which nothing works out today, so it
 is new work with its own count; and the upload, which under batch 63's answer overwrites the published flows in place (undone only by building the old tables again) or lands beside them as a `v2`, with `pick` renamed `is_default` and the files that name the dataset IDs added to what this batch touches. Which older
 reports are rerun and which stay as the record of the build they read is the plan's.
+
+### 65. Scenario flows per segment
+
+- [ ] Carried by move 51, #9001
+
+#382 builds what move 25's two checks cleared: mean flow per segment for 2011–2040, 2041–2070 and 2070–2099, annual and
+monthly, each as a value and as a change from the same run's own 1981–2010. PCIC's gridded CMIP5 runs serve the Fraser (six
+models under two pathways) and its routed CMIP6 runs the coast, Columbia and Peace (nine models under two pathways, TaiESM1
+with nothing on the coast). It waits on move 50 for three things: the owner's answer on whether a flow on a segment measured
+further down its river keeps its polygon's depth of runoff, the flow tables' `area_source` column, and the code that applies
+the area rule. The Fraser's flows need all three; the routed half needs them only for its depth of runoff and the column.
+
+It is probably more than one pull request, in two halves that can be built apart. The Fraser half needs nothing from fwapg:
+2,136 more gridded files (about 31 GiB, one request at a time at least 10 s apart, under the shared reader's lock, by the
+transport in `scripts/scenario_basis_lib.R`), accumulated month by month as `scripts/scenario_basis.R` does. The rest needs
+fwapg's crosswalk job run for up to 18 runs, about 17 GiB and 13 hours of transfer each. That job reads another of PCIC's
+hosts, whose robots.txt refuses every agent, three batches at once with no pause and no lock, so how it should read them is
+the owner's to settle before the first request. No issue in the fwapg fork carries that work, so the plan files one there,
+and reads the fork's open question on routing PCIC's flow on the FWA instead, which could replace the job if PCIC publishes
+gridded runoff for the CMIP6 runs. One session reads from PCIC at a time.
 
+What the build meets, read for this pass. `wet_db_load()` refuses a scenario with more than one default row per segment and
+month, and `wet_segment_monthly()` stops on a second row for a segment, month and source. So several periods in one scenario
+need both changed, and several models need the reader changed, and the loader too if each model has a default row. The reader
+also asks for every source it knows, and stops where a scenario lacks one, so a new source needs a rule per scenario or the
+historical read breaks. crate's schema allows several periods in a projection's partition, but says one default row per
+segment, month and scenario, and names neither an RCP pathway nor a source for gridded runoff wet accumulates, so a crate
+release comes first in either half. The published dataset has one manifest, rewritten whole from one local tree, so new
+partitions, or a new dataset in the same tree, need the historical parts, 33 GB, in the tree that publishes them, and
+`scripts/discharge_publish.R` empties that tree at each build and writes the historical scenario alone. They also change the
+live build's digest with no historical value moved, so what batch 64 reruns or keeps as a record is gone through again. A
+separate tree avoids that, but needs its own variable name and probably the bucket opened to anonymous reads of it.
+`R/wet_catalog.R` and `R/wet_db_load.R` are in the air and catchment trees' code lists, and `R/wet_segment_monthly.R` in the
+catchment tree's, so an edit stales each tree's next upload; `R/wet_catalog.R` and `R/wet_segment_monthly.R` also key PR
+#337's inputs cache, if that has merged. cd's open exploration of future climate asks to share names, periods and models, so
+the answers here are told there. Split from move 25, so it joins a move other than that one. Members: #382.
+
+**Touches:** a new `scripts/scenario_output.R`, a new `scripts/scenario_output_lib.R`, a new `tests/testthat/test-scenario_output_lib.R`, a new `data/checks/scenario_output_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_monthly.R`, `DESCRIPTION`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`; only if the shared test tree gains a scenario, `tests/testthat/helper-discharge.R`, `inst/extdata/discharge_manifest.json`; only if the answer is new partitions or a new dataset in the published tree, `scripts/discharge_publish.R`, `scripts/discharge_publish_lib.R`, `tests/testthat/test-publish_report_live.R`, `inst/receipt/discharge_fwa_v1.yaml`, `data/checks/discharge_publish_20260717.txt`, and the records that name the live digest, which the plan lists by a search; only if it is a separate tree, a new `scripts/scenario_publish.R`, a new `data/checks/scenario_publish_20260717.txt` and a receipt declaration named for that tree's ID
+
+Gate (the owner's): new `scenario=` partitions of the published dataset, a new dataset in the same tree, or a separate tree
+with its own variable name and bucket access; in any of them, the scenario names the Fraser's CMIP5 pathways take beside the
+CMIP6 ones, and the `source` name for a gridded run wet accumulates, which is neither of today's two; the period labels, since
+2070–2099 and 2041–2070 share a year; whether each model's rows are published or the ensemble's alone, and its statistic (the
+median and the range over models); how a change is stored (a column, rows of its own, or worked out on read; in flow or in
+percent); the default source per period; whether TaiESM1 is used in the Columbia and Peace, which needs fwapg's job changed
+for it, or left out everywhere; how fwapg's job reads PCIC; whether the Fraser is built and published first or everything at
+once, which would make this move wait on fwapg's job; and the upload. How the two generations differ where the Fraser meets
+the coast and the Columbia is measured before the second of the two is published, and a Fraser published alone says that
+check has not been run.
+
 ## Singles
 
 - #14: transboundary flow; no shared cost with any batch.
~~~~
