## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped), and "Documentation Staleness"; the other 24 H3s not read (none names a tool or shape a `planning/`-only diff uses).
- code-check-r.md: no heading read (136 not read): the diff holds no R code.
- code-check-shell.md: no heading read (77 not read): the diff holds no shell code (the Resume block is the standard park template, not run here).
- code-check-spatial.md: no heading read (101 not read): no spatial code.

Checked against the tree at c6348bea (origin/main 72ce51af after `git fetch`), GitHub (issues #222, #224, #236, #242, #247, #253, #265, #269, #270, #274, #276, #277, #279, #280; PRs #250, #278), move 32's and move 28's branches on origin, and the parser (`list`, `lanes`, `unplaced` against the 43 issues open now: only #275 and #279 unplaced, as the file says; only the accepted 23/31 CLASH; move 33 FREE against all; every Moves row seven cells, every batch section opening with its carry checkbox). The frozen set is 45; the placed count adds up (19 + 9 + 16 + #275).

## Findings

- **[severity: bug]** planning/backlog.md:745-747 (batch 38's prose), planning/active/task_plan.md:37, and the same sentence in umbrella #280's body — "`R/wet_db_load.R`, `R/wet_segment_monthly.R` and `R/wet_catalog.R` are in both the air temperature build's and move 32's catchment build's code lists" is false for the air build. `air_code_files` (scripts/air_publish_lib.R:29-33) names `R/wet_catalog.R` and `R/wet_db_load.R` only, and the air upload guard (scripts/air_publish.R:73) diffs only that list; `R/wet_segment_monthly.R` is in move 32's `trait_code_files` (scripts/segment_traits_lib.R:190 on its branch) but not the air list. findings.md:67 states it correctly (two files); the draft widened it to three. The gate's conclusion still holds, because batch 38 edits `R/wet_db_load.R`, but a builder reading this would believe an edit to `R/wet_segment_monthly.R` alone stales the air tree, and would treat the air list as already covering it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** planning/backlog.md:79-82 (the new `**Verified:**` block) — "the research check, `research_check.sh` (six files flagged: ...)" lists six files, but on the tree this pass was written on (after merging origin/main, which the block itself says it did) the check flags seven: `research/station_temperature_fill.md` is now `FLAG words` (3641 words; it was 2951 and OK at 7af3553), grown by PR #278's commits for #222. The block's count and its "no issue for those five" reasoning were carried over from the pre-merge run and not re-run after the merge; findings.md:84's "Nothing else the plan names moved" is true only because that file is not among the plan's named files. The pass either needs the seventh file accounted for (it is in batch 36's and batch 25's Touches, but neither consolidates it) or the count corrected.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:605 (batch 30) and planning/active/task_plan.md:35 — "Its body names 08EE004; the test reads 08EE013" is stale: Phase 2 corrected #277's body, which now names 08EE013 and says only that an earlier copy named 08EE004. The batch section is present-tense guidance for the builder, so it points them at a discrepancy that no longer exists. (The `**Verified:**` block's "not 08EE004 as its body says", line 75, is a dated provenance record and is fine.)
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/active/review-plan.md:32 — "this pass's new block does not name it [`research_check.sh`]" is false: the new `**Verified:**` block at planning/backlog.md:79 names `research_check.sh`. Naming it is accepted per the brief; the record's claim about it is what is wrong.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:69 — the new block is dated `**Verified:** 2026-12-03`, but what it verifies was read on 2026-12-04 UTC (findings.md:65 "read 2026-12-04 UTC", review-plan.md:5 "against the tree at 7af3553 (2026-12-04 UTC)"), and the block itself cites PR #278's merge "on 2026-12-04, before this pass was written". Stored artifacts are UTC by the repo's convention, so the date understates how current the block is by a day and contradicts its own content.
  - **Rule:** none

Not flagged: the Resume block in progress.md names the repo's checkout path under the home directory; the same template text is in 45 tracked `planning/` files on main, names no host, and is outside this pass's choices.

index, diff and changed files read from file
