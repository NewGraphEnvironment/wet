**If we do it:** a connector reads close to the flow of the stream it carries. **If we never do:** on most connectors the published default is several times too high, so flow jumps up and back down along one stream.

Found in backlog move 60 (#420, #410). Report `data/checks/side_channel_flow.txt`.

## Problem

A connector (edge types 1400 and 1410) carries a stream across another stream's watershed polygon. The Freshwater Atlas lookup gives it that other polygon, so both sources read its flow from the other stream.

- 7,313 connectors are in this case. 6,566 have a stream anywhere above them on the main-flow tree, and 6,514 of those have a flow above zero entering and a default.
- The published default is within 10 % of the streams' flow on 127 of them, at least twice it on 5,284, and at least ten times on 3,515.
- Routed PCIC is the default on 4,641, a median of 6.4 times the streams' flow. The balance is on 2,671, where it is the other stream's whole flow: a median of 92 times.
- The balance's fault is ours. Routed PCIC's is the share of local runoff, worked out from the polygon's area (NewGraphEnvironment/fwapg#68).

**The streams' flow is not all of a connector's.** Land the tree gives to segments passed through on the way is in no published flow: over 5 % of the area above at 3,956 of the 6,566, and over half at 1,777. With that land at the streams' own depth of runoff, the default is still at least twice the flow at 5,150, and ten times at 3,008.

## Proposed solution

- Give a connector the published default of the streams above it, added down the main-flow tree, plus a flow for the land passed through and its own. `scf_walk()` in `scripts/side_channel_flow_lib.R` gives the sum and that land's area, and the two with the segment's own land add up to the tree's area to 0.01 ha. Left out, that land makes most connectors read low.
- Decide how that land gets its depth of runoff (the streams' own, or the fit on that ground, as `scripts/segment_depth.R` does), whether the result goes on the balance's rows, on both sources' rows or as the default alone, and what `area_source` reads.
- 747 connectors have no stream above them or are off the tree. Most still have land above them, so their flow is that land's, not zero.
- The same rule gives them a row in the scenario tree, which has none today.

It changes published rows, so it goes with a build of the monthly and daily tables.

Relates to #410, #420, #387
