# Plan review of #311, the backlog sweep of 2026-12-12

Blockers raised: 0
Owner forks: 0

One synchronous Plan review on 2026-12-12, before the baseline, against the plan, the issue and its comments, #309, #242,
the backlog file and the code the batch names. The reviewer confirmed the following: the frozen set (50, unchanged), the
placed count (18 + 11 + 20 + #311), the lanes (move 43 `FREE` against all eleven open moves, no new clash), no closures,
and that move 26's claim is stranded (branch an ancestor of `main`, only pull request PR #250 merged, batch 30 planned
"from main"). Each finding below was probed before it was folded in.

## Findings and verdicts

- **Gap G1, batch 49's Touches leave out the two scripts #309 names.** Folded: `scripts/temp_coverage.R` and
  `scripts/temp_day_boundary.R` are added to the draft, the report and the umbrella body, under the same "only where
  rerun" qualifier. No open move edits them, and `lanes` over the revised draft still prints 43 `FREE` against all eleven.
- **Gap G2, the placeholder appears three times and the plan replaced two.** Probed: the draft holds `#9043` three times.
  Folded: Phase 2 replaces all three and proves it with a grep that prints 0.
- **Gap G3, nothing says which files the batch must not edit.** Probed: `CLAUDE.md:99` and the research file's line 9
  carry the 306-station figure. Folded: `CLAUDE.md`, the file's `research/README.md` row and the reader's code are named
  as left alone, in the draft section, the report and the umbrella body.
- **Gap G4, the claim release names no mechanism or proof.** Folded: `gh_claim_release`, then `gh_claim_get` prints
  nothing, plus a one-line comment on #242; the proof is added to the plan's verification paragraph.
- **Assumption A1, "49/50 placed" breaks earlier passes' convention.** Folded: the line now says 50/50, and the placed
  count says #311 counts as placed.
- **Assumption A2, the coordinator may not dispatch move 26 again.** Probed: `coordinator_tick.py` skips a move whose
  ledger note says done (lines 1673, 1761, 1812). Folded: the owed item and the top three say a session started by hand
  can take it. The coordinator's behaviour is outside this repo, so it is reported, not changed here.
- **Assumption A3, the merged branch stays on origin.** Folded: the report says so; deleting it is not the sweep's.
- **Acceptance AC1, "none left open in a ticked batch" contradicts #244, #258 and #265.** Folded: "none newly left open".
- **Acceptance AC2, two slips in findings.** Probed: the coverage report's last commit is 488c62a9. Folded: the
  findings give both commits, and the archive repository's open issues are counted as four, two bearing on it.
- **Scope S1, the plan files named a private repository and internal tools.** Folded: reworded ("no answer ledger in
  this repo", "started for the coordinator's plan gate"), and the scan over the plan files before the push is a Phase 1
  step.
- **Ordering O1, step 0 makes the frozen set newer than the draft.** Declined: harmless, since the draft adds no
  `**waiting** on PR` row, and the build applies the draft from `findings.md` anyway. The release taking effect before
  the merge is stated in the report.

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
research/station_water_temperature.md
research/README.md
research/runoff_prior_art.md
R/wet_temp_daily.R
R/wet_window_stats.R
scripts/temp_coverage.R
scripts/temp_day_boundary.R
data/checks/temp_coverage_report.txt
data/checks/temp_day_boundary_report.txt
CLAUDE.md
```
