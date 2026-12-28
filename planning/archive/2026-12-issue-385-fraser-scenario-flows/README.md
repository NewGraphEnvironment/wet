## Outcome

The Fraser's scenario flows exist: mean annual and monthly flow for 1981–2010, 2011–2040, 2041–2070 and 2070–2099 from PCIC's twelve gridded CMIP5 runs (six models under RCP 4.5 and RCP 8.5), accumulated over the basin's polygons, taken to its 1,012,101 segments, the published flow tables' own segments and areas, and checked against the pilot, rule 5's files and two other ways of summing. Nothing is published, and no function changed. Backlog move 51 was more than one pull request's work, so this one carries that piece (#382) and files the others: the stored form and the publish (#398), and the coast, Columbia and Peace from the routed CMIP6 runs (#399, with NewGraphEnvironment/fwapg#70). What was learned about the flows is in `research/pcic_scenarios.md`, "The Fraser's flows on CMIP5 gridded"; how PCIC answered the fetch is in `research/pcic_hydrology.md`, "Access and robots.txt".

## Measurement

- **The fetch:** 2,136 one-year files, 31.5 GiB in 7.79 hours on 2026-12-28 (02:33 to 10:20 UTC), one request at a time at least 10 s apart. Every answer was a 200, with no retry. All twelve runs reach 2099-12-31.
- **The checks:** the 1981–2010 files are rule 5's by md5; PNWNAmet gives the pilot's flow at four sites to two decimals (Salmon River 20.45 m³/s, Quesnel River 134.18, Fraser at Hope 2,476.28, Lillooet River 99.58); two other ways of summing agree within 1e-9, one at all 644,710 polygons and one over a headwater group's 4,587.
- **The flows:** by 2070–2099 under RCP 8.5 the median of 73 gauges has 11.5 % more flow in the year, 177 % more in January and 56 % less in August.
- **The size of a published set:** 631,487,376 rows for each model's values over the four periods, 105,247,896 for the ensemble alone. #398 decides between them on these.
- **The time:** the 36 later accumulations took 31 minutes, six at a time; a rebuild with all 48 kept took 24 minutes. Two builds gave the same report byte for byte and made no request.

**Wrong turns.**

- The baseline was accumulated before the first review round, not after it as planned. No fix touched what an accumulation returns, and the build now compares a fresh PNWNAmet accumulation with the kept one each time.
- The first version checked that a later file was cached but not that it was whole, so a file cut short would have read as months of no flow. The function that checks sizes had been written and tested, and nothing called it.
- A count of days with no RUNOFF, made to rule out missing data, tested a day's sum against 0. The packed zero decodes slightly below 0 in some runs and slightly above in others, so the count was wrong, and it was dropped.
- The first count of gauges where all six models agree read a printed `-0` as no change. The sign is printed, and a `-0` is a fall.

**Review.** Five rounds with 5, 1, 10, 3 and 3 findings, all fixed. Rounds 1 and 2 read the code before the full build, and rounds 3 to 5 the whole branch. Three findings were inside an earlier fix, so the loop ended by enumeration: 380 comments and strings, 17 test names, 11 changed sentences, 22 facts that stand in more than one place and 17 claims of this file. From round 3 on nearly every finding was a sentence wider than what had been checked, or a correction that reached one copy of a fact and not the others. No reported flow or change moved in any round.

**Tests.** 106 files, 6,304 expectations, none failed, 5 skipped (the database used predates a pending fwapg migration).

## Evidence

`data/logs/385/build_*` (the builds) and `data/logs/385/scenario_output_fetch.tsv` with `data/logs/385/fetch_run.log` (the fetch), in the main checkout. Report: `data/checks/scenario_output_20260717.txt`, made at a2af5639.

## Owed

- The run logs under the worktree's `data/logs/385/` moved into the main checkout's `data/logs/` before the worktree is removed, and the fetch log and the accumulations confirmed under the data root.

Closed by: the pull request for branch 385-backlog-move-51-scenario-flows-per-segme
