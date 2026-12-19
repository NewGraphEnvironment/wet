# Plan review: backlog move 40 (#299, member #297)

Blockers raised: 0
Owner forks: 0

One read-only Plan review, 2026-12-19, of the draft against #299, #297, move 29's archive (`planning/archive/2026-12-issue-267-geoglows-crosswalk/`), Amendment 1 and the scripts it names. 16 findings and two confirmations. Each claim below was probed before it was folded; what each changed is in `task_plan.md`.

| # | Kind | Finding | Probe | Verdict |
|---|---|---|---|---|
| 1 | Ordering | A second run is refused by the clean-tree guard on `data/checks/` and overwrites the first report, so "run, run again, cmp" cannot run as written (move 29 met it) | `scripts/runoff_products_compare.R:69-71` | Folded: commit after run 1, `git diff --exit-code` after run 2 |
| 2 | Gap | The report must name the fit by province run (Amendment 1); the current report names only the scoring and bundle md5s; the rule line should name Amendment 1's commit | report line 5 | Folded |
| 3 | Assumption | The daily store is being extended (its shape ran to 2026-11-30), so two runs' daily md5 lines can differ | date arithmetic on move 29's shape | Folded: back-to-back pair, daily `.zmetadata` compared across the pair, rerun on a change |
| 4 | Assumption | The daily Q is blosc zstd; only river_id (lz4) was ever decoded | `gdalinfo --format Zarr` lists zstd | Folded: Phase 1 decodes the daily `time` before any discharge |
| 5 | Gap | Missing report items: distance per gauge, own-years error by zone and its source held to `cal$obs`, the plumbing numbers, "d of 0 or less", the Versions statement, licence lines and `licenses.md`'s md5 | rule lines 202-203, 340-361 | Folded |
| 6 | Gap | The daily store's guards written only generically | rule lines 352-361 | Folded: each a named stop |
| 7 | Assumption | The plan allowed reads from the crosswalk's mirror; the run needs none, and the cached river_id decode must not be reused | `scripts/geoglows_crosswalk.R:224-233` | Folded |
| 8 | Scope | The worktree's own `data/wb` departs from the member body | the body's line was a mechanism line of the plan session, not an owner answer (archive `task_plan.md`, the three answers) | Kept as decided, reason stated; a cut carried from another machine is asked at build time |
| 9 | Scope | Deleting fetched run directories is a stored-data choice | — | Folded: nothing deleted in this move; removal is the owner's |
| 10 | Gap | `scripts/pcic_coverage.R:258` prints a now-stale line into a tracked report; the upstream draft #258 names not mentioned | grep; the draft is open | Folded: a follow-up issue naming move 40; a comment on the draft owed |
| 11 | Assumption | Sharing `xwalk_text()` edits the crosswalk script, whose md5 keys the cached table | `scripts/geoglows_crosswalk.R:190-198, 330` | Folded: copied, with `chunk_digest()`'s key form |
| 12 | Gap | The Phase 1 probe was unlogged and compared grids, not the md5 the run holds | crosswalk report line 11 | Folded: logged to `logs/299/probe_fetch.tsv`, md5 probed |
| 13 | Ordering | Table and `cal` holds should precede any fetch; the guards' stop proof must precede the first Q read | — | Folded |
| 14 | Gap | The run command omitted `WET_DATA_ROOT` | `compare:76` | Folded |
| 15 | Acceptance | "Q requests after the commit time" cannot fail; several proofs named no method | round 15: no Q chunk ever fetched | Folded: fetch-log order and counts, greps, sample keys and per-gauge product mm held to the first report, the prior-art claim list |
| 16 | Gap | Script changes after the first decode should be listed | — | Folded |

Confirmed: both round-15 steps are in the plan; the worktree's own `data/wb` is sound against `wb_key_dir()`, `fit_dir` and the clean-tree guard.

## Files the plan names

planning/archive/2026-12-issue-267-geoglows-crosswalk/task_plan.md
planning/archive/2026-12-issue-267-geoglows-crosswalk/review-round15.md
planning/backlog.md
scripts/runoff_products_rule.R
scripts/runoff_products_compare.R
scripts/geoglows_crosswalk.R
scripts/wb_fit_lib.R
scripts/wb_cv_lib.R
scripts/wb_score_md5.R
scripts/pcic_coverage.R
inst/vignette-data/monthly_values.rds
data/checks/geoglows_crosswalk_20260717.txt
data/checks/runoff_products_compare_20260717.txt
data/checks/pcic_coverage_20260717.txt
tests/testthat/test-runoff_products_rule.R
research/runoff_products.md
research/runoff_prior_art.md
research/README.md
research/pcic_scenarios.md
research/water_balance_method.md
CLAUDE.md
