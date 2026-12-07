# Plan review of #286 (backlog sweep 2026-12-04)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan, the findings, the backlog file, the five members' bodies and #280 against the tree and the branches of moves 28 and 32, on 2026-12-04. Each finding below was probed before it was folded or declined.

## Blocker

- **B1. The draft copied into `findings.md` was cut off in three places** (the `**Verified:**` paragraph's last line, batch 39's heading, batch 43's gate's last line). Confirmed: off-by-one line ranges in the copy. Folded: the draft section is rebuilt by marker from the draft the lanes check read, whole.

## Ordering

- **O1. Move 29 must wait on move 34.** Confirmed at `scripts/runoff_products_compare.R:122-128` (the monthly bundle's `wb_mm` held to the fit's `cv_ann`, which the refit moves and only batch 40 rebuilds). Folded: move 29 waits on 12, 28, 34; batch 33's text says why.
- **O2. Batch 40 clashes with moves 24 and 25** through `research/pcic_channel_scale.md` and `research/pcic_scenarios.md`, named only in words. Folded: both files and `research/pcic_coverage.png` are on the Touches line; the lanes check prints both clashes; moves 24 and 25 wait on 34 (they wait on PCIC until mid-December; move 34 follows move 28 directly).
- **O3. Batch 39 should list `research/README.md`** (its rows quote the WALLY and small-basin figures). Folded; clashes with move 29, which already waits on 34.

## Gap

- **G1. Batch 40 lacks `research/chinook_sites.md`, `research/segment_group.md`, `CLAUDE.md`**, and the umbrella body's Touches differed from the backlog draft. Folded: all three added; the body's Touches now match the draft.
- **G2. Batch 41 lacks `research/air_temperature_segments.md`, and `scripts/segment_traits_lib.R` is on move 32's branch only.** Folded: the research file added; the library marked as move 32's. `CLAUDE.md`'s air paragraph is not added: its "in BC Albers, then to degrees" stays true once the datum step is pinned.
- **G3. Batch 39:** nothing beyond O3.
- **G4. Batch 43's measure and wording:** eight READMEs name the repository or the checker's script, not six; the batch's "and" would miss the two that name the script alone; "keep new READMEs to that wording" has no file to live in. Folded: the counts, "or", and a gate item on where the wording rule is written down.
- **G5. Nothing in move 29 said it carries #285's runoff products ask.** Folded: batch 33's text and #267's body each gain a sentence.
- **G6. Order row 39 said "retired", the section "kept"; #280's "If we never do" was not extended.** Folded both.

## Assumption

- **A1. "#285 does not need the upload" is wrong for `scripts/wally_compare.R`** (`:104-111`, the monthly bundle held to `cv_ann`). Confirmed; folded: batch 40's monthly bundle first within move 34, and the decision's reason rewritten.
- **A2. Move 35's published-table option needs the upload.** Folded into its gate (no extra wait: the gate may choose no table).
- **A3. The paragraph still named the checker's script, and the plan named internal tools.** Folded: the paragraph says "the research check"; two plan lines reworded; Phase 3's archive README describes checks by what they do.
- **A4. Two statements on when the bundle scripts refuse disagreed.** Folded: they cannot run before the upload, and after it `data-raw/chinook_sites_data.R` refuses until the Gosnell reports are rerun.

## Scope

- **Batch 27's gate line names "move 28's rebuild of that bundle".** Folded: corrected to batch 40's, in the draft's part 4.
- **Batch 32's Touches overstate (the bundles) and understate (`research/monthly_error.md`, `research/README.md`, `CLAUDE.md`, `scripts/segment_group.R`).** Declined: move 28 is in flight and its plan owns that section; every move reading those files already waits on 28, so no clash is hidden.

## Grouping decisions

The reviewer found #283's fold into move 33, #284 with #285 as one move, the runoff item's home and the absence of a research issue all justified, and every measured count reproduced (47 open; 21 + 9 + 16 + 1 placed). No private reference, host, local path or other repository's issue number in the notes.

## Files the plan names

planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/archive/
CLAUDE.md
research/README.md
research/discharge_publish.md
research/monthly_error.md
research/water_balance_method.md
research/wally.md
research/pcic_scenarios.md
research/pcic_channel_scale.md
research/pcic_coverage.png
research/chinook_sites.md
research/segment_group.md
research/air_temperature_segments.md
scripts/runoff_products_compare.R
scripts/wally_compare.R
scripts/wb_small_basin.R
scripts/wb_term_diagnose.R
scripts/wb_gauge_diversion.R
scripts/wb_share_snow.R
scripts/air_publish.R
scripts/air_publish_lib.R
scripts/segment_traits_lib.R
tests/testthat/test-air_publish_lib.R
inst/vignette-data/monthly_values.rds
