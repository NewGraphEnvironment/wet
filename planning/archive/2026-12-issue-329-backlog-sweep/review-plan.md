# Plan review of the backlog sweep of 2026-12-15 (#329)

Blockers raised: 2
Owner forks: 2

A Plan agent read `task_plan.md`, `findings.md` and the draft against the issues, the code at d7e3573f and the three
live manifests (2026-12-15, 19:58Z to 20:08Z). Each finding was probed before it was folded or declined.

## Findings and verdicts

1. **Blocker: move 45's wait is stale.** PR #337 (closes #325) opened at 20:02Z. Probed: `gh pr view 337` reads it open
   on #325's branch. Folded: the state cell is `**waiting** on PR #337`, and the `**Verified:**` block, #325's single,
   the umbrella and `findings.md` say so.
2. **Blocker: batch 53's gate missed a registered rule.** Probed: `scripts/departure_site.R`'s header lists "HYDAT
   approved days only" among #120's rule, and line 490 prints it in every site report. Folded: batch 53's gate is the
   owner's, a dated amendment to that rule and to the donor rule.
3. **Gap: batch 53's Touches.** Folded: Naver's two snow reports added; the run cost (the bundle refuses a series from
   another site script version, so all seven site runs and their snow runs rerun) and the rule line's reach are written
   into the batch. The per-year PCIC option is dropped from the gate: that script scores 1951–2012, before any provincial
   day, so it stays #122's record (decided, not an owner fork).
4. **Gap: batch 51's Touches.** Folded: the join's rule file and its test, under an amendment only; the donor report's two
   causes (regulation and #316) are attributed apart.
5. **Gap: batches 54 and 55 omitted what a lib, trait or frame edit stales.** Folded the reviewer's better fix, as a
   mechanism decision: new scripts only, as PR #337 did, with the traits in a side table keyed to the frame, so no file
   the recovery hashes changes and no recovery, frame or baseline rerun follows. Their Touches lines shrink to the new
   scripts, the research files and `CLAUDE.md`.
6. **Ordering: one frame rebuild against batch 54 first.** Resolved by 5: no frame rebuild.
7. **Ordering: move 23 waiting on move 45 is not the sweep's default.** Folded as open decision 2 (an existing row the
   owner already has).
8. **Ordering: move 44 waits on six moves for `CLAUDE.md` alone.** Declined: batch 53's `CLAUDE.md` sentence (the
   departure scripts read the joined gauges' HYDAT years only) becomes wrong when #316 lands and cannot be left; the
   report says what holds the move.
9. **#249 in batch 48 ties one read to a long chain.** Kept: the fold is allowed, and move 33's pull request is built.
10. **#263's ask list was short.** Folded: the two gate decisions and the four chain items, each with its verdict; #283's
    count (8 cells) added.
11. **Status lines left stale.** Folded: batch 48 rewrites the air and catchment research files' "not yet published"
    lines; probed that move 34's branch already rewrites `research/discharge_publish.md`'s "not yet live" lines.
12. **#332 and #333 could be ticked with asks open.** Folded: each closes once its rule is scored and its follow-up is
    filed as its own issue.
13. **Order row 48 read one issue.** Folded: it reads #302 and #249, 2.
14. **Accuracy.** Folded: move 33 has four waiting moves, not six; move 37's dependants listed in full; 16 new clashes,
    not 17 (probed: the lanes check prints 16); umbrella 44 says #317's documentation is incomplete, not a wrong comment.
15. **Verified facts.** No change.
16. **#336 filed after the freeze.** Probed: filed 19:59Z by the owner's account, found by move 37. Folded: read, placed
    as a single (the owner picks among its options), and the set re-frozen at 59.
17. **Placements agreed.** No change.
18. **Owner fork: the newer HYDAT release.** Already open decision 1; folded the owner's trigger of 2026-10-27 and the
    cascade into everything pinned to release 2026-07-17; option b now files an issue for the next sweep to place.
19. **Internal tool names in plan files.** Folded as a mechanism: the plan and findings name each helper by what it does
    (the members check, the claim read, the public scan, the backlog parser, the lanes check). The archive's wording rule
    covers READMEs; this also keeps the pushed notes clean. Not an owner fork.
20. **#330 has no reply.** Noted in the plan's decisions: a reply to the contributor is the owner's; the plan posts nothing.

## Files the plan names

planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
