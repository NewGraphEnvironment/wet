# Code-check round 2 (#236, #222, #224, #247)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); the
  "Rules that stand alone" headings by index line. Read: all 14 mechanism sections' prose.
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit ...",
  "Rscript reads a script as it runs ...", "`identical()` on two reader results tests the
  reader, not the file", "Regenerated binaries churn git even when nothing changed",
  "A `data-raw/` script must load the source tree, not the installed package", "Postgres row
  order is never fixed unless the query fixes it ...", "Tests that silently do not run",
  "Forked `parallel::mclapply()` workers segfault ...", "`clusterApply()` returns `NULL` ...".
  About 125 headings not read in full (their index lines name tools or shapes the diff does
  not use).
- code-check-shell.md: no section read in full; the diff's only shell-adjacent code is two
  `system2("git", ...)` calls, covered by the R heading above. 78 headings not read.
- code-check-spatial.md: no section read in full; the diff touches no spatial code. 101
  headings not read.

## Tokens against what the guarded code reads

| token | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| `rule_md5` (`held_md5()`) | `scripts/temp_edge_rule.R` in the working tree vs `git show e9ed8b02:scripts/temp_edge_rule.R` | `sys.source(rule_file)`: `te_*` constants, `te_flag_reference()`, `te_verdict()` | nothing in the rule file; the scoring code that builds `te_verdict()`'s input (`score_one()`, the `arms` frame) is outside it and only recorded by `code_commit` (by design, not a defect) |
| `code_commit` + porcelain clean on `R/`, `scripts/` | HEAD and the working tree of `R/` and `scripts/` **at line 66, before any work** | the main process's `load_all()` (line 1) and **each PSOCK worker's own `load_all(root)` at line 278**, after inputs, `full_prep`, flags and `screen_prep` are built | the workers' load: an edit, commit or checkout between line 66 and line 278 is scored and reported under the old commit (finding 1) |
| `identical(ours, ref_flags)` | `wet_fill_flags(full_prep)` vs `te_flag_reference()` on `full_prep`'s departures, in the main process | the screened arm's flags, computed per holdout by `wet_fill_flags(sub)` in the workers, and the drop-and-refit that follows them | the departures themselves (shared input, intended by the rule's definition); the workers' copy of `wet_fill_flags()` (finding 1); the validation's re-implementation of `wet_fill_screen()`'s drop-and-refit, which can diverge from the package (finding 2) |
| `same()` in `data-raw/temperature_vignette_data.R` | `identical()` of the bundle with `provenance$commit/retrieved/cd/gsdd` dropped | every bundled value | only the dropped provenance fields (accepted in round 1) |

## Findings

- **[severity: bug]** scripts/temp_fill_validate.R:176 and :215 — round 1's short-station
  fix in `refit()` returns the `prep` it was given unchanged when the drop would leave the
  station under 365 days. That is right when building `screen_prep` from `full_prep`, but in
  `score_one()` the peer loop calls `refit(sp, p, flag_set(fl, p))` with `sp` initialised
  from `screen_prep`, where `p` already carries its whole-record *screened* preparation. A
  peer that was screened on its whole record, and whose holdout flags differ and would leave
  it short, therefore stays fitted without its whole-record flagged days, whereas
  `wet_temp_fill()` (`wet_fill_screen()` skipping a short station) would fit it with all its
  days. The scored screened arm then is not what the package computes on the held-out data.
  Rare (needs a peer within a few days of 365 observed and holdout flags that add a drop),
  but the guard was added to make the arm mirror the package. Fix: on the short branch swap
  in the unscreened preparation (e.g. `refit(prep, p, drop[0])`, or `full_prep`'s entry for
  `p`) rather than returning `prep`.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** scripts/temp_fill_validate.R:66-69 vs :275-278 — `code_commit`
  and the clean-tree refusal are taken before the run, but the scored work (`score_one()`,
  hence `wet_fill_prepare()`, `wet_fill_flags()`, `wet_fill_station()`) runs in PSOCK
  workers that `load_all(root)` R/ only after the inputs, `full_prep`, the archive flag
  check and `screen_prep` are built. An edit to R/, a commit or a checkout in that window
  (the CLAUDE.md "Rscript reads a script" note says a later R/ edit cannot reach a run in
  progress; here it can) mixes two code versions in one run: the main process's flags and
  `screen_prep` from one tree, the workers' scoring from another, with the report naming
  the first commit and saying "the package's flags equal the rule's". Fix: re-read HEAD and
  the porcelain status after `clusterEvalQ(... load_all ...)` (and before writing the
  report) and stop if either moved, or have each worker return HEAD with its result.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/wet_temp_fill.R:474 with :221 — round 1's fix keeps a station
  the drop would leave short, but a screened day outside `from`/`to` still vanishes from
  the output: it is removed from `temp` (line 474), so it is not returned as observed, and
  `gap <- is.na(st$y) & st$fill` (line 221) does not fill it because `fill` is FALSE
  outside the range. Without the screen every observed row is returned, inside the range or
  not. Measured in a scratch worktree on the test helpers' pool (bump 08AA001 on
  2019-08-01 by 5, hide 2019-08-02..20, `from = "2019-09-01", to = "2019-11-30"`): the day
  is listed in `attr(, "screened")`, and 08AA001 returns 1,076 rows against 1,077 observed
  input rows and 1,077 with `screen = FALSE`; 2019-08-01 is absent. The roxygen does say the
  dropped day is filled "where `from` and `to` reach it", but round 1's commit message
  states the screen "never removes a reading from the output", which this path breaks, and
  a later `wet_temp_gsdd()` or window statistic on that year loses the day. The guard was
  keyed to one cause (`min_days`) rather than to the outcome (every input reading is in the
  output, observed or filled). Fix: return a dropped day outside the fill range as an
  observed row (or extend `fill` to the dropped days).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Checked and found sound: the ordered aggregates in `wet_temp_eccc()` (`(sec, v)` and `hh`
leave no order-relevant ties); `wet_fill_edges()` against `te_flag_reference()` term by
term (gap detection, spread set, peer set and peer change day, zero/NA spread handling,
`abs(a/b) == abs(a)/b`); the rule file is unchanged since e9ed8b02, which touched only the
rule, its test and the plan; `wet_fill_screen()`'s dropped days are never a station's first
or last observed day, so the calendar does not move; the zero-row paths of `screened`; the
`ship` renaming of methods and the data script's `row_of("season", "full")`; the article's
new guards; no private references in added lines.

index, diff and changed files read from file
