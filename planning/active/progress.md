# Progress — Backlog move 25: The registered scenario checks, and the PCIC research file re-read (#241)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `241-backlog-move-25-the-registered-scenario` off origin/main
- Scaffolded PWF baseline from issue #241 with the drafted phases
- Next: parked 2026-12-19; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#241 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `241-backlog-move-25-the-registered-scenario`,
parked 2026-12-19 by `/planning-init wet#241 park review`, branched from origin/main at 29af034.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[241-backlog-move-25-the-registered-scenario]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-241 241-backlog-move-25-the-registered-scenario and cd there
git checkout 241-backlog-move-25-the-registered-scenario   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 29af034f2a00352a1e8530187d738f6c996901e2 origin/main -- scripts/scenario_basis.R scripts/scenario_basis_lib.R scripts/channel_scale_lib.R scripts/pcic_coverage.R   # plan files that moved on main since the park
git diff --name-only 29af034f2a00352a1e8530187d738f6c996901e2 origin/main -- scripts/pcic_coverage_map.R scripts/channel_temp_compare.R scripts/wb_term_diagnose.R R/wet_pcic_fetch.R   # plan files that moved on main since the park
git diff --name-only 29af034f2a00352a1e8530187d738f6c996901e2 origin/main -- data/checks/scenario_basis_20260717.txt data/checks/pcic_coverage_20260717.txt research/pcic_hydrology.md   # plan files that moved on main since the park
git diff --name-only 29af034f2a00352a1e8530187d738f6c996901e2 origin/main -- research/pcic_scenarios.md research/pcic_coverage.png research/README.md CLAUDE.md NEWS.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-241.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/241 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-19 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-19 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #241 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:241-backlog-move-25-the-registered-scenario&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/wet/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-19

- Members check: `FREE #4`, `FREE #205`.
- Baseline, offline: only the `script commit:` and `bundle:` lines differ from the tracked report
  (`<data root>/logs/241/scenario_basis_baseline.txt`).
- Rule 4's dry check on the pilot's 247 listings reproduces `research/pcic_scenarios.md`: TaiESM1
  lacks 74 placed coast outlets under both SSPs, the other 16 runs stand, no bulk disagreement
  (`logs/241/rule4_dry_check.log`).
- One change of mechanism from the plan: the pacing sits in the replaced transport, so the
  package's own retries are paced too, and the request-log hook only logs.
- `/code-check` on the staged diff: three rounds (`review-p1-round1..3.md`), round 1 found the
  report's rule 4 table reading columns `rule4()` no longer returned, and a lock refusal logged as
  requests; rounds 2 and 3 clean.
- Also added beyond the plan: `wet.pcic_base` points at the refusing address in every mode and is
  lifted only inside the fetch block, so a missing PNWNAmet file cannot be asked for unpaced
  before the parity check.
- Offline rerun from the committed code (2c8ffde7): against the baseline only `script commit:`,
  `PCIC access:`, rule 4's `not run:` line and rule 5's `CMIP5 score:` line differ; the rules
  still resolve to 4fd260e; the tracked report restored. The baseline also differed from the
  tracked report in the `bundle:` md5 (b926997c1eeef8c37ae318434aa0ce93), a rebuilt bundle.

## Phase 2, 2026-12-19

- #205's grid: three requests to `/data/` before the fetch, one at a time at least 10 s apart,
  logged in `<data root>/logs/241/grid_probe/requests.tsv`: the `.dds`, the lat/lon values, and,
  beyond the plan, one day of RUNOFF over the whole grid to see which cells hold values (35,041
  of 182,032, the Peace, Fraser and Columbia when mapped).
- #205's portal: read from its page on `www.uvic.ca` (robots.txt read first).
- `research/pcic_hydrology.md`: grid, portal and `/data/` access revised. Calendar, domain and
  the `**Verified:**` line wait on the 12 runs' files.
- Next: start the fetch from the detached worktree `wet-241-fetch`.
- Fetch started 2026-12-19T19:34:59Z (first request 19:39:40Z, after the PNWNAmet side): detached
  worktree `wet-241-fetch` at d91df09d, tmux session `wet241_fetch`, output
  `<data root>/logs/241/fetch_run.log`, requests `<data root>/logs/169/scenario_basis_fetch.tsv`.
  It prints: RCP 4.5 360 files, RCP 8.5 check 48, other years 312 if scored, listings 48,396 of
  48,716.
- First requests: one at a time, days accepted, lock held (`owner` names the process). File
  birth and last-write times show 10.05 to 10.15 s idle before each request.
- Gridded so far (2026-12-19 21:09Z): the 360 RCP 4.5 files and the 48 of the RCP 8.5 check were
  in by 21:07Z, 88 minutes after the first request. One transfer of the 408 got no complete
  answer (status 0 at 4.2 of 15.8 MB, `ACCESS1-0_rcp45` BASEFLOW 1987, 19:57:55Z) and its retry
  40 seconds later was read. The check's verdict is that RCP 8.5 is scored too, so its other 312
  files are fetching; the listings follow.
- The 24 one-year subsets (12 runs x RUNOFF, BASEFLOW) all read `calendar` standard and `domain`
  `columbia`; "COLUMBIA+PEACE+FRASER" is in the `title`, which the 2026-09-25 notes had and the
  research file had put under the attribute. `research/pcic_hydrology.md` revised; Phase 2 done.

### The running fetch

- Command, from the worktree (tmux session `wet241_fetch`, under `caffeinate -is`):
  `env WET_SCENARIO_FETCH=1 WET_DATA_ROOT=<data root> WET_FWAPG_COMMIT=5d50cc1
  WET_PGHOST=<local fwapg> caffeinate -is Rscript scripts/scenario_basis.R >> <data
  root>/logs/241/fetch_run.log 2>&1`.
- Dead run: the request log's last row is older than 30 minutes with work left. Read the end of
  `fetch_run.log` for why, then start the same command again; the cache resumes it.
- `<data root>/channel_scale/pcic.lock/` is removed by hand only when no reader process is
  running anywhere (a renamed host reads as another's lock).
- Edit nothing in `wet-241-fetch` while it runs.

## Phase 3, 2026-12-19 (listings running)

- Members check before building: `FREE` #4 and #205.
- The last of the 312 RCP 8.5 files was read at 22:11Z. At 22:13Z the request log held 731
  rows, one of them not 200 (the transfer above, whose retry was read).
- Listings started in the same run, at decision 2(a)'s 10 s pause (`pcic_pause` unchanged):
  48,396 of 48,716 to fetch. At the pace of the first 166 they are in around 2026-12-25.
- **Rule 5 preview, not the record** (cache only, `script commit: 37daf2d4`, 22:13Z to 22:42Z;
  the tracked report was restored after): RCP 4.5 median |dQ|/Qobs 0.031, dNSE -0.009, pass;
  RCP 8.5 0.030, -0.009, pass; verdict "the Fraser builds on CMIP5 gridded". PNWNAmet's
  accumulated flow equals the pilot's at the four parity gauges. Phase 4 runs it again after
  code-check.
- A report run takes 28 minutes with rule 5 alone, so Phase 4's two runs take about an hour,
  plus rule 4's reading of the listings.
- origin/main has moved (PR #357, #307): merge it before the PR.

### When the listings are cached

- Start at Phase 3's second unchecked box: every outlet has a listing, the request log holds no
  unexplained refusal or 404. Then remove the worktree `wet-241-fetch` and end `wet241_fetch`.
- Then Phase 4, validation, `/code-check branch`, `/planning-archive`, `/gh-pr-push`. The merge
  is the owner's.

## Before the listings are in, 2026-12-19

- `rule4()`, unchanged, ran at full size in 66 s (48 s of it `listing()`): 774 cached listings
  recycled over all 48,716 outlets, read from a copy. It is not too slow, so it was not changed.
  The real run reads 48,716 distinct files, so it may be somewhat slower.
- Fixed the coverage report's GEOGLOWS line (#355) in `scripts/pcic_coverage.R`; the report is
  rerun after rules 4 and 5, which it reads.

## Phase 4 as far as it goes before the listings, 2026-12-19

- Merged origin/main. Full suite at 658fbdda: 5,717 passed, 0 failed, 0 errors, 5 skipped (the
  live snap tests, on a database behind fwapg#41). lintr: what is left on added lines is
  `object_usage` in sourced scripts and one indentation quirk on a long `c(...)`.
- `/code-check branch`, three rounds (`review-round1..3.md`), ended by enumeration of 75 report
  lines and sentences. Round 1: the report's minutes total, unshown 404s, a silent skip without
  the pilot's cache, unsaid seeded listings. Round 2: the 404 line counted requests (inside a
  round 1 fix). Round 3: two side figures on RCP 4.5 alone, two over-wide sentences. All fixed.
  Round 1's note on wording in planning files is not acted on: the owner's answer on #307
  keeps working records as they are.
- Rehearsed both reports end to end in a throwaway worktree at 658fbdda, over a scratch data
  root with 48,716 listings recycled from the cached ones (rule 4's numbers there mean
  nothing). Both ran. `scenario_basis.R` takes about 30 minutes, `pcic_coverage.R` about 1,
  and the second needs the first's report committed. Rule 5's section was identical in two
  runs. With rule 5 passing, the coverage group table's md5 did not move, so the map needs no
  redraw if the real verdicts agree.
- The write-ups after the listings (research, CLAUDE.md, NEWS) will leave the review verdict
  stale: they need a further round and a new verdict.

## Resume check, 2026-12-21 04:50Z (listings still running)

- Merged origin/main into the branch (57f7017c, clean) and pushed it. No NEWS bullet of this
  branch exists yet, so none sits under a released version.
- Fetch run alive: tmux `wet241_fetch`, worktree `wet-241-fetch` at d91df09d, last request
  2026-12-21T04:50:40Z. 11,070 of 48,716 listings cached; all 10,751 listing requests of this run
  answered 200, none 404, no empty `[]` file, gaps 10 to 11 s. The only non-200 row in the log is
  the retried gridded transfer of 2026-12-19. At the pace of 10.1 s each, the 37,646 left are in
  around 2026-12-25 (15:00Z).
- Nothing else in Phase 3 or 4 can run before then. Resume at Phase 3's "On resume" box.

## Restart after the crash, 2026-12-25 06:53Z

- The machine crashed at 2026-12-25 03:08Z and took the listing run with it. Last request logged
  03:08:05Z, answered 200.
- The cache came through whole (`logs/241/listing_cache_check_after_crash.txt`): 44,109 of 48,716
  listings, every file read to its end and parsed, no temporary file left; the 43,789 this run
  asked for are the logged ones, each its logged size. 28 are `[]`, all answered 200, and
  they are exactly the 28 outlets the crosswalk flags `no_series`: real answers, kept
  (`logs/241/listing_empty_after_crash.txt`). Nothing was dropped or fetched again.
- The 720 gridded files are in, so the run was restarted with `WET_SCENARIO_FETCH=listings` in
  place of `1`, which asks `/data/` nothing; otherwise the command under "The running fetch",
  same worktree (d91df09d), tmux session `wet241_fetch`, same logs. It appends an `exit <status>
  <time>` line to `fetch_run.log` when it ends.
- It removed the dead run's lock itself and made its first request at 06:53:05Z (200). 4,607 were
  left; at the 10.26 s each of the run's last 2,000, they are in around 2026-12-25 20:00Z
  (1:00 PM Vancouver time).
- Merged origin/main (6f82c5d1, clean). Members check: `FREE` #4, #205, #355. Full suite on the
  merge, in four parallel parts: 5,869 passed, 0 failed, 0 errors, 5 skipped (the live snap tests).
- Next: Phase 3's "On resume" box, then the two report runs, which can go side by side from two
  worktrees at one commit.

## Listings in, 2026-12-25 20:01Z

- The fetch ended by itself (`exit 0`, 20:01:11Z) and released the lock. The cache holds all 48,716
  listings, every one read whole; the log holds 49,117 requests, none 404, 429 or 503, the one not
  200 the gridded transfer retried on 2026-12-19; the 4,607 since the restart are 10 to 14 s apart
  (`logs/241/listing_cache_check_final.txt`).
- Merged origin/main (b824bbe1, clean); it moved none of the files the reports are made from. Full
  suite there, in four parts: 5,972 passed, 0 failed, 0 errors, 5 skipped (the live snap tests).
- The two report runs started at 20:03Z, side by side at b824bbe1: this worktree (tmux
  `wet241_rep1`) and `wet-241-fetch`, moved to the same commit (tmux `wet241_rep2`), logs
  `logs/241/report_1.log` and `report_2.log`, each writing `report_<k>.exit` when it ends. The
  request log's row count and md5 before them are in `logs/241/log_rows_before_reports.txt`.
  The machine's load was about 150 from other work, so they take hours, not 30 minutes.
- Written meanwhile: the fetch's totals (`research/pcic_hydrology.md`) and how `/data/` is read
  (`CLAUDE.md`). The rest of Phase 4's writing waits on the reports. Remove `wet-241-fetch` once
  its report is compared.

## Report runs still going, 2026-12-26 00:05Z

- Both runs are alive, their request log unchanged (same rows and md5). Rule 4's read of the
  48,716 listings is done in both; rule 5 is on the last two of its 12 CMIP5 runs. The report on
  disk is still the earlier committed one, so its `cmp` across the worktrees proves nothing until
  both `report_<k>.exit` files exist.
- A waiter reached its 4-hour limit (rc 124) before they ended; a second one is running.
- Next, unchanged: compare the two reports and the request log, commit the report, remove
  `wet-241-fetch`, tick Phase 3's box, then `scripts/pcic_coverage.R` and the writing.

## Reports in, rules read, written up, 2026-12-26 00:17Z

- Both report runs ended `exit 0` (00:12:55Z and 00:13:18Z). The two reports are equal by `cmp`
  (md5 `2d31bd4c878ee653a7c48ab8ae549786`), and the request log's rows and md5 did not move.
  Committed at 25177052. `wet-241-fetch` removed; its data held no log, run or built tree.
- Rule 4: 16 of 18 CMIP6 runs match the stored crosswalk; TaiESM1's two lack all 14,577 coast
  outlets. Rule 5: pass under RCP 4.5 (0.031, -0.009) and RCP 8.5 (0.030, -0.009). The preview of
  2026-12-19 agrees.
- `scripts/pcic_coverage.R` rerun: only the commit, the lines on rules 4 and 5 and the GEOGLOWS
  line moved; group table md5 still `c103317d95416f3910d6be499b8b3759`, so the map stands.
- The build is filed as #382. The research files, `CLAUDE.md` and `NEWS.md` say what ran.
- Full suite on 76158256, in four parts: 5,972 passed, 0 failed, 0 errors, 5 skipped (the live
  snap tests).
- `/code-check branch` rounds 4 to 6, one reviewer each, over the write-ups and one code comment:
  round 4 walked 123 sentences and found five, round 5 walked 68 and found two, one inside a round
  4 fix, round 6 walked 32 and found two, one inside a round 5 fix. All fixed. No value, verdict
  or report moved.
- The last fix was checked by listing from the code every place that sends a request to a PCIC
  host: `R/wet_pcic_url.R` (every gridded read), `scripts/wb_plateau_p.R`,
  `scripts/channel_scale_pilot.R` and `scripts/channel_scale_lib.R`. The access table names all four.
- Next: `/planning-archive`, `/gh-pr-push`. No merge.
