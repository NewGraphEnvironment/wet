# Backlog sweep, 2026-12-24 (#377)

## Outcome

A backlog pass over 42 open issues. The two that `planning/backlog.md` did not place, #373 and #374, both build the rule the owner chose on 2026-12-22: a segment whose published upstream area is measured further down its river takes the main-flow tree's own area. They became two moves, because each rebuilds a different published tree from a different province run: move 49 (#378, batch 63, the catchment tree), free to start, and move 50 (#379, batch 64, the flow tables), which waits on moves 25 and 49. Nothing was closed and no other row changed. Nothing had moved on main or in the issue list between the park and the build.

What was learned is in how the two batches depend on each other. The review's defects came mostly from one cause: an answer the owner may give at batch 63's gate, or a condition on it, was stated there and not carried to batch 64. The two sections now carry each one:

- **Upload timing.** The catchment tree can be uploaded when built or held for batch 64, which then uploads it. It can be held only with neither a new column nor a `v2`, because the merged `wet_segment_traits()` would ask the live tree for what it does not hold yet.
- **Marking a row** by a column or a status, or a `v2`, needs a crate release before the flow tables are made.
- **Which segments the rule covers** follows the owner's answer on the 362 new falls and the 812 areas taken by length, and so does the count of changed picks.

`findings.md` keeps the umbrella bodies and the patch as they were parked; the current text is `planning/backlog.md` and the two issues.

## Measurement

- 42 of 42 open issues placed; 2 moves, 2 batches, 0 closures.
- Five review rounds by six reviewers found 4, 4, 8, 1 and 0 defects, all fixed. Rounds 2, 3 and 4 each found at least one inside an earlier fix, so the loop ended on an enumeration: 148 claims in round 3, 45 items in round 4, 33 in round 5.
- Two counts were corrected: routed PCIC has flow at 8, not 11, of the accepted calibration gauges in the case, and four scripts work out its runoff at the gauges, not two.

Closed by: the pull request for branch 377-backlog-sweep-2026-12-24
