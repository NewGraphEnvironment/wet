**If we do it:** a side channel or connector can carry a flow of its own, today's and the scenarios', so a reader sees water there and a temperature or habitat model can use it. **If we never do:** those segments read as missing, or as the flow of the river beside them, which is too high.

## Problem

Flow reaches a segment through the watershed polygon the Freshwater Atlas lookup gives it. For a segment off that polygon's own line, the polygon is another line's, so the balance and PCIC's gridded runoff both give the river's flow. In British Columbia that is 96,431 of the 4,538,224 segments with a lookup row: 58,705 side channels, 8,126 mostly network connectors, and 29,600 waterbody connections. In the Fraser it is 12,248 segments, 1.2 %. `research/water_balance_method.md` has the counts by kind. #398 and #406 settle only whether such a row is published, not what its flow is.

## What was found (2027-01-02, #420)

Measured by `scripts/side_channel_flow.R`; every table is in `data/checks/side_channel_flow.txt`, and the finding in `research/water_balance_method.md` §0. No published table changed.

1. **No source here says what a side channel's flow is.** Routed PCIC was called the channel's own here; it is made with the river's polygon area, and nothing held here says whether it is right. A width share can be measured for about a third of them. Where a channel has two estimates they mostly differ by ten times or more, and at the one gauge on a side channel (08GE001: 4.7 % of the river) none is near. Whether one is published anyway is the owner's question, in #SIDE.
2. **Most of a connector's flow can be worked out:** the published flow of the streams above it, and the land passed through on the way, which has none yet. The published default is at least twice the streams' flow on four in five. #CONN.
3. **34,545 of the 65,634 on the tree have a stream draining straight into them,** 28,774 of them side channels. That is where a stream's water is new to a model on that network. Water also starts at 743 with nothing entering, and two or more passed-on segments join at 792. The waterbody connections on the tree nearly all only pass a flow on.

The questions, as first asked but for the claim on routed PCIC:

## What to find out

1. **How a river's flow splits.** No source here says what share a side channel takes. Candidates: a share by mapped channel width, routed PCIC's value, a gauge that measures a side channel, if one is found (08KH006, 08KG003 and 08MH141 were snapped to one and measure the river, `data/checks/station_snap_compare_20260717.txt`), or no share, with the segment given only the water from its own side of the land.
2. **Which segments need it.** Connectors and waterbody connections may need no flow at all.
3. **What temperature needs.** The main-flow tree the temperature network stands on (#214) holds main flow plus the stretches of side channel that keep tributaries attached. 65,634 of the tree's segments are off their polygon's own line, 41,774 of them side channels (read 2027-01-01). Find which of them a model needs a flow at, since those are the ones a flow input would find missing. The temperature baseline takes no segment flow today, so nothing waits on this.

Relates to #214, #398, #406 and NewGraphEnvironment/fwapg#53 (which channel the land between them drains to).

