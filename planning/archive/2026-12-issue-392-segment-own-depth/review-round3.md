## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, tables skipped; also "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files". The other 18 of its 39 H3s: index line only.
- `code-check-r.md` (20 of 139 read; the other 119, index line only): "`paste()` with a zero-length argument returns length ONE, not zero", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file", "Never name a durable artifact by a hash the library reserves the right to change", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "Numeric routines that err at their edge, and `round()`", "A database driver's value is not a base R type — and it fails twice", "A range total taken as the difference of two large running totals loses the small ranges", "`on.exit()` at a script's top level never fires", "`$` on a list partial-matches, so a longer sibling key answers for a missing one".
- `code-check-spatial.md` (5 of 103 read; the other 98, index line only): "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence".
- `code-check-shell.md`: no section (the diff holds no shell); index only.
- index, diff and changed files read from file

## The mechanism

A count is taken over a set chosen for one quantity (the annual depth), and is then given a sentence about another (water that moves, ground, a published column) for which part of that set does not qualify. The sentence that carries it into prose then drops the set's name. The guard form is the same: a sentence names a set of stops or inputs, and the code covers it only under a condition the sentence leaves out.

## Findings

- **[severity: bug]** scripts/segment_depth.R:419-421 and 561-564, `data/checks/segment_depth_20260717.txt` ("over 5 % on 763 segments"), research/discharge_publish.md:155 (the same 763): 14 of the 763 have no water that can change month. `k_wet` leaves out a segment only where both depths are zero (`own > 0 | pub > 0`). On 54 segments exactly one depth is zero (own zero on 36, published zero on 18), and those stay in. There, carrying the own depth takes all the water away or adds it from nothing; none moves to another month. Recomputed from the caches: 763 as printed, 11 of them with an own depth of zero (published 4 to 107 mm) and 3 with a published depth of zero. With water both ways it is **749**, of 52,019 segments, with 781 left out in place of 727. The day count stays 45: none of its segments is among the 54. The quartiles still print 0.0, 0.0, 0.1. The condition wants `&`, and the comment and the "zero both ways" line go with it. **This hits a line changed in round 2:** that fix took out one of the two dry cases. The verdict and the annual tables do not move.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "One fact derived twice"

- **[severity: fragile]** research/discharge_publish.md:155 ("move more than 5 % of the year's water to another month on 763 segments, take 8 under a coverage of 0.95 and 83 up to it, and leave 4 with no value"): one sentence, two populations, neither named. The 763 is over the segments the rule counts. The 8, 83 and 4 are over all 53,800 with a published depth, kept-apart segments included. 17 of the 83 and all 4 of the last are segments the rule keeps apart, and the bullets above count only the 52,800. The report names both sets; the sentence dropped them. On one population it is 749, 8, 66 and 0 over the 52,800 counted, or 785, 8, 83 and 4 over the 53,800 (36 more kept-apart segments with water both ways move over 5 %). Name the sets, or use one. **This bullet was changed in an earlier round.**
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** NEWS.md:3 ("The water balance's published depth of runoff on a segment partway up a river is the depth over the basin its watershed polygon drains, usually a larger one, and its flow there assumes that depth holds upstream"): it describes 53,833 segments (1.2 % of the tree's 4,510,368) as if it were any segment partway up a river. On 4,387,945 the polygon carries the segment's own code, and `data/checks/segment_lut_area.txt` finds its area within 1 % of the tree's on all but 38,113. Nothing in the entry gives the case or its size, so "the 19,980 segments counted, where the balance is the default" also reads as every segment the balance is the default on. Naming the case ("on the 53,833 segments, 1.2 %, whose watershed polygon is measured further down their river") mends both. **This entry was changed in earlier rounds.**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_depth.R:548 (report heading "By the hydrologic zone most of the ground above the segment is in"): the expression is the zone with the largest share (`max.col()`, line 392), which is not always most of the ground. On 289 of the 52,800 the largest share is under one half. "The zone with the largest share of the ground above the segment" is what is computed. No number moves. Not changed in an earlier round.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/segment_depth.R:242-243 (comment on `key()`: "the library's functions behind `entry` with what they call of the package"): not all of it. `sd_published_rows()` calls `wet:::wet_sql_in()`, which is in `R/wet_segment_monthly.R`, and `code` hashes only `wet_upstream_means.R`, `wet_upstream_sums.R` and `wet_ws_fetch.R`. I walked the calls of the three cached entries: this is the only package function reached and not hashed. `sd_published_job()`'s seven are all in the three files, and `sd_own_job()` reaches none. An edit to `wet_sql_in()` would leave `published_rows_*.rds` in use. The monthly and annual stops still hold those rows, so the effect is on the sentence, not the numbers. Add the file, or say "the summing code". **`key()` was changed in round 1;** both earlier rounds listed the gap in a table and neither raised the comment.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_depth.R:20-22 and 30-34 (header), with CLAUDE.md's `scripts/segment_depth.R` bullet: the days stop is given as unconditional ("before any difference is reported unless ... for one watershed group, the published days"; "a fault that must stop the run"; "fires each stop"). The block at line 350 runs only where the shape file is present and the run holds ADMS. In a trial without ADMS, `WET_SD_PLANT=day` changes the shape, no check reads it, and the run goes on to write a report and exit 0. Read from the condition, not run. The report line does say the days were not made again, and the documented trial (ADMS, ATNA) does hold ADMS, so the tracked report is not affected. Say "where the daily shape is present and the run holds ADMS", or refuse the `day` plant otherwise. **The plants and this block were changed in round 1.**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Recomputed from the caches

Done with my own joins: the case, the control's stand-in segments, the shared segments and the polygons given read again from the database; the walk's cached sums; the package's fit functions. It did not run the script or its library.

| figure | report | recomputed |
|---|---|---|
| the case; segments measured | 53,833; 73,977 | 53,833; 73,977 |
| kept apart, the case (default the balance) | 812, 23, 198 (335, 1, 181) | the same |
| deciding count | 437 of 19,980 | 437 of 19,980 |
| the control | 393 of 19,239 | 393 of 19,239 |
| polygons: with a stand-in, agreeing in area, in both | 20,366; 19,424; 19,397 | the same |
| past 5 % and 20 %, and on the control's | 1,070, 188; 912, 161 | the same |
| past 10 % and 10 mm; own larger; published larger | 314; 135; 302 | the same |
| year's water that changes month, over 5 % | 763 | 763 by the script's set; **749** with water both ways |
| month's water that changes day, over 5 % | 45 | 45 |
| zero both ways | 727 | 727, and 54 more zero at one |
| polygon at a calibration gauge | 73 segments | 73, on 23 polygons |
| coverage falling, rising, value lost | 8, 83, 4 | 8, 83 (17 kept apart), 4 (all kept apart) |

One row or more of each table:

| table | row | report | recomputed |
|---|---|---|---|
| by default source | all of the case, the seven lines | 15,229, 3,334, 1,292, 479, 364, 134, 84 | the same |
| kept apart | an estimate; under half covered | 798, 54; 198, 19 | the same |
| by area | all six rows, segments and past 10 % | 6,979, 426 ... 544, 8 | the same |
| by area, the balance | under 1 km2 | 2,866, 170 | the same |
| by gap | all seven rows, segments and past 10 % | 7,313, 1 ... 6,617, 763 | the same |
| by gap, the balance | over 100 % | 2,699, 283 | the same |
| the two together | over 100 %, under 1 km2; 25 to 50 %, 10,000 and over | 3,147, 395; 5, 5 | the same |
| by zone | zone 03 | 4,643, 341 | the same |
| by how the area came | all three rows | 36,957, 746; 15,648, 540; 195, 6 | the same |
| the deciding count by the same | all three rows | 228 of 14,423; 208 of 5,503; 1 of 54 | the same |
| the control's depths | the seven lines | 20,343: 366, 93, 38, 11, 11, 6, 6 | the same |
| months | all twelve counts | 2,554 ... 2,312 | the same |
| gauges | 08NP004 | 1.0267, +1.18 %, 657.5 and 665.3 mm | the same |

## Enumeration

**Size: 141 members.** (a) 44 printed items of the report, (b) 42 sentences or comment claims, (c) 55 guards. Wrong: 9 members, all in (a) and (b): three for the first finding, two for the last (its claim is in two places), one for each of the other four.

### (a) The report's printed items (44)

A table is one member: its rows share one expression and one population.

| # | member | checked against | verdict |
|---|---|---|---|
| 1 | rule registered at 17b12842, before any depth | the blob guard; the branch's log | right |
| 2 | live parts md5 and build date | manifest digest, held to the tracked publish report | right |
| 3 | fit, province run, scoring code, `fits.rds` md5 | manifest, line 92 to 109 | right |
| 4 | tree, lookup and segments md5s (3 lines) | `sfl_input_lines(rd)`; the same three in `segment_lut_area.txt` or `segment_output` | right |
| 5 | daily shape, k, code | `shape` | right |
| 6 | the case, the direction (own over published), one area under both flows | `sd_diff()`, `sfl_*` | right |
| 7 | the walk on all 73,977 segments, 1e-9 | `length(nodes)`, `walk_off` | right |
| 8 | 20,491 polygons, 266,084 monthly rows, four columns | `polys`, `nrow(pm)`; 23 polygons have no depth, 20,468 x 13 | right |
| 9 | 53,800 annual rows are the polygon's depth over the segment's own area | `seg_parity`, `has_pub` | right |
| 10 | ADMS's days: 24,820 rows, 68 segments | 365 x 68 | right |
| 11 | the owner's line | `sd_share`, `sd_line` | right |
| 12 | 53,833; the balance the default on 20,497 | recomputed | right |
| 13 | kept-apart block, both columns | recomputed; sums to 53,833 and 20,497 | right |
| 14 | the deciding count | recomputed | right |
| 15 | the control's count | recomputed | right |
| 16 | the control keeps 96.3 % of the segments counted | 19,239 / 19,980 | right |
| 17 | VERDICT | `sd_verdict()` | right |
| 18 | past 5 %, both sets | recomputed | right |
| 19 | past 20 %, both sets | recomputed | right |
| 20 | past 10 % and by 10 mm | recomputed; the balance's counted set in both parts | right |
| 21 | own the larger, published the larger | sums to 437 | right |
| 22 | the deciding count by how the area came | sums to 437 of 19,980 | right |
| 23 | "Every table leaves out the segments kept apart above but its own rows" | `all_k`, `counted` in every call of `by()` in that section | right |
| 24 | by default source | `all_k` | right |
| 25 | kept apart, with both depths | `both` | right |
| 26 | no published depth 33, with one of their own 0 | `!has_pub`; none is among those counted | right |
| 27 | by area | `all_k`, the tree's area | right |
| 28 | the same, the balance | `counted` | right |
| 29 | by gap; label "over the segment's, less one", bands on its size | `sd_gap_band()` takes `abs()`; the heading says how far apart | right |
| 30 | the same, the balance | `counted` | right |
| 31 | the two together | `all_k` | right |
| 32 | by zone, "most of the ground" | `max.col()`; under half on 289 | **wrong** (label) |
| 33 | by how the area came | `all_k` | right |
| 34 | polygons 20,491; 20,366 with a stand-in | `ctl`, `stand_ok` | right |
| 35 | agreeing in area 19,424, in both 19,397 | recomputed | right |
| 36 | the control's depth table, 20,343 | `both_ctl` | right |
| 37 | "On the 52,800 segments counted that have a published depth" | `k_all` | right |
| 38 | each month's depth and flow | `d_month` over `k_all`; one area under both, so one ratio | right |
| 39 | 727 left out, zero both ways, no water to move | true of the 727; 54 more have no water one way | **wrong** (the first finding: incomplete) |
| 40 | a year's water that changes month, 763 | `k_wet` | **wrong**: 749 |
| 41 | a month's water that changes day, mean of twelve, 45 | `k_wet`; none of the 54 in it | right |
| 42 | 73 at a calibration gauge; quartiles there and on the rest | `at_gauge[k_wet]`, `wet_donor_mean()`'s test | right |
| 43 | coverage over 53,800: quartiles, 8, 83, 4, 0; `pick` unchanged | `crosses()` both ways; set named in the line | right |
| 44 | the gauge rows: ratio, difference, what the fit takes | `gauges`; all 14 in the case; ratio is polygon over segment as labelled | right |

### (b) Sentences and comment claims (42)

| # | member | checked against | verdict |
|---|---|---|---|
| 1 | NEWS: what the published depth is, on "a segment partway up a river" | `segment_lut_area.txt` | **wrong** population |
| 2 | NEWS: 2.2 % of 19,980, more than 10 % away | report | right (its set reads wider than it is through 1) |
| 3 | NEWS: the rule asked for 10 %, set before any depth | rule file | right |
| 4 | CLAUDE.md: what the script measures, the walk | code | right |
| 5 | CLAUDE.md: rule, commit, test, refusal | code | right |
| 6 | CLAUDE.md: reads the live build, needs no province run, three md5s, the shape's place | code | right |
| 7 | CLAUDE.md: the stops, and that the plants fire each | line 350 | **wrong** without its condition |
| 8 | CLAUDE.md: trial and reports' place | `f_report` | right |
| 9 | CLAUDE.md: what the caches are keyed on | `key()`; the codes' gap is accepted | right |
| 10 | CLAUDE.md: report and findings' place | tree | right |
| 11 | CLAUDE.md: the pointer sentence on the depth | research file | right |
| 12 | research/README.md row | research file | right |
| 13 | water_balance_method.md: the watershed's depth kept, the pointer | `segment_flow_lib.R` | right |
| 14 | discharge_publish.md header: verified, issues, produced by | tree | right |
| 15 | "The rule": the depth is the outlet basin's, nearly always holds | report | right |
| 16 | the lead: ground above each of the 53,833, the owner's line | report, rule | right |
| 17 | bullet 1: 437, 1,070, 517 kept apart | 335 + 1 + 181 | right |
| 18 | bullet 2: 1,292 of 52,800, the middle half | recomputed -0.06, 0.67 | right |
| 19 | bullet 3: 11.5 %, 0.3 % within 25 %, 6.1 % | recomputed 114 of 32,686 = 0.35 %; all over the 52,800 | right |
| 20 | bullet 4: 20,366 of 20,491, 19,397, 2.0 % | recomputed | right |
| 21 | bullet 5: 763 | the first finding | **wrong**: 749 |
| 22 | bullet 5: one sentence over the counted and over 53,800 | report | **wrong**: sets unnamed |
| 23 | last paragraph: what the control tests; 3.8 % against 1.6 % where the balance is the default | report | right |
| 24 | header: what is published there, what the own depth is | rule | right |
| 25 | header: inputs, 1.5 GB, each held to its md5, three md5s | cache size 1.46 GB; `wet_part_fetch()` | right |
| 26 | header: the shape's place, "not measured" without it | lines 110 to 122, 565 | right |
| 27 | header: when it stops | line 350 | **wrong** without its condition (with 7, one finding) |
| 28 | header: the caches' keys, the codes in none | `key()` | right |
| 29 | header: each plant's fault and its stop; a trial apart, a planted run's sharing | lines 123 to 127, 215 to 219, 333; `plant` in the own key only | right, `day` under 27's condition |
| 30 | comment, `key()`: "with what they call of the package" | call walk | **wrong**: `wet_sql_in()` |
| 31 | comment: the largest basin holds 930,163 polygons | counted | right |
| 32 | comment: "where neither depth is above zero there is no water to move" | true as said; its converse is the first finding | right |
| 33 | comments: the control's query, `given` less those wholly shared, the shape a few thousand rows at a time, a new process and not a fork | code | right |
| 34 | lib header: one segment at most per polygon, each counted once, order of the sums | `sd_parts()`, `sd_down()` | right |
| 35 | lib: `sd_nearest()`, `sd_parts()`, `sd_group_sums()`, `sd_gather()`, `sd_down()` | code | right |
| 36 | lib: `sd_means()` and `sd_published_means()` as `wet_upstream_means()` gives them | that file | right |
| 37 | lib: `sd_code()`, every `sd_` object reached | `findGlobals()`, constants included | right |
| 38 | lib: the readers and `sd_published_rows()` | code | right |
| 39 | lib: `sd_fit()` as `wb_output.R`; `sd_at_gauge()` by the donor mean's own test | both files | right |
| 40 | lib: shifts, `sd_from()` as `segment_lut_area.R` sorts, bands, `sd_row()`'s quartiles, `sd_gauges()` | code; the 15,687 and 37,135 split agrees before the kept-apart are left out | right |
| 41 | rule file: header, D1 to D5 and their comments | code | right (its wording on "further down" is accepted) |
| 42 | `discharge_publish_own.R` comment: what it reads and writes | code | right |

Copies elsewhere: searched for the old wording and for #388 outside `planning/archive/`. `research/`, `R/`, `inst/`, `scripts/` and the articles hold no stale copy. `planning/backlog.md` still describes batch 66 as work to do; the plan leaves that file to the next pass, so it is not a finding.

### (c) Guards (55)

Line numbers are the file's.

| # | guard | message against condition | verdict |
|---|---|---|---|
| 1-5 | `segment_depth.R` 55, 70, 76, 80, 83 | plant's name; git's status; the rule's blob; uncommitted `R/` and `scripts/`; a report naming a FAIL | right |
| 6 | 93, live build, fit or receipt | both digests, the fit line, `recipe_id` | right |
| 7-9 | 99, 102, 109 | release and one province run; the segment tables' fit; the fit's stamps | right |
| 10-11 | 114, 120, the shape | `fits.rds` md5; the shape's own stamps, not its bytes (ADMS's days hold those) | right |
| 12-15 | 160, 164, 170, 173 | three md5s; unknown group; the gauges in the segments, with a polygon | right |
| 16 | 228, the walk | every segment measured, `!(x <= tol)` so NA stops | right |
| 17 | 232, the trial reaches others | `setequal()`; every group holds a segment of the case, so only a further group can fail it | right |
| 18-22 | 233, 252, 287, 293, 303 | sample missing; rename; one row per polygon; ids, count and area; the published parts, before and after | right |
| 23 | 330, the monthly rows | four columns and the set of rows | right |
| 24 | 342, the annual rows | depth, flow, and `area_source` | right |
| 25 | 352 | one daily part | right |
| 26 | 361, ADMS's days | row count and values; reached only under line 350 (the sixth finding is the header's, not the message's) | right |
| 27 | 383 | a balance default has a published depth | right |
| 28-34 | `segment_depth_lib.R` 16, 19, 22, 34, 45, 49, 63 | order; in the tree; the segment below is held; a loop; polygon table; tree; columns | right |
| 35-41 | 66, 73, 93, 95, 110, 125, 179 | sample row; covered with no value; lengths; depth order; width; column; area | right |
| 42-46 | 217, 280, 288, 296, 300 | donor method; lengths; factor with no NA; the heading; the row | right |
| 47-55 | `segment_depth_rule.R` 50, 52, 57, 64, 65, 66, 87, 88, 89 | each as worded | right |

## Checked and found right besides

- Private text in the added lines: searched for host names, home paths, addresses and tunnels. Nothing found.
- Not checked: the report's byte identity on a rerun, and the test suite, since the script was not to be run and the suite was in flight.
