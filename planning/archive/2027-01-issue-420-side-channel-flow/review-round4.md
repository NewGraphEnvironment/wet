# Code-check round 4, by enumeration, over what changed since round 2's report, d9dd1a80 to 2fc8ded3 (#420)

## Checklist read

- `code-check-python.md`: in full (the set holds no Python).
- `code-check.md`: the prose of all 14 headings under Mechanisms, tables and evidence blocks skipped, and "Documentation Staleness"; the other 24 headings not read.
- `code-check-spatial.md`: read "FWA main flow is not edge type 1000 alone"; "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place". 3 headings; the rest not read.
- `code-check-r.md`: read "`paste()` with a zero-length argument returns length ONE, not zero"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`data.frame()` recycles a scalar against a zero-length column". 3 headings; the rest not read.
- `code-check-shell.md`: no section read (the set holds no shell).
- index, diff and changed files read from file

How it was settled: the off-line segments, tree rows, published rows and river pairs that round 3 took from the database, and the kept widths, were run again through the walk with code written for this round. Two counts were read from the database (read only): segments of each edge type on and off their polygon's own line, and those with no lookup row. The report section of the script was run on two groups no trial had covered: UTRE, the one group with no side channel, and VICT, with one.

## Mechanism

A right count under a sentence that names something else. **It still reaches the drafts, and one sentence of NEWS.md. It no longer reaches the report, the script, the library, CLAUDE.md or the research files.** Where it is left:

- **The class loses its condition.** "A connector" is written for the 7,313 off their polygon's line. There are 95,528 connectors with a lookup row, and 88,215 are on their own line (finding 1).
- **A verdict on one kind is said of all.** "Nothing says whether it is right" holds for side channels and is written over connectors too (finding 2).
- **The denominator goes missing, or another count stands beside the number** (findings 3 and 4).
- **The quantity changes:** a flow where an area was summed (finding 5).

The second mechanism, a step written for the province that meets an empty group, reaches nothing in the set that stops a run. UTRE and VICT go through the report section with no error. One fixed sentence is empty on a trial: "nearly all the rest are on no such network", where there is no rest (UTRE, GUIC, SALR). On the province it is right, 13,949 of 13,952.

## Findings

1. **[severity: bug]** planning/active/draft-fwapg68.md:14, planning/active/draft-issue_conn.md:1, 7 and 18, NEWS.md:3 — what is true of 7,313 connectors is said of connectors. The fwapg text reads "A connector (edge types 1400 and 1410) or a side channel gets the polygon of another line from the lookup". Counted in the database, 95,528 segments of those two types have a lookup row: 88,215 (92 %) are on their polygon's own line, 18,061 of 1400 and 70,154 of 1410, and 7,313 (8 %) are off it. Side channels are off it nearly always, so the sentence holds for them.
   - issue_conn.md:1, "on most connectors the published default is several times too high". The default is at least twice the streams' flow on 5,284, 5.5 % of all connectors.
   - issue_conn.md:7 gives the types as the definition. Line 9's "7,313 connectors are in this case" never says of how many.
   - issue_conn.md:18, "Give a connector the published default of the streams above it", taken as written rewrites 88,215 connectors that have their own polygon.
   - NEWS.md:3, "On connectors, which carry a stream across another's polygon", says the same of all of them. It is outside the set and is a copy of the claim.
   - The report, `research/water_balance_method.md` §0, `research/discharge_publish.md` and CLAUDE.md keep the condition, by title or in the sentence. Write "the 7,313 of 95,528 connectors that are off their polygon's own line" once in each of the two issues, and limit the proposal to them.
   - Lines 1 and 7 are older than round 3's fix; the fwapg text is new since it.
   - **Rule:** code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's" ; code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** planning/active/draft-b420.md:14 — "Routed PCIC, where it has a value, was taken to be the line's own; it is made with the other line's area, and nothing held here says whether it is right." The paragraph is about "side channels and connectors", and for connectors something does say. Of the 4,194 connectors off their line where routed PCIC is the default and the streams' flow is above zero, 3,193 read at least twice it, and 3,059 still do with the land passed through added. Issue_conn.md, the fwapg text and `research/discharge_publish.md` (which splits the two kinds) all say it is too high there. Add "on a side channel", and what is found on connectors.
   - **Rule:** code-check.md "One fact derived twice"

3. **[severity: fragile]** planning/active/draft-b410.md:12 — "The published default is at least twice the streams' flow on four in five." Four in five is 5,284 of the 6,514 with a flow above zero entering and a default (81 %). Of the 7,313 connectors the issue is about it is 72 %, and the sentence names neither. Write "on 5,284 of the 6,514 where the two can be compared".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** planning/active/draft-issue_conn.md:11, planning/active/draft-fwapg68.md:16, planning/active/draft-issue_side.md:17 — three counts beside a number taken over another set.
   - issue_conn.md:11: "the default on 4,641, a median of 6.4 times the streams' flow" and "on 2,671 ... a median of 92 times". The medians are over the 4,194 and the 2,320 with a streams' flow above zero.
   - fwapg68.md:16 has the first of them in the same words.
   - issue_side.md:17: "21,432, those in a mapped river polygon". 21,579 are in one (the report's waterbody table). 21,432 is those with a width on both channels.
   - **Rule:** code-check.md "One fact derived twice"

5. **[severity: fragile]** planning/active/draft-issue_conn.md:14 and 18. Inside round 3's fix (its finding 1, the land passed through). Two sentences say more, or other, than was measured.
   - Line 14: that land "is in no published flow". It is in no published flow that enters the connector, which is how the library puts it. The published flow of the river further down is accumulated over that ground.
   - Line 18: "`scf_walk()` gives the sum and that land's area, and the two with the segment's own land add up to the tree's area to 0.01 ha". The sum just named is a flow. What adds up is the area of the streams that enter, the land passed through and the segment's own (`scf_area_gap()`).
   - **Rule:** code-check.md "A proxy is not the property"

6. **[severity: fragile]** planning/active/draft-b410.md:1 and planning/active/draft-b420.md:1 — "those segments read as missing, or as the flow of the river beside them" (#410 adds "which is too high"). 72,242 of the 96,431 (75 %) read routed PCIC. That is neither: on side channels it is mostly far under the river's, a median of 2.9 %. 24,184 read the other line's flow, and 5 read as missing. Both lines stand in the live bodies, and round 3 listed them among its standing sentences without a finding. The edited body of #410 now contradicts its own first line, and #420's contradicts its "What a row reads today".
   - **Rule:** code-check.md "Documentation Staleness"

Nothing in the script, the library or the report needs a change, so the province need not be run again for these.

## The set

### CLAUDE.md, research files, progress.md

1. CLAUDE.md:35, 34,545 have a stream draining straight into them: right, the "a stream" column. Its "a connector's default is mostly over twice the stream it carries" is under "the 96,431 segments off": right.
2. catchment_traits_segments.md:47, on a connector it is the water that enters, of which the streams' published flow is a part: right.
3. water_balance_method.md, connectors, 6,514, 5,284 and 3,515 with their conditions: made again, the same.
4. The same bullet, 3,956 of 6,566, 1,777, 5,150 and 3,008: made again, the same. No connector is within 0.00002 of the 5 % line. Round 3's 3,957 and 5,149 come out when the connector's own land is counted with the land passed through, so the two agree.
5. progress.md, what is kept in the cache: right (the annual rows, the scenario list, the widths; pairs read on every run).
6. progress.md, the rounds' counts, 6, 4, 9 and 3, and which were inside a fix: right against the three files.
7. progress.md, what is left: the numbers it asks of the rerun are the ones the report gives.

### data/checks/side_channel_flow.txt

8. 93 of 27,463, another 13,418, nearly all the rest: right. The rest is 13,949 off the tree and 3 with nothing entering. 10 of the 13,418 have no stream further up and pass on land's water.
9. The table of ratios, its new column: 16,836, 12, 13,949 and 0 are the "not on the tree" column of the first table. 9, 735, 13 and 47 are on the tree with no stream anywhere above. Rows sum to 61,606, 7,313, 27,463 and 49. Right.
10. "It leaves out the land the tree gives to the segments passed through, which has none": right, read as no published flow of its own.
11. Over 5 % at 3,956 of 6,566, over half at 1,777: right. The denominator is the tree's area at the connector, its own land included, as the line says.
12. 5,150 of 6,514 and 3,008, with 5,284 and 3,515 without: right.
13. Side channels' entering water "where a stream enters anywhere above": right, 42,466 behind it.
14. 1,697 of 13,058 river segments paired with more than one line: made again, the same. It says "paired with", and not that they lie side by side.
15. The rerun in flight during this round wrote the same bytes as the tracked file.

### scripts/side_channel_flow.R and its library

16. Header, what a trial does not check: right; the width mark is skipped and the line on re-measured pairs says NONE.
17. Stop where no segment is off its line: reached before `scf_cells()`. Right for EUCH, the one such group.
18. The width mark held on the province or under its fault: right. On a trial with the fault and no widths the median is `NA` and the check still stops.
19. The 200 pairs: `min(200, length(both))` is right at 1, 2 and more. With none it is skipped on a trial, and stops by name on the province and under the pair fault.
20. `times` and `over_in()`: the cut's labels moved with the new level (5 to 10). "Not on the tree" is set last, so it wins. `on_tree` is never `NA`.
21. `land`: `walk$passed` over the tree's area, kept where a stream is anywhere above. No `NA` or zero area among them on the province.
22. `whole`: the ratio times the streams' area over that area and the land passed through, which is that land at the streams' own depth. Right; `NA` exactly where the plain ratio is.
23. `abreast`: distinct lines at each river segment. Right, and 0 of 0 on an empty group.
24. The waterbody sentence's counts: `passed`, where it was "not fed and on the tree". Right.
25. The new lines of the connectors' land: each count is under its own words.
26. The method's line with no atlas width: the new words print on UTRE and VICT. GUIC's trial report in the run logs still shows `NA`, from before this fix.
27. `scf_off_sql()`, `blk`: the segment's own line, used by `abreast` alone. No other reader of the query; the tests name no column list.
28. Empty groups not run before: UTRE (no side channel) and VICT (one) go through the report section with no error.

### draft-b410.md

29. Line 1: **finding 6**.
30. Line 5: the live text, and its counts are the report's.
31. Lines 7 to 9, where it was measured and that no table changed: right.
32. Item 1, side channels: a third by width, ten times or more where two exist (26,981 of 36,280), none near at the one gauge. Right.
33. Item 2, most of a connector's flow can be worked out: right as a whole; its count is **finding 3**.
34. Item 3, 34,545, 65,634, 28,774, 743, 792 and the waterbody connections on the tree: right.
35. The heading of the questions, and question 1 less its claim on routed PCIC: right against the live body. The rest of the body is unchanged.

### draft-b420.md

36. Line 1: **finding 6**.
37. Lines 3 to 11: the live text, unchanged.
38. Lines 13 to 14: **finding 2**.
39. Lines 16 to 27: the live text; 65,634, the four kinds and 72,242 are right.
40. Line 29, one gauge, none near, two mostly ten times apart, connectors mostly workable: right.
41. Lines 31 to 43: the live text; the files under "Touches" are the branch's.

### draft-fwapg68.md

42. The live body is whole, with one section added and nothing else moved. Right.
43. Line 14, the same share goes wrong: **finding 1** for connectors, right for side channels.
44. Line 16, 4,641 and 6.4: **finding 4**.
45. Line 17 (side channels), 44,315 and 7,889: right; the 161 zero on both are left out.
46. Line 18, the rule proposed does not reach them, and what the tree's area is on each kind: right for those on the tree.

### draft-issue_conn.md

47. Line 1: **finding 1**. Of the 7,313 alone "most" and "several times" hold: with the land added, 4,612 read three times or more.
48. Line 7: **finding 1**.
49. Line 9, 7,313, 6,566 and 6,514: right.
50. Line 10, 127, 5,284 and 3,515: right.
51. Line 11: **finding 4**.
52. Line 12, whose fault each is: right.
53. Line 14: the counts are right; "in no published flow" is **finding 5**.
54. Line 18: the scope is **finding 1** and the sum is **finding 5**. That most read low without the land is right, 3,956 of 6,566 by over 5 %.
55. Line 19, what is to be decided: no claim beyond the scripts named.
56. Line 20, 747, and most still have land: right. All 735 on the tree have an area above zero, their own land at 703 of them.
57. Line 21, a row in the scenario tree: right for the Fraser, which is all that tree holds.

### draft-issue_side.md

58. Line 1, 61,604 and 15,723: right.
59. Line 11, 61,606, 44,770 and 28,774: right.
60. Routed, 45,881, 2.9 % and 7,889: right. The median is over the 44,113 with a river's flow above zero, and the column counts those reached.
61. The streams that enter, 42,466 and 0.3 %: right.
62. By width, 32 % and 18 %: right; the words beside 21,432 are **finding 4**.
63. 36,280 and 26,981: right.
64. The gauge, 4.7 %, tenfold in August over six years, and its four estimates: right.
65. 86,668 with no lookup row: counted again, 86,569 and 99 lake arms. Right.
66. The options, 45,881, 15,723 and about a third: right. D's "too high by the one gauge" holds at both exponents, 10 % and 25 % against 4.7 %.
67. The comments and the help page it names: both scripts, the report and `?wet_station_snap` say what it says they do. `scripts/pcic_routed_lib.R` is not on the list of files the build's code check leaves out, so its edit does wait for a build.

Total: 67 members. 12 carry a finding (29, 33, 36, 38, 43, 44, 47, 48, 51, 53, 54 and 62, where 29 and 36 are one claim in two bodies), and the rest are right.

Private text: the lines added since d9dd1a80 and the five drafts were searched for home paths, host names, tunnels, addresses, session links, tokens, credentials and private repository names. None.
