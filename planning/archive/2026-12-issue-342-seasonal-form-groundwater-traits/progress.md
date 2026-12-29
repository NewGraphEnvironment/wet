# Progress — Backlog move 45: The seasonal form, floodplain share and groundwater on the temperature baseline holdout (#342)

## Build session 2026-12-28

- Resumed; merged origin/main at 0eab6001; the owner's six answers (all option a) recorded; #332 dropped from batch 55 (2b80d1b5), floodplains#157 filed
- Phase 1: rule registered 8d7ac6f4; recovery PASS 7370c01a; scores d5cce424: the seasonal form is not taken at the 52 glacier stations (5.2 / 4.6), and gains 15.9 / 15.6 outside, which cannot adopt it; follow-up #401
- Phase 2: candidates tabled f67fff15; rule registered 672d2980; scores: neither measure passes (-0.9 / -0.9, 0.8 / 0.8)
- Both reports byte-identical on a rerun from cache
- #331's and #333's bodies carry their outcomes; #332's its coverage; #342's batch 55 table has #333 alone
- Review round 1 started 2026-12-28 20:21 UTC, two reviewers (`review-round1.md` the seasonal form, `review-round1b.md` the groundwater traits), and the full test suite beside them
- Round 1: ten findings, no verdict changed. The seasonal gain outside the group falls under the margin with two stations' fits out of the training (15.9 to 9.3, or 7.3 with them out of the seasonal form's training alone), so the write-up, #331 and #401 are corrected; `scripts/temp_holdout_sensitivity.R` reports it. The traits run was made again with the parts it read held to the manifest: every number the same
- Round 2: six findings, four inside round 1's fixes; the sensitivity script now makes the published scores again before its own
- Round 3, an enumeration by two reviewers: 795 sentences and messages read against their sources, 134 of plan text skipped, and 106 guards. No verdict and no number in a report changed; two figures in #331's body were corrected
- Round 4, an enumeration of round 3's fixes: 92 rows and the changed guards; wording only. The gain outside the group with one station out at a time was run in review and is in no report: nearly all of its fall comes from 08MH149, the one with 723 observed days (`review-round4.md`)
- Merged origin/main at v0.17.2 (ef726f51): NEWS and the publish own-list resolved by keeping both sides; full suite 1,035 tests, 0 failures
- Next: the verdict, `/planning-archive`, `/gh-pr-push` (`Bump: patch`; the merge marks #331 and #333 done; name the older scripts missing from `scripts/discharge_publish_own.R`), then wait on the checks. After the merge: tell #239 the kriging predicts the three-parameter form's parameters at every station

## Session 2026-12-28

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `342-backlog-move-45-the-seasonal-form-floodp` off origin/main
- Scaffolded PWF baseline from issue #342 with the drafted phases
- Next: parked 2026-12-28; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#342 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `342-backlog-move-45-the-seasonal-form-floodp`,
parked 2026-12-28 by `/planning-init wet#342 park review`, branched from origin/main at 56bc83c.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[342-backlog-move-45-the-seasonal-form-floodp]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-342 342-backlog-move-45-the-seasonal-form-floodp and cd there
git checkout 342-backlog-move-45-the-seasonal-form-floodp   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- scripts/temp_baseline_lib.R scripts/temp_baseline_rule.R scripts/temp_baseline.R scripts/temp_baseline_traits.R   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- scripts/temp_baseline_recover.R scripts/temp_baseline_loggers_rule.R scripts/temp_fill_validate.R scripts/temp_flow_forms.R   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- scripts/temp_flow_lib.R scripts/temp_flow_rule.R scripts/temp_flow_recover.R scripts/temperature_bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- scripts/discharge_publish_own.R R/wet_temp_fill.R R/wet_temp_gsdd.R R/wet_donor_mean.R R/wet_cv_folds.R   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- R/wet_segment_monthly.R R/wet_catalog.R R/wet_station_daily.R R/wet_hydat.R tests/testthat/test-temp_baseline_lib.R   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- tests/testthat/test-temp_flow_rule.R tests/testthat/test-publish_own.R data/checks/temp_baseline.txt   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- data/checks/temp_baseline_frame.txt data/checks/temp_baseline_recover.txt data/checks/temp_flow_20260717.txt   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- data/checks/temp_flow_recover.txt data/checks/temp_flow_inputs_20260717.txt research/station_temperature_fill.md   # plan files that moved on main since the park
git diff --name-only 56bc83c6a86acfff2b2a1371415b504a35eb2c86 origin/main -- research/catchment_traits_segments.md research/README.md planning/backlog.md DESCRIPTION CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-342.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/342 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-28 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-28 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #342 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:342-backlog-move-45-the-seasonal-form-floodp&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:342-backlog-move-45-the-seasonal-form-floodp&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:342-backlog-move-45-the-seasonal-form-floodp&state=open' --jq '.[0].number')" --jq .mergeable_state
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
