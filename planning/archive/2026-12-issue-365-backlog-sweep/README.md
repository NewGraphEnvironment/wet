# Backlog sweep, 2026-12-21 (#365)

## Outcome

The pass placed the three issues filed since the last one, so all 42 open issues sit in a move, a single or a track, and closed none. #361 (a river's gauge snapped to a side channel or connector) joined batch 56 of move 44. #363 (the catchment tree's manifest and catalogue checks, exported) and #364 (segment area on double-line rivers) are move 47, filed as #366, which waits on nothing; moves 44 and 45 now wait on it. Move 23 (kriging) opened, the fwapg fork having closed its network check, and still waits on move 45. The review ran five rounds, and rounds 3, 4 and 5 each found a defect inside an earlier fix. All had one cause: a list of what an edit reaches (callers, readers, reruns) written from memory of the file being edited, where the code already holds the list. Batches 56, 59 and 60 now take those lists from the code, or name the search that gives them, and an enumeration of every sentence written ended the review (`review-enumeration.md`).

## Measurement

#364's reading was reversed. In the published catchment tree (BULK part, built 2026-12-04) against the local Freshwater Atlas tables, five double-line segments of the upper Bulkley read 1,103 km² where the river reads 886, because the stream-to-watershed lookup gives them a river polygon coded downstream of them. The issue had read the 886 km² segments as a dip. So the outliers are high, and a running maximum taken downstream, which the dip suggests, would have kept the wrong values; #364's body says so now, and batch 60 counts the case province-wide before any rule is chosen.

Closed by: the pull request for branch 365-backlog-sweep-2026-12-21
