# Findings — Backlog sweep 2026-12-21 (#365)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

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
#363
#364
#365

## What the pass read (2026-12-21, origin/main at a121b47c)

- Step 0: the repo is public; `planning/backlog.md` exists, and this pass appends to it.
- Research check: seven files flagged by words alone (`chinook_sites.md` 3,679 words, `discharge_publish.md` 4,740, `station_sources.md` 4,208, `station_temperature_fill.md` 3,686, `station_water_temperature.md` 3,156, `temperature_bayesian_alignment.md` 3,626, `water_balance_method.md` 14,495), the seven earlier passes settled: no issue.
- Unplaced: #361, #363, #364, and this sweep's own issue. Each read with its comments (none has any).
- #361 premise: `R/wet_station_snap.R` keeps the candidate with the smallest absolute log area ratio (line 128), and `data/checks/temp_baseline_own_line.txt` exists. Its fix stales what reads a snap: scripts calling `wet_station_snap()` include `scripts/wb_stations.R`, `scripts/temp_baseline_traits.R`, `scripts/departure_donors.R` and `scripts/station_regulation_lib.R`'s copy.
- #363 premise: `NAMESPACE` exports `wet_catalog` only; `wet_catalog_verify()` and `wet_catalog_digest()` are in `R/wet_catalog.R` (lines 332 and 361), and `wet_traits_catalog_url` in `R/wet_segment_traits.R` (line 93).
- #364, measured: the published catchment tree's BULK part (md5 1e53dce3d4eefbe3da3c9421079498b7, built 2026-12-04T22:59:28Z) joined to the local fwapg's `fwa_stream_networks_sp` on blue line 360873822 and `fwa_streams_watersheds_lut`. Upstream of route measure 214,407 m the river reads 1,101 to 1,050 km², then 886 to 882 from 217,683 m up. Five edge type 1250 segments read 1,103 inside that: 17076630 (215,473 m), 17077989, 17078112, 17077858 and 17077857 (217,848 to 219,823 m). Each is looked up to watershed polygon 7653647 (local code 400.431358.758376, waterbody 329706585, a river polygon, type R), coded downstream of their own local codes (765747 and 774428); the 886 segments are looked up to 7653613 (773280), the same river's polygon at their own reach. So the outliers read high: the issue's "dip" is the river's own area, and a running maximum downstream would spread the wrong value.
- Open work elsewhere: the fwapg fork has open issues on the 160,877 segments the watershed lookup has no row for, and on side-channel codes and the land between channels (both bear on #361's second cause and #364's lookup), and its `fwa_indexpoint()` follow-ups. knowledge's low-flow issue that reads the catalogue internals is closed, its script in place. Named in words in the file.
- Open moves: PR #337 (#325) still open, so moves 44 and 45 wait on it; move 25 claimed and building; move 46 merged (PR #362). The fwapg fork closed its network check on every watershed group at 2026-12-21T15:18Z, after this pass's read (found by the Plan review), so move 23 opens, still waiting on move 45.
- Lanes on the draft, after the review's folds: move 47 clashes with move 25 on `CLAUDE.md` (UNORDERED), and with moves 44 and 45 (both now ordered after it: 44 on `CLAUDE.md`, 45 on `CLAUDE.md` and `research/catchment_traits_segments.md`). No `UNKNOWN`.

## Patch to `planning/backlog.md`

Made from this pass's draft against the file at a121b47c; `git apply` it at step 5. Umbrella `#9001` is a stand-in for move 47's, replaced at step 7.

```diff
--- a/planning/backlog.md	2026-12-21 08:28:50
+++ b/planning/backlog.md	2026-12-21 08:38:13
@@ -229,6 +229,25 @@
 routing PCIC's flow on the FWA bears on scenarios, not on the line · #113's upstream report was closed as fixed on
 2026-11-19, the fix shipping in duckdb-r 2.0.1 (released 2026-11-25), so no reply is owed; its retest and the research
 note's update remain · #359
+
+**Verified:** 2026-12-21 against 42 open issues · **Produced by:** a read of every open issue the file did not place
+(#361, filed by move 46; #363 and #364, filed from knowledge's segment low-flow run) and their comments · each premise read
+against `origin/main` at a121b47c (#361: `wet_station_snap()` keeps the candidate with the smallest absolute log area ratio,
+and `data/checks/temp_baseline_own_line.txt` records the three temperature gauges it names; #363: `wet_traits_catalog_url`,
+`wet_catalog_verify()` and `wet_catalog_digest()` are internal, and of the three readers' catalogue functions only
+`wet_catalog()` is exported) · #364 measured in the published catchment tree's BULK part (built 2026-12-04T22:59:28Z)
+against the local fwapg: along the upper Bulkley, five double-line main-flow segments between route measures 215,473 and
+219,823 m read 1,103 km², among segments reading 1,050 to 1,055 below and 886 above, because the stream-to-watershed
+lookup gives them a river polygon of the Bulkley coded at a local code downstream of their own; so the outliers read high,
+not low as the issue has it, and a running maximum taken downstream would keep the wrong values · the open moves: PR #337
+(#325) is still open, so moves 44 and 45 still wait on it; move 25 is claimed and building; move 46 merged (PR #362); the
+fwapg fork closed its network check on every watershed group on 2026-12-21, so move 23 opens, still waiting on move 45 · in
+review, the snap reads each candidate's area through the same lookup (`R/wet_station_snap.R`), so batch 60's measurement
+decides part of batch 56's rule, and moves 44 and 45 wait on move 47 · the
+research check (the seven files the last pass settled, flagged by words alone: no issue) · open issues and pull requests
+across the organisation on the snap, the watershed lookup and the catalogue: the fwapg fork has open issues on stream
+segments the lookup has no row for and on side-channel codes, which bear on #361's second cause and on #364's lookup;
+knowledge's low-flow work that reads the catalogue internals is closed, its script in place · #365
 
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
@@ -270,7 +289,7 @@
 | - [x] 20 | #236 | 22: the temperature reader and the fill (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/278 | G | 19 | opus |
 | - [x] 21 | #237 | 23: daily air temperature at every segment (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/259 | H | — | fable then opus |
 | - [x] 22 | #238 | 24: what we can bring, written down, and the baseline read against Bayesian practice (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/254 | I | — | opus |
-| - [ ] 23 | #239 | 25: kriging on the stream network (1 issue) | **waiting** on the network check on every watershed group that holds a temperature station (the fwapg fork's issue 19) | G | 20, 31, 37, 38, 45 | fable then opus |
+| - [ ] 23 | #239 | 25: kriging on the stream network (1 issue) | open | G | 20, 31, 37, 38, 45 | fable then opus |
 | - [x] 24 | #240 | 26: PCIC's water temperature at the stations (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/350 | J | 34 | opus |
 | - [ ] 25 | #241 | 27: the registered scenario checks, and the research file re-read (3 issues) | open | J | 24, 34, 40 | sonnet |
 | - [x] 26 | #242 | 30: a HYDAT gauge continued at its site, the live chaining test (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/320 | B | 17 | opus |
@@ -291,9 +310,10 @@
 | - [x] 41 | #307 | 47: the rest of the archived planning text (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/357 | P | 33, 34, 36, 37, 38, 39, 40 | sonnet |
 | - [x] 42 | #308 | 48, 57: the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed, the discharge file's header (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/358 | Q | 33, 34, 37, 38, 39, 40, 41 | sonnet |
 | - [x] 43 | #313 | 49: the station water temperature file re-read (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/318 | R | — | sonnet |
-| - [ ] 44 | #341 | 51, 52, 53, 56: station sources on the blended build, the UTC-7 day stamps and all-zero provisional records, the joined gauges in the departure scripts, the lake flag on a refused snap (7 issues) | **waiting** on PR #337 | B | 34, 37, 38, 40, 41, 42 | opus |
-| - [ ] 45 | #342 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 34, 37, 38, 40, 41, 42, 44, 46 | fable then opus |
+| - [ ] 44 | #341 | 51, 52, 53, 56: station sources on the blended build, the UTC-7 day stamps and all-zero provisional records, the joined gauges in the departure scripts, the snap's lake flag and its gauges off their own line (8 issues) | **waiting** on PR #337 | B | 34, 37, 38, 40, 41, 42, 47 | opus |
+| - [ ] 45 | #342 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 34, 37, 38, 40, 41, 42, 44, 46, 47 | fable then opus |
 | - [x] 46 | #353 | 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/362 | G | 38 | fable then opus |
+| - [ ] 47 | #9001 | 59, 60: the catchment tree's manifest and catalogue checks exported, segment area on double-line rivers (2 issues) | open | N | — | opus |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
 (labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.
@@ -357,9 +377,11 @@
 | 53 | #341 | the joined gauges in the departure scripts: #316 | 1 | the owner's: provincial days admitted by a dated amendment to the site script's registered rule ("HYDAT approved days only") and to the donor rule, each day counted once | — | reads the join batch 51 checks, and rebuilds the donor test's cache once, after batches 52 and 56 |
 | 54 | #342 | the seasonal form at glacier and snowmelt streams: #331 | 1 | the rule registered before any score: the group, the margin, the holdout; predicted parameters or the logger pool | — | reuses the discharge work's forms and the baseline's frame and holdout, in new scripts only, so the recovery's hashed code is untouched |
 | 55 | #342 | floodplain share and groundwater as baseline traits: #332, #333 | 2 | the groundwater measure, picked once each candidate is read; the floodplain layer and its coverage; each rule registered before any score; a trait that passes enters the published catchment tree only through its own issue | — | both add an upstream-share trait by the catchment traits' recipe, in one side table keyed to the baseline's frame, scored on batch 54's holdout by the same new scripts |
-| 56 | #341 | the lake flag on a refused snap: #345 | 1 | the owner's: `lake` set to `NA` where `accepted` is `FALSE`, or the help saying it describes the snapped candidate, since a caller outside wet reads it | — | an edit under `R/` that moves no wet output, landing before batch 53's donor rerun so its cache is built once |
+| 56 | #341 | the snap: the lake flag on a refused snap, and gauges off their watershed's own line: #345, #361 | 2 | the owner's: `lake` set to `NA` on a refused snap, or the help saying what it describes (a caller outside wet reads it; either is undone by a later edit); the rule for a candidate off its watershed's own line, which moves up to 8 of the 453 accepted stations; and whether the stations file and fit are rebuilt now (a refit, rerunning every report the fit feeds) or the change rides the next HYDAT release's refit, the baseline's three gauges staying where move 46's gate left them | — | both change what `wet_station_snap()` picks or returns, in one file and its test, landing before batch 53's donor rerun so its cache is built once; the snap's area rule follows batch 60's measurement |
 | 57 | #308 | the discharge file's header: #344 | 1 | — | likely | a one-line edit to the discharge research file's header, adding the issue that loaded the catchment tree into Postgres, in the move that writes up the catchment tree's reader |
 | 58 | #353 | the baseline frame's gauges off their own line, and the Nadina River logger's stream: #351, #348 | 2 | the owner's: the three gauges kept on the river's polygon, reassigned or dropped, with a margin for "a score moves"; a frame change landing before or after the catchment tree's next upload; the logger's stream from the holder's published sheet, a question to the holder only on the owner's word for its wording, and #348 closed or kept if neither settles it; a dated amendment to the logger pool's rule for both | — | both correct what move 38's logger pool rule holds fixed (the gauge frame and the series' files), so one amendment and one rerun serve them, before move 45 scores on the frame and the logger pool |
+| 59 | #9001 | the catchment tree's manifest and the catalogue checks, exported: #363 | 1 | the owner's, since another repository reads them: the manifest URL and both helpers exported as they are (a promise only a deprecation undoes), a way for `wet_catalog()` to name the tree, or all three left internal and said so (undone by exporting later); and, since both files are in the published trees' build checks, landing before each tree's next BUILD or rerunning it | — | three internals an outside reader reaches through `wet:::`, all in the catalogue and catchment reader files |
+| 60 | #9001 | segment area on double-line rivers: #364 | 1 | the owner's, once the count is in: the area such a segment takes (from its own codes, from the main-flow tree, or the lookup as it stands, documented); a rebuild of the catchment tree (and of the air tree if the shared lib changes) and of the discharge segment table, each overwriting a published tree in place, in this move or its own issue; a lookup defect reported to the fwapg fork | — | one province-wide read of the lookup's river polygons against each segment's own codes serves every reader of the lookup (both trees, the segment table and the snap), before batch 56 sets the snap's rule and before move 45 scores on the frame |
 
 ### 1. Province inputs and run comparison
 
@@ -713,7 +735,8 @@
 
 #223 runs kriging on the stream network on #213's holdout under #213's registered rule, which says what the network adds
 beyond catchment traits. It builds the two things nothing builds yet: stations placed on the network, and an SSN object per
-basin. Waits on the network check on every watershed group that holds a temperature station, on move 20, which changes
+basin. Waited on the network check on every watershed group that holds a temperature station (the fwapg fork closed it on
+2026-12-21); waits on move 20, which changes
 the fits it reads, and on moves 37 and 38, which rerun the baseline's recovery and scores on the screened fill (#276), the path this
 kriging is scored through, and score it on the logger pool (#253); move 31 split them out when it merged. It also waits on move 45, which settles
 the seasonal form and the traits the kriging predicts and is built from, and edits its research file (the owner, 2026-12-16).
@@ -1288,20 +1311,48 @@
 watershed group the frame holds; each trait's rule registered before any score; a trait that passes enters
 `wet_segment_traits()` and the published catchment tree only through its own issue (stored data, the owner's).
 
-### 56. The lake flag on a refused snap
+### 56. The snap: the lake flag on a refused snap, and gauges off their watershed's own line
 
 - [ ] Carried by move 44, #341
 
 #345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the
 refused candidate's upstream area, not the gauge's, so it can be `TRUE` or `FALSE` for a stream the gauge is not on
 (08KD001 `TRUE`, 08EC014 `FALSE` in knowledge's low-flow run, which now sets it to `NA` where a snap is refused). wet's
-analyses read `lake` only on accepted snaps, so no wet output moves. The edit is under `R/`, so it lands before batch 53
-reruns the donor test, whose cache is keyed on every file there, as batch 52's do.
+analyses read `lake` only on accepted snaps, so no wet output moves.
 
-**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`
+#361: the snap keeps the candidate whose upstream area is closest to the gauge's, and a side channel or a short connector
+that the watershed lookup gives the river's polygon carries the river's area, so it can win by a fraction of a per cent. At
+three temperature gauges (08KH006, 08MH141, 08NM050) the published `pick` there is routed PCIC on the side channel or
+connector, 0.007 to 0.99 m³/s, where the river's own segment, 14 to 62 m away, reads 8.9 to 221; the balance's flow is the
+river's at all three, since it reaches a segment through the lookup polygon. In the water balance's stations file, 5 of the
+336 accepted calibration stations and 3 of the 117 accepted test stations are off their watershed's own line. Two causes: at
+08MH141 and 08NM050 the river is a candidate and loses inside the area tolerance; at 08KH006 the river's nearest segment has
+no lookup polygon, so `fwa_indexpoint()`, which offers one candidate a stream, never offers the river (the fwapg fork has an
+open issue on the segments the lookup has no row for). The snap takes each candidate's area through the same lookup batch 60
+measures, so the batch reads that measurement before it sets its rule, and move 44 waits on move 47. The batch decides how
+the snap treats a candidate off its own line (prefer one on it within the area tolerance, or look further along the named
+stream), leaves a gauge on a side channel by name where it is (08GE001), and measures which stations move, with
+`scripts/station_snap_sweep.R` taught to compare two versions of the snap, or a new script if that cannot be done (the plan
+says which), over every station a caller snaps: the water balance's stations (`scripts/wb_stations.R`, and the gauge
+comparison in `scripts/wb_output.R`), the departure scripts and their snow libs, the temperature baseline's frame and the
+logger pool, the article bundles and maps under `data-raw/` and `scripts/vignette_map_lib.R`, and the air station check. The
+station regulation table keeps its own copy of the picker under its registered rule, so it is not rebuilt; the copy stops
+matching, which the lib's comment and `research/station_sources.md` say. `own_line_pick()` in
+`scripts/temp_baseline_own_line.R` is a measuring rule that nothing uses to place a station. Both edits are under `R/`, so
+they land before batch 53 reruns the donor test, whose cache is keyed on every file there, as batch 52's do. The stations
+file and the fit are rebuilt only on the owner's word; the next HYDAT release's refit, which #76 and #334 ride, is where a
+rebuilt stations file would otherwise go. Move 46's gate left the three temperature gauges where they are in the baseline's
+frame (the owner, 2026-12-20: their scores moved by hundredths of a °C-day). #361 was filed by move 46, so it joins a move
+other than that one. Members: #345, #361.
 
+**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `research/station_snap.md`, `scripts/station_regulation_lib.R` (its comment's line reference), `research/station_sources.md`, and the comparison's report under the checks folder; only where the gate reaches them, `scripts/wb_stations.R`, `data/checks/stations_wb_20260717.txt`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`
+
 Gate (the owner's): `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped
-candidate and means something only where `accepted`; a caller outside wet reads it.
+candidate and means something only where `accepted`; a caller outside wet reads it, and either is undone by a later edit.
+For #361, the rule for a candidate off its watershed's own line, shown with the stations it moves (up to 8 of the 453
+accepted), and whether the stations file and the fit are rebuilt in this move (a refit, which reruns every report the fit
+feeds) or the change rides the next HYDAT release's refit; the baseline's three gauges stay where move 46's gate left them
+unless the owner reopens that answer.
 
 ### 57. The discharge file's header
 
@@ -1350,6 +1401,59 @@
 to the holder only on the owner's word for its wording, and if neither settles it #348 closed with that reason or kept
 open; a dated amendment to the logger pool's rule moving its series md5, and its gauge frame key if the frame changes.
 
+### 59. The catchment tree's manifest and the catalogue checks, exported
+
+- [ ] Carried by move 47, #9001
+
+#363: a reader that checks the catchment tree's manifest before it reads (knowledge's segment low-flow script) reaches three
+internals through `wet:::`: `wet_traits_catalog_url`, the manifest's URL; `wet_catalog_verify()`, each part's size and ETag
+against the manifest's md5; and `wet_catalog_digest()`, the md5 of the sorted key and md5 lines, which that script records.
+`wet_catalog()` is exported, and its default URL is the discharge tree's, so the catchment tree is the one manifest a caller
+cannot name without an internal. The batch exports the three as they behave now (or gives `wet_catalog()` a way to name the
+tree in place of the URL), each with an example that runs and a place in the reference index, or says in the help that they
+stay internal. Both files are in the published trees' build checks: `R/wet_catalog.R` in the catchment and air trees' code
+lists, `R/wet_segment_traits.R` in the catchment tree's, and the discharge build compares every file under `R/` with its
+build commit, so the edit lands before each tree's next BUILD or reruns it, which the gate says. The departure donor cache is
+keyed on every file under `R/`, so if this move lands after move 44's donor rerun, that cache is built again. Filed from
+knowledge's run, which no move carries. Members: #363.
+
+**Touches:** `R/wet_catalog.R`, `R/wet_segment_traits.R`, `NAMESPACE`, `man/wet_catalog.Rd`, `tests/testthat/test-wet_catalog.R`, `_pkgdown.yml`, and a new `man/wet_catalog_verify.Rd` (the plan names the help pages)
+
+Gate (the owner's, since another repository reads them): the URL and both helpers exported as they are, which is a promise
+to that reader that only a deprecation undoes; a way for `wet_catalog()` to name the tree in place of the URL; or all three
+left internal and said so, which exporting later undoes. Whether the edit waits for each tree's next BUILD or reruns them.
+
+### 60. Segment area on double-line rivers
+
+- [ ] Carried by move 47, #9001
+
+#364: along the upper Bulkley above the Morice, the catchment tree's upstream area (`log_area`) does not grow steadily
+downstream. Measured for this pass in the published BULK part (built 2026-12-04T22:59:28Z) against the local fwapg: five
+double-line main-flow segments (edge type 1250; 17076630, 17077989, 17078112, 17077858, 17077857) between route measures
+215,473 and 219,823 m read 1,103 km², among segments reading 1,050 to 1,055 below and 886 above, because the
+stream-to-watershed lookup gives them a river polygon of the Bulkley coded at a local code downstream of their own, whose
+upstream area is the river's at that code. The issue's four 886 km² segments are among 17077784, 17077792, 17077852,
+17077840 and 17077861, the river's own area there. So the outliers read high, not low as the issue has it, and a running
+maximum taken downstream would keep the wrong values. The own-line test compares the blue line and the watershed code only,
+so these segments pass as `own`. Every reader of the lookup meets the same polygon: the catchment traits, the discharge
+segment table (the balance reaches a segment through it, routed `runoff_mm` is divided by its area, and `pick` compares the
+two) and the snap, which takes each candidate's area through it. The batch counts the case province-wide first (double-line
+main-flow segments whose lookup polygon is coded off their own local code, the area gap, and how many are a frame gauge's or
+an accepted snap's segment), then the owner decides how such a segment takes its area: from its own codes, from the fwapg
+fork's main-flow tree, which builds each tree segment's area from the watershed polygons, or the lookup as it stands,
+documented; a change to the lookup itself is the fwapg fork's to make. The catchment build checks the published traits at
+the baseline frame's stations, so a rule that changes a frame gauge's segment changes the frame too, which move 45 scores
+on: move 45 waits on this move. An edit to `scripts/segment_traits_lib.R` stales both the catchment and the air trees' code
+lists. `CLAUDE.md`'s rule on side channels' lookup area gains the main-flow case. Filed from knowledge's run, which no move
+carries; the issue's body is corrected with the measurement, since knowledge's reader acts on its reading. Members: #364.
+
+**Touches:** `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `CLAUDE.md`, and a new `scripts/segment_lut_area.R` with its report under the checks folder (named at the plan gate); only where the gate's choices reach them, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `data/checks/segment_traits_768876badf.txt`, `scripts/segment_output.R`, `data/checks/segment_output_20260717.txt`, and the air tree's build report
+
+Gate (the owner's, once the count is in): the area such a segment takes, shown with how many segments change and by how
+much; a rebuild of the catchment tree (and of the air tree, if `scripts/segment_traits_lib.R` changes) and of the discharge
+segment table, each overwriting a published tree in place (the earlier parts are not kept), in this move or as its own
+issue; a lookup defect reported to the fwapg fork.
+
 ## Singles
 
 - #14: transboundary flow; no shared cost with any batch.
```

## Umbrella body, move 47

Title: `Backlog move 47: The catchment tree's manifest and catalogue checks exported, and segment area on double-line rivers`

```markdown
**If we do it:** a reader outside wet can name the catchment tree's manifest and check its parts through exported functions, so a change inside wet cannot break it unannounced; and the double-line river segments that take a river polygon's area from downstream of them are counted province-wide, with the owner deciding how they take their area in both trees that read the watershed lookup. **If we never do:** knowledge's low-flow script keeps reaching three internals through `wet:::`, and some double-line river segments keep an upstream area, and where the balance is the source a flow, taken from downstream of them, with nothing saying so.

Order: `planning/backlog.md`, move 47. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 59, 60. It waits on no move. Moves 44 and 45 wait on it: batch 60's count decides part of the snap's rule (move 44) and whether the baseline's frame changes (move 45). It shares `CLAUDE.md` with move 25, and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 47, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 59: the catchment tree's manifest and the catalogue checks, exported

**Why here:** #363: a reader that checks the catchment tree's manifest before it reads (knowledge's segment low-flow script) reaches three internals through `wet:::`: `wet_traits_catalog_url`, the manifest's URL; `wet_catalog_verify()`, each part's size and ETag against the manifest's md5; and `wet_catalog_digest()`, the md5 of the sorted key and md5 lines. `wet_catalog()` is exported, and its default URL is the discharge tree's, so the catchment tree is the one manifest a caller cannot name without an internal. The batch exports the three as they behave now (or gives `wet_catalog()` a way to name the tree), each with an example that runs and a place in the reference index, or says in the help that they stay internal. Both files are in the published trees' build checks (`R/wet_catalog.R` in the catchment and air trees' code lists, `R/wet_segment_traits.R` in the catchment tree's, and the discharge build compares every file under `R/` with its build commit), so the edit lands before each tree's next BUILD or reruns it. The departure donor cache is keyed on every file under `R/`, so if this move lands after move 44's donor rerun, that cache is built again.

**Touches:** `R/wet_catalog.R`, `R/wet_segment_traits.R`, `NAMESPACE`, `man/wet_catalog.Rd`, `tests/testthat/test-wet_catalog.R`, `_pkgdown.yml`, and new help pages (named at the plan gate)

**Decided at the gate (the owner's, since another repository reads them):** the URL and both helpers exported as they are, a promise to that reader that only a deprecation undoes; a way for `wet_catalog()` to name the tree in place of the URL; or all three left internal and said so, which exporting later undoes. Whether the edit waits for each tree's next BUILD or reruns them.

| issue | title |
|---|---|
| #363 | Export the catchment-tree manifest URL and the catalogue verify and digest helpers |

## Batch 60: segment area on double-line rivers

**Why here:** #364: along the upper Bulkley above the Morice, the catchment tree's upstream area does not grow steadily downstream. Measured by the sweep in the published BULK part: five double-line main-flow segments (17076630, 17077989, 17078112, 17077858, 17077857) read 1,103 km², among segments reading 1,050 to 1,055 below and 886 above, because the stream-to-watershed lookup gives them a river polygon of the Bulkley coded downstream of their own local code. The issue's four 886 km² segments are the river's own area there, so the outliers read high, not low, and a running maximum taken downstream would keep the wrong values. Every reader of the lookup meets the same polygon: the catchment traits, the discharge segment table (the balance, routed `runoff_mm`'s area, and `pick`) and the snap. The batch counts the case province-wide first (the segments, the area gap, and how many are a frame gauge's or an accepted snap's segment), then the owner decides how such a segment takes its area: from its own codes, from the fwapg fork's main-flow tree, or the lookup as it stands, documented; a change to the lookup itself is the fwapg fork's to make. A rule that changes a frame gauge's segment changes the baseline's frame, which move 45 scores on, and the snap's area rule (move 44's batch 56) reads this count: both moves wait on this one. An edit to `scripts/segment_traits_lib.R` stales both the catchment and the air trees' code lists.

**Touches:** `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `CLAUDE.md`, and a new measuring script with its report (named at the plan gate); only where the gate's choices reach them, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `data/checks/segment_traits_768876badf.txt`, `scripts/segment_output.R`, `data/checks/segment_output_20260717.txt`, and the air tree's build report

**Decided at the gate (the owner's, once the count is in):** the area such a segment takes, shown with how many segments change and by how much; a rebuild of the catchment tree (and of the air tree, if `scripts/segment_traits_lib.R` changes) and of the discharge segment table, each overwriting a published tree in place, in this move or as its own issue; a lookup defect reported to the fwapg fork.

| issue | title |
|---|---|
| #364 | Segment areas dip on four double-line river segments of the upper Bulkley |
```

## Edit to #341

Move 44's umbrella gains #361 in batch 56. Read the body to a file, then:

1. In the **If we do it** sentence, after "or documented as the snapped candidate's", insert "; and a gauge named for a river is snapped to the river's own segment, not a side channel or connector the watershed lookup gives the river's area". In the **If we never do** sentence, after "with nothing saying so" (its last clause), insert ", and a few gauges keep reading a side channel's or a connector's routed flow". Anchor that second insertion on "computed for another stream with nothing saying so", since "with nothing saying so" appears twice. In the **Order** line, add move 47 to the moves it waits on, with "(batch 60's count of segments that take a river polygon's area from downstream, which the snap's area rule reads)".
2. Replace the section from `## Batch 56: the lake flag on a refused snap` up to the next `## Batch` heading with:

```markdown
## Batch 56: the snap: the lake flag on a refused snap, and gauges off their watershed's own line

**Why here:** #345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the refused candidate's upstream area without reading `accepted`, so it can be `TRUE` or `FALSE` for a stream the gauge is not on. wet's analyses read `lake` only on accepted snaps, so no wet output moves; a caller outside wet reads it. #361: the snap keeps the candidate whose upstream area is closest to the gauge's, and a side channel or short connector that the watershed lookup gives the river's polygon carries the river's area, so it can win by a fraction of a per cent; at 08KH006, 08MH141 and 08NM050 the published flow there is routed PCIC on that channel (0.007 to 0.99 m³/s) where the river's own segment, 14 to 62 m away, reads 8.9 to 221. 5 of the 336 accepted calibration stations and 3 of the 117 test stations are off their watershed's own line. The batch decides how the snap treats such a candidate, leaves a gauge on a side channel by name where it is, and measures which stations move and what each move stales (with `scripts/station_snap_sweep.R` taught to compare two versions of the snap, or a new script: over the water balance's stations, the departure scripts, the temperature baseline's frame and logger pool, the article bundles and maps, and the air station check; the station regulation table keeps its own copy of the picker under its registered rule). The snap takes each candidate's area through the lookup move 47's batch 60 counts, so this move waits on move 47. #361 was filed by move 46, so it joins a move other than that one. Both edits are under `R/`, so they land before batch 53 reruns the donor test, whose cache is keyed on every file there, as batch 52's edits do.

**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `research/station_snap.md`, `scripts/station_regulation_lib.R` (its comment's line reference), `research/station_sources.md`, and the comparison's report; only where the gate reaches them, `scripts/wb_stations.R`, `data/checks/stations_wb_20260717.txt`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`

**Decided at the gate (the owner's):** `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped candidate and means something only where `accepted`. For #361, the rule for a candidate off its watershed's own line, shown with the stations it moves (up to 8 of the 453 accepted), and whether the stations file and the fit are rebuilt in this move (a refit, which reruns every report the fit feeds) or the change rides the next HYDAT release's refit; the baseline's three gauges stay where move 46's gate left them (the owner, 2026-12-20) unless the owner reopens that answer.

| issue | title |
|---|---|
| #345 | wet_station_snap() sets lake on a snap it refused |
| #361 | Station snap can put a river's gauge on a side channel or connector |
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `psql -h 127.0.0.1` asked for a password (no PGPASSWORD in the agent shell) | Read fwapg through R with the `WET_PG*` variables |
