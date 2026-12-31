# Review round 3: the branch's diff, by enumeration (#406)

## Checklist read

- code-check.md: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it", ""Public bucket" ≠ listable: GetObject vs ListBucket",
  "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews",
  "Percent-encode a URL at construction, not at consumption". The other 19 of its 39: index line only.
- code-check-r.md, 22 of 142: Postgres row order; a database driver's value; a value compared as `::text`; Rscript reads a
  script as it runs; `sort()` and `order()`; `paste()` with a zero-length argument; `clusterApply()`; `on.exit()` at top level;
  `system2(stdout = TRUE)` and "Tests that silently do not run" (both cut near their end); `information_schema`; `match()` and
  NA; regenerated binaries; a URL handed to a reader; cross-function consistency; `tolerance` in testthat; `ifelse()` with an
  all-NA test; duckdb and `icu`; `tempfile()`; a `function(...)` mock; `identical()` on two reader results; `c(name = x)`;
  `sprintf("%g")` in SQL. The other 120: index line only.
- code-check-spatial.md, 3 of 103: "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so
  side channels get the river's", "A relation between FWA watershed codes is not a place". The other 100: index line only.
- code-check-shell.md, 3 of 79: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on
  the uploader's part size, so try every size that gives its part count", "Git plumbing calls whose default answers a
  different question" (cut near its end). The other 76: index line only.
- code-check-python.md, 0 of 11: index line only; the branch has no Python.
- index, diff and changed files read from file: the index in full; the diff in full, `man/` and the tests included, with long
  lines of CLAUDE.md read in the checkout; of `changed`, the files were read from the checkout instead.

## Findings

- **[severity: bug]** scripts/scenario_publish_lib.R:36-38 (`sp_source_citation`, written into the published manifest) — "Downloaded
  from https://services.pacificclimate.org/ on 28 December 2026" is true of three quarters of the files. The two fetch logs under
  the data root give the dates: the 720 one-year files of 1981–2010, for all twelve runs, were answered on 2026-12-19
  (`logs/169/scenario_basis_fetch.tsv`), and the 2,136 of 2011–2099 on 2026-12-28 (`logs/385/scenario_output_fetch.tsv`).
  research/pcic_hydrology.md, "Access and robots.txt", says the same. So the date is wrong for the whole baseline every change is
  taken against. Write both dates: "on 19 and 28 December 2026". The lib is in `sp_code_files`, so the tree is built again after
  it. No earlier round touched this sentence.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/discharge_publish.md:195 — "except on a table loaded for some watershed groups, where an absent
  source or scenario reads as missing" is no longer so for a scenario. On origin/main the exemption came from the table's comment,
  whichever scenario it named; the branch asks for the scenario's own record, so a scenario with none stops. Reproduced on the
  historical fixture, monthly and daily: after each of the five loads with `groups` alone or with months, days or picks, a read of
  `ssp585` gives `NA` and the subset warning on origin/main, and "no rows for scenario ssp585 ...: load it with ..." here. In the
  scenario tree an absent forcing stops too, whatever the load's groups, and so does a source left out by `forcing`. The new
  behaviour is the better one; the sentence should say "an absent source of the historical tables, loaded without `forcing`".
  Round 2 changed the first half of this same sentence and left this half.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** scripts/scenario_output_lib.R:24 and research/pcic_scenarios.md:12 — two copies of a fact the branch
  changed. The lib says of a per-segment table that "its columns are the stored form, which is not decided"; the research file's
  opening section says "The stored form (period labels, the default source per period, the dataset's keys, the ensemble
  statistic) and the publish are #398", as work to come, while its own new section says each point was settled on 2026-12-31. The
  same file's header (line 3) names neither #398, #406 nor `scripts/scenario_publish.R` among what produced it. The lib is in
  `sp_code_files`: change it with the citation, before the builds that count.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** scripts/scenario_publish.R:330-334 (`sources` in `wet_manifest_write()`) against
  planning/active/task_plan.md:51-52 — the plan says "the run's member is in the manifest's provenance". It is not: the source's
  provenance holds four md5s, the description says "one run each", and the receipt's inputs are md5s too. The two models whose
  member is not r1i1p1 (CCSM4 r2i1p1, MPI-ESM-LR r3i1p1) cannot be told from anything published, so nobody outside this
  repository can find the runs the flows came from. `so_cmip5` holds the six; put them in `provenance`, or correct the plan.
  - **Rule:** none

- **[severity: fragile]** R/wet_db_load.R:215 (`by_period`) — the scenario tree's default rule is chosen by the catalogue's `id`
  attribute, which base `subset()` drops, and the refusal then says something false. Reproduced in a throwaway schema:
  `wet_db_load(conn, subset(trees, forcing == "ensemble"), ..., scenario = "rcp45")` reads and writes every row, then rolls back with
  "linear_feature_id 701002 month 5 has more than one picked row", though each period has one. `trees[rows, ]` keeps the attribute
  and loads; the historical catalogue put through `subset()` loads, as on origin/main. On the real tree that is 52 million rows
  written before the wrong message. The dataset's ID says the same thing and survives: `|| wet_scenario_is(dataset)`. The
  reader's sibling check (R/wet_segment_monthly.R:402-404) stops at once, with an empty tree name in its message. No earlier round
  touched this.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/scenario_publish.R:34-35 — "WET_WORKERS processes (3; each holds about 3 GB)". The three workers of
  the build now running (its script has the same tasks) held 3.6, 3.7 and 4.1 GB at one reading and 3.3, 4.4 and 4.7 GB at another, 25
  minutes later. A machine sized from the header, 9 GB for three workers, is short by a third or more. Say 5.
  - **Rule:** none

## Checked, nothing found

- The build and its checks, read once through as code: the order of holds, the worker exports, the row layout, the ensemble in R
  and in SQL, the plants, the schema made and dropped, the live line, PUBLISH's order. Nothing beyond the findings above.
- The help pages, made again by roxygen2 in a scratch copy, are the committed ones.
- Tests, one file at a time, none failed or skipped: `test-wet_segment_monthly.R` 113, `test-wet_db_load.R` 105,
  `test-scenario_publish_lib.R` 87, `test-segment_flow_check_lib.R` 59, `test-wet_catalog.R` 118. The other files were not run.
- Private text in the branch's added lines: searched for home paths, machine labels, network addresses, remote logins, tunnels,
  credentials, e-mail addresses, account names and private repositories' names. Nothing found.
- Noted, not a finding: the help's worked change is at gauge 08JA015's segment, which the scenario report marks as more than 5 %
  glacier (0.089), the kind of site the same help page says the runs do not describe.

## Enumeration A

A script crossed every state in throwaway schemas, all dropped (checked at the end: none left), on the tests' made-up trees with a
second watershed group added, LIAR, in which the historical tree has balance rows and no routed ones and every model has rows.

- **Loads, 15:** whole; one month or 31 days; `pick_only`; groups SALR; groups LIAR; both groups; months or days with LIAR;
  `pick_only` with LIAR; one forcing; every forcing named; one forcing with SALR; one forcing with LIAR; every forcing named with
  LIAR; every forcing named with months or days; a second proper subset of forcings.
- **Record and comment, 6:** record and comment; record, no comment; record, comment naming another scenario; no record, comment
  naming this scenario; no record, comment naming another; neither.
- **Asked, 4:** historical: both sources, routed, balance, scenario `ssp585` (not loaded). Scenario tree: the default, `CanESM2`, a
  model that does not exist, the other pathway (not loaded).

That is 360 cells a tree and 1,080 in all; 192 cells of each historical tree (the eight loads without `forcing`) were run on
origin/main too. "Subset warning" is "was loaded as a subset (...): a row outside it reads as missing"; "unknown warning" is "does
not say what was loaded for scenario ... (its comment names another, loaded after it)". Every cell of a row behaved alike.

### Scenario tree (360 cells)

| loaded | asked | record present (any comment), or none and the comment names this pathway | none, the comment names the other | neither | should be |
|---|---|---|---|---|---|
| whole; every forcing named | default, a model | values, no warning | values, unknown warning | values, no warning | as it is |
| months; every forcing named with months | default, a model | the months loaded, the rest `NA`, subset warning | same values, unknown warning | same values, no warning | as it is; see the note |
| `pick_only`, with or without groups | default | values (in the groups loaded), subset warning | unknown warning | no warning | as it is; note |
| `pick_only`, with or without groups | a model | subset warning, then stop: no rows for that forcing, "it has forcing ensemble" | stop | stop | stop |
| groups, with or without months or every forcing | default, a model | values in the groups, `NA` outside, subset warning | unknown warning | no warning | as it is; note |
| one forcing, with or without groups; two forcings | a forcing loaded | values (in the groups loaded), subset warning | unknown warning | no warning | as it is; note |
| one forcing, with or without groups | a model not loaded | subset warning, then stop | stop | stop | stop |
| any | a model that does not exist | stop, after the subset warning where the load was one | stop | stop | stop |
| any | the other pathway, not loaded | stop, no warning | stop | stop | stop |

### Historical tree, monthly (360 cells); daily gave the same in all 360

| loaded | asked | record present (any comment), or none and the comment names this scenario | none, the comment names another | neither | against origin/main |
|---|---|---|---|---|---|
| whole; every forcing named | both, routed, balance | values, no warning | values, unknown warning | values, no warning | same where a real table can be |
| months or days; `pick_only`; groups SALR; both groups; every forcing named with months or days | both, routed, balance | the rows loaded, `NA` elsewhere, subset warning | unknown warning | no warning | same |
| groups LIAR, alone or with months, days, picks or every forcing | both, routed | balance's rows, `NA` for routed, subset warning | stop: no rows for routed | stop | same |
| the same | balance | values, subset warning | unknown warning | no warning | same |
| one forcing, with or without groups | the source loaded | values (in the groups loaded), subset warning | unknown warning | no warning | new argument |
| one forcing, with or without groups | both, or the source not loaded | subset warning, then stop | stop | stop | new argument; right |
| whole; months or days; `pick_only`; any with `forcing` and no groups | `ssp585` | stop, no warning | stop | stop | stop there too, after a warning about the other scenario's subset |
| any load with groups | `ssp585` | stop | stop | stop | **differs:** `NA` and the subset warning on origin/main. Right here; the second finding |

Against origin/main, of the 192 cells of each tree: with the record and comment as a load writes them (32 cells), 25 are the same, 2
lose a warning before the same stop, and 5 are the last row's. No value read differs in any of the 192; the other differences are
in the hand-made states (a comment removed, or naming a scenario that tree never held), where the record now answers and the
warning is the right one.

- **Note.** With neither record nor comment a partial load is read with no warning, in both trees, as on origin/main. It takes
  someone removing both by hand; `wet_db_load()` writes both in one transaction.
- **A role with no right to read `wet_load`** takes the "no record" columns, by the `has_table_privilege()` branch. Read, not run,
  since it needs a role made on the server.
- **Not reachable:** a proper subset of forcings with groups whose loaded source has no row, since the load refuses a named group
  with none.

## Enumeration B

The sentences were cut by a script from the merge base and HEAD of each changed file, new ones kept, with no word filter: 285, and
beside them the 7 sentences of `sp_source_description`, the 2 of `sp_source_citation`, the 2 receipt settings that are prose, and
the 48 report lines and check names the build prints, which the script does not cut. 344 in all: 339 true, 3 false, 2 cannot tell.
Beside them, 3 sentences the branch did not write are stale or untrue (`scripts/scenario_output_lib.R:24`,
`research/pcic_scenarios.md:12`, `planning/active/task_plan.md:51`): the third and fourth findings.

| where | n | checked against | verdict |
|---|---|---|---|
| CLAUDE.md, above the marker | 18 | the two scripts, `sp_code_files`, `air_code_files`, `trait_code_files`, `wet_catalog_tree()`, the loader | 18 true |
| NEWS.md | 7 | the readers, the scenario report, enumeration A | 7 true. "Whose reads and tables do not change" holds for every value and for the one scenario that tree has |
| R/wet_catalog.R | 9 | `wet_catalog_tree()`, `wet_part_parse()`, the plan's answers | 9 true |
| R/wet_db_load.R, sentences | 16 | the code, enumeration A; 999,751 x 13 x 4 = 51,987,052 rows a part, x 7 = 363,909,364 a pathway | 16 true |
| R/wet_db_load.R, messages | 2 | each fired | 1 true; "has more than one picked row" true as written, and false after `subset()` (the fifth finding; counted true) |
| R/wet_segment_daily.R | 3 | the code | 3 true |
| R/wet_segment_monthly.R, help | 17 | the code, crate's schema, `so_cmip5`, `so_periods`; segment 703668739 in the local atlas: Laventie Creek, UNRS, on its polygon's own line, in the Fraser | 17 true |
| R/wet_segment_monthly.R, comments | 14 | the code, enumeration A | 14 true. "A forcing with no rows is one that was not loaded" is right in effect after `pick_only`, where the models' parts were fetched and gave no row |
| R/wet_segment_monthly.R, messages | 7 | each fired, in enumeration A or the tests | 7 true |
| inst/receipt/discharge_scenario_fwa_v1.yaml | 5 | `so_key()`, `so_basin_md5()`, `sla_tree_sql`, `sla_lut_sql`, the settings and inputs passed | 4 true; 1 cannot tell: "a rerun on the same inputs and software writes identical parts" is shown on the made-up tree, and at full size by the two builds still to come |
| research/README.md | 2 | the two files | 2 true |
| research/discharge_publish.md | 18 | origin/main's copy of the file, the loader, enumeration A, crate at v0.29.0 | 17 true, 1 false (the second finding) |
| research/pcic_scenarios.md | 39 | the answers in task_plan.md, `scenario_output_20260717.txt`, the running build's log (1,012,101; 999,751; 69 groups), the trial's report, the atlas for the three edge segments' groups | 39 true. 1,012,101 - 12,248 - 102 = 999,751; x 14 parts = 727,818,728. Of the four groups "tried", the MUSK trial stopped at the gauge read, after its parts were written (progress.md) |
| scripts/discharge_publish_own.R | 1 | `sp_kept()` | true |
| scripts/scenario_publish.R, comments | 28 | the code | 26 true; 1 false (the memory, the sixth finding); 1 cannot tell: what S3 does in PUBLISH, traced and not run |
| scripts/scenario_publish.R, messages | 38 | the condition above each | 38 true |
| scripts/scenario_publish_lib.R, comments | 42 | the code, the answers, the tests | 42 true |
| scripts/scenario_publish_lib.R, messages | 14 | the condition above each | 14 true |
| scripts/segment_flow_check_lib.R | 5 | the code, `sfl_*` | 5 true |
| `sp_source_description` | 7 | crate's schema, `so_segment()`, `sla_class()`, research/pcic_hydrology.md | 7 true |
| `sp_source_citation` | 2 | PCIC's form in research/pcic_hydrology.md, the two fetch logs | 1 true, 1 false (the first finding) |
| receipt settings | 2 | `sp_ensemble_values()`, `sp_segments()` | 2 true |
| report lines and check names | 48 | the code that fills each, the one-group trial's report | 48 true |

Copies elsewhere, searched for each changed fact: the stored form and "not published" (two stale, the third finding);
`ssp245` and `ssp585` as partitions of the historical tree (none left outside the archive); the comment as the record of a
subset (`scripts/discharge_network_join.R` reads the comment for the build it names, which is still right); one default a scenario
(`scripts/discharge_publish.R` and the vignette speak of the historical tree); the counts 12,248, 102, 5,239, 999,751 and
727,818,728 (agree everywhere); the last period's years (agree); the citation's date (one copy, in the lib).
