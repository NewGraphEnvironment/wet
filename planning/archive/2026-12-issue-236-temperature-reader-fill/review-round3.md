# Code-check round 3 (#236, #222)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`; of the rules that stand alone, "Do not edit files a long test run is reading" and "Documentation Staleness". 23 other headings not read (Security, YAML, URL, spreadsheet: nothing in the diff uses them).
- code-check-r.md: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "Rscript reads a script as it runs…", "A `data-raw/` script must load the source tree…", "`identical()` on two reader results tests the reader, not the file", "`identical(-0, 0)` is TRUE in R…", "`match()` treats NA as a matchable VALUE…", "`paste()` with a zero-length argument…", "`data.frame()` recycles a scalar against a zero-length column", "`clusterApply()` returns `NULL` for no tasks…", "Forked `parallel::mclapply()` workers segfault…", "Tests that silently do not run", "`stats::aggregate()` has three separate silent behaviours…". 124 not read.
- code-check-shell.md: "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs". 75 not read.
- code-check-spatial.md: none read. The diff's spatial code (the vignette's snap and fwapg queries) is unchanged since earlier rounds. 101 not read.

## Tokens: what each is computed from, against what the guarded code reads

| token | computed from | guarded code reads | not covered |
|---|---|---|---|
| `rule_md5` (`held_md5()`) | bytes of `scripts/temp_edge_rule.R` against `git show e9ed8b02:<file>` | `te_gap/k/j/no_peer` (held `identical()` to the package constants), `te_flag_reference()`, `te_verdict()`, both margins | nothing in the rule file. The rule's text says every flagged day is dropped; the package's short-station exemption is not in it (finding 3) |
| `code_commit` + `code_same()` | `git rev-parse HEAD`; `git status --porcelain -- R scripts`, checked at start, after the workers load, and before each write | R/ (main `load_all` at L45, workers at L280), the script itself (read incrementally by Rscript), the rule file | (a) `DESCRIPTION`/`NAMESPACE`, which `load_all` reads (the report prints wet's version from `DESCRIPTION`); (b) installed cd, gsdd, duckdb, tidyhydat: versions are printed, not guarded; (c) the input caches under `data/temp_fill/`: their md5s are printed, not guarded; (d) untracked files under R/ when the user's git config sets `status.showUntrackedFiles=no` (finding 1); (e) the main process's own load, which comes before HEAD is captured (finding 2). The exit status of `git` is never read. Outside a checkout `held_md5()` stops first, so this does not fail toward pass at the start. A pruned worktree mid-run makes `rev-parse` fail, so `code_same()` returns FALSE: it fails closed |
| flag cross-check (`ours` vs `te_flag_reference`) | `wet_fill_flags(full_prep)` against the reference flagger, on whole records only | the flags on held-out preparations (same function, other inputs), the short-station exemption, `wet_fill_swap()`/`refit()`, how output rows are assembled | the exemption, the refit, and the held-out inputs. The mirror is now measured directly (below) |
| `same()` (data-raw) | `identical()` of the values with `commit`, `retrieved`, `cd` and `gsdd` dropped | every value in the bundle | by design (accepted) |

## Mechanism and its reach

**Mechanism.** The screen's "drop" is held in several parallel representations, and nothing ties them together:
- rows removed from `temp`;
- the station's swapped entry in `prep`;
- the flag list, which becomes `screened`;
- in the validation, `full_flags`, `refit()`'s cache and `drop_s`.

Each consumer rebuilt its own view from whichever representation it held. The rules themselves (which days drop, which stations are exempt, which rows come back) live once in `wet_fill_screen()`/`wet_temp_fill()` and are restated by hand in `scripts/temp_fill_validate.R`. Every R1/R2 defect was one representation updated and another left behind:
- the output was rebuilt from the reduced `temp`;
- the short branch lived in `swap` but not in the screen;
- `refit()`'s short path returned a stale screened entry;
- the clean-tree check ran on disk before the code that reads disk was loaded.

Reach in this diff, each checked at HEAD 13848cfd:

1. `wet_temp_fill()` output assembly: **holds**. It reads `temp_in`, removes an observed row only where that date is filled (`st$date[gap]`), and returns every other observed row as read. A screened day inside the calendar but outside `fill` comes back as read (test at test-wet_temp_fill.R:375).
2. `wet_fill_screen()` exemption and `screened`: **holds**. `fl` is filtered in the same branch that skips the swap.
3. `wet_fill_swap()`, now unconditional: **holds**. Every caller guards `fit_st` first: `wet_fill_screen` L475, `refit` L178, `score_one` L204 and L223. The precondition is not asserted inside `swap`: a future caller passing a short `one` would insert NULL entries and append the station to `fit_st`.
4. The validation's `refit()`: **holds**. A short case swaps in `full_prep`'s entry.
5. The held-out station in `score_one`: **holds**. A short case goes back to `p1` with an empty `drop_s`. The calendars of `full` and `scr` are equal (same `from`/`to`), so index `k` is valid for both.
6. Peers in `score_one`: **holds**. Flags come from `sub`, which equals the pool-wide flags because peers are per group.
7. **Measured end to end**:
   - Setup: the 08E pool from the 2026-12-03 caches, 4 flags, 77 truth years. `score_one()` was taken from the script by `parse()` and run on gap30; I took the three station-years where the arms differ most, all with drops.
   - `wet_temp_fill(heldout, screen = TRUE/FALSE)` gives a held-out RMSE equal to the validation's to 12 digits in all 6 arms: 08EE012 2021 (1 drop), 08EC013 2024 (2 drops) and 2025 (2 drops). So the hand mirror holds on the cases where it matters.
   - Not reached: the short-exemption branches (no 08E station is near 365 days) and from/to that differ from the record range.
8. The validation report's drop count and the console message: **does not hold**. Both count `full_flags`, the list before the exemption (finding 3). Measured: on the archive no station is exempt at whole records (smallest margin above 365 after its drops is 79 days, 08NN019), so the count is right today.
9. `data-raw/temperature_vignette_data.R`: **holds**. The `rmse_open` check masks `screened` (already filtered). Line 302's filled pattern holds after R2, because `from`/`to` are NULL, so the edge day is inside `fill`.
10. Registered rule against the package: **does not hold in the record** (finding 3).

## Findings

- **[fragile]** scripts/temp_fill_validate.R:69 — `git status --porcelain -- R scripts` obeys the user's `status.showUntrackedFiles`. Under `no`, a new untracked file in R/, which `load_all()` sources in the main process and in every worker, prints nothing, so `code_same()` passes and the report names a commit that does not hold the scored code. Reproduced in a scratch worktree: `?? R/zz_probe.R` by default, nothing under `-c status.showUntrackedFiles=no`, and the line again with `--untracked-files=normal`. The setting is unset on this machine, so the check works here. It is the guard's only defence against an untracked file. Pass `--untracked-files=normal` (or `all`).
  - **Rule:** code-check-shell.md "Git plumbing calls whose default answers a different question"
- **[fragile]** scripts/temp_fill_validate.R:45, 66–71 — the main process runs `load_all()` at L45, then captures `code_commit` and checks the tree at L66–71. This is the order R2 fixed for the workers. A commit that lands while L45 is loading leaves the main process holding the old R/. It computes `full_prep`, `full_flags`, `screen_prep` and the flag cross-check with that code, while the workers load the new commit and the report names it. The window is seconds, so this is unlikely. Fix: capture HEAD and check the tree before L45 (the check needs only base R and `git`).
  - **Rule:** code-check.md "A guard that fails toward pass" (a check placed after the read it guards)
- **[fragile]** R/wet_temp_fill.R:472–478, scripts/temp_fill_validate.R:177–178, 222–227, 353–364, report L322–324 — the short-station exemption added in R1 is not in the registered rule. `scripts/temp_edge_rule.R` says "the flagged days are dropped and those stations fitted again", and its header says an amendment made after scores were seen is listed apart. The exemption came after the scored run 332557c7 and no amendment records it. The flag cross-check compares flags before the exemption, so the report line "the package's flags equal the rule's" stays true even when the drops differ from the rule's. In the same way, "Days the screen drops from the stations' whole records" (L362) and the "screened N days" message count `full_flags`, not what was dropped. Measured: the exemption never fires at whole records on the archive (smallest margin 79 days), so no whole-record count is wrong today. It can fire for a held-out station whose record minus hidden days sits within its flag count of 365; the arm then scores unscreened, which matches `wet_temp_fill()` but not the rule. Either record it as an amendment (moving `rule_commit`, as the header allows), or have the validation assert the exemption fired nowhere and count drops from what `refit()` applied.
  - **Rule:** code-check.md "One fact derived twice"

index, diff and changed files read from file
