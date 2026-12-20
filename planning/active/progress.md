# Progress — Backlog move 46: The baseline frame's gauges off their own line, and the Nadina River logger's stream (#353)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `353-backlog-move-46-the-baseline-frame-s-gau` off origin/main
- Scaffolded PWF baseline from issue #353 with the drafted phases
- Next: parked 2026-12-19; paste the block under

## Phases 1 and 3, 2026-12-19 (resumed)

- Merged origin/main (v0.13.5); no file the plan edits in code had moved. The owner's four answers recorded, all (a)
- Phase 1: `own_line_pick()`, its test, and the measurement; the bar is crossed by hundredths in the logger pool, so Phase 2 waits on open decision 5
- Phase 3: nothing in the holder's package or on its record page settles the logger's stream; it stays unplaced, #348's body rewritten
- Next: decision 5, then Phase 2; Phase 4 does not run unless the frame changes

## Phase 2, 2026-12-20

- Decision 5 answered: the three gauges stay. Filed #361 against the snap, with a census of the water balance's stations (5 of 336 calibration and 3 of 117 test stations off their own line, `data/logs/353/own_line_balance_census.log`)
- The rerun of the measurement is byte-identical; the whole test suite passed at cb10f894
- Merged origin/main (v0.13.6)
- Next: `/code-check branch`, then the archive

## Review, 2026-12-20

- `/code-check branch`: round 1 (2 findings), round 2 (2), round 3 (3, two of them inside earlier fixes, so the loop ends on an enumeration, not a clean round). Every finding was in prose; none in the script, its test or its report
- The score claim ("moves by no more than 0.02 °C-days") was cut, not reworded again: only the rule's statistics were compared
- The whole suite passed on the merged tree; `devtools::document()` changed nothing
- Round 4 walked all 37 changed sentences: one false claim, in two places. "Modelled flow" at the three segments is wrong for the default source (routed PCIC) alone; the water balance's is the river's. Corrected in #361 and #351 too
- Round 5 found no defect in a committed file, and one claim each in #351's and #361's bodies, both corrected. The loop ended on the enumeration: 37 changed sentences (round 4, the two that failed walked again in round 5) and the 22 places that state flow at the three segments

### Resume into a fresh session

### Resume

```
Continue wet#353 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `353-backlog-move-46-the-baseline-frame-s-gau`,
parked 2026-12-19 by `/planning-init wet#353 park review`, branched from origin/main at 56c7ec5.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[353-backlog-move-46-the-baseline-frame-s-gau]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-353 353-backlog-move-46-the-baseline-frame-s-gau and cd there
git checkout 353-backlog-move-46-the-baseline-frame-s-gau   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/temp_baseline_own_line.R tests/testthat/test-temp_baseline_own_line.R data/checks/temp_baseline_own_line.txt   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/temp_baseline_traits.R scripts/temp_baseline_lib.R scripts/temp_baseline_rule.R scripts/temp_baseline_recover.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/temp_baseline.R scripts/temp_baseline_frame_compare.R scripts/temp_baseline_loggers_rule.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/temp_baseline_loggers.R scripts/temp_baseline_loggers_lib.R scripts/temp_loggers.R scripts/temp_fill_validate.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/pcic_routed_lib.R scripts/station_sources_lib.R scripts/station_regulation_rule.R scripts/station_regulation_lib.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/wb_cv_lib.R scripts/segment_traits.R scripts/segment_traits_lib.R scripts/temperature_bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- scripts/channel_temp_rule.R R/wet_station_snap.R R/wet_cv_folds.R R/wet_segment_monthly.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- tests/testthat/test-temp_baseline_lib.R tests/testthat/test-temp_baseline_loggers_lib.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- tests/testthat/test-temp_baseline_loggers_rule.R tests/testthat/test-segment_traits_lib.R   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- tests/testthat/test-vignette_data.R data/checks/temp_baseline_frame.txt data/checks/temp_baseline_recover.txt   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- data/checks/temp_baseline.txt data/checks/temp_baseline_loggers.txt data/checks/temp_loggers_nhg_15053907.txt   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- data/checks/segment_traits_768876badf.txt data/checks/channel_temp_compare.txt   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- inst/extdata/temp_loggers/nhg_15053907_placement.csv inst/extdata/temp_loggers/ubr_20261204_placement.csv   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- inst/vignette-data/temperature_values.rds data-raw/temperature_vignette_data.R vignettes/articles/segment-temperature.Rmd   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- research/station_temperature_fill.md research/station_water_temperature.md research/catchment_traits_segments.md   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- research/temperature_bayesian_alignment.md research/pcic_channel_scale.md research/water_balance_method.md   # plan files that moved on main since the park
git diff --name-only 56c7ec507ec808fc9b5787071e35cde71ede68fb origin/main -- planning/backlog.md CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-353.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/353 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #353 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:353-backlog-move-46-the-baseline-frame-s-gau&state=open' --jq '.[0].number')" --jq .mergeable_state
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
