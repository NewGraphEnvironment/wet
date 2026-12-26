# Review round 5 (#241): enumeration of round 4's fixes and of issue #382

## Checklist read

- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped) and "Documentation Staleness"; the other headings by index line only.
- `code-check-python.md`: not opened. The fixes hold no Python.
- `code-check-r.md`: 1 of 138 headings opened ("Rscript reads a script as it runs, so never edit a script while a run of it is in flight"), 137 not. The fixes' only R change is a comment.
- `code-check-shell.md` (77 headings) and `code-check-spatial.md` (103): none opened. The fixes hold no shell and no spatial code.
- index, diff and changed files read from file: the round's delta in full. The index only in its first 40 lines (its headings are also in the repo's instructions). The branch diff and the changed files were read from the worktree and git (the files and passages named below), not from the saved copies.

## Enumeration

Recomputed for this round: `pcic.fwa_crosswalk` by domain and flag; the job's 90 % placement test with the coast's outlets as `no_series`; `pcic.runs`' crosswalk md5s; the cached CMIP5 files by run and day range; the per-run cost from the pilot's counts; the range of the 12 single-run differences. fwapg's job was read whole (`pcic_crosswalk.sh`, `sql/qa.sql`, `sql/pcic_export.sql`, and the placement SQL in part). Its `extras/pcic_crosswalk/` is the same on the fork's fetched `newgraph` tip.

### A. The fixes (0a479419)

| # | where | sentence in short | source | verdict |
|---|---|---|---|---|
| 1 | commit message | what TaiESM1 inland needs of fwapg's job | names the subject, not the list | ok |
| 2 | commit message | which `/data/` reads are paced; what a single model's score shows; one time corrected | rows 11 to 20 | ok |
| 3 | `progress.md`, last heading | 2026-12-26 00:17Z | 76158256 at 17:17:00 -07:00; #382 created 00:16:40Z; both reports ended before it | ok |
| 4 | `pcic_scenarios.md`, TaiESM1 | TaiESM1 has no coast; the 14,577 are every coast outlet in the series set | database: 42 + 20 + 797 + 13,718 | ok |
| 5 | same | whole in the Fraser, Columbia and Peace | report, "whole in" | ok |
| 6 | same | its outlets with no series pass the 100 at which the job stops | report 14,605; job, `-le 100` | ok |
| 7 | same | the job has no setting that leaves a domain out | job header: MODEL, SCENARIO, YEARS, WEEKLY, DAYS, FETCH_ONLY; batches drawn from every outlet | ok |
| 8 | same | using it inland needs a change to the job | rows 6, 7 | ok |
| 9 | same | the change is "that stop, and its refusal of a crosswalk other than the stored one" | job order: the stop, placement, QA, export | **F1** |
| 10 | same | the job refuses a crosswalk other than the stored one | `pcic_export.sql`: refused when another run in `pcic.runs` has another md5; two runs are listed, one md5 | ok |
| 11 | `pcic_scenarios.md`, one model | ACCESS1-0 under RCP 8.5 is 0.067, over the limit | report | ok |
| 12 | same | the rule scores the six together, so this decides nothing | rule 5; "each GCM alone (deciding nothing)" | ok |
| 13 | same | alone, the 12 runs range from 0.019 (CCSM4 under RCP 8.5) to 0.067 | the report's 12 lines | ok |
| 14 | `fwapg_mad_method.md` | the fixed order, the status and day checks, the pinned HYDAT release | unchanged clauses; `R/wet_pcic_fetch.R`; `scripts/mad_basin.R` line 288 | ok |
| 15 | same | a rerun from an empty cache needs `/data/`, which robots.txt disallows | `mad_basin.R` lines 54 and 55; the access table | ok |
| 16 | same | the owner chose on 2026-12-19 how the scenario checks read it, one at a time, at least 10 s apart | `task_plan.md`, Decisions 1 | ok |
| 17 | same | only their script paces itself | `install_paced_transport()` is called in `scenario_basis.R` alone | ok |
| 18 | same | `mad_basin.R`'s own requests would be unpaced | it calls `wet_pcic_annual()`; `wet_pcic_fetch()` waits only on a 429 or 503 | ok |
| 19 | `channel_scale_lib.R`, lock comment | gridded reads do not take the lock by themselves | `R/wet_pcic_fetch.R` | ok |
| 20 | same | `scenario_basis.R`'s fetch run takes it for its own | `gridded_fetch()`, `paced_http_disk()` | ok |
| 21 | `scripts/`, `R/`, `tests/`, `inst/`, `data-raw/` since b824bbe1 | comments only | `git diff`: one file, two comment passages | ok |

### B. Issue #382's body, whole

| # | where | sentence in short | source | verdict |
|---|---|---|---|---|
| 22 | title | CMIP6 routed, and CMIP5 gridded in the Fraser | the report's verdict; rule 3 | ok |
| 23 | opening | three periods beside the 1981–2010 normals, each change within one model run | a plan; row 51 | ok |
| 24 | opening | never doing it leaves 1981–2010 normals only | published trees | ok |
| 25 | opening | filed from #241, which ran the two checks #4 waited on; this is #4's build | #4, #241 | ok |
| 26 | checks | the report and the write-up are named | both files | ok |
| 27 | checks | both rules registered at 4fd260e before any value was read | report's provenance | ok |
| 28 | rule 4 | CMIP6 routed on the coast, Columbia and Peace | rule 3 | ok |
| 29 | rule 4 | 16 of 18 have a series at every outlet the crosswalk expects one, so the job takes them as it stands | report, A and B 0, "runs as the job stands" | ok |
| 30 | rule 4 | TaiESM1's two have none at any of the 14,577 on the coast, whole elsewhere | report | ok |
| 31 | rule 4 | the job stops on them; no setting leaves a domain out | rows 6, 7 | ok |
| 32 | rule 4 | the change is "its stop at 100 outlets with no series, and its refusal of a crosswalk other than the stored one" | as row 9 | **F1** |
| 33 | rule 5 | passes under both pathways at 73 gauges; limits 0.05 and −0.05 | report; rule 5 | ok |
| 34 | rule 5, table head | six GCMs' median against PNWNAmet; the two statistics | rule 5 | ok |
| 35 | rule 5, table | RCP 4.5: 0.031, −0.009 | report | ok |
| 36 | rule 5, table | RCP 8.5: 0.030, −0.009 | report | ok |
| 37 | rule 5 | one model alone can miss the limit: 0.067 | report | ok |
| 38 | checks | the two pathways of one CMIP5 model differ before 2006 too | report, all six models | ok |
| 39 | checks | by up to 62 mm in a cell on one day in the years compared | HadGEM2-ES 1981, 62.39 mm | ok |
| 40 | build | the CMIP6 runs through fwapg's job, fwapg's work, 18 runs | the job; for TaiESM1's two, the body says above that it stops | ok |
| 41 | build | about 17 GiB and 13 hours of transfer each, one request at a time | `pcic_channel_scale.md`: 798 MiB and 35 min for 2,194 outlets give 17.3 GiB and 12.9 h for 48,688 | ok |
| 42 | build | CMIP5 with `wet_pcic_monthly()`, accumulated as the pilot does | rule 5; `depths()` | ok |
| 43 | build | the 1981–2010 files of all 12 CMIP5 runs are cached | cache: 720 files, days 13149 to 24105 | ok |
| 44 | build | the three later periods are still to fetch | cache: no CMIP5 file past 2010 | ok |
| 45 | How PCIC is read | wet's scenario fetch: one at a time, at least 10 s apart, under the lock | `scenario_basis_lib.R`, `polite_request()` | ok |
| 46 | How PCIC is read | the section it points to holds those manners | `pcic_hydrology.md` | ok for wet's reads; its row on fwapg's job is **F2** |
| 47 | How PCIC is read | fwapg's job fetches three batches at once, no pause, no lock | job: `xargs -P 3`; its only `sleep` follows a failed try | ok |
| 48 | How PCIC is read | that is where its 1.5 hours a run comes from | fwapg's notes: about three times PNWNAmet's 32 min fetch by this job | ok, loosely: an estimate, no CMIP6 run fetched; three at once is a factor of 3 of the 9 between it and 13 h |
| 49 | How PCIC is read | settled before the first run is fetched | a plan | ok |
| 50 | periods | three periods; the CMIP5 files end 2099-12-31 | `pcic_hydrology.md`, run table | ok |
| 51 | periods | each change against the same run's 1981–2010, never the other pathway's | row 38 | ok |
| 52 | periods | never the historical run's, which has a glacier model the CMIP5 runs lack | run table: VICGL-RGM against VICGL | ok |
| 53 | boundary | check the two generations where the Fraser meets the coast and the Columbia | a plan | ok |
| 54 | limits | no glacier model in CMIP5; TaiESM1 has no coast | run table; row 30 | ok |
| 55 | gate | 2070–2099 overlaps 2041–2070 by one year | arithmetic | ok |
| 56 | gate | `pick` per period | a plan | ok |
| 57 | gate | keys sized for `historical`, `ssp245`, `ssp585`; CMIP5 would need RCP keys | `discharge_publish.md`, the `scenario` row | ok |
| 58 | gate | the ensemble statistic | a plan | ok |
| 59 | gate | TaiESM1 used where whole, with the job changed for it, or left out everywhere | row 8 | ok |
| 60 | last line | relates to #1, #4, #9, #168, #169, #241 | the six issues' titles | ok |

### C. Other copies of the facts the fixes changed

| # | fact | copies found | verdict |
|---|---|---|---|
| 61 | TaiESM1 inland, and what the job does with it | `pcic_scenarios.md` "Where things stand"; `pcic_channel_scale.md`, first check; `water_balance_method.md`; `research/README.md`; `CLAUDE.md` twice; `NEWS.md`; `progress.md` | ok: each says only that the two runs lack the coast; none says a partial run works |
| 62 | the 100-outlet stop | `pcic_scenarios.md`, rule 4's description; the registered rule | ok |
| 63 | which reads are paced | `pcic_hydrology.md`, Hosts, the access table, the decisions, the fetch's account; `research/README.md`; `CLAUDE.md` twice; `scenario_basis.R`'s header | ok |
| 64 | who takes the lock | `pcic_hydrology.md`; `CLAUDE.md`; `scenario_basis_lib.R`'s comments | ok |
| 65 | how fwapg's job reads PCIC | `pcic_channel_scale.md`, Cost | ok |
| 66 | how fwapg's job reads PCIC | `pcic_hydrology.md`, access table | **F2** |
| 67 | a single model against the six | no other copy of the dropped claim | ok |
| 68 | the heading's time | no other copy | ok |

Total: 68 rows. 64 ok (one of them loosely, row 48), 2 carrying F1 (rows 9, 32), 2 carrying F2 (rows 46, 66).

**Private text:** round 4's file, `progress.md` and #382's body were checked for home paths, network addresses, remote logins and local env files: none found.

## Findings

- **[severity: bug]** research/pcic_scenarios.md:51, and issue #382's rule 4 bullet (F1) — both list what must change for TaiESM1 to run inland: the 100-outlet stop and the refusal of another crosswalk. The list leaves out the job's QA, which sits between the two and stops a run without the coast: "QA failed … nothing exported", exit 1. Two of `sql/qa.sql`'s tests fail.
  - "Kitsumkalum outlet 8007998 is placed and within 5% of PCIC": that outlet is on the coast, so with no series it has no flow row, and the test's `coalesce(…, false)` is false. This holds even if the job is changed to keep the stored crosswalk.
  - "placed >= 90% of outlets with a candidate": an outlet flagged `no_series` counts in the denominator. On the stored crosswalk the share is 98.5 %; with the coast's outlets set to `no_series` it is 61.8 % (computed from the database).
  - Consequence: a builder who makes the two listed changes pays for the fetch, placement and routing, and then gets no export. The crosswalk refusal is not even reached until QA passes.
  - This passage and #382's have each been changed once already (round 4's F1). Round 4's suggested wording had the same gap.
  - Fix: add the QA in both places, for example "its stop at 100 outlets with no series, its QA tests that need the coast, and its refusal of a crosswalk other than the stored one", or drop the list and say only that the job needs changing.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/pcic_hydrology.md:59 and 61 (F2) — the access table lists fwapg's crosswalk job among the readers of `services.pacificclimate.org`, and gives no fwapg reader for `beehive.pacificclimate.org`, though its column is "What wet and fwapg read there". The job reads `beehive` for everything (`PCIC=https://beehive.pacificclimate.org`: the network pages, the listing and the bulk series), and `beehive`'s robots.txt disallows every path. #382 now sends whoever settles how the job should read PCIC to this section, where they would find the wrong host and the narrower robots.txt rule. The clause is older than this branch, but the branch edited that row, and `NEWS.md` says the file was re-read.
  - Not changed by an earlier round.
  - Fix: move "fwapg's crosswalk job" to the `beehive` row.
  - **Rule:** code-check.md "Documentation Staleness"

Neither finding touches a computed value, a verdict, a tracked report or running code.
