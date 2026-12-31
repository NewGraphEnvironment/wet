# Review round 1: the branch's diff (#406)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness",
  ""Public bucket" ≠ listable: GetObject vs ListBucket", "An assertion that matches an interpolated value cannot see the
  claim around it", "Test the cold/create path of idempotent code, not just the warm no-op", "Do not edit files a long test
  run is reading". The other headings: index line only.
- code-check-r.md: 20 headings read, the longest cut near their end: Postgres row order; a database driver's value; a value
  compared as `::text`; Rscript reads a script as it runs; regenerated binaries; `sort()` and `order()`; `c(name = x)`;
  `paste()` with a zero-length argument; duckdb and `icu`; `system2(stdout = TRUE)`; `on.exit()` at top level;
  `information_schema`; `identical()` on two reader results; `match()` and NA; cross-function consistency;
  `clusterApply()`; `tolerance` in testthat; `tryCatch(warning = )`; a URL handed to a reader; `ifelse()` with an all-NA
  test. The other 122: index line only.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "FWA main flow is not
  edge type 1000 alone", "A relation between FWA watershed codes is not a place". The rest: index line only.
- code-check-shell.md: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the
  uploader's part size, so try every size that gives its part count", "Git plumbing calls whose default answers a different
  question". The rest: index line only.
- index, diff and changed files read from file: the index and the diff in full; of `changed`, the files were read from the
  checkout instead, `R/wet_db_load.R`, `R/wet_catalog.R`, `R/wet_segment_monthly.R`, `scripts/segment_flow_check_lib.R` and
  the two scenario scripts, not every changed file whole.

## What each token covers

| token | computed from | read by the guarded code and not covered |
|---|---|---|
| `sp_code_files` (PUBLISH) | `git diff` of the listed files, build commit to HEAD; edits not committed are stopped by the clean-tree check above it | `DESCRIPTION` (wet's version, in the manifest and the receipt); installed crate, arrow and duckdb |
| tree digest | each part's key and md5, from the manifest | the manifest's own text (description, citation, provenance) and `receipt.json`: a manifest edited after the build publishes under the same report. The same in the sibling trees |
| report at HEAD | build commit, digest line, no `FAIL` | nothing further found; the clean-tree check covers the working copy |
| accumulation key | run, period, PCIC files' md5, polygons' md5, code md5, version | the depths in the file: the key is stored beside them, and no hash is taken of them. The writer and the check read the same file, so only the 73 gauges (three decimals) and the area check stand outside it. `sp_facts()` counts what the report states of a file, and the build never calls it |
| polygons' md5 | the database's polygons and pairs, read again | nothing found; not held in a trial |
| three input md5s | main-flow tree, lookup, segments in the case | the segments' own-line answer for those outside the case; held by the count against the scenario report |
| province run | the directory's basename | its contents. Wrong areas turn the depth check red, so it fails toward FAIL |
| gauge bundle's md5 | the file | nothing |
| released schema | the YAML at crate's tag, byte for byte | the installed `crt_schema_conform()`; not held in a trial |

The checks on the parts could each disagree with the writer: the segments, group, flow, area and `area_source` come from
other SQL and the province run, and the ensemble from the model parts in duckdb. What none of them sees is a kept
accumulation whose depths changed under an unchanged key (above).

A historical read or load gives what it gave before: `one` is `NULL`, the SQL is the same but for the source walk's two
columns, and the default-row rule is unchanged. The new `forcing` on a historical load meets the second finding.

## Findings

- **[severity: bug]** R/wet_segment_monthly.R:311-316 (`wet_segment_pg()`), with the comment written at the end of
  `wet_db_load()` in R/wet_db_load.R — the reader learns that a table holds a subset from the table's comment, and the comment
  names only the last scenario loaded. The historical table has one scenario; this tree's has two, so the comment of one
  pathway now answers for the other. Reproduced in a throwaway schema on the tests' made-up tree: load `rcp45` with
  `months = 0`, then `rcp85` whole, and read `rcp45`. The twelve months come back `NA` with no warning. The other order warns
  wrongly: `rcp45` whole, then `rcp85` with `forcing = "ensemble", groups = "SALR"`, and a complete `rcp45` read is said to be a
  subset. `<schema>.wet_load` already records `subset` per dataset and scenario, so the reader can take it from there. The
  help's "the table comment records it" is true of the last load only.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** R/wet_segment_monthly.R:334-341 (`by_groups`) — a load limited to watershed groups switches off the stop
  for a source that is not loaded, and the stop now also covers a forcing that is not loaded. So after
  `wet_db_load(..., scenario = "rcp85", forcing = "ensemble", groups = "SALR")`, reading `forcing = "CanESM2"`, or a model that does
  not exist (`"NOSUCH"`), returns 13 `NA` rows and the general subset warning, where the same read without `groups` in the load
  stops with "no rows for scenario ..., forcing ...". Reproduced. By the first finding, that `rcp85` load also switches the stop
  off for `rcp45`. The exemption is for a source with no segment in those groups, which cannot be so of a model here: every
  model has the same segments. The comment above it ("A subset of months, days or picks holds every source") does not
  mention `forcing`. The branch's test loads by `forcing` without `groups`, so it cannot reach this. A historical load with
  `forcing` and `groups` meets it too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** scripts/scenario_publish_lib.R:26-28 (`sp_source_description`, written into the published manifest) — it says
  the flow on a segment "on its watershed polygon's own line and above that polygon's outlet" is over the segment's own area
  from the main-flow tree. The rule is narrower: only where the polygon is coded further down the river than the segment
  (`sla_class()`'s `downstream`). In SALR, by a query on the local database, 4,707 segments on their polygon's own line lie above
  the lowest such segment of that polygon and still take the polygon's outlet area (`area_source` `polygon`); 32 of the group's
  8,957 on-line segments are in the case. So a reader is told that about half the group's flows stand on an area they do not.
  crate's schema and the historical tree's description both say "coded further down the river"; use those words. The text is
  in the manifest, and the lib is in `sp_code_files`, so the tree building now has to be built again after the fix.
  - **Rule:** code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's"

- **[severity: fragile]** scripts/scenario_publish.R:452 with :80 — any error reading the public manifest becomes `NULL`, and
  the tracked report then says "no published build at" its address. Once the tree is live, a build made while the network is
  down, or while the address answers 403, writes that false sentence into a committed report. Only a 404 says there is no
  build. (Found by reading; not run. The sibling publish scripts do the same.)
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** CLAUDE.md, the `scripts/scenario_publish.R` entry's last sentence — it says an edit to
  `R/wet_catalog.R`, `R/wet_segment_monthly.R` or `R/wet_db_load.R` stales the next upload of the air and catchment trees.
  `air_code_files` (scripts/air_publish_lib.R:29-34) does not list `R/wet_segment_monthly.R`; only the catchment tree's list does,
  as this move's own findings.md table has it.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing found

- `tests/testthat/test-scenario_publish_lib.R`: 90 expectations, none failed or skipped. The other test files were not run.
- The help pages made again by roxygen2 in a scratch copy are the committed ones.
- Row counts in the help and research: 51,987,052 a part, about 364 million a pathway, 727,818,728 in all, follow from
  999,751 segments, 13 rows, 4 periods and 7 forcings.
- Private text in the branch's added lines: searched for home paths, machine labels, network addresses, tunnels,
  credentials, e-mail addresses and private repositories' names. Nothing found.
