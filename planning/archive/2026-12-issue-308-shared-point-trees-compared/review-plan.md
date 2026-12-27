# Plan review for #308 (backlog move 42)

Blockers raised: 0
Owner forks: 0

Reviewed 2026-12-19 by a Plan agent against the issue bodies and the code; each finding probed before it was folded. Every folded finding is in `task_plan.md`.

## Findings

- Gap, folded: `trait_check_points()` would double-count a missing row beside the script's `+ length(pt_ids) - nrow(geo)` term, and `largest = max(d_pt)` is NA on the same input. Verified at `scripts/segment_traits.R:352-355` and `scripts/air_publish_lib.R:226-231`. The function takes `(stored, recomputed)` by id, the term goes, `largest` uses `na.rm = TRUE`, and `trait_point_tol` is declared in the lib.
- Gap, folded: the wiring in `scripts/segment_traits.R` cannot run in this move (fwapg and the province run), so a parse test holds it.
- Gap, folded: the comparison counts an exact (`!=`) difference as well as the `apc_tol` ones, treats NA as differing, and writes its report before exiting non-zero.
- Gap, folded: the manifest digest is taken over the whole catalog (322 air parts, 246 `segment_cell`) as `read_tree()` does, then filtered; remote verification is a HEAD check of size and ETag.
- Gap, folded: the catchment report's name carries the province run key; the script takes the one `segment_traits_*.txt` and stops unless exactly one matches; both reports are read from git at HEAD.
- Gap, folded: the PR also carries `Fixes #308`, and row 42 of `planning/backlog.md` is ticked after the merge.
- Gap, folded: `CLAUDE.md` "Published by wet" lists only the discharge prefix; both trees join it.
- Gap, folded: the lib's file header and the comment above `trait_code_files` also say the lib is catchment-only.
- Assumption, folded: #249's body asks nothing about timing (the promise is in the research file and the backlog entry); the timing run asserts the segments returned, tries a second group, and records no machine or place.
- Scope, folded: the PR names the departures from the backlog row's touches.
- Ordering and Acceptance: sound; the owed note now names both BUILDs.
- Declined: none.

## Files the plan names

scripts/segment_traits_lib.R
scripts/segment_traits.R
scripts/air_point_compare_lib.R
scripts/segment_point_trees.R
scripts/air_publish_lib.R
scripts/air_point_compare.R
tests/testthat/test-segment_traits_lib.R
tests/testthat/test-air_point_compare_lib.R
CLAUDE.md
research/catchment_traits_segments.md
research/air_temperature_segments.md
research/temperature_network_model.md
research/discharge_publish.md
research/README.md
planning/backlog.md
