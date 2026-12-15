# Code check, round 3 (#325, branch diff 0444c783...HEAD; round 2's fixes 87d092c0)

## Checklist read
- code-check-python.md: in full.
- code-check-r.md: read by heading. I read 7 sections in full: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one" (for `packageDescription()$RemoteSha`); "Never name a durable artifact by a hash the library reserves the right to change"; "`identical()` on two reader results tests the reader, not the file"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (for `tf_groups()`); "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent" (for the radix sort under `flow_md5`); "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires" (for `tb_committed()`). I checked the other 129 from their index line only.
- code-check-shell.md: by heading. The diff uses no shell, so I read none of the 77 in full.
- code-check-spatial.md: by heading. None of the 101 applies, so I read none in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without table rows or evidence blocks.
- Index, diff and changed files read from file.

## Round 2's fixes (87d092c0), checked
- **Workers** (`tf_code_workers()`, temp_flow.R:148-157 and temp_flow_recover.R:89-98). Each worker runs `load_all()`, `source()`s the four scripts, runs `tb_take()` and compiles with Rcpp. Then it returns `tf_code_sums()`, computed over its *own* `tf_code_files` from the lib it loaded. The main process refuses unless every worker's vector is `identical()` to `code_pre`, names included. A lib whose list changed would give a different vector, so it is caught. The worker's working directory is the main process's, since PSOCK workers inherit it. Sound. gsdd is not checked in the workers: they load it lazily, at their first `wet_temp_gsdd()`. It is covered by `tf_code_same()` at the end of the run, which re-reads gsdd's installed DESCRIPTION. The main process never loads gsdd, so `packageDescription()` reads from disk every time. A reinstall during the run is caught unless it is undone before the run ends.
- **Inputs hashed before loading** (temp_flow_inputs.R:15-20, 131-134). `code_md5` is taken after `source(lib)` alone, and the lib is held to `lib_md5`, taken before it. The key and `inp$code` are now one vector. It is checked again before `saveRDS()`. Sound. The assertion at :31 that the lib comes first runs after :18 has already relied on it. A different order would still stop at :18 (its md5s would not match), so this is not a finding.
- **Provisional content** (`flow_md5`, :62-63; `tf_inputs_id()`; the id in the recovery report, the scores file name and temp_flow.R's `inputs:` check). The hash covers HYDAT and provisional rows alike, sorted with radix and printed at `%.17g`. Sound for the measured flow. The same gap remains for the other live read of the build (finding 1).
- **gsdd install** (`tf_gsdd_id()`): the version and `RemoteSha`, read with `$` on a `packageDescription` list. No sibling field starts with `RemoteSha`, so partial matching cannot answer for it. The installed gsdd is a GitHub build with a `RemoteSha`. Sound.

## Mechanism and enumeration

**The mechanism.** Each guard token is a *name for* what a result was built from: a hand-kept file list (`tf_code_files`, `tf_inputs_code`), a release string, a manifest's `built` time, a version string. The guarded code reads the *thing itself*: whatever `load_all()` and `source()` pull in, in whichever process; the bytes an HTTPS or S3 read returns; the installed package. Each round has found one place where the name and the thing come apart:
- round 1: R files outside the list; the provisional archive, which is live, though named by `tf_flow_to`; the gsdd install, though named by nothing;
- round 2: the workers' loads, though named by the main process's hash; the provisional bytes, though named by the key; gsdd, though named by its version string.

Two lists that happen to agree: `tf_code_files` against the files the scoring path reaches, and `tf_inputs_code` against the files the inputs build reaches. Nothing derives either list from the calls. air_publish's code list is derived from the scripts' calls by a test, and these two are not. The remaining place the mechanism reaches is the second live read of the published build: `segment_daily` is named by the manifest's `built`, but nobody hashes the bytes read or holds them to the manifest's md5s (finding 1).

The enumeration is built by walking each script top to bottom, then following every call into `scripts/` and `R/`. I walked `R/` with a static closure over `wet_*` names from the entry points `wet_station_daily` (with `sources = c("hydat", "provisional")`, every frame station federal), `wet_hydat`, `wet_fill_prepare`, `wet_segment_daily`, `wet_catalog`, `wet_doy_*`, `wet_a2s_fit`, `wet_a2s_run` and `wet_temp_gsdd`. I then pruned it to the branches these arguments actually run.

### Code reads

| process | read | file(s) reached | covering token | checked before the write? |
|---|---|---|---|---|
| temp_flow.R, recovery: main | `source()` lib | scripts/temp_flow_lib.R | `lib_md5` → `tf_code_begin()` → `code` | yes: `tf_code_loaded()` before any read of data; `tf_code_same()` before the scores/recover rds |
| same | `load_all()` | all of R/. Run: R/wet_temp_fill.R (`wet_a2s_fit`, `wet_a2s_run`), R/wet_temp_gsdd.R (`wet_temp_gsdd`, `wet_md_date`), R/wet_climr_normals.R (`wet_md5_text`, the hash function itself) | `code` for the first two. **`wet_md5_text` is uncovered.** A change to it can only change every token's value, which makes the run refuse rather than pass, so it is not a finding. | yes |
| same | `source()` | scripts/temp_baseline_lib.R (`tb_take`, `tb_frame_read`, `tb_frame_key`, `tb_score`, `tb_gsdd_observed`, `tb_statistic`, `tb_committed`), scripts/temp_flow_forms.R, scripts/temp_flow_rule.R | `code` | yes |
| same | `tb_take()` → `parse()` | scripts/temp_fill_validate.R (`gsdd_year`) | `code` | yes |
| same | Rscript reading the script's own later lines | scripts/temp_flow.R, scripts/temp_flow_recover.R | `code`. In the recovery, the checks section is parsed after the parallel run, and `tf_code_same()` follows it. In temp_flow.R's cache-miss path, the `if`/`else` holding `tf_code_same()` is parsed as one expression, before the run. The rule and report section after it is read within seconds of that check. | the window is seconds; not a finding (round 2 agreed) |
| recovery: main | `tf_forms_compile()` (Rcpp) | `tf_run_cpp` in temp_flow_forms.R | `code` | yes |
| workers (both scripts) | `load_all()`, 4 × `source()`, `tb_take()`, Rcpp compile | as for the main process | `code_pre` via `tf_code_workers()`, before any job | yes |
| workers | gsdd, loaded lazily by `wet_temp_gsdd()` | the installed gsdd | `tf_gsdd_id()` inside `code`, re-read from disk by `tf_code_same()` in the main process | yes, at the end of the run. A reinstall undone before the end goes unseen; not a finding. |
| workers, main | packages gsdd calls (chk, dplyr, dttr2, purrr, rlang, stringr, tibble, tidyr, zoo), Rcpp and the compiler, base R's `optim` and RNG | environment | **none.** The same cut as #213's `tb_code_md5()`. Nothing is being upgraded, and no defect follows from the code. Recorded, not a finding. | — |
| inputs | `source()` lib | scripts/temp_flow_lib.R | `lib_md5` → `code_md5` (the key, `inp$code`) | yes: re-hashed before `saveRDS()` |
| inputs | `load_all()` | Run: R/wet_station_daily.R (`wet_hydat_daily`, `wet_provisional_daily`, `wet_daily_*`, `wet_hydat_number`, `wet_eccc_daily`, `wet_approval_final`), R/wet_hydat.R, R/wet_station_select.R (`wet_hydat_connect`, `wet_hydat_release`), R/wet_temp_fill.R (`wet_fill_prepare`, `wet_kf_*`, `wet_a2s_*`), R/wet_segment_daily.R, R/wet_segment_monthly.R (`wet_segment_read`, `wet_segment_parts`, `wet_timebase`, `wet_segment_sources`, `wet_sql_*`, `wet_parts_groups`), R/wet_catalog.R, R/wet_doy_month.R; **R/wet_db_load.R** (`wet_dataset_table()` behind `wet_timebase()`); **R/wet_climr_normals.R** (`wet_md5_text`) | `code_md5` for the ten listed files. **R/wet_db_load.R and R/wet_climr_normals.R are uncovered.** The first only parses a dataset ID into a table name, and a wrong answer fails loudly. The second is the hash function. Neither is a finding (round 2 agreed for the first). | yes |
| inputs | `source()` | scripts/temp_baseline_lib.R (`tb_frame_read`, `tb_frame_key`) | **not in `tf_inputs_code`.** It only reads and verifies the frame, whose content key is recomputed on every read, so it cannot change the stations it returns without failing. Not a finding. | — |
| inputs | Rscript's own later lines | scripts/temp_flow_inputs.R | `code_md5` (it is in `tf_inputs_code`), re-hashed before `saveRDS()` | yes |
| recovery, temp_flow.R | the inputs code, at read time | the ten `tf_inputs_code` files | `tf_inputs_read()`: `inp$code` against the current md5s | yes, before anything uses `inp` |

### Data reads

| script | read | covering token | checked before the write? |
|---|---|---|---|
| all four | `tb_frame_read()`: `readLines(data/checks/temp_baseline_frame.txt)`, then `readRDS(frame_<key>.rds)` | `tb_frame_key()`, recomputed over the content; `fr$key` goes into the inputs key and is checked by `tf_inputs_read()` | yes |
| inputs | `readRDS(temp_fill/water_2002_2025.rds, air_2002_2025.rds)` | the own-fit check against the frame's fits at 1e-12 (accepted) | yes |
| inputs | `wet_catalog()`, the live manifest over HTTPS | `attr(catalog, "built")` in the key | — (this is the name) |
| inputs | `tf_fit_read()`: `md5sum(fits.rds)` against the manifest; `readRDS(cv_aet-cfu.rds, cv_shape_daily.rds)` held to their release and scoring md5 | `fit$md5` (all three files) in the key | yes |
| inputs | `wet_station_daily()`: the HYDAT SQLite file | `tf_release` (`wet_hydat()` checks VERSION) and `flow_md5` | yes |
| inputs | `wet_station_daily()`: provisional, the live S3 archive via duckdb | `flow_md5` → `inp$id` → the recovery report's `inputs:`, temp_flow.R's check, the scores file name | yes |
| inputs | `tf_groups()`: an fwapg query (`ORDER BY` on the unique id) | **none.** It decides which parts are read. A wrong group is silent (finding 1, second half). | no |
| inputs | `wet_segment_daily()` → `wet_segment_parts()`: duckdb `read_parquet()` of the live parts over httpfs | **only the manifest's `built`, which names the build but does not check what was read** (finding 1) | no |
| recovery, temp_flow.R | `tf_inputs_read()`: `readLines(data/checks/temp_flow_inputs_20260717.txt)` (as on disk), then `readRDS(inputs_<key>.rds)` | key in the file name and `inp$key`; `inp$frame`; `inp$code`; `inp$id` self-consistent. The recovery's committed report names `inp$id`, and temp_flow.R checks it. | yes |
| temp_flow.R | `readLines(data/checks/temp_flow_recover.txt)` | `tb_committed()` (git `hash-object` against `rev-parse HEAD:`), the `code:` and `inputs:` lines, the last line `Recovery: PASS` | yes, before any score |
| temp_flow.R | `readRDS(scores_<frame>_<id>_<code10>.rds)` (the cache) | file name; written only after `tf_code_same()` | yes |
| temp_flow.R | `readRDS(temp_baseline/scores_<frame>.rds)` (`bl$benchmark`, in a `stopifnot`) | frame key in the file name only, no code token. It is a check's reference, and its failure is loud. Recorded, not a finding. | — |
| temp_flow.R | `readRDS(temp_fill/validate_scores.rds)` (the undated cache, the one the frame was built from) | none; printed context that decides nothing | — |
| recovery | `set.seed()`, `rnorm()` | `tf_recover_seed` in the script, which `code` covers | yes |

Uncovered and not a finding, each with its reason above: `wet_md5_text`, R/wet_db_load.R, the inputs' use of temp_baseline_lib.R, the environment's packages, `bl` and `hs`. Uncovered and a finding: the `segment_daily` read and the group query that chooses it.

## Findings

- **[severity: fragile]** scripts/temp_flow_inputs.R:79 (`days <- wet_segment_daily(NULL, …, catalog = catalog)`), with the key at :31 and the id at :129. Round 2's fix gives the provisional read an md5 because the archive is live. The published `segment_daily` read is live as well, and the key names it only by the manifest's `built` time. `wet_segment_parts()` (R/wet_segment_monthly.R:243-284) runs duckdb `read_parquet()` over the live hrefs. It does not check each part's bytes against the manifest's md5, as `wet_part_fetch()` does for `wet_db_load()`. Two consequences:
  1. The bucket is overwritten in place, and scripts/discharge_publish.R puts the manifest *after* the parts (:139). A build that runs during an upload therefore reads new, or mixed old and new, parts under the old `built`. The cache is written under a key and id that name the old build, and every later read of it, by the recovery and by the scoring, accepts it. Nothing in `inp$id` changes, unlike a change to the provisional flow. The repo's own readers of the live build (`scripts/vignette_data_lib.R`) verify the parts before and after the read for this reason.
  2. Nothing guards the group query that picks the parts. `tf_groups()` (:76) decides which parts are opened. `wet_segment_read()` returns its full 365-row grid with NA for any segment the opened parts do not hold. So the `nrow(x) != 365` stop in `tf_segment_days()` (scripts/temp_flow_lib.R:156) cannot fire for an absent segment. :157 turns it into `NULL` for both sources, with pick `NA`: the station silently loses `segment_pick` and leaves the read set. Today all 209 stations have a value, so nothing has gone wrong yet. A wrong group (another fwapg, a re-coded group) would show only as a count in the tracked report.

  A fix in the round 2 shape is to put an md5 of `days`, sorted on `linear_feature_id`, `source` and `doy`, into `inp` and `tf_inputs_id()` beside `flow_md5`. Either way, re-read `wet_catalog()` after the read and refuse if `built` moved. Stop in `tf_segment_days()` when both sources are all NA, unless the published product leaves a segment with no value by design.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard that fails toward pass"

No other finding. Round 2's four fixes hold, as checked above. Every other code and data read in the four scripts and the lib is either covered by a token that is checked before the write, or uncovered for a reason stated in the tables.

index, diff and changed files read from file
