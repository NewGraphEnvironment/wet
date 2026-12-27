# Code-check round 4 (#299)

## Checklist read

- `index`: opened first; its Python section and the first part of its R section read with first sentences, the shell, spatial and `code-check.md` sections by heading, the rest of R through the same index in the repo's `CLAUDE.md`.
- `code-check-python.md`: read, less a few lines lost between two calls inside its second rule (no Python in the diff).
- `code-check-r.md`: 11 of 136 headings read (125 not), each to its first 2,200 bytes: `system2(stdout = TRUE)`; `download.file(quiet = TRUE)`; `$` on a list partial-matches; Rscript reads a script as it runs; `tolerance` in testthat; A `skip_if_not()` skips; `on.exit()` at a script's top level; `expect_message(regexp = "...$")`; `sort()` and `order()` collate; A range total taken as the difference; `curl`'s `timeout` handle option.
- `code-check-spatial.md`: 7 of 101 read (94 not), each to its first 2,000 bytes: terra `extract()`; sf and terra can link different GDALs; `mclapply()` over a remote raster; GDAL reserves 3,276 MB; GDAL caches a failed open; FWA lookup area; GeoJSON in a projected CRS.
- `code-check-shell.md`: 2 of 77 read (75 not): `git diff a..b` compares tips; A verification command can be shadowed.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped; and 4 of the other 25 (21 not): Documentation Staleness; An assertion that matches an interpolated value; Secrets in Committed Files; Do not edit files a long test run is reading.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** research/runoff_products.md:13 — "TerraClimate and GEOGLOWS, which use no gauge, miss them more." Nothing read supports "use no gauge" for GEOGLOWS. Move 29's read of its documentation (`planning/archive/2026-12-issue-267-geoglows-crosswalk/findings.md:50`) records: "no page says 'calibrated' or 'uncalibrated' ... Calibration to gauges is untested"; the nearest statement is that it "does not assimilate observed streamflow data into its initial calculation". The file's own line 39 and the report's section 9 keep to that (no observed flow assimilated, by its documentation; not bias-corrected, inferred). This summary sentence drops both limits, and it carries weight: `runoff_prior_art.md:54` says anything calibrated to Water Survey of Canada gauges is not independent of a HYDAT validation, so a reader takes GEOGLOWS's independence as settled. Say "TerraClimate, which uses no gauge, and GEOGLOWS, which by its documentation assimilates no observed flow, miss them more", and say in line 39 that no page read states whether it is calibrated. NOT inside an earlier round's fix: the sentence is from 6db839ac, and no earlier round names it. The figures behind "miss them more" hold (23 and 32 % of gauges within ±20 %, against the isolines' 61 % and the balance's 53 %).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a compression that drops the condition its source carries)

No defect was found inside round 3's fixes.

## The walk

### Round 3's 24 facts, read again on the files at 0e44b403

| # | Fact | Copies | Verdict |
|---|---|---|---|
| 1 | GEOGLOWS a median 20 % low at 217 matched gauges | runoff_products 11; prior_art 60; README 27; NEWS 3 | agree; −20.2, n 217 (section 4, and recomputed from section 10) |
| 2 | GEOGLOWS's pattern | runoff_products 11, 37; prior_art 60; README 27; NEWS 3 | agree; recomputed: quarters of 54, 54, 54, 55, medians +36.5, −10.7, −28.2, −49.4 %; 20 to 347 mm and 1,287 mm up; 14 of the driest 54 run low. No tie at a cut. No region word is left in any copy |
| 3 | TerraClimate a median 33 % low, mostly precipitation | runoff_products 7, 55; prior_art 62; README 27 | agree; −33.0, −202 mm |
| 4 | TerraClimate "theirs" | runoff_products 7; README 27 | agree; section 8 counts 13 and one unstable |
| 5 | TerraClimate's share NSE, 0.55 against 0.94 | runoff_products 13; prior_art 62 | agree; section 5, at 315 and at 283 |
| 6 | TerraClimate's licence | prior_art 44, 62, 123 | agree |
| 7 | Other licences to confirm | prior_art 42, 43, 46, 47, 66, 69 against 123 | agree for all seven products. Row 60 also calls GEOGLOWS's return-period store NC "secondary, not re-read", which 123 and `findings.md`'s "the list is the seven rows" leave out; `wet` does not read that store and the row says so itself, so not a finding |
| 8 | TerraClimate has no glacier or groundwater term | runoff_products 20; prior_art 62 | agree; 62 limits it to what the paper describes, and 20 cites 62 |
| 9 | Isolines a median +2 %, drawn from the gauges | runoff_products 9, 29; prior_art 63; README 27 | agree; +1.8 |
| 10 | Routed PCIC a median 3 % low at 283 gauges | runoff_products 7; prior_art 58 | agree; −2.6 |
| 11 | Routed PCIC the default published flow | prior_art 12, 58 | agree; 71.0 % of segments with a value |
| 12 | Where the channel-scale product covers | prior_art 58; pcic_hydrology 47 | agree |
| 13 | How the channel-scale product is reached | prior_art 58; pcic_hydrology 37, 41 | agree; row 59's OPeNDAP is the gridded run's, and right |
| 14 | Where PCIC's gridded score is | prior_art 12, 59; pcic_scenarios 38 | agree; water_balance_method 251 (25.3 % at 178 gauges) |
| 15 | Products not scored | prior_art 12 (six), 125 (three) | agree; 125 is a subset |
| 16 | BC Water Tool's estimates not released | prior_art 12, 21, 71; pcic_scenarios 38; runoff_products 3 | agree |
| 17 | climr's reference map, 1981-2010 labelled 1961-1990 | prior_art 20, 33, 34 | agree |
| 18 | CGIAR the base of the shipped AET; `cfu` ships | prior_art 11, 42, 48; water_balance_method 11 | agree |
| 19 | MOD16 scored and not chosen | prior_art 11, 45 | agree; 91.5 % of the grid (water_balance_method 53) |
| 20 | Blocked CV, leave-one-out, headwater and nested scores | prior_art 13, 19, section 4 items 1 and 2 | agree with the validation report: 27.5, 25.4, 30.6, 28.4, 17.8 %; 94 folds; 238 and 77 |
| 21 | Incremental areas, GLS and record-length weights not done | prior_art 13; section 4 items 3 and 4 | agree |
| 22 | BC counts in HYSETS and Caravan not measured | prior_art 84, 85, 124 | agree |
| 23 | terra's cost per polygon | runoff_products 45; script's `sample_group()` comment; CLAUDE.md 49; README 27 | agree; 57 to 91 ms, and 3, 20, 90 and about 180 times, from `findings.md`'s table |
| 24 | What passes before discharge is decoded | script 26-29; CLAUDE.md 49 | agree in words and with the code: table and gauges held before any request, then metadata, `time` and `river_id`, then every Q chunk, the second fetch and the decode |

`findings.md`'s table of what round 3's fixes did is right in each row, with the one omission under fact 7.

### Repeated facts the list missed

| Fact | Copies | Verdict |
|---|---|---|
| GEOGLOWS's independence | runoff_products 13, 39; report sections 1 and 9; move 29's archive | **disagree**: the finding above |
| 217 of 315 matched, 89 and 9 not | runoff_products 11, 36; prior_art 60; README 27; NEWS 3; report 2; crosswalk report | agree |
| GEOGLOWS "theirs" in six zones, four more unstable | runoff_products 11, log; report 8; findings | agree |
| Area ratio by region | runoff_products 36; report 11; findings | agree; 07E 0.865, 07F 0.861, 08C 1.183, 08D 1.149, 08E 1.103 |
| Own-years error, −21 %, and zone 15 the largest move | runoff_products 38, log; report 8; findings | agree; 16.3 points, zone 16 next at 15.4 |
| GEOGLOWS's licences | runoff_products 40; prior_art 60; report 1; crosswalk report | agree |
| GEOGLOWS scored, the coverage report's line stale | pcic_scenarios 38; prior_art 12; README 27 | agree (#355) |
| The report is on the blended fit | water_balance_method 11; runoff_products 3; NEWS 3; report's fit line | agree; run `042b51cc4a` |
| Rule registered at a5e867c, Amendment 1 at d8233ea3 | script 61-62; CLAUDE.md 49; runoff_products 3; report | agree |
| Fetch and run logs | script 10-26; CLAUDE.md 49; runoff_products 3 | agree |
| 315 of 352 natural stations calibrate | prior_art 83; stations report | agree |
| climr against ECCC, 1.035 and −0.08 °C | prior_art 20; water_balance_method 17; `climr_eccc.txt` | agree |
| GloFAS v5.0 | prior_art 61, 125 | agree |

## What was checked, and held

- **The disagreement log.** The 17 TerraClimate rows' verdicts and terms compared with section 9 by script, none differing; the 10 GEOGLOWS rows' medians, gauge counts and own-years errors recomputed from section 10, equal within rounding. The rows the old log held for zones 19 and 22 are the two the text names, and no isoline row was dropped.
- **The rest of `runoff_products.md`.** Zone counts per verdict for both products, the 23 uncovered gauges by drainage, the four-term ranges, the period range and the yearly-against-daily check, read against sections 2, 3, 7, 8 and 9.
- **Script and tests.** The script was read in full. `scripts/runoff_products_rule.R` has no diff against `origin/main`, and its md5 is the report's. The report's code commit, 0e9bb02a, is the last commit to the code paths. The isoline sample key other scripts pin is unchanged. Both `runoff_products` test files pass (27 blocks, 217 expectations; none failed, errored or skipped). The report was not rebuilt.
- **Outside sources** were not fetched again, so the [S] claims rest on the author's and round 2's reads.
- **Private facts.** A pattern search of the diff's added lines for hosts, user paths, private repositories and tools found none. The one machine detail, a core count beside the terra timings in `findings.md`, names no host and describes a benchmark.
