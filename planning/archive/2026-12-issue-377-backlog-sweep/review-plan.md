# Plan review: #377, 2026-12-24

Blockers raised: 0
Owner forks: 0

One Plan reviewer, read-only, over the plan, the patch, the two issues, the open batches and the code they name. 10 findings, each probed before it was folded. All folded. The reviewer labelled findings 1 and 2 as the owner's to decide; both are questions for move 49's own plan gate, where batch 63 now puts them, and nothing in this sweep's build turns on either, so none is under an open decision here.

1. **Scope, folded into batch 63's gate.** `research/discharge_publish.md` says a dataset version bumps when a column changes meaning, with `v2` beside `v1`. Whether this is a correction inside `v1` or a `v2` is asked once, for both trees.
2. **Ordering, folded into batch 63 and its gate.** The two published trees agree on these segments today and disagree between the two uploads. Upload when built and say so, or hold until batch 64's.
3. **Gap, folded.** `chk_shared` in `scripts/segment_traits.R` counts `log_area` in each polygon's one set of traits, so the build would fail it. Batch 63 names it, and the help and research sentences that say the same.
4. **Gap, folded.** The counting script takes the polygon's area from the province run's `upstream_area_m2`, not from the flow tables, which stop giving it at batch 64's upload.
5. **Gap, folded.** Batch 64's Touches gain the discharge receipt, `research/segment_group.md`, `research/pcic_coverage.png` and, if PR #337 has merged, its three reports.
6. **Gap, folded.** Batch 64's help edits stale PR #337's inputs cache once it has merged. Said in the batch and in the lane note.
7. **Assumption, folded.** The article's scripts read routed PCIC alone at the calibration gauges, so #374's expectation about their checks is corrected in batch 64.
8. **Assumption, folded.** 603 changed sources holds only if the balance's depth of runoff is kept.
9. **Acceptance, folded.** The watershed parts are shown unchanged by their own md5s, since the build prints one total.
10. **Acceptance, folded.** Both gates now give the owner choices, with what each changes and what undoing it takes.

Held, by the reviewer's own checks: every count quoted from the area report, the 42 placed issues, every ask of both issues, the counting script going blind, the exclusion list's test, the air tree's staled code list, both live digests, the rebuild costs, two moves over one, both waits, the lanes with no `UNKNOWN`, 0 closures, the patch matching the draft, and no private name.

Not checked by the reviewer: move 25's listing count and the research check, both read in this session.

## Files the plan names

planning/backlog.md
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/segment_lut_area.R
scripts/segment_lut_area_lib.R
scripts/segment_output.R
scripts/segment_daily_output.R
scripts/discharge_publish.R
scripts/discharge_publish_own.R
scripts/segment_group.R
scripts/air_publish_lib.R
scripts/pcic_coverage.R
scripts/station_regulation.R
data-raw/segment_vignette_data.R
data-raw/monthly_vignette_data.R
data/checks/segment_lut_area.txt
inst/receipt/discharge_fwa_v1.yaml
inst/receipt/catchment_fwa_v1.yaml
R/wet_segment_traits.R
R/wet_segment_monthly.R
R/wet_segment_daily.R
research/discharge_publish.md
research/catchment_traits_segments.md
CLAUDE.md
