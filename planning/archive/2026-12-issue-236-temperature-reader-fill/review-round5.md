# Code-check round 5 (#236, #222)

## Checklist read

- code-check-python.md: in full. The diff has no Python.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Of the rules that stand alone, "Documentation Staleness" (from the index line). No other heading read: nothing in the diff uses Security, YAML, URL or spreadsheet code.
- code-check-r.md: three headings read.
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"
  - "`tryCatch(warning = )` DISCARDS the value the expression produced", for the `suppressWarnings()` in `git_out()`
  - 135 headings not read.
- code-check-shell.md: "Git plumbing calls whose default answers a different question", for `--ignored` with `--untracked-files`. 77 not read.
- code-check-spatial.md: none read. No spatial code changed since round 4. 101 not read.

index, diff and changed files read from file

## Round 4's fixes

Measured at HEAD 668873c1 in a scratch worktree (detached, since removed). It read the cached inputs `water_2002_2025_20261203.rds` and `air_2002_2025_20261203_cd0.6.13.rds` through symlinks, read-only, and evaluated the validation script's own expressions up to its `message("screened …")` line.

- **`margin` (scripts/temp_fill_validate.R:208–215). Holds.**
  - It is `prep_without(p, flag_set(applied, p))$n_obs[[p]] - 365`. That prepares the station without its drops, from the same `water` rows, `air_by[[p]]`, `NULL`/`NULL` from/to, `365` and `r2` that `wet_fill_screen()` passes to `wet_fill_prepare()`. So it is the `n_obs` behind `fit_st` membership, the test at R/wet_temp_fill.R:315–316 and :475. `[[p]]` is safe because `p` is in that preparation's `stations`.
  - Smallest margins, as pre / post: 08NN019 80 / 79, 08MH056 116 / 115, 08MF075 (3 flags) 169 / 166. So `margin` = 79 (numeric), equal to Amendment 1's registered figure at scripts/temp_edge_rule.R:61–63.
  - `exempt_full` is empty: all 29 stations stay in `fit_st` after the drop.
  - The cache key equals the one `refit()` used, so the margin reuses it and refits nothing.
  - The empty path: `NA_real_` formats as `NA` under `%s`, and a non-NA value prints `79`, with no decimal. `fmt(data.frame())` prints one line rather than erroring. Nothing else on that path formats `margin`: it is used only at L397.
- **`git_out()` / `code_same()` (L48–58). Holds.**
  - A clean tree gives TRUE.
  - Each of these gives FALSE: an ignored `R/._x.R` (global excludes); an untracked `scripts/zz.R`; an ignored file inside an untracked `R/sub/`.
  - A truncated index makes it stop, with "git status … failed".
  - Outside a checkout, `git_out("rev-parse", "HEAD")` stops at L57, before any work.
  - The order is right. `code_commit` is defined at L57, after `code_same`, which reads it only when called at L58. So nothing is evaluated before it exists.
  - `--untracked-files=normal` is passed explicitly, so a user's `status.showUntrackedFiles=no` cannot silence the `??` and `!!` lines.
  - `suppressWarnings()` only muffles the non-zero-exit warning. The status attribute is still read, so no value is lost.
  - The arguments hold no spaces, so `system2()`'s unquoted paste is harmless here.
  - The in-flight run passed this guard at its start (log `20261204_temp_fill_validate_5.log`, started 18:28:13 local, 6 s after the commit), so the current tree has no ignored file under R/ or scripts/. A Finder `.DS_Store` appearing there mid-run would stop the run at L311, L336 or L473. That fails toward refusal, which is the stated intent.
- **Docs (CLAUDE.md:62, research/station_temperature_fill.md:3 and :74, NEWS.md:4). Hold.**
  - CLAUDE.md and the research file now carry Amendment 1, "at 147e69e1", and the from/to return.
  - The research file's "on the archive it keeps none" equals `exempt_full` = 0, as measured.
  - The amendment's provenance ("after the first scored run (from code review)") matches the rule file's L56–57.
  - NEWS says "filled with the gap" without the from/to case. Under the defaults (`from`/`to` NULL, so the whole record) that is exact, because a testable edge is never the record's first or last day. That is release-level wording, as accepted in round 4.

## Clean

No issues found.

## Enumeration

Line numbers are at HEAD 668873c1. 668873c1 changed only scripts/temp_fill_validate.R, CLAUDE.md, NEWS.md, research/station_temperature_fill.md and the round-4 review (`git diff --stat 6fb6edbd 668873c1`). So every R/, data-raw/, tests/ and vignette row keeps round 4's line numbers and evidence. The validation script's rows move by +5 from L45 and by +12 from L208.

| file:line | copy of the fact it holds | source of truth | verdict and evidence |
|---|---|---|---|
| R/wet_temp_fill.R:451–452 | `wet_screen_k` 4, `wet_screen_j` 1 | scripts/temp_edge_rule.R:66–67 | holds: `identical()` at temp_fill_validate.R:82–83 and test-temp_edge_rule.R:33–37; R/ unchanged since round 4 |
| R/wet_temp_fill.R:374 | `wet_fill_gap` 3 | temp_edge_rule.R:65 | holds: validate L82 |
| R/wet_temp_fill.R:388–445 (`wet_fill_edges`) | edges, z, peers | rule text L20–30 | holds: reference flagger equal on the archive (63 days, run log `_5.log`, and re-measured here) |
| R/wet_temp_fill.R:456–459 (`wet_fill_flags`) | flagged days | rule L32–33 | holds, as above |
| R/wet_temp_fill.R:469–471 | `fl`, value as read | `temp` after `wet_fill_clean()` | holds (unchanged) |
| R/wet_temp_fill.R:473–474 | rows dropped for the refit | `fl` | holds (unchanged) |
| R/wet_temp_fill.R:475–477 | exemption (Amendment 1) | rule L56–63 | holds: test L105–117; on the archive it fires at no station (all 29 stay in `fit_st` after the drop, measured) |
| R/wet_temp_fill.R:479, 489–494 | `wet_fill_swap()` | `one` | holds |
| R/wet_temp_fill.R:481–483 | `screened` = drops applied | `fl` after the exemption | holds |
| R/wet_temp_fill.R:197–233 | every observed row returned; dropped day filled inside `fill`, as read outside | prep `series$y`, `fill` | holds (tests L19–41, L112–115, L119–133) |
| R/wet_temp_fill.R:314–316, 357–359 | `n_obs` and `fit_st` (`n_obs >= min_days`) | prep | holds; this is the quantity the new `margin` reads |
| R/wet_temp_fill.R:44, 49–70; man/wet_temp_fill.Rd:136–139 | rule, exemption, from/to return | code | holds |
| R/wet_temp_fill.R:79, Rd:154 | 0.01 °C / 0.22 °C-days | report | accepted (after the rerun) |
| R/wet_temp_fill.R:113–115, 126–131 | `screen` param; `screened` columns | L481 | holds |
| scripts/temp_edge_rule.R:32–35 | drop then refit | rule | holds, with Amendment 1 |
| scripts/temp_edge_rule.R:49–51 | 113 edges at z >= 4, 63 with peers < 1 | data/checks/temp_edge_screen.txt | holds (63 flags, measured) |
| scripts/temp_edge_rule.R:61–63 | "fires at no station's whole record"; "smallest margin … 79 days" | archive | **holds now**: `exempt_full` empty; post-drop margin 79 at 08NN019 (measured). Round 4's open row closed |
| scripts/temp_edge_rule.R:78–146 | reference flags before the exemption | rule text | holds |
| scripts/temp_edge_screen.R:79–85 | rule-free counts | `wet_fill_edges` | holds |
| scripts/temp_fill_validate.R:21–32 | screened arm described | code | holds |
| scripts/temp_fill_validate.R:45–47 (comment) | commit, untracked and ignored files under R/ and scripts/ refused; git failure refused | L48–58 | holds (probed: ignored, untracked, nested-ignored, truncated index, outside a checkout) |
| scripts/temp_fill_validate.R:48–52 (`git_out`, new) | git's exit status read; stop on non-zero | `attr(x, "status")` | holds: stops on the truncated index and outside a checkout; returns plain output on success |
| scripts/temp_fill_validate.R:53–58 (`code_same`, `code_commit`) | HEAD and tree at start | git | holds: `code_commit` bound before the first call; start check before `load_all` (L59) |
| scripts/temp_fill_validate.R:311, 336, 473 | tree unchanged after workers load, before the scores write, before the report write | `code_commit` | holds: same `code_same()`; a git failure there now stops (toward refusal) |
| scripts/temp_fill_validate.R:65, 79 | `rule_commit` 147e69e1; `held_md5` | rule file at that commit | holds: the run passed L79 (log `_5.log` reached the flags line) |
| scripts/temp_fill_validate.R:174 | `flag_set` | flags | holds |
| scripts/temp_fill_validate.R:175–187 | `prep_without`, cached by station and dates | `wet_fill_screen` L474 | holds |
| scripts/temp_fill_validate.R:189 | `exempt()` | R/wet_temp_fill.R:475 | holds |
| scripts/temp_fill_validate.R:190–193 | `refit()` | `wet_fill_screen`'s branch | holds |
| scripts/temp_fill_validate.R:194–202 | `full_flags` held to the reference | rule | holds (63, measured and in the run log) |
| scripts/temp_fill_validate.R:203–204 | `screen_prep` | `wet_fill_screen` on whole records | holds |
| scripts/temp_fill_validate.R:206–207, 216 | `exempt_full`, `applied`, the message | exemption | holds: 63 at 29, 0 exempt (measured; run log) |
| scripts/temp_fill_validate.R:208–215 (`margin`, new) | post-drop `n_obs - 365`, min over screened stations; NA when none | `wet_fill_prepare` `n_obs` behind `fit_st`, as `wet_fill_screen()` tests | holds: 79 (measured), the rule's figure; NA path formats as `NA` |
| scripts/temp_fill_validate.R:234–237 | held-out `fl` | `wet_fill_flags` on the pool | holds |
| scripts/temp_fill_validate.R:238–245 | peers refitted; `n_exempt` for peers | `refit` | holds |
| scripts/temp_fill_validate.R:246–255 | held-out `drop_s`, `keep_s`, exemption | `wet_fill_screen`'s branch | holds |
| scripts/temp_fill_validate.R:268–269 | `ks`, `beside` | `drop_s` | holds |
| scripts/temp_fill_validate.R:273–282 | screened-arm GSDD | `wet_temp_fill()` output | holds |
| scripts/temp_fill_validate.R:293–300 | `n_drop`, `n_drop_beside`, `n_exempt`, `drop_err` | `drop_s` | holds |
| scripts/temp_fill_validate.R:312–315 | worker exports | main | holds (`git_out`, `code_same` and `margin` are main-only) |
| scripts/temp_fill_validate.R:352–354 | rule at `rule_commit`, flags equal (%d) | `ref_flags` | holds |
| scripts/temp_fill_validate.R:383–398 | by-station drops; Amendment-1 line with `margin` as `%s` | `applied`, `exempt_full`, `margin`, `n_exempt` | holds: wording "left after the drop" matches what L211 computes; empty `by_st` prints without error |
| data-raw/temperature_vignette_data.R:167, 284–302, 341–349 | `screened`; one drop at the edge; `screen = FALSE` comparison | the fill | holds (file unchanged since round 4) |
| data-raw/temperature_vignette_data.R:403–407 | `same()` | bundle | accepted |
| tests/testthat/test-wet_temp_fill.R (diff L19–155) | screened row, filled day, `n_obs - 1`, exemption, from/to | package | holds (unchanged) |
| tests/testthat/test-temp_edge_rule.R:33–37 | constants; reference flags | rule file | holds |
| tests/testthat/test-vignette_data.R:416–420, 436–460 | filled pattern; edge filled | bundle | holds (unchanged) |
| vignettes/articles/segment-temperature.Rmd (diff L306–332) | gap ∪ edge; edge z > 4, peer_z < 1 | bundle | holds (`stopifnot`, unchanged) |
| NEWS.md:4 | "left out of the fit and filled with the gap"; the short-station exemption; 63 at 29 of 255 | code; run log | holds: Amendment 1 now stated; "filled" exact under the default from/to; count as measured |
| NEWS.md:4–5 | 0.004 °C / 0.22 °C-days; 1,005 station-years at 258 | report | accepted (after the rerun) |
| CLAUDE.md:62 | refit "unless that leaves it short of `min_days`, the rule's Amendment 1"; every observed row returned, filled where from/to reach, as read where not; "registered at e9ed8b02 …, Amendment 1 at 147e69e1" | code; rule file; `rule_commit` | **holds now** (round 4's open row closed) |
| research/station_temperature_fill.md:3 | rule "registered at e9ed8b02, Amendment 1 at 147e69e1" | validate L65; rule file | **holds now** |
| research/station_temperature_fill.md:74 | from/to return; Amendment 1 "after the first scored run (from code review)"; "on the archive it keeps none" | code; rule L56–57; `exempt_full` | **holds now**: provenance matches; 0 exempt (measured) |
| research/station_temperature_fill.md:76; research/README.md row | 63 days at 29 of 255 | run log | holds |
| research/temperature_bayesian_alignment.md:96, 97, 105, 109 | anchors into R/wet_temp_fill.R | anchors' lines now | does not hold (shifted by the roxygen); accepted, regenerated after the run |
| research/temperature_bayesian_alignment.md:116–119 (row new to the table) | anchors into scripts/temp_fill_validate.R `:128`, `:364`, `:122`, `:141` | `truth_years` now L130, `gsdd_year` L153, the pre-registered rule L410 | does not hold; round 4's +5/+12 shift moves them further. Same accepted regeneration as the row above, and `temperature_bayesian_alignment_check.R` fails on them until then |
