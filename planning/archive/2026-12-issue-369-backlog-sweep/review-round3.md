# Review round 3 (#369): the enumeration

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python; nothing applied.
- `code-check.md` (39 headings): the prose of every H3 under `## Mechanisms`, table rows skipped (the longest paragraphs of the first nine were read cut), and "Documentation Staleness". The other headings by their index line only.
- `code-check-shell.md` (77 headings): "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "git pathspec excludes: use the long form". The other 75 by index line only.
- `code-check-r.md` (136 headings): "`identical()` on two reader results tests the reader, not the file", in part. The other 135 by index line only.
- `code-check-spatial.md` (101 headings): none in full; all by index line only.

## Findings

- **[severity: fragile]** planning/backlog.md:1561-1565 — The check batch 62 is offered, one that "names each file neither reached nor listed", names far more than new scripts. Of the 185 files in `R/` and `scripts/`, 7 are the table scripts and what they source, 21 are reached and 34 are on `publish_own`, 5 of them counted twice. That leaves 128: this batch's 37, and 91 older ones that have not changed since the tables. Among the 91 are scripts and functions that make the run, the fit and the routed report the tables read (`scripts/wb_province.R`, `scripts/wb_validate.R`, `scripts/pcic_routed_compare.R`, `R/wet_ws_sample.R`, `R/wet_share_fit.R`). So as a failing test it is red on this batch's own branch and on main at once, not only on PR #337 and moves 23, 44, 45 and 47 "once they bring main in"; and the second remedy, a line in each open move's umbrella and Touches, does not turn it green. As a report it buries the one new file under 91 names. The scripts that make the run and the fit cannot simply be listed either, since a change to them should stop a build. The plan needs a third class or a baseline for the older files, or a check bounded to files added or changed since the tables. #371's batch 62 says "a new script", which is the bounded form, but repeats the same cause and the same two remedies. Shown by: `git ls-files R scripts | wc -l` (185); `command grep -c 'scripts/wb_province.R' scripts/discharge_publish_own.R` (0); `git diff --name-only 87aa0663 01ae2839 -- scripts/wb_province.R` (empty); and the `source()` calls of the three table scripts, which do not name it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** #370's body, "Measured on 2026-12-22", second bullet — "Copies of what the tables read are held" is false for two things the tables read. The sentence before it names `output/`, and both table scripts also read the run's `upstream/`; the held copy has neither. What is held is `fits.rds`, `aet_winner.txt`, `shape_daily.rds` and the shipped variant's two held-out files, with `pooled_variant.txt` in the older run's fit. The values of `output/` survive only in the published watershed parts, with the rows of no value dropped and one column renamed. A builder reading #370 could take it that the segment tables can be made without the rerun. The Verified paragraph (planning/backlog.md:259-260) lists the held files correctly, so two copies of one fact disagree. Shown by: `command grep -nE '"(output|upstream)"' scripts/segment_output.R scripts/segment_daily_output.R`, against that paragraph's list.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:1510 (also #371, "Why here" of batch 61, and planning/active/findings.md:70) — "14.6 min the first time" is the second of two runs in one directory. The smoke run that ended 1.5 min before it had already made the layers, the zone distances and two groups (about 4 min), so the timed run sampled 244 of the 246 groups. The batch makes the run in an empty directory, which by the same log takes about 18 to 19 min. The effect is small, but the figure is the only cost given for the step, and #370's first checkbox (older text) still says about 11. It is the same kind of slip as round 1's correction of this batch's minutes, a total taken from part of its steps, though round 1 did not touch this figure. Shown by: `command grep -n 'to sample' data/checks/wb_province_run.txt` ("2 to sample", then "244 to sample") and planning/archive/2026-12-issue-266-zone-line-blending/progress.md:23-24.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Two passages earlier rounds changed were checked again and hold: batch 61's chain minutes (7 + 3, then 1), and its passage "After the move a script that needs the older run…", with findings.md's "Who needs" line, against every script that finds the run.

Private text: the added lines were searched for home-directory paths, network addresses, host names, tokens and passwords. No hit.

## Enumeration

160 entries: 138 true, 8 false, 14 not checkable here. An entry is a table cell, a sentence, or a clause where one sentence makes several claims; a few neighbouring sentences that state one instruction share an entry. The 8 false entries are the 3 findings: finding 1 is batch 62's check (5 entries), finding 2 is #370's copies (1), finding 3 is the 14.6 min (2). "As line N" is an entry's number here; "as the file" means the same claim is judged under planning/backlog.md. The tables' commits are 87aa0663 (monthly) and fd6df743 (daily); every other measurement is at 01ae2839 unless it names another.

Copies compared across planning/backlog.md, the three bodies and findings.md's "What was measured": the 37 files, the trace, the key, "no scoring file changed", the stop on two complete runs, the kept older run, the 11 min of the scoring chain and shape, the 1e-9 bar, the batches, titles, Touches and gates agree. Two facts do not: what is held (finding 2) and what the check would name (finding 1, unbounded in the file, "new" in #371).

### planning/backlog.md, the Verified paragraph (250-264)

1. 2026-12-22 against 45 open issues — **true** — the open list read at 18:14 UTC less #371 (filed 17:55) is 45, set-equal to the frozen set
2. a read of every open issue the file did not place (#368 filed by the last pass's review; #370 filed while move 47 was planned) and their comments — **true** — every other frozen number is named in the file; the footers of #368 and #370 say who filed them; both have 0 comments
3. #368: 37 files outside `publish_own` changed since both table reports' commits — **true** — `git diff --name-only 87aa0663 01ae2839` and `fd6df743 01ae2839` over `R scripts` with each guard's own exclusions: 37 and 37, `command cmp` equal
4. none of them is sourced by the three scripts or what those source, nor holds a function they call — **true** — own parse-tree trace: 7 scripts, 61 objects in 21 `R/` files, intersection with the 37 empty
5. #370: the run key from today's code and the cached inputs' names is `042b51cc4a` — **not checkable here** — the inputs are not on this machine; the live manifest names that run, and none of the 16 code files changed since 87aa0663 or 2830e93a
6. no scoring file has changed since the fit was made — **true** — scoring md5 recomputed from today's files, the stations file and `pooled_variant.txt`: df3280b5c3ff52385f631bc09d3eaadd, the published fit's
7. what was removed is the run's whole directory, the fit's `output/`, `segment/` and `segment_daily/` included — **not checkable here** — where the runs are kept is not visible; absent from every checkout on this machine
8. the published `fits.rds` and a copy of `aet_winner.txt`, `shape_daily.rds` and the shipped variant's held-out files are held — **true** — manifest `fit` entry: `fits.rds` md5 38ae17b5…, 246 samples; the held copy, on this machine, has that md5 and the other four files
9. move 47 is planned and parked with its forks before the owner — **true** — its branch's task plan: four open decisions; the umbrella is labelled in-flight
10. PR #337 (#325) is open and conflicts with main, so moves 44 and 45 still wait on it — **true** — open, not merged, `dirty`; `git merge-tree` conflicts in two files; both rows read waiting on it
11. move 25 is claimed and building — **true** — #241 labelled in-flight, with commits on its branch
12. the singles that wait on something outside this file: nothing has moved — **true** — #76, #111, #232, #246, #330, #334, #336: 0 comments, last updated before the pass; the climate package's elevation issue is open
13. the research check: the seven files the last passes settled, by words alone — **not checkable here** — the check was not run here; the 2026-12-21 paragraph says seven too
14. open issues and pull requests across the organisation: none bears on either issue — **true** — two searches, read by title only: outside this repository, readers of the published product, none on the build or the run
15. re-listed before writing: the same 45 open, PR #337 not merged · #369 — **true** — as the first and tenth lines

### planning/backlog.md, the Moves row (332), by cell

16. open, move 48 — **true** — unticked; 47 is the number before it
17. #371 — **true** — the issue exists and its title is move 48's
18. 61, 62: the run and its fit made again, the discharge build's code check (2 issues) — **true** — batches 61 (#370) and 62 (#368): 1 + 1
19. state: open — **true** — its only conditions are other moves' gates
20. lane S — **true** — no other row carries S; R was the last
21. waits on: none — **true** — neither batch names a move that must land first
22. model: opus — **true** — the word other rows use; nine pipes, as in row 47

### planning/backlog.md, the Order rows (401, 402), by cell

23. 61, #371 — **true** — as the section and its carry line
24. the shipped province run and its fit made again: #370; 1 issue — **true** — one member
25. gate: none expected: the key, the samples and the fit each have a published value to meet — **true** — the manifest's `fit` entry has the run, 246 samples and `fits.rds`
26. the owner's only if one differs — **true** — agrees with the section's gate line
27. headless: none — **true** — judgement; agrees with the plan
28. why here: the next flow rebuild, a group rebuild from the full run and any refit that keeps the shipped inputs start from this run — **true** — `wb_key_dir()` in `scripts/segment_output.R:56`, `scripts/segment_group.R:155`, `scripts/wb_cv_lib.R:11`
29. and it is on no machine — **not checkable here** — only this machine could be looked at: not there
30. 62, #371 — **true** — as the section
31. the discharge build's code check: #368; 1 issue — **true** — one member
32. gate: none; headless: likely — **true** — agrees with the section and the plan
33. why here: once the tables are made again, the list decides whether a later change to an unrelated file stops the build — **true** — `scripts/discharge_publish.R:228,263` diff from the reports' commits

### planning/backlog.md, batch 61 (1503-1546)

34. the heading, and "Carried by move 48, #371" — **true** — as the rows
35. the run was built in a worktree removed before the run was moved, so it is on no machine — **not checkable here** — the build in a worktree is in the refit's record; the removal is not visible here
36. `data/wb/` where the full runs are kept holds `768876badf` — **not checkable here** — not visible here
37. whose zone shares are not the published ones — **true** — the older run's are indicators, the published blended (manifest `fit` description)
38. the key from today's code and the cached inputs' names is `042b51cc4a` — **not checkable here** — as line 5
39. so a rerun should land on it as long as no file the key hashes changes first — **true** — the key is the md5 of nine names and 16 files, `scripts/wb_province.R:63-76`
40. 14.6 min the first time — **FALSE** — the 14.6 min reused layers and distances a smoke run had made 1.5 min before; from an empty directory about 18.5 (finding 3)
41. #334's wording edits are such a change and stay out — **true** — two of its three files are among the 16
42. More was lost than the issue lists — **true** — #370's body as filed named the run and the published fit, not the fit directory
43. a flow rebuild also needs `fits.rds`, `aet_winner.txt`, `pooled_variant.txt` and `shape_daily.rds`, then `output/` — **true** — `scripts/segment_output.R:69-74`, `scripts/segment_daily_output.R:61-89`, `scripts/wb_score_md5.R:34`
44. `output/` is made by `scripts/wb_output.R` from the run's upstream means in about 4 min — **true** — its loop over `upstream/`; the refit's record, 4 min
45. the diagnostics and the article bundles read `cv_aet-cfu.rds` too — **true** — `scripts/wb_term_diagnose.R:116`; `data-raw/segment_vignette_data.R:86`, `data-raw/monthly_vignette_data.R:75`; the small-basin and diversion checks take it through the fit
46. no scoring file has changed since the fit was made — **true** — as line 6
47. `pooled_variant.txt` is held with the older run's fit — **true** — in the reduced copy of that fit here, and it reproduces the scoring md5
48. the chain is run again: two passes, about 10 min, and the daily shape, 1 min — **true** — record: 00:01-00:08, 00:08-00:11, 00:14-00:15 (round 1's fix holds)
49. held to the published `fits.rds`: copying the held one back would prove nothing about the run — **true** — the held copy already has the published md5
50. a directory of its own, after comparing the R, terra, GDAL and sf versions with those the archive records — **true** — the refit's `progress.md:22` records all four
51. the key hashes file names and code, not the database's polygons or the software — **true** — `scripts/wb_province.R:76`: `basename(f_in)` and `code_md5`
52. `scripts/wb_refit_accept.R --run` holds `sample/`, `upstream/` and the rasters to the older run in every column but the zone shares — **true** — `run_checks()`: `identical()` per column, `layers.tif`, `in_bc.tif`; `zone_dist.tif` is held to move 16's instead
53. and those to move 16's cached shares — **true** — 236 of the 246 groups by share, all by the distances
54. move 16's cached shares are still held — **not checkable here** — not on this machine
55. a new script for what no check does yet: every group's sample, the fit by content, `output/` against the published parts — **true** — `scripts/segment_group.R` compares one group; no script reads the published `fits.rds` or watershed parts for all
56. `identical()` is expected — **true** — the refit's run equalled the older one in every value but the shares, on the same software
57. a difference within 1e-9 relative, the bar `scripts/segment_group.R` uses, is attributed and reported — **true** — `scripts/segment_group.R:23,465-468`
58. the chain's tracked reports carry no commit, so each should come back byte-identical — **true** — no "commit" in the five named or the ten variants' reports; no `rev-parse` in the five scripts
59. `data/checks/wb_province_run.txt` stays as the first run's log — **true** — it is that log; `scripts/wb_province.R` does not write it
60. the run moves in one step with the older run's, once nothing is found running against `data/wb` — **true** — follows from the next line
61. every script that finds the run by `wb_key_dir()` or `trait_run_dir()` stops when there are two complete ones — **true** — `scripts/wb_fit_lib.R:61-66`, `scripts/segment_traits_lib.R:191-198`
62. so `768876badf` goes one directory deeper, as earlier runs did — **true** — both list one level only; `data/wb/_pre76/<key>` and `_pre16/<key>` in the scripts
63. set aside, never deleted: the baseline's frame and the catchment tree are checked on it — **true** — `scripts/temp_baseline_loggers.R:88`, `scripts/temp_baseline_own_line.R:96`, `scripts/segment_traits.R:375`
64. after the move a script that needs the older run, or is a record of the fit before blending, stops or fails (round 2's cut passage) — **true** — every script that finds the run was listed: `temp_baseline_loggers`, `temp_baseline_own_line`, `wb_zone_candidates`, `wb_share_snow`, `wb_upstream_identity` stop, `segment_traits` reports FAIL; `wb_gate_score` stops on both runs; `wb_small_basin` and `wb_gauge_diversion` take either; `wb_refit_accept` is given the older run by path
65. `scripts/temp_baseline_traits.R` would build a frame on the shipped run without a word — **true** — line 46 takes the run; line 292 only prints it
66. the batch takes the list from a read of every script, not from here, then tries once and writes how one is pointed at the set-aside run — **true** — an instruction; #371 has the same act
67. a checkout whose own `data/wb` links that run alone — **true** — both finders accept one complete run; the older recipe in `research/water_balance_method.md:367` does the same
68. no edit to `scripts/segment_traits_lib.R`, which would stale both trees — **true** — in `trait_code_files` and in `air_code_files` (`scripts/air_publish_lib.R:33`)
69. a rerun of the segment tables writes a new commit into the two reports the publish and the bundles are held to — **true** — the "wet commit" line of both; `scripts/discharge_publish.R:214,262`
70. the daily one takes 39 GB and over two hours — **true** — 142 min, 39 GB in the record
71. the next flow rebuild makes both — **true** — the publish build stops without either, lines 193-194
72. `CLAUDE.md` says what each place holds — **true** — a task of the batch; line 120 is the text to correct
73. its rule on removing a worktree names run logs only, and will name runs and built trees — **true** — `CLAUDE.md:140` names `data/logs/` alone
74. the second time a removed worktree took what the record cites — **true** — the first, 2026-10-15, is in the same rule
75. two open moves need this batch first only if the owner answers so: 47, if the flow tables change now; 44, if batch 56 rebuilds the stations file and the fit — **true** — move 47's third decision, answer (c); batch 56's text; moves 23, 25 and 45 name no fit or run rebuild
76. filed while planning move 47, so it joins another — **true** — #370's footer
77. Members: #370 — **true** — one member
78. Touches: `CLAUDE.md`, the research file's line on which reruns reproduced, a new script and report — **true** — the line is `research/water_balance_method.md:382`; no such script exists yet
79. only if a rerun moves them: the five named reports and each variant's — **true** — all exist, ten variants; they are what the chain and `scripts/wb_output.R` write
80. gate: none expected, since each step has a published value to meet — **true** — samples, fit and watershed parts are published; the shape has a tracked report and a held copy
81. a value further than 1e-9 relative goes to the owner before anything is moved — **true** — agrees with the bar above and with #371

### planning/backlog.md, batch 62 (1548-1571)

82. the heading, and "Carried by move 48, #371" — **true** — as the rows
83. the build stops when a file under `R/` or `scripts/` changed since a table's commit, but for those on `publish_own` — **true** — `scripts/discharge_publish.R:228-232,263-266`; the monthly check also leaves out the daily script
84. a list last extended for the zone adjustment candidates, with the work since not added — **true** — `git log` on the file: c494f436 last
85. `scripts/segment_daily_output.R` holds the monthly table to the same list — **true** — lines 81-83
86. 37 files, the same for both tables — **true** — as line 3
87. none is sourced or holds a function they call, `R/wet_station_daily.R` and `R/wet_station_list.R` included — **true** — as line 4; both are among the 37 and outside the 21
88. the batch repeats the trace on its own tree, since the open moves and PR #337 add scripts — **true** — PR #337 adds six; the moves' Touches name new ones
89. reads by eye what a trace cannot see, and adds the files that pass, batch 61's new script among them — **true** — an instruction; matches the list's header
90. a file that fails stays off the list — **true** — matches the list's header
91. the list falls behind each time a script is added — **true** — the 37 are the case
92. the plan decides how that is caught before a build — **true** — a task
93. a check that derives the tables' reach and names each file neither reached nor listed — **FALSE** — as written it also names 91 files outside the 37, unchanged since the tables, among them the scripts that make the run and the fit (finding 1)
94. as the air and catchment trees' tests derive their code lists — **true** — `tests/testthat/test-air_publish_lib.R:187`, `tests/testthat/test-segment_traits_lib.R:396`
95. as a test that fails it would turn PR #337 and moves 23, 44, 45 and 47 red once they bring main in, since each adds scripts — **FALSE** — each does add one, but the test is red on this batch's own branch first, for the 91 (finding 1)
96. none lists the list among its files — **true** — the Touches of batches 25, 51, 52, 53, 54, 55, 56, 59, 60: no `discharge_publish_own`; PR #337's diff has none
97. so it reports without failing, or the batch adds the line to each open move's umbrella and Touches — **FALSE** — the second route does not clear the 91 (finding 1)
98. the tables were removed with the run — **not checkable here** — as line 7
99. so the next flow rebuild makes them again whatever the list says — **true** — the build stops without them, lines 193-194
100. the list then decides whether a later change to an unrelated file stops the build after it — **true** — as the Order row
101. filed by the last pass's review, which no move carries — **true** — #368's footer; #365 is a pass, not a move
102. Members: #368 — **true** — one member
103. Touches: the list and its test — **true** — both exist
104. gate: none for the owner — **true** — agrees with the row and #371

### planning/backlog.md, the #334 single (1606-1608)

105. it does not ride move 48's rerun, which has to keep the shipped key, `042b51cc4a` — **true** — two of its three files are key files and the third a scoring file

### #371

106. title and first claim: the run and fit exist again, shown equal to what is published, so three kinds of work start from them — **true** — as the Order row
107. and the discharge build stops only for code its tables are made from — **true** — the batch's aim
108. if we never do: no published value is wrong — **true** — neither batch changes a published value
109. the next flow rebuild stops for want of its inputs, or starts from an older run whose zone shares are not the published ones — **true** — `wb_zone_check()` stops `scripts/wb_output.R` on the older run; the rest find it by `wb_key_dir()`
110. a build after that stops for files no table reads — **true** — the 37
111. move 48; one phase per batch, one PR, in the order 61, 62 — **true** — as the file
112. it waits on no move, and none waits on it unless the owner answers so: 47 or 44 — **true** — as the file; no row names 48
113. it shares `CLAUDE.md` with moves 25, 44, 45 and 47 — **true** — Touches of batches 27, 52, 53, 54, 60; move 23's has none, and no other file is shared
114. a batch bigger than one PR files each other piece and places it nowhere in the file — **true** — the file's own rule, "How to use this file"
115. batch 61 heading, and "#370: the run was removed with the worktree it was built in" — **true** — same as the file's claim; the removal itself is line 35's
116. the key worked out on 2026-12-22 is still `042b51cc4a` — **not checkable here** — as line 5
117. a rerun (14.6 min the first time) — **FALSE** — finding 3
118. should land on it as long as no hashed file changes first (#334's edits) — **true** — as the file
119. the fit directory went with the run, which the issue did not list: a flow rebuild also needs five things, and the diagnostics and bundles read `cv_aet-cfu.rds` — **true** — as the file
120. no scoring file has changed; the chain about 11 min with the daily shape — **true** — 7 + 3 + 1 (round 1's fix holds)
121. held to the published `fits.rds`; copying the held one back would prove nothing — **true** — as the file
122. a directory of its own, after the versions are compared; the key hashes names and code — **true** — as the file
123. `--run` holds `sample/`, `upstream/` and the rasters to the older run and to move 16's cached shares — **true** — as the file
124. a new script holds every group's sample, the fit and `output/` to the published ones — **true** — as the file
125. `identical()` is expected; within 1e-9 is attributed and reported; the reports should come back byte-identical — **true** — as the file
126. it moves in one step with the older run's move, because the scripts stop when they find two — **true** — as the file
127. the older run is set aside and never deleted: the frame and the catchment tree are checked on it — **true** — as the file
128. the scripts that need it stop, fail or build on the wrong run — **true** — as the file; no list, so nothing left out
129. the batch tries once and writes how such a script is pointed at it, with no edit to `scripts/segment_traits_lib.R` — **true** — as the file
130. the segment tables are not made again here: the next flow rebuild makes both — **true** — as the file
131. `CLAUDE.md` says what each place holds, and its worktree rule names runs and built trees as well as run logs — **true** — as the file
132. batch 61's Touches — **true** — word for word the file's
133. batch 61's gate, two sentences — **true** — word for word the file's
134. the table: #370 and its title — **true** — the live title
135. batch 62 heading, and "the build stops … the work since the zone adjustment candidates was not added to" — **true** — as the file
136. 37 files, the same for both tables, none sourced or called — **true** — as lines 3 and 4
137. the batch repeats the trace, reads by eye what it cannot see, adds the files that pass; one that fails stays off — **true** — as the file
138. the plan decides how a new script that is neither reached nor listed is caught — **true** — here "new" bounds it, unlike the file
139. as a test that fails, it would turn PR #337 and four moves red, since each adds scripts — **FALSE** — finding 1
140. so it reports without failing, or the batch adds the line to each open move's umbrella and Touches — **FALSE** — finding 1
141. the tables were removed with the run — **not checkable here** — as line 7
142. the next flow rebuild makes them again; the list then decides for the build after it — **true** — as the file
143. batch 62's Touches and gate — **true** — word for word the file's
144. the table: #368 and its title — **true** — the live title

### #370, "Measured on 2026-12-22" and the last two checkboxes

145. the key from today's code and the inputs' names is `042b51cc4a` — **not checkable here** — as line 5
146. so a rerun should land on it while no hashed file changes (#334's edits would change it) — **true** — as the file
147. the fit directory went with the run: a flow rebuild also needs `fits.rds` (published), three files and `output/` — **true** — as the file
148. copies of what the tables read are held — **FALSE** — both table scripts also read `output/` and `upstream/`, and no held copy has either (finding 2)
149. the other variants' scores and the segment tables are not held — **not checkable here** — not visible here; no copy on this machine
150. no scoring file has changed since the fit was made — **true** — as line 6
151. `wb_key_dir()` stops when it finds two complete runs under `data/wb`, so the swap is one step — **true** — as the file
152. `768876badf` is kept: the frame and the catchment tree are checked on it — **true** — as the file
153. checkbox: bring the fit directory back, and hold it and its output to the published fit and watershed parts — **true** — batch 61 does both
154. checkbox: say in `CLAUDE.md` how a script that needs `768876badf` is pointed at it — **true** — batch 61 does it

### #368, "Traced on 2026-12-22"

155. none of the 37 is sourced by the three table scripts or what they source, nor holds a function they call — **true** — as line 4
156. `R/wet_station_daily.R` and `R/wet_station_list.R` are not reached — **true** — as line 4
157. a trace cannot see a function called by a built name, or code run when the package loads — **true** — true of this trace too; the only function name in a string in the seven scripts is `wet_shape_fit`, not in the 37
158. the segment tables were removed with the province run (#370) — **not checkable here** — as line 7
159. so the next flow rebuild makes them again whatever this list says — **true** — as the file
160. found while reviewing the backlog pass in #365 — **true** — filed 2026-12-22 02:43 UTC, before that pass merged

index, diff and changed files read from file: the diff in full; the index by its headings; of the changed files, the planning files in full and planning/backlog.md at its changed sections, open rows and Touches lines, not end to end.
