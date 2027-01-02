## Checklist read

- code-check-python.md: in full (Part B holds no Python).
- code-check.md: the prose of the 14 H3s under "## Mechanisms" (table rows skipped). The 27 or so other headings: index line only.
- code-check-r.md: "A database driver's value is not a base R type — and it fails twice", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "A CTE used once can re-run for every outer row", "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS", "`on.exit()` at a script's top level never fires" (long lines cut at 700 characters). The rest: index line only.
- code-check-spatial.md: "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "FWA `upstream_route_measure` misses the next segment's start", "A coordinate stored as an attribute can disagree with the geometry it describes", "A name is not a key: `GNIS_NAME` matches features all over BC", "sf and terra can link different GDALs, so a probe through one says nothing about the other" (long lines cut at 900 characters). The rest: index line only.
- code-check-shell.md: no section; Part B has no shell. Index lines read.
- index, diff and changed files read from file

## Enumeration

236 items: README 79, column 82, source 15 (9 rows, 6 fields), research page 24, CLAUDE.md 11, NEWS.md 3, script headers 22.
T = true, F = false, NC = not checkable here. "F (n)" points to finding n; "F (minor)" is not raised as a finding.

### README.md as built
1. Title: T.
2. Daily water and air temperature at 353 sites, the network, a test: T for water; air at 352 (said in R52).
3. 303 sites are federal hydrometric gauges: T, 303, all in WSC number form.
4. 50 loggers in the Nechako and Upper Bulkley, on creeks, rivers and lakes: T (32 and 18; one, UBR_MORICERIVERATWALCOTT, is on the Morice).
5. The test asks one question: T.
6. At 209 gauges, each left out in turn with the sites near it: T (209 ids in `test_season`).
7. This version never changes, so a score can say which data: T by design (PUBLISH refuses a live version).
8. New stations come as a new version with the same test: NC, intent.
9. Each table is one parquet file: T, 9.
10. `column.parquet` says what every column holds: T, 82 rows, identical to the tracked csv.
11. Row `station`: T.
12. Row `water_daily`, 2002 to 2025: T, 2002-04-30 to 2025-12-31.
13. Row `air_daily`, every day 2002 to 2025: T, 352 x 8,766 rows.
14. Row `network`: T.
15. Row `test_season`: T, 951.
16. Row `test_leave_out`: T, 83,424.
17. Row `test_score`: T, 6,657.
18. Row `source`: T.
19. Row `column`: T.
20. `linear_feature_id` is the Atlas's number for a reach: T.
21. It joins `station` to `network`: T, 323 of 323.
22. The same eight traits and daily air are published for every reach in the province: F (5).
23. wet reads them with the two functions: T.
24. Step 1, leave out the site and those named; two ways: T.
25. blocked = `same_group` true: T, holds on every row.
26. leak-free = those and `connected` yes or unknown: T, values are yes, no, unknown.
27. Step 2, fit to the rest, any site: T, a rule.
28. Step 3, predict daily water, then degree days: T.
29. Step 4, size of the miss, averaged over years: T, gives the reported baseline.
30. Score is the mean over sites, degree days, lower is better: T.
31. 209 gauges and 28 loggers scored apart: T.
32. The gauges are the test: T.
33. The loggers are a second look, at streams outside the gauge network: F (1).
34. `km` is for information, decides nothing: T, no rule reads it.
35. Degree days from gsdd 0.3.0.9007, 1 March to 30 November, gaps of one or two days by a straight line: T. The longest gap in the 951 seasons is 2 days; none at either end.
36. The code block: T. The pin exists and is that version; run as written on 40 seeded seasons, largest difference 0.
37. `test_score` lets its scores be worked out from the files alone: T.
38. `own` is fitted to the site's own record, not a prediction of an unseen stream: T.
39. Federal temperatures are provisional: T as wet labels them; the archive's codes 1 and 4 are undocumented.
40. ECCC does not check them to the standard of its levels and flows: NC, no source in the repo says it.
41. Readings below -1 or above 35 left out: T, lowest -1, highest 35.
42. A day needs 20 hours: T, `n_hours` is 20 to 24.
43. Loggers have three more rules: T.
44. `flag` marks two things, edge days and 08LG048, 4.00 on all 586 days: T, 63 and 586; lowest and highest also 4.
45. They stay as read, because the test reads them that way: T as to values; 08LG048 is not scored, and none of the 63 falls in a scored season.
46. Leave them out if you like: T, advice.
47. Only the days beside a gap were tested, not at gauges under 365 days or loggers: F (3).
48. Longer spells in the air remain; 08NG065 has 55 days in summer 2013 above 28: T, 55, 2013-06-29 to 09-18.
49. Gaps left as gaps; no day filled in: T.
50. 30 sites have no reach, `not_placed` says why: T, 30 and 30.
51. They have no traits; `connected` is unknown: T.
52. 08NHX18 has no location, so no air: T, the one NA in `lon`, `lat`, `air_cell`.
53. Three test gauges moved to the river's own reach: T.
54. Their traits are those the baseline was scored on: T.
55. One gauge is not on its river's reach, 08MH028 (and its heading): F (2).
56. 08MH028 is on the reach of a small stream that joins the Fraser there: T in substance, Cannery Channel, edge type 1350, 491 ha.
57. Its traits are the Fraser's, `trait_status` other_line: T, log_area 5.366.
58. Some sites are on lakes or below them: T.
59. `lake_outlet` marks gauges just below a large lake: F (4).
60. The network is main flow and the side channels that keep a tributary joined: T. Of 42,027 reaches of types 1100, 1150, 1300, 1350 and 2300, one has nothing flowing in.
61. Other side channels are not in it: T.
62. `edge_type` tells them apart: T.
63. 97 steps cross a gap, the longest 162 km: T, 161,963 m.
64. `downstream_gap_m` gives each: T, 97 values, 5.2 m and up. Steps marked `node` do touch: 0 of 43,881 sampled apart.
65. 246 reaches are connectors (6010): T.
66. For a stream that leaves a watershed group and comes back: T, the atlas's code table.
67. The land crossed is added at the next reach, so the area can be far too low: T, 56 of 246 under half the next reach's.
68. 171 reaches have no stream order in the Atlas: T, all 0 in the database.
69. Air from the nearest cell with data at 7 sites: T.
70. Each record keeps its source's terms: T.
71. `source.parquet` lists them all with the credit each asks for: F (10, 12).
72. Gauges: terms: T as the source row has them; the page itself not read.
73. Nechako loggers, CC BY 4.0: T, the registry's.
74. Upper Bulkley loggers, PDDL: T, the registry's.
75. Air, CC BY 4.0 and the Copernicus sentence: T.
76. Network: Freshwater Atlas through Simon Norris's `fwapg`: T for the lines, not for the steps down and areas (10).
77. What is added here, CC BY 4.0: T.
78. Citation line: T, matches the title.
79. Please credit the sources: T, a request.

### column.parquet (type, unit and meaning)
1. station.id: T; a logger's holder's code is stored in capitals with its hyphens dropped (`buck-cr-above-bridge-1`).
2. name: T, 1 empty.
3. kind: T, gauge 303, logger 50.
4. source: T, eccc, nhg, ubr.
5. lon: T, -133.7 to -114.8, 1 empty.
6. lat: T, 48.6 to 60.0, 1 empty.
7. first_date: T; never empty.
8. last_date: T.
9. n_days: T, 19 to 6,393.
10. linear_feature_id: T, 30 empty.
11. reach_up_m: T, never over the reach's length.
12. reach_distance_m: T, 0.1 to 958.9.
13. watershed_group_code: T.
14. placed_by: T, area 279, name 41, nearest 2, checked 1.
15. not_placed: T, 30 filled.
16. test_group: F (8).
17. test: T, 209.
18. elev: T, 90 to 2,128 m.
19. e_km: T.
20. n_km: T.
21. snowmelt_doy_50: T, 79 to 184.
22. swe_max: F (7).
23. log_area: T, within 2 % of the network's area at all but 08MH028.
24. glacier: T, 0 to 0.63.
25. lake_cover: T, 0 to 0.11.
26. traits_from: T, test 209, reach 114, empty 30.
27. trait_status: T as the published share reads; own 311, partial 11, other_line 1; no_value and no_watershed never occur. 08OA003, on Haida Gwaii, reads partial at a share of 0.899.
28. edge_screened: F (3).
29. air_cell: T, own 345, neighbour 7, 1 empty.
30. regulated: T, natural 191, regulated 98, unflagged 11, 53 empty.
31. lake_outlet: T, TRUE 41, FALSE 238, 74 empty; also TRUE at gauges in the lake (4).
32. water_daily.id: T.
33. date: T, local standard time.
34. t_mean_c: T, always between t_min_c and t_max_c.
35. t_min_c: T, lowest -1.
36. t_max_c: T, highest 35.
37. n_hours: T.
38. status: T, one value.
39. flag: T, edge_day 63, one_value 586.
40. air_daily.id: T.
41. date: F (13).
42. t_air_c: T.
43. network.linear_feature_id: T, unique.
44. downstream_id: T, 27,097 empty.
45. downstream_method: T, node 4,483,174, junction 93, line 4.
46. downstream_gap_m: T.
47. length_m: F at 2 reaches (9).
48. upstream_area_ha: T, never falls at a shared point or across a gap; the connectors' exception is stated.
49. stream_order: T, 1 to 10, 171 empty.
50. edge_type: T, all 16 codes in the data are covered and agree with the atlas's table.
51. watershed_group_code: T, 246.
52. blue_line_key: T.
53. downstream_route_measure: T.
54. end_id: T, 27,097 ends.
55. test_season.id: T.
56. year: T, 2005 to 2025.
57. pool: T, gauge 889, logger 62.
58. gsdd_obs: T, 590 to 4,476.
59. test_leave_out.id: T.
60. other_id: T, 352 a site.
61. same_group: T.
62. connected: T.
63. km: T, 237 empty, all against 08NHX18.
64. test_score.id: T.
65. year: T.
66. pool: T.
67. holdout: T, own 951, blocked and leakfree 2,853 each.
68. candidate: F (6).
69. gsdd_pred: T.
70. rmse_c: T, 0.23 to 7.79, by the code that made it.
71. bias_c: T, by the code.
72. source.source_id: T.
73. what: T.
74. licence: T.
75. credit: T.
76. url: T.
77. read_date: F for the row fwa (11).
78. column.table: T.
79. column.column: T.
80. column.type: T, the files' own types.
81. column.unit: T.
82. column.meaning: T.

### source.parquet
1. eccc: T (303; the read date is the pinned read's).
2. nhg: T, 32.
3. ubr: T, 18.
4. hydat: T but for three gauges outside the release; two of those take name and place from tidyhydat's station list (12).
5. era5_land: F as to what it gives (12).
6. fwa: F, read_date (11) and what (12).
7. fwapg: F, what, credit and url (10).
8. glo90: T.
9. new_graph: T.
10. Field source_id: T, nine, unique.
11. Field what: F at era5_land, fwa and fwapg.
12. Field licence: T, as the registries and rows state.
13. Field credit: F at fwapg.
14. Field url: F at fwapg.
15. Field read_date: F at fwa.

### research/temperature_test_data.md
1. Verified, Issues, Produced by: T; the tracked report is not committed yet.
2. Daily water and air at every station and logger: F (minor), one gauge has no air.
3. One parquet file a table, README, manifest, one zip: T.
4. Columns described in the csv, shipped as `column.parquet`; README's source beside it: T.
5. Counts, sizes and checks are in the report: T (trial report).
6. A published version never changes: T, the code refuses.
7. The other trees are overwritten in place; this one is not: T.
8. A correction, later read or new source is the next version: T, rule.
9. PUBLISH refuses a live manifest and puts it last, after every file is read back: T, `tds_upload()`.
10. Version 1 is the read the baseline was scored on (date, frame, scores, HYDAT): T.
11. Check 8 works the baseline out from the files: T, eighth in the list.
12. 209 gauges on 889 seasons, 28 loggers on 62: T.
13. blocked, leakfree and own: T.
14. The leave-out table covers every site; 237 rows against 352 others: T.
15. Connected told two ways, either says yes; the report lists the one-way pairs: T, 114 and 0.
16. No reach is unknown to all and left out: T.
17. The test moves to later versions unchanged: NC, intent.
18. Adding a source (the functions, what stops): T.
19. A test adds a third source and nothing else changes: T.
20. Side channels, but for the joined stretches: T.
21. Filled gaps are not in it: T.
22. No dataset ID by scenario; `wet_catalog()` does not read it: T.
23. Traits and air for the other reaches are published already: F (minor), as README 22 (5).
24. What a rebuild needs, and a fault for each of ten checks: T.

### CLAUDE.md, this branch's paragraph and its "Published by wet" line
1. BUILD default, PUBLISH under a committed report, refused on changed code: T.
2. What it writes and where: T.
3. A published version never changes: T.
4. Version 1 rests on caches, never the archive: T.
5. What the lib holds: T.
6. Ten checks: T.
7. They share no derivation with the lib: T for the lib; the degree-day check uses the baseline's own function and one line, labelled so, the build's own read.
8. A fault for each, each must stop: T.
9. Two builds write the same bytes: NC here.
10. None of its files is in another record's code list: T, a search finds them only in the discharge publish's list of files it ignores.
11. Published at the bucket address, never overwritten: T once uploaded; not yet live.

### NEWS.md
1. One download with water and air at 303 gauges and 50 loggers, the network and the test: F (minor), air at 302 gauges.
2. Published as one zip and its tables; never changes: T once uploaded.
3. No function changed: T, no file under `R/` in the diff.

### Header comments of the three scripts
1. temp_dataset.R, what it is and the three ways to run: T.
2. BUILD writes, checks, reports, then moves only on a pass: T.
3. Whatever stops the run, `v1/` holds no build: T, emptied first and filled by the last step.
4. Two builds, same bytes: NC here.
5. What version 1 rests on: T.
6. What else it needs, loggers never fetched: T.
7. WET_WORKERS, 4: T.
8. PUBLISH refuses unless: T.
9. Uploads, reads back, then the manifest: T.
10. Needs a policy change: T.
11. temp_dataset_lib.R, only defines, and what it calls: T.
12. The check lib calls nothing here: T.
13. "A source is a list": T.
14. `tds_gather()`, what stops it: T.
15. `tds_ends()`, log2 rounds and a loop stops it: T.
16. `tds_connected()`, two ways: T.
17. `tds_one_value()` and `tds_flags()`: T.
18. "a gauge with a fit, which takes 365 days" is "screened at all": F (3).
19. temp_dataset_check_lib.R, `ref` did not pass through the code that made the files: T but for the `fresh` days, labelled so.
20. It calls nothing of the lib: T.
21. Each line ends in "pass" or "FAIL": F (minor), a failed set ends "FAIL, expected ..."; callers search for FAIL.
22. One fault in a copy for each check: T.

Part B's code was read line by line: the gap query and its sf check, `air_cell` and its check, the repeated-day line, the batched degree days, `tds_one_value()`, the flag checks and the README counts. No fault in what they compute. An `NA` from a line sf does not hold comes out as FAIL (probed).

## Findings

1. **[severity: bug]** inst/extdata/temp_dataset/README.md:38 — "The loggers are a second look, at streams outside the gauge network" is false. Of the 28 scored loggers, 10 are on a river that also holds test gauges (same `blue_line_key`): three on the Nechako, two on the Bulkley, two on Buck Creek, and one each on the Stellako, the Nadina and the Stuart. In `test_leave_out`, all 28 are `connected` = `yes` to at least one test gauge. A reader would take the logger score as a test on streams no gauge touches.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** inst/extdata/temp_dataset/README.md:60, with scripts/temp_dataset_check_lib.R:178 — "One gauge is not on its river's reach" is false: there are two. 08OA003, Premier Creek near Daajing Giids, lies within 4 m of the atlas's Premier Creek line (59137319, 61.2 ha) but is placed on Sybil Creek (59137407, 55.5 ha), 366.2 m away. Its reach, all eight traits and its `connected` values are another creek's, and it has 3,844 days that a modeller is invited to train on. `placed_by` reads `area` and `trait_status` reads `partial`, so nothing in the files says so. The check that backs the sentence reads only `trait_status == "other_line"`, which comes from the lookup of the reach already chosen, so it cannot see a gauge put on a neighbouring creek. I compared every placed gauge's name with its reach's stream name and the named streams within 1.5 km: this and 08MH028 are the only real cases (08MH001, Chilliwack on the Vedder, is one river with two names). Round 2 changed this area (the 08MH028 bullet).
   - **Rule:** code-check.md "Verification that reads its own output" ; code-check-spatial.md "A relation between FWA watershed codes is not a place"

3. **[severity: bug]** inst/extdata/temp_dataset/README.md:56 and inst/extdata/temp_dataset/column.csv:29 (`edge_screened`); scripts/temp_dataset_lib.R `tds_edge_screened()` — "TRUE where days beside a gap were tested for a sensor out of the water" is false in two ways. (a) At 09AA001 (4,932 days), 10AC005 (2,737), 10CD004 (489) and 10DA001 (3,664) it is TRUE, and no day was or could be tested: each is the only fitted gauge of its three-character pool, and the screen keeps every day with no peer (`n_peers > 0` in `wet_fill_flags()`). (b) The screen takes a gap as 3 or more missing days (`wet_fill_gap`). The 255 gauges marked TRUE have 2,383 gaps of 1 or 2 days, whose edges were never tested, against 1,244 longer ones. README:56 says "Only the days beside a gap were tested" with the same two holes. Round 2 wrote this bullet.
   - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: bug]** inst/extdata/temp_dataset/README.md:61 — "`lake_outlet` marks gauges just below a large lake" is false at 11 of the 41 it marks, which are in the lake or reservoir: 07EF002 Williston, 08FA007 Owikeno, 08HA009 Cowichan, 08HD025 Wokas, 08HD031 Upper Campbell, 08HD033 Buttle, 08JB007 Nadina, 08MH149 Coquitlam forebay, 08ND026 Revelstoke Reservoir, 08NH127 Duncan Reservoir, 08NM143 Kalamalka. A reader using the flag to tell outlets from lake sites mixes them. The dictionary's wording (a lake within 3 km upstream drains most of the basin) is right.
   - **Rule:** code-check.md "A proxy is not the property"

5. **[severity: bug]** inst/extdata/temp_dataset/README.md:25 — "The same eight traits, and daily air temperature, are published for every reach in the province" is false. The tracked trait report counts 369,217 of the province's 4,907,441 reaches with no traits (`no_watershed`), 2,941 of them in this network. The tracked air report counts 964 with no air, 822 of them in this network. Someone predicting for every reach of `network` meets reaches with no predictors after being told there are none. research/temperature_test_data.md says the same.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: bug]** inst/extdata/temp_dataset/column.csv:69 (`candidate`) — the meanings describe averages of temperature, and the values are not that. "mean (the average of the training gauges)" reads as the gauges' average degree days, which would be one number for all sites of a held-out group in a year. In the data, blocked `mean` in 2022 for group 08HB is 2,956, 2,918, 3,169, 3,255 and 2,956. What is averaged, regressed on the traits or taken from the five most alike gauges is the parameters of an air-to-water model (air2stream), which is then run on the site's own air. Neither the dictionary nor the README names that model, so a reader who tries to reproduce a candidate, or quotes "the average of the gauges misses by 413", is wrong.
   - **Rule:** code-check.md "A proxy is not the property"

7. **[severity: bug]** inst/extdata/temp_dataset/column.csv:23 (`swe_max`) — "Mean yearly peak of snow water equivalent upstream, 1981-2010" leaves out that each ERA5-Land cell is capped at 3,000 mm before the average (`wet_snow_normals()`, `cap = c(swe_max = 3000)`; the tracked inputs report says 584 cells were capped). Uncapped glacier cells run from 5,000 to 10,000 mm, so in heavily glaciered basins the column is a capped index and not the mean peak. The site most likely affected is test gauge 08ME023 (63 % glacier, 2,685 mm). A user who makes the trait from ERA5-Land for another reach gets values on another scale. The catchment tree's own notes state the cap; this file does not.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

8. **[severity: bug]** inst/extdata/temp_dataset/column.csv:17 (`test_group`) — for a logger, "the first four characters ... of the number of the gauge nearest a logger" is false at 17 of 50 by the sites in `station`, where "gauge" means the 303. The group comes from the nearest station in HYDAT, which may hold no water temperature and is not in the download. Examples: NHG_01FW005 is 08KE and its nearest gauge here is 08JC002; UBR_FOXYCR is 08EE and its nearest is 08JB013. Anyone who checks the groups, or adds a logger by the stated rule, gets other groups and another test.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

9. **[severity: bug]** inst/extdata/temp_dataset/column.csv:48 (`length_m`) and scripts/temp_dataset.R, the network query — "Length of the reach" is wrong at two reaches, because the atlas's `length_metre` is published without being held to the line. Reach 868144444 (Beaver River, a connector) reads 261,254.9 m; its line is 409.8 m, and its stream's own measures (52,636.7 to 53,046.5) agree with the line. Reach 831802657 reads 137.0 m for a line of 218.6 m. All 4,510,366 others agree within 1 m. Any model using distance along the stream is 261 km out across the first. The check compares the column with the same database column, so it cannot see this. Round 2 named this reach for its area, not its length.
   - **Rule:** code-check.md "Verification that reads its own output" ; code-check-spatial.md "A coordinate stored as an attribute can disagree with the geometry it describes"

10. **[severity: bug]** scripts/temp_dataset_lib.R:340 (source row `fwapg`), and README.md:76 — "The software the network's steps down and upstream areas are worked out with" credits and links `smnorris/fwapg`, which does not hold that software: its `main` has no main-flow tree file. The tree, its steps down and its areas are made by `extras/mainflow_tree` on the `newgraph` branch of the public fork NewGraphEnvironment/fwapg. A reader who follows the link cannot find how `downstream_id` or `upstream_area_ha` was made, and Simon Norris is credited with work that is not his.
    - **Rule:** none

11. **[severity: fragile]** scripts/temp_dataset_lib.R:337 (source row `fwa`) — `read_date` is "The day it was read" and reads 2027-01-01, the day the build queried its local database. The stream table in that database was last written on 2026-04-22, so the atlas is that day's or older. Someone comparing the network with the atlas of January 2027 would look for changes in the wrong span. Round 2 corrected `hydat` and `glo90` for this same reason and left this row.
    - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A proxy is not the property"

12. **[severity: fragile]** scripts/temp_dataset_lib.R:328, :331 and :337 (source rows `hydat`, `era5_land`, `fwa`) — `what` ("What it gives") is incomplete, while README.md says the table lists them all. `era5_land` reads "Daily mean air temperature" only, but the traits `snowmelt_doy_50` and `swe_max` are made from ERA5-Land snow; `glo90` has a row of its own for the trait `elev`, so a reader concludes the snow traits come from nowhere named. `fwa` says "The stream network", and also gives the glacier and lake cover traits. `hydat` says it gives the gauges' names and locations, but 07FA008 and 08FB012 are not in that release, and theirs come from tidyhydat's station list. Someone passing on only the traits would drop a credit they owe.
    - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

13. **[severity: fragile]** inst/extdata/temp_dataset/column.csv:42 (`air_daily.date`) — "The day, in local time" is not the day the air was averaged over at every site. The cube's day is fixed at UTC-8 for the whole province, while `water_daily.date` is each site's own standard time, which is UTC-7 at 27 of the gauges. There the air day and the water day of one date are an hour apart, and the two tables' wording says they are the same kind of day.
    - **Rule:** code-check.md "A proxy is not the property"
