# Task: Backlog move 30: The Maxan article's test said plainly (#268)

Member issue #248: Maxan article: say plainly that both routes are tested by hiding known records, and what the score on Maxan's own summers measures.

**If we do it:** a reader of the Maxan article sees at once that both routes were tested by hiding records at gauges whose flow is known, and reads the score on Maxan's own five summers for what it is. **If we never do:** a careful reader asks whether the estimates were ever checked against known data, and the 0.92 / 0.59 on Maxan's summers can be read as an accuracy of the level when it scores only the year-to-year pattern.

Order: `planning/backlog.md`, move 30 (batch 34). One phase, one PR. `vignettes/short-record-flow.Rmd`, section "How can five summers say this?" (lines 323–363).

Measured (read, not assumed):
- `scripts/departure_site.R:921-931` and `data/checks/departure_pilot_20260717.txt` ("The two routes as centred departures"): `obs_nse` is the NSE of the carried departures against Maxan's measured departures over its 5 observed years (`ext_yr` excluded), both centred on their own mean over those years, since Maxan has no 1981–2010 baseline. It scores the up-and-down pattern, not the level, on five years.
- The comparison article states the test in one sentence: "Both routes are scored by hiding a gauge's own record and predicting it from its neighbours." (`vignettes/articles/flow-change-sparse-gauges.Rmd:578`).
- Body prose is 759 words against the cap of 800 (`wordcount` chunk, `short-record-flow.Rmd:456-472`); no test or script reads the article's prose (only the two bundle scripts name it, for data).

## Decided at the gate

- Mechanism: wording edit only, in the article's `.Rmd`; no rerun, no bundle change, the guards on these numbers (`short_record_vignette_data.R`, the `how-data` chunk) stay as they are (#248).
- The article's word cap is raised only if the two clauses need it: the first draft measured 805 words (cap 800), so trim first; any raise is to the measured count rounded up, no more.

## Phase 1: Say the test plainly in the Maxan article

- [x] Open the section with the test, replacing "Two routes fill the years Maxan Creek was not measured, each scored at gauges with fuller records." with: "Two routes fill the years Maxan Creek was not measured. Both are tested by hiding records at gauges whose flow is known: years of a gauge's record are hidden and predicted from other gauges, then compared with what the gauge measured." (The review found "hiding the record" too wide for filling, which hides the years outside a 5-year block, `scripts/departure_site.R:535-562`; so the sentence says "years of a gauge's record", and the comparison article's looser sentence is not copied.) Keep "gauges whose flow is known" (the old sentence's only statement that the tests were at other gauges) and the next sentence ("A score of 1 is a perfect match, ..."). The bullets keep their detail.
- [x] Say in the borrowing bullet what its scores compare, for the medians and Maxan's alike (the review found a clause placed only after "Maxan's own five summers" would imply the medians score the level, when `carry_score`, `scripts/departure_site.R:794-800`, centres every gauge on its own mean too; only the filling scores are on level): "Leaving out each of N gauges in turn and comparing the year-to-year pattern of departures, each series centred on its own mean over the years scored, it scored a median of ... and ... on Maxan's own five summers." Check it reads once in the rendered page, with the inline numbers unchanged by value.
- [x] Count body prose with the `wordcount` chunk's logic before and after the two edits (759 before; the review measured 805 for the first draft). Trim wording to stay at 800; raise `cap` only if trimming cannot, to the measured count rounded up, saying so in the commit message. CLAUDE.md names no cap for this article, so nothing else moves.
- [x] Respect the article's conventions: no issue pointers or dated words in prose, no footnotes; the article says "window", "migration window" and "spawning window" and the new text uses none of them (the "chinook salmon life history timing window" rule is the comparison article's).
- [x] Render `vignettes/short-record-flow.Rmd` (`pkgload::load_all()` then `rmarkdown::render()` to a scratch `output_dir`, which the review showed works here; the bundle is unchanged; `git status` clean of strays before the commit); the chunk's `message("body prose: N words")` and every `stopifnot` pass. Strip the HTML to text before and after and diff the rendered text (not the `.Rmd`): only the two edited passages differ.
- [x] `/code-check branch`, then `/planning-archive` and `/gh-pr-push` (PR body `Closes #268` and `Closes #248`, outside any code span).

## Owed at the end (reported, done after merge)

- [ ] Tick move 30's box and its batch 34 line in `planning/backlog.md` (`- [ ] Carried by move 30, #268`) at the merge, as the move order's bookkeeping.

## Validation

- [x] Article renders; `wordcount` chunk passes at the stated cap (799 of 800, cap unchanged)
- [x] Text diff of the rendered article shows only the two intended passages
- [x] `/code-check` clean (3 rounds, clean)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: render the article before and after and diff the stripped text; read the opening of the section and the borrowing bullet as a reader who has not seen the comparison article: the test is stated before any score, and the two Maxan numbers are labelled as pattern, not level, on five years.
