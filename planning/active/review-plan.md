Plan review for #268 (Plan agent, 2026-12-03; each finding probed against the code before folding)

Blockers raised: 0
Owner forks: 0

## Findings and verdicts

- Gap 1, "hiding the record of a gauge" overstates filling: reproduced (`scripts/departure_site.R:535-562`: filling keeps one 5-year block as the fit window and predicts the gauge's other years from the other gauges; only borrowing leaves a whole gauge out, :782-799). Folded: the opening says "years of a gauge's record are hidden and predicted from other gauges"; the comparison article's looser sentence is not copied.
- Gap 2, a clause only after "Maxan's own five summers" implies the borrowing medians score the level: reproduced (`carry_score`, :794-800, and the report's section 3, "each centred on its mean over them"; only the filling scores are on level). Folded: the clause moves into the borrowing bullet and covers the medians and Maxan's alike, which keeps it inside #248's aim (the score read for what it is). A mechanism choice, not an owner fork; reported in the park summary.
- Gap 3, the 0.92 / 0.59 claim holds (`departure_pilot_20260717.txt:215-219`; `departure_site.R:921-931`; observed years carry the measured departures). No change.
- Assumption, the 55-word / 830 estimate does not hold: the first draft measured 759 to 805 words by the chunk's own logic. Folded: trim to stay at 800, raise the cap only if trimming cannot.
- Assumption, the "chinook salmon life history timing window" line does not apply to this article (it says "window", "migration window", "spawning window"). Folded: item reworded.
- Acceptance: nothing else reads the article's prose or cap (`tests/testthat/test-vignette_data.R` reads the rds files only; CLAUDE.md names no cap for it); the render step works from `pkgload::load_all()` (the reviewer rendered the unedited article); render to a scratch `output_dir` and check `git status` for strays; diff the rendered text, not the `.Rmd`. Folded.
- Ordering, scope: fine as listed; the "Owed at the end" tick is correct.

## Files the plan names

vignettes/short-record-flow.Rmd
planning/backlog.md
scripts/departure_site.R
data/checks/departure_pilot_20260717.txt
data-raw/short_record_vignette_data.R
vignettes/articles/flow-change-sparse-gauges.Rmd
CLAUDE.md
tests/testthat/test-vignette_data.R
