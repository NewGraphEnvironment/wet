## Outcome

Backlog move 50. On 53,833 main-flow segments the Freshwater Atlas gives the segment a watershed polygon on its own line but measured further down the river, and the published water balance's flow was the one at that polygon's outlet. It is now the flow at the segment, by month and by day: the polygon's depth of runoff over the segment's own area, from the main-flow tree (#374). A new column, `area_source`, says on every segment row which area it stands on. No default source changed, no depth, and no routed PCIC row. The tables were built once, compared with the build before them row by row, and uploaded on 2026-12-27 as a correction inside `v1`; crate 0.28.0 carries the column (crate#100).

What was learned: the plan rested on a sentence that was wrong. The publishing notes, a tracked report and the plan itself said routed PCIC's flow does not use the polygon's area; reading fwapg's SQL during the first review showed that it does, so half the plan (routed depths over the new area, and the default source made again) would have divided a flow from downstream by an area from upstream. The owner chose to mend the balance alone and leave routed PCIC until fwapg is mended (#387). A claim about what a source does not use has to be read in the code that makes it.

## Measurement

- **The rule:** 53,800 of the 53,833 segments have a balance row; the balance is the default on 20,497, routed PCIC on 33,314, neither on 22. On the 20,497, mean annual flow moves by a median of -14.3 %, by over 5 % on 14,503, and is at least halved on 2,946.
- **Nothing else moved:** 102,790,688 monthly and 2,886,046,240 daily rows paired with the earlier build, none in one build only; 699,400 and 19,637,000 rows scaled; every other value identical, `pick` among them (`data/checks/segment_flow_compare_20260717.txt`).
- **The build's own checks:** 23, all passing, over 27,113,574,390 values. 488 of 512 parts changed; the 24 per-watershed parts did not.
- **The checks can fail:** eight kinds of fault planted in copies of the built rows, monthly and daily, each red where it should be (the table is in `findings.md`).
- **What reads the build:** three article bundles, the comparison article's bundle, the README's map, the gauge comparison, the scenario checks and the coverage report were rerun, and no value a reader sees moved.
- **Time:** monthly table 11 min, daily table 172 min and BUILD 4 h 17 min on four workers of a shared machine, comparison 6.5 min, upload 45 min.
- **Wrong turns kept:** review rounds 2 and 3 each found faults inside the fixes of the round before, one of which would have stopped the four-hour build at its first drainage; round 5 ended the review by checking all 103 claims, reports and bundles that followed the build, and found two stale or overstated sentences. A rehearsal of the whole chain on two drainages takes about ten minutes and exercises every check made per part. The network join's report stopped on a table that carries a load record, a path no run had taken.

What is known is in `research/discharge_publish.md`, "Flow on segments measured further down their river".

## Evidence

Run logs: `data/logs/379/` in the main checkout on the machine that built the tables (`segment_*`, `discharge_build*`, `discharge_upload.log`, and one log per rerun). Reviews: `review-plan.md`, `review-round*.md` and `review-verdict.md` here.

## Owed

- The catchment tree's earlier parts, kept since move 49, stay until routed rows are mended too (#387): crate's note on dataset IDs keeps a column's earlier parts until every dataset made from the same quantity is mended
- The flow tables' earlier tree stays set aside until the owner says it can go
- Wherever else the monthly table is loaded into Postgres, it is dropped and loaded again
- Only if move 44 has not merged first: its station regulation run and station join on the new build stay in that move's body and in #379's

Closed by: the pull request for branch 379-backlog-move-50-the-flow-tables-on-segme
