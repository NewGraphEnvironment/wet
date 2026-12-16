# Task: Backlog move 24: PCIC's water temperature at the stations (#240)

**If we do it:** PCIC's channel-scale water temperature is compared with station records at every station it reaches, in daily error and in degree days, beside the baseline. **If we never do:** the one existing process model has been compared at one site, and nothing says whether its future runs can show where streams are becoming warm enough.

One batch, 26, one member: #219, PCIC's channel-scale water temperature at the gauges: daily error and degree days, beside the baseline. One phase set, one pull request.

## Decided at the gate

There was no plan gate in this pane: the coordinator dispatched this park, and its plan gate reads this file. Each line below was decided while planning (2026-12-16) as a mechanism, most of them corrected by the Plan review (`review-plan.md`). The decisions that belong to the owner are under `## Open decisions`.

- **Population: the baseline's holdout frame.** The stations are those of the frame the tracked `data/checks/temp_baseline.txt` names at build time, so the numbers sit in one table with the baseline's, by #219's "the same truth set and breakdowns". Both frames on disk hold 209 stations: `edfbc29809` on `main`, `df0de9be8a` on move 37's branch.
  - A station's outlet follows the pilot's definition: the sub-basin its segment belongs to (`pcic.segment_weights.subid`), when that outlet is placed (flag NULL) on the station's own segment.
  - Measured while planning, on the `pcic` schema at fwapg 5d50cc1: 168 of the 209 stations have one, all with share 1, and 168 distinct outlets. By subid that is 56 Fraser, 38 Columbia, 13 Peace and 61 coast. The pilot already listed 95 of them, so 73 listings are new.
  - The logger series (move 38's pool) are not in the frame, and are out of scope here.
- **What the pilot's cache holds.** It holds water temperature only for PNWNAmet at the six sites (two requests). No station's temperature series is cached, so new requests are needed.
  - The cached listings name `water_temp` under PNWNAmet everywhere, and under `historical, ssp245` for 9 GCMs at 173 outlets and 8 at the 74 coast outlets (no TaiESM1, as the pilot found).
  - A run is requested at an outlet only where the outlet's listing names it.
- **Cost is counted in requests, not series.** The pilot's own log holds 2,349 requests: 595 answered 200 and 1,754 answered 422.
  - The 422s come from `bulk()` batching by subid prefix, while PCIC serves Kettle, Okanagan and Columbia, and the coast, as separate domains. A 422 makes it halve the batch.
  - The new reader batches by the domain PCIC serves an outlet in, read from the cached NetCDFs' `domain` attribute. Halving is left only for an outlet whose domain is not yet known.
  - A dry run that makes no request prints the planned listings and bulk requests. That count goes to the owner with decision 1, and the report states it.
- **CMIP6 under `historical, ssp245` only,** the pilot's rule 2 choice. The station years from 2015 on fall in the SSP half, and SSP5-8.5's historical half differs from SSP2-4.5's (the pilot's finding), so the report names the scenario.
- **Degree days are taken exactly as the baseline takes them.** The baseline scores with `gsdd_year()` (scripts/temp_fill_validate.R: 1 March to 30 November, gaps of 1–2 days interpolated, then `wet_temp_gsdd()`), taken by `tb_take()`. PCIC's series are scored through the same function, taken the same way, and the observed GSDD is read from `scores_<frame>.rds`'s `gsdd_obs`.
  - A PCIC year with no GSDD is dropped by the rule's own (A1)-style clause, and the count is printed.
- **Paired pool (PNWNAmet, to 2012).**
  - Degree days: the frame's truth station-years up to 2012, set beside the baseline's per-station-year scores for the same station-years from `scores_<frame>.rds`. That file holds `rmse`, `bias`, `gsdd` and `gsdd_obs` for every truth station-year and run.
  - Daily RMSE and bias: on the baseline's days, the observed days of 1 March to 30 November in those station-years. Every shared day is printed as context.
  - On `edfbc29809` the pool is 18 station-years at 15 stations, 8 of them flagged regulated by HYDAT. The report says so.
- **The baseline is read, not named.** The comparator is the candidate in `scores$verdict$baseline`, with the margin applied in both pools as the baseline's rule does. Mean, donor and the own-parameter benchmark are printed beside it.
- **Unpaired pool (CMIP6).** Each station's observed GSDD over its truth years is set against each GCM's GSDD over the same years, as decision 2 tests it, and the GCMs' range is reported.
- **Counts first** (#219's "Count what can be scored first"). The report opens with:
  - the stations in the frame;
  - those with an outlet;
  - the 41 without one, each with its reason and its nearest downstream placed outlet with the area ratio, as #219 asks for a station "far below its outlet's size". Area is taken from the FWA at each point. This is reported and decides nothing;
  - the listings by run;
  - the truth station-years to 2012, and how many are paired.

  No area-ratio threshold enters the rule, since a station whose outlet sits on its own segment differs from it by at most one segment's lateral area (the frame's HYDAT-to-FWA `area_ratio` runs 0.92 to 1.09).
- **Breakdowns.** The baseline's: WSC sub-drainage, lake influence, glacier cover and HYDAT's regulation flag, plus PCIC's lake outlets (`islake`).
- **Guards on the baseline's inputs.** The script finds `data/` through `WET_DATA_ROOT`, since a worktree's `data/` holds only `basin/` and `checks/`. It refuses unless:
  - the scores rds's `frame` and `code` equal the tracked `temp_baseline.txt`'s `frame:` and `code:` lines;
  - the rds's full-frame `gsdd_mae` rows equal that report's;
  - the observed water it reads is the cache the baseline code at HEAD reads.
- **The fetch layer.** The pilot is left as it is: its tracked report names its script's commit, as `scripts/scenario_basis_lib.R`'s header records. That rules out a byte-for-byte rerun parity, and a rerun of the old code has no fetch switch.
  - A new `scripts/channel_scale_lib.R` takes over the hardened generic helpers from `scripts/scenario_basis_lib.R`: `h_curl` with `Retry-After`, `fetch_log`, `read_fetch_log`, `listing` with its 429/503 wait and its fetch switch, `rule_registration`, `fetch_guard` and `rule_block`. They are moved, not copied: `scenario_basis_lib.R` sources the new lib for them, which keeps one copy.
  - It adds `bulk`, `nc_read` and `check_days`, taken from the pilot, with domain batching and the fetch switch.
  - Proof: `scripts/scenario_basis.R` reruns from the cache, with no request, to a report byte-identical to the tracked one, with the commit line removed.
  - One listing cache, in that lib's format (`.json.gz`), under `<data root>/channel_scale/listing/`, seeded from the pilot's 95 cached `.json` listings with no request. The pilot keeps reading its own.
  - Move 25 (which waits on this move) sources the same lib and cache, and the pull request body says so.
- **The lock.** One reader at PCIC at a time: the lib's request functions hold a lock file under `<data root>/channel_scale/`, recording pid, host and start time. A lock whose pid is gone on this host is stale and is removed with a message, and a lock from another host refuses. Only scripts that source this lib honour it, and the research file says so.
- **No real request in any test.** The fetch switch and the lock are tested in testthat with the transport stubbed or the host set to `http://127.0.0.1:9` (as `scripts/scenario_basis.R` does). That includes restoring the defect and watching the test fail.
- **Names.** The script is `scripts/channel_temp_compare.R`. The rule is `scripts/channel_temp_rule.R`, registered alone and tested by `tests/testthat/test-channel_temp_rule.R`; the script refuses another version, as the runoff-products and zone-candidate rules are held. The report is `data/checks/channel_temp_compare.txt`, with no release suffix as `temp_baseline.txt` has none; it names the frame, the archive read and the fetch log inside. The fetch log is `<data root>/logs/240/channel_temp_fetch.tsv`.
- **Known before registration.** The rule's header lists:
  - the pilot's PNWNAmet water temperature at Hope (08MF005, in the frame with truth years 2015–2025): 0.50 °C warm, RMSE 3.06 °C over 409 days, 2002–2012;
  - the baseline's scores as `data/checks/temp_baseline.txt` prints them;
  - the counts above.
- **Registration before the first fetch is enforced in code:** `fetch_guard()` stops the run on a fetch-log row older than the rule's registering commit.
- **Move 37 (PR #340, open at planning) changes the baseline's code, not only its data.** It moves the water read to the 2026-12-03 cache through `fill_files()` and `fill_load()`, adds `tb_recovery_first()` and moves the frame to `df0de9be8a`.
  - Phase 3 starts only after it merges.
  - If it lands after this PR opens and before it merges, merge `origin/main` and rerun from the cache.
- **The segment-temperature article is left alone.** Its chain node for PCIC keeps its state: the article is revised when #223 and #219 have both run, and #223 has not.
- **PCIC's terms and citation** come from `research/pcic_hydrology.md`'s "Terms" section (read 2026-11-25), with its page re-read only to check the date.
- **Out of scope** (#219): PCIC's temperature as a covariate in a network model, a future degree-day product, and dissolved oxygen.

## Open decisions

1. How is PCIC's `/hydromosaic` read, given that its robots.txt disallows the path for every agent and PCIC had not answered by mid-December 2026 (the owner set that date on 2026-12-14)?
   a. Read politely now, as the note to PCIC said it would: one request at a time, waiting on every 429 and 503, a user agent naming wet, and only when `WET_CHANNEL_FETCH=1` is set, every request logged. The dry run's count of requests is put to the owner before the first one; it is about 73 listings plus the bulk requests for 168 outlets × 9 or 10 runs, batched by served domain. (Recommended.)
   b. Build, register and test everything, and run from the cache only. The comparison then reports "not run" until the owner says read.
   c. Write to PCIC once more before any request, and leave this move waiting until it answers.
2. The registered rule's thresholds, written into `scripts/channel_temp_rule.R` before any number is read.
   a. As proposed (recommended), with every verdict taken on HYDAT-natural stations and regulated stations reported as a breakdown. PNWNAmet against the baseline: it beats the baseline when, over the paired station-years, the mean over stations of each station's mean absolute GSDD error is at least 10 degC-days below the baseline's in both pools (the baseline's own displacement margin), and the verdict reads "too few to tell" with fewer than 10 natural stations in the paired pool. CMIP6 degree days: close enough to trust a change over time when, over natural stations with at least 3 truth years, at least 0.7 of the stations have their observed mean GSDD inside the range of the GCMs' means over the same years (exchangeable members put it inside 0.8 of the time with 9 GCMs, 0.78 with 8), and the median over stations of the GCM-median mean minus the observed mean is within ±50 degC-days (the baseline's "close" band). Not a distance threshold alone: the review measured a median interannual SD of 152 degC-days, so a one-year mean set against another weather's same year fails one whatever the model.
   b. Other thresholds, or regulated stations kept in the verdicts, as the owner names.

## Phase 1: The rule, registered before any number

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 240 <branch> --batch 26` (T from `soul_published_tree`). Build nothing of this batch on a non-zero exit or any line but `FREE`: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers in #240's body (the last `### Answered at the plan gate` subsection), record them under `## Decided at the gate`, move them out of `## Open decisions`, and ask what is still listed there before the phase that needs it.
- [ ] Write `scripts/channel_temp_rule.R`: the population, the pools, the statistics, the thresholds the owner chose, the NA-GSDD clause, the "known before registration" list, and a verdict function `ct_verdict()`.
- [ ] Write `tests/testthat/test-channel_temp_rule.R`. Cover each verdict, each boundary (a value exactly on a threshold counts), "too few to tell", the 8-GCM coast, and regulated stations kept out of the verdict.
- [ ] Commit the rule alone. Its registering commit is written into the compare script's header in Phase 3.

## Phase 2: The shared PCIC reader

- [ ] Write `scripts/channel_scale_lib.R`, as "The fetch layer" above says. The generic helpers move from `scripts/scenario_basis_lib.R`, which sources it. It adds `bulk`, `nc_read` and `check_days` with domain batching, the fetch switch and the lock. The listing cache is seeded from the pilot's listings.
- [ ] Prove the move changed nothing: rerun `scripts/scenario_basis.R` from the cache with fetching off. The report must equal the tracked one but for its commit line, and the fetch log must gain no row. Commit no report.
- [ ] testthat tests for the switch, the lock and domain batching, using a stubbed transport, then restore each defect and watch its test fail. No real request.

## Phase 3: The comparison

- [ ] Before building: PR #340 (move 37) has merged, and `origin/main` is merged in. If it is still open, write that under `## Open decisions` and stop.
- [ ] Write `scripts/channel_temp_compare.R`:
  - it holds the rule to its registering commit and stops on any fetch-log row older than it (`fetch_guard()`);
  - it checks the baseline's inputs as "Guards on the baseline's inputs" says;
  - it writes the counts section, finds the outlets and reads the observed water;
  - it fetches `water_temp` through the lib only where listed, and only under the access the owner chose in decision 1;
  - it scores the paired pool (GSDD through `gsdd_year()`, daily on the baseline's days) and the unpaired pool;
  - it writes the breakdowns, and `ct_verdict()`'s outcome in the rule's words.
- [ ] Dry run (no request): print the planned listings and bulk requests. Under decision 1's choice, run it with its log under `data/logs/240/` and write `data/checks/channel_temp_compare.txt`.
- [ ] Rerun from the cache. The report must be byte-identical and add no fetch-log row. Count the requests independently, from the `.nc`, `.missing` and `.split` files and listings this run created, against the report's count.

## Phase 4: The findings written

- [ ] Revise the water temperature section of `research/pcic_channel_scale.md`: the scores by pool and breakdown, the rule's outcome as the rule wrote it, and the header line. Cite PCIC as `research/pcic_hydrology.md`'s "Terms" records.
- [ ] Record the access decision where it is still said to be pending:
  - `CLAUDE.md`'s two PCIC bullets in "Data Sources";
  - `research/pcic_hydrology.md`'s "Access and robots.txt" (the lock included);
  - `research/README.md`'s rows.
- [ ] `CLAUDE.md`'s Scripts list: add the compare script's bullet, and correct the scenario-basis bullet ("copies the pilot's helpers") to name the shared lib.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The rule:** its tests, and `fetch_guard()` refusing a fetch-log row older than its registering commit.
- **The lib:**
  - the scenario-basis report is unchanged from the cache, but for its commit line, with no request;
  - the switch and the lock are tested with stubs, and shown to fail when broken.
- **The comparison:**
  - two runs from the cache give one report byte for byte;
  - the request count is taken from the files, independently of the log;
  - the baseline's full-frame scores equal the tracked report's.
