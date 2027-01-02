# Progress — Backlog move 60: Flow on side channels and connectors, measured (#420)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `420-backlog-move-60-flow-on-side-channels-an` off origin/main
- Scaffolded PWF baseline from issue #420 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#420 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `420-backlog-move-60-flow-on-side-channels-an`,
parked 2027-01-01 by `/planning-init wet#420 park review`, branched from origin/main at 8f31e28.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[420-backlog-move-60-flow-on-side-channels-an]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-420 420-backlog-move-60-flow-on-side-channels-an and cd there
git checkout 420-backlog-move-60-flow-on-side-channels-an   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/side_channel_flow.R scripts/side_channel_flow_lib.R tests/testthat/test-side_channel_flow.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- data/checks/side_channel_flow.txt scripts/discharge_publish_own.R tests/testthat/test-publish_own.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/test-worker_exports.R scripts/segment_lut_area.R scripts/segment_lut_area_lib.R scripts/segment_depth_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/pcic_routed_lib.R scripts/wb_fit_lib.R R/wet_source_pick.R R/wet_station_list.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- data/checks/discharge_publish_20260717.txt data/checks/station_snap_compare_20260717.txt research/water_balance_method.md   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- research/catchment_traits_segments.md research/discharge_publish.md research/README.md CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-420.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/420 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #420 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:420-backlog-move-60-flow-on-side-channels-an&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:420-backlog-move-60-flow-on-side-channels-an&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:420-backlog-move-60-flow-on-side-channels-an&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2027-01-02

- Resumed: nothing in the plan's files moved on main since the park, no open decisions, member #410 free
- Phase 1: `scripts/side_channel_flow_lib.R` and its tests. Every count the plan names reproduced from one table by edge type, code and tree
- Phases 2 and 3: `scripts/side_channel_flow.R`, every check passed on the province. Two runs from scratch gave the same tables and a third, from the cache, the same bytes. Each planted fault (kind, stream, width, pair) stopped at its own check. About 7 minutes from scratch and 2.5 from the cache, on a busy machine
- The annual rows, the scenario tree's segment list and each group's widths are kept in a cache, which the plan did not have: reruns and faults need them, and the widths take most of the time. The pairs are read on every run, since round 1 of the review, and 200 pairs' widths are measured again
- Phase 4: research files, README, `CLAUDE.md` and NEWS written; the issues are filed after the review
- `/code-check branch`: round 1 found 6 (fixed at 1ceb78bf and the commit after it), round 2 found 4, two of them inside round 1's fix, so the loop ends by enumeration. Round 3 was two: the claims (220 walked, 9 findings) and the code (81 members, 3 findings, one inside round 1's fix). Fixed at 3f99e91e
- Cut in review, each after failing: "within 1 %" counting two zeros, "cannot be the channel's own flow", a connector's flow being "known" (land passed through has no published flow)

**What is left, in order**
1. Trials on GUIC, SALR, EUCH and KLIN,QUES run clean (EUCH stops by name: it has no segment off its line), then the province rerun on the code at 3f99e91e. Its report must give 3,956 and 1,777 of 6,566 connectors, 5,150 and 3,008 of 6,514, and 1,697 of 13,058 river segments, which the research text already quotes; then a second run, byte-identical, and the four faults
2. `/code-check` round 4, an enumeration over what round 3's fixes changed, then the verdict by its own block (ended by enumeration, a defect inside a fix: yes)
3. File two issues and edit the bodies of #410 and #420; the four drafts are `planning/active/draft-*.md`, removed once filed
4. A section on connectors in the body of NewGraphEnvironment/fwapg#68, the share's side of it
5. `/planning-archive`, `/gh-pr-push` (`Bump: patch`, `Closes #420`, `Closes #410` only if its question is taken as answered), and a note that #426's upload changes the live build this report names
