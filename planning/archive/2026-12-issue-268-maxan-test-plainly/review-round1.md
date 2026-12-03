## Checklist read

- code-check-python.md: in full by index (no Python in the diff).
- code-check-r.md: headings read for knitr/inline-code and prose-scanning shapes ("Moving prose into a code chunk hides it from tools that scan the document", "knitr and pandoc rewrite a caption", "A duplicate knitr chunk label fails the build"); the remaining headings (about 150) not read, none names a tool or shape this prose edit uses.
- code-check-shell.md, code-check-spatial.md: index only; no shell or spatial code in the diff.
- code-check.md: prose of the H3s under "## Mechanisms" read for "One fact derived twice", "A proxy is not the property", "A guard's scope, escape hatches, and remedies"; the rest not read.
- index, diff and changed files read from file.

## Clean

Claims checked against the code and report:

- Borrowing bullet, "each series centred on its own mean over the years scored": holds for the 31-gauge medians (`carry_score`, scripts/departure_site.R:794-800, centres obs and carried on their means over `intersect(o$year, a$year)`, then `wet_nse`; report section 3 line 146 says the same) and for Maxan's (obs_nse, :921-931, `ov` = Maxan's 5 observed years, both centred). The bundle's `carried_median` is the median column of the carried-score row and `maxan_carried` the report's obs NSE, guarded by `near(m$obs_nse, t2[2])` (data-raw/short_record_vignette_data.R:192).
- Opening sentence, borrowing: each gauge is left out and its years predicted from the other gauges' departures; true. Filling: `pseudo_run` (:533-562) keeps one 5-year block of the gauge, predicts the gauge's other years (`held`) and scores those; "years of a gauge's record are hidden, predicted from other gauges, compared with what it measured" is true (the 5-year block also enters the fit, which the filling bullet already says: "cut to five years at a time"). The wording "years of" rather than "the record" is the accurate one.
- Body prose measured 799 words with the chunk's own logic, under the 800 cap; the new text adds no inline-code, chunk or label changes, no footnotes, no issue pointers or dated words.
- "year-to-year pattern of departures": a centred NSE also penalises a wrong amplitude, so "pattern" is a fair plain reading, not a misstatement; not reported as a finding.
