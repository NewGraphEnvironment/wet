## Outcome

The four batches of move 44 landed, each on the answer the owner gave at the plan gate. The regulation statuses hold on the blended build (#335). Five Mile Creek's provincial record reads far too high from 2021-01-02 to 2023-04-25 and those days are left out when it is read (#321). Provisional day labels agree with HYDAT's, the comment and the help that misplaced the UTC-7 stations are corrected (#317, #319), and a gauge whose provisional record is 0 on every day no longer returns those zeros as flow (#339). A snap that lands on a side channel or a connector moves to the river (#361), and `lake` is `NA` where a snap is refused (#345). The departure scripts read Corkscrew Creek and Five Mile Creek as one record each with the provincial station that continues them, under dated amendments committed before any score (#316). Findings: [`research/station_snap.md`](../../../research/station_snap.md), [`research/station_sources.md`](../../../research/station_sources.md) and [`research/chinook_sites.md`](../../../research/chinook_sites.md).

What was learned about the work: the long runs were started while their script was still under review, and since each review round changed that script, they were started again three times. A script whose md5 enters its own outputs is reviewed before its long runs begin.

## Measurement

- **Regulation:** 0 of 261 stations change status, from the same licence and dam snapshot.
- **Five Mile Creek:** 828 days left out. The provincial median ratio goes from 13.15 over 10 years to 11.16 over 8, and both joined pairs still join.
- **Day labels:** 267 stations with at least 60 days to compare, none a day off. One of 298 provisional discharge records is 0 throughout, 08MG022.
- **Snap:** 29 gauges move, the 29 agreed at the gate, and no other. The stations file and the temperature baseline's frame keep the old places until the next refit.
- **Naver Creek:** `covariance_pick` still ships under both window sets. Most changes keep their value and only their range moves. The lowest seven-day flow in the Cottonwood migration window goes from +65 % (+7 to +151) to +43 % (−5 to +119), so it no longer clearly rises. The Quesnel gauge's watershed is now the river's, 11,621 km² against 11,571.
- **Maxan, Gosnell, Swift:** no flow, score or change moves; the count of PCIC sub-basins read goes up by one in each report. Maxan still reproduces the pilot.
- **Stations outside HYDAT as donors:** still worse, so donors stay HYDAT-only under both versions of the rule. Median paired difference in RMSE as amended +0.040 leave-one-gauge-out and +0.032 leak-free; as registered +0.028 and +0.013, where the report before this move had +0.032 and +0.015. The difference between the versions is which gauges are scored: over the gauges both score, the medians are equal.
- **Logger baseline:** three lines of its report move (code, key, inputs file); every score is `identical()`.
- **Review:** five rounds with 7, 3, 4, 4 and 4 findings, all fixed. Round 3's were all inside round 2's fixes, so the loop ended by enumeration: 182 statements and 32 guards, then the 100 statements, 13 reports and 2 code members changed after them. The last two rounds found no code defect, only false statements.
- **Checks:** 105 test files, 6,214 checks, 0 failed, 5 skipped (the database used predates a pending fwapg migration); `R CMD check` OK; 78 new lints, nearly all line length and indentation in scripts, left as they are.

Wrong turns:

- The bound script was expected to count fewer days once the faulty ones were left out. It reads the days before that rule, so its counts did not move.
- The first Naver and Swift runs predate two rounds of review fixes and were not used.
- The logger baseline first stopped with 41 of 43 watersheds missing, because it was given a province run cut to other watersheds.

## Evidence

`data/logs/341/*`: the run logs, with the reports and series as they were before under `*_before*` and the new site and snow series under `departure_after/`. The donor test's inputs are cached under `data/departure_donors/e92441402c/`. Reports are under `data/checks/`, named in the research files above.

Repeated runs: the air station check, the join, the bound, the harvest and the snap comparison wrote the same bytes again, and so did the donor test, scored a second time from its cached inputs. The seven site and seven snow reports were each run once in their final form, and the day-stamps report reads a live archive, so a later run writes a new one.

## Owed

- The next HYDAT release's refit rebuilds the stations file under the changed snap (only under decisions 5(a) or (b) with 6(a)); the temperature baseline's frame can be rebuilt after it, with the owner asked about its three gauges
- The 14 site and snow series this branch made replace the main checkout's in `data/departure/` once the branch is merged; until then they wait in its `data/logs/341/departure_after/`, because the scripts on `main` read the older ones

Closed by: the pull request for branch 341-backlog-move-44-station-sources-on-the-b
