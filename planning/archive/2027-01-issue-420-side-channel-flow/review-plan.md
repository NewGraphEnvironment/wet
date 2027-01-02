Plan review for #420 (2027-01-01), two reviews by fresh readers, each finding probed before it was folded in
Blockers raised: 1
Owner forks: 0
Second review blockers: 1
Second review owner forks: 0

## First review

| finding | verdict |
|---|---|
| Blocker: the width share pairs a side channel with main flow in the same river polygon, and no pair exists | confirmed (0 of 21,579 in the province); paired by distance and watershed code instead, all 105 in BULK and QUES within 420 m |
| "The river's flow" not defined | folded: the paired segment, the same source on both sides |
| the kinds do not give both splits of the 96,431 | folded: a table by edge type, code and tree, both splits its sums |
| the area check leaves out the segment's own land | confirmed (identity exact on 53,196 tree segments); folded |
| the walk's rules missing (no lookup row, nothing entering, off the tree, where it stops) | folded |
| segments enter from other watershed groups | confirmed, 89 segments (the review counted 52); the whole tree is read |
| no tolerance on the width check; the share's formula not written | folded |
| "needed" declined in one phase and wanted in another | folded: what each group means is stated, with no size threshold |
| the script listed before it exists | folded |
| the gauge's nearest line is outside the 96,431 | confirmed (86106616, 11 m, no lookup row); the report names the snapped segment and the distance |
| a connector carries more than the stream just above it | folded |
| 86,569 side-channel segments have no lookup row | confirmed; one line in the report and the filed issue |
| the scenarios' flow; the open fork issue on the share; what not to edit | folded |
| "less each year" at 08GE001 | wrong in findings, corrected: falling after 1978 |
| the 118 of 165 connectors not reproduced | its definition written down |

## Second review, of the corrected plan

| finding | verdict |
|---|---|
| Blocker: the walk's check misses the land of segments it passes through | confirmed: 276 of 1,888 off-line tree segments in six groups miss it as worded, 0 with that land counted; folded |
| that check not listed as one that stops the run | folded, on a trial too |
| two planted faults could trip nothing | folded: where each is planted, and the check that catches it |
| "nearest 1250, or 1000" reads two ways | folded: the nearer of the two, ties by id |
| routed classes incomplete; "a stream enters" has no rule; unlisted edge types | folded |
| yearly shares need whole years | folded: 1980 to 1982 only |
| the tree's md5 does not cover `downstream_id` | folded: a second md5, in the new library |
| waterbody connections get no answer | folded |
| a minute is tight for the width check | confirmed (185,157 segments); about 2 minutes allowed |
| the third estimate replaces the one the issue named | kept, and said plainly in the plan, the report and the filed issue |

The reviewer tried the width check on two groups at 5 points: medians 0.999 and 1.001 of the atlas's, over 99 % within 20 %.

## Files the plan names

scripts/side_channel_flow.R
scripts/side_channel_flow_lib.R
tests/testthat/test-side_channel_flow.R
data/checks/side_channel_flow.txt
scripts/discharge_publish_own.R
tests/testthat/test-publish_own.R
tests/testthat/test-worker_exports.R
scripts/segment_lut_area.R
scripts/segment_lut_area_lib.R
scripts/segment_depth_lib.R
scripts/pcic_routed_lib.R
scripts/wb_fit_lib.R
R/wet_source_pick.R
R/wet_station_list.R
data/checks/discharge_publish_20260717.txt
data/checks/station_snap_compare_20260717.txt
research/water_balance_method.md
research/catchment_traits_segments.md
research/discharge_publish.md
research/README.md
CLAUDE.md
NEWS.md
