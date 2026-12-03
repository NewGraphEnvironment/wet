# Task: Backlog move 20: The temperature reader and the fill (#236)

**If we do it:** two reads of the temperature archive give identical numbers, and a fill no longer starts from a reading that is not water. **If we never do:** every file built on the daily means is compared with a tolerance, and a gap that begins with a sensor leaving the stream carries that reading into the fill and the year's degree days.

One batch (Batch 22), one PR: #224 (`wet_temp_daily()`: two reads differ in the last bits of the daily mean), #222 (`wet_temp_fill()`: a reading that is not water, on the day before a gap, is carried into the fill), #247 (correct the stale edge of cd's daily cube in the gap-fill notes). #224 goes first, so the fill's validation rerun compares exactly; one rerun of the validation and one rebuild of the article's bundle serve both #224 and #222.

## Decided at the gate

No plan gate in this pane: this park was dispatched by a running coordinator, so its gate is the coordinator's plan gate (`GATE=coordinator`, 2026-12-03). A Plan review ran before the baseline (`review-plan.md`) and its corrections are folded in below. What follows was decided while planning, as mechanism, one line of why each; the owner's forks are under `## Open decisions`.

**Read the owner's answers first.** Before Phase 1, read the issue body's last `### Answered at the plan gate` subsection (the coordinator writes it), record each answer under this heading, and move it out of `## Open decisions` (the last one out takes the heading with it). Ask only what that heading still lists, before the phase that needs it.

**If decisions 1 or 2 are still unanswered when Phase 3 is reached:** build Phases 1 and 2 and the exact-bundle part of Phase 6 with the fill unchanged, open the PR closing #224 and #247 only, and leave #222 open with a comment naming move 20 and what is left. The issue body allows that split.

### #224, the reader

- **The fix is chosen by measurement among three candidates:** (1) ordered aggregates, `avg(v ORDER BY sec, v)` for the hour and `avg(v_mean ORDER BY hh)` for the day (`sec, v` is a total order even where the archive repeats a timestamp); (2) a single-threaded connection (`SET threads = 1`) for this query; (3) duckdb returning per-hour rows (station, day, hour, mean, min, max, count, final) and the daily mean taken in R over sorted keys, as `wet_logger_daily()` does. The criterion: identical over three reads of the whole archive, then the fastest by interleaved timings (S3 is noisy); a tie goes to the smallest change. Exact `DECIMAL` sums were dropped at review: they weight a day by readings, not hours (`R/wet_temp_daily.R:24-26`, test "the daily mean weights hours, not readings"), and the day's mean of doubles would still be order-dependent.
- **Candidate 1 is plausible:** a probe (duckdb 1.5.6, 4,000,000 rows) showed plain `avg()` differing across reads, `avg(v ORDER BY k)` identical in five, and `EXPLAIN` keeping the order key (`findings.md`). The build still checks `EXPLAIN` on the archive query.
- **The test's fixture is generated at test time and reaches the parallel path:** several parquet files written with a small `ROW_GROUP_SIZE`, extending `local_temp_archive()` (`tests/testthat/test-wet_temp_daily.R:4-17`); `skip_on_cran()`, since power depends on cores. The mutation run (old query restored, the test failing within its repeats) records the machine's cores and duckdb threads.
- **`wet_station_daily()`'s provisional path is checked, not fixed:** it selects ECCC's published daily means with no aggregate. A defect found there is filed as its own issue naming move 20.
- **The logger path needs nothing:** `wet_logger_daily()` takes its means in R over sorted hours.

### #222, the screen

- **The screen is its own step, `wet_fill_screen()`, in `R/wet_temp_fill.R`,** run after `wet_fill_prepare()` on a pool's preparation; `wet_temp_fill()` runs prepare, then screen (when `screen = TRUE`), then fits. `wet_fill_prepare()` is unchanged, so `scripts/temp_baseline.R`, `temp_baseline_traits.R` and `temp_baseline_recover.R`, which call it, change nothing. It lives in that file because `tests/testthat/test-temp_baseline_lib.R:435-479` requires every object reachable from the scoring path to sit in a file `tb_code_files` names.
- **A gap is a run of at least 3 missing days inside the station's observed record,** never on the fill calendar, so `from` and `to` still limit the fill and not the fit (`tests/testthat/test-wet_temp_fill.R:225-236`), and a seasonal logger's season ends are not screened.
- **The before-gap side is the change from day t−1 to t; the after-gap side the change from t to t+1** (the day before is in the gap), with peers read on the same two days. Written this way in the rule the owner approves.
- **One pass:** flags come from the first-pass values of every station at once (open-loop fit and the b = 0 departure fit), the flagged stations' days are dropped, those stations are fitted again and their peer errors recomputed, and nothing iterates.
- **The station's own statistic is unclipped:** its spread is the scaled MAD of one-day departure changes over days not beside a gap, computed from the departures, not from `prep$err`, which is clipped at 4σ (`R/wet_temp_fill.R:284-285`).
- **`min_days` is counted after the drop;** the `fit` attribute's `n_obs` and `rmse_open` are over the kept days.
- **A dropped day is filled like its gap** (`filled = TRUE`) and listed in a new attribute `screened` (`station_number`, `date`, `t_mean_c` as read, the test's statistics), attached only when `screen = TRUE`, so `screen = FALSE` returns today's fill exactly.
- **Filling a result again is not promised to be idempotent once something was screened:** `wet_fill_clean()` drops filled rows, so a screened day's neighbour becomes an edge and is tested again. The documentation says so; the existing re-fill test (no screened day) still holds.
- **The rule file is `scripts/temp_edge_rule.R`** (constants, the ship verdict `te_verdict()`, and a reference flagger the package's screen is tested against on constructed data). It is registered in a commit of its own whose header says only that; the sha goes in `scripts/temp_fill_validate.R` (`rule_commit`, holding the file to `git show <sha>:file` by md5, as `scripts/wb_zone_candidates.R:43-61` does), in the research file and in the report, never in the rule file. It stays out of the Bayesian check's `scope`, so its constants and the package's do not clash. The package's constants are top-level assignments in `R/wet_temp_fill.R`, held by a test to the rule file.

### The validation and the bundle

- **The validation rerun's inputs are pinned and do not collide with #213's:** `data/temp_fill/water_2002_2025_<yyyymmdd>.rds`, the read date fixed as a constant in the script (refused when absent rather than read again on a later day), `air_2002_2025_cd<version>.rds`, and the scores in `validate_scores_<yyyymmdd>.rds`. `scripts/temp_baseline.R:191` reads `validate_scores.rds` and the other #213 scripts read `water_2002_2025.rds` and `air_2002_2025.rds` by name; none of those files is overwritten. The worktree's `data/temp_fill` is a symlink to the main checkout's, so the caches land where a follow-up finds them; run logs go under `data/logs/236/` and move to the main checkout before the worktree is removed.
- **How the screened arm is scored:** the held-out station is swapped in (`wet_fill_swap()`, which copies the screen's entries too), then screened against its peers; the peers in its pool whose flags change with its swapped errors are flagged and fitted again. Days the screen drops at the holdout's own edges (real, clean readings) take the fill's value in the GSDD, and their error against the read value is reported as the false-positive cost. The comments saying peers' errors depend only on their own data (`scripts/temp_fill_validate.R:108-110`, `R/wet_temp_fill.R:41-43`, `:329-330`) say that this now holds up to the screen.
- **The report's method names:** `full` is the shipped arm, so `data-raw/temperature_vignette_data.R:360-365`'s match stays single; the other arm is `screened` or `noscreen`. The report prints the rule's commit, the rule file's md5, `te_verdict()`'s verdict per shape, and the screened days per station on real gaps.
- **`data/checks/temp_fill_validate.txt` is overwritten** (it is in the move's Touches), and every figure taken from it is updated in the PR: `R/wet_temp_fill.R`'s Skill section, `research/station_temperature_fill.md`'s table, `research/temperature_bayesian_alignment.md`'s figures and the sentence that reads them (:81), `scripts/temperature_bayesian_alignment_check.R`'s `figures` (:149-152), and the article bundle's `validation` with the article's guards on it (Rmd :111, :484). `NEWS.md:232` stays as the record of that release.
- **The article shows the year as the shipped fill makes it.** With the screen shipped, `t_mean_c` is the screened fill and the comparison column the unscreened one, and `edge` allows more than one dropped day. Without it shipped, the article keeps its comparison and only the exact comparison changes. The pick rule in `data-raw/temperature_vignette_data.R`'s header is not edited.
- **The bundle is re-read, not reused:** its caches removed and read again by the fixed reader on the machine with the validation's caches (fwapg with the main-flow tree, from the `WET_PG*` variables; HYDAT 20260717; cd's cube); a second read from scratch must leave the bundle `identical()`, #224's proof on the article.
- **What this PR leaves stale, named rather than rerun:** the Skeena parity report (`scripts/temp_fill_parity.R:56` calls `wet_temp_fill()` with the default), the research file's whole-station section that names "999 station-years of the fill's validation" (:91), and #213's tracked reports. The research file says so, and they go to decision 3's follow-up.
- **Fallback split, if review finds the PR too large:** #224 and #247 with the exact bundle are one piece; #222 stays open naming move 20. If the screen ships, the article cannot be split from it: the article's recipe calls `wet_temp_fill()` with the default and must equal the bundle.

## Open decisions

1. **The screening rule for days beside a gap (#222): its form and constants**, registered in `scripts/temp_edge_rule.R` before any screened fill is scored. Thresholds are the owner's, as in this repo's other registered rules.
   - (a, recommended) A day beside a gap (the last observed day before, or the first after, a run of at least 3 missing days in the record) is dropped when its one-day change in departure from open-loop air2stream (t−1 to t before a gap, t to t+1 after) exceeds `k` times the station's own robust spread of one-day departure changes (scaled MAD over its days not beside a gap), and the pool's peers observed on those two days moved by less than `j` of their own spread (median absolute standardised change). Proposed `k = 4` (the fill's peer-error clip is already 4σ) and `j = 1`. With no peer observed on those days: (a1) not dropped, recommended, or (a2) dropped on the station's own test.
   - (b) The issue's example: the one-day change in the daily minimum beyond `k` times the station's day-to-day spread of `t_min_c`, peers steady. It needs `t_min_c`, which a fill input need not carry.
   - Reach: (i, recommended) one day each side; or (ii) inward while the test keeps failing, up to 3 days.
   - Timing of the numbers: (x, recommended) set `k` and `j` now, at this gate; or (y) set them after Phase 3's descriptive report, which #222 asks for first ("whether this is one logger or a pattern"): the build stops after that report until the owner answers.
2. **The ship margin for the screen (#222)**, on the fill validation's holdouts with and without it, paired by station-year, so it "cannot make a clean gap worse". Recommended: ship (default `screen = TRUE`) if, for each of the four shapes, mean daily RMSE with the screen is no worse than without by more than 0.01 °C and GSDD mean absolute error by no more than 1 °C-day; otherwise the screen ships off by default and the research file says why.
3. **The whole-station baseline (#213) on the new fits: here or in its own issue.** Editing `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R` stales `data/checks/temp_baseline_recover.txt` (both are in `tb_code_files`), so `scripts/temp_baseline.R` refuses (:75, :98) until the recovery reruns. Anything scored through that path, #223's kriging included, is blocked until it does, whichever option is taken.
   - (a, recommended) Its own issue, naming move 20 and left out of `planning/backlog.md` for the next sweep to place, carrying the recovery rerun, the frame and the scores, the Skeena parity report and the research file's whole-station figures. This PR stays one reviewable piece.
   - (b) Here, as a Phase 8, on #213's cut bundle of upstream means.

## Batch 22, Phase 1: #224, a read that repeats exactly

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 236 236-backlog-move-20-the-temperature-reader-a --batch 22` (`T` from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Link the worktree's `data/temp_fill` to the main checkout's `data/temp_fill/`.
- [ ] Measure the read as it is, logged under `data/logs/236/`: two reads of the whole archive (every station `scripts/temp_fill_validate.R` reads, 2002-01-01 to 2025-12-31), timed, the station-days whose `t_mean_c` differs and the largest difference (the issue reports 22,201 of 47,430 and 7.1e-15 at 08E).
- [ ] Measure the three candidates, interleaved: three reads of the whole archive each, `identical()` across them, the time; `EXPLAIN` for candidate 1. Pick by the rule under "Decided at the gate"; every number in `findings.md`.
- [ ] Apply the pick in `wet_temp_eccc()` (`R/wet_temp_daily.R`), with a comment saying why the order is fixed; the roxygen's step 3 unchanged in meaning (hours still weighted equally).
- [ ] Test in `tests/testthat/test-wet_temp_daily.R` with the generated multi-file fixture: repeated reads `identical()`; `skip_on_cran()`. Mutation run with the old query restored: the test fails within its repeats (cores and threads recorded in `findings.md`).
- [ ] Two reads of the whole archive with the fix: `identical()`, timed, beside the before figures.
- [ ] `wet_station_daily()`'s provisional path: two reads of a few stations `identical()`; a defect found is filed as its own issue naming move 20.
- [ ] `research/station_water_temperature.md`, "duckdb note": the two-reads paragraph says what fixed it and its measured cost.

## Batch 22, Phase 2: #247, the cube's edge

- [ ] Read the cube's extent from its 2025 `tmean` file and `cd_extract_daily()`'s behaviour for a point outside it under cd 0.6.13, recorded in `findings.md` with the read date.
- [ ] Before editing, against the October caches in the main checkout's `data/temp_fill/`: which validation stations lie between 59.95° and 60.05° N (10DA001, Petitot River, 59.989° N, was dropped as outside) and whether any holds a truth station-year.
- [ ] `scripts/temp_fill_validate.R`: raise the cd floor to 0.6.13; replace `wet_air_inside()`'s abort-and-retry loop with dropping the stations whose air comes back all `NA`, each named in a message; the comment states the extent read and the cd version.
- [ ] `research/station_temperature_fill.md`, "Guards found on real data": the cube bullet gives the extent read and the current behaviour, naming the cd version. A grep of both files finds neither 59.95 nor the abort.

## Batch 22, Phase 3: #222, describe the edges, then register the rule

- [ ] `scripts/temp_edge_screen.R`, rule-free and descriptive: on the archive as read by Phase 1's reader (the pinned cache of Phase 5), every run of 3 or more missing days inside each fitted station's record; for the last observed day before and the first after, the one-day change in departure from open-loop air2stream (t−1 to t, and t to t+1) in the station's own spread, against the same for days not beside a gap; the peers' change on those days; the distribution by station and pool; 08EE012's 24 August 2020 listed with its values. Report `data/checks/temp_edge_screen.txt`, byte-identical on a rerun from its cache. Under decision 1(y), stop here until the owner sets the constants.
- [ ] Write `scripts/temp_edge_rule.R` from the owner's answers to decisions 1 and 2: the form and constants, the reference flagger, and `te_verdict()`; `tests/testthat/test-temp_edge_rule.R` tests the verdicts on constructed scores and the flagger on constructed series. Commit it alone, its header saying only that it is registered in a commit of its own; that sha goes in `scripts/temp_fill_validate.R` as `rule_commit`.

## Batch 22, Phase 4: #222, the screen in `wet_temp_fill()`

- [ ] `wet_fill_screen()` in `R/wet_temp_fill.R`, by the decisions above; `wet_temp_fill(screen = TRUE)` (default set in Phase 5) runs it; `wet_fill_swap()` copies its entries; the constants as top-level assignments held to the rule file.
- [ ] Tests in `tests/testthat/test-wet_temp_fill.R`: a planted jump on the day before a gap is screened and filled; one on the day after a gap likewise; a clean edge is not; a jump the peers share is not; the no-peer arm as the rule says; the package's flags equal the rule file's reference flagger on constructed series; `screen = FALSE` never calls `wet_fill_screen()` (mocked to stop) and carries no `screened` attribute; `screened` lists what was dropped, zero rows with its columns when nothing is; `from`/`to` still change no fit.
- [ ] `screen = FALSE` against `origin/main`: `R/wet_temp_fill.R` from `origin/main` sourced into an environment, both fills on the test helper's stations and on the 08E pool, `identical()`; recorded in `findings.md`.
- [ ] The package's screen on the 08E pool flags 08EE012 on 2020-08-24; if it does not, or flags 23 August or 23 September too, write it under `## Open decisions` and stop before Phase 6 (the article's premise rests on that day).
- [ ] Roxygen: "How a gap is filled" says what the screen does, `screen` is documented, `@return` names `screened`, the re-fill caveat; `devtools::document()`. NEWS: a bullet as recent merged PRs added theirs (`NEWS.md:1` is the released `# wet 0.7.2`; read `git log -p -3 -- NEWS.md` for the practice).
- [ ] `scripts/temperature_bayesian_alignment_check.R`: a `choices` row for the screen at the line that makes it, `screen` and each new constant in `registry` and `registry_values`; `research/temperature_bayesian_alignment.md`: the row and its verdict.

## Batch 22, Phase 5: the fill's validation, with and without the screen

- [ ] `scripts/temp_fill_validate.R`: the pinned caches and `validate_scores_<yyyymmdd>.rds`; both arms on the same inputs, paired by station-year, scored as "How the screened arm is scored" says; `rule_commit` and the md5 hold; the report's sections (what moved since October: the archive read, the cube's edge, the reader; with and without; `te_verdict()` per shape; screened days per station on real gaps; the rule's commit and md5). Commit, then run, log under `data/logs/236/`.
- [ ] Write `data/checks/temp_fill_validate.txt`; set `screen`'s default from the verdict; `devtools::document()`.
- [ ] `R/wet_temp_fill.R`'s Skill section, `research/station_temperature_fill.md`'s table and prose, `research/temperature_bayesian_alignment.md`'s figures and :81's reading of them, `scripts/temperature_bayesian_alignment_check.R`'s `figures` and the registry value of `screen`; then the check with quotes (the books' PDFs and `pdftotext` are needed), and its report `data/checks/temperature_bayesian_alignment_<yyyymmdd>.txt` committed as the final one.

## Batch 22, Phase 6: the article's bundle, exactly

- [ ] `data-raw/temperature_vignette_data.R`: `same()` compares exactly (`identical()` once the provenance fields are dropped) and its #224 comment goes; with the screen shipped, the comparison flips and its guards follow: `rmse_open` recomputed over the kept days (:283), `identical(year$filled[in_win], ...)`, the edge block (:327-339: `edge_day`, `fill_edge`, the observed-days comparison, `t_mean_c`, `t_before_c`, `gap_*`), `edge` allowing several days.
- [ ] `tests/testthat/test-vignette_data.R`: filled days against `observed` (:418), the edge tests (:438-451, `edge$gsdd` against `gsdd$filled` flips direction).
- [ ] Commit, then with the `WET_PG*` variables set for fwapg and HYDAT 20260717: remove `data/temperature_vignette/`'s caches, run the script, commit the bundle. If the pick is no longer 08EE012 2020, stop: write the new pick under `## Open decisions` (the article is written around Simpson Creek) and build nothing more of this phase.
- [ ] Remove the water cache again and rerun: "no value changed, left as it is", by `identical()`. Both runs logged under `data/logs/236/`.
- [ ] `vignettes/articles/segment-temperature.Rmd`: :76 (`filled` against `in_gap`), :97 (the order of `gap_open`, `gap_edge`, `gap_filled`), :135 `dd_fill`, the caption :136-142 ("the fill starts from it"), the edge prose :203-205 and its guards (`jump`, `edge_cost`), :546 ("Nothing screens yet"), and the validation guards :111 and :484 against the new report; within the 1,200-word cap. Render the article and read the figure.
- [ ] If any station's `fitted` changed, rerun `data-raw/temperature_vignette_map.R` (it reads `values$stations$fitted`, held by `tests/testthat/test-vignette_data.R:468`).

## Batch 22, Phase 7: notes, and what is left

- [ ] `research/station_temperature_fill.md`: what the screen does and costs (the "Not done" bullet on screening goes), what this leaves stale (the parity section, the whole-station figures); **Verified** and **Produced by** carry the new reports and the rule's commit. `research/temperature_network_model.md`'s row on the filled series. `research/README.md` if a row changes.
- [ ] `CLAUDE.md`: the "Gap-filled water temperature and GSDD (#40)" paragraph names the screen, `scripts/temp_edge_rule.R` and `scripts/temp_edge_screen.R`; the segment-temperature paragraph's sentences on the 67 °C-day reading and on `all.equal()`'s tolerance say what the bundle does now; the validation's new cache names.
- [ ] Per decision 3: file the follow-up issue naming move 20 (left out of `planning/backlog.md`), or build it here.
- [ ] `NOT_CRAN=true` `devtools::test()`, `lintr` per file against `origin/main`, `pkgdown::check_pkgdown()`.
- [ ] Move `data/logs/236/` and any cache written in the worktree into the main checkout's `data/`.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion; the archive README carries Measurement (read times and differing days before and after, the screen's counts, the paired scores) and Evidence (`data/logs/236/` prefix)
- [ ] `/gh-pr-push`; the PR body closes #224, #222, #247 and #236 (one PR for the move), or #224 and #247 only under the split above

How each change is proved:
- #224: three reads of the whole archive `identical()`, timed, beside the before figures (differing station-days, largest difference); `EXPLAIN` for an ordered aggregate; the fixture test, shown to fail with the old query; the article bundle unchanged by `identical()` on a second read from scratch.
- #247: a grep of both files finds neither 59.95 nor the abort; the extent quoted equals the one read from the cube.
- #222: the rule registered at a commit before any screened score, held by md5; the screen's tests, the reference flagger's agreement and `screen = FALSE` identical to `origin/main`'s fill on real data; the package's screen flags 08EE012 on 2020-08-24; the validation's paired scores, `te_verdict()` per shape, the rule's commit and md5 in the tracked report.
- The Bayesian alignment check passes with quotes checked, and its final report is committed.
