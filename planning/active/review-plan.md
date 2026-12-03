# Plan review of #255 (backlog sweep 2026-11-28), 2026-12-02

Blockers raised: 3
Owner forks: 2

A Plan agent read the report, the draft backlog and the six bodies against the issues, the merged PRs and the tree. Each finding was probed before it was folded or declined.

## Blockers

- **B1, #76 against the owner's deferral.** Confirmed: #133 was closed on 2026-10-27 with the owner's decision that 08KD006's new snap waits for the next HYDAT release's refit, and `research/station_snap.md` says so. Folded: #76 stays a single with that reason; riding move 28 is open decision 4.
- **B2, a private repository named in public text.** Confirmed: that repository is private. Folded: the new Verified paragraph, Order row 14, the research issue body and findings.md name the research check without its owner, and the clause on an upstream draft there is dropped.
- **B3, two gauges said to move where one does.** Confirmed (fwapg's issue 39, `research/station_snap.md`: only 08KD006 moves). Moot once #76 left the batch; findings.md states it correctly.

## Ordering

- **O1, move 29 reads the fit move 28 replaces.** Confirmed (`scripts/runoff_products_compare.R` reads `cv_aet-cfu.rds` and `monthly_values.rds`). Folded: move 29 waits on 28; batch 27 says `scripts/scenario_basis.R` does not wait on move 28 (corrected at code-check rounds 2 and 3: it reads only the gauge table of `monthly_values.rds` (segment, area, observed and routed flow), not the fit).
- **O2, batch 37's thin Touches.** Folded in words: the reader, catalog and loader changes and the report named at the plan gate; whether the station recipe becomes a shared function (a clash with move 31) is in its gate. No wait added: the clash exists only if the plan chooses to edit the recipe.
- **O3, #224 may reach `R/wet_station_daily.R`.** Folded: batch 22 files any such defect as its own issue.
- **O4, moves 31 and 32 read the province run move 28 replaces.** Folded as a sentence in batches 32, 36 and 37.

## Gaps

- **G1** batch 32: added `scripts/discharge_publish.R`, `scripts/wb_fit_accept.R`, `scripts/wb_fit_lib.R`, `scripts/wb_zone_candidates.R`, its library's test, the ten per-variant validation reports and the chinook sites bundle; move 16's record and the chinook chain are gate items. `research/station_snap.md` not added, since #76 left the batch.
- **G2** batch 33: added the registered rule and its test.
- **G3** batch 36: added the baseline's rule and its test.
- **G4** batch 35: added `R/wet_temp_daily.R` and the series' report in words.
- **G5** batch 37: folded with O2.
- **G6** PR #254's other owed items: #223's multi-outlet line goes into step 7's edit of #239; #217's body and #214's checklist are left to the owner, who holds both decisions.

## Assumptions and acceptance

- **A1** #76 needs a migration and more: moot with #76 a single; open decision 4 says riding needs the migration first and moves ties for every caller.
- **A2** the research issue body now says PR #257 added notes to two rows.
- **A3** move 28's rank rests on what it ships and on move 29 waiting on it.
- **A4** the "clash with nothing" sentence is corrected.
- **A5, A6** #137's and #215's single lines aligned.
- **A7** the Order rows carry their sections' gate items.
- **A8** umbrella 29 says one report, not one research file.

## Scope

- **S1** #253 behind #251's hand fetch: open decision 5.
- **S2** folded with B1 and A1.

## Files the plan names

planning/backlog.md
planning/active/sweep/backlog_draft.md
planning/active/sweep/umbrella_28.md
planning/active/sweep/umbrella_29.md
planning/active/sweep/umbrella_30.md
planning/active/sweep/umbrella_31.md
planning/active/sweep/umbrella_32.md
planning/active/sweep/umbrella_r1.md
planning/active/findings.md
