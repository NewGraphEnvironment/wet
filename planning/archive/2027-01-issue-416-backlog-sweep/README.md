# Backlog sweep of 2027-01-01 (#416)

## Outcome

`planning/backlog.md` places every issue that was open when the sweep read them. Four moves are new, all free to start: move 57 (#417), the published files read at their new address and where a new HYDAT release comes from (#409, #405); move 58 (#418), the seasonal temperature form's rule before the 2026 air, the kriging at the logger sites and the temperature article (#401, #411, #413); move 59 (#419), a stream network object for a region (#412); and move 60 (#420), flow on side channels, measured (#410). #401 left the singles, because its rule has a date: it must be registered before the 2026 air is published, near the end of February 2027. Nothing was closed, and no older row changed. Moves 54 and 56 still wait on the fwapg fork. The bodies of #401 and #409 to #413 say what the read found; #410's evidence was wrong, since the three gauges it named measure the river and not a side channel.

What was learned: all three errors the review found were lists of affected places taken from the first ones found, and not from a search of the whole repository. One of them also assumed the state of those places without reading it. A batch that says what its change touches needs that list made from the population: every use of the constant, every list that holds the file, every report that prints the list's md5.

## Measurement

- 34 open issues in the frozen set, all placed: 12 in batches, 18 singles, 3 umbrellas of open moves and the sweep's own issue. 38 were open at the build, the four new umbrellas being the others.
- Main-flow tree segments on another line's polygon, by kind: 41,774 side channels, 13,514 waterbody connections, 7,245 network connectors and 3,101 others, 65,634 in all (the database, 2027-01-01).
- Both addresses of the published files gave the same ETag and size for each of the four manifests (one range request each, 2027-01-01). Whether the new address keeps an old copy after an upload is not known; batch 71 measures it.
- Review: four rounds, with 1, 1, 1 and 0 findings, all fixed, none inside an earlier fix. Round 3 made 22 lists again from the repository, and round 4 checked 29 sentences on a state, a consequence or a count.

## Evidence

The plan's review, the review rounds and their verdict are `review-*.md` here. The edits as a script, with stand-in numbers for the four umbrellas, are `backlog_edits.py`.

Closed by: the pull request for branch 416-backlog-sweep-2027-01-01
