# Progress — Backlog move 48: The shipped province run and its fit made again, and the discharge build's code check (#371)

## Session 2026-12-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `371-backlog-move-48-the-shipped-province-run` off origin/main
- Scaffolded PWF baseline from issue #371 with the drafted phases
- Next: parked 2026-12-23; paste the block under ## Session 2026-12-24 (UTC), the build

- Resumed: main had moved by move 47 (#366, v0.14.0), merged at 1e12af71 with no conflict. Of the plan's files it touched `R/wet_segment_monthly.R` (documentation), `CLAUDE.md` and `NEWS.md`; no phase changes. No answers in the issue body, and the plan has no open decisions.

### Phase 1 (#370), so far

- Members re-check: FREE #370. Branch pushed; a worktree made where the full runs' inputs are, clean at 1e12af71, its own `data/wb/` holding only `stations_20260717.rds` (md5 e0f7d84a…), the inputs linked.
- Preflight: room on disk for the run; `768876badf` complete (43 GB) with `pooled_variant.txt` md5 994d6a7e… and no `aet_decision.txt`; move 16's caches present (`dist_41251c5931.tif`, 236 samples under `98058241c3/`); nothing holding a file under `data/wb`. Held copies: `fits.rds` 38ae17b5…, `aet_winner.txt` afafcd4e…, `cv_aet-cfu.rds` a0b4218f…, `cv_shape_daily.rds` 48f9314e…, `shape_daily.rds` d77ea28c….
- Software: R 4.5.2, terra 1.9.46, GDAL 3.8.5, sf 1.1.2, all as the refit's; PROJ 9.5.1, GEOS 3.13.0, and in the database PostgreSQL 17.5, PostGIS 3.5.2 with GEOS 3.9.0 and PROJ 7.2.1. 3,245,453 fundamental watersheds; both PCIC runs loaded.
- HYDAT 20260717 was no longer in the cache on that machine, which the plan had taken as there. Copied in from another machine's cache, its md5 (0a1c4070…) equal to the backup's `.md5`.
- The key, from the script's own input and key lines alone, before anything was written: `042b51cc4a`.
- The province run was started before `scripts/wb_run_published.R` was committed, not after as planned, so the two overlapped: the script is in no list the key hashes, and it was committed (0031f8b8) before any result was read.
- The rest of the chain runs from one script, started by the province run's `EXIT=0`: `wb_refit_accept.R --run` beside pass A, the ten `wb_validate.R` variants five at a time in each pass, and the last four scripts (`wb_refit_accept.R`, `wb_shape_daily.R`, `wb_share_donor.R`, `wb_output.R`) side by side. The plan had them one after another; each writes only its own files, and `fits.rds` is written for the shipped AET alone.
- Which scripts need the set-aside run, read from the code: the temperature baseline's (`temp_baseline_traits.R`, `temp_baseline_loggers.R`, `temp_baseline_own_line.R`), whose frame names `768876badf`: the last two stop on another run, the first does not, and would build another frame and rewrite its report; `segment_traits.R`, whose report is named for the run it finds; `wb_zone_candidates.R`, which holds its run to `768876badf`; `wb_share_snow.R`, the record of the fit before blending; `wb_gate_score.R`, which reads its scores through `wb_key_dir()`; and `wb_refit_accept.R` and `wb_refit_accept.R --changes`, which take the old run as an argument, so a set-aside path serves them as it is.
- The chain was started once before the run had finished, because the wait tested a command's exit status and not what it printed. It refused at its own first check (no `EXIT=0` in the run's log) and wrote nothing; the wait now tests the text.

- **The run** (05:08 to 05:33 UTC, 4 workers): `042b51cc4a`, 246 groups sampled, every basin accumulated. Held to the older run and move 16's shares by `wb_refit_accept.R --run`: shares identical to move 16's (largest difference 0), a row's zone sums within 3.64e-12 of the older run's, `zone_dist.tif` identical, every other value as the rule asks. These are the refit's own figures.
- **The chain** (05:33 to 05:44 UTC, at 56b3e634): pooled test `none`, AET `cfu`. Of the 17 tracked reports it wrote, 16 are byte-identical to their committed copies; the other is `wb_refit_accept_20260717.txt`, whose one changed line is its code commit; that copy was restored, not committed.
- **Against what is published** (`data/checks/wb_run_published_20260717.txt`): identical. 246 samples, `fits.rds` (same md5), the 24 basins' 41,904,356 published rows, and the four copies kept from the lost fit (same md5 each); 271 published files matched the manifest before and after.
- **The move:** nothing held a file under the main checkout's `data/wb`, and no build was running there. In one command `768876badf` went to `_pre266/` (592 files before and after), the new run into its place (319 files before and after) and the logs to `data/logs/371/`. From the main checkout `wb_key_dir()` names `data/wb/042b51cc4a`.
- **The set-aside run, tried once:** `scripts/wb_share_snow.R`, the cheapest that writes only a report, needs no database and stops on the shipped run. From a detached worktree with the data subdirectories linked one by one and `data/wb/` holding links to the set-aside run, the stations file and `_pre16` (which this script reads too), `wb_key_dir()` found `768876badf` and the report came out byte-identical, with no script edited. No issue to file. The worktree is gone; both runs were counted whole after.
- **Docs:** `CLAUDE.md` (what each place holds, how to point a script at a set-aside run, the worktree rule, the new script), the #76 bullet in `research/water_balance_method.md`, and the `NEWS.md` bullet under a development heading.

### Phase 2 (#368)

- Members re-check: FREE #368. Files changed since each table's commit (87aa0663, fd6df743) and not on the list: 41, the same for both: the backlog pass's 37, the two of #364 that merged with move 47, and this branch's two.
- The trace by whole file reproduces the backlog pass (four sourced scripts; 21 `R/` files, now 23, since `wet_catalog_tree()` of move 47 names constants in `R/wet_air_daily.R` and `R/wet_segment_traits.R`). It counts functions of `scripts/pcic_routed_lib.R` that no table script calls (`routed_annual()`, `routed_years_dir()`). `walk_reach()` in `tests/testthat/helper-code_walk.R` follows only the functions reached: 19 `R/` files and 7 scripts, none of the 41.
- **Plan corrected:** the listed files the trace reaches are `scripts/discharge_publish_own.R`, `R/wet_segment_monthly.R` and `R/wet_db_load.R` (`wet_dataset_table()`, which splits a dataset ID, called at the top of `scripts/pcic_routed_lib.R` through `wet_timebase()`), not `R/wet_pcic_years.R`, whose function sits in `routed_years_dir()`, which no table script calls.
- By eye: no function in `R/` is called by a built name; the package has no `.onLoad` and its only code run on loading is constants. No fit script reaches a listed file but `scripts/wb_shape_daily.R`, whose `wet_station_daily()` call fills the Chinook comparison in its report and `cv_shape_daily.rds`, not `shape_daily.rds`.
- Review round 1 (six findings, none making the list wrong): the trace passed over a name in a default argument, a script loaded through a variable and a file read as data, and it did not start from the scripts that make the run and the fit. Rebuilt: `walk_uses()` reads defaults and strings, a known loader the trace cannot follow stops it, and the seven scripts behind the run and the fit are a second starting set, whose three listed files are the daily shape's Chinook comparison. The comment on the temperature group, the group count above and the comparison report's scope line were corrected.
- Review round 2 (five findings; four in round 1's rebuilt trace, one a stale line of the plan): some loads still passed unseen, one exception hid the only listed data file, and the warning named files the run and the fit are made by. Every mention of a loader in the 16 scripts traced was listed: `source("scripts/….R")` is the one form they use, so that form is followed and any other use of a known loader's name stops the trace. The listed csv is planted itself, and the warning counts both starting sets.
- Review round 3 (an enumeration: every mention of a function that can load code in the 16 traced scripts and the `R/` files they reach, the 75 listed files by a search that does not use the trace, and every sentence written; five findings, none making the list wrong): round 2's fix had dropped the name after `$`, and the trace still rested on lists of function names. It now also counts any string that is a whole path under `scripts/` or `R/`, whatever is done with it, and its comment names some of what it cannot see. The worktree command, the baseline script that does not stop and the publish date were corrected.
- Review round 4 (an enumeration: 189 cells of how a path is written by how a file is used, 70 forms of calling a function, the 62 files the trace reaches scanned whole for each form it passes, and every sentence of round 3's fixes; two findings, neither making the list wrong): inside the package's own functions the trace still rested on a narrower walk, which missed a quoted name, `wet:::`, `$`, a formula and any path. Scripts and package functions are now read by one rule; a path with `..` is resolved; and what is still not seen (a name or path made at run time, a class's method, code held in a string, another directory or process) is written in its comment, which round 5 completed. No traced file uses one of those forms on a listed file.
- Review round 5 (round 4's set run again on the rebuilt trace: 40 of the 189 cells seen, 95 stopped, 2 file-not-found errors, 52 passed; `walk_uses()` run over 293 files without an error; the same `R/` files reached as by the older walk): two findings, both in the comment on what is not seen, which left out a path in another case, what a script loaded by an unknown loader goes on to use, and an object not made by `name <- value`. The comment now names them; no traced code uses one. That ends the review: every form of the set is seen, stopped or named.
- All 41 listed, in eight groups; none failed. A BUILD would now stop on 0 files from either commit. Tests: a table script or its library sourcing or calling a listed file is caught (planted cases, standing in the test), a library function nothing calls is not; a planted new script is named in a warning and fails nothing.

- Full tests at abf07664: 98 files, 5,783 expectations passed, 0 failed, 5 skipped (the snap tests that need a newer database), 0 warnings.

### Where the build stands (2026-12-24)

- Done: both phases, and the review, five rounds, ended by an enumeration. Next: the archive and the PR.

### Resume into a fresh session

### Resume

```
Continue wet#371 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `371-backlog-move-48-the-shipped-province-run`,
parked 2026-12-23 by `/planning-init wet#371 park review`, branched from origin/main at dcd8142.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[371-backlog-move-48-the-shipped-province-run]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-371 371-backlog-move-48-the-shipped-province-run and cd there
git checkout 371-backlog-move-48-the-shipped-province-run   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/wb_province.R scripts/wb_fit_lib.R scripts/wb_score_md5.R scripts/wb_cv_lib.R scripts/wb_refit_accept.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/wb_refit_accept_rule.R scripts/wb_validate.R scripts/wb_aet_compare.R scripts/wb_pooled_test.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/wb_shape_daily.R scripts/wb_share_donor.R scripts/wb_output.R scripts/segment_group.R scripts/segment_output.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/segment_daily_output.R scripts/pcic_routed_lib.R scripts/discharge_publish.R scripts/discharge_publish_lib.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/discharge_publish_own.R scripts/segment_traits_lib.R scripts/temp_baseline_traits.R scripts/temp_baseline_loggers.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- scripts/temp_baseline_own_line.R scripts/wb_zone_candidates.R scripts/wb_share_snow.R scripts/wb_upstream_identity.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- R/wet_values_compare.R R/wet_segment_monthly.R R/wet_pcic_years.R R/wet_station_daily.R R/wet_station_list.R   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- tests/testthat/test-publish_own.R tests/testthat/helper-code_walk.R CLAUDE.md research/water_balance_method.md NEWS.md   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- data/checks/wb_output_20260717.txt data/checks/wb_validation_20260717.txt data/checks/wb_aet_compare_20260717.txt   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- data/checks/wb_pooled_test_20260717.txt data/checks/wb_shape_daily_20260717.txt data/checks/wb_share_donor_20260717.txt   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- data/checks/wb_refit_accept_20260717.txt data/checks/segment_output_20260717.txt   # plan files that moved on main since the park
git diff --name-only dcd81429b16a312cc6233e1321bb9ee024b13304 origin/main -- data/checks/segment_daily_output_20260717.txt   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-371.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/371 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-23 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-23 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #371 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:371-backlog-move-48-the-shipped-province-run&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/wet/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
