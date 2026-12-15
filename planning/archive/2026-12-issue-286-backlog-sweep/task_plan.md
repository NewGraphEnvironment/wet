# Task: Backlog sweep 2026-12-04 (#286)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session ran the sweep's steps 0 to 4 and parks the report below as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, and opens one pull request that closes this issue when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 3 moves, 5 batches, 0 closures, 47/47 placed

## Decided at the gate

No plan gate in this pane: the coordinator's plan gate holds this plan for the owner, whose yes is the go (a sweep plan is never passed by the gate itself). Mechanism decided in the plan, each with why:

- **#283 folds into move 33 rather than a move of its own.** Its edit to `scripts/air_publish.R`, like batch 38's edit to `R/wet_db_load.R`, is in the air build's code list, so one air BUILD rerun (or one republish) serves both, and both wait on move 32 (#283 reads the datum constant move 32 lands). Move 33 is unclaimed, so its umbrella body (#280) gains a batch section and its title the second subject.
- **#284 and #285 are one move, not two.** Both read the fit move 28 ships, on the machine with the full province run; both revise `research/monthly_error.md` (#284 by rerunning the monthly gauge comparison, #285 by the small-basin check); and #285's WALLY rerun (`scripts/wally_compare.R:104-111`) holds `inst/vignette-data/monthly_values.rds` to the fit's held-out annual, which only #284 rebuilds. So batch 40's monthly bundle comes first within the move, and the move waits on the upload of move 28's BUILD.
- **Moves 24, 25 and 29 wait on move 34** (rows the owner already has). Move 29's runoff products report stops unless the monthly bundle equals the fit's held-out annual (`scripts/runoff_products_compare.R:122-128`), so it is rebuilt after batch 40, not merely after move 28. Batch 40's coverage and channel-scale reruns move `research/pcic_scenarios.md` and `research/pcic_channel_scale.md`, which moves 25 and 24 edit; those wait on PCIC's answer or mid-December, and move 34 follows move 28 directly (without it the bundle scripts cannot run on the live build), so the open moves wait rather than the new one. Batch 27's gate line saying "move 28's rebuild of that bundle" is corrected to batch 40's.
- **#285's runoff products item stays with move 29**, which rebuilds that report once on the fit move 28 ships and the bundle batch 40 rebuilds; batch 39 names it and leaves it there, and batch 33's text now says it reads #285's ask (that report's research statement and its date), so the ask has an owner if move 34 closes #285 first.
- **#285's two wording edits (in `R/wet_zone_soft.R` with `scripts/wb_province.R`'s header, and `R/wet_wb_fit.R`'s `zp<k>` line) are not built in batch 39**: each changes a hashed file (the province run key, the scoring md5), so they ride the next province run and rescore. The gate is whether the plan files them as their own issue (proposed) so #285 can close on the diagnostics.
- **No research issue this pass.** The research check flags the same seven files as the last pass: `runoff_prior_art.md` by age is #265's (batch 33); the other six by words alone are each organised by topic around the current state and verified since 2026-11-27. `station_temperature_fill.md`, the one the last pass left for this one, has topical sections ("The method", "Held-out skill at the stations", "Days beside a gap", ...), was verified on 2026-12-03, and batch 36 rewrites its baseline section, so a consolidation now would be rewritten by that move.
- **This pass's text names the internal repository and its scripts nowhere** (#282's subject): the new `**Verified:**` paragraph says "the research check", and this sweep's archive README (Phase 3) describes each check by what it does.

- **The go, 2026-12-05** (the owner's resume instruction, then their yes to the revised bodies through AskUserQuestion): move 32 merged after the park (PR #287), so the pass records #270 as closed and places #249 (left open in ticked batch 37 until the owner uploads `catchment/fwa/v1`) as a single; batch 41 and #280 say move 32 landed the constant, and the gate notes an edit to `scripts/segment_traits_lib.R` refuses the catchment tree's upload; batch 41's two air check reports are named in words, because the public-text scanner reads `<words>_2025` as a project slug. Umbrellas filed: move 34 #291, move 35 #292, move 36 #293.
- **In review, 2026-12-05 and 06** (the owner's answers through AskUserQuestion): move 31 merged (PR #289), closing #269 and #251 and leaving #276 and #253 open in ticked batch 36; they are placed in new moves 37 (#294, batch 44) and 38 (#295, batch 45), each pointing at the plan in its member's body. Move 28 merged (PR #288) without its upload: #266 closed, #263 and #44 open until the upload, placed as singles like #249. Batch 43 lists `CLAUDE.md`; the order the owner chose for the moves sharing `CLAUDE.md` and `research/README.md` is 36, then 34, then 37 and 38, then 29; move 23 waits on 37 and 38. Round 1's other fixes: batch 40's gate names the channel-scale report, and the resume block names no local path. Placed: still 47/47 of the frozen set; five frozen issues (#249, #263, #44, #276, #253) were left open in ticked batches by moves merged during the pass, and are placed by it.
- **Code-check round 2, 2026-12-06** (the owner's answers through AskUserQuestion): this pass's first edit of #280 was written from a copy fetched before move 33's own session added its plan-gate decisions, and removed them; #280's body and title are restored to that session's revision. Move 33 was in flight (PR #290 carries batch 38 alone, closes #280, and merges only after both trees' uploads), so the report's "Move 33 is unclaimed" did not hold by the go: batch 41 (#283) is carried by a new move 39 (#296), and batch 38's Touches gain the three files PR #290 also edits, with move 33 waiting on moves 29, 34, 35, 36, 37 and 38 and rebasing. Batch 25's text and #249's single are corrected; the round files name the backlog parser by what it does.
- **Code-check rounds 3 to 5, 2026-12-06:** move 29 went in flight with two pull requests, so the waits the pass gave it govern the second; batch 33's Touches gain the two files that pull request edits, and move 25 waits on move 29 (the owner, 2026-12-06); each copy of a changed wait in the file and in the umbrella bodies (#240, #241, #267, #291, #293, #294, #295) now agrees.
- **Code-check round 6, 2026-12-06** (the owner's answer through AskUserQuestion): move 29's first pull request (PR #298) closes #267, and its second was filed as #297 during the pass; the owner placed #297 now, in move 40 (#299, batch 46), which takes the waits the pass had given move 29 (34, 36, 37, 38, and 29 itself), with moves 25 and 33 waiting on move 40 in place of 29. Batch 33's Touches narrow to PR #298's files and move 29's waits return to 12 and 28. #267's, #241's, #291's and #293's bodies name move 40 where they named move 29's second pull request; the rounds 3 to 5 bullet's "move 25 waits on move 29" is superseded by this.
- **What the Plan review changed** (`review-plan.md`): the draft in `findings.md` is copied whole (it was cut off); moves 24, 25 and 29 wait on move 34; batch 40's and batch 39's Touches gained the research files and `CLAUDE.md` their reruns move; batch 41's gained the air research file; batch 43's counts and gate; the runoff products ask written into batch 33; batch 27's bundle line corrected.

## The report (what the owner says yes or no to)

### Proposed closures

None. #279 came out of a conversation with the owner (asked for at a plan gate in link, 2026-12-04), so it closes only on their word; the report puts "nothing in wet" to them as one of its gate's options rather than proposing a closure.

### The moves and their batches

**Move 33, #280 (existing, unclaimed): gains batch 41.** Row becomes `38, 41: the catchment traits in Postgres, the air tree's segment point (2 issues)`, waits on 32, model `opus` unchanged (the rubric's default: multi-file code with real design choices). Title becomes "Backlog move 33: The catchment traits in Postgres, and the air tree's segment point".

- **Batch 41, the air tree's segment point, pinned as the catchment tree's: #283.** Make each air tree segment's midpoint with the pinned NAD83 to WGS 84 step (EPSG:1188's no shift), through the one constant move 32 defines (`trait_point_pipeline` in `scripts/segment_traits_lib.R` on its branch), so a segment's point does not depend on which PROJ grids the database image ships (today the US Washington–Oregon HARN grid moves about 2 % of segments south of 49.46° N by up to about 2 m). Gate: where the one constant lives (move 32's library as it lands, or a file both builds read, which enters both code lists); with batch 38, before the air tree's upload with a BUILD rerun, or after it with a republish. Touches `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R` (move 32's, on the default branch once it merges), `research/air_temperature_segments.md`, `data/checks/air_publish_2025.txt`, `data/checks/air_station_check_2025.txt`. Why here: one air BUILD rerun serves both batches.

**Move 34 (new umbrella): batches 39, 40, `**waiting** on the upload of move 28's publish BUILD, the owner's`, waits on 28, lane D, model `fable then opus`** (a plan for ambiguous work: registered checks rerun on a later fit and a guard to rethink; the build is routine reruns).

- **Batch 39, diagnostics on the blended fit: #285.** `scripts/wb_small_basin.R` (refuses the refit as it stands), `scripts/wb_term_diagnose.R`, `scripts/wb_gauge_diversion.R`, `scripts/wally_compare.R`, `scripts/wb_share_snow.R` (its guard refuses any fit whose held-out annual moved, which blending does by design); each research statement read with its date, a script rerun only where its statement would change, the WALLY rerun after batch 40's monthly bundle. Touches add `research/README.md` (its rows quote the WALLY and small-basin figures). Gate: each registered check rerun on a later fit as registered or under a dated amendment; `scripts/wb_share_snow.R`'s guard rethought, or the script kept as #16's record of the fit it read; the two wording edits filed as their own issue. Why here: one machine and one fit serve all of them.
- **Batch 40, the article bundles and reports on the blended build: #284.** The four article bundles, the Gosnell site reports and the comparison article's Gosnell numbers (rebuilt on the new build, as move 28's plan gate answered on 2026-12-03), the segment-discharge article's gate check (the refit keeps the adjustment by the headwater arm), the resampled group rebuilds (BULK, SALR) and the published one for BULK, and the monthly gauge, PCIC coverage and channel-scale reports, rerun or named as records; Touches also name `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_coverage.png`, `research/chinook_sites.md` (Gosnell's normal), `research/segment_group.md` (the group rebuilds) and `CLAUDE.md` (the word caps). Gate: those three reports rerun or named as the record of the build each read (a rerun moves the PCIC research files moves 24 and 25 edit); the article's gate sentences and word cap. Why here: everything reads the live build, so one pass after the upload, sharing `research/monthly_error.md` with batch 39.

**Move 35 (new umbrella): batch 42, open, waits on 28, lane D, model `opus`** (the default).

- **Batch 42, mean annual discharge on link's minimal network: #279.** The minimal network keeps every FWA segment end, so each of its segments lies inside one FWA segment and could take that segment's published value. Gate (the owner's, since it may add stored data): a published table keyed to the minimal network's segments, a documented join, or nothing in wet while knowledge's open retune rebuilds its flows by link's join; where the main-stem fill link applies is described; a published table reads the uploaded build, so it waits on move 28's upload too. Touches `research/discharge_publish.md`, and the table or reader the gate picks. Why here: one decision on where the join lives, which knowledge's retune reads. Waits on move 28, which revises the publish research file and the values a reader takes.

**Move 36 (new umbrella): batch 43, open, lane P, model `sonnet`** (well-specified doc edits, no tests needed).

- **Batch 43, archived planning text that names internal tooling: #282.** Reword each line naming an internal checker and the repository that holds it by what the check does, and keep new archive READMEs to that wording. Measured: eight archive READMEs name the repository or the checker's script; across all archived planning files 66 lines in 43 files name the repository, and 54 lines hold absolute local paths. Gate: the READMEs alone, as the issue asks, or every archived planning file with the local paths; where "keep new archive READMEs to that wording" is written down (a line in `CLAUDE.md`'s working conventions, which move 29 also edits, or nowhere in this repo). Touches `planning/archive/`. No rerun.

`## Order` rows 39 to 43 carry `headless` `—`: every batch has a gate.

### Ranked top three

1. **Move 28 (#266), in flight, then move 34**: 28's merge and upload open moves 34 and 35, and move 34 then opens 24, 25 and 29; the bundle scripts cannot run on the live build until move 34 rebuilds what they hold to it.
2. **Move 26 (#242), batch 30**: #277's live test fails on every run made on a day ECCC's real-time feed adds nothing past the provisional archive, a failure that recurs, so the recurrence rule promotes it. Its claim names the branch of its first pull request, merged 2026-11-28; batch 30 has no branch yet.
3. **Move 32 (#270), in flight, then move 33**: one air BUILD rerun (batches 38 and 41 together) before the air tree's upload, rather than an upload and two republishes.

Free and cheap beside them: move 36 (sonnet, no rerun).

### The lanes the pass makes

The lanes check over the draft (kept under the git directory on the parking machine; copied whole by marker into `findings.md`, "Draft of the pass"):

- `CLASH 28 34`: `research/water_balance_method.md` and the four bundles (batch 32's Touches still list the bundles, which move 28's branch no longer edits). Move 34 waits on 28.
- `CLASH 28 35`: `research/discharge_publish.md`. Move 35 waits on 28.
- `CLASH 24 34`: `research/pcic_channel_scale.md`; `CLASH 25 34`: `research/pcic_scenarios.md`. The open moves wait: 24's `waits on` becomes `34`, 25's `24, 34`.
- `CLASH 29 34`: `research/README.md`, `CLAUDE.md`. Move 29's `waits on` becomes `12, 28, 34` (it waits on 34 for the monthly bundle in any case).
- No older Touches line is narrowed; no `UNKNOWN`.
- `FREE 32 33` stays: batch 37's Touches do not list `scripts/segment_traits_lib.R`, but move 33 already waits on 32.

### Umbrella titles and bodies (as step 7 files them)

Full bodies in `findings.md`, "Umbrella drafts": move 34 "Backlog move 34: Diagnostics and article bundles on the blended build"; move 35 "Backlog move 35: Mean annual discharge on link's minimal network"; move 36 "Backlog move 36: Archived planning text that names internal tooling"; and #280's body gains a `## Batch 41` section and a members row for #283, with its retitle and both opening lines extended. #267's body (move 29) gains one sentence: it waits on move 34 for the monthly bundle, and reads #285's ask on the runoff products statement.

### The placed count

Frozen set: 47 open issues. Batched in open moves: 21 (#223; #219; #4, #205; #227, #277; #263, #44; #244, #258, #265; #251; #276, #253; #249; #274; and this pass's #285, #284, #283, #279, #282). Move umbrellas: 9 (#239, #240, #241, #242, #266, #267, #269, #270, #280). Singles: 16 (#14, #67, #76, #111, #113, #118, #124, #137, #140, #214, #215, #217, #232, #245, #246, #252). Closed or transferred: 0. On a track: none open. This sweep's issue, #286, named on the `**Verified:**` line: 1. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Frozen set and the go's re-list

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `backlog_frozen.txt` in the git directory every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 (the go's re-list: apply each `GO-CLOSED`, leave each `GO-NEW` for the next pass unless it is one of this pass's own titles, name each `GO-MERGED`), then write the pass into `planning/backlog.md` from `findings.md`'s "Draft of the pass" (its six parts: the paragraph, the rows, the Order rows, batch 27's and batch 33's corrected lines, the five sections), with the coverage check (`SWEEP_ISSUE=286`)
- [x] Step 6: draft the three new umbrella bodies, #280's revised body and #267's revised body to the git directory's `umbrella_*.md` after the go stamp (`UMBRELLAS=5`), and scan them with `planning/backlog.md`; a body the scan rewrites is shown to the owner again before it is filed

## Phase 2: Umbrellas and the file's numbers

- [x] Step 7: file the three umbrellas (titles and bodies from `findings.md`), edit #280's body and title for batch 41 and add #267's one sentence; write the new umbrella numbers in place of #9001, #9002 and #9003 in the Moves table, the `## Order` rows and the batch sections; run the tick check on a copy, then `lanes` and the model check. No closures are agreed, so nothing is commented or closed
- [x] Step 8 on this branch, never the default branch: open any move whose PR merged (`prwaits`), commit `planning/backlog.md` ("Backlog pass 2026-12-04: 3 moves, 5 batches, 0 closures"), push the branch

## Phase 3: Review and PR

- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive` (its README describes each check by what it does, naming no internal repository or script), then `/gh-pr-push`, the PR body carrying `Closes #286` outside any code span (no agreed closures)

## Validation

- [x] Tests pass (no code changes: none run)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: step 5's coverage check (every frozen issue placed, #286 exempt), step 6's scan (no private reference in the file or the bodies), step 7's tick check on a copy (every open move ticks cleanly) and `lanes` (only the two clashes this report names, each waiting on move 28), and the backlog parser naming the next move after the push.
