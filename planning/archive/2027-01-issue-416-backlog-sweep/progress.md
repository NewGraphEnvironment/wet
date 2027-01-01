# Progress — Backlog sweep 2027-01-01 (#416)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `416-backlog-sweep-2027-01-01` off origin/main
- Scaffolded PWF baseline from issue #416 with the drafted phases

## Session 2027-01-01, the build

- The owner's resume message was the go. No plan file had moved on main since the park. The go's re-read (06:06 UTC) found one change, an edit to #334, which is move 53's own; the draft made from the script was the parked one, byte for byte
- Umbrellas filed: move 57 is #417, move 58 #418, move 59 #419, move 60 #420. Each body agrees with the file
- The six member bodies edited as `findings.md` drafts them, with one change of place: routed PCIC as a candidate stands in #410's first question, beside the other candidates, and not in its third
- Checks on the numbered file: 34 of 34 placed, every open move ticks on a copy, the lanes are the plan's, the models are in the rubric, the scan is clean
- Corrected in the plan: #401 goes to batch 73, where the review had moved the seasonal rule; the report still said 74

### Review, 4 rounds over the branch

| round | findings | fixed | inside an earlier fix |
|---|---|---|---|
| 1 | 1: batch 72 named one of the two test exemptions `R/wet_hydat.R` needs | 211fb0f5 | no |
| 2 | 1: batch 71 named three of the four scripts that compare the address with the default | 8893b764 | no |
| 3 | 1: batch 72 said its edit dates two reports; three rest on those lists, all naming earlier code already | 96afecd4 | no |
| 4 | none | | |

- The shared cause of the three: a list of affected places taken from the first ones found. Round 3 made 22 such lists again from the repository, round 4 checked 29 sentences on states and consequences
- The bodies of #417 and #409 follow each fix

### Resume

```
Continue wet#416 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `416-backlog-sweep-2027-01-01`,
parked 2027-01-01 by `/planning-init wet#416 park review`, branched from origin/main at ab11e30.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[416-backlog-sweep-2027-01-01]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-416 416-backlog-sweep-2027-01-01 and cd there
git checkout 416-backlog-sweep-2027-01-01   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- planning/backlog.md R/wet_catalog.R R/wet_segment_monthly.R R/wet_air_daily.R R/wet_segment_traits.R R/wet_pcic_years.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- R/wet_hydat.R scripts/discharge_publish_lib.R scripts/air_publish_lib.R scripts/discharge_publish_own.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- scripts/segment_group.R scripts/segment_lut_area.R scripts/wb_run_published.R scripts/wb_output.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- scripts/temp_kriging_lib.R scripts/temp_kriging_network.R scripts/temp_kriging_network_lib.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- scripts/temp_baseline_loggers_rule.R scripts/temp_seasonal_lib.R data-raw/temperature_vignette_data.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- tests/testthat/test-publish_own.R tests/testthat/test-publish_report_live.R tests/testthat/test-vignette_data.R   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- tests/testthat/test-worker_exports.R vignettes/articles/segment-temperature.Rmd vignettes/segment-discharge.Rmd   # plan files that moved on main since the park
git diff --name-only ab11e307c53b9e71521f38f527e45851f157e123 origin/main -- research/catchment_traits_segments.md research/temperature_network_model.md research/water_balance_method.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-416.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/416 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-01 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #416 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:416-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:416-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:416-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq .mergeable_state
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
