# Findings — Backlog move 25: The registered scenario checks, and the PCIC research file re-read (#241)

## Issue context

**If we do it:** the two registered checks the scenario build rests on are run, and `research/pcic_hydrology.md` is current throughout. **If we never do:** wet publishes 1981–2010 normals only, and four claims in that research file keep their September date.

Order: `planning/backlog.md`, move 25. Run `/planning-init <this issue>`: one phase, one PR. It starts after move 24, so one session reads from PCIC at a time, and after move 34, whose coverage rerun moves `research/pcic_scenarios.md`, which this move edits, and move 40 (#297, move 29's second pull request), which edits one line of it. No answer from PCIC on how it would like bulk reads done had come by mid-December 2026, so how PCIC's paths are read was to be settled when this move was planned (the owner, 2026-12-14). Move 24 (PR #350) settled it: `/hydromosaic` is read through the shared, polite reader `scripts/channel_scale_lib.R` (the owner's decision 1a at move 24's plan gate, recorded in `CLAUDE.md` and `research/pcic_hydrology.md`). This move sources that reader and its listing and bulk caches, repoints `scripts/scenario_basis.R`'s listing directory on its rerun, and its rerun refreshes the scenario-basis report's stale `bundle:` md5 line (stale since move 34 rebuilt the monthly bundle).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 25, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 27: the registered scenario checks, and the research file re-read

**Why here:** both read paths PCIC's robots.txt disallows, so one polite, logged session serves both. The scenario build itself is more than one PR: this move runs the checks and files the build as its own issue.

**Touches:** `scripts/scenario_basis.R`, `data/checks/scenario_basis_20260717.txt`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`.

**Decided at the gate:** under rule 5's fail, the choice in the Fraser returns to the owner with both generations' scores; the build's stored-data decisions (period labels, `pick` per period, dataset or partitions, the ensemble statistic) go to the build's own plan gate.

| issue | title |
|---|---|
| #4 | Scenario period means: run the registered checks, then build on CMIP6 routed and CMIP5 gridded by domain |
| #205 | Re-verify research/pcic_hydrology.md against PCIC's products as they stand |

## What the exploration measured (2026-12-19, no request made to PCIC)

- Listing caches under `<data root>/channel_scale/`: `listing/` 168 `.json.gz`, `raw/services/listing/` 247 `.json`, 320 distinct outlets between them. No `scenario_basis/listing/` directory exists.
- Past listing requests answered in 0.14 to 0.15 s on average, about 23 KB each (`data/logs/168/`, `data/logs/240/`).
- A cached Fraser subset is about 24 MB; its header carries `time:calendar = "standard"` and `domain` (read from the PNWNAmet RUNOFF file).
- `<data root>/wb_small_basin/` holds one glacier cache.
- The data volume had 440 GB free.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Recording the gate answers cut `task_plan.md` from the first `## Open decisions`, which is quoted inside Phase 1's first box, so Phases 1 to 4 and Validation were dropped | Restored from the park commit and the edit redone on the heading at line start (`^## Open decisions$`); the commit was unpushed and amended. Phase 1's items were re-checked against the code, since the three review rounds were pointed at the cut file |

## The request log's `secs` on gridded rows includes the 10 s pause

`wet_pcic_fetch()` starts its timer before the transport, and the paced transport waits inside
it. `utc` is stamped when the request ends. So two rows about 13 s apart do not show the pause;
file birth and last-write times do (10.05 to 10.15 s idle, 2026-12-19). `R/` is not edited here.

## Not done: the CMIP5 runs' domain could now be measured

`scripts/pcic_coverage.R` and `research/pcic_scenarios.md` give the CMIP5 runs' domain as PCIC's
statement (Peace, Fraser and Columbia), "not measured here". The cached gridded subsets cover the
Fraser only, so they could confirm that basin and say nothing of the other two. Left as it is.

## CNRM-ESM2-1 does not have extra series: a misread note

The research files, #4 and rule 4's registered text said CNRM-ESM2-1 has series at outlets where
PNWNAmet has none. fwapg's `research/pcic_routed_flow_periods.md` says 3 of the 28 empty outlets
also answered 422 for that model and "the other 25 were not tried"; wet read the untried ones as
having series. Rule 4's listings: all 28 are empty for every run (B = 0). The rule block is not
edited; the research files are corrected.
