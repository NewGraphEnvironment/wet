# Plan review for #280 (move 33, batch 38: the catchment traits in Postgres)

Blockers raised: 0
Owner forks: 2

A Plan agent reviewed `task_plan.md` against #280, #274 and the code at 283b6655 (2026-12-05), before the baseline. Each finding was probed against the code; all were folded into `task_plan.md` except where marked.

- **G1 Gap, folded.** `keep <- if (tb$col == "month") …` (`R/wet_db_load.R:86`) errors on an `NA` column, and `!setequal(keep, tb$values)` (line 147) would mark a whole traits load as a subset. Probed: confirmed from the code. Plan: `keep <- NULL` for a no-time dataset, line 134's SQL with `WHERE` only when there is a filter.
- **G2 Gap/Acceptance, folded.** The time term is always in today's filter (line 112), so a group-only discharge load records `month IN (0, …, 12) AND watershed_group_code IN ('SALR')`, and no test holds that string exactly. Probed: confirmed (only `month IN (0) AND pick` is held exactly). Plan: the rule "time term always present for a timed dataset", and an exact test of the group-only subset.
- **G3 Gap, folded.** The new refusal of parts lacking the id column was untested. Plan: a database-free test on a relabelled discharge fixture, and `wet_dataset_id_col()` called before any fetch.
- **G4 Acceptance, folded.** The third guard mutation (drop the time term's removal) only produced a syntax error. Plan: six mutations, each pinned to the expectation it turns red.
- **A1 Acceptance, folded.** The AAAA rows carry no `NA`; segment 6 (BBBB) does. Probed: confirmed in `inst/extdata/traits_example.csv`. Plan: the value comparison also on the whole load, `expect_identical` against the CSV read with the example's colClasses.
- **A2 Assumption, folded.** The plan said three files under `R/`; the move edits two (`R/wet_db_load.R`, `R/wet_segment_monthly.R`). Decision 2's wording corrected; its conclusion stands.
- **A3 Assumption, folded into findings.** `scripts/discharge_publish_lib.R:127,145` also call `wet_timebase()`, with discharge IDs only. Probed: confirmed by grep. The `pick` duplicate check would misbehave for a future no-time dataset with `pick`; noted, not generalised.
- **A4 Assumption, folded.** `test-wet_db_load.R` already holds database-free tests CI runs, so the loader facts move there; `test-wet_segment_traits.R` only flips.
- **A5 Assumption, folded.** A group load replaces the scenario, so a traits group load holds only those groups; stated in roxygen and `CLAUDE.md`.
- **S1 Scope, folded into open decision 2.** A third option: merge after the air upload, rerun only the catchment BUILD (about 6 min, `research/catchment_traits_segments.md`). Probed: the build time confirmed. Option (a) can leave the PR open indefinitely; said. Decision 1's alternative now places the group before the segment.
- **S2 Scope, folded.** `research/catchment_traits_segments.md` has no Postgres sentence to revise (one is added, dated); `research/discharge_publish.md` §Postgres gains one; `_pkgdown.yml`'s section `desc`; `CLAUDE.md`'s Publishing paragraph checked and left.
- **O1 Ordering, folded.** Where the id-column call and its check sit in the loader.

Owner forks (left under `## Open decisions` in `task_plan.md`): the traits table's primary key; when the merge lands against the air and catchment uploads, or which BUILDs rerun.

## Files the plan names

R/wet_db_load.R
R/wet_segment_monthly.R
R/wet_segment_traits.R
inst/extdata/traits_example.csv
tests/testthat/test-wet_db_load.R
tests/testthat/test-wet_segment_traits.R
tests/testthat/helper-fwapg.R
tests/testthat/helper-discharge.R
man/wet_db_load.Rd
scripts/air_publish_lib.R
scripts/segment_traits_lib.R
scripts/discharge_publish_own.R
scripts/discharge_publish_lib.R
data/checks/air_publish_2025.txt
data/checks/segment_traits_768876badf.txt
CLAUDE.md
research/catchment_traits_segments.md
research/discharge_publish.md
_pkgdown.yml
NEWS.md
planning/backlog.md
