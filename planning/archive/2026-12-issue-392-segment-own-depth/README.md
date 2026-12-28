# A segment's own depth of runoff, measured (backlog move 52, #392, #388)

## Outcome

On 53,833 main-flow segments the balance's published depth of runoff is that of a watershed polygon measured further down the river, and the published flow assumes the depth upstream is the same. This move measured how far off that is, on every one of them rather than a sample: the shipped fit was applied to the ground above each segment, found by walking the main-flow tree, and set against the published depth. By the line the owner set before any depth was read (worth carrying if at least 1 in 10 of the segments whose default is the balance are off by more than 10 %), it is not worth carrying. Nothing published changed. What was learned beside the number: the two ways of finding the ground, by watershed codes and by the tree, agree at nearly every polygon's outlet, and the differences sit where the polygon drains more than twice the segment's own area. The finding is in `research/discharge_publish.md`, "Does the depth hold upstream?".

## Measurement

- **The verdict:** 437 of 19,980 segments counted are off by more than 10 % (2.2 %); on the control's segments 393 of 19,239 (2.0 %). Past 5 %, 5.4 %; past 20 %, 0.9 %. Over all 52,800 counted, whichever source is the default, 1,292 (2.4 %).
- **Where:** 11.5 % of the segments whose polygon drains more than twice their own area are off by more than 10 %, and 0.3 % of those where the areas are within 25 %.
- **The control:** at 20,366 of 20,491 polygons a tree segment stands at the outlet, and on 19,397 its area and depth are within 1 % of the published ones.
- **What carrying the own depth would change:** more than 5 % of a year's water moves to another month on 749 of the segments counted; coverage falls under 0.95 on 8 and rises to it on 83; 4 lose their value; the default source does not move.
- **The checks that had to pass first:** the walk gives the tree's own area on all 73,977 segments measured, within 1e-9 relative; the fit at 20,491 polygons gives 266,084 published monthly rows, and one group's 24,820 published days, within the same. Five planted faults each stop the run at the check they are meant for.
- **Reproducibility:** two runs from nothing gave the same report byte for byte. The final report differs from those in the count of water that moves and in two labels.

Wrong turns, kept:

- The first planted coefficient fault stopped nothing. It changed one zone's coefficient, and the trial's two groups hold no ground in that zone. It now changes every zone's.
- Reading the tree's tables in a forked process crashed the database client on macOS and removed the parent's temporary directory. A new process does it.
- The count of segments whose water changes month was given as 817, then 763, before 749: segments with no water by one or both depths were in it.
- Two sentences gave a share over the wrong population, were reworded, were still wrong, and were cut.

The review ran four rounds. Rounds 2 and 3 found defects inside earlier fixes, so it ended on an enumeration: 141 members in round 3, then the 40 changed since in round 4.

## Evidence

- `data/checks/segment_depth_20260717.txt`, by `scripts/segment_depth.R` under `scripts/segment_depth_rule.R`, registered at 17b12842
- the trial's report, under `logs/388/` in the data directory

## Owed

- The owner's answer to the second question in #392, whether the flow tables carry a segment's own depth of runoff (recommended: no). On a yes, the rebuild is filed as its own issue naming move 52, for the next pass to place; on a no, #388 is closed with the number it rests on

Closed by: the pull request for branch 392-backlog-move-52-a-segment-s-own-depth-of
