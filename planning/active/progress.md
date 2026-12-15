# Progress — Backlog sweep 2026-12-14 (#315)

## Session 2026-12-14

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created the feature branch for #315 off origin/main
- Scaffolded PWF baseline from issue #315 with the drafted phases
- Next: parked 2026-12-14; resumed 2026-12-14 (below)

The resume prompt found the branch in its own sibling worktree, merged `origin/main` (one commit, a conventions sync
below `CLAUDE.md`'s marker, touching nothing the plan edits), and read the issue body: the owner answered decision 1
(moves 24 and 25's PCIC wait) with a, recorded under the plan's decisions, and the `## Open decisions` heading removed.

## Phase 1, 2026-12-14

- Completed: step 0 (public repo); the frozen set written from `findings.md` (52); step 5's re-list: 54 open against 52
  frozen, no GO-CLOSED, two GO-NEW (#316 and #317, filed after the report, left for the next pass), no GO-MERGED (move
  33's PR #290 still open); the draft applied to `planning/backlog.md` with decision 1 carried into it (moves 24 and 25
  `open`, batch 26's and 27's sections and row 27's why cell without the PCIC wait, a clause in the `**Verified:**`
  block); coverage check: all 52 frozen placed; three umbrella bodies drafted after the go stamp from their live bodies
  (#294's five edits; #240's and #241's "Order" sentence, decision 1); `members_check.sh --list` on #294's draft gives
  `#276` 44 and `#312` 50; the scan of the file, the three drafts and the plan files clean once the resume block, which
  named a local path, was cut from this file
- Next: Phase 2, edit the three umbrellas under the byte-for-byte guard

## Phases 2 and 3 (to the commit), 2026-12-14

- Completed: #294, #240 and #241 re-read (no `in-flight` claim, each byte for byte its base) and written with their
  drafts, each read back equal to its draft bar the newline `jq` appends; `members_check.sh --list` on #294's live body
  gives `#276` 44 and `#312` 50; tick check clean on a copy; lanes identical to `main`'s (26 clashes, move 37 `FREE`
  against move 43); model check clean; `next` and `free` still name moves 26 and 43; no closure, no claim to release, no
  PR wait to open; `planning/backlog.md` committed alone (dd25f319)
- Next: /code-check branch, /planning-archive, /gh-pr-push

## Phase 3, code-check, 2026-12-14

- Round 1: three findings, all fixed (a72599fc): the PCIC wait left in batch 40's section and in #291's body, "under
  PCIC's answer" left in #241's batch 27, and a stale claims clause; #291 and #241 rewritten under the byte-for-byte guard
- Round 2: clean
- Round 3: two findings inside earlier fixes, both fixed (bfbb860b and the next commit): open decision 1 named one
  stale PCIC line of several, and the rows-changed sentence missed round 1's fix; the enumeration
  (`review-enumeration.md`) found every copy of each changed fact and widened the open decision to list them all
- The archive refused on the open decision (the five PCIC lines in no batch's Touches); asked the owner, who chose a pull
  request of its own (option a, 2026-12-15), recorded under the decisions
- Move 43 merged meanwhile (PR #318, ticked on main): merged `origin/main` (no conflict) and re-ran the go's re-list:
  GO-CLOSED #309 and #313 (written under `## Closed and transferred`), GO-NEW #316, #317, #319 and #321 (left for the
  next pass); coverage 52/52, tick check clean, lanes 26 clashes; round 4 reviews the delta
- Round 4: one finding, the owner's answer on the PCIC lines held only in the plan; fixed by filing #322 (the separate
  pull request's issue) and writing the answer into #315's body; the enumeration gains its row
