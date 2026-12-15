# Code check, round 4 (#325, branch diff 0444c783...HEAD; round 3's fixes 2123dbab)

## Checklist read
- code-check-python.md: in full.
- code-check-r.md: by heading. I read 8 sections in full: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`paste()` with a zero-length argument returns length ONE, not zero" (for `tf_inputs_id()` given a cache with no `days_md5`); "`identical()` on two reader results tests the reader, not the file"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent" (the radix sort under `days_md5`); "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (`tf_groups()`); "Never name a durable artifact by a hash the library reserves the right to change"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one" (`inp$days_md5`, `inp$id`, `inp$fit`). I checked the other 128 from their index lines only.
- code-check-shell.md: by heading. The diff runs no shell; none of the 77 read in full.
- code-check-spatial.md: by heading. None of the 101 applies; none read in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without table rows or evidence blocks.

## Round 3's fixes (2123dbab), checked

**The days md5 reaches every consumer of the inputs id.** `days_md5` is taken over `days` after the radix sort (scripts/temp_flow_inputs.R:84-86). The same object then goes to `tf_segment_days()` (:87), so the hash covers exactly what the segment inputs are built from: `linear_feature_id`, `source`, `doy`, `q_m3s` at `%.17g` and `pick`, with NA written as `"NA"`. `inp$id` is `tf_inputs_id(key, flow_md5, days_md5)` (:136). The four consumers:
- `tf_inputs_read()` recomputes it from the three stored fields (scripts/temp_flow_lib.R:201). A cache with no `days_md5` gives `paste0(key, "-", f8, "-", character(0))`, which is `"key-f8-"`. That is not equal to its stored id, so the read stops; it does not pass.
- The recovery report's `inputs:` line is `inp$id` (scripts/temp_flow_recover.R:141).
- scripts/temp_flow.R:125 checks it against `inp$id`.
- The scores cache name holds `inp$id` (scripts/temp_flow.R:132).
The `recover_<key>.rds` name holds only `inp$key`. That file is written and never read back, and its content records `inp$id`. Not a finding.

**The all-NA stop** (scripts/temp_flow_lib.R:159-161) fires for the case round 3 described. For a segment that no opened part holds, `wet_segment_read()` returns its full grid: 365 rows per source, `doy` 1:365, `q_m3s` and `pick` NA. Each source therefore passes the row check, becomes `NULL`, and both `NULL` stops the build. A wrong watershed group either opens the segment's true part through another station, which gives the correct values, or opens nothing for it, which stops. So the group query can no longer change a result silently. On the frame as built, all 209 stations have a balance value (data/checks/temp_flow_inputs_20260717.txt), so the stop does not refuse the real frame.

**The catalog re-read** (scripts/temp_flow_inputs.R:81-83) detects a build only if the new manifest lands between the first `wet_catalog()` (:28) and the re-read. It does not catch the case it was added for: see the finding.

## Enumeration

Walked top to bottom: scripts/temp_flow_inputs.R, scripts/temp_flow_recover.R (main and workers), scripts/temp_flow.R (main and workers), scripts/temp_flow_forms.R, scripts/temp_flow_rule.R and scripts/temp_flow_lib.R. I followed calls into `scripts/` and `R/` with a static closure over `wet_*` names, then pruned it to the branches these arguments run: `sources = c("hydat", "provisional")`, every frame station federal, so the bcenv, Water Tool, Hakai and real-time branches are not entered. The closure's other hits were mentions in comments or error strings (`wet_air_daily`, `wet_db_load`, `wet_part_fetch`).

### Code reads

| process | read | file(s) reached | covering token | checked before the write? |
|---|---|---|---|---|
| inputs | `source()` lib | scripts/temp_flow_lib.R | `lib_md5`, held equal to `code_md5[[1]]` | yes, at once (:17) |
| inputs | `load_all()`, run branches | R/wet_station_daily.R, R/wet_hydat.R, R/wet_station_select.R, R/wet_temp_fill.R (`wet_fill_prepare`, `wet_kf_*`, `wet_a2s_*`), R/wet_segment_daily.R, R/wet_segment_monthly.R, R/wet_catalog.R, R/wet_doy_month.R | `code_md5` (`tf_inputs_code`) → key, `inp$code` | yes, re-hashed before `saveRDS()` (:139) and by `tf_inputs_read()` at every later read |
| inputs | `load_all()` | R/wet_db_load.R (`wet_dataset_table`), R/wet_climr_normals.R (`wet_md5_text`) | none: accepted (a change fails loudly; the hash function) | — |
| inputs | `source()` | scripts/temp_baseline_lib.R (`tb_frame_read`, `tb_frame_key`) | none: accepted (the frame key is recomputed on every read) | — |
| inputs | the script's own later lines | scripts/temp_flow_inputs.R | `code_md5` (in `tf_inputs_code`) | yes (:139) |
| inputs | packages behind the reads (RSQLite, duckdb and httpfs, RPostgres, curl, jsonlite) | environment | their output is hashed: `flow_md5` for both flow sources, `days_md5` for the parts; the group query's effect is held by the all-NA stop | yes |
| recovery, temp_flow.R: main | `source()` lib | scripts/temp_flow_lib.R | `lib_md5` → `tf_code_begin()` → `code` | yes: `tf_code_loaded()` before any data read; `tf_code_same()` before the recovery's rds and report and before the scores cache |
| same | `load_all()`, scoring branches | R/wet_temp_fill.R (`wet_a2s_fit`, `wet_a2s_run`), R/wet_temp_gsdd.R (`wet_temp_gsdd`, `wet_md_date`) | `code` | yes |
| same | `load_all()` | R/wet_climr_normals.R (`wet_md5_text`, through `tf_code_loaded()` and `tb_frame_key()`) | none: accepted (the hash function) | — |
| same | `source()` | scripts/temp_baseline_lib.R, scripts/temp_flow_forms.R, scripts/temp_flow_rule.R | `code` | yes |
| same | `tb_take()` → `parse()` | scripts/temp_fill_validate.R (`gsdd_year`) | `code` | yes |
| recovery: main | Rcpp compile of `tf_run_cpp` | scripts/temp_flow_forms.R | `code` | yes |
| same | the inputs code, at read time | the ten `tf_inputs_code` files | `tf_inputs_read()`: `inp$code` against the current md5s | yes, before `inp` is used |
| workers (both) | `load_all()`, 4 × `source()`, `tb_take()`, Rcpp compile | as for the main process | `code_pre` via `tf_code_workers()` | yes, before any job |
| workers | gsdd, loaded lazily | the installed gsdd | `tf_gsdd_id()` inside `code`, re-read from disk by `tf_code_same()` | yes, at the end |
| all | the script's own later lines after the last check | scripts/temp_flow.R, scripts/temp_flow_recover.R | `code`; accepted (seconds) | — |
| all | packages gsdd calls, Rcpp and the compiler, base `optim` and the RNG | environment | none: accepted (the cut #213's token makes) | — |

### Data reads

| script | read | covering token | checked before the write? |
|---|---|---|---|
| all four | `tb_frame_read()`: the frame report, then `frame_<key>.rds` | `tb_frame_key()` recomputed; `fr$key` in the inputs key, held by `tf_inputs_read()`, and in the scores name | yes |
| inputs | `water_2002_2025.rds`, `air_2002_2025.rds` | the own-fit check against the frame at 1e-12: accepted | yes |
| inputs | `wet_catalog()`, the live manifest | `built` in the key; re-read at :81 | partly: see the finding |
| inputs | `tf_fit_read()`: `fits.rds` held to the manifest md5, the two held-out files to release and scoring md5 | `fit$md5` (all three files' bytes) in the key | yes |
| inputs | HYDAT SQLite | `tf_release` (`wet_hydat()` VERSION) and `flow_md5` | yes |
| inputs | provisional archive, live S3 via duckdb | `flow_md5` → `inp$id` → recovery `inputs:`, temp_flow.R's check, scores name | yes |
| inputs | `tf_groups()`, fwapg (`ORDER BY` the unique id) | the all-NA stop in `tf_segment_days()`, plus `days_md5` over the result | yes |
| inputs | `wet_segment_parts()`: duckdb `read_parquet()` of the live parts | `days_md5` → `inp$id` (the bytes as read are named). Nothing holds them to the build `built` names | the bytes yes; the build no: the finding |
| recovery, temp_flow.R | `tf_inputs_read()`: the inputs report (working tree), `inputs_<key>.rds` | key in name and `inp$key`, `inp$frame`, `inp$code`, `inp$id` recomputed | yes |
| temp_flow.R | `data/checks/temp_flow_recover.txt` | `tb_committed()`, the `code:` and `inputs:` lines, last line `Recovery: PASS` | yes, before any score |
| temp_flow.R | `scores_<frame>_<id>_<code10>.rds` | the file name; written only after `tf_code_same()` | yes |
| temp_flow.R | `temp_baseline/scores_<frame>.rds`, `temp_fill/validate_scores.rds` | none: accepted (loud reference; printed context) | — |
| recovery | `set.seed()`, `sample()`, `rnorm()` in the main process (workers draw nothing) | the seed in the script, in `code` | yes |

Uncovered reads: 0 whose bytes are unnamed. One read, the segment_daily parts, is named by its bytes but not held to the build that the key, the cache and the report attribute it to. The finding below covers it.

## Findings

- **[severity: fragile]** scripts/temp_flow_inputs.R:80-83. The comment says this re-read refuses "a read made while the manifest moved". It cannot see a read made during an upload. scripts/discharge_publish.R puts every changed part first (:118-121), then the fit and receipt files, and the manifest last (:138-139). The file's own header says a reader during the upload "can see a part that no longer matches the old manifest" (:29-30). An upload of the daily parts takes far longer than this script's read of a few groups. So the likely overlap is a read that starts and ends while parts are being overwritten, before the manifest PUT. Both `wet_catalog()` calls then return the old `built`, the check passes, and `days` holds new parts, or a mix of old and new, under the old build's name. `days_md5` records the bytes, so the inputs id is honest about content. But nothing compares those bytes with the build that the key (:31), `inp$built` and the report's line "discharge build …" (:168) name, and every later `tf_inputs_read()` accepts the cache. The result is attributed to a build whose parts it did not read, and a rerun of that build cannot reproduce it. The repo's other readers of the live build guard exactly this window by checking the opened parts against the manifest's md5s before and after the read (`vd_verify()` → `wet:::wet_catalog_verify()`, scripts/vignette_data_lib.R:110-118). Here that means: take the parts `wet_segment_parts()` will open (`catalog` filtered to `discharge/fwa/v1/segment_daily`, scenario `historical`, `code %in% grp`), refuse unless all verify (anonymous HEAD, ETag = the manifest's md5) before the read and again after it, and keep the `built` re-read for the manifest itself.
  - **Rule:** code-check.md "A proxy is not the property"

Nothing else. Round 3's days md5 reaches all four consumers of the id, and the all-NA stop fires on the absent-segment case. Every other code and data read in the four scripts and the lib is covered by a token checked before its write, or is on the accepted list.

index, diff and changed files read from file
