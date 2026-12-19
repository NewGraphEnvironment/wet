# Code-check round 2 (#299)

## Checklist read

- `index`: in full.
- `code-check-python.md`: not opened beyond its index (9 headings); the diff holds no Python.
- `code-check-r.md`, 15 of 136 headings read (121 not): `$` on a list partial-matches; `download.file(quiet = TRUE)`; `vapply(..., USE.NAMES = FALSE)`; Under `R CMD check`, tests run from a temp dir; A `pkg::` call in a test; testthat counts an uncaught error; A `skip_if_not()` skips only its own block; `source()`ing a config; Rscript reads a script as it runs; Postgres row order; `sort()` and `order()` collate; `sprintf("%g", x)`; `system2(stdout = TRUE)`; `tempfile()` lives in the session tempdir; `identical(-0, 0)`. The longer ones were read to their first 2,600 bytes only.
- `code-check-spatial.md`, 11 of 101 read (90 not), same cut: terra `extract()`; a GDAL failure partway through `st_read()`; the BC WFS cap; sf and terra can link different GDALs; `gdal_utils()` does not raise; gdalwarp writes INTO; `rast()` on a SpatRaster; `sources()` on a derived raster; bcdata's error text; a point on a polygon edge; GDAL caches a failed open.
- `code-check-shell.md`, 2 of 77 read (75 not): `gh api` prints an HTTP error's body; `curl -o` without `-L`.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped; and 5 of the other 25: Documentation Staleness; An assertion that matches an interpolated value; Extracted PDF text; Do not edit files a long test run is reading; Percent-encode a URL.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** CLAUDE.md:49 (the `scripts/runoff_products_compare.R` bullet) and scripts/runoff_products_compare.R:26-27 — both say no discharge value is decoded before every check that reads none has passed ("no discharge is decoded before every other check passes"). Four such checks run after Q is decoded at lines 677-681: `ppt_tc - aet_tc` above 0 at full cover (717), TerraClimate's 5 % plumbing check (721-724), the four-term split (732), and the comparison of TerraClimate's and the isolines' verdicts with the rule as first registered (767-769). None reads GEOGLOWS. If one stops the run, discharge has already been decoded, which is what the sentences say cannot happen. Amendment 1 has the same words ("Every check that reads no GEOGLOWS discharge value (the metadata below, ...) passes ... before any Q value of either store is decoded"). Its list names GEOGLOWS's own checks, so whether these four fall under it is a reading, but the two sentences here carry no such limit. In the two recorded runs all four passed, so no number is affected. Either name the checks meant (the crosswalk's and the stores'), or move the four above the decode; a move changes the script after discharge was read and needs the report rebuilt.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits")

- **[severity: bug]** research/runoff_prior_art.md:58 (rank 1, Coverage) — "Coast + Fraser now; Peace and Upper Columbia later" is stale, in a file whose header says it was re-read on 2026-12-19. `research/pcic_hydrology.md:47` says hydromosaic listed series in all four domains by 2026-11-23; `research/pcic_channel_scale.md`'s table scores 27 Peace and 70 Columbia gauges; `data/checks/pcic_routed_compare_20260717.txt` scores routed PCIC at 28 Peace and 78 Columbia gauges. It also contradicts the same row's last cell, whose 283 gauges include those basins. The claim-by-claim table in `planning/active/findings.md` has no line for this row.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** research/runoff_prior_art.md:62 (rank 5, Access / licence) — "CC0 [S]" contradicts line 44 of the same file, which says the product page no longer states a licence and that CC0 rests on the 2026-09-26 read. The linked page, fetched today, contains neither "CC0" nor any licence text. Line 3 says every [S] claim was checked against its source except those named as not re-read where they stand, and this one is not named. A reader who opens only §2 takes the licence as confirmed. "CGIAR's soil-water balance" is in the "Licences to confirm" list for the same reason; TerraClimate is missing from it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** research/runoff_prior_art.md:58 (rank 1, last cell) — "a median 3 % low at 283 gauges ... (`water_balance_method.md` §0)": that section does not hold the figure. It gives routed PCIC's mean absolute error, median absolute error and mean bias, and the bias there is positive (+2.5 % at 290 gauges). The median -2.6 % at 283 is in section 4 of `data/checks/runoff_products_compare_20260717.txt` and in `runoff_products.md`. The number is right; the pointer sends a reader to a figure of the opposite sign.
  - **Rule:** none

- **[severity: fragile]** research/runoff_products.md:11 and :37 ("GEOGLOWS runs high where runoff is small and low where it is large"; "High where it is dry, low where it is wet"), repeated in NEWS.md:3 and research/runoff_prior_art.md:60 — stated without exception, but the Northern Interior Plains (zone 04) are the reverse. All five gauges there are in the driest quarter (139 to 333 mm) and all five run low, median -35 % (-4 to -41 %). In that quarter 14 of 54 gauges run low, and 17 of the 54 are the Fraser Plateau's. The quarter medians are right; as a rule for a dry place the sentence gives the wrong sign in the dry north-east, and "smoothed mountain precipitation" does not cover a plain. `research/README.md`'s "high in the dry interior" is accurate. Say it is the dry interior, or name zone 04.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (claims that gain a quantifier)

- **[severity: fragile]** planning/active/task_plan.md:28 and :60 — each names a private repository or its internal tooling (kind: private repository name; line 28 also an internal script path). Planning files are outside the diff I was given but are on this public branch and will be archived with it. Reword each by what it does.
  - **Rule:** none (CLAUDE.md, "Public-repo text describes the package, and points nowhere private")

## What was checked, and held

Counts are approximate: 53 sentence ends and 25 table rows on `research/runoff_products.md`'s changed lines, 92 and 25 on `research/runoff_prior_art.md`'s.

- **research/runoff_products.md**, all changed sentences and all 30 log rows read against the report. Recomputed by script from section 10: the 217-gauge median, the quarters (54/54/54/55 gauges: +36.5, -10.7, -28.3, -49.4 %; driest 20 to 347 mm, wettest from 1,287 mm) and the flat-triangle count. Read and counted by eye: zones per verdict (13 theirs; 17, 2 and 7 for the isolines; 6 theirs for GEOGLOWS), the 23 uncovered gauges by drainage, the area ratios by region, the four-term ranges, and the largest own-years move (zone 15, 16.3 points; zone 16 next, 15.4).
- **terra paragraph and script comment** against the findings table: projected less `"local"` is 57.3 to 90.6 ms, and the speed-ups 3.4, 20, 90, 177 and 183 are as quoted. The timings were not re-run.
- **research/runoff_prior_art.md**: the validation, AET, routed and segment figures match their reports. HYDAT counts re-queried: 2,324, 1,076, 657, 462, 462 and 85. Fetched once each: figshare's ET0 v3.1 note, climr's README, push date and release, NASA's MOD16A3GF record, the AWS registry page, TerraClimate's page, the GloFAS catalogue entry. These support their rows, except as above and for two: GloFAS's entry does not give the v5.0 date or the ten-month legacy term, and gleam.eu returned nothing, so neither was confirmed. The papers were not re-opened. Nothing dropped from `origin/main`'s version looked like a loss.
- **CLAUDE.md**: the crosswalk bullet matches its script; the compare bullet does except as above.
- **Script, test, report**: read in full, sections 1 to 9 and 11 of the report and the start of 10. In a clone, the 5 new test blocks and the rule's tests pass with none skipped. `scripts/runoff_products_rule.R` has no diff against `origin/main`. No false statement found in the report's own text.
- **Private facts** in the reviewed diff: a pattern search for hosts, user paths and private repository names found none.
