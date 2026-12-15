## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with "A guard's scope, escape hatches, and remedies" (its compression and termination paragraphs), "One fact derived twice", "The probe is broken before the world is" and "Written data outlives the fix" read closely; of the rules that stand alone, "Documentation Staleness". The other stand-alone headings and the Security and Spreadsheets sections were not read (no shape this diff uses).
- code-check-shell.md: no heading read (the diff is prose and adds no shell); 0 headings name a shape in the diff.
- code-check-r.md: no heading read (no R in the diff).
- code-check-spatial.md: no heading read (no spatial code in the diff).

## The mechanism

Round 2's finding came from a summary sentence that restated a fact `planning/backlog.md` already held (which upload two singles wait on), written from memory of the file and never re-read against it. The same thing can happen to any sentence in the added text that restates a fact held elsewhere: a move's wait, a state, a count, a date, a merge, a commit or a claim. So this round lists those sentences and checks each against its source: `planning/backlog.md` as a whole, the parser (`list`, `next`, `free`, `lanes`), the research check, GitHub (issues #242, #280, #305, #309, #311, #312 and #313; PRs #250, #290, #304, #306 and #310; the archive repository's open issues and pull requests) and git (`origin/main`, the blame dates, the branch's commits, the remote heads).

## Enumeration: size and outcome

There are about 95 restated facts across the added text: the `**Verified:**` paragraph (12), move 43's Moves row and batch 49's `## Order` row (9 cells), the batch 49 section (9), `task_plan.md` (about 30, the umbrella body included), `findings.md` (about 14), `progress.md` (about 10), `review-plan.md` (about 6, besides what it says it probed), and the review files from rounds 1 and 2 (about 15). Three do not hold (below). Every other one holds, including these:

- Counts and placement. There are 18 members: 15 in the open batches' rows, plus #244, #258 and #265, which batch 46 closes. There are 11 umbrellas in the frozen set and 20 singles. 49 + #311 = 50. The research check flags 8 files. 6 of them are flagged for words alone, each verified 2026-11-27 or later. `station_water_temperature.md` is flagged for words and age at 3,017 words; `wc -w` gives 3,364. There are 26 `CLASH` lines, identical to `origin/main`'s, and move 43 is `FREE` against all 11 other open moves. `next` names #242. `free` names #242 and #313.
- Waits. Move 26 waits only on 17, which is done, and its lane clashes with nothing. Moves 33, 37, 40 and 41 wait on 34. Move 38 waits on 37. Move 34 is waiting on move 28's upload, and so are #263 and #44 (Singles). Move 42 waits on both tree uploads. #249 and #283 wait on the catchment upload and the air upload respectively. PR #290 is held until both uploads (backlog lines 832 and 1074). Moves 24 and 25 carry "mid-December 2026 with none (the owner, 2026-11-25)".
- Files. No open batch touches `research/station_water_temperature.md`. Batches 21, 22 and 35 do, and all three are ticked. Open batches 38, 40, 44, 45, 46, 47 and 48 touch `CLAUDE.md`, and 39, 44, 45 and 46 touch `research/README.md`, so "open moves edit the first two" holds. The research file's header dates the four named sections 2026-10-06. Its section names match. Its line 9 and `CLAUDE.md:99` carry the 306-station figure, and `CLAUDE.md` dates it 2026-10-03.
- Git. The two reports were last written at 488c62a9 and 72daec00, both 2026-10-06. The reader's last two commits are #224, move 20's ordered read (batch 22), and #269, move 31's clock table. 14b698e1 is an ancestor of `origin/main`, and the only remote head for move 26 is that branch. The archive of move 26 plans batch 30 as "a second PR from main". 15599be2 carries `planning/backlog.md` (with `progress.md` and `task_plan.md`), and 364b5db9 carries the four plan files. The applied text equals the draft in `findings.md` apart from `#9043` → `#313`.
- GitHub. #309 was filed 2026-12-11T23:13Z by the 2026-12-07 sweep (#305). #309's body names #113 for the duckdb note and #215 for the logger rows, and has no comments. #312 was filed 2026-12-14T00:12Z and #313 at 02:43Z. #242's claim comment named the branch, and the release comment is dated 02:44Z. PR #250 merged 2026-11-28T01:46Z and is the only PR from that branch. PR #290 is open. #280 and #311 carry `in-flight`. The archive repository (public) has four open issues, two of them the sync deletion and the changed provisional flows, and one open PR, a conventions sync.

One attribution was not settled: "the owner's decision of 2026-11-18" (`task_plan.md:16`). The note of that date that the sweep's procedure keeps says only that an auto-approved plan passes without the owner; the rule that a sweep plan is always the owner's is cited there to another issue, not to that date. It does not read as false, so it is not reported.

## Findings

- **[severity: fragile]** planning/backlog.md:137, planning/active/task_plan.md:38, planning/active/findings.md:19 (and its draft copy at findings.md:106) say nothing merged since the last pass's go except that pass's own PR #310. That is false. PR #306 merged 2026-12-11T23:16Z, after the last pass's go. The last pass re-listed at the go on 2026-12-11 and recorded "PR #306 then merged during this pass's review" (backlog.md:122-123). The pass did record that merge in its own paragraph, so no placement is wrong. The sentence takes "the go" as the boundary when the boundary it means is the end of that pass's review. Round 1 saw the merge (review-round1.md:16, "absorbed by that pass's review") and left the sentence as written. Fix: write "since the last pass's review", or "nothing the last pass did not record".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/review-round2.md:11 says the `## Order` row's `likely` "matches the three other rows that use it". Only two other rows carry `likely`: batch 14 (line 225) and batch 34 (line 245). Run `grep -c '| likely |' planning/backlog.md` and it prints 3, row 49 included. The verdict stands, since `likely` is a value already in use; only the count in that sentence is wrong.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** Two commit dates are given in the committer's local zone, though the repo's rule is that stored artifacts are dated in UTC:
  - `R/wet_temp_daily.R` "last changed on 2026-12-04" (backlog.md:133-134, task_plan.md:53, findings.md:21). In UTC, 81c639c0 is 2026-12-05T02:57Z.
  - 14b698e1 "(2026-11-27)" (task_plan.md:22, findings.md:26). In UTC it is 2026-11-28T00:49Z.

  Both sit beside "PR #250 merged on 2026-11-28", which is UTC (01:46Z), so one sentence mixes the two zones. The tip reads as a day older than the merge, when it is 57 minutes older. No decision changes: the ancestry, the order and the release all hold either way.
  - **Rule:** none

index, diff and changed files read from file
