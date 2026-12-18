# Code-check round 4 for #240 (branch diff against origin/main, at d8f2ad7b)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading (1 read in full): "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; the rest not read past the index line (rounds 1 to 3 read the others this diff touches, and round 3's fixes touch only ordering and prose).
- code-check-shell.md: no heading read past the index line (the diff has no shell).
- code-check-spatial.md: no heading read past the index line (no spatial code changed since round 1).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped); "A preview flag is only safe if it previews" and "Documentation Staleness" in full; the other stand-alone rules from the index only.

No file in the checkout or under the data root was edited and no request was made to PCIC. Probes were read-only: `ncdump -h` of the cached NetCDFs, md5s of the cached listings and NetCDFs, the outlet-area rds, the two fetch logs, the dry-run and rerun logs, and two read-only queries to the local fwapg (crosswalk and segment weights). The two new test files were run in a detached worktree of d8f2ad7b (`test-channel_scale_lib.R` 68 passed, `test-channel_temp_rule.R` 46 passed, 0 failed, 0 errors), and the worktree was removed.

## Round 3's fixes

| Fix | Verdict |
|---|---|
| `breakdown()` sorts by radix | holds: the PCIC lake-outlet rows moved to radix order in d8f2ad7b; every other breakdown's rows are unchanged, since their labels sort alike under `C` and `en_US` |
| the domain-count line by radix, `sum(d == k)` per label | holds: same six labels and counts as before (61 + 20 + 56 + 4 + 14 + 13 = 168). An NA domain would print `NA`, as `table()` would have dropped it; none today |
| the pilot's 422s split 1,260 + 494 | holds (pilot log: 1,134 + 126 at prefix 5 = 1,260, 126 per run; TaiESM1 at prefixes 9, 8, 12, 7: 253 + 134 + 99 + 8 = 494) |
| the pilot named as the reader outside the lib (CLAUDE.md, pcic_hydrology.md, README row, lib header) | holds: `grep -l hydromosaic` over `R/ scripts/ data-raw/ inst/` finds the pilot, the lib and its two callers only (plus prose in `R/wet_segment_monthly.R`, `scripts/discharge_publish.R`, the rule) |
| the dry run called a lower bound | **does not hold** (finding 1) |
| lake-outlet definition in full | holds (`scripts/temp_baseline.R`'s wording) |
| the rule's 1.94 misquote recorded in the compare header and research | holds: `temp_baseline.txt` at 80e61738 and at HEAD prints 1.94 blocked, 1.96 leak-free regression; the header's reason (an amendment would move the registration after the first request, which `fetch_guard()` refuses) is what the code does |
| two stale comments (user agent; "tried three times in all, 30 s then 60 s apart") | hold: `pcic_user_agent`; the loop waits `try * 30` after tries 1 and 2 only |

## (a) Every token, count and md5 the report prints

| Line | Computed from | Reproduced now? |
|---|---|---|
| `rule:` 80e61738, 07:20:01 UTC | git `%ct` | ✓ (`git show -s`) |
| `first fetch:` 13:29:34 UTC | min of the log's `utc` | ✓ (first log row) |
| `code commit:` da471578 | `git log -1 -- R scripts data-raw inst/vignette-data DESCRIPTION` | ✓ |
| `baseline:`, `inputs`, `gsdd` | the tracked baseline report, after equality checks | ✓ (lines 2–5 of `temp_baseline.txt`) |
| crosswalk md5 34ba430d…, 48,716 outlets | `write.csv(xw)`, `ORDER BY subid` | ✓ recomputed from local fwapg |
| weights md5 af0b8686…, 207 segments | `routed_weights()` on the frame's segments | ✓ recomputed |
| FWA areas md5 ed8f306b… | `write.csv` of the sorted rds rows for the 39 downstream outlets | ✓ recomputed (all 39 rows; the CSV's number format follows `options(scipen)`, which nothing sets, so a default session reproduces it) |
| listings: 168, md5 of md5s 842d9b9a… | sorted hex md5s | ✓ recomputed; 168 files in the cache |
| bulk files: 109, md5 of md5s 5fed7531… | sorted hex md5s | ✓ recomputed; 109 `.nc` in the cache, no `.nc.bad` |
| time-noted: 1 (PNWNAmet BCCOAST x 1) | `table(time_noted)` | ✓ (`ncdump`: only `b7_0fd7bc955369.nc` under PNWNAmet is days-labelled outside the Fraser); one label, so locale-free today; a second label would be ordered by `LC_COLLATE` (a `table()` path, not radix) |
| listings ending after 2100: 61 | count | ✓ (report; round 3 counted 61 end 3461-12-25) |
| `requests logged: 225 (200 x 185, 422 x 40), 516.9 MiB, 17.3 minutes` | log | ✓ recomputed; log md5 equals `.fetch_log_md5_before_rerun5`, so the C-locale rerun added no row |
| `PCIC access:` | a literal string | not derived from `pcic_pause`; true today |
| counts, without-one list, `n_list`, pool tables, pool 2 per station | frame order, station numbers, `sort(gcms)` | locale-free for these values (station numbers upper case and digits; the nine GCM names sort alike under `C` and `en_US`) |
| breakdowns, domain counts | radix | ✓ |

## (b) Values identified by a derived string or position

| Where | Identified by | Verdict |
|---|---|---|
| round 3's table (`bulk_what`, `bulk_unlogged()`, `run_gsdd()`, `n_baseline`, `gsdd_obs`, `daily` rows, `kept`, `served`, `p1` index) | as round 3 | unchanged since round 3; hold |
| the dry run's per-run outlet set | an outlet not yet listed is assumed to list every run any listed outlet names | **finding 1**: that assumption counts batches no run asks for, while halving adds requests the count leaves out, so the printed number is neither bound |
| the domain-count labels | `outlet_domain` from the files read | holds |

## (c) Every sentence the diff wrote or changed

| Claim (file) | Checked against | Verdict |
|---|---|---|
| CLAUDE.md scenario-basis bullet: the lib sources the shared reader | `scripts/scenario_basis_lib.R` line 6 | ✓ |
| CLAUDE.md compare bullet: population, pools, natural verdicts, guards, `gsdd_year()`, caches, seeding, domain batching | code | ✓ |
| CLAUDE.md compare bullet: "`WET_CHANNEL_DRY=1` prints a lower bound on the requests" | dry-run code and log | **✗ finding 1** |
| CLAUDE.md compare bullet: byte-identical on a rerun from the cache | reruns 1–5 under `data/logs/240/`, clean tree after rerun 5 | ✓ |
| CLAUDE.md Data Sources: polite reading, 10 s, 429/503, user agent, log, lock; pilot alone keeps its own reader | `polite_request()`, `pcic_lock_hold()`, grep | ✓ |
| compare header: registered before this script existed | first commits: rule 07:20:01, lib 07:22:23, compare 07:35:41 UTC | ✓ |
| compare header: "prints a lower bound … (a batch halved on a 422 asks again)" | dry-run code | **✗ finding 1**; the dry-run block's own comment calls its assumption "an upper bound" |
| compare header: misquote note | `temp_baseline.txt`, `fetch_guard()` | ✓ |
| lib header and `bulk()` comment | code | ✓ |
| pcic_channel_scale.md section: 168 of 209; 39 + 2 Liard; ratios 0.99–1.98 at 38, 870 at 08DB013 | report | ✓ |
| pool 1 row: 18 at 15, 7 natural; 567.7 / 248.3 / 260.7; too few to tell | report | ✓ (the row's "2002–2012" is the window; its station-years fall in 2005–2012) |
| pool 2 row: 66, 0.091, +147.7 | report | ✓ |
| daily: 3.46 (bias 0.03) against 1.83 over the same 1,917 days, both pooled; 2.82 over 17 stations, 9,286 days | report | ✓ |
| by GCM +21.7 to +459.5, all warm; by domain; regulated 29, 0.207, −87.9 | report | ✓ |
| time axes: hours in Peace, Columbia, Kettle, Okanagan; days in Fraser; coast labelled days, step 24; one file, 61 listings | `ncdump -h` of the 11 PNWNAmet files; report | ✓ |
| the rule's record: 1.94 both, report 1.94 / 1.96 | `temp_baseline.txt` | ✓ |
| cost: 225 (185 / 40), 516.9 MiB, at least 10 s; 3 discarded Columbia answers | log (PNWNAmet 14 bulk 200s against 11 files); `b5_3946c2e4ab3f.nc` is `domain = "Columbia"` | ✓ ("a retry loop the reader no longer has" stays loose, as round 3 said) |
| research header and section header: rule 07:20, first request 13:29 | git, log | ✓ |
| README rows | report | ✓ |
| pcic_hydrology.md header and Access line: services' robots.txt "re-read 2026-12-17 (#240), its rules and comments as below" | no command, log or file under `data/logs/240/` or `planning/active/` records the re-read; the table row below it is unchanged and still names only the pilot and fwapg's crosswalk job as `/hydromosaic` readers | **✗ finding 3** |
| pcic_hydrology.md decisions bullet: rules, lock, five refusals, `Retry-After`, `/data/` not locked | code | ✓ |
| pcic_hydrology.md decisions bullet: "A dry run … prints a lower bound … #240's said at least 143" | dry-run log against fetch log | **✗ finding 1** |
| pcic_hydrology.md answers bullet: "The channel-scale pilot's 2,349 requests to `/hydromosaic`" | pilot log: 2,347 rows are listings and series; 2 are `portal` requests to `/chyp/` and its JS bundle (pilot lines 473, 481) | **✗ finding 2** |
| pcic_hydrology.md answers bullet: 79 minutes, 843 MiB, no 429/503; 1,754 422s split 1,260 + 494 | pilot log: 01:47:59 to 03:06:34, 842.6 MiB, codes 200 and 422 only | ✓ |

## Findings

- **[severity: fragile]** scripts/channel_temp_compare.R:206-229 (the dry run), with its descriptions at scripts/channel_temp_compare.R:14-16, CLAUDE.md (the `channel_temp_compare.R` bullet) and research/pcic_hydrology.md:64 ("A dry run … prints a lower bound on the requests a fetching run would make … #240's said at least 143"). Round 3's fix called the dry-run count a lower bound, but the code does not compute one.
  - Its bulk count assumes that an outlet not yet listed lists every run any listed outlet names. The code's own comment there calls this "an upper bound". That assumption adds batches no run asks for, while 422 halving adds requests the count leaves out. So the printed number errs in both directions and is neither bound.
  - It happened in the run the research cites. `data/logs/240/channel_temp_dry.log` plans TaiESM1 at 132 outlets in 7 batches: the 107 that list it plus 25 coast outlets not yet listed, so it counts a coast batch. The fetch log has no TaiESM1 request with a `b7`/`b8`/`b9`/`b12` batch, because the fetch asked for TaiESM1 at 107 outlets in 6 domain batches.
  - So the unhalved floor that day was 73 + 69 = 142, not 143. "At least 143" held against the 225 made only because halving added 80 requests.
  - The owner was asked to approve the fetch on this number ("at least 143 … up to about 220"), and the fetch made 225.
  - Fix: describe it as an estimate in the three places and say which way each part errs (an unlisted outlet counted as listing every run; no halving). Or make it a real floor by counting an unlisted outlet in a run only where every listed outlet of its served domain names that run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a compression that gained a quantifier; "execute it over the population it quantifies over")

- **[severity: fragile]** research/pcic_hydrology.md:65 says "The channel-scale pilot's 2,349 requests to `/hydromosaic` on 2026-11-23 (79 minutes, back to back, 843 MiB) met no 429, 503 or block". The pilot's log does not support "to `/hydromosaic`" for all of them.
  - 2,347 rows are hydromosaic listings and series. 2 are `portal` rows: `/chyp/` and its JS bundle (`scripts/channel_scale_pilot.R` lines 473 and 481).
  - The 79 minutes and the byte total include them. The "1,754 of them" that follows is correct, since all 422s are hydromosaic rows.
  - This is round 3's mechanism (an attribution widened past the population it was counted on), in the sentence round 3 rewrote.
  - Fix: "2,349 requests (2,347 to `/hydromosaic`, 2 to the `/chyp` portal)", or count 2,347.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression: "an attribution widened to a second instance")

- **[severity: fragile]** research/pcic_hydrology.md:3 (the Verified line) and :54 ("services.pacificclimate.org's robots.txt re-read 2026-12-17 (#240), its rules and comments as below"). The diff re-dates the services row of the robots table to 2026-12-17, but two things do not support the date.
  - No producer is recorded for the re-read: no command in the header's "Produced by", and nothing under `data/logs/240/` or `planning/active/`. So the date is a claim nothing can re-derive.
  - The row it re-dates is stale on its third column. "What wet and fwapg read there" still gives `/hydromosaic` as "the channel-scale pilot (#168) and fwapg's crosswalk job". Since this branch, wet reads it through `scripts/channel_scale_lib.R` too: `scripts/channel_temp_compare.R` made 225 requests there, and `scripts/scenario_basis.R` will under `WET_SCENARIO_FETCH=1`.
  - A reader of the table, the place the file's access section starts, would not learn that wet now reads the disallowed path itself.
  - Fix: name the re-read's command (as the 2026-11-25 reads are named) or drop the new date, and add the shared reader's callers to the row.
  - **Rule:** code-check.md "Documentation Staleness"

No security issue found. The request path's guards (fetch switch, `.bad` before any request, lock, pacing, 429/503 waits, `bulk_unlogged()`) hold as round 2 left them. Round 3's ordering fixes hold, and every md5 and count the report prints was reproduced from the caches, the logs and the local database.

index, diff and changed files read from file
