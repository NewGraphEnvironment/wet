# Plan review — Backlog move 59: A stream network object for a region (#419)

Blockers raised: 1
Owner forks: 2

One reviewer read `task_plan.md` on 2027-01-01 against #419 and #412 as fetched that day, the code the plan names and the installed SSNbler and SSN2, and returned 23 numbered items: one Blocker, four on Ordering, nine Gaps, two on Acceptance, three Assumptions, one on Scope, two Gaps and one sound reading on the open decisions. Each was probed before it was folded in or declined. No second review was run: the review raised owner forks, so the plan goes to the owner either way.

## Findings and verdicts

1. **Blocker. The gauge snap on a read-only session.** `wet_station_snap()` makes temporary tables, and the plan put it on a connection set read-only. Confirmed by trying it: "cannot execute CREATE TABLE in a read-only transaction". Folded: two connections, a plain one for the snap alone; the findings line that said otherwise is corrected.
2. **Ordering. Edits to keyed files after the long run.** Both new scripts are in the object's key, so a fix after the run builds it again. Confirmed by the plan's own key. Folded: the code review precedes the run, the plan says what a later edit costs, and Validation reads the object back at the branch's head.
3. **Ordering. The planted faults were listed before the build they read.** Confirmed. Folded: the switch is written with the script, and the plants run after the build and the rerun.
4. **Ordering. When the build moves into place.** The two builds, the model and the stored record had no stated order. Folded: one sequence, and a failure at any step leaves nothing under the key.
5. **Ordering. No rehearsal before the long run.** The prediction-site steps have not run here at this size. Folded: a trial on one tributary, with no report and nothing under a key, which also times those steps.
6. **Gap. The distance check could not be computed where the walk is zero, and two plants could not stop on their own check.** Confirmed: the matrices between the two kinds of site are one direction each, so a flow-connected pair holds a zero. Folded: connection is the pattern of zeros and runs first; distance is relative on the other entries; count runs before point; each plant says what it alters.
7. **Gap. "The four blocks of distances" and "distance files" were not defined.** Confirmed from the installed function: three matrices a network, and the kriging library's file md5s cover one directory of the two. Folded: the blocks are named, a helper covers both directories, and what sits under the key is listed.
8. **Gap. The matrices' layout was not stated.** Folded as read from the installed function, to be confirmed on the trial against the toy-tested walk.
9. **Gap. Helpers the build needs were not named.** Confirmed file by file. Folded: each is named with how it is taken; the water file is read alone, since the loader would also want the air file.
10. **Gap. The observation table's id column.** Confirmed in the kriging library: it names paths by `station_number`. Folded.
11. **Gap. The reader could not be tested as signed.** Folded: it takes a root, a report and the code files, with defaults.
12. **Gap. A failed check on a cached object.** The wording could be read as removing the cache. Folded: a failure on a build removes the build; on a cached object it stops and leaves the cache; a plant alters the copy in memory.
13. **Gap. #412 says flow connection against the frame, the plan said against the tree.** Folded: both. The tree for every pair, and the baseline's frame for the region's gauges it holds on the same segment.
14. **Gap. A clause in `CLAUDE.md` still calls the region's object unbuilt.** Confirmed at the kriging's paragraph. Folded into that checkbox.
15. **Acceptance. Five plants for five checks, with none for the first.** Folded: six checks, six plants, one each.
16. **Acceptance. A region of several outlets is not proved by the Bulkley.** Confirmed: it has one. Folded: the plan, the report and the research file say the path is tested on toy trees only.
17. **Assumption. "Under an hour" a build.** Nothing measures the prediction-site steps. Folded: the claim is gone from the owner's option, and the trial gives the figure.
18. **Assumption. Network numbers in the content md5.** SSNbler's numbering is not shown to repeat between builds. Folded: a network is known by its outlet's segment.
19. **Assumption. The loader needs both cache files.** Folded with 9: the build reads the water file alone.
20. **Scope, the owner's. Logger sites as observation sites.** The issues say "the stations" and count the gauges; the plan had added 17 logger sites. Not decided here: written as open decision 3, with the plan's choice as what happens if it is not answered.
21. **Gap, the owner's. The larger-basin option was not carried by the phases.** Confirmed: the basin table holds one row, and nothing about another basin is measured. Not decided here: open decision 1's second option now says what choosing it changes, and Validation says which line it moves.
22. **Gap. Two options named an action without saying what it is.** Folded: each says the issue is public and can be closed.
23. **Sound.** Both original questions can be answered without code, and each has a default.

Checked and found sound, with nothing to change: `tkg_afv()` takes what `ssr_region()` returns; two sites on one segment break nothing reused; one call writes all three matrices; no node of the Bulkley takes more than two segments; the installed packages are the ones the plan names; the kriging network's key is untouched and no code list is staled; the worker-exports test is rightly left alone; the article's bundles, the logger placements, the published midpoint's recipe and the catchment tree's digest line are as the plan says; the arithmetic is right.

## Files the plan names

```
planning/backlog.md
scripts/temp_kriging_network_lib.R
scripts/temp_kriging_network.R
data/checks/temp_kriging_network.txt
scripts/temperature_basins.csv
scripts/vignette_map_lib.R
data-raw/temperature_vignette_map.R
inst/vignette-data/temperature_map.rds
inst/vignette-data/temperature_values.rds
scripts/temp_fill_validate.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_lib.R
scripts/wb_fit_lib.R
R/wet_station_snap.R
R/wet_logger_daily.R
inst/extdata/temp_loggers/ubr_20261204_placement.csv
inst/extdata/temp_loggers/ubr_20261204_sites.csv
inst/extdata/temp_loggers/nhg_15053907_placement.csv
inst/extdata/temp_loggers/nhg_15053907_sites.csv
R/wet_segment_traits.R
R/wet_catalog.R
scripts/segment_traits_lib.R
scripts/segment_traits.R
scripts/segment_point_trees.R
data/checks/segment_traits_768876badf.txt
tests/testthat/test-publish_own.R
tests/testthat/test-worker_exports.R
tests/testthat/test-temp_kriging_network_lib.R
scripts/ssn_region_lib.R
scripts/ssn_region.R
tests/testthat/test-ssn_region_lib.R
data/checks/ssn_region_bulkley.txt
scripts/discharge_publish_own.R
research/temperature_network_model.md
research/README.md
CLAUDE.md
NEWS.md
```
