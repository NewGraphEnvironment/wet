# Code-check round 3 (#276): findings

## Checklist read

- code-check-python.md: read in full (the diff has no Python).
- code-check-r.md, by heading, 9 read: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included", "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test", "testthat 3e `expect_message()` returns the condition, not the expression's value", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "Tests that silently do not run". About 120 headings not read.
- code-check-shell.md: no shell in the diff. None read in full; about 90 headings not read.
- code-check-spatial.md: no spatial code changed (cover() only refactored). None read; about 110 headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. Of the rules that stand alone, "Documentation Staleness" read; the rest not read.

## The token and what the guarded code reads

The guard: `code:` is `tb_code_md5()` over `tb_code_files`, `frame:` is `tb_frame_key()`, two PASS lines, and `tb_committed()`, all checked by `tb_recovery_first()`. The guarded code is `scripts/temp_baseline.R`, plus `scripts/temp_baseline_recover.R`, which writes the token.

| what the guarded code reads | in the token? | verdict |
|---|---|---|
| the 9 `tb_code_files` (lib, rule, recover, baseline, `temp_fill_validate.R`, 4 `R/` files) | yes, `code:` | covered. Probe: `tb_code_md5()` at HEAD = `0cbdd469…`, the committed recovery's `code:` line |
| the rest of `R/` (`devtools::load_all()`) | no | covered by a test, not the token: test 18 holds every wet object the path reaches to a hashed file (green) |
| `fill_read_date`, `fill_files`, `fill_load`, `gsdd_year` (taken by `parse()`) | yes, through `temp_fill_validate.R` | covered |
| frame rds, through `data/checks/temp_baseline_frame.txt` | yes, `frame:` (recomputed on read) | covered |
| water and air caches | no; md5s on each report's `inputs` line | accepted earlier. `tb_recovery_first()` does not compare the recovery's `inputs` line with the scoring run's. The 1e-12 check of the own fits against the frame is the guard |
| installed `cd` version, which picks the air file name in `fill_files()` | no; the name is on the `inputs` line | fails toward stopping: an absent file stops `fill_load()`, and a changed cube fails the 1e-12 fit check. See finding 1 for what the remedy then does |
| `data/temp_fill/validate_scores_<date>.rds` (`temp_baseline.R:182`) | no, and not on the `inputs` line | **uncovered.** Any run of `scripts/temp_fill_validate.R` rewrites it, on any day, since only the water read is gated on the date. It feeds only the "Context, deciding nothing" line, so it is not raised as a finding |
| gsdd and other installed packages | no (gsdd's version is printed) | accepted earlier |
| git state (`tb_committed()`) | n/a | correct: the blob is compared with HEAD's |

## Mechanism behind (1) to (6)

Each of these is a list or a sentence written from the author's picture of the code, and none was derived from the code or run against it. It shows up in two ways:

- **Code.** Each caller of a function taken by `parse()` from `scripts/temp_fill_validate.R` names its take set by hand. That set has to cover the free variables of what it takes. When `fill_inputs()` was split, those free variables changed in the shared script, and the callers' lists matched them only by accident: round 1 found one that did not (code-check.md, "A fix lands in one of two callers that share a harness").
- **Prose.** A sentence compressed the code's behaviour and gained a scope or quantifier ("and nothing else", "on the screened fill", "every score", "derives tb_code_files") that nobody executed (code-check.md, "A guard's scope, escape hatches, and remedies", the part headed "Compression runs both ways").

### Where it reaches: callers of a `parse()`-taken function from `scripts/temp_fill_validate.R`

All four closures were probed with `codetools::findGlobals` after `load_all()`. None has an unresolved name.

- `tb_code_loader()` (gsdd_year, fill_read_date, fill_files, fill_load): complete. Test 18 holds its list to the loader's own call.
- `scripts/temp_baseline_traits.R` (truth_years, fill_read_date, fill_files, fill_load): complete.
- `scripts/temp_fill_parity.R` (fill_read_date, fill_files, fill_load): complete. The lib it now sources defines only `tb_*` names, so none collides with the script's own.
- `scripts/temp_edge_screen.R` (the five names): complete. Test 20 takes the script's own list.
- Tests 18 and 20: complete.
- Next door: `scripts/segment_traits_lib.R` takes q_lake, lk_table, lk_key and f_lk from `scripts/temp_baseline_traits.R`. Each is still assigned exactly once at the top level (checked by parsing). The definitions are unchanged, and the catchment BUILD rerun is already owed.

### Where it reaches: sentences this branch wrote or changed

**NEWS.md**
- "No function changed": holds (no `R/` diff).
- Baseline and recovery rerun on the 2026-12-03 read; the parity on the fill as it ships: holds (the parity calls `wet_temp_fill()` with `screen` at its default).
- "Their scripts read that read's two caches and its validation scores, never the archive itself, and the reports name both caches": holds. All four reports carry the `inputs` line, and their md5s match the files.
- "CLAUDE.md and the research index give … the logger sections from the 2026-12-14 re-read (#312)": **wrong**, finding 2.

**CLAUDE.md**
- "`fill_read()` writes an absent one on the read date only": **wrong for the air cache**, finding 1.
- "The October caches without a date are read by nothing since #276": holds. A grep of `scripts/`, `data-raw/` and `vignettes/` finds no reader.
- "each report naming the two files and their md5s": holds.
- The frame, recovery and scores sentence (`fill_files()`, `fill_load()` inside `tb_code_load()`; a test derives the scripts; another holds `R/` to the wet objects): holds, against tests 18 and 19.
- "never the archive or the cube": holds.
- The `scripts/temp_baseline_frame_compare.R` sentence: holds, against the code.
- "checked by `tb_recovery_first()`": holds.
- "at 344 stations, 2002-04-30 to 2026-12-02 (read 2026-12-14, #313)": holds, against `data/checks/temp_coverage_report.txt`.

**research/README.md**
- The station_temperature_fill row (16 of 17; #336): holds.
- The station_water_temperature row's "re-read 2026-12-14 (#313): … and why two reads are identical (#224)": **wrong**, finding 2.

**research/station_temperature_fill.md**
- Header (dates; the parity and holdout read `fill_files()` and `fill_load()`): holds.
- "36 %", "16 of our 17", "0.996", "28", "+11.5", "−0.6", "108 above", "+191", "−92", "+80", "2015 −19", "86 % filled", "within ±40 in 2015–2018 and 2020–2022": each matches `data/checks/temp_fill_skeena_parity.txt`.
- "3 unscreened" and "−77 unscreened": **hold.** Measured in the copy by running the parity script with `screen = FALSE` on the same read, with its output written to the scratchpad: 08EE012 +3.19, 2015 −76.63. Issue #336's per-year differences (765, 129, −56) do not add up to the site-mean move of 105. They look like daily-mean GSDD, not C, but that is the issue's text, not this diff's.
- "258 stations and 1,005 station-years … less 49" and "10 with less than 95 %": hold, against the frame report's dropped table (18, 19, 10, 1, 1).
- "its rule's statistics and verdict unchanged": holds at printed precision (`gsdd_mae` unchanged; only bias and breakdown digits moved).
- `scores_df0de9be8a.rds`: exists.

**research/temperature_bayesian_alignment.md**
- Header: holds.
- 11 re-pointed anchors: each line read, and each holds the cited code. `data/checks/temperature_bayesian_alignment_20261215.txt` says PASS, and no file in its scope changed after it.
- Scores file name: holds.

**Script comments.** These are the same mechanism, so they are included:
- `scripts/temp_fill_validate.R:88-89`, "fill_read() writes whichever is absent (the archive and the cube, only on the read date)": **wrong**, finding 1.
- `:129`, `fill_load()`'s remedy "writes them on the read date": **wrong**, finding 1.
- The headers of `scripts/temp_baseline.R`, `temp_baseline_traits.R` and `temp_fill_parity.R`: hold.

## Findings

- **[severity: fragile]** CLAUDE.md:67 ("`fill_read()` writes an absent one on the read date only"), scripts/temp_fill_validate.R:88-89 (comment) and scripts/temp_fill_validate.R:129 (`fill_load()`'s error remedy). In `fill_read()`, only the water read is gated on `today == read_date`. The air branch (`if (!file.exists(files[["air"]]))`) reads cd's cube on any day. The air file name carries the installed cd version, so an upgrade of cd past 0.6.13 has this effect:
  - `fill_load()` in the baseline and parity scripts stops, saying the validation script "writes them on the read date". That reads as "it cannot be written now".
  - Following that remedy does write it, on any day. It pairs the 2026-12-03 water with a cube read later, under a file named for 2026-12-03, and the same run overwrites `validate_scores_20261203.rds` and `data/checks/temp_fill_validate.txt`.
  - The behaviour predates the branch. The three sentences are new, and each misstates what the code does.
  - Fix: say that the air cache is keyed by cd version and written whenever it is absent, or gate the air read on the date too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"
- **[severity: fragile]** NEWS.md:3 and research/README.md:14. The scope of the 2026-12-14 re-read now covers sections the re-read left alone.
  - NEWS says CLAUDE.md and the research index give "the logger sections from the 2026-12-14 re-read (#312)". `research/station_water_temperature.md:3` dates "Logger records" 2026-11-27 and "The Upper Bulkley loggers" 2026-12-04, and #313's body says the re-read "leaves both".
  - The README row puts "re-read 2026-12-14 (#313):" in front of an existing list that ends "and why two reads are identical (#224)". That paragraph (`research/station_water_temperature.md:112`) sits under "duckdb note", which the header dates 2026-12-03. A qualifier added over a list without checking each member is the same compression as round 2's.
  - Fix: in NEWS, say the index row now lists the logger sections, not that they are from the re-read. In the row, end the re-read's scope before the #224 item, or date that item.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Probes: `NOT_CRAN=true` `test_file()` of `tests/testthat/test-temp_baseline_lib.R`, 22 blocks, 0 failed, 0 errors, 0 skipped. `tb_code_md5()` and `tb_frame_read()` at HEAD match the committed reports. The cache md5s match the `inputs` lines. The worktree was clean after every probe. The one script run (the parity under `screen = FALSE`) was a copy with its output sent to the scratchpad.

index, diff and changed files read from file
