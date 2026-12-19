# Progress — Backlog move 38: The temperature baseline on the logger pool (#295)

## Session 2026-12-17

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `295-backlog-move-38-the-temperature-baseline` off origin/main
- Scaffolded PWF baseline from issue #295 with the drafted phases
- Next: parked 2026-12-17; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#295 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `295-backlog-move-38-the-temperature-baseline`,
parked 2026-12-17 by `/planning-init wet#295 park review`, branched from origin/main at 2070300.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[295-backlog-move-38-the-temperature-baseline]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-295 295-backlog-move-38-the-temperature-baseline and cd there
git checkout 295-backlog-move-38-the-temperature-baseline   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- scripts/temp_baseline_loggers.R scripts/temp_baseline_loggers_lib.R scripts/temp_baseline_loggers_rule.R   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- tests/testthat/test-temp_baseline_loggers_rule.R tests/testthat/test-temp_baseline_loggers_lib.R   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- data/checks/temp_baseline_loggers.txt scripts/temp_baseline_traits.R scripts/temp_baseline_lib.R   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- scripts/temp_baseline_rule.R scripts/temp_baseline.R scripts/temp_fill_validate.R scripts/wb_fit_lib.R   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- scripts/temperature_bayesian_alignment_check.R tests/testthat/test-temp_baseline_lib.R R/wet_logger_daily.R   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- R/wet_temp_daily.R R/wet_cv_folds.R R/wet_station_snap.R inst/extdata/temp_loggers/nhg_15053907_sites.csv   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- inst/extdata/temp_loggers/nhg_15053907_placement.csv inst/extdata/temp_loggers/ubr_20261204_sites.csv   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- inst/extdata/temp_loggers/ubr_20261204_placement.csv data/checks/temp_baseline.txt data/checks/temp_baseline_frame.txt   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- data/checks/temp_baseline_recover.txt research/station_temperature_fill.md research/temperature_bayesian_alignment.md   # plan files that moved on main since the park
git diff --name-only 2070300826a7c117bac6e59de3c6a5f5dca94032 origin/main -- research/temperature_network_model.md research/README.md CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/295 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-17 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-17 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #295 outside a code span (add it with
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

## Resume, 2026-12-17

- origin/main (the #346 backlog pass) merged at 23f30669; no file the plan names moved since the park
- Open decision 1 answered in #295's body (option a) and recorded; no open decisions left
- Phase 1 built and reviewed in three rounds (`review-round1.md` to `review-round3.md`), not registered: round 3 found two sites placed on the wrong stream, written as open decision 2, which the rule's text waits on
- Open decision 2 answered (option a): both Nechako placements corrected, the series report rerun (only its placement lines moved), the two watersheds added to the cut (282, kept beside the old one); the rule's series md5 and its counts updated
- Review round 4: NHG_01FW014's stream is not settled by its point, so it is unplaced rather than corrected; all 44 placed sites listed against their streams; the series report rerun

## Phase 1, 2026-12-17
- Completed: the rule registered at 20845f71 (its commit holds the rule, its test and the stub); the lib and its tests; the two Nechako placements settled first
- Reviews: rounds 1 to 4
- Next: Phase 2, the script body, the derived code list, the inputs and the scores

## Phase 2, 2026-12-17 (in progress)
- Completed: the script's body and the derived code list; the inputs read once (`data/temp_baseline/loggers/inputs_945071b640.rds`); the real run, twice, byte-identical (logs `data/logs/295/loggers_run*.log`)
- Started of Phase 3: the alignment check's entries, the seven `logger_*` rows and its dated log (PASS with the quotes checked)
- Next: Phase 2's last box (three of the report's numbers held to another path), then Phase 3: `research/station_temperature_fill.md` (3,817 words is its cap: pay for new text by cutting), `research/temperature_network_model.md` line 53 (its order counts are stale: now 0 on order 1 or 2, 8 on 3 or 4, 36 on 5 to 8 of 44), `research/README.md`, `CLAUDE.md` (order of the logger scripts; `checked` in `scripts/temp_loggers.R`; alignment scope), `NEWS.md`, #253's and #295's bodies (the decisions on the two placements, and "outside the gauge network, mostly mid-sized streams")
- Then: `/code-check branch` from round 5 (rounds 1 to 4 are on disk; rounds 2 and 4 found defects inside a fix, so the loop ends by enumeration, not a clean round), `/planning-archive`, `/gh-pr-push`; the PR body says the owner's "correct both" was carried out for one site and the other left unplaced, and why; file an issue on which stream NHG_01FW014 is in
- To run here: `WET_PGHOST=127.0.0.1`; `data/wb/768876badf/upstream` links to the 282-watershed cut `upstream_bundle_768876badf_295`

## Phase 3, 2026-12-17
- Completed: Phase 2's last box; the logger sites' section in `research/station_temperature_fill.md`, the network-model file, the index, `CLAUDE.md`, `NEWS.md`; the alignment check on both files; #253's and #295's bodies
- Review round 5 (the whole branch): the key of the cached inputs widened to all the code that reads them and their md5 printed; four sentences corrected. Two reads afresh from the archive, the cube and the atlas: the inputs, and the report, byte-identical, and equal to the first run's data
- Next: the enumeration that ends the review, the archive, the PR

## Close, 2026-12-17
- Completed: the review ended by enumeration after five rounds; the full test suite (5,434 checks, none failing) before round 5's fixes, the logger and gauge lib tests after them
