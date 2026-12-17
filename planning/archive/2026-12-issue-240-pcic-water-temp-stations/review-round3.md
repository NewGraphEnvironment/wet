# Code-check round 3 for #240 (branch diff against origin/main, at 2f4ad1bf)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading (1 read in full): "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; the rest not read past the index line (rounds 1 and 2 read the others this diff touches).
- code-check-shell.md: no heading read past the index line (the diff has no shell).
- code-check-spatial.md: no heading read past the index line (no spatial code changed since round 1).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped); "Documentation Staleness" in full; the other stand-alone rules from the index only.

No code was run in the checkout and no request was made. Probes were read-only: the scores rds, the frame rds, the cached listings and NetCDFs, and the two fetch logs under the data root; `sort()` of the report's breakdown labels under `en_US.UTF-8` and `C`.

## The mechanism behind rounds 1 and 2

Each earlier defect identified a fact by something that agrees with its key only in the run that produced it:
- the gsdd version by the package's name;
- the fwapg build by one table's fingerprint;
- a cached file by its directory rather than its log row;
- a statistic by its label;
- a row order by append order;
- a run by a path's spelling.

The shared assumption is that the environment that made a value (the install, the database, the cache, the session's order, the path's spelling) is the one every later run and reader shares. So two lists agree by accident, and a rerun or a reader in another environment gets another answer. The fix each time was to construct the key or the canonical form explicitly.

The same mechanism reaches prose. A sentence names a cause, a value or a population by the instance its author had in view, not by tabulating over the key: the cause of the pilot's 422s, one pool's RMSE stated for both, a definition with a condition dropped, "every script" where one script differs.

## (a) Every token, count and md5 the report prints: canonical order and representation

| Line | Computed from | Canonical on a rerun from the cache? |
|---|---|---|
| `rule:` sha, time | git commit and `%ct` | yes |
| `first fetch:` | min of the log's `utc` | yes (a cache-only run adds no row) |
| `code commit:` | `git log -1 -- R scripts data-raw inst/vignette-data DESCRIPTION` | yes (excludes `data/checks`, so committing the report does not move it; HEAD's is d43e4039 = the report's) |
| `baseline:` frame, code, candidate | frame rds key, `tb_code_load()`, `sc$verdict$baseline` | yes |
| `inputs`, `gsdd` lines | copied from the tracked baseline report after equality checks | yes |
| `routed:`, `table:` | `routed_report_line()`, `routed_fingerprint()` | yes |
| crosswalk md5 | `write.csv(xw)`, `ORDER BY subid`, unique asserted | yes |
| weights md5 | `write.csv(w[...])`, ordered by `linear_feature_id` | yes |
| FWA areas md5 | `area` sorted by subid before hashing (r2's fix) | yes |
| listings md5 of md5s | `sort()` of hex md5s | yes: `[0-9a-f]` sorts the same under `C` and `en_US` |
| bulk files count, md5 of md5s | `sort(read)`, then sorted hex md5s | yes |
| time-noted count | `table(paste(model, domain))` | yes today (one name); a second name would be ordered by `LC_COLLATE` |
| listings ending after 2100 | count | yes |
| `requests logged:` | the log: `table(code)` names are digits; sums of `bytes` and `secs` | yes. "17.3 minutes" is the time spent in requests (sum of `secs`), not the 62 minutes of wall clock (13:29:34 to 14:31:59); no prose compares it with the pilot's wall-clock 79 minutes |
| `outlets by PCIC's served domain:` | `table(dom_of(outlets))` | yes for these six names under both locales (first letters B, C, F, K, O, P) |
| stations without an outlet | frame order (`fr$stations`, part of the frame key) | yes |
| `n_list`, models | `c("PNWNAmet", sort(gcms))` | yes: the nine GCM names sort identically under `C` and `en_US` (checked) |
| pool 1 table | `truth` ordered by station number and year (upper case and digits only) | yes |
| pool 2 per-station table, sub-drainage breakdown | `split()` by station number (upper case and digits only) | yes |
| class, lake outlet, cover, glacier, domain breakdowns | `sort(unique(cls))` | yes under both locales for these labels |
| **PCIC lake outlet breakdown** | `sort(unique(c("PCIC lake outlet", "not a PCIC lake outlet")))` | **no**: `en_US` puts "not a PCIC…" first (as committed), `C` puts "PCIC…" first (finding 1) |

## (b) Values identified by a derived string or a position rather than their key

| Where | Identified by | Verdict |
|---|---|---|
| `bulk_what` beside `b$files` | position within one `bulk()` call, which reads one run's directory only | holds |
| `bulk_unlogged()` | run string plus file basename, both as the log writes them | holds (r2) |
| `run_gsdd(paste(pool, baseline))`, `ctx_runs` | run names built by `paste` | hold today. A name absent from `sc$scores$run` would give all-NA columns, which the report shows as `left out … : N` and the per-row `-`, not an error. Visible, so not a finding |
| `daily$n_baseline` | the **benchmark** run's `n`, printed as the leak-free regression's days, with `rmse_baseline` from the leak-free run | holds: `n` is equal across all 7 runs at all 889 station-years (checked), and the scores file is held to the baseline's code md5. Not a finding |
| `tr$gsdd_obs` | the benchmark run's `gsdd_obs` | holds: equal across all 7 runs (checked) |
| daily table rows | position, `daily` built row by row over `p1` | holds. A duplicate or missing score row would stop the script in `data.frame()` |
| `gcm_bias`'s `kept` years | re-derived outside `ct_unpaired()` | holds: under `p2`'s construction every station has all its GCMs in every year, so the two predicates agree |
| `served` (batch keys, so batch names) | the pilot's cache under `raw/services` | holds while that cache is unchanged. If it changes, batch names change and the cached files are missed: the run stops with fetching off, and re-requests them with fetching on |
| `p1[[pool]] <- …[tr$year <= ct_end]` | position, the same logical index `p1` was cut with | holds |
| breakdown row order | the session's `LC_COLLATE` | finding 1 |

## (c) Every number and quantified claim in the changed prose

| Claim (file) | Checked against | Verdict |
|---|---|---|
| 168 of 209 stations, one outlet each (pcic_channel_scale.md, CLAUDE.md, rule) | report Counts | ✓ |
| 41 without: 39 on another segment, 2 Liard (pcic_channel_scale.md) | report list (10AC005, 10CD004 "no routed weights") | ✓ |
| ratio 0.99 to 1.98 at 38, 870 at 08DB013 | report list | ✓ |
| Pool 1: 18 station-years at 15 stations, 7 natural; 567.7, 248.3, 260.7 | report | ✓ |
| Pool 2: 66 natural, 0.091 inside, +147.7 | report | ✓ |
| Daily 3.46 °C, bias 0.03, leak-free 1.83 °C over the same 1,917 days, both pooled | report; `n` equal per row and across runs | ✓ |
| 2.82 °C (17 stations, 9,286 days) | report context line, natural | ✓ |
| By GCM: +21.7 (NorESM2-LM) to +459.5 (TaiESM1); every GCM warm | report | ✓ |
| By domain: −435.6 (35), +446.3 (19), −17.3 (6), −73.9 (5), +441.4 (1); every domain under 0.7, at most 0.400 Columbia | report | ✓ (35 + 19 + 6 + 5 + 1 = 66) |
| Regulated: 29, 0.207, −87.9 | report | ✓ |
| Time axes: hours in Peace, Columbia, Kettle, Okanagan; days in the Fraser; coast labelled days, stepping 24 | `ncatt_get` on the 11 cached PNWNAmet files | ✓ |
| Coast listings end 3461-12-25; 1 file, 61 listings | cached listings: 61 end 3461-12-25, 107 end 2012-12-31; 1950-01-01 + 24 × 23,010 days = 3461-12-25 | ✓ |
| 225 requests (185 × 200, 40 × 422), 516.9 MiB | 240 fetch log | ✓ |
| at least 10 s apart | log stamps: min 10.0 s stamp to stamp; end to start ≥ 9.19 s on whole-second stamps | ✓ |
| 3 of the 200s one Columbia batch's, discarded | log: 14 PNWNAmet bulk 200s against 11 files | ✓ |
| "asked again by a retry loop the reader no longer has" | `bulk()` still has a 3-try loop for non-200/422 answers; what is gone is retrying a 200 that does not read | loose, not wrong in effect |
| rule registered 07:20 UTC, first request 13:29 UTC | git, log | ✓ |
| README row: too few to tell (7 natural), worse than the baseline there; 0.091, +147.7 | report | ✓ |
| pilot: 2,349 requests, 79 minutes, 843 MiB, no 429/503 (pcic_hydrology.md) | pilot log: 2,349; 01:47:59 to 03:06:34 = 78.6 min wall clock; 842.6 MiB; codes 200 and 422 only | ✓ |
| **pilot: "1,754 of them were 422s from batches that mixed PCIC's served domains"** | pilot log, 422s by batch prefix and run | **✗ (finding 2)** |
| **"`/hydromosaic` is read politely through the lib, the one reader every script that reads it sources"** (pcic_hydrology.md); "only under a script's fetch switch" (CLAUDE.md Data Sources); "read politely through one shared reader, paced and locked" (README row) | `scripts/channel_scale_pilot.R` | **✗ (finding 3)** |
| the lock: directory, pid, host and start; stale removed; live or other host refuses; `/data/` reads do not take it | `pcic_lock_hold()` | ✓ |
| five 429/503 in a row stop; Retry-After honoured | `polite_request()` | ✓ |
| **"A dry run counts the requests a fetching run would make"** (pcic_hydrology.md, CLAUDE.md) | dry-run code prints "at least"; the dry run said 143, the fetch made 225 | **✗ (finding 5)** |
| **rule's known-before list: "daily RMSE 1.94 degC for regression in both pools"** | temp_baseline.txt at 80e61738 and at HEAD: blocked regression 1.94, leak-free regression **1.96** | **✗ (finding 4)** |
| rule's known-before list: 293.9 / 298.0, 412.8 / 414.1, 308.2 / 319.7, 97.5 | temp_baseline.txt | ✓ |
| rule: Hope 08MF005 in the frame, truth years 2015–2025, 0.50 warm, RMSE 3.06 over 409 days | frame (7 truth years, 2015 to 2025); pilot report line 312 | ✓ |
| rule: 731; 18 at 15 (7 natural, 8 regulated); 111 natural with an outlet, 66 with ≥ 3 truth years | report | ✓ |
| rule: 9 GCMs, 8 on the coast | report: TaiESM1 at 107 = 168 − 61 | ✓ |
| rule: interannual SD about 152 | the plan review's measure | not re-derived |
| **report: "lake outlet (the baseline's: a lake of 100 ha or more within 3 km upstream)"** | `scripts/temp_baseline.R:204` adds "draining most of the basin" | **✗ (finding 6)** |
| **compare script header: "user agent `wet`"** | `pcic_user_agent` is `wet (+https://github.com/NewGraphEnvironment/wet)` | **✗ (finding 7)** |
| CLAUDE.md compare bullet: pools, guards (code md5, frame, gsdd_mae rows, inputs line), listings seeded, batches by served domain, dry run makes no request | code | ✓, but for the dry-run wording (finding 5) |
| **"byte-identical on a rerun from the cache"** (CLAUDE.md, compare script header) | holds only under the session's collation | **✗ under `LC_COLLATE=C` (finding 1)** |

## Findings

- **[severity: fragile]** scripts/channel_temp_compare.R:343 (`breakdown()`: `sort(unique(cls))`), which prints the "PCIC lake outlet" breakdown. The row order follows the session's `LC_COLLATE`.
  - Under `en_US.UTF-8`, as committed, "not a PCIC lake outlet" comes first. Under `C` (`LC_ALL=C Rscript …`, a launchd or cron environment, a CI runner), "PCIC lake outlet" comes first. Checked with `sort()` in both locales.
  - So a rerun from the cache under another collation writes a different report, against the "byte-identical on a rerun from the cache" claim in CLAUDE.md and in the script's header.
  - It is the same mechanism as round 2's append-order md5: the order is whatever the producing environment gave, not a constructed canonical one. The other `table()` and `sort()` calls (domains, time notes) order by locale too, and agree today only because their labels happen to sort alike in both.
  - Fix: `sort(unique(cls), method = "radix")` in `breakdown()`, and radix-sorted levels wherever `table()` names reach the report.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"

- **[severity: bug]** research/pcic_hydrology.md:65 ("What PCIC's answers looked like"). It says that 1,754 of the pilot's 2,349 requests "were 422s from batches that mixed PCIC's served domains", which the shared reader avoids by batching on the served domain. The pilot's own log, tabulated by batch prefix and run, does not support that.
  - 1,260 of the 422s are prefix-5 batches (126 in each of 10 runs), where Columbia and Kettle mix.
  - 494 are TaiESM1 requests at coast outlets: prefixes 9 (253), 8 (134), 12 (99) and 7 (8). Each of those prefixes is one served domain (BCCOAST), and hydromosaic has no TaiESM1 series there.
  - So 28 % of the 422s came from asking for a run the outlet does not list. The new reader avoids that by requesting a run only where the outlet's listing names it, not by domain batching.
  - The sentence attributes the whole count to one cause. `review-plan.md` B3 carries the same attribution, but it is a planning record.
  - Fix: give both causes with their counts.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression: "an attribution widened to a second instance")

- **[severity: bug]** research/pcic_hydrology.md:64, CLAUDE.md "Data Sources" (the PCIC bullet), research/README.md (the pcic_hydrology row). These say that since #240 `/hydromosaic` is read politely, only under a script's fetch switch, paced and locked, through "the one reader every script that reads it sources".
  - `scripts/channel_scale_pilot.R` still reads `/hydromosaic` through its own `h_curl()` (lines 295, 318, 388): user agent `wet-channel-scale-pilot`, no fetch switch, no pacing, no lock. Round 1's plan review (B2) records that a cache miss there sends a request.
  - The lib's own header states the exception correctly ("The channel-scale pilot … keeps its own copies"). The research sentence and CLAUDE.md state the universal.
  - Keeping the pilot's copies is accepted. The claim about it is not supported. A reader of CLAUDE.md would conclude that a pilot rerun is switched and paced.
  - Fix: name the exception where the rule is stated, e.g. "every script but the pilot, which reads its complete cache from #168 and has no fetch switch".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a universal quantifier as a restatement of a population)

- **[severity: bug]** scripts/channel_temp_rule.R, "known before registration", second bullet: "daily RMSE 1.94 degC for regression in both pools".
  - `data/checks/temp_baseline.txt`, both at the registering commit 80e61738 and at HEAD, prints 1.94 for blocked regression and 1.96 for leak-free regression.
  - The list records what was seen before registration, so it should be exact. It decides nothing.
  - The file is held to its registering commit, so the correction is a dated amendment in the rule file and a new registering commit (as the script's own refusal message says), or a note beside the rule in the research file.
  - **Rule:** none

- **[severity: fragile]** research/pcic_hydrology.md:64 and CLAUDE.md (the `channel_temp_compare.R` bullet) say `WET_CHANNEL_DRY=1` "counts the requests a fetching run would make". The dry run does not count them; it gives a lower bound.
  - The dry run prints a floor. Its own output says "at least". It counts outlets not yet listed as listing every run, and it cannot count 422 halving or transfer retries.
  - The dry run counted 143. The fetch made 225, above the "~220 at most" the owner was given.
  - Fix: "counts at least the requests …".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a compression that dropped its condition)

- **[severity: fragile]** scripts/channel_temp_compare.R:462 (report label "lake outlet (the baseline's: a lake of 100 ha or more within 3 km upstream)"). The label calls this "the baseline's" definition, but the baseline's (`scripts/temp_baseline.R:204`, and its report) is "a lake of 100 ha or more within 3 km upstream, draining most of the basin". The report's restatement drops the condition that makes most stations with a nearby lake not lake outlets.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression drops the condition)

- **[severity: fragile]** scripts/channel_temp_compare.R:11 (header): "user agent `wet`". The lib sends `wet (+https://github.com/NewGraphEnvironment/wet)` (`pcic_user_agent`), which is the owner's choice after the dry run.
  - This exact point was the owner's question at the gate ("What do you mean they send the user agent 'wet'").
  - Also in that header and in `bulk()`'s comment (scripts/channel_scale_lib.R:337): "retried three times, 30 s apart and longer". The loop makes three tries, so two retries, 30 s and then 60 s apart.
  - **Rule:** code-check.md "Documentation Staleness"

No security issue found. The request path's guards (fetch switch, `.bad` before any request, lock, pacing, 429/503 waits, `bulk_unlogged()`) hold as round 2 left them.

index, diff and changed files read from file
