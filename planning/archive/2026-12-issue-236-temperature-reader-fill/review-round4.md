# Code-check round 4 (#236, #222)

## Checklist read

- code-check-python.md: in full (the diff has no Python).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`. Read in full: "A guard that fails toward pass", "One fact derived twice", "A guard's scope, escape hatches, and remedies", "Verification that reads its own output". Of the rules that stand alone: "Documentation Staleness". 24 other headings not read (Security, YAML, URL, spreadsheet and the like: nothing in the diff uses them).
- code-check-r.md: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`paste()` with a zero-length argument returns length ONE, not zero" (for the empty-set case of `min()`). The headings round 3 read were not re-read. 133 not read this round.
- code-check-shell.md: "Git plumbing calls whose default answers a different question". 76 not read.
- code-check-spatial.md: none read. The diff has no spatial code changed since earlier rounds. 101 not read.

## Round 3's fixes

- Untracked files (R3 finding 1): `--untracked-files=normal` is passed at scripts/temp_fill_validate.R:50. **Holds.**
- Check before load (R3 finding 2): `code_commit` and the first `code_same()` (L47–53) now come before `load_all` (L54). A HEAD move between L53 and L54 is caught at L299, because `code_commit` was captured first. **Holds.**
- Amendment and counts (R3 finding 3):
  - Amendment 1 is dated in scripts/temp_edge_rule.R:56–63, and `rule_commit` moved to 147e69e1 (L60). HEAD 6fb6edbd does not touch the rule file, and the in-flight run's log shows the md5 check passed. **Holds.**
  - `applied`, `exempt_full` and `n_exempt` count the drops actually applied. **Holds**: the run's log reads 63 days at 29 stations, the same as the flags, so no station was exempt.
  - `margin` (L203) **does not hold** against the amendment's own figure (finding 1).

## Findings

- **[fragile]** scripts/temp_fill_validate.R:203, 382–385 — `margin` is `n_obs - 365` before the drops.
  - Measured on the archive read 2026-12-03 at HEAD, in a scratch worktree: 08NN019 has 445 observed days and 1 flag, so `margin` = 80.
  - The registered Amendment 1 says 79 (scripts/temp_edge_rule.R:61–63). That is the margin after the drop: the quantity `wet_fill_screen()` tests (`n_obs - drops >= min_days`). The rule file is held by md5, so the report will print 80 beside a registered rule that says 79.
  - Second defect on the same line: when `applied` is empty, `min(numeric(0))` is `Inf` with a warning, and `sprintf("%d", Inf)` errors (reproduced). The error lands after `saveRDS()` at L325 and before `writeLines()` at L463, so a multi-hour run loses its report at the last step.
  - Fix: take the margin from `prep_without(p, flag_set(applied, p))$n_obs[[p]] - 365` (79 here), write NA when no station is screened, and format it with `%s`.
  - **Rule:** code-check.md "One fact derived twice"
- **[fragile]** scripts/temp_fill_validate.R:48–52 — `code_same()` never reads git's exit status.
  - `system2(stdout = TRUE)` on a failing `git status` returns `character(0)` with a `status` attribute and a warning, and `!length()` reads that as a clean tree.
  - Reproduced in a scratch worktree: with its index truncated (`fatal: … index file smaller than expected`) and an untracked `R/zz_probe.R` present, `code_same()` returned TRUE. So a mid-run failure of `git status` fails toward pass at L299, L324 and L461.
  - The same token also omits files git ignores. A `.R` file under R/ that an ignore rule matches is sourced by `load_all()` and never listed. This machine's global excludes include `._*`, which matches an AppleDouble `R/._x.R`.
  - Fix: test `attr(out, "status")` on both calls, and pass `--ignored=matching` (or check `git ls-files -o -- R scripts`).
  - **Rule:** code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; code-check.md "A guard that fails toward pass"
- **[fragile]** research/station_temperature_fill.md:74 and :3 (Produced by), CLAUDE.md:62 — these describe the screen as registered at e9ed8b02, without its later changes.
  - The text says "the flagged stations are fitted again without those days, and each dropped day is filled with its gap", and names the rule "at e9ed8b02".
  - Amendment 1 is missing: a station the drop would leave short keeps its days. So is round 2's outcome: a dropped day outside `from`/`to` is returned as read.
  - The code, the roxygen (R/wet_temp_fill.R:62–66) and the rule file carry both. The rerun's report will name the rule at 147e69e1, and the research file's Produced-by line names e9ed8b02.
  - NEWS.md:36 ("dropped and filled with the gap") is the same summary, but NEWS states it at release level.
  - **Rule:** code-check.md "Documentation Staleness"

## Tokens: what each is computed from, against what the guarded code reads

| token | computed from | guarded code reads | not covered (and not accepted) |
|---|---|---|---|
| `rule_md5` (`held_md5()`) | bytes of `scripts/temp_edge_rule.R` against `git show 147e69e1:<file>` | `te_gap/k/j/no_peer` (held to the package constants at L77–78), `te_flag_reference()`, `te_verdict()`, both margins, the amendment text | nothing in the rule file. The amendment's figure 79 disagrees with what L203 computes (finding 1) |
| `code_commit` + `code_same()` | `git rev-parse HEAD` and `git status --porcelain --untracked-files=normal -- R scripts`, at L53 (before `load_all`), L299, L324 and L461 | R/ (main `load_all` L54, workers L297), the script itself, the rule file, `scripts/temp_baseline_lib.R` (not read by this script) | (a) git's exit status: a failing `git status` reads as clean (finding 2); (b) files git ignores under R/ (finding 2). Outside a checkout both calls fail identically, so L53 passes, but `held_md5()` stops at L74 before any work: fails closed there |
| flag cross-check (`ours` vs `te_flag_reference`) | `wet_fill_flags(full_prep)` against the reference flagger, whole records | flags on held-out preps, the exemption, `refit()`, output rows | accepted (whole records only). The exemption is now counted separately by `exempt_full`/`n_exempt` |
| `exempt_full`, `applied`, `margin`, `n_exempt` (new in R3) | `exempt()` = `!p %in% prep_without(p, drop)$fit_st`, the criterion `wet_fill_screen()` uses at R/wet_temp_fill.R:474–475 with the same arguments (`from`/`to` NULL, `min_days` 365, same `r2`) | the report's drop count, its by-station table and the Amendment-1 line | `margin` is computed before the drops (finding 1) |
| `same()` (data-raw) | `identical()` with `commit`, `retrieved`, `cd` and `gsdd` dropped | every bundled value | accepted |

## Enumeration

The candidate set was built by grepping the listed files for `screened`, `wet_fill_flags`, `wet_fill_screen`, `wet_fill_swap`, `flag`, `drop`, `exempt`, `applied`, `refit`, `min_days`, `filled`, `63`, `29`, and by reading the diffs of the tests, NEWS, CLAUDE.md, research/ and the article. Line numbers are at HEAD 6fb6edbd.

| file:line | copy of the fact it holds | source of truth | verdict and evidence |
|---|---|---|---|
| R/wet_temp_fill.R:451–452 | `wet_screen_k` 4, `wet_screen_j` 1 | scripts/temp_edge_rule.R:66–67 | holds: `identical()` at temp_fill_validate.R:77–78 and test-temp_edge_rule.R:33–37 |
| R/wet_temp_fill.R:374 | `wet_fill_gap` 3 | temp_edge_rule.R:65 | holds: same assertion, L77 |
| R/wet_temp_fill.R:388–445 (`wet_fill_edges`) | which days are edges, their z and their peers | the rule text, L20–30 | holds: equal to the reference flagger on a constructed pool (test L71–103) and on the archive (63 days, the run's log) |
| R/wet_temp_fill.R:456–459 (`wet_fill_flags`) | which days are flagged | rule L32–33 | holds, as above |
| R/wet_temp_fill.R:469 | `fl`: the flags in the call | `wet_fill_flags` | holds: the same call |
| R/wet_temp_fill.R:470–471 | `fl$t_mean_c`, the value as read | `temp` after `wet_fill_clean()` (unique station-day, L270) | holds: the key is unique, so the match is exact |
| R/wet_temp_fill.R:473–474 | rows dropped for the refit | `fl` for that station | holds: the same dates. The calendar is unchanged, because an edge whose change is testable is never the first or last observed day in the calendar (its change would be NA) |
| R/wet_temp_fill.R:475–477 | exemption: the station leaves `fl` and its prep stays | Amendment 1 | holds: `fl` is filtered in the branch that skips the swap. Test L105–117 |
| R/wet_temp_fill.R:479, 489–494 | `wet_fill_swap()`: the station's prep without its days | `one` | holds: every caller guards `fit_st` first (L475; validate L186 and L238) |
| R/wet_temp_fill.R:481–483 | `screened` = the drops applied | `fl` after the exemption | holds |
| R/wet_temp_fill.R:200, 217–233 | the output: every row of `temp_in`; a row at a fitted NA inside `fill` is replaced by the fill | the prep's `series$y` (NA only at a dropped day or a missing day) and `fill` | holds: a dropped day inside `fill` comes back filled (test L19–41), outside it as read (test L119–133), and an exempt day as read (test L112–115) |
| R/wet_temp_fill.R:357–359 | `fit$n_obs`, counted after the screen | the swapped `prep$n_obs` | holds: test L40 (`n_obs - 1`) |
| R/wet_temp_fill.R:44, 49–70 (roxygen), man/wet_temp_fill.Rd:136–139 | the rule, the exemption, filled where `from`/`to` reach and as read elsewhere | code above | holds: Rd matches the roxygen |
| R/wet_temp_fill.R:79, Rd:154 | "no more than 0.01 °C or 0.22 °C-days" | the validation report | accepted (checked after the rerun) |
| R/wet_temp_fill.R:113–115, 126–131 | `screen` param; `screened` columns and zero rows | L481 | holds: test L52–58 (zero rows, named columns, Date) |
| scripts/temp_edge_rule.R:32–35 | "flagged days are dropped and those stations fitted again" | the rule as registered | holds, together with Amendment 1 at L56–63 |
| scripts/temp_edge_rule.R:49–51 | "113 edges at z >= 4, 63 with peers below 1" | data/checks/temp_edge_screen.txt | holds: 63 flags (z > 4) in the run's log. No edge sits at exactly z = 4 |
| scripts/temp_edge_rule.R:61–63 | "fires at no station's whole record"; "smallest margin … 79 days" | the archive | first half holds (63 of 63 applied). 79 holds only after the drop (444 − 365). The validation prints 80: **does not hold against L203** (finding 1) |
| scripts/temp_edge_rule.R:78–146 | `te_flag_reference`: flags before the exemption | rule text | holds: the amendment says so |
| scripts/temp_edge_screen.R:79–85 | counts of z >= 4 with peers < 1 (rule-free) | `wet_fill_edges` | holds: it states no drop count |
| scripts/temp_fill_validate.R:21–32 (header) | the screened arm: held-out flags, refit of changed peers, drops filled in GSDD | the code below | holds |
| scripts/temp_fill_validate.R:169 | `flag_set` | flags | holds |
| scripts/temp_fill_validate.R:170–182 | `prep_without`: a station prepared without its drops, cached by station and dates | `wet_fill_screen` L474 | holds: the same arguments. Cache keys cannot collide across stations |
| scripts/temp_fill_validate.R:184 | `exempt()` | R/wet_temp_fill.R:475 | holds |
| scripts/temp_fill_validate.R:185–188 | `refit()`: exempt → `full_prep`'s entry, else the reduced one | `wet_fill_screen`'s branch | holds |
| scripts/temp_fill_validate.R:189–197 | `full_flags`, held to the reference | rule | holds (63 days, log) |
| scripts/temp_fill_validate.R:198–199 | `screen_prep` | `wet_fill_screen` on whole records | holds (round 3 measured it end to end) |
| scripts/temp_fill_validate.R:201–202, 204 | `exempt_full`, `applied`, the message | the exemption | holds: 63 at 29 |
| scripts/temp_fill_validate.R:203 | `margin` | post-drop `n_obs - min_days` | **does not hold** (80 against the registered 79; `Inf` errors `sprintf` when none is screened) |
| scripts/temp_fill_validate.R:225 | held-out `fl` | `wet_fill_flags` on the pool with s swapped in | holds (round 3: RMSE equal to `wet_temp_fill()` to 12 digits) |
| scripts/temp_fill_validate.R:228–233 | peers refitted under new flags; `n_exempt` for peers | `refit` | holds. A peer that is exempt with unchanged flags keeps `full_prep`'s entry via `screen_prep`, and the report line says it counts changed peers only |
| scripts/temp_fill_validate.R:234–243 | held-out `drop_s`, `keep_s`, exemption, `n_exempt` | `wet_fill_screen`'s branch | holds |
| scripts/temp_fill_validate.R:256–257 | `ks`, `beside` | `drop_s` on `scr`'s calendar | holds: the drops are calendar days, and the hidden runs are contiguous |
| scripts/temp_fill_validate.R:262–265 | screened-arm GSDD: kept days, hidden fill, drops filled | `wet_temp_fill()` output | holds: `keep_s`, `tr` and `drop_s` are disjoint |
| scripts/temp_fill_validate.R:281–288 | `n_drop`, `n_drop_beside`, `n_exempt`, `drop_err` | `drop_s` | holds |
| scripts/temp_fill_validate.R:300–303 | worker exports (`prep_without` closure with its cache, `exempt`, `refit`) | main | holds: the closures' free variables are all exported |
| scripts/temp_fill_validate.R:340–342 | "flags equal the rule's … (%d days)" | `ref_flags` (before the exemption) | holds: it says flags, not drops |
| scripts/temp_fill_validate.R:371–386 | by-station drops and the Amendment-1 line | `applied`, `exempt_full`, `margin`, `n_exempt` | holds except `margin` (finding 1) |
| data-raw/temperature_vignette_data.R:167, 284–288 | `screened`; drops masked for the `rmse_open` check | `attr(fill, "screened")` | holds: the screen is filtered after the exemption, and the check uses tolerance 1e-10 |
| data-raw/temperature_vignette_data.R:294–302 | exactly one drop in the year, the edge day; the filled pattern includes it | the fill | holds: it refuses otherwise. `from`/`to` are NULL, so the edge is inside `fill` |
| data-raw/temperature_vignette_data.R:341–349 | `screen = FALSE` comparison; `edge` with its test | `fill_off`; `screened` | holds: `identical()` on observed days |
| data-raw/temperature_vignette_data.R:403–407 | `same()` | the bundle | accepted |
| tests/testthat/test-wet_temp_fill.R (diff L19–155) | screened row, filled day, `n_obs - 1`, exemption, `from`/`to` | the package | holds |
| tests/testthat/test-temp_edge_rule.R:33–37 and the reference cases | constants; reference flags | rule file | holds |
| tests/testthat/test-vignette_data.R:416–420, 436–460 | filled = window − observed + 1; edge filled; no-screen keeps the reading | bundle | holds while the bundle has one drop (the data-raw script refuses otherwise) |
| vignettes/articles/segment-temperature.Rmd (diff L306–332) | filled pattern = gap ∪ edge; edge z > 4, peers > 1, peer_z < 1 | bundle | holds (`stopifnot`) |
| NEWS.md:36 | "drops 63 days at 29 of 255 stations"; "dropped and filled with the gap" | run's log; code | the count holds. The description omits the exemption and the `from`/`to` case (release-level summary; finding 3) |
| NEWS.md:36–37 | 0.004 °C / 0.22 °C-days; 1,005 station-years at 258 | report | accepted (checked after the rerun) |
| CLAUDE.md:62 | "fits that station again without it", "registered at e9ed8b02" | code; rule at 147e69e1 | **does not hold** (finding 3) |
| research/station_temperature_fill.md:3, 74 | rule without the exemption; "each dropped day is filled with its gap"; "at e9ed8b02" | code, roxygen, rule at 147e69e1 | **does not hold** (finding 3) |
| research/station_temperature_fill.md:76; research/README.md row | "63 days at 29 of 255 stations" | run's log | holds |
| research/temperature_bayesian_alignment.md:96, 97, 105, 109 | anchors `min_days` :311, `fill_range` :307, `peers_first_fit` :319, `edge_screen` :454 | the anchors' lines now: 315, 311, 323, 458 | does not hold now (shifted by 4 by the roxygen added in R1–R3). `scripts/temperature_bayesian_alignment_check.R:425` fails on it at the regeneration that is already accepted |

index, diff and changed files read from file
