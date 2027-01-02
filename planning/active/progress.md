# Progress — Station temperatures, the stream network and the scoring test in one download (#425)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `425-station-temperatures-the-stream-network` off origin/main
- Scaffolded PWF baseline from issue #425 with the drafted phases

### Resume

```
Continue wet#425 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `425-station-temperatures-the-stream-network`,
parked 2027-01-01 by `/planning-init wet#425 park review`, branched from origin/main at 8f31e28.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[425-station-temperatures-the-stream-network]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-425 425-station-temperatures-the-stream-network and cd there
git checkout 425-station-temperatures-the-stream-network   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- R/wet_catalog.R R/wet_temp_daily.R R/wet_logger_daily.R R/wet_temp_fill.R R/wet_temp_gsdd.R R/wet_station_snap.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- R/wet_segment_traits.R R/wet_air_daily.R scripts/temp_fill_validate.R scripts/temp_baseline_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/temp_baseline_traits.R scripts/temp_baseline_loggers_lib.R scripts/temp_kriging_network_lib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- scripts/segment_traits_lib.R scripts/discharge_publish_own.R scripts/vignette_map_lib.R data-raw/vignette_bib.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- inst/extdata/temp_loggers data/checks/temp_baseline_frame.txt data/checks/temp_baseline.txt   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- data/checks/temp_baseline_loggers.txt data/checks/temp_fill_validate.txt tests/testthat/test-publish_own.R   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- tests/testthat/test-vignette_data.R vignettes/articles/segment-temperature.Rmd research/temperature_network_model.md   # plan files that moved on main since the park
git diff --name-only 8f31e28bc37adec57f2b7c3cdf7272dcd02d7aaa origin/main -- research/README.md CLAUDE.md NEWS.md DESCRIPTION _pkgdown.yml   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-425.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/425 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #425 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:425-station-temperatures-the-stream-network&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:425-station-temperatures-the-stream-network&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:425-station-temperatures-the-stream-network&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2027-01-01, the build

- Resumed: nothing named in the plan moved on main since the park; the owner's three answers recorded in the plan
- Phase 1: the table functions and the column dictionary, 108 expectations. `tkg_down()` cuts the network at a gap between two lines and `tkg_outlet()` never returns on a loop, so the download's ends are found by `tds_ends()`, which crosses gaps and stops on a loop
- Measured: 279 of the 300 gauges in HYDAT 20260717 snap to a reach today, every one on the main-flow tree; all 44 placed loggers are on it too. The air cache's values are 4-byte floats exactly, so the file stores them as such
- Phase 2, in progress: a first trial build passed every check on real data (zip 157.9 MB, 353 sites, 323 on a reach, 83,424 pairs of sites, the baseline's 14 scores from the files alone). Its planted faults were stopped at the six checks reached (water, air, network, places, traits, test); the run was ended by hand there, because the degree-day check started a process per season, and it now works in batches
- `/code-check branch` round 1: 8 findings, all fixed (71e6b266). Round 2: 10 findings, all fixed (b6daa078), nine of them descriptions the data did not bear out; the network gained `edge_type` and `downstream_gap_m`, the stations `air_cell`, an order of 0 became empty, and gauge 08LG048, 4.00 on all its 586 days, is flagged on every one. Commits since: 833c2ad0
- A second trial build, with round 2's columns, passed every check, and all ten planted faults were stopped, each by its own check, none failing before the fault
- Round 3 enumerated 236 items (every README sentence, every `meaning`, every source row, the documents and script headers) and found 13 the files do not bear out, all fixed (4d7f09ee): among them two gauges on a neighbouring stream, now placed by hand (08OA003, 08MH028), the atlas's `length_metre` wrong at two reaches, and `edge_screened` TRUE where no other gauge could be compared. A third trial build is running on that commit
- Measured: the loggers' fresh read is identical to the 59,105 scored days at the 44 placed sites, and the 6 unplaced ones have days too (5,609), so all 50 have a record; the edge screen gives 63 days at 29 of 255 gauges. Each of those two steps takes about 66 CPU seconds, and about 11 minutes by the clock on this busy machine, so the build splits both over `WET_WORKERS` processes
- Phase 3, started: the page, its model and the script that runs its code are written, on a branch of their own; the model was committed before any prediction was scored. One fit on every day takes about 1 CPU second, so no day is left out
- Phase 4, started: `research/temperature_test_data.md`

- The third trial build passed every check. Round 4 enumerated 98 items and found 4, all fixed (0e56fa41): 08NM240 was on the neighbouring creek, so the check for a misplaced gauge now covers every gauge, not the known ones
- Two real builds from scratch at 0e56fa41: every file and the zip byte for byte the same, `receipt.json` aside, and the same report (85 checks, no FAIL). Each took 53 and 140 minutes on a busy machine
- Round 5 enumerated 137 items and found one: `glacier` and `lake_cover` count only what the atlas draws, which stops at the BC border. Settled by measure: 142 lakes and 330 glaciers touch the border and none has any area past it beyond rounding. Words only
- The review ends by enumeration: the 11 columns that describe the ground upstream, each given a verdict against the built files and the polygons' areas

- The final build, at 2d6ef8a9: every data table is the same bytes as the two before it; the README, the dictionary, the manifest, the zip and the receipt alone differ, as round 5's words say they should. Report committed
- `devtools::check()` in a checkout of its own: 4,115 pass, one failure and one note, neither this branch's (the failure is in `findings.md`; the note is two help pages' long example lines)

### Next

1. `WET_TDS_PLANT=all` on the final files, each fault stopped by its own check
2. The page, which the owner reads before it goes up
3. `/planning-archive`, `/gh-pr-push`
