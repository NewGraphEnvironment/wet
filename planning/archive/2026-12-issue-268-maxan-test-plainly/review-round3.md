## Checklist read

code-check-python.md in full (no Python in this diff); code-check.md Mechanisms prose ("A guard that fails toward pass", "One fact derived twice", "A proxy is not the property", "A guard's scope, escape hatches, and remedies" and the others by heading), applied to a prose-only diff.

Checks run:
- Wordcount chunk logic run on vignettes/short-record-flow.Rmd: body prose 799 words; `cap <- 800` is unchanged (identical on main, line 470). The chunk's stop() would not fire.
- `git diff main...HEAD --stat`: only vignettes/short-record-flow.Rmd and planning/active/{findings,progress,review-plan,task_plan}.md; no stray files (review-round1.md is untracked, a reviewer file).
- Readers of the article's prose or cap: tests/testthat/test-vignette_data.R reads the rds bundles only (lines 227, 251); data-raw/short_record_vignette_data.R guards the numbers (obs_nse vs the report), not the prose; CLAUDE.md names no cap for this article. Nothing scans the changed sentences.
- Other copies of the facts the edit states (grep outside planning/archive: README.md, research/*.md, CLAUDE.md, other vignettes, inst/, data-raw/): vignettes/articles/flow-change-sparse-gauges.Rmd:578 ("hiding a gauge's own record and predicting it from its neighbours") is looser but consistent; research/station_flow_departure.md:86 ("Maxan scores 0.92 over its five years") and the pilot report (departure_pilot_20260717.txt:215-219, "centred departures... over Maxan's observed years") agree with "year-to-year pattern, centred on its own mean over the years scored"; scripts/departure_site.R carry_score (centres obs and carried on their own means over the scored years) and :931 (obs_nse centred) match the new clause. The filling bullet (record cut to five years, filled back, scored on years lost) matches "years of a gauge's record are hidden, predicted from other gauges". No copy contradicts the edited article.

## Clean
