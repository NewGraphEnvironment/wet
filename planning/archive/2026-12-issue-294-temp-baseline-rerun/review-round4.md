# Code-check round 4 (#276, #312): findings

## Checklist read

- code-check-python.md: in full. The diff has no Python.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. None of the 25 "Rules that stand alone" headings was read in full.
- code-check-r.md, by heading. Read 5:
  - "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"
  - "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"
  - "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"
  - "`identical()` on two reader results tests the reader, not the file"
  - 131 not read.
- code-check-shell.md: none read (the diff has no shell); 77 not read.
- code-check-spatial.md: none read (no spatial code changed); 101 not read.

## The token against what the guarded code reads

The guard is `tb_recovery_first()`, called by `scripts/temp_baseline.R`. It checks the following against the committed recovery report:
- `code:` against `tb_code_md5()` over the 9 `tb_code_files`;
- `frame:` against `tb_frame_key()`, which is recomputed when the frame is read;
- the two PASS lines;
- `tb_committed()`.

Probes at HEAD bb1fa642, in the copy:
- `tb_code_md5()` is `a67cac25…`, which equals the `code:` line of both reports.
- The frame key is `df0de9be8a` in all three reports.
- The cache md5s equal the `inputs` lines.
- cd 0.6.13 is installed.

| what the scoring or recovery path reads | covered by the token? | verdict |
|---|---|---|
| lib, rule, recover, baseline scripts | yes | covered |
| `gsdd_year`, `fill_read_date`, `fill_files`, `fill_load`, taken by `parse()` from `scripts/temp_fill_validate.R` | yes (the whole file) | covered; the walk test pins `taken_names` to the loader's own `tb_take()` call |
| wet objects reached through `load_all()` | the 4 `R/` files, plus the walk test | covered; `wet_md5_text` is exempt by design and fails toward abort |
| other `source()`/`tb_take()` targets | yes | the derivation test walks the two scripts and `tb_code_loader()`'s body. A parse of the whole lib finds only the loader's `sys.source()` and `tb_take()`, so the list is complete today |
| frame rds, through the frame report | `frame:` | covered |
| water and air caches | no; md5s on each `inputs` line | accepted earlier: the 1e-12 own-fit check |
| installed cd version (it picks the air file's name) | no | fails toward abort: `fill_load()` stops on an absent file |
| `validate_scores_20261203.rds` | no | context line only (accepted earlier) |
| gsdd and other installed packages | no | accepted earlier |

No input is uncovered beyond what earlier rounds accepted.

## Round-3 fix: the `fill_read()` guard

- **Does it refuse correctly?** Yes.
  - `absent` is computed once, and the date gate runs before either read. So water absent, air absent, or both stops on any day but the read date (UTC).
  - The new test covers both-absent and air-only-absent.
  - Restoring the old code would make the air-only case reach `tidyhydat` and `cd::cd_extract_daily()` with no match on station "A". It would not produce the expected message, so the test would go red.
- **Can it block a legitimate run?** Only the run it is meant to block: a machine or cd version whose air cache does not exist. That covers `scripts/temp_fill_validate.R` and `scripts/temp_edge_screen.R`, which used to write a new air file silently. With both caches present, `fill_read()` does nothing. All four reports reran under it, and the tests pass.
- **Do the words say what it does?** Yes, each of them:
  - the comment at `scripts/temp_fill_validate.R:86-94`;
  - the stop message ("set fill_read_date to read the archive and the cube again"), which is the only route besides reinstalling cd 0.6.13;
  - `fill_load()`'s message ("writes them only on the read date and under the cd version installed then");
  - CLAUDE.md's "`fill_read()` writes an absent one on the read date only".
- The fix moved `scripts/temp_fill_validate.R` lines. `scripts/temperature_bayesian_alignment_check.R`, run with `MD=research/temperature_bayesian_alignment.md` (which writes nothing), reads PASS with 20 quotes checked. The four re-pointed anchors (`:160`, `:166`, `:179`, `:450`) hold their text.

## Mechanism and where it reaches

The mechanism is still the same: a list or a sentence written from the author's picture of the code, not derived from it.

**Callers of a function taken by `parse()` from `scripts/temp_fill_validate.R`.** I took each caller's set into a fresh environment after `load_all()`. `codetools::findGlobals` found no free name that resolves outside base, the package or the taken set.
- `tb_code_loader()`: complete.
- `scripts/temp_baseline_traits.R`: complete.
- `scripts/temp_fill_parity.R`: complete.
- `scripts/temp_edge_screen.R`: complete.
- The tests: the walk test is pinned to the loader. The reader test takes the edge script's own list.
- `scripts/segment_traits_lib.R` takes from the traits script (`q_lake`, `lk_table`, `lk_key`, `f_lk`). These are unchanged. Its test's `cover()` is a local copy and does not call the refactored one.

**Sentences in NEWS.md.**
- "No function changed": holds.
- Rerun on the 2026-12-03 read, with the parity on the fill as it ships: holds.
- "read that read's two caches and its validation scores, never the archive itself; the reports name both caches": holds.
- The #312 sentence: holds.

**Sentences in CLAUDE.md.**
- `fill_files()`/`fill_read()`/`fill_load()`/`fill_inputs()`: holds.
- "each report naming the two files and their md5s": holds (four reports).
- "The October caches without a date are read by nothing since #276": holds. Grep finds no reader outside `planning/archive`.
- The frame, recovery and scores sentence, including the test derivation and the `R/` walk: holds. The `wet_md5_text` exemption is by design.
- The frame-compare sentence: holds against the code.
- "344 stations, 2002-04-30 to 2026-12-02 (read 2026-12-14, #313)": holds against `data/checks/temp_coverage_report.txt:5`.

**Sentences in research/README.md.**
- The station_temperature_fill row: holds.
- The station_water_temperature row: holds, except the citation in the finding below.

**Sentences in research/station_temperature_fill.md.** Nothing changed since round 3, which checked each figure. Spot-checked again against the parity report:
- the by-year ±40 band for 2015–2018 and 2020–2022, and the three larger years with their sides of the interval;
- 49 = 18 + 19 + 10 + 1 + 1.

All hold.

**research/temperature_bayesian_alignment.md.** The check reads PASS at HEAD.

## Findings

- **[severity: fragile]** research/README.md:14: "…, and the Nechako and Upper Bulkley loggers (#251, #269)". #251 ("Upper Bulkley River logger temperatures in wet …") and #269 ("Backlog move 31: The Upper Bulkley logger series …") are both Upper Bulkley issues. The research file's own header says "#251 and #269 for the Upper Bulkley series". The Nechako series is #235 and #215, which the row already names for the logger records. Written this way, the parenthesis credits two Upper Bulkley issues with the Nechako loggers too. This is the same scope-widening compression as rounds 2 and 3. Fix: "the Nechako loggers and the Upper Bulkley loggers (#251, #269)", or put the issues after "Upper Bulkley".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found. The tests (`tests/testthat/test-temp_baseline_lib.R`, `NOT_CRAN=true`): 22 blocks, 0 failed, 0 errors, 0 skipped. `tools:::.check_packages_used_in_tests` printed nothing. The copy's worktree was clean after every probe.

index, diff and changed files read from file
