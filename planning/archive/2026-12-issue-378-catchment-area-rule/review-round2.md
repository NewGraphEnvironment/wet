# Code review, round 2 (#378)

## Checklist read

- index: the headings and first sentences, read mostly from the project instructions' copy of the same index; Python skipped (no Python in the diff)
- code-check.md: the prose of the 14 H3 under "## Mechanisms", each cut at about 28 lines, table rows skipped; the other H3 by heading only
- code-check-r.md: in part (cut at about 22 lines each): Postgres row order; a value compared as `::text`; `tolerance` is relative; verify a float-formatting fix; a database driver's value; duckdb and `icu`; under `R CMD check`. The rest by heading only
- code-check-spatial.md: the FWA sections (route measure, main flow edge types, lookup area, codes are not a place); the rest by heading only
- code-check-shell.md: by heading only (no shell in the diff)
- index, diff and changed files read from file

## What was run

- **The compare script, whole, in a scratch clone:** the set-aside parts against a copy of them given the rule's area and `area_source`, the case taken from the database by a query of its own, the copy's digest committed in the clone's report. It finishes without a failed check and writes: 4,907,441 segments compared; `polygon` 4,484,391, `mainflow_tree` 53,833, none 369,217; no other column and no row outside the case differing; 52,280 `own` and 1,553 `partial`; the size table, both directions and the quartiles equal the 2026-12-22 count's; the Bulkley's five at 1,056.04 and 881.67 km2. This shows the script runs and agrees with the count, not that the running build is right. Its failing arms were exercised only by the unit tests, in memory.
- **The count script:** its output before the upload read against the tracked report line by line. Only wording, the new header line and the new check differ. The 53,582 segments the check names are the case's 53,833 less 251 whose two areas agree within 1e-12, counted apart (201 of them exactly equal). Not rerun, nor its planted break, to keep load off the database.
- **Round 1's token table:** its rows hold. The changed gate, `case_same_inputs`, now needs both md5s; the lookup md5 made again over the 246 groups is `1b725daa5a92306c20615d4275861e60`, the value written in the script. The count script now prints that md5 from the same query and roll-up.
- **`trait_equal()`:** read, and its tests run: finite against infinite is now unequal in all three arms. NA handling is unchanged.
- **PUBLISH path:** read only. The code list holds the rule's lib and `R/wet_source_pick.R`; the test that derives the list passes.
- **Tests:** segment_traits_lib 159, segment_area_compare_lib 29, segment_lut_area_lib 31, wet_segment_traits 34, air_publish_lib 39, publish_own 71 assertions; no failure, error or skip.
- **Changed numbers in the help, research files, CLAUDE.md and NEWS.md:** walked to the count report or findings.md. The 15 areas under 0.001 km2 in the case and the 377 elsewhere were counted again, and 377 holds over the whole network, not only the tree. The version rule in `research/discharge_publish.md` matches crate 0.27.0's note.

Not a finding: the header and status lines of `research/catchment_traits_segments.md` still describe the build before; Phase 6 lists them.

## Findings

- **[severity: fragile]** R/wet_db_load.R:26-27 (and man/wet_db_load.Rd): "A table loaded before a column was added to the dataset is refused, and is dropped and loaded again" reads as if `wet_db_load()` drops the table. It does not: it stops and leaves the table as it was, which the new test asserts, and the caller has to drop it. A reader could expect an automatic reload, or fear that a load destroys a table. Say "is refused: drop it and load again". The file is in `trait_code_files`, so changing it after the build's commit makes the upload refuse the tree: either fix it before the pair of builds that will be published, or leave it for the next build. The error message itself is right.
  - **Rule:** none
- **[severity: fragile]** research/catchment_traits_segments.md, "What the checks prove, and what they do not": the lead-in says of every bullet "Each was run again on a copy with one mutation and turned red there (the table is in the archive's findings)". The new bullet, "The area is the rule's", now falls under that sentence, but its mutation on the province's parts is still an unticked Phase 4 item, and the mutation table in #270's archive has no row for it. The station and shared-polygon checks have changed since that table too. The sentence is false until the mutations run, and its pointer stays wrong after. Once they have run, name this issue's archive for these; if they do not run, except them. While there: the point bullet says the new count "runs at the tree's next build", which is this build.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Neither finding hits a sentence or function an earlier round changed. No bug in code and no security issue found. Private-text check of the added lines outside `planning/` (home paths, host names, ports, tunnels, local env files, credentials): the only hit is an existing environment-variable default for a local database, repeated in a build script's connection helper.
