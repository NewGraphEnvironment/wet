# Progress — Backlog sweep 2026-12-26 (#384)

## Session 2026-12-26

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `384-backlog-sweep-2026-12-26` off origin/main
- Scaffolded PWF baseline from issue #384 with the drafted phases
- Next: parked 2026-12-26; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#384 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `384-backlog-sweep-2026-12-26`,
parked 2026-12-26 by `/planning-init wet#384 park review`, branched from origin/main at 6707a79.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[384-backlog-sweep-2026-12-26]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-384 384-backlog-sweep-2026-12-26 and cd there
git checkout 384-backlog-sweep-2026-12-26   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 6707a7951395bbbb897080c6fb4175aba0285a06 origin/main -- planning/backlog.md planning/active/findings.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-384.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/384 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-26 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-26 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #384 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:384-backlog-sweep-2026-12-26&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:384-backlog-sweep-2026-12-26&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:384-backlog-sweep-2026-12-26&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-26, build

- Resumed at 10:06 UTC: main had not moved, no open decision, no answer in the issue
- Step 5: the re-list read the same 39 open issues, PR #337 not merged; the patch applied clean; coverage: all 39 frozen issues placed
- Step 6: one umbrella body drafted, scan clean
- Step 7: move 51 filed as #385; every open move ticks on a copy; `lanes` prints `50 51` ordered and `44 51`, `45 51` unordered, as the report said, and no `UNKNOWN`; the model check passes
- Step 8: no waiting move's PR has merged, so no row was opened
- Code-check round 1: one finding, fixed: the 13 hours a run is at one request at a time, about 1.5 hours as fwapg's job fetches; corrected in batch 65 and in #385 (the parked copies in `findings.md` stay as drafted)
- Code-check round 2: clean
- Code-check round 3: one finding, inside round 1's fix: 13 hours is the pilot's pace in requests of at most 37 outlets, and 1.5 hours is an estimate for the job's requests of up to 500, so the pair is not one job read two ways. Both times cut from batch 65, #385 and `findings.md`; the two with their conditions went into #382's body, which carried the 13 hours too
- Code-check round 4: an enumeration of the 101 claims the pass added to `planning/backlog.md`, split between two reviewers, with #385's body and #382's cost sentences; no finding, which ends the loop. Six reviewers' reports in all counting the plan review
- Archived; the pull request follows
