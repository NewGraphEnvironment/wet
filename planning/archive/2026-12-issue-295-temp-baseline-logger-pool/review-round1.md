## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: the header and the prose of all 14 H3s under `## Mechanisms` (table rows skipped). The other 25 H3s not read.
- `code-check-r.md`: 22 of 136 headings read, 114 not. Read: `match()` treats NA as a value; `unlist()` prefixes; `paste()` with a zero-length argument; `sort()`/`order()` collation; Postgres row order; a database driver's value; `data.frame()` recycles; under `R CMD check`; `stats::aggregate()`; `ifelse()` with an all-NA test; `system2(stdout = TRUE)`; `c(name = x)`; `read.delim()` quoting (its longest lines cut); `tolerance` is relative; `$` partial-matches; `identical()` on two reader results; `vapply(USE.NAMES = FALSE)`; tests that silently do not run; `expect_false(identical())`; a library call that dispatches on a global option; numeric routines; `skip_if_not()` (its evidence cut).
- `code-check-shell.md`: 2 of 77 read (git plumbing calls; a failed `git fetch`; the first 45 lines of each), 75 not. The diff has no shell.
- `code-check-spatial.md`: 6 of 101 read (FWA lookup area follows watershed codes; FWA main flow; a relation between FWA codes is not a place; a name is not a key; a coordinate stored as an attribute; canonicalize geometry before hashing; the first 45 lines of each), 95 not.

index, diff and changed files read from file

## What the token covers
The token is `tbl_code_md5()` over `tbl_code_files` (8 files) beside the gauge's `tb_code_md5()` over `tb_code_files` (9). Derived with the tree's `walk_wet()` / `walk_wet_files()` from the `wet_*` names in the lib plus `wet_temp_daily`, less `wet_md5_text` (it builds the md5) and the names that appear only in comments.

| what the guarded code reads | in the token |
|---|---|
| logger lib, rule, script; `scripts/temp_baseline_traits.R`, `scripts/pcic_routed_lib.R`, `scripts/wb_fit_lib.R` | yes (logger) |
| `R/wet_logger_daily.R`, `R/wet_temp_daily.R` | yes (logger) |
| gauge lib, rule, scoring and recovery scripts; `R/wet_temp_fill.R`, `R/wet_temp_gsdd.R`, `R/wet_donor_mean.R`, `R/wet_cv_folds.R` (`wet_fwa_upstream()`) | yes (gauge) |
| `scripts/temp_fill_validate.R`, as `tb_code_loader()` takes it | yes (gauge) |
| `scripts/temp_fill_validate.R`, as `tbl_code_loader()` takes it again (`truth_years`, `shapes`, `hidden_days`, `gsdd_year`, `held_md5`) | not held still: finding 3 |
| `R/wet_bcenv.R` (`wet_bcenv_check()`, `wet_snapshot_unavailable()`, called by `wet_logger()` and `wet_logger_members()`) | **no**: finding 4 |
| `R/wet_station_daily.R` (`wet_approval_final`, reached through `wet_temp_daily()`) | no; only the ECCC branch reads it, which no logger id takes |
| registry, manifest, placement and clock files, which `tbl_sites()` and the reader read | no; the plan's logger key is to cover them, but its list (Phase 2) omits the clock file, which `tbl_series_files()` returns |
| glacier and lake caches, province run `upstream/`, fwapg rows, stored gauge scores | no; data, named by key or held by the script to come |
| installed `gsdd`, `cd`, `sf`/PROJ | no; the gauge report prints `gsdd` and names `cd` in its inputs line |

## Findings
1. **[severity: bug]** scripts/temp_baseline_loggers_lib.R:32-33 — `tbl_series_files()` errors for the Nechako series, so `tbl_sites()` cannot return any site. `wet_logger_path()` is one `system.file()` call, and given a vector of names `system.file()` returns only the files that exist; it does not return `""` for the missing one. `nhg` has no `_clock.csv`, so the result has length 3 and `names(f) <- c("manifest", "sites", "placement", "clock")` stops. Run in a worktree after `load_all()`: `tbl_series_files("nhg", "15053907")` gives `'names' attribute [4] must be the same length as the vector [3]`, `tbl_sites()` gives the same, and `ubr` works. For the same reason the "lacks a manifest, registry or placement file" refusal below it can never be reached. Calling `wet_logger_path()` once per name (a `vapply`) fixes both: with that, `tbl_sites()` returns 50 sites, 45 placed. No test calls `tbl_sites()` or `tbl_series_files()`: the dry run hands `tbl_frame()` a made-up site table. Both read only tracked files, so a test on the real registries scores nothing.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

2. **[severity: fragile]** scripts/temp_baseline_loggers_rule.R:14, 36, 44 — the registered rule does not fix its own inputs, so the pool or the scores can change with the locked file unchanged.
   - Sites are "every site of every series in `wet_logger_versions`", a package variable. A third series, or a new version of one, enters the pool with no amendment, while "What was seen" describes these 50 sites. Name the two versions (`nhg` 15053907, `ubr` 20261204).
   - "The gauge frame" and "its gauge-pool statistic" name no frame. Outcome 2 rests on one (`df0de9be8a`).
   - "The site's own daily air" names neither product nor point, and "kept days" names neither reader nor window. Only the plan says `cd::cd_extract_daily()` `tmean` at the registry's coordinates, and `wet_temp_daily()` over 2002-2025. The air point is a real choice (the registry's coordinates or the segment), it moves every run and benchmark, and as written it could be changed after the scores without touching the rule. The gauge rule has this fixed through the dated caches its header names; nothing registered does it for the loggers.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** scripts/temp_baseline_loggers_lib.R:489-493, 501 — `tbl_code_load()` takes `truth_years`, `shapes`, `hidden_days` and `gsdd_year` from `scripts/temp_fill_validate.R` after `tb_load()` has already done its second hash, and that file is not in `tbl_code_files`, so neither check sees it move. Shown in a worktree: with the shoulders' end edited from 05-15 to 05-31 just before `tbl_code_loader()` and restored just after, `tbl_code_load()` returned the unedited md5s, `tk$shapes` held 05-31, and `tbl_code_same()` then passed. An edit that stays is caught only at the write, by `tbl_code_same()`. Checking the gauge md5 again after `load(envir)` (`tb_code_same(gauge)`) closes it.
   - **Rule:** code-check.md "A guard that fails toward pass"

4. **[severity: fragile]** scripts/temp_baseline_loggers_lib.R:469-474 — `tbl_code_files` omits `R/wet_bcenv.R`, though the comment says it holds "the R/ files the wet objects it reaches live in". `wet_temp_daily()` reaches `wet_bcenv_check()` there through `wet_logger()`: the check that holds each logger file to its manifest md5. Its edit would not move the token. `R/wet_station_daily.R` (`wet_approval_final`) is reached too, but only on the ECCC branch. A test that derives the list by `walk_wet()` will go red on both, so either add them or state the exemption.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** scripts/temp_baseline_loggers_rule.R:65-67 against scripts/temp_baseline_loggers_lib.R:347-353 — the rule registers "daily RMSE on the observed days of the shoulders-only seasons", which reads as one RMSE pooled over those days. The code prints the mean over seasons of each season's RMSE, so a season with few observed days counts as much as a full one, and a site with three seasons counts three times. The report's line (450-453) repeats the pooled wording. It decides nothing, but the header and the function say different things: write "the mean over those seasons of the season's daily RMSE" in both.
   - **Rule:** code-check.md "A proxy is not the property"

6. **[severity: fragile]** scripts/temp_baseline_loggers_rule.R:41-42 — the leak-free pool is registered as removing gauges "upstream or downstream of the site"; `tbl_related()` also removes a gauge on the site's own fundamental watershed, which is neither (its own comment says "or on the same one"). Today it makes no difference: 0 of the 43 placed sites past the distance test are on a kept gauge's watershed. Add "or on the same one" to the rule so it states what the code does.
   - **Rule:** none

7. **[severity: fragile]** scripts/temp_baseline_loggers_rule.R:71-77 — "What was seen before this was registered" is incomplete. Also seen: complete and shoulders-only seasons per site (tracked in `data/checks/temp_loggers_*.txt`), and the gauges in each site's fold, 08KE having none (`planning/active/findings.md`), which the rule's "where the frame keeps no gauge there, every gauge trains" answers. No score is involved, but the paragraph is the record that the rule was set blind, and it cannot be corrected later without an amendment.
   - **Rule:** none

## Checked and found right
- Thresholds, boundaries, the one-pool case and the 10-site floor in `tbl_verdict()` are as the header says; `tb_verdict()` is called unchanged.
- The drop reasons run in the header's order.
- On the real gauge frame and stored scores (gauges only): `tbl_gauges_same()` passes, `tbl_gauge_pool()` gives 293.9, 298.0 and 97.5, baseline regression, and the gauge code md5 recomputed from the tree equals the stored one.
- The header's counts hold from the placement files and fwapg: 45 of 50 placed; 35 on order 5 to 8, 8 on order 3 or 4, 2 on order 1 or 2; every segment one watershed and on its own line; two placed sites within 0.5 km of a kept gauge (0.02 and 0.42 km).
- Both new test files pass in a clean worktree at HEAD with the five files copied in.
- No logger temperature was read and no logger site was fitted, predicted or scored in this review.
