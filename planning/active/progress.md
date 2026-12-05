# Progress — Backlog move 28: Ship zone-line blending, the refit and republish (#266)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `266-backlog-move-28-ship-zone-line-blending` off origin/main
- Scaffolded PWF baseline from issue #266 with the drafted phases
- Plan review run before the baseline (park review): 1 blocker and 19 other findings, each probed in the code and folded into `task_plan.md`; record in `planning/active/review-plan.md`
- Next: parked 2026-12-03; paste the block under ### Resume into a fresh session

## Phases 1 and 2, 2026-12-03 (resumed on m1, worktree wet-266)

- Main merged at e116ccbd (CLAUDE.md, NEWS.md and backlog only: no plan file moved). The owner's four gate answers read from the issue body (all as recommended) and recorded. Both members FREE.
- Phase 1: tag `zone-candidates-record` on 045eb580 pushed; `R/wet_zone_soft.R`; tests moved and three added; commit 93ae4b0a. Code check rounds 1-3 Clean.
- The owner approved deleting `_pre208` on m4 (40 GB, md5-identical segment tables) at the Phase 3 preflight: m4 had 57 GB free against about 44 GB for the run, outputs and daily table plus 32 GB for a separate publish tree.
- Phase 2: the rule registered alone at 0d696b28 (its tests fail on four planted defects). The sampler, its copy (copy test fails on a one-word change), the grid, the run comparison, the acceptance script, the descriptions and comments. Code check rounds 4-6 and the enumeration of 16 guards (`review-enumeration.md`): round 4 found a bug (R1 (c) read from `fits.rds` when R2 failed) and five fragile spots, round 5 three more of one mechanism (a guard keyed on a token narrower than what it guards), round 6 two inside round 5's fixes (a `deparse()` stamp, a cache line read from the working copy). Fixes: R2 first; `zone_dist.tif` identical to move 16's distances; the pooled test matched to its run; git calls that stop; the rule held to its commit; the cache held to the report's line at the tag; the step functions held to the tag; a stamp of the band, cap and share code's parser tokens beside `zone_dist.tif`, checked by every reader.
- Toy runs of `scripts/wb_refit_accept.R --run` in throwaway worktrees: a clean pair and a difference within tolerance pass; nine planted run defects, a changed distance file, a wrong stamp, the wrong cache, an extra sample, an untracked script and an edited rule are each refused or fail.
- Full suite at Phase 2 before the review fixes: 4,416 passed, 1 failed (the live ECCC test). Six review agents so far (rounds 1 to 6), past the five the conventions name: rounds 4 to 6 each found real defects in the acceptance script.

## Phase 3, 2026-12-03 (m4, worktree wet-266 at 2830e93a)

- Preflight (from 23:37 UTC): branch pushed at 2830e93a, members FREE; m4 worktree `wet-266` clean at that commit, its own `data/wb/` holding only `stations_20260717.rds` (md5 e0f7d84a…, equal to the main checkout's), the inputs linked from the main checkout; the old run 768876badf complete with `fit_20260717/` and no `aet_decision.txt`; all 246 of its samples carry zone columns; move 16's caches present (`dist_41251c5931.tif`, 236 samples under `sample/98058241c3/`, `upstream/b6c9c70a39/`); the ten groups move 16 did not sample: KEEC KTSU LRDO MBNK NAHR NAKR NBNK PORI SHER SKGT. `_pre208` deleted after its names and sizes matched the current tables and #208's before and after md5 lists were equal; 99 GB free after. fwapg answers on 5432 with both PCIC runs; HYDAT 20260717 in the cache; R 4.5.2, terra 1.9.46, GDAL 3.8.5, sf 1.1.2.
- Smoke test (23:38-23:42 UTC, run key 042b51cc4a): layers 1.5 min, distances 2.3 min, two groups 12 s. BULK (20,970 polygons, 10 zone columns) and SALR (4,587, 4): largest difference from move 16's 20 km columns 0, zone column sets equal, every other column identical to the old run's; `zone_dist.tif` identical to move 16's `dist_41251c5931.tif` layer by layer; `layers.tif` values identical to the old run's.
- Full run 23:43-23:58 UTC (14.6 min: 244 groups sampled, then the accumulation, under a concurrent build of another move on the same machine); new run key 042b51cc4a. The smoke and full logs, in that order, are `data/checks/wb_province_run.txt`.
- `scripts/wb_refit_accept.R --run` (00:00 UTC, log `data/logs/266/refit_accept_run.log`): 246 groups in the new run, 236 sampled by move 16, none without zone columns in either run; `zone_dist.tif` identical to move 16's `dist_41251c5931.tif`; largest difference from move 16's 20 km shares 0; largest difference of a row's zone sums from the old run's 3.64e-12; every other value identical; R1 (a) and (b) hold.

## Phase 4, 2026-12-04 (m4)

- `pooled_variant.txt` carried from the old fit (md5 994d6a7e…, equal); the old fit holds no `aet_decision.txt`, so none carried.
- Pass A (00:01-00:08 UTC, `data/logs/266/refit_a.log`): ten variants scored (about 16 s each); `scripts/wb_aet_compare.R` picked cfu (3.5 min); `scripts/wb_validate.R cfu`; `scripts/wb_pooled_test.R` fixed `none` again (decision gauges: other 76.3 %, none 46.2 %), `pooled_variant.txt` unchanged, so the comparison was not run again.
- Pass B (00:08-00:11 UTC, `refit_b.log`): ten variants and cfu again under the test. cfu's headwater gate passes (30.57 % against raw 30.69 %; the old fit kept its adjustment by the margin arm, 30.72 % against 30.69 %); fu35 keeps it by the nested arm.
- `scripts/wb_refit_accept.R` (00:13 UTC): VERDICT ships. R1 (c) prints as the candidates' 20 km line in every field (headwater 30.57, nested 17.80, small 40.42, small median +16.5 %, step 6.27 mm against the shipped fit's 147.65 mm over 21,739 pairs, gate arm headwater); R2 cfu and none; R3 headwater MAE 30.72 to 30.57 over 238 gauges. The scoring md5 of both fits is df3280b5…: no scoring file moved.
- `scripts/wb_shape_daily.R cfu` (00:14-00:15 UTC): ships donor again, medians unchanged (flat 0.8994, spline 0.9768, donor 0.9824, basis 0.9796); only the run line and the window table's balance column moved. `scripts/wb_share_donor.R`: the breakdown rewritten. `fits.rds`: `share_method` donor, `share_spec` snow, as the old fit; `gate_arm` headwater (the old fit's margin).

## Phase 5, 2026-12-04 (m4, in progress)

- Main had not moved (no merge). `phase5a.sh` (00:17-00:27 UTC, `data/logs/266/phase5a.log`): `scripts/wb_output.R` (4 min), the grid check `data/logs/266/grid_check.R`, `scripts/pcic_routed_compare.R` with `WET_FWAPG_COMMIT=5d50cc1` (5.5 min). Their two reports: `data/checks/wb_output_20260717.txt`, `pcic_routed_compare_20260717.txt`.
- Grid check: over 2,442,250 cells the NA pattern is equal and `runoff_annual.tif` meets the raw balance plus move 16's `width_adj()` adjustment, floored, to 4.87e-4 mm (3.4e-6 relative); the check's bar of 1e-6 relative called it DIFFERS.
- Attributed (18:35-18:45 UTC, `data/logs/266/grid_attr.R`, `grid_attr8.R` and their logs): the grid rebuilt as `wb_output.R` builds it equals the tif once rounded to 4-byte floats (largest difference 0). Under terra's default temp datatype (4-byte) it differs from the reference by 4.5e-5 mm; with `terraOptions(datatype = "FLT8S")` by 9.1e-13 mm (2.8e-14 relative). The worst cell is where raw (167 mm) and the adjustment (-166 mm) cancel to 1.01 mm, so 4-byte rounding of the intermediate layers shows at 3.4e-6 relative there. The grid is the fit's; the bar was set for double arithmetic. `wb_output.R` left as it is: the tif feeds only the map.
- Routed report: its `table:` fingerprint line (40,524,444 rows, total 179854603.510890 m3/s) and every routed column are unchanged; only the balance columns and the run line moved. Both reports committed from m4.
- Member re-check: FREE #263, FREE #44. Main had moved: move 20 (#236, the temperature reader and the fill) and the backlog sweep (#275) merged at 05072d96; their code changes (`R/wet_temp_daily.R`, `R/wet_temp_fill.R`, four temperature scripts, `DESCRIPTION` 0.8.0) touch neither `code_files` nor the scoring files, and no output, segment or publish script calls them, so nothing reruns: merged at 87aa0663, before any table. The BUILD guards the segment and daily reports' commits only, so `wb_output.R` and the routed comparison stand.
- m4 disk: 71 GB free against about 71 GB for the segment table (1.3 GB as the old run's), the daily table (38 GB) and a separate publish tree (32 GB), with another session's build writing there. The owner approved deleting `data/wb/_pre163` (43 GB, run 92b893c4da); 105 GB free after.
- `scripts/segment_output.R` (18:44-18:57 UTC at 87aa0663, `data/logs/266/phase5b.log`): segment counts unchanged; picked routed 3,213,337 to 3,219,925 (70.9 % to 71.0 %), balance under the cut 163,700 to 157,112.
- `scripts/wb_refit_accept.R --changes` (21:41-21:45 UTC, `data/logs/266/refit_changes.log`): 2,590,572 of 3,223,412 watersheds with a value changed (80.4 %; median +1.86 mm, median absolute 13.44 mm); the major rivers' ratios within 0.02 of the old; month-0 pick moved at 10,656 of 4,532,843 segments (8,622 to routed, 2,034 to the balance).
- `scripts/segment_daily_output.R` (21:40-00:02 UTC at fd6df743, 142 min, `data/logs/266/phase5c.log`, EXIT=0): 246 group files, 39 GB (58 GB while its pieces were assembled; m4 fell to 33 GB free, 56 GB after). Its checks pass as before: the months rebuilt from the days to 1.17e-15, the balance's days summed to their months to 1.34e-15.
- The BUILD (00:04-03:47 UTC at a1f0a66c, 3 h 43 min, `data/logs/266/phase5d.log`, first line `BUILD run (no upload)`, EXIT=0; nothing uploaded): code guards passed (only `scripts/discharge_publish.R`, on `publish_own`, changed since either table); 512 parts, 33.35 GB, parts digest 7282f2f3; every cross-check ok and every value check 0 differing (15,040,448,264 values; largest 9.09e-13 and 3.64e-12 m3/s where a mean is recomputed); routed fingerprint unchanged. 130 of 512 parts byte-identical to the live build: 105 routed (96 daily, 9 monthly) where no pick moved, and 25 balance parts (17 daily, 4 segment monthly, 4 watershed). m4 fell to 14 GB free in the daily checks (Docker's image growing), 23 GB after. Report committed from m4 (5b45fbe6).

## Phase 6, 2026-12-04 (m4 for the map, m1 for the documents; while the daily table runs)

- `scripts/wb_map.R` (21:42 UTC, `data/logs/266/wb_map.log`): `research/wb_runoff_annual.png` redrawn, the same layout and legend as the old map (old copy `data/logs/266/wb_runoff_annual_old.png`). At province scale the two read alike; the steps are local. `data/logs/266/map_steps.R` picks the three 1-degree blocks where the mean absolute difference between horizontal neighbours across a zone line fell most (64 blocks with at least 60 such pairs) and draws both grids there with the zone lines (`map_steps.png`): 738 to 48 mm, 685 to 77 mm, 435 to 29 mm. In the shipped grid the colour class changes along the line; in the blended grid the gradient runs through it.
- `CLAUDE.md`, `NEWS.md`, `research/monthly_error.md` and its README row (c7030205). Split issues filed: (a) #284, the article bundles, the Gosnell reports, the three reports reading the live build, the group rebuilds and the segment-discharge gate check (it waits on the upload); (b) #285, the diagnostics reading the fit before blending and the `zp<k>` reword.
- `research/water_balance_method.md` section 0's figures handed to one subagent (21:46 UTC), confined to that file and `planning/active/claims-wbm.md`, its evidence list.
- `research/water_balance_method.md` section 0: the subagent re-read 209 figures (87 moved, 88 unchanged, 3 clauses reworded, 29 from reports not rerun, 1 unsourced; `planning/active/claims-wbm.md`). Checked: the three rewordings against the routed report and the acceptance report, the skill table row by row against `wb_validation`, the own-zone and pooled split. The unsourced dry-interior MAE computed from `cv_aet-cfu.rds` (the same code gives the old fit's 42.8 % and 92.8 %): 43.5 %, zone 24 93.7 %. Then the opening, item 9, the zone-steps bullet, the same-release acceptance rule, the follow-ups and the header; #89's 0.9 points kept as what was seen; the gate's main-stem record, the snow table and the small-basin paragraph marked as the fit before blending.
- After the BUILD: `research/discharge_publish.md` (built, not yet live), its README row, section 0's rerun list (the daily table and the BUILD); #263's and #44's bodies say what was built, what the acceptance report reads, and that the upload is owed. The reports not rerun are named in section 0's opening and go in the PR body.

- Full suite on m1 at 45240c80 (03:51-03:55 UTC): 4,504 passed, 0 failed, 5 skipped (the live snap tests that skip on an fwapg older than its `fwa_indexpoint()` migration).

- `/code-check branch` over the reports and documents since Phase 2 (rounds 7-9; rounds 1-6 were Phase 2's code). Round 7: 7 findings (the share is not linear; the snow block and the gauge comparison resting on reports not rerun; the map figures' source; the plateau report; #285's scope). Round 8: 5, two inside round 7's fixes, so the loop ended on an enumeration (`review-enumeration-docs.md`): every copy of how the blend works and what `zp<k>` holds, and every line naming a report not rerun. Round 9, over the post-BUILD edits: 5 (the upload must run from a commit holding the BUILD's report, since PUBLISH reads it at HEAD; #263 still called the share linear; three dated lines in `research/discharge_publish.md`); the enumeration extended to the issue bodies. Verdict: enumeration, 9 rounds, reviewed 157aacd9. Nine review agents in all on this branch, past the five the conventions name: rounds 4-9 each found real defects.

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
