# Progress — Backlog move 23: Kriging on the stream network (#239)

## Session 2026-12-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `239-backlog-move-23-kriging-on-the-stream-ne` off origin/main
- Scaffolded PWF baseline from issue #239 with the drafted phases
- Next: parked 2026-12-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#239 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `239-backlog-move-23-kriging-on-the-stream-ne`,
parked 2026-12-29 by `/planning-init wet#239 park review`, branched from origin/main at b8fc19d.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[239-backlog-move-23-kriging-on-the-stream-ne]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-239 239-backlog-move-23-kriging-on-the-stream-ne and cd there
git checkout 239-backlog-move-23-kriging-on-the-stream-ne   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- scripts/temp_kriging_network_lib.R scripts/temp_kriging_network.R scripts/temp_kriging_rule.R scripts/temp_kriging_lib.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- scripts/temp_kriging_recover.R scripts/temp_kriging.R tests/testthat/test-temp_kriging_network_lib.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- tests/testthat/test-temp_kriging_lib.R tests/testthat/test-temp_kriging_rule.R tests/testthat/test-worker_exports.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- tests/testthat/test-temp_seasonal_lib.R data/checks/temp_kriging_network.txt data/checks/temp_kriging_recover.txt   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- data/checks/temp_kriging.txt data/checks/temp_baseline_own_line.txt data/checks/temp_baseline.txt   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- data/checks/temp_baseline_frame.txt data/checks/temp_baseline_recover.txt scripts/temp_baseline.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- scripts/temp_baseline_lib.R scripts/temp_baseline_rule.R scripts/temp_baseline_recover.R scripts/temp_fill_validate.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- scripts/temp_seasonal_lib.R scripts/temp_seasonal_rule.R scripts/temperature_bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- scripts/segment_depth.R scripts/segment_lut_area.R R/wet_temp_fill.R R/wet_temp_gsdd.R R/wet_donor_mean.R R/wet_cv_folds.R   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- research/station_temperature_fill.md research/temperature_network_model.md research/README.md CLAUDE.md DESCRIPTION NEWS.md   # plan files that moved on main since the park
git diff --name-only b8fc19d0308f4298fa909fb2da47d1a0e85bcff5 origin/main -- planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-239.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/239 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-29 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-29 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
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
hand. After /gh-pr-push, check the PR body says Closes #239 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:239-backlog-move-23-kriging-on-the-stream-ne&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:239-backlog-move-23-kriging-on-the-stream-ne&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:239-backlog-move-23-kriging-on-the-stream-ne&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/wet/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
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

## Resumed 2026-12-29

- Nothing had moved on main since the park; the member re-check for batch 25 read `FREE #223`; the plan held no open decision
- Phase 1 code and tests written; the first full network build started 17:22 UTC
- Network built 2026-12-29 18:09 UTC, key 8ea7af67e2; the second from-scratch build is running under a scratch data root, log `network_build_2.log`. When it ends: compare `network.rds` (`stations`, `total`, `connected` identical), then tick the build's checkbox and commit the report
- Review rounds so far (branch mode, files `review-round1.md`, `1b`, `2`, `2b`, `3`): round 2 found two defects inside round 1's fixes and round 3 one more, so the loop ends by enumeration. Round 3 enumerated 128 guards and 149 sentences and left four findings, **not fixed yet**:
  1. `tkg_predict()`: fit from several starts (SSN2's own, `tkg_start()`'s, and a few fixed ranges), keep the highest likelihood, count disagreements in both reports; the starts go in the rule. Time it, since it multiplies the recovery's hours
  2. `tkg_beside()`: compare at the printed decimal and say "equals" on a tie
  3. a station-year with no kriging GSDD: read the cost line on station-years both pools have; say in the scores table which station-years the kriging's rows use; print `left_out` under the end-to-end table
  4. `scripts/temp_kriging_recover.R`: `tkg_code_same(code)` after the workers' check, before any job
- Then: tests, commit, a round 4 on those fixes, the pilot (`WET_KRIGING_PILOT=20 WET_WORKERS=5`), the set count, the rule's header, the registering commit, `tkg_rule_commit`, the recovery
- Owed before a push: the private-reference check on 7116a6f4 and later commits (GitHub's rate limit stopped it)
- The second from-scratch build ended 2026-12-29 18:22 UTC: every field of `network.rds` is `identical()` to the first's (station table, both matrices, the md5 of each distance matrix), the report is the same bytes, and a rerun from the cache writes them again
- Round 3's four findings fixed: `tkg_predict()` keeps the best of four starts (`tkg_starts` in the rule), a tie reads "equals", the kriging's rows and what is beside them are read on the station-years it has in both pools, and the recovery checks its code before any job
- Round 4 (`review-round4.md`): three sentences false in rare states, no bug; all fixed
- 2026-12-30: the pilot ended (7.8 hours on a busy machine). Line 3 is reachable, line 2 is not on any rung of the plan's ladder, so the work stops at the question under `## Open decisions` in `task_plan.md`. Not registered, nothing real scored
- 2026-12-29 (Vancouver): the owner chose the exact leak check for PASS line 2. Built: `tkg_weights()`, `tkg_leak_expected()`, the rule's lines and set counts (50 / 200 / 50) and its registering header. The weights give SSN2's prediction within 1e-14 of theta's spread, on its bundled network and on the real one, once the nugget is held to SSN2's least (1e-4 of the sill)
- Next: round 5 of the review with a two-set trial beside it, the registering commit (rule and test alone), `tkg_rule_commit`, then the recovery
- Round 5 (`review-round5.md`, an enumeration of 74): no wrong number; three sentences, two of them the rule's. Fixed: the rule says what had been seen of line 2's statistic, and a leak through the fitted covariance alone is now tested exactly (`tkg_blind()`, at every leak-free refit) in place of the claim that line 1's simulated z covers it
- A two-set trial of the recovery ended without error: 18, 13 and 6 minutes a set of A, B and C, so the registered 50 / 200 / 50 take about 11 hours on 6 processes
- Round 6 (`review-round6.md`, 38 items): no bug; two sentences of the rule made exact. `tkg_blind()` now moves each left-out theta by an amount of its own, so a predictor that reads only their differences is caught too
- The blindness check on the real network, under the pilot's seed: all 291 leak-free refits (97 stations, three theta) identical. That run was stopped after it, its sets not needed
- The rule registered at c8a2739d. Next: the recovery (`recover_1.log`), its report committed before anything real is scored
- 2026-12-31: the recovery ended after 32.7 hours on a busy machine, PASS on its three lines, no fit failed (`recover_1.log`); a rerun from its cache writes the same bytes. Committed before any real station was scored
- 2026-12-31: the real scores, two runs the same bytes (`score_1.log`, `score_2_cached.log`): the kriging 289.8 blocked and 296.9 leak-free against the regression's 293.9 and 298.0. Next: Phase 5
- Phase 5: the documents, #223's body, and the three split issues #411 (the logger sites), #412 (an object per region) and #413 (the article). The alignment check finds its five sentences
- Validation 2026-12-31: 114 test files, 0 failures, 5 skips (`fwa_indexpoint()` is newer than the database); `R CMD check` OK; no lint added in the package's own files. Next: round 7 over the branch, the verdict, the archive, the pull request
- Round 7 (`review-round7.md`, an enumeration of 94 statements): no code defect, wrong number or stale report; nine findings in the prose, #411's body among them, all fixed. The one that matters: the gauges are not far apart, the holdout hides the near ones
- Round 8 (`review-round8.md`, 51 statements): no wrong number; two copies of round 7's correction not reached. Every copy then listed by a search of the repository for kriging, #223 and what neighbours are worth, and the five that needed it changed
- The review verdict is written (`review-verdict.md`). Next: `/planning-archive`, then `/gh-pr-push` (body with `Closes #239` outside a code span, and `Closes #223`), then the checks; after the merge, tick "Kriging on the network" in #214
