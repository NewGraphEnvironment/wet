# Review round 6 (#241): enumeration of round 5's fixes

Scope: the two research passages 221fba37 changed, every row and reader of the access table in `research/pcic_hydrology.md`, two passages of issue #382, and other copies of the two changed facts. Nothing wider. No request was made to PCIC, so each statement about a robots.txt is checked against the recorded reads, not the live file.

## Checklist read

- `code-check.md`: 3 of 39 H3 headings opened ("Documentation Staleness", and the prose of "A guard's scope, escape hatches, and remedies" and "A proxy is not the property"), 36 not.
- `code-check-python.md` (9 headings), `code-check-r.md` (138), `code-check-shell.md` (77), `code-check-spatial.md` (103): none opened. The fixes hold prose only.
- index, diff and changed files read from file: the round's delta in full; the index searched for the three headings above, not read through; the changed passages and the sources below from the worktree. The branch diff was not read.

## Enumeration

### A. Commit 221fba37

| # | where | sentence in short | source | verdict |
|---|---|---|---|---|
| 1 | commit message | TaiESM1 inland needs a change to fwapg's job | rows 6 to 8 | ok |
| 2 | commit message | which PCIC host that job reads | row 19 | ok |
| 3 | `pcic_scenarios.md`:51 | TaiESM1 has no coast | tracked report: "whole in" Fraser, Columbia, Peace, both pathways | ok |
| 4 | same | the 14,577 are every coast outlet in the series set | report: 42 + 20 + 797 + 13,718 | ok |
| 5 | same | whole in the Fraser, Columbia and Peace | report | ok |
| 6 | same | its outlets with no series pass the 100 at which the job stops | report: 14,605, "yes"; job: `[ "$n" -le 100 ]`, else exit 1 | ok |
| 7 | same | no setting leaves a domain out | job: MODEL, SCENARIO, YEARS, WEEKLY, DAYS, FETCH_ONLY; batches drawn from every row of `fwapg.pcic_outlets` | ok |
| 8 | same | using it inland needs a change to the job | rows 6, 7. The list of changes is gone, and with it round 5's F1 | ok |

### B. The access table, row by row

| # | where | sentence in short | source | verdict |
|---|---|---|---|---|
| 9 | services., robots.txt | disallows `/data/`, `/bbox-server`, `/hydromosaic` and others; the quoted policy; `/portal/` not listed | #169 archive's findings, the 2026-11-25 read | ok |
| 10 | services., `/data/` | wet's gridded reader, `wet_pcic_fetch()` | `wet_pcic_url()`: base `services.../data/hydro_model_out` | ok |
| 11 | same | since #241 the scenario fetch run paces it | `scenario_basis_lib.R`, `gridded_fetch()`; log: 721 gridded rows, all `services` | ok |
| 12 | same | fwapg's `discharge.sh` | the script asks `data.`, with no `-L`, so as written it stops at the 301. The `data.` row's "as above" and the file's "Hosts" section say so | ok, loosely |
| 13 | same | the list of `/data/` readers as a whole | `scripts/wb_plateau_p.R` line 63 also reads `/data/` | **F2** |
| 14 | services., `/hydromosaic` | the channel-scale pilot | its log: 2,347 hydromosaic requests, all `services` | ok |
| 15 | same | since #240 `channel_scale_lib.R`, through `channel_temp_compare.R`, and `scenario_basis.R` under its switch | `pcic_host`; who sources the lib (`pcic_coverage.R` does too, for two helpers, and asks nothing); logs of #240 and #169, all `services` | ok |
| 16 | services., `/portal/` | the catalog | #169 archive's findings | ok |
| 17 | data. | 301 to the same path on services.; "as above" | #169 archive's findings | ok |
| 18 | beehive., robots.txt | `Disallow: /` for every agent; hydromosaic is served here too | #169 and #168 archives' findings | ok |
| 19 | beehive., readers | fwapg's crosswalk job makes all its PCIC requests to this host | job: `PCIC=` is fixed to beehive; its four `curl` calls (network count, network pages, bulk series, one listing) all use it; its helper scripts and SQL ask PCIC nothing; the same on the fork's fetched `newgraph` | ok |
| 20 | same | in wet, only the pilot's recheck of a disagreeing outlet names it | other files name it, and wet's research read it | **F1** |
| 21 | same | no outlet needed one | report: "beehive: no outlet needed it"; no beehive row in the log | ok |
| 22 | www.uvic.ca | disallows search queries and two unrelated paths; the pages this file cites | #169 archive's list of pages read; the rules themselves not re-read | ok |

### C. Issue #382, the two passages

| # | where | sentence in short | source | verdict |
|---|---|---|---|---|
| 23 | rule 4 | 16 of 18 runs have a series at every outlet expected, so the job takes them as it stands | report | ok |
| 24 | rule 4 | TaiESM1's two have none at the 14,577 on the coast, whole elsewhere | rows 3 to 5 | ok |
| 25 | rule 4 | the job stops on them; no setting leaves a domain out; using TaiESM1 inland needs a change to the job | rows 6 to 8 | ok |
| 26 | How PCIC is read | wet's scenario fetch: one at a time, at least 10 s apart, under the lock, described in the section it points to | the section; `scenario_basis_lib.R` | ok |
| 27 | How PCIC is read | fwapg's job fetches three batches at once, no pause and no lock | job: `xargs -P 3`; its only `sleep` follows a failed try; no lock | ok |
| 28 | How PCIC is read | how it should read the CMIP6 runs is settled before the first is fetched | a plan | ok |

### D. Other copies of the changed facts

| # | fact | copies found | verdict |
|---|---|---|---|
| 29 | which host fwapg's job reads | `pcic_channel_scale.md` lines 23, 24 and 93, `CLAUDE.md`, `NEWS.md`, `scripts/` comments: none gives the job another host | ok |
| 30 | who in wet reads beehive | `discharge_publish.md`, Evidence: an API read there on 2026-10-12, against the access table | **F1** |
| 31 | what the job does with TaiESM1 | `pcic_scenarios.md` lines 9, 42 and 49; `pcic_channel_scale.md`:92; `water_balance_method.md`:282; `research/README.md`; `CLAUDE.md`; `NEWS.md`; rule 4 in `scenario_basis.R`: each says the runs lack the coast or that the job stops past 100, and none says inland needs no change | ok |
| 32 | what the job refuses | `pcic_channel_scale.md`:92 and `scenario_basis.R`'s rule 4: a crosswalk other than the stored one, as `pcic_export.sql` does; neither offers it as the whole list of changes | ok |

Total: 32 rows. 29 ok (one of them loosely, row 12), 2 carrying F1 (rows 20, 30), 1 carrying F2 (row 13). Both of round 5's findings are fixed.

## Findings

- **[severity: fragile]** research/pcic_hydrology.md:61 (F1) — "In wet, only the channel-scale pilot's recheck of a disagreeing outlet names it, and no outlet needed one" is false as written, and a reader takes from it that wet has never read a host whose robots.txt disallows everything.
  - wet's research did read it. `research/discharge_publish.md`, "Evidence", cites `https://beehive.pacificclimate.org/hydromosaic/` as read on 2026-10-12 (`/variables`, `/outlets`, one outlet's listing). The #168 archive's findings record one listing read from `beehive` in the pilot's exploration. Both came before the robots.txt was read.
  - Other files name the host too: `README.md`:75 and `vignettes/segment-discharge.Rmd`:244 and 1042 link its `/chyp/` page.
  - The sentence was written by round 5's fix; the claim it replaced ("nothing wet reads uses it") was narrower.
  - Fix: limit it to scripts and name the reads, for example "Of wet's scripts, only the channel-scale pilot can ask it (its recheck of a disagreeing outlet), and no outlet needed one; its API was read by hand on 2026-10-12 (`discharge_publish.md`) and in the pilot's exploration, before its robots.txt was read."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/pcic_hydrology.md:59 (F2) — the `/data/` readers listed for `services.pacificclimate.org` leave out `scripts/wb_plateau_p.R`. Line 63 of that script fetches `https://services.pacificclimate.org/data/pcds/lister/climo/ENV-ASP/` (its `prism_list`, a station listing) through `wet_download()`, not `wet_pcic_fetch()`. The path is under `Disallow: /data/`.
  - The copy in use was fetched on 2026-10-07 and is kept. A run without the kept file asks again, with no fetch switch, pacing, lock or log, and nothing in this section says so: its account of unpaced reads covers `wet_pcic_fetch()` only.
  - Older than this branch and missed by the earlier rounds.
  - Fix: add it to the cell, for example "and `scripts/wb_plateau_p.R`'s one station listing (`/data/pcds/`, kept since 2026-10-07)".
  - **Rule:** code-check.md "Documentation Staleness"

Neither finding touches a computed value, a verdict, a tracked report or running code.
