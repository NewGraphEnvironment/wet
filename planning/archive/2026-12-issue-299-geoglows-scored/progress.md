# Progress — Backlog move 40: GEOGLOWS scored at the gauges, the terra wording and the prior-art re-read (#299)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `299-backlog-move-40-geoglows-scored-at-the-g` off origin/main
- Scaffolded PWF baseline from issue #299 with the drafted phases
- Next: parked 2026-12-19; paste the block under ## Phase 1 and the code of Phases 2 and 3, 2026-12-19

- Resumed; nothing the plan names had moved on main. Bundle copied and held, stores probed, zstd proved on a synthetic store, guards seen to stop, the script rehearsed on made-up flow; terra re-measured.
- Next: a review of the scoring code before any discharge is read (the branch review's round 1), then the run.

## Phases 2 to 5, 2026-12-19

- The scoring code reviewed before any discharge was read (round 1, clean), then run twice; the report is byte-identical across the pair.
- Commits: 1b5b9554 (the code and tests), e494d550 (a comment), 717bf352 (the report), 6db839ac (the research files, CLAUDE.md, NEWS), 0e9bb02a (round 2's fixes), e5759990 (the report rebuilt for its code-commit line).
- Branch review: round 1 clean, round 2 six findings, all fixed, none inside an earlier fix; round 3 five findings, three inside round 2's fixes, all fixed in every copy of the fact; round 4 one finding, not inside a fix, and the walk of the repeated facts in `findings.md` (37 of them) ends the review.
- #355 filed for the coverage report's stale GEOGLOWS line.
- Next: the branch review's remaining rounds, the archive, the PR.

### Resume into a fresh session

### Resume

```
Continue wet#299 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `299-backlog-move-40-geoglows-scored-at-the-g`,
parked 2026-12-19 by `/planning-init wet#299 park review`, branched from origin/main at 56c7ec5.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[299-backlog-move-40-geoglows-scored-at-the-g]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-299 299-backlog-move-40-geoglows-scored-at-the-g and cd there
git checkout 299-backlog-move-40-geoglows-scored-at-the-g   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- planning/archive/2026-12-issue-267-geoglows-crosswalk/task_plan.md   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- planning/archive/2026-12-issue-267-geoglows-crosswalk/review-round15.md planning/backlog.md scripts/runoff_products_rule.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/runoff_products_compare.R scripts/geoglows_crosswalk.R scripts/wb_fit_lib.R scripts/wb_cv_lib.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/wb_score_md5.R scripts/pcic_coverage.R inst/vignette-data/monthly_values.rds   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- data/checks/geoglows_crosswalk_20260717.txt data/checks/runoff_products_compare_20260717.txt   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- data/checks/pcic_coverage_20260717.txt tests/testthat/test-runoff_products_rule.R research/runoff_products.md   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- research/runoff_prior_art.md research/README.md research/pcic_scenarios.md research/water_balance_method.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-299.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/299 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-19 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-19 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #299 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:299-backlog-move-40-geoglows-scored-at-the-g&state=open' --jq '.[0].number')" --jq .mergeable_state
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
