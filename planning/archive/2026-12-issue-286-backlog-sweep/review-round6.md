# Code-check round 6 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows skipped; closest reads of "A guard's scope, escape hatches, and remedies", "One fact derived twice" and "Written data outlives the fix". No heading under "Rules that stand alone" names a tool, shape or pattern this diff uses (the diff is planning prose only).
- code-check-shell.md: no section read beyond its index lines; the diff holds no shell. The review itself read git and `gh` output, fetched first (`git fetch` rc 0).
- code-check-r.md: no heading read. The diff holds no R.
- code-check-spatial.md: no heading read. The diff holds no spatial code.

## Mechanism and enumeration

Round 3's: the pass read the state of other moves once and wrote each changed fact only where it was editing. This round rebuilt the set by construction from `git diff origin/main...HEAD` (origin/main still d722b77e), the parser (`list`, `free`, `next`, `lanes`, `prwaits`, `unplaced` over the 50 open issues, and `tick #267` on a copy outside the repo), every umbrella and member body of an open move with its `userContentEdits`, and the live world at 2026-12-07T00:12Z. Two live facts are new since round 5's read (about 19:00Z): issue #297 (19:54Z, "Backlog move 29, second PR") and PR #298 (19:57Z, move 29's first pull request). Round 5's fixes were committed and written into #241 and #267 at 00:10Z, after both.

**Set: 144 members.**

**(a) Sentences of `planning/backlog.md` this branch wrote or changed (55).** The Verified paragraph (11), Moves rows 23–25, 29, 33–39 (11), Order rows 39–45 (7), batch prose (26, including round 5's edits to row 25, batch 27's gate, batch 33's paragraph and Touches, and the #215 single). All hold as statements of what was decided and done, and `lanes` prints 21 CLASH pairs, each ordered by a direct or transitive wait, no UNKNOWN, `prwaits` empty. Six sentences rest on move 29's row staying open until its second pull request (rows 25 and 33's `29`, batch 27's gate at 612–614, batch 33's paragraph at 702–705, batch 39's "The runoff products report is move 29's" at 813, the Verified paragraph's last clause at 112–113): FINDING 1.

**(b) Copies of a fact the branch changed (68).** Round 5's 66 (moves 23, 24, 25, 29, 33, 34, 37, 38 waits; waiter lists in #291 and #293; batch 41's carrier; the carriers of #276 and #253; moves 28, 31, 32 and 33's states): hold, bar those resting on move 29's row (FINDING 1). The #215 single now says move 31 loaded the second series (PR #289), matching the closed list: holds. New members: #267's list of the moves waiting on its second pull request (FINDING 2); #297, the issue that now carries move 29's second pull request (FINDING 1).

**(c) In-flight work against its batch's Touches (4).** PR #290 (head 016ca3b3, unchanged): 19 files, all on batch 38's Touches bar the accepted `NEWS.md` and `_pkgdown.yml`: holds. PR #298 (head 75933b51): 26 files, all on batch 33's Touches except `data/checks/geoglows_crosswalk_20260717.txt` (no other open move names it: holds) and its archive under `planning/archive/` (move 36's directory; the table's 29→36 wait orders the pair, accepted). Move 29's plan in that archive: every path it edits is now on batch 33's Touches after round 5's fix: holds. #242's branch: accepted.

**(d) Bodies this pass filed or edited, against their history (11).** #239, #240, #280 (restore), #291, #293, #294, #295: last edits unchanged since round 5's check. #292, #296: never edited. #241 (00:10:20Z) and #267 (00:10:21Z), round 5's edits: each changed only its Order sentence (and #267 its Touches line) and added a trailing blank line; nothing another session wrote was removed: hold.

**(e) The live world (6).** origin/main d722b77e. Open PRs: #290 and #298 (new). `in-flight`: #242 (accepted), #267, #280, #286. Opened since the frozen set: #291–#296 (the pass's) and #297 (move 29's session's, new). Closed since: #251, #266, #269, #270, all in the closed list. `unplaced`: #297 and #286.

Round 5's three fixes were re-read: batch 33's Touches gaining the two files holds; the #215 single holds; move 25's wait on move 29 carries the defect in FINDING 1 and its #267 copy FINDING 2.

## Findings

- **[severity: bug]** `planning/backlog.md:157`, `:165`, `:612-614`, `:702-705`, `:813` (and #241's and #267's Order sentences): every wait the owner set for move 29's second pull request is written onto move 29's Moves row: move 29's own waits on 34, 36, 37 and 38, move 25's wait on it (round 5's fix) and move 33's. But that pull request is now #297, filed by move 29's session at 19:54Z and placed nowhere ("the next `/backlog-sweep` places it"), and move 29's first pull request, PR #298, says "Closes #267". When it merges, the merge's tick closes move 29's row: `tick #267` on a copy prints `TICKED move 29 (#267): batches 33`, after which `lanes` no longer prints `CLASH 25 29` or `CLASH 29 33`, move 29's waits on 34, 36, 37 and 38 count for nothing, and #297's files (`CLAUDE.md`, `research/README.md`, `research/pcic_scenarios.md`, `research/water_balance_method.md`) sit in no move. #297's own body records only the wait on move 34. The owner's order for the moves sharing `CLAUDE.md` and `research/README.md` (36, 34, 37 and 38, then 29), and moves 25 and 33 after move 29, are lost at that merge. The acceptance that one Moves row cannot express two pull requests assumed the row stays open until the second; the live world now puts the second pull request on another issue and has the first close the umbrella, so "the text says which pull request the waits govern" no longer reaches the parser. Round 5's fix was written at 00:10Z, after #297 and PR #298 existed. A fork for the owner (scope): place #297 now as a move carrying batch 33's remainder, with move 29's waits, moves 25 and 33 waiting on it, and its body given the Order sentence; or keep #267 open past PR #298.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #267's Order sentence (round 5's edit, 2026-12-07T00:10:21Z) names move 25 as waiting on its second pull request but not move 33, though row 33 (`planning/backlog.md:165`) and batch 33's paragraph (`:704-705`, "so are move 33's and move 25's waits on move 29") say both do, and #291 and #293 list every move waiting on them (round 3's fix). `planning/active/task_plan.md`'s "Code-check rounds 3 to 5" bullet says each copy in #267 now agrees. A reader of #267 (or of #297, which copies nothing) does not learn that move 33 waits on this work.
  - **Rule:** code-check.md "Written data outlives the fix"

index, diff and changed files read from file
