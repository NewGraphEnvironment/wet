# Plan review of #315 (the 2026-12-14 backlog sweep), run 2026-12-14 before the baseline

Blockers raised: 0
Owner forks: 1

A Plan agent read the plan against #315, #312, #294, #313, #309 and #276, `planning/backlog.md`, the sweep's rules and the
member reader. Each finding was probed before it was folded (the claims and branches with `git ls-remote` and
`gh_claim_get`; move 43's handoff from its parked `task_plan.md`; the fifth edit's anchor counted once in #294's body).

## Held

- The frozen set equals today's open list (52); the placed count is 19 batch members, 12 umbrellas, 20 singles and #315.
- The 306 and 344 counts and where they sit; the index row names no logger section.
- Only PR #314 merged since the last pass; PR #290 is the one open pull request.
- The fold into move 37 follows the sweep's rules; move 34 edits both files only across two batches; batch 44 edits both.
- Each old text of the #294 edits occurs once; the new body read through `members_check.sh --list` gives `#276` under 44
  and `#312` under 50.
- The tick of move 37 with batches 44 and 50 each carrying a carry line; coverage places #312.
- No closure is due.

## Findings and verdicts

1. Gap: the claims were stale. Move 43's branch carries a parked plan (6f95b9fd), and move 26 was claimed again with a
   parked plan (9db3764d). Verified with `git ls-remote` and `gh_claim_get`. Folded: the Verified block's claims clause,
   top three 1 and 2, and a re-read of the claims at the build.
2. Gap: batch 50 did not read move 43's handoff (it posts the rerun's count on #312 and names stale sentences, line 62 among
   them, in its pull request). Verified in move 43's parked plan. Folded into batch 50's section and the umbrella's Batch 50.
3. Gap: umbrella edit 2 named moves 36 as unmerged and left out 39. Folded: the new sentence says 36 and 39 have merged.
4. Gap: edit 3 extended only the "If we do it" half and read as a result of the rerun. Folded: reworded with a semicolon,
   and a fifth edit for the "If we never do" line (its anchor occurs once).
5. Gap: top three 3 listed too few of the moves waiting on 34. Folded: 24, 25, 33, 37, 40, 41 and 42.
6. Ordering: the build did not catch up with `main`, where move 43 or 26 may merge first. Folded as Phase 1's first step.
7. Ordering: the #294 guard checked only two sentences. Folded: the body is kept as `base_294.md` and written only on a
   byte-for-byte match; a code-check fix is scanned and guarded again.
8. Assumption: "filed during the last pass's build" was not the record (after its report, before #313). Folded everywhere,
   and #312 is said to name move 43 by its member.
9. Assumption: "as #312's body asks" reversed its stated order. Folded: it asks only that the edits not collide.
10. Assumption: the archive repository wording read as two issues only. Folded.
11. Assumption: the fold delays #312 behind the owner's upload. Folded as one line under "Decided at the gate".
12. Acceptance: exact commands for the member check and for scanning the plan files. Folded into Phases 1 and 2.
13. Owner fork: moves 24 and 25's PCIC date has come; whether their waiting notes clear is the owner's. Written under
    `## Open decisions`; this pass leaves both cells alone.

## Files the plan names

planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
CLAUDE.md
research/README.md
research/station_water_temperature.md
