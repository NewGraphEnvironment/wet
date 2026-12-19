# Task: Backlog move 25: The registered scenario checks, and the PCIC research file re-read (#241)

**If we do it:** the two registered checks the scenario build rests on are run, and
`research/pcic_hydrology.md` is current throughout. **If we never do:** wet publishes 1981–2010
normals only, and four claims in that research file keep their September date.

Members (batch 27): #4 (run the checks; file the build as its own issue) and #205 (re-read the
four claims).

## Before anything

Read the owner's answers to "Open decisions" below, in #241's body under the last
`### Answered at the plan gate`, record them here, and ask what is still listed before the phase
that needs it. The Plan review has run (`review-plan.md`); do not run it again.

**How to get `T` for the member re-check:**
`S=$(dirname "$(readlink ~/.claude/commands)"); . "$S/skills/_shared/soul_shared.sh"; T=$(soul_published_tree "$S")`

## What the build needs to know

- `scripts/scenario_basis.R` holds rules 4 and 5, registered at 4fd260e. The rule block (between its
  two marker lines) is **not edited**; `rule_registration()` must still name 4fd260e. The header
  above it and the code below it may change.
- **Rule 4** asks one listing for each of 48,716 outlets (`pcic.fwa_crosswalk`). The channel-scale
  caches hold 320 distinct listings (the pilot's 247 under `channel_scale/raw/services/listing/`,
  and 168 under `channel_scale/listing/`, overlapping), so 48,396 are left. At the shared reader's
  10 s pause that is about 6 days of requests, about 1.1 GiB.
- **Rule 5** reads `/data/` through `wet_pcic_fetch()`: 360 one-year files (RUNOFF and BASEFLOW, 30
  years, six RCP 4.5 runs) and 48 for the RCP 8.5 check, about 24 MB each; 312 more only if the
  check says RCP 8.5 must be scored. `wet_pcic_fetch()` has no pause, takes no lock, has no retry
  for a transient failure, and sends the user agent `wet`.
- As the script stands, rule 5 is scored only in a run that fetches, so a rerun from the cache would
  report "not run". The fetch and the report have to be separated.
- **Do not edit `R/`.** `scripts/wb_term_diagnose.R` hashes `R/wet_pcic_fetch.R` into a cache key
  that `scripts/wb_small_basin.R` reads.
- **Do not edit `scripts/channel_scale_lib.R`'s code**: the temperature report's script
  (`scripts/channel_temp_compare.R`) shares it, and nothing here needs a change there. A comment may
  be corrected.
- The cached subsets keep PCIC's `calendar` and `domain` attributes, so rule 5's downloads also
  answer #205's calendar claim (all ten unread runs are among the 12) and its domain claim. The grid
  claim needs a `.dds` and the lon/lat values. The Salmon Climate Impacts Portal claim rests on
  public pages.
- `scripts/pcic_coverage.R` reads the scenario report and prints "rule 4 not run" and "rule 5's
  CMIP5 score not run"; its map already has an "undecided" class for a Fraser that fails rule 5.
- Logs go under `$WET_DATA_ROOT/logs/241/`, an absolute path to the main checkout's `data/`, never a
  path inside the detached worktree. The request log stays `$WET_DATA_ROOT/logs/169/`, which the
  report and `fetch_guard()` read.

## Phase 1: fetch and score separated, no request made

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 241 241-backlog-move-25-the-registered-scenario --batch 27` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Baseline: run `scripts/scenario_basis.R` as it stands, offline, with `WET_DATA_ROOT` set and `WET_FWAPG_COMMIT=5d50cc1`. Only the `script commit:` and `bundle:` lines may differ from the tracked report. Keep a copy under `logs/241/`, then restore the tracked report; Phase 4 is what commits it.
- [ ] `scripts/scenario_basis_lib.R` line 6 becomes `source("scripts/channel_scale_lib.R", local = TRUE)`, so a test that loads the lib into an environment can stub the transport. Run its test from the repo root with `pcic_host` and `wet.pcic_base` set to an address that refuses, `h_curl` stubbed, `wet:::wet_http_disk` mocked and `wet.pcic_lock` in a temporary directory, and assert first that `environment(e$polite_request)` is that environment. **No real request in any test.**
- [ ] In the lib, a wrapper for the gridded fetch: `pcic_lock_hold()`; wait out `pcic_pause` since the last request's end; the request-log hook logs, records that end, and sleeps `pcic_pause` after a 429 or 503 (the package's own retries are not otherwise paced). Retry a status 0 or 5xx other than 503 after 30, 60 and 120 s, then stop; never retry "not NetCDF" or "other days".
- [ ] In the lib, a wrapper for `listing()`: retry only a message ending `answered 0` or `answered 5..` (30, 60, 120 s), never "refused five times" or a lock error; stop after 3 consecutive listings answered 404, naming the `[]` files to remove (a 404 is cached as "no series" for good). Tests for pacing, lock, both retries, the 404 stop, and no request with the switch off.
- [ ] Move `day_pass()` and `rule4()` into the lib, taking the crosswalk rows, the listing directory and the pilot's cache as arguments, and make rule 4 report all its registered rule asks: B by domain and by flag, A's **placed** outlets by domain, and the outlet ids where listing and bulk disagree, per run; print them in the report.
- [ ] Check rule 4 with no request: seed a temporary listing directory from the pilot's 247 listings (`listing_seed()`), run it over those outlets only. It must give TaiESM1 "lacks series the crosswalk places" under both SSPs (74 coast outlets), the other 16 runs "runs as the job stands", and no bulk disagreement (`research/pcic_scenarios.md`, rule 4).
- [ ] `scripts/scenario_basis.R`'s switch: `WET_SCENARIO_FETCH=1` fetches `/data/` then listings and exits; `listings` fetches listings only and asks `/data/` nothing. Order in `1`: registration and fetch guards; PNWNAmet parity from the cache (the rule requires it before any CMIP5 file is asked for); close the database; CMIP5 RCP 4.5 files; the RCP 8.5 check files; the other RCP 8.5 years only if the check says; then the listings (shared `channel_scale/listing/`, seeded from the pilot's). It prints how many of each are left before the first request.
- [ ] In the fetch run only, send the reader's user agent on gridded requests by replacing `wet_http_disk` in the loaded namespace (`utils::assignInNamespace()`), with `pcic_user_agent`; test that the replacement is the one called.
- [ ] Without the switch the report comes from the cache alone and makes no request (the `wet.pcic_request_log` option unset, `wet.pcic_base` refusing). A missing gridded file is told apart by the refused connection, not by copying `wet_pcic_fetch()`'s file name. Rule 4 runs when every listing is cached and rule 5 when every file it needs is cached; otherwise `not run: …` and `CMIP5 score: not run: …` (the prefixes `pcic_coverage.R` greps), including when RCP 8.5 must be scored and its 312 files are absent. When RCP 8.5 is scored, print its files' md5s and each GCM's own statistics; reset `r85_files` in each check.
- [ ] The `PCIC access:` line and the header comment are derived from the log, never the switch: `PCIC access: no request logged`, or `PCIC access: requests made one at a time by the shared reader's manners (research/pcic_hydrology.md, "Access and robots.txt")`.
- [ ] Commit, then rerun offline: the numbers equal the baseline's and only the lines this phase rewrote differ. `rule_registration()` still names 4fd260e. Restore the tracked report.

## Phase 2: the `/data/` reads, rule 5's files and #205 (needs open decision 1)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 241 241-backlog-move-25-the-registered-scenario --batch 27` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] **First**, before the fetch takes the lock: #205's grid, in a short process that sources the lib and calls `polite_request()` on `wet_pcic_url("RUNOFF")` with `.dds` and with `.ascii?lat,lon`, logged to `logs/241/`, the responses kept beside the log. `polite_request()` returns a non-200 without stopping: check `code == 200` and the body. The process exits, releasing the lock. Skip under decision 1(b).
- [ ] Start the fetch from a detached worktree at the committed code (`WET_SCENARIO_FETCH=1`, or `listings` under decision 1(b) or no answer), in a detached terminal session that outlives the Claude session, under `caffeinate -is`, on the machine that holds the PNWNAmet cache and the fwapg database, output to `logs/241/`. Edit nothing in that worktree while it runs. Record the worktree, session name and log in `progress.md`.
- [ ] Check the first few requests: one at a time, at least 10 s apart, days accepted, the lock held. The resume block says how to tell a dead run (the request log's last row older than 30 minutes with work left), how to restart it (the same command; the cache resumes it), and when `pcic.lock/` may be removed by hand (no reader process anywhere; a renamed host reads as another's lock).
- [ ] Wait until the log shows all 408 files (hours, not days), then read `calendar` and `domain` from the 12 runs' subsets with `ncdump -h`.
- [ ] #205's Salmon Climate Impacts Portal: start at PCIC's analysis-tools page on `www.uvic.ca`; read that host's robots.txt first, and that of any `services.pacificclimate.org` path before asking for it. Where no allowed page states the claim, say it is unverified, with the date.
- [ ] Revise `research/pcic_hydrology.md` in place with what was read and its date: the four claims, the `**Verified:**` line, and "Access and robots.txt" (how `/data/` is now read, decision 1's answer). Commit.

## Phase 3: rule 4's listings (needs open decision 2)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 241 241-backlog-move-25-the-registered-scenario --batch 27` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] The fetch goes on into the listings (decision 2(b): set `pcic_pause <- 1` in the script for the listing loop only, never in the lib; 2(c): no listing run here). It takes days: the session does not wait. Commit what is done, record the run in `progress.md` with a resume block, and report that the move resumes when the listings are cached.
- [ ] On resume: every outlet of the crosswalk has a cached listing; the log holds no request before the registration and no unexplained refusal or 404 (remove `[]` files an outage wrote and fetch them again). Then remove the detached worktree and end its session.
- [ ] If `rule4()` is too slow on 48,716 listings, speed up only the reading and binding, and hold that step's result identical to the unchanged code's on 2,000 listings.

## Phase 4: score, report and write up

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 241 241-backlog-move-25-the-registered-scenario --batch 27` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] `devtools::test()`, `lintr` on the changed files and `/code-check branch` **before** the final reports, so a fix does not leave their `script commit:` stale.
- [ ] From a clean tree, run the report twice from the cache: no new log row, and the two reports equal (`cmp`). Commit `data/checks/scenario_basis_20260717.txt`.
- [ ] Rule 5 fail: the report says `DECISION TO USER`; both generations' scores go in the research file, the PR body and the build issue, and the choice is the owner's at the build's gate. Nothing is built.
- [ ] Rerun `scripts/pcic_coverage.R` (and `pcic_coverage_map.R` if the group table's md5 moves), per open decision 3. Look at the map if it changed.
- [ ] `research/pcic_scenarios.md`: rules 4 and 5 as run, "Where things stand", the Verified line, the sentence on #355 (decision 3), and if rule 5 fails the map's alt text, caption and counts table. `research/README.md`'s two rows (the hydrology one's "re-read 2026-11-25"), `CLAUDE.md`'s scenario-basis bullet and its two PCIC bullets in "Data Sources". Then grep `research/`, `CLAUDE.md` and `scripts/` for "wait on PCIC", "asked first", "not run" and "move 25" and reword what is now false.
- [ ] File the scenario build as its own issue: #4's "The build, after the checks" and "Decided at the build's own plan gate", with rules 4 and 5's results, saying it came from backlog move 25. Leave it out of `planning/backlog.md`.
- [ ] PR: a `NEWS.md` bullet and `Bump: patch`. It closes #4 and #205, and #241 with them. Under decision 1(b) neither member is finished: close none of the three, and edit #4's and #205's bodies to say what is left. Under 2(c), file the listings check as its own issue, name it in the build issue, and close #4.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Each change is proved by: the offline rerun equal to the baseline; the rule registration unmoved at
4fd260e; rule 4's dry check reproduced on the pilot's listings; stubbed tests for pacing, lock,
retry and the 404 stop; the fetch log (the pause between requests, none before the registration);
two byte-identical reports from the cache that add no log row; rule 5's parity lines unchanged.

## Open decisions

1. **How should PCIC's `/data/` be read for the Fraser check?** PCIC's robots.txt disallows that path and no answer has come from them. The check needs about 410 one-year files (about 9.5 GiB), or about 720 (16 GiB) if the second emissions pathway must be scored too.
   - (a) Recommended: by the manners you set for the other path: one request at a time at least 10 s apart, waiting when PCIC asks for less, naming wet and its repository, every request logged. Nothing is deleted; a request once made cannot be taken back.
   - (b) Make no request there until PCIC answers. The river-outlet listings check still runs and the pull request ships it; the Fraser stays undecided, claims read only there keep their September date, and both member issues stay open.
   If not answered: no request is made to `/data/`; the build runs everything else, as (b).
2. **The listings check asks PCIC once for each of 48,716 river outlets, which is about 6 days of continuous requests at your 10 s pause. Run it like that?** You chose that pause for a run of 143 requests.
   - (a) Recommended: yes. It runs unattended and picks up where it stopped; this pull request waits about 6 days, and no other PCIC read runs from this Mac meanwhile.
   - (b) Shorten the pause to 1 s for listings only. About 15 hours; PCIC gets about one request a second, small ones (the pilot asked 247 back to back with no refusal).
   - (c) Ship the Fraser check and the research file now and file the listings check as its own issue. This pull request does not wait; the province-wide scenario build stays blocked until that issue runs.
   If not answered: the build runs it at 10 s, as (a).
3. **After the checks run, the coverage report still says they have not. Rerun it here and fix its one stale line about another product (#355, not part of this move)?**
   - (a) Recommended: rerun it with the line fixed; this pull request also closes #355. The report and its map are rewritten, and the old ones stay in git.
   - (b) rerun it and leave #355 for later. The report is rewritten still carrying that stale line.
   If not answered: it is rerun with the line fixed, as (a).
