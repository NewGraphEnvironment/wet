# Code-check round 5 (#276, #312): findings

## Checklist read

- code-check-python.md: read in full. The diff has no Python.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. None of the 25 "Rules that stand alone" headings was read in full.
- code-check-r.md, by heading. Read 6:
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"
  - "`identical()` on two reader results tests the reader, not the file"
  - "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"
  - "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"
  - "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"
  - 130 not read.
- code-check-shell.md: none read (the diff has no shell); 77 not read.
- code-check-spatial.md: none read (no spatial code changed); 101 not read.

## The token against what the guarded code reads (at HEAD 0f7567c4, in the copy)

- `tb_code_md5()` on the tree: `a67cac2568a0f63d91abde5ea38ae929`. This equals the `code:` line of `data/checks/temp_baseline_recover.txt` and of `data/checks/temp_baseline.txt`.
- The `frame:` line reads `df0de9be8a` in all three baseline reports. `data/temp_baseline/frame_df0de9be8a.rds` and `scores_df0de9be8a.rds` are present.
- Both PASS lines are in the recovery report. HEAD's last commit touches only `research/README.md` and `planning/`, so no file in `tb_code_files` moved after the reruns (`git diff --stat bb1fa642 HEAD`).
- What the scoring and recovery path reads:
  - `scripts/temp_baseline_lib.R`, `_rule.R`, `_recover.R` and `temp_baseline.R` are in the token.
  - `gsdd_year`, `fill_read_date`, `fill_files` and `fill_load` are taken by `parse()` from `scripts/temp_fill_validate.R`, which is in the token. The walk test pins `taken_names` to the loader's own `tb_take()` call.
  - Package objects are covered by the four `R/` files plus the walk test (`wet_md5_text` is exempt by design).
  - R/ holds only two top-level names without the `wet_` prefix, `%||%` and `cols_load`. Neither is named in the four scoring scripts, so the walk's `wet_` regex misses no entry point.
- Outside the token, accepted by earlier rounds:
  - the caches, named by md5 on each `inputs` line;
  - the installed cd version (it names the air file, and an absent file stops `fill_load()`);
  - `validate_scores_20261203.rds`, which feeds the context line only;
  - installed package versions.
- Nothing else the guarded code reads lies outside the token.

## The last commit's fix

`research/README.md:14` now reads "…, the pinned series, the Nechako loggers, and the Upper Bulkley loggers (#251, #269)". The parenthesis attaches only to the last item. #251 is "Upper Bulkley River logger temperatures in wet …" and #269 is "Backlog move 31: The Upper Bulkley logger series …". This matches the findings file's header ("#251 and #269 for the Upper Bulkley series") and its headings `### The Nechako loggers` and `### The Upper Bulkley loggers`. The fix holds.

## Every added or changed sentence and citation

Sources: `pr` = `data/checks/temp_fill_skeena_parity.txt`, `tb` = `temp_baseline.txt`, `fr` = `temp_baseline_frame.txt`, `rc` = `temp_baseline_recover.txt`, `fv` = `temp_fill_validate.txt`, `cov` = `temp_coverage_report.txt`.

### NEWS.md

| # | sentence or citation | source | verdict |
|---|---|---|---|
| N1 | "No function changed." | The diff touches no `R/` file. | holds |
| N2 | The baseline and recovery rerun on the archive read 2026-12-03, and the Skeena comparison on the fill as it ships, which screens (#276) | `rc` and `tb` `inputs` lines (`_20261203`); `pr` inputs; `temp_fill_parity.R` calls `wet_temp_fill()` at its default; #276 is "Rerun the whole-station temperature baseline and the Skeena comparison on the screened fill" | holds |
| N3 | "Their scripts read that read's two caches and its validation scores, never the archive itself, and the reports name both caches." | `fill_load(fill_files())` in traits, recover, baseline and parity; `temp_baseline.R:182` reads `validate_scores_<date>`; the four reports' `inputs` lines | holds (a collective claim: only `temp_baseline.R` reads the scores) |
| N4 | CLAUDE.md gives the 2026-12-14 count, and the index names the logger sections (#312) | #312 is "CLAUDE.md's station count and the research index row lag the findings file", and its Outcome section; the CLAUDE.md and README lines | holds |

### CLAUDE.md

| # | sentence or citation | source | verdict |
|---|---|---|---|
| C1 | `fill_files()` names the two caches; `fill_read()` writes an absent one on the read date only; `fill_load()` reads them; `fill_inputs()` is the three in turn | `scripts/temp_fill_validate.R:96-146` | holds |
| C2 | "the whole-station baseline's scripts and `scripts/temp_fill_parity.R` take `fill_files()` and `fill_load()` alone, each report naming the two files and their md5s (#276)" | traits:53, recover:157 and baseline:109 (through `tb_code_loader`), parity:35; four `inputs` lines. `scripts/temp_baseline_frame_compare.R`, which this branch adds, takes neither function and writes no report. | **wider** by one script. See finding 1. "alone" is read against `fill_read()` and `fill_inputs()`: the scripts also take `fill_read_date`, and `gsdd_year` or `truth_years`. |
| C3 | "The October caches without a date are read by nothing since #276" | A grep of `scripts/`, `R/`, `data-raw/` and `tests/` for `water_2002_2025`, `air_2002_2025` and `validate_scores` finds only the dated names | holds |
| C4 | The frame, recovery and scores read the caches as read on `fill_read_date`, through `fill_files()` and `fill_load()` taken by `parse()`, never the archive or the cube | `tb_take()` (`parse()`); no `wet_temp_daily()` or `cd::` call in those scripts or in the taken definitions | holds |
| C5 | In the two scoring scripts the functions are taken inside `tb_code_load()`, so `temp_fill_validate.R` is in `tb_code_files` | `tb_code_loader()`; `tb_code_files` | holds |
| C6 | "whose scripts a test derives from what the scoring scripts source and take" | the test block at `tests/testthat/test-temp_baseline_lib.R:488` | holds |
| C7 | "whose `R/` files another holds to every wet object they reach" | the test block at `:435`, with the `wet_md5_text` exemption, which is by design (accepted in round 4) | holds |
| C8 | `temp_baseline_frame_compare.R <old key>`: at the shared stations every `stations` column except `nesting`, `leak_up`, `leak_down` and `n_years` must be identical, and so must the related pairs; the own fits' movement is reported (#276) | `moved_ok`, `bad`, `rel_same` and the `mv` table in the script | holds |
| C9 | The scores are refused unless … "checked by `tb_recovery_first()`" | `scripts/temp_baseline.R:102`; lib `:372-389` | holds |
| C10 | `canonical/Parameter=5/` "holds hourly readings at 344 stations, 2002-04-30 to 2026-12-02 (read 2026-12-14, #313)" | `cov`:1,5; #313 is "Backlog move 43: The station water temperature file re-read" | holds |
| C11 | Unchanged citations on the changed lines: #40, #222, #213, #223 | issue titles | hold |

### research/README.md

| # | sentence or citation | source | verdict |
|---|---|---|---|
| R1 | "`Parameter=5` archive (re-read 2026-12-14, #313)" | the findings file's header; #313 | holds |
| R2 | "logger records (#235, #215)" | the "Logger records" header ("#235 (move 19), #215"); issue titles | holds |
| R3 | "the three rules logger days add (stuck runs, deployment ends, air days) and how their thresholds were measured, the pinned series" | `station_water_temperature.md:46-56` (three logger-only rules plus the hour rule); "How the thresholds were measured"; `### The series` | holds |
| R4 | "the Nechako loggers, and the Upper Bulkley loggers (#251, #269)" | the headings; #251 and #269 are both Upper Bulkley | holds (the round-4 fix) |
| R5 | "why two reads are identical (#224)" (unchanged, outside the re-read's parenthesis) | #224's title | holds |
| R6 | "GSDD parity with the Skeena network model (16 of 17 sites in its intervals; the one outside is a refit that carries a departure before the record, #336)" | `pr` "16 of 17"; #336's body | holds |
| R7 | "209 held-out stations miss GSDD by about 295 °C-days against 97" | `tb`: 293.9 and 298.0 (regression), 97.5 (benchmark) | holds |

### research/station_temperature_fill.md

| # | sentence or citation | source | verdict |
|---|---|---|---|
| F1 | Verified "2026-12-15 (the Skeena parity), 2026-12-15 (stations with no record)" | `pr` is dated 2026-12-15; scores_4 is the final run | holds |
| F2 | "its baseline rerun is #276, which found #336" | #336's body: "Rerunning the Skeena comparison … (`scripts/temp_fill_parity.R`, #276)" | holds |
| F3 | #40, #213, #222, #247, #236 and cd#116 on the changed header line | titles (cd#116: "Daily air temperature at points from ERA5-Land hourly") | hold |
| F4 | "the Skeena parity and the whole-station holdout read the same archive and cube (`fill_files()`, `fill_load()`)" | `pr`, `fr`, `rc` and `tb` `inputs` lines equal `fv`'s read | holds |
| F5 | "The station was refitted without the hidden days; 3,787 holdouts were scored." | `fv`:5 "scored 3787" | holds |
| F6 | The removed "Code-check round 5 found both" and the "Left stale" paragraph | a deletion; the rerun retires it | holds |
| F7 | "Of the days in the Mar–Nov windows, 36 % are filled, by the fill as it ships." | `pr`:4 "36.0 %" | holds |
| F8 | "16 of our 17 site means (C) lie in their 95 % intervals. The correlation is 0.996 and the mean \|C − D\| is 28" | `pr` last two lines | holds |
| F9 | "+11.5 (A → B) and the weekly step −0.6 (B → C)" | `pr` mean step | holds |
| F10 | 08EE012 "is 108 above, 3 unscreened: its record begins in May 2016, and the screened refit carries its first departure back across all of 2015 (#336)" | `pr` 108.008; #336: 1,368 against 1,365 unscreened, first day 2016-05-13, `rho` 0.999 | holds |
| F11 | "Neither window nor time step explains a difference; what is left is the models." | `pr` A→B and B→C steps against C→D | holds |
| F12 | "within ±40 °C-days in 2015–2018 and 2020–2022. Larger in three years" | `pr` by year: 2015 −19.1, 2016 17.8, 2017 −11.8, 2018 −26.7, 2020 22.4, 2021 17.6, 2022 −39.5; larger: 2019, 2023, 2024 | holds |
| F13 | "2024: +191, above their interval. 95 % … observed" | `pr` 190.79; C 2197 > upper 2093; filled 0.054 | holds |
| F14 | "2023: −92, below … 79 % observed" | `pr` −92.49; 2141 < 2157; filled 0.212 | holds |
| F15 | "2019: +80, inside their interval" | `pr` 80.21; 2122 ≤ 2137 | holds |
| F16 | "2015 (−19; −77 unscreened, through 08EE012) is 86 % filled" | `pr` −19.14 and 0.860. The −77 is the October run (−76.6, findings.md). The screen moves no other 2015 site-year by more than 5 (findings). #336's C shift at 08EE012 (+105 a year over ten years, less 2016's and 2020's moves) gives about 57.5/17 sites, which reproduces −76.6. | holds to the printed precision, as a derivation; no report prints the pinned-read unscreened 2015 value |
| F17 | Section "Issues: #213, #276 (rerun on the 2026-12-03 read: its rule's statistics and verdict unchanged) · … frame `df0de9be8a`" | `git diff d7e3573f HEAD -- data/checks/temp_baseline.txt`: only bias and breakdown last digits move; every rule statistic and the verdict are equal | holds |
| F18 | "The 258 stations and 1,005 station-years of the fill's validation, less 49 stations" | `fr` "truth: 1005 station-years at 258 stations"; `fv`:4; dropped (49) | holds |
| F19 | "10 with less than 95 % of the basin inside BC" | `fr` dropped table: 10 "inside BC" (and 18 + 19 + 10 + 1 + 1 = 49) | holds |
| F20 | "The first end-to-end run drew each station's departure …" (reworded, figures unchanged) | the findings recompute (19 stations, 17.8 against 3.1) | holds |
| F21 | "the 49 dropped are not a random draw" | `fr` | holds |
| F22 | "scored on this frame under this rule in #223 … `scores_df0de9be8a.rds`" | the file is present; #223 is the kriging issue | holds |

### research/temperature_bayesian_alignment.md

| # | sentence or citation | source | verdict |
|---|---|---|---|
| B1 | Verified "the baseline's figures 2026-12-15, rerun on the archive read of 2026-12-03 (#276)" | `tb` and `rc`; `data/checks/temperature_bayesian_alignment_20261215.txt` PASS | holds |
| B2 | #218, #222, #217, #40, #213 and #214 on the changed header line | titles | hold |
| B3 | Nine re-pointed anchors: `temp_fill_validate.R:166/450/160/179`, `temp_baseline_traits.R:64/47`, `temp_baseline.R:139/123/176` | Each line read at HEAD holds its choice (`shapes`, `pass <-`, the rle gap test, `approx`, `stuck_sd`, `min_frac`, `tb_run`, `benchmark = th`, `cover =`), and the check report reads 65 rows for 65, PASS | holds |
| B4 | "`scores_df0de9be8a.rds`" in the closing paragraph | the file is present | holds |

Of 55 rows, 54 hold. One (C2) is wider than its source.

## Findings

- **[severity: fragile]** CLAUDE.md:67 (the "Gap-filled water temperature and GSDD" paragraph). It says "the whole-station baseline's scripts and `scripts/temp_fill_parity.R` take `fill_files()` and `fill_load()` alone, each report naming the two files and their md5s (#276)". The set "the whole-station baseline's scripts" now includes `scripts/temp_baseline_frame_compare.R`, which this branch adds and which CLAUDE.md:70 lists under the #213 scripts. That script takes neither function, reads no cache and writes no report: it prints to stdout. The claim is true of the three scripts that load the caches (traits, recovery, scores) and of the parity script. Naming them by the set they belong to widens it by one member.
  - This is the same compression as rounds 2 to 4, and it is harmless to a reader.
  - The same sentence sits in the comment at `scripts/temp_fill_validate.R:92-94`. That file is in `tb_code_files`, so editing the comment moves the code md5 and stales both reports' `code:` line. That means another recovery run and two scoring runs.
  - Fix: reword CLAUDE.md alone ("the frame, recovery and scoring scripts and `scripts/temp_fill_parity.R`"). Leave the code comment unless a rerun is due anyway.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found. The token equals both reports' `code:` line. The round-4 fix holds.

index, diff and changed files read from file
