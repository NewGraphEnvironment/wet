# Code-check round 5 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows skipped. No heading under "Rules that stand alone" names a tool, shape or pattern this diff uses beyond those (the diff is planning prose only).
- code-check-shell.md: four headings read: "`gh` CLI", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" and "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The review reads diffs, branches, issue bodies and edit histories through git and `gh`. Every other heading not read: each names a tool the diff does not use.
- code-check-r.md: no heading read. The diff holds no R.
- code-check-spatial.md: no heading read. The diff holds no spatial code.

## Mechanism

Round 3's: the pass read the state of other moves once and wrote each changed fact only where it was editing, so copies elsewhere, and the live world, drifted. This round rebuilt the set by construction, as round 4 did, from `git diff origin/main...HEAD` (origin/main still d722b77e after `git fetch`, rc 0), the parser (`list`, `lanes`, `free`, `next`, `unplaced`, `prwaits`, and `tick` of every open umbrella on a copy outside the repo), every umbrella and member body of an open move, their `userContentEdits` histories, and the live world at about 2026-12-06T19:00Z, including the branch of the move in flight that has no pull request yet (move 29, head 9e2f4155).

## Enumeration (138 members)

**(a) Sentences of `planning/backlog.md` this branch wrote or changed (55).**

- The Verified paragraph, lines 89–114 (11 claims). All hold: 47 open issues equals the frozen set; the archive counts reproduce at 05072d9 (8 READMEs; 66 lines in 43 files by a plain match on the repository's name; 54 lines with absolute local paths); `ST_Transform(..., 4326)` is still at `scripts/air_publish.R:208-209` on main; `trait_point_pipeline` is at `scripts/segment_traits_lib.R:23` on main; both `scripts/runoff_products_compare.R:122` and `scripts/wally_compare.R:106` read `monthly_values.rds`; knowledge's open retune on the minimal network exists; moves 32, 31 and 28 merged as stated; move 29's first pull request edits none of `CLAUDE.md`, `research/README.md` or the monthly bundle (its branch).
- Moves rows 23, 24, 25, 29 and 33–39 (11). All hold. `list` reads 39 rows; `free` names moves 26, 35, 36, 39; `unplaced` names #286 alone of the 49 open issues; `prwaits` is empty; `tick` of each of the 12 open umbrellas on a copy prints TICKED. `lanes` prints 20 CLASH pairs, no UNKNOWN, each ordered by a direct wait, or 34–38 through move 37.
- Order rows 39–45 (7). Each carrier equals its batch header and Moves row. All hold.
- Batch prose (26): batch 25 (lines 578–580), batch 26 (593), batch 27's gate (611–613), batch 33 (700, 701–704), batch 38's Touches note (796), batches 39–45 (each header and its prose, 14), singles #263/#44 and #249 (2), and the closed list (#270, #266, #269, #251; 4). All hold, except that batch 33's Touches line, unchanged by the branch, now under-states move 29's files: FINDING 1.

**(b) Copies of a fact the branch changed (66).**

- Move 23's waits, 4 copies (batch 25, batch 44, #239, #294): hold.
- Move 24's waits, 3 (batch 26, batch 40, #240): hold.
- Move 25's waits, 3 (batch 27, batch 40, #241): hold.
- Move 29's waits, 5 (batch 33, the Verified paragraph, #267, #291, #293): hold, each scoped to the second pull request since round 4.
- Move 33's waits, 4 (batch 38's note, #291, #293, #280 as restored, accepted): hold.
- Move 34's waits, 3 (Moves row, #291, batch 40's gate on the upload): hold.
- Moves 37's and 38's waits, 4 (batch 44, batch 45, #294, #295): hold; #295 names move 37 alone, and 36 precedes 37.
- Waiter lists, 2 (#291: 24, 25, 29, 33, 37, 38; #293: 29, 33, 34, 37, 38): hold (38 behind 34 through 37).
- Batch 41's carrier, 5 (Verified, batch 41 header, Order row 41, Moves row 39, #296): hold.
- The carriers of #276 and #253, 8 (batch 36's header, line 747 and Order row 36 as ticked history, accepted; batches 44 and 45; #294; #295; the two members' `## Plan` prefaces, accepted): hold.
- Move 31's state, 6 (closed list, Verified, batch 25's "move 31 split them out", #239, the #214 single's "moves 19 to 24 and 31 to 33", the #215 single): five hold; **the #215 single is stale**, FINDING 2.
- Move 28's state, 6 (singles #263/#44, Verified, batches 39 and 40, #291, #292, #263's own body): hold.
- Move 32's state, 5 (single #249, closed list, batch 41, #296, Verified): hold.
- Move 33 in flight, 5 (batch 38's note, batch 41, batch 43's gate, single #249, Verified): hold; PR #290 is open, head unchanged, its 19 files as batch 38's Touches name them bar the accepted `NEWS.md` and `_pkgdown.yml`.
- "Not placed" lines in member bodies, 3 (#274, #284, #285): filing-time records, as earlier passes left #274's; no claim about this pass.

**(c) Bodies filed or edited, against their edit history (11).**

- #239 (17:18:49Z), #240 and #241 (18:37:39–40Z): each pass edit changed the Order sentence alone (#239 also dropped two trailing blank lines). Nothing removed.
- #267: revisions 19:47:02Z, 09:14:52Z (move 29's own session, `## Decisions`), 17:18:52Z, 18:37:38Z, 18:47:57Z; each pass edit changed only the Order paragraph; round 4's fix changed "It" to "Its second pull request" and nothing else. `## Decisions` intact.
- #280: the 17:27:35Z restore equals the 2026-12-05T17:33:51Z revision bar one trailing newline. Holds.
- #291, #293, #294, #295: edited by the pass only; round 4's #294 and #295 fixes added one sentence each. Nothing removed.
- #292, #296: never edited. Hold.

**(d) The live world (6).**

- origin/main d722b77e; open PRs: #290 alone.
- `in-flight` labels: #242 (accepted), #267, #280, #286.
- Issues opened since the frozen set: #291–#296, all the pass's; closed since: #251, #266, #269, #270, all in the closed list.
- Move 29's branch (9e2f4155): its plan names files beyond batch 33's Touches since its baseline (dd562976, 2026-12-06T06:14Z): FINDING 1.
- Cross-repo: knowledge's retune issue is open, as batch 42 says.

Round 4's three fixes (#267's Order sentence, #294 and #295 naming moves 37 and 38, batch 38's archive and batch 43's gate) were re-read: no defect inside them.

## Findings

- **[severity: fragile]** `planning/backlog.md:706` (batch 33's Touches, copied in #267's body) — move 29's plan on its branch lists, under "Files beyond the batch's Touches" and in Phase 6 (its second pull request), `research/pcic_scenarios.md` (line 38, which says no report scores GEOGLOWS) and `research/water_balance_method.md` (line 11). Neither is on batch 33's Touches, so `lanes` prints `FREE 25 29`. But batch 27 (move 25) edits `research/pcic_scenarios.md` (line 608), and no wait orders moves 25 and 29: after move 34, which both wait on, the two can run in parallel on that file. The pass made move 25 wait on move 34 for this same file (batch 27's gate, line 612) and gave batch 38's Touches the files PR #290 edits, but did not read move 29's plan the same way, though the Verified paragraph and round 4 cite that branch. (`research/water_balance_method.md` is harmless: move 29 already waits on move 34, the only other open move editing it.) Why it matters: the clash rule holds only over the paths the Touches lines name, and this one is hidden; the second pull request is to be filed as its own issue, so the next sweep places it from whatever the file and #267 say about its files.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/backlog.md:951` (the #215 single) — still says "move 19 loaded the first series and move 31 is to load the second". Move 31 merged during this pass (PR #289) and loaded the Upper Bulkley series, which this branch records in the closed list ("#251: closed ... the Upper Bulkley logger series is read through a clock table") and in the Verified paragraph. The single is a copy of move 31's state that the pass did not revisit; it now contradicts the closed list four sections down, and tells a reader of #215's placement that a series still waits on a move that is done.
  - **Rule:** code-check.md "Written data outlives the fix"

index, diff and changed files read from file
