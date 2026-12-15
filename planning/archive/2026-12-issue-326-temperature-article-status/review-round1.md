# Code check, round 1 (#326)

## Checklist read
- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped). Of `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read: no heading names a tool, shape or pattern this diff uses (about 30 headings not read).
- code-check-r.md: read "Moving prose into a code chunk hides it from tools that scan the document", "Numeric routines that err at their edge, and `round()`", "A `data-raw/` script must load the source tree, not the installed package", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it". About 150 headings not read (none names a tool or pattern in this diff beyond these).
- code-check-shell.md: no heading read; the diff has no shell code (about 110 headings not read).
- code-check-spatial.md: no heading read; the diff touches no spatial code (about 120 headings not read).

What was checked, beyond reading:
- The parser in `data-raw/temperature_vignette_data.R` (the baseline block) run against `data/checks/temp_baseline.txt` in a detached worktree: its result is `identical()` to the bundle's `baseline`. Each `^ *<run> +[0-9.]+ ` pattern matches exactly one line of the report (the by-class tables use `b.`/`lf.` prefixes and cannot match); the `stations ...; ... left out (...) N` and `Baseline: <method>` patterns match the report's lines 4 and the outcome line.
- The rebuilt bundle against the base commit's: every element `identical()` except `provenance$commit` and the new `baseline`.
- The `holdout-data` guards: rounded values 100, 295, 415; leak-free 298.0 and 414.1 within 5 of the printed figures; `round(19.5)` is 20 under half-to-even, so `about(97.5)` prints 100, and `num()` prints the rounded value itself, so the guard holds the printed figure.
- The network-model bullet against both report extracts: the Nechako model's weekly change is divided by (discharge / site mean)^a4, discharge from PCIC's gridded baseflow and surface runoff; the Skeena report says discharge was not included because PCIC's gridded output does not cover the Skeena. Both sentences hold.
- `wet_segment_traits()`, `wet_air_daily()`, `wet_segment_daily()`: exported, in `_pkgdown.yml`'s reference, and their default manifests answer 200 anonymously (both new trees' reports record a live build).
- The removed `building` class: no remaining reference in `R/`, `tests/`, `data-raw/`, `scripts/`, `vignettes/` or `inst/`; the chain test's state/registry `expect_setequal` passes. `tests/testthat/test-vignette_data.R`'s four temperature tests pass (NOT_CRAN=true, scratch worktree).
- Chain guards after the `discharge` node: `ends` is still `gsdd_station`, `gsdd_reach`; `feeds("model")` holds the alt text; the discharge arrow clears the degree-days box.

## Findings

- **[bug]** vignettes/articles/segment-temperature.Rmd:449-450 (network model bullet) — the sentence now reads "It can draw on everything above it in the diagram: the network, the stations and their filled records, the traits, air temperature and discharge at every reach, and how the baseline did." The new `discharge` box is placed at y = 1.1 (`inst/vignette-data/temperature_chain_nodes.csv`), below the network model box (y = 2.9) and beside "Degree days at every reach" at the bottom of the figure, so a reader looking at the diagram finds discharge under the model, not above it. (Air temperature at every reach was already level with the model, so "above" was loose before; discharge makes it visibly wrong.) No guard holds the positional claim. Either say "everything that feeds it in the diagram" (which `feeds("model")` already guards) or move the box above the model.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** vignettes/articles/segment-temperature.Rmd:533-537 ("How will it be tested?", unchanged by the diff) — "Three simple predictions are to be tested this way ... the baseline's two, and one that adds the stream network." The branch's new "What is still uncertain?" bullet (lines 568-572) reports the baseline's two as already tested at 209 stations, and the chain now draws the baseline as in place, so the article states both that the baseline's predictions are to be tested and that they were. Only kriging is still to come. The issue asks for the dated framing to go; this paragraph's future tense is the remaining contradiction on the page.
  - **Rule:** none

## Notes (not findings)
- The quoted figures are the blocked-CV runs, in which a whole WSC sub-sub-drainage's stations are hidden together (`scripts/temp_baseline.R` header), so "tested at 209 stations by hiding each in turn" is true in that each station is hidden once, but not one at a time. The wording is the owner's approved text (#326's body); flagged only so the reply can say it was seen.
- `research/temperature_network_model.md` still lists small-stream logger records as "being built (#215)"; outside this diff, but stale against what the article now says.

index, diff and changed files read from file
