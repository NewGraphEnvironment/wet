## Checklist read

Read in full: code-check-python.md (no Python in the diff; nothing applies). Index of the rest scanned; read the prose of every H3 under code-check.md "## Mechanisms" (guard fails toward pass, proxy is not the property, verification reads its own output, guard scope, one fact derived twice, etc.) and the "Documentation Staleness" / "assertion that matches an interpolated value" sections. Read the vignette in full, the diff, the rendered text at /tmp/w268/after/short-record-flow.html, and the code the sentences describe (scripts/departure_site.R `pseudo_run` :535-562, `carry_score` :794-800; data/checks/departure_pilot_20260717.txt "The two routes as centred departures").

Checks run:
- Body-prose count by the wordcount chunk's own logic, run on the current .Rmd: 799 words (cap 800). Passes, with one word of margin.
- Rendered paragraph reads as the source does; inline numbers (21 and 31 gauges, 0.50/0.42, 0.63/0.49, 0.92/0.59) are unchanged in value and sit where the text expects them.
- "Years of a gauge's record are hidden, predicted from other gauges and compared with what it measured" against the filling route: `pseudo_run` keeps one 5-year block of the gauge as the fit window and predicts the gauge's other years from the other gauges, scored on those held-out years. The bullet's own wording ("cut to five years at a time, filled back out and scored on the years it had lost") says the same thing, so the opening sentence is true for it and for the borrowing route (whole gauge left out, `carry_score`). It is a short form, not a contradiction: a lay reader meets the 5-year detail in the very next bullet.
- "Hiding records at gauges whose flow is known" fits both bullets (filling hides a gauge's years outside its block; borrowing leaves a gauge out; Maxan's five summers are known flow the borrowed departures never saw).
- Scale sentence ("1 is a perfect match, 0 is no better than calling every year typical") still holds for the centred scores: with each series centred on its own mean over the years scored, a score of 0 is the mean-of-the-series predictor, i.e. "every year typical". Holds for the level-scored filling medians too.
- Borrowing bullet grammar with inline code: the rendered sentence parses; the numbers follow "it scored a median of ... in the migration window and ... in the spawning window, and ... and ... on Maxan's own five summers".

## Clean

No claim the text makes is unsupported by the code or reports it describes; no chunk or render logic is affected; the 800-word cap holds at 799.

Non-blocking observations (not defects; take or leave):
- vignettes/short-record-flow.Rmd:352-354 — "Leaving out each of N gauges in turn and comparing ..., each series centred on its own mean ..., it scored" keeps a participial opening whose subject is the test, not "it" (the route); and "each series" has no named antecedent for a reader who has not seen the comparison article (the measured and the borrowed departures). The meaning is recoverable from "year-to-year pattern of departures", so this does not mislead. Rule: none.
- vignettes/short-record-flow.Rmd:472 — the cap has one word of headroom, so any later wording edit in the body trips the stopifnot; deliberate (plan said raise only if trimming cannot), noted only. Rule: none.
