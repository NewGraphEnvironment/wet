# Enumeration that ended the review (#365)

Rounds 3, 4 and 5 each found a defect inside an earlier round's fix, so the review ends by enumeration, not by a quiet round.

- **The set:** every sentence and table cell this branch wrote or changed in `planning/backlog.md` and in the bodies of #239, #341, #342, #363, #364 and #366, split by script. Round 4 gave all 248 a verdict (`review-round4.md`, "Enumeration"): one finding, fixed. The 10 changed after round 4 are below, taken by script as the fragments absent from the file and #366 at the commit round 4 read (b24835a8).
- **What round 5 changed:** the list of what a discharge republish reruns fell short twice, so it was cut and the batch now takes it from two searches. This last step was checked by the building session, not by a sixth reviewer.

| changed fragment | verdict | evidence |
|---|---|---|
| Order row 60: the discharge tables, "rerunning what reads it", the frame change | ok | the three costs are batch 60's own, below; batch 58 names the amendment |
| a republish leaves every output that read the build before it to be rerun or named as its record | ok | batch 40's gate took the same two routes |
| the list comes from two searches, not from the text | an instruction | |
| search 1: callers of the five functions, and readers of the loaded table | ok | run over `scripts/`, `data-raw/`, `vignettes/` and `README.md`: finds each reader rounds 4 and 5 named (`departure_site.R`, `segment_group.R`, `pcic_coverage.R`, `channel_scale_pilot.R`, `station_regulation.R`, the bundle scripts), and the README's example, which the first wording missed; `scripts/discharge_network_join.R` reads the loaded table |
| search 2: readers of the bundles, the README's figure among them | ok | finds `gauge_monthly_compare.R`, `data-raw/readme_figure.R`, `wally_compare.R`, `runoff_products_compare.R` and both articles |
| move 25 reruns the coverage report, which refuses until the publish report on its branch is the live build's | ok | batch 27's Touches; `scripts/pcic_coverage.R:57` calls `vd_published()`, which stops at `scripts/vignette_data_lib.R:80` |
| a catchment or air republish reruns the point comparison, which expects one catchment report | ok | `scripts/segment_point_trees.R:27-28`; it holds both trees' digests |
| Touches: the two searches' outputs, the point comparison's report | ok | the paths exist |
| the gate: "in this move, with the reruns a republish needs, or as its own issue" | a decision left open | |
| #366's introduction: the coverage report shared with move 25 | ok | as the row on move 25 |
