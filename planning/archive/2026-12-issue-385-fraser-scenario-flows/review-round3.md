## Checklist read

- `code-check.md`: the opening prose (about the first 22 lines, without table rows) of all 14 H3 under "Mechanisms"; the other headings from the index only.
- `code-check-r.md`, `code-check-spatial.md`, `code-check-shell.md`, `code-check-python.md`: headings from the index only.

index, diff and changed files read from file

## Enumeration

About 95 sentences checked: the changed ones in `CLAUDE.md` (3), `NEWS.md` (2), `research/README.md` (2 rows), `research/pcic_hydrology.md` (4), `research/pcic_scenarios.md` (about 40), `progress.md`'s 2026-12-28 section (about 20), the ticked boxes of `task_plan.md`, and the bodies of wet#382, #398, #399 and fwapg#70. About 200 numbers, 90 of them the research table's cells.

| claim | source | verdict |
|---|---|---|
| research table, 6 rows x 13 (year and months) | report, "At the 73 gauges", and medians recomputed from the per-gauge rows | all 78 values right |
| +11.5 % year; over twice in Dec-Apr; under half in Jul, Aug (also NEWS: -56 % Aug) | report | right (+166, +177, +245, +330, +149; -59, -56) |
| 2070-2099 RCP 8.5: Dec-Mar up at 71 or more; Jul down at 67, Aug at 64 | recomputed from the kept accumulations | right (71, 72, 72, 72; 67; 64) |
| **Aug 2011-2040 down at 45 and 56 gauges** | same | **wrong: 47 and 59 (finding 1)** |
| the year: all six agree at 17-22 in three cases, 7 or fewer in the other three | report | right (19, 22, 17; 5, 7, 2) |
| lowest-to-highest width, median 14 to 31; 14 and 17 in 2011-2040 | per-gauge rows | right (13.8 to 30.5; 13.8, 16.9) |
| median segment +19.1, +10.2, +1.9, +3.7 | report | right |
| 11 glacier gauges: median change below zero in every case | per-gauge rows | right (-2.0, -6.0, -2.5, -2.9, -1.4, -0.8); the heading says more (finding 4) |
| Chilko 08MA001 down under all six in all six cases | per-gauge rows | right; "by 10 to 28 %" is the medians' range (finding 3) |
| 644,710; 1,012,101; 11,806; 12,248; 5,239; 102; 631 M; 105 M | report | right |
| **891 and 1,164 days with no RUNOFF in any Fraser cell** | `progress.md`; 48 files re-read | **wrong (finding 2)** |
| the rule-5 files, the identity (June, every polygon), the join (SALR, twelve months), 1e-9, the three md5s, the segment count | report, `scripts/scenario_output.R` | right |
| **PNWNAmet "gives the pilot's four flows"** | pilot report, lines 227-233 | **four of six (finding 5)** |
| 2,136 requests, all 200, no retry, 31.5 GiB, 7.8 h, at least 11 s apart | request log (2,136 distinct; 31.48; 7.79; 11.0) | right |
| 2,856 cached; file sizes in the two bands; 6,694 empty cells | the cached files (sizes of all; cells of 16) | right |
| made twice at a2af5639, byte-identical, no request; 36 made at 303 s, six at a time; 12 baselines cached | the two saved reports, the committed report, the build logs, the log copy | right |
| merge 3a369877 changes no keyed file and no reference report; 146c980c moved only `CLAUDE.md`, `NEWS.md` of the plan's files | `git diff` | right |
| "No function changed" | `git diff origin/main...HEAD` | right |
| the `CLAUDE.md` bullet: switch, log, cache, key, refusals, files | script and lib | right, but for "not built" (finding 7) |
| #398's row counts, crate, loader, reader and code lists | report, `scripts/*_lib.R` | right; "any answer below" is not (finding 8) |
| #399 and fwapg#70: 16 of 18, 14,577, 48,716, 17 GiB, 13 h and 1.5 h, 100 missing, 500 outlets, three at once, 40.5M rows, about an hour a build | scenario_basis report, `research/pcic_channel_scale.md`, fwapg's job and its README | right |
| #382: 0.031, 0.030, -0.009, 0.067, 62 mm | scenario_basis report | right |

**Old #382 against the four bodies:** nothing a builder needs is lost. The one fact in none of them is that rule 4 was registered at 4fd260e before any value was read (kept in `research/pcic_scenarios.md`).

**Private facts:** none found in the docs or planning diff, or in the four bodies. The repositories they link are public.

## Findings

1. **[severity: bug]** `research/pcic_scenarios.md:91`: "In August 2011-2040 they already agree on less at 45 gauges under RCP 4.5 and 56 under RCP 8.5" is wrong; the counts are **47 and 59**. Recomputed from the kept accumulations at the 73 gauges. The report prints whole percents, so a highest change of -0.3 % shows as `-0`; 45 and 56 are what you get by counting only highs of -1 or lower. The script itself counts by sign on unrounded values (`agree()`), as the year's counts do. The report prints no monthly agreement count, so the sentence has no source line to check against.
  - **Rule:** code-check.md "One fact derived twice"

2. **[severity: bug]** `research/pcic_scenarios.md:103`, and `planning/active/progress.md:111` where the figure is recorded: the 891 and 1,164 days are not days with no RUNOFF in any Fraser cell. The probe counted days whose **sum** over the cells is at or below 0, but the packed files' zero decodes to a tiny negative number in some runs and a tiny positive one in others. I re-read 48 RUNOFF files (four years of each of the twelve runs) with that test. It flags 121 days, and on 39 of them some cell has more than 0.001 mm (up to 0.017 mm). It also misses every such day in runs whose zero is positive: CNRM-CM5 RCP 8.5 has 10 in 1985, and none is counted. Days with no cell above 0.001 mm in those files: 126 over the box, 133 over the Fraser's cells. The same sentence has four more problems:
   - The count is over the whole box the files cover (14,954 cells with values), not the Fraser's (8,232).
   - The days are summed over twelve runs, which it does not say.
   - "BASEFLOW has none" is not in `progress.md`. The 8 BASEFLOW files I read agree with it.
   - "They are frozen days, not missing data" rests on two facts that do not show it. A file cut short also "holds every day" and keeps the same empty cells, and its missing days read as zero (the lib's own comment at `so_hold_sizes()`). The size check is what rules that out. The flows are not affected: the offset is a few millionths of a mm a day.
   - `progress.md` also states "all between November and March", which rests on the same test.
   - **Fix:** recount with a per-cell threshold (half the packing step), over the Fraser's cells, or drop the numbers.
  - **Rule:** code-check.md "A proxy is not the property"

3. **[severity: fragile]** `research/pcic_scenarios.md:95`: "Chilko River ... falls under all six models in all six cases, by 10 to 28 %". The range is of the six models' **median**. Single models fall by 2.6 % (RCP 8.5, 2011-2040) to 32.2 % (RCP 4.5, 2070-2099). As written, it says every model falls by at least 10 %.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** `research/pcic_scenarios.md:95`, bold lead: "The glacier-fed gauges go the other way." Only their median does. From 2 to 5 of the 11 rise in each case (5 under RCP 8.5 in 2041-2070), and 08JA015 and 08ME027 rise in all six cases (+1.9 to +11.5 %, +3.8 to +17.9 %). The last median is only -0.8 %.
  - **Rule:** none

5. **[severity: fragile]** `research/pcic_scenarios.md:78`: "PNWNAmet by this path gives the pilot's four flows". The pilot's report gives this accumulation at six sites, all in the Fraser. The build compares four and does not compare the headwater (0.10 m3/s) or the confluence (7.23). Say "at four of the pilot's six sites". Line 57 ("its four Fraser sites") and `research/pcic_channel_scale.md:94` carry the same older wording.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: fragile]** Statements elsewhere in `research/` that this build makes stale:
   - `pcic_hydrology.md:65`: "Any other call of `wet_pcic_fetch()` is unpaced and takes no lock", after naming only `scripts/scenario_basis.R`'s fetch run. `scripts/scenario_output.R`'s is paced and locked too. `CLAUDE.md` was updated for this; this line was not.
   - `pcic_hydrology.md:9`: "the fetch run of `scripts/scenario_basis.R` reads it by the manners ..., and any other call is unpaced". Same.
   - `fwapg_mad_method.md:80`: "only their script paces itself". Same.
   - `pcic_hydrology.md:24`: "the other runs' spans rest on the catalog". Line 68, new here, says all twelve runs were read to 2099-12-31, so only their 1945 start still rests on it.
   - `discharge_publish.md:75`: restating the `pick` rule for several periods "is undecided until one is built". One is built, and it is still undecided (#398).
  - **Rule:** code-check.md "Documentation Staleness"

7. **[severity: fragile]** `CLAUDE.md`, the `scripts/scenario_output.R` bullet: "a run and period with a file missing reading 'not built'". That holds for the three later periods only. A missing 1981-2010 file stops the script (`scripts/scenario_output.R`, "are not cached in ..."), and no report is written.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

8. **[severity: fragile]** wet#398's body: "any answer below can be stored without asking PCIC for anything or building the flows again". Its own item 4 contradicts the second half: a 2071-2099 period needs an accumulation made again for each run. Whatever the answer, the per-segment step must also be run again, because no per-segment table was written. "Without asking PCIC for anything" is right. wet#382's first line has the same slip: it says the flows "exist per Freshwater Atlas segment", but what is kept is per polygon.
  - **Rule:** none

9. **[severity: fragile]** `planning/active/task_plan.md:53` and `:59`: two ticked boxes say things that did not happen as written. Line 53 has `/code-check` run "before anything is accumulated"; the thirteen baseline accumulations came first. Line 59 has the baseline report "Run twice: byte-identical"; the two differed in the request-log lines, because the fetch was running. `progress.md` (lines 110 and 112) says both plainly, so only the ticked text is wrong. A few words on each box would fix it.
  - **Rule:** none

## Not checked

- The full 1,428 RUNOFF and 1,428 BASEFLOW files (finding 2 rests on 48 and 8).
- Whether "a large winter percentage is partly a small winter flow to begin with" (`research/pcic_scenarios.md:91`): the report prints no monthly baseline flow, so nothing tracked shows it.
- `progress.md`'s statements on the lock, the detached run and the deadline.
