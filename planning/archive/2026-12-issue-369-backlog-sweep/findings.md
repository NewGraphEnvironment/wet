# Findings — Backlog sweep 2026-12-22 (#369)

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
#363
#364
#366
#368
#369
#370

## What was measured (2026-12-22, at 01ae2839)

- **Unplaced:** #368 and #370 (and #369, this sweep). No issue was left open in a ticked batch.
- **#368, the count:** `git diff --name-only` from each table report's commit (87aa0663 monthly, fd6df743 daily) to main over `R/` and `scripts/`, less `publish_own`: 37 files, the same 37 for both.
- **#368, the trace:** the files the three table scripts reach by `source()` are `scripts/wb_fit_lib.R`, `scripts/pcic_routed_lib.R`, `scripts/wb_score_md5.R` and `scripts/discharge_publish_own.R`; the functions named in those seven files, followed through every function under `R/`, sit in 21 files. Neither set holds any of the 37. All three scripts load the package, so every file's top level runs.
- **#370, the key:** `scripts/wb_province.R`'s recipe over its nine input names, as cached where the full runs are kept, and its 16 code files at 01ae2839 gives `042b51cc4a`. None of the 16 has changed since 87aa0663.
- **#370, the run:** searched for under every checkout where the full runs are kept or used: absent. There `data/wb/` holds `768876badf` complete (43 GB), with its fit, `pooled_variant.txt` among it.
- **#370, the fit:** the held copy of `fits.rds` has the published one's md5 (38ae17b5b6cf6dfe22316683d1a6560b). None of the scoring files `scripts/wb_score_md5.R` lists has changed since the fit's validation report.
- **Move 16's caches** that `scripts/wb_refit_accept.R --run` reads (its distances and 236 group samples) are still held where the full runs are kept.
- **Who needs `768876badf`:** `scripts/temp_baseline_loggers.R` and `scripts/temp_baseline_own_line.R` stop unless the run they find is the frame's; `scripts/segment_traits.R` reports FAIL on another run; `scripts/temp_baseline_traits.R` checks nothing and would build a frame on whichever run it finds. Added in code review, from a read of every script that finds the run: `scripts/wb_zone_candidates.R` stops on any other run, `scripts/wb_share_snow.R` refuses the blended fit by design, and `scripts/wb_upstream_identity.R` compares every column but the snow ones, zone shares included, with a run set aside before blending. The list was found short twice, so batch 61 no longer carries it: the batch reads the scripts again. `scripts/wb_small_basin.R` and `scripts/wb_gauge_diversion.R` take either run.
- **Cost, from the refit's record** (`planning/archive/2026-12-issue-266-zone-line-blending/progress.md`): province run 14.6 min, after a smoke run in the same directory had made its layers, distances and two groups in about 4 min, so about 19 min from an empty one; scoring pass A 7 min and pass B 3 min; the daily shape 1 min; `scripts/wb_output.R` 4 min; the monthly table 13 min; the daily table 142 min and 39 GB (58 GB while assembling).
- **PR #337:** open, and GitHub reads it as conflicting with main.
- **Move 47:** parked with four questions for the owner; its third asks when the published tables change, and only its answer (c) needs batch 61 first.
- **Singles waiting on something outside the file:** the comment counts and update dates of #76, #111, #232, #246, #330, #334 and #336 are unchanged since the last pass; the cell elevation #246 waits on is still an open issue in the climate package.
- **Research check:** seven files flagged by words alone, the seven the last passes settled.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The first trace followed any script name in a string and reported nine of the 37 as reached | Those are names in the exclusion list and in error messages; the second trace follows `source()` and `parse()` calls only |

## Umbrella body, move 48

As drafted at the park. The filed body, #371, was corrected in code review: the scoring chain and the daily shape take about 11 min, not 12, and the province run about 19 min from an empty directory, not 14.6; batch 62's check is bounded to the files added or changed since the tables. The patch below is as drafted too, and `planning/backlog.md` holds the corrected text; #370's body says which copies are held (`output/` and the run's `upstream/` are not).

Title: `Backlog move 48: The shipped province run and its fit made again, and the discharge build's code check`

~~~~markdown
**If we do it:** the province run and fit the published flows came from exist again, shown equal to what is published, so a flow rebuild, a group rebuild from the full run or a change to how segments take their area starts from them; and the discharge build stops only for code its tables are made from. **If we never do:** no published value is wrong; the next flow rebuild stops for want of its inputs, or starts from an older run whose zone shares are not the published ones, and a build after that stops for files no table reads.

Order: `planning/backlog.md`, move 48. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 61, 62. It waits on no move, and no move waits on it unless the owner answers so at that move's gate: move 47, if the flow tables change now, or move 44, if batch 56 rebuilds the stations file and the fit there, then needs batch 61 first. It shares `CLAUDE.md` with moves 25, 44, 45 and 47, and whichever merges second brings main in.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 48, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 61: the shipped province run and its fit made again

**Why here:** #370: the full province run behind the shipped fit, `042b51cc4a`, was removed with the worktree it was built in. The key worked out on 2026-12-22 from today's code and the cached inputs' names is still `042b51cc4a`, so a rerun of `scripts/wb_province.R 4` (14.6 min the first time) should land on it, as long as no file the key hashes changes first (#334's wording edits are such a change and stay out). The fit directory went with the run, which the issue did not list: a flow rebuild also needs `fits.rds`, `aet_winner.txt`, `pooled_variant.txt`, `shape_daily.rds` and `output/`, and the diagnostics and article bundles read `cv_aet-cfu.rds`. No scoring file has changed since, so the scoring chain is run again (about 12 min with the daily shape) and held to the published `fits.rds`; copying the held one back would prove nothing about the run.

The run is made in a directory of its own, after the software versions are compared with those the refit's archive records (the key hashes file names and code, not the database's polygons or the software). Before anything moves, `scripts/wb_refit_accept.R --run` holds `sample/`, `upstream/` and the rasters to the older run and to move 16's cached shares, and a new script holds every group's sample, the fit and `output/` to the published ones. `identical()` is expected; a difference within 1e-9 relative is attributed and reported; the chain's tracked reports should come back byte-identical.

Then it moves into the main checkout in one step with the older run's move, once nothing is found running against `data/wb`, because the scripts stop when they find two complete runs. The older run, `768876badf`, is set aside and never deleted: the temperature baseline's frame and the catchment tree are checked on it, and the scripts that need it stop, fail or build on the wrong run once the shipped one is in its place. So the batch tries once, and writes in `CLAUDE.md`, how such a script is pointed at the set-aside run, with no edit to `scripts/segment_traits_lib.R`. The monthly and daily segment tables are not made again here: the next flow rebuild makes both. `CLAUDE.md` says what each place holds, and its rule on removing a worktree names province runs and built trees as well as run logs.

**Touches:** `CLAUDE.md`, `research/water_balance_method.md` (its line on which reruns reproduced), and a new `scripts/wb_run_published.R` with its report under the checks folder (named at the plan gate); only if a rerun moves them, `data/checks/wb_output_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt` and the validation report of each variant

**Decided at the gate:** none expected, since each step has a published value to meet. A sample, a coefficient or an output value further from the published one than 1e-9 relative goes to the owner with its size, before anything is moved into the main checkout.

| issue | title |
|---|---|
| #370 | The shipped province run (042b51cc4a) has to be made again before the next flow rebuild |

## Batch 62: the discharge build's code check

**Why here:** #368: the discharge build stops when a file under `R/` or `scripts/` has changed since a segment table's commit, but for those on the list in `scripts/discharge_publish_own.R`, which the work since the zone adjustment candidates was not added to. Measured on 2026-12-22 at 01ae2839: 37 files, the same for the monthly and the daily table, and none is sourced by the three table scripts or what they source, nor holds a function they call, directly or through another function under `R/`. The batch repeats that trace on the tree it is built on, since the open moves and PR #337 add scripts of their own, reads by eye what a trace cannot see (a function called by a built name, code run when the package loads), and adds the files that pass, batch 61's new script among them, grouped by the work they belong to; a file that fails stays off. The plan decides how a new script that is neither reached nor listed is caught before a build. As a test that fails, it would turn PR #337 and moves 23, 44, 45 and 47 red once they bring main in, since each adds scripts and none lists `scripts/discharge_publish_own.R` among its files; so it reports without failing, or the batch adds the line to each open move's umbrella and Touches. The tables were removed with the run, so the next flow rebuild makes them again whatever the list says; the list then decides whether a later change to an unrelated file stops the build after it.

**Touches:** `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`

**Decided at the gate:** none for the owner.

| issue | title |
|---|---|
| #368 | The discharge build's code check stops on 37 files no segment table is known to read |
~~~~

## Edits to the members' bodies

Each to a file, revised, then `gh issue edit --body-file`; nothing already there is removed but for the one sentence of #368 that is now answered.

**#370**, a section after "What is still held":

> ## Measured on 2026-12-22 (the backlog pass, #369)
>
> - The key worked out from today's code (at 01ae2839) and the cached inputs' names is `042b51cc4a`, so a rerun should land on it while no file the key hashes changes (#334's edits would change it).
> - The fit directory went with the run: a flow rebuild also needs `fits.rds` (published), `aet_winner.txt`, `pooled_variant.txt`, `shape_daily.rds` and `output/`. Copies of what the tables read are held; the other variants' scores and the segment tables are not. No scoring file has changed since the fit was made.
> - `wb_key_dir()` stops when it finds two complete runs under `data/wb`, so setting `768876badf` aside and moving this run in is one step. `768876badf` is kept: the temperature baseline's frame and the catchment tree are checked on it.

and one checkbox: `- [ ] Bring the fit directory back too, and hold it and its output to the published fit and watershed parts.` and `- [ ] Say in CLAUDE.md how a script that needs 768876badf is pointed at it once it is set aside.`

**#368**, in place of its last paragraph's first sentence ("Not checked here: whether any of the 37 is in fact read by a table script."):

> Traced on 2026-12-22 at 01ae2839 (the backlog pass, #369): none of the 37 is sourced by the three table scripts or what they source, nor holds a function they call, directly or through another function under `R/`; `R/wet_station_daily.R` and `R/wet_station_list.R` are not reached. A trace cannot see a function called by a built name, or code run when the package loads. The segment tables were removed with the province run (#370), so the next flow rebuild makes them again whatever this list says.

## Patch to `planning/backlog.md`

Made against 01ae2839. `#9001` stands for the umbrella's number. Extract the lines between the fences to a file and `git apply` it.

~~~~diff
diff --git a/planning/backlog.md b/planning/backlog.md
--- a/planning/backlog.md
+++ b/planning/backlog.md
@@ -250,6 +250,19 @@ segments the lookup has no row for and on side-channel codes, which bear on #361
 knowledge's low-flow work that reads the catalogue internals is closed, its script in place · re-listed before writing
 (2026-12-22 UTC): the same 42 issues open, PR #337 not merged · #365
 
+**Verified:** 2026-12-22 against 45 open issues · **Produced by:** a read of every open issue the file did not place
+(#368, filed by the last pass's review; #370, filed while move 47 was planned) and their comments · each premise measured
+at 01ae2839 (#368: 37 files outside `publish_own` have changed since both table reports' commits, and none of them is sourced
+by `scripts/segment_output.R`, `scripts/wb_output.R`, `scripts/segment_daily_output.R` or what those source, nor holds a
+function they call, directly or through another function under `R/`; #370: the run key worked out from today's code and the
+cached inputs' names is `042b51cc4a`, no scoring file has changed since the fit was made, and what was removed with the run
+is its whole directory, the fit's `output/`, `segment/` and `segment_daily/` included, while the published `fits.rds` and a
+copy of `aet_winner.txt`, `shape_daily.rds` and the shipped variant's held-out files are held) · the open moves: move 47 is planned
+and parked with its forks before the owner; PR #337 (#325) is open and now conflicts with main, so moves 44 and 45 still
+wait on it; move 25 is claimed and building · the singles that wait on something outside this file: nothing they wait on has
+moved · the research check (the seven files the last passes settled, flagged by words alone: no issue) · open issues and pull
+requests across the organisation on the discharge build and the province run: none bears on either issue · #369
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
 A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
@@ -315,6 +328,7 @@ counts them): run `/backlog-sweep` again, the backlog is not finished.
 | - [ ] 45 | #342 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 34, 37, 38, 40, 41, 42, 44, 46, 47 | fable then opus |
 | - [x] 46 | #353 | 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/362 | G | 38 | fable then opus |
 | - [ ] 47 | #366 | 59, 60: the catchment tree's manifest and catalogue checks exported, segment area on double-line rivers (2 issues) | open | N | — | opus |
+| - [ ] 48 | #9001 | 61, 62: the shipped province run and its fit made again, the discharge build's code check (2 issues) | open | S | — | opus |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
 (labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.
@@ -383,6 +397,8 @@ Tracks are separate efforts, not moves: the cross-repo provenance track, whose w
 | 58 | #353 | the baseline frame's gauges off their own line, and the Nadina River logger's stream: #351, #348 | 2 | the owner's: the three gauges kept on the river's polygon, reassigned or dropped, with a margin for "a score moves"; a frame change landing before or after the catchment tree's next upload; the logger's stream from the holder's published sheet, a question to the holder only on the owner's word for its wording, and #348 closed or kept if neither settles it; a dated amendment to the logger pool's rule for both | — | both correct what move 38's logger pool rule holds fixed (the gauge frame and the series' files), so one amendment and one rerun serve them, before move 45 scores on the frame and the logger pool |
 | 59 | #366 | the catchment tree's manifest and the catalogue checks, exported: #363 | 1 | the owner's, since another repository reads them: the manifest URL and both helpers exported as they are (a promise only a deprecation undoes), a way for `wet_catalog()` to name the tree, or all three left internal and said so (undone by exporting later); and, since both files are in the published trees' build checks, landing before each tree's next BUILD or rerunning it | — | three internals an outside reader reaches through `wet:::`, all in the catalogue and catchment reader files |
 | 60 | #366 | segment area on double-line rivers: #364 | 1 | the owner's, once the count is in: the area such a segment takes (from its own codes, from the main-flow tree, or the lookup as it stands, documented); a rebuild of the catchment tree (and of the air tree if the shared lib changes) and of the discharge segment tables, each overwriting a published tree in place and rerunning what reads it, in this move or its own issue; a change to the baseline's frame, which amends the logger pool's registered rule; a lookup defect reported to the fwapg fork | — | one province-wide read of the lookup's river polygons against each segment's own codes serves every reader of the lookup (the catchment tree, the monthly and daily segment tables, the snap and the logger sites), before batch 56 sets the snap's rule and before move 45 scores on the frame |
+| 61 | #9001 | the shipped province run and its fit made again: #370 | 1 | none expected: the key, the samples and the fit each have a published value to meet; the owner's only if one differs | — | the next flow rebuild, a group rebuild from the full run and any refit that keeps the shipped inputs start from this run, and it is on no machine |
+| 62 | #9001 | the discharge build's code check: #368 | 1 | — | likely | the next flow rebuild's other prerequisite: once the tables are made again, the list decides whether a later change to an unrelated file stops the build |
 
 ### 1. Province inputs and run comparison
 
@@ -1483,6 +1499,75 @@ the reruns a republish needs, or as its own issue; for the catchment tree, which
 the frame is rebuilt first; a frame change, with the reruns and the amendment to the logger pool's rule it needs; a lookup
 defect reported to the fwapg fork.
 
+### 61. The shipped province run and its fit made again
+
+- [ ] Carried by move 48, #9001
+
+#370: the full province run behind the shipped fit, `042b51cc4a`, was built in a worktree that was removed before the run was
+moved into the main checkout, so it is on no machine; `data/wb/` where the full runs are kept holds `768876badf`, whose zone
+shares are not the published ones. Measured for this pass: the key worked out from today's code and the cached inputs' names
+is `042b51cc4a`, so a rerun of `scripts/wb_province.R 4` should land on it (14.6 min the first time), as long as no file the
+key hashes changes first: #334's wording edits are such a change and stay out. More was lost than the issue lists. The fit
+directory went with the run, so a flow rebuild also needs `fits.rds`, `aet_winner.txt`, `pooled_variant.txt` and
+`shape_daily.rds`, then `output/`, which `scripts/wb_output.R` makes from the run's upstream means in about 4 min; the
+diagnostics and the article bundles read `cv_aet-cfu.rds` too. No scoring file has changed since the fit was made, and
+`pooled_variant.txt` is held with the older run's fit, so the scoring chain is run again (two passes, about 11 min, and the
+daily shape, 1 min) and held to the published `fits.rds`: copying the held `fits.rds` back would prove nothing about the run.
+
+The batch makes the run in a directory of its own, after comparing the R, terra, GDAL and sf versions with those the refit's
+archive records, since the key hashes file names and code, not the database's polygons or the software. It then checks, before
+anything moves: `scripts/wb_refit_accept.R --run`, which holds `sample/`, `upstream/` and the run's rasters to the older run
+in every column but the zone shares, and those to move 16's cached shares (still held); and a new script for what no check
+does yet, every group's sample against the published `fit/` samples, the fit against the published `fits.rds` by content, and
+`output/` against the published watershed parts. `identical()` is expected; a difference within 1e-9 relative, the bar
+`scripts/segment_group.R` uses, is attributed and reported. The chain's tracked reports carry no commit, so each should come
+back byte-identical. `data/checks/wb_province_run.txt` stays as the first run's log.
+
+Then the run moves into the main checkout in one step with the older run's move, once nothing is found running against
+`data/wb`: every script that finds the run by `wb_key_dir()` or `trait_run_dir()` stops when there are two complete ones, so
+`768876badf` goes one directory deeper, as earlier runs did. It is set aside, never deleted: the temperature baseline's frame
+and the catchment tree are checked on it. After the move the logger scoring, the off-line gauge check and the catchment
+build stop or fail where they find the shipped run in its place, and `scripts/temp_baseline_traits.R` would build a frame on
+the shipped run without a word, so the batch tries once, and writes in `CLAUDE.md`, how such a script is pointed at the
+set-aside run (a checkout whose own `data/wb` links that run alone), with no edit to `scripts/segment_traits_lib.R`, which
+would stale both trees. The monthly and daily segment tables are not made again here: a rerun writes a new commit into the
+two reports the publish and the article bundles are held to, the daily one takes 39 GB and over two hours, and the next flow
+rebuild makes both. `CLAUDE.md` says what each place holds, and its rule on removing a worktree, which names run logs only,
+names the runs under `data/wb` and built trees under `data/publish` too: this is the second time a removed worktree took what
+the record cites. Two open moves need this batch first only if the owner answers so at their gates: move 47, if the flow
+tables change now, and move 44, if batch 56 rebuilds the stations file and the fit in that move. Filed while planning move
+47, so it joins a move other than that one. Members: #370.
+
+**Touches:** `CLAUDE.md`, `research/water_balance_method.md` (its line on which reruns reproduced), and a new `scripts/wb_run_published.R` with its report under the checks folder (named at the plan gate); only if a rerun moves them, `data/checks/wb_output_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt` and the validation report of each variant
+
+Gate: none expected, since each step has a published value to meet. A sample, a coefficient or an output value further
+from the published one than 1e-9 relative goes to the owner with its size, before anything is moved into the main checkout.
+
+### 62. The discharge build's code check
+
+- [ ] Carried by move 48, #9001
+
+#368: `scripts/discharge_publish.R` stops when a file under `R/` or `scripts/` has changed since a segment table's commit, but
+for those on `publish_own` (`scripts/discharge_publish_own.R`), a list last extended for the zone adjustment
+candidates, with the work since not added.
+`scripts/segment_daily_output.R` holds the monthly table to the same list. Measured for this pass at 01ae2839: 37 files, the
+same for both tables, and none is sourced by the three table scripts or what they source, nor holds a function they call,
+directly or through another function under `R/`, `R/wet_station_daily.R` and `R/wet_station_list.R` included. The batch
+repeats that trace on the tree it is built on, since the open moves and PR #337 add scripts of their own, reads by eye what a
+trace cannot see (a function called by a built name, code run when the package loads), and adds the files that pass, grouped
+by the work they belong to, batch 61's new script among them. A file that fails stays off the list. The list falls behind
+each time a script is added, so the plan decides how that is caught before a build: a check that derives the tables' reach
+from their `source()` calls, as the air and catchment trees' tests derive their code lists, and names each file neither
+reached nor listed. As a test that fails, it would turn PR #337 and moves 23, 44, 45 and 47 red once they bring main in,
+since each adds scripts and none lists the list among its files; so it reports without failing, or the batch adds the line to
+each open move's umbrella and Touches. The tables themselves were removed with the run
+(batch 61), so the next flow rebuild makes them again whatever the list says; the list then decides whether a later change to
+an unrelated file stops the build after it. Filed by the last pass's review, which no move carries. Members: #368.
+
+**Touches:** `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`
+
+Gate: none for the owner.
+
 ## Singles
 
 - #14: transboundary flow; no shared cost with any batch.
@@ -1518,7 +1603,7 @@ defect reported to the fwapg fork.
   with no deliverable of its own yet. It can join move 23 as a second network model scored on the same holdout.
 - #334: the zone-share wording and the `zp<k>` documentation. Each edit changes a hashed file (the province run key, the
   scoring md5), so it rides the next province run and rescore, with #76's refit on a newer HYDAT release (ECCC serves
-  2026-10-19), which no move plans yet.
+  2026-10-19), which no move plans yet. It does not ride move 48's rerun, which has to keep the shipped key, `042b51cc4a`.
 
 ## Closed and transferred
 
~~~~
