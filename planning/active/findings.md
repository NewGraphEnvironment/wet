# Findings — Backlog move 60: Flow on side channels and connectors, measured (#420)

## Read while planning (2027-01-01)

Probes of the local database, the HYDAT 20260717 copy and the fwapg fork's job notes. Six groups means BULK, MORR, LFRA, UFRA, THOM and QUES. They shape the plan; the build measures each again for the province.

- **Routed PCIC off its own line is often not the line's own water.** fwapg gives a segment `share x local runoff`, the share from the area of the polygon the lookup gives it, which off its own line is the river's. In the province 9,217 + 21,626 of 45,881 routed side channels have the full share, and only 2,642 have an upstream outlet. In six groups 303 of 736 side channels of type 1100 that have a river value beside them read the river's value within 1 %.
- **Connectors read far too much.** In six groups, 118 of 165 connectors (1410) have an own-line segment somewhere above them on their own line (the nearest taken, not always the next). The connector's routed flow is over twice that segment's at 80 of the 118; the median ratio is 7.5 and the largest 359.
- **The atlas channel width table cannot give a share.** Its mapped widths are edge type 1250 only ("main flow only, do not consider side channels"); its modelled widths are a formula on upstream area and precipitation by watershed code, which is the river's. No off-line segment in six groups has a mapped width. Some carry a field width, joined by watershed code, so it can be the river's.
- **A width can be measured.** Distance to the nearest right and left bank lines (`fwa_linear_boundaries_sp`, as the fork's job does) at 5 points a segment: QUES in 1.2 s (47 side channels, median 27.7 m; 615 main flow, 40.2 m), KLIN in 5.5 s (294 and 1,908; 36.1 m and 40.2 m). No side channel shares its river polygon with main flow (0 of 21,579), so the river is paired by distance and watershed code: in BULK and QUES all 105 have a 1250 segment of their code, a median 50 m and at most 420 m away. It works only in a river polygon: 21,579 side-channel segments (1475 and 2300 counted with them) are in one and 27,048 in no waterbody.
- **The tree already says what enters a side channel.** In six groups, 477 of 705 reattached 1100 segments and 266 of 465 of type 1350 have a main-flow stream entering. The tree's area there is a median 1.4 % and 0.1 % of the river's.
- **One gauge measures a side channel.** 08GE001, Klinaklini River West Channel (overflow), 1977 to 1984, with 08GE002 on the main channel in the same months. The West Channel took 0.3 % to 12 % of the two together: the most in June to August, and falling after 1978 (August: 10.6 % in 1977, 11.1 % in 1978, 5.0 % in 1981, 1.0 % in 1983). Routed PCIC there is 3.2 m3/s. Other names with "channel", "arm", "branch" or "slough" are levels only (08MH032, 08NH098), diversions (08GC006, 08NG080, 08NM0022), creeks' own branches, or sloughs with their own small basins (08MF036, 08MF052 and others), which the build lists.
- **The gauges the snap left off their line** (`data/checks/station_snap_compare_20260717.txt`): 08GE001, 08MF047, 08MF064, 08MH028, 08NH064, 08NH093, 08NM162, 08PA004. Only 08GE001 is on a side channel by name.
- **Edge type splits differ by source.** Research's 58,705 side channels are types 1100, 1150, 1300, 1350 and 2300; the backlog's 41,774 on the tree leave 2300 out and count it, 1475 and the main-line few as 3,101 others.
- **Files the published tables are built from** include `R/wet_source_pick.R` and `scripts/pcic_routed_lib.R`; they are not in `scripts/discharge_publish_own.R`, so editing either stops the next publish build.

## Issue context

**If we do it:** we know whether a side channel can be given a flow of its own, and by what rule. **If we never do:** those segments go on reading as missing, or as the river beside them.

Order: `planning/backlog.md`, move 60. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 60, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 77: Flow on side channels and connectors, measured

**Why here:** no published table changes, and nothing waits on it

#410: 96,431 segments are off their watershed polygon's own line, side channels and connectors, so the balance and PCIC's gridded runoff
give them another line's flow. Routed PCIC, where it has a value, is the line's own. The batch finds out which of them need a flow, and whether anything we hold says what it is. It changes no published table.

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

A yes to a flow of its own is a change to what is published, and its own issue. Filed beside move 55, so it joins a move other than that
one. Members: #410.

**Touches:** a new `scripts/side_channel_flow.R`, a new `tests/testthat/test-side_channel_flow.R`, a new `data/checks/side_channel_flow.txt`, `scripts/discharge_publish_own.R`, `research/water_balance_method.md`, `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- Does a side channel get a flow of its own, by which rule, or does it stay as it is, with the reason written down? Asked in the issue a yes
  would open: this batch ends with the measurement, and nothing published changes.

| issue | title |
|---|---|
| #410 | Flow on side channels and connectors: a value of their own, not the river's |


## Measured in the build (2027-01-02)

- `data/checks/side_channel_flow.txt` is the record. Connectors: the default is over twice the entering water at 5,284 of 6,514. Side channels: routed PCIC is below the nearest river segment's flow at 36,265 of 44,315 and above the entering water at 28,013 of 31,697, which says nothing on whether it is right. Two claims were cut in review: a first count had 2,830 within 1 % of the entering water, and 2,108 of those are zero on both sides; a second said 8,691 cannot be the channel's own, and the nearest river segment is no ceiling where a stream joins through the side channel.
- 08GE001: 4.7 % measured, against 1.2 % routed, 1.4 % entering, 25 % and 10 % by width.
- `wet_station_snap()` needs a connection that is not read-only: it keeps its candidates in a temporary table.
