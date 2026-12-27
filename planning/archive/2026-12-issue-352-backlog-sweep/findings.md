# Findings — Backlog sweep 2026-12-19 (#352)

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
#244
#245
#246
#249
#252
#253
#258
#265
#295
#297
#299
#301
#302
#307
#308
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
#344
#345
#348
#351
#352

## What the read found

- #351 (filed 2026-12-18): found in move 38's third review round (finding 2, on its branch's archive): the logger pool rule says the two pools are cut by one rule, and the gauge frame makes no own-line test. `routed_own_line_sql` lives in `scripts/pcic_routed_lib.R`; `scripts/temp_baseline_traits.R` and `wet_station_snap()` do not apply it. No comments.
- #348 (filed 2026-12-17): on `origin/main` the placement file still places NHG_01FW014 by the nearest leg (78.3 m, segment 701170735); move 38's branch sets it to unplaced with the reason "the nearest candidate is not its stream, and its point does not settle which is". Move 38's review finding 1 found the same error at NHG_01FW006 (Glacier Creek), which move 38 moved. No comments.
- Move 38's logger pool rule (on its branch, `scripts/temp_baseline_loggers_rule.R`) fixes `tbl_series_md5` over every tracked file of the series, the placement file included, and `tbl_gauge_frame` (`df0de9be8a`): "a run on any other is an amendment". So both new issues amend it once move 38 merges.
- Other repos: the fwapg fork has open work on side channels and whether some side-channel codes are wrong; knowledge's age-0 length work reads station temperatures and not the placement; nothing open on the Nadina River's loggers.
- PRs: #337 and #349 open; #350 merged since the last pass.
- The Plan review (`review-plan.md`) moved #351 and #348 out of move 45 into a move of their own, 46: inside move 45 they would have waited on PR #337 and moves 40, 41, 42 and 44 for nothing. Its probes, confirmed here: two of the three gauges are side channels under a fifth of their segment's observed flow (`research/water_balance_method.md`); `place`'s 5 candidates are `rg_snap_candidates` in `scripts/station_regulation_rule.R`; `scripts/segment_traits_lib.R`'s `trait_code_files` names `scripts/temp_baseline_traits.R` and `data/checks/temp_baseline_frame.txt`; the baseline rule's `tb_displace` is 10 °C-days; move 38's logger script pins its rule's commit as `rule_commit`.

## The pass as drafted

The diff of the drafted pass against `planning/backlog.md` at 4d4a5161 (`git diff --no-index -U0`), for step 5 to apply:

````diff
@@ -199,0 +200,17 @@ snap is refused, so batch 56's choice reaches it and either leaves that harmless
+**Verified:** 2026-12-19 against 53 open issues · **Produced by:** a read of every open issue the file did not place
+(#348 and #351, filed since the last pass's report, both by move 38's build) and their comments · each premise read
+against `origin/main` at 4d4a5161 and move 38's branch (PR #349): #351: `routed_own_line_sql` in `scripts/pcic_routed_lib.R` is the
+own-line test, which `scripts/temp_baseline_traits.R` does not make, and move 38's third review round names the three kept
+gauges it fails (08MH141, 08KH006, 08NM050), two of them side channels carrying under a fifth of their segment's
+observed flow by `research/water_balance_method.md`; #348: on `origin/main` the Nechako placement file still places
+NHG_01FW014 by the nearest leg on a 0.06 km² trickle 78 m away, and move 38's branch leaves it unplaced with its reason ·
+both edits reach move 38's logger pool rule, which holds the gauge frame's key and one md5 over the series' files, the
+placement file among them, so after move 38's merge either is a dated amendment to that rule, and one amendment serves
+both; the frame script and the frame report are in the catchment tree's code list, so a frame change stales that tree ·
+since the last pass, move 24 merged (PR #350); PR #337 (#325) and move 38's pull request (PR #349) are open, and moves 44
+and 45 still wait on PR #337 · the research check (the same seven files flagged as the last pass found, each settled by
+an earlier pass) · open issues and pull requests across the organisation on side channels and on the Nechako logger: the
+fwapg fork has open work on side channels, asking among other things whether some side-channel codes are wrong, which
+bears on why a gauge's segment reads as off its own line and which the new move does not wait on; knowledge's age-0
+length work reads station temperatures and none of the placement; nothing open on the Nadina River's loggers · #352
+
@@ -262 +279,2 @@ counts them): run `/backlog-sweep` again, the backlog is not finished.
-| - [ ] 45 | #342 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 34, 37, 38, 40, 41, 42, 44 | fable then opus |
+| - [ ] 45 | #342 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 34, 37, 38, 40, 41, 42, 44, 46 | fable then opus |
+| - [ ] 46 | #9046 | 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream (2 issues) | open | G | 38 | fable then opus |
@@ -327,0 +346 @@ Tracks are separate efforts, not moves: the cross-repo provenance track, whose w
+| 58 | #9046 | the baseline frame's gauges off their own line, and the Nadina River logger's stream: #351, #348 | 2 | the owner's: the three gauges kept on the river's polygon, reassigned or dropped, with a margin for "a score moves"; a frame change landing before or after the catchment tree's next upload; the logger's stream from the holder's published sheet, a question to the holder only on the owner's word for its wording, and #348 closed or kept if neither settles it; a dated amendment to the logger pool's rule for both | — | both correct what move 38's logger pool rule holds fixed (the gauge frame and the series' files), so one amendment and one rerun serve them, before move 45 scores on the frame and the logger pool |
@@ -1277,0 +1297,34 @@ Gate: none for the owner.
+### 58. The baseline frame's gauges off their own line, and the Nadina River logger's stream
+
+- [ ] Carried by move 46, #9046
+
+Two corrections move 38's review found in what its logger pool rule holds fixed. #351: three of the 209 gauges the
+whole-station baseline's frame keeps (08MH141, 08KH006, 08NM050) sit on segments `routed_own_line_sql` reads as off their
+watershed's own line, so the stream-to-watershed lookup gives them another line's polygon and the frame takes their
+traits from it; the logger pool tests own-line for its sites and the gauge frame does not. Two of the three are side
+channels carrying under a fifth of their segment's observed flow, so the river's polygon the lookup gives may be the
+right catchment, and a side channel may have no polygon of its own; the catchment tree already keeps such segments'
+traits and flags them `other_line`. The batch first reads what each gauge's traits would be from the polygon of the
+stream it sits on (the province run's upstream means for those polygons, from the full run or a bundle cut to them) and
+how far each pool's scores move; only on the owner's choice does the frame's code change, which reruns the recovery, the
+baseline, the logger pool and the Bayesian alignment check, and stales the catchment tree, whose code list names the
+frame script and its report. #348: the Nechako logger NHG_01FW014 ("Nadina River above Nadina Lake") is left unplaced by
+move 38, its coordinates settling no stream; the batch finds the stream from the holder's site sheet or report, puts its
+segment in `checked`, reruns `place` and the series report. `place` reads the 5 nearest candidates by the station
+regulation rule's registered constant, and the named river was the 8th, so placing it there needs a count local to
+`scripts/temp_loggers.R`, not a change to that rule. The site has no complete growing season, so no score moves. Either
+edit changes what move 38's logger pool rule fixes (the gauge frame's key, and the md5 over the series' files), so the
+two land as one dated amendment, which moves the commit the logger script names, and one logger pool rerun. Records that
+name the frame as it stands (move 24's channel temperature report among them) stay as their own builds' record. Both
+issues name move 38's umbrella, so they join a move other than that one, and the move waits on move 38; move 45 waits on
+it, since its batches score on the frame and the logger pool. Members: #351, #348.
+
+**Touches:** each only where the gate's choices reach it: `scripts/temp_loggers.R`, `inst/extdata/temp_loggers/nhg_15053907_placement.csv`, `data/checks/temp_loggers_nhg_15053907.txt`, `scripts/temp_baseline_loggers_rule.R`, `scripts/temp_baseline_loggers.R`, `data/checks/temp_baseline_loggers.txt`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `scripts/temperature_bayesian_alignment_check.R`, `research/temperature_bayesian_alignment.md`, `research/station_temperature_fill.md`, `research/station_water_temperature.md`, `research/catchment_traits_segments.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder
+
+Gate (the owner's): the three gauges kept on the river's polygon (as the catchment tree keeps `other_line` segments),
+reassigned to the polygon of the stream they sit on, or dropped, read beside how far each pool's scores move and a margin
+set first (the baseline rule's 10 °C-day displacement, or another); a frame change landing before the catchment tree's
+next upload, with its BUILD rerun, or after it; the logger's stream from the holder's published site sheet, a question
+to the holder only on the owner's word for its wording, and if neither settles it #348 closed with that reason or kept
+open; a dated amendment to the logger pool's rule moving its series md5, and its gauge frame key if the frame changes.
+
````

## Errors Encountered

| Error | Resolution |
|-------|------------|
