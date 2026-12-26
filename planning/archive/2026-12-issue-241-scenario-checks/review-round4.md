# Review round 4 (#241): enumeration of what was written since 658fbdda

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped) and "Documentation Staleness"; the other 24 headings by index line only.
- `code-check-r.md`: 17 of 138 headings opened, the longest of them to their first 2,600 characters: "A design matrix does not hold everything a formula says", "`curl`'s `timeout` handle option drops the fraction of a second", "A `function(...)` mock hides arguments the real callee no longer accepts", "`tryCatch(warning = )` DISCARDS the value the expression produced", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`read.delim()` quotes by default, so a `"` in a field silently swallows rows", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`on.exit()` at a script's top level never fires", "`paste()` with a zero-length argument returns length ONE, not zero", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "A database driver's value is not a base R type — and it fails twice". 121 not opened.
- `code-check-shell.md`: 2 of 77 opened (the `pgrep -f` waiter, the failed `cd`); 75 not opened. The change set holds no shell.
- `code-check-spatial.md`: 4 of 103 opened (THREDDS NCSS, terra results in memory, GDAL's cached failed open, range support by a 206); 99 not opened. The change set holds no spatial code.
- The only code change since 658fbdda on this branch's own commits is one comment, so the code sections were read lightly and the prose mechanisms in full.
- index, diff and changed files read from file: the index in part (its Python section and most of its R section), the delta in full, the branch diff by its file list and the scenario scripts, and the changed scripts, reports and research passages from the worktree.

## Enumeration

Sources recomputed for this round, not taken from another sentence: all 48,716 cached listings parsed; `pcic.fwa_crosswalk` counted by domain and flag; every row of the request log (49,117); the md5 of md5s of the listings and of each of the 12 CMIP5 runs' 60 files; the kept outlets of the pilot's bulk cache against the listings; two of the 48 RCP 8.5 against 4.5 differences recomputed from the files; the headers of 12 CMIP5 files; fwapg's crosswalk job. Rule 5's flow statistics were not recomputed: they rest on the tracked report, which two runs wrote identically and which agrees with the 2026-12-19 preview.

### A. `data/checks/scenario_basis_20260717.txt`

| # | line in short | source checked | verdict |
|---|---|---|---|
| 1 | first fetch 2026-12-19 19:39:40 UTC | log, first row | ok |
| 2 | script commit b824bbe1 | `git diff b824bbe1 HEAD -- R scripts inst tests data-raw DESCRIPTION`: one comment line in `scripts/channel_scale_lib.R` is the only difference, no code | ok |
| 3 | bundle md5 b926997c | the file | ok |
| 4 | requests logged 49,117, 11,953.3 MiB | log | ok |
| 5 | PCIC access: one at a time by the shared reader's manners | log: no gap under 10 s | ok |
| 6 | crosswalk 48,716; S 48,688 | database | ok |
| 7 | listings md5 of md5s 9211630f… | recomputed | ok |
| 8 | 28 outlets with no streamflow series at all | listings; the same 28 ids as the crosswalk's `no_series` | ok |
| 9 | PNWNAmet's listing and S disagree at 0 | listings, database | ok |
| 10 | the 16 rows A 0, B 0, 28 with no series, whole in all four domains | listings: 48,688 per run | ok |
| 11 | TaiESM1's 2 rows: A 14,577, all coast, 14,605 with no series, over 100, 13,718 placed | listings (34,111 per run), database | ok |
| 12 | fails day 0 in all 18 rows | listings: every row 1950-01-01 to 2100-12-31 (GCMs) or 2012-12-31, counts equal | ok |
| 13 | A by flag: 16 "none", 2 with broken_chain 42, demoted 20, no_candidate 797, placed 13,718 | database, coast rows | ok |
| 14 | 18 verdicts | rule 4's typed order against rows 10 to 13 | ok |
| 15 | B by domain 0 in 18 rows; A placed 13,718 on the coast in 2 | listings, database | ok |
| 16 | listing against bulk: none in 18 rows | bulk cache: every kept outlet listed in all 18 runs; 74 markers for TaiESM1 ssp245 only | ok |
| 17 | listings whose last request answered 404: 0 | log | ok |
| 18 | 320 listings with no logged request | 48,716 less 48,396 distinct files | ok |
| 19 | RCP 4.5: 0.031, −0.009, pass | limits in the rule; preview | ok |
| 20 | RCP 4.5's 6 runs, 60 files each, 6 md5s | recomputed | ok |
| 21 | RCP 8.5 check files (96) | 6 GCMs × 4 years × 2 variables × 2 pathways | ok |
| 22 | each GCM alone, RCP 4.5 (6 rows) | report | ok |
| 23 | signed −0.016; without 11 gauges 0.033, −0.011; both name RCP 4.5 | `beside_lines()`; 11 of the 73 rows over 0.05 | ok |
| 24 | RCP 8.5 against 4.5 (48 rows) | HadGEM2-ES 1981 RUNOFF 62.394067 and CNRM-CM5 1981 BASEFLOW 8.951088 recomputed; 12 rows "reported only", all 2008 | ok |
| 25 | RCP 8.5 scored: 0.030, −0.009, pass | rule: all 36 rows of 1981, 1993 and 2005 exceed the step | ok |
| 26 | RCP 8.5's 6 runs, 60 files each, 6 md5s | recomputed | ok |
| 27 | each GCM alone, RCP 8.5 (6 rows) | report | ok |
| 28 | signed −0.017; without the 11: 0.032, −0.009; both name RCP 8.5 | `beside_lines()` | ok |
| 29 | verdict: the Fraser builds on CMIP5 gridded | rows 19 and 25 | ok |

### B. `data/checks/pcic_coverage_20260717.txt`

| # | line in short | source checked | verdict |
|---|---|---|---|
| 30 | wet commit 25177052 | the commit that holds the scenario report it reads | ok |
| 31 | rule 4 ran; rule 5 ran: the Fraser builds on CMIP5 gridded | scenario report | ok |
| 32 | the two "waits on" lines gone | `r4_ran`, `r5_ran` in the script | ok |
| 33 | GEOGLOWS v2 scored by zone, not by group (runoff_products_compare) | that report scores it at 217 gauges | ok |
| 34 | group table md5 c103317d… unmoved | the file | ok |

### C. `research/pcic_scenarios.md`

| # | sentence in short | source checked | verdict |
|---|---|---|---|
| 35 | Verified line: dates, #241 ran the rules | reports, git log | ok |
| 36 | group table identical, md5 unmoved by #241's rerun | delta, the file | ok |
| 37 | made twice at b824bbe1, byte-identical, no request | the two exit files; report md5; log rows and md5 equal the count taken before | ok |
| 38 | the fetch ran 2026-12-19 to 2026-12-25 | log | ok |
| 39 | the two checks have run "and it holds" | rows 14, 29 | ok |
| 40 | 16 of 18 have a series at every outlet the crosswalk expects one, so go through the job as it stands | row 10; the rule's typed verdict | ok |
| 41 | TaiESM1: none of 14,577 on the coast, all of them elsewhere | listings: 12,387 + 11,033 + 10,691 = 34,111 | ok |
| 42 | median 3.1 % and 3.0 %, limit 5 % | rows 19, 25 | ok |
| 43 | scenarios not built (#382); what its gate settles | issue #382 | ok |
| 44 | rule 4 finds the same GCM count at every outlet with a series | listings: 17 rows at each of 14,577 coast outlets, 19 elsewhere (PNWNAmet and two per GCM) | ok |
| 45 | the coverage report names that report for all three | row 33 and its two neighbours | ok |
| 46 | run over the listings of all 48,716 outlets | listings | ok |
| 47 | table row: 8 GCMs × 2, 16 runs, 0, 0 | row 10 | ok |
| 48 | table row: TaiESM1 × 2, 14,577, 13,718 placed, 0 | rows 11, 15 | ok |
| 49 | the 14,577 are every coast outlet in the series set | database: 42 + 20 + 797 + 13,718 | ok |
| 50 | "so it runs only with the coast left out" | fwapg's `extras/pcic_crosswalk/pcic_crosswalk.sh` and `sql/pcic_export.sql` | **F1** |
| 51 | whole in the Fraser, Columbia and Peace | row 11 | ok |
| 52 | the 28 have none for any run, their listings empty | listings | ok |
| 53 | every run but TaiESM1 has exactly the crosswalk's outlets | listings | ok |
| 54 | no listed series fails the day test | row 12 | ok |
| 55 | PNWNAmet's listings agree at every outlet | row 9 | ok |
| 56 | listings agree with the bulk cache wherever both exist | row 16 | ok |
| 57 | the pass conditions, reworded from "when it runs" | the registered rule | ok |
| 58 | table: RCP 4.5 and RCP 8.5 rows | rows 19, 25 | ok |
| 59 | table: nine CMIP6 GCMs 0.082, −0.036, fail | the pilot report's Domains line | ok |
| 60 | for every GCM the three years differ by far more than the step, up to 62 mm | row 24: least 8.43 mm against steps under 0.005 | ok |
| 61 | that is why RCP 8.5 was scored | the rule | ok |
| 62 | runs slightly low, −1.6 % and −1.7 % | rows 23, 28 | ok |
| 63 | glaciers do not decide it, 0.033 and 0.032 without the 11 | rows 23, 28; both still under 0.05 | ok |
| 64 | one model alone can miss: ACCESS1-0 under RCP 8.5, 0.067 | row 27 | ok |
| 65 | "a single model's flow is less sure than the six models' median" | rows 22, 27 | **F3** |
| 66 | a fail "could have been" model structure; the CMIP6 row is a reference | the report's three differences | ok |
| 67 | Wrong turns: three files said it until 2026-12-25 | `git grep` at 658fbdda: those three research files and the rule block, plus one plain list of GCM names | ok |
| 68 | fwapg's note: 3 of the 28 tried and empty, 25 not tried | fwapg's research file, "The crosswalk does not depend on the years" | ok |

### D. Other research files

| # | sentence in short | source checked | verdict |
|---|---|---|---|
| 69 | `pcic_hydrology.md`: `/data/` asked 721 times, one year of one variable each | log: 720 answers and 1 retry | ok |
| 70 | 10.6 GiB in 2.5 hours | log: 10.62 GiB, 2.53 h | ok |
| 71 | `/hydromosaic` 48,396 times, 1.1 GiB | log: 1.06 GiB | ok |
| 72 | at least 10 s apart; no 429, 503 or 404 | log | ok |
| 73 | one transfer stopped at 4.2 MB, retry 40 s later | log | ok |
| 74 | listings 5.9 days, 3.75 hours with no fetch running | log: 141.8 h, one gap of 13,500 s | ok |
| 75 | `README.md`, hydrology row: re-read dates; the scenario fetch reads `/data/` the same way | the file's Verified line; the transport | ok |
| 76 | `README.md`, scenarios row: 16 of 18, TaiESM1's two, the Fraser passes | sections A, C | ok |
| 77 | `fwapg_mad_method.md`: the owner chose to read `/data/` one request at a time, 10 s apart, said of a rerun of the Fraser parity | the decision's text; `scripts/mad_basin.R`; `R/wet_pcic_fetch.R` | **F4** |
| 78 | `pcic_channel_scale.md`: the pilot left the fallback unscored; rule 5 passed on 2026-12-25 | row 29 | ok |
| 79 | "What move 7 builds on": Verified line | row 35 | ok |
| 80 | first check: 16 of 18 match, TaiESM1's two lack the whole coast | section A | ok |
| 81 | the Fraser: passed under both pathways | rows 19, 25 | ok |
| 82 | `water_balance_method.md`: 16 of 18 go through as it stands, TaiESM1's two have no coast series, none built | section A | ok |

### E. `CLAUDE.md`, `NEWS.md`, `scripts/`

| # | sentence in short | source checked | verdict |
|---|---|---|---|
| 83 | `CLAUDE.md`: each CMIP5 run's header read, standard calendar | 12 headers | ok |
| 84 | since #241 the fetch run reads `/data/` by the same manners, through a transport under `wet_pcic_fetch()` | `install_paced_transport()` | ok |
| 85 | any other call is unpaced and takes no lock | code | ok |
| 86 | the switch: `1` fetches the gridded files, then the listings, and exits | the fetch block | ok |
| 87 | `listings` fetches the listings alone | the fetch block | ok |
| 88 | one at a time, under the lock, each logged; an early request refuses the run | code, `fetch_guard()` | ok |
| 89 | unset: from the cache, no request, byte-identical at one commit; "not run" where files are missing | code; row 37 | ok |
| 90 | run in #241: 16 of 18, TaiESM1's two, the Fraser | section A | ok |
| 91 | both ran; only TaiESM1 short; the build is #382 | section A; the issue | ok |
| 92 | `NEWS.md`: no function changed | branch diff: nothing under `R/` | ok |
| 93 | the two checks have run | reports | ok |
| 94 | 16 cover every outlet the 1981–2010 flow is built on; TaiESM1's two have nothing on the coast | listings; placed outlets are within S | ok |
| 95 | CMIP5 close enough to build on under both pathways; none published (#382) | rows 19, 25 | ok |
| 96 | `pcic_hydrology.md` re-read (#205); the coverage report says where GEOGLOWS is scored (#355) | the file's Verified line; row 33 | ok |
| 97 | `scripts/channel_scale_lib.R` header: who sources it, "move 25" dropped | `source()` calls: two scripts | ok |
| 98 | same header, the copy of row 85's fact: gridded reads "do not take" the lock | `paced_http_disk()`, `gridded_fetch()` | **F5** |

### F. Issue #382

| # | sentence in short | source checked | verdict |
|---|---|---|---|
| 99 | filed from #241; both rules registered at 4fd260e before any value was read | the registration | ok |
| 100 | 16 of 18, so the job takes them as it stands | row 10 | ok |
| 101 | TaiESM1: none of 14,577, whole elsewhere | row 11 | ok |
| 102 | "The job stops on them unless the coast is left out" | fwapg's job | **F1** |
| 103 | passes under both pathways at 73 gauges; the two table rows; the limits | rows 19, 25 | ok |
| 104 | ACCESS1-0 under RCP 8.5, 0.067 | row 27 | ok |
| 105 | the pathways differ before 2006, up to 62 mm in the years compared | row 24 | ok |
| 106 | about 17 GiB a run; 13 hours at the pilot's pace, 1.5 at the job's; 18 runs | `pcic_channel_scale.md`, "Cost"; fwapg's file | ok |
| 107 | the 1981–2010 files of all 12 CMIP5 runs are cached (the Fraser) | 720 files | ok |
| 108 | "PCIC is read politely: one request at a time … under the shared reader's lock" | fwapg's job, which the bullet above uses "as it stands" | **F2** |
| 109 | periods; files end 2099-12-31; change within one run; the glacier model | `pcic_hydrology.md`, run table | ok |
| 110 | the gate's list; 2070 in two periods; the keys sized for three scenarios | `research/discharge_publish.md` | ok |

### G. `planning/active/`, entries added since 658fbdda

| # | claim in short | source checked | verdict |
|---|---|---|---|
| 111 | resume check: 11,070 cached, 10,751 asked, 37,646 left, all 200 | log: 10,750 rows by that second | ok (one row's timing) |
| 112 | "gaps 10 to 11 s" | log: one gap of 13 s among 10,749 | ok but for that one; a working note, not raised |
| 113 | crash: last request 03:08:05Z; 44,109 cached; 43,789 asked; 28 empty, the `no_series` ids | log, cache checks, database | ok |
| 114 | restart 06:53:05Z, 4,607 left, the dead lock removed by itself | log, fetch log | ok |
| 115 | 10.26 s each over the last 2,000 | log: 10.29 s | ok to a tenth |
| 116 | exit 0 at 20:01:11Z; 49,117 requests; the last 4,607 at 10 to 14 s | log, fetch log | ok |
| 117 | reports started 20:03Z; at 00:05Z rule 5 on the last two of 12 runs | report log | ok |
| 118 | both ended 00:12:55Z and 00:13:18Z; md5 2d31bd4c…; log unmoved | exit files, files | ok |
| 119 | the merge moved none of the files the reports are made from | `git diff 658fbdda b824bbe1`: six `R/` files of the catalogue and segment readers, none of them called by `scripts/scenario_basis.R` | ok for the scenario report, whose entry it is |
| 120 | findings: the cached subsets cover the Fraser only | file names and extents | ok |
| 121 | findings: the misread CNRM-ESM2-1 note | row 68 | ok |
| 122 | task_plan's ticks: worktree removed, two equal reports, issue filed | `git worktree list`, rows 37, 99 | ok |
| 123 | test counts, the machine's load, the waiter's exit | no log of them was found | not checked |

Total: 123 rows (some hold several like lines): 116 ok, 6 rows carrying the five findings, 1 not checked.

**Other copies searched for** in `research/`, `CLAUDE.md`, `README.md`, `scripts/`, `R/`, `vignettes/`, `NEWS.md` and `tests/`: none still says the checks have not run, that PCIC is still to be asked (the 2026-11-25 decision is told as history), that the build is #4's, or that CNRM-ESM2-1 has series PNWNAmet lacks, outside the registered rule block. `scripts/pcic_coverage.R`'s "not run" lines are conditional and did not print. #4's own body still says all of these; the pull request closes it.

**Private text:** the lines added since 658fbdda in `planning/active/`, `research/` and `NEWS.md`, and #382's body, were searched for machine names, home paths, addresses and credentials: none found.

## Findings

- **[severity: bug]** research/pcic_scenarios.md:51, and issue #382's rule 4 bullet (F1) — "so it runs only with the coast left out" and "The job stops on them unless the coast is left out". fwapg's job has no way to leave a domain out: its settings are model, scenario, years, weekly, days and fetch-only, and it takes every outlet of the network. Nor would dropping the coast be enough. The export refuses a run whose crosswalk md5 or weights differ from the runs already in `pcic.runs`, and a crosswalk built without coast series differs from the stored one. Neither the rule nor the report says a partial run works: they say only that the job stops past 100 outlets with no series. Whoever builds #382 would plan TaiESM1 inland as a setting when it is a change to fwapg's job. Fix: say the job stops on both runs as it stands, and that using TaiESM1 where it is whole needs a change to the job (its 100-outlet stop and its crosswalk check).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** issue #382, "The build" (F2) — "PCIC is read politely: one request at a time, at least 10 s apart, under the shared reader's lock" is written for the whole build, while the bullet above it sends the 18 CMIP6 runs through fwapg's job "as it stands", at "about 1.5 [hours] at the job's" pace. That job fetches three batches at once (`xargs -P 3`), with no pause between requests and no lock, from the `beehive` host, whose robots.txt disallows every path (`research/pcic_hydrology.md`, the access table). The 1.5 hours depends on the three at once. A builder who runs the job as told breaks the manners the next bullet states. Fix: say the polite rule holds today for wet's reads only, and that fwapg's job has to be given the same manners before it fetches a CMIP6 run, so 1.5 hours is not the pace to plan on.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/pcic_scenarios.md, "One model alone can miss the limit" (F3) — "a single model's flow is less sure than the six models' median" is wider than its evidence. The report's per-model lines show single models closer to PNWNAmet than the median of six: under RCP 4.5, CCSM4 (0.027) and MPI-ESM-LR (0.028) against 0.031; under RCP 8.5, CCSM4 (0.019) against 0.030. What the report supports is that one of the twelve runs alone misses the annual limit. Fix: end the bullet at "so this decides nothing", or say single models range from 0.019 to 0.067 against the six's 0.030 and 0.031.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/fwapg_mad_method.md:80 (F4) — of a rerun of `scripts/mad_basin.R` from an empty cache: "the owner chose on 2026-12-19 to read it one request at a time, at least 10 s apart". The decision was asked and answered for the Fraser check, and only `scripts/scenario_basis.R`'s fetch run is paced. `scripts/mad_basin.R` calls `wet_pcic_annual()`, whose `wet_pcic_fetch()` requests are unpaced and take no lock, as `research/pcic_hydrology.md` and `CLAUDE.md` both say. A reader who reruns the parity would believe it reads politely. It is the same over-wide sentence round 3 found in `pcic_hydrology.md`'s Hosts section, in another file. Fix: say the pacing covers the scenario check's fetch run, and that this script's own requests would be unpaced.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** scripts/channel_scale_lib.R:18-19 (F5) — "Only scripts that source this lib honour it: `wet_pcic_fetch()`'s gridded reads (/data/) do not take it." Since #241 the scenario fetch's gridded reads do take it: `gridded_fetch()` and `paced_http_disk()` both call `pcic_lock_hold()`. The research copy says "do not take it by themselves", which is right. Someone deciding whether another reader may run beside a scenario fetch would read here that the gridded half holds no lock. Fix: add "by themselves; `scripts/scenario_basis.R`'s fetch run takes it for them". This is a comment, so no report goes stale.
  - **Rule:** code-check.md "Documentation Staleness"

None of the five touches a computed value, a verdict or a tracked report. None is inside a fix from an earlier round.
