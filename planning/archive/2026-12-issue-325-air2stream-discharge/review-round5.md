# Code check, round 5 (#325, branch diff 0444c783...HEAD; round 4's fix 1c7d4203)

## Checklist read
- code-check-python.md: in full.
- code-check-r.md: by heading. I read 3 sections in full: "`identical()` on two reader results tests the reader, not the file"; "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`" (the HEAD in `wet_catalog_verify()`); "Rscript reads a script as it runs, so never edit a script while a run of it is in flight". I checked the other 133 from their index lines only.
- code-check-shell.md: by heading. I read 1 section in full: "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count" (the verify compares an ETag with the manifest's md5). I checked the other 76 from their index lines only.
- code-check-spatial.md: by heading. None of the 101 applies; none read in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without table rows or evidence blocks.

## Round 4's fix (1c7d4203), checked

**`parts` is exactly the set the read opens.** `wet_segment_daily(NULL, ..., groups = sort(unique(grp)), catalog = catalog)` calls `wet_segment_read(conn = NULL, "discharge/fwa/v1/segment_daily", ..., source = NULL, "published", "historical", groups, catalog)`. `source = NULL` becomes `wet_segment_sources()`'s published sources, `pcic_routed` and `wet_balance`. `wet_segment_parts()` then takes `catalog` rows for that dataset and scenario, keeps both sources, and filters with `wet_parts_groups()`: rows whose code is a group in `groups`, plus any row whose code is not a four-letter group. The script's `parts` (scripts/temp_flow_inputs.R:82-83) is the same dataset, scenario `historical` and `code %in% grp`, over both sources. The only possible difference is a daily part whose code is not a four-letter group. The read would open such a part and the verify would not check it. On the live manifest (read 2026-12-15, `built` 2026-12-05T01:46:19Z), all 445 segment_daily rows are scenario `historical` (246 `wet_balance`, 199 `pcic_routed`, forcing climr and PNWNAmet), and every code matches `^[A-Z]{4}$`. So the sets are equal. Both use the same `catalog` object, so the hrefs that are verified are the hrefs that are read.

**The before and after verify closes the window round 4 described.** `discharge_publish.R` overwrites parts before it writes the manifest. If a part in the set is overwritten before the first verify, its ETag no longer equals the old manifest's md5, and the run stops. If it is overwritten during the read, the second verify sees the same mismatch, so a mixed read of old and new bytes cannot pass. If it is overwritten after the second verify, the read is already done and took only old bytes. A finished upload between the first `wet_catalog()` (:28) and the first verify fails the first verify. The `built` re-read (:95) still catches a manifest that lands after the second verify. An unchanged part keeps its ETag, which is correct because its bytes are the same. The daily parts are single PUTs (at most 373 MB on the live manifest), so the ETag is the md5. A multipart ETag would fail closed.

**Nothing in it fails open.** An empty selection stops at `stopifnot(nrow(parts) > 0)`. `wet_catalog_verify()` turns a transport error, a non-200 status, a missing `content-length` (NA, not `identical()` to the numeric `bytes`) or a missing ETag (`""`) into a non-empty reason, and the script stops on any `!ok`. No error is swallowed into `ok`. The HEAD handle sets no timeout, so a stuck connection hangs rather than passes. That behaviour was already in `wet_catalog_verify()`. Verification runs only on the build path. A cache hit is keyed on `built` and the code md5s, and the cache was built under this code: on the main checkout's `inputs_12a417b21c.rds`, `inp$code` equals the current `md5sum(tf_inputs_code)`, which includes this script.

The committed reports agree with each other and with the code as it stands. `tf_code_md5()` now gives 8b3b9eac050c2f91de862561bc277975, the `code:` line of both the recovery and the score reports. The inputs id 12a417b21c-cf46a657-28a085b0 is the same in the cache, the inputs report, the recovery report and the score report. The score cache is named with that id and code.

## Enumeration

Round 4's table, walked again against the code at HEAD (2a816cd9). The new reads that round 4's fix brought in are marked "new".

### Code reads

| process | read | status |
|---|---|---|
| inputs | `source()` lib | covered: `lib_md5` held to `code_md5[[1]]` (:14-19) |
| inputs | `load_all()`, the branches that run: R/wet_station_daily.R, wet_hydat.R, wet_station_select.R, wet_temp_fill.R, wet_segment_daily.R, wet_segment_monthly.R, wet_catalog.R (now also `wet_catalog_verify()`), wet_doy_month.R | covered: `code_md5` → key, `inp$code`; re-hashed before `saveRDS()` (:153) and by `tf_inputs_read()`. I re-traced the callees: the `wet_*` calls outside these files are in branches not entered (bcenv, Water Tool and Hakai readers need `other` numbers or a `bcenv` source; `wet_db_load`, `wet_flow_window`, `wet_station_snap` and `wet_air_daily` appear only in docs or in other paths) |
| inputs | R/wet_db_load.R (`wet_dataset_table`, and new: `%||%`, used once in `wet_catalog_verify()` to default a missing ETag to `""`), R/wet_climr_normals.R (`wet_md5_text`) | accepted. A change to `%||%` can only turn a missing ETag into something not equal to the md5, so the run fails loudly, the same class as `wet_dataset_table` |
| inputs | scripts/temp_baseline_lib.R | accepted (the frame key is recomputed on every read) |
| inputs | the script's own later lines | covered: in `code_md5` (:153) |
| inputs | packages behind the reads (RSQLite, duckdb and httpfs, RPostgres, curl, jsonlite); new: curl's HEAD in the verify | covered: the outputs are hashed (`flow_md5`, `days_md5`), the group query is held by the all-NA stop, and the HEAD result is compared with the manifest (fail closed) |
| recovery and scores: main | `source()` lib | covered: `tf_code_begin()`, `tf_code_loaded()`, `tf_code_same()` |
| same | `load_all()` scoring branches (wet_temp_fill.R, wet_temp_gsdd.R) | covered: `code` |
| same | R/wet_climr_normals.R | accepted (the hash function) |
| same | temp_baseline_lib.R, temp_flow_forms.R, temp_flow_rule.R | covered: `code` |
| same | `tb_take()` of temp_fill_validate.R | covered: `code` |
| recovery: main | Rcpp compile | covered: temp_flow_forms.R in `code` |
| same | the inputs code at read time | covered: `tf_inputs_read()` checks `inp$code` |
| workers (both) | `load_all()`, 4 × `source()`, `tb_take()`, compile | covered: `tf_code_workers(code_pre)` |
| workers | gsdd, loaded lazily | covered: `tf_gsdd_id()` in `code`, re-read by `tf_code_same()` |
| all | the script's later lines after the last check | accepted (seconds) |
| all | packages gsdd calls, Rcpp and the compiler, `optim`, the RNG | accepted (the cut #213 makes). Neither the forms, the rule nor the lib draws a random number (grep), so the workers draw nothing |

### Data reads

| script | read | status |
|---|---|---|
| all four | `tb_frame_read()` | covered: `tb_frame_key()` recomputed; `fr$key` in the key and the scores name |
| inputs | `water_2002_2025.rds`, `air_2002_2025.rds` | accepted (own-fit check at 1e-12) |
| inputs | `wet_catalog()`, the live manifest | covered: `built` in the key; verify before and after holds the parts to it; the `built` re-read (:95) catches a manifest that moves during the read |
| inputs | `tf_fit_read()` | covered: `fit$md5` over all three files in the key; fits.rds held to the manifest |
| inputs | HYDAT SQLite | covered: `tf_release` and `flow_md5` |
| inputs | provisional archive (live) | covered: `flow_md5` → `inp$id` → recovery `inputs:`, temp_flow.R's check, scores name |
| inputs | `tf_groups()`, fwapg | covered: `ORDER BY` the unique id, the all-NA stop, and `days_md5` |
| inputs | `wet_segment_parts()`, the live parts | covered (round 4's finding, closed): the bytes are named by `days_md5`; the opened set equals `parts`, which is verified against the manifest `built` names, before and after the read |
| recovery, temp_flow.R | `tf_inputs_read()` | covered: key, frame, code and id recomputed |
| temp_flow.R | `temp_flow_recover.txt` | covered: `tb_committed()`, `code:`, `inputs:`, last line `Recovery: PASS` |
| temp_flow.R | `scores_<frame>_<id>_<code10>.rds` | covered: the name; written after `tf_code_same()` |
| temp_flow.R | `temp_baseline/scores_<frame>.rds`, `temp_fill/validate_scores.rds` | accepted |
| recovery | `set.seed()`, `sample()`, `rnorm()` (main) | covered: the seed is in the script, which is in `code` |

uncovered reads: 0

## Numbers against the committed reports

I checked every number in the new research section, the CLAUDE.md paragraph and its bullets, issue325.md (its Outcome table and first lines) and issue328.md against temp_flow_20260717.txt, temp_flow_recover.txt and temp_flow_inputs_20260717.txt. Each matches:
- 133 stations and 780 station-years.
- 0.7 (125.3 against 126.0).
- "loses by 5.4 or more" on modelled flow (-8.3, -5.4 and -6.1). It also holds for routed and balance.
- The table rows.
- RMSE 1.30 → 1.12; "falls 6" (6.1).
- In sample: 101.4 against 116.8.
- 130.3 to 134.3, within 3 of 131.4 either side, and every one of them worse than 126.0.
- Lake outlets 155.2 against 125.9 (19 stations), and all three forms on measured flow are worse there.
- Regulated 140.3 against 133.3 (43 stations), and all three on measured flow are worse there.
- 97.5 on 889 years.
- 131.6 and 131.6, up to 1.5.
- Recovery: 30 stations, 23.0.
- 59 years; 5.3.
- Three rebuilt calibration gauges.
- "131.5 or worse" holds for every modelled input.
- Issue 328's "lost on modelled flow".
- "about 100 °C-days" (97.5).
- CLAUDE.md: gaps over 3 days, HYDAT 20260717, to 2025. No file in `tb_code_files` is touched.

One claim is wider than its row; see the finding.

## Findings

- **[severity: fragile]** research/station_temperature_fill.md, "What flow does do", the "By group" bullet. It says "where any glacier lies upstream, flow on measured flow helps (`a2s_8` 128.4 against `a2s_5`'s 135.7, 70 stations)". That holds for `a2s_7` (131.9) and `a2s_8` (128.4) only. `a2s_4` on measured flow at those 70 stations scores 142.6, which is worse than `a2s_5`'s 135.7 (data/checks/temp_flow_20260717.txt, the glacier breakdown, row `some`). The next sentence says flow hurts at lake outlets and on regulated rivers, and there it does for all three forms. Read beside it, the glacier sentence claims the same for all three, and the report contradicts that for one. Name the forms ("`a2s_7` and `a2s_8` on measured flow help"), or say "the forms with θ".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else. Round 4's fix checks exactly the parts the read opens, before and after the read, and it fails closed. The enumeration has no uncovered read.

index, diff and changed files read from file
