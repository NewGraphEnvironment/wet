# Code-check round 3 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows skipped. No heading under "Rules that stand alone" names a tool, shape or pattern this diff uses beyond those (the diff is planning prose only).
- code-check-shell.md: three headings read, "`gh` CLI", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" and "A list read page by page repeats an item when the list grows between pages" (the review reads issue bodies, edit histories and lists through `gh`). Every other heading not read: they name tools the diff does not use.
- code-check-r.md: no heading read. The diff holds no R.
- code-check-spatial.md: no heading read. The diff holds no spatial code.

## Mechanism

The pass takes the state of the other moves once (the claims and branches at park time, a body at the time of a fetch). It then copies each fact it changes only into the row or body it is editing at that moment. Two lists are assumed to agree because they agreed when they were read. The first is the backlog's move rows and the copies of their facts: sibling batch prose, the waiting move's own umbrella body, and the member lists in the waited-on move's body. The second is the live world: who has claimed a move, what that session's own plan gate decided, and what an open PR's diff edits. Nothing re-derives the copies, or the claim state of a move being re-ordered, after the change.

Every earlier finding is this mechanism. r1: move 31 merged after the re-list. r1: batch 43's Touches omitted `CLAUDE.md`. r2: #280 was rewritten from a stale fetch. r2: batch 41 was folded into in-flight move 33. r2: batch 38's Touches did not match PR #290. r2: batch 25's text kept move 31 after the row changed. Round 3 finds three more instances below.

## Enumeration (91 members)

**(a) Sentences this branch wrote or changed in `planning/backlog.md` that state another move's, issue's or PR's state, order or files (45):**

- The Verified paragraph (lines 89–111), ten claims:
  1. #283's premise: holds (origin/main `scripts/air_publish.R:208-209`).
  2. `trait_point_pipeline` is on move 32's branch only: time-qualified, and corrected in the same paragraph. Holds (origin/main `scripts/segment_traits_lib.R:23`).
  3. Move 28's branch edits: time-qualified. Holds.
  4. "so move 29 waits on move 34": holds, matching the row.
  5. The air tree is built and not uploaded: holds.
  6. knowledge's retune and link's move: time-qualified. Hold.
  7. At the go, #270 closed and #249 open as a single: holds.
  8. In review, #269 and #251 closed (#251 closed by PR #289), and #276 and #253 to moves 37 and 38 (both bodies carry `## Plan`): holds.
  9. Move 28 merged without its upload, #266 closed, #263 and #44 open: holds.
  10. Move 33 in flight, batch 41 to move 39, and the Touches gain "the three files that pull request also edits": holds for `lanes`. PR #290 also edits `NEWS.md` and `_pkgdown.yml`, and no open move's Touches names either, so no clash is hidden.
  - **What the paragraph does not record:** move 29 claimed in flight during the pass. This is FINDING 1.
- Moves rows 23, 24, 25, 29, 33, 34, 35, 36, 37, 38 and 39 (waits and state), 11 members:
  - `lanes` prints 20 CLASH pairs, every one ordered by a wait, direct or through move 37: 23–37, 23–38, 24–34, 25–34, 29–33, 29–34, 29–36, 29–37, 29–38, 33–34, 33–35, 33–36, 33–37, 33–38, 34–36, 34–37, 34–38 (through 37), 36–37, 36–38 and 37–38.
  - `list`, `free`, `next` and `unplaced` read the file (unplaced: #286 only, of the 49 open issues). `tick #267` works on a copy.
  - Row 29 is FINDING 1.
- Order rows 39–45, 7 members: each carrier matches its batch header. Hold.
- Batch 25's prose (move 23 waits on 20, 37 and 38): holds.
- Batch 27's gate (move 25 waits on 34, and why): holds; the reason matches `CLASH 25 34`.
- Batch 33's prose (line 698, move 29 waits on 12, 28 and 34): names 34 but not 36, 37 or 38, and nothing about the move being in flight. FINDING 1 and FINDING 3.
- Batch 38's Touches note (move 33 waits on the moves that edit the three files, and rebases): holds.
- Batch 39's prose (the WALLY rerun after batch 40; the runoff products report is move 29's; filed by move 28): holds.
- Batch 40's prose (moves 24 and 25 wait on it; the upload is the owner's): holds, matching the rows.
- Batch 41's prose (constant landed by PR #287; first folded into move 33, PR #290 held until both uploads): holds against PR #290's body.
- Batch 42 (waits on move 28): holds.
- Batch 43's gate (counts measured at 05072d9): holds as dated.
- Batch 44 (move 23 waits on this move; landing before the catchment upload refuses it): holds.
- Batch 45 (follows batch 44; move 31 loaded both series): holds.
- The singles #263/#44 and #249 (PR #290 merges after both uploads): 2 members, both hold.
- The closed list (#270, #266, #269, #251): 4 members, all hold.

**(b) Every other copy of a fact this branch changed (37):**

- Move 23's waits, 4 copies: batch 25, batch 44, #239 and #294. All hold.
- Move 24's waits (now with 34), 3 copies:
  - batch 40: holds.
  - batch 26, line 590 ("Waits on PCIC's answer on bulk reads"): **stale**.
  - #240's Order paragraph: **stale**.
  - Both are FINDING 2.
- Move 25's waits (now with 34), 3 copies:
  - batch 27 and batch 40: hold.
  - #241's Order paragraph: **stale**, FINDING 2.
- Move 29's waits (now 12, 28, 34, 36, 37 and 38), 4 copies:
  - batch 33: names 34 only (FINDING 3).
  - #267: names all of them, but against its own `## Decisions` and its claim (FINDING 1).
  - #293: holds.
  - #291: omits 29 from its member list (FINDING 3).
- Move 33's waits (now 32, 29, 34, 35, 36, 37 and 38), 4 copies:
  - batch 38's note: holds.
  - #280: restored to move 33's own revision, the owner's decision. Accepted.
  - #293: omits 33 (FINDING 3).
  - #291: omits 33 (FINDING 3).
- Move 34's wait on 36, 3 copies: #291 and #293 hold; batches 39 and 40 say nothing, so no claim is wrong.
- Move 37's waits, 2 copies: #294 holds; batch 44 says nothing.
- Move 38's waits, 2 copies: #295 ("once move 37 has merged", with 36 through 37) and batch 45. Both hold.
- Batch 41's carrier, 6 copies: Order row 41, batch 41's header, #296, #280's body and title (no #283, title restored per its rename event), #283 (no comment from the pass) and #249's single. All hold.
- The carriers of #276 and #253, 4 copies:
  - batch 36's header and Order row 36 are dated history in a ticked batch. They hold as a record.
  - batch 44 and batch 45 hold.
- #263 and #44 as singles against ticked batch 32: holds.
- #249 as a single against ticked batch 37: holds.

**(c) Issue bodies this pass filed or edited, against the live edit history (9):**

- #239: the pass's 17:18:49Z edit changed only the Order sentence and trailing blank lines. Nothing removed.
- #267: the 2026-12-06T09:14:52Z revision (move 29's plan session, `## Decisions`) is kept intact by the pass's 17:18:52Z edit, which adds one sentence. Nothing removed, but see FINDING 1.
- #280: the current body equals the 2026-12-05T17:33:51Z revision bar one trailing newline, and the title is restored. Holds.
- #291 and #293: the only editors are the pass (filed 2026-12-05T19:46Z, edited 17:18Z). Nothing removed.
- #292, #294, #295 and #296: never edited since filing. Hold.

## Findings

- **[severity: bug]** planning/backlog.md:159 (move 29's row), :698 (batch 33), :89–111 (the Verified paragraph); #267's Order paragraph. **Move 29 has been in flight since before this branch made it wait on moves 34, 36, 37 and 38, and nothing the pass wrote says so.**
  - The evidence:
    - #267 carries `in-flight`, labelled 2026-12-06T05:58:45Z with the comment naming branch `267-backlog-move-29-geoglows-at-the-gauges-t`. That was 27 minutes after move 28's merge freed the row on main.
    - Its plan gate wrote `## Decisions` into #267 at 09:14:52Z, including "3 One PR after move 34, or two: two PRs, the first starting now".
    - The branch on origin holds 14 commits through 18:02Z today: `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_rule.R` and its test, all within batch 33's Touches.
  - What this branch says instead:
    - The row now reads `12, 28, 34, 36, 37, 38`.
    - Batch 33 says the move waits on 34.
    - The pass's edit of #267 (17:18:52Z) adds "It waits on moves 36, 37 and 38 as well" to an Order paragraph that already says "It starts once moves 12 and 28 have merged".
  - The result: the umbrella body now contradicts its own `## Decisions` section, and the backlog shows the move as unstarted and wholly gated.
  - The Verified paragraph narrates every other change during the pass (move 32, 31 and 28 merging; move 33 in flight) but not this one. findings.md:20's park-time line ("#267 and #280 do not" carry `in-flight`) was never re-read after the claim.
  - This is the same instance as r2's move 33 finding: a wait added to a move whose session is already building.
  - One row cannot say "first PR now, second after 34, 36, 37 and 38". If the first PR's merge runs the move tick for #267 (it works on a copy), move 29 reads as done. Move 33's wait on 29 then clears before the PR that edits `CLAUDE.md` and `research/README.md` has landed.
  - The owner's order (36, then 34, then 37 and 38, then 29) is not in question. What is missing is the record that it governs move 29's second PR, with the first already in flight under the owner's own gate answer.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** planning/backlog.md:590 (batch 26); #240's and #241's Order paragraphs. **Moves 24 and 25 gained a wait on move 34 in this branch (rows 154–155), but three copies still say they wait on PCIC alone.**
  - The three copies:
    - Batch 26 says "Waits on PCIC's answer on bulk reads".
    - #240 says "It waits on PCIC's answer ... or mid-December 2026 with none".
    - #241 says the same, "and starts after move 24".
  - Batches 27 and 40 were updated; these were not, and neither body was among the four the pass edited "to the new waits".
  - The consequence: a session started from #240 or #241 once PCIC answers, or at mid-December, reads no reason to wait. Move 34 (itself waiting on the owner's upload) reruns the coverage and channel-scale reports, and those move `research/pcic_channel_scale.md` and `research/pcic_scenarios.md`, which the two moves edit (`CLASH 24 34`, `CLASH 25 34`).
  - `free` still gates on the row, so the risk is a session started from the body.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** #293's Order paragraph; #291's Order paragraph; planning/backlog.md:698 (batch 33). **Member lists of who waits on whom went stale when round 2 changed move 33's waits, after these bodies were edited in round 1.**
  - #293 says "Moves 29, 34, 37 and 38 wait on this move, since each also edits `CLAUDE.md`". Move 33 now waits on 36 for the same reason (row 163, PR #290 edits `CLAUDE.md`).
  - #291 says "Moves 37 and 38 wait on this move, since they edit `CLAUDE.md` and `research/README.md` too". It omits move 29, which waits on 34 and edits both files, and move 33, which waits on 34 and edits `CLAUDE.md`.
  - Batch 33's prose gives move 29's waits as 12, 28 and 34, leaving out 36, 37 and 38, which the row and #267 carry.
  - Each list reads as complete, and each is a copy of a waits cell this branch changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
