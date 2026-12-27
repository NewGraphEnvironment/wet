## Checklist read

- `index`: whole.
- code-check-python.md: in full (no Python in the set).
- code-check-r.md: 16 of 138 headings, evidence blocks cut: Tests that silently do not run; A `skip_if_not()`; `modifyList()`; Inserting a helper; `paste()` with a zero-length argument; Under `R CMD check`; `deparse(body(f))`; `match()` treats NA; `expect_false(identical())`; `tolerance` in testthat; `[[` on a named ATOMIC vector; `data.frame()` recycles; Rscript reads a script as it runs; A `pkg::` call in a test; `clusterApply()` returns `NULL`; `ifelse()` with an all-NA test. 122 not.
- code-check-shell.md: 2 of 77 (`git diff a..b`; Git plumbing calls), 75 not.
- code-check-spatial.md: 4 of 103 (GDAL reserves / PSOCK workers outlive; FWA main flow; FWA lookup area; A relation between FWA watershed codes), 99 not.
- code-check.md: the prose of the 14 H3s under `## Mechanisms`, `|` rows skipped; and Do not edit files a long test run is reading; Test the cold/create path; Documentation Staleness; An assertion that matches an interpolated value. The other headings not.

index, diff and changed files read from file (diff: `git diff bdde9e26 39835f81`; files from the checkout at 39835f81)

## The set

Verdict: ok = holds, by the measurement or reading named. "loose" = not exact, nobody acts on the difference, not a finding.

### 1. The hunks of 39835f81 (18 members)

| # | where | what | verdict |
|---|---|---|---|
| 1 | R/wet_segment_daily.R:22-25 | on 1.2 % of main-flow segments the polygon is on the own line, coded further down; days over own area, routed not adjusted | ok: 53,833 of 4,510,368 tree segments = 1.19 %; every one is on the tree; own-line condition now there |
| 2 | man/wet_segment_daily.Rd:66-69 | the same | ok, same words as the roxygen text |
| 3 | scripts/discharge_publish.R:437-441 | manifest, routed: the polygon, on 1.2 %, is on the own line but further down; the mark is on wet_balance's rows | ok: trial table, 53,800 balance rows in the case all `mainflow_tree`, 35,560 routed all `polygon` |
| 4 | scripts/discharge_publish.R:678 | `here` is the rule's rows for the drainage | ok: run, see 3 below |
| 5 | same, comment "which every check looks up again" | | loose: the pick check looks up the default, made from `here` |
| 6 | scripts/segment_daily_output.R:146-149 | stop names tree, lookup or segments | ok: the three lines `sfl_input_lines()` writes, any one absent stops |
| 7 | scripts/segment_flow_check_lib.R:128-132 | the default's rule; balance put back at the outlet; routed as published | ok: true of the code and of the 715 segments holding an outlet |
| 8 | scripts/segment_flow_check_lib.R:155-162 | the four faults and the three counts, rewrapped | ok, no word changed |
| 9 | scripts/segment_flow_compare.R:48 | the commit holding the set-aside build's publish report | ok: that commit's report names parts md5 7282f2f3..., no failed check |
| 10 | scripts/segment_lut_area.R:448-449 | of the balance's picks, routed under 0.2 of the balance's at the polygon's outlet on N, the rest without routed flow | ok: rendered; measured 2,246 all under at the outlet (600 at or over 0.2 of the published flow), 18,251 without |
| 11 | scripts/segment_output.R:292-294 | the source rule, at the watershed's outlet | ok: rendered; two lines, one format argument |
| 12 | tests/.../test-worker_exports.R:25-30 | header comment | ok, see 5 below |
| 13 | :33, :37 | package objects counted among what a worker function reads | ok: run |
| 14 | :51-58 | what the set-up block reads, and whether it loads the package | ok: run |
| 15 | :92-93 | "ways a name can fail", five named | ok: each has a planted row |
| 16 | :108-109 | `wd`, `rule` left out | ok: give exactly "wd", exactly "rule" |
| 17 | :110-111 | the package not loaded | ok: gives wet_shape_daily, wet_shape_predict, wet_month_days |
| 18 | vignettes/segment-discharge.Rmd:367-371 | own line; flow, mark, depth, coverage; routed; `pick` chosen before | ok, see 4 below; body prose 1,846 words, cap 2,000 |

### 2. Calls and what each is given (29 members)

| # | call | given | returns to | verdict |
|---|---|---|---|---|
| 19 | sfc_at, check_lib:99 (check_flow) | a rule frame | columns, used in place | ok |
| 20 | :111 (check_depth) | same | same | ok |
| 21 | :122 (check_mark) | same | same | ok |
| 22 | :137 (routed_default) | same | same | ok |
| 23 | test-segment_flow_check_lib.R:24, 26 | same | error text only | ok. No caller now passes sfc_at()'s list on as a rule |
| 24 | sfc_rule, discharge_publish.R:320 | sfc_fetch()'s rows, sfc_polygons() | `rule`, a frame | ok |
| 25 | segment_flow_compare.R:86 | same | id, case, ratio only; sfc_compare() and sfc_case_md5() read no more | ok |
| 26 | segment_lut_area.R:216 | workers' sfc_sql rows, `up` | a frame | ok |
| 27 | tests (5 calls) | made-up basin | a frame | ok |
| 28 | sfc_routed_default, discharge_publish.R:679 | parts and `here` | `default`, bound over drainages, read by id | ok: run |
| 29 | segment_lut_area.R:313 | annual rows, `rule` | read by id | ok |
| 30 | tests:11, 39 | `rule` | | ok |
| 31 | sfc_check_flow, discharge_publish.R:671 | `l`, rows of `rule` | vc_add | ok: run |
| 32 | discharge_publish.R:777 (worker) | `x$rule`, one group's rows of `rule` | vc_add | ok |
| 33 | segment_lut_area.R:314 | `rule` | one count | ok |
| 34 | tests:9, 37 | `rule` | | ok |
| 35 | sfc_check_depth, discharge_publish.R:639 through vc_rule() at :684 | `here` | vc_row | ok: run |
| 36 | the same from check_day() at :788 | `x$rule` | vc_row | ok |
| 37 | tests:8 | `rule` | | ok |
| 38 | sfc_check_mark, discharge_publish.R:640 (both callers of vc_rule()) | `here`, `x$rule` | vc_row | ok: run |
| 39 | segment_lut_area.R:315; tests:8 | `rule` | count | ok |
| 40 | sfc_check_pick, discharge_publish.R:641 (both) | `default[[code]]`; the group's rows of the bound default | vc_row | ok: run |
| 41 | segment_lut_area.R:316; tests:10 | `default` | count | ok |
| 42 | sfc_compare, segment_flow_compare.R:144; tests:100 | table `rule`, own columns | counts | ok |
| 43 | sfl_segments, segment_output.R:118 | pg, own-line rule | `rd$seg`, three md5s | ok |
| 44 | segment_daily_output.R:145 | same | five columns of `seg`, `rd` to the report | ok |
| 45 | sfl_input_lines, segment_output.R:291 | `rd` | report | ok |
| 46 | segment_daily_output.R:146, 148, 386 | `rd` | guard, message, report | ok |
| 47 | sfl_ratio, segment_output.R:151; segment_daily_output.R:216; segment_group.R:433; helper and test-segment_flow_lib.R | a frame with `case`, `area_tree_m2`, one area a row | a vector, NA outside the case | ok |

### 3. Readers of the reports' lines (13 members)

| # | reader | line read | verdict |
|---|---|---|---|
| 48 | segment_daily_output.R:86-114, 146 | commit; line 3 (scoring code); routed; table; left out; the three md5 lines | ok: lines 1-7 did not move |
| 49 | discharge_publish.R:94-100 (PUBLISH) | commits of both reports | ok |
| 50 | discharge_publish.R:219-281 (BUILD) | commits, line 3, routed, table, daily | ok |
| 51 | discharge_publish.R:324-329 | the three md5 lines in both | ok |
| 52 | discharge_publish.R:568-579 | both sources; picked routed; picked balance | ok, each still one line |
| 53 | segment_flow_compare.R:79-88 | md5 lines | ok |
| 54 | scripts/vignette_data_lib.R:100-108 | whole file against the build's commit | ok |
| 55 | data-raw/segment_vignette_data.R:287-289 | FWA segments; "; neither: N" at the end; picked | ok: the case's line ends ", neither: N", so one match |
| 56 | scripts/pcic_coverage.R:82-92 | group table, found by its heading | ok, not by line number |
| 57 | data-raw/monthly_vignette_data.R:148; scripts/gauge_monthly_compare.R:150 | daily fingerprint | ok |
| 58 | tests/testthat/test-publish_own.R:195 | commits | ok |
| 59 | the count's report: segment_output.R:237-252 and segment_traits.R:397-403 hold numbers written in the code; segment_lut_area.R writes it | no line is read | ok |
| 60 | anything that parses "pick: routed PCIC unless" | searched R/, scripts/, data-raw/, tests/, vignettes/, inst/, research/ | none. The line is written at segment_output.R:292 and held in the trial's tracked report only |

### 4. Sentences that state the source rule, or which segments are adjusted (26 members)

| # | where | verdict |
|---|---|---|
| 61 | vignettes/segment-discharge.Rmd:282-292, the rule | ok with the later paragraph; it alone differs from the published flow on 603 segments, which row 18's sentence says |
| 62 | vignettes/segment-discharge.Rmd:294-297, shares; :265-279 its guard | ok, picks not moved |
| 63 | R/wet_source_pick.R:1-18 | ok, on the flows it is given |
| 64 | R/wet_segment_monthly.R:27-39 and man | ok, own line there |
| 65 | R/wet_segment_monthly.R:64-72; R/wet_segment_daily.R:39-42 | ok, name no rule |
| 66 | R/wet_segment_traits.R:26-30 and man | ok, own line there |
| 67 | README.md:12, 14 | ok |
| 68 | scripts/pcic_routed_lib.R:109-121 | ok |
| 69 | scripts/segment_output.R:20-25 | loose: own line is stated at :33 and in the library, as round 3 had it |
| 70 | :33-40; :168 | ok |
| 71 | :292-296 report; :305 "under the cut"; :341 "flipped" | ok, the cut is row 11's |
| 72 | :310-315 report | ok: 53,833; 20,497 / 33,314 / 22; 53,800 |
| 73 | scripts/segment_daily_output.R:21-23, 143-144 | ok, by the monthly row's mark |
| 74 | scripts/segment_flow_lib.R:5-14 | ok |
| 75 | scripts/segment_flow_check_lib.R:53-56, 95, 107-109, 120 | ok |
| 76 | scripts/segment_flow_compare.R:8-12, 213-214 | ok |
| 77 | scripts/segment_group.R:18-21, 425, 606 | ok |
| 78 | scripts/segment_lut_area.R:17-20, 389-396, 415-417, 450-451 | ok |
| 79 | scripts/segment_lut_area_lib.R, the case | ok |
| 80 | scripts/discharge_publish.R:10-13, 449-453 | ok |
| 81 | inst/receipt/discharge_fwa_v1.yaml:11-18 | loose, as round 3 had it |
| 82 | inst/extdata/discharge_manifest.json, descriptions | made-up text, no rule |
| 83 | crate 0.28.0, `pick`, `area_source`, `q_m3s`, `runoff_mm` and the file's description | ok, agree with rows 1, 3, 7, 11, 18 |
| 84 | tests/testthat/helper-segment-flow.R:11-16, 39-41; test-segment_flow_check_lib.R:69 | ok |
| 85 | research/water_balance_method.md:258, 283; CLAUDE.md:55, 83 | not edited yet; Phase 5 of the plan names both files |
| 86 | data/checks/segment_output_20260717.txt:8, 23; data/checks/segment_lut_area.txt:91 | the trial's and the live count's old wording; both files are written again by the plan (Phases 3 and 4) |

### 5. Round 3's rows whose text or code changed (18 members)

| # | round 3 row | now |
|---|---|---|
| 87 | A9 daily help | ok |
| 88 | A12 article's mark sentence | ok |
| 89 | A14 article's rule | ok, by row 18 |
| 90 | A25 manifest, routed | ok |
| 91 | A32 comments on checks made again | ok, the code no longer stops there |
| 92 | A45 daily stop | ok |
| 93 | A55 sfc_at()'s comment, "columns, not a data frame" | ok, true for every caller |
| 94 | A59 both flows at the outlet | ok |
| 95 | A61 what each count is | ok |
| 96 | A66 old_report_at | ok |
| 97 | A93 count's line | ok |
| 98 | A102 segment report's line, A105 flipped | ok |
| 99 | A113 worker test's name and comment | ok |
| 100 | B7 sfc_at(): no polygon, no area | stops; an id the rule lacks still stops through `here` (its row is NA, run) |
| 101 | B12 default and pick | ok |
| 102 | B19 BUILD's depth, mark, pick, monthly half | reached, 0 differing |
| 103 | B27 daily input lines | ok |
| 104 | B47 worker test | set-up block and package now looked at |

104 members in all.

### What was run

1. The BUILD's own text, scripts/discharge_publish.R:677-679 with vc_row() and vc_rule() taken from the file: on the tests' made-up basin, the rule in another order and holding segments the drainage lacks (routed 65 and balance 78 rows, 0 differing in depth, mark and pick); with an empty routed side (78 rows, 0); and on three real drainages of the trial table with the rule from the local database, 925, 970 and 950 (6,071, 92,651 and 248,807 rows, 41 segments in the case, 0 differing in the three checks and in the balance's flow against the fit's output).
2. The trial's annual rows on all 53,833 segments in the case, each default made again from routed flow and the balance's flow divided by the ratio: 0 differ. So "`pick` was chosen before that change" holds for every member: 2,246 are balance over a routed flow, 600 of them at or over 0.2 of the published balance flow, 3 are routed under it, and 22 have neither source and no row.
3. Segments off their polygon's own line with the same river's polygon below them: 22,558, 17,159 on the tree, as round 3 counted. No edited sentence takes them in.
4. The walker of tests/testthat/test-worker_exports.R on the five scripts: calls 1, 3, 3, 4, 3, nothing missing. On 21 edited copies in memory every name taken out or sent late is reported, among them `wd` and the package in each of the four set-up blocks, and a value read by the connection function handed to a library's reader. No worker function reads a name that is neither the scripts', the package's nor base R's.
5. Both changed report lines rendered from the scripts' text; the seven changed R files parse; `tools::checkRd()` is clean on the daily help page; `tools:::.check_packages_used_in_tests()` names nothing.

### The three questions

- The article's sentence holds for every member (2 above).
- No script parses "pick: routed PCIC unless" (row 60).
- test-worker_exports.R is true to its comments. It does not see the order of the lines inside a set-up block (a package object read above `load_all()`, or a name the block makes later), nor what a function called in the block goes on to read. The comments claim neither: they say the block's own reads, and speak of the package for worker functions only. None of the four blocks does either. It covers the five scripts it lists; other scripts that start workers are not in it and it does not say they are.

Private text: the added lines of the commit were searched for machine names, machine paths, network names, credentials, private repositories and people; nothing found.

Not run: any script under scripts/, the test suite, any worker loop. The database was read only, the longest query 9 seconds. The daily half of the checks was read, not run on real daily parts.

## Clean
No issues found.
