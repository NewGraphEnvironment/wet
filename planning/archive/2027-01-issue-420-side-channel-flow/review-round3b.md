# Code-check round 3, the code, by enumeration, at d9dd1a80 (#420)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 headings under Mechanisms, tables and evidence blocks skipped; the 25 headings after them not read.
- `code-check-r.md`: read "`on.exit()` at a script's top level never fires"; "A database driver's value is not a base R type — and it fails twice"; "RPostgres can commit nothing and still return TRUE"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA"; "`data.frame()` recycles a scalar against a zero-length column"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A CTE used once can re-run for every outer row"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "A range total taken as the difference of two large running totals loses the small ranges"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`normalizePath()` renames through a symlink and returns a missing path as it was"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Numeric routines that err at their edge, and `round()`". 20 headings; 125 not read.
- `code-check-spatial.md`: read "A point on a polygon edge can test outside on arm64 and inside on amd64"; "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence"; "FWA `upstream_route_measure` misses the next segment's start"; "FWA main flow is not edge type 1000 alone"; "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place". 6 headings; 97 not read.
- `code-check-shell.md`: no section read (the diff adds no shell); 81 not read.
- index, diff and changed files read from file

## Mechanism

Two lie behind what rounds 1 and 2 found in the code.

**M1. The code counts what it holds (a row, a column, anything above 0, a missing value) and the label names what that stands for.** Two zeros counted as an agreement, two columns of one width counted as two estimates, "one segment above" for any `above > 0`. Every place it reaches:

| place | what is counted | what the label says | verdict |
|---|---|---|---|
| `scf_against()` | two exact zeros apart; the 0.00001 m3/s floor inside "within 1 %" | within 1 % | right: 9 of the 722 side channels are there by the floor alone, no zero among them |
| `scf_class()` | as above | as above | right |
| `scf_spread(of =)` and `combos` | a width once | estimates | right: both give 39,632 |
| `scf_enters()`, the 792 | segments above, any number | only passed on, and where two join | right |
| `over_in()`, "none entering" | a segment the tree does not hold, with those nothing enters | nothing enters | **finding 2** |
| `abreast` | side channel segments | side channels running abreast | **finding 1** |
| `default` | no row, not a missing value | no value | right: no published row has a missing flow |

**M2. A step written for the province meets a group with none of what it reads.** Round 2's crash without KLIN was one. Every step that assumes a non-empty set:

| step | where | empty when | what happens |
|---|---|---|---|
| `scf_cells()` | lib:41 | no segment off its line (EUCH) | stops with R's own error: **finding 3** |
| the median and share of widths | 287-291 | no mapped main flow, or few | stops as a failed check: **finding 3** |
| `seq(1, length(both))` | 304 | no side channel with both widths | asks the database for segment `NA`: **finding 3** |
| `aggregate(none["n"])` | 435 | every segment has a lookup row | cannot happen: no group has fewer than 21 without one |
| the gauge's estimates | 420-432 | the trial lacks KLIN | right since round 2 |
| `quart()`, `count()`, `tab()` | 366-382 | no rows | give "none" or a row of 0 |
| `scf_walk()` | lib | no segment off its line | cannot happen: the whole tree is read on a trial too |

## Findings

1. **[severity: bug]** scripts/side_channel_flow.R:412 and 525-526, data/checks/side_channel_flow.txt:158 — "It reads high where several run abreast: 4,284 of these river segments have more than one side channel beside them" counts segments of side channels, not side channels. One channel split at each stream that joins it is several rows with the same river segment, one after another and not abreast, and the width share does not read high there. I made the count again from the database and the kept widths: 21,432 side channel segments, 13,058 river segments, 4,284 with more than one segment, as printed. Only 1,697 of them have more than one line (`blue_line_key`) beside them, so 2,587 (60 %) are one channel in pieces. Count the distinct lines at each river segment, or say "more than one segment of side channel". No research file, NEWS or CLAUDE.md line copies the number.
   - **Rule:** code-check.md "A proxy is not the property"

2. **[severity: bug]** scripts/side_channel_flow.R:384-392 and 504, data/checks/side_channel_flow.txt:136-142 — the "none entering" column puts segments the main-flow tree does not hold with those nothing enters. `over_in()` tests `!(streams > 0) %in% TRUE`, and `streams` is `NA` off the tree, so 30,797 of the 31,601 counted are unknown, not none. For side channels the column reads 16,845, where the table of what enters gives 1 with nothing entering and 16,836 not on the tree. Those are two answers to one question in one report. Give "not on the tree" a column of its own, as `scf_enters()` does; the true "none entering" is 804.
   - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

3. **[severity: fragile]** scripts/side_channel_flow.R:304-309 (inside round 1's fix, the 200 pairs measured again), 287-291 and scripts/side_channel_flow_lib.R:41 — a trial stops on 27 of the 246 watershed groups when run on that group alone, though the header and CLAUDE.md offer `WET_SCF_GROUPS` for any. Round 2's fix closed this for the gauge's segment and not for the steps before it. Four run here, one per case and a fourth for the threshold:
   - `SALR`: no side channel there has a width, so `both` is empty. `seq(1, 0, length.out = 200)` is not empty, `both[1]` is `NA`, and the query fails with `invalid input syntax for type bigint: "NA"`. So `length(again_at) > 0` in the check can never be false, and the check never gives its own message. 21 groups.
   - `GUIC`: no main-flow segment has a mapped width, so the median is `NA` and the check is reported as failed when nothing was compared. `CHWK`: 76 % of its 262 widths are within 20 % of the atlas's, where the province has 99.8 %, so the province's mark stops a trial whose widths are as good as in the full run. Five groups (with LNRS, NBNK and VICT).
   - `EUCH`: no segment is off its line, and `scf_cells()` stops with "replacement has 1 row, data has 0".
   The four were run; the other 23 are worked out from the kept widths and the atlas's. The full run is not affected. Skip the two width checks with a line saying so where there is nothing to compare, hold the province's mark to the province, and refuse a trial with no off-line segment by name.
   - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

## The set

### A. Tables and numbers of the report

Each table of side channels adds to 61,606 and each of all kinds to 96,431, unless said.

1. Segments and km by edge type: 96,431 and 19,608 km; `NA` stops it. Right.
2. The two earlier splits: sums of table 1, held to literals. Right.
3. No lookup row, 369,217: recounted, the same. Of the 2,941 on the tree none has a published row, so "read as missing" holds there. Right.
4. What enters, segments: 34,545, 30,346, 743, 30,797, sum 96,431. Right.
5. What enters, km: sums to 19,608. Right.
6. 30,346, 30,285 and 792: same population as the "only passed on" column. Right (inside round 2's fix).
7. Waterbody connections, 93 of 27,463 and 13,421: the 13,421 holds 3 that nothing enters, so they pass on nothing. Too few to change the sentence; not a finding.
8. Area above, by size: 34,545, the "a stream" column. Right.
9. The waterbody: 96,431; "lake" holds reservoirs. Right.
10. The published default: 72,242, 24,184, 5. The 5 have no published row at all; no row has a missing flow or no pick. Right.
11. The scenario count, 999,751 and 0: counted from the kept list. Right.
12. Routed against the river: 5,370, 2,519, 36,265, 161, 17,291. Right (inside round 1's fix).
13. Routed against what enters, side channels: 722, 28,013, 854, 2,108, 29,909, made again and the same. Right (inside round 1's fix).
14. Both at once: a zero is counted as zero whether or not it can be compared, which the library says and the label does not. Its 568 against what enters (559 and 9) are fewer than table 13's 722 because this table also needs a river's value. Right.
15. Routed over the river's, percentiles: leaves out a river at 0. Right.
16. The other kinds against what enters: 34,825, which is 96,431 less 61,606. Made again and the same. Right.
17. The default over what enters: 96,431. **Finding 2.**
18. Connectors by source, and side channels' entering water over the river's: missing and zero denominators left out. Right.
19. The pair: 59,342 and 2,264. Wetland and lake main flow (1050, 1200) is not taken for the river, and the line says so. In 8 groups of 2,155 side channels, letting them in changes the river for 189 and its flow by more than 1 % for 46. A stated choice, small; not a finding.
20. No river polygon, 40,027; both widths, 21,432; the percentiles and the two shares. Right.
21. Several abreast, 4,284. **Finding 1.**
22. The method's line, 185,157: positive atlas widths, read on every run. Right (inside round 1's fix).
23. By the estimates they have: 61,606; those with a width sum to 21,432. Right.
24. Two or more, 39,632; 3,352 with a zero; the rest 36,280, which the five classes sum to. Zero over zero falls with the zeros. Right (inside round 1's fix).
25. The gauges' names, 28 and 1: every match printed, `NA` areas as "-". Right.
26. Pairs of gauges, 93 and 15: no month in HYDAT has a flow and no full-month mark, and no share is missing at 12 months or more. Right.
27. The gauge's months, years, Augusts and mean: a year needs 12 months. Right.
28. The snap and the nearest line: right.
29. The estimates at the gauge: each `NA`, zero and off-tree case has its own words. Right (inside round 2's fix, `at_gauge`).
30. The head of the report: builds, commit, md5s; a trial's md5s are its groups' own, and the trial line is printed. Right.

### B. Checks

1. `hold` 96,431 and 65,634: against literals. Can fail.
2. `hold` the split of #57: literals. Can fail; the kind fault fires it.
3. `hold` the backlog's split: literals. Can fail.
4. `hold` the tree's and lookup's md5s: the database against the live build's own record. Derived apart. Can fail.
5. `hold` an ensemble part a pathway: the manifest against literals. Can fail.
6. `hold` the areas to 0.01 ha: entering areas summed by the walk against the tree's stored area; a missing area fails it. Can fail; the stream fault fires it.
7. `hold` the widths against the atlas: two measurements made apart. Can fail, and does where it should not: **finding 3**.
8. `hold` 200 pairs measured again: the kept widths and the pairing against the database, by the same query text, so it holds the cache and the match and not the method, which 7 holds. Can fail; the pair fault fires it. Its `length(again_at) > 0` part cannot: **finding 3**.
9. `hold` 08GE001's segments: literals. Can fail.
10. `stopifnot` no segment twice, no missing `same_code`: can fail.
11. `stopifnot` the kinds' totals, and the cells' sum: both from one `scf_kind()`, so it holds the adding up and not the kinds. Not printed as a check. Right.
12. `stopifnot` the two sources, no id twice; no id picked twice: can fail.
13. `stopifnot` on the tree in the walk as in the group reads: two queries. Can fail.
14. `stopifnot` every side channel has its pair row: can fail.
15. `stop`, the commit's form and the build's fwapg: can fail.
16. `stop`, the digest a tracked report names at HEAD, and no FAIL in it: can fail.
17. `stop`, `verified()`: size and ETag of each part, the discharge parts and the scenario parts on both sides of their read. Can fail (the second inside round 1's fix).
18. `stop`, a copied part's md5, and parts missing from the copy: can fail.
19. `stop`, the fault's name, the kind fault on a trial, an unknown group: can fail.

### C. Caches

1. `annual_<10>.parquet`: the parts' digest and the query. The filter that picks the parts (the dataset and `historical`) is in neither, where the scenario file's keys now are; only an edit of that line could make it stale. Sound today; not a finding.
2. `scenario_segments_<10>.parquet`: the parts' digest, the query and the parts' keys. Covers what it reads (inside round 1's fix).
3. `measured/<group>_<10>.rds`: the streams in a river polygon and their banks, in whichever group, the query, the side channels asked for. Short only of the 15 main-flow segments round 2 named (`scf_line_sql`, inside round 1's fix). The 246 files hold no segment twice.
4. Atlas widths and pairs: kept nowhere, read on every run. Right (inside round 1's fix).

### D. The library

Run at no rows, one row, zero and `NA`.

1. `scf_kind`: no rows gives no rows; `NA` or an unlisted type stops it. As its comment says.
2. `scf_cells`: one row right; `NA` stops it; no rows stops it with R's own error. **Finding 3.**
3. `scf_split_research`, 4. `scf_split_backlog`, 5. `scf_kind_totals`: no rows gives 0. Right.
6. `scf_walk`: no rows and no stream entering give 0 rows or 0 and 0 streams, with a harmless `cbind` warning; a missing flow makes the sum missing. As its comment says.
7. `scf_area_gap`: right at one row.
8. `scf_enters`: an id not in the walk is "not on the tree"; an empty walk too. Right.
9. `scf_width_share`: 0 and 0 give `NA`; `NA` gives `NA`; no rows gives none. Right.
10. `scf_same`: 0 and 0.00001 are the same, as its comment says. Right.
11. `scf_against`: no rows right; only two exact zeros are "both zero". Right (inside round 1's fix).
12. `scf_class`: no rows right; order of matches as its comment says. Right.
13. `scf_spread`: no rows, one row, and one estimate of several columns right; two zeros give `NaN`, which the script counts with the zeros. Right (`of`, inside round 1's fix).
14. `scf_name_match`: whole words; no name in HYDAT is missing. Right.
15. `scf_gauge_share`: no months in common gives no rows. Right.
16. `scf_off_sql`, 17. `scf_tree_sql`, 18. `scf_none_sql`, 19. `scf_down_sql`, 20. `scf_atlas_sql`: a group with nothing gives no rows, or the md5 of an empty text. Right.
21. `scf_line_sql`: the same bank types as the width query. Right (inside round 1's fix).
22. `scf_pair_sql`: an empty list of ids gives no rows; ties end on the id. Right.
23. `scf_width_from`, by both its uses: an empty list gives the group's main flow alone, or nothing. Right (inside round 1's fix); what its second use is sent is **finding 3**.

### E. Trials and faults

1. `WET_SCF_GROUPS`: works for the eight-group trial run here (KLIN, QUES, BULK, LFRA, MORR, KISP, UFRA, STUL) and, by round 2's fix, for QUES alone. No side channel (EUCH, UTRE), no river polygon under a side channel (21 groups and the next) and no mapped main flow (GUIC, NBNK) stop it: **finding 3**. An unknown group, a space or an empty name is refused by name.
2. `WET_SCF_PLANT=stream`, `width`, `pair`: each one's kept report stops at its own check. A fault run on one of the 27 groups can stop at another step first (finding 3).
3. `WET_SCF_PLANT=kind`: refused on a trial; its kept report stops at the split of #57. Not run here.
4. `WET_SCF_PARTS`: read, not run. Each part is held to the manifest's md5, the keys are the tree's own, and it is not used once the annual file is kept. Right.
5. `WET_WORKERS`: 1 run here; 0 or a word stops at the cluster, before any read. Right.

Total: A 30, B 19, C 4, D 23, E 5: 81 members. 3 findings, which touch 8 of them; the rest right, or a stated choice.
