# Code check, branch review, round 5 (enumeration)

Scope: the diff from 39835f81 to 014ec71e outside `planning/`, less the generated conventions in CLAUDE.md. Every member was measured; nothing was edited, and the database was read with SELECT only.

## Checklist read

- code-check-python.md: in full
- code-check-r.md: "`paste()` with a zero-length argument returns length ONE, not zero", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`sub()` takes one replacement, not one per element", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "`data.frame()` recycles a scalar against a zero-length column", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; and the opening part of "Regenerated binaries churn git even when nothing changed", "A database driver's value is not a base R type — and it fails twice", "`identical()` on two reader results tests the reader, not the file", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; the other 128 headings by index line only
- code-check-spatial.md: "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", and the opening part of "FWA lookup area follows watershed codes, so side channels get the river's"; the other 100 headings by index line only
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and the opening part of "A verification command can be shadowed by a shell function or alias"; the other 76 headings by index line only
- code-check.md: the prose of all 14 headings under "Mechanisms"; "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", and the opening part of "An assertion that matches an interpolated value cannot see the claim around it"; the other 22 headings by index line only

index, diff and changed files read from file

## The set

### A. Sentences written or changed

| # | where | claim | measurement | verdict |
|---|---|---|---|---|
| A1 | CLAUDE.md:31 | flow section holds the annual rows to the rule restated; a local manifest can be named; its report goes under logs/374 | the report's checks, 0 flows, 0 marks, 0 picks off the rule; the variable is read in the script; the local report is there | ok |
| A2 | CLAUDE.md:33 | the two builds compared on every monthly and daily row; only `q_m3s` and `area_source` may differ | report: 0 other columns, 0 one-sided rows over 102,790,688 and 2,886,046,240 rows | ok |
| A3 | CLAUDE.md:33 | the check library shares no derivation with the build's; the table-only mode; reruns only while the set-aside build exists | read both libraries (codes as text against ltree, polygons' codes from the run's files); the mode is in the script | ok |
| A4 | CLAUDE.md:56 | scaled after the pick is made; report names tree, lookup and segments by md5, and the daily table and publish hold their reads to them | all picks reproduced on the unscaled flow; both scripts stop on another md5; the three md5s are equal in five reports, manifest and receipt | ok |
| A5 | CLAUDE.md:57 | `area_source` in the daily columns; WET_WORKERS default 4; a drainage at a time, as the publish does its daily parts | both read 4; the publish works a watershed group at a time, not a drainage | loose |
| A6 | CLAUDE.md:57 | the worker test holds each script's worker functions to the names they are sent | 17 expectations, 0 failed, run on an export of HEAD | ok |
| A7 | CLAUDE.md:59 | `area_source` among the checked columns, five daily columns, every row's depth, mark and pick made again | report: five `daily parts = table` rows and the remade rows, 0 differing | ok |
| A8 | CLAUDE.md:59 | the receipt's inputs name the main-flow tree and the lookup | live receipt: inputs `mainflow_tree` and `lookup` | ok |
| A9 | CLAUDE.md:94 | `q_m3s` over `runoff_mm` gives the tree's area on the marked rows | 53,037 marked annual rows with a depth: largest relative distance from the tree's area 6.7e-16 (763 hold 0 in both) | ok |
| A10 | CLAUDE.md:94 | routed PCIC's flow does use the polygon's area | true of all but the 715 segments holding a PCIC outlet, which this copy does not name | loose |
| A11 | CLAUDE.md:94 | routed rows not adjusted until #387; `pick` made before the scaling | 0 routed rows moved; #387 open with that title | ok |
| A12 | NEWS.md:3 | 53,833 main-flow segments (1.2 %) | 53,833 of 4,510,368 | ok |
| A13 | NEWS.md:3 | `q_m3s` on those segments is now depth over the segment's own area, by month and by day | 53,800 of them have a balance row | loose |
| A14 | NEWS.md:3 | the balance is the default on 20,497; on half of those the flow comes down by 14 % or more | 20,497; 10,256 (50.04 %) fall by 14 % or more, the zero flows counted | ok |
| A15 | NEWS.md:3 | `area_source` values; `runoff_mm`, `coverage`, `pick` and every routed row as before | marks by source from the database; compare report all 0 | ok |
| A16 | NEWS.md:3 | an earlier Postgres table has to be dropped and loaded again | the loader stops on other columns and says so; a live test covers it | ok |
| A17 | research/README.md:19 | both groups again equal on the live build | both reports 0 differing on 79ce4296 | ok |
| A18 | research/README.md:22 | uploaded 2026-12-27; the balance's flow over the segment's own area | manifest built 2026-12-27T06:10:50Z, upload verified the same day in either zone | ok |
| A19 | research/catchment_traits_segments.md:5 | the balance's rows take the rule since #374, routed PCIC's wait on #387 | as above | ok |
| A20 | research/chinook_sites.md:3 | two flow reports rerun, only the digest and the parts read moving | the diff of both reports is digest and part md5s only | ok |
| A21 | research/chinook_sites.md:115 | digest `1ae9e657`; same values on the two builds before it; 34.4, 8.7, 24.0, 5.3 | reports: 34.436, 8.681, 23.958, 5.339, all as in the earlier copy | ok |
| A22 | research/discharge_publish.md:3 | verified 2026-12-27 for three sections | the Postgres join was verified that day too and its entry here is still the 2026-12-07 one | loose |
| A23 | research/discharge_publish.md:7 | wet 79ce4296, segment table 3db89b67, daily table 3739f35a, crate 0.28.0, arrow 25.0.1, duckdb 1.5.6, scoring code | publish report, daily report, manifest, receipt | ok |
| A24 | research/discharge_publish.md:7 | 488 of 512 parts changed, every segment part by its new column; every file checked anonymously | 512 less the 24 watershed parts; the upload's own record: 488 uploaded, all verify | ok |
| A25 | research/discharge_publish.md:9-15 | 33.43 GB; 1.16, 0.73, 31.54; 43, 24, 445 parts; rows | summed from the live manifest: 33.425, 1.161, 0.728, 31.536; counts and rows equal | ok |
| A26 | research/discharge_publish.md:17 | SETN largest at 373 MB; 247 fit files, 1.46 GB; digest `1ae9e657…` | 372.96 MB; 247, 1.462 GB; digest recomputed from the live manifest | ok |
| A27 | research/discharge_publish.md:24 | no pick, depth, coverage or period differs; 699,400 and 19,637,000 rows scaled; no routed flow differs | compare report; 53,800 x 13 and 53,800 x 365 | ok |
| A28 | research/discharge_publish.md:24 | 24 watershed parts and 247 fit files byte for byte the earlier ones | compare report | ok |
| A29 | research/discharge_publish.md:24 | the blend moved the default at 10,656 of 4,532,843 | refit report: pick moved 10,656 | ok |
| A30 | research/discharge_publish.md:26 | 4 h 17 min, four worker processes; 172 minutes for the daily table | 4 h 16 min 34 s from the build commit to the log's last line; daily report 172.0 min | ok |
| A31 | research/discharge_publish.md:26 | 27,113,574,390 values compared, 0 differing | the report's 25 rows sum to it | ok |
| A32 | research/discharge_publish.md:93 | the receipt names tree, lookup and segments by md5; its `recipe_id`; 759 files in 172 s | live receipt: all three md5s, `354453c1…`, 759 files; report 172 s | ok |
| A33 | research/discharge_publish.md:100 | `area_source` checked against the table; three columns made again from the restated rule | publish report rows | ok |
| A34 | research/discharge_publish.md:104-118 | the 13 rows of the check table | each count and largest difference against the report's 25 rows | ok |
| A35 | research/discharge_publish.md:120 | scaled flows and depths meet within a relative 1e-12 | `sfc_tol` is 1e-12 and `wet_values_compare()` applies it relatively; every other comparison is at 0 or 1e-9 as said | ok |
| A36 | research/discharge_publish.md:135-137 | built into the tables 2026-12-27; polygon on the segment's own line but coded below it; the rule by #373 and #374 | reports and commits | ok |
| A37 | research/discharge_publish.md:139 | the rule; #388 measures whether the depth holds upstream; the mark on every other row | rule remade from the database on 53,800 rows; #388 open with that title; 0 other marks | ok |
| A38 | research/discharge_publish.md:141 | 53,800; 20,497; median -14.3 %; 14,503 past 5 %; 2,946 at least halved | recomputed: 53,800, 20,497, -14.32, 14,503, 2,946 | ok |
| A39 | research/discharge_publish.md:142 | 33,314 routed, 22 neither | segment report and count report | ok |
| A40 | research/discharge_publish.md:143 | off the polygon's line the balance is the default only where routed PCIC has none | 24,184 such defaults, 0 with a routed row | ok |
| A41 | research/discharge_publish.md:145 | routed flow is at the polygon's outlet too, except on 715 holding a PCIC outlet | 715 marked segments hold a crosswalk outlet, all with a routed row | ok |
| A42 | research/discharge_publish.md:147 | another default on 603 segments, 600 to routed PCIC and 3 to the balance | remade on the scaled flow: 600 and 3 | ok |
| A43 | research/discharge_publish.md:149 | the gauge scores stand on the area at the gauge's polygon, not on the published segment flow | so for the balance; routed PCIC is scored on its published segment flow, which did not move, so the conclusion holds | loose |
| A44 | research/discharge_publish.md:170-172 | 4,532,843 (3,219,925 and 1,312,918) as in the build before; an older table is refused by its columns | database; the compare report's pick column 0; loader code | ok |
| A45 | research/discharge_publish.md:180-186 | verified on the live build; 7,131 and 27,702 zeros; 36,694 minimal segments | join report; and the section's unchanged counts (374,598, 207,972, 72,603, 33,152, 50,282, 2,806, 4,979,466, 8,295, the seams) against it | ok |
| A46 | research/discharge_publish.md:190 | blended build live 2026-12-15 to 2026-12-27; the live build moved no pick | compare report | ok |
| A47 | research/discharge_publish.md:190 | the live build "changed the default flow on the 20,497 segments above" | changed on 20,186: 276 hold 0 in both builds and 35 hold the same flow | FINDING 2 |
| A48 | research/discharge_publish.md:205 | 760 files; receipt of 153,468 bytes with the manifest's md5; digest equal to the report's | fetched: 153,468 bytes, md5 equal; 512 + 247 + 1; the per-file match is the upload's record, not refetched | ok |
| A49 | research/monthly_error.md:3 | live build 79ce4296, the comparison reading the same on a1f0a66c | the report's diff is one line, its own commit | ok |
| A50 | research/pcic_channel_scale.md:42 | 0.13, 33.85, 105.00, 9.32, 2,671.77, 88.43 on the build of 2026-12-27; routed unchanged | read at the six segments: 0.132, 33.854, 105.000, 9.323, 2,671.765, 88.428; routed as in the table | ok |
| A51 | research/pcic_scenarios.md:3 | both reports and the map rerun; group table and map identical, the rules' results the same | table md5 unmoved, map unchanged in git, report diffs are commits and md5s | ok |
| A52 | research/segment_group.md:3 | BULK, SALR and BULK from the published fit against 79ce4296 | three reports | ok |
| A53 | research/segment_group.md:47 | at most 1.02e-12; `area_source` and `pick` equal; 32 segments in SALR; 5.6e-6 `elev`, 3.1e-6 `aet_lc` | reports: 1.02e-12 and 4.55e-13; 0 differing; 32 (and 233 in BULK, not named); 5.58e-6, 3.12e-6 | ok |
| A54 | research/segment_group.md:47 | sampler and `layers.tif` are the same, so the difference is in the software beneath them | the polygons, read from each machine's own fwapg, are a third input not ruled out; the sentence says the cause was not isolated | loose |
| A55 | research/water_balance_method.md:11, 382 | the refit live from 2026-12-15 to 2026-12-27, then the same fit published again | manifest and compare report | ok |
| A56 | research/water_balance_method.md:256 | `q_m3s` over the segment's own area on the 53,833 segments | 53,800 with a balance row | loose |
| A57 | research/water_balance_method.md:258 | routed unless under 0.2 of the balance's at the watershed's outlet | pick remade on that flow: 0 off | ok |
| A58 | scripts/discharge_network_join.R:56, 83 | a missing subset prints NA, and NA means every row | the load record's `subset` is empty and its rows are the whole 102,790,688 | ok |
| A59 | tests/testthat/test-worker_exports.R:110 | a wrapped line, nothing else | diff | ok |
| A60 | vignettes/segment-discharge.Rmd:987 | the balance's months and days were made again at the stations the bundle names | the bundle's checks: 3 watersheds, 39 months, 1,095 days, 0 differing | ok |

### B. Copies elsewhere of a changed fact

| # | where | claim | measurement | verdict |
|---|---|---|---|---|
| B1 | research/pcic_scenarios.md:3, the inputs | the coverage report reads live build a1f0a66c | the tracked report names 79ce4296 | FINDING 1 |
| B2 | research/segment_group.md:3, the list of builds read | ends at a1f0a66c under #291 | the three tracked reports read 79ce4296 under #374; the same line's opening says so | FINDING 1 |
| B3 | research/pcic_scenarios.md:3, the scenario report's commit | made twice at b824bbe1 | the tracked report is from 6942ed38; the sentence is a dated record of #241's runs | loose |
| B4 | research/discharge_publish.md, picks, zeros, digest, recipe_id, sizes, times | - | search for each earlier value found no copy outside dated records | ok |
| B5 | CLAUDE.md, NEWS.md, README.md, R/ and man/, vignettes/, scripts/ headers: earlier build, digest, counts | - | only dated records (released NEWS entries, `Verified` lines) | ok |
| B6 | research/README.md:21, catchment_traits_segments.md:11-93 | 53,833, 52,280, 1,553, the area rule | count report | ok |
| B7 | R/wet_segment_monthly.R, wet_segment_daily.R, wet_segment_traits.R and man/ | what area a flow or depth is over | agrees with the rule and with the 715 exception | ok |
| B8 | vignettes/segment-discharge.Rmd:363-371 | what `area_source`, depth, coverage and `pick` are | agrees | ok |
| B9 | the live manifest's source descriptions | flow over the tree's area; routed shared by polygon area | agrees; both md5s present | ok |
| B10 | inst/receipt/discharge_fwa_v1.yaml | the two md5 inputs | agrees with the live receipt | ok |
| B11 | README.md:33-38 | flows at segment 17057325 | not one of the marked segments; annual 118 and 119 as printed | ok |
| B12 | research/temperature_network_model.md:24 | daily discharge per segment, in place | no area claim | ok |
| B13 | research/water_balance_method.md:262-275 | picks, flips and counts by basin | segment report | ok |
| B14 | CLAUDE.md, where the shipped run and its segment tables are | the remade fit has none until a flow rebuild | said of the first copy of the run, which this rebuild did not write to; not checked there | loose |

### C. Tracked reports

| # | report | measurement | verdict |
|---|---|---|---|
| C1 | discharge_publish | 79ce4296, `1ae9e657…`, 512 of 512 identical; 23 checks ok | ok |
| C2 | segment_flow_compare | after = `1ae9e657…`; 10 checks pass | ok |
| C3 | segment_lut_area | discharge tree `1ae9e657…`; every check passes | ok |
| C4 | segment_output | made before the build; 3,219,925, 1,312,918, 53,833, 20,497, 33,314, 22, 53,800 as elsewhere | ok |
| C5 | segment_daily_output | the same md5s, rows and 53,800 | ok |
| C6 | discharge_network_join | 79ce4296, `354453c1…`, 43 parts, 102,790,688 rows; picks agree | ok |
| C7 | segment_group_BULK, segment_group_BULK_published, segment_group_SALR | 79ce4296; 0 differing | ok |
| C8 | departure_site_gosnell_bulk, departure_site_gosnell_morr | `1ae9e657…`; values unmoved | ok |
| C9 | gauge_monthly_compare | names no build; only its commit moved | ok |
| C10 | pcic_coverage | 79ce4296; its 43-part digest `1b2b5b0e…` recomputed from the live manifest; bundle md5 equal | ok |
| C11 | scenario_basis | names no build; bundle and pilot md5s equal to the files | ok |
| C12 | a FAIL line in any changed report | none; the files holding the word are untouched by this diff | ok |

### D. `tbl()` on the cases it can meet

| # | case | result | verdict |
|---|---|---|---|
| D1 | missing string beside a value | prints NA, columns aligned | ok |
| D2 | missing string alone, one row | prints NA (the version before stopped with an error) | ok |
| D3 | missing number | prints NA | ok |
| D4 | missing logical | prints NA | ok |
| D5 | missing time | prints NA | ok |
| D6 | one row, one column | right | ok |
| D7 | zero rows | stops with `unsupported type`, exactly as before this diff; reachable only where the load record exists and lists no monthly segment load; a stop, not a wrong report | loose |

### E. The station sentence

| # | stations | rendered | verdict |
|---|---|---|---|
| E1 | one station | 08EE004 | ok |
| E2 | two | 08EE004 and 08EE013 | ok |
| E3 | three | 08EE003, 08EE004 and 08EE013 | ok |

### F. The bundles against 39835f81

| # | member | what differs or depends | verdict |
|---|---|---|---|
| F1 | segment_values.rds | daily part md5s, dates, commits, receipt, part sizes and md5s | ok |
| F2 | segment_map.rds | dates, commits, receipt | ok |
| F3 | monthly_values.rds | the same, the counts compared, `shape_stations` (2 to 3), `output_months` (0 to 0-12), one file md5 (the fit's output) | ok |
| F4 | chinook_sites_values.rds | digest, daily part md5s, date, commit, md5s of the two Gosnell reports | ok |
| F5 | what depends on `shape_stations` | one sentence, vignettes/segment-discharge.Rmd:987, computed from it; no caption or test (test-vignette_data.R: 379 expectations, 0 failed) | ok |
| F6 | what depends on `output_months` | nothing outside the script that writes it | ok |
| F7 | values at the calibration gauges on marked segments | 11 gauges; the bundles hold held-out depths and routed flow, not the published balance flow, so none should move and none did | ok |

**Where a sentence could be generalised past its set** (the mechanism behind earlier findings): the places are the ones giving the count of segments a statement holds on: NEWS.md:3, CLAUDE.md:94, discharge_publish.md:24, 139, 141, 143, 145, 147, 149 and 190, water_balance_method.md:256 and segment_group.md:47. Each was measured. Line 190 fails; the rest hold, or are loose by the 33 segments with no balance row or the 715 with an outlet.

**Private text:** the added lines outside `planning/`, the four bundles and the commit messages were searched for machine names, local paths, addresses and ports, private repository names, emails, credentials and session links. None found. Outside this diff, and already on `main`: scripts/segment_daily_output.R:41 holds a machine name in a header comment.

Total members: 103 (90 ok, 10 loose, 3 under a finding).

## Findings

- **[severity: bug]** research/pcic_scenarios.md:3 — the paragraph says which build the coverage report reads, and still names the build before. It says "the coverage report the live published build a1f0a66c"; `data/checks/pcic_coverage_20260717.txt` now names live build 79ce4296 (segment table 3db89b67). This diff added the 2026-12-27 rerun to the same line and left this copy. research/segment_group.md:3 has the same gap: its list of the builds the group reports were made against ends at "`042b51cc4a` and a1f0a66c under #291", while the three tracked reports read 79ce4296 under #374. Fix: name 79ce4296 (rerun by #374, the group table's md5 unmoved) in the first, and add "and 79ce4296 under #374" to the second.
  - **Rule:** code-check.md "Documentation Staleness"
  - **Inside an earlier fix:** no
- **[severity: bug]** research/discharge_publish.md:190 — "the live build moved none, and changed the default flow on the 20,497 segments above" gives the size of the set as the number that changed. Held to the earlier flow (the polygon's, from the unchanged watershed parts), the annual default flow changed on 20,186 of the 20,497: 276 hold 0 m³/s in both builds, and 35 hold the same flow, the two areas being equal to rounding. The section is what a reader uses to count the values that moved under a threshold, so the number should be the measured one. Fix: "changed the default annual flow on 20,186 of the 20,497 segments above", or drop the count.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** no; it is the mechanism of the earlier findings, in a sentence new to this diff
