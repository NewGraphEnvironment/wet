# Plan review for #406, backlog move 55: the Fraser's scenario flows published

Blockers raised: 2
Owner forks: 3

One reviewer read the plan against #406, #398, their comments and the code on 2026-12-30, before the baseline, and wrote
nothing. Each finding was probed against the code or the reports before it was folded or declined. The three owner forks
are findings 7, 8 and 25, written under "Open decisions" in `task_plan.md`.

## Blocker

1. **Phase 5's read-back had no line to equal.** It named the Fraser at Hope (08MF005), which is in neither
   `data/checks/scenario_output_20260717.txt` nor rule 5's report (0 matches in each), and a later period's default flow,
   which the report does not print: it prints the median of the six models' changes. **Folded:** Phase 5 reads one of the
   73 gauges, 1981–2010, the year, the default forcing, against the report's `base m3/s`, and six model reads whose
   changes' median is its `d m3/s`.
2. **The flow check's lib scales a row only for `wet_balance`.** `scripts/segment_flow_check_lib.R` lines 112 and 123
   branch on that name, so every row of the 11,806 segments scaled to the main-flow tree's area would fail under a new
   source; and `sfc_rule()` needs the polygons' codes and areas, which the flow tables' build takes from the province
   run's files. **Folded:** Phase 4 edits the lib and its test so the scaled sources are a named set, and names the
   province run's files as the areas' source, the independent one.

## Gap

3. **The loader's rule had no stated key, and the tests rename the dataset.** Confirmed at
   `tests/testthat/test-wet_db_load.R` lines 8 to 13. **Folded:** the key is the catalogue's tree ID, which survives the
   rename; tests load under a throwaway schema. Nothing else in the loader breaks with several periods and forcings (the
   key ends in `period`, the delete is by scenario, the partial index is not unique).
4. **`wet_segment_sources()` by scenario would break callers.** Its callers are the reader, `scripts/pcic_routed_lib.R`
   and the reader's tests, whose mock takes one argument and which expect each store's own error for an unknown scenario.
   **Folded:** the function keeps its signature and gains a row; a second lookup maps a scenario to its dataset; an
   unknown scenario falls through.
5. **Where the two new arguments go.** `wet_segment_read()` is called with eight arguments by position. **Folded:** after
   `catalog`, `NULL` by default, in both functions.
6. **How a read finds the default forcing.** A parts read opens every part of the scenario and source, seven under answer
   5 (a), and neither store filters on period or forcing. **Folded:** a default read opens the default forcing's part
   alone and stops on a row that is not the default; both stores filter on the period; the error texts name the right
   tree; the loader's documentation says the annual default of a pathway needs a period.
7. **Decision 5 did not ask the ensemble's statistic** (an owner fork). #406 and #398 both ask it, and
   `research/discharge_publish.md` calls the forcing "an ensemble mean". **Written under "Open decisions":** decision 5
   offers the median, the mean, and the median with the lowest and highest, and says in its question that the default
   row's months need not add up to its year.
8. **Decision 11 folded the bucket's opening in with no options** (an owner fork). **Written under "Open decisions":**
   decision 12, who opens the prefix, what it makes readable, how it is undone.
9. **Decision 5 gave rows and no size.** `research/discharge_publish.md` gives today's monthly dataset as 102,790,688
   rows in 1.16 GB. **Folded:** estimates at that rate on each option, and the Postgres row counts. From it also: the
   loader gains `forcing`, since a part's code is not a watershed group and a one-pathway load would fetch all seven parts.
10. **Decision 6 (a) promised documentation no checkbox wrote.** **Folded:** a checkbox in Phase 3 for the worked change.
11. **The gauge check needs the gauges' segments, which the scenario report does not print.** They come from the gauge
    bundle. **Folded:** the bundle is an input held to rule 5's md5, read from git history once the refit replaces it;
    the bullet that said the refit cannot stop the build is reworded to say how.
12. **Phase 1 took the polygons' md5 from the report.** **Folded:** it is recomputed from the database, and each
    accumulation's polygons are held to it.
13. **Nothing read the built tree through the readers unless it was uploaded.** **Folded:** Phase 4 reads the local
    manifest through `wet_catalog()`, the verify, the reader and the loader, and checks each row's watershed group.
14. **Two test files were conditional or unnamed.** The segment readers the script calls start workers, so
    `tests/testthat/test-worker_exports.R` counts it; under answer 4 (b)
    `tests/testthat/test-scenario_output_lib.R` goes red. **Folded:** the first is unconditional, the second is in "What
    another answer changes".
15. **The documentation would call a tree published before it is.** **Folded:** built and not uploaded, the help names
    three published trees and the news says so; Phase 5 changes both.
16. **Smaller items.** **Folded:** the helper file's name; the fwapg commit from `WET_FWAPG_COMMIT`; what the ensemble
    row carries in `coverage` and `area_source`; the receipt summary's name; where the crate work is done; two limits
    from `research/pcic_scenarios.md`.

## Ordering

17. **Two facts decisions 6 and 8 lean on were to be counted after the answers.** **Folded, by a read-only count of the
    kept accumulations on 2026-12-30:** no run has a polygon-month of zero 1981–2010 depth, so a percent has a value on
    every row; two of rule 5's 73 gauges (08JD006, 08JE001) are not wholly covered, the lower at 0.9946. Coverage is
    identical across the twelve runs' 1981–2010 accumulations. The decisions say so, and Phase 1 makes the counts again
    by the lib.
18. **Decision 10's default stopped before Phase 3, which does not need crate's release.** **Folded:** it stops before
    Phase 4.
19. **Two items sat after the steps that need them.** **Folded:** the own-list gains the lib in Phase 1; the receipt's
    declaration comes before the build.

## Assumption

20. **Confirmed by the reviewer:** the key is made again from the report's lines (ACCESS1-0, RCP 4.5, 1981–2010 gives the
    kept file's suffix); the accumulation code's md5 is the report's as the code stands; every row count holds; every
    proposed name passes the parsers; only `segment_monthly`'s schema carries projection wording.
21. **Not confirmed by the reviewer.**
    - The owner's answer of 2026-12-25 on crate's release. **Declined:** it is in the archived plan of #378, "Decided by
      the owner", item 5.
    - The edge's count of three. **Stands as written:** Phase 1 counts it, and another count comes back as a question.
    - Coverage identical across the models. **Now measured** (finding 17).
    - The accumulation's area equal to the province run's. **Folded:** a check in Phase 4.
    - Whether parts of 52 million rows write identically twice, and whether duckdb's median is the formula to the last
      bit. **Folded:** written and checked a period at a time; the median by a formula written out; two builds compared.
22. **Inaccurate.** `so_key()` takes the version from the lib, so it is compared with the report's line; the logs had
    three places and now have one. **Folded.**

## Scope

23. **One pull request** is defensible once the tree is read through the readers (finding 13). **Kept**, and the reason
    is reworded.
24. **Not asked for:** holding PNWNAmet's accumulation (**folded:** 48 are held); and decision 10 did not say that
    today's schema's notes change (**folded** into its question).
25. **Decision 6 lacked "rows of its own"** (an owner fork), which #398 offers. **Written under "Open decisions"** as
    option (d).

## Acceptance

26. **The gauge check's "its change" was ambiguous.** **Folded:** the report's numbers are the six models' own changes'
    median, lowest and highest; a gauge answer 7 leaves out is counted and held from the accumulation.
27. **The ensemble check needed a tolerance or a formula.** **Folded.**
28. **"Complete and no more" could read its own output.** **Folded:** the expected set is the check's own query, its
    count held to the scenario report's.
29. **Phase 1 had no artifact.** **Folded:** logs and `findings.md`.

## Text a public repository should not carry

None found by the reviewer in the three planning files.

## Files the plan names

```
planning/backlog.md
DESCRIPTION
NEWS.md
README.md
CLAUDE.md
R/wet_catalog.R
R/wet_db_load.R
R/wet_segment_monthly.R
R/wet_segment_daily.R
man/wet_catalog.Rd
man/wet_db_load.Rd
man/wet_segment_monthly.Rd
man/wet_segment_daily.Rd
scripts/scenario_publish.R
scripts/scenario_publish_lib.R
scripts/scenario_output.R
scripts/scenario_output_lib.R
scripts/scenario_basis_lib.R
scripts/segment_flow_lib.R
scripts/segment_flow_check_lib.R
scripts/segment_lut_area_lib.R
scripts/segment_lut_area.R
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/pcic_routed_lib.R
scripts/air_publish_lib.R
scripts/temp_trait_candidates_lib.R
scripts/temp_flow_lib.R
scripts/discharge_publish.R
scripts/discharge_publish_own.R
scripts/wb_fit_lib.R
tests/testthat/helper-scenario.R
tests/testthat/helper-discharge.R
tests/testthat/test-scenario_publish_lib.R
tests/testthat/test-scenario_output_lib.R
tests/testthat/test-segment_flow_check_lib.R
tests/testthat/test-wet_catalog.R
tests/testthat/test-wet_db_load.R
tests/testthat/test-wet_segment_monthly.R
tests/testthat/test-wet_segment_daily.R
tests/testthat/test-publish_own.R
tests/testthat/test-worker_exports.R
data/checks/scenario_output_20260717.txt
data/checks/scenario_basis_20260717.txt
data/checks/segment_output_20260717.txt
data/checks/scenario_publish_20260717.txt
inst/receipt/discharge_scenario_fwa_v1.yaml
inst/vignette-data/monthly_values.rds
research/pcic_scenarios.md
research/discharge_publish.md
research/README.md
```
