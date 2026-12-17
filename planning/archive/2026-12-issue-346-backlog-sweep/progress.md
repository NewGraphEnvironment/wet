# Progress — Backlog sweep 2026-12-16 (#346)

## Session 2026-12-16

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `346-backlog-sweep-2026-12-16` off origin/main
- Scaffolded PWF baseline from issue #346 with the drafted phases
- Next: parked 2026-12-16; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#346 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `346-backlog-sweep-2026-12-16`,
parked 2026-12-16 by `/planning-init wet#346 park review`, branched from origin/main at 33f396e.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[346-backlog-sweep-2026-12-16]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-346 346-backlog-sweep-2026-12-16 and cd there
git checkout 346-backlog-sweep-2026-12-16   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 33f396ea5058644fdb4efbc25ec8a7b6885008ba origin/main -- planning/backlog.md research/discharge_publish.md R/wet_station_daily.R R/wet_station_snap.R man/wet_station_daily.Rd   # plan files that moved on main since the park
git diff --name-only 33f396ea5058644fdb4efbc25ec8a7b6885008ba origin/main -- man/wet_station_snap.Rd tests/testthat/test-wet_station_daily.R tests/testthat/test-wet_station_snap.R R/wet_temp_daily.R   # plan files that moved on main since the park
git diff --name-only 33f396ea5058644fdb4efbc25ec8a7b6885008ba origin/main -- scripts/departure_donors.R scripts/station_snap_sweep.R research/station_flow_departure.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/346 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-16 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-16 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #346 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-17
- Resumed; merged origin/main (move 37's merge, v0.13.2); only `planning/backlog.md` (move 37's tick) and `CLAUDE.md` (station count, baseline caches) moved among the plan's files, neither changing the draft
- Owner's go: the resume instruction. Step 5 re-list: #276, #294, #312 closed since the report (PR #340); written as closed
- Pass written to `planning/backlog.md`; #341 and #308 bodies edited; checks clean at the build (coverage, scan, members, tick, lanes, model); review round 4 then added one `CLASH`, moves 23 and 44, ordered through move 45
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push`
- `/code-check branch`: five rounds (findings 1, 2, 2, 3, 1; round 3's inside round 2's fix), ended by round 5's enumeration of 123 sentences and fact copies; every finding fixed in the file, in #341's body or here
