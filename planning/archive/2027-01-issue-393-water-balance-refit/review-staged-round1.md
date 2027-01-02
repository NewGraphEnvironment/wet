# Review of the staged diff, round 1

## Checklist read

- `code-check-python.md`: in full. The diff has no Python.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and five more: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Test the cold/create path of idempotent code, not just the warm no-op". 20 headings not read.
- `code-check-r.md`: 13 headings: "Tests that silently do not run", "Cross-function consistency for label/string normalization", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "A database driver's value is not a base R type — and it fails twice", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`data.frame()` recycles a scalar against a zero-length column", "`paste()` with a zero-length argument returns length ONE, not zero". 129 not read.
- `code-check-spatial.md`: 3 headings: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone". 100 not read.
- `code-check-shell.md`: none of 79. The diff has no shell script.
- Limits: very long lines of these sections were cut when printed. From the index file every heading was read, not every first sentence. The diff was read in full. Of the changed files, `scripts/wb_province.R`, `scripts/wb_validate.R` and `research/temperature_bayesian_alignment.md` were read around their hunks only.

With those limits: index, diff and changed files read from file.

## Findings

- **[severity: bug]** man/wet_wb_fit.Rd:34-39 — the staged help page is not what `R/wet_wb_fit.R` generates.
  - The roxygen (R/wet_wb_fit.R:5-8) reads "on each zone's upstream share `z_k` and on `zp_k`, the upstream mean of precipitation weighted by that share". The Rd still holds an earlier draft: "and the upstream mean of precipitation weighted by the zone's share `zp_k`", which names `zp_k` as the share. It is the precipitation term.
  - Checked: `roxygen2::parse_file()` on the staged source returns the first wording, and the staged Rd holds the second. The `\item{d}` text and the other two Rd files do match their source.
  - Why it matters: the published help misnames a predictor, and the next `devtools::document()` leaves an unrelated change in the tree. Rerun `devtools::document()` after the last wording edit and stage the result. The Rd is not in the scores' hash list, so this alone costs no rescore.
  - **Rule:** code-check.md "A shared working tree, and what generators leave in it"

- **[severity: fragile]** R/wet_wb_fit.R:6-7 and 25-26 (hashed into every score; copied to man/wet_wb_fit.Rd and man/wet_wb_pooled.Rd) — "upstream mean of precipitation weighted by that share" and "upstream mean of annual P weighted by that share" describe a different quantity on their usual reading.
  - A mean weighted by the share is sum(z P a) / sum(z a). The code is the upstream mean of the product, sum(z P a) / sum(a): `zp <- sh * lay[["p_yr"]]` at scripts/wb_province.R:243, then the area-weighted upstream mean.
  - Probe: two equal cells upstream, one wholly in zone k at 1,000 mm and one outside it at 400 mm. The code's `zp` is 500; the mean of P weighted by the share is 1,000.
  - Why it matters: the text documents what a caller must supply as `d`. A caller who builds the weighted mean gets a wrong adjustment wherever a basin's share is under 1. The replaced words ("zone-masked P") did not have this reading. Wording such as "upstream mean of the share times annual P" says what `scripts/wb_province.R` already says ("share * p_yr"). The plan's own Phase 1 text carries the same phrase. Because the file is hashed, a fix after the scores costs a rescore, so it is cheap only now.
  - **Rule:** none

- **[severity: fragile]** scripts/wb_release_changes.R:91-92 — on a refit of the release already published, the major rivers' "published" column would be the new fit's own.
  - Both columns are read from `wb_report("wb_output", ...)`, one for `old_release` and one for `release`. When the two are equal it is one file, which `scripts/wb_output.R` has just rewritten, so every river prints equal old and new ratios under "published" and "new". Nothing stops it: the only guard compares scoring md5s, which differ on such a refit.
  - It does not affect this plan's run, whose new release is later than the published one, provided the published release's tracked report is in place as decision 4 says. `scripts/wb_refit_accept.R` meets the same case by reading the old report from git at the merge base. A stop when `old_release` equals `release` would be enough here. Found by reading; not run.
  - **Rule:** code-check.md "Verification that reads its own output"

## Checked and holding

- The reworded headers of `R/wet_zone_soft.R` and `scripts/wb_province.R` against `wet_zone_soft()`: weight 1 at distance 0, 0 at half the band, share the weight over the sum.
- `sta_segments()` and `sta_area()` against `sfl_seg_sql` and `sfl_group_segments()`: the same joins, own-line test, code order and class. The database test comparing them passes here, as do both new test files (0 failed, 0 skipped).
- The pick in `scripts/pcic_routed_compare.R`: routed depth over the polygon's area against the held-out depth is `scripts/segment_output.R`'s comparison of flows before it scales.
- Readers of the gauge's area in the scripts Phases 4 and 5 run: `scripts/wb_aet_compare.R:213`, `scripts/wb_shape_daily.R:349`, the leak share in `wet_cv_folds()`, and `with_predictors()` for the test gauges in `scripts/wb_pooled_test.R` and `scripts/wb_share_donor.R`. `scripts/wb_output.R` and the segment tables read the run's polygon areas.
- Readers of the changed reports: they match on the `routed:`, `table:`, `all` and `HYDAT release:` lines, which keep their form. The added three-decimal line matches none of those patterns.
- `related_pairs` at scripts/wb_cv_lib.R:248 is the line the alignment table names.
- `publish_own`: the trace in `tests/testthat/test-publish_own.R` was read, not rerun; the headers and write calls of the scripts added were read, and none writes a segment table.
- Private text: the added lines were searched for home-directory paths, addresses, remote-login commands and bucket paths. None found.
