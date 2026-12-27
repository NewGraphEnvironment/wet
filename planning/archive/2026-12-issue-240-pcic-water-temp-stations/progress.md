# Progress — Backlog move 24: PCIC's water temperature at the stations (#240)

## Session 2026-12-16

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `240-backlog-move-24-pcic-s-water-temperature` off origin/main
- Scaffolded PWF baseline from issue #240 with the drafted phases
- Next: parked 2026-12-16; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#240 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `240-backlog-move-24-pcic-s-water-temperature`,
parked 2026-12-16 by `/planning-init wet#240 park review`, branched from origin/main at 3600344.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[240-backlog-move-24-pcic-s-water-temperature]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-240 240-backlog-move-24-pcic-s-water-temperature and cd there
git checkout 240-backlog-move-24-pcic-s-water-temperature   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- planning/active/task_plan.md scripts/channel_scale_lib.R scripts/channel_scale_pilot.R scripts/scenario_basis_lib.R   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- scripts/scenario_basis.R scripts/channel_temp_rule.R scripts/channel_temp_compare.R tests/testthat/test-channel_temp_rule.R   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- scripts/temp_baseline.R scripts/temp_baseline_lib.R scripts/temp_baseline_rule.R scripts/temp_fill_validate.R   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- scripts/runoff_products_rule.R tests/testthat/test-runoff_products_rule.R R/wet_temp_gsdd.R   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- inst/vignette-data/temperature_chain_nodes.csv data/checks/temp_baseline.txt data/checks/channel_scale_pilot_20260717.txt   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- data/checks/scenario_basis_20260717.txt data/checks/channel_temp_compare.txt research/pcic_channel_scale.md   # plan files that moved on main since the park
git diff --name-only 3600344ae25ca1e7aa9bfd48b361de70d9ff4161 origin/main -- research/pcic_hydrology.md research/README.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/240 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #240 outside a code span (add it with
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

## Session 2026-12-17 (resume, run to PR)

- Merged origin/main (move 37's v0.13.2 among it); corrected the plan for the frame `df0de9be8a` and the water read through `fill_files()`/`fill_load()`; recorded the owner's gate answers 1a and 2a.
- Phase 1: the rule registered alone at 80e61738 with 46 test expectations, each boundary shown to fail when moved.
- Phase 2: `scripts/channel_scale_lib.R` (e62937d2), tests f8273f8e; scenario-basis parity from the cache, equal but for the commit line and the bundle md5 move 34 moved.
- Phase 3: the dry run counted at least 143 requests; the owner chose all runs paced 10 s apart with the repo URL in the user agent (90bd978d). The fetch met two PCIC time-axis forms the reader did not take (Columbia and others in hours; the coast labelled days, counted in hours, its listings likewise), fixed at d46b7384, 5a5ab8c1 and 3da21b53. Report 197fa9c7; rerun byte-identical; request count matched from the files.
- Phase 4: access decision in CLAUDE.md and `research/pcic_hydrology.md` (eb165d8a); findings in `research/pcic_channel_scale.md` (c9b82597).
- Logs: `data/logs/240/` in m1's main checkout (dry run, five fetch runs, the rerun, the parity run, the fetch log).

### Review state at 2026-12-17 17:30 UTC (before a compaction)

- `/code-check branch`: rounds 1-5 run (`review-round1.md` to `review-round5.md`), each round's fixes committed; round 2 and round 4 found defects inside the previous round's fixes, so the loop ends only on an enumeration. Rounds 3-5 each enumerated report tokens, derived identifiers and changed prose; round 5 found two sentences short of the logs a second time, which edf94fa2 cut. Next: round 6, a fix-review plus the enumeration; if it finds nothing, write the verdict with ENDED=enumeration, INSIDE=yes, ESET naming the enumerated set and its size from round 6's table.
- A report regeneration started 17:20 UTC (`data/logs/240/channel_temp_rerun6.log`) after c9717629: only the `code commit:` line is expected to change; commit the report when it ends, check the fetch log md5 equals `.fetch_log_md5_before_rerun6`. edf94fa2 changed research only, so the report needs no further run.
- After the verdict: `/planning-archive`, `/gh-pr-push` (PR body: Closes #240; move 25 sources `scripts/channel_scale_lib.R` and its listing/bulk caches, and repoints scenario-basis's listing directory when it reruns), wait for checks.
- Owed to the owner in the final message: the PCIC time-axis note drafted (not sent); the dry-run figure "at least 143" was an estimate, and the pilot's figure "2,349 in 79 minutes back to back" said in chat was 2,347 hydromosaic requests in six bursts.
