# Plan review for #269 (backlog move 31), 2026-12-04

A read-only review of `task_plan.md`'s first draft against #251, #253, #269, #276 and the code the plan names, run before the baseline. Each finding was probed before it was folded or declined; "not run" marks a claim that rests on reading.

Blockers raised: 3
Owner forks: 4

## Findings

1. **Blocker: the frames need upstream means the build's checkout does not hold.** The cut holds October's 237 watersheds; the pinned read adds a station, and no logger watershed is in it. Probed: the list of needed watersheds has 237 lines. **Folded:** decision 7, and a step in Phase 4 that lists the union and cuts it.
2. **Blocker: "own fit, screen on" would make the three baseline scripts disagree.** `wet_fill_screen()` is callable, but a screened fit depends on the stations prepared with it, and the frame prepares the whole archive while the scores and the recovery prepare the kept stations; the scoring run's `all.equal()` on the fits would stop. It would also change the gauge rule's registered text (its A1) after scores exist. Probed: the three `wet_fill_prepare()` calls and the header. **Folded by dropping the change:** decision 4, the own fit stays as registered, at gauges and loggers.
3. **Blocker: the fetch script could not work or be tested as drafted.** The resume contradicted the one-date rule across UTC midnight; a `file://` test download reports status 0 (measured), so the 200 rule would fire on every test; the catalogue's API path may itself be disallowed for every agent (not run, and not to be checked from an agent session). Also: the session sets `AI_AGENT` as well as `CLAUDECODE` (measured); clashes should stop before the first download; redirects, `Crawl-delay`, no `load_all()`, and no channel named for the command. **Folded:** Phase 1 rewritten (version from the unfinished directory, a completion marker, an injected downloader, a page fallback, the refusal inside the request function, the command in the issue body).
4. **Ordering: under "the Nechako alone" the draft skipped the logger scores, and named no restart after the fetch.** **Folded:** the "Build order" section.
5. **Ordering: the logger phases needed code the draft put nowhere, and its natural home staled the recovery.** **Folded:** decisions 5 and 6 (a logger lib outside `tb_code_files`; shared pieces as top-level functions of the frame script; the `sys.nframe()` guard, which `data-raw/life_history_data.R` already uses); the `tb_code_files` test derives from the two scoring scripts only; the stale comment in `scripts/temp_fill_validate.R` is fixed in Phase 4.
6. **Gap: the worktree holds none of the inputs.** The scripts read `data/` by name; `fill_inputs()` recomputes air silently on another cd version. Probed: the validation report's line 3 holds both md5s. **Folded:** Phase 0.
7. **Ordering: `ubr` in `wet_logger_versions` before its files breaks every `wet_temp_daily()` call.** Probed: the registry is read for every id. **Folded:** one commit, in Phase 2.
8. **Gap: more of the logger code is series-specific than the draft listed.** The registry's id equality check, the repeated-timestamp stop and one clock offset per site, the report's "(UTC)" and earlier-record manifest; the 0.5 km list already exists; nobody was named for the backup. Probed: each line. **Folded:** Phase 2; the stripped site code is Open decision 4.
9. **Acceptance: "exactly" for the new-site prediction.** The training sets are equal; a one-row and a many-row matrix product can differ in the last bit (not run). **Folded:** a tolerance of `1e-10`, in the test and the real check.
10. **Gap: the alignment check breaks in ways the draft did not cover.** Moved anchors, `choices` entries for new constants, a constant assigned twice in the scope, the script's literal figures, the second research file. **Folded:** Phase 7 and the logger lib's rule on constants.
11. **Assumption: keeping four names is not all move 32's branch needs.** Also the free variables `conn` and `out_dir`, `q_lake`'s exact text, `tb_frame_read(dir = )`, the frame's provenance. Probed against that branch. **Folded:** Phase 4.
12. **Assumption: a logger's inputs are derivable, with weak points.** The fold comes from the nearest station in a straight line (probed: two Nechako River sites carry 08K); there is no area check on a placement; a segment may have no watershed. **Folded:** Phase 5's rule (the report counts such sites; the placing leg is reported; a drop reason); whether nearest-stream sites enter is in Open decision 2.
13. **Gap: the open decisions.** No rule for an unanswered one; the cut is needed earlier than drafted and lacked a third option; "within 50" did not say absolute; "loggers also train" contradicts #253. **Folded:** the section's opening rule, decision 1's three options, decision 2's wording; that option removed.
14. **Acceptance: three lines with no test or no branch.** The recovery's PASS is an outcome; "recomputed from the fill" would give zero as written. **Folded:** Phase 4's stop on a FAIL and Phase 6's third checkbox.
15. **Scope: this is three pull requests' work.** **Owner fork:** Open decision 1, three pull requests recommended.

Declined: the review's proposal of a dated amendment to the gauge rule (finding 2's alternative), since the plan no longer changes that rule.

Confirmed as drafted: the scripts read the October caches by name; `fill_inputs` and `fill_read_date` can be taken together; the validation's scores still hold the columns read; `tb_code_files` and the alignment scope as listed; the Nechako figures and the pinned read's counts; no batch 35 file is in `tb_code_files`; #276 open and unclaimed.

## Files the plan names

```
data-raw/temp_loggers_ubr.R
data-raw/temp_loggers_nhg.R
data-raw/life_history_data.R
R/wet_logger_daily.R
R/wet_temp_daily.R
R/wet_temp_fill.R
R/wet_cv_folds.R
inst/extdata/temp_loggers/
scripts/temp_loggers.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_recover.R
scripts/temp_baseline.R
scripts/temp_baseline_rule.R
scripts/temp_baseline_loggers.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_fill_validate.R
scripts/temperature_bayesian_alignment_check.R
tests/testthat/test-temp_loggers_ubr.R
tests/testthat/test-wet_logger_daily.R
tests/testthat/helper-temp-loggers.R
tests/testthat/test-temp_baseline_lib.R
tests/testthat/test-temp_baseline_loggers_rule.R
tests/testthat/test-temp_baseline_loggers_lib.R
data/checks/temp_loggers_nhg_15053907.txt
data/checks/temp_fill_validate.txt
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
data/checks/temp_baseline.txt
data/checks/temp_baseline_loggers.txt
research/station_water_temperature.md
research/station_temperature_fill.md
research/temperature_bayesian_alignment.md
research/temperature_network_model.md
research/README.md
planning/backlog.md
CLAUDE.md
NEWS.md
```
