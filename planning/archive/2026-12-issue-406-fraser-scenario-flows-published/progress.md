# Progress — Backlog move 55: The Fraser's scenario flows published (#406)

## Session 2026-12-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `406-backlog-move-55-the-fraser-s-scenario-fl` off origin/main
- Scaffolded PWF baseline from issue #406 with the drafted phases
- Next: parked 2026-12-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#406 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `406-backlog-move-55-the-fraser-s-scenario-fl`,
parked 2026-12-30 by `/planning-init wet#406 park review`, branched from origin/main at eb215ca.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[406-backlog-move-55-the-fraser-s-scenario-fl]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-406 406-backlog-move-55-the-fraser-s-scenario-fl and cd there
git checkout 406-backlog-move-55-the-fraser-s-scenario-fl   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- planning/backlog.md DESCRIPTION NEWS.md README.md CLAUDE.md R/wet_catalog.R R/wet_db_load.R R/wet_segment_monthly.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- R/wet_segment_daily.R man/wet_catalog.Rd man/wet_db_load.Rd man/wet_segment_monthly.Rd man/wet_segment_daily.Rd   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- scripts/scenario_publish.R scripts/scenario_publish_lib.R scripts/scenario_output.R scripts/scenario_output_lib.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- scripts/scenario_basis_lib.R scripts/segment_flow_lib.R scripts/segment_flow_check_lib.R scripts/segment_lut_area_lib.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- scripts/segment_lut_area.R scripts/segment_traits.R scripts/segment_traits_lib.R scripts/pcic_routed_lib.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- scripts/air_publish_lib.R scripts/temp_trait_candidates_lib.R scripts/temp_flow_lib.R scripts/discharge_publish.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- scripts/discharge_publish_own.R scripts/wb_fit_lib.R tests/testthat/helper-scenario.R tests/testthat/helper-discharge.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- tests/testthat/test-scenario_publish_lib.R tests/testthat/test-scenario_output_lib.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- tests/testthat/test-segment_flow_check_lib.R tests/testthat/test-wet_catalog.R tests/testthat/test-wet_db_load.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- tests/testthat/test-wet_segment_monthly.R tests/testthat/test-wet_segment_daily.R tests/testthat/test-publish_own.R   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- tests/testthat/test-worker_exports.R data/checks/scenario_output_20260717.txt data/checks/scenario_basis_20260717.txt   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- data/checks/segment_output_20260717.txt data/checks/scenario_publish_20260717.txt   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- inst/receipt/discharge_scenario_fwa_v1.yaml inst/vignette-data/monthly_values.rds research/pcic_scenarios.md   # plan files that moved on main since the park
git diff --name-only eb215ca9f9ebc892c547eb0411b63c15280d91c8 origin/main -- research/discharge_publish.md research/README.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-406.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/406 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-30 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-30 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #406 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:406-backlog-move-55-the-fraser-s-scenario-fl&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:406-backlog-move-55-the-fraser-s-scenario-fl&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:406-backlog-move-55-the-fraser-s-scenario-fl&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-31 (UTC): resumed, and the owner's answers recorded

- Resumed from the park: only `CLAUDE.md`'s generated conventions had moved on main; merged at ad4026a7. The twelve answers
  are in the plan (8935c9c5), every one (a).
- **Phase 1 done** (d7064e04, and its record at 2364452e): `scripts/scenario_publish_lib.R` and its tests; every hold passed;
  the edge is the three segments expected. The two issues that waited on the answers carry them.
- **Phase 3 done** (2364452e), before Phase 2's release, as the plan allows: readers, loader, catalogue, help pages and tests.
  Every earlier test of the four files passes unedited. The code-list tests of the air tree, the catchment tree, the trait
  candidates and the flow forms pass.
- **Phase 2 open:** crate's issue is NewGraphEnvironment/crate#104, on branch `104-discharge-scenario-schema`, not pushed.
  Reviews 1 and 2 are fixed there (f7ab318, 45e5cd6). Round 2's finding was inside round 1's fix, so round 3 is an
  enumeration of every sentence the branch wrote, and it is running. After it: the round's fixes, the pull request with
  `Bump: minor`, the merge and the release (answer 10), the install, then wet's `DESCRIPTION`.
- **Next here:** Phase 4, by the design at the end of `findings.md`: `scripts/segment_flow_check_lib.R`'s named set, the
  receipt declaration, the lib's rows, ensemble, writer and checks with tests, then `scripts/scenario_publish.R`.

## Session 2026-12-31 (UTC), later: Phase 4's library, crate's rounds 3 and 4

- **Phase 4, library half done** (0eb0a45d): `scripts/scenario_publish_lib.R` (rows, ensemble, part writer, the checks on written
  parts, the gauge lines, the five plants, `sp_code_files`), `scripts/segment_flow_check_lib.R`'s `sfc_scaled`, and
  `inst/receipt/discharge_scenario_fwa_v1.yaml`. Tests: `test-scenario_publish_lib.R` 88 pass with crate's branch installed,
  `test-segment_flow_check_lib.R` 59 pass.
- **Phase 2:** crate#104's round 3 enumerated 95 sentences: six true only of part, fixed at 2a65ad7; one was inside round 1's
  fix, so round 4 enumerates again and is running. crate's whole suite passes on 2a65ad7 (31 files, 3,307 expectations). Then:
  the pull request (`Bump: minor`), the merge and the release, the install, wet's `DESCRIPTION`.
- **Next here:** `scripts/scenario_publish.R` (BUILD and PUBLISH, laid out as `scripts/segment_traits.R`), the test that derives
  `sp_code_files`, `scripts/scenario_publish.R` in `scripts/discharge_publish_own.R` and in `test-worker_exports.R`; then the
  trial with its plants, two full builds at one commit, and the report.
- **Phase 4's build script written** (`scripts/scenario_publish.R`), and a two-group trial with every plant passes; crate's round 4
  fixed by cutting (b868394), round 5 running. The full build waits on crate's release.
- **Phase 2:** crate's review closed at round 5, an enumeration of 38 sentences, clean. crate PR #105 is open, its checks green and its
  state clean; the merge and release run under the owner's answer 10. After them: install that release, `DESCRIPTION`'s
  `crate (>= 0.28.0)` to the new version, tick Phase 2.
- **Phase 4:** the batch's members were free when re-checked (2026-12-31, FREE #398). A trial over GUIC and MUSK stopped where the
  script read the gauges with no `conn` (fixed at 84a79243); the 12 gauge lines read from that trial's tree are the scenario
  report's as printed. A one-group trial over GUIC with every plant is running. **Next:** the full build twice at one commit
  (`WET_PROVINCE_RUN`, `WET_FWAPG_COMMIT=5d50cc1`, `WET_WORKERS=3`), the report committed, then the owner opens the prefix.
- **Phase 6 begun early:** `research/pcic_scenarios.md`, `research/discharge_publish.md`, `CLAUDE.md` and `NEWS.md` written (745dc480); two
  sentences say the tree is not built or uploaded and change when it is. `research/README.md` and issues #398 and #399 are left.
- **Phase 2 done:** crate PR #105 merged (802522f), v0.29.0 released (55d411a) with its checks green, and installed; wet asks for
  `crate (>= 0.29.0)`. "Only under answer 4 (b) or 8 (b)" in Phase 4 does not apply: both answers were (a).
- The one-group trial over GUIC passes every check and shows every plant. The check of a part is about 3 s of CPU per million
  rows; a busy machine makes it 10 times that, so the full build is hours. It runs from a second worktree at one commit, so
  this one can be edited meanwhile.
- **Code review, round 1** (`review-round1.md`): three bugs and two fragile points, all accepted. (1) the Postgres reader takes a
  scenario's subset from the table comment, which names only the last load; (2) a load limited by `groups` turns off the "not
  loaded" stop for a forcing; (3) the source description misstates the area rule, so the tree is built again; (4) any error
  reading the public manifest is reported as "no published build"; (5) CLAUDE.md on which trees an edit stales.
- **Build 1** (worktree `wet-406-build`, commit 08fd648a, log `build_1.log`) goes on as a full-size rehearsal: its parts should
  equal the later builds', its manifest's description is wrong. The two builds that count are made after the review closes.
- **Round 1 fixed:** the reader takes each scenario's subset from the record of loads, a forcing with no rows stops whatever the
  load's groups were (four expectations failed before, pass after), the source description uses the rule's own words, the live
  line names the HTTP status (the bucket answers 403 for a file it does not hold, so 404 alone could not be the test) and any
  other failure stops the run, and CLAUDE.md names which tree each file stales. `sp_facts()`, which only Phase 1's one-off
  check used, is gone; the scenario report counts segments, not polygons, so the build could not hold to it.
- **Round 2** (`review-round2.md`): three bugs and five fragile points, all fixed; three sat inside round 1's fixes, so the loop
  ends only by an enumeration. The two guards hit twice were rebuilt rather than patched: a load that names every forcing is
  recorded as whole, so a `forcing` in the record means a real subset; and the table comment answers only for the scenario it
  names, a read of another saying that what was loaded is not known. The live address is read before the parts are made, and
  the load check makes the schema itself, so it cannot drop somebody else's. PUBLISH was traced, not run: a rerun recovers.
- **Round 3** (`review-round3.md`), an enumeration of 1,080 table states and 344 sentences: two bugs and four fragile points, all
  fixed: the citation gives both download dates (1981-2010 on 19 December, 2011-2099 on 28 December), the manifest names the
  twelve runs with their members, the loader knows the tree by the dataset as well as by the catalogue's attribute, two stale
  sentences on the stored form, the sentence and NEWS on a scenario a table does not hold, the workers' memory. The help's
  example moves to a gauge with no glacier above it, 08JE001 on the Stuart River.
- **Build 1**: the twelve model parts are written and checked at 6:18 UTC on 2026-12-31, 101 minutes on 3 workers.
- **Build 1 finished at 7:13 UTC on 2026-12-31 and stopped on its own checks**, the manifest held back: seven checks of the
  models' parts and three of the ensemble's failed. The parts are right (the gauges, the readers and the load agree with the
  scenario report); the check was wrong. Arrow's writer caps a row group at 1,048,576 rows, so 11 of the 69 watershed groups
  take more than one (82 row groups in all), and the check took one a group and read the wrong ones from the first split on.
  No small trial reaches the cap. Writer and check now share `sp_row_group_max`, with a test at a small cap; the parts' bytes do
  not change, so their md5s in that run's report are what the next builds should give: tree parts md5
  4f88e376ab5cdfda8d2044c4e1d20103.
- **Round 4** (`review-round4.md`), an enumeration of round 3's fixes: one stale sentence in `research/pcic_scenarios.md` and
  the reader refusing a catalogue put through `subset()`, both fixed. `wet_catalog()`'s help gives the tree's address.
- **Next:** round 5 (an enumeration of these fixes), one full-size part through the repaired check, the rest of the test
  suite (run from the worktree `wet-406-test` at 01cc8fc6), then the two builds at one commit, their report committed, the
  prefix opened by the owner, PUBLISH, then Phase 6 and the PR.
- **Round 5** (`review-round5.md`), an enumeration of round 4's fixes and the row-group repair: no bug; three fragile points,
  fixed: a scenario catalogue filtered to no parts says so, the new test skips without the schema as its siblings do, and the
  help counts four published trees. The help is true from the upload on, which comes before the merge: **if the merge ever comes
  first, the fourth item says what is not so yet.** The repair is right: arrow's cap is 1,048,576 rows, 52 right parts pass and
  every wrong value or row is seen.
- One full-size part through the repaired check: 51,987,052 rows, none differing. Build 2 was stopped minutes in, before it
  wrote a part, and starts again at the commit after round 5.
- **Round 6** (`review-round6.md`), an enumeration of round 5's fixes: clean, so the review of the code ends there. **The verdict
  is not written yet:** the build's report, and the sentences that change with the upload (`NEWS.md`, `CLAUDE.md`'s "Published by
  wet", the README), are outside `planning/` and `research/`, so they need a closing round of their own, and then step 4b's block
  records `enumeration`, the rounds run, and that fixes had defects inside them.
- **Builds 2 and 3** run one after the other at f758cece from the worktree `wet-406-build` (started 8:08 UTC on 2026-12-31),
  their reports compared byte for byte. **Next:** commit the report from there, the owner opens the prefix, PUBLISH from that
  worktree's commit or a later one with no file in `sp_code_files` changed, then the texts, the closing round, the archive, the PR.
- **12:03 UTC on 2026-12-31:** the bucket prefix `discharge_scenario/*` is open to anonymous reads (question 12): the live
  policy lists it, and nothing is under it yet. Listing stays closed and a missing file answers 403, so the read back goes by
  the manifest's own paths. Build 2 finished with 0 failed checks; build 3 is running. **Next:** the two reports compared, the
  report committed, the one load of a whole pathway, then PUBLISH.
- **Builds 2 and 3 agree** (6:05 AM Vancouver, 13:05 UTC, 2026-12-31): the two reports are byte-identical, 0 failed checks,
  tree parts md5 4f88e376ab5cdfda8d2044c4e1d20103, build 1's. The report is committed. Next, the one load of a whole pathway's
  default rows, then PUBLISH.
- **One pathway loaded whole** (RCP 8.5's default rows, every month and period, the schema dropped after): 51,987,052 rows of
  999,751 segments, the part's own counts, and the same total flow to the nine digits printed; 19 minutes on a busy machine,
  10 GB with its indexes. The script then ended on a read of its own that named no `period`, which the reader refuses by
  design; the load was not run again for it. Log `full_load_rcp85.log`.
- Members re-check before Phase 5: #398 free. PUBLISH next.
- **Published 2026-12-31, 13:40 UTC** (6:40 AM Vancouver): 14 parts, the receipt and the manifest uploaded from f758cece's build,
  every file verified through an anonymous read. Read back with no credentials: the 14 parts and their digest, and at 08JE001
  under RCP 8.5 the default's 1981-2010 year (109.960 m3/s) and the six models' median change to 2070-2099 (+25.439), as the
  scenario report prints them. Logs `publish.log`, `readback.log`.
- **Phase 6:** members re-checked (#398 free); `NEWS.md`, the README, `CLAUDE.md`, `research/pcic_scenarios.md`,
  `research/discharge_publish.md` and `research/README.md` say the tree is published; #398's body rewritten; #399 already
  holds the form its build takes. Next: the closing review round over the report and these texts, the verdict, the archive, the PR.
- **Round 7** (`review-round7.md`), the closing enumeration over the report and the published texts: 70 items, 68 right; two
  sentences in `research/` corrected (how the upload was checked; the bucket's versioning). Round 8 reads the two corrections.
- **Round 8** (`review-round8.md`), an enumeration of round 7's two corrections and what depends on them: 36 items, one sentence
  not right (a storage charge that can no longer apply), cut rather than reworded. The loop ends there.
