## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). The other 25 H3s not read.
- `code-check-r.md`: 34 of 136 headings read (evidence skipped, the longest sections cut), 102 not. Read: read-back shape; `on.exit()` at top level; tests that silently do not run; `skip_if_not()`; `$` partial-matches; a database driver's value; zero-length `paste()`; `identical()` on two reader results; under `R CMD check`; `sort()`/`order()`; a library call that dispatches on a global option; a durable artifact named by a hash; `vapply(USE.NAMES = FALSE)`; `match()` and NA; `unlist()` prefixes; `tolerance` is relative; regenerated binaries; as.POSIXct on a Date; `stats::aggregate()`; `deparse()` and non-ASCII; `expect_false(identical())`; `data.frame()` recycles; Postgres row order; `ifelse()` with an all-NA test; numeric routines; `system2(stdout = TRUE)`; a `function(...)` mock; `tryCatch()` nests; `sample.int(prob =)`; Rscript reads a script as it runs; `c(name = x)`; a value compared as `::text`; readr and undefined bytes; `read.delim()` quoting.
- `code-check-shell.md`: 2 of 77 read (git plumbing calls, its end cut; `a && b || c`), 75 not. The diff has no shell.
- `code-check-spatial.md`: 7 of 101 read (FWA main flow; FWA lookup area; a relation between FWA codes is not a place; a name is not a key; a coordinate stored as an attribute; terra keeps results in memory; `terra::project()` and the datum step), 94 not.

index, diff and changed files read from file

## Findings
1. **[severity: bug]** research/station_temperature_fill.md:178 — "A site's fold comes from its nearest HYDAT station, which for 17 of the 28 is not on its stream" is false: it joins two different stations. The report's 17 of 28 is about the nearest gauge **the frame keeps** (`near_gauge`), neither upstream nor downstream of the site. The fold comes from the registry's `nearest_hydat`, the nearest station in all of HYDAT. They are the same station at only 5 of the 28 sites.
   - Measured: snapping each `nearest_hydat` and reading the same codes, 10 of 28 are neither upstream nor downstream of their site, 3 of those resting on a snap `wet_station_snap()` did not accept, so 7 to 10, not 17. Kasalka Creek's nearest HYDAT station is Kasalka Creek at the mouth, while its nearest frame gauge is Nadina Lake, 31 km away.
   - Why it matters: it tells the reader that most folds were cut from another stream's gauge, which is wrong, and it loses what the 17 does show, that most sites have no flow-connected gauge nearest to them.
   - Fix: say what the report counts ("for 17 of the 28 the nearest gauge the baseline trains on is neither upstream nor downstream"), and keep the fold sentence apart with no count.
   - **Rule:** code-check.md "One fact derived twice"

2. **[severity: bug]** research/station_temperature_fill.md:192 — "no site on a stream of order 1 or 2 in the holdout" is false of the holdout, which is the 209 gauges as well as the loggers. Only the loggers were checked. Joining the frame's segments to the Freshwater Atlas gives 4 kept gauges on order 1 or 2. Three are a river's side channel or connector (08KH006, 08MH141, 08NM050), but 08LE108, East Canoe Creek above Dam, is a real one: order 2, edge type 1000, on its own watershed's line, 18 km².
   - Fix: "no logger site on a stream of order 1 or 2, and one small creek among the gauges", or limit the sentence to the loggers.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** research/station_temperature_fill.md:174 — "the regression does worst on the smallest third (279 blocked, against 218 and 242)" holds in the blocked pool only. The report's leak-free column reads 264.8 smallest, 216.0 middle, **268.5 largest**, so there the largest third is worst. By median site the largest third is worst in both pools (278 against 238 blocked, 307 against 238 leak-free). By stream order the regression does better on order 3 and 4 (192.1 and 188.4) than on order 5 and over (260.5 and 267.4). Under the bold label "Small streams", the sentence says the error grows as streams get smaller, which the report does not support.
   - Fix: give both pools, or say the thirds do not rank by size.
   - **Rule:** code-check.md "A proxy is not the property"

4. **[severity: fragile]** scripts/temp_baseline_loggers.R:19-21, with scripts/temp_baseline_loggers_lib.R `tbl_key()` and `tbl_inputs_whole()` — the cached inputs are trusted for more than is checked. The header says the key is "over every file and setting they are made from"; it is not. It leaves out `R/wet_bcenv.R` and `R/wet_station_daily.R` (both in `tbl_code_files` because the reader reaches them), the script's own read (the coordinates and the variable given to `cd_extract_daily()`), and the state of the Freshwater Atlas the segments came from. `tbl_inputs_whole()` is documented as holding the water and air "whole", but asks for one day of each per site and does not look at the segments.
   - Reproduced in a clone: with the script's air read moved half a degree east and `R/wet_bcenv.R` edited, `tbl_key()` is unchanged while the logger code md5 moves. So the next run reuses the old air, and its report names the new code beside it. The real inputs with 3 °C added to every air value, one site's last years removed and the segments' codes reversed pass `tbl_inputs_whole()`, and their air passes `tbl_same_build()`.
   - Today's numbers are not affected: the inputs were read by the committed code, every placed site has all 8,766 days of air, and the segments query gives the cached rows.
   - Why it matters: the report names no md5 of these inputs, while the gauge report names both of its caches' md5s, so a reused or altered file leaves no trace. The gauge side's `tb_inputs_line()` is the pattern: print the inputs file's md5. Add the two files and the script (or the read's arguments) to the key, or narrow the header's sentence. Any edit to the script or lib moves the logger code md5, so the report has to be rerun.
   - **Rule:** code-check.md "Written data outlives the fix"

5. **[severity: fragile]** research/station_temperature_fill.md:62 — the shortened sentence changes a denominator. The old text: the truth was NA "at 403 of 897 station-years, all of them seasons still above 4 °C at the end of November". The new: "NA at 403 of 897 station-years still above 4 °C at the end of November", which reads as 897 such seasons with 403 of them lost. 897 was every truth station-year of that run; the 403 were the ones still above 4 °C. Write "at 403 of 897 station-years, those still above 4 °C at the end of November".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## What each token is computed from, against what the guarded code reads
| token | computed from | what the code reads that it does not cover |
|---|---|---|
| `tbl_key()` | series' tracked files, `R/wet_logger_daily.R`, `R/wet_temp_daily.R`, window, segments SQL, cd version, gauges' air md5 | `R/wet_bcenv.R`, `R/wet_station_daily.R`, the script's own read arguments, the FWA rows: finding 4 |
| `tbl_inputs_whole()` | the stored key; one water day and one air value per site; no NA or repeated water day | the rest of the record, the air values, the segments (`tbl_frame()` refuses an absent or doubled segment, not a wrong one): finding 4 |
| `tbl_same_build()` | one checksum per year in the sites' air and in the gauges' | the values themselves; the cd code that picks the cell (version only) |
| the script's md5 test on the gauges' air | the file's bytes | nothing |
| `tbl_inputs_fixed()` | frame key, series versions and md5, cd and gsdd versions, the gauge report's `inputs` and `gsdd` lines | cd and gsdd are versions, not builds; the report is read before it is shown committed, and `tbl_gauge_held()` checks that next |
| `tbl_gauge_held()` | the scores' frame and code, the report as HEAD's copy, the printed table and verdict, statistics remade from the scores to 1e-12 | the stored held-out predictions, which `tbl_gauges_same()` remakes to 1e-10 |
| `tbl_code_md5()` with `tb_code_md5()` | 10 and 9 files, hashed around the load and again before the write | `wet_md5_text()`'s file (exempt, stated); installed packages; which code read the cached inputs (finding 4) |
| recovery report's PASS lines | HEAD's copy, the frame and the gauge code | the logger held-out path, which `tbl_gauges_same()` covers instead |
| "province run 768876badf" | the directory's name | its content: here a cut of 282 watersheds. `tbl_identity()` holds two of them; the 28 sites' areas equal fwapg's stored upstream areas today |
| glacier and lake caches | file names | their content, held at two watersheds by `tbl_identity()` |
| `held_md5()` on the rule | the registering commit's blob | nothing |

Both code md5s and the rule's, recomputed at HEAD, equal the report's.

## The mechanism: every place a token or sentence stands for more than was checked
| place | verdict |
|---|---|
| station_temperature_fill.md:178, the fold's station and 17 of 28 | wrong: finding 1 |
| station_temperature_fill.md:192, no order 1 or 2 in the holdout | wrong: finding 2 |
| station_temperature_fill.md:174, worst on the smallest third | one pool only: finding 3 |
| the script header's sentence on the key; "whole" in the lib | wrong: finding 4 |
| station_temperature_fill.md:62, 403 of 897 | reads wrong: finding 5 |
| "The real run, twice, byte-identical" | true, but the second run read the first's cached inputs (its log has no reading step), so it shows the frame and scores repeat, not the reads |
| "small-stream logger sites" in the report's title and the script's and rule's headers | a label the report's own order column contradicts; the research text, NEWS and `CLAUDE.md` say none is on order 1 or 2. Left as a name, not a finding |
| "the gauge score holds there" (research, NEWS, research/README.md) | the registered wording; the 48 and 47.5 against a margin of 50 are printed beside it in the research |
| temperature_network_model.md:53, 44 placed, none on order 1 or 2, 36 on order 5 to 8, 28 sites | right, recounted from fwapg |
| findings.md, "17 of the 28 sites have a nearest frame gauge that is not on their stream" | right |
| findings.md, by size | right; it says blocked |
| task_plan.md, "2 sites are on order 1 or 2" | stale, and corrected under decision 2 in the same file |
| `CLAUDE.md`, "scored at the logger sites of `wet_logger_versions`" | true today; the rule pins its own two versions, as the same sentence goes on to say |
| station_water_temperature.md:79, the two placements | agrees with the placement file, the series report and round 4 |
| the alignment check's dated PASS | rerun in a clone at HEAD with the quotes checked: the same file byte for byte, and PASS on the network-model file |
| the registered rule's header, "What was seen" | no new error: the counts hold at 44 placed; "at least 16" and "at least 15" hold (30 and 28) |

## Checked and found right
- **The scores, by another path.** For all 28 sites, the truth years, the related gauges (fwapg's `FWA_Upstream`, both directions), the regression (`lm()` on the frame's rows) and the GSDD errors were remade from the cached inputs without the logger or gauge libs. Every site agrees to 4e-10 in both pools: 245.87 and 250.44. Also remade: the 189 gauges in range and their seven scores, the 17 of 28, and the blocked bootstrap interval under another seed (-87.8 to -7.5 against -88.2 to -8.0).
- **The rule against the script and the report.** Site order and reasons, the near-gauge test, folds, the empty fold, the leak-free pool, the statistic, the three outcomes and everything printed beside them are as registered. No new defect in the rule.
- **The other shortened paragraphs** (one recursion or two, the cube's edge, the peer test, regulated and glacier-fed stations, the leak check, the simulated departure) say what the old text and the reports support.
- **NEWS.md and `CLAUDE.md`:** the numbers are the report's, and nothing under `R/` changed.
- **The tests.** The three files pass in a clone (35, 136 and 192 results, none skipped). Planted in the lib, these turn the lib's tests red: related gauges upstream only, the leak-free pool not removing them, an exclusive 0.5 km, the own-line test off. So does the gauge scores' frame and code check, switched off. Three stay green: the gauges-in-range scores, the count of sites whose nearest gauge is unrelated, and the `less_gauge` column. No test claims to hold their values, and all three agree with the report when remade.
- No host name, port, credential or private repository address was found in the new scripts, reports or research text.
