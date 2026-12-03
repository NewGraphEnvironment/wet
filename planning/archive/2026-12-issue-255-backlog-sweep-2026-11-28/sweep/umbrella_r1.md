Title: Re-verify research/runoff_prior_art.md against the products and inputs as they stand

**If we do it:** the research file that ranks BC's runoff inputs and comparison products says what is true now, with each claim marked against what wet has since measured. **If we never do:** readers of the file meet statements last checked on 2026-09-26, before the balance shipped; only the TerraClimate and isoline rows carry later notes.

## What is known

The research check (`research_check.sh`) flags `research/runoff_prior_art.md` by age alone (read 2026-12-02): Verified 2026-09-26, 1,355 prose words, no issue-headed sections. Since then the open balance shipped on CGIAR-based AET, TerraClimate runoff and the 1961–1990 runoff isolines were scored at the calibration gauges (`research/runoff_products.md`, `data/checks/runoff_products_compare_20260717.txt`), and GEOGLOWS is to be scored (#244). PR #257 added a "Scored:" note to those two products' rows without moving the Verified date; the rest is unchecked since 2026-09-26.

## The pass

- [ ] Re-read each claim tagged [S] against its source and each [I] against what wet now measures; mark the ones wet has since measured and point to where.
- [ ] Revise in place: what is known now first, with dates per section where only part was re-read; no claim dropped to shorten it.
- [ ] Revise its row in `research/README.md`, run the research check, and bump the Verified date only over what was re-read.

Placed in batch 33 (backlog move 29) beside #244, which reads the same products.
