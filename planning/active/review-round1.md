## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), plus "Do not edit files a long test run is reading", "Documentation Staleness" and the first part of "An assertion that matches an interpolated value cannot see the claim around it". 17 of 39 read, 22 not.
- `code-check-r.md`: "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "Base name shadowing in formal args", "`$` on a list partial-matches", "A database driver's value is not a base R type", "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`", "A library call that dispatches on a global option is not a pure function", "Never name a durable artifact by a hash the library reserves the right to change", "`stats::aggregate()` has three separate silent behaviours", "A design matrix does not hold everything a formula says", "`match()` treats NA as a matchable VALUE", "`tolerance` in testthat is RELATIVE", "`[[` on a named ATOMIC vector with an absent key", "Postgres row order is never fixed", "Rscript reads a script as it runs", "A `pkg::` call in a test", "`system2(stdout = TRUE)` warns on a non-zero exit", "`clusterApply()` returns `NULL` for no tasks", "`c(name = x)` keeps `x`'s own name", "`read.delim()` quotes by default", "`ifelse()` with an all-NA test", "Numeric routines that err at their edge", "A test from n random resamples", "R processes run side by side on Linux", "`vapply(..., USE.NAMES = FALSE)`" and "`as.integer("NaN")` is `0`". 30 read, 115 not. Very long lines were cut in display.
- `code-check-spatial.md`: "A coordinate stored as an attribute can disagree with the geometry it describes", "A name is not a key: `GNIS_NAME` matches features all over BC", "GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place". 5 read, 98 not.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" (first part). 1 read, 80 not (no shell in the diff).

index, diff and changed files read from file

## What each short token covers, against what the guarded code reads

| token | computed from | read by the guarded code and not covered |
|---|---|---|
| `code` (`trn_code_files`) | md5 of 20 files; versions and `RemoteSha` of mgcv, gsdd, cd | `scripts/temp_retrain.R` itself (finding 5); R's version and BLAS |
| `inputs` key (`d9ba2a7615`) | `code`, the names and md5s written in `trn_inputs`, `trn_catchment_md5` | every row read from fwapg (snap candidates, watershed codes, stream order, connected pairs); the PSF air file `air_<key>.rds`; the cube behind it (finding 4) |
| `trn_inputs` | 12 files, each held when read | the catchment tree's parts, the PSF air file, fwapg (findings 4 and 6) |
| `trn_catchment_md5` | the keys and md5s the local `manifest.json` lists | the parquet parts `wet_segment_traits()` then reads (finding 4) |
| `air_<key>.rds` | station ids, coordinates, window, cd's version, the gauges' air md5 | its own content; the cube build is checked after the read by `tbl_same_build()`, so that one is covered |
| committed (`tb_committed()`) | the inputs report's blob against HEAD's | `inputs_<key>.rds`, whose md5 the report does not carry (finding 4); whether the scoring code is committed |
| fits kept by content (`trn_fit_key()`) | water and air values, md5 of `R/wet_temp_fill.R` | `trn_fit()`'s own two lines, R's version. No consequence found: the 209 are held to the frame's fits |
| `scores` key | `code`, the rule's md5, everything in `z` but `gsdd_year`, mgcv's version | nothing found: `gsdd_year` is in `code`, and what the scoring script builds is in `z` |

## Findings

1. - **[severity: security]** data/checks/temp_retrain_inputs.txt:33 and :103 (made at scripts/temp_retrain_inputs.R:286 and the collectors' lines), data/checks/temp_retrain.txt:131 and :24-25 — counts of 1 to 4 PSF sites come back from the tracked reports by subtraction. One class of PSF stations that do not train is printed as `<5`, but lines 14, 15, 34 and 35 of the same report give its exact count. The six collectors printed as "fewer than 5 each" are fixed almost one by one by lines 15 and 97-102. In the scores report, lines 24-25 give a small count of PSF sites outright, as the checked sites less ours. Reproduced with a script that reads only the two tracked files. The reading before the scores fixed this for stream orders and not for these three.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. - **[severity: security]** planning/active/findings.md:41, :45-46 and :48 — private PSF detail in a committed public file: counts of PSF stations under 5 by trait status and by stream order, and two extreme values each belonging to one PSF station. The stream-order cells are the ones the reports were changed to merge, so this file undoes that. CLAUDE.md:104 states for the repository and the reports that a class under 5 sites is not printed, which is false while these lines stand.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

3. - **[severity: bug]** scripts/temp_retrain_inputs.R:88-89, printed at data/checks/temp_retrain_inputs.txt:22 — "not placed: no drainage area to match, or over 10 % from it: 12" is false for half its sites. The assignment overwrites `table$not_placed` for every site with no reach, loggers included. Read from the pinned station table: 24 gauges and 6 loggers have no reach, 18 gauges are handled by name, so the 12 are 6 gauges and the 6 loggers NHG_01FW003, 01FW009, 01FW010, 01FW014, NHG_02FW002 and UBR_GROUNDWATERSIDECHANNEL. A logger has no drainage area test; the table's own reason for five is "no candidate on the named stream and none within 100 m" and for NHG_01FW014 "the nearest candidate is not its stream, and its point does not settle which is" (as data/checks/temp_baseline_loggers.txt also says). CLAUDE.md:106 has the same overreach: gauges the table could not place are "placed on the stream of their name or left out, each by a reading written into the lib", while the lib holds 11 of the 24 (`trn_named`, `trn_named_out`), seven get a reason typed in the inputs script, and six never reach the reading (under a year of days in the window, or no coordinates).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. - **[severity: fragile]** scripts/temp_retrain_inputs.R:237, :135 and :105; scripts/temp_retrain.R:36-45 — the scoring run says its stations are "as their committed report names them", but nothing ties `inputs_<key>.rds` to that report. The key is a function of the code md5 and constants only: computing it with no database, no air file and no cube opened gives `d9ba2a7615`. So a rerun of the inputs on another fwapg build, or with another `air_<key>.rds` in place (read with no md5), writes different sites, pairs or air under the same file name; the report carries neither the file's md5 nor anything about the database, so a change that moves no count leaves it byte-identical, `tb_committed()` passes, and new scores are published under the same `inputs:` line. In the same way the catchment guard at :105 reads the manifest only: `wet_catalog_digest()` returned `trn_catchment_md5` from a directory holding `manifest.json` and no part, so a changed local part passes. The logger pool's report avoids this by printing its inputs file's md5.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Written data outlives the fix"

5. - **[severity: fragile]** scripts/temp_retrain_lib.R:354 (`trn_code_files`) with scripts/temp_retrain.R:334 — the scoring script is not in the list, although the baseline's list holds its own (`scripts/temp_baseline.R` in `tb_code_files`). `trn_code_same()` at the end of a run of about 50 minutes therefore cannot see an edit to the script being executed, which Rscript reads as it goes, and the report's `code:` line does not identify the code that made the verdict's table, `own`, the distance bins or the kept models. `model_<name>_<scores>.rds` is also reused when present, so an edit to how that script builds the air2stream model keeps the old file. Kept scores are not affected (`z` is hashed).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-r.md "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

6. - **[severity: fragile]** CLAUDE.md:105 — "`trn_inputs` every file a score rests on, by md5" is not true: the catchment tree's parts and the PSF air file (`air_<key>.rds`) are read and are not in it, and the database rows are not a file. (The same words head the list in the rule file, which is not to be changed.)
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

7. - **[severity: fragile]** research/station_temperature_fill.md:359 and CLAUDE.md:107 — "no prediction at a hidden site moved when the days hidden with it did" and "shows that no prediction at a hidden site moves with the days hidden with it" are written over all hidden sites. The check ran at 4 of the 474 (data/checks/temp_retrain.txt:24). The report says so; these two do not.
   - **Rule:** code-check.md "A proxy is not the property"

8. - **[severity: fragile]** research/station_temperature_fill.md:354 — "Distance to the nearest station hardly shows" is supported by two of the five bins, 322 (under 10 km) and 334 (25 to 50). The five in the report are 321.8, 292.3, 333.8, 269.8 and 218.2, so the spread is 116 °C-days and the miss is lowest where the nearest station is farthest. What the table supports is that the miss does not rise with distance, not that distance hardly shows.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

9. - **[severity: fragile]** research/station_temperature_fill.md:361 — "345 of PSF's stations, those at a place we do not hold, placed without doubt, on their basin's own line and with a year of days" leaves out two of the tests that define the 345: 19 stations are out for under 95 % of the basin inside BC or on the trait grids, and 31 for a clock in doubt (data/checks/temp_retrain_inputs.txt, "Why a PSF station does not").
   - **Rule:** none

10. - **[severity: fragile]** scripts/temp_retrain_lib.R:56 — the comment says "`km2` is HYDAT's area, for the reader", but `trn_named` holds no `km2`, and the km2 the report prints for these gauges is the atlas's upstream area (`p$upstream_area_km2`), unlabelled. They differ: 08MA003 prints 1752.3 where planning/active/findings.md gives HYDAT's 1,528.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Numbers walked

Every other number in the new research section, NEWS.md, CLAUDE.md's new paragraph and research/README.md's row was walked to its line and agrees at the precision printed:

- data/checks/temp_retrain.txt: the 24 table scores and the own-fit column; 307, 306, 314, 347; the differences 4, 34 to 37, 21, 32, 124, 30, 10 and 4; the intervals 17 to 24 and 4 to 51; 69 %; 282 against 294; 436; 344 against 254; 90 and "more than three times"; 293.9 and 298.0 (also data/checks/temp_baseline.txt).
- data/checks/temp_retrain_inputs.txt: 631, 474, 403 and 71, 73 groups, 286 of 353, 345, 27 + 27 = 54 of 71, 68 of 71 PSF's, 81,012 days at 140 sites, the 12 collectors. Sites and seasons sum to 474 and 1,611 in every breakdown that gives both.
- Not in a tracked report, checked elsewhere: the two loggers' shared block (754 common days, 170 equal, 2023-06-28 to 2024-01-26, every common day in the span equal; NHG_01FW011 has no truth year, so one test site is touched) from the pinned logger inputs; "all 16 cases" from the trial's log (16 of 16 for each model); 209 + 33 + 44 = 286 agrees with the total and with planning/active/findings.md.

Also checked and sound: the rule file is unchanged since ad58f050 and differs from 04f087fb by the amendment alone; the code md5 in both reports is this tree's; both new test files pass from the source tree. The added text was searched for PSF station numbers and read for station names, coordinates and readings; none found beyond what finding 2 names.
