# Review round 5: what round 4's fixes and the row-group repair changed, by enumeration (#406)

## Checklist read

- code-check.md: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading", "Test the
  cold/create path of idempotent code, not just the warm no-op", "“Public bucket” ≠ listable: GetObject vs ListBucket". The
  other 20 headings: index line only.
- code-check-r.md, 14 of 142: "Regenerated binaries churn git even when nothing changed"; "Tests that silently do not run"; "A
  `skip_if_not()` skips only its own `test_that()` block"; "Cross-function consistency for label/string normalization"; "`$` on a
  list partial-matches, so a longer sibling key answers for a missing one"; "arrow in R: grouped slice needs the duckdb bridge,
  and `col_select` is tidy-evaluated"; "open_dataset(unify_schemas = TRUE) requires aligned types"; "`paste()` with a zero-length
  argument returns length ONE, not zero"; "`identical()` on two reader results tests the reader, not the file"; "Under `R CMD
  check`, tests run from a temp dir against the INSTALLED package"; "`sort()` and `order()` collate by `LC_COLLATE`, so a
  canonical form is locale-dependent"; "`data.frame()` recycles a scalar against a zero-length column"; "Rscript reads a script as
  it runs, so never edit a script while a run of it is in flight"; "A `pkg::` call in a test passes `devtools::test()` and fails
  `R CMD check` if `pkg` is undeclared". The other 128: index line only.
- code-check-spatial.md (103), code-check-shell.md (79) and code-check-python.md (11): index line only; the delta uses none of
  their tools.
- index, diff and changed files read from file: the index and the delta in full; the diff for the parts named below, read as the
  changed files stand at 07cd1c62.

## Findings

- **[severity: fragile]** R/wet_segment_monthly.R:403-406 — the new test asks whether the dataset is in the catalogue, and a catalogue
  with no rows holds none, so a scenario catalogue filtered to nothing is told it is the wrong tree. Reproduced on the made-up tree:
  `wet_segment_monthly(NULL, 701001, scenario = "rcp45", period = "1981-2010", catalog = trees[trees$forcing == "CanESM-2", ])` (a
  mistyped model) stops with "scenario rcp45 is in the tree discharge_scenario/fwa/v1, and the catalog is
  discharge_scenario/fwa/v1: give wet_catalog(tree = "discharge_scenario")", which is what was given. At 01cc8fc6 the same call
  said "the catalog has no parts for discharge_scenario/fwa/v1/segment_monthly rcp45; it has: ". Through `subset()` it now reads
  "the catalog is of : give ...". Nothing is read wrongly; the message sends the reader to fix the wrong thing. This hits round 4's
  fix. `if (!is.null(one) && nrow(catalog) && !dataset %in% catalog$dataset)` lets the next check answer; tried in a scratch copy,
  every empty catalogue then gives "has no parts" and the other rows of enumeration A keep their answers. The file is in
  `sp_code_files`: change it before the builds that count.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** tests/testthat/test-scenario_publish_lib.R:306-308 — the new test calls `sp_made_tree()` without
  `skip_no_schema()`, which the four other tests that write parts call first. Where crate has no scenario schema (or arrow or crate
  is missing, both suggested packages) those four skip and this one stops with an error. Reproduced with a stand-in crate that holds
  no schema: 4 skipped, 1 error, the error this test's. With the installed crate it passes. Add the line after `test_that(`.
  - **Rule:** code-check-r.md "A `skip_if_not()` skips only its own `test_that()` block"

- **[severity: fragile]** R/wet_catalog.R:4-5 and 15-18, and the same in man/wet_catalog.Rd — the help is right in neither state.
  Until the upload the address it now gives answers HTTP 403, for the file and for `wet_catalog(tree = "discharge_scenario")`, and
  the sentence that said the tree was not published is gone; the plan's rule (planning/active/task_plan.md:59) is that the help says
  so until the tree is live, and its "Owed at the end" allows a merge with no upload. After the upload "wet publishes three trees,
  read anonymously over HTTPS and named here by `tree`" is false, there being four, so planning/active/progress.md:182's "it needs no
  change after the upload" is false too. The file is in `sp_code_files` and in both other trees' lists, so an edit after the
  upload refuses the next PUBLISH of this tree until a rebuild. Words true in both states: "four trees are named here by `tree`,
  each at the address given", the scenario tree the list's fourth item with its option, and "not uploaded yet" left to NEWS.md.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing found

- **The repaired check is right:** enumeration B. The 14 parts of the first full build, by their footers: 82 row groups each, every
  one of a single watershed group, 69 groups in order, 11 of them split (ten in 2, SETN in 4), none over 1,048,576 rows. That is
  what `sp_check_part()` works out. The full-size run of the check over one part, not mine, ended while this was written: its log says differing 0.
- **Tests,** one file at a time, none failed or skipped: `test-scenario_publish_lib.R` 96, `test-wet_segment_monthly.R` 114,
  `test-wet_catalog.R` 118. No throwaway schema is left in the database, nor `discharge_scenario`.
- **The help pages,** made again by roxygen2 in a scratch copy, are the 64 committed ones byte for byte.
- **Private text** in the commit's added lines, the planning files' among them: searched for home paths, machine labels, network
  addresses, remote logins, credentials, e-mail addresses and private repositories' names. Nothing found.
- **Notes, not findings.** `wet_air_daily()` (R/wet_air_daily.R:65) and `wet_segment_traits()` (R/wet_segment_traits.R:84) still know
  their tree by the `id` attribute alone, and refuse their own catalogue after `subset()` with "the catalog is , not the air tree
  ...". They are as on the default branch, untouched here; both files are in the trees' code lists. planning/active/findings.md:242
  says "one row group a watershed group", a design note that progress.md corrects.

## Enumeration A

Round 4's two findings: 2 rows; the other uses of `id`: 9 rows; the reader's catalogues: 49 cells.

| # | asked | what the fix does | complete | anything wrong introduced |
|---|---|---|---|---|
| 1, "The historical tree's reads are unchanged" | say it as NEWS does, or drop it | rewritten in NEWS's words | yes. The fact's copies are NEWS.md:3, research/discharge_publish.md:195 and research/pcic_scenarios.md:128; no other in R/, man/, README, CLAUDE.md, research/ or the vignettes | no: the sentence is true (C) |
| 2, the reader and `subset()` | ask by the dataset, name what the catalogue has | as asked, with a test that stops at 01cc8fc6 | the reader yes | the message for a catalogue with no rows (the first finding) |

| where `attr(, "id")` is used | after `subset()` | |
|---|---|---|
| R/wet_segment_monthly.R:405 | only in a message, with a fallback | right |
| R/wet_db_load.R:215 | one of two ways to know the tree | right (round 4) |
| R/wet_air_daily.R:65-66, R/wet_segment_traits.R:84-85 | refuses a good catalogue, message blank | the note above; not this branch's |
| scripts/segment_depth.R:107, scripts/segment_group.R:150, scripts/wb_run_published.R:81 and 195 | whole catalogues only | not reached |
| tests: test-wet_catalog.R, test-wet_db_load.R, test-wet_segment_monthly.R | read or set it on purpose | right |

The reader, no database, each cell run here and at 01cc8fc6. "No row" is a catalogue filtered to nothing.

| catalogue | asked | whole | `subset()` | `[ ]` | no row, `subset()` | no row, `[ ]` |
|---|---|---|---|---|---|---|
| scenario | rcp45 | 13 values | 13 values (stopped before) | 13 values | stops, "is of :" **wrong** | stops, "wrong tree" **wrong; was right** |
| historical | rcp45 | stops, names the tree | stops, names its three datasets (was blank) | stops, names the tree | stops, "is of :" | stops, names the tree |
| air | rcp45 | stops, names the tree | stops, names its two datasets (was blank) | stops, names the tree | stops, "is of :" | stops, names the tree |
| catchment | rcp45 | stops, names the tree | stops, names its dataset (was blank) | stops, names the tree | stops, "is of :" | stops, names the tree |
| scenario | historical | stops, lists what it has | the same | the same | stops, "it has: " | the same |
| historical | historical | 13 values | 13 values | 13 values | stops, "it has: " | the same |
| air | historical | stops, lists what it has | the same | the same | stops, "it has: " | the same |
| catchment | historical | stops, lists what it has | the same | the same | stops, "it has: " | the same |

The 20 historical cells are the same as at 01cc8fc6.

| part of the scenario tree, asked for rcp45 | `subset()` | `[ ]` |
|---|---|---|
| rcp85 alone | stops, "no parts for ... rcp45; it has: ... rcp85" | the same |
| CanESM2 alone, no forcing named | stops, "no ... parts for forcing ensemble; it has CanESM2" | the same |
| CanESM2 alone, named | 13 values | 13 values |
| a mistyped model | (no row, above) | stops, "wrong tree" **wrong; was right** |

Scenario and historical rows bound in one catalogue: 13 values for each scenario (rcp45 stopped before).

## Enumeration B

**The cap.** arrow 25.0.1, one integer column, the writer the script uses. Asked for a chunk of all the rows, of the smaller of the
rows and the cap, and of 1e9: the same bytes each time, so the parts do not change.

| rows | row groups | largest | `ceiling(rows / cap)` |
|---|---|---|---|
| 1,048,575 | 1 | 1,048,575 | 1 |
| 1,048,576 | 1 | 1,048,576 | 1 |
| 1,048,577 | 2 | 1,048,576 | 2 |
| 2,097,152 | 2 | 1,048,576 | 2 |
| 2,097,153 | 3 | 1,048,576 | 3 |
| 3,145,735 | 4 | 1,048,576 | 4 |

**Right parts: 52,** all pass. Three watershed groups; the first, the middle, the last or all three with 4 segments (208 rows), the others
with one (52 rows); caps 300 and 209 (below), 208 (at), 207 (one row above), 105, 104, 103, 70, 53, 52, 51, 13 and 1 (up to 208 row
groups a group). In each: every row group holds one watershed group, their number is the check's, no check differs, the counts
compared are those of the same part unsplit, and so are the rows, in order.

**Wrong parts: 69,** 23 shapes with the split group (208 rows in 3 row groups, cap 70) first, middle and last. "Rows" is "each segment's
13 rows a period, and no other", "number" is "row groups, each one watershed group's".

| shape | seen, in all three places | by |
|---|---|---|
| a row group missing: its first, its middle, its last, the file's last | yes | number, rows, depths, coverage |
| its middle one twice, in place | yes | the run stops: "a feature and month twice" |
| an extra one at the end: its own, another group's | yes | number |
| two swapped: one of its own and another group's | yes | the segment's watershed group, rows, depths |
| two of its own swapped | **no** | passes: each row is there and right; no check speaks of the order in a group, and readers go by ID |
| one row moved out to, or in from, another group's row group | yes | the segment's watershed group, rows |
| a whole row group labelled another group | yes | the segment's watershed group |
| one missing and another group's twice, the number kept | yes | rows and group where the split group is first; else the run stops |
| a segment missing, 3 row groups still | yes | rows, depths, coverage |
| two segments missing, 2 row groups | yes | number, rows |
| a segment twice | yes | the run stops |
| in its second row group: flow by 1e-9 | yes | depth = flow over the rule's area |
| ... depth by the last digit | yes | a month's depth |
| ... the default, the group code, the area mark, the coverage | yes | the check of that name, alone |
| cut at other rows (50, 80, 78) | **no** | passes: every row right, each row group still one group's |

The five plants with the first group split are each seen as in the unsplit test. `sp_check_ensemble()` over six models split at six
different caps and an ensemble at a seventh finds nothing, and compares every row.

**What else assumes one row group a watershed group:** nothing found.

| where | |
|---|---|
| `sp_check_ensemble()`, `wet_segment_monthly()`, `wet_db_load()`, `load_check()` | filter by column or read whole parts |
| `wet_manifest_write()`, `wet_receipt_write()` | sum rows over the file |
| scripts/discharge_publish_lib.R:153, `publish_part_write()` and `publish_row_groups()` (not this branch's) | says one row group a watershed group, and it holds: 13 rows a segment, and the province's largest group, SETN, has 66,083 segments, 859,079 rows. Its report counts row groups and asserts none |
| the schema, the receipt's declaration, NEWS.md, research/ | say nothing of the scenario tree's row groups |

## Enumeration C

Every changed line of the delta, and the planning bullets of the same commit. 43 items: 38 true or right, 4 false or wrong, 1 cannot
tell.

| where | item | verdict and source |
|---|---|---|
| CLAUDE.md:30 | "each row group one watershed group's" | true: the 14 footers |
| R/wet_catalog.R:16-17 | "Its address is ..." | true of the constant; the file is not there yet (HTTP 403), and the text beside it goes false (the third finding) |
| R/wet_catalog.R:17-18 | the option "names another manifest to read in its place" | true: `wet_catalog_tree()` |
| man/wet_catalog.Rd | the same two sentences | the same text |
| R/wet_segment_monthly.R:402 | "base subset() drops its attributes" | true: run |
| R/wet_segment_monthly.R:403 | the condition | **wrong** for a catalogue with no rows (the first finding); right in the other states |
| R/wet_segment_monthly.R:404-406 | the message | **wrong** there ("is of :"); else right |
| research/pcic_scenarios.md:128 | reads as it did but for one case | true: the default branch's `by_groups` let any source of an absent scenario through as missing on a table loaded by groups; here nothing of that scenario is recorded or commented, and it stops. Round 4 ran the cases |
| scripts/scenario_publish.R:12 | "each row group one watershed group's" | true: the footers |
| scripts/scenario_publish_lib.R:208 | the writer's most rows in one row group | true: B |
| | "whatever it is asked for" | true: asked for 1e9 |
| :208-209 | "11 of the Fraser's 69" | true: CLWR, FRAN, LILL, LNTH, MORK, NECR, QUES, SETN, UFRA, UNRS, UNTH |
| :209 | "two or, one of them, four" | true: SETN 3,378,700 rows |
| :210 | the constant | right: B |
| :212 | "a read of one group opens its own alone" | true: each row group's smallest and largest group code are one code |
| :212-213 | no time, host or path in the file | true: not changed but in its wrapping; the same frames give the same bytes |
| :214, :263 | `cap`, by default the constant, in both | right: the two calls in scripts/scenario_publish.R leave it out |
| :230 | `chunk_size = min(nrow(x), cap)` | right: B |
| :267 | "as many as its rows fill, in the groups' order" | true: B |
| :268 | rows a group, 13 by four periods by its segments | right: 82 over the Fraser |
| :269 | which group each row group holds | right: B |
| :270 | the check's name and count | right. By itself it counts; that each holds one group's rows is seen by "the segment's watershed group" and the rows |
| :271-275 | the loop, a group's row groups read together, those past the end left out | right: B |
| test-scenario_publish_lib.R:222 | the check's new name | right |
| :306 | the test's title | true |
| :307-308 | the set-up | **wrong:** no `skip_no_schema()` (the second finding) |
| :310 | "52 rows a segment, so no group of two segments fits one" | true: 104 over 60 |
| :311-316 | more row groups than groups, one group in each | right |
| :317-319 | nothing differs, and as many compared as unsplit | right |
| :320-322 | read as if unsplit, the check of the number differs | true |
| test-wet_segment_monthly.R:249 | the comment | true |
| :250-252 | 13 values from a `subset()` catalogue | right; stops at 01cc8fc6 |
| progress.md, build 1 | finished at 7:13 UTC, stopped on its checks, the manifest held back | true: the log, 7:12:56 UTC; the manifest is under its pending name |
| | seven checks of the models' parts and three of the ensemble's | true: its report |
| | the gauges, the readers and the load agree | true: its report, four lines, nothing differing |
| | the cap, 11 of 69, 82 row groups | true |
| | the check read the wrong ones from the first split on | true: its report compared 43,208,516 rows of each model part's 51,987,052, the first 69 row groups |
| | no small trial reaches the cap | true: the last trial's group has 324,064 rows |
| | shared constant, a test at a small cap, the parts' bytes as before | true: B |
| | the tree's parts md5 | true: its report |
| progress.md, round 4 | one stale sentence and the `subset()` refusal, both fixed | true, with the first finding |
| | the help "needs no change after the upload" | see the third finding: "three trees" is then false |
| progress.md, next | the steps left | cannot tell; the plan's order, but for the plan's own step to change the help after the upload |
