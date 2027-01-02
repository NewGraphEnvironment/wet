## Checklist read

- code-check-python.md: in full (the longest lines cut at 600 characters). The diff holds no Python.
- code-check.md: the prose of the 14 H3s under "## Mechanisms" (table rows and evidence blocks skipped). The 25 other headings: not read, index line only.
- code-check-r.md: the rules (evidence blocks skipped, lines cut at 700 characters) of "A database driver's value is not a base R type — and it fails twice", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "`paste()` with a zero-length argument returns length ONE, not zero" (its opening). The rest, more than 100: not read, index line only.
- code-check-spatial.md: the same way, "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "A coordinate stored as an attribute can disagree with the geometry it describes", "A name is not a key: `GNIS_NAME` matches features all over BC", "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre", "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions". The rest, about 95: not read, index line only.
- code-check-shell.md: no section. The diff has no shell.
- index, diff and changed files read from file

## Enumeration

98 items, built hunk by hunk from the diff since round 3: README 13, column.csv 10, source rows 9, research page 11, comments and headers 4, code 10, check lines 6, tests 2, planning record 2, values of columns a fix moved 21, other copies of a changed fact 10.
85 true, 12 false (9 raised in findings 1 to 4, 3 minor), 1 not checkable. T = true, F (n) = finding n, NC = not checkable here.

### README.md
1. Traits and air are published for almost every reach of the network: T, 2,941 of 4,510,368 without traits, 822 without air.
2. The loggers are at sites that are not federal gauges: T, kind is logger at all 28.
3. The baseline's scores can be worked out from the files alone: T, worked out again here, all 14 as reported.
4. They were made with air2stream, a water-from-air model: T.
5. `own` shows what that kind of model reaches where there is a record: T, 97.5 and 90.3.
6. Only days beside a gap of 3 or more missing days were tested: T, `wet_fill_gap` is 3.
7. And only where another gauge of the sub-drainage could be compared: T as a limit.
8. Two gauges were placed by hand: T, `placed_by` is checked at two gauges.
9. Both are on the reach of their own stream: T, Fraser River 701650957 (633.6 m, the nearest Fraser reach) and Premier Creek 59137319 (0.4 m).
10. Matching by area had put each on a neighbour: T for these two; a third is still there (1).
11. `lake_outlet`, drained mostly through a large lake close by, below it or in it: T, share 0.5 or more, 3 km, 100 ha.
12. The network is read through Simon Norris's `fwapg`: T.
13. What is added here now names the steps and the upstream areas: T.

### column.csv
14. placed_by, "at two gauges among others": T, two gauges and one logger.
15. test_group, the nearest HYDAT station for a logger: T, `tbl_fold(nearest_hydat)`.
16. swe_max, each cell capped at 3,000 mm: T, the inputs report says so.
17. edge_screened, "TRUE where the days beside a gap were compared": F (3).
18. lake_outlet, gauges in such a lake among them: T.
19. water_daily.flag, a gap of 3 or more missing days: T.
20. air_daily.date, fixed UTC-8, and UTC-7 for the water day at some gauges in the east: T, 27 gauges, all east of 123 W.
21. length_m, the line's length: T.
22. candidate, one model and four sources of its settings: T; `mean` differs from site to site as it should.
23. source.read_date, read or loaded: T as a definition; one row breaks it (4).

### source.parquet
24. hydat, what: T, both gauges have a name and a place and no regulation flag.
25. era5_land, what, with the two snow traits: T.
26. era5_land, read_date, now that the row covers the snow traits: F (4).
27. fwa, what, with five traits: T.
28. fwa, read_date 2026-04-22: T, the stream table's file was last written that day.
29. fwapg, what: T.
30. fwapg, credit and link now fit what the row says: T.
31. fwapg, read_date: T, as 28.
32. new_graph, what: T.

### research/temperature_test_data.md
33. One gauge has no air: T.
34. Published for almost all other reaches: T.
35. Every sentence and meaning was checked against the files: T, rounds 3 and 4.
36. The snap chooses by drainage area alone: T, `wet_snap_pick()`.
37. It put two gauges on a neighbouring stream: F (1), three.
38. Sybil Creek is 363 m off, Premier Creek's line 3 m off: F (minor, in 1), 366.2 m and 0.4 m, by the file's datum step and by PostGIS's own.
39. 08MH028 was on Cannery Channel, whose polygon is the river's: T, the trait area there was the river's.
40. `tds_by_hand` places both, neither is a test gauge: T.
41. `length_metre` wrong at two reaches, 261,255 for 410 m and 137 for 219 m: T.
42. Every other reach agrees within 1 m: T, all 4,510,366, within 0.1 m.
43. Connectors' area far too low: T, unchanged since round 3.

### Comments and headers
44. tds_edge_screened(), "could be screened at all": T.
45. tds_by_hand: T but for the two distances, F (minor, in 1).
46. temp_dataset.R, the two lengths wrong by 261 km and 82 m: T.
47. temp_dataset_check_lib.R, each line says pass or FAIL: T.

### Code
48. tds_edge_screened(): right; a logger never counts, a pool of one is FALSE, an empty `fitted` gives FALSE.
49. gauges_read(), the hand reach over the snap's: right; types stay numeric, and refused gauges stay unplaced.
50. Its `stopifnot()`: right; a gauge named by hand and refused by the snap stops the build.
51. placed_by: right.
52. tds_by_hand's reaches: right for the two it holds; 08NM240 is missing (1).
53. length from ST_Length, 2D, 3 decimals: right, no NA.
54. reach_up_m by the same length: right, never over the reach's length.
55. looked_sql: right, no id twice, written in full.
56. looked_lines: right; a missing line gives an empty geometry and a FAIL.
57. lines with gnis_name: right; an NA name gives FAIL, not a pass.

### Check lines
58. Length against sf: can fail, and would at both reaches with the atlas's own column.
59. No reach whose traits are another stream's: can fail.
60. Gauges placed by hand: can fail.
61. The stream is the one in the gauge's name: can fail, but reads only the two hand-placed gauges, so 08NM240 passes (1).
62. 365 days or more against the fill's count: can fail, 255 and 255.
63. edge_screened where another is in the sub-drainage: can fail; it holds the rule, not the dictionary's words (3).

### Tests
64. edge_screened at a short gauge, a lone gauge and two loggers: T, each arm is reached.
65. trait_status dropped from the README's names: T, the README no longer uses it.

### Planning record
66. progress.md on round 3 and the trial build: T.
67. review-round3.md: T, a working record.

### Columns a fix moved, as written in the trial files
68. station.linear_feature_id: F (1) at 08NM240; the two moved rows are right.
69. reach_up_m: T.
70. reach_distance_m: T.
71. watershed_group_code: T, LFRA and GRAI.
72. elev: F (2) at the 11 `partial` sites.
73. e_km: F (2), the same.
74. n_km: F (2), the same.
75. snowmelt_doy_50: F (2), the same.
76. swe_max: F (2), the same.
77. log_area: T, 5.366 and -0.213; the whole basin, at the `partial` sites too.
78. glacier: T.
79. lake_cover: T.
80. traits_from: T, both reach.
81. trait_status: T for 08MH028, now own. 08OA003 is partial, and the meaning is wrong there (2).
82. lake_outlet at the two, still from the snap's first reach: T, FALSE is right at both.
83. edge_screened: T by the rule, 251 TRUE.
84. placed_by: T, area 277, checked 2 and 1, name 41, nearest 2.
85. length_m: T.
86. test_leave_out.connected: T at the two; 08OA003 has no connected site.
87. Pairs told one way only: T, none now, where 08MH028 had made 114.
88. column.parquet is the tracked csv: T.

### Other copies of a changed fact
89. NEWS.md, air at 303 gauges: F (minor), 302; round 3 said so too.
90. NEWS.md, the rest: T once uploaded.
91. CLAUDE.md's paragraph: T, nothing a fix changed is stated there.
92. CLAUDE.md's "Published by wet": T once uploaded.
93. research/README.md's row: T.
94. research page, connected told two ways, the report lists the one-way pairs: T, it lists none.
95. station_snap.md, 08MH028's river 630 to 780 m away: T, 633.6.
96. column.csv trait_status, other_line: T, a value no site has now.
97. The header of temp_dataset.R: T.
98. Two builds write the same bytes: NC.

### The README as a stranger would read it
With only the zip, every file the README names is there, the two joins work, the leave-out rule gives the two holdouts, and the baseline's 14 scores come out as reported. The counts it fills in (97, 162 km, 246, 171, 7, 30) are the files'. Nothing else in it is wrong.

## Findings

1. **[severity: bug]** scripts/temp_dataset_lib.R:308 (`tds_by_hand`), with research/temperature_test_data.md:41 and scripts/temp_dataset_check_lib.R:186 — a third gauge is still on a neighbouring stream: 08NM240, Two Forty Creek near Penticton. It lies 2.7 m from reach 707348289 (stream 356554628, 5.57 km2) and is published on reach 707348241 (stream 356569726), 455.0 m away. That is Two Forty-One Creek: gauge 08NM241, a test gauge, lies 3.3 m from it. HYDAT gives 08NM240 4.87 km2, so its own creek is 14 % over and refused by the snap's 10 % rule, and the next creek over, at 5.35 km2, is taken. The file gives two gauges on two creeks one reach and the same eight traits, and nothing marks it (`placed_by` area, `trait_status` own). The research page's "put two gauges on a neighbouring stream" is wrong. The fix's name check reads only the two gauges already placed by hand, and both creeks are unnamed in the atlas, which is why round 3's name comparison missed it. I swept all 279 placed gauges for a nearer line of another stream (19 have one at least 30 m nearer): this is the only misplaced one; the rest are on their river, lake, reservoir or named creek. The holdout is not harmed: all five scored sites connected to it share its group. The same sentence and the comment above `tds_by_hand` give Premier Creek's line as 3 m off and Sybil Creek as 363 m; the file and the database say 0.4 m and 366.2 m. Inside round 3's fix.
   - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** inst/extdata/temp_dataset/column.csv:19 to :23 (`elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max`) and :28 (`trait_status`) — at the 11 `partial` sites these are not means over "the land upstream". The published trait recipe takes the five means only over the part of the basin on its analysis grid, which stops at the BC border, while `log_area` is the whole basin. At 07FD007 46 % of the basin is on the grid, at 10DA001 58 %, at 08MH056 71 %. Nothing in the files says so. And "partial (under 95 % of the basin inside BC)" is false at 08OA003, Premier Creek, whose 0.6 km2 basin is on Haida Gwaii, far from any border: its shares (0.94 and 0.91) are low because the grid stops short at the coast. All 11 are training sites, none a test gauge. A modeller who takes `elev` from a full elevation model for these basins gets another number, and would read Premier Creek as crossing a border. The dictionary line stood before round 3; the hand-placed row it misdescribes is round 3's.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** inst/extdata/temp_dataset/column.csv:29 (`edge_screened`) — "TRUE where the days beside a gap of 3 or more missing days were compared with other gauges" claims every such day. Counted from the files at the 251 TRUE gauges, 1,982 of the 2,452 days beside a gap were compared. 418 could not be, because the day next to them is missing too, and 52 because no other gauge has both days. 75 of the 167 TRUE gauges that have a gap hold at least one such day (08HB034: 13 of 34 compared). The column says which gauges could be screened, as the code's own comment puts it, not that their days were. Inside round 3's fix; `flag`'s meaning warns that an empty flag is not a test, which softens it.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** scripts/temp_dataset_lib.R:341, the source row `era5_land` in `tds_sources()` — round 3's fix added the traits `snowmelt_doy_50` and `swe_max` to what the row gives and left its `read_date` at 2026-12-03, the day the air was read. The snow layers were read for the province run by 2026-11-13: the tracked inputs report that lists them (cd's build of 2026-10-10) was last committed that day, and the published traits rest on that run. The one date is wrong for two of the three things the row now lists.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A proxy is not the property"
