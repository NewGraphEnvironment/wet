## Checklist read

- `index`: whole.
- code-check-python.md: in full (no Python in the diff).
- code-check-r.md: 31 headings of 138 (evidence blocks and very long lines cut), 107 not: `clusterApply()` returns `NULL`; A scalar helper called from `glue()`; `identical()` on two reader results; `system2(stdout = TRUE)`; Rscript reads a script as it runs; `file.info()` has no inode; `sort()` and `order()` collate; Postgres row order; `match()` treats NA; `data.frame()` recycles a scalar; A `pkg::` call in a test; `ifelse()` with an all-NA test; `stats::aggregate()`; duckdb and `icu`; `tryCatch(warning = )`; `unlist()` prefixes; Under `R CMD check`; `vapply(..., USE.NAMES = FALSE)`; `[[` on a named atomic vector; `paste()` with a zero-length argument; A database driver's value; A `skip_if_not()`; `tolerance` in testthat; Forked `mclapply()`; `load_all()` and the `Imports:` floor; A range total; A value compared as `::text`; `fs::file_move()`; `normalizePath()`; `c(name = x)`; `sprintf("%g", x)`.
- code-check-shell.md: 3 of 77 (An S3 multipart ETag; Git plumbing calls; `git diff a..b`), 74 not.
- code-check-spatial.md: 6 of 103 (GDAL reserves / PSOCK workers outlive; FWA lookup area; A relation between FWA watershed codes; FWA main flow; FWA `upstream_route_measure`; An ogr2ogr load's column order), 97 not.
- code-check.md: the prose of all 14 mechanisms, `|` rows skipped, and 8 further headings (Documentation Staleness; Do not edit files a long test run is reading; An ordered dispatch; Test the cold/create path; An assertion that matches an interpolated value; Process Visibility; Credentials; "Public bucket"), 17 not.

## Tokens: what each covers, and what the code it stands for reads

| token | computed from | the code it guards reads | not covered |
|---|---|---|---|
| `main-flow tree: md5` (segment report, daily report, BUILD, compare, receipt) | per segment of the network: the tree's source and `upstream_area_ha`, local and shared areas, the polygons given to it | `upstream_area_ha` | nothing of the tree |
| `lookup: md5` (same places) | per segment: `linear_feature_id` and the polygon's id | that, and `localcode_ltree`, `wscode_ltree` of segment and polygon, `blue_line_key`, `watershed_key` (the class and the own-line rule), `edge_type`, `stream_order` | every code and key the class is decided from (finding 4). BUILD and the compare restate the class, so a change between runs fails there, not at the token |
| `counted`: both md5s equal the count's | as above | the picks in the case, 20,497 / 33,314 / 22 | the fit's output and the routed table, which the picks are made on (finding 3), and the codes |
| province run key (directory name; in reports, manifest, receipt) | the run's inputs and code | `upstream/*.rds`: `upstream_area_m2`, `wscode`, now used for the ratio, the depth and the class in the tables and in their checks | the files' contents. The compare's report does not name the run its ratio comes from |
| `tree parts md5` / `live parts md5` | each part's key and md5 | parts; in the compare also the 247 fit files | the fit files and the receipt (finding 5); the report's own `tree fit and receipt md5` is not read |
| "committed" (`git status` over `R`, `scripts`, `data/checks`, and in BUILD `DESCRIPTION`, `inst/receipt`) | tracked files under those paths | also `data/wb/` (ignored) and installed packages | both. Not new here. The compare and the count check no clean tree and name no commit |
| "no code changed since `<commit>`", less `publish_own` | file names in `git diff` | the table scripts and what they source | nothing found: both libs the tables are made with are off the list, the check lib is on it and neither table script reads it |
| `scoring code` md5 | the scoring scripts | `fits.rds`, `shape_daily.rds`, `output/` | the files' contents. Not new here |
| routed and routed-days fingerprints | rows, segments, rounded totals | the routed table, sub-basin days, weights | `subid` and `upstream_subids` of the weights, and which row holds which value. Not new here |
| none | | `scripts/segment_group.R` reads the class, tree and lookup from the database and holds none of them to the published build's md5s | tree, lookup and codes: another database's tree shows only as unexplained parity differences |

## Findings

- **[severity: bug]** scripts/segment_daily_output.R:328-341 — `build_code()` is never sent to the workers. The function given to `clusterApplyLB()` is a wrapper, `function(code) { r <- build_code(code); ... }`. It and `build_code` both live in the global environment, which a PSOCK worker does not receive, and the `clusterExport()` list above holds twelve names without `build_code`. Every drainage stops with `could not find function "build_code"`, after the script has deleted the old `segment_daily/` (line 70) and read the database. Reproduced with the same shape on two workers: `2 nodes produced errors; first error: could not find function "build_code"`. The second loop is safe, since `build_group` is passed itself. `codetools::findGlobals()` over `build_code`, `build_group`, `write_day` and `check_day` finds no other name missing on the workers. Remedy: add `"build_code"` to the export. The daily half of the build now running will stop here; the monthly table is not staled by the fix, because the daily script is excluded from its guard.
  - **Rule:** none

- **[severity: bug]** R/wet_segment_monthly.R:36-39 (and man/wet_segment_monthly.Rd) — three statements a reader would be misled by, checked over the rows:
  1. "`runoff_mm` and `coverage`, which are the polygon's on every row". True of the balance's rows only. On every routed row `coverage` is NA, and routed `runoff_mm` is routed PCIC's own flow spread over the polygon's area, not the polygon's depth, and NA off the polygon's own line (72,242 segments).
  2. "The default source is chosen on the two flows at the polygon's outlet". The sentence before it excepts a segment that holds one of PCIC's outlets; this one does not. On those (715 in the case, counted in the database) the routed flow compared is not the one at the polygon's outlet. What is true of all is that routed PCIC's published flow is compared with the balance's flow at the polygon's outlet, which is how crate 0.28.0's `pick` note says it.
  3. "The published rows carry three more columns, which this function does not return". They carry five: `watershed_group_code` and `period` as well.
  The second is repeated without the exception at scripts/segment_output.R:35-36, 167 and 305, scripts/segment_group.R:425, and scripts/segment_lut_area.R:409-411 and 444-446, whose report also says routed PCIC's rows "are the ones at the polygon's outlet". The tracked data/checks/segment_output_20260717.txt says the routed rows "stand there"; the script's line has since been reworded, so the rebuild replaces that one.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_output.R:237-243 — the hard stop on 20,497 / 33,314 / 22 is armed by the tree's and the lookup's md5s alone, but the three numbers are picks, made by `wet_source_pick()` on the fit's flow and the routed table. The next refit, HYDAT release or fwapg rebuild (#387 waits on one) on the same tree and lookup moves them, and the script then stops after writing every table and before its report, with a message that blames the count. Only their sum, 53,833, follows from the tree, lookup and codes. Remedy: hold the sum under these two md5s, and the split only when the routed fingerprint, province run and fit are the count's too.
  - **Rule:** code-check.md, "A proxy is not the property"

- **[severity: fragile]** inst/receipt/discharge_fwa_v1.yaml:12-16, scripts/discharge_publish.R:319-325 — the receipt's `lookup` and `mainflow_tree` are to name what decides which rows are scaled, but the class also rests on the segment's and the polygon's local and watershed codes and the two line keys, which neither md5 reads (`sla_lut_sql` hashes ids only). Two databases with the same ids and tree areas and another local code scale different segments under one `recipe_id`. BUILD's restated rule catches a change between the tables and the BUILD, not a difference between two builds. Remedy: hash the class's inputs, or the class itself, beside the lookup, or say in the declaration what the md5 leaves out.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a stamp's coverage is derived from what the code reads)

- **[severity: fragile]** scripts/segment_flow_compare.R:57-64, 164-171 — "the fit files are byte for byte the earlier ones" compares the new manifest's md5s with the set-aside manifest's, and nothing ties the latter to the earlier build. `tree()` holds only `wet_catalog_digest()` of the parts, which excludes `fit/` and the receipt; `wet_catalog_verify()` then holds the files to that same manifest. A set-aside copy with other fit files and a matching manifest passes as "the earlier ones". The report at 5b45fbe6 already carries `tree fit and receipt md5`; hold both trees to that line too.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_flow_check_lib.R:158-178 (`sfc_compare()`), used by scripts/segment_flow_compare.R — a repeated row is not a fault. The FULL JOIN pairs each copy with the one earlier row, so all four fault counts stay 0. Probe: an earlier part of 2 rows against a new one with both rows doubled gives `rows 4, one_side 0, other 0, flow 0, mark 0`. The script then reports every row accounted for. `rows` is printed but never compared with the manifests' `rows`. BUILD refuses duplicates in the parts it reads, but this script is offered as the separate proof that nothing else moved. Remedy: hold `rows` for each pair to both manifests' counts, or count repeated keys as a fault.
  - **Rule:** code-check.md, "A guard that fails toward pass"

- **[severity: fragile]** scripts/segment_flow_compare.R:172-181 — two checks cannot fail in the part their name claims.
  1. "... and routed PCIC's left alone": for `pcic_routed`, `sfc_compare()` sets `k` to `case AND false`, so `scaled` and `moved` are 0 whatever the rows hold. Probe: routed rows in the case with flow halved and marked `mainflow_tree` still give `scaled 0, moved 0`. The `flow` and `mark` checks do see it (2 and 2), so nothing escapes, but this line is no evidence for routed rows.
  2. Under `WET_SFC_TABLE=1`, `n` is made from `o` by `transform()`, so "every part has its twin in the other build" compares the earlier list with itself: a drainage or source only the new table holds is never read, and the check passes. That is the rehearsal's one check of the set of files.
  Remedy: count `moved` as any changed flow, and list the table's own files and sources for `n`.
  - **Rule:** code-check.md, "Restore the bug and prove the guard fires" (operands derived from each other)

- **[severity: fragile]** scripts/segment_lut_area.R:300-309, 384-386 — "the balance's flow is its polygon's on every segment" walks the published balance rows only (`kb <- match(q_b$id, x$id)`), so a segment whose balance row is missing is not seen. Probe on the script's own lines: with two of four balance rows removed, the check passes. In the case the pick check catches some lost rows; outside it nothing does. It also reads `month = 0` of the monthly table alone, while the check's name, the `area_source` check's name and the header (lines 17-19) speak of the published flow and "every other" row: months 1-12 and the daily table are not read. Remedy: compare the ids with every segment whose polygon has a published flow, and say "mean annual".
  - **Rule:** code-check.md, "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** scripts/segment_flow_check_lib.R:1-4 — says the lib is used by scripts/segment_lut_area.R. That script does not source it (only scripts/discharge_publish.R and scripts/segment_flow_compare.R do), though "Decided at the gate" says the count does. The count takes its class from `sla_class()` and its pick from `wet_source_pick()`, the functions the tables are made with, so its checks of the mark and the pick are not independent of the build, and a reader of this header would think they are. Correct the header, or source the lib and use `sfc_rule()` and `sfc_routed_default()` there.
  - **Rule:** code-check.md, "Verification that reads its own output"

## Checked and found sound

- Results against order: `[order(by_size)]`, `match(codes_seg, codes_run)` and `match(groups_day, groups_run)` each put results back in the right order. The tallies that used `<<-` are returned and summed, with the largest and smallest taken as such. `check_day()`'s inner `vc_add()` writes to its own frame.
- Lazy arguments: `pg`, `own_line_sql`, `workers` and `sql` are all evaluated before a worker closure is sent. No open connection is used on a worker that did not open it.
- `check_day()` predicts the daily shape for a group's watersheds where the build predicts a drainage's. `wet_donor_mean()` works row by row with no matrix product, so the subset cannot move a bit and tolerance 0 stands.
- No check of origin/main's scripts/discharge_publish.R was lost. The lookup's duplicate test is in `sfc_rule()`; the value checks that decide the build are held to a row count from the tally, so an empty side fails.
- NA: a missing mark, flow, ratio or class is counted as a fault or refused in both libs.
- The C-order text comparison and the ltree one agree on all 48,191 segments of two groups.
- No security issue: the connection reads `WET_PG*` as before, and the diff adds no host, path or credential.

Not run: any script under scripts/, the test suite, and any worker loop on real data. No test drives a worker path, which is why the first finding passes the suite.

index, diff and changed files read from file (the changed scripts partly from the clean checkout at the same commit)
