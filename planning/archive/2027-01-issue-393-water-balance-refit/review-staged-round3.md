# Review of the branch's diff since 137987c4, round 3

Read at e0ba2c55. A later commit edited `tests/testthat/test-wb_gauge_area.R` while this ran; that edit is not reviewed.

## Checklist read

- `code-check-python.md`: not read. The diff has no Python.
- `code-check-shell.md`: headings only, none of its 79 sections. The diff has no shell script.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" (first 40 lines), "Do not edit files a long test run is reading". 22 headings not read.
- `code-check-r.md`: 19 headings, long ones cut at 40 to 80 lines and long lines cut: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Regenerated binaries churn git even when nothing changed", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "A database driver's value is not a base R type — and it fails twice", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "`identical()` on two reader results tests the reader, not the file", "Tests that silently do not run", "A testthat helper file cannot call a function defined in `setup.R` under `devtools::test()`", "A `skip_if_not()` skips only its own `test_that()` block", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`paste()` with a zero-length argument returns length ONE, not zero", "`on.exit()` at a script's top level never fires", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", and "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". The rest not read.
- `code-check-spatial.md`: 6 headings (long lines cut): "Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A name is not a key: `GNIS_NAME` matches features all over BC". The rest not read.
- Limits: of the index, the headings were read, not every first sentence. The diff was read in full. Of the changed files, the sweep script, the snap function, the trial function and the fit library's first half were read around their hunks; the others in the diff only.

With those limits: index, diff and changed files read from file.

## The mechanism, more exactly

A guard proves that a thing agrees with itself, or with a name it carries, and the text beside it says the thing is *the* one meant ("published", "back as it was", "no such table"). What was missing each time was a second record, made elsewhere, that says which one is meant. Round 2 supplied it for one of the two scripts that take a "published" directory; finding 1 is the other. Finding 2 is the same shape in prose: a search by name read as absence.

## Findings

- **[severity: fragile]** scripts/wb_gauge_area_compare.R:34-42 and 90: the "published" column is whatever run directory the argument names.
  - The checks are that the fit and its scores agree with each other, that its scoring md5 is not the current one, and that AET, pooled variant and gate equal the remade fit's. None says it is the published run. The report then heads the column "published".
  - Measured: five older run directories on disk hold a fit of this release where the script looks for one. All five hold AET `cfu`, variant `none`, adjustment kept, and a fit and scores of one md5. None can have the current scoring md5, since `scripts/wb_cv_lib.R`, which it hashes, changed on this branch. So all five meet every check on this argument, among them run `768876badf`, the fit before zone-line blending. Its scoring md5 is the published fit's (`df3280b5…`), so that md5 cannot tell the two apart; only the run can. The script itself was not run on them.
  - Why it matters: with the wrong directory the first two columns part by the blending, and the report gives moved snaps as the reason. The plan passes the shipped run by hand, and that older run is kept beside it.
  - This is round 2's second finding in the sibling script. Round 2 listed it in its table as printed but not checked. `data/checks/discharge_publish_20260717.txt`, line 12, names the published fit's run and scoring md5, so holding the argument to that line closes it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** research/station_snap.md:41 (and planning/active/findings.md:195): "this database ... has no hydrosheds or NHD table" is false.
  - Measured: both tables the old function reads, `hydrosheds.hybas_lev12_v1c` and `usgs.wbdhu12`, exist, with 0 rows each. A search for the words "hydroshed" and "nhd" in table names misses them.
  - Why it matters: the conclusion (no area changes here) holds, but the reason given is wrong. On a database where those tables are filled the old branch adds area. With the tables truly absent, the old function would be expected to raise an error rather than return the same area (read, not run). "Holds both tables empty" is the measured fact.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** research/station_snap.md:41: "None of the 29 picked positions with an upstream border crossing" counts 487 stations, while line 33's "482 that came back" counts all 490.
  - Measured: of the three stations the committed run left out, 07GC001's position on its snapped segment has an upstream crossing (`AB_120`); 08BB001's and 08KH006's have none. So the number over 490 is 30. 07GC001's area is the same both ways by the separate probe in findings.md, so "none" still holds.
  - The run now going should print 30. Line 41 then disagrees with the report it cites unless it is changed with it.
  - This is the position fix (new, unreviewed until now) reaching a sentence written from the run before it.
  - **Rule:** code-check.md "Written data outlives the fix"

## Guards in the diff

| place | computed from | taken to stand for | verdict |
|---|---|---|---|
| **scripts/wb_gauge_area_compare.R** | | | |
| `fit_read()`, fit and scores one md5 | the directory's own two files | the scores are the fit's | holds for that; says nothing of which run |
| now's md5 against the current scoring md5 | code, stations file, decisions | the remade fit is current | holds |
| pub's md5 not the current one; same AET, variant, gate | the directory's own fit | "the published fit" | **does not hold: finding 1** |
| `new` (the other release's fit) | self-agreement only | the fit acceptance scored | not checked; it feeds one row, "also in HYDAT ...". The plan runs the acceptance, which checks it, just before |
| stored station order against `cal` | two independent makers | one set of gauges | holds |
| the fit made again against stored scores, 1e-12 | a recomputation | the route is the stored one | holds |
| "the snap being on another polygon" | a change in observed depth | the cause of the change | a stated cause, not checked. Wrong if the run differs too (finding 1); a move between polygons of equal area would not show |
| **scripts/wb_release_changes.R and its lib** | | | |
| release is the shipped one; clean tree | the pin; git status of R, scripts, DESCRIPTION | the new fit is the shipped one | holds. The tracked reports it reads are taken from the working tree, not from HEAD |
| manifest id, scoring md5 differs, release differs | the copy's manifest | not the new fit's own tree | holds |
| `wrc_published()`, parts' digest | the copy's manifest against the published release's publish report | the copy is the live build | holds. The live manifest read today gives the report's digest, and is accepted |
| `wrc_published()`, province run | the copy's manifest against the old output report | the rivers' "published" column is that build's | holds for the run. Two fits on one run would pass; the output report names no scoring md5 |
| part md5s | bytes on disk against the manifest | the rows read are the live ones | holds, for the two monthly datasets it reads |
| the new release's output report | its file name | the rivers' "new" column is this fit's | not checked against the run in use. Holds by the chain in one checkout, since `scripts/wb_output.R` writes the tables and the report together. Holding its run line to the run directory's name would close it |
| `new_files()` non-empty | file listing | the new tables are there | presence only; the chain deletes older tables (round 2) |
| duplicates, missing ids, unknown sources, no overlap | the rows | pairing is sound | holds |
| river rows parse | the report's own text | station and ratio | holds; a row dropped from one report shows as "-" |
| **scripts/station_snap_sweep.R** | | | |
| the commit variable's pattern | its spelling | the files are from that commit | not checked by the script, and the report says "from". Checked here: all three files equal the fork's at 7e4327b, byte for byte |
| migration md5s | the copies the trials run | what ran | holds |
| `refill`, all-refill stop | the word TRUNCATE | the file empties a table | holds for the three files; another way of rewriting a table would be tried with the functions, and still rolled back |
| the refilled table's name | the text after TRUNCATE | the table compared | holds; anything else stops |
| `breaks_ties()` before and under the trial | the text of the ORDER BY | how ties are settled | under the trial it holds. Before it, a tie-break worded otherwise would be taken as "none"; the test helper asks the function instead. This database reads 13 of 25, so not the case here |
| `reads_exbc()` | one word in the function's text | the old branch is read | holds for the two versions there are |
| `fun_defs()` equal after the rollback | md5 of the definitions, by signature | the functions are back | holds for the two names, the only ones the three files replace |
| `back_same` | every row: name, stream, group, order, parts, geometry md5 | the table is back | holds, and can fail: 11,666 rows differ under the trial. The id column is not read, and a rollback does not rewind the sequence behind it (read, not probed; no wet code uses the table) |
| duplicate names in the refilled table | the pairing key | rows pair one to one | holds |
| one row and a measure for an off-candidate snap | the segment table | the station's position | holds; the same expression as `vm_catchments()`; one point found at each of the three |
| filter on the snapped segment, was the candidate's stream | the snap itself | every snapped station is counted | holds; this is the fix for the 487 |
| transaction-aborted check | error text | no call failed for another's error | holds; the new query is outside a savepoint, so an error there stops the run |
| before run against the stations file | the file at the release's path | the database did not move | now also shows wet's own changed snap (7 rows). The file is named by path, not md5, and the plan rewrites it |
| the station sets of the two runs | both snaps | the rows line up | holds |
| **scripts/wb_station_area_lib.R, scripts/wb_stations.R** | | | |
| `sta_has_tree()` | the table's name | the tree can be read | presence only; an empty tree stops later, at the first gauge in the case |
| segment read once, all read, same polygon, area above zero | the query against the snap | the class and area are the snapped segment's | holds |
| `sta_tree_md5()` | segment ids and tree areas | the tree the areas came from | as worded in the report, holds; codes and lookup are not in it (round 2) |
| `sta_snap_md5()` | one function's definition | the snap function | as worded, holds; recorded only |
| **scripts/wb_cv_lib.R, `gauge_area()`** | | | |
| columns present | names | the file was made since #389 | holds |
| source and area agree, row by row | the file's own two columns | each gauge has the right area | proves agreement, not the area; the area is checked where it is made, and the scores hash the file |
| **scripts/pcic_routed_compare.R** | | | |
| pick made over the polygon's area, no missing pick | `polygon_area_m2` | the segment table's pick | holds |
| **scripts/discharge_publish_own.R** | a list by hand | no table reads these files | read against round 2's result only; the test that traces it was not run |
| **tests** | | | |
| 25 joints read; upper at all | the function's answers | the tie-break is there | holds; 13 of 25 on the database as it stands. A database without that river stops instead of skipping |
| `fwapg_reads_exbc()`, the skip and the gate | one word in the function's text | the other migration is missing | holds for the two versions; a comment holding the word would skip the 08LB050 test, or fail the gate where the database is said to be current |
| live-build test's digest half | read from the report and compared with the same report | the report names a live build | proves the line parses and is the only one, which is what its title says. The run half is a literal |
| planted cases for `wrc_published()` | literals | refusals fire | hold |

## Checked and holding

- The rewritten tie-break sections of `research/station_snap.md`, against the saved sweep and the committed report: 490 stations, one snap moved; every other row of the snap table identical before and after; 114 and 110 of 2,304; the four mended candidates are all ties; none of the 110 is on a segment its station, or any station, is snapped to; 76 ties at 64 stations, 36 to the other segment, 3 on a picked stream (07GC001's tie is on another stream, so the position fix keeps 3); 479 catchments unchanged, and three more by the separate probe, 482; the six that fail, their sets, acceptance and areas; 2,053 polygons in 40 groups; 11,681 rows and the line parts. Only the two statements in the findings do not hold.
- "Merged lines" for the refilled table leaves out that the migration also simplifies and smooths them. No file under `R/`, `scripts/`, `data-raw/`, `tests/` or `vignettes/` reads the table but the sweep, so nothing in wet turns on it.
- The position fix: types, the point's coordinates and the measure's expression are right; 07GC001, 08BB001 and 08KH006 each give one point.
- `tests/testthat/test-wb_gauge_area.R` (as edited after e0ba2c55) and `tests/testthat/test-wb_release_changes_lib.R`: 5 blocks each, 0 failed, 0 errors, 0 skipped.
- The database was read only; no trial was started and no lock asked for.
- Private text: the added lines of the diff were read for host names, home-directory paths, network addresses and ports, credentials and private repositories. None found.
