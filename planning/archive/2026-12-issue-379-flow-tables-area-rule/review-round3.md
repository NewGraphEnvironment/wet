## Checklist read

- `index`: whole.
- code-check-python.md: in full (no Python in the diff).
- code-check-r.md: 29 headings of 138, each to about 1,100-1,300 characters with evidence blocks cut, 109 not. Read: Tests that silently do not run; A `skip_if_not()`; Under `R CMD check`; `sort()` and `order()` collate; `stats::aggregate()`; `deparse(body(f))`; `deparse()` re-encodes; `match()` treats NA; `expect_false(identical())`; `tolerance` in testthat; `data.frame()` recycles; Postgres row order; Rscript reads a script as it runs; A `pkg::` call in a test; `ifelse()` with an all-NA test; `system2(stdout = TRUE)`; `clusterApply()` returns `NULL`; `$` on a list; `modifyList()`; A database driver's value; `paste()` with a zero-length argument; `unlist()` prefixes; `[[` on a named atomic vector; `load_all()` and the floor; `identical(-0, 0)`; `vapply(..., USE.NAMES = FALSE)`; `fs::file_move()`; `nzchar(NA)`; `sprintf("%g")`.
- code-check-shell.md: 4 headings of 77 (`git diff a..b`; Git plumbing calls; An S3 multipart ETag; A `pgrep -f` waiter), 73 not.
- code-check-spatial.md: 6 headings of 103 (GDAL reserves / PSOCK workers outlive; FWA `upstream_route_measure`; FWA main flow; FWA lookup area; A relation between FWA watershed codes; An ogr2ogr load's column order), 97 not.
- code-check.md: the prose of the 14 H3s under `## Mechanisms`, `|` rows skipped, the longest cut at about 3,000-4,200 characters; and Do not edit files a long test run is reading; Documentation Staleness; Test the cold/create path; An assertion that matches an interpolated value. The other headings not.

## The mechanism

A thing is right where it is made and is not followed to every place that takes it.

- In code: a function's shape, a name or a token is changed or added in a library, the library's tests pass, and nothing runs the script that joins the pieces. Round 1's unsent `build_code()`, its two parsed-not-run libraries, and now round 2's `sfc_at()`, whose one caller outside the library passes the result on as a rule (finding 1). Every place this reaches: the top-level code of the five scripts, which no test runs. I walked each call from a script into the two libraries by hand (table B, "Calls from the scripts"); one is broken.
- In sentences: the rule has four conditions (main-flow tree or not, own line, coded below, source) and a second fact hangs on it (`pick` is made before the flow is scaled). A sentence written for the common segment drops one condition. Every place it reaches is table A: two families are left, "coded further down" without "on its own line" (finding 3), and "a fifth of the balance's" read against a balance flow that is now scaled (finding 2), plus one last copy of round 1's "both flows at the polygon's outlet" (finding 4).

Measured for the tables, on the trial's monthly table (month 0) and the local database, read only:

| what | count |
|---|---|
| rows: routed `polygon` / balance `mainflow_tree` / balance `polygon` | 3,377,037 / 53,800 / 4,476,139 |
| picked: the same | 3,219,925 / 20,497 / 1,292,421 |
| segments with both sources, in the case / not | 35,549 / 3,338,584 |
| in the case, both sources, balance picked | 2,246, of them 600 with routed at or over 0.2 of the balance's published flow |
| in the case, routed picked with routed under 0.2 of the balance's published flow | 3 |
| outside the case, the pick against 0.2 of the published balance | 0 exceptions |
| segments off their polygon's own line whose polygon carries the same river's code and is coded below them | 22,558, of them 17,159 on the main-flow tree |

## A. Sentences

Verdict: ok; F<n> = the finding; "loose" = not exact, but nobody acts on the difference, so not a finding.

| # | where | claim | about | verdict |
|---|---|---|---|---|
| 1 | R/wet_segment_monthly.R:27-29, man | the balance's flow is the one at the polygon's outlet, one exception | balance, all | ok; off the line it is still that polygon's outlet |
| 2 | :29-31 | on 1.2 % the polygon is on the own line, coded further down | case | ok, 53,833 of 4,510,368 |
| 3 | :30 | nearly always with a larger basin | case | ok, 46,380 read over 1 % high, 97 over 1 % low |
| 4 | :31-32 | there the flow is the polygon's depth over the segment's own area, the tree's that the traits give | balance, case, months 0-12 | ok |
| 5 | :33-35 | routed is not adjusted; shared by the area at the polygon's outlet; still that outlet's flow but on a segment holding one of PCIC's | routed, case | ok, 715 excepted; changed twice before |
| 6 | :36-37 | in the published rows, not here, the mark reads as said | both sources, all | ok once uploaded; the plan holds the merge until then |
| 7 | :38-39 | `runoff_mm` and `coverage` of a balance row are its polygon's | balance, all | ok; changed twice before |
| 8 | same passage, cut in round 2 | how the default is chosen | both | nothing false left here; the article's rule is now the only one a reader meets, see F2 |
| 9 | R/wet_segment_daily.R:22-25, man | "the 1.2 % of main-flow segments whose watershed polygon is coded further down the river": days over own area | balance, days | **F3** |
| 10 | same | routed days are not adjusted, as the months | routed, days | ok |
| 11 | vignettes/segment-discharge.Rmd:364-367 | columns, `coverage` NA on routed, depth NA off the line | both | ok |
| 12 | :367-369 | "Some segments are given a watershed polygon measured further down their river. There the balance's flow is taken over the segment's own upstream area and `area_source` reads `mainflow_tree`" | balance | **F3** |
| 13 | :370 | depth and coverage stay the polygon's, routed is not adjusted | case | ok |
| 14 | :288-291 (not edited, its fact moved) | balance picked where routed is under a fifth of the balance's | both sources, own line | **F2** |
| 15 | inst/receipt/discharge_fwa_v1.yaml:11-13 | lookup: md5 over every segment and its polygon | lookup | ok |
| 16 | :13-14 | one over the case, "which the two's watershed codes decide" | case | loose: the line keys decide too |
| 17 | :14-16 | mainflow_tree: md5 over sources, areas, polygons; fwapg records no commit | tree | ok |
| 18 | :16-17 | the balance's flow stands on that area where the polygon is further down | case | loose, as 12 |
| 19 | :17-18 | "both md5s by scripts/segment_lut_area_lib.R" | three md5s named | loose: the case's is `sfc_case_md5()` |
| 20 | scripts/discharge_publish.R:10-13 | every written flow and five columns checked, rule restated apart | all parts | ok |
| 21 | :37-38 | daily parts written and checked by WET_WORKERS processes, 4 unless set | daily | ok |
| 22 | :54-55 | what each sourced lib is for | | ok |
| 23 | :316-318 | rule restated, from the tree and lookup both tables name | all | ok |
| 24 | :326 stop | the database's tree, lookup or segments are not the reports' | both reports | ok, names all three |
| 25 | :437-440 manifest, routed | flow shared by the polygon's area, "which on 1.2 % of main-flow segments is measured further down the river (area_source mainflow_tree on wet_balance's rows)" | routed | **F3** |
| 26 | :449-453 manifest, balance | on own line, coded further down: polygon's depth over the tree's area; depth and coverage the polygon's | balance | ok, all conditions there |
| 27 | :462-464 manifest, balance (kept) | a month's days average to its month | balance, days, scaled or not | ok |
| 28 | :487, :443 provenance | the md5s of tree and lookup | both | ok |
| 29 | :597-604 | what each value check compares | monthly | ok |
| 30 | :604-607 (kept) | copied values exact, "only the two means of twelve months meet within 1e-9" | monthly checks | loose: a scaled flow and a depth meet within 1e-12 |
| 31 | :620-622 | every column but keys and period; mark's text is `sfc_check_mark()`'s | parts | ok |
| 32 | :633, :643 | depth, mark, pick made again; default by drainage | parts | true of the intent; the code stops there, F1 |
| 33 | :702-707 | days equal, 1e-12 where scaled; months 1e-9; five columns; depth, mark, pick | daily | ok |
| 34 | :711, :734, :740-741 | what each input frame holds | daily | ok |
| 35 | :843-844 | depth and coverage are the watershed's; depth, mark, pick follow on every row | both | ok |
| 36 | :897-898 | watershed parts stand on no segment's area, same writer same bytes | watershed | ok |
| 37 | :899-901, 930 | "identical", "other bytes", "not read"; "the tree that was live when this was built" | 24 parts | ok; a key new to the live tree would read "not read", none is |
| 38 | :920, 921, 850-851, 879 | check names and heading "five segment columns" | both datasets | ok |
| 39 | scripts/discharge_publish_own.R:18-20 | the tables are built with the two libs, not the two listed files | | ok, traced by test-publish_own.R |
| 40 | scripts/segment_daily_output.R:21-23 | scaled where the monthly row is marked; depth the watershed's | balance, days | ok |
| 41 | :28-30 | depth over the watershed's area, NA where the monthly row's is | both | ok |
| 42 | :31-36 | days average to months, each watershed's and segment's, or nothing is written; tree and lookup the report's; the mark worked out again | both | ok (pieces are written, no table) |
| 43 | :38-40 | workers, about 8 GB, files of their own | | ok; 8 GB not measured |
| 44 | :143-144, :92-94 | what is read, what the table does not depend on | | ok |
| 45 | :147 stop | "main-flow tree or lookup is not the one" | also fires on the case's md5 alone | **F6** |
| 46 | :218, :231, :247 stops | mark differs; days do not average; routed row marked | group | ok |
| 47 | :222, :314, :324 | comments on guard, group file, order | | ok |
| 48 | :399-401 report | segment-months compared; segments scaled | balance | ok; the count is of segments, 53,800 expected |
| 49 | scripts/segment_flow_check_lib.R:1-5 | what it is, who uses it, no table built from it | | ok since round 1's fix |
| 50 | :7-9 | returns; copied exact, remade 1e-12 | all checks | ok |
| 51 | :13-15 | sfc_sql's columns; C-order text for ltree | | ok |
| 52 | :30-32, :51 | sfc_fetch, sfc_polygons | | ok |
| 53 | :57-60 | own, case, poly_m2, ratio; ratio 1 outside | segments with a polygon | ok |
| 54 | :74 | same md5 as the build's, from the rule restated | case | ok, equal on the made-up basin |
| 55 | :79, :82 | "The rule for `ids`"; columns, not a frame | | true for the four callers inside, not for the fifth, F1 |
| 56 | :95-96 | scaled by the rule, exact outside | balance | ok |
| 57 | :107-109 | area by source; a routed row off the line has no depth, no other row lacks one | both | ok |
| 58 | :120 | the mark | both | ok |
| 59 | :128-131 | "Both flows are taken at the polygon's outlet" | both | **F4** |
| 60 | :143 | pick on every row | both | ok |
| 61 | :151-160 | what each count is; the caller holds `rows` | two builds | ok |
| 62 | scripts/segment_flow_compare.R:1-2 | set-aside build against the new, every row | both datasets | ok |
| 63 | :8-12 | flow, mark, other columns, watershed and fit files | full run | ok; the rehearsal leaves out watershed group, parts and fit, as line 142 and the report's title say |
| 64 | :14-18 | what each tree is held to; the database | full run | ok |
| 65 | :18-21 | no path or time; where it writes; WET_WORKERS | both modes | ok |
| 66 | :48 | "5b45fbe6 # origin/main when #379 was planned" | | **F6** |
| 67 | :26 usage, :63, :81, :84, :88 stops | what is wrong | | ok |
| 68 | :100, :141 | the table's own files and sources | rehearsal | ok |
| 69 | :189-196 check names | twins; rows listed, none twice; one side; columns; flow; mark; what moved | both | ok; "only in the case" is a count, the flow check beside it names the row |
| 70 | :197 | the five Bulkley segments are in the case | | ok |
| 71 | :203-204 | watershed and fit files byte for byte | full run | ok |
| 72 | :206-223 report lines | before, after, scaled, moved, largest | | ok |
| 73 | :224-229 | how far the annual flow moved, ">5 %", "halved", "with no flow before" | balance, case, month 0 | ok ("halved" is more than half off; no flow is a flow of 0) |
| 74 | scripts/segment_flow_lib.R:1-3 | who uses it | | ok |
| 75 | :5-9 | the balance's flow, the case, depth kept, the mark | balance | ok; "further down the river" for the 578 whose codes run out of order is the tracked report's own caveat |
| 76 | :11-14 | routed's flow and depth at the polygon's outlet, but on an outlet's segment; pick before scaling | routed | ok |
| 77 | :16-18, :20-21, :35 | what goes where, the query, `case` | | ok |
| 78 | :43-46 | md5s; the case's, "which the codes decide" | | loose, as 16 |
| 79 | :72-73, :88-89 | ratio NA outside; untouched where NA | | ok |
| 80 | :104-105 | written by two scripts, held by the daily script and the publish | | ok, the comparison too |
| 81 | :65, :75, :76, :80 stops | what is wrong | | ok |
| 82 | scripts/segment_group.R:18-21 | balance rows, flow over own area where marked | balance | ok |
| 83 | :425 | routed's flow against the balance's at the polygon's outlet, before scaling | both | ok since round 1 |
| 84 | :456-457, :461 | routed rows' mark; mark as numbers | routed | ok |
| 85 | :606 report | segments whose flow is over the tree's area | with a balance value | ok |
| 86 | scripts/segment_lut_area.R:1-3, 9-16 | what it counts | | ok |
| 87 | :17-20 | what it checks, on annual rows | month 0 | ok |
| 88 | :22-23, :33-35 | live manifests; a local one, its report to the logs | both modes | ok |
| 89 | :78, :180, :306-307 | stop and comments | | ok |
| 90 | :389-394 check names | same case; annual flow; mark; pick | month 0 | ok; changed twice before |
| 91 | :407-411 | live or UNPUBLISHED | | ok |
| 92 | :416-417 | area and flow on the tree's area; depth, coverage; routed not adjusted | case | ok |
| 93 | :448 (not edited, its fact moved) | "routed PCIC has a flow far below it (under 0.2 of it) on" 2,246 "of the balance's picks" | case, both sources | **F2** |
| 94 | :448, second half | the rest have no routed flow | case | ok, 18,251 |
| 95 | :450-451 | routed not adjusted, shares by the outlet's area, depth over it | routed | ok; changed twice before |
| 96 | :461 | rows checked, off the rule | month 0 | ok |
| 97 | scripts/segment_output.R:12, 20-25 | scaled where the outlet is "further down the segment's own river"; every other row polygon | both | loose, as 12: line 33 and the library state the own-line condition |
| 98 | :35-40 | pick on the balance's as at the watershed's outlet; off the line routed kept | both | ok; changed twice before |
| 99 | :50, :116-117, :122, :151, :168 | comments and stamp | | ok |
| 100 | :238-239 | the count's tree and lookup give its segments; with run, fit, routed its picks | | ok |
| 101 | :246-247, :250-251 stops | counts differ from the count's | | ok |
| 102 | :292 report (not edited, its fact moved) | "routed PCIC unless its annual flow is under 0.20 x the balance's" | both | **F2** |
| 103 | :309-314 | segments, picks, rows, routed not adjusted | case | ok, equal to the measured rows |
| 104 | :315 | not the count's inputs, "held to no count" | picks | ok for picks; the sum may still be held |
| 105 | :340 (kept) | flipped: routed under the cut | both sources | F2, same rule |
| 106 | data/checks/segment_output_20260717.txt:20-23 | the trial's lines, "their picks are made on both flows before that, at the watershed's outlet" | case | round 1's; the rebuild replaces it |
| 107 | tests/testthat/helper-discharge.R:4-6 | 701002's flow is over the tree's area | fixture | ok |
| 108 | helper-segment-flow.R comments (11-16, 38-41, 72) | each made-up segment's kind; 12's routed under 0.2 at the outlet, over at the segment | fixture | ok, 0.336 of the scaled flow |
| 109 | test-segment_flow_check_lib.R, header and 4 names | passes on a build by the rule, red on each planted row | fixture | ok |
| 110 | test-segment_flow_lib.R, header and 4 names | no other number moves; rows; refusal; same case in BULK | fixture, BULK | ok |
| 111 | test-wet_db_load.R name | refused, loads once dropped | | ok |
| 112 | test-worker_exports.R:1-4 | what a worker finds; runs under devtools::test() only | | ok |
| 113 | :69, :82 | "have what they read, when they read it"; "each way a name can fail to be there, put in" | five scripts | **F5** |
| 114 | :75-77 | the number of calls | five scripts | ok, reproduced: 1, 3, 3, 4, 3 |
| 115 | DESCRIPTION crate floor | 0.28.0 | | ok, installed and holds the column |

Outside the diff, copies of a changed fact (115 rows above; 12 here):

| where | fact | named by the plan |
|---|---|---|
| research/discharge_publish.md:100-139 | five columns checked, routed's flow and the area, 600 and 3, trees differ | yes, Phase 5 |
| research/catchment_traits_segments.md:5, 55-68 | earlier parts kept until the flow tables follow | yes |
| research/water_balance_method.md:256-283 | columns, pick's rule, depth | yes |
| research/segment_group.md, research/pcic_scenarios.md, research/README.md | columns, pick counts, area | yes |
| CLAUDE.md:31, 55-58, 93 | columns, the scripts, the warning against dividing | yes |
| NEWS.md | the bullet | yes |
| data/checks/segment_lut_area.txt:93, segment_group_*.txt, discharge_publish_*.txt, segment_daily_output_*.txt | tracked reports | yes, rerun |
| README.md:14 | default source, "reads far too low" | holds |
| R/wet_segment_traits.R | recipe and `area_source` | holds; its note that the trees differ is gone |
| R/wet_source_pick.R:1-14 | the rule, on the flows it is given | holds |
| research/temperature_network_model.md:22, 24; vignettes/articles/segment-temperature.Rmd:459 | area, daily discharge | holds |
| crate 0.28.0's two schemas | every column's note | holds, `pick`'s among them |

## B. Guards

Sides: "apart" = the two come from different derivations. The last column is what a probe or reading gave for nothing compared, an empty side, NA, a repeated and a missing row.

| # | guard | compares | apart | turns red on | empty / NA / repeat / missing |
|---|---|---|---|---|---|
| 1 | sfl_ratio(): length, NA case, area | inputs | n/a | wrong length, NA case, area NA, 0, negative, Inf | stops |
| 2 | sfl_flow(): rows | q and ratio | n/a | another length | stops |
| 3 | sfl_segments(): rows and duplicates | rows read, a count query | yes | a group lost or doubled | stops |
| 4 | sla_md5_all(): groups and md5s | | n/a | NA, repeat, another length | stops |
| 5 | sfc_fetch(): rows | rows read, a count query | yes | a group lost | stops; a repeat is 6's |
| 6 | sfc_rule(): duplicates | ids | n/a | a segment twice | stops (probed) |
| 7 | sfc_at(): polygon, ratio | published ids, the rule | yes | an id with no polygon, no area | stops (probed); **stops on every call from discharge_publish.R:678, F1** |
| 8 | case md5: table scripts, BUILD, compare | sla_class() by ltree, sfc_rule() by text and run codes | yes | any segment in one case only | equal on the basin; empty cases would be equal, 53,833 held in 24 |
| 9 | sfc_check_flow | parts, fit output or published polygon times the rule | yes | value, side, key | empty part 78 of 78 differ; NA 1; repeat stops; missing counted |
| 10 | sfc_check_depth | a row's depth, its flow over the area | yes | either moved | a missing row or NA in both is not seen; the BUILD holds `compared` to the rows and 9 sees both |
| 11 | sfc_check_mark | text, the rule | yes | swap, NA, other text | a repeat not seen; 9 stops on it |
| 12 | sfc_check_pick, sfc_routed_default | pick, the source rule written out again | yes | swap, NA, segment not in the default | as 11 |
| 13 | sfc_compare(), four faults | two builds | yes | probed: one side, column, flow, mark, routed scaled | both empty 0 faults; repeat 0 faults; `rows` against both manifests catches both |
| 14 | BUILD: input_lines in both reports | database now, reports | yes | tree, lookup, case | an absent line stops |
| 15 | BUILD: column names, monthly and daily | file, list | yes | a table without the column | stops |
| 16 | write_day(): group, one pick a day | rows | yes | another group, two or no picks | stops |
| 17 | BUILD balance_values, balance_depth | parts, `output/` | yes | value; count against the tally | empty fails by count |
| 18 | BUILD parts_as_table, 5; daily_values, 7 | parts, tables | yes | value, count, a check that never ran | empty fails; NA mark equal on both sides here, 19 sees it |
| 19 | BUILD area_depth, area_source, pick_again, and daily_ | 10, 11, 12 | yes | as they do; count | empty fails; **monthly half never reached, F1** |
| 20 | BUILD daily_months, daily_segments, daily_picked | parts, monthly parts and report | yes | value, set, count | empty fails |
| 21 | check_day(): weights, watersheds found | | yes | a segment with none | stops |
| 22 | BUILD anyDuplicated(bal_in$id) | | n/a | a watershed twice | stops |
| 23 | BUILD ws_said | parts, live manifest | yes | reported, not a check, as said | "not read" |
| 24 | segment_output: 53,833 | rows of the case, a tracked count | yes | codes moved under the count's md5s | off when the md5s differ, by design |
| 25 | segment_output: 20,497 / 33,314 / 22 | picks, the count | yes | picks moved on the count's inputs | names fit, run, release, routed since round 2 |
| 26 | segment_output: one pick, rows (kept) | | yes | | stops |
| 27 | daily: input lines | database now, monthly report | yes | tree, lookup, case | absent stops; message F6 |
| 28 | daily: area_source identical() | the class again, the monthly rows | same function, another read | mark, order, NA | stops |
| 29 | daily: segment-months | scaled days, monthly table | yes | 1e-9 | NA stops; size is the rows' own |
| 30 | daily: routed marks | monthly rows | n/a | any other or NA (`all()` gives NA, `if` stops) | stops |
| 31 | daily: watershed identity, routed months, counts (kept, now per worker) | | yes | | summed, largest and smallest by name; order restored, probed |
| 32 | build_group(): duplicates; files and rows against the tally | pieces, tally | yes | a lost or doubled piece | stops |
| 33 | compare: tree lines | manifests, reports at two commits | yes | another tree, fit file or receipt | stops |
| 34 | compare: inputs, case, province run | database, report, manifest | yes | any | stops |
| 35 | compare: verify() | files, manifest | yes | size or md5 | stops |
| 36 | compare: twins, rows listed | the two part lists; joined rows, both lists | yes | a part on one side, a repeat | the rehearsal lists its own files |
| 37 | compare: moved within scaled | counts | with 13's flow | routed scaled gives 13 against 0 | a swap of one in, one out passes here, 13's flow gives 2 (probed) |
| 38 | compare: five segments; watershed and fit files | | yes | | empty new list fails on `missing` |
| 39 | group: comparisons of mark and pick | this build, published | yes | reported and listed, as before | NA against a value differs; one side stops |
| 40 | count: live() by "tree" or "live" md5 | manifest, report at HEAD | yes | another tree | stops |
| 41 | count: same case | sla_class(), sfc_rule() | yes | planted class | stops on neither, fails |
| 42 | count: flow, mark, pick | published rows, published polygons, rule | yes | value, lost balance row, planted mark | `at_outlet` above 0; a lost routed row on one of the 2,904 routed-only segments is not seen here, the parts' md5s hold it |
| 43 | count: duplicates of q_p | | n/a | a polygon twice | stops |
| 44 | test-segment_flow_lib.R, 4 tests | made-up basin by hand; BULK by two queries | yes | as named | the database test skips without fwapg |
| 45 | test-segment_flow_check_lib.R, 4 tests | planted rows | yes | the named check | none passes empty; none joins sfc_at() to another check, so F1 passes |
| 46 | test-wet_db_load.R | table without the column | yes | | row count held |
| 47 | test-worker_exports.R | names read, names there, in order | yes | a name not sent, a lib not sourced, sent late (probed: vc_row, day_fold, plant) | **the setup block's own reads and the package are not looked at, F5** |
| 48 | helper-segment-flow.R skip_if_not | scripts/ | n/a | | skips under R CMD check |

48 guards.

Calls from the scripts into the two libraries, in run order: segment_output.R `sfl_segments`, `sfl_ratio`, `sfl_flow`, `sfl_area_source`, `sfl_input_lines`: ok. segment_daily_output.R the same, the last three on workers that source both libraries: ok. segment_group.R `sfl_group_segments`, `sfl_ratio`, `sfl_flow`, `sfl_area_source`: ok. discharge_publish.R `sfc_fetch`, `sfc_polygons`, `sfc_rule`, `sfc_case_md5`, `sfc_check_flow` on `rule`'s rows: ok; **`sfc_at` into `sfc_routed_default` and the three checks: broken**; on workers with `x$rule`, a data frame: ok. segment_flow_compare.R `sfc_fetch`, `sfc_rule`, `sfc_case_md5`, `sfc_compare`: ok. segment_lut_area.R `sfc_sql` on workers, `sfc_rule`, `sfc_check_flow`, `sfc_routed_default`, `sfc_check_mark`, `sfc_check_pick` on `rule`: ok.

Worker loops, in order: every name each function reads is there when it is read, in all five scripts and both readers, the setup blocks' `wd` and `rule` included; results are put back in order. `eval()` in test-worker_exports.R runs only literal `c(...)` vectors and function definitions, so no script code runs.

R CMD check: `tools:::.check_packages_used_in_tests()` on the checkout names nothing now; `tools::checkRd()` is clean on both help pages and they match the roxygen text; no non-ASCII character was added to R code.

## Findings

- **[severity: bug]** scripts/discharge_publish.R:677-683 — the BUILD stops at its first drainage. `here <- sfc_at(rule, ids)` is passed on as the rule to `sfc_routed_default()` and, through `vc_rule()`, to the depth, mark and pick checks, and each of those calls `sfc_at()` again, which looks `linear_feature_id` up in it. Since round 2 (bdde9e26) `sfc_at()` returns a list of `own`, `case`, `poly_m2` and `ratio` with no ids, so every lookup is NA and the run ends with "a published segment has no polygon in the lookup". Reproduced on the tests' made-up basin with the script's own calls. It comes after the old local tree is deleted and every monthly and daily part is written (77 minutes for the daily parts in the last build), and the message blames the lookup. No test joins the two functions, so the suite stays green. True remedy: `here <- rule[match(ids, rule$linear_feature_id), ]` (depth, mark and pick then give 0 differing on the same basin), or pass `rule`; and a test that hands one drainage's rows through the same calls. This is a passage changed in round 2 (`sfc_at()`).
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: bug]** vignettes/segment-discharge.Rmd:288-291, scripts/segment_lut_area.R:448, scripts/segment_output.R:292 (and 340) — the default source is stated as a comparison with "the balance's" annual flow, and the balance's published flow is no longer the one compared. On the trial's monthly table, of the 2,246 segments in the case where the balance is picked over a routed flow, 600 have routed PCIC at or above a fifth of the balance's published flow, and on 3 routed is picked below it; outside the case there are no exceptions. So the article's rule, applied to the rows it describes, gives another source on 603 segments, and the count's line "routed PCIC has a flow far below it (under 0.2 of it) on 2,246" is false for 600 of them, in a section headed "Flow published in the case". The lines are not edited by the diff; the diff changed the flow they are about, and the plan names none of the three. Wording that is true of every segment: in the article's new paragraph, "`pick` was chosen before that change"; in the count, "under 0.2 of the balance's at the polygon's outlet"; in the segment report, "under 0.20 x the balance's at the watershed's outlet". Not the sentence cut in rounds 1 and 2, which claimed a comparison on every segment: these say only when the balance's flow is taken.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** R/wet_segment_daily.R:22-25 (and man/wet_segment_daily.Rd:66-69), vignettes/segment-discharge.Rmd:367-369, scripts/discharge_publish.R:437-440 — three sentences for readers leave out "on the segment's own line". A side channel carries its river's code, and on 22,558 segments off their polygon's own line, 17,159 of them on the main-flow tree, the lookup's polygon is the same river's and coded below the segment. The balance is not adjusted there and `area_source` reads `polygon`, but the daily help says the days of "the 1.2 % of main-flow segments whose watershed polygon is coded further down the river" are over the segment's own area (that description fits 1.6 %), the article says the same of every segment "given a watershed polygon measured further down their river", and the manifest's routed description gives 1.2 % and the mark for the wider set. A reader with a side channel takes a whole river's flow for the side channel's own. True wording: "On the 1.2 % of main-flow segments whose watershed polygon is on their own line but coded further down the river, ..."; "Some segments on their watershed's own line are given a polygon measured further down their river. There ..."; "which on 1.2 % of main-flow segments is on the segment's own line but measured further down the river". The monthly help and the manifest's balance description have the condition.
  - **Rule:** code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's"

- **[severity: fragile]** scripts/segment_flow_check_lib.R:130-131 — "Both flows are taken at the polygon's outlet, so the balance's is put back there" is the last copy of what round 1's second finding corrected elsewhere. On a segment that holds one of PCIC's outlets (715 in the case) routed flow is not the one at the polygon's outlet. True wording: "The balance's flow is taken at the polygon's outlet, as the published pick took it, so a scaled one is put back there; routed PCIC's is as published."
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** tests/testthat/test-worker_exports.R:48, 69, 82 — the rebuilt guard does not look at what a `clusterEvalQ()` block itself reads, nor at whether that block loads the package, though the test's name says workers have what they read and line 82 says each way a name can fail is put in. Run on edited copies in memory, it reports nothing missing with `"wd"` taken out of the first export in scripts/segment_daily_output.R or scripts/discharge_publish.R, with `"rule"` taken out in scripts/segment_flow_compare.R, or with `devtools::load_all()` taken out of the daily script's block. Each would stop the workers, the first with `object 'wd' not found` (reproduced on two workers), in the daily script and the BUILD after the old output is deleted. No such gap exists today. Remedy: in the `clusterEvalQ` branch, count the names the block reads that the script defines against `there` first, and require `load_all` in the block where the worker functions reach a package object; or narrow the two sentences. Changed in rounds 1 and 2.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_flow_compare.R:48 and scripts/segment_daily_output.R:146-149 — two lines name the wrong thing to whoever meets them.
  1. `old_report_at <- "5b45fbe6"  # origin/main when #379 was planned`: that commit is of 2026-12-04; #379 was planned at 6707a795, 2026-12-26, with 54 files under `R/` and `scripts/` changed between them. What the commit is, and why it is the one: "the commit holding the set-aside build's publish report, its code as that build ran it".
  2. The daily script's stop says "the database's main-flow tree or lookup is not the one" the report names, but since round 1 it also fires when only the segments in the case differ, which is a change of watershed codes with both md5s equal. The BUILD's message was mended for this and this one was not: "main-flow tree, lookup or segments further down their river are not the ones".
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

Private text: the diff was searched for host names, machine paths, credentials, private repositories and people; nothing found.

Not run: any script under scripts/, the test suite, any worker loop on real data. Database and parquet reads were read only and took under two minutes in all.

index, diff and changed files read from file (the changed scripts from the checkout at bdde9e26)
