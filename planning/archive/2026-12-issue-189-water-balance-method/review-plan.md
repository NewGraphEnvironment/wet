# Plan review for #189 (research/water_balance_method.md, #261)

Blockers raised: 0
Owner forks: 0

Findings (a Plan agent, read-only, 2026-12-02), each probed:
- Gap, folded: no destination map for moved blocks; no archive exists for #14, #44, #47 (confirmed by `ls planning/archive`). Phase 1 now has the map and the fallback.
- Gap, folded: citers missing (`scripts/runoff_products_rule.R:103`, `research/runoff_products.md`, `research/temperature_bayesian_alignment.md`, CLAUDE.md's lines) and `departure_pcic.R`'s #58 claim. Confirmed by grep; added to Phase 3.
- Gap, folded: the #261 spec was only a pointer; copied into `findings.md`.
- Ordering, folded: claim table before moves; commit after Phase 2.
- Ordering, declined: "research_check.sh is not in the repo". It is in soul's published tree (`skills/_shared/`), where `soul_published_tree` finds it; the plan says so.
- Acceptance, folded: heading-count grep, header says what was re-read, per-section Verified lines.
- Scope: `wb_score_md5.R` hashes scripts, not the note; noted in Phase 3.

## Files the plan names

research/water_balance_method.md
research/README.md
research/station_snap.md
research/runoff_products.md
research/pcic_scenarios.md
research/temperature_bayesian_alignment.md
research/monthly_error.md
planning/backlog.md
planning/archive/2026-11-issue-189-research-around-current-state/README.md
planning/archive/2026-11-issue-189-research-around-current-state/numbers_check.py
CLAUDE.md
scripts/wb_cv_lib.R
scripts/wb_fit_accept.R
scripts/wb_gate_rule.R
scripts/wb_aet_compare.R
scripts/departure_pcic.R
scripts/pcic_coverage.R
scripts/runoff_products_rule.R
scripts/discharge_publish_lib.R
vignettes/segment-discharge.Rmd
data/checks/wb_aet_compare_20260717.txt
