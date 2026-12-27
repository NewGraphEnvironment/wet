## Outcome

Backlog move 25. The two checks wet's climate scenarios wait on, registered in #169 before any value was read, have run, and the product chosen for each part of the province holds: PCIC's routed CMIP6 runs on the coast, Columbia and Peace, and its gridded CMIP5 runs in the Fraser. Both read paths that PCIC's robots.txt disallows, so they were fetched by the owner's rule: one request at a time, at least 10 s apart, every one logged. The scenario build is its own issue, #382. The same reads settled the four claims left over in `research/pcic_hydrology.md` (#205), and the coverage report now says where GEOGLOWS v2 is scored (#355).

What was learned: separating the fetch from the scoring is what made a six-day fetch safe. The report is written from the cache alone, so it could be made twice and compared, and when the machine crashed part-way through nothing had to be asked for again. In review, most findings were a sentence that covered more than its source. Listing every new sentence and checking each against the report, the code or the log is what ended them.

## Measurement

- **Rule 4** (48,716 outlets, 18 CMIP6 runs): 16 runs have a series at every outlet the stored crosswalk expects one. TaiESM1's two have none at any of the 14,577 on the coast, and all of them elsewhere. So a CMIP6 build has eight models on the coast and nine in the Columbia and Peace.
- **Rule 5** (73 Fraser gauges, 1981–2010, limits 0.05 and −0.05): the six CMIP5 models' median annual flow differs from PNWNAmet's by a median 0.031 of observed flow under RCP 4.5 and 0.030 under RCP 8.5; the monthly share NSE falls by 0.009 under both. Pass. So the Fraser needs no decision between two failing products.
- **The fetch:** 49,117 requests from 2026-12-19 to 2026-12-25, 721 for gridded files (10.6 GiB) and 48,396 for listings (1.1 GiB). No 429, 503 or 404; one transfer stopped part-way and was read on its retry.
- **The reports:** two runs from the cache, byte-identical, with no new request. The coverage report's group table did not move, so its map stands.

Wrong turns:

- The research files and #4 said CNRM-ESM2-1 has series at outlets where PNWNAmet has none. That misread a note in fwapg's research, which had tried 3 of the 28 empty outlets and not the other 25. All 28 are empty for every run. The registered rule text keeps the old wording, because it is not edited.
- A count of 404 answers was first written as a count of requests, which would have gone on reporting outlets that a refetch had filled.
- The first text on TaiESM1 said it could run with the coast left out. fwapg's job has no such setting.
- Two of the review's last fixes were themselves wrong, each by adding detail to a sentence that only needed cutting.

What is known is in `research/pcic_scenarios.md` and `research/pcic_hydrology.md`.

## Evidence

Reports: `data/checks/scenario_basis_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`. Run logs in the main checkout on the machine that ran the fetch: the request log under `data/logs/169/`, the runs and cache checks under `data/logs/241/` (`fetch_run*`, `listing_cache_check*`, `report_*`, `coverage.log`, `grid_probe/`). Reviews: `review-plan.md`, `review-p1-round*.md`, `review-round*.md` and `review-verdict.md` here.

Closed by: the pull request for branch 241-backlog-move-25-the-registered-scenario
