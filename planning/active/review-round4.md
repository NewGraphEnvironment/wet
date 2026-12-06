# Code-check round 4 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows skipped. No heading under "Rules that stand alone" names a tool, shape or pattern this diff uses beyond those (the diff is planning prose only).
- code-check-shell.md: five headings read: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" and "A list read page by page repeats an item when the list grows between pages". The review reads diffs, branches, issue bodies, edit histories and lists through git and `gh`. Every other heading not read: each names a tool the diff does not use.
- code-check-r.md: no heading read. The diff holds no R.
- code-check-spatial.md: no heading read. The diff holds no spatial code.

## Mechanism

The mechanism is round 3's. The pass read the state of other moves once and wrote each changed fact only where it was editing at that moment. Copies elsewhere then drifted from the row, and the row drifted from the live world.

This round rebuilt the set by construction:

- (a) every sentence of `planning/backlog.md` this branch wrote or changed that states another move's, issue's or PR's state, order or files, from `git diff d722b77e...HEAD`;
- (b) every copy of a changed fact, in the file and in every umbrella and member body of an open move;
- (c) every body the pass filed or edited, read against its `userContentEdits` history;
- (d) the live world at 2026-12-06T18:40Z: `git fetch` (rc 0, origin/main still d722b77e), open PRs, `in-flight` labels, the issues opened or closed since the frozen set, and the branches of the moves in flight.

Round 3's fixes were re-read in particular: three backlog sentences and five body edits made at 18:37–18:42Z.

## Enumeration (98 members)

**(a) Sentences in `planning/backlog.md` (45):** the same 45 as round 3, plus the two lines round 3 added.

- **The Verified paragraph, lines 89–113 (11 claims):** the ten round 3 listed hold. The new 11th claim is "move 29 went in flight with two pull requests, the first editing none of the files its new waits are for, so those waits govern the second". It holds against move 29's branch (origin 9e2f4155): the branch edits `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_rule.R`, its test and `planning/active/` only. Its plan puts Phase 2 (`CLAUDE.md`) and Phases 5–7 (the bundle read, `research/README.md`) in the second pull request.
  - Claim 10, "the three files that pull request also edits", is part of FINDING 3.
- **Moves rows 23–25, 29 and 33–39 (11):**
  - `list`, `free`, `next` and `unplaced` read the file. `unplaced` reports #286 alone, of the 49 open issues.
  - `lanes` prints the same 20 CLASH pairs as round 3, each ordered by a direct wait or through move 37 (34–38), and no UNKNOWN.
  - A tick of #267 on a copy works.
  - All 11 hold.
- **Order rows 39–45 (7):** each carrier matches its batch header and Moves row. All hold.
- **Batch prose (21):** batch 25 (lines 578–580), batch 26 (line 593, round 3's fix), batch 27's gate, batch 33 (lines 700–704, round 3's fix), the batch 38 Touches note (line 796), batches 39–45, the singles #263/#44 and #249, and the closed list (#270, #266, #269, #251).
  - Batch 33's new sentence holds. It scopes move 34's wait to the second pull request too ("the second filed as its own issue for after move 34").
  - The batch 38 note is FINDING 3.
  - Every other member holds.

**(b) Copies of a changed fact (41):** round 3's 37, plus four new ones.

- **Move 24's waits, 3 copies:** batch 26, batch 40 and #240. All hold since round 3's fix.
- **Move 25's waits, 3 copies:** batch 27, batch 40 and #241. All hold.
- **Move 29's waits, 4 copies:**
  - batch 33: holds.
  - #291 ("29 (its second pull request)"): holds.
  - #293: holds.
  - #267: **stale for move 34**, FINDING 1.
- **Move 33's waits, 4 copies:** batch 38's note, #291 and #293 hold. #280 is restored on the owner's decision (accepted).
- **Waiter lists in #291 and #293:**
  - #293's list (29, 33, 34, 37, 38) equals the rows that name 36.
  - #291's list (24, 25, 29, 33, 37, 38) equals the rows that name 34, plus 38 through 37.
  - Both hold.
- **Move 23's waits, 4 copies:** batch 25, batch 44, #239 and #294. All hold.
- **Moves 37's and 38's waits, 4 copies:** batch 44, batch 45, #294 and #295. All hold.
- **Batch 41's carrier, 6 copies:** all hold. #283 has no comment since the frozen set.
- **The carriers of #276 and #253, now 8 copies:**
  - batch 36's header and Order row 36 (round 3: history), batch 44, batch 45, #294 and #295 hold.
  - New this round: #276's and #253's own `## Plan` prefaces, and batch 36's line 747. All three say "each naming move 31". FINDING 2.
- **#263, #44 and #249 as singles:** hold.
- **New this round, PR #290's full file list against batch 38's Touches and batch 43's (1):** FINDING 3.

**(c) Bodies filed or edited, against their edit history (9):**

- **#240 and #241:** the only revisions are filing (2026-11-26) and round 3's fix (18:37:39Z, 18:37:40Z). Each fix changed the Order sentence alone. Nothing removed.
- **#267:**
  - Revisions: 19:47:02Z (the pass), 09:14:52Z (move 29's plan session, `## Decisions`), 17:18:52Z (the pass) and 18:37:38Z (round 3).
  - Each pass edit changed only the Order paragraph's last sentence, and `## Decisions` is intact.
  - Nothing removed. The fix itself is FINDING 1.
- **#291 and #293:** edited by the pass only (filing, 17:18Z, 18:37Z). Nothing removed.
- **#280:** unchanged since its 17:27:35Z restore to the 17:33:51Z (2026-12-05) revision. Holds.
- **#239:** unchanged since 17:18:49Z. Holds.
- **#292, #294, #295 and #296:** never edited. Hold.

**(d) The live world (3):**

- **Open PRs:** #290 alone, head 016ca3b3, unchanged since 09:22Z.
- **`in-flight` labels:** #242, #267, #280 and #286.
  - #242's claim dates from 2026-11-26 and names a branch merged into main (task_plan.md:56 says so). The others are as the text says.
- **Issues:**
  - Opened since the frozen set: #291–#296 only, all the pass's.
  - Closed since: #251, #266, #269 and #270, all in the closed list.
  - Member comments since 2026-12-04T20Z: none.

## Findings

- **[severity: fragile]** #267's Order paragraph: "It also waits on move 34, ..."
  - **What is wrong.** Round 3's fix rewrote this paragraph to say that the second pull request waits on moves 36, 37 and 38 "as well", and that "the first edits neither". It left the wait on move 34 stated for the whole move.
    - Decision 3 in the same body says "two PRs, the first starting now".
    - Move 29's branch has already committed the first pull request's registration (02ff91b1 through 9e2f4155), with move 34 open and waiting on the owner's upload.
  - **The other three copies scope the wait to the second pull request:**
    - batch 33 at `planning/backlog.md:701-702` ("the second filed as its own issue for after move 34");
    - the Verified paragraph at lines 112–113 ("its new waits ... govern the second");
    - #291 ("29 (its second pull request)").
  - **Why it matters.** The umbrella body still contradicts its own `## Decisions`, which is round 3's finding 1, left in place for one of the four new waits. A session resuming move 29 from #267 reads that the move as a whole waits on move 34.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #276's and #253's `## Plan` prefaces ("three pull requests ... then #276's, then #253's, each naming move 31"); `planning/backlog.md:747` (batch 36: "then #276 and #253, each its own pull request naming move 31").
  - **What is wrong.** This branch moved both members to moves 37 (#294) and 38 (#295). Batches 44 and 45, and #294 and #295, say the session builds from the plan in the member's body. That plan still says its pull request names move 31.
  - **Why it matters.**
    - Neither umbrella says the pull request names move 37 or 38 instead.
    - A session that follows the plan text names a ticked move. It could then tick the wrong move, or none, at merge.
    - Move 38 waits on 37, and move 23 waits on both. An unticked 37 or 38 holds every move behind it.
  - **What round 3 missed.** Its enumeration covered the carriers' copies in the file and the umbrellas, but not the member bodies the plans live in. Batch 36's line 747 is the file's own copy of the same fact.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `planning/backlog.md:111` (the Verified paragraph: "batch 38's Touches gain the three files that pull request also edits") and `:796` (batch 38's Touches note).
  - **What PR #290 adds.** Besides the three files and the accepted `NEWS.md` and `_pkgdown.yml`, PR #290 adds nine files under `planning/archive/2026-12-issue-280-catchment-traits-postgres/`.
  - **What it hides.** Batch 43 (move 36) names `planning/archive/` on its Touches line (`:893`), so `lanes` would print a 33–36 clash through that directory. Batch 38's Touches hide it. The accepted note that "no clash is hidden" holds for `NEWS.md` and `_pkgdown.yml` only.
  - **No unordered clash results.** Move 33 already waits on 36 through `CLAUDE.md`.
  - **What the ordering then does.** It puts PR #290's archive after move 36's rewording pass. That archive's `task_plan.md` line 26 names the members check's script and the published-tree helper, which is internal tooling and #282's subject.
    - Batch 43's measured scope (eight READMEs; 66 lines in 43 files at 05072d9) cannot include it.
    - Neither can it include the archives of the other moves that wait on 36 and archive after it: 29's second pull request, 34, 37 and 38.
    - So the "every archived planning file" option at batch 43's gate does not cover them, unless the wording rule it writes down reaches them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
