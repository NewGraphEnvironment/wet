# Progress — Backlog move 29: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read (#267)

## Session 2026-12-05

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `267-backlog-move-29-geoglows-at-the-gauges-t` off origin/main
- Scaffolded PWF baseline from issue #267 with the drafted phases
- Next: parked 2026-12-05; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#267 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `267-backlog-move-29-geoglows-at-the-gauges-t`,
parked 2026-12-06 by `/planning-init wet#267 park review`, branched from origin/main at d722b77.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[267-backlog-move-29-geoglows-at-the-gauges-t]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-267 267-backlog-move-29-geoglows-at-the-gauges-t and cd there
git checkout 267-backlog-move-29-geoglows-at-the-gauges-t   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d722b77e8447318507ece5aa876a8830a1e7d08b origin/main -- scripts/runoff_products_compare.R scripts/runoff_products_rule.R tests/testthat/test-runoff_products_rule.R   # plan files that moved on main since the park
git diff --name-only d722b77e8447318507ece5aa876a8830a1e7d08b origin/main -- scripts/geoglows_crosswalk.R data/checks/runoff_products_compare_20260717.txt data/checks/geoglows_crosswalk_20260717.txt   # plan files that moved on main since the park
git diff --name-only d722b77e8447318507ece5aa876a8830a1e7d08b origin/main -- research/runoff_products.md research/runoff_prior_art.md research/README.md research/pcic_scenarios.md   # plan files that moved on main since the park
git diff --name-only d722b77e8447318507ece5aa876a8830a1e7d08b origin/main -- research/water_balance_method.md research/discharge_publish.md inst/vignette-data/monthly_values.rds scripts/wb_cv_lib.R   # plan files that moved on main since the park
git diff --name-only d722b77e8447318507ece5aa876a8830a1e7d08b origin/main -- scripts/wb_fit_lib.R scripts/wb_zone_candidates.R scripts/station_regulation_rule.R CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/267 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-06 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1 and Phase 3, 2026-12-06 (headless resume)

- Resumed on m1 in worktree wet-267; nothing on main moved since the park; members check FREE for #244, #258, #265.
- Read the owner's gate answers from #267 (OWNER, 2026-12-06): 1 and 2 the recommended sets, 3 two PRs. PR 1 is Phases 3–4.
- Phase 3: GEOGLOWS's documentation read (findings.md); Amendment 1 appended after `rp_period_ratio()` with lines 1–186 byte-identical; functions `rp_xwalk_eligible()`, `rp_xwalk_pick()`, `rp_geo_fill()`, `rp_geo_missing()`, `rp_geo_mean()`, `rp_geo_daily_mean()`, `rp_geo_plumbing_pick()`, `rp_depth_mm()` and the pinned projection strings; 18 test blocks, each guard shown to fail with its bug planted.
- Review: an independent read (30 items, all folded) and six `/code-check` rounds; rounds 2–6 each found a defect inside the previous fix, one mechanism (a named quantity passing through a step a script picks), ended on a 29-place enumeration (`review-round6.md`). Seven reviewer agents in all, over the five-per-task bound.
- Commit: the registration (this commit).
- Next: Phase 4, the crosswalk script, in a later run (budget).

## Phase 4 and the branch review, 2026-12-06 (second resume, attended, m1)

- Resumed in worktree wet-267; origin/main had not moved. `/code-check branch` on round 6's unreviewed fixes: rounds 7–11 each found a defect inside the previous fix, the mechanism round 7 named (a fix registers a property of one step and assumes its neighbour reads the same thing). Rounds 8–11 walked every path from a scored number to the bucket's bytes, and the walk ended with nothing open (885ae549, the registration).
- Phase 4: `scripts/geoglows_crosswalk.R` built and run on m1 (`WET_DATA_ROOT` = the main checkout's `data/`, `data/wb` by symlink, province run 768876badf). Two runs stopped on registered guards and forced re-registrations before any discharge (a2984324, 38c4320e); one stopped on a script fault (the mirror lacked `.zgroup`). 217 of 315 gauges matched. The report was byte-identical on a rerun (runs 6/7, then 8/9 after round 12's fixes). The fetch log (`data/logs/267/geoglows_fetch.tsv`, 16 rows) holds no Q chunk.
- Round 12 reviewed the crosswalk script against every clause of the amendment that governs it (39 rows): three rows were open, none able to move a pick, all fixed (b4f0cd48 and the script's metadata checks). Rounds 13 and 14 each found the fresh-fetch sentence one axis short (b43f8c12, then d8233ea3, which quantifies over every object a scoring run reads); round 15 enumerated the 15 objects and values a scoring run reads, 13 pinned and 2 carried into Phase 5 as scoring-run steps. The report was rebuilt under each re-registration, byte-identical on each rerun, the table's text md5 unchanged (76da1cfb).
- Reviewer agents: rounds 7–15 make nine this session, on top of the seven before it (rounds 1–6 and the amendment read); far over the five-per-task bound, each round finding a defect inside the previous fix until the walk closed.
- Next: PR 1 (Phases 3–4); PR 2's issue carries Phases 1, 2 and 5–7.
