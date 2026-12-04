# Progress — Backlog sweep 2026-12-03 (#275)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `275-backlog-sweep-2026-12-03` off origin/main
- Scaffolded PWF baseline from issue #275 with the drafted phases
- Next: parked 2026-12-03; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#275 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `275-backlog-sweep-2026-12-03`,
parked 2026-12-04 by `/planning-init wet#275 park review`, branched from origin/main at 7af3553.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[275-backlog-sweep-2026-12-03]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-275 275-backlog-sweep-2026-12-03 and cd there
git checkout 275-backlog-sweep-2026-12-03   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- planning/backlog.md planning/active/backlog_draft.md planning/active/umbrella_33.md planning/active/findings.md   # plan files that moved on main since the park
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- planning/active/task_plan.md planning/active/progress.md R/wet_db_load.R R/wet_segment_monthly.R R/wet_catalog.R   # plan files that moved on main since the park
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- tests/testthat/test-wet_db_load.R tests/testthat/test-wet_station_daily.R scripts/temp_baseline_lib.R   # plan files that moved on main since the park
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- scripts/temp_baseline_traits.R scripts/temp_baseline.R scripts/temp_baseline_recover.R scripts/temp_fill_parity.R   # plan files that moved on main since the park
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- scripts/temperature_bayesian_alignment_check.R scripts/air_publish_lib.R scripts/discharge_publish_own.R   # plan files that moved on main since the park
git diff --name-only 7af355302c3f02e5198458e4a4b897c880de02ee origin/main -- data/checks/air_publish_2025.txt research/runoff_prior_art.md research/water_balance_method.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/275 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-04 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2026-12-04 (resume and build)

- Resumed in worktree wet-275; merged origin/main (move 20's PR #278 had merged). Only `planning/backlog.md` and `scripts/temperature_bayesian_alignment_check.R` moved among the plan's files: the draft took main's tick of move 20; batch 36 already lists the check
- Phase 1: frozen set from findings, step 5 re-list (`GO-CLOSED` #222, #224, #236, #247 written as closed since the report; `GO-NEW` #279 left for the next pass), coverage 45/45, public scan clean after one false positive was reworded (7eaa12f)
- Phase 2: filed move 33's umbrella as #280; edited #242 (batch 30 gains #277) and #269 (batch 36 gains #276), `members_check.sh --list` reads each under its batch; corrected #274's and #277's bodies; tick check clean, `lanes` move 33 FREE against all, model check clean; no closures; committed the backlog alone (90ed163)
- Phase 3: `/code-check branch`, three rounds (5, 1 inside round 1's fix, 3 in round 3's enumeration of 72 claims), every finding fixed (12c6a2f, 2e1dab9, 684e63e); verdict: enumeration, reviewed 684e63e
- Next: `/planning-archive`, `/gh-pr-push`
