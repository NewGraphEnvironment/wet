# Code check, round 4: closing enumeration of the backlog sweep pass (#255)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, evidence blocks and table rows skipped. "A guard's scope, escape hatches, and remedies" (its paragraphs on compression and on terminating by enumeration) and "One fact derived twice" are the ones this enumeration applies. No heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` names a tool, shape or pattern this diff uses (planning markdown and issue bodies only), so none was read: about 25 headings.
- code-check-r.md: no heading read. The diff changes no R code. The R scripts the prose describes were read as sources of truth, not reviewed.
- code-check-shell.md: no heading read. The diff changes no shell. The parser (`backlog_moves.sh list`, `lanes`, `free`, `next`) and `research_check.sh` were run as instruments.
- code-check-spatial.md: no heading read. No spatial code or data in the diff.

index, diff and changed files read from file

## Enumeration

Sources: `backlog_moves.sh list/lanes/free/next planning/backlog.md` (all rc 0; `next` is `#189`, `free` offers #189, #236, #242, #268, #270), `gh issue view` / `gh pr view` / `gh api` on 2026-12-03 UTC, `research_check.sh` (default set), and the tree at HEAD 6f34abfc (1afc90d where a line says "at 1afc90d"). Line numbers are planning/backlog.md as it stands.

| # | where | claim | source checked | verdict |
|---|---|---|---|---|
| 1 | backlog:50 | read against 40 open issues | `gh issue list --state open`: 46 now, less #265–#270 filed this pass; findings.md frozen set | holds |
| 2 | backlog:51 | #44 left open in batch 18 when move 16 merged | #44 open; PR #264 merged 2026-12-01, closes #178, #199, #209, #226 | holds |
| 3 | backlog:51-52 | #244–#249, #251–#253, #258, #261, #263 filed since last pass | created 2026-11-27 to 11-29, after the 11-26 pass; #250, #254, #256, #257, #259, #260, #262, #264 are PRs, #255 is this sweep | holds |
| 4 | backlog:52 | #215, #217, #232 left open by the moves that carried them | PR #256 closes #235 only; PR #254 closes #218, #238; PR #250 closes #233 | holds |
| 5 | backlog:53 | moves 19, 21, 22 merged as PRs #256, #259, #254 | `gh pr view`: all MERGED 2026-11-28 | holds |
| 6 | backlog:54 | PR #262 did four of move 12's five files | PR #262 MERGED, closes #183, #184, #206; its files include `chinook_sites.md` | holds |
| 7 | backlog:54-55 | #189 open with #261 its one member (owner, 11-28) | #189 body, Decisions 2026-11-28 | holds |
| 8 | backlog:55 | PR #250 did #233 | MERGED 11-28, closes #233; #233 CLOSED | holds |
| 9 | backlog:55-56 | #232 waits on the province's 2019–2021 archive (owner, in #242) | #242 body; #232 "Waiting on the province" (`Discharge_Archive_2019Oct_2021Oct.csv`) | holds |
| 10 | backlog:56 | #76: `wet_station_snap()` breaks its own ties | `R/wet_station_snap.R` at 1afc90d line 135 orders on `linear_feature_id` last; #76 body | holds |
| 11 | backlog:56-57 | fork's `fwa_indexpoint()` tie-break closed 2026-11-19 | fwapg#39 closed completed 2026-11-19T19:06Z (fork public) | holds |
| 12 | backlog:57-58 | owner deferred 08KD006's snap to next HYDAT refit on 2026-10-27 (#133) | #133 closed NOT_PLANNED 2026-10-27 with that comment | holds |
| 13 | backlog:58-59 | #247: two files still state 59.95° N at 1afc90d | `git grep 59.95 1afc90d`: `scripts/temp_fill_validate.R:37`, `research/station_temperature_fill.md:23` | holds |
| 14 | backlog:60 | research check flags six files | `research_check.sh`: six FLAG lines | holds |
| 15 | backlog:60 | `water_balance_method.md` is #261's | #261 title and body | holds |
| 16 | backlog:61 | `runoff_prior_art.md` by age; re-verify issue in batch 33 | FLAG age (Verified 2026-09-26); #265 in batch 33 | holds |
| 17 | backlog:61-62 | chinook_sites, discharge_publish, station_sources flagged by words alone | FLAG words, sections=0 on each | holds |
| 18 | backlog:62 | those three consolidated 11-26 to 11-28 by moves 17 and 12 | PR #234 (move 17, #207) merged 11-26; PR #262 (move 12) merged 11-28, touches both other files | holds |
| 19 | backlog:62 | move 12's method keeps known facts over the word count | #261 "Known facts are not dropped to clear it" | holds |
| 20 | backlog:62-63 | alignment file flagged by words alone, one row per choice, held by a check script | FLAG words; `scripts/temperature_bayesian_alignment_check.R` `choices` | holds |
| 21 | backlog:65-66 | cd's cell elevation open in cd; #246 waits on it | cd#161 open; #246 body | holds |
| 22 | backlog:66-67 | crate has an open rename of the source family | crate#68 open "Rename the source family nge to newgraph" | holds |
| 23 | backlog:98 | move 12: batch 14, 1 issue, open, waits 10 and 18, opus | `list`; #189 Decisions; moves 10, 18 done | holds |
| 24 | backlog:105 | move 19 done, PR #256 | MERGED | holds |
| 25 | backlog:106 | move 20: 3 issues, open, waits on 19 | #236 table (#224, #222, #247); move 19 done; `free` offers #236 | holds |
| 26 | backlog:107 | move 21 done, PR #259 | MERGED | holds |
| 27 | backlog:108 | move 22 done, PR #254 | MERGED | holds |
| 28 | backlog:109 | move 23 waiting on the fork's network check (issue 19); waits 20, 31 | fwapg#19 open (temperature-station groups first); #239 Order line; batch 25 | holds |
| 29 | backlog:112 | move 26: batch 30, 1 issue, open, waits on 17 | #242 Order line; move 17 done; `free` offers #242 | holds |
| 30 | backlog:114 | move 28: batch 32, 2 issues, open, waits on 12 | #266 Order line and table; `lanes` CLASH 12 28 on `water_balance_method.md` | holds |
| 31 | backlog:115 | move 29: batch 33, 3 issues, open, waits 12 and 28 | #267 Order line and table; `lanes` CLASH 12 29 | holds |
| 32 | backlog:116 | move 30: batch 34, 1 issue, open, no wait | #268; `free` offers #268 | holds |
| 33 | backlog:117 | move 31: batches 35, 36, 2 issues, waits on 20 | #269 Order line; `lanes` CLASH 20 31 | holds |
| 34 | backlog:118 | move 32: batch 37, 1 issue, no wait | #270; `free` offers #270 | holds |
| 35 | backlog:127-139 | Order rows 1–13 | text equal to 1afc90d's but for the added `headless` cell | holds (unchanged) |
| 36 | backlog:140 | Order 14: #261, 1 issue, gate —, headless likely, the water balance file | #189 Decisions; batch 14 gate "none beyond the method" | holds |
| 37 | backlog:141-147 | Order rows 15–21 | unchanged but for `headless` | holds (unchanged) |
| 38 | backlog:148 | Order 22: #224, #222, #247, 3; gate; why | #236 table and gate | holds |
| 39 | backlog:149-157 | Order rows 23–31 | unchanged but for `headless`; row 29 still lists #232 for the ticked batch and row 30's "newer pin" is a batch's history, neither contradicted by the live sections | holds (unchanged) |
| 40 | backlog:158 | Order 32: members, gate (five items), why | batch 32 Gate; #266 gate; #263 | holds |
| 41 | backlog:159 | Order 33: members, gate, rebuilt once on move 28's fit | batch 33; #267 | holds |
| 42 | backlog:160 | Order 34: #248, gate —, one edit, no rerun | #268; #248 "Small; no rerun" | holds |
| 43 | backlog:161 | Order 35: #251, owner's fetch, site ids, reuses move 19's machinery | #269 batch 35; #251 | holds |
| 44 | backlog:162 | Order 36: #253, gate, one recovery rerun | batch 36; #269; #253 | holds |
| 45 | backlog:163 | Order 37: #249, stored-data gate, recipe checked at stations | batch 37; #270; #249 | holds |
| 46 | backlog:354 | PR #262 did #183, #184, #206 and chinook_sites.md for #181, closed as superseded | PR #262 closes; #189 table notes #181 closed as superseded | holds |
| 47 | backlog:355-356 | #261 carries the fifth file with #189's method: no R/ scripts/ inst/ data/ data-raw/ edit, no rerun, every number checked | #261 "Method, as #189 used it" | holds |
| 48 | backlog:357 | move 12 ticks when #261's PR merges (owner, 11-28) | #189 Decisions | holds |
| 49 | backlog:358 | #261 needs a stronger builder; model now opus | #261 "needs a stronger builder"; Moves row 12 `opus` | holds |
| 50 | backlog:360 | Touches: water balance file, research README, CLAUDE.md, archive | #261 (archive READMEs, README row, links); #189 (links in CLAUDE.md) | holds |
| 51 | backlog:362 | gate: none beyond #261's method | #261 | holds |
| 52 | backlog:457 | batch 21 ticked, PR #256 | MERGED | holds |
| 53 | backlog:473 | #224 first, so the validation rerun compares exactly | #224 (identical reads) | holds |
| 54 | backlog:473-474 | #247 edits two files this batch edits | #247 names `scripts/temp_fill_validate.R`, `research/station_temperature_fill.md`, both in Touches | holds |
| 55 | backlog:474-475 | fill and `temp_fill_validate.R` in the alignment check's scope; build reruns it | check script: `scope` names `R/wet_temp_fill.R`; `choices` anchor in both files | holds |
| 56 | backlog:475-476 | a `wet_station_daily()` provisional-path defect is filed as its own issue | #224 "Check whether `wet_station_daily()`'s provisional path has the same shape"; that file is batch 30's | holds |
| 57 | backlog:476 | waits on move 19, which edits the same research file | PR #256 files include `research/station_water_temperature.md` | holds |
| 58 | backlog:481 | batch 22 Touches | equal to #236's Touches | holds |
| 59 | backlog:488 | batch 23 ticked, PR #259 | MERGED | holds |
| 60 | backlog:500 | batch 24 ticked, PR #254 | MERGED | holds |
| 61 | backlog:517-518 | batch 25 waits on the network check, move 20 (fits), move 31 (baseline scripts, logger pool) | `lanes` CLASH 23 31 on `scripts/temp_baseline.R`; verified r3 | holds |
| 62 | backlog:548-550 | `scenario_basis.R` reads only the gauge table of `monthly_values.rds` (segment, area, observed, routed), none changed by move 28 | `scripts/scenario_basis.R:173-196` reads `bundle$gauges` only (also station number and name); `data-raw/monthly_vignette_data.R:91,359-367`: obs is the stored observed runoff, routed is the published flow over accumulated area | holds (round 3 fix) |
| 63 | backlog:565 | batch 29 ticked for #233 (PR #250); #232 under Singles | PR #250; Singles line 713 | holds |
| 64 | backlog:601 | batch 32 carried by move 28, #266 | Moves row 28 | holds |
| 65 | backlog:603-604 | #263 ships blending at 20 km under move 16's registered rule | #263 "What passed" | holds |
| 66 | backlog:604 | soft shares go into the province run, a new run key | #263 "The chain" | holds |
| 67 | backlog:604-606 | the chain: rescore, comparison, pooled test, validate, daily shape, outputs, segment tables, BUILD and upload, three descriptions, runoff map, bundles | #263 "The chain" | holds |
| 68 | backlog:606 | #44 closes when it lands | #44 "Waits on #263" | holds |
| 69 | backlog:606-608 | guard refuses when an R/ or scripts/ file outside `publish_own` changed since the tables' commit | verified r3; `scripts/discharge_publish.R:225-231, 258-262` | holds |
| 70 | backlog:608-610 | any move adding or editing such a file between tables and BUILD forces a rebuild; moves 20, 26, 31, 32 each would | each move's Touches checked against `publish_own`: none listed (`wet_temp_*`, `wet_station_*`, `wet_logger_daily.R`, `temp_loggers.R`, `temp_baseline*`, new `segment_traits.R`) | holds (round 3 fix) |
| 71 | backlog:610 | move 29 reads the fit this replaces and waits on it | verified r3; Moves row 29 waits `12, 28` | holds |
| 72 | backlog:611-612 | moves 31, 32 read only trait layers, not zone layers; no wait | verified r3; `tb_traits` in `scripts/temp_baseline_lib.R` | holds |
| 73 | backlog:612-613 | waits on move 12, which rewrites the water balance file this refit changes | `lanes` CLASH 12 28; #44 cites §0 and §7 item 9 | holds |
| 74 | backlog:615 | batch 32 Touches | every existing path present in the tree, `R/wet_zone_soft.R` marked new; equal to #266's summary (ten per-variant reports, four bundles) | holds |
| 75 | backlog:617-618 | `wb_fit_accept.R` takes only a later release; candidates scored under cfu alone | `scripts/wb_fit_accept.R:39`; #263 gate | holds |
| 76 | backlog:618 | band: 20 km named, 5 and 10 km also passed | #263 table | holds |
| 77 | backlog:618-619 | `zc_zone_soft()`/`zc_zone_dist()` leave the library whose md5 keys its caches | `scripts/wb_zone_candidates_lib.R:10,29`; `scripts/wb_zone_candidates.R:23` | holds |
| 78 | backlog:619-620 | chinook sites bundle and reports rebuilt or left; upload the owner's | `data-raw/chinook_sites_data.R:471` reads published `segment_daily`; matches Order 32 and #266 | holds |
| 79 | backlog:624 | batch 33 carried by move 29, #267 | Moves row 29 | holds |
| 80 | backlog:626-627 | #244: uncorrected retrospective, TDX-Hydro crosswalk, under `runoff_products_rule.R`, rows in the log | #244 | holds |
| 81 | backlog:627-629 | #258 rewords three places, which moves the report's code line | #258 (research file, script comment, CLAUDE.md; "moves the report's code-commit line") | holds |
| 82 | backlog:629-630 | #265: last verified 09-26, ranked products include GEOGLOWS | `research/runoff_prior_art.md:3` and row 3 | holds |
| 83 | backlog:630-632 | waits on 12 (README, CLAUDE.md) and 28 (report reads the shipped fit's held-out balance) | move 12 Touches; verified r3 | holds |
| 84 | backlog:634 | batch 33 Touches | equal to #267's; `scripts/geoglows_crosswalk.R` absent and marked new | holds |
| 85 | backlog:636-637 | gate: 10 % drainage-area rule, a dated amendment; script; attribution | #244 "What it needs"; Order 33 and #267 agree | holds |
| 86 | backlog:641 | batch 34 carried by move 30, #268 | Moves row 30 | holds |
| 87 | backlog:643-645 | #248: the section opens with how routes were tested; clause on year-to-year pattern; no rerun | #248; `vignettes/short-record-flow.Rmd:323` section exists | holds |
| 88 | backlog:647 | Touches the one article | #248 | holds |
| 89 | backlog:649 | gate: none | #268 "none beyond #248's proposal; cap raised if needed": no contradiction | holds |
| 90 | backlog:653 | batch 35 carried by move 31 | Moves row 31 | holds |
| 91 | backlog:655-657 | #251: hourly records, PDDL, owner's one fetch, `fetch = FALSE`, private backup, registry, placement, report | #251 | holds |
| 92 | backlog:657-658 | waits on move 20, same research file | both Touches name `research/station_water_temperature.md` | holds |
| 93 | backlog:660 | batch 35 Touches | equal to #269 batch 35 | holds |
| 94 | backlog:662 | gate: owner runs the fetch; site ids under move 19's rule | #269; Order 35 | holds |
| 95 | backlog:666 | batch 36 carried by move 31 | Moves row 31 | holds |
| 96 | backlog:668-669 | #253: baseline on the logger sites, rule registered first | #253 | holds |
| 97 | backlog:669-670 | reads batch 35's series (Nechako and Upper Bulkley) and move 20's fits | #253 "Nechako alone or waits for the Upper Bulkley"; #269 | holds |
| 98 | backlog:670-671 | a change to the baseline's scripts stales the recovery report; alignment check reruns | CLAUDE.md (`tb_code_md5()`); check `choices` anchor in `temp_baseline_traits.R` and `temp_baseline_lib.R` | holds |
| 99 | backlog:671 | traits come from the province run the frame names | #253; CLAUDE.md on `temp_baseline_traits.R` | holds |
| 100 | backlog:671-672 | listed traits not zone layers, no wait on 28 | verified r3; `tb_traits` = elev, e_km, n_km, snowmelt_doy_50, swe_max, log_area, glacier, lake_cover | holds |
| 101 | backlog:674 | batch 36 Touches | equal to #269 batch 36 | holds |
| 102 | backlog:676-677 | gate items | #253 "To settle"; #269; Order 36 | holds |
| 103 | backlog:681 | batch 37 carried by move 32 | Moves row 32 | holds |
| 104 | backlog:683-685 | #249: eight traits per segment by the station recipe, prediction point, check at frame stations, list the missing, publish | #249 | holds |
| 105 | backlog:685-687 | reads upstream means, runs where the full run is, no wait on 28 | #249; verified r3 | holds |
| 106 | backlog:689 | batch 37 Touches | equal to #270; `research/temperature_network_model.md:18,22` track #249 | holds |
| 107 | backlog:691-693 | gate: ID, keys, schema with crate's rename; point; shared function clashes with move 31 | crate#68; #249; move 31 Touches `temp_baseline_traits.R` | holds |
| 108 | backlog:699-701 | #76 single: fork's fix closed; deferred to next refit (#133), rides it | fwapg#39; #133 comment | holds |
| 109 | backlog:706 | #137 waits on knowledge's table; article unlisted but linked from the comparison article | #137 body; `_pkgdown.yml:111-113`; `flow-change-sparse-gauges.Rmd:688` | holds |
| 110 | backlog:708 | #214 worked through moves 19–24, 31, 32 | #214 checklist (#215, #216, #217, #218, #219, #223) and its inputs list (filled series, traits per segment) | holds |
| 111 | backlog:709-710 | #215: move 19 first series, move 31 second, open for the rest | #215 title (Nechako, Upper Bulkley, Weigert); PR #256 | holds |
| 112 | backlog:711-712 | #217: file written in move 22; open until an outside reader the owner picks has read it | #217 "Done when"; #238 archive `owed-drafts.md` | holds |
| 113 | backlog:713-714 | #232 waits on the archive's Last-Modified, then builds under move 26's archived plan | #232; `planning/archive/2026-11-issue-242-hakai-own-stations/` | holds |
| 114 | backlog:715 | #245 scored under `runoff_products_rule.R` | verified r3 | holds |
| 115 | backlog:716 | #246 waits on cd's cell elevation | #246; cd#161 open | holds |
| 116 | backlog:717 | #252 held until the owner settles wording and scope | task_plan.md:113 and findings.md:65 (the owner's answer); #252 body silent | holds |
| 117 | #265 | if/never: only TerraClimate and isoline rows carry later notes | `runoff_prior_art.md` rows 5, 6 only | holds |
| 118 | #265 | flagged by age alone; Verified 09-26; 1,355 words; no issue sections | `research_check.sh` line | holds |
| 119 | #265 | since then the balance shipped on CGIAR-based AET; two products scored | CLAUDE.md (cfu); `research/runoff_products.md`; report exists | holds |
| 120 | #265 | PR #257 added "Scored:" notes without moving Verified | `gh pr diff 257` on the file | holds |
| 121 | #265 | placed in batch 33 (move 29) beside #244 | backlog batch 33 | holds |
| 122 | #266 | median 148 mm step | #263: 147.65 mm | holds |
| 123 | #266 | starts once move 12 merged; both edit the water balance file | Moves row 28; both Touches | holds |
| 124 | #266 | Why here: one province run, one rescore, one refit, one publish; #44 closes when published | #263; #44 | holds |
| 125 | #266 | guard sentence and "moves 20, 26, 31 and 32 each would" | as rows 69–70 | holds |
| 126 | #266 | move 29 waits; moves 31, 32 do not | as rows 71–72 | holds |
| 127 | #266 | Touches summary and gate | equal to backlog:615-620 | holds |
| 128 | #266 | table titles | live titles of #263, #44 | holds |
| 129 | #267 | if/never: three places keep an inferred cause; prior art last checked 09-26 | #258; `runoff_prior_art.md:3` | holds |
| 130 | #267 | starts once 12 and 28 merged, for README/CLAUDE.md and the shipped fit | Moves row 29; rows 31, 83 | holds |
| 131 | #267 | Why: #244, #258 (the script comment moves the code line), #265 | #244, #258, #265 | holds |
| 132 | #267 | Touches and gate (10 %) | equal to backlog:634-637 | holds |
| 133 | #267 | table titles | live titles (#244's still says "backlog move 27", quoted verbatim) | holds |
| 134 | #268 | if/never | #248 | holds |
| 135 | #268 | one article edit, no rerun, guards stay; cap raised if needed | #248 "Proposed" (800-word cap) | holds |
| 136 | #269 | starts once move 20 merged: temperature research files, fits | Moves row 31; `lanes` CLASH 20 31 | holds |
| 137 | #269 | batch 35: reuses move 19's manifest, registry, QA, placement; owner's fetch; `fetch = FALSE`; agents read the copy | #251 | holds |
| 138 | #269 | batch 36 why, Touches, gates | equal to backlog batches 35, 36 | holds |
| 139 | #270 | why: station recipe over the main-flow tree, checked at frame stations, published; runs where the full run is; no wait | #249; verified r3 | holds |
| 140 | #270 | Touches and gate | equal to backlog:689-693 | holds |
| 141 | #236 | move 19 edits a research file with it, merged (PR #256), free to start | PR #256; `free` | holds |
| 142 | #236 | #224 and #222 both change what the fill is fitted on | #224 (the daily means the fill reads); #222 (days screened before the fit) | holds |
| 143 | #236 | #224 first; #247 two files; alignment check rerun; defect filed separately | rows 53–56 | holds |
| 144 | #236 | Touches and gate (timing on the whole archive) | backlog:481; #224 "Proposed approach" | holds |
| 145 | #239 | waits on fwapg#19's temperature-station groups; after move 20 and move 31 | fwapg#19 "groups holding temperature stations go first"; row 61 | holds |
| 146 | #239 | reuses frame, statistic, rule; adds network placement and an SSN object per basin | #223 | holds |
| 147 | #239 | Touches | #223 "Acceptance" | holds |
| 148 | #239 | gate: "(#249's per-segment traits meet the same question)" of a basin with more than one outlet | #249 body and comments name no outlet, basin or region; `research/temperature_network_model.md:75` names only #223; #238 archive README: "move 23's gate chooses" | **false**: finding 1 |
| 149 | #242 | one PR for batch 30; #233 shipped (PR #250); #232 waits on the 2019–2021 archive, now a single | PR #250; #232; Singles | holds |
| 150 | #242 | batch 29 heading "done for #233 in PR #250"; both split from move 17 | PR #250; #232, #233 bodies | holds |
| 151 | #242 | batch 30: the two sites; Touches | #227 (08JC017/08JC0002, 08NJ168/08NH0001); backlog:582 Touches equal | holds |
| 152 | #242 | no new pin in the first PR: the archive is byte-identical and a newer pin fails at four stations | #232 (08MH0054, 08NM0004, 08MH0056, 08NM0002 under the bar) | holds |
| 153 | round3_fix | backlog:549 wording | as row 62 | holds |
| 154 | round3_fix | backlog:609 and #266 wording | as row 70; live #266 carries it | holds |

Copies of one fact, by move: 12 (Moves, Order 14, batch 14, #189 with its Decisions), 20 (Moves, Order 22, batch 22, #236), 23 (Moves, Order 25, batch 25, #239), 26 (Moves, Order 30, batch 30, #242), 28 (Moves, Order 32, batch 32, #266), 29 (Moves, Order 33, batch 33, #267), 30 (Moves, Order 34, batch 34, #268), 31 (Moves, Orders 35-36, batches 35-36, #269), 32 (Moves, Order 37, batch 37, #270) and batch 27 (Moves 25, Order 27, batch 27, #241): each set agrees on members, issue count, waits and gate. Where one copy gives more detail than another, nothing contradicts. #189's batch 14 Touches still names the original four files, and its Decisions section reconciles that. The six filed bodies equal their drafts apart from the leading blank line left once the `Title:` line is dropped. No private repository, host, port or client is named in any added line or in the three edited bodies.

154 claims, 1 false.

## Findings

- **[severity: fragile]** #239 (live body, edited this pass), "Decided at the gate", the parenthetical "(#249's per-segment traits meet the same question)": nothing supports it. The pass carried it in as PR #254's owed item (task_plan.md:102, progress.md:68). That item reads "#223's line on multiple outlets edited (the issue for traits per segment is filed: #249)". Its parenthetical says why the edit came due. It does not say that #249 meets the multi-outlet question. #249's body and comments never mention an outlet, a basin or a region. It is one row per segment of the main-flow tree, keyed on `linear_feature_id`, with traits computed upstream of each segment, and it puts prediction itself out of scope. So how a region with more than one outlet is held in SSN2 never comes up in it. `research/temperature_network_model.md:75` assigns the question to #223 alone. The #238 archive README records the decision: "the file lists them and move 23's gate chooses". A move 23 or move 32 plan reading the gate would look for a coupling with #249, or a decision it must share, and find neither. The owed edit to #223 itself was also not made. #223 still says "handled as #217 settles it", while #217's file says the question is settled when #223 builds its first SSN objects, so the two point at each other. That is the circularity PR #254 meant to fix. Fix: drop the parenthetical from #239, or replace it with what the archive records ("#217's file lists two ways; this gate chooses"). Separately, edit #223's line to "decided at move 23's gate", which is the edit PR #254 owed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: demoting evidence can add a claim that was never there; a sentence that gained a causal link is unsupported until the source is checked)
