## Problem

A segment's routed flow is `sum(q_acc of upstream_subids) + q_local * share`, with `share = (A - sum(A of upstream_subids)) / A_local` (`extras/pcic_crosswalk/sql/pcic_crosswalk07_segments.sql`). `A` is `fwa_watersheds_upstream_area` for the polygon `fwa_streams_watersheds_lut` gives the segment.

On 53,833 main-flow segments that polygon is on the segment's own line but coded further down the river (NewGraphEnvironment/wet#364), so `A` is the area at an outlet downstream of the segment, nearly always larger, and the share gives the segment local flow that joins below it.

Measured on the PNWNAmet historical 1981-2010 run, on the 35,560 of those segments that have weights:

- 25,823 have a share strictly between 0 and 1; 2,315 have 0; 6,833 have 1, of which 709 are an outlet's own segment, where the share is set outright; 589 have no share worked out in this check.
- Taking `fwa_stream_networks_mainflow_tree.upstream_area_ha` at the segment in place of the polygon's area lowers mean annual flow by over 5 % on 20,961 segments and by more than half on 4,570; it raises it by over 5 % on 387.

That is a first estimate: it moves the stored share by the difference of the two areas over `A_local`, clamped to 0-1, and leaves the outlets' own areas as they are.

**The same share goes wrong off the polygon's own line too** (added 2027-01-02, measured in NewGraphEnvironment/wet#420, `data/checks/side_channel_flow.txt` there). A connector (edge types 1400 and 1410) or a side channel gets the polygon of another line from the lookup, so `A` is the area of that line's basin, not its own.

- On connectors, routed flow is the published default on 4,641 and reads a median of 6.4 times the published flow of the streams above them on the main-flow tree.
- On side channels nothing we hold says what the flow is, so the error cannot be sized. Of 44,315 with a value on both channels, 7,889 read as much as the nearest river segment or more.
- The rule proposed below does not reach them, since it asks for a segment on its polygon's own line. On connectors the tree's `upstream_area_ha` is their own area as well. On side channels it is only the land and streams that drain through them, and holds none of the river's water.

## Proposed solution

- Take the segment's own area for `A` where the segment is on its polygon's own line and the polygon's local code sorts below the segment's: the main-flow tree's `upstream_area_ha`, the rule wet's catchment traits already follow.
- Decide whether the areas subtracted (`sum(A of upstream_subids)`) and `A_local` stay on the polygons. Mixing the two leaves some small segments with a depth of runoff no basin has.
- Rebuild the weights and both monthly runs, and republish. The daily days read the same weights.

Relates to NewGraphEnvironment/wet#374

