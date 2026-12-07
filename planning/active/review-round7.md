# Code-check round 7 (#286)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows skipped. The closest reads were "A guard's scope, escape hatches, and remedies" (terminate by enumeration), "Written data outlives the fix", "The probe is broken before the world is" ("Fetch the authoritative copy of anything a claim rests on") and "One fact derived twice". No heading under "Rules that stand alone" names a tool, shape or pattern this diff uses, since the diff is planning prose only.
- code-check-shell.md: three sections, for the commands this review ran: "A failed `git fetch` leaves the comparison you make next reading stale refs" (each fetch was followed by a `git rev-parse` that printed the refs, with nothing on stderr), "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" (every `gh api graphql` result parsed to a number before it was read), and "A list read page by page repeats an item when the list grows between pages" (the open list came from one unpaged `--limit 200` read). I did not read the other sections: the diff holds no shell.
- code-check-r.md: no heading read. The diff holds no R.
- code-check-spatial.md: no heading read. The diff holds no spatial code.

## Mechanism and enumeration

The mechanism is round 3's: the pass read the state of other moves once and wrote each changed fact only where it was editing. This round rebuilt the set by construction, as round 6 did, from these sources:

- `git diff origin/main...HEAD`. origin/main is still d722b77e after `git fetch`, and the branch tip is 63ca2cfa, equal to origin's.
- The backlog parser, run on a copy outside the repo with the repo as its root: `list`, `free`, `next`, `lanes`, `prwaits`, and `unplaced` over the 51 live open issues. `tick` was run for every open umbrella on its own copy, and `tick #267` was followed by `lanes`, `list`, `free` and `unplaced`.
- Every umbrella and member body of an open move, with each edited body's `userContentEdits` diffed revision by revision.
- The two open PRs' file lists and bodies, and move 29's plan in PR #298's archive.
- The live world at 2026-12-07T00:20Z to 00:27Z: open issues, PRs and branches, `in-flight` labels, the three published manifests, and the cross-repo issues the file names.

**Set: 178 members.**

**(a) Sentences in `planning/backlog.md` that this branch wrote or changed, each stating another move's, issue's or PR's state, order or files (90).**

- The new `**Verified:**` paragraph (14 clauses). All hold. One clause says "link's move whose plan gate asked for #279 is in flight". That was true at the 2026-12-04 read the clause is dated to: link#480 closed at 2026-12-05T19:34Z. No live sentence rests on it, because batch 42 and #292 name only knowledge's retune (knowledge#348, still open). It holds as a dated record.
- Moves rows 23–25 and 33–40 (11). Every waits cell matches its batch prose. Rows 29 and 34 read open and waiting as intended.
- Order rows 39–46 (8). All hold.
- Batch prose (50): batch 25's waits; batch 26's wait on 34; batch 27's gate (34, and 40 for one line); batch 33's paragraph and its narrowed Touches; batch 38's Touches, whose "last four" counts four; batches 39 to 46 (content, carrier, waits, Touches and gate). All hold against the rows, the bodies and the tree. The paths checked on origin/main were `ST_Transform` at `scripts/air_publish.R:208-209`, `trait_point_pipeline` in `scripts/segment_traits_lib.R`, the `monthly_values.rds` reads in both compare scripts, and every backticked file named on the new Touches lines.
- Singles #215, #263 and #44, and #249 (3), and the four Closed entries (4). All hold. The discharge manifest was last modified 2026-11-15, so move 28's BUILD is not uploaded. The air and catchment manifests answer 403 (not uploaded).

**(b) Copies of a fact the branch changed (59).**

- Body copies (38). #239's, #240's and #241's Order sentences match rows 23–25. #267's Order sentence and Touches match row 40 and batch 33 (moves 34, 36, 37, 38 and 29 before move 40; moves 25 and 33 after it). #291 lists 24, 25, 33, 37, 38 and 40 as waiting on it, with 38 transitive through 37 as accepted in rounds 2, 3 and 5. #293 lists 33, 34, 37, 38 and 40, which is exact. #294's waits are 34 and 36, and move 23 waits on it. #295's wait is 37, with 36 through 37. Both say the pull request names the new move. #296 can start now. #299's waits are 29, 34, 36, 37 and 38, with 25 and 33 after it. #292 starts after 28. #280's body is the restored revision, the owner's decision. In PR #298's body, "Closes #267" and "#297 is the second PR" hold. The remaining copies are the member bodies of #244, #258, #265, #223, #263, #274, #276, #253, #284, #285 and #297, which hold placement records (accepted) or claims the branch did not change.
- The waits graph against `lanes` (21 CLASH pairs). Each pair is ordered by a direct wait or by a transitive wait: 34–38 through 37. `lanes` prints no UNKNOWN and no CLASH involving move 29, `prwaits` is empty, and there is no cycle.

**(c) In-flight work against its batch's Touches (5).**

- PR #290 (head 016ca3b3, unchanged): its 19 files are on batch 38's Touches, bar the accepted `NEWS.md` and `_pkgdown.yml`. Holds.
- PR #298 (head 75933b51): its 26 files are batch 33's narrowed Touches plus its archive. The archive meets move 36 through `planning/archive/`, which is accepted for an in-flight move with its PR written. Holds.
- Move 29's plan in that archive: every file its remaining phases edit is on batch 46's Touches.
- The plan's grep for other copies of the terra wording ("ellipsoid", "100 times", "exact extract") on origin/main outside the archive and the backlog finds only `CLAUDE.md`, `research/README.md`, `research/runoff_products.md` and `scripts/runoff_products_compare.R`, all on batch 46's Touches. Holds.
- #242's branch: accepted.

**(d) Bodies this pass filed or edited, read against their revision history (13).**

- #239, #240, #241, #267, #291, #293, #294 and #295: each pass revision changed only its Order sentence, its Touches line, a "Why here" sentence or trailing blank lines. Nothing another session wrote was removed. #267's plan-gate `## Decisions` (09:14:52Z) survives every later edit.
- #280: the live body equals the 2026-12-05T17:33:51Z revision bar one trailing blank line.
- #292, #296 and #299: never edited.
- #297: edited once, at 21:34:26Z, by move 29's session, not by the pass.
- Each body's last revision equals the live body.

**(e) The live world (9).**

- origin/main is d722b77e.
- Open PRs are #290 and #298.
- `in-flight` labels: #242 (accepted), #267, #280 and #286.
- Opened since the frozen set: #291–#297 and #299, all named in the file.
- Closed since: #251, #266, #269 and #270, all in the Closed list.
- `unplaced` over the 51 live open issues prints only #286 (exempt).
- The three published manifests (above).
- fwapg#19, which row 23 waits on, is open.
- link#480 and knowledge#348 (above).

**(f) What the merge of PR #298 does (2).**

- `tick #267` on a copy ticks move 29 and batch 33 only. On the ticked copy, `lanes` prints the same 21 CLASH pairs, all still ordered. Move 40's waits reduce to 34, 36, 37 and 38. Moves 25 and 33 still wait on 40. Move 23 still waits on 37 and 38. The CLAUDE.md order of 36, then 34, then 37 and 38, then 40 is unchanged. `free` drops #267, and `unplaced` still prints only #286: #244, #258 and #265 stay placed through batch 46.
- Every other open umbrella ticks cleanly on its own copy, each ticking exactly its own batches. Ticking #267 and then #299 leaves only #286 unplaced, once the members those two moves close are taken out of the list.

**Round 6's fixes, re-read.** I found no defect inside them:

- #297 is placed in move 40 (#299, batch 46).
- Move 40 takes the waits 29, 34, 36, 37 and 38.
- Moves 25 and 33 wait on 40 in place of 29.
- Batch 33's Touches narrow to exactly PR #298's files. Batch 46 takes every file the old batch 33 listed beyond them, and nothing is dropped.
- #267, #241, #291 and #293 name move 40.

Every member above holds.

## Clean

index, diff and changed files read from file
