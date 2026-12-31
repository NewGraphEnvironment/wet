# Review round 4: what round 3's fixes changed, by enumeration (#406)

## Checklist read

- code-check.md: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading", "Test the
  cold/create path of idempotent code, not just the warm no-op". The other headings: index line only.
- code-check-r.md, 6 of 142: "Cross-function consistency for label/string normalization"; "Rscript reads a script as it runs, so
  never edit a script while a run of it is in flight"; "`$` on a list partial-matches, so a longer sibling key answers for a
  missing one"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`identical()` on two reader
  results tests the reader, not the file"; "Tests that silently do not run". The other 136: index line only.
- code-check-spatial.md, 3 of 103: "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side
  channels get the river's", "A name is not a key: `GNIS_NAME` matches features all over BC". The other 100: index line only.
- code-check-shell.md, 0 of 79 and code-check-python.md, 0 of 11: index line only; the delta has no shell and no Python.
- index, diff and changed files read from file: the index, the diff and the delta in full; of the changed files, the parts named
  below, in the checkout at 01cc8fc6.

## Findings

- **[severity: bug]** research/pcic_scenarios.md:128 — "The historical tree's reads are unchanged." is the fact round 3's fix corrected
  in NEWS.md and research/discharge_publish.md, left as it was here. The two files now say opposite things: NEWS.md:3 says the
  historical flows' "reads change in one case: a table loaded for some watershed groups, asked for a scenario it does not hold,
  stops instead of giving missing values". Reproduced on the fixture, monthly and daily: after a load with `groups`, a read of
  `ssp585` gives 0 values and the subset warning on origin/main, and stops here. Say it as NEWS does, or drop the sentence.
  Rounds 2 and 3 changed this fact's other copies, not this one.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** R/wet_segment_monthly.R:402-405 — round 3's fix to the loader (R/wet_db_load.R:215) lets it take a catalogue
  put through base `subset()`; the reader still knows the tree by the `id` attribute alone and refuses the same catalogue, with a
  message that is wrong. Reproduced on the made-up tree: `wet_segment_monthly(NULL, 701001, scenario = "rcp45", period =
  "1981-2010", catalog = subset(trees, forcing == "ensemble"))` stops with "scenario rcp45 is in the tree
  discharge_scenario/fwa/v1, and the catalog is : give wet_catalog(tree = "discharge_scenario")", which is what was given.
  `trees[rows, ]` reads, and the historical read takes a `subset()` catalogue (26 values), here as on origin/main, which has no such
  test. Nothing is read wrongly. Ask what the loader now asks, by the dataset: stop when `dataset` is not in `catalog$dataset`, and
  name the datasets it has. Round 3 mentioned this in passing under its fifth finding and the fix did not take it up. The file is in
  `sp_code_files`: change it before the builds that count.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Checked, nothing found

- **The whole diff read once more** for scripts/scenario_publish.R and scripts/scenario_publish_lib.R: the holds and their order, the
  schema made and dropped, the worker exports, the row layout, the writer, each check and what it cannot see, the ensemble in R and
  in SQL, the gauge lines, the plants, the report's verdicts, the live line, PUBLISH's order. Nothing beyond the findings above.
- **The build now running** is of the commit before rounds 1 to 3, so its manifest carries the old citation and no runs. PUBLISH
  refuses that tree, since files in `sp_code_files` changed after it. It has written 14 parts and 727,818,728 rows, the count the
  texts give.
- **The help pages,** made again by roxygen2 in a scratch copy, are the 64 committed ones byte for byte.
- **Tests,** one file at a time, none failed or skipped: `test-wet_db_load.R` 106, `test-wet_segment_monthly.R` 113,
  `test-air_publish_lib.R` 39, `test-scenario_publish_lib.R` 87, `test-worker_exports.R` 24, `test-scenario_output_lib.R` 88,
  `test-segment_traits_lib.R` 165, `test-wet_catalog.R` 118. The loader's new call to `wet_scenario_is()` moves no code list: the
  air, catchment and scenario lists are still what their tests derive. `test-publish_own.R` 72, the same.
- **Private text** in the delta's added lines and in the planning files' since a43b6e2e: searched for home paths, machine labels,
  network addresses, remote logins, tunnels, credentials, e-mail addresses, account names and private repositories' names. Nothing
  found.
- **Notes, not findings.** `planning/active/task_plan.md:43` says the loader's rule goes by the catalogue's tree ID, and `:47` that a
  forcing is recorded in the table comment; it now goes by that or the dataset, and the record is `wet_load` first.
  research/pcic_scenarios.md's header still does not name `scripts/scenario_publish.R` or its report under "Produced by", which
  round 3's third finding also asked for; the report does not exist yet, and Phase 6 of the plan holds that edit.

## Enumeration A

Round 3's six findings and its note: 7 rows.

| # | asked | what the fix does | complete | anything wrong introduced |
|---|---|---|---|---|
| 1, the citation's date | both download dates | "on 19 December 2026 (1981-2010) and 28 December 2026 (2011-2099)" | yes: one copy, in the lib | no. The logs: 720 files of 1981–2010, twelve runs, all answered 2026-12-19 (UTC); 2,136 of 2011–2099, all 2026-12-28 |
| 2, an absent scenario on a table loaded by groups | the sentence in research/discharge_publish.md | rewritten, and NEWS.md too | **no:** research/pcic_scenarios.md:128 (the first finding) | no: both new sentences are true (B) |
| 3, two stale copies of the stored form | the lib's comment, the research file's opening and its header | both sentences rewritten; the header names #398 and #406 | the sentences yes; the header names no script or report yet (note above). No other "not decided" or "are #398" outside the archive and the backlog | no |
| 4, the runs' members in the manifest | the members in the source's provenance | `runs = so_runs$run`, twelve names with their members | yes; the plan's line 51 is now true | no: written as a JSON list, twelve on reading back, and nothing reads that field |
| 5, `by_period` after `subset()` | the test `wet_scenario_is(dataset)` as a second way in | as asked, with a test | the loader yes; **the reader's sibling no** (the second finding) | no (C). With the new half taken out, the same load stops on "month 0 has more than one picked row", so the test can fail |
| 6, the workers' memory | 5 GB | "each holds up to about 5 GB" | yes, one copy | no: the ensemble's two workers held 5.0 and 5.3 GiB, then 4.9 and 4.9 |
| note, the example at a glacier-fed gauge | — | moved to 703126467, the Stuart River, gauge 08JE001 | yes: no 703668739, Laventie or UNRS left in the help; `man/` agrees | no (B) |

## Enumeration B

Every added line of the delta, with no filter: 20 lines in 12 hunks, and the two planning bullets beside it. Where a line was
replaced whole, each of its sentences is taken. 34 items: 32 true or right, 1 false, 1 cannot tell.

| where | n | item | verdict and source |
|---|---|---|---|
| NEWS.md:3 | 5 | what is read, and `forcing` | true: the readers |
| | | the periods; a change within a model, then the median; the help shows it | true: `so_periods`, `sp_gauge_made()`, the help |
| | | `wet_db_load()` loads a pathway and gains `forcing` | true |
| | | its own manifest; the historical tables do not change; reads change in one case | true. Run on origin/main and here, monthly and daily, after loads whole, by groups (one with no routed row, one with) and by one month or day: the same values in every read but the scenario not held after a load by groups, which was `NA` with a warning and now stops. After one month or day it stopped before too, with a warning first |
| | | not uploaded yet | true |
| R/wet_db_load.R:215 | 1 | `by_period` | right in every state (C) |
| R/wet_segment_monthly.R:115-121, and the same in man/ | 4 | "one of the Fraser's segments, on the Stuart River" | true: 703126467 is Stuart River in the atlas, order 7, on its polygon's own line and code, under watershed code 100, area source `polygon`, coverage 0.9999 |
| | | `groups = "STUR"` | true: the segment's group and its polygon's, "Stuart River" |
| | | "within each model, then the median of the six" | true, and it gives the report's number: from the running build's parts, the six changes' median is +25.439 on a base of 109.960, the report's +25.439 and 109.960 for 08JE001, RCP 8.5, 2070-2099 |
| | | the man page's copy | the same text |
| research/discharge_publish.md:195 | 3 | reads by segment and source; parts without a database | true |
| | | warns by `wet_load`; stops on what is not held; an absent source of the historical tables, loaded by groups with every forcing, reads as missing | true, each case below |
| | | the timings over HTTPS | not changed by the delta |
| research/pcic_scenarios.md:3 | 1 | "#398 and #406 (backlog move 55, which stored it)" | cannot tell yet: line 106 says the whole tree is not built; true once the builds that count are done |
| research/pcic_scenarios.md:12 | 3 | nothing is published; the seasons; the storing is below and the rest is #399 | true: the section below, the scenario report |
| scripts/scenario_output_lib.R:23-24 | 1 | "No per-segment table is written here: scripts/scenario_publish.R stores the flows" | true; a comment, and outside the accumulations' key, which hashes `R/` files and the version |
| scripts/scenario_publish.R:33-35 | 1 | "3; each holds up to about 5 GB" | true (A) |
| scripts/scenario_publish.R:332 | 1 | `runs = so_runs$run` | right: ACCESS1-0, CanESM2, CNRM-CM5 and HadGEM2-ES r1i1p1, CCSM4 r2i1p1, MPI-ESM-LR r3i1p1, under each pathway, as `so_cmip5`, `scripts/scenario_basis.R` and research/pcic_hydrology.md:20 have them |
| scripts/scenario_publish_lib.R:36-39 | 2 | the citation; the two dates with their years | true: the two logs |
| tests/testthat/test-wet_db_load.R:421-423 | 3 | the comment; the constant replaced; 52 rows load | true: `subset()` drops the `id`; the constant stands for the tree the throwaway schema replaces |
| planning/active/progress.md, round 3 | 7 | 1,080 states and 344 sentences; two bugs and four fragile; the citation; the runs; the loader; the stored form and the memory; the example | true |
| | 1 | "all fixed" | false: the first finding is a copy the second fix missed |
| planning/active/progress.md, build 1 | 1 | twelve parts at 6:18 UTC, 101 minutes, 3 workers | true: the build's log |

### The sentence in research/discharge_publish.md, case by case

Run on the fixture with a second watershed group, LIAR, that has balance rows and no routed ones. Monthly and daily behaved alike.

| loaded | absent source (routed, in LIAR) | absent scenario (`ssp585`) | the sentence |
|---|---|---|---|
| whole | not absent: `NA` where a segment has no row | stops | true |
| one month or day | the same, with the subset warning | stops | true |
| groups LIAR | `NA`, subset warning | stops | true |
| groups LIAR, every forcing named | `NA`, subset warning | stops | true |
| groups LIAR, or SALR, `forcing = "climr"` | stops, after the warning | stops | true |
| `forcing = "climr"`, no groups | stops, after the warning | stops | true |

| scenario tree, loaded | default | a model | a model that does not exist | the other pathway |
|---|---|---|---|---|
| whole | values | values | stops | stops |
| groups SALR | values, warning | values, warning | stops | stops |
| `forcing = "ensemble"`, with or without groups | values, warning | stops | stops | stops |
| `pick_only` | values, warning | stops | stops | stops |

## Enumeration C

`wet_db_load()` run in a throwaway schema, dropped and checked gone, for each dataset, each state of the catalogue's `id` (its own;
dropped by `subset()`; relabelled as each of the other trees) and each kind of default (one a period; two in different periods; two
in one period), and with each other tree's catalogue: 70 cells, all as they should be. "Refused" is "has more than one picked row".

| dataset | `id` | cells | `by_period` | what it gives | should be |
|---|---|---|---|---|---|
| historical, monthly | its own, dropped, or relabelled catchment or air | 12 | FALSE | one default loads; two are refused, in one period or in two | as it is |
| historical, monthly | relabelled scenario | 3 | TRUE | two defaults in different periods would load; two in one period are refused | not reachable: `wet_catalog()` makes each dataset's name from the manifest's `id`, so the two agree unless someone edits the attribute. As before the fix |
| historical, daily | the same five | 15 | the same | the same, by day of year | the same |
| historical, per watershed | the same five | 15 | not used: no `pick` column | loads 13 rows | as it is |
| catchment traits | its own, dropped, relabelled historical, scenario or air | 5 | not used: no `pick` column | loads 7 rows | as it is |
| scenario, monthly | its own, dropped, relabelled historical, catchment or air | 10 | TRUE | a default in each period loads (156 rows); two in one period are refused, and the message names the period | as it is. Before the fix, every state but the first refused a good tree |
| each of the five | another tree's catalogue | 10 | not reached | stops: "the catalog has no parts for ...; it has: ..." | as it is |
