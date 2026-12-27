# Code-check round 2 for #240 (branch diff against origin/main, at 8ea5ae80)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading (6 read in full): "`on.exit()` at a script's top level never fires", "`normalizePath()` renames through a symlink and returns a missing path as it was", "Base `file.info()` has no inode column" (for its `$` on an absent column paragraph), "`read.delim()` quotes by default", "`identical()` on two reader results tests the reader", "Rscript reads a script as it runs"; the rest not read past the index line.
- code-check-shell.md: no heading read past the index line (the diff has no shell).
- code-check-spatial.md: no heading read past the index line (no spatial code changed in this round's fixes).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped); the stand-alone rules from the index only.

Index, diff and changed files read from file. The two new test files were run in a detached worktree of 8ea5ae80 (`test-channel_scale_lib.R` 68 passed, `test-channel_temp_rule.R` 46 passed, 0 failed, 0 errors), and the worktree was removed. No network request was made.

## The tokens, and what each covers (round 1's fixes included)

| Token | Computed from | What the guarded code reads | Not covered |
|---|---|---|---|
| Rule md5 against the blob at 80e61738 | bytes of `scripts/channel_temp_rule.R` vs `git show 80e61738:<path>` | the rule file (constants and `ct_*`, no I/O); no top-level name in it is redefined by any later-sourced file (re-checked by parsing all six sourced files and the compare script: no collision) | nothing |
| `code:` md5 (`tb_code_load()`) vs `temp_baseline.txt` | the 9 files of `tb_code_files` | `gsdd_year()` → `wet_temp_gsdd()` (self-contained with `wet_md_date()`, same file) → `gsdd::gsdd()`; `fill_files()`/`fill_load()`; the rest of `R/` via `load_all()` | the installed gsdd, now held by the `gsdd` line (next row) |
| `gsdd` line (fix 1) | `sprintf("gsdd %s", packageVersion("gsdd"))` vs the report's `gsdd 0.3.0.9007` line | `gsdd::gsdd()` and its argument defaults | a reinstall at the same development version from another commit: the installed copy records a `RemoteSha` from `HEAD`, and neither report records it. The baseline report only records the version, so this round cannot do better without the baseline recording it; noted, not a finding |
| `inputs` line | md5 of both files `fill_files()` names | `fill_load(files)$water` | nothing |
| frame key | `tb_frame_key()` over every field, recomputed on read | `fr$stations`, `fr$truth` | nothing |
| scores rds `frame`/`code` + `gsdd_mae` rows | `sc$frame`, `sc$code`, summary at 0.1 | per-row `gsdd`, `gsdd_obs`, `n`, `rmse`; `sc$verdict$baseline` and `names(sc$verdict$beats)` | the per-row values only through their aggregate, and the verdict fields (the report's "Baseline: regression" line is not compared). Low; no finding |
| crosswalk and weights md5 (fix 2) | `write.csv` of `xw` (ordered by `subid`, unique asserted) and of `w`'s `linear_feature_id, subid, share` (`routed_weights()` orders by `linear_feature_id`, unique asserted) | exactly those columns | printed, not held to anything: a rerun on another build shows as a report diff only. Accepted as round 1's remedy |
| outlet-area md5 (fix 2) | `write.csv` of the in-memory `area` rows for the downstream outlets | `area$area_km2` for the ratio column (deciding nothing) | its row order is the in-memory order, not the file's (finding 2) |
| fetch-log time guard + `bulk_unlogged()` (fix 3) | 200 rows of `logs/240/channel_temp_fetch.tsv` at or after the rule's commit time, matched on run (`what`) and file name | every `.nc` `bulk()` read (109; each matched a 200 row for its run when tabulated from the log and the cache: 73 listings + 109 + 3 discarded = 185 200s, 40 `.split` = 40 422s) | the bytes (the log's `bytes` column is not compared to the file); listings (accepted by design). The run lookup compares path strings (finding 3) |
| `batch_name()` / run dir | prefix of the first sorted id + md5 of the sorted ids; dir from model, scenario, variable | the request body and host constant; content checked by `setequal(ids)` and `check_days()` | nothing that fails toward pass; `.bad` now consulted before any request (fix 4, test restores the defect: a second call would raise the call count to 2) |

## Findings

- **[severity: bug]** research/pcic_channel_scale.md:67, from scripts/channel_temp_compare.R:376-380 (`dsum()`) — the research sentence sets PNWNAmet's daily RMSE "3.46 °C at the natural station-years" against "the leak-free baseline's 1.67 °C on the same station-years" as like for like. They are different statistics. PNWNAmet's is pooled over days (`sqrt(sum(rmse^2 * n) / sum(n))`), while the baseline's is the unweighted mean of per-station-year RMSEs (`mean(d$rmse_baseline)`). The report labels the second one ("its daily RMSE averaged over the same station-years"), but the research sentence drops that qualifier. Recomputed from the report's per-station-year table: the baseline's pooled RMSE on the same days is 1.83 °C (natural) and 2.33 °C (all classes), not 1.67 and 2.07. PNWNAmet's mean of per-year RMSEs is 3.29 and 3.27. So the comparison as written understates the baseline's error by about 0.15 to 0.26 °C. It decides nothing, but it is a printed comparison of unlike quantities. Separately, the same bullet follows the natural figures with "3.49 °C over every day PNWNAmet and a station share (31 stations, 19,003 days)", which is the all-classes context line. The natural one is 2.82 °C (17 stations, 9,286 days). Fix: compute the baseline's pooled RMSE in `dsum()` with the same formula (both `n` columns are equal in every row), or print both forms for both series; then reword the research bullet and say which class 3.49 covers.
  - **Rule:** none

- **[severity: fragile]** scripts/channel_temp_compare.R:176-178 and :401 (round 1's fix 2, the outlet-area md5) — when the loop fills a missing area, it `rbind`s the new row onto the in-memory `area` and saves a sorted copy (`saveRDS(area[order(area$subid), ], f_area)`), but `area` itself stays in append order. The provenance line then hashes `write.csv(area[area$subid %in% no_out$down, ])` in that in-memory order. On a run that starts from a partly filled cache (for example after a run stopped mid-loop, since the cache is saved per row) and adds an outlet whose subid sorts before a cached one, the md5 differs from the next rerun's, which reads the sorted file. That breaks "byte-identical on a rerun from the cache" for a reason unrelated to the data. The check that compares reruns catches it (it fails toward abort), but the line's md5 is then not a property of the file it names. Fix: sort `area` in memory before saving (`area <- area[order(area$subid), ]`), or hash the subset after ordering by `subid`.
  - **Rule:** code-check.md "Serialization loses meaning silently"; code-check.md "One fact derived twice"

- **[severity: fragile]** scripts/channel_temp_compare.R:250-253 (round 1's fix 3, the run lookup before `bulk_unlogged()`) — each scored file's run is found by comparing the strings `bulk_run_dir(bulk_dir, models, …) == dirname(f)`. R's `dirname()` expands a leading `~`, and `file.path()` does not. So when `WET_DATA_ROOT` reaches R with a literal tilde, every file fails the lookup: no run matches, and the script stops with "is in no run's directory". Every other step accepts such a path, since `dir.exists()`, `file.exists()`, `list.files()` and `tools::md5sum()` all expand it. A literal tilde happens whenever the variable is quoted in the shell, for example `WET_DATA_ROOT="~/…/data"`. Checked: `dirname(file.path("~/data", "R1", "x.nc"))` returns the expanded home path. On a fetching run this stop comes after all the requests have been made, with a message that points away from the cause. It fails toward abort and loses no data (the files are cached), so it is fragile, not wrong. Fix: take the run from the batch loop that read the file. `bulk()` is called once per model, so record `paste(m, sc_m, "water_temp")` beside `b$files` there rather than inferring it from the path afterwards.
  - **Rule:** code-check.md "A proxy is not the property"

Round 1's other fixes hold:
- The `gsdd` guard reads the exact report line, refuses a missing or duplicated line, and prints the version.
- The crosswalk and weights md5s cover every column the script reads of them, in a fixed row order.
- `bulk_unlogged()` matches on run and file name, after the rule, on 200s only, and its test covers a pre-rule 200, a 422 and a run mismatch.
- The `.bad` check sits before any request, and its test fails if the check is removed.

The research and CLAUDE.md access claims were checked against the logs and agree:
- 225 requests, 185 answered 200 and 40 answered 422, 516.9 MiB; gaps between requests at least 9.2 s on whole-second log stamps.
- The pilot's 2,349 requests: 595 answered 200 and 1,754 answered 422, over 78.6 min, 842.6 MiB.
- The per-domain time axes of PNWNAmet's `water_temp` files, as stated.

No security issue found.

index, diff and changed files read from file
