# Progress — Backlog move 28: Ship zone-line blending, the refit and republish (#266)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `266-backlog-move-28-ship-zone-line-blending` off origin/main
- Scaffolded PWF baseline from issue #266 with the drafted phases
- Plan review run before the baseline (park review): 1 blocker and 19 other findings, each probed in the code and folded into `task_plan.md`; record in `planning/active/review-plan.md`
- Next: parked 2026-12-03; paste the block under ## Phases 1 and 2, 2026-12-03 (resumed on m1, worktree wet-266)

- Main merged at e116ccbd (CLAUDE.md, NEWS.md and backlog only: no plan file moved). The owner's four gate answers read from the issue body (all as recommended) and recorded. Both members FREE.
- Phase 1: tag `zone-candidates-record` on 045eb580 pushed; `R/wet_zone_soft.R`; tests moved and three added; commit 93ae4b0a. Code check rounds 1-3 Clean.
- The owner approved deleting `_pre208` on m4 (40 GB, md5-identical segment tables) at the Phase 3 preflight: m4 had 57 GB free against about 44 GB for the run, outputs and daily table plus 32 GB for a separate publish tree.
- Phase 2: the rule registered alone at 0d696b28 (its tests fail on four planted defects). The sampler, its copy (copy test fails on a one-word change), the grid, the run comparison, the acceptance script, the descriptions and comments. Code check rounds 4-6 and the enumeration of 16 guards (`review-enumeration.md`): round 4 found a bug (R1 (c) read from `fits.rds` when R2 failed) and five fragile spots, round 5 three more of one mechanism (a guard keyed on a token narrower than what it guards), round 6 two inside round 5's fixes (a `deparse()` stamp, a cache line read from the working copy). Fixes: R2 first; `zone_dist.tif` identical to move 16's distances; the pooled test matched to its run; git calls that stop; the rule held to its commit; the cache held to the report's line at the tag; the step functions held to the tag; a stamp of the band, cap and share code's parser tokens beside `zone_dist.tif`, checked by every reader.
- Toy runs of `scripts/wb_refit_accept.R --run` in throwaway worktrees: a clean pair and a difference within tolerance pass; nine planted run defects, a changed distance file, a wrong stamp, the wrong cache, an extra sample, an untracked script and an edited rule are each refused or fail.
- Full suite at Phase 2 before the review fixes: 4,416 passed, 1 failed (the live ECCC test). Six review agents so far (rounds 1 to 6), past the five the conventions name: rounds 4 to 6 each found real defects in the acceptance script.

### Resume into a fresh session

## Phases 1 and 2, 2026-12-03 (resumed on m1, worktree wet-266)

- Main merged at e116ccbd (CLAUDE.md, NEWS.md and backlog only: no plan file moved). The owner's four gate answers read from the issue body (all as recommended) and recorded. Both members FREE.
- Phase 1: tag `zone-candidates-record` on 045eb580 pushed; `R/wet_zone_soft.R`; tests moved and three added; commit 93ae4b0a. Code check rounds 1-3 Clean.
- The owner approved deleting `_pre208` on m4 (40 GB, md5-identical segment tables) at the Phase 3 preflight: m4 had 57 GB free against about 44 GB for the run, outputs and daily table plus 32 GB for a separate publish tree.
- Phase 2: the rule registered alone at 0d696b28 (its tests fail on four planted defects). The sampler, its copy (copy test fails on a one-word change), the grid, the run comparison, the acceptance script, the descriptions and comments. Code check rounds 4-6 and the enumeration of 16 guards (`review-enumeration.md`): round 4 found a bug (R1 (c) read from `fits.rds` when R2 failed) and five fragile spots, round 5 three more of one mechanism (a guard keyed on a token narrower than what it guards), round 6 two inside round 5's fixes (a `deparse()` stamp, a cache line read from the working copy). Fixes: R2 first; `zone_dist.tif` identical to move 16's distances; the pooled test matched to its run; git calls that stop; the rule held to its commit; the cache held to the report's line at the tag; the step functions held to the tag; a stamp of the band, cap and share code's parser tokens beside `zone_dist.tif`, checked by every reader.
- Toy runs of `scripts/wb_refit_accept.R --run` in throwaway worktrees: a clean pair and a difference within tolerance pass; nine planted run defects, a changed distance file, a wrong stamp, the wrong cache, an extra sample, an untracked script and an edited rule are each refused or fail.
- Full suite at Phase 2 before the review fixes: 4,416 passed, 1 failed (the live ECCC test). Six review agents so far (rounds 1 to 6), past the five the conventions name: rounds 4 to 6 each found real defects in the acceptance script.

### Resume

```
Continue wet#266 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `266-backlog-move-28-ship-zone-line-blending`,
parked 2026-12-03 by `/planning-init wet#266 park review`, branched from origin/main at 07ac221.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[266-backlog-move-28-ship-zone-line-blending]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-266 266-backlog-move-28-ship-zone-line-blending and cd there
git checkout 266-backlog-move-28-ship-zone-line-blending   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- CLAUDE.md NEWS.md README.md R/wet_wb_fit.R R/wet_zone_soft.R data-raw/chinook_sites_data.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- data/checks/channel_scale_pilot_20260717.txt data/checks/discharge_publish_20260717.txt   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- data/checks/gauge_monthly_compare_20260717.txt data/checks/pcic_coverage_20260717.txt   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- data/checks/wb_fit_accept_20260717.txt data/checks/wb_province_run.txt data/checks/wb_refit_accept_20260717.txt   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- data/checks/wb_refit_changes_20260717.txt data/checks/wb_zone_candidates_20260717.txt inst/receipt/discharge_fwa_v1.yaml   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- inst/vignette-data/chinook_sites_values.rds inst/vignette-data/monthly_values.rds inst/vignette-data/segment_map.rds   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- inst/vignette-data/segment_values.rds planning/backlog.md research/README.md research/discharge_publish.md   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- research/monthly_error.md research/segment_group.md research/water_balance_method.md research/wb_runoff_annual.png   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/discharge_publish.R scripts/discharge_publish_own.R scripts/pcic_routed_compare.R scripts/segment_daily_output.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/segment_group.R scripts/segment_output.R scripts/wally_compare.R scripts/wb_aet_compare.R scripts/wb_cv_lib.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/wb_fit_accept.R scripts/wb_fit_lib.R scripts/wb_gauge_diversion.R scripts/wb_map.R scripts/wb_output.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/wb_pooled_test.R scripts/wb_province.R scripts/wb_refit_accept.R scripts/wb_refit_accept_rule.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/wb_run_compare.R scripts/wb_score_md5.R scripts/wb_shape_daily.R scripts/wb_share_donor.R scripts/wb_share_snow.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/wb_small_basin.R scripts/wb_term_diagnose.R scripts/wb_validate.R scripts/wb_zone_candidates.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- scripts/wb_zone_candidates_lib.R scripts/wb_zone_candidates_rule.R tests/testthat/test-publish_own.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- tests/testthat/test-sample_group_copy.R tests/testthat/test-wb_refit_accept_rule.R   # plan files that moved on main since the park
git diff --name-only 07ac2218b2368c6deb0b888d86fc7e9fba8574b4 origin/main -- tests/testthat/test-wb_zone_candidates_lib.R tests/testthat/test-wet_zone_soft.R vignettes/segment-discharge.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/266 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-03 or later (UTC) holds my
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
