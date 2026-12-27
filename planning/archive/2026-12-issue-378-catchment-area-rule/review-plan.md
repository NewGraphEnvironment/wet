# Plan review of #378, before the baseline (2026-12-24)

Blockers raised: 5
Owner forks: 0

A fresh reader held the plan against the issue, its member and the code, running nothing. Each finding was probed before it was folded in. None is a new owner's question; findings 20 to 23 reworded open decisions already there.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | the compare script reads the build's report at HEAD, and the plan ran it before that report was committed | confirmed; Phase 4 reordered |
| 2 | Blocker | a second BUILD refuses, since the first rewrites a tracked report, and it deletes the first tree | confirmed (`scripts/segment_traits.R`, the dirty check and the unlinks); the steps between the two are written out |
| 3 | Blocker | the count's run before the upload leaves a tracked report holding a FAIL, which blocks the build | confirmed; that report goes to the logs and the tracked one is restored |
| 4 | Blocker | reversing the class cannot turn the one-polygon check red | confirmed by reading: those rows then agree with their polygon's others; the check has its own mutation |
| 5 | Blocker | a planted BUILD would delete the good tree | confirmed; mutations run on a copy of the parts as read back |
| 6 | Ordering | the compare function sat in a lib the build sources, so a fix to it would stale the tree | confirmed; it has its own lib |
| 7 | Gap | the inputs were listed after the first step that needs them, without the stations file, and a reduced bundle passes for a full run | confirmed: the bundle carries `_complete`; moved to Phase 3 |
| 8 | Gap | where the earlier parts come from | folded in |
| 9 | Gap | the count should refuse a province run other than the live tree's | folded in |
| 10 | Gap | the build and the count could roll the tree's md5 up over different groups | not so today (the same 246 groups in both, none empty); the roll-up is shared all the same |
| 11 | Gap | which script sources the rule's lib | folded in, with the test helper |
| 12 | Assumption | R's `<` follows the locale | folded in; the comparison is the database's, under `COLLATE "C"` |
| 13 | Gap | two more places state the version rule | confirmed in crate's note on dataset IDs and `research/discharge_publish.md`; both are in the plan |
| 14 | Gap | the project to tell was not named | it is public, so it is named |
| 15 | Gap | PR #337 may merge first | folded in |
| 16 | Gap | the manifest's sentence that the traits equal the baseline's at every station | folded in |
| 17 | Acceptance | "every count equals the earlier report" holds for numbers, on the same stations file and discharge build | folded in |
| 18 | Gap | answer 1 (c) breaks two more checks | folded in |
| 19 | Gap | answers 2 (b) and 2 (c) need more than a function | folded in; 2 (c) is planned again |
| 20 | Gap | holding the upload with a new column had no branch | folded in, and decision 4 says so |
| 21 | Acceptance | the undo was described as easier than it is | confirmed: at 02341dad no listed file had changed and the report names the old tree; decisions 3 and 4 say what an undo takes |
| 22 | Scope | 3 (a) changes a written rule | said in the decision |
| 23 | Wording | three phrases in the open decisions | reworded |

## Files the plan names

```
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/segment_lut_area.R
scripts/segment_lut_area_lib.R
scripts/air_point_compare.R
scripts/air_point_compare_lib.R
scripts/segment_point_trees.R
scripts/discharge_publish_own.R
scripts/temp_baseline_lib.R
R/wet_segment_traits.R
R/wet_segment_monthly.R
R/wet_segment_daily.R
R/wet_db_load.R
R/wet_catalog.R
R/wet_source_pick.R
inst/receipt/catchment_fwa_v1.yaml
inst/extdata/traits_example.csv
data-raw/traits_example_data.R
tests/testthat/test-segment_traits_lib.R
tests/testthat/test-segment_lut_area_lib.R
tests/testthat/test-wet_segment_traits.R
tests/testthat/test-wet_db_load.R
tests/testthat/test-air_publish_lib.R
tests/testthat/test-publish_own.R
data/checks/segment_traits_768876badf.txt
data/checks/segment_lut_area.txt
data/checks/segment_point_trees.txt
data/checks/temp_baseline_frame.txt
research/catchment_traits_segments.md
research/temperature_network_model.md
research/discharge_publish.md
research/README.md
DESCRIPTION
NEWS.md
CLAUDE.md
```
