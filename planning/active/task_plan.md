# Task: Backlog sweep 2026-12-03 (#275)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (`/backlog-sweep` steps 0 to 4); the owner's yes to it is the go, and the build writes the file, files the umbrella, edits two umbrella bodies and opens one PR that closes this issue.

Sweep: 1 moves, 1 batches, 0 closures, 45/45 placed

## Decided at the gate

No plan gate ran in this pane: this session was dispatched by the coordinator (`GATE=coordinator`), so the report waits for the owner at the coordinator's plan gate, which never passes a sweep plan on its own. The placements below are this session's, made by the sweep's rules (an issue joins the open move whose batches touch its files; an issue filed by a move joins a move other than that one):

- **#276 folds into batch 36 (move 31), not a batch of its own.** It edits the same baseline scripts, reports and research files as #253, and both need the same frame, recovery rerun and scoring on the fits move 20 changes: two batches never share a file. Filed by move 20, so it cannot join move 20.
- **#277 folds into batch 30 (move 26).** Batch 30's #227 edits `tests/testthat/test-wet_station_daily.R`, the one file #277 edits, and extends the record that file's live test reads (#227 joins HYDAT to the provincial station; #277's test reads HYDAT, then provisional, then real-time). #277 was found during move 20 but not split from it, so move 26 is open to it.
- **#274 gets a new move 33 (batch 38), waiting on move 32.** Filed by move 32, so it cannot join it; no other open move touches the loader. It needs move 32's dataset and example tree, which `lanes` cannot see (move 32's Touches line names the new files in words), so the edge is written by hand.
- **No research issue.** Of the six files the research check flags, `runoff_prior_art.md` (age) is #265's in batch 33, and the other five are flagged by words alone and were consolidated or are held to their lines by a check script (the last pass's reasoning). `water_balance_method.md` is still 13,544 words, 4.5 times the check's limit, after move 12 consolidated and verified it on 2026-12-03; filing a consolidation issue a day after that one is the sweep's call against the flag, and the owner can overrule it.
- **`CLAUDE.md` stays out of batch 38's Touches line, named in words.** Batch 38 corrects one sentence there, but listing it would make a `lanes` clash with move 29 (batch 33 lists it) and hold a small loader change behind GEOGLOWS. Most moves edit `CLAUDE.md` without listing it (move 20's PR does), and a conflict there is settled at the merge.
- **Upload order goes into the batch gates, not `waits on`.** Batches 36 and 38 edit files move 32's catchment build guards (`trait_code_files` on its branch), and a merge before that tree's upload refuses the upload. `waits on` means a merge, and move 32 may merge with the upload owed, so the choice (land after the upload, or rerun the build) is each batch's gate.
- **No closure.** Every ask of every open issue was either placed by an earlier pass and unchanged since 2026-12-02, or belongs to the three new issues, each still open on the tree at 7af3553.

## The report

### Proposed closures

None. Move 20's three members (#224, #222, #247) close with its open pull request (PR #278), not here.

### The moves and their batches

| move | umbrella | change | model | rubric clause |
|---|---|---|---|---|
| 26 | #242 | batch 30 gains #277 (2 issues) | opus (unchanged) | multi-file code with real design choices, decided by #227 |
| 31 | #269 | batch 36 gains #276, renamed "the baseline rerun on the screened fill, and on the logger pool" (3 issues) | fable then opus (unchanged) | a registered rule planned before a routine rerun |
| 33 | new | batch 38: the catchment traits in Postgres, #274 (1 issue); open, lane O, waits on 32 | opus | multi-file code with a stored-data choice (the table's name and key) |

- **Batch 30** (move 26): #227 and #277, renamed "a HYDAT gauge continued by the provincial station at its site, and the live chaining test". Gate unchanged (the owner's, settled 2026-11-26 in #242's body); #277 adds none: assert the chaining property, skip the real-time expectation (and its `max(d$date)` expectation) with a reason when the feed holds nothing past the archive, and test on stand-in sources offline that a repeated or skipped day still fails. Headless: —. The test reads 08EE013, Buck Creek (#277's body named 08EE004 until Phase 2 corrected it).
- **Batch 36** (move 31): #276 and #253. Gate gains three lines: the gauge pool rescored under the baseline's rule as registered (#276), or under a dated Amendment 3 since the truth years come from another archive, before the logger pool's rule is written; #276 shipped first, ahead of batch 35's hand fetch (it reads no logger series), or with it; landing after the catchment tree's upload or rerunning its BUILD. Touches gains `scripts/temp_baseline_recover.R`, `scripts/temp_fill_parity.R`, `scripts/temperature_bayesian_alignment_check.R`, `tests/testthat/test-temp_baseline_lib.R`, `data/checks/temp_fill_skeena_parity.txt` and, in words, the alignment check's new dated log. Headless: —. #276 runs on the machine holding #213's cut bundle and the validation's pinned caches.
- **Batch 38** (move 33): #274. The table is `catchment.fwa_v1_segment_traits` (`wet_dataset_table()` derives it), its load record `catchment.wet_load`. Gate (stored data, the owner's): the table's key; whether it lands after both the air and the catchment trees' uploads or reruns both builds (`R/wet_db_load.R` and `R/wet_catalog.R` are in the air build's code list, and all three in the catchment build's; the air tree is built and not uploaded: `data/checks/air_publish_2025.txt` cannot read its live manifest). Touches: `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_traits.R` (move 32's refusal test flips), `man/wet_db_load.Rd`. Headless: —. All three loader files are on `scripts/discharge_publish_own.R`'s exclusions, so it rebuilds no segment table and does not wait on move 28.
- **Batch 37** (move 32, prose only): its Touches words no longer claim the loader, which is #274's.
- **Batch 25** (move 23, prose only): it now names #276 as part of move 31, which it already waits on.

### Ranked top three

No recurrence among the open issues: #277's failure is recorded once (2026-12-04).

1. **Move 31, once move 20's PR #278 merges, with #276 shipped first.** #276 is what lets `scripts/temp_baseline.R` score again, and move 23's kriging is scored through the same path. It reads no logger series, so it need not wait on batch 35's hand fetch, but it should land after the catchment tree's upload (its gate).
2. **Move 26's batch 30.** The live chaining test fails on noise until #277 lands, so a real chaining fault in #227's join would read the same. Its claim still names the branch of its first PR (PR #250, merged 2026-11-28); batch 30 has no branch yet, so the claim needs releasing before it is dispatched (the owner's or the coordinator's call; this sweep changes no claim).
3. **Move 33, after move 32.** Small, but its landing order against the air tree's upload needs the owner's word first.

Moves 20, 28 and 32 are in flight. Move 20's PR #278 edits `R/wet_temp_fill.R`, which move 32's catchment build guards, so that build should run after #278 merges, or its upload is refused. The PR also edits `research/temperature_network_model.md` and `CLAUDE.md`, both of which move 32 edits, and batch 22's Touches line lists neither, so `lanes` cannot see it.

### The lanes the pass makes

`lanes` over the draft (`planning/active/backlog_draft.md`) prints no new CLASH or UNKNOWN. By `lanes`, move 33 is FREE against every move, 32 included (move 32's new files are named in words). Its `waits on 32` is the prerequisite edge, written by hand. The upload-guard edges (batches 36 and 38 against move 32's catchment build) are read by a build, not edited, so `lanes` cannot see them either; they sit in the batch gates. No existing row's `waits on` changes, and no older Touches line is narrowed by a clash. Batch 37's words are corrected; `lanes` does not read them.

### Research issues

None (see "Decided at the gate").

### Umbrella to file

Title: **Backlog move 33: The catchment traits in Postgres**, filed as #280. Body: `planning/active/umbrella_33.md`, as filed.

### Umbrella bodies to edit

Each edit adds the member to its batch's table, so `members_check.sh --batch` re-checks it before that batch is built.

- **#242, batch 30:** rename the heading to `## Batch 30: a HYDAT gauge continued by the provincial station at its site, and the live chaining test`; append to its **Why here:** line ` The live test of the HYDAT, provisional and real-time chain (Buck Creek, 08EE013), in the same test file, also stops failing on a day ECCC's real-time feed holds nothing past the provisional archive, with an offline test on stand-in sources that still fails when a source repeats or skips days (#277).`; add the row `| #277 | Live Buck Creek test fails when real-time adds nothing past the provisional archive |` to batch 30's table.
- **#269, batch 36:** rename the heading to `## Batch 36: the baseline rerun on the screened fill, and on the logger pool`; open its **Why here:** with `#276 reruns the baseline's frame, recovery and scores, and the Skeena comparison, on the fill move 20 ships, pointing the baseline scripts and scripts/temp_fill_parity.R at the validation's pinned caches; until then scripts/temp_baseline.R refuses to score. It reads no logger series, so it can ship first, ahead of batch 35's hand fetch. The scripts it edits and the frame it rebuilds are what move 32's catchment build reads and guards.` (paths in backticks); add `scripts/temp_baseline_recover.R`, `scripts/temp_fill_parity.R`, `scripts/temperature_bayesian_alignment_check.R`, `tests/testthat/test-temp_baseline_lib.R`, `data/checks/temp_fill_skeena_parity.txt` and, in words, the alignment check's new dated log to its **Touches:**; put `the gauge pool rescored under the rule as registered (#276), or under a dated Amendment 3, before the logger pool's rule is written; #276 shipped first or with batch 35 (batch 35 first if R/wet_temp_daily.R joins the recovery's code list); landing after the catchment tree's upload or rerunning its BUILD;` first in its **Decided at the gate:** (the path in backticks); add the row `| #276 | Rerun the whole-station temperature baseline and the Skeena comparison on the screened fill |` above #253's.

### Member bodies to correct

- **#274:** its "Done when" calls `wet_db_load(conn, "catchment/...", groups = ...)` and says a second load is a no-op. Rewrite it to `wet_db_load(conn, catalog, "catchment/fwa/v1/segment_traits", groups = ...)`, and say that a second load of the same parts replaces them, leaving the row count and `catchment.wet_load`'s rows unchanged. Its "Proposed approach" says `discharge.wet_load`; the record is `catchment.wet_load`.
- **#277:** it names 08EE004; the test reads 08EE013 (Buck Creek). Add the `max(d$date)` expectation at line 293 to the problem, and add the offline stand-in test to "Done when".

### Placed count

Frozen set: 45 open issues. 19 in batches of open moves (20: #224, #222, #247; 23: #223; 24: #219; 25: #4, #205; 26: #227, #277; 28: #263, #44; 29: #244, #258, #265; 31: #251, #253, #276; 32: #249; 33: #274), 9 umbrellas of open moves (#236, #239, #240, #241, #242, #266, #267, #269, #270), 16 singles (#14, #67, #76, #111, #113, #118, #124, #137, #140, #214, #215, #217, #232, #245, #246, #252), 0 closed, 0 transferred, 0 on a track, and #275, this sweep, named on its `**Verified:**` line. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5: the re-list against the frozen set, each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` applied as that step says (move 20's PR #278 may have merged by then: its members leave batch 22 only as closures, and a ticked move 20 is `/gh-pr-merge`'s, not this pass's); then `planning/backlog.md` written from `planning/active/backlog_draft.md`, with `#9001` left as the stand-in until step 7; the coverage check with `SWEEP_ISSUE=275`
- [x] `/backlog-sweep` step 6: copy `planning/active/umbrella_33.md` to `$GD/umbrella_33.md` after the go stamp, `UMBRELLAS=1`; scan `planning/backlog.md`, that draft, and the four body edits above (each written to a scratch file and scanned with `public_leak_scan`)

## Phase 2: File and edit

- [x] Step 7: file move 33's umbrella (title above, body from the scanned draft, `--body-file`), then replace `#9001` with its number in the Moves row, the `## Order` row and batch 38's carry line
- [x] Edit #242's and #269's bodies as "Umbrella bodies to edit" says (`gh issue view N --json body -q .body` into a file, revise, `gh issue edit N --body-file`), then read each back and run `members_check.sh --list --repo NewGraphEnvironment/wet` on it: #277 under batch 30, #276 under batch 36
- [x] The tick check on a copy, `lanes` on the file (expect move 33 FREE against all, lane O, `waits on` 32), and the model check (expect no word outside the rubric)
- [x] Correct #274's and #277's bodies as "Member bodies to correct" says (same route, each text scanned with `public_leak_scan` first)
- [x] No closure comments: the report proposes none
- [x] Step 8 on this branch: `prwaits`/`unwait` for any merged PR the file waits on; commit `planning/backlog.md` alone (`Backlog pass: 1 move, 1 batch, 0 closures`); never the default branch
- [x] Remove `planning/active/backlog_draft.md` and `planning/active/umbrella_33.md` in that commit or the next: the file and the issue are their record

## Phase 3: Close out

- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #275` outside any code span (no other closure)

## Validation

- [x] Tests pass (no code changes; `planning/` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check places all 45 frozen issues (#275 exempt); `backlog_moves.sh tick` on a copy ticks every open move cleanly; `lanes` prints no CLASH the report did not name; `members_check.sh --list` on #242, #269 and the new umbrella lists each new member under its batch; the public-text scan is clean on the file and every body.
