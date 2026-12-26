## Checklist read

- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), plus "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code", "A preview flag is only safe if it previews", "Documentation Staleness" and "An assertion that matches an interpolated value". 19 of 39 H3 read, 20 not.
- `code-check-r.md` (evidence blocks and the far tail of long sections skipped in places): `match()` treats NA; `read.delim()` quotes; testthat counts an uncaught error; A database driver's value; `identical()` on two reader results; Rscript reads a script; A `function(...)` mock; A fetcher's test helper; A `pkg::` call in a test; Tests that silently do not run; `paste()` with zero length; `vapply(..., USE.NAMES = FALSE)`; `sort()` and `order()`; `data.frame()` recycles; `expect_gt()` takes no `info`; `bind_rows()` of all-`NULL`; `on.exit()` at top level; `download.file(quiet = TRUE)`; `tryCatch()` nests; Postgres row order; `$` partial-matches; `[[` on a named atomic vector; `curl`'s `timeout`; `tempfile()` in the session tempdir; `expect_message()` returns the condition; `c()` dispatches; `clusterApply()`; `sprintf("%g")` into SQL. 28 of 136 read, 108 not.
- `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: index lines only.

index, diff and changed files read from file (`CLAUDE.md`: the diff's part only)

Run: `tests/testthat/test-scenario_basis_lib.R` in a clone, PCIC base set to a refusing address, data root in scratch: 16 tests, 86 expectations, 0 failed, 0 errors, 0 skipped. No request to PCIC; neither script was run.

## Enumeration

Verdict "ok" means the words match what the code computes on every path that writes them. "F1" to "F3" point to Findings.

### A. Report of `scripts/scenario_basis.R` (with `rule4_lines()`)

| # | line or table | claim | what the code computes | verdict |
|---|---|---|---|---|
| 1 | title, section headings, blank lines | scenarios, #169/#4, HYDAT release | `release` from `wb_release()` | ok |
| 2 | `rules registered:` | commit and time of the registration | first commit holding the identical rule block, its `%ct` | ok |
| 3 | `first fetch:` (`none` or a time) | first logged request | minimum time in `logs/169/` | ok |
| 4 | `script commit:` | code that wrote the report | HEAD, after a dirty check of `R`, `scripts`, `data-raw`, `inst/vignette-data` | ok |
| 5 | routed report line | the tracked routed report | `routed_report_line(fwapg_commit)`, guarded | ok |
| 6 | `table:` | fingerprint of the routed table | the value held to the tracked routed report | ok |
| 7 | `bundle: … md5` | the bundle read | `md5sum(f_bundle)` | ok |
| 8 | `pilot report: … md5` | the pilot report read | `md5sum(f_pilot)` | ok |
| 9 | `PNWNAmet gridded files … md5 of md5s` | files read, their count | `pnw$n_files`, `pnw$files_md5` | ok |
| 10 | `requests logged: none` | no request logged | `is.null(log)` | ok |
| 11 | `requests logged: N, M MiB (…169/…tsv)` | rows and bytes of the named log | `nrow(log)`, `sum(bytes)` (a failed transfer's partial bytes included) | ok |
| 12 | `PCIC access: no request logged` | as said | log absent or empty | ok |
| 13 | `PCIC access: requests made one at a time …` | the logged requests followed the shared manners | written when the log has rows; every logging path is the paced, locked one | ok |
| 14 | `crosswalk outlets: N; S …: M` | rows of the crosswalk; flag not `no_series` | `nrow(xw)`, `sum(flag_txt != "no_series")` | ok |
| 15 | `not run: n of N listings are not cached` | missing listings | `n_listing_missing()` read again at write time; the decision was taken before rule 5's scoring | ok, one-time race: if the last listing lands between the two reads it prints "0 of N". Too narrow to report as a finding |
| 16 | `listings: md5 of md5s` | the cached listings | md5 over the cached files' md5s | ok |
| 17 | `outlets whose listing holds no streamflow series at all` | as said | `sum(!ids %in% lst$subid)` over streamflow rows | ok |
| 18 | `outlets where PNWNAmet's listing and S disagree` | count | rows where series-by-listing differs from S | ok |
| 19 | disagree rows | outlet, domain, flag | the same rows (`subid` is integer) | ok |
| 20 | runs table header | 12 column names | match the 13 fields in order | ok |
| 21 | runs table rows | A, B, fails day, no series, >100, A placed, A by domain, whole in | each per the registered rule | ok |
| 22 | `A by flag and verdict:` and rows | flags of A; verdict | `by_flag(a)`, the registered verdict strings | ok |
| 23 | `B by PCIC domain … and A's placed outlets` and rows | as said | `by_domain(b)`, `by_flag(b)`, `by_domain(a_placed)` | ok |
| 24 | `outlets where the listing and the pilot's bulk answer disagree:` and rows | ids, `none`, or no bulk cache | `bulk_bad` from kept NetCDF ids and `.missing` markers; all 18 runs have a directory under the real pilot cache | ok |
| 25 | `listings whose last logged request answered 404, each cached as empty` (round 2's fix) | listings left empty by a 404 | `last_404(log)`: last listing row per file | ok on every path this script makes. It reads the log, not the cache, so it would differ only if another script refilled an `[]` file that had been removed by hand: too narrow to report |
| 26 | `listings the request log holds no request for, from earlier caches: …` (round 1's fix) | listings not asked by this log, and their two sources | `sum(!basename(listing_ids) %in% log$file[what == "listing"])`; on the current cache the unasked files are the pilot's (dated before the registration) and the temperature comparison's | ok |
| 27 | `gauges: n Fraser gauges with an outlet; the pilot's Domains line` | as said | `nrow(fr)`, the pilot report's `Fraser` row | ok |
| 28 | parity heading | accumulated annual, 365 days, against `wet acc` | `ann_q()` at its 365-day default | ok |
| 29 | parity rows ending `equal` | equal at two decimals | `parity_lines()` stops unless equal | ok |
| 30 | `differs in three ways` (4 lines) | annual is the month total against a plain mean; unrouted against routed; VICGL against VICGL-RGM | pilot `ann()` is `colMeans` of monthly means; pilot `shares()` weights by month days, so the shares are volume shares on both sides | ok |
| 31 | `the pilot's rule 2 in the Fraser, beside it` | GCM count, two statistics, verdict | fields 4, 8, 9, 10 of the pilot's Domains row | ok |
| 32 | PNWNAmet table heading and header | area ratio, glacier share, q_obs, q_pnw, share NSE | the same columns | ok |
| 33 | per-gauge rows | per gauge | q_obs at 365.25 days as registered; glacier over the accumulated area | ok |
| 34 | medians line | median area ratio and NSE | medians of `fr` | ok |
| 35 | `CMIP5 score: not run: n of N one-year files are not cached` | missing of those needed first | `rbind(need_45, need_85)` | ok |
| 36 | `… RCP 8.5 must be scored and n of its N other one-year files …` | missing of the other 8.5 years | `need_85rest` | ok |
| 37 | `A report asks PCIC for no file.` | as said | unset and `0` modes keep the refusing base; fetching modes quit before the report | ok |
| 38 | `RCP 4.5, the six GCMs: … pass/fail` | the registered rule on RCP 4.5 | medians of `r45$s`, `r45$pass` | ok |
| 39 | RCP 4.5 per-run files lines | count and md5 per run | `r45$n_files`, `r45$md5` | ok |
| 40 | `RCP 8.5 check files (n): md5 of md5s` | files the check read | `r85_files` | ok |
| 41 | `each GCM alone (deciding nothing):` | each GCM's statistics | `r45$per_gcm`; the block under RCP 8.5 names itself, so this one reads as RCP 4.5 by contrast | ok |
| 42 | per-GCM rows | two statistics | the same | ok |
| 43 | `median signed annual difference (deciding nothing)` | the run's signed annual difference | `r45$s$signed` only | **F1**: path `r85_scored` |
| 44 | `without the n gauges more than 5 % glacier (deciding nothing)` | the rule without glacier gauges | `r45$s` only (`r5$no_glacier`) | **F1**: path `r85_scored` |
| 45 | `RCP 8.5 against RCP 4.5, largest daily cell difference …` | difference and larger scale_factor | `r85_check()` table | ok |
| 46 | difference rows, `(reported only)` for 2008 | as said | `year == r85_report_only` | ok |
| 47 | `RCP 8.5 scored: …` | the rule on RCP 8.5 | `r85$s`, `r85$pass` | ok |
| 48 | RCP 8.5 per-run files lines | count and md5 per run | `r85$n_files`, `r85$md5` | ok |
| 49 | `each GCM alone under RCP 8.5` and rows | as said | `r85$per_gcm` | ok |
| 50 | `RCP 8.5 not scored: … within the packing step` | 1981, 1993, 2005 within the step | `!r85_must_score(chk)` | ok |
| 51 | `verdict: the Fraser builds on CMIP5 gridded` | both scored sets pass | `r45$pass && (!scored || r85$pass)` | ok |
| 52 | `verdict: DECISION TO USER: neither generation …` | registered fail text | the other branch | ok |

### B. `scripts/pcic_coverage.R`

| # | line | claim | what the code computes | verdict |
|---|---|---|---|---|
| 53 | `GEOGLOWS v2: scored at the calibration gauges by zone, not by group (runoff_products_compare)` (changed) | as said | the runoff products report scores it by zone at the matched calibration gauges | ok (the tracked coverage report still holds the old line until its pending rerun) |
| 54 | `rules 4 and 5 (…): rule 4 …; rule 5's CMIP5 score …` | what the scenario report says ran | `r4_ran`: no `^not run: ` between the two headings (no new `rule4_lines()`, 404 or earlier-caches line starts so); `r5_ran`, `^verdict: ` | ok |
| 55 | `rule 3's product: …` | pilot's product, Fraser from rule 5 | `undecided` if rule 5 ran and did not pass | ok |
| 56 | `CMIP5 gridded in the Fraser waits on rule 5 …, not run` | as said | `!r5_ran` | ok |
| 57 | `CMIP6 routed waits on rule 4 …, not run` | as said | `!r4_ran` | ok |

### C. `research/pcic_hydrology.md`, every sentence added or changed

| # | sentence | checked against | verdict |
|---|---|---|---|
| 58 | Verified line (2026-12-19 items; 2026-12-17; "2026-11-25 for the rest") | the dated claims in the file; the 429 observation is in #169's findings | ok |
| 59 | Issues and Produced by (three grid requests, `ncdump -h`, salmon page) | `logs/241/grid_probe/`, cached headers | ok |
| 60 | OPeNDAP: "robots.txt disallows `/data/`; it is read by the manners under 'Access and robots.txt'" | `wet_pcic_fetch()` and its callers | **F2** |
| 61 | `.dds`, `.ascii` and `.nc` answered on 2026-12-19 | grid probe log, all 200 | ok |
| 62 | gridded table: catalog and `domain` both `columbia` | 24 headers | ok |
| 63 | Grid: 496 x 367, formulae exact | `.dds`, parse log | ok |
| 64 | values only in Peace, Fraser, Columbia; 35,041 of 182,032 | the NetCDF and the map | ok |
| 65 | Time: standard calendar in PNWNAmet and all 12 CMIP5 headers; HadGEM2-ES not 360 days | headers | ok |
| 66 | 56,613 days; other runs' spans rest on the catalog; day refusal; index offsets | arithmetic (13149, 24105), code | ok |
| 67 | `domain` and `downscaling__method_id` | 24 headers | ok |
| 68 | 22 of 24 titles name ACCESS1-0 rcp85; rcp45's two name no run; 24 distinct value sets | 24 headers | ok |
| 69 | Salmon Climate Impacts Portal entry | the saved page | ok |
| 70 | Access table: scenario fetch run paces `/data/` | `install_paced_transport()` | ok |
| 71 | "gridded reads of `/data/` do not take it by themselves" | code | ok |
| 72 | "same manners were set for `/data/`": lock, 10 s from the previous request's end, user agent, retries 30/60/120 s | the transport and `wet_pcic_fetch()` (429/503 waits, `Retry-After`) | ok (503 takes the 429 wait, not the 30/60/120 ladder) |
| 73 | "Any other call of `wet_pcic_fetch()` is unpaced and takes no lock." | code | ok |
| 74 | first 420 gridded requests: about 16 MB, no 429/503, one stop at 4.2 MB, retry 40 s later | the fetch log | ok |

### D. `CLAUDE.md`, the changed bullet

| # | sentence | checked against | verdict |
|---|---|---|---|
| 75 | the #45 cache key hashes the PCIC readers, so any edit means rerunning it "and committing its report before `wb_small_basin.R` will run" | `scripts/wb_term_diagnose.R` key; `scripts/wb_small_basin.R` guards | **F3** |

Rows checked: 75 (52 scenario report, 5 coverage, 17 research, 1 CLAUDE.md). 71 to 73 rest on reading the code; no fetch path was run.

## Findings

None of these is in a fix from an earlier round. None affects a computed value, a verdict or the running fetch.

- **[severity: fragile]** scripts/scenario_basis.R:495-497 (F1) — "median signed annual difference (deciding nothing)" and "without the %d gauges more than 5 %% glacier (deciding nothing)" are computed from RCP 4.5 alone and do not say so. The registered rule scores the six RCP 8.5 runs too when the check calls for it (the live path), and the branch then prints each GCM alone under RCP 8.5 but neither of these two reported items for RCP 8.5. A reader takes them as the run's signed difference and glacier sensitivity. Fix: name RCP 4.5 in both lines, and under `r5$r85_scored` add the same two for `r5$r85$s`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/pcic_hydrology.md, Hosts, the OPeNDAP bullet (F2) — "robots.txt disallows `/data/` (below); it is read by the manners under 'Access and robots.txt'" follows "`wet_pcic_url()` / `wet_pcic_fetch()` implement this", so it reads as every `/data/` read being polite. Only the scenario script's fetch run is paced and locked; `wb_term_diagnose.R`, `wb_plateau_p.R` and any direct `wet_pcic_fetch()` call are not, as the Access section itself says ("Any other call of `wet_pcic_fetch()` is unpaced and takes no lock"). Fix: "`scripts/scenario_basis.R`'s fetch run reads it by the manners under ...".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md, the `scripts/wb_term_diagnose.R` bullet (F3) — "means rerunning it and committing its report before `wb_small_basin.R` will run". The script reads only the caches (`data/wb_term/diagnose_<release>.rds` and the `pcic_upstream_*_<key>.rds` files); it runs no git command and reads no `wb_term_diagnose` report, so a rerun alone lets it run. A reader would rely on a refusal that does not exist and could leave the report uncommitted. Fix: "means rerunning it before `wb_small_basin.R` will run; commit its report".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
