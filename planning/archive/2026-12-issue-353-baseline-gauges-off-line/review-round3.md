## Checklist read

- code-check-python.md: in full (no Python in this diff).
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped; one or two sentences may have fallen between the chunks I printed), plus "An assertion that matches an interpolated value cannot see the claim around it" (to about 3,500 characters) and "Documentation Staleness". The other H3s not read.
- code-check-r.md, each to about 2,600 characters: "Postgres row order is never fixed unless the query fixes it, …", "`match()` treats NA as a matchable VALUE, …", "A database driver's value is not a base R type — and it fails twice", "`$` on a list partial-matches, …", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL …", "`vapply(..., USE.NAMES = FALSE)` …", "A `skip_if_not()` skips only its own `test_that()` block", "`tryCatch(warning = )` DISCARDS the value …", "Rscript reads a script as it runs, …". 9 read, the rest not.
- code-check-spatial.md, each to about 2,600 characters: "FWA lookup area follows watershed codes, …", "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place", "A name is not a key: …", "A point on a polygon edge …". 6 read, the rest not.
- code-check-shell.md: none read (no shell in this diff).

index, diff and changed files read from file (the index's preview only, its headings also being in CLAUDE.md; the diff through `git diff origin/main...HEAD` and the changed files in the worktree at HEAD, 512f6b0f).

## The mechanism behind the earlier four

Each sentence was compressed from a measurement of a named, narrow set (seven rule statistics; creeks; two sources that name the site; one package), and the compression kept the verdict and dropped the name of the set. The subject that remained ("no score", "one gauge", "the read-me", "nothing published") is the general word for a larger set that also exists in the same documents. Each reads correctly alone, and is false of the members nobody measured. So the question to put to each sentence is: what set does its subject name to a reader who has only the sentence, and did the source measure all of it? Three sentences still fail it.

## Findings

- **[severity: bug]** research/station_temperature_fill.md:116 and NEWS.md:3 — "no mean score of either pool moves by more than 0.02 °C-days" is still false. (Round 1's finding, reworded in its fix.) The script compared one statistic a run, the rule's: the mean over stations of each station's mean absolute error (largest shift 0.0189 in the gauge pool, 0.0184 in the logger pool). `data/checks/temp_baseline.txt`, "Scores by run", prints two other pool-wide means in °C-days, and both move further. I recomputed the gauge pool's regression and nearest-stations runs with the three gauges at the river's traits; the probe reproduces the stored `gsdd_mae`, `gsdd_mae_station_year` and `gsdd_bias` as they are, and the report's four `gauge_diff` values and the three gauges' errors there. For the leak-free regression, the mean over station-years (`gsdd_mae_station_year`) goes from 283.781 to 283.753, a shift of 0.028, and the mean error (`gsdd_bias`) from 1.211 to 1.175, a shift of 0.036, which changes its printed digit (1.21 to 1.18). The class means below move more still (08K, leak-free regression, 0.31). It matters because the sentence is the stated reason the baseline stands, and the research section itself quotes the mean error and station-year means. The logger pool's other means were not compared by anyone. Name the statistic: "the rule's statistic moves by no more than 0.02 °C-days in either pool".
  - The same width is in `planning/active/findings.md`, the arrangement table: "no printed digit moves" for the gauge pool holds for the seven rule statistics, not for the report's printed table (the mean error above).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** NEWS.md:3 — "Modelled flow read at their segments is the side channel's, not the river's" is false for one of the three gauges it covers. 08NM050's segment is not a side channel: the report gives edge type 1450, `main_line TRUE`, and a code of its own (300.432687.631186, a tributary of 1.28 km²), and the published 0.007 m³/s there is that connector's. The bullet's own first sentence says "a side channel or a connector"; the second drops the connector. `research/station_temperature_fill.md:116` has it right ("is not the river's"). Say "is not the river's".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:3 — "neither its holder's data package nor the package's record page says which stream it is in" is contradicted by the package as read. (Round 2's finding, reworded in its fix.) The site sheet and `Site_Metadata.txt` both name the site "Nadina River above Nadina Lake", which does say a stream; 24 of the series' sites are placed by exactly that kind of name. What the package does not do is settle it: the point it gives lies 329 m from an unnamed tributary and 799 m from the river above the lake. `research/station_water_temperature.md:79` says this correctly ("gives its name … settles neither stream"). A reader of NEWS alone is told the holder named no stream. Say that the name and the point disagree and nothing in the package or on the page settles them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing found in the script's or the test's behaviour.

## Claims walked

Verdicts: holds; FALSE or WIDE (a finding above); loose (wider than its source, harmless where it stands, no finding).

### NEWS.md

| claim | source | verdict |
|---|---|---|
| No function changed | the diff touches no `R/` file | holds |
| the three gauges whose segment is a side channel or a connector, by name | report, "Where they sit"; edge types 1100, 1100, 1450 | holds |
| measured on the river's own segment | report, second arrangement | holds |
| their catchment traits are the river's already | report, traits; largest 0.0077 of a standard deviation | holds |
| no mean score of either pool moves by more than 0.02 °C-days | report, `gauge_diff`, `logger_diff`; probe | FALSE (finding 1) |
| no verdict changes | report, both verdict texts: words the same, one printed lead 83.1 to 83.0 | holds |
| so the baseline stands | the owner's decision 5 | holds |
| flow at their segments is the side channel's | report, flow and "Where they sit" | FALSE for 08NM050 (finding 2) |
| the Nechako logger stays unplaced | no placement file in the diff | holds |
| neither the package nor the record page says which stream it is in | site sheet, `Site_Metadata.txt` | WIDE (finding 3) |

### CLAUDE.md

| claim | source | verdict |
|---|---|---|
| the record of frame `df0de9be8a` | the script refuses another | holds |
| outside every code list | no other script, test or `data-raw/` file names it | holds |
| three gauges whose segment is off its watershed's own line | enumerated over 209 | holds |
| the river's own segment by `own_line_pick()`, both pools' scores with them there and dropped | script, report | holds (it states what is scored, not by how much) |

### research/station_temperature_fill.md

| claim | source | verdict |
|---|---|---|
| best of three misses by about 295; own parameters 97; population mean 413; each the mean over 209 stations | `temp_baseline.txt`: 293.9 and 298.0, 97.47, 412.8 and 414.1 | holds |
| traits alone cannot place a reach on one side of that band | a gap of about 200 against a 100 band | holds |
| 08KH006 and 08MH141 on side channels, 08NM050 on a 12 m connector | report | holds |
| the snap matches upstream area, so their polygon and traits are the river's | `wet_station_snap()`; report, candidates and traits | holds |
| at its own segment each trait differs by under 0.01 of a standard deviation | report, 24 rows | holds |
| no mean score of either pool moves by more than 0.02 °C-days | as NEWS | FALSE (finding 1) |
| no verdict changes | as NEWS | holds |
| 08NM050 would join the lake outlets, 408 at 32 becoming 398 at 33 | report `lake TRUE`; probe 407.53 and 398.01 | holds |
| modelled flow read at their segments is not the river's | report, flow | holds |
| GSDD error is as above, in °C-days | "The answer", and the table's `gsdd_mae` values | holds |
| the regression and the nearest-stations mean both beat the population mean by more than 10 in both pools | 118.9, 116.2, 104.6, 94.4 | holds |
| the regression has the lower leak-free score | 298.0 against 319.7 | holds |
| its gap is 196.4 and 200.5, about twice the benchmark's own error | 201 % and 206 % | holds |
| removing neighbours costs 11.5 and 4.1 | 319.74 − 308.24; 297.98 − 293.86 | holds |
| parameters simulated on the real traits, folds and network, 1,600 times | the sentence it shortens; only the order changed | holds (the 1,600 not re-read) |
| so the check can fail | the three leaky pools named just before it | holds |
| kriging is scored on this frame under this rule in #223 | unchanged but for a dropped clause | holds |
| on stream order 1 or 2 one creek gauge (08LE108) and no logger site | queried: 08LE108 is East Canoe Creek, order 2; the other three on order 1 or 2 are the off-line river gauges | holds |

### research/station_water_temperature.md

| claim | source | verdict |
|---|---|---|
| the second stays unplaced | placement file unchanged | holds |
| 329 m from an unnamed tributary (51 km²), 539 m from the river's line through the lake, 799 m from the river above it (118 km²) | queried 329.4, 539.1, 798.7; `logger_candidates.log` 51.30, 118.28 | holds |
| so it settles neither stream | those distances | holds |
| nothing in the package or on its record page settles it (read 2026-12-19) | package unzipped and searched: only the site's own sheet, its row and its data file concern it; page by the fetch log and round 2 | holds |
| the site sheet and the site table give its name, point and 934 m | both read | holds |
| the read-me does not mention it | searched, no line | holds |
| the record page does not mention it and cites no report | round 2's read; not re-read (no web) | not re-checked |
| the map shows the whole Nechako watershed, one marker covering several kilometres | round 2's read of size and scale | not re-checked |
| the atlas puts the tributary at 938 m and the river at 928 m at their nearest points | queried 938.532 and 928.5 | holds, truncated (938.5 rounds to 939) |
| it can be placed if the holder says which reach it is in | a statement of intent | holds |

### research/catchment_traits_segments.md

| claim | source | verdict |
|---|---|---|
| 206 `own` and 3 `other_line`, whose traits are the river's | report | holds |

### scripts/temp_baseline_own_line.R, header

| claim | source | verdict |
|---|---|---|
| changes no frame, no score and no published tree, and no code list names it | the script writes its report and `data/temp_baseline/own_line/`; no other file names it | holds |
| refuses another frame | `own_line_frame` check | holds |
| the snap picks by area, so the polygon is the river's; the segment is whichever nearby stream's nearest point falls in it | report, candidates | holds |
| the river's own segment: named stream, own line, polygon, area within the tolerance, nearest | `own_line_pick()` | holds |
| gauge scoring restated; logger scoring by `tbl_frame()` and `tbl_score()` | code | holds |
| must first reproduce both reports' statistics and verdicts, else it stops | the loop over `base`, and the 1e-12 check against the stored scores | holds (the rule's seven statistics, which the next paragraph defines) |
| moved: a rule statistic that prints differently, or a verdict whose words change; set before any score was read here | `moved()`; `task_plan.md`, decision 2 | holds |
| the plant must move that gauge's own error and the unrounded statistics | the code asserts the regression's, in both pools; the benchmark and the population mean cannot move and did not (`own_line_plant.log`) | loose: "the regression's unrounded statistics" |
| byte-identical on a rerun against one published build | `own_line_run1.log`, `own_line_run2.log`, by rounds 1 and 2 | holds |
| report footer: "the as-it-is arrangement reproduces both committed reports" | statistics and verdict text only, not the class tables | loose: the sentence before it names the statistic |

### planning/active/findings.md (numbers only)

| claim | source | verdict |
|---|---|---|
| gauge pool "no printed digit moves; largest shift 0.019" | true of the rule statistics | WIDE (finding 1) |
| logger pool +0.017, +0.018, +0.002; dropped +1.86, +1.89, +1.40, +1.98, +4.89 | report | holds |
| each gauge's own regression error moves by 0.1 to 2.5 | 0.14 to 2.47 | holds |
| flows 0.28, 221, 240; 0.99, 8.9, 6.6; 0.007, 21.0, 16.8 | report | holds |
| lake outlets 408 to 398, elsewhere 278 to 279 | probe 278.18 and 279.21 | holds |
| the plant moved 176.76 to 175.94, and the unrounded statistic in both pools | `own_line_plant.log` | holds |
| the picker's test fails 3 checks with the own-line test dropped | `own_line_defect.log` | holds |
