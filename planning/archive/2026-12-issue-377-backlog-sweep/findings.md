# Findings — Backlog sweep 2026-12-24 (#377)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#4
#14
#67
#76
#111
#113
#118
#124
#137
#140
#205
#214
#215
#217
#223
#232
#239
#241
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
#355
#361
#373
#374
#377

## What was measured (2026-12-24, at 312a0f2d)

- **Unplaced:** #373 and #374 (and #377, this sweep). No issue was left open in a ticked batch.
- **Both issues' premise:** `data/checks/segment_lut_area.txt` holds every count they quote (53,833 segments in the case, 37,102 over 5 % off, 7,415 over double; 20,497 publishing the balance, 14,874 and 3,032 of those; 600 and 3 picks; 4,053, 2,642, 1,411 and 362 falls; 812 areas by length, 788 over double). `sla_class()`, `sla_rule_area()` and `sla_picks()` are in `scripts/segment_lut_area_lib.R` and no published tree's build sources that file.
- **The live builds:** both manifests answer and were last written on 2026-12-15, the uploads the tracked reports record.
- **#374's wait on #370:** met. #370 closed on 2026-12-24 (PR #376); the remade run has no segment tables, so the flow rebuild makes them first.
- **The counting script:** `scripts/segment_lut_area.R` line 183 takes the published area from the catchment tree's `log_area`, and line 278 uses it for the flow counts, so rebuilding the catchment tree first blinds the flow count. Batch 63 settles it, from the province run's `upstream_area_m2`.
- **Code lists:** `trait_code_files` is defined in `scripts/segment_traits_lib.R`, which `air_code_files` names, so any new file in the catchment build's list stales the air tree's. `scripts/segment_lut_area_lib.R` is on the list of files no segment table reads.
- **From the Plan review, each probed:** `chk_shared` in `scripts/segment_traits.R` compares `log_area` across a polygon's segments; the discharge receipt names no main-flow tree; the coverage group table counts `pick`; PR #337's `tf_inputs_code` names both segment readers; `research/discharge_publish.md` says a version bumps when a column changes meaning.
- **What reads the flow build:** from a search for `wet_catalog(`, `wet_catalog_digest(`, `vd_published(` and the two segment readers over `scripts/`, `data-raw/`, `vignettes/`, `README.md`, `R/` and `tests/`, and for the bundle names over the same; the reports naming the live digest or commit by a search of `data/checks/`. Batch 64 lists them.
- **Move 25:** 41,361 of 48,716 outlet listings were cached at 19:17 UTC, one request about every 10 s, so about 20 hours are left. Its branch names neither issue.
- **PR #337:** open, last changed 2026-12-15, conflicting with main.
- **Waits:** moves 44 and 45 wait on PR #337 alone; no row waits on an issue, and there is no wait by hand.
- **Singles waiting on something outside the file:** #111 (the fork's downstream walk decision, open), #137 (knowledge's per-stream salmon records, open), #246 (cd's cell elevation, open), #113, #232, #252 and #336 (no comment or edit since the last pass that changes them).
- **Peer repositories:** crate has nothing open on either tree's schema beyond the open rename of the source family; the fwapg fork has two open issues on streams the lookup has no row for, one whose fix would add about 2,835 rows; knowledge has an open issue on the script that reads the catchment tree.
- **Research check:** seven files flagged by words alone, the seven the last passes settled.

## Umbrella body, move 49

Title: `Backlog move 49: The catchment tree's area on segments measured further down their river`

~~~~markdown
**If we do it:** a segment partway up a river reads its own upstream area in `wet_segment_traits()`, so area no longer jumps up and back down along the upper Bulkley, and the two answers the flow tables also need (whether a row says which area it carries, and how the case is counted after a rebuild) are settled. **If we never do:** 53,833 main-flow segments (1.2 %) keep the area at the outlet of a polygon coded below them, 7,415 of them more than double their own, with the documentation saying so.

Order: `planning/backlog.md`, move 49. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on no move. It shares `CLAUDE.md` with moves 25, 44 and 45 (and `research/README.md` with 25 and 45, `research/catchment_traits_segments.md` with 45), and whichever merges second brings main in. Move 50 waits on it.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 49, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 63: the catchment tree's area on segments measured further down their river

**Why here:** #373 builds the rule the owner chose on 2026-12-22: a segment on its polygon's own line, whose lookup polygon has a local code below the segment's own, takes `log_area` from the main-flow tree's `upstream_area_ha`; every other segment keeps the area it has. That is 53,833 main-flow segments, 37,102 of them now more than 5 % off (`data/checks/segment_lut_area.txt`). The rule's functions exist (`sla_class()`, `sla_rule_area()`); the build and its checks do not use them. The tree is built on the province run the live one names, `768876badf`, which is set aside and reached from a worktree of links, as `CLAUDE.md` says. The main-flow tree carries no fwapg commit, so the build and its receipt name it by an md5 of what they read, as the count does.

What the build meets. The station check holds `log_area` to the temperature baseline's frame within a relative 1e-12, and five of the 209 gauges are in the case (08JB002, 08LE020, 08LF033, 08NE039, 08NL050, all within 0.2 %); the owner left the baseline as it is, so the check names those five and holds them to the tree's area. The status and share checks restate the rule from the lookup, so the area needs a check of its own that does not pass through the build's code: every row in the case equal to the tree's area, every other row equal to the live build's. The check that each polygon carries one set of traits (`chk_shared` in `scripts/segment_traits.R`) counts `log_area` in the set, so it would fail: it leaves the area out in the case, and the help and the research file, which say segments on one polygon share their traits, are reworded. crate's schema describes `log_area` as accumulated over the polygons, so its wording (and a column, if the owner wants one) goes in a crate release first, since the build reads the schema at the installed release's tag. `trait_code_files` sits in `scripts/segment_traits_lib.R`, so the edit stales the air tree's code list as well: that tree is not rebuilt here, and its next upload needs a build. `scripts/segment_lut_area.R` takes the published area from this tree, for its flow counts too, so after the upload it finds no gap and cannot count what batch 64 changes: the batch gives it the polygon's area from the province run (`upstream_area_m2`, which both builds read and neither upload changes), or keeps the 2026-12-22 report as the record before and makes the script a check that the rule holds. Today the two trees agree on these segments, both at the polygon's outlet; from this upload until batch 64's, the catchment tree gives the segment's own area and the flow tables still use the polygon's, so either the help pages of both say so or this tree is built now and uploaded just before the flow tables. After the upload `scripts/segment_point_trees.R` reruns, since it holds the live digest; knowledge's reader records the build it read, so it is told of the new one by an issue there. Split from move 47, so it joins a move other than that one.

**Touches:** `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `scripts/segment_lut_area.R`, `scripts/segment_lut_area_lib.R`, `tests/testthat/test-segment_lut_area_lib.R`, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_point_trees.txt`, `inst/receipt/catchment_fwa_v1.yaml`, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`, `research/README.md`, `CLAUDE.md`; only if a column is added, `data-raw/traits_example_data.R`, `inst/extdata/traits_example.csv`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-wet_db_load.R`, `DESCRIPTION`

**Decided at the gate:** the owner's: whether a row says which area it carries, by a column or a status (stored data, and a crate schema change that the flow tables would follow) or by the help alone; whether a row may hold an area at the segment beside shares and means at the polygon's outlet, with the help saying so, or those go to missing; whether the 362 places where the rule makes a new fall (it mends 2,642 of 4,053 and leaves 1,411) and the 812 segments whose tree area is a share of a polygon by length are accepted and said in the help, or keep the published area; whether the change is a correction inside `v1`, which overwrites the published tree in place (the earlier parts are not kept, so undoing it means building them again), or a change of meaning, which by `research/discharge_publish.md`'s version rule lands as `v2` beside `v1` and keeps the old numbers readable, one answer for both trees; and whether this tree is uploaded when built, the two trees disagreeing until batch 64's upload, or held until then.

| issue | title |
|---|---|
| #373 | Catchment tree: give segments measured further down their river the main-flow tree's own area |
~~~~

## Umbrella body, move 50

Title: `Backlog move 50: The flow tables on segments measured further down their river`

~~~~markdown
**If we do it:** the water balance's flow on a segment partway up a river is the flow there, and routed PCIC's runoff there is over the area that flow drains. **If we never do:** 20,497 segments publish as their default a balance flow taken at the outlet of a polygon coded below them, 3,032 of them on an area more than double their own, with the documentation saying so.

Order: `planning/backlog.md`, move 50. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on move 49 (the catchment tree, whose gate settles whether a row says which area it carries) and on move 25 (whose coverage report this move reruns). It shares files with moves 44 and 45, `CLAUDE.md` among them, and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 50, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 64: the flow tables on the same segments

**Why here:** #374 applies the same rule to the flow tables: the balance's flow at a segment in the case is taken over the main-flow tree's area, routed PCIC's `runoff_mm` is over that area too, and `pick` is made again. 20,497 segments publish the balance there, 14,874 of them on an area more than 5 % off; with the balance's depth of runoff kept, 600 would publish routed PCIC in its place and 3 the other way. It waits on move 49, whose gate settles whether a row says which area it carries and whose batch settles how the case is counted once the catchment tree has changed; and on move 25, whose coverage report refuses a live build other than the one its branch names and which edits the script this batch reruns.

What the build meets. The rebuilt province run holds no segment tables (move 48), so the monthly and the daily table are made first (13 minutes, then about 2.4 hours and 39 GB, by the zone-blending refit's record), with the rule in both. Four build and publish scripts make the lookup join themselves and all need the rule: `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, whose value checks remake the balance through the lookup, and `scripts/segment_group.R`. `scripts/segment_lut_area_lib.R` is on the list of files no segment table reads (`scripts/discharge_publish_own.R`), so a table script that sources it takes it off, or the list's test fails. The build and its receipt name the main-flow tree by its md5, as batch 63's do. The watershed parts are per polygon and do not change: the batch shows it by comparing the 24 `watershed_monthly` parts' md5s with the live manifest's, since the build prints only a total.

After the upload, what read the build before it is rerun or kept as that build's record. The plan takes the list from two searches (what calls `wet_catalog()`, `wet_catalog_digest()`, `vd_published()` or a segment reader, or reads the table loaded in Postgres; and what reads the bundles those write), not from here. This pass's reading of them: the three bundles of the segment-discharge article, the article itself and the README's map; the Gosnell site's two departure reports and the comparison article's bundle; the coverage report, and its map, since the group table counts the picks; the network join; the group rebuild's three reports; the gauge comparison, which must equal the article's gauge table; and `data/checks/temp_baseline_own_line.txt`, `data/checks/wb_run_published_20260717.txt` and `data/checks/runoff_products_compare_20260717.txt`, which name the build or a bundle's md5 and can stay as records with that said. #374 expects the article's checks to meet the change at the gauges; read for this pass, they do not: they read only routed PCIC at the calibration gauges, whose flow does not use the area, and the published balance on three Bulkley segments, none in the case. What differs is routed runoff at the 11 accepted calibration gauges in the case (07FD004 the furthest, 6.3 %), which the bundle works out over the stations file's area. `scripts/station_regulation.R` reads the build too, two of its stations in the case publishing the balance (HRB2634, 08LG0013): batch 51 reruns it and the station join in move 44, so this batch reruns them only if move 44 has merged first. PR #337's inputs read the published days, and its inputs cache is keyed on both segment readers' files, so if it has merged, this batch's help edits alone stale that cache, which move 45 reads, and its three reports: they are rerun or kept as its record, as batch 52's gate has it. Split from move 47, so it joins a move other than that one.

**Touches:** `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`, `inst/receipt/discharge_fwa_v1.yaml`, `scripts/segment_lut_area.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_lut_area.txt`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `man/figures/readme-pick.png`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_coverage.png`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `research/discharge_publish.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/README.md`, `CLAUDE.md`; only if move 44 has merged first, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv` and `data/checks/station_hydat_join_20261028.txt`; only if PR #337 has merged, its three reports (`temp_flow_inputs`, `temp_flow_recover` and `temp_flow` under the checks folder)

**Decided at the gate:** the owner's: whether the balance keeps the polygon's depth of runoff over the new area, so its flow is today's scaled by area and 603 segments change their default source, or takes the segment's own depth, which nothing works out today, so it is new work with its own count; and the upload, which under batch 63's answer overwrites the published flows in place (undone only by building the old tables again) or lands beside them. Which older reports are rerun and which stay as the record of the build they read is the plan's.

| issue | title |
|---|---|
| #374 | Flow tables: give segments measured further down their river the main-flow tree's own area |
~~~~

## Patch to `planning/backlog.md`

Apply with `git apply` from the repository root after copying the lines between the fences to a file. `#9001` is move 49's umbrella and `#9002` move 50's, stand-ins until each is filed.

~~~~diff
--- a/planning/backlog.md
+++ b/planning/backlog.md
@@ -264,6 +264,24 @@
 requests across the organisation on the discharge build and the province run: none bears on either issue · re-listed
 before writing (2026-12-22 UTC): the same 45 issues open, PR #337 not merged · #369
 
+**Verified:** 2026-12-24 against 42 open issues · **Produced by:** a read of every open issue the file did not place
+(#373 and #374, both filed on 2026-12-22 by move 47 to build the rule the owner chose there, and split from it, so each joins
+a move other than that one) and their comments · each premise read against `origin/main` at 312a0f2d
+(`data/checks/segment_lut_area.txt` gives every count both issues quote; `scripts/segment_lut_area_lib.R` holds the rule and
+nothing published applies it; both live manifests are the ones that report read; #374's wait on #370 is met, the shipped
+run made again by move 48, without its segment tables) · found by the read: `scripts/segment_lut_area.R` takes the
+published area from the catchment tree's `log_area` for the flow counts too, so once that tree is rebuilt the script can no
+longer count the flow tables' case, which batch 63 settles before batch 64 needs it · since the last pass, moves 47 (PR #375) and 48 (PR
+#376) merged; move 25 is claimed, its last requests (the outlet listings) about 85 % in, and nothing on its branch names either issue; PR
+#337 (#325) is open, unchanged since 2026-12-15 and in conflict with main, so moves 44 and 45 still wait on it and move 23
+on move 45 · the singles that wait on something outside this file: nothing they wait on has moved · the research check (the
+same seven files flagged as the last pass found, by words alone, each settled by an earlier pass: no issue) · open issues and pull requests across
+the organisation on segment area, the watershed lookup and the two trees' schemas: the fwapg fork has open issues on
+streams the lookup has no row for, which are outside this rule, and a rebuild of the lookup that follows its fix would
+change the counts both batches must reproduce, so each names the lookup and the main-flow tree it read; crate has nothing
+open on either schema but its open rename of the source family the schema IDs carry; knowledge has open work on a script that
+reads the catchment tree and records its build · #377
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
 A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
@@ -330,6 +348,8 @@
 | - [x] 46 | #353 | 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/362 | G | 38 | fable then opus |
 | - [x] 47 | #366 | 59, 60: the catchment tree's manifest and catalogue checks exported, segment area on double-line rivers (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/375 | N | — | opus |
 | - [x] 48 | #371 | 61, 62: the shipped province run and its fit made again, the discharge build's code check (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/376 | S | — | opus |
+| - [ ] 49 | #9001 | 63: the catchment tree's area on segments measured further down their river (1 issue) | open: start here | N | — | opus |
+| - [ ] 50 | #9002 | 64: the flow tables on the same segments (1 issue) | open | D | 25, 49 | fable then opus |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
 (labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.
@@ -400,6 +420,8 @@
 | 60 | #366 | segment area on double-line rivers: #364 | 1 | the owner's, once the count is in: the area such a segment takes (from its own codes, from the main-flow tree, or the lookup as it stands, documented); a rebuild of the catchment tree (and of the air tree if the shared lib changes) and of the discharge segment tables, each overwriting a published tree in place and rerunning what reads it, in this move or its own issue; a change to the baseline's frame, which amends the logger pool's registered rule; a lookup defect reported to the fwapg fork | — | one province-wide read of the lookup's river polygons against each segment's own codes serves every reader of the lookup (the catchment tree, the monthly and daily segment tables, the snap and the logger sites), before batch 56 sets the snap's rule and before move 45 scores on the frame |
 | 61 | #371 | the shipped province run and its fit made again: #370 | 1 | none expected: the key, the samples and the fit each have a published value to meet; the owner's only if one differs | — | the next flow rebuild, a group rebuild from the full run and any refit that keeps the shipped inputs start from this run, and it is on no machine |
 | 62 | #371 | the discharge build's code check: #368 | 1 | — | likely | the next flow rebuild's other prerequisite: once the tables are made again, the list decides whether a later change to an unrelated file stops the build |
+| 63 | #9001 | the catchment tree's area on segments measured further down their river: #373 | 1 | the owner's: whether a row says which area it carries (a column or a status, or the help alone), one answer for both trees; the shares and means left at the polygon's outlet beside an area at the segment; the 362 new falls and the 812 estimated areas, accepted or left as published; a correction inside `v1` or a `v2` beside it, one answer for both trees; when to upload, since the two trees disagree until batch 64's | — | the rule is decided and its functions are written; this tree is the smaller of the two builds and waits on nothing, so the shared answers are settled here |
+| 64 | #9002 | the flow tables on the same segments: #374 | 1 | the owner's: whether the balance keeps its polygon's depth of runoff with the new area; the upload, which changes the default source on 603 segments if that depth is kept | — | one rebuild of the monthly and daily tables, one upload and one round of the reruns a republish needs |
 
 ### 1. Province inputs and run comparison
 
@@ -1571,7 +1593,93 @@
 **Touches:** `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`
 
 Gate: none for the owner.
+
+### 63. The catchment tree's area on segments measured further down their river
+
+- [ ] Carried by move 49, #9001
+
+#373 builds the rule the owner chose on 2026-12-22: a segment on its polygon's own line, whose lookup polygon has a local
+code below the segment's own, takes `log_area` from the main-flow tree's `upstream_area_ha`; every other segment keeps the
+area it has. That is 53,833 main-flow segments, 37,102 of them now more than 5 % off (`data/checks/segment_lut_area.txt`).
+The rule's functions exist (`sla_class()`, `sla_rule_area()`); the build and its checks do not use them. The tree is built
+on the province run the live one names, `768876badf`, which is set aside and reached from a worktree of links, as
+`CLAUDE.md` says. The main-flow tree carries no fwapg commit, so the build and its receipt name it by an md5 of what they read, as the count does.
+
+What the build meets. The station check holds `log_area` to the temperature baseline's frame within a relative 1e-12, and
+five of the 209 gauges are in the case (08JB002, 08LE020, 08LF033, 08NE039, 08NL050, all within 0.2 %); the owner left the
+baseline as it is, so the check names those five and holds them to the tree's area. The status and share checks restate the rule from the lookup,
+so the area needs a check of its own that does not pass through the build's code: every row in the case equal to the tree's
+area, every other row equal to the live build's. The check that each polygon carries one set of traits (`chk_shared` in `scripts/segment_traits.R`) counts
+`log_area` in the set, so it would fail: it leaves the area out in the case, and the help and the research file, which say
+segments on one polygon share their traits, are reworded. crate's schema describes `log_area` as accumulated over the polygons, so its wording
+(and a column, if the owner wants one) goes in a crate release first, since the build reads the schema at the installed release's
+tag. `trait_code_files` sits in `scripts/segment_traits_lib.R`, so the edit stales the air tree's code list as well: that
+tree is not rebuilt here, and its next upload needs a build. `scripts/segment_lut_area.R` takes the published area from
+this tree, for its flow counts too, so after the upload it finds no gap and cannot count what batch 64 changes: the batch gives it the polygon's area from the province run
+(`upstream_area_m2`, which both builds read and neither upload changes), or keeps the 2026-12-22 report as the record before and makes the script a check
+that the rule holds. Today the two trees agree on
+these segments, both at the polygon's outlet; from this upload until batch 64's, the catchment tree gives the segment's own
+area and the flow tables still use the polygon's, so either the help pages of both say so or this tree is built now and uploaded just before the flow
+tables. After the upload `scripts/segment_point_trees.R` reruns, since it holds the live digest; knowledge's reader records the
+build it read, so it is told of the new one by an issue there. Split from move 47, so it joins a move other than that one.
+Members: #373.
+
+**Touches:** `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `scripts/segment_lut_area.R`, `scripts/segment_lut_area_lib.R`, `tests/testthat/test-segment_lut_area_lib.R`, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_point_trees.txt`, `inst/receipt/catchment_fwa_v1.yaml`, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`, `research/README.md`, `CLAUDE.md`; only if a column is added, `data-raw/traits_example_data.R`, `inst/extdata/traits_example.csv`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-wet_db_load.R`, `DESCRIPTION`
+
+Gate (the owner's): whether a row says which area it carries, by a column or a status (stored data, and a crate schema change
+that the flow tables would follow) or by the help alone; whether a row may hold an area at the segment beside shares and means at the
+polygon's outlet, with the help saying so, or those go to missing; whether the 362 places where the rule makes a new fall
+(it mends 2,642 of 4,053 and leaves 1,411) and the 812 segments whose tree area is a share of a polygon by length are
+accepted and said in the help, or keep the published area; whether the change is a correction inside `v1`, which overwrites
+the published tree in place (the earlier parts are not kept, so undoing it means building them again), or a change of meaning, which by `research/discharge_publish.md`'s
+version rule lands as `v2` beside `v1` and keeps the old numbers readable, one answer for both trees; and whether this tree
+is uploaded when built, the two trees disagreeing until batch 64's upload, or held until then.
 
+### 64. The flow tables on the same segments
+
+- [ ] Carried by move 50, #9002
+
+#374 applies the same rule to the flow tables: the balance's flow at a segment in the case is taken over the main-flow
+tree's area, routed PCIC's `runoff_mm` is over that area too, and `pick` is made again. 20,497 segments publish the balance
+there, 14,874 of them on an area more than 5 % off; with the balance's depth of runoff kept, 600 would publish routed PCIC
+in its place and 3 the other way. It waits on move 49, whose gate settles whether a row says which area it carries and
+whose batch settles how the case is counted once the catchment tree has changed; and on move 25, whose coverage report
+refuses a live build other than the one its branch names and which edits the script this batch reruns.
+
+What the build meets. The rebuilt province run holds no segment tables (move 48), so the monthly and the daily table are made
+first (13 minutes, then about 2.4 hours and 39 GB, by the zone-blending refit's record), with the rule in both. Four build and
+publish scripts make the lookup join themselves and all need the rule: `scripts/segment_output.R`, `scripts/segment_daily_output.R`,
+`scripts/discharge_publish.R`, whose value checks remake the balance through the lookup, and `scripts/segment_group.R`.
+`scripts/segment_lut_area_lib.R` is on the list of files no segment table reads (`scripts/discharge_publish_own.R`), so a table
+script that sources it takes it off, or the list's test fails. The build and its
+receipt name the main-flow tree by its md5, as batch 63's do. The watershed parts are per polygon and do not change: the
+batch shows it by comparing the 24 `watershed_monthly` parts' md5s with the live manifest's, since the build prints only a total.
+
+After the upload, what read the build before it is rerun or kept as that build's record. The plan takes the list from two
+searches (what calls `wet_catalog()`, `wet_catalog_digest()`, `vd_published()` or a segment reader, or reads the table loaded
+in Postgres; and what reads the bundles those write), not from here. This pass's reading of them: the three bundles of the
+segment-discharge article, the article itself and the README's map; the Gosnell site's two departure reports and the comparison
+article's bundle; the coverage report, and its map, since the group table counts the picks; the network join; the group rebuild's three reports; the
+gauge comparison, which must equal the article's gauge table; and `data/checks/temp_baseline_own_line.txt`,
+`data/checks/wb_run_published_20260717.txt` and `data/checks/runoff_products_compare_20260717.txt`, which name the build or a
+bundle's md5 and can stay as records with that said. #374 expects the article's checks to meet the change at the
+gauges; read for this pass, they do not: they read only routed PCIC at the calibration gauges, whose flow does not use the area, and the published balance on
+three Bulkley segments, none in the case. What differs is routed runoff at the 11 accepted calibration gauges in the case (07FD004 the furthest,
+6.3 %), which the bundle works out over the stations file's area. `scripts/station_regulation.R` reads the build too, two of its
+stations in the case publishing the balance (HRB2634, 08LG0013): batch 51 reruns it and the station join in move 44, so this
+batch reruns them only if move 44 has merged first. PR #337's inputs read the published days, and its inputs cache is keyed
+on both segment readers' files, so if it has merged, this batch's help edits alone stale that cache, which move 45 reads, and its three
+reports: they are rerun or kept as its record, as batch 52's gate has it. Split from move 47, so it joins a move other than that
+one. Members: #374.
+
+**Touches:** `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`, `inst/receipt/discharge_fwa_v1.yaml`, `scripts/segment_lut_area.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_lut_area.txt`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `man/figures/readme-pick.png`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_coverage.png`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `research/discharge_publish.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/README.md`, `CLAUDE.md`; only if move 44 has merged first, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv` and `data/checks/station_hydat_join_20261028.txt`; only if PR #337 has merged, its three reports (`temp_flow_inputs`, `temp_flow_recover` and `temp_flow` under the checks folder)
+
+Gate (the owner's): whether the balance keeps the polygon's depth of runoff over the new area, so its flow is today's scaled
+by area and 603 segments change their default source, or takes the segment's own depth, which nothing works out today, so it
+is new work with its own count; and the upload, which under batch 63's answer overwrites the published flows in place (undone only by building the
+old tables again) or lands beside them. Which older
+reports are rerun and which stay as the record of the build they read is the plan's.
+
 ## Singles
 
 - #14: transboundary flow; no shared cost with any batch.
~~~~

## Changed after the park

The umbrella bodies and the patch above are the parked text. The code-check rounds changed `planning/backlog.md` and the filed bodies (#378, #379) together; those are the current copies, and the round files say what moved and why.
