# Code-check round 6 for #240 (branch diff against origin/main, at 9466537e)

## Checklist read

- code-check-python.md: the index entries, and the full text of its last four sections (the f-string, LibreOffice, `re.match` and `urllib.parse` rules). The diff has no Python, so I did not read the first five sections' text.
- code-check.md: the opening prose of all 14 H3s under `## Mechanisms`, with table rows and evidence skipped. The stand-alone rules I read from the index only.
- code-check-r.md: I read three sections in full: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" (the report's rerun 6 ran while edf94fa2 was committed), "`read.delim()` quotes by default, so a `"` in a field silently swallows rows" (`read_fetch_log()`) and "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent" (`md5_of()`). The other headings I read from the index only.
- code-check-shell.md: index only. The diff has no shell.
- code-check-spatial.md: index only. No spatial code changed since round 1.

No file in the checkout or under the data root was edited, and no request was made. My probes:

- read-only R scripts in the scratchpad, over the caches and logs under `/Users/airvine/Projects/repo/wet/data`;
- `ncdump -h` and `ncdump -v time` of the cached PNWNAmet bulk files;
- `git log` and `git show`.

`scripts/channel_temp_compare.R` was not run. Its crosswalk and weights md5s need fwapg, so I took them from round 4's recomputation (no input has changed since).

## (1) edf94fa2 and the report commit 9466537e

| Item | Checked against | Verdict |
|---|---|---|
| edf94fa2 touches only `research/pcic_hydrology.md` and `planning/` | `git show --stat` | ✓. Neither path is in the script's `code_paths` or `data/checks`, so the report's `code commit:` is unaffected. |
| edf94fa2 landed at 10:25 while rerun 6 (10:21–11:23 local) was running | rerun 6 log; commit times | ✓ no hazard. The commit touched no file the run reads (scripts/, R/, data/checks). The run started after c9717629 (10:20:39), because it records c9717629. |
| 9466537e: only the `code commit:` line moved, da471578 → c9717629 | `git show`; `git log -1 -- R scripts data-raw inst/vignette-data DESCRIPTION` = c9717629 | ✓ |
| The fetch log was unchanged by every rerun | `.fetch_log_md5_before_rerun*` (all `0207db21…`) and today's md5 of the log | ✓ |
| The report is byte-identical on a rerun | rerun5_C (LC_COLLATE=C, 10:11) and rerun 6, both after d8f2ad7b | ✓. The only change to the report since d8f2ad7b is the commit line. |
| Cut sentence: "#240's said 143; the fetch made 225 (`data/checks/channel_temp_compare.txt`)" | the dry log's last line, "73 listings + 70 bulk = 143 at least"; the report's "requests logged: 225" | ✓. Both numbers are as printed. The sentence claims no reconciliation. |
| Cut sentence: "2,347 requests to `/hydromosaic` on 2026-11-23 (842 MiB; its log holds two more, to the portal's `/chyp` page) met no 429, 503 or block" | `logs/168/channel_scale_fetch.tsv` | ✓ 2,349 rows: 2 `portal` rows, and 2,347 others totalling 841.9985 MiB. Codes are 200 × 595 and 422 × 1,754 only. |

## (2) Enumeration by construction over the current diff: 52 rows

### (a) Every md5, count and token the report prints (18 rows)

| # | Report line | Recomputed from | Verdict |
|---|---|---|---|
| 1 | rule 80e61738, 07:20:01 UTC | git `%ct` (round 5); the script refuses a rule file that differs | ✓ |
| 2 | first fetch 13:29:34 UTC | min of the 240 log's `utc` | ✓ |
| 3 | code commit c9717629 | `git log -1` over `code_paths` at HEAD | ✓ |
| 4 | baseline frame df0de9be8a, code a67cac25…, candidate regression | `data/checks/temp_baseline.txt` lines 2 and 3, and "Baseline: regression" | ✓ |
| 5 | inputs md5 d759be61…, b2456462… | `md5 -q` of both rds files | ✓ |
| 6 | gsdd 0.3.0.9007 | `packageVersion("gsdd")`; baseline report line 4 | ✓ |
| 7 | routed and table lines | round 4 (fwapg) | not recomputed. No input changed. |
| 8 | crosswalk 48716 / 34ba430d…, weights 207 / af0b8686… | round 4 (fwapg) | not recomputed. No input changed. |
| 9 | areas md5 ed8f306b… | `outlet_area.rds`, ordered by subid, filtered to the 39 downstream outlets the report lists, `write.csv` → md5 | ✓ |
| 10 | listings 168, md5 of md5s 842d9b9a… | 168 `.json.gz` files, with the hex md5s sorted | ✓ |
| 11 | bulk 109, md5 of md5s 5fed7531… | 109 `.nc` under `bulk/`, 0 `.nc.bad` | ✓ |
| 12 | time-noted files: 1 (PNWNAmet BCCOAST) | ncdump. Only `b7_0fd7bc955369.nc` (BCCOAST) is labelled days while stepping by 24. | ✓ |
| 13 | listings after 2100: 61 | equals the 61 BCCOAST outlets; 1950-01-01 + 24 × (n − 1) days reaches the 3460s | ✓ (consistent) |
| 14 | 225 requests (200 × 185, 422 × 40), 516.9 MiB, 17.3 minutes | the 240 log: 225 rows, 516.909 MiB, `sum(secs)` / 60 = 17.31 | ✓ |
| 15 | 209 stations, 168 with an outlet, 41 without (39 another segment, 2 no weights) | report body | ✓ internally |
| 16 | domains BCCOAST 61, Columbia 20, Fraser 56, Kettle 4, Okanagan 14, Peace 13 | sum 168 | ✓ |
| 17 | pooled daily RMSE, natural: 3.46 over 1,917 days, baseline 1.83 | recomputed by hand from the 7 natural station-year rows (sum(rmse² · n) / sum(n)) | ✓ 3.46 and 1.83 |
| 18 | `PCIC access:` line | the lib's constants (`pcic_pause` 10, `pcic_user_agent`, `polite_request()`) | ✓ |

### (b) Values identified by a derived string or position (8 rows)

| # | Where | Identified by | Verdict |
|---|---|---|---|
| 19 | `md5_of()` | `sort()` of fixed-length lowercase hex strings | ✓ the same order in any locale; rerun5_C (C locale) matched |
| 20 | area md5 | rows ordered by integer subid, `rownames<- NULL` | ✓ |
| 21 | `batch_name()` | numeric `sort(ids)` | ✓ |
| 22 | baseline `gsdd_mae` rows | position after the `run gsdd_mae` header, and a regex split | ✓. A mismatch stops the run, so it cannot pass a wrong value silently. |
| 23 | `bulk_unlogged()` | run label and file name in the log (a batch name repeats across runs, so it matches both) | ✓ |
| 24 | "Columbia" for the batch asked again (`b5_3946c2e4ab3f`) | the file's `:domain` attribute | ✓ "Columbia" |
| 25 | the pilot's 1,260 prefix-5 422s | the `b5_` prefix of `file` | ✓ 126 in each of 10 runs |
| 26 | the pilot's 494 TaiESM1 coast 422s | 620 TaiESM1 422s minus the 126 at `b5_`. The rest are prefixes 7, 8, 9 and 12, which this branch's report puts at coast outlets (08E, 08G, 08H, 08DB). | ✓ |

### (c) Every sentence the diff wrote or changed (26 rows)

| # | Claim (file) | Checked against | Verdict |
|---|---|---|---|
| 27 | CLAUDE.md scenario_basis bullet: `scenario_basis_lib.R` sources the shared reader | `scripts/scenario_basis_lib.R:6` | ✓ |
| 28 | CLAUDE.md compare bullet: the frame's stations whose segment holds a placed outlet; the rule at 80e61738, tested; another version refused | script lines 33–48; `tests/testthat/test-channel_temp_rule.R` | ✓ |
| 29 | CLAUDE.md compare bullet: baseline inputs read only as its report names them (code md5, frame, `gsdd_mae` rows, inputs line) | script lines 85–118 | ✓ |
| 30 | CLAUDE.md compare bullet: listings seeded from the pilot's; batches by served domain; the dry run's two error directions; the fetch switch; the log path | script lines 199–224; the lib | ✓ |
| 31 | CLAUDE.md compare bullet: byte-identical on a rerun | rows in part (1) | ✓ |
| 32 | CLAUDE.md Data Sources (PCIC): the reader's rules, the pilot's own reader with no switch, pacing or lock | the lib; `channel_scale_pilot.R` (no `WET_*` fetch switch, no lock, sleeps only between retries) | ✓ |
| 33 | CLAUDE.md channel-scale bullet: move 25 reads through the shared reader | a plan statement | n/a |
| 34 | research/README.md, pcic_hydrology row | pcic_hydrology.md as changed | ✓ |
| 35 | research/README.md, pcic_channel_scale row: 168 stations, 7 natural, worse than the baseline, 0.091, +147.7 | the report | ✓ |
| 36 | pcic_channel_scale.md header: Verified, Issues, Produced by | report provenance | ✓ |
| 37 | pcic_channel_scale.md section header: 80e61738 07:20 UTC, first request 13:29 UTC, series downloaded 2026-12-17 | report; all 109 bulk files are 200s in the 2026-12-17 log (112 bulk 200s, less 3 asked again) | ✓ |
| 38 | 168 of 209, one outlet each; 39 + 2 Liard; ratio 0.99–1.98 at 38, 870 at 08DB013 | report table | ✓ |
| 39 | Pool 1 row: 18 at 15, 7 natural; 567.7, 248.3, 260.7; too few to tell | report | ✓ |
| 40 | Pool 2 row: 66 natural stations, 0.091, +147.7; not close enough | report. Every scored natural station has 8 or more GCMs, so "3 or more truth years" is the binding filter. | ✓ |
| 41 | Daily: 3.46 / 0.03 / 1.83 / 1,917; 2.82 over 17 stations and 9,286 days | report | ✓ |
| 42 | By GCM: +21.7 NorESM2-LM to +459.5 TaiESM1; every GCM warm | report (all nine positive) | ✓ |
| 43 | By domain: −435.6 (35), +446.3 (19), −17.3 (6), −73.9 (5), +441.4 (1); at most 0.400 inside | report (35 + 19 + 6 + 5 + 1 = 66) | ✓ |
| 44 | Regulated: 29, 0.207, −87.9 | report | ✓ |
| 45 | Time axes: hours in Peace, Columbia, Kettle, Okanagan; days in Fraser; coast labelled days stepping 24; 3461-12-25 | ncdump of all 11 PNWNAmet files; the lib comment at lines 244–248 | ✓ |
| 46 | Rule's record: 1.94 blocked, 1.96 leak-free | `temp_baseline.txt` rmse column | ✓ |
| 47 | Cost: 225 (185 / 40), 516.9 MiB; 3 of the 200s one Columbia batch asked again | the 240 log, rows 76–79 (four 200s for `b5_3946c2e4ab3f` under PNWNAmet); the domain attribute | ✓ |
| 48 | pcic_hydrology.md header and Access line: robots re-read with `curl -A wet` | no recorded output | named only, as round 5 found. Re-deriving it needs a request, so it was not re-derived. |
| 49 | pcic_hydrology.md robots row: the `/hydromosaic` readers | grep `hydromosaic` over scripts/, R/ and data-raw/; the lib's sourcers | ✓ |
| 50 | pcic_hydrology.md decisions bullet: the lib's rules (10 s end to start, Retry-After else 60 s doubling, stop after 5, user agent, lock semantics, `/data/` not locked) | lib lines 9–23, 152–169 and the lock | ✓ |
| 51 | pcic_hydrology.md decisions bullet: the dry run's two error directions; "said 143; the fetch made 225" | script lines 207–224; dry log; report | ✓ |
| 52 | pcic_hydrology.md answers bullet: 2,347; 842 MiB; two `/chyp` rows; no 429, 503 or block; 1,754 = 1,260 + 494; batching by served domain, runs asked only where listed | pilot log; `bulk_batches()` and `runs_of()` | ✓ |

Comments in `scripts/channel_scale_lib.R` (lines 1–19, 152–154, 236–248, 294–296, 334–340, 419–436) and in `scripts/channel_temp_compare.R` (header lines 1–31; lines 199, 208, 385; "1 March - 30 November" is 275 days, as the report's `days_baseline` shows): each holds against the code beside it. The one exception is line 208's "an upper bound", which describes only the unlisted-outlet term; round 5 found it true of that term.

## Clean

No issues found. Neither edf94fa2 nor 9466537e introduces a defect. On the probes above, a rerun reproduces every report value that does not need fwapg. Every sentence the diff wrote or changed holds against the report, the logs or the code, or is a plan statement (row 33), or is named but not re-derivable without a request (row 48, accepted in round 5).

index, diff and changed files read from file
