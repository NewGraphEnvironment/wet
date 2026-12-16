# Findings — Backlog sweep 2026-12-15 (#329)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the pass read (2026-12-15)

- 58 open issues at step 1 and at step 4's first re-list; the unplaced check named #329 (this sweep) and #316, #317,
  #319, #321, #325, #330, #331, #332, #333, #334, #335. None has a comment. #336 was filed at 19:59Z, after that re-list
  and before the go, and the Plan review found it; it is read and placed here, and the set re-frozen at 59.
- #336 (found by move 37's Skeena rerun): a refit after the screen drops a reading lands `rho` on its 0.999 cap
  (`R/wet_temp_fill.R:564`, `:581`), so the smoother carries a departure across the year before 08EE012's record; three
  options, none chosen. `R/wet_temp_fill.R` is in the baseline's code list (`scripts/temp_baseline_lib.R:323`).
- Filed by moves: #316 says it was split from move 26 (batch 30); #334 and #335 were filed by move 34. #317 and #319 came
  from move 43's re-read; #321 from the join #227 shipped in move 26 (its body names no move). #330 was filed by an outside
  contributor, not the owner. #331, #332 and #333 were filed on 2026-12-15 after #325's run.
- Premises at d7e3573f: `R/wet_temp_daily.R` line 20 gives UTC-7 as "the Peace and parts of the Kootenays"
  (#317); `R/wet_station_daily.R` line 440 says "Timestamps are 08:00 UTC, local midnight" (#319); `R/wet_bcenv_daily.R`
  line 26 gives the provincial files' UTC-7 as "the Peace and Liard drainages" (read, not an ask of either issue);
  `scripts/departure_site.R` line 280 and `scripts/departure_donors.R` line 120 read `sources = "hydat"` (#316);
  `scripts/departure_donors.R` line 70 keys its cache on every `R/*.R` file; 08JC017 is in Naver Creek's site reports
  (`data/checks/departure_site_naver_bulk_20260717.txt` line 52 and the COTR report), and both gauges are in the donor report and
  the per-year PCIC report (`data/checks/departure_pcic_20260717.txt` lines 284 and 420); the join table
  (`inst/extdata/station_sources/hydat_join_20261028.csv`) records `regulation_md5` 1f6a8b1d…, so a regulation rerun that
  changes the table refuses the join until it reruns (#335, #321); `scripts/wb_province.R` line 65 hashes
  `R/wet_zone_soft.R` and `scripts/wb_score_md5.R` line 16 hashes `R/wet_wb_fit.R` (#334); `scripts/temp_baseline_lib.R`'s
  `tb_code_files` (line 322) names the lib, so a change to `tb_predict()` stales the recovery report (#331).
- None of `R/wet_station_daily.R`, `R/wet_temp_daily.R`, `scripts/station_regulation.R`, `scripts/station_hydat_join.R` or
  `scripts/departure_donors.R` is on `scripts/discharge_publish_own.R`'s exclusions, so an edit to any of them is one
  more file the next publish BUILD's code guard lists, as every non-table edit since the blended BUILD already is.
- The three published trees, read anonymously on 2026-12-15: `discharge/fwa/v1/manifest.json` (Last-Modified 14:56Z,
  `wet_commit` a1f0a66c, the blended build), `air_temperature/fwa/v1/manifest.json` (14:23Z, cb9767d6, the pinned
  point) and `catchment/fwa/v1/manifest.json` (14:21Z, 930a3e36). `main` records them live in 02341dad and b3561e0a
  (2026-12-15). So: move 42's outside wait is met; PR #290 (move 33) is no longer held for the uploads (open, mergeable);
  #263's "Owed: the upload ... then this issue is done", #44's "done once that build is uploaded" and #283's upload are
  met; #249's three "Done when" items: every segment has a row (move 32), the traits match at the frame's stations (move
  32's report), and "the published parts load by segment id for any watershed group", which the last pass's single tied
  to timing the reader over HTTPS into the research file, not yet done.
- ECCC's HYDAT page lists `Hydat_sqlite3_20261019.zip`; the shipped release is 2026-07-17. No open issue plans a refit
  on it. #76's single says it rides "the next HYDAT release's refit".
- #325: planned and built on branch `325-air2stream-with-discharge-at-the-gauges` outside any move; PR #337 opened at
  20:02Z, open and mergeable, "Closes #325", new scripts only (`scripts/temp_flow*.R`), so no file the baseline's recovery
  hashes changes. Its body carries the outcome (no discharge form beats the seasonal form by 10 °C-days). #331 starts
  after it merges.
- `scripts/departure_site.R` registers "HYDAT approved days only" in its header (#120's rule, efc23f1, amended dc33a61),
  and every site report prints that line (line 490); `scripts/departure_donors_rule.R` line 17 reads HYDAT days for
  donors; `data-raw/chinook_sites_data.R` refuses a site series made by another version of the site script, and
  `scripts/departure_site_snow.R` reads the site script's series (so Naver's two snow reports move with its site reports).
  `scripts/departure_pcic.R` scores 1951–2012, before any provincial day. `scripts/departure_donors.R` also reads the
  regulation table, and its cache key covers the station sources folder.
- Status lines the uploads leave stale: `research/air_temperature_segments.md:5` and
  `research/catchment_traits_segments.md:5` ("not yet published"), which batch 48 edits; `research/discharge_publish.md`'s
  "not yet live" lines, which move 34's branch already rewrites.
- Open moves' claims: #280 (PR #290), #291 (move 34, built to its review on its branch), #294 (move 37, parked and under
  way). Merged since the last pass's go: PR #320 (move 26), PR #318 (move 43), PR #323 (the last pass), PR #324 (#322)
  and PR #327 (the temperature article).
- Outside waits re-read: the fwapg fork's issue 19 (move 23) open; fwapg#36 (#111) open; cd#161 (#246) open;
  knowledge's per-stream salmon records issue (#137) open.
- Research check: seven files flagged (`chinook_sites.md`, `discharge_publish.md`, `station_sources.md`,
  `station_temperature_fill.md`, `temperature_bayesian_alignment.md`, `water_balance_method.md` by words;
  `runoff_prior_art.md` by age, #265 in batch 46), each settled by an earlier pass; `station_water_temperature.md` is no
  longer flagged.
- Other repos: the organisation's stream temperature issue (in a private planning repository) reads the same roadmap as
  #214 and names no work on a groundwater or floodplain trait; the floodplain collection's repository has open work on a
  roster-wide layer audit, and fwapg on which channel side-channel land drains to, neither an upstream share; the water
  temperature archive's repository has four open issues, none on its timestamps; no open work on `{mgcv}` anywhere but a
  dependency note.
- The lanes check over the draft: no `UNKNOWN`; 16 new clashes, all with the two new moves (listed in the report).

## Frozen set

#4
#14
#44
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
#219
#223
#232
#239
#240
#241
#244
#245
#246
#249
#252
#253
#258
#263
#265
#274
#276
#280
#283
#284
#285
#291
#294
#295
#297
#299
#301
#302
#307
#308
#312
#316
#317
#319
#321
#325
#329
#330
#331
#332
#333
#334
#335
#336

## Draft text

The pass as a patch against `planning/backlog.md` at d7e3573f (`git apply` it; where `main` has moved the file, apply
with `--3way` or by hand, then rerun the coverage, tick and lanes checks). Applied to d7e3573f's file it gives the draft
the lanes check read, byte for byte.

```diff
diff --git a/planning/backlog.md b/planning/backlog.md
index 7ee89276..90307112 100644
--- a/planning/backlog.md
+++ b/planning/backlog.md
@@ -158,4 +158,24 @@ could delete prefixes held only in the bucket, provisional flows changed after a
 temperature read · #315
 
+**Verified:** 2026-12-15 against 59 open issues · **Produced by:** a read of every open issue the file did not place
+(#316, #317, #319, #321, #325, #330, #331, #332, #333, #334, #335, and #336, filed during the pass) and their comments · each premise read against the tree
+at d7e3573f (#317: `R/wet_temp_daily.R` still gives UTC-7 as "the Peace and parts of the Kootenays"; #319: the comment
+above `wet_provisional_daily()` in `R/wet_station_daily.R` still says every stamp is 08:00 UTC, local midnight; #316:
+`scripts/departure_site.R` and `scripts/departure_donors.R` still read `sources = "hydat"`, and 08JC017 or 08NJ168 is named in
+Naver Creek's site reports, the donor report and the per-year PCIC report; #335: the regulation report still names the
+catalog digest of the build before the blended one; #334: both headers and the `zp<k>` line unchanged) · the three
+published trees: the blended discharge build (a1f0a66c), the air tree rebuilt with the pinned point (cb9767d6) and the
+catchment tree (930a3e36) were uploaded on 2026-12-15, and their tracked reports record each live, so move 42 no longer
+waits, move 33's pull request (PR #290) is no longer held for them, #263, #44 and #283 have no ask left, and #249 has one, the
+reader timed over HTTPS · ECCC now serves HYDAT 2026-10-19, and no move refits on it, the trigger the owner set for #76
+on 2026-10-27 · #325 was planned and built on its own branch outside any move, its pull request opened during the pass (PR
+#337) · #316 reads provincial days, which `scripts/departure_site.R`'s registered rule ("HYDAT approved days only") and the
+donor rule both exclude · the open moves' claims: moves 33, 34 and 37 are claimed and under
+way · the research check (seven files flagged, each settled by an earlier pass; `station_water_temperature.md` is no longer
+flagged after move 43) · open issues and pull requests across the organisation on the new subjects: the organisation's
+stream temperature issue reads the same roadmap as #214; the floodplain collection's repository has open work on a
+layer audit and side channels, none on an upstream share; the water temperature archive's repository has no open work on
+its stamps · #329
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
@@ -198,5 +218,5 @@ counts them): run `/backlog-sweep` again, the backlog is not finished.
 | - [x] 21 | #237 | 23: daily air temperature at every segment (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/259 | H | — | fable then opus |
 | - [x] 22 | #238 | 24: what we can bring, written down, and the baseline read against Bayesian practice (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/254 | I | — | opus |
-| - [ ] 23 | #239 | 25: kriging on the stream network (1 issue) | **waiting** on the network check on every watershed group that holds a temperature station (the fwapg fork's issue 19) | G | 20, 31, 37, 38 | fable then opus |
+| - [ ] 23 | #239 | 25: kriging on the stream network (1 issue) | **waiting** on the network check on every watershed group that holds a temperature station (the fwapg fork's issue 19) | G | 20, 31, 37, 38, 45 | fable then opus |
 | - [ ] 24 | #240 | 26: PCIC's water temperature at the stations (1 issue) | open | J | 34 | opus |
 | - [ ] 25 | #241 | 27: the registered scenario checks, and the research file re-read (2 issues) | open | J | 24, 34, 40 | sonnet |
@@ -217,6 +237,8 @@ counts them): run `/backlog-sweep` again, the backlog is not finished.
 | - [ ] 40 | #299 | 46: GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: move 29's second pull request (1 issue) | open | L | 29, 34, 36, 37, 38, 39 | opus |
 | - [ ] 41 | #307 | 47: the rest of the archived planning text (1 issue) | open | P | 33, 34, 36, 37, 38, 39, 40 | sonnet |
-| - [ ] 42 | #308 | 48: the shared point said in the catchment lib, the two trees' points compared (1 issue) | **waiting** on the uploads of the catchment tree and of the air tree rebuilt by move 39, the owner's | Q | 33, 34, 37, 38, 39, 40, 41 | sonnet |
+| - [ ] 42 | #308 | 48: the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed (2 issues) | open | Q | 33, 34, 37, 38, 39, 40, 41 | sonnet |
 | - [x] 43 | #313 | 49: the station water temperature file re-read (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/318 | R | — | sonnet |
+| - [ ] 44 | #9044 | 51, 52, 53: station sources on the blended build, the UTC-7 day stamps, the joined gauges in the departure scripts (5 issues) | open | B | 33, 34, 37, 38, 40, 41, 42 | opus |
+| - [ ] 45 | #9045 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 33, 34, 37, 38, 40, 41, 42, 44 | fable then opus |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
@@ -274,7 +296,12 @@ Tracks are separate efforts, not moves: the cross-repo provenance track, whose w
 | 46 | #299 | GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: #297 | 1 | the plan in the member's body and in move 29's archive; any edit to the registered amendment after the first GEOGLOWS discharge value is read is a dated Amendment 2 | — | one runoff products rebuild on the blended fit serves all three of batch 33's members, after move 34 rebuilds the monthly bundle |
 | 47 | #307 | the rest of the archived planning text: #301 | 1 | the owner's: whether to reword at all, or the rule for new archive READMEs is enough; if reworded, which classes and whether archives written after it are in scope | — | one wording pass over the archive, after move 36's READMEs |
-| 48 | #308 | the shared point said in the catchment lib, the two trees' points compared: #302 | 1 | whether the comment goes in `scripts/segment_traits_lib.R`, which stales both trees' code lists, or stays in `CLAUDE.md` and the research files; the comparison standalone or built on move 39's point comparison | — | both asks wait on the two trees' uploads and read both published trees |
+| 48 | #308 | the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed: #302, #249 | 2 | whether the comment goes in `scripts/segment_traits_lib.R`, which stales both trees' code lists, or stays in `CLAUDE.md` and the research files; the comparison standalone or built on move 39's point comparison | — | both asks wait on the two trees' uploads and read both published trees |
 | 49 | #313 | the station water temperature file re-read: #309 | 1 | — | likely | one research file re-read against the reader and the archive as they stand; no open move edits it |
 | 50 | #294 | the station water temperature pointers: #312 | 1 | — | likely | two water temperature pointer lines in the files batch 44 edits for the same subject, `CLAUDE.md` and `research/README.md`; they read the file move 43 re-reads, so the move waits on it |
+| 51 | #9044 | station sources on the blended build: #335, #321 | 2 | a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days); the join's registered rule changes only by a dated amendment | — | one session over the regulation snapshot, the provincial days and HYDAT; the regulation rerun changes the status md5 the join table records, so the join reruns once, after #321 says what its two years are |
+| 52 | #9044 | the UTC-7 stations' day stamps in the readers: #317, #319 | 2 | — | likely | both came from move 43's re-read and need one read of the archive's stamps by station; their edits under `R/` land before batch 53's donor rerun, whose cache is keyed on every file there |
+| 53 | #9044 | the joined gauges in the departure scripts: #316 | 1 | the owner's: provincial days admitted by a dated amendment to the site script's registered rule ("HYDAT approved days only") and to the donor rule, each day counted once | — | reads the join batch 51 checks, and rebuilds the donor test's cache once, after batch 52 |
+| 54 | #9045 | the seasonal form at glacier and snowmelt streams: #331 | 1 | the rule registered before any score: the group, the margin, the holdout; predicted parameters or the logger pool | — | reuses the discharge work's forms and the baseline's frame and holdout, in new scripts only, so the recovery's hashed code is untouched |
+| 55 | #9045 | floodplain share and groundwater as baseline traits: #332, #333 | 2 | the groundwater measure, picked once each candidate is read; the floodplain layer and its coverage; each rule registered before any score; a trait that passes enters the published catchment tree only through its own issue | — | both add an upstream-share trait by the catchment traits' recipe, in one side table keyed to the baseline's frame, scored on batch 54's holdout by the same new scripts |
 
 ### 1. Province inputs and run comparison
@@ -1036,6 +1063,9 @@ in scope.
 reads `trait_point_pipeline`, and the two published trees' `point_x` and `point_y` are compared segment for segment
 through `wet_catalog()` (expected: none differ). Filed by move 39, so it joins a move other than that one, and waits on
-it for the rebuilt air tree; it waits on the owner's two uploads. Since move 39 the lib is in both trees' code lists, so a
-comment in it stales both.
+it for the rebuilt air tree; the owner's two uploads, which it waited on, landed on 2026-12-15. Since move 39 the lib is in both trees' code lists, so a
+comment in it stales both. #249's last ask joins it: the catchment reader, `wet_segment_traits()`, timed over HTTPS on
+the published tree and written into `research/catchment_traits_segments.md`, which this batch edits and whose tree it reads
+through `wet_catalog()`; move 32 shipped every other ask of #249. The "not yet published" status lines of
+`research/air_temperature_segments.md` and `research/catchment_traits_segments.md` are rewritten for the uploads with it.
 
 **Touches:** `scripts/segment_traits_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, `research/air_temperature_segments.md`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, a new `scripts/segment_point_trees.R`, and its check report under the checks folder
@@ -1080,4 +1110,105 @@ first, for the water balance, and shares nothing else with it; move 37 edits bot
 Gate: none for the owner.
 
+### 51. Station sources on the blended build: regulation statuses and Five Mile Creek's provincial years
+
+- [ ] Carried by move 44, #9044
+
+#335 reruns `scripts/station_regulation.R` from its WFS snapshot on the blended build (no new request): its report names the
+catalog digest of the build before blending, and a station moves only where its licensed share crosses 10 % of a `pick`
+that is the balance. The statuses are diffed, and "Regulation per non-HYDAT station" in `research/station_sources.md` is
+revised where a count moves. #321 finds why 08NH0001's 2021 and 2022 provincial years, joined under 08NJ168 (Five Mile Creek),
+sit two to three times above every HYDAT year against the reference gauge: a rating change or gauge move, the reference
+gauge in the November 2021 atmospheric river, or the days' provincial status. It is read before batch 53 reads the joined
+record as one series. The join table records the regulation table's md5, and `wet_hydat_joins()` refuses a joined number
+when it differs, so the join reruns after the regulation rerun, once #321 has said what its two years are. The donor test
+reads the regulation table too (its cache key covers the station sources folder), so batch 53's donor report moves for
+this reason and for #316's, which the plan attributes apart. #335 was filed by move 34, so it joins a move other than that one.
+
+**Touches:** `scripts/station_regulation.R`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `scripts/station_hydat_join.R`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `scripts/station_hydat_join_rule.R`, `tests/testthat/test-station_hydat_join_rule.R` (only under an amendment), `research/station_sources.md`, and a new `scripts/station_hydat_join_years.R` with its report under the checks folder (named at the plan gate)
+
+Gate: a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days), never decided
+by the plan; the join's registered rule changes only by a dated amendment.
+
+### 52. The UTC-7 stations' day stamps in the readers
+
+- [ ] Carried by move 44, #9044
+
+#317 names the basins UTC-7 covers in `wet_temp_daily()`'s documentation (the Peace, the Liard, and the Columbia and
+Kootenay basins, as move 43's re-read measured on the archive), where it says "the Peace and parts of the Kootenays". #319
+corrects the comment above `wet_provisional_daily()` in `R/wet_station_daily.R`, which says every daily flow stamp is 08:00
+UTC, local midnight: at the 16 UTC-7 stations with flow in the Peace and the Liard it is 01:00 local standard time. It then
+measures whether those days' date labels match the day each mean covers. Both came from move 43's re-read and need one
+read of the archive's stamps by station. Their edits under `R/` land before batch 53 reruns the donor test, whose cache is
+keyed on every file there, so that cache is built once. `R/wet_bcenv_daily.R`'s header gives UTC-7 for the provincial files
+as the Peace and Liard drainages, and the plan reads it against the same table.
+
+**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, and a new `scripts/station_day_stamps.R` with its report under the checks folder, if the label check is kept as a script (named at the plan gate)
+
+Gate: none for the owner, unless the label check finds days labelled a day off: the fix, which changes what
+`wet_station_daily()` returns at those stations, then goes to the owner.
+
+### 53. The joined gauges in the departure scripts
+
+- [ ] Carried by move 44, #9044
+
+#316 has `scripts/departure_site.R` and `scripts/departure_donors.R` read the two HYDAT gauges the provincial station at their
+site continues (Corkscrew Creek, 08JC017 by 08JC0002; Five Mile Creek, 08NJ168 by 08NH0001) with `c("hydat", "bcenv")`
+where `wet_station_list()`'s `continues_hydat` names the gauge, so a departure there reads the gauge's own 1981–2010
+baseline into recent years. The donor test also reads 08JC0002 and 08NH0001 as candidate donors under their own numbers, so
+each day is counted once across a station's own and joined numbers. Both scripts' registered rules read HYDAT approved
+days only (the site script's header, registered at efc23f1 and amended dc33a61, which every site report prints), so
+provincial days enter only by a dated amendment to each, the owner's to approve. The tracked reports whose box holds either
+gauge are rerun: Naver Creek's two site reports and their two snow reports (08JC017) and the donor report; where Naver's
+numbers move, the chinook sites bundle and the comparison article follow. The bundle refuses a site series made by
+another version of the site script, so an edit to it reruns all seven site runs and their snow runs, and the plan says
+whether the reports' rule line changes at every site or only where a box holds a joined gauge. `scripts/departure_pcic.R`
+scores 1951–2012, before any provincial day, so it stays #122's record. Split from move 26, so it joins a move other than that one. It follows batch 51, which
+says what Five Mile Creek's two provincial years are, and batch 52, whose `R/` edits rekey the donor test's cache. Move 34
+rebuilds the chinook sites bundle and edits the comparison article and `research/chinook_sites.md`, so this move waits on it.
+
+**Touches:** `scripts/departure_site.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`, `tests/testthat/test-departure_donors_rule.R`, `data/checks/departure_site_naver_bulk_20260717.txt`, `data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_naver_bulk_20260717.txt`, `data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data/checks/departure_donors_20260717_20261028.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `research/chinook_sites.md`, `research/station_sources.md`, `CLAUDE.md`
+
+Gate (the owner's, two registered rules): provincial days admitted by a dated amendment to `scripts/departure_site.R`'s
+header rule and to `scripts/departure_donors_rule.R`, each day counted once across a station's own and joined numbers.
+
+### 54. The seasonal form at glacier and snowmelt streams
+
+- [ ] Carried by move 45, #9045
+
+#331 tests air2stream's five-parameter seasonal form, which needs no discharge, where glaciers or late snowmelt drive the
+water: in #325's breakdown (seen after its run, so not a test) the seasonal term cut the air-only form's growing-season
+degree-day error at the 70 glacier stations from 144.9 to 135.7 °C-days. A rule registered before any score names the group
+(glacier share upstream, and the snowmelt date or not), the margin and the holdout; the five parameters are predicted from
+catchment traits and scored on data those numbers were not drawn from (the whole-station holdout's predicted parameters, or
+the logger pool), beside the three-parameter baseline in the group and outside it. It reuses #325's forms (`scripts/temp_flow_forms.R`, `scripts/temp_flow_lib.R`, read, not
+edited), so the move waits on PR #337's merge, and the baseline's frame and holdout as moves 37 and 38 leave them. As PR
+#337 did, it is new scripts only, so no file the recovery report hashes changes and neither the recovery nor the baseline
+reruns. The kriging (move 23) predicts the same parameters, so it waits on this move.
+
+**Touches:** `research/station_temperature_fill.md`, `research/README.md`, `CLAUDE.md`, and a new `scripts/temp_seasonal.R` with its rule, lib, test and report (named at the plan gate)
+
+Gate: the rule registered before any score: the group, the margin, the holdout; scored on predicted parameters or on the
+logger pool.
+
+### 55. Floodplain share and groundwater as baseline traits
+
+- [ ] Carried by move 45, #9045
+
+#332 computes each station's upstream floodplain share (floodplain area over upstream area) from the published valley-bottom
+and floodplain layers, built from the national 30 m DEM and the Freshwater Atlas; #333 first finds a province-wide measure
+of groundwater contribution (a baseflow index from separating flow at the gauges and carried to segments, aquifer or
+surficial geology mapping, or a modelled baseflow share), and a groundwater term in the equation comes later, only if the
+trait points that way. Each is an upstream-share trait computed by the recipe the catchment traits use, in one side table
+keyed to the baseline's frame (new scripts only, as batch 54), and scored on the whole-station holdout under a rule
+registered before any score. Each issue closes once its rule is scored and its follow-up is filed as its own issue: for
+#332 the trait on every segment, in `wet_segment_traits()` and the published tree, if it passes; for #333 the groundwater
+term in the equation, if the trait points that way.
+
+**Touches:** `research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, and a new `scripts/temp_trait_candidates.R` with its rules, side table and report (named at the plan gate)
+
+Gate: the groundwater measure, picked once each candidate is read; which floodplain layer, and whether it covers every
+watershed group the frame holds; each trait's rule registered before any score; a trait that passes enters
+`wet_segment_traits()` and the published catchment tree only through its own issue (stored data, the owner's).
+
 ## Singles
 
@@ -1093,5 +1224,5 @@ Gate: none for the owner.
 - #137: the chinook section in the Maxan article; waits on knowledge's per-stream salmon records table. The article is unlisted on the site but linked from the comparison article.
 - #140: BC Hydro data, by request only.
-- #214: the stream temperature roadmap; open while its items are, and worked through moves 19 to 24 and 31 to 33.
+- #214: the stream temperature roadmap; open while its items are, and worked through moves 19 to 24, 31 to 33 and 45.
 - #215: small-stream logger records; move 19 loaded the first series and move 31 the second (PR #289); it stays open for
   the series not yet read.
@@ -1103,14 +1234,21 @@ Gate: none for the owner.
 - #246: each cell's elevation in the air temperature lookup; waits on cd publishing the cell elevation on its daily cube's grid.
 - #252: a second Skeena logger series; held until the owner settles the issue's wording and scope.
-- #263 and #44: zone-line blending, built by move 28 (PR #288); open until the owner uploads the blended publish BUILD,
-  then marked done by hand. Move 34 waits on the same upload.
-- #283: the air tree's segment point pinned, built by move 39 (PR #306); open until the owner uploads the rebuilt air
-  tree, once anonymous reads are opened on its prefix, then marked done by hand. Move 42 waits on the same upload.
-- #249: catchment traits per segment, built by move 32 (PR #287); open until the owner uploads `catchment/fwa/v1`, once
-  anonymous reads are opened on its prefix, then the reader over HTTPS is timed into the research file and the issue is
-  marked done by hand. Move 33's pull request (PR #290) merges only after that upload and the air tree's (the owner, 2026-12-05).
+- #325: air2stream with discharge at the gauges, planned and built on its own branch outside any move; its pull request,
+  PR #337, closes it (the reach model starts from the three-parameter form). Move 45 waits on its merge.
+- #336: the fill's refit with `rho` on its cap carries a departure across the year before a station's record (found by
+  move 37); the owner picks among its options, none chosen. Whichever ships edits `R/wet_temp_fill.R`, in the baseline's
+  code list, so it reruns the fill's validation and the baseline's recovery; it is placed in a move once chosen.
+- #330: `{mgcv}` for the temperature model (smooth terms, hierarchical GAMs, neighbourhood cross-validation, the stream
+  network as a Markov random field or a distance smoother): a candidate method for the reach model on the roadmap (#214),
+  with no deliverable of its own yet. It can join move 23 as a second network model scored on the same holdout.
+- #334: the zone-share wording and the `zp<k>` documentation. Each edit changes a hashed file (the province run key, the
+  scoring md5), so it rides the next province run and rescore, with #76's refit on a newer HYDAT release (ECCC serves
+  2026-10-19), which no move plans yet.
 
 ## Closed and transferred
 
+- #263: closed by this pass's pull request: done, its last ask the upload of the blended build, live since 2026-12-15 (a1f0a66c).
+- #44: closed by this pass's pull request: done with #263's upload; the map without steps at zone lines is live.
+- #283: closed by this pass's pull request: done, the air tree rebuilt with the pinned point live since 2026-12-15 (cb9767d6).
 - #313: closed since the report, by move 43's pull request (PR #318), which carried batch 49.
 - #309: closed since the report, by PR #318 (batch 49): the station water temperature file's first four sections re-read against the code and the archive.
```

## At the build (2026-12-15/16)

- `planning/backlog.md` moved on main since the park: move 33 ticked (PR #290). The draft patch applied cleanly with
  `--3way`.
- Step 5's re-list: `GO-CLOSED` #274 and #280 (both closed by PR #290's merge); `GO-NEW` #339 (filed after the report:
  an all-zero provisional discharge record read as flow at 08MG022), left for the next pass; PR #337 still open, so move
  45 stays `**waiting** on PR #337`. Coverage: all 59 frozen issues placed.
- The public scan read `planning/backlog.md` and the three drafts clean. Its one hit, in `task_plan.md` (the report's #283
  verdict and closure comment), is `data/checks/air_point_compare_2025.txt`, this repo's own tracked report, which the
  project-slug pattern reads as a slug: no rewrite.
- #308 carried no in-flight claim when re-read.
- `/code-check` round 1: batch 48 (and #308's body) still sent move 42 to rewrite the catchment research file's status
  line, which move 33's merge had already rewritten; now the air file's alone. Batch 25's prose and #239's body named no
  wait on move 45 (decision 2a); both now do. #239 and #308 were re-read unclaimed and unchanged before each edit.
- `/code-check` round 2: three more sentences written before move 33 merged or the uploads landed (batch 46's "moves 25 and
  33 wait on it"; Order row 48 and #308's "both asks wait on the two trees' uploads"), and the plan's decision bullet on
  batch 48's status lines, which round 1's fix had not reached (a defect inside a fix). So the loop ends on an
  enumeration: every line in an open batch section, an open move's `## Order` row, and the four GitHub bodies this pass
  wrote (#341, #342, #308, #239) that names move 33, PR #290 or an upload: 17 places. Six were stale and are fixed (also
  batch 40's "the move waits on" the upload, and batch 44's and Order row 44's gate on landing after the catchment upload,
  now noted as landed); the other eleven read true (a description of a guard or a conditional ask, a closed-issue line, or
  #308's `waits on` list naming done move 33 as the file's rows do).
- `/code-check` round 3 named the mechanism: the plan's text was written against the world at the report, and the build
  patched it by searching for the facts it knew had changed. What escapes that search: (a) a count or a list of moves
  that moved without naming them, (b) the plan's own phase and validation lines, (c) a fact the build never listed. Its two
  findings: the plan's lanes line said 16 new clashes (14 at the build), and the new `**Verified:**` block left out #339.
  The enumeration over that wider set: every prose list of which moves wait on or edit a file, in an open batch section
  (11 lines: batch 50's `research/README.md` editors now include move 45; the other ten stay true, bar batch 46's
  list of its dependants, below); every count and move list in `task_plan.md`'s phase and validation lines (4; the
  two clash counts fixed); every fact that changed between the report and the build (#274 and #280 closed, #339 filed,
  PR #337 still open, PRs #338 and #340 opened by moves 34 and 37, the owner's answers 1a and 2a), each now written where
  the file records it. #291's and #294's bodies keep their pre-upload wording: both moves are claimed and in flight, and
  the pass edits no claimed umbrella.
- `/code-check` round 4: batch 46's list of its dependants was still short (moves 41 and 42) after two rewordings, so the
  clause is cut, the Moves rows' `waits on` cells carrying it; and the enumeration had called PRs #338 and #340 recorded
  when no file named them: the `**Verified:**` block now names them beside moves 34 and 37. The closing enumeration,
  mechanical: every statement in this pass's text of which moves wait on which or edit a shared file, held to the parsed
  `waits on` cells and the lanes check's clash lines: the four bodies' wait lists (#341, #342, #239, #308: each equals
  its row), batch 25's and batch 54's wait on move 45, batch 53's on move 34, and batch 50's list of `research/README.md`
  editors waiting on move 37 (38, 40 and 45: exactly the open moves the lanes check pairs with 37 on that file and whose
  rows wait on it): 8 places, each true; batch 46's clause is gone.
