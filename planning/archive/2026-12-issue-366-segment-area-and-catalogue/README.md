# Segments measured further down their river, and the published trees by name (#366, move 47)

## Outcome

Two pieces of work, one pull request. `wet_catalog()` now takes the name of a published tree (discharge, air temperature or catchment), and the two checks a reader needs, that the parts match their manifest and which build they are, are exported (#363). And the segments that publish an upstream area measured further down their river are counted across the province (#364): the atlas's lookup gives a segment the polygon its midpoint lies in where none carries its codes, and that polygon can be coded below it. The owner decided that these segments, and no others, take the main-flow tree's own area, later, in two moves of their own (#373 for the catchment tree, #374 for the flow tables). No published number changed here; the help pages, the research files and `CLAUDE.md` say what the numbers are until then.

What was learned: `trait_status` reading `own` says the polygon is on the segment's line, not that its outlet is at the segment. A commit held by a guard covers only what that commit built: the main-flow tree carries no commit, so the report names it by an md5 of what it reads. And a count of what is left after a repair is net: the rule also makes new falls, which a before-and-after total hides.

## Measurement

- 53,833 main-flow segments (1.2 % of 4,510,368), 20,620 km, in all 246 watershed groups. Against the main-flow tree's area, 37,102 are more than 5 % off and 7,415 more than double; all but 97 of the 46,477 over 1 % off read high.
- The large gaps are on lines through lakes and wetlands (4,952 of 6,197 over 5 % off), not on double-line rivers (1,681 of 8,457), where #364 first saw them. The report had the two in one row until the fourth review round.
- Places where area falls by more than 1 % going downstream: 4,053 as published, 1,773 under the owner's rule. It mends 2,642, leaves 1,411 and adds 362. #373 carries that as a question for its plan.
- 20,497 of the segments publish the balance's flow, which rests on the area; 600 would publish routed PCIC with the tree's area and 3 the other way.
- 5 of the temperature baseline's 209 gauges are on such a segment, none more than 0.2 % off, so the baseline stands.
- Set aside: summing polygons by each segment's own codes, which gave zero on 444 of the Skeena's 1,434 segments; and a running maximum downstream, which carries the values that read high.
- Wrong turns kept in `findings.md`: a check that the polygon's code always lies below the segment on the ground failed on 578 segments, because local codes run out of order on 256 lines, and is now a count; the probe and the report sized basins by different areas, so one line differs between them.

Now in `research/catchment_traits_segments.md` ("Segments measured further down their river") and `research/discharge_publish.md` ("Flow on segments measured further down their river").

## Evidence

`data/checks/segment_lut_area.txt`, written by `scripts/segment_lut_area.R`, byte-identical on a rerun over the same builds and tree. Its deliberate break fails two checks. The review ran five rounds (`review-round*.md`), the last clean.

Closed by: the pull request for branch 366-backlog-move-47-the-catchment-tree-s-man
