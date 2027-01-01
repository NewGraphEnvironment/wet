# Plan review for #417 (2027-01-01)

Blockers raised: 0
Owner forks: 0

One fresh reader, over the plan, the issue, its two members, the code and move 53's branch. It added no question for the owner; two findings (4 and 12) reworded the one the issue already gives them.

## Findings

1. **Acceptance: no test caught a default left on the bucket.** Folded: the four constants are held to their new addresses written out.
2. **Acceptance: the scan for comparisons would flag the plan's own fix, and named no exceptions, operators or skip.** Folded: direct arguments only, the operators, the three exceptions, the chunks of the article, the skip, and what it must have read.
3. **Gap: the HYDAT message did not get a person to a working file.** Confirmed in tidyhydat's source. Folded: unzip, name, folder; under (b), wet does both.
4. **Gap: (a) dropped the full check a download gets today, and the owner was told otherwise.** Confirmed (`R/wet_hydat.R`, `integrity = TRUE`); timed at 33 s. Folded: the check stays as an argument, and the decision says so.
5. **Ordering: correcting comments could ask for the flow tables again.** Confirmed: `scripts/wb_fit_lib.R` and `scripts/pcic_routed_lib.R` are not on the publish list. Folded as decision 8.
6. **Assumption: the reason for listing `R/wet_hydat.R` was incomplete.** Confirmed (`scripts/wb_shape_daily.R:144`). Folded: both fit scripts named, and what the entry holds on.
7. **Assumption: "keeps nothing" rests on a setting, not an overwrite.** The policy was read with its times to live, which the reader could not do. Folded: worded as no copy between requests, and one overwritten part is read after move 53's upload.
8. **Gap: the box that reads the cache policy gave no command.** Folded into `findings.md`.
9. **Ordering: the (b) box sat after the commit.** Folded: moved beside what it replaces.
10. **Gap: stale text not named.** The two comments in `R/wet_pcic_years.R` are folded; `README.md`'s pointer to tidyhydat stays on purpose, decision 7.
11. **Gap: merge conflicts with move 53.** Confirmed in its diff. Folded: the entry goes mid-list, and Phase 1 keeps its wording.
12. **Scope: with no answer the plan built (a) and closed #405, where the issue gives no fallback.** Folded: with no answer batch 72 is not built and #405 stays open.

Checked and found right: every comparison listed in `findings.md`, the load order in `R/`, that both reached lists need the entry, the code lists, and that either merge order works.

## Files the plan names

R/wet_catalog.R
R/wet_segment_monthly.R
R/wet_air_daily.R
R/wet_segment_traits.R
R/wet_pcic_years.R
R/wet_hydat.R
man/wet_catalog.Rd
scripts/discharge_publish_lib.R
scripts/air_publish_lib.R
scripts/scenario_publish_lib.R
scripts/segment_traits_lib.R
scripts/segment_group.R
scripts/segment_lut_area.R
scripts/wb_run_published.R
scripts/vignette_data_lib.R
scripts/discharge_publish_own.R
scripts/wb_output.R
scripts/wb_stations.R
scripts/wb_shape_daily.R
scripts/wb_fit_lib.R
scripts/pcic_routed_lib.R
tests/testthat/test-wet_catalog.R
tests/testthat/test-wet_pcic_years.R
tests/testthat/test-wet_segment_traits.R
tests/testthat/test-scenario_publish_lib.R
tests/testthat/test-publish_report_live.R
tests/testthat/test-vignette_data.R
tests/testthat/test-wet_hydat.R
tests/testthat/helper-hydat.R
tests/testthat/test-publish_own.R
tests/testthat/helper-code_walk.R
vignettes/segment-discharge.Rmd
research/discharge_publish.md
research/pcic_scenarios.md
research/README.md
README.md
CLAUDE.md
NEWS.md
