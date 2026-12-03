Title: Backlog move 29: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read

**If we do it:** a global per-reach flow product that covers every BC river is scored against our gauges under the rule the other runoff products were, the text on terra's exact extract says what was measured, and the research file that ranks the comparison products is re-read. **If we never do:** GEOGLOWS stays unchecked at our gauges, three places keep stating an inferred cause as fact, and `research/runoff_prior_art.md` keeps statements last checked on 2026-09-26.

Order: `planning/backlog.md`, move 29. Run `/planning-init <this issue>`: one phase per batch, one PR. It starts once moves 12 and 28 have merged: move 12 edits `research/README.md` and `CLAUDE.md`, and the runoff products report reads the shipped fit, which move 28 replaces, so the report is rebuilt once, on that fit, with all three products beside it.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 29, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 33: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read

**Why here:** one runoff products report, rebuilt once, serves all three. #244 scores GEOGLOWS v2's uncorrected retrospective flow through a crosswalk to TDX-Hydro reaches, under the rule `scripts/runoff_products_rule.R` registers, with its rows in the disagreement log. #258 rewords the comment in `scripts/runoff_products_compare.R`, which moves the report's code line, so the report is rebuilt once for both. #9101 re-reads the file whose ranked list includes GEOGLOWS.

**Touches:** `scripts/runoff_products_compare.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `research/runoff_products.md`, `research/runoff_prior_art.md`, `research/README.md`, `CLAUDE.md`, `data/checks/runoff_products_compare_20260717.txt`, a new `scripts/geoglows_crosswalk.R`

**Decided at the gate:** the crosswalk's eligibility rule (the reach's drainage area within 10 % of the gauge's accumulated FWA area) and its tests, registered before any flow is read, as a dated amendment to the registered rule; GEOGLOWS in the existing script or its own; the attribution its licence asks for.

| issue | title |
|---|---|
| #244 | Score GEOGLOWS v2's retrospective flow at the calibration gauges, through a TDX-Hydro reach crosswalk (backlog move 27) |
| #258 | Say what was measured about terra's exact extract on a projected CRS, not an inferred cause |
| #9101 | Re-verify research/runoff_prior_art.md against the products and inputs as they stand |
