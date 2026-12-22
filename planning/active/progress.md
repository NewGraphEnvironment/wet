# Progress — Backlog move 47: The catchment tree's manifest and catalogue checks exported, and segment area on double-line rivers (#366)

## Session 2026-12-22

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `366-backlog-move-47-the-catchment-tree-s-man` off origin/main
- Scaffolded PWF baseline from issue #366 with the drafted phases
- Next: parked 2026-12-22; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#366 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `366-backlog-move-47-the-catchment-tree-s-man`,
parked 2026-12-22 by `/planning-init wet#366 park review`, branched from origin/main at 01ae283.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[366-backlog-move-47-the-catchment-tree-s-man]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-366 366-backlog-move-47-the-catchment-tree-s-man and cd there
git checkout 366-backlog-move-47-the-catchment-tree-s-man   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- R/wet_catalog.R R/wet_segment_traits.R R/wet_air_daily.R R/wet_db_load.R R/wet_segment_monthly.R R/wet_segment_daily.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- R/wet_station_snap.R R/wet_source_pick.R NAMESPACE DESCRIPTION _pkgdown.yml man/wet_catalog.Rd man/wet_db_load.Rd   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- man/wet_segment_traits.Rd man/wet_segment_monthly.Rd man/wet_segment_daily.Rd tests/testthat/test-wet_catalog.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- tests/testthat/test-segment_traits_lib.R tests/testthat/test-air_publish_lib.R scripts/segment_traits.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- scripts/segment_traits_lib.R scripts/air_publish_lib.R scripts/segment_output.R scripts/segment_daily_output.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- scripts/discharge_publish.R scripts/segment_group.R scripts/pcic_routed_lib.R scripts/station_regulation_lib.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- scripts/temp_baseline_loggers_lib.R scripts/temp_baseline_traits.R scripts/vignette_data_lib.R   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- data/checks/segment_traits_768876badf.txt data/checks/air_publish_2025.txt data/checks/discharge_publish_20260717.txt   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- data/checks/temp_baseline_frame.txt inst/extdata/temp_loggers research/catchment_traits_segments.md   # plan files that moved on main since the park
git diff --name-only 01ae28396d82bd40b98b986da2c8628b38d48fbc origin/main -- research/discharge_publish.md research/README.md CLAUDE.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-366.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the planning
convention, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/366 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-22 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-22 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #366 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:366-backlog-move-47-the-catchment-tree-s-man&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 1, 2026-12-22

- Resumed: `origin/main` had not moved since the park. The owner answered (a) to all four decisions in the issue body; recorded in `task_plan.md`.
- Completed: `wet_catalog(tree = )`, the two readers' defaults through it, `wet_catalog_verify()` and `wet_catalog_digest()` exported with one help page. Of the six new test blocks four failed on the code as it was; the other two hold what must not move
- Smoke test: the live digests of the three trees equal the tracked reports' (discharge 512 parts, air temperature 322, catchment 246)

## Phase 2, 2026-12-22

- Completed: `scripts/segment_lut_area_lib.R` (seven test blocks), `scripts/segment_lut_area.R` and `data/checks/segment_lut_area.txt`; the readers of the lookup listed in `findings.md`
- Every number decision 2 rests on came out unchanged, so nothing goes back to the owner
- Proof: a rerun is byte-identical; with the class read the other way round two checks fail and the script exits 1; the fork's 71,402 is reproduced
- Next: Phase 3, the documentation and the issues

## Phase 3, 2026-12-22

- Completed: the two research files and their index rows, the three help pages, wet's own part of `CLAUDE.md`, `NEWS.md`
- Filed: #373 (the catchment tree's area) and #374 (the flow tables, which wait on #370), placed nowhere in the backlog; the shared rule's edit at its source; NewGraphEnvironment/knowledge#509 for the exported functions
- Edited: #363, #364 (title too), #341 and #342; a comment on NewGraphEnvironment/fwapg#33
- Next: Validation

## Validation, 2026-12-22

- Commits: 237ea53c (Phase 3), then one per review round: eba12f52, b087c880 and the one carrying this entry
- Phase 2's plan said four database connections at most. The script starts on four and goes up to seven once the published parts are read; its header says so since review round 3
- The deliberate break (`WET_SLA_PLANT=1`) was run in Phase 2 and not again after the review's edits, which change neither the class nor a check
- Review round 4 split edge type 1200 (lines through lakes, wetlands and reservoirs) from 1250 (double-line river) in the report's tables; the report was made again and no other line moved
- Whole suite on 6e07ba44: 97 files, 5,705 expectations, none failed, 5 skipped (the snap tests that need a newer fwapg migration). After it only `scripts/segment_lut_area_lib.R` and its test changed among tested files, and that test passes
- Review: five rounds (5, 3, 2, 3 and 0 findings), none inside an earlier round's fix; the last clean
