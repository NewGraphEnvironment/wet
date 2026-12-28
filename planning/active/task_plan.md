# Task: Backlog move 52: A segment's own depth of runoff, measured (#392)

**If we do it:** we know how far the published depth of runoff is from a segment's own, on the 53,833 segments partway up a river, and whether the flow there needs it. **If we never do:** that flow stands on an assumption nobody has measured.

Member: #388 (batch 66). One batch, one PR. It changes nothing published. "The case" below is `sla_class() == "downstream"`: a segment on its polygon's own line whose lookup polygon has a local code below its own. "The polygon's depth" is the published `runoff_mm`, which is the depth over everything above the polygon's outlet; "the segment's own depth" is the same fit applied to the means over the ground above the segment, by the main-flow tree. Both are over one area in `q_m3s`, so a difference in annual depth is the same difference in annual flow.

## Decided at the gate

No gate ran in this pane: these are mechanism, decided while planning on 2026-12-28. The owner's fork is under "Open decisions".

- **Every segment in the case is measured, not a sample.** The issue expected a sample, with the rule that draws it written first. Collapsing the tree onto the case makes a sample needless: each polygon goes to the nearest segment of the case at or below it, and the sums are then passed down among those segments alone. Tried while planning on areas only, it gave the tree's own `upstream_area_ha` on all 53,833 to 5e-15 relative, in under two minutes, most of it reading the tables. What is registered before any depth is read is therefore how the numbers are judged, not which segments are drawn.
- **No depth was read while planning.** The trials read areas, codes, column names and the names of the fit's predictors.
- **The rule is a file of its own,** `scripts/segment_depth_rule.R` (constants and the verdict function), committed alone before the measuring script exists; the script refuses another version. It adds that file and its test, and `tests/testthat/test-worker_exports.R`, to the issue's "Touches".
- **What is counted** is the segments of the case where the balance is the default source (20,497 on the live build), since those are the flows readers get without asking. All 53,833 are reported beside them. The difference is own over published, less one, the base `scripts/segment_flow_compare.R` uses. Apart from the count, each with its number printed: the 812 whose area is a share of a polygon by length, an estimate; those with no covered ground of their own, so no own depth (37 in the case); and those with under half their own ground covered (235, the 37 among them), whose depth would be that of a small part (review).
- **A control separates place from method, at the outlet.** The published depth finds its ground by watershed codes and the segment's own by the tree, so part of a difference could be the two ways of finding it. At 20,371 of the case's 20,491 polygons a tree segment carries the polygon's own codes (20,366 on its own line); the lowest of them on the line stands for the polygon, and the tree's depth there is compared with the published one: same place, two methods. The deciding count is made again on the segments whose polygon agrees within 1 % in both area and depth (a published depth of zero agrees only with zero). The verdict reads unresolved if the two counts fall on different sides of the owner's line, or if the second keeps under half of the segments. The first draft also asked that the lookup give the segment that polygon, which left 16,439 and dropped the segments with small gaps, so the second count could have moved by who was left in (review).
- **The fit is applied by the package's functions,** as `scripts/wb_output.R` applies it. The same code run at the case's polygons, over their code-based means, must give the published `watershed_monthly` rows to 1e-9 before any difference is reported.
- **Inputs are the published build's:** `fit/fits.rds` and the group samples through the manifest, each held to its md5, so no province run is needed. The daily shape is not published, so `shape_daily.rds` is read from a directory under `WET_DATA_ROOT` named by the manifest's province run, beside a `fits.rds` held to the published md5; its scoring md5 alone does not tell two runs' fits apart (review). Without it the daily section reads "not measured".
- **`scripts/segment_lut_area_lib.R` and `scripts/segment_flow_lib.R` are used and not edited:** both are in what the published trees are built from, so an edit would make those stale.
- **`pick` cannot move by this alone.** It is made at the polygon's outlet, before the balance is scaled, so the segment's own depth changes no default source under today's rule. The report says so; #387 is where that changes.

## Open decisions

1. **How different must the runoff depth be before the flow tables should carry a segment's own?** On these segments the published flow assumes the depth upstream is the same as further down the river. This sets the line before anyone has seen the numbers. It is judged on the 20,497 segments that show this flow by default, though a change would reach all 53,800 that carry it, and in percent, so a dry basin with little runoff counts like any other. For scale: the balance is typically off by about 31 % at headwater gauges and 18 % on larger nested rivers. The tables are to be rebuilt anyway for the next two pieces of work, so carrying this too costs mostly the code and its review. You are asked again, with the numbers, before anything published changes.
   - (a) Recommended: worth it if at least 1 in 10 of those segments is off by more than 10 %. Catches an error a reader would notice and ignores small ones. Changes no live data.
   - (b) stricter: at least 1 in 10 off by more than 5 %. A yes becomes likelier, for differences well inside the balance's own error. Changes no live data.
   - (c) looser: at least 1 in 10 off by more than 20 %. Only differences about as large as the balance's own error would count. Changes no live data.
   If not answered: the build writes the code and tests that need no depth, then stops before reading any and asks again.

## Phase 1: The rule, before any depth is read (batch 66, #388)

- [ ] Before building: the backlog's members re-check for batch 66, as /planning-init step 4 gives it
- [ ] Read the owner's answer in #392's body; move it from "Open decisions" to a "Decided by the owner" section
- [ ] `scripts/segment_depth_rule.R`: the owner's line (size and share) and its base (own over published, less one); the control's 1 % and which segment stands for a polygon; what is counted, what is kept apart and each count's denominator; how a depth of zero is taken (zero at both is no difference; zero at one alone is past every line); and `sd_verdict()` returning worth it, not worth it or unresolved
- [ ] `tests/testthat/test-segment_depth_rule.R`, red first: a count just under, at and just over the line, on both signs; the estimates, the segments with no covered ground and those under half covered kept apart and numbered; covered ground with no depth refused; the control's count on the other side, or on under half of the segments, reads unresolved
- [ ] Both committed with their line in `scripts/discharge_publish_own.R` and nothing else, no measuring script in the tree. The script later refuses a rule file other than that commit's, and the commit is an ancestor of the report's: that, and not a date, shows the rule came first
- [ ] If the owner has not answered: only the parts of Phase 2 that read no depth are built, then the build stops and asks. `data/checks/segment_flow_compare_20260717.txt` shows flows on five of these segments, so it is not shown with the question

## Phase 2: The walk and the depths, tests first

- [ ] `tests/testthat/test-segment_depth_lib.R` on a made-up tree small enough to sum by hand, red first: a polygon counted at the nearest segment of the case below it; a branch joining between two of them; a shared polygon split by its hectares; a polygon given to no segment left out; ground with no sample lowering `coverage` and not the depth; a zone absent from a group read as share 0; the sums the same whatever the row order
- [ ] `scripts/segment_depth_lib.R` (`sd_*`): the nearest segment of the case at or below each polygon, the sums passed down, the means in `wet_upstream_means()`'s terms (depth weighted by covered area, `in_bc` by area), the size classes and the tables
- [ ] Extra segments can be added to the case's, for the ones measured whatever class they are in: the polygon-coded segments of the control, the 11 calibration gauges and 2 short-record gauges `data/checks/segment_lut_area.txt` lists, and segment 702643531
- [ ] `scripts/segment_depth.R`, its stages cached under `<WET_DATA_ROOT>/segment_depth/` and keyed on their inputs and code. The walk runs on workers by watershed group, each group's sample reduced to sums before it is returned. The first run also fetches about 1.5 GB of samples; from its caches it takes the two to four minutes that reading the tree, lookup and segment md5s from the database takes, and those are not cached
- [ ] The published side's means, which the parity stop and the daily shape need, are a step of their own: `wet_upstream_means()` needs a whole basin, so it runs by top-level basin (24) with each basin's irregular pairs, reads only the columns the fit uses, and keeps the case's polygons. The province run took about 6 minutes for this; the largest basin has 930,163 polygons, so its memory is measured before two run at once
- [ ] A trial on ADMS and ATNA, which reach no other group; its report goes under `data/logs/`
- [ ] It refuses: another version of the rule; uncommitted `R/` or `scripts/`; a main-flow tree, lookup or set of segments whose md5 is not the one `data/checks/segment_output_20260717.txt` names; a live build other than the one the tracked publish report names; a published file off its md5
- [ ] It stops before any depth is worked out unless every walk gives the tree's `upstream_area_ha` (1e-9 relative) and every polygon walked has a row in its group's sample
- [ ] It stops before any difference is reported unless the fit at the case's polygons gives the published monthly rows (1e-9), and, for one group, its daily shape gives the published days
- [ ] The three stops shown to fire, each on a planted fault: a group's polygons dropped, a polygon given to the wrong segment, a coefficient changed. A planted run reports outside `data/checks/`
- [ ] `scripts/discharge_publish_own.R` gains each new script in the commit that adds it, after checking that no table script reads it; `test-publish_own.R` passes. `tests/testthat/test-worker_exports.R` lists its scripts by hand, so `segment_depth.R` joins it with its count of worker calls and one planted fault

## Phase 3: The numbers, and the owner's second answer

- [ ] `data/checks/segment_depth_20260717.txt`, byte-identical on a rerun. Annual depth, own against published, past 1, 5, 10, 20, 25, 50 and 100 % either way, with quartiles and the difference in mm (a percentage of a small depth in a dry basin reads large): all of the case, by default source, by basin size, by how far apart the two areas are, by the two together, by hydrologic zone, and by how the tree came by the area, the 812 estimates apart. The deciding count again by how the tree came by the area, and again without differences under 10 mm a year
- [ ] The control's table, and the verdict under the rule on both counts, with the counts at the lines not chosen
- [ ] What carrying the own depth would change in the published columns: `runoff_mm` and annual `q_m3s`; each month's flow, with the share of a year's water that changes month; `coverage`, with the rows crossing the 0.95 line `trait_status` uses and any that would lose their value for want of covered ground; the daily shape, as the share of a month's water that changes day; `pick`, unchanged, and why
- [ ] The monthly shares and daily shape read donors, and a polygon at a calibration gauge publishes that gauge's own shares. The segments whose polygon is such a one are counted apart, because leaving the polygon also leaves the gauge's own shares, whatever the distance
- [ ] The 13 gauges and segment 702643531, a row each: both areas and their ratio, which rescales the observed depth; both depths and the difference; both coverages; and both sets of what the fit takes: precipitation, AET, the zone shares and the five predictors. #389 chooses the climate it fits on, which the depth alone does not show
- [ ] Put the second question to the owner, in #392's body with the numbers: should the tables carry the segment's own depth? The recommendation is the rule's verdict; on unresolved it is not to carry it yet, with which of the two ways of finding the ground is in doubt. Phase 4 does not wait for it
- [ ] On a yes, file the rebuild as its own issue naming move 52, holding what it does to `runoff_mm`, `coverage`, the monthly shares, the daily shape and `area_source`; it goes nowhere in `planning/backlog.md`, for the next pass to place. On a no, say so in #388's body with the number it rests on

## Phase 4: The record

- [ ] `research/discharge_publish.md`, "Flow on segments measured further down their river": the finding in place of the pointer to #388, with the bound on what it does and does not show (it compares two model depths and scores neither against a gauge; the control tests the tree's ground at the polygon's outlet, not at the segment, where on 15,687 of them the tree counts the whole polygon, land beside or below the segment included)
- [ ] `research/water_balance_method.md` where it says what a segment reads; the rows for both files in `research/README.md`; `CLAUDE.md`'s script list
- [ ] #388's body carries the result; #389's and #387's say what it means for them, in a sentence each

## Owed at the end (reported, done after merge)

- [ ] If the owner has not answered the second question by the merge: the rebuild's issue filed on a yes, or the no written into #388

## Validation

- [ ] Tests pass (the suite split into parts that run side by side)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the walk by the tree's own area at every segment; the fit by the published rows at every polygon in the case; the method by the control; the rule by the date of its commit against the report's; the report by a second run that is byte-identical; nothing published changes, so the live build's parts digest is the same before and after.
