## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped); none of the 24 H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" read (none names a tool or shape a `planning/`-only diff uses).
- code-check-r.md: no heading read (all not read): the diff holds no R code.
- code-check-shell.md: no heading read (all not read): the diff holds no shell code (the Resume block is the standard park template, not run here).
- code-check-spatial.md: no heading read (all not read): no spatial code.

Checked against the tree at 12c6a2f9 (origin/main 72ce51af after `git fetch`), GitHub (issues #222, #224, #227, #236, #242, #247, #253, #269, #274, #276, #277, #279, #280; PRs #250, #278), move 32's, move 28's and move 31's branches on origin, the parser and the research check:

- Round 1's fixes hold. `air_code_files` (scripts/air_publish_lib.R:29-33) names `R/wet_catalog.R` and `R/wet_db_load.R` only, and move 32's `trait_code_files` (scripts/segment_traits_lib.R:187 on its branch) names all three loader files. Batch 38's prose, task_plan.md:312 and #280's body now say so. `research_check.sh` on the merged tree flags exactly the seven files the `**Verified:**` block names. Batch 30's section and task_plan.md:310 no longer say #277's body names 08EE004 (the body now says 08EE013). The block is dated 2026-12-04. review-plan.md:204 now says the new block names the script.
- Parser: `list` reads move 33 as open, umbrella #280, lane O, waits on 32, opus. `lanes` prints only the accepted 23/31 CLASH and move 33 FREE against every open move. `unplaced` against the 43 issues open now prints only #279 and #275, as the block says.
- Every Order row has seven cells. #242's body has #277 under batch 30, and #269's has #276 under batch 36. #274's and #277's bodies carry the corrections. The four closures (all closed by PR #278 at 05:17Z) and their one-line reasons match the issues' titles. Every Touches file exists on main or on move 32's branch. `scripts/temp_fill_parity.R:56`, `R/wet_db_load.R:67`, `R/wet_db_load.R:148` and `tests/testthat/test-wet_station_daily.R:281/290/293` say what the text says they do. Batch 36's sentence on move 31's three pull requests matches decision 1 (a) on move 31's branch.

## Findings

- **[severity: fragile]** planning/active/findings.md:88: "`station_temperature_fill.md` (3,641 words, 3,127 at 7af3553)" sets two different measures side by side as a before and after. 3,641 is `research_check.sh`'s prose-word count on the merged tree. 3,127 is `wc -w` of the file at 7af3553, which also counts fenced and table lines. The research check at 7af3553 (run in a detached worktree) reads `words=2951 ... OK`, which is what round 1 reported, so the comparable figure is 2,951. As written, the line understates the growth (514 words instead of 690). It also implies the file was already past the check's 3,000-word limit before move 20's PR, which contradicts the same sentence's "grew past the word limit in move 20's PR". This line was added by round 1's fix, and it is the record the next pass reads for this flag.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "The probe is broken before the world is"

Not flagged: task_plan.md's "Decided at the gate" still says six flagged files, as it stood at the report. The PWF files keep the plan session's history by the brief, and the live statement in `planning/backlog.md` says seven.

index, diff and changed files read from file
