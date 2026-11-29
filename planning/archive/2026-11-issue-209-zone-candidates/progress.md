# Progress — Backlog move 16: Zone adjustment candidates under one registered rule (#209)

## Session 2026-11-28

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `209-backlog-move-16-zone-adjustment-candidat` off origin/main
- Scaffolded PWF baseline from issue #209 with the drafted phases
- Next: parked 2026-11-28; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#209 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `209-backlog-move-16-zone-adjustment-candidat`,
parked 2026-11-28 by `/planning-init wet#209 park review`, branched from origin/main at 109f78e.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[209-backlog-move-16-zone-adjustment-candidat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-209 209-backlog-move-16-zone-adjustment-candidat and cd there
git checkout 209-backlog-move-16-zone-adjustment-candidat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- data/checks/wb_term_diagnose_20260717.txt data/checks/wb_small_basin_20260717.txt data/checks/wb_validation_20260717.txt   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- data/checks/runoff_products_compare_20260717.txt data/checks/wb_zone_candidates_20260717.txt scripts/wb_term_diagnose.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- scripts/wb_small_basin.R scripts/wb_small_basin_rule.R scripts/wb_cv_lib.R scripts/wb_fit_lib.R scripts/wb_score_md5.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- scripts/wb_validate.R scripts/wb_gate_rule.R scripts/wb_province.R scripts/wb_fit_accept.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- scripts/runoff_products_compare.R scripts/wb_zone_candidates.R scripts/wb_zone_candidates_rule.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- scripts/wb_zone_candidates_lib.R scripts/discharge_publish_own.R scripts/segment_output.R scripts/wb_output.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- scripts/segment_daily_output.R R/wet_wb_fit.R R/wet_wb_adjust.R R/wet_wb_raw.R R/wet_ws_sample.R R/wet_ws_fetch.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- R/wet_upstream_means.R R/wet_upstream_sums.R R/wet_flow_validate.R R/wet_pcic_url.R R/wet_pcic_fetch.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- tests/testthat/test-wb_small_basin_rule.R tests/testthat/test-wb_zone_candidates_rule.R   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- tests/testthat/test-wb_zone_candidates_lib.R research/monthly_error.md research/water_balance_method.md research/wally.md   # plan files that moved on main since the park
git diff --name-only 109f78ebe281bfb261140e42a48bd7f0c40ac4b6 origin/main -- CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/209 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-11-28 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-11-29 (on the machine with #45's caches)

- Owner's answers to open decisions 1 to 5 read from #209's body (OWNER, "Answered at the plan gate, 2026-11-29"), all as recommended; recorded in the plan (8caea931).
- members_check: #226, #199, #44, #178 all FREE.
- Preflight passed: pcic_key 114b40232c, eccc_key 174d11f64d, every #45 cache present, fwapg's discharge table 2,716,652 rows, port 9 refused.
- #45 rerun with PCIC's base at http://127.0.0.1:9 (log's first line shows it), 02:33 to 02:48 UTC: no request logged; the three new-key upstream caches and cell layers `identical()` to the old key's; the diagnose rds `identical()` to the copy; the report differs only in the cache key on line 3.
- scripts/wb_small_basin.R reran to its end; its report unchanged.
- Logs: data/logs/209/wb_term_diagnose.log, wb_small_basin.log (main checkout).

## Phases 2 and 3, 2026-11-29 (on the machine with #45's caches)

- Rule registered alone at 5c9b0174 (scripts/wb_zone_candidates_rule.R and its tests, 49 expectations); the script holds it by md5.
- Lib (zc_zone_dist, zc_zone_soft, zc_terrain, zc_fill_mask, zc_frame, zc_step_pairs, zc_nested) and script at c494f436; the three files on publish_own.
- A truncated copy of the script ran parity 1 (headwater 30.72 vs raw 30.69, nested 17.62 vs 21.52, the validation report's gate line; coefficients equal fits.rds) and parity 3 (check B's seven-trait line byte for byte, from scripts/wb_small_basin.R's code by parse()).
- devtools::test(): 675 pass, 0 fail, 5 skipped; lint_package() 286 lints before and after.
- The machine with the full province run was given the isoline surface (isolines_2197094c35.tif, md5 e4eb706e) and the glacier cache, md5s checked on arrival.
- A progress line written at Phase 1 named the machine by its label; b73e52b4 removed it from the tree (a history rewrite to drop it was refused, so a76864eb keeps it).

## Phase 4, 2026-11-29 (on the machine with the full province run, driven over ssh)

- Worktree of the branch there; `wb`, `hydz`, `dem`, `wb_small_basin` linked from its main checkout; `WET_DATA_ROOT` its main checkout's `data/`. Preflight: 246 samples, `upstream/_complete`, one DEM and one zone raster, the fit current under scoring md5 df3280b5, fwapg answering.
- Smoke test (BULK, SALR), 02:57 to 03:07 UTC: distances 8 min, terrain 36 s; in BULK every width's shares kept the indicator's sums to 4e-16, and the 20 and 40 km bands carried zone 10 from outside the group's own cells.
- Full run 03:08 to 03:40 UTC stopped at the candidate path: two gauges share a watershed, so the per-gauge share frame repeated an id (fixed fd82e0fd); the rerun then failed parity 2 by comparing the de-duplicated frame with the per-gauge one (fixed 00f166a3); one report line reworded (872afbbb). The run at 872afbbb (03:59 to 04:14 UTC) wrote the report, committed at 6e12e53e; a second run from the caches (04:14 to 04:28 UTC) rewrote it byte for byte.
- Verdict: blending passes at 5, 10 and 20 km and is named at 20 km (headwater 30.57 % against 30.72 %, nested 17.80 % against 17.62 %, step 6.27 mm against 147.65 mm); 40 km fails A4 on nested MAE (18.69 %). Check B′ reads "undecided" (+4.1 %, −11.6 to +15.5 %), so the trait regression does not enter.
- Logs: `data/logs/209/zc_smoke.log`, `zc_full_1.log` to `zc_full_4.log`, `zc_rerun.log` in that machine's main checkout.

## Phase 5, 2026-11-29

- Research files revised in place, CLAUDE.md entry, NEWS bullet under a development heading (09af7d7e).
- Ship issue filed: #263 (blending at 20 km: refit and republish), carrying the umbrella's "Before the next publish BUILD" section word for word.
- Bodies of #199, #44 and #178 edited: #44 waits on #263; #178's two open items are done (the hand check declined, the candidate did not enter).

## Code-check, 2026-11-29

- Four rounds (review-round1.md to review-round4.md). Round 1: seven findings, five fixed (prose on the small-basin bias, CLAUDE.md's input paths, check B's rule held to 9f5a0da, no smoke-test escape, the DEM held to `elev`), two accepted or left to the owner. Round 2: the DEM check dropped a gap on the mask (inside round 1's fix), and a byte-identical claim the record did not back; both fixed. Round 3 named the mechanism (claims and guards written from the design, not tied to their artifact) and enumerated 69 guards and 49 claims: three fixed (the isoline column unfloored per cell, the both-unadjusted pairs counted, WALLY's traits as computed). Round 4 enumerated 26 items over round 3's fixes: none failed in the tree; two GitHub issue bodies were reworded.
- After each round with a code fix the script was rerun from the caches on the machine with the full province run, the report committed, and run again: byte-identical at db2992e5 (`data/logs/209/zc_cc3_a.log`, `zc_cc3_b.log`). No score or verdict moved; the isoline section's median shipped step is 105 mm unfloored.

