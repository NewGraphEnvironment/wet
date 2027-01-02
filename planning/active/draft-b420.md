**If we do it:** we know whether a side channel can be given a flow of its own, and by what rule. **If we never do:** those segments go on reading as missing, or as the river beside them.

Order: `planning/backlog.md`, move 60. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 60, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 77: Flow on side channels and connectors, measured

**Why here:** no published table changes, and nothing waits on it

#410: 96,431 segments are off their watershed polygon's own line, side channels and connectors, so the balance and PCIC's gridded runoff
give them another line's flow. Routed PCIC, where it has a value, was taken to be the line's own; it is made with the other line's area, and nothing held here says whether it is right. The batch finds out which of them need a flow, and whether anything we hold says what it is. It changes no published table.

What is known, read for this pass.

- **How many sit on the temperature network is counted:** 65,634 of the 96,431 (`research/catchment_traits_segments.md`). By kind, counted in
  the database on 2027-01-01: 41,774 side channels, 13,514 waterbody connections, 7,245 network connectors and 3,101 others. What is left of that question is which of them a model needs a flow at.
- **The gauges named as evidence do not sit on side channels.** 08KH006, 08KG003 and 08MH141 were placed on one by the snap and
  measure the river. Since move 44 the snap puts each on the river beside it (`data/checks/station_snap_compare_20260717.txt`). So the batch first
  looks for a gauge that does measure a side channel, by name and drainage area, and says so if there is none.
- **Three estimates can be tried without a gauge:** routed PCIC's value on the segment, where it has one (72,242 of these segments have
  both sources); a share of the river's flow by mapped channel width; and the water from the segment's own side of the land. The
  last needs to know which channel that land drains to, which is open work in the fwapg fork.
- **What a row reads today:** the historical tables keep routed PCIC where it has a value, with no depth of runoff. Where it has none the
  default is the balance, which is the river's flow. The scenario tree has no row for such a segment.

**Measured (2027-01-02),** `data/checks/side_channel_flow.txt`: one gauge measures a side channel beside its river, 08GE001; no estimate is near it, and where a side channel has two they mostly differ by ten times or more. The owner's question is asked in #SIDE, and connectors, most of whose flow can be worked out, are #CONN.

A yes to a flow of its own is a change to what is published, and its own issue. Filed beside move 55, so it joins a move other than that
one. Members: #410.

**Touches:** a new `scripts/side_channel_flow.R`, a new `tests/testthat/test-side_channel_flow.R`, a new `data/checks/side_channel_flow.txt`, `scripts/discharge_publish_own.R`, `research/water_balance_method.md`, `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- Does a side channel get a flow of its own, by which rule, or does it stay as it is, with the reason written down? Asked in the issue a yes
  would open: this batch ends with the measurement, and nothing published changes.

| issue | title |
|---|---|
| #410 | Flow on side channels and connectors: a value of their own, not the river's |

