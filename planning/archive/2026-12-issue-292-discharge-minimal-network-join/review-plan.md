# Plan review: #292 (move 35, batch 42, #279)

Blockers raised: 1
Owner forks: 1

Reviewed 2026-12-06 by a Plan agent, synchronously, before the baseline. Each finding was probed before it was folded or declined; the verdicts below say which.

1. **Blocker: the "exact" claim cited link's unmeasured sentence, and the fallback rested on it.** Probed: fresh's `R/frs_break.R` line 692 (origin/main) carries `linear_feature_id` from the parent row; link's "Parent attributes" measures full against minimal segments only. Folded: the proof is fresh's code at its release, link's sentence corroboration.
2. **Gap: FWA lines with no wet row.** Probed: `research/water_balance_method.md`, 369,217 of 4,907,441 segments with no lut row. Folded: the script counts them by edge type, the subsection says coverage is partial.
3. **Assumption: "a 0 is the balance's dry line" unsourced in wet.** Folded: the script splits the zeros by `source` and the sentence is worded from that.
4. **Gap: the measurement had no producer, database, build identity or two-end containment.** Folded: `scripts/discharge_network_join.R` → `data/checks/discharge_network_join_<release>.txt`, the loaded build and the link build's commit and cut token recorded, both ends on the same blue line, NULL keys and uniqueness counted.
5. **Acceptance: no expected row count.** Folded: 4,532,843 annual-pick rows, unique on `linear_feature_id`, or the script stops.
6. **Ordering: a retune before the upload picks floors on values link stops reading.** Folded: the subsection and the comment to knowledge say which build was read and that a tuning on the live build is rerun after the upload. Not an owner fork: it is the consumer's timing, stated.
7. **Gap: no link bundle runs the minimal network on wet's discharge with the fill.** Probed: `default_minimal/config.yaml` has no discharge key; no open link issue. Folded as owner fork 2 (scope in another repo): file it in link, recommended.
8. **Gap: a reader outside link cannot call the fill.** Folded: the subsection names the bundle setting and its per-group condition, not a function.
9. **Scope: the fill decision is documentation, not an owner fork.** Agreed: decided in the plan (kept in link).
10. **Scope: the "Postgres" section already gives the SQL.** Folded: a dated subsection of "Postgres", adding only what is new.
11. **Gap: `wet_segment_monthly()` does not scale to a network.** Folded: `wet_db_load(months = 0, pick_only = TRUE)` and a SQL join for a network.
12. **Convention: findings.md named a host.** Folded: reworded with no host.
13. **Gap: header update incomplete.** Folded: `**Produced by:**` and a dated subsection.
14. **Acceptance: issue links both ways; PR closing line.** Folded: owed edit of #279's body; the PR body says `Closes #292` and leaves #279 open.
15. **Ordering: no Resume block, nothing pushed.** Declined as a plan finding: the park writes the block, commits and pushes after this review, as it always does.
16. **Assumption: segment ids "not stable across builds".** Folded: "stable only while the cut token and its inputs are unchanged".
17. **Acceptance: how the release is found; a retired network.** Probed: `cut-min` retired at link 0.93.0 for `cut-min-2`. Folded: `git log -S` then `git tag --contains`; the claim stated for any network fresh cuts within FWA lines.

## Files the plan names

planning/backlog.md
research/discharge_publish.md
research/water_balance_method.md
R/wet_segment_monthly.R
R/wet_db_load.R
scripts/discharge_network_join.R
CLAUDE.md
