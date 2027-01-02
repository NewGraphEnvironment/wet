**If we do it:** a reader and a model see either a flow we stand behind on a side channel, or a clear gap. **If we never do:** 61,604 side-channel segments go on reading a flow nobody can stand behind, and on 15,723 of them the whole river's.

Found in backlog move 60 (#420, #410), which measured and changed no published table. `data/checks/side_channel_flow.txt` has every table; `research/water_balance_method.md` §0 has the finding.

## The question, the owner's

Does a side channel get a flow of its own, by which rule, or does it stay as it is, with the reason written down?

## What was measured

61,606 side-channel segments sit on the river's watershed polygon (secondary flow, lake arms and canals; 44,770 on the main-flow tree, 28,774 of those with a stream draining straight into them).

| estimate | side channels it reaches | over the river's flow |
|---|---:|---|
| routed PCIC, as published | 45,881 | half are under 2.9 %; 7,889 read as much as the nearest river segment or more |
| the streams that enter, by the main-flow tree | 42,466, those with a stream anywhere above on the tree and a known flow on the river | half are under 0.3 %; a floor, since none of the river's water is in it |
| a share by channel width | 21,432, those in a mapped river polygon | half are under 32 % (flow as width) or 18 % (as width squared) |

- Where two or more exist and none is zero (36,280), the largest is ten times the smallest or more at 26,981.
- One gauge measures a side channel, 08GE001 on the Klinaklini. It took 4.7 % of the two channels' flow over 1977 to 1984, falling tenfold in August over six years. The estimates there are 1.2 % (routed), 1.4 % (entering), 10 % and 25 % (width).
- Not measured: the water from the land between the channels, which waits on NewGraphEnvironment/fwapg#53. #410 asked for it; the streams that enter stand in for it.
- 86,668 more segments of these types have no lookup row and read as missing already.

## Options

| option | what a reader sees today | the scenarios |
|---|---|---|
| **A. No default on side channels (recommended).** Both sources' rows stay, `pick` is false on them, and the docs say why | missing where the default is read; the routed row still there for who wants it | as now: no row |
| B. Stay as it is, with the reason written down | routed PCIC on 45,881, the river's whole flow on 15,723 | as now: no row |
| C. The water of the streams that enter, labelled a floor | a small flow on the tree, missing off it | the same rule can fill them |
| D. A share by width where there is a river polygon | a flow on about a third, most likely too high by the one gauge | the same share of the river's change |

**Why A.** Nothing held here says what a side channel's flow is, and the estimates are too far apart to choose between on one gauge. Missing is honest, and it takes the river's whole flow off 15,723 segments. C can be added later for a model that needs a lower bound.

A yes to anything but B changes `pick` or the rows in the monthly and daily tables, so it is a rebuild and an upload. Connectors are their own issue, since most of their flow can be worked out.

Comments in `scripts/pcic_routed_lib.R` and `scripts/pcic_routed_compare.R`, and the report the second writes, say routed PCIC on a side channel carries only its own water. It is made with the river's polygon area, and nothing held here says it is the channel's own. `?wet_station_snap` says the flow routed down a side channel is a small part of the river's, which does not hold where it reads the river's own. The first file is in the published build's code list, so its wording is mended with the next build.

Relates to #410, #420, #214, NewGraphEnvironment/fwapg#53
