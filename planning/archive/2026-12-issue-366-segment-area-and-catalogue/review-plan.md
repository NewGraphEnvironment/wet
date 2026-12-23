# Plan review of #366 (2026-12-22)

Blockers raised: 1
Owner forks: 0

One independent reviewer, given the plan, the issue, its members and the code. Its main claims were probed before folding; the verdict on each finding:

1. **Blocker, folded.** The defaults of decisions 2, 3 and 4 contradicted each other: with 2 unanswered there was no rule for the issues 3 files. Decisions 3 and 4 now apply only where 2 is (a), and the unanswered case files one issue with the open question.
2. **Gap, folded.** "Behaves as before" clashed with refusing another tree's manifest. The ID check and the both-given refusal apply only when the caller names `tree`.
3. **Gap, folded.** A top-level list of the trees would read constants from files that load later, since `DESCRIPTION` has no Collate field (checked). It is a function.
4. **Gap, folded.** The fork's open issue already records this. Probed: its 71,402 reproduces exactly, as 53,848 on their own line and 17,554 off it. The decision on a report is dropped for a comment there, and the figure is now an independent check.
5. **Acceptance, folded.** Nothing measured the falls #364 describes. Probed: 4,053 as published, 1,773 under the rule, 0 on the Bulkley. In the plan and in decision 2.
6. **Assumption, folded.** The tree's area is itself a placement rule, with limits (read in the fork's research file). Stated, and counted in Phase 2.
7. **Gap, folded.** The rule departs from the product's design, which refuses an area from the tree. Named in decision 2 and Phase 3.
8. **Gap, folded.** The help for flow readers was missing.
9. **Gap, folded.** The status `own` needs explaining; done in the help, not in the shared lib.
10. **Gap, folded.** Which part of `CLAUDE.md`, and the shared rule's change at its source.
11. **Gap, folded.** The list of lookup readers has a home, comes first, and searches the snap's output too.
12. **Gap, folded.** Inputs, frame and fwapg commit named.
13. **Gap, folded.** The snap and the fit are untouched, said under the decisions; the two waiting umbrellas are named.
14. **Gap, folded.** The export edit's rebuild timing moved to the decisions. Probed: files in both trees' lists changed since their live builds, so each needed a BUILD already, and the findings are corrected.
15. **Gap, folded.** The project that asked is told what replaces the internals.
16. **Ordering, folded.** The conditional last phase is gone; answers (b) or (c) to decision 3 re-plan before Phase 3.
17. **Ordering, folded.** The owner answers on probe numbers, so Phase 2 compares them with the report's.
18. **Acceptance, folded.** Boxes that could not be ticked are reworded, and each Phase 1 box names the answers it applies to.
19. **Scope, folded.** Decision 2 says the own-codes sum was tried.

**Declined in part:** the reviewer would drop decisions 3 and 4 as well. The move's issue names both as the owner's, so they stay, reworded for a reader who does not know the code.

## Files the plan names

R/wet_catalog.R
R/wet_segment_traits.R
R/wet_air_daily.R
R/wet_db_load.R
R/wet_segment_monthly.R
R/wet_segment_daily.R
R/wet_station_snap.R
R/wet_source_pick.R
NAMESPACE
DESCRIPTION
_pkgdown.yml
man/wet_catalog.Rd
man/wet_db_load.Rd
man/wet_segment_traits.Rd
man/wet_segment_monthly.Rd
man/wet_segment_daily.Rd
tests/testthat/test-wet_catalog.R
tests/testthat/test-segment_traits_lib.R
tests/testthat/test-air_publish_lib.R
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/air_publish_lib.R
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/discharge_publish.R
scripts/segment_group.R
scripts/pcic_routed_lib.R
scripts/station_regulation_lib.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_traits.R
scripts/vignette_data_lib.R
data/checks/segment_traits_768876badf.txt
data/checks/air_publish_2025.txt
data/checks/discharge_publish_20260717.txt
data/checks/temp_baseline_frame.txt
inst/extdata/temp_loggers
research/catchment_traits_segments.md
research/discharge_publish.md
research/README.md
CLAUDE.md
planning/backlog.md
