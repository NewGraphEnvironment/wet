# Plan review: Backlog sweep 2026-12-19 (#352)

Blockers raised: 0
Owner forks: 0

A `Plan` agent reviewed the first draft (batch 58 folded into move 45) against #352, #351, #348, #342, move 38's branch and the tree. Each finding was probed before it was folded or declined.

## Findings and verdicts

1. **Gap: batch 58's Touches line missed files.** Move 38's logger script pins its rule's commit (`rule_commit`), which an amendment moves; `CLAUDE.md` names that commit; the Bayesian alignment check's scope names the rule, the logger script and the frame script, and its rows anchor lines in the rule; move 38's logger lib test holds the frame key and the series md5; the catchment tree's `trait_code_files` names the frame script and report, and `research/catchment_traits_segments.md` records the 3 `other_line` gauges. **Folded:** each added to the Touches line, which now says each applies only where the gate's choices reach it; the alignment log named in words.
2. **Ordering: the fold into move 45 cost batch 58 waits it does not need** (PR #337, moves 40, 41, 42, 44). **Folded:** batch 58 is carried by a new move 46, waiting on 38; move 45 waits on 46.
3. **Assumption: "reassigned to its own reach" may point the wrong way.** Confirmed: `research/water_balance_method.md` lists 08KH006 and 08MH141 as side channels carrying under 20 % of their segment's observed flow. **Folded:** the gate offers keeping the river's polygon (as the catchment tree keeps `other_line`), reassigning or dropping, with that evidence.
4. **Assumption: "a score moves past the printed digits" will almost surely trigger.** **Folded:** the gate asks for a margin set first (the baseline rule's `tb_displace`, 10 °C-days, confirmed in `scripts/temp_baseline_rule.R`, or another).
5. **Assumption: `place`'s 5 candidates are a registered rule's constant.** Confirmed: `rg_snap_candidates <- 5L` in `scripts/station_regulation_rule.R`, which `scripts/temp_loggers.R` sources. **Folded:** batch 58 says looking further is a count local to `scripts/temp_loggers.R`, not an amendment to that rule.
6. **Assumption: records naming the frame `df0de9be8a` left unstated.** **Folded:** they stay as their own builds' record.
7. **Assumption: the fwapg fork's open side-channel work not waited on.** **Folded:** the `**Verified:**` paragraph says the move does not wait on it.
8. **Scope: no closures.** Agreed; the review's spot checks of #344, #317, #345 and #258 found each still open as asked.
9. **Shape:** Moves and Order rows seven cells, carry line, Members sentence: correct. The nit on the Moves row wording no longer applies (move 45's row is unchanged).
10. **Acceptance: the edited #342 "If we do it" clause was wrong** (the logger site is never scored). **Folded:** #342's "If" line is left unchanged; the new umbrella's says the gauges take their traits from the right polygon and the logger gets a stream.
11. **Acceptance: #342 contradicted itself after the reorder.** **Folded:** its `Order:` line and batch 54 name move 46 beside 37 and 38.
12. **Acceptance: #348's end state if the stream is never settled.** **Folded:** the gate asks whether #348 then closes with that reason or stays open.
13. **Acceptance: gate items written as mechanism.** **Folded:** the amendment is put as the owner's approval of a dated amendment moving the series md5, and the frame key if the frame changes; "whether `place` looks further" is out of the gate (item 5).

No finding is a stored-data or scope fork for this sweep's gate: the batch's forks are move 46's plan gate's, written into its gate.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
scripts/pcic_routed_lib.R
scripts/temp_baseline_traits.R
scripts/temp_loggers.R
scripts/station_regulation_rule.R
scripts/segment_traits_lib.R
scripts/temp_baseline_rule.R
inst/extdata/temp_loggers/nhg_15053907_placement.csv
research/water_balance_method.md
research/catchment_traits_segments.md
research/station_temperature_fill.md
