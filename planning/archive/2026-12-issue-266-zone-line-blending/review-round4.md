## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); 25 other headings not read.
- code-check-r.md: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight". 132 not read.
- code-check-spatial.md: "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre"; "terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters". 99 not read.
- code-check-shell.md: none read (the diff has no shell); 77 not read.

index, diff and changed files read from file

## Tokens against what they guard

| Token | Computed from | What the guarded code reads | Not covered |
|---|---|---|---|
| Province run key (`wb_province.R:61-70`) | `basename(f_in)` and the md5s of `code_files`, now with `R/wet_zone_soft.R` | `sample_group()`: `layers.tif`, `in_bc.tif`, `zone_dist.tif` (all three made inside the key dir), `wet_ws_geom()`, `wet_ws_sample()`, `wet_zone_soft()`, `wet_zone_band_km`, `wet_zone_cap_km` | Nothing new. fwapg polygons and terra/GDAL were never in the key. |
| Copy test (`test-sample_group_copy.R`) | `deparse()` of the two `sample_group()` definitions | `segment_group.R`'s sampling, which also uses its copied extents query (`segment_group.R:96-101`) and its call site | The copied extents query and the call's arguments. These predate this diff; low risk. |
| `score_code_md5`, "the new fit is current" (`wb_refit_accept.R:589`) | Scoring files, the stations file, and `pooled_variant.txt` / `aet_decision.txt` in the new fit dir | `fits.rds`, `cv_aet-cfu.rds`, line 2 of `aet_winner.txt`, `pooled_test.txt` | Which AET `fits.rds` holds (finding 1). The AET `pooled_test.txt` was run under (finding 3). The run's own data is left out by design: the fit dir sits inside the run dir. |
| `old_md5`, "the old fit is current" (`:645-654`) | Today's `score_files` and the old fit dir's decision files | The old fit's `fits.rds`, `cv_aet-cfu.rds` and `aet_winner.txt` | Nothing. `git log zone-candidates-record..HEAD` shows no change to any scoring file. |
| Committed-tree check and `code_commit` (`:358-361`) | Tracked changes under `R`, `scripts`, `data-raw` and `DESCRIPTION`, from `system2` with no status check | `load_all()` of every file in `R/`, untracked ones included; the sourced scripts | Untracked files, and a failed `git` call (finding 4). |
| `rf_reference`, the rule held to a printed line (`test-wb_refit_accept_rule.R:920-925`) | Fields 3-7 and 9 of the report's 20 km line | `rf_r1_scores()` | The rule file itself is not held to its registering commit (finding 6). |
| R1 (a) and (b): "every other value identical" plus the z and zp sums | Non-zone columns; `layers.tif`, `in_bc.tif`, `lc_ratios.csv`, `ex_filled_cells.txt`; per-row sums of z and zp | The blended shares in all 246 groups; `zone_dist.tif`, which `wb_output.R`'s grid also reads | The shares in the 10 groups move 16 did not sample, and `zone_dist.tif` itself (finding 2). |

## Findings

- **[severity: bug]** scripts/wb_refit_accept.R:587, 635-637 (with scripts/wb_validate.R:211-219): R1 (c) is defined under AET cfu with the pooled variant `none`. The script reads the scores from `cv_aet-cfu.rds`, but it takes the step statistic's coefficients (`fits$wb$coef`) and the gate arm (`fits$gate_arm`) from `fits.rds`. `wb_validate.R` writes `fits.rds` only for the AET that ships (`if (aet_v %in% ship_aet)`).
  - **Winner is not cfu.** If R2's AET check fails (for example the winner is `fu`), `fits.rds` is fu's fit. The step and arm then come from fu's coefficients and gate, so R1 likely fails. The verdict reads "does not ship: R1 fails (step...)" instead of the rule's "decision to the owner". An R1 failure tells the owner to hunt for a defect in the code, terra/GDAL or the inputs, and here there is none.
  - **Pooled test fixes another variant.** If R2's pooled check fails (the test fixes `other`), `cv_aet-cfu.rds` was scored under `other`, so R1 (c)'s scores are not the quantity the rule defines. The verdict is misattributed the same way.
  - **No winner at all.** No `fits.rds` is ever written in the new run's fit dir. The script then stops at `readRDS()` on line 587 with "cannot open", and no report or verdict is written.
  - **Fix:** settle R2 first and mark R1 (c) "not evaluated" when R2 fails. Or take R1 (c) from cfu and `none` explicitly: the arm from `cv$gate_arm`, and the coefficients refitted with `wet_wb_fit(cal, pooled_adjust = rf_pooled)` with `cal$raw` set for cfu.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/wb_refit_accept.R:418-420, 433-464 (and task_plan.md line 26, "Phase 3 holds them by their share sums"): R1's sums check cannot see the blended shares at all.
  - `wet_zone_soft()` divides each cell's weights by their total, so a cell's shares sum to 1 and its zp values sum to `p_yr` whatever `zone_dist.tif` holds. A row's z and zp sums are therefore the same under any distances, or with the shares wrong.
  - So the 10 groups move 16 did not sample are checked only for their NA pattern, and `zone_dist.tif` is never compared with anything. A defect confined to those groups, or to grid cells only `wb_output.R`'s map reads, passes R1.
  - **Fix:** compare `zone_dist.tif` with move 16's cached distance file (the `dist_<key>.tif` its report names, built with the same cap and `FLT8S`): `identical()` names, grid and values. That one check covers all 246 groups and the map grid.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/wb_refit_accept.R:598-603: R2 reads the pooled variant from `pooled_test.txt` but never checks which AET the test ran under.
  - `scripts/wb_fit_accept.R:88-96` refuses a fit whose pooled test ran under another AET than the one it ships (#85), reading the "fit: ..., annual AET X" line of the pooled-test report.
  - In this chain the test runs under the winner of the first comparison. Writing `pooled_variant.txt` then stales every variant, and the comparison rerun can move the winner. R2 would then read "pooled `none`" from a test run under another AET and still say it holds.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** scripts/wb_refit_accept.R:358-361: the committed-tree guard fails toward pass.
  - `system2("git", ..., stdout = TRUE)` only warns when git exits non-zero, so a failed `git status` returns no lines and the check passes.
  - `--untracked-files=no` lets through an untracked file under `R/`. `devtools::load_all()` on line 354 loads every file in `R/`, so such a file changes the code that ran while the report names a commit that cannot rebuild it.
  - The sibling `scripts/wb_zone_candidates.R:55-60, 79` reads the status attribute and counts untracked files.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"

- **[severity: fragile]** scripts/wb_refit_accept.R:508, 515: if `git merge-base HEAD origin/main` fails, `base` is `character(0)`.
  - `paste0(base, ":", rep_f)` is then the one string `":data/checks/wb_output_20260717.txt"`, and `git show :path` reads the index copy of the report.
  - Phase 5 commits the new `wb_output` report before `--changes` runs (task_plan.md, Phase 5). So the "old" column would show the new ratios, and nothing would be flagged.
  - **Rule:** code-check-r.md "`paste()` with a zero-length argument returns length ONE, not zero" ; code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"

- **[severity: fragile]** scripts/wb_refit_accept.R:356, 673: the rule is sourced from the tree as it stands.
  - It is not held to its registering commit 0d696b28. `scripts/wb_zone_candidates.R:52-71` holds its rule that way (`held_md5()`), and the repo's other registered rules are refused at another version.
  - The report names only the last code commit, not the rule's commit or md5. So a change to `wb_refit_accept_rule.R` after refit numbers exist is neither refused nor recorded as an amendment.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Checked and found sound (no finding)

- **Same samples as move 16.** `sample_group()` builds its shares as move 16's stage 3 did: the same crop of `layers.tif` and of the distances, masked to `is.na(p_yr)`, with `zp = sh * p_yr`, the same off-mask stop, and `wet_ws_sample(..., "area")`. `wet_ws_sample()` drops a cell where any layer of the stack is NA, so each stack must lose the same cells. They do: every layer of `layers.tif`, the zone layer included, carries one analysis mask (`wb_province.R:120-121, 186-187`). The new stack (base plus shares) and move 16's stack (indicator, shares and terrain, each masked alike) therefore keep the same cells. The non-zone columns can be `identical()` to the old run's, and the shares equal to move 16's.
- **Cap.** `wet_zone_cap_km` (25) equals move 16's `zc_cap_km`, which is max(40/2, 10) + 5.
- **The step statistic's helpers.** `cell_adj()` and `width_adj()` are each assigned once at top level in `wb_zone_candidates.R`. Every global `width_adj()` reads (`zone_codes`, `dist`, `p_m`, `zone_m`) is defined before the call.
- **Unseen zones.** `zc_frame()` drops zones with no share at any gauge, as `wb_cv_lib.R` does, and the pooling reads the z columns, not `cal$zone`.
- **Old fit still current.** No scoring file has changed since `zone-candidates-record`.
- **Name clashes.** No sourced file overwrites a global `wb_refit_accept.R` uses.
- **Segment lookup.** `match()` of a numeric id against RPostgres's integer64 ids works. Probed on a local fwapg: R's `mtfrm` method, with bit64's namespace loaded, resolves it.
