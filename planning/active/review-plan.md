# Plan review of #379, before the baseline (2026-12-26)

Blockers raised: 2
Owner forks: 1

A fresh reader held the plan against the issue, its member #374, the code and the archive of move 49, running nothing. Each finding was probed before it was folded in or declined. One is a new question for the owner (18, now open decision 4); findings 7 to 9 reworded open decisions already there.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | the mutations had nothing to call: the BUILD's value checks are top-level code that reads the tree it has just written, and the comparison refuses a copy that is not its report's tree | confirmed by reading `scripts/discharge_publish.R`; every new check and the comparison's statements are functions of parts as read back, in a check lib of their own |
| 2 | Blocker | the undo could not run as written: at the build's own commit the publish report names the build before, and the upload verifies the fit files, which were not set aside | confirmed (`git show` of the report at a1f0a66c and at 5b45fbe6; no change under `R/` or `scripts/` between them); the undo names 5b45fbe6 and the whole tree is set aside, fit files included |
| 3 | Ordering | the upload refuses any change under `R/` or `scripts/` since the BUILD, with no file excepted; the comparison and the mutations first ran after it, and the restated checks sat in a file the tables source | confirmed (the upload's guard); two libs, the check lib and the comparison on the list of files no table reads, a rehearsal on the monthly table before the 6 hours, and no merge of `origin/main` between the BUILD and the upload |
| 4 | Ordering | no test turned the BUILD's new checks red before the long chain | folded: the check lib's tests are red on a planted row of each kind in Phase 2 |
| 5 | Ordering | the coverage report and its map read two bundles and ran before them | confirmed by search; Phase 4 runs the bundles first |
| 6 | Ordering | the two independent recomputations ran only after the bucket was overwritten | folded: the group rebuild's local-manifest route (it exists) and the same route added to the count, both before the upload, reports in the logs |
| 7 | Gap | decision 1 (b) was not carried through: Phase 2 still coded (a) | folded: under (b) nothing is built here |
| 8 | Gap | decision 1 understated the case and left `coverage` out | folded: the 14,874 and 3,032, `coverage` named, and that the depths' difference is unmeasured |
| 9 | Gap | decision 2 did not say all each option changes | folded: no versions in the bucket, mixed reads during the upload, the cost of waiting; the bundles are not said to describe the new build before an upload |
| 10 | Gap | nothing held the three scripts to one main-flow tree and lookup, or the daily script's class to the monthly table's mark | folded: both md5s and the class are held |
| 11 | Gap | routed `runoff_mm` in the case and the remade pick had no standing check, so two mutations could turn only the one-off comparison red; "603" was a count, not a set | folded: both are BUILD checks and count checks; the comparison holds the set |
| 12 | Gap | three readers of the monthly bundle were in neither list | confirmed by search: the gauge comparison and the scenario checks' report are rerun; the WALLY comparison reads only the gauges and names no build |
| 13 | Gap | what names the tables' columns had no step: the article's column paragraph, and the example manifest's script | folded: both are Phase 2 steps, and the article's text diff allows the planned edit and the numbers the build moved |
| 14 | Gap | the plan did not say which file sources the rule's lib | folded: the scripts do, the libs do not, the test helper loads all three |
| 15 | Assumption | the count takes the polygon's area from `768876badf` and the tables are built from `042b51cc4a`; nothing recorded that the run made again holds the same areas | partly right: the refit's report says every value but the zone shares equalled the old run's, for the run before it was lost; Phase 3 compares the two runs' areas polygon by polygon and lays out the count's own data root |
| 16 | Assumption | "identical" and "times the ratio" could not all hold exactly | folded: tolerances stated once; the balance's `runoff_mm` is not computed again; the polygon's area stays in m² |
| 17 | Assumption | leaving the rule's lib unedited does not keep the catchment tree's code list unchanged, since two help files are in it | confirmed (`trait_code_files`); said under "Decided at the gate" |
| 18 | Scope | leaving the gauge scores on the stations file's area was decided silently, with a difference readers can see at 8 gauges | the owner's: open decision 4 |
| 19 | Acceptance | the read of the upper Bulkley's segments had no checkbox | folded: Phase 4, with what it must show |
| 20 | Acceptance | "53,833 segments" is not what the tables show: 22 have neither source and no row | confirmed (the count's report); 53,811 carry the mark |

Lesser points under 18, kept as decided: the readers do not return `area_source`; the table the network join reads moves across two builds at its reload, which Phase 4 now says.

Checked and found right by the reviewer: every row of both segment tables has a polygon; the readers select columns by name; `wet_db_load()` already refuses a table with other columns; the reports are committed in the order the guards need; crate's release comes before any table; taking the rule's lib off the list is what its test requires and reaches nothing else on it; the count would scale twice after the upload; the Gosnell reports come before the comparison article's bundle; the three Bulkley gauges of the monthly bundle are not in the case; the network join's 4,532,843 rows stand. Not checked: anything in the database, crate's repository, the other projects' code.

## Files the plan names

```
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/discharge_publish.R
scripts/discharge_publish_lib.R
scripts/discharge_publish_own.R
scripts/segment_group.R
scripts/segment_lut_area.R
scripts/segment_lut_area_lib.R
scripts/segment_traits_lib.R
scripts/segment_area_compare.R
scripts/pcic_routed_lib.R
scripts/vignette_data_lib.R
scripts/pcic_coverage.R
scripts/pcic_coverage_map.R
scripts/scenario_basis.R
scripts/gauge_monthly_compare.R
scripts/pcic_routed_compare.R
scripts/discharge_network_join.R
scripts/departure_site.R
scripts/station_regulation.R
scripts/wally_compare.R
R/wet_segment_monthly.R
R/wet_segment_daily.R
R/wet_segment_traits.R
R/wet_db_load.R
R/wet_catalog.R
R/wet_source_pick.R
inst/receipt/discharge_fwa_v1.yaml
inst/extdata/discharge_manifest.json
inst/vignette-data/segment_values.rds
inst/vignette-data/segment_map.rds
inst/vignette-data/monthly_values.rds
inst/vignette-data/chinook_sites_values.rds
data-raw/segment_vignette_data.R
data-raw/segment_vignette_map.R
data-raw/monthly_vignette_data.R
data-raw/chinook_sites_data.R
data-raw/readme_figure.R
data-raw/discharge_fixture.R
tests/testthat/test-publish_own.R
tests/testthat/helper-discharge.R
tests/testthat/test-wet_db_load.R
tests/testthat/test-vignette_data.R
vignettes/segment-discharge.Rmd
vignettes/articles/flow-change-sparse-gauges.Rmd
man/figures/readme-pick.png
data/checks/segment_output_20260717.txt
data/checks/segment_daily_output_20260717.txt
data/checks/discharge_publish_20260717.txt
data/checks/segment_lut_area.txt
data/checks/segment_group_BULK_20260717.txt
data/checks/segment_group_BULK_published_20260717.txt
data/checks/segment_group_SALR_20260717.txt
data/checks/pcic_coverage_20260717.txt
data/checks/scenario_basis_20260717.txt
data/checks/gauge_monthly_compare_20260717.txt
data/checks/discharge_network_join_20260717.txt
data/checks/departure_site_gosnell_bulk_20260717.txt
data/checks/departure_site_gosnell_morr_20260717.txt
research/discharge_publish.md
research/catchment_traits_segments.md
research/segment_group.md
research/pcic_scenarios.md
research/water_balance_method.md
research/README.md
research/pcic_coverage.png
DESCRIPTION
NEWS.md
README.md
CLAUDE.md
planning/backlog.md
```
