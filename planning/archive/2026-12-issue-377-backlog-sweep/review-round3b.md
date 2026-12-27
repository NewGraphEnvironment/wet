## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3 under `## Mechanisms` (table rows and evidence blocks skipped) and "Documentation Staleness"; the other 24 headings not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone"; the other 100 headings not read.
- `code-check-r.md`: no section read; the diff holds no R code. 138 headings unread beyond their index lines.
- `code-check-shell.md`: no section read; the diff holds no shell code. 77 headings unread beyond their index lines.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1645 (batch 64, "It waits on move 49, whose gate settles whether a row says which area it carries"; the same in #379's Order paragraph and batch text) — Batch 63's gate has an answer that moves work into this batch, and this batch does not carry it. Under "held until then", the catchment tree is uploaded just before the flow tables, so in move 50. Neither section 64, its Touches nor #379 says so. A builder following #379 would do two wrong things. First, they would upload the flow tables alone and leave the two published trees disagreeing, which is what that answer was chosen to avoid. Second, `R/wet_segment_monthly.R` is in this batch's Touches and in `trait_code_files`, so once they edit it `scripts/segment_traits.R`'s PUBLISH refuses the held tree and it must be built again. The held route also rewrites the live-build line of `data/checks/segment_traits_768876badf.txt` and needs `scripts/segment_point_trees.R` rerun (`data/checks/segment_point_trees.txt`); neither report is in this batch's Touches. Remedy: say in section 64 and #379 that on the held route this move uploads the catchment tree first, from a checkout with no `trait_code_files` file changed since its build, then does batch 63's after-upload steps, and add the two reports to Touches under that condition. The same sentence should say that the gate's answer on the 362 falls and the 812 segments (accepted, or "keep the published area") also changes which segments the rule here covers, and so the 600 and 3.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** planning/backlog.md:1666 and :1673 (batch 64, "both keep that area or both change"; Touches, "only if the bundle's routed runoff takes the new area, `scripts/gauge_monthly_compare.R`"; the same in #379) — A defect inside a previous fix. The set is three scripts and two bundles, not two. `scripts/pcic_routed_compare.R:69` also divides routed flow by the stations file's `upstream_area_m2`. `data-raw/segment_vignette_data.R:162-174` says it takes the area as that script does and holds `segment_values.rds`'s routed mean error to that script's tracked report. That guard will not catch the omission: scaling the 8 gauges by the areas in `data/checks/segment_lut_area.txt` moves the mean absolute error from 23.097 to 23.145, and both print 23.1. So a builder who takes "both change" gets an article and a tracked routed report that score 07FD004 and seven others over different areas, with every check green. If they notice later, `pcic_routed_compare.R` is not in `publish_own`, so editing it after the tables are made (2.6 hours) makes the discharge BUILD refuse them. Remedy: name `scripts/pcic_routed_compare.R` and `data/checks/pcic_routed_compare_20260717.txt` in the sentence and in that Touches condition, to be changed before the tables are made.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1654 and :1673 (batch 64, "Where batch 63's answer adds a column, or is a `v2`"; Touches, "only if a column is added"; the same in #379) — A defect inside a previous fix. Batch 63's gate offers "a column or a status", and says either is a crate schema change the flow tables would follow. The condition here drops the status. On the catchment tree a status is a new value of the existing `trait_status`, so no column is added there and this condition reads as not met. The flow schemas (`segment_monthly`, `segment_daily`) have no status column, so following that answer does add one to them, and `scripts/discharge_publish.R` refuses a column the released schema lacks, after the tables are made. The `v2` route has the same gap in Touches: it needs a crate release too, but `DESCRIPTION` is listed only for a column. Remedy: "Where batch 63's answer marks the row (a column or a status), or is a `v2`", in both places.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1673 (batch 64's Touches; the same in #379) — `research/water_balance_method.md` is missing. Its lines 262-280 are the written record of `scripts/segment_output.R`, in the present tense: routed picked on 3,219,925 segments and the balance on 1,312,918, 157,112 under the cut, the flip shares by group, edge type and order, and "Routed `runoff_mm` is over wet's accumulated area of the segment's watershed". This batch changes the counts (600 one way, 3 the other) and makes that definition false for the case. The two searches the batch sends the plan to look for code that calls the readers or reads the bundles, so they cannot find a prose file, and nothing else would. Remedy: add the file to Touches, and add to the searches one for the pick counts and for the sentence that defines `runoff_mm`'s area.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

Size of the set: 62 claims (section 64: 44; #379 against it: 6; the plan record: 12). 54 held, 6 wrong or incomplete (the four findings), 2 not checkable here.

Section 64, prose:

1. #374 applies the same rule to the flow tables: held (`gh issue view 374`).
2. Balance over the tree's area, routed `runoff_mm` over it, `pick` made again: held (#374).
3. 20,497 segments publish the balance there: held (`data/checks/segment_lut_area.txt`).
4. 14,874 of them more than 5 % off: held (same report).
5. 600 to routed and 3 the other way, depth kept: held (same report).
6. Waits on move 49, whose gate settles whether a row says which area it carries: incomplete, finding 1.
7. Move 49's batch settles how the case is counted: held (`scripts/segment_lut_area.R` takes the published area from the catchment tree).
8. Waits on move 25, whose coverage report refuses another live build: held (`vd_published()`, called by `scripts/pcic_coverage.R` on that branch).
9. Move 25's branch edits that script: held (branch diff, two hunks).
10. The rebuilt run holds no segment tables: held (`CLAUDE.md` at HEAD, from move 48; `data/checks/wb_run_published_20260717.txt` lists what was made, no table among it).
11. 13 minutes, about 2.4 hours, 39 GB: held (the refit's archive README; `segment_daily_output` report, 142.0 min).
12. Four build and publish scripts make the lookup join: held (each read; other lookup users build no flow table).
13. The publish script's value checks remake the balance through the lookup: held (`scripts/discharge_publish.R`, monthly and daily).
14. `segment_lut_area_lib.R` is on the list no table reads: held (`scripts/discharge_publish_own.R:64`).
15. A table script that sources it must take it off, or the test fails: held (`tests/testthat/test-publish_own.R`).
16. Build and receipt name the tree by md5 and the lookup beside it: held as an instruction; `inst/receipt/discharge_fwa_v1.yaml` names neither today and is in Touches.
17. A column or a `v2` needs a crate release first: incomplete, finding 3.
18. The build refuses a column or schema the installed release lacks: held (`discharge_publish.R:172-183`, `publish_schema_cols()`).
19. Watershed parts are per polygon and do not change: held (made from `output/`, no lookup).
20. 24 `watershed_monthly` parts: held (publish report).
21. The build prints only a total of identical parts: held (`publish_live_line()`).
22. The two searches, as a description of what reads the build and the bundles: held for code; they miss prose, finding 4.
23. Three bundles, the article, the README map: held (`segment_values`, `segment_map`, `monthly_values`; `data-raw/readme_figure.R` reads `segment_map.rds`; `monthly_map.rds` does not depend on the build).
24. Two Gosnell reports and the comparison article's bundle: held (both print the digest; `data-raw/chinook_sites_data.R:466-469` stops on another).
25. Coverage report, and its map, since the group table counts the picks: held (`scripts/pcic_coverage.R:78-90`).
26. The network join: held (reads the loaded table; its fixed 4,532,843 rows do not change, since the rule moves picks between sources and adds none).
27. The group rebuild's three reports: held (three tracked files).
28. The gauge comparison must equal the article's gauge table: held (`scripts/gauge_monthly_compare.R:228-230`).
29. Three reports that name the build or a bundle's md5 and can stay as records: held (each read).
30. #374 expects the article's checks to meet the change: held (#374, "What it touches").
31. They read only routed PCIC at the gauges, whose flow does not use the area: held (`segment_vignette_data.R:158-190`).
32. The published balance on three Bulkley segments, none in the case: held (17093621, 17057325 and 17094080 queried in fwapg: segment and polygon codes equal at all three).
33. 8 accepted gauges in the case with routed flow, 3 with none: held (computed from `segment_values.rds` and the report: 07EA007, 07FB001, 07FD004, 08JB002, 08KF001, 08NE039, 08NK016, 08NL050; none at 08NP004, 10AC004, 10BE012).
34. 07FD004 furthest off, 6.3 %: held (+6.29 %).
35. The bundle and the gauge comparison each use the stations file's area; both keep or both change: incomplete, finding 2.
36. The script stops when the two differ: held (`gauge_monthly_compare.R:228-230`).
37. `station_regulation.R` reads the build; HRB2634 and 08LG0013 publish the balance in the case: held (script section 4; the count's report).
38. Batch 51 reruns it and the station join in move 44: held (batch 51).
39. So rerun here only if move 44 has merged first: held (the join table is refused when the regulation md5 differs, and both are in the condition).
40. PR #337's inputs read the published days and are keyed on both readers' files: held (`tf_inputs_code` on that branch).
41. If merged, the help edits alone stale the cache and three reports; batch 52's gate settles it: held (`tf_inputs_read()` stops on a changed md5; batch 52's gate).

Section 64, Touches and gate:

42. Touches: every full path exists; the `temp_flow` three exist on PR #337's branch. Derived set against the list: `research/water_balance_method.md` missing (finding 4), and the conditional sets are short (findings 1, 2 and 3). `research/monthly_error.md` names the live build only as what its figures were read on, so it stays a record unless finding 2's route is taken.
43. Gate, the balance's depth and the 603 segments: held (600 + 3; the segment's own depth is worked out nowhere).
44. Gate, upload in place or a `v2` with `pick` renamed: held (`research/discharge_publish.md`, version rule).

#379 against section 64:

45. Prose, Touches and gate say the same as section 64: held (word-by-word diff; only headings, the carry line, the Members line and the issue table differ). The four findings are in both.
46. Opening, the default balance flow on 20,497 segments and 3,032 on more than double: held (the count's report).
47. "With the documentation saying so": held (`?wet_segment_monthly`, `?wet_segment_daily`, `research/discharge_publish.md`).
48. Order, waits on 49 and 25: held; what 49's gate settles is incomplete, finding 1.
49. Order, shares files with moves 44 and 45, `CLAUDE.md` among them: held (lanes on a copy of the file: 44 50 and 45 50, both unordered).
50. #374 is open and in no other batch: held.

The plan record (`task_plan.md`, `progress.md`):

51. Two trees, each from a different province run: held (`768876badf` and `042b51cc4a`).
52. Move 49 waits on nothing, move 50 on 25 and 49; lanes N and D; models: held (the Moves rows).
53. The gate summaries of moves 49 and 50: held (the live gate texts).
54. Its old wait was met by move 48: held (#371's archive, `wb_run_published` report).
55. PR #337 open, unchanged since 2026-12-15, conflicts with main: held (GitHub, read 2026-12-24 20:33 UTC).
56. Move 49 the only move free to start: held (move 25 is claimed by its branch; 44, 45, 23 and 50 wait).
57. Move 25's requests about 85 % in, about 20 hours left: not checkable here (another machine's running job).
58. The lanes: held (`25 50` and `49 50` ordered; `25 49`, `44 49`, `45 49`, `45 50`, `44 50` unordered, on the files it names).
59. Frozen set 42, and the placed count by move: held (44 open now, the two more being #378 and #379).
60. "No existing row's waits on changes, no older batch's Touches is narrowed": held (the diff to `planning/backlog.md` only adds lines).
61. Nothing moved on main since the park, and the build lines of `progress.md`: held (`origin/main` is still 312a0f2d; #378 and #379 filed).
62. The re-list at 20:17 UTC: not checkable here (its output is not kept); consistent with 59.
