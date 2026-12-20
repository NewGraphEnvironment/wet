Plan review of #359 (backlog sweep 2026-12-20), 2026-12-20, by a Plan agent reading the plan, the draft, #355, #241 and move 25's branch.

Blockers raised: 0
Owner forks: 0

## Findings and verdicts

1. **Gap: batch 27's Touches lacks `research/pcic_channel_scale.md`.** Move 25's branch still says rules 4 and 5 wait on PCIC at its lines 18, 92 and 94, and move 25's Phase 4 rewords what is now false across `research/`. Probed (`git show FETCH_HEAD:research/pcic_channel_scale.md | grep -n 'waits on PCIC'`: three hits). **Folded**: added to the draft's Touches.
2. **Gap (conditional): `research/pcic_coverage.png`.** Move 25 reruns the map script only if the coverage group table's md5 moves; move 34's Touches listed the map. **Folded**: added "only if the coverage group table's md5 moves".
3. **Convention: `tests/testthat/test-scenario_basis_lib.R` is new.** Not on `origin/main`. **Folded**: written as "a new" path.
4. **Gap: move 25's plan does not list #355 among what its pull request closes** (its PR step says #4, #205 and #241), though its decision 3 says the pull request also closes #355. Probed in move 25's `task_plan.md`. **Folded**: the build posts a comment on #241 pointing at decision 3, so its pull request body carries a closing line for #355; and the fold paragraph says the move's pull request closes it.
5. **Acceptance: #355's "only that line and the code commit should move" cannot hold in move 25's combined rerun**, which also reports rules 4 and 5 as run. **Folded**: the fold paragraph restates the check as the GEOGLOWS line written as its neighbours.
6. **Gap: #113 closable as superseded upstream?** Probed: the upstream report was closed as completed on 2026-11-19 ("patched the vendored engine, to be released as 2.0.1"), and duckdb-r 2.0.1 was released 2026-11-25. **Declined as a closure**: #113's asks are a retest, the research note revised with the result, a reply upstream, and learning whether wet's `epoch_ms()` workaround and the `LOAD icu` advice can go. The reply is moot, but the retest on 2.0.1, the note and the workaround question are still open, and one open ask keeps an issue. **Folded instead**: its Singles line is reworded, the Verified paragraph records the upstream state, and the build edits #113's body to say what is left.
7. **Acceptance: the Verified paragraph missed PR #349 (move 38), PR #357 (move 41) and the last pass's PR #354.** Probed (`gh pr view`: merged 2026-12-19 at 08:46, 20:00 and 08:20 UTC). **Folded.**
8. **Ordering: the #241 body edit came before the tick, lanes and model checks.** **Folded**: moved to after the checks, just before the commit and push.
9. **Ordering: guard the #241 edit against a concurrent edit** (move 25 is in flight; the coordinator writes answers into the body). **Folded**: record `updatedAt` with the body, re-read it before `gh issue edit` and stop if it moved, insert one row after the `| #205 |` row, confirm the diff is one added line, and copy every other byte unchanged (the body holds a literal `?` and shortened decision lines that are not to be "fixed").
10. **Gap: the sweep's pull request body and commit messages must not carry a closing keyword for #355**, or move 25's member re-check reads #355 as held by another pull request, and a merge would close it early. **Folded** as an explicit rule in the build phases.
11. **Assumption: PR #337 is open, so `unwait` prints `NONE` (exit 3).** **Folded**: the build expects it.
12. **Ordering (unlikely): move 25 merging before the sweep's pull request** conflicts on Moves row 25 and Order row 27. **Folded**: keep main's tick, and drop the fold if #355 is closed.
13. **Placed count, lanes, no default-branch write, no open decision needed:** confirmed by the reviewer (16 + 5 + 20 + 1 = 42; three UNORDERED clashes, no UNKNOWN).

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
```
