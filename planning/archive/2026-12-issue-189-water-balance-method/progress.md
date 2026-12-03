# Progress — Backlog move 12: Research files around the current state (#189)

## Session 2026-12-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `189-backlog-move-12-research-files-around-th` off origin/main
- Scaffolded PWF baseline from issue #189 with the drafted phases
- Plan review ran (review-plan.md), findings folded; next: parked 2026-12-02, paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#189 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `189-backlog-move-12-research-files-around-th`,
parked 2026-12-03 by `/planning-init wet#189 park review`, branched from origin/main at 1afc90d.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[189-backlog-move-12-research-files-around-th]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-189 189-backlog-move-12-research-files-around-th and cd there
git checkout 189-backlog-move-12-research-files-around-th   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- research/water_balance_method.md research/README.md research/station_snap.md research/runoff_products.md   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- research/pcic_scenarios.md research/temperature_bayesian_alignment.md research/monthly_error.md planning/backlog.md   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- planning/archive/2026-11-issue-189-research-around-current-state/README.md   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- planning/archive/2026-11-issue-189-research-around-current-state/numbers_check.py CLAUDE.md scripts/wb_cv_lib.R   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- scripts/wb_fit_accept.R scripts/wb_gate_rule.R scripts/wb_aet_compare.R scripts/departure_pcic.R scripts/pcic_coverage.R   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- scripts/runoff_products_rule.R scripts/discharge_publish_lib.R vignettes/segment-discharge.Rmd   # plan files that moved on main since the park
git diff --name-only 1afc90d4e8bfafa964b530c6a350a45824f45fc6 origin/main -- data/checks/wb_aet_compare_20260717.txt   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/189 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-03 or later (UTC) holds my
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

## Phases 1–2, 2026-12-03
- Resumed in worktree wet-189; merged origin/main (13c53e4a, #255's backlog pass), clean; only `planning/backlog.md` had moved
- Read the file and the shipped fit's reports; wrote the destination map and the ledger (`findings.md`)
- Rewrote section 0 around what ships (16 issue-headed subsections → 2); moved history verbatim to 13 archive READMEs
- research_check: words 16210 → 13332, sections 16 → 2, verified 2026-12-03; flag `words` only
- Next: Phase 3, Table 1 and the citers

## Phase 3, 2026-12-03
- Table 1 (claim by source), the citers and the follow-ups in `findings.md`; corrections: MAP ratio 1.035, GUIC 72.7 %, lc zone 17 +404.7 %, nested selection 30.7 %, BC Water Tools on the shipped fit, #5 → #245
- numbers_check.py: every token that left is in an archive or replaced; one fact restored (1,360–1,970 m)
- Next: Phase 4, README row, archive README, code-check

## Phase 4, 2026-12-03
- `research/README.md` row revised; anchors checked; research_check after: see the archive README
- `/code-check branch`: 5 rounds, 16 findings fixed (two sentences cut after two rewordings), ended by round 4's enumeration of section 0's 225 numeric lines and round 5's check of the lines changed since; verdict at 78a91258
