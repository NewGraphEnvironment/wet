# Code check, round 2 (#326)

## Checklist read
- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). Of `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read: no heading names a tool, shape or pattern this diff uses (about 30 headings not read).
- code-check-r.md: read "Numeric routines that err at their edge, and `round()`", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it", "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "A `data-raw/` script must load the source tree, not the installed package". About 150 headings not read.
- code-check-shell.md: no heading read; the diff has no shell code (about 110 headings not read).
- code-check-spatial.md: no heading read; the diff touches no spatial code (about 120 headings not read).

What was checked, beyond reading:
- Round 1's fix 1 ("everything that feeds it in the diagram") against the chain CSVs: `model` is fed directly by `air_reach`, `baseline`, `discharge` and `network`, and the stations, their filled records and the traits reach it through the baseline arrow labelled "all of the above and the baseline's result". The sentence holds, and the `feeds("model")` guard holds its direct feeds. The discharge arrow (from about (2.36, 1.56) to (3.71, 2.24)) crosses no box and no other arrow.
- The baseline figures against `data/checks/temp_baseline.txt`: the bundle's `baseline` is that report's runs (benchmark 97.5, blocked regression 293.9, blocked mean 412.8; leak-free 298.0 and 414.1; 209 stations, none left out, pick regression). `about()` prints 100, 295 and 415, and the guards hold the printed figures.
- The Nechako and Skeena sentences against both report extracts: the Nechako model divides air2stream's weekly change by (discharge / site mean)^a4, with discharge from PCIC's gridded baseflow and surface runoff; the Skeena report leaves discharge out because PCIC's gridded output has none for the Skeena. Both hold.
- `wet_segment_traits()`, `wet_air_daily()` and the discharge manifests answer 200 anonymously today.
- Body prose words: 1,199 at the base, 1,337 now, under the 1,350 cap.
- The logger sentence: `wet_logger_versions` holds `nhg` (Nechako) and `ubr` (Upper Bulkley), with their registries shipped.

## Findings

- **[bug]** vignettes/articles/segment-temperature.Rmd:459-460 — "[`wet_segment_daily()`] gives daily discharge at every reach". The function returns the mean flow on each day of a common year over the period (1981–2010): `doy` 1–365 per segment, 29 February folded into 28 February (`R/wet_segment_daily.R`, roxygen title and first paragraph). It does not return discharge for each day of a year. The sentence comes straight after the Nechako model's discharge, which was taken week by week for particular years (2019–2021, from the report), and it repeats the shape of the traits bullet's "daily air temperature at every reach", which is a real series of days (`wet_air_daily()`, from 1950). So a reader takes the published flows to be the same kind of input the Nechako model used. They are a seasonal normal, and whether a normal can stand in for that year-by-year input is the open question the sentence then names. A few words fix it, such as "the mean flow on each day of the year (1981–2010) at every reach". The same holds for the chain box "Discharge at every reach" only if its caption or alt text ever says "daily". The owner's issue body also says "daily discharge", so this goes to the owner.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression: the sentence drops the condition, a day-of-year mean over 1981–2010, that the function's own definition carries)

- **[fragile]** vignettes/articles/segment-temperature.Rmd:531-534 — Round 1's fix 2 changed "are to be tested" to "Three simple predictions are tested this way ...: the baseline's two, and one that adds the stream network." The third prediction, kriging on the network (#223, open), has not been run. The page says so in two other places: "Where the network lands between those is what the test measures" (line 572), and CLAUDE.md's "the page is revised when #223 and #219 have run". As written, the sentence says all three have been tested. A tense that fits the baseline's two and not the third should be split, for example: "The baseline's two predictions are tested this way ...; a third, which adds the stream network, goes through the same test."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a sentence that gained a tense change is unsupported until the source is checked)

- **[fragile]** CLAUDE.md:81 (the segment-temperature paragraph) — "(since #326 every piece but the network model is in place, discharge at every reach among them)". The chain CSV has three pieces that are not `in_place`. `model` and `gsdd_reach` are `network_model`, and `pcic` is `comparison`, the process model that is a reference and not a step in the chain. A later session that reads this as a description of the CSV could mark `pcic` `in_place`, which the article's guard `identical(comp, "pcic")` would then refuse. A fix: "every piece in the chain but the network model and its degree days is in place; PCIC's process model stays the comparison".
  - **Rule:** none

## Notes (not findings)
- `research/temperature_network_model.md`: the per-segment rows for traits and the prediction sites still say "published once anonymous reads are opened on the tree (#249)", but the catchment and air manifests now answer anonymously. This row was not changed by the branch, but the branch re-dated the file's header.

index, diff and changed files read from file
