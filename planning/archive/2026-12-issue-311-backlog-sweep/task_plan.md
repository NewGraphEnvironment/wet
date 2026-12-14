# Task: Backlog sweep 2026-12-12 (#311)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be
started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (steps 0 to 4, run in the plan session); the
owner's yes to it is the go, and the build writes `planning/backlog.md`, files the one umbrella, and opens one pull
request that closes this issue when it merges.

Sweep: 1 moves, 1 batches, 0 closures, 50/50 placed

## Decided at the gate

- Started for the coordinator's plan gate, as `/planning-init 311 park review`, with no plan gate in this pane; that
  gate never passes a sweep plan, so the owner's yes is the go (the owner's decision of 2026-11-18, and the sweep's own
  rule).
- One new move (43, batch 49) for the one unplaced issue, #309: no open move edits its file, so it does not fold into
  one (the sweep's rule: an issue joins the open move whose batches touch its files, else a new move).
- Move 43's model is `sonnet`: a research file re-read against the reader and its reports, the rubric's "doc and
  convention edits" clause; its `headless` cell is `likely`, since its gate holds nothing for the owner.
- Move 26's stranded claim on #242 is released by the build (a mechanism decision): the claim comment names
  `242-backlog-move-26-a-newer-provincial-pin-h`, whose tip (14b698e1, 2026-11-28) is an ancestor of `main` and from
  which no pull request is open; its first pull request (PR #250) merged on 2026-11-28 and batch 30 has no branch yet.
  The archived plan of that move says batch 30 is built in a second pull request from `main`, so a new branch: the
  claim holds nothing. Without the release, the dispatch reads move 26, the only move free by the file's order, as in
  flight. The build re-reads the claim and the branch before it releases, and releases nothing if either moved. The
  release takes effect at once, before this pass's pull request merges, which move 26 does not need. The merged branch
  stays on origin (deleting it is not the sweep's), and the coordinator's ledger marks move 26 done since its first
  pull request merged, so the coordinator may not track a second dispatch of it: a session started by hand can.
- The Plan review (2026-12-13, `review-plan.md`) raised no blocker and no owner fork. It added the two scripts to
  batch 49's Touches, named the files the batch leaves alone, made the placeholder's replacement total, named the claim
  release's mechanism and proof, moved the count to 50/50, and dropped the promise of a coordinator dispatch of move 26.

## The report

### Proposed closures

None. Since the last pass's go (2026-12-11) only PR #306, which that pass records, and its own pull request (PR #310) merged; every single and move
stands as it placed them, and no open issue's "if we never do" line reads as nothing today.

### Moves and batches

One new move:

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| 43 | new | 49: the station water temperature file re-read (1 issue) | open | R | — | sonnet |

**Batch 49, the station water temperature file re-read** (#309). Members: #309. Gate: none for the owner; whether the
coverage report or the day-boundary report reruns is the plan's to decide and record. Why here: one research file re-read
against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's `canonical/Parameter=5/`; no open move edits
`research/station_water_temperature.md`, so it shares no cost with one. Its premise holds at 27dab75: the file's header
dates its first four sections 2026-10-06, `R/wet_temp_daily.R` last changed on 2026-12-05 (move 20's ordered read, move
31's clock table), and both reports it cites (`data/checks/temp_coverage_report.txt`,
`data/checks/temp_day_boundary_report.txt`) were last written on 2026-10-06. Model: `sonnet`, by the rubric's doc-edit
clause. `headless`: likely. `CLAUDE.md` (which repeats the archive's 2026-10-03 station count) and the file's row in
`research/README.md` are left, and the reader's code is read, not edited: open moves edit the first two, so a change any
of them needs is filed as its own issue naming move 43, and move 43 stays free.

**Touches:** `research/station_water_temperature.md`, `scripts/temp_coverage.R`, `scripts/temp_day_boundary.R`,
`data/checks/temp_coverage_report.txt`, `data/checks/temp_day_boundary_report.txt` (the two scripts and their reports
only where the plan reruns them)

No existing row changes: no `waits on` cell, no model cell and no Touches line moves.

### Ranked top three

1. **Move 26 (#242), once its stranded claim is released.** It is the first move not ticked and not waiting, its one
   wait (move 17) is done, and its lane clashes with no open move. Its claim names a branch merged on 2026-11-28, so
   no dispatch starts it today; the build releases the claim, and a session started by hand can take it (the
   coordinator's ledger marks the move done since its first pull request).
2. **Move 43 (#309, new).** Free against every open move; a re-read with no owner gate.
3. **The owner's uploads, the hub the rest waits on.** Move 34 and the singles #263 and #44 wait on the upload of move 28's
   publish BUILD, and moves 33, 37, 40 and 41 wait on move 34 (38 through 37); move 42 and the singles #249 and #283 wait
   on the catchment and air trees' uploads. No move can start them. Moves 24 and 25 wait on PCIC's answer "or mid-December 2026 with none"
   (the owner, 2026-11-25); that date is days away, and their waiting note is cleared by hand.

No recurrence promotes anything: no open issue names a failure seen again since the last pass.

### The lanes the pass makes

`lanes` over the draft prints `FREE` for move 43 against every open move (23, 24, 25, 26, 33, 34, 37, 38, 40, 41,
42) and no `LANES-NEW` line: 26 clashes, as in the current file, and no `UNKNOWN`. No existing row's `waits on`
changes, and no older Touches line is narrowed.

### Research issues

None. The research check flags the eight files the last pass found, each settled there: `station_water_temperature.md`
by words and age (#309, placed here), `runoff_prior_art.md` by age (#265, batch 46), and six by words alone, each
organised by topic and verified since 2026-11-27.

### The umbrella, as the build files it

Title: `Backlog move 43: The station water temperature file re-read`

```markdown
**If we do it:** the station water temperature research file says once what the reader does today, each section dated when it was last read against the code. **If we never do:** its first four sections keep a date from before the read became ordered and two logger series joined the reader, and a reader cannot tell which of their statements still hold.

Order: `planning/backlog.md`, move 43. Run `/planning-init <this issue>`: one phase, one PR. It waits on no move: no open move edits the file it rewrites.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 43, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 49: the station water temperature file re-read

**Why here:** one research file re-read against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's `canonical/Parameter=5/` as they stand; no open move edits `research/station_water_temperature.md`, so it shares no cost with one. Its first four sections ("The archive", "Junk readings and the `valid` range", "Days", "Baseline") are dated 2026-10-06, and the reader last changed on 2026-12-05. The duckdb note is #113's and the logger rows #215's, and this batch leaves both. Filed by the backlog pass of 2026-12-07.

**Touches:** `research/station_water_temperature.md`, `scripts/temp_coverage.R`, `scripts/temp_day_boundary.R`, `data/checks/temp_coverage_report.txt`, `data/checks/temp_day_boundary_report.txt` (the two scripts and their reports only where the plan reruns them)

**Left alone:** `CLAUDE.md` (its archive figures are dated 2026-10-03) and the file's row in `research/README.md`, which open moves edit, and the reader's code (`R/wet_temp_daily.R`, `R/wet_window_stats.R`), which is read, not edited: a change any of them needs is filed as its own issue naming move 43.

**Decided at the gate:** nothing for the owner; whether the coverage report or the day-boundary report reruns is the plan's to decide, recorded with its reason.

| issue | title |
|---|---|
| #309 | Consolidate and re-verify research/station_water_temperature.md: the archive, junk readings, days and the baseline |
```

### Placed count

The frozen set is 50 open issues (in `findings.md`). Placed after this pass: 49. Of those, 18 are members of open
moves' batches (#309 placed by this pass; #244, #258 and #265, batch 33's, are carried by batch 46), 11 are the open moves'
umbrellas, and 20 are singles. None is closed, transferred or on a track. #311, this sweep's own issue, is named only on
the `**Verified:**` line and counted placed, as every earlier pass counted its own. None is newly left open in a ticked
batch.

public repo: the file and the umbrella body will be scanned before writing

## Phase 1: Write the pass (sweep steps 0, 5 and 6)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] Step 5: re-list against the frozen set (apply each `GO-CLOSED`, leave each `GO-NEW` for the next pass, name each
  `GO-MERGED`), then write the pass into `planning/backlog.md` from the reviewed draft: the `**Verified:**` block, move
  43's row with a placeholder umbrella, batch 49's `## Order` row and section; run the coverage check with
  `SWEEP_ISSUE=311`
- [x] Step 6: draft the umbrella body to `$GD/umbrella_43.md` after the go stamp, `UMBRELLAS=1`, and run the public scan
  over `planning/backlog.md` and the draft, and over `planning/active/task_plan.md` and `findings.md` before the push; a body the scan makes rewrite goes under `## Open decisions` for the owner
  to read again, unfiled

## Phase 2: File the umbrella and settle the claims (sweep step 7)

- [x] File the umbrella with the title and body above (`--body-file`), changed only where the go changed them; write
  its number in place of the placeholder `#9043` in all three places (the Moves row, the `## Order` row's tracking cell,
  batch 49's carry line), then `command grep -c '#9043' planning/backlog.md` prints 0
- [x] The tick check on a copy, then `lanes` over the file: move 43 `FREE` against every open move, lane `R`, `waits
  on` —; then the model check
- [x] Release #242's stranded claim, after re-reading it: only if `gh_claim_get "$NWO" 242` still names
  `242-backlog-move-26-a-newer-provincial-pin-h`, that branch's tip is still an ancestor of `origin/main`, and no pull
  request is open from it, run `gh_claim_release "$NWO" 242` (it removes the `in-flight` label), then `gh_claim_get
  "$NWO" 242` prints nothing; comment on #242 in one line why (its branch merged in PR #250, and batch 30 starts on a
  new branch). Otherwise leave it and say so in the report
- [x] No closure to comment

## Phase 3: Commit, review, archive, pull request (sweep step 8)

- [x] Step 8 on this branch, never the default branch: `prwaits` and `unwait`, then commit `planning/backlog.md` alone
  ("Backlog pass: 1 move, 1 batch, 0 closures (#311)"); no answer ledger in this repo
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #311` outside any code span

## Owed at the end (reported, done after merge)

- [x] Once #242's claim is released, `backlog_moves.sh free` names move 26 as free to start by hand (the coordinator's
  ledger marks it done since its first pull request, so it may not track a second dispatch); the report says which.

## Validation

- [x] Tests pass (no code changes; the coverage, tick, lanes and model checks are this pass's tests)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check places all 50 frozen issues bar #311; the tick check ticks every open move
on a copy, move 43 included; `lanes` prints move 43 `FREE` against every open move and the same 26 clashes as before;
the public scan reads the file and the umbrella body clean; `command grep -c '#9043' planning/backlog.md` prints 0;
`gh_claim_get "$NWO" 242` prints nothing after the release; the umbrella's members table names #309 under `## Batch
49`, which `members_check.sh` reads.
