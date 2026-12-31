# Review round 2: the branch's diff (#406)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the H3 under "Mechanisms" (table rows skipped, long paragraphs cut near their end; "One fact
  derived twice" by its index line), and "Documentation Staleness", ""Public bucket" ≠ listable: GetObject vs ListBucket",
  "Test the cold/create path of idempotent code, not just the warm no-op", "An assertion that matches an interpolated value
  cannot see the claim around it", "Do not write to an artifact a human is testing on", "A preview flag is only safe if it
  previews". The other headings: index line only.
- code-check-r.md: 12 headings read, long ones cut near their end: a database driver's value; Rscript reads a script as it
  runs; Postgres row order; duckdb and `icu`; `paste()` with a zero-length argument; `c(name = x)`; `clusterApply()`;
  regenerated binaries; `on.exit()` at top level; a URL handed to a reader; `sort()` and `order()`; `system2(stdout = TRUE)`.
  The other 130: index line only.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "FWA main flow is not
  edge type 1000 alone", "A relation between FWA watershed codes is not a place". The rest: index line only.
- code-check-shell.md: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the
  uploader's part size, so try every size that gives its part count", "Git plumbing calls whose default answers a different
  question". The rest: index line only.
- index, diff and changed files read from file: the index and the diff in full; of `changed`, the files were read from the
  checkout instead (the supplied diff is the branch's as it stands): the three readers and the loader, the two scenario
  scripts and `scripts/segment_flow_check_lib.R`, not every changed file whole.

## Findings

- **[severity: bug]** R/wet_segment_monthly.R:115-124 (and man/wet_segment_monthly.Rd:145-157) — the help's worked example of
  a change reads segment 701001 in SALR, "one of the Fraser's segments". No segment of the Freshwater Atlas has that number:
  `fwa_stream_networks_sp` holds 0 rows for it. It is the tests' made-up segment. A segment that is not in a part reads as
  missing, so against the real tree every `year()` is `NA` and `median(change)` prints `NA`. This is the only worked example of
  the subtraction, and NEWS.md sends readers to it. Use a real one, such as 703668739, gauge 08JA015's in the bundle rule 5
  read, with its own watershed group.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** scripts/scenario_publish_lib.R:31 (`sp_source_description`, written into the published manifest) and
  NEWS.md:3 — "A change is a period less the same scenario and forcing's 1981-2010" follows straight on the sentence that makes
  `ensemble` the default, so it tells a reader to subtract the default's two rows. The help page (R/wet_segment_monthly.R:60-63)
  says those "are not that number", and crate's schema and research/pcic_scenarios.md both carry the caveat the manifest and
  NEWS lack. The difference is not a rounding: over the one-group trial's 6,232 segments (GUIC), 2070-2099 under RCP 8.5, the
  default's own difference has a median of +25.9 % of the year's flow where the median of the six models' changes is +28.7 %,
  and they are up to 7.2 points apart (RCP 4.5: +15.4 % against +17.4 %, and 7 segments of opposite sign). Add the schema's
  clause, "the ensemble's two medians subtracted are not the median of the models' changes". The lib is in `sp_code_files`, so
  the tree is built again after it. An earlier round changed this description once, in its sentence on area.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** scripts/scenario_publish.R:213-218 with :379-381 — the check that the database holds no schema
  `discharge_scenario` runs once, before the parts are written, and `load_check()` drops that schema with CASCADE hours later,
  whoever made it. A pathway a user loads meanwhile with `wet_db_load()` goes into that schema and is deleted; so is the load
  of a second build running beside this one, and two builds are planned. (Found by reading: the one test of `pg_namespace` is at
  line 214. Not run, as the schema is not to be touched.) Check again just before the load, and register the drop only after
  that check passes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/wet_segment_monthly.R:302-322 (`wet_load_subset()`, new in an earlier round) — the comment
  still answers for the wrong pathway wherever the record of loads does not. The fallback takes the comment's subset without
  looking at the scenario the comment names. Reproduced in a throwaway schema: `rcp45` with `months = 0`, then `rcp85` whole,
  then `wet_load` gone; `rcp45` reads 12 `NA` months and no warning, though the comment says "scenario rcp85 last loaded". The
  same path is taken by a role granted SELECT on the flow table and not on `wet_load` (the `has_table_privilege()` branch), so
  the comment above it, "it answers only for a table with no record", is not so. Use the comment only where it names
  this scenario, and otherwise say that what was loaded is not known. The branch's test drops `wet_load` and then reads only the
  pathway loaded last, so it cannot see this.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** R/wet_segment_monthly.R:352-358 (`by_groups`, changed in an earlier round) — `!grepl("forcing IN")`
  turns the exemption off for a historical load that named every forcing. Reproduced on the discharge fixture with a watershed
  group that has balance rows and no routed ones: loaded with `groups` alone, the default read gives the balance and `NA` for
  routed, as on origin/main; loaded with the same `groups` and `forcing = c("PNWNAmet", "climr")`, the same read stops with "no
  rows for scenario historical, source pcic_routed: load it with ...", though that source's part was loaded and holds no row
  there. A historical load that does not use the new argument is unaffected. `wet_load` can tell the two apart: it has a row for
  each part loaded, with `rows` 0 where the part had none in the groups.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/scenario_publish.R:81-85 with :461 (`live_read()`, changed in an earlier round) — the public
  address is read while the report is put together, after every part is written and checked. A dropped connection or a 5xx at
  that moment stops the run before `writeLines()`, so there is no report and no `manifest.json`, and the only way back is the
  whole build again, hours of it, for a line PUBLISH rewrites anyway. Read it before the parts are made, or write in the
  report that it could not be read and why, which is as true as a stop. (Found by reading; not run. The address answers 403
  today, which is handled.)
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** research/discharge_publish.md:195 — "It warns on a table whose comment records a subset load" is no
  longer what `wet_segment_monthly()` does: since an earlier round's fix it warns on what `wet_load` records for the scenario
  read, and a comment that records another scenario's subset gives no warning. The branch edits this file and left the sentence.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** R/wet_segment_monthly.R:127-134 with `wet_segment_run()` — asked of fwapg with the period a
  pathway needs, the read contradicts itself: `wet_segment_monthly(conn, id, from = "fwapg", scenario = "rcp45", period =
  "1981-2010")` stops with "`period` and `forcing` choose among a pathway's (rcp45, rcp85): scenario rcp45 takes neither".
  Reproduced. Without `period` it gives the right reason, "historical scenario only, not rcp45", which is the only form the test
  tries, and the comment in the code says fwapg's reader is the one that answers.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

## Checked, nothing found

- PUBLISH, traced step by step against `scripts/segment_traits.R` and `scripts/air_publish.R`: the same order (parts, receipt,
  manifest, stale keys deleted, the public tree read and verified, the report's line). A failure before the manifest leaves
  parts no reader is pointed to; one after it, the prefix not yet open among them, leaves the tree up and the report as
  committed. A rerun passes the clean-tree check, skips what is live once it can be read, and finishes. Deletion is held to the
  tree's own prefix. Read, not run.
- Historical reads and loads: the queries, the default-row rule and the recorded subset are origin/main's; the subset warning
  now comes from `wet_load`, written with the comment in one transaction, and says the same for that tree's one scenario.
- `test-wet_segment_monthly.R` (110 expectations) and `test-scenario_publish_lib.R` (87): none failed or skipped. The other test
  files were not run.
- Prose: the row counts (51,987,052 a part, about 364 million a pathway, 727,818,728 in all) follow from 999,751 segments; that
  count and the 69 watershed groups are in the running build's log; the three edge segments' groups and their being off
  their polygon's line are the database's; crate v0.29.0 holds the decision record named; CLAUDE.md's sentence on which trees an
  edit stales agrees with the two code lists.
- The descriptions of the parts, `area_source` and coverage agree with crate's schema and `scripts/scenario_output_lib.R`.
- Private text in the branch's added lines: searched for home paths, machine labels, network addresses, remote logins,
  credentials and e-mail addresses. Nothing found.
