# Progress — Retrain the stream temperature models on every station we can use (#428)

## Session 2027-01-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `428-retrain-the-stream-temperature-models-on` off origin/main
- Scaffolded PWF baseline from issue #428 with the drafted phases
- Next: the plan gate passed; the build goes on in this session

### Resume

```
Continue wet#428 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `428-retrain-the-stream-temperature-models-on`,
parked 2027-01-02 by `/planning-init wet#428 park review`, branched from origin/main at 8f31e28.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[428-retrain-the-stream-temperature-models-on]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-428 428-retrain-the-stream-temperature-models-on and cd there
git checkout 428-retrain-the-stream-temperature-models-on   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/temp_retrain_rule.R scripts/temp_retrain_lib.R scripts/temp_retrain_inputs.R scripts/temp_retrain.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/test-temp_retrain_rule.R tests/testthat/test-temp_retrain_lib.R tests/testthat/test-worker_exports.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- data/checks/temp_retrain_inputs.txt data/checks/temp_retrain.txt research/station_temperature_fill.md research/README.md   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/discharge_publish_own.R CLAUDE.md DESCRIPTION NEWS.md scripts/temp_baseline_lib.R scripts/temp_baseline_rule.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/temp_baseline.R scripts/temp_baseline_loggers_lib.R scripts/temp_baseline_loggers_rule.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/temp_baseline_traits.R scripts/temp_fill_validate.R scripts/temp_loggers.R scripts/station_sources_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/station_regulation_rule.R scripts/station_regulation_lib.R scripts/pcic_routed_lib.R R/wet_temp_fill.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- R/wet_temp_gsdd.R R/wet_cv_folds.R data/checks/temp_baseline.txt data/checks/temp_baseline_frame.txt   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- data/checks/temp_baseline_loggers.txt   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-428.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/428 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-02 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #428 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:428-retrain-the-stream-temperature-models-on&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:428-retrain-the-stream-temperature-models-on&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:428-retrain-the-stream-temperature-models-on&state=open' --jq '.[0].number')" --jq .mergeable_state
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

built on 2027-01-02 by the plan session: PLAN-GATE pass 428-retrain-the-stream-temperature-models-on base=main sha=8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa n=428

## Session 2027-01-02, the build

- The plan gate passed and the build went on in the same session; origin/main had not moved
- Phase 1: the rule and the whole of the simpler model, 44 expectations, registered before any fit on the new stations
- Phase 2, in progress: `scripts/temp_retrain_lib.R`, its tests (61 expectations, all passing) and `scripts/temp_retrain_inputs.R` are written; the inputs script has not finished a run, so there is no report and nothing is ticked
  - a first run was stopped: it made a smoothing fit nobody uses. It now makes air2stream's fit alone and keeps each by its content (`temp_retrain/fits.rds`), so a rerun after an edit fits only what is new. The air of PSF's 345 stations is read and kept
  - each of the gauges with no reach was read against the atlas: nine placed on the stream of their name, two on a stream of their name left out (a basin twice the gauge's; a dam's forebay), the rest lakes, reservoirs or the sea (`trn_named`, `trn_named_out`). The plan said fourteen, from a count that took in 2026 and seasons under a year
  - **to do before any score: a dated Amendment 1 to the rule.** As registered, "every other training site with at least one truth season" also tests the two loggers beside a gauge of the 209 (08EE013, 08EE003), places already tested. The inputs script trains them and does not test them; the rule's text must say so, and `trn_rule_commit` move with it. Put any other wording the inputs run turns up in the same amendment
- Next: read the inputs run's log, check its counts against `findings.md` (269 and 345 train; 209 + 28 + 228 tested, and the newly placed gauges), `/code-check`, commit the report, then Phase 3: `scripts/temp_retrain.R`
- Phase 3, decided while writing the lib: predict each distinct hidden set once per training set on the workers (`trn_sets()`, `trn_predict()`), score with `tb_score()` on each site's own-days calendar, leak check with `trn_moves()`, the planted leak by passing one neighbour short of a set
- Phase 2 done: 286 of our sites and 345 of PSF's train, 474 are tested on 1,611 seasons, 71 of them on small creeks (`data/checks/temp_retrain_inputs.txt`). Amendment 1 to the rule is ad58f050. In a trial with a planted leak the baseline gate gave 293.9 and 298.0 and both models saw the leak; no score was made
- Phase 3, running: `scripts/temp_retrain.R`, each set's scores kept, so it goes on when started again
- Phase 3 done (ead9acb9): air2stream stays, trained with PSF's stations. 307.1 blocked and 307.6 leak-free at 474 sites; rivers 305.9 and 306.4, small creeks 314.1 and 314.1 (346.5 and 346.7 without PSF). The simpler model misses by 3.7 and 4.5 more by site, 33.7 and 37.3 more by drainage group. Baseline gate and leak check passed; about 50 minutes
- Phase 4: research section, index row, guide, NEWS and the issue's counts written. Running: the planted leak with the final code, then both reports again from what is kept
- Code-check round 1 (`review-round1.md`): 10 findings, all fixed, the verdict untouched. The inputs report now pins its file by md5, small counts no longer come back by subtraction, a reason printed for six loggers was wrong, and four sentences were wider than their evidence. The fixes touch code the scores are keyed on, so both scripts run again
- Checks so far: the suite in four parts, no failure but one live test that reads ECCC's real-time feed (rerun apart, below); `pkgdown::check_pkgdown()` finds no problem. Still owed: `devtools::check()`, the search for PSF's ids, names and coordinates on the final diff (it found none so far; its patterns are kept outside the repository), `/code-check branch` rounds 2 and 3 and its verdict file, `/planning-archive`, `/gh-pr-push`, and the pull request's checks
- In flight: the inputs twice and the scores twice with round 1's fixes, to show both reports come out byte for byte the same; the chain commits the inputs report itself. When it ends, commit `data/checks/temp_retrain.txt`
