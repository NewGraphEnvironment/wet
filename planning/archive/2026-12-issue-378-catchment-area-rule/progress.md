# Progress — Backlog move 49: The catchment tree's area on segments measured further down their river (#378)

## Session 2026-12-24

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `378-backlog-move-49-the-catchment-tree-s-are` off origin/main
- Scaffolded PWF baseline from issue #378 with the drafted phases
- Next: parked 2026-12-24; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#378 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `378-backlog-move-49-the-catchment-tree-s-are`,
parked 2026-12-25 by `/planning-init wet#378 park review`, branched from origin/main at 39b3061.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[378-backlog-move-49-the-catchment-tree-s-are]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-378 378-backlog-move-49-the-catchment-tree-s-are and cd there
git checkout 378-backlog-move-49-the-catchment-tree-s-are   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- scripts/segment_traits.R scripts/segment_traits_lib.R scripts/segment_lut_area.R scripts/segment_lut_area_lib.R   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- scripts/air_point_compare.R scripts/air_point_compare_lib.R scripts/segment_point_trees.R scripts/discharge_publish_own.R   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- scripts/temp_baseline_lib.R R/wet_segment_traits.R R/wet_segment_monthly.R R/wet_segment_daily.R R/wet_db_load.R   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- R/wet_catalog.R R/wet_source_pick.R inst/receipt/catchment_fwa_v1.yaml inst/extdata/traits_example.csv   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- data-raw/traits_example_data.R tests/testthat/test-segment_traits_lib.R tests/testthat/test-segment_lut_area_lib.R   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- tests/testthat/test-wet_segment_traits.R tests/testthat/test-wet_db_load.R tests/testthat/test-air_publish_lib.R   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- tests/testthat/test-publish_own.R data/checks/segment_traits_768876badf.txt data/checks/segment_lut_area.txt   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- data/checks/segment_point_trees.txt data/checks/temp_baseline_frame.txt research/catchment_traits_segments.md   # plan files that moved on main since the park
git diff --name-only 39b30613ea7eb86c6ce2f1683ead35b0d3008c20 origin/main -- research/temperature_network_model.md research/discharge_publish.md research/README.md DESCRIPTION NEWS.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-378.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/378 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-25 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-25 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #378 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:378-backlog-move-49-the-catchment-tree-s-are&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:378-backlog-move-49-the-catchment-tree-s-are&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:378-backlog-move-49-the-catchment-tree-s-are&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-25 (the build)

- Resumed on an unmoved main; the owner's five answers are all (a), recorded in the plan (86d0cf40). Batch 63's member re-check: free.
- **Phase 1:** crate#98, crate PR #99 (`area_source`, and the correction rule), reviewed in three rounds, the last an enumeration of 62 statements; checks, merge and release (0.27.0) follow by answer 5. Then `DESCRIPTION` asks for `crate (>= 0.27.0)`.
- **Phase 2:** done (9722eb21): the rule in `trait_rows()`, `trait_area_want()` and `trait_check_area()`, `trait_check_shared()`, the frame check's five gauges, the tree's and the lookup's md5s in `scripts/segment_lut_area_lib.R`. Suite 5,870 assertions, 0 failed.
- **Phase 3:** code, reader, loader, example, compare script and count script written (9722eb21); the rule's own-line condition put into every statement of it (17,159 main-flow segments off their line also have a polygon coded below them). Smoke on three groups: the build's class and the restated one agree. Inputs laid out in a root of links. The count's run before the upload is not yet done.
- **Phase 4:** the earlier parts are set aside under `<WET_DATA_ROOT>/publish/_pre378/`, 247 files at their md5s, digest e03da9dd748252dabf0fa53fac9da59c. `/code-check branch` round 1 is running (`review-round1.md`).
- **Phase 6:** research files, `CLAUDE.md` and `NEWS.md` drafted as built, before the build; check each number against the reports once they exist.
- crate PR #99 merged and released as 0.27.0 (crate#98 closed, post-merge runs green); `DESCRIPTION` asks for it.
- The count before the upload (`segment_lut_area_before_upload.txt` in the run logs): all 678 numbers equal the 2026-12-22 report's; the new check alone fails, on 53,582 segments (251 of the case already equal the tree's area). The tracked report was restored.
- `/code-check branch`: round 1 four findings, fixed at 299ee60f; round 2 two, both documentation, neither inside a fix (the loader's help; the mutation sentence in the research file).
- A rehearsal BUILD at a14c6fff. The loader's help is in `trait_code_files`, so the pair of builds that counts follows that fix.
- Next: round 2's fixes and two long lines, commit; round 3; BUILD twice at that commit (between them copy the report and manifest out and restore the tracked report); commit the report; `scripts/segment_area_compare.R`; the mutations (`mutate.R` in the scratchpad); upload; `segment_point_trees.R`, `segment_lut_area.R` (and its planted break); the Bulkley five through the live reader; issues #374, #379 and one in knowledge (drafts in the scratchpad: `issues_edit.py`, `knowledge_issue.md`); research numbers; archive; PR.
- The rehearsal BUILD passed every check: 53,833 rows with the tree's area (52,280 `own`, 1,553 `partial`), 0 of 4,907,441 rows differing, parts md5 9e1dbd86c6d8a9e4d032401185249c1e, in 16 min on a busy machine.
- Round 3: two findings, neither inside a fix: NEWS gave the flow caveat to all flow, and the frame check's label claimed an area source it never read. Both fixed (the check now reads it), so round 4 covers them; the pair of builds was stopped in its first minutes and restarted at that commit (`build_pair.sh` in the scratchpad: build A, its tree copied to `_inputs378b`, build B, the two compared).
- Round 4 clean. BUILD twice at b3a715f8: reports and parts byte-identical, parts md5 9e1dbd86c6d8a9e4d032401185249c1e. Compared with the build before: only `log_area` and `area_source` on the 53,833 rows. Mutations red where they should be (findings.md).
- **Uploaded 2026-12-25 08:28 UTC:** 247 files, all verified anonymously (f3dfc7cb commits the live line). After it: `segment_point_trees.R` one point per segment in both trees; `segment_lut_area.R` every check passing, 678 numbers equal to the 2026-12-22 report's, a second run byte-identical; its planted break fails the three checks on the class. The Bulkley's five read 1,056.0 and 881.7 km2 through the reader.
- Told: #374 and #379 (what this settles for the flow tables), knowledge#527 (rebuild the low flow flag).
- Next: suite, round 5 over what was committed since round 4, verdict, archive, PR.
- `/code-check branch`, six rounds: 4, 2, 2, 0, 2 and 0 findings, all fixed, none inside an earlier round's fix; rounds 5 and 6 read what was committed after the builds (reports and research, no code). Suite after the upload: 5,886 assertions, 0 failed, 5 skipped.
