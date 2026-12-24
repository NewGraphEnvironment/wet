## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: no section read, 138 headings not read; the diff holds no R code and no index line names a shape it uses.
- `code-check-shell.md`: no section read, 77 headings not read; the diff holds no shell code.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone"; 100 headings not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows and evidence blocks skipped; the ends of "A fixture that cannot reach the failure mode" and "A proxy is not the property" cut short), "Documentation Staleness"; 24 headings not read.
- index, diff and changed files read from file

Set reviewed: the 2026-12-24 Verified paragraph, the Moves rows 49 and 50, the Order rows 63 and 64, section 63, and the body of #378. Section 64 was another reviewer's; it is read here only for what section 63 leaves to it.

## Findings

- **[severity: bug]** planning/backlog.md:1623 and 1636 (section 63, "or this tree is built now and uploaded just before the flow tables", and the gate's "or held until then"; the same in #378) — Neither upload route has its second half carried to the batch that must do it. Defect INSIDE previous fixes to the "On the first route" to "built again" sentences, which state each route's upload guard and not who finishes it.
  - Held route: move 50 waits on move 49, and a move is ticked when its PR merges, so the held catchment tree can only be uploaded after move 49 is done, by move 50. Section 64 and #379 never say to upload it, and batch 64's Touches omits the two reports that change then: `data/checks/segment_traits_768876badf.txt` (PUBLISH rewrites its live-build line, `scripts/segment_traits.R`) and `data/checks/segment_point_trees.txt`. A session following #379 uploads the flow tables alone. The two trees then disagree the other way round, and no open move owns the catchment upload.
  - First route: section 63 has the help of both trees say that the flow tables still use the polygon's area. For the catchment tree that is `R/wet_segment_traits.R`. Once batch 64 uploads, the sentence is false, and batch 64's Touches lists only the flow readers' help, not `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd` or `research/catchment_traits_segments.md`.
  - Fix: in section 64 and #379, "if batch 63's tree was held, upload it first, then rerun `scripts/segment_point_trees.R`; if it was not, take the disagreement out of both trees' help", with those files under "only if" lists.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** planning/backlog.md:1623 (section 63, "so either the help pages of both say so or this tree is built now and uploaded just before the flow tables"; the same in #378) — The either/or is false for the catchment tree's own help. `R/wet_segment_traits.R` is in `trait_code_files`, and batch 63 rewords it, so on the held route too the edit must land before the build. Move 49 then merges with `?wet_segment_traits` (and the research file and `CLAUDE.md`) saying these segments carry their own area, while the live tree still gives the polygon's until move 50, which also waits on move 25. Correcting the help in between makes PUBLISH refuse the held tree ("rerun the build"). The text names this guard for `R/wet_segment_monthly.R` only. On the held route the help has to be worded before the build so that it is true both before and after the upload, for example by the build it holds from.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1627 (section 63's Touches, "only if a column is added"; the same in #378) — Defect INSIDE a previous fix (the "only if" lists). The gate offers "a column or a status", and the list covers the column alone. A new `trait_status` value also reaches the bundled example: `data-raw/traits_example_data.R` stops unless its rows hold every status in `trait_statuses` but `no_value`, so a new status makes that script refuse until it gains a row. That changes `inst/extdata/traits_example.csv` and is what `tests/testthat/test-wet_segment_traits.R` reads. A session that takes the status answer reads the list as not applying, the example lacks the new status, and its script no longer runs. "Only if a column or a status is added" covers it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1627 (section 63's Touches, and "the help and the research file ... are reworded"; the same in #378) — A second research file states the fact this batch makes false. `research/temperature_network_model.md:22` ("Catchment traits per segment") says the published tree gives "the same traits for every segment, read by the station recipe at the polygon the stream-to-watershed lookup gives it". After the rule, `log_area` on 53,833 segments is not read that way. The file describes the inputs to anyone fitting a network model, who would take those rows' area as the polygon's. Add it to the Touches, and to the sentence that names one research file.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

Size: 86 claims, 85 numbered lines (line 70 covers two): 19 in the Verified paragraph, 9 in the table rows, 48 in section 63 (prose, Touches, gate), 10 in #378 beyond the section. Source in brackets; "report" is `data/checks/segment_lut_area.txt`.

Verified paragraph
1. 42 open issues: held (44 open now, less #378 and #379, filed after; #377 counted) [issue list]
2. #373 and #374 filed 2026-12-22 by move 47, for the owner's rule: held [issues]
3. Split from it, so each joins another move: held [Moves rows; how-to text]
4. "and their comments": held, there are none [issues]
5. Premises read at 312a0f2d, origin/main's tip: held [git]
6. The report gives every count both issues quote: held, each count reread [report]
7. The lib holds the rule and nothing published applies it: held [`git grep`; neither build sources it]
8. Both live manifests are the ones the report read: held, digests e03da9dd… and 7282f2f3… computed from the live manifests
9. #374's wait on #370 is met, the run remade without segment tables: held [PR #376 merged; `CLAUDE.md`]; the run itself not checkable here
10. The counting script takes the area from `log_area` for the flow counts too: held [`x$a_lut`, used by `sla_picks()`]
11. Batch 63 settles that before batch 64 needs it: held [move 50 waits on 49]
12. PRs #375 and #376 merged since the last pass: held [PR state]
13. Move 25 claimed, listings about 85 % in: held, 41,500 of 48,716 at its last log line [fetch log]
14. Nothing on its branch names either issue: held [`git grep` on the pushed branch]
15. PR #337 open, unchanged since 2026-12-15, conflicting; moves 44 and 45 wait on it, 23 on 45: held [PR; Moves rows]
16. Singles' outside waits, the seven-file research check, the organisation-wide search's completeness: not checkable here (no record to reread)
17. The fwapg fork has open issues on streams with no lookup row: held [fwapg #33, #60]; a rebuilt lookup would change the counts, so each batch names lookup and tree: held since the earlier fix [sections 63 and 64]
18. crate has nothing open on either schema but the source family rename: held [crate's open issues; #68]
19. The downstream reader's open work, and the relisting of 42 issues: held [its open issue; 1]

Moves and Order rows
20. Move 49: #378, batch 63, 1 issue: held [#378]
21. `open: start here`, waits on nothing: held, the only such row; the helper on a copy names move 25 first by row order, also free
22. Move 50: #379, batch 64, 1 issue, waits on 25 and 49: held [#379; helper: 50 ordered after both]
23. Order 63: rule decided, functions written: held [#364, `sla_class()`, `sla_rule_area()`]
24. Order 63: the owner's list equals the section's gate: held [section 63]
25. Order 63: 362 new falls and 812 estimated areas: held [report]
26. Order 63: the smaller build, waits on nothing: held [327 MB and minutes, against 39 GB and hours]
27. Order 64: 603 segments change source: held, 600 and 3 [report]
28. Order 64: one rebuild, upload and round of reruns: wrong on the held route, where the catchment upload falls to it too (finding 1)

Section 63, prose
29. The rule as stated: held [#373; `sla_class()`, `sla_rule_area()`]
30. "Every other segment keeps the area it has": held; no case segment is off the tree [report, "not on it" 0]
31. 53,833 and 37,102: held [report]
32. The build and its checks do not use the functions: held [`scripts/segment_traits.R`]
33. Built on `768876badf`, the run the live tree names: held [live manifest; the frame's run is the same]
34. Set aside and reached by a worktree of links: held [`CLAUDE.md`; `trait_run_dir()` takes one complete run]
35. The tree has no fwapg commit; named by an md5 as the count does: held [`q_tree`]
36. That md5 does not cover the lookup, so it is named beside it: held [`q_tree` reads three tree tables and the streams]
37. The station check's relative 1e-12 on `log_area`: held [`trait_tol`, `trait_equal()`]
38. Five of 209 gauges, all within 0.2 %, by name: held [report; largest 0.19 %]
39. The check holds those five to the tree's area: held as an instruction; without it `trait_check_frame()` fails
40. The status and share checks restate the rule from the lookup and never test the area: held [`trait_check_status()`]
41. The new check, case rows against the tree and the others against the live build: held; other rows are unchanged on the same run
42. `chk_shared` counts `log_area` and would fail: held [`trait_names`; 53,833 segments on 20,491 polygons]
43. The help and the research file say shared polygons share traits: held for the two named; another file states the recipe (finding 4)
44. crate's `log_area` wording: held [the installed 0.24.0-lineage schema]
45. The build reads the schema at the installed release's tag: held [the `curl_fetch_memory()` check]
46. `trait_code_files` sits in the lib, so the air tree's list is staled: held [`air_code_files` lists the lib]
47. The air tree is not rebuilt; its next upload needs a build: held [same guard in `scripts/air_publish.R`]
48. After the upload the counting script finds no gap: held [`a_lut` is `10^log_area`]
49. The province run's `upstream_area_m2` is read by both builds and changed by neither upload: held [`trait_ws()`; `scripts/segment_output.R`, `scripts/segment_daily_output.R`]
50. Or the old report kept and the script made a check: held as an alternative
51. The two trees agree today, at the polygon's outlet: held [both join the lookup]
52. After this upload they disagree until batch 64's: held for the first route
53. "Either the help pages of both say so or this tree is ... uploaded just before the flow tables": wrong (findings 1 and 2)
54. First route: the flow help goes before the build, since `R/wet_segment_monthly.R` is listed: held; `R/wet_segment_daily.R` is not listed
55. The upload refuses a listed file changed since the build: held [`git diff` of the build's commit against HEAD]
56. Both readers' files key PR #337's inputs: held [`tf_inputs_code` on its branch]
57. Second route: a checkout with no listed file changed: held as the guard's condition; whose task the upload is, is unsaid (finding 1)
58. Batches 56 and 64 may each edit one: held as the full set; no other open batch's Touches, nor PR #337's diff, holds a listed file
59. `scripts/segment_point_trees.R` reruns: held [it compares the live digest with the report at HEAD]
60. The downstream reader is told by an issue: held [it records the build it read]
61. Split from move 47; member #373: held

Section 63, Touches
62. Each unconditional path exists and is needed by the text: held
63. The "uploaded before batch 64's" list: held for this batch's edits; what batch 64 then undoes is missing from batch 64 (finding 1)
64. The `v2` list, by a search: held
65. The "only if a column" list: wrong, a status needs the same example files (finding 3)
66. Completeness: wrong by one file, `research/temperature_network_model.md` (finding 4); the code list's new members sit in the lib, which is listed

Section 63, gate
67. A column or a status needs a crate change the flow tables follow: held [neither flow schema has either]
68. Shares and means at the outlet beside an area at the segment: held [only `log_area` changes]
69. 2,642 of 4,053 mended, 1,411 left, 362 new: held [report]
70. 812 are a share by length: held [report]; `v1` overwrites in place: held [PUBLISH puts over the keys and deletes stale ones]
71. The earlier parts are not kept: held as the backlog's standing statement; bucket versioning not checkable here
72. The version rule: held [`research/discharge_publish.md`:47]
73. `v2` renames `pick` to `is_default` and moves four things: held [`research/discharge_publish.md`:48]
74. One answer for both trees: held, carried into batch 64's gate
75. Upload when built, or held until batch 64's: the second option is not carried (finding 1)

#378
76. Batch 63's prose, Touches and gate equal section 63 apart from the heading, carry line and member line: held [compared by script]; the findings apply to both
77. "A segment partway up a river reads its own upstream area": held as the rule's aim; 812 are estimates, which the gate says
78. "No longer jumps up and back down along the upper Bulkley": held, 6 falls to none [report]
79. "The two answers the flow tables also need": wrong as a count; `v1` or `v2` is a third, one answer for both trees. Not a finding, since the same body's gate says so
80. 53,833 (1.2 %) and 7,415 more than double, the documentation saying so: held [report; `?wet_segment_traits`]
81. It waits on no move: held
82. `CLAUDE.md` shared with 25, 44 and 45; `research/README.md` with 25 and 45; the traits research file with 45: held [helper on a copy; the first two are shared with 50 as well, which waits on it]
83. Move 50 waits on it: held
84. The split instruction, the leftover issue naming move 49: held [the backlog's how-to text]
85. Members table, #373: held
