# Review round 6: what round 5's fixes changed, by enumeration (#406)

## Checklist read

- index: in full.
- code-check.md: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading", "A link to a
  repo-hosted artifact must be *tracked*, not merely present", "“Public bucket” ≠ listable: GetObject vs ListBucket". The other 20
  headings: index line only.
- code-check-r.md, 9 of 142: "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "`$` on a
  list partial-matches, so a longer sibling key answers for a missing one"; "Inserting a helper between a roxygen block and its
  function rebinds `@export`"; "`paste()` with a zero-length argument returns length ONE, not zero"; "Under `R CMD check`, tests run
  from a temp dir against the INSTALLED package"; "A library call that dispatches on a global option is not a pure function";
  "`data.frame()` recycles a scalar against a zero-length column"; "A `pkg::` call in a test passes `devtools::test()` and fails
  `R CMD check` if `pkg` is undeclared". The other 133: index line only.
- code-check-spatial.md (103), code-check-shell.md (79) and code-check-python.md (11): index line only; the delta uses none of their
  tools.
- `delta` in full; `diff` for its lines on trees and publishing; index, diff and changed files read from file.

## Clean

No issues found.

## Checked

- **The new reader test fires.** Run against the package as it was at 07cd1c62, the new `test-wet_segment_monthly.R` stops in "what a
  pathway's read cannot take is refused by name" (111 passed, 1 error); at f758cece it passes.
- **The new skip works.** With a stand-in crate that holds no scenario schema, `test-scenario_publish_lib.R` skips 5 tests and stops
  on none; before the commit it skipped 4 and stopped on the fifth.
- **The three test files at f758cece,** none failed, stopped or skipped: `test-wet_segment_monthly.R` 115 expectations,
  `test-wet_catalog.R` 118, `test-scenario_publish_lib.R` 96. No throwaway schema is left in the database, nor `discharge_scenario`.
- **The help pages,** made again by roxygen2 in a scratch copy, are the 64 committed ones byte for byte, and `NAMESPACE` too.
- **Private text** in the commit's added lines, the planning files' among them: searched for home paths, network addresses, e-mail
  addresses and local settings files. Nothing found.
- **Notes, not findings.**
  - A catalogue of another tree filtered to nothing, its attributes kept, was told which tree it was before this commit and is now
    told it has no parts. Both are true; the `id` could still name the tree there.
  - `tests/testthat/test-wet_catalog.R:292` says "the three published trees by name (#363)", a comment over a helper that lists those
    three; the fourth has a test of its own below it.
  - `research/discharge_publish.md:96` says anonymous reads are open "on `discharge/*` only". Read as this tree's access it holds; as
    the bucket's it does not (line 225 names other open prefixes, and the air and catchment manifests answer 200 unsigned). It is as on
    the default branch; Phase 6 edits this file anyway.

## Enumeration A

The condition at R/wet_segment_monthly.R:403, on made-up trees: 4 requests x (no catalogue, and 14 catalogues with attributes kept or
dropped) = **116 states**, run at 07cd1c62 and at f758cece. All 116 give what they should. 24 changed, exactly the states with a
pathway asked for and no rows (3 requests x 4 emptied catalogues x 2). "Dropped" gives the same answer as "kept" everywhere but in
how the wrong tree is named, by its datasets instead of its ID. Values were compared with the made-up rows by hand: the year's flow is 2.4 and 2.1
(historical), 2.5 (ensemble), 3 (CanESM2).

"No parts" is "the catalog has no parts for <dataset> <scenario>; it has: ...". "Wrong tree" is "scenario rcp45 is in the tree
discharge_scenario/fwa/v1, and the catalog is ...: give wet_catalog(tree = "discharge_scenario")".

| catalogue | historical | rcp45, default | rcp45, CanESM2 | rcp45, CanESM-2 (mistyped) | right |
|---|---|---|---|---|---|
| NULL | values, from the historical tree | values, from the scenario tree | values | no forcing CanESM-2; it has three | yes |
| scenario tree, whole | no parts; it has rcp45, rcp85 | values | values | no forcing CanESM-2; it has three | yes |
| filtered to `ensemble` | no parts; it has rcp45, rcp85 | values | no forcing CanESM2; it has ensemble | no forcing; it has ensemble | yes |
| filtered to `CanESM2` | no parts; it has rcp45, rcp85 | no forcing ensemble; it has CanESM2 | values | no forcing; it has CanESM2 | yes |
| **filtered to none by a mistyped forcing** | no parts; it has nothing | **no parts** (was: wrong tree) | **no parts** (was: wrong tree) | **no parts** (was: wrong tree) | yes |
| filtered to the other pathway | no parts; it has rcp85 | no parts; it has rcp85 | the same | the same | yes |
| filtered to the pathway asked | no parts; it has rcp45 | values | values | no forcing CanESM-2; it has three | yes |
| discharge, whole | values | wrong tree | wrong tree | wrong tree | yes |
| **discharge, filtered to none** | no parts; it has nothing | **no parts** (was: wrong tree) | **the same** | **the same** | yes, see the first note |
| discharge, its daily parts | no parts; it has the daily | wrong tree | wrong tree | wrong tree | yes |
| air, whole | no parts; it has the air datasets | wrong tree | wrong tree | wrong tree | yes |
| **air, filtered to none** | no parts; it has nothing | **no parts** (was: wrong tree) | **the same** | **the same** | yes, see the first note |
| catchment, whole | no parts; it has the traits | wrong tree | wrong tree | wrong tree | yes |
| **catchment, filtered to none** | no parts; it has nothing | **no parts** (was: wrong tree) | **the same** | **the same** | yes, see the first note |
| discharge and scenario rows bound together | values | values | values | no forcing CanESM-2; it has three | yes |

## Enumeration B

Every changed line: 26 in `delta`, 10 in planning/active/progress.md. As claims, **28 items: 27 true or right, none false, 1 cannot
tell.**

| where | item | verdict and source |
|---|---|---|
| R/wet_catalog.R:4-5 | wet publishes four trees | true once uploaded: four entries in `wet_catalog_tree()`; the fourth address answers 403 today (accepted) |
| | read anonymously over HTTPS | true: three manifests answer 200 unsigned; the fourth as above |
| | named here by `tree` | true: the four names are the four `wet_catalog_tree()` takes |
| :7-9, item `discharge` | per segment and per watershed; its address; the default; its two readers | true: the live manifest's three datasets; the constant; `wet_catalog()`'s default; `wet_segment_monthly()`, `wet_segment_daily()` |
| :10-11, item `air_temperature` | daily, per segment; address; `wet_air_daily()` | true: the live manifest's two datasets; the constant; the reader's default catalogue |
| :12-13, item `catchment` | traits per segment; address; `wet_segment_traits()` | true: the live manifest's one dataset; the constant; the reader's default catalogue |
| :14, item `discharge_scenario` | flow per stream segment of the Fraser | true: `segment_monthly` alone, drainage 100 |
| :15 | two emissions pathways | true: `rcp45`, `rcp85` |
| :15 | its address | true: `wet_scenario_catalog_url` is that prefix's manifest |
| :16 | `wet_segment_monthly()` reads it | true: run with no catalogue, 13 values; `wet_segment_daily()` refuses a pathway, and the item does not name it |
| :16-17 | the option names another manifest to read in its place | true: run |
| R/wet_catalog.R, the four lines removed | nothing they said is lost | true: the tree, its reader, its address and its option are in the item |
| man/wet_catalog.Rd | the same text | true: made again, byte for byte; it renders as four items |
| R/wet_segment_monthly.R:403 | the condition | right: A |
| :402, the comment above it | by the dataset, not the `id`, since `subset()` drops attributes | still true: A, "dropped" |
| test-scenario_publish_lib.R:307 | `skip_no_schema()` | right: run with a stand-in crate |
| test-wet_segment_monthly.R:253 | "one left with no parts is not another tree" | true: A |
| :254-255 | stops with "the catalog has no parts for" | right: stops with the other message at 07cd1c62; the pattern is the message's own words, no interpolated value |
| progress.md, round 4 | the help gives the tree's address; "no change after the upload" taken out | true |
| progress.md, round 5 | no bug, three fragile points, all fixed | true: `review-round5.md`; the three fixes above |
| | an emptied scenario catalogue says so | true: A |
| | the test skips as its siblings do | true: 5 skipped, the five that write parts |
| | the help counts four | true |
| | true from the upload on, which comes before the merge | true: the plan's Phase 5, then the pull request and the merge |
| | arrow's cap is 1,048,576 rows | true: round 5's enumeration B |
| | 52 right parts pass, every wrong value or row is seen | true: round 5's enumeration B; its two shapes that pass hold every row right |
| | one full-size part: 51,987,052 rows, none differing | true: the check's log, 11 checks, "differing 0" |
| | build 2 was stopped minutes in, before it wrote a part | cannot tell: the log now holds the build started since, at f758cece as the line says |

## Enumeration C

Every line in R/, man/, README.md, _pkgdown.yml, research/ and CLAUDE.md (above its shared conventions) that counts wet's published trees or says
which they are: **26 places, none at odds with the help once merged**, but for the list whose change is accepted.

| where | says | with the help once merged |
|---|---|---|
| R/wet_catalog.R:1, its title | published discharge, air temperature and catchment traits | consistent: the scenario tree is discharge |
| :4-5 and the four items | four, named | the help itself |
| :55 | a manifest "of any of the trees" is read | consistent |
| :56-61 | the four names, the four options, in the same order | consistent: `wet_catalog_tree()` |
| :243, :245 | the four names, and the error that lists them | consistent |
| man/wet_catalog.Rd | the same five | the same text |
| R/wet_segment_monthly.R:49-50 | a pathway reads "another tree" | consistent |
| :85-86 | the catalogue read when `NULL`, by scenario | consistent: A |
| :151, a comment | "one neither tree knows" | true: the two trees of flow |
| R/wet_segment_daily.R:37-38 | pathways have no daily values | consistent |
| R/wet_db_load.R:5-7, :39-40 | the discharge, catchment and scenario datasets it loads | consistent; no count |
| R/wet_air_daily.R:29-30, R/wet_segment_traits.R:61-62 | each its own tree | consistent |
| man/ of those five | the same | the same text |
| README.md:10 | publishes the flow, a long-term average from models | consistent; no count, and the scenario tree is not named (Phase 5's step) |
| _pkgdown.yml:7 | the discharge; "any published tree's files" | consistent; no count |
| _pkgdown.yml:32 | the copy of ERA5-Land wet publishes | consistent |
| research/README.md:9, :22 | the scenario flows' stored form; why a tree of its own | consistent |
| research/README.md:21, research/air_temperature_segments.md, research/catchment_traits_segments.md | "the two published trees", "both trees" | true: the air and catchment trees, named beside it, compared with each other |
| research/temperature_network_model.md:3, :43 | "the two per-segment trees"; "three trees show the shape" | true: the first names the comparison above; the second gives three examples and does not count what is published |
| research/discharge_publish.md:63, :82-90 | the scenario flows are a tree of their own | consistent |
| research/discharge_publish.md:45 | the variables: `discharge`, `air_temperature`, later others | no count of trees; leaves out `catchment` as on the default branch |
| research/discharge_publish.md:96 | anonymous reads "on `discharge/*` only" | see the last note |
| research/pcic_scenarios.md, "The Fraser's tree" | its address and form; not uploaded yet | consistent; the status line is accepted |
| CLAUDE.md:30, :63 | the scenario tree; the four names `tree` takes; which trees an edit stales | consistent: the code lists hold `R/wet_catalog.R` and `R/wet_db_load.R` in both other trees, `R/wet_segment_monthly.R` in the catchment's |
| CLAUDE.md:65, :67 | "both trees", "either tree" | true: the air tree with the catchment tree, or with the discharge tree |
| CLAUDE.md:133 | "Published by wet": three | changes with the upload (accepted) |
