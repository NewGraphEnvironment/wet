# Code review, round 5 (#378), b3a715f8..494d9362

## Checklist read

- code-check.md: the prose of "A guard's scope, escape hatches, and remedies", "A proxy is not the property", "Verification that reads its own output" and "One fact derived twice", each to about 60 lines with table rows skipped; the other 37 H3 by heading only
- code-check-r.md, code-check-shell.md, code-check-spatial.md: by heading only, from the project instructions' copy of the index
- code-check-python.md: not opened (no Python in the range)
- index: only its first headings read from file, the rest from the project instructions' copy; diff and changed files read from file

## What was checked

- **Code:** the range changes four reports in data/checks, two research files and planning only. Nothing in R/, scripts/, man/, tests/, inst/, CLAUDE.md or NEWS.md.
- **Reports against each other:** tree digest 9e1dbd86 in all four, and in the live-build line; before digest e03da9dd is the report's at 39b30613; tree md5, lookup md5, run key and frame agree; 4,907,441 rows; 53,833 / 52,280 / 1,553; the area sources sum to the rows; the compare's size table and quartiles are the count's; its 246 group rows sum to 53,833 and 37,102. No FAIL line. The live manifest, read anonymously, names b3a715f8 and the build time in the count report.
- **Builds:** build A's report is byte-identical to the one committed at 27fbb464; the two count runs print the same but for their clock stamps; the planted break fails three checks; the mutation table is the log's.
- **Local fwapg:** 17,159 main-flow segments with a polygon coded below them in the same watershed code and off its line, beside 53,833 on it; 1,898 tree segments with a share by length. Both sentences hold.
- **Published parts, local copy:** 15 marked rows under 0.001 km2 and 377 others, over the whole network.
- **Falls:** 479 meetings (round 1's measure) leave 1,294 of 1,773; the tree's area throughout has no falls, so none of those is between two marked segments. 362 new, 117 left at a meeting. Holds.
- **State of the tree and the flow tables** in CLAUDE.md, NEWS.md, the three readers' help, research/README.md, discharge_publish.md and temperature_network_model.md: agrees with the reports.
- **Private text:** searched the range's added lines for home paths, host names, local addresses, tunnels and private repository names: none found. The one other repository named with an issue number is public.

## Findings

- **[severity: fragile]** research/catchment_traits_segments.md:55 — the added sentence on the 17,159 segments went in after "Against the area the main-flow tree carries for each segment:", which introduces the table on line 57. The line now reads "... for each segment: Both conditions are needed: 17,159 other main-flow segments ...". The colon introduces the wrong thing, and the table's "over 1 % off" columns no longer say what they are off from. Put the added sentence before "Against the area ...", so that clause ends the paragraph again.
  - **Rule:** none
- **[severity: fragile]** research/catchment_traits_segments.md:97 — "took 7 to 9 min with it on a busy one" is not what the build logs show. From first stamp to last, the three builds with the rule took 15 min 32 s (the rehearsal), 9 min 20 s (build A) and 9 min 4 s (build B); none took 7, and planning/active/progress.md gives the rehearsal as 16 min. Say 9 to 16 min.
  - **Rule:** none
