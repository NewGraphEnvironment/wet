# Progress — Backlog move 57: The published files at their new address, and where a new HYDAT release comes from (#417)

## Session 2027-01-02

- Resumed: main had not moved; the owner's answer to open decision 1 is (a); both members free
- Phase 1, first half: `wet_catalog_same()`, and every check of whether an address is the live one goes through it, the defaults still on the bucket (8bcf59de)
- Phase 1, second half: the five defaults moved, every tree verified and read at both addresses, the article's render differs in the address alone. No lint added (442e2806)
- Phase 2: `wet_hydat()` stops with what a person does, its full check an argument; the publish list takes the file, each of its three entries shown to be needed
- Phase 3: the documents (c6f19a21, 35673927); the suite, the check and 25 planted defects; both member issues' bodies edited; #430 filed for the live test
- /code-check over the branch: round 1 found three sentences claiming more than the code ensures (2f020cb1); round 2, failure copies the address scan would read (4255177f); round 3, four sentences, one a copy round 1's fix had missed, and the publish-script test now reads the scripts. So the loop ends on an enumeration of the sentences (0050fcbf, 6f807fde)
- Round 4, that enumeration: 243 claims, 204 true, 10 false (five findings), 29 not checkable here. The publish-script test is rebuilt from every name, string and `wet_catalog()` call those scripts hold (48fec572)
- Round 5, over round 4's fixes: 30 places use or define an address of a live tree, each moved in turn: the address test notices 28, `test-publish_report_live.R` one more, and the last is a line of a message, held by no test; argument names were not read, and now are (755541a7)
- Round 6, over that last fix: the test's walk misses none of 24 kinds of parser node; two sentences of these notes corrected. The loop ended there
- After the archive, `main` moved: move 53 merged as v0.19.0, its upload done. Merged in, five conflicts resolved (main's text, with this branch's wording put back on it), and the overwritten parts read at both addresses. Round 7, over that merge: a blank line lost in `NEWS.md`, and a time put before the upload that was during it, both corrected. Round 8, over the merge and those fixes: no issue found. The whole suite on the merged tree: 7,371 pass, no failure or error, 2 skipped

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `417-backlog-move-57-the-published-files-at-t` off origin/main
- Scaffolded PWF baseline from issue #417 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#417 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `417-backlog-move-57-the-published-files-at-t`,
parked 2027-01-01 by `/planning-init wet#417 park review`, branched from origin/main at 8f31e28.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[417-backlog-move-57-the-published-files-at-t]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-417 417-backlog-move-57-the-published-files-at-t and cd there
git checkout 417-backlog-move-57-the-published-files-at-t   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- R/wet_catalog.R R/wet_segment_monthly.R R/wet_air_daily.R R/wet_segment_traits.R R/wet_pcic_years.R R/wet_hydat.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- man/wet_catalog.Rd scripts/discharge_publish_lib.R scripts/air_publish_lib.R scripts/scenario_publish_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/segment_traits_lib.R scripts/segment_group.R scripts/segment_lut_area.R scripts/wb_run_published.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/vignette_data_lib.R scripts/discharge_publish_own.R scripts/wb_output.R scripts/wb_stations.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/wb_shape_daily.R scripts/wb_fit_lib.R scripts/pcic_routed_lib.R tests/testthat/test-wet_catalog.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/test-wet_pcic_years.R tests/testthat/test-wet_segment_traits.R tests/testthat/test-scenario_publish_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/test-publish_report_live.R tests/testthat/test-vignette_data.R tests/testthat/test-wet_hydat.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/helper-hydat.R tests/testthat/test-publish_own.R tests/testthat/helper-code_walk.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- vignettes/segment-discharge.Rmd research/discharge_publish.md research/pcic_scenarios.md research/README.md README.md   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-417.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/417 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #417 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:417-backlog-move-57-the-published-files-at-t&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:417-backlog-move-57-the-published-files-at-t&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:417-backlog-move-57-the-published-files-at-t&state=open' --jq '.[0].number')" --jq .mergeable_state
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
