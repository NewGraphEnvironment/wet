## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. 25 other headings not read.
- code-check-r.md: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`identical()` on two reader results tests the reader, not the file"; "A range total taken as the difference of two large running totals loses the small ranges". 133 not read.
- code-check-spatial.md: "terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters". 100 not read.
- code-check-shell.md: none read; the diff has no shell. 77 not read.

index, diff and changed files read from file

## Tokens against what they guard

| Token | Computed from | What the guarded code reads | Not covered |
|---|---|---|---|
| Province run key (`wb_province.R:62-67`) | `basename(f_in)` and the md5s of `code_files`, which now include `R/wet_zone_soft.R` | `sample_group()` reads `layers.tif`, `in_bc.tif` and `zone_dist.tif` (all three made inside the key dir), plus `wet_ws_geom`, `wet_ws_sample`, `wet_zone_soft`, `wet_zone_band_km` and `wet_zone_cap_km` (all in `code_files`) | Nothing new for the run itself. But the key is never derived again downstream: `wb_key_dir()` takes the one complete run. Since this diff, `wb_output.R` and `segment_group.R` call `wet_zone_soft()` and `wet_zone_band_km` from the tree when they run (finding 3). |
| `zone_dist.tif` present (`wb_province.R:190`) | That the file exists in the key dir | The distances the shares are made from | Nothing: the key dir pins the code and the zone raster's name, and `--run` holds the content to move 16's file. |
| Copy test (`test-sample_group_copy.R`) | `deparse()` of the two `sample_group()` bodies | `segment_group.R`'s sampling | The copied extents query (`segment_group.R:169-174`) and the call's positional arguments. These predate this diff, and the call matches the signature. Low; not a finding. |
| New fit current: `cv$code_md5` and `aet_winner.txt` line 2 against `score_code_md5` (`wb_refit_accept.R:692, 699`) | The scoring files, the stations file, and the new fit dir's `pooled_variant.txt` and `aet_decision.txt` | `cv_aet-cfu.rds`, `aet_winner.txt`, `pooled_test.txt`, `fits.rds` | `pooled_test.txt` is checked separately, against its tracked report: run line, HYDAT release, OUTCOME and AET (`:710-724`). `fits.rds` is checked separately for code md5, `cfu` and `none` (`:745-746`). Sound. |
| Old fit current (`:732-738`) | Today's `score_files` and the old fit dir's decision files, in the recipe's order | The old `fits.rds`, its `cv_aet-<aet>.rds` and `aet_winner.txt` | Nothing. The stations file is the worktree's copy, and Phase 3's preflight holds its md5 to the main checkout's. |
| Committed tree and `code_commit` (`:441-450`) | `git status --porcelain --untracked-files=all` over `R`, `scripts`, `data-raw` and `DESCRIPTION`; `git()` stops on a non-zero status | `load_all()` of `R/`; the sourced scripts | Ignored files under those paths: `.gitignore` matches none (checked with `git check-ignore`). The tracked reports under `data/checks` are read from the working tree, but they are outputs held by their own field checks. Sound. |
| Rule held to 0d696b28 (`:444-449`) | `git show 0d696b28:scripts/wb_refit_accept_rule.R` compared with `readLines()` of the file | `rf_*` constants and functions | The rule's R1 (c) step is "the step statistic as move 16 defined it". That code is `cell_adj()`, `width_adj()`, `zc_step_pairs()` and `zc_step_stat()`, read from the tree as it stands and held to nothing (finding 2). |
| R1 (a): move 16's shares (`:522-553`) | Whatever directory the caller passes as `<candidates' sample dir>` | "every watershed group move 16 sampled", which its tracked report names: sample key `98058241c3`, 236 groups | Nothing ties the directory or its group count to the report (finding 1). |
| `zone_dist.tif` is move 16's (`:556-565`) | The only `^dist_[0-9a-f]+[.]tif$` two levels above that directory | The distances behind every group's shares and the map | Not held to the report's distance key `41251c5931` (finding 1). |
| R1 (b): every other value identical, and the z and zp sums (`:485-521`) | The non-zone columns of every sample and upstream file; `layers.tif`, `in_bc.tif`, `lc_ratios.csv`, `ex_filled_cells.txt`; per-row sums | The run's non-zone values | Nothing. The sums are scale-free by construction, and the distance identity now carries the shares in every group. |
| `rf_reference`, the printed 20 km line (test) | Fields 3-7 and 9 of the report's `20 km` line | `rf_r1_scores()` | Nothing. |

**The mechanism.** Every round-4 defect has one shape. A guard is keyed on a token that the producing side computes or names: a hash list, git's default status, a report's run line, a sum the shares cannot move, a directory the caller passes. The guarded code reads a wider set. The two agree only along the planned path, so each guard holds what was convenient to enumerate from the writer's side, not what the reader actually reads. In this diff it still reaches three places:
1. The population behind R1 (a) and the distance identity (finding 1).
2. The step statistic's code, which sits behind the held rule (finding 2).
3. The band and share function that `wb_output.R`, `segment_group.R` and the publish description read from the tree, outside the run key (finding 3).

## Findings

- **[severity: fragile]** scripts/wb_refit_accept.R:524-525, 556-557, 571. R1 (a) and the distance identity check against whatever the caller names, not against what move 16 scored.
  - R1 (a)'s population is the `.rds` files in the directory passed as `<candidates' sample dir>`. `n_cand` is printed but never compared with anything.
  - The distance file is the only `dist_*.tif` two levels up.
  - Move 16's tracked report already names all three facts: `data/checks/wb_zone_candidates_20260717.txt` line 9, "distances 41251c5931 ... samples 98058241c3 over 236 watershed groups".
  - So a partial or other cache directory passes R1 (a) over fewer groups. Today only the hand-run preflight in task_plan.md Phase 3 counts the 236 files, and that is a human check, not a control.
  - There is a near trigger. Since this branch, `wb_zone_candidates.R:120, 209` fold `R/wet_zone_soft.R` into `lib_md5`, so any rerun of that script here makes a second `dist_<key>.tif` and a second `sample/<key>/`. The accept then stops on "expected one dist_<key>.tif" (fail-closed). If the record's distance file is removed to clear that stop, a two-group `WET_ZC_GROUPS` sample directory passes.
  - **Fix:** parse the report's "Caches:" line. Require `basename(cand_dir)` to equal its sample key, `fd` to be `dist_<its distance key>.tif`, and `length(fc)` to equal its group count.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/wb_refit_accept.R:761-782. R1 (c)'s step statistic runs on code held to nothing.
  - The rule is held to 0d696b28 line by line. But the rule defines the step as "the step statistic as move 16 defined it", and the code that computes it is read from the tree as it stands: `cell_adj()` and `width_adj()` taken from `scripts/wb_zone_candidates.R` by `take()`, `zc_step_pairs()` from `_lib.R`, `zc_step_stat()` from `_rule.R`.
  - The committed-tree guard and `code_commit` record a later committed edit to any of these. They do not refuse it.
  - task_plan.md Phase 5 expects merges from origin/main mid-chain. A merged change to `width_adj()` or `zc_step_stat()` would move R1 (c) with no refusal and no amendment line.
  - Today all four definitions equal those at tag `zone-candidates-record`. Checked: `git diff zone-candidates-record HEAD` on those files shows comments and the `zc_zone_*` move only.
  - **Fix:** compare the four parsed definitions with `git show zone-candidates-record:<file>`, parsed the same way, before evaluating them, as the rule file is compared.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/wb_output.R:128 (also scripts/segment_group.R's copied `sample_group()`, and scripts/discharge_publish.R:130-132, 141-142). The runoff grid, a group rebuild and the publish description take the band and `wet_zone_soft()` from the tree when they run. The fit's samples took them from the tree at province-run time.
  - Only the run key covers `R/wet_zone_soft.R`, and no downstream script derives the key again: `wb_key_dir()` returns the one complete run whatever the current code would key it as.
  - `score_code_md5`, the one token `wb_output.R` checks, hashes `scripts/wb_score_md5.R`'s list, which does not include `R/wet_zone_soft.R`.
  - So after a change to the band or the share function following Phase 3, `wb_output.R` writes `runoff_annual.tif` at one band over samples and a fit made at another. The manifest's descriptions then state the new band. Nothing refuses.
  - The plan's rerun rule (task_plan.md Phase 2, last box) is the only control, and it is a human reading which files moved.
  - Before this diff, no downstream script called a `code_files` function on the grid.
  - **Fix:** have `wb_province.R` write the band, the cap and the md5 of `R/wet_zone_soft.R` beside `zone_dist.tif`. Have `wb_output.R`, `segment_group.R` and the publish build refuse a mismatch with the tree.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Round 4's fixes, re-read (no finding)

- **(1) R2 first.** `fits.rds` is read only under `all(r2)`, and it must be the current fit under `cfu` and `none` (`:743-750`). With R2 failing, `r1` holds only the three run checks. `rf_verdict()` then returns "decision to the owner" when they hold and "does not ship" when they fail, and the report prints "not evaluated" for R1 (c) and R3. Every variable used only in the `all(r2)` branches (`score`, `arm`, `step_ship`, `pr`, `common`, `m_old`, `m_new`) is guarded by the same condition.
- **(2) Distance identity.** Move 16 wrote its distances through `save_rast()` as `FLT8S`. `wet_zone_dist(filename =)` writes `FLT8S` too, from a body identical to the record's `zc_zone_dist()`. Layer names `d<k>` match on both sides. The check compares names, grid and per-layer values. Sound, apart from what finding 1 says about which file is chosen.
- **(3) Pooled test.**
  - The tracked report format, "fit: province run <key>, HYDAT release 2026-07-17 08:08:08.000, annual AET cfu", matches the run-line prefix, the fixed HYDAT substring and the AET regex. The run-line prefix ends in a comma, so a key that is a prefix of another cannot pass.
  - When the winner is not cfu, R2 already fails, so leaving the AET unchecked there is harmless.
- **(4) git().** `suppressWarnings(system2(..., stdout = TRUE, stderr = FALSE))` with a status check stops on any failed call. `--untracked-files=all` lists untracked files, and no ignore pattern covers `R/`, `scripts/` or `data-raw/`.
- **(5) merge-base.** A failed read now stops through `git()`, and the 40-hex check after it refuses anything else.
- **(6) Rule held.** The hard-coded SHA equals `git rev-parse 0d696b28`. The rule file is unchanged since that commit, and both tests pass here (50 expectations, 0 failed, 0 errors).

## Checked and found sound (no finding)

- **The cells each stack drops.** `sample_group()` masks the shares to `is.na(p_yr)` and stops on any share off it. Every `layers.tif` layer carries the one analysis mask (`wb_province.R:120-121, 176-177`). So `wet_ws_sample()`'s `complete.cases` keeps the same cells as the old indicator stack, and `cover` and every base column can be `identical()`. Move 16's stage 3 builds its 20 km shares by the same calls on the same crop.
- **Extra zone columns.** `wet_zone_soft()` keeps every zone with weight in the unmasked crop. That can add zone columns that are 0 on the mask, which the old indicator did not have.
  - They are excluded from R1 (b)'s identity and add 0 to the sums.
  - The accumulation fills absent zones with 0 (`wb_province.R:281`).
  - `wb_cv_lib.R` drops zones no gauge touches, as move 16's `zc_frame()` does.
  - `wb_output.R` and `segment_group.R` drop zones the fit lacks.
- **Upstream sums under 1e-9.** `wet_upstream_sums()` sums each column on its own, through `rowsum()` and a segment tree of non-negative partial sums. Its subtracted intersection is empty for the key ranges it builds. So the per-row z and zp sums stay near machine precision relative to values of a few thousand mm, well inside 1e-9.
- **The step statistic's inputs.** `zone_m` and `p_m` come from the new `layers.tif`, which R1 (b) holds identical to the old one. `dist` comes from the new `zone_dist.tif`, which is held to move 16's. The pairs come from the old fit's coefficients, as in move 16. The new coefficients come from `fits$wb$coef`, made under `none` like move 16's `res_w$w20$coef`. Everything `width_adj()` reads as a global is assigned at top level before the call.
- **wb_output's grid.** The masked `wet_zone_soft()` over the whole of `zone_dist.tif` is algebraically the same as `width_adj()`. Zone names map through `sprintf("z%02d")`, as `wet_zone_dist()` names its layers.
- **wb_run_compare.R.** The completeness check still iterates `parts` only. `zone_dist.tif` is compared as a raster when both runs hold it, and reported, not counted, when one does.
- **Sourcing order in the default mode.** `wb_cv_lib.R`, `wb_zone_candidates_lib.R` and `_rule.R` define no global that `wb_refit_accept.R` uses, apart from `release`, `key_dir`, `groups` and `cal`, which it means to take from them.
