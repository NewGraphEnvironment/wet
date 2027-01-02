## Checklist read

- code-check-python.md: in full. The diff holds no Python.
- code-check.md: the prose of the 14 H3s under "## Mechanisms" (table rows and evidence blocks skipped), "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it". The 22 or so other headings: index line only.
- code-check-r.md: "A database driver's value is not a base R type — and it fails twice", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A CTE used once can re-run for every outer row", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file" (evidence skipped, long lines cut at 700 characters). The rest, more than 100: index line only.
- code-check-spatial.md: "A name is not a key: `GNIS_NAME` matches features all over BC", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A coordinate stored as an attribute can disagree with the geometry it describes", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "FWA `upstream_route_measure` misses the next segment's start", "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions", "sf and terra can link different GDALs, so a probe through one says nothing about the other", "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre", "A shift measured on one grid is wrong when applied on another", "sf: name validation must account for the geometry column". The rest, about 90: index line only.
- code-check-shell.md: no section. The diff has no shell.
- index, diff and changed files read from file

## Enumeration

137 items, built line by line from the diff since round 4, then from the values at 08NM240, the counts, and every sentence of the built README and the dictionary that quantifies: README.md, the changed lines 14, column.csv, the changed lines and the two they bear on 15, research/temperature_test_data.md 10, NEWS.md 2, Comments 7, source rows 6, Code 11, Checks 6, Tests 2, Values at 08NM240 and what uses its reach 13, Counts a fix moved 3, README sentences that say all, every, only, none or a count, over the population 24, Dictionary meanings that say so, over the population 21, Other copies and the record 3.
132 true or right, 4 false (all finding 1), 1 not checkable here. T = true, F (1) = finding 1, NC = not checkable here.

### README.md, the changed lines
1. Only the days beside a gap of 3 or more missing days were tested: T, `wet_fill_edges()`; all 63 flagged days have such a gap on a side.
2. And only where another gauge of the sub-drainage had readings to compare: T, a day with no peer is kept untested.
3. Three gauges were placed by hand: T, `placed_by` is checked at three gauges (and one logger, which the sentence does not deny).
4. 08MH028 is on its own stream: T, Fraser River 701650957, 633.6 m.
5. 08NM240 is on its own stream: T, 707348289, 2.7 m, 557 ha; the atlas gives the line no name, and the next creek's gauge, 08NM241, is 3.3 m from the other line.
6. 08OA003 is on its own stream: T, Premier Creek 59137319, 0.4 m.
7. Matching by area alone had put each on a neighbour: T, all three.
8. `trait_status` is partial at 11 sites: T.
9. There under 95 % of the basin is inside BC or on the grid: T read as either share; 9 of 11 by the grid share, 08NE074 and 08NL076 by the BC share alone.
10. Heading, some averages cover part of a basin: T; minor, at 08NL076 the grid holds 100.0 % and at 08NE074 99.9 %.
11. Elevation, position and snow are averaged over the grid: T, the five `trait_means`.
12. The averages leave out what is off the grid, over half at 07FD007: T, 46.4 % on it.
13. `log_area` is the whole basin: T, polygon areas summed again at all 11 (10DA001 22,246 km2, 4.347).
14. The bullet as the account of what a partial basin's traits leave out: F (1), it is silent on `glacier` and `lake_cover`.

### column.csv, the changed lines and the two they bear on
15. placed_by, three gauges among others: T.
16. elev, of the part on the averaging grid: T.
17. e_km, the same: T.
18. n_km, the same: T.
19. snowmelt_doy_50, the same: T.
20. swe_max, the same, with the cap: T.
21. glacier, share of the upstream area: F (1) where a basin leaves BC.
22. lake_cover, share of the upstream area: F (1), the same.
23. trait_status, own and other_line: T; no site has other_line now.
24. trait_status, partial, by either share, the grid stopping near border and coast: T at all 11; the lowest share at an `own` site is 0.984.
25. edge_screened, TRUE where the site could be tested: T, 251 gauges, each with 365 days or more and another such in its sub-drainage.
26. edge_screened, a day could be tested only with the day next to it and another gauge: T, by the code.
27. edge_screened, FALSE under 365 days: T, 48 of 48.
28. edge_screened, FALSE where no other such gauge: T, 09AA001, 10AC005, 10CD004, 10DA001.
29. edge_screened, FALSE at loggers: T, 50 of 50.

### research/temperature_test_data.md
30. The snap chooses by area alone: T.
31. It put three gauges on a neighbouring stream: T; swept again over all 323 placed sites, no fourth.
32. Sybil Creek 366 m off, Premier Creek's line under a metre: T, 366.2 and 0.4.
33. Two Forty-One Creek 455 m off, its own 3 m: T, 455.0 and 2.7.
34. 08MH028 on Cannery Channel, whose polygon is the river's: T.
35. `tds_by_hand` places all three, none a test gauge: T.
36. The build looks for the same thing at every gauge: T, two checks, and each of the three trips at least one.
37. The five averaged traits leave out what is off the grid: T; that only they are short is F (1).
38. The grid stops near the border and the coast: T.
39. 11 partial sites, as little as 46 %: T.

### NEWS.md
40. Water temperature at 303 gauges and 50 loggers: T.
41. Air at all but one: T, 352 sites with 8,766 days each; 08NHX18 has none.

### Comments
42. tds_by_hand, three gauges, 366 m, under a metre, 455 m, 3 m: T.
43. temp_dataset.R on `nearer`, another stream's line 30 m nearer draining half to twice as much: T, it is what the query does.
44. 08EE012 is at the mouth of its own creek and the creek it joins is nearer: T, Simpson Creek 96.1 m, Kathlyn Creek 26.9 m, and Simpson Creek steps down into Kathlyn Creek.
45. Nine of the eleven on or beside a lake or reservoir they are named for: T, Crest, Wokas, Upper Campbell, Buttle, Nadina, Coquitlam, Revelstoke, Duncan, Kalamalka; all on lake construction lines.
46. The Chilliwack, the atlas's Vedder there: T, 08MH001, 19.7 m, 0.98 of HYDAT's area.
47. Cedar Creek, whose nearest line is Blakeny Creek: T, 08MH166, 18.4 m, 26.59 against 26.45 km2; no other named stream within 1.5 km.
48. Each held against distance and area: T, all eleven within 0.98 to 1.02 of HYDAT's area.

### source rows
49. era5_land gives the daily mean air: T.
50. era5_land, read 2026-12-03: T.
51. era5_land_snow gives the snow behind two traits: T.
52. era5_land_snow, read 2026-10-14: T, the tracked inputs report's first build date with this snow grid, whose file key has not moved since.
53. Both rows' licence, credit and link: T, one helper, identical.
54. Ten rows, ids unique, and station.source names three of them: T.

### Code
55. tds_by_hand with 08NM240: right; the id, reach and stream agree with the database.
56. gauges_read() with a third name: right; all three are accepted by the snap, so its stop does not fire.
57. `on`, placed gauges only: right; none lacks a place.
58. `nearer`, types and joins: right; ids fit an integer, a line outside the main-flow tree drops out.
59. `nearer`, its edges: right; the one hit is 69 m nearer, no other placed gauge has a nearer line of a like area at any margin, and the datum step it leaves to PostGIS moves about a metre.
60. `nearer`, what it cannot see: a side channel (491 ha against the Fraser) and a line under 30 m nearer; the first is caught by the name check, and the sweep finds none of the second.
61. `plain()`, accents and punctuation: right.
62. `other`, unnamed streams skipped: right; the 11 such gauges are on their stream by distance and area.
63. `other`, a name held inside another stream's: no gauge's stream is anywhere but at the start of its name.
64. era5_land() helper and `read[["era5_land_snow"]]`: right; no source of that name gives sites.
65. n_partial: right, 11 in the README.

### Checks
66. Gauges placed by hand: can fail.
67. Nearer line of a like area: can fail; 08NM240 on its old reach and 08OA003 on its old reach both meet the query's terms.
68. Its one exception, 08EE012: right.
69. Stream name not in the gauge's: can fail; 08OA003 on Sybil Creek and 08MH028 on Cannery Channel both would.
70. Its eleven exceptions: right, each.
71. The dropped line on the hand-placed gauges' names: nothing lost, the new check covers the two named streams.

### Tests
72. The README fixture's trait_status: T, the right length.
73. n_partial expected as 1: T.

### Values at 08NM240 and what uses its reach
74. linear_feature_id 707348289: T.
75. reach_up_m 811.3: T.
76. reach_distance_m 2.7: T.
77. watershed_group_code OKAN: T.
78. placed_by checked: T.
79. The eight traits, its own reach's published row: T; they differ from 08NM241's.
80. log_area 0.746, 5.57 km2: T, HYDAT has 4.87.
81. trait_status own, traits_from reach: T.
82. lake_outlet FALSE, from the snap's first reach: T, no lake in the basin.
83. edge_screened TRUE, 369 days: T.
84. connected, yes to 08NM002, 08NM050, 08NM085, 08NM247: T, by a walk of my own.
85. same_group, TRUE at all four: T.
86. No two gauges share a reach now: T.

### Counts a fix moved
87. placed_by: area 276, checked 3 and 1, name 41, nearest 2: T.
88. own 312, partial 11, none 30: T.
89. The report's three lists (by hand, nearer, names): T, as the files and database give them.

### README sentences that say all, every, only, none or a count, over the population
90. 353 sites, 303 gauges, 50 loggers: T.
91. 209 test gauges, each left out in turn: T.
92. Water 2002 to 2025: T, 2002-04-30 to 2025-12-31.
93. Air every day 2002 to 2025: T.
94. Each table is one file, column.parquet says what every column holds: T, equal to the tracked csv.
95. blocked is every site with same_group true: T, remade from station on 83,424 rows.
96. leak-free adds yes and unknown: T, the values are yes, no, unknown.
97. Traits and air for almost every reach: T, as round 4 counted.
98. 28 scored loggers, 209 scored gauges: T.
99. Loggers' sites are not federal gauges: T, the nearest gauge to a scored logger is 5.9 km off.
100. A day needs 20 hours: T, lowest 20.
101. Readings below -1 or above 35 left out: T, lowest -1, highest 35.
102. 08LG048 reads 4.00 on all 586 days: T, and no other site reads one value.
103. flag marks two things: T, 63 and 586, none at a logger.
104. 08NG065, 55 days above 28 in summer 2013: T.
105. Gaps left as gaps: T, no site has a day twice.
106. 30 sites with no reach, a reason for each, no traits, connected unknown: T.
107. One gauge with no location: T.
108. Three test gauges moved: T.
109. Main flow and joining stretches only: T, 42,027 reaches of side-channel types.
110. 97 steps cross a gap, longest 162 km: T, 161,963 m.
111. 246 connectors, 171 reaches with no order: T.
112. 7 sites take a neighbour's air: T.
113. source.parquet lists them all: T, the snow traits' source included.

### Dictionary meanings that say so, over the population
114. lon empty at one gauge: T.
115. n_days, first_date, last_date: T, 353 sites.
116. placed_by area, the gauge's own area: T, all 276 within 10 % of HYDAT's.
117. not_placed, empty where it has a reach: T.
118. test, 209: T.
119. traits_from, empty with no reach: T.
120. air_cell, empty with no air: T.
121. regulated, empty at loggers and at gauges outside HYDAT: T, 50 and 3.
122. lake_outlet, empty at loggers and unplaced gauges: T, 74.
123. t_mean_c between t_min_c and t_max_c: T, every day.
124. status, provisional throughout: T.
125. edge_day, beside a gap of 3 or more: T, 63 of 63.
126. one_value, every day of its record: T.
127. downstream_id and downstream_method empty at an end: T, 27,097 each.
128. downstream_gap_m, where the step crosses a gap: T, 97.
129. edge_type, the codes: T, all 16 in the data are named.
130. stream_order empty where the atlas gives none: T.
131. test_leave_out.other_id, each other site: T, 352 a site.
132. connected, one upstream of the other: T, my walk agrees on 76,314 of 76,314 pairs.
133. test_season.pool and test_score.pool: T, 889 and 62.
134. holdout and candidate: T, own only with own, the other three in both holdouts.

### Other copies and the record
135. CLAUDE.md's paragraph and its published list: T, nothing a fix changed is stated there.
136. review-round4.md: T, a working record, with no path or host in it.
137. Two builds write the same bytes: NC here.

### Notes, not raised
- The heading "Some averages cover part of a basin" counts 08NL076 and 08NE074, whose averages cover all or 99.9 % of it; they are partial by the BC share. The dictionary says it right.
- Logger UBR_BUCKCRBELOWBESSEMER is named for a place below Bessemer Creek, and its reach ends 41 m further down, at that confluence, so its reach drains 55.7 km2 and the one below 58.1. It is the tracked placement table's, older than these fixes, and 4 % of area.

## Findings

- **[severity: bug]** inst/extdata/temp_dataset/column.csv:25 and :26 (`glacier`, `lake_cover`), with inst/extdata/temp_dataset/README.md:61 and research/temperature_test_data.md:42 — "Share of the upstream area under lakes and reservoirs" (and under glaciers) is false where a basin leaves BC. The Freshwater Atlas holds no lake, reservoir or glacier on the ground these basins have outside BC, and the recipe divides what it does draw by the whole basin. At the ten `partial` sites whose basins cross the border, the atlas's ground outside BC (1,647 km2 above 07FC001, 1,718 above 07FD007, 10,279 above 10DA001, 12,453 above 08NE049) holds 0.000 km2 of lake or reservoir and no glacier in the database. The case that settles it is 10DA001, the Petitot River: it flows out of Bistcho Lake in Alberta, 413 km2 by published figures, which lies in this basin and is not counted. The file says 1.32 % lake over 22,246 km2; with that one lake it is at least 3.2 %. Lakes upstream are what this trait is for in a temperature model. Round 4's fix wrote the partial-basin bullet and the "(of the part on the averaging grid)" notes for the five averages, and says `log_area` is the whole basin; leaving these two out tells a reader they are whole. All ten are training sites, none a test gauge, and the values are the published trait recipe's, so the fix here is the words: both shares count only what lies inside BC, over the area of the whole basin, so they read low at the sites that cross the border. Inside round 4's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
