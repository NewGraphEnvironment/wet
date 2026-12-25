## Outcome

Backlog move 49. In the published catchment tree (`catchment/fwa/v1/segment_traits`), 53,833 stream segments carried the upstream area of a polygon whose outlet is further down their river. They now carry their own area, from the Freshwater Atlas's main-flow tree, and a new column, `area_source`, says on every row which area it holds (#373). No other value in the tree changed. The tree was built twice, compared with the one before it, and uploaded on 2026-12-25 as a correction inside `v1`; crate 0.27.0 carries the column and the rule for when a correction may stay in its version (crate#98). The published flow tables still stand on the polygon's area and are the next move (#374).

What was learned: the hard part was stating the rule, not coding it. Each restatement, in help, schema notes, research or a check's label, tended to drop one of its conditions or claim more than its source, and those were most of the review's findings. Listing every statement of the rule and checking each against all its conditions is what ended them. A check whose label names a column has to be shown reading that column: one claimed the new mark and never looked at it, and swapping the mark on a copy showed that.

## Measurement

- **The rule:** 53,833 rows (52,280 `own`, 1,553 `partial`) of 4,907,441; 37,102 of them were over 5 % off and 7,415 over double, nearly all too high (`data/checks/segment_area_compare.txt`).
- **Nothing else moved:** 0 rows differ in another column, and 0 in `log_area` outside the 53,833.
- **Falls in area going downstream:** 4,053 before, 1,773 after, 362 of those new. On the upper Bulkley, 6 before and none after; its five segments went from 1,103 km² to 1,056 km² (one) and 882 km² (four).
- **Two builds at one commit:** reports and all 246 parts byte-identical, 9 min each on a busy machine.
- **The checks can fail:** eight mutations of the built parts each turned the right check red (the table is in `findings.md`), and the count's planted break fails the three checks that rest on the class.
- **The count after the upload:** all 678 numbers equal the 2026-12-22 report's, because it now takes the polygon's area from the province run and not from the tree it checks.
- **Wrong turns kept:** the first pair of builds was stopped in its first minutes, when review found the check that did not read the new column; a rehearsal build was thrown away for a sentence in a help page that the upload guard counts as build code.

What is known is in `research/catchment_traits_segments.md`, "Segments measured further down their river".

## Evidence

Run logs: `data/logs/378/` in the main checkout on the machine that built the tree (`segment_traits_build*`, `segment_traits_publish.log`, `segment_lut_area_*`, `mutations.txt`). Reviews: `review-plan.md`, `review-round*.md` and `review-verdict.md` here.

Closed by: the pull request for branch 378-backlog-move-49-the-catchment-tree-s-are
