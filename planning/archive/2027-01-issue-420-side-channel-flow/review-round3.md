# Code-check round 3, the enumeration, branch diff at d9dd1a80 (#420)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 headings under Mechanisms, tables skipped, and "Documentation Staleness"; the other sections not read.
- `code-check-spatial.md`: read "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place"; "FWA main flow is not edge type 1000 alone". 3 headings; the rest not read.
- `code-check-r.md`, `code-check-shell.md`: no section read (no claim judged here turns on one).
- index, diff and changed files read from file

How claims were settled: the off-line segments, the tree rows, the river pairs and the widths were read again from the local database and the kept annual rows, and the walk run on them. That gave the report's class counts, 6,514, 5,284, 3,515, 127, 42,466, 21,432, 4,284 and both connector medians exactly.

## Mechanism

A count is right, and the sentence around it names a different thing from the one counted. Four forms, the same that rounds 1 and 2 met:

1. **The quantity changes.** The published flow of the streams that enter becomes "the connector's flow" (finding 1).
2. **The unit changes.** Segments become channels (finding 2).
3. **The class changes.** "Drains straight in" and "enters anywhere above" are both written "a stream enters" (finding 3). "Only passed on" plus "nothing" becomes "pass on" (finding 4).
4. **The condition is dropped.** "On the tree", "above zero" or "has a value" goes missing (findings 5 and 6).

Every place it reaches:

- Form 1: research/water_balance_method.md:269, research/catchment_traits_segments.md:47, issue_conn.md:1, 9 and 16, issue_side.md:35, b410.new:12, b420.new:29.
- Form 2: data/checks/side_channel_flow.txt:158, scripts/side_channel_flow.R:525.
- Form 3: CLAUDE.md:35, data/checks/side_channel_flow.txt:68-69 and 144, scripts/side_channel_flow.R:472-475 and 508, issue_conn.md:9.
- Form 4: b410.new:13, issue_side.md:1, 16 and 22, issue_conn.md:9.

## Findings

1. **[severity: bug]** research/water_balance_method.md:269, research/catchment_traits_segments.md:47, issue_conn.md:1, 9 and 16, issue_side.md:35, b410.new:12, b420.new:29 — a connector's flow is not known, and what is called its flow leaves out part of its water. The text says "its flow is what enters it", "on a connector it is the water that enters", "a connector's flow is known: it is the stream that enters it" and "connectors, whose flow is known". The sum is the published flow of the own-line streams alone. Land the tree gives to the segments passed through is in no flow added up, as the walk's own comment says (`scripts/side_channel_flow_lib.R:74-75`).
   - Of the 6,566 connectors with a stream above them, that land is over 5 % of the tree's area there at 3,957 (60 %), over a quarter at 2,784 and over half at 1,777. Of the 5,677 with a stream draining straight in, 3,735 and 1,679.
   - Example: 201037009 (TATR) has 12,028 ha above it, 9,242 ha of it on a segment passed through. The sum gives 2.5 m3/s from under a quarter of the area.
   - issue_conn.md:16 offers the sum as the value to publish and says "its areas add up to the tree's to 0.01 ha". They do only once the passed land and the segment's own are added to the streams' (`scf_area_gap()`), and no flow is added for either. Published as proposed, most connectors would read low.
   - The finding that the default is too high stands. Giving that land the streams' own depth of runoff, the default is twice or more at 5,149 of 6,514 (against 5,284) and ten times or more at 3,008 (against 3,515).
   Say that the entering streams are the part of a connector's flow that is published, and put the passed land into the proposal.
   - **Rule:** code-check.md "A proxy is not the property"

2. **[severity: bug]** scripts/side_channel_flow.R:525, data/checks/side_channel_flow.txt:158 — "It reads high where several run abreast: 4,284 of these river segments have more than one side channel beside them." The count is of river segments paired with more than one side-channel segment, and one channel is cut into several segments end to end. Counted by blue line, 1,697 of the 13,058 river segments have more than one channel. At the other 2,587 every segment is of one channel. Even the 1,697 may lie one after the other, not abreast. Count distinct `blue_line_key`, and say "paired with".
   - **Rule:** code-check.md "A proxy is not the property"

3. **[severity: bug]** CLAUDE.md:35, data/checks/side_channel_flow.txt:68 and 144, scripts/side_channel_flow.R:472 and 508, issue_conn.md:9 — "a stream enters" means two things. CLAUDE.md describes a walk "to the own-line streams that enter (passing through other off-line segments ...)" and then says "34,545 have a stream entering". By that walk 64,830 have one (34,545 straight in and 30,285 further up). The report says a stream "enters 93 of 27,463" waterbody connections, where its own tables of entering flow rest on 13,501 on the tree, and line 144's "where a stream enters" covers 42,466 side channels against the 28,774 that line 50 calls "a stream". issue_conn.md:9's "6,566 have a stream entering them" sits beside a report table that reads 5,677. Write "draining straight into" for the first sense and "anywhere above" for the second.
   - **Rule:** code-check.md "One fact derived twice"

4. **[severity: bug]** data/checks/side_channel_flow.txt:68-69, scripts/side_channel_flow.R:472-475 — "The other 13,421 on the tree pass on the flow above them, which a network model carries without a value there." 13,418 do. The other 3 have nothing entering, by the table 15 lines up, so nothing is above them to carry. Ten more of the 13,418 have no stream anywhere above. The code counts `!fed & on_tree`, which takes in both classes.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: bug]** b410.new:13 — two sentences beyond the count.
   - "Those are where a model on that network needs a flow." The 34,545 leave out the 743 where nothing enters (703 of them connectors). All 743 have land above them on the tree, a median 56 ha and up to 5,690 ha, so water starts there and a model needs it. They also leave out the 792 where two or more passed-on segments join. The research file's wording, "where a stream's water is new", is what was counted.
   - "Waterbody connections nearly all only pass one on." True of the 13,514 on the tree (13,418). Of all 27,463 it is 49 %, since 13,949 are off the tree. Add "on the tree".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

6. **[severity: fragile]** issue_side.md:1, 16 and 22, issue_conn.md:9 — four counts given the wrong population.
   - issue_side.md:1, "61,606 side-channel segments go on reading a flow": 61,604 do. 2 have no value (report line 89).
   - issue_side.md:16, "43,752, those on the tree with a known flow entering": 44,760 have a known one, 1,008 of them zero. 43,752 is those with a flow above zero. The median beside it is over a third set, the 42,466 that also have a river flow, zeros included.
   - issue_side.md:22, "86,569 more segments of these types have no lookup row": line 11 lists lake arms among the types, and 86,569 leaves them out. 99 lake arms have no row, so it is 86,668.
   - issue_conn.md:9, "on 6,514 both that flow and a default are known": both are known on 6,565. 51 of them have zero entering. The research file says "where both are known and water enters", which is right.
   - **Rule:** code-check.md "One fact derived twice"

7. **[severity: bug]** b410.new:15 and 19 — "The questions as they were asked:" heads a list whose first question this draft edits. The words "which on a side channel is the channel's own" are taken out of question 1, so it is not as it was asked. Keep the question whole, since finding 1 above it already corrects it, or change the heading.
   - **Rule:** none

8. **[severity: fragile]** scripts/side_channel_flow.R:290-291, with its header line 27 and CLAUDE.md:35 — a trial over some groups stops on a right run. The header says only that "the province's counts and md5s are not checked". The width bar is held too, over whatever groups were named. Alone, 6 of the 246 cannot pass it: GUIC and NBNK have no main-flow segment with a mapped width, so the median is `NA` and the check reads FAIL; CHWK has 75.6 % within 20 %; EUCH, LNRS and VICT have 2 to 6 segments and a median over 2 % off. A GUIC trial's report in the run logs shows that stop. Hold the bar on the province and print it on a trial, or say in the header that a trial needs groups with mapped rivers.
   - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

9. **[severity: fragile]** planning/active/progress.md:104 — "The annual rows and each group's pairs and widths are kept in a cache". Since round 1's fix the pairs are read from the database on every run, and only the widths are kept (`scripts/side_channel_flow.R:139-147`). The scenario tree's segment list is kept as well.
   - **Rule:** code-check.md "Documentation Staleness"

None is inside an earlier round's fix: the false sentences in tracked files for findings 1 to 4 came in at 02e3d3a6. The sentences rounds 1 and 2 changed are marked in the set, and all hold.

## The set

Report lines are of `data/checks/side_channel_flow.txt`, written R<line>. "S" is `scripts/side_channel_flow.R`, "L" its library.

### 1. Research files, CLAUDE.md, NEWS

1. NEWS.md:3, no function changed — true: no file under R/ in the diff.
2. NEWS.md:3, checked against what is known there — true.
3. NEWS.md:3, 96,431 segments, 2.1 % of those with a polygon — true: of 4,538,224, 2.12 %.
4. NEWS.md:3, on 24,184 the default is that line's whole flow — true: R94.
5. NEWS.md:3, connectors carry a stream across another's polygon — true as a description; 743 segments, 703 of them connectors, have nothing entering.
6. NEWS.md:3, at least twice the stream at four in five where both are known — true: 5,284 of 6,514, 81 %; 80 % with the 51 zeros.
7. NEWS.md:3, nothing held here says what a side channel's flow is — true, as the absence of a test.
8. NEWS.md:3, estimates mostly differ by ten times or more where there are two — true: 26,981 of 39,632.
9. NEWS.md:3, the one gauge in British Columbia found — true: by name and by pairs; the 47 flow gauges with no stated area, which the pairs leave out, hold no river's side channel by name.
10. NEWS.md:3, 4.7 % against 1.2 % to 25 % — true: R235, R240-241.
11. NEWS.md:3, no published table changes — true.
12. CLAUDE.md:35, measures what the 96,431 carry, no pass mark, no published table changed — true.
13. CLAUDE.md:35, each edge type its kind — true: L11-30.
14. CLAUDE.md:35, the walk to the own-line streams, passing through off-line and no-row segments — true: L76-123.
15. CLAUDE.md:35, the tree's areas must add up to 0.01 ha — true: S275, with the passed land added.
16. CLAUDE.md:35, pairs with the nearest main-flow segment of its code — true, within 5 km.
17. CLAUDE.md:35, both widths bank to bank — true: L304-321.
18. CLAUDE.md:35, needs `WET_FWAPG_COMMIT`, the tree and lookup the build names — true: S43, S216.
19. CLAUDE.md:35, `WET_SCF_PARTS`, the kept rows and widths — true: S88-95, S139.
20. CLAUDE.md:35, 200 pairs measured again on every run — true: S304.
21. CLAUDE.md:35, `WET_SCF_GROUPS` is a trial — true, incomplete (finding 8).
22. CLAUDE.md:35, each planted fault must stop it — true: the four logs each stop at their own check.
23. CLAUDE.md:35, 34,545 have a stream entering — false by the walk just described (finding 3).
24. CLAUDE.md:35, a connector's default mostly over twice the stream it carries — true.
25. CLAUDE.md:35, on side channels nothing says what the flow is or whether routed is right — true.
26. CLAUDE.md:35, at the one gauge no estimate is near — true: the nearest, 10.1 %, is 2.1 times the measured share.
27. CLAUDE.md:35, byte-identical on a rerun — unsupported here (not run); the progress log says so.
28. research/README.md:11, what the 96,431 carry and why no estimate gives a side channel's flow — true.
29. research/README.md:21, which segments a model needs a flow at — true of the file's heading.
30. catchment_traits_segments.md:47, of 65,634, 34,545 have a stream draining straight in — true: recounted.
31. same, 28,774, 5,677, 93 and 1 — true: recounted.
32. same, those are where a stream's water is new — true.
33. same, 30,346 reached only by off-line or no-row segments — true.
34. same, and pass their flow on, at 792 two or more join — true; 61 have no stream anywhere above (30,346 less 30,285).
35. same, 743 have nothing entering — true.
36. same, 30,797 off the tree are on no temperature network — true of a network on this tree.
37. same, a side channel's flow is not settled — true.
38. same, on a connector it is the water that enters — false (finding 1).
39. discharge_publish.md:154, not adjusted; balance is another line's and the default only where routed has none — true.
40. same, 24,184 of 96,431 — true; 5,790 of them are waterbody connections and others.
41. same, routed the default at 72,242, made with the other line's polygon area — true: R93, and the share's formula in NewGraphEnvironment/fwapg#68.
42. same, on connectors mostly more than twice the stream — true: the lower quartile for routed is 2.1.
43. same, on side channels nothing says whether it is right — true.
44. same, `runoff_mm` `NA` on routed rows, `trait_status` `other_line` — true: the catchment report counts 96,431 and 65,634.
45. same, the scenario tree has no row for any — true: R95.
46. water_balance_method.md:266, was called the line's own water until #420 — true: the line the diff removes.
47. same, made with the other line's polygon area — true.
48. water_balance_method.md:267, the report has every table — true.
49. same, no published flow on them is known to be theirs — true.
50. same, nothing held here settles a side channel's — true.
51. :268, made from a share of the local runoff by polygon area, the river's here — true.
52. :268, 44,315 with both; 36,265, 5,370, 2,519, 161 — true: R105, and they sum.
53. :268, 31,697; 28,013, 722, 854, 2,108 — true: R114, and they sum.
54. :268, neither comparison says whether a value is right — true. Inside round 2's fix.
55. :269, connectors read far more than they carry — true of most; 505 of 6,514 read less than enters.
56. :269, its flow is what enters it — false (finding 1).
57. :269, twice or more at 5,284 of 6,514 where both are known and water enters, ten times at 3,515 — true: recounted.
58. :270, 24,184: 15,723, 2,671, 5,784, 6 — true.
59. :270, the other line's whole flow — true.
60. :271, width for 21,432 of 61,606, 34.8 % — true.
61. :271, half between 21 and 43 %, and 6 and 37 % — true: R156-157.
62. :272, ten times or more at 26,981 of 36,280 where none is zero — true.
63. :272, a width is one estimate, both shares in the spread — true: S413. Inside round 1's fix.
64. :273, one gauge measures a side channel — true as far as names and pairs reach (9 above).
65. :273, 4.7 %, 6.9 % August, 1.3 % March — true.
66. :273, 10.6 % in 1977 to 1.0 % in 1983 — true: R234 (11.1 % in 1978 and 0.9 % in 1982 lie between).
67. :273, 1.2 %, 1.4 %, 25 %, 10 % — true: 3.15 and 3.56 of 259.
68. :273, no estimate near; tenfold in six years, which no fixed rule follows — true.
69. :274, the land between the channels not measured, fwapg#53 — true: open.
70. :275, 5 points, median 0.9994 on 185,157 — true: R159, and 185,157 in the table.
71. :275, mapped widths main flow only, modelled from the river's upstream area — true; the table's third kind, field widths, is on 1,564 segments of these types and is not named.

### 2. Report's fixed text

72. R1-7, the builds, the tree, the lookup, HYDAT — true: S81-86, S216.
73. R9, off its line, so the balance is that line's flow — true.
74. R10, flows are published mean annual, 1981 to 2010 — true of the published ones.
75. R10, no pass mark, no published table changed — true.
76. R11, the five percentiles — true: S381.
77. R13-40, the table by edge type — true: counts recounted; names agree with the atlas's codes.
78. R42-44, both earlier splits are sums of these rows — true: S201-210.
79. R45, 369,217 with no row, 86,569 of five types, 134 on the tree — first two true: recounted; 134 not recounted.
80. R47-61, the two tables of what enters — segments true: recounted; km not recounted.
81. R63, a stream: on its own line, drains straight in — true.
82. R63-64, a model has the segment and some of its water is known — true; at 2 of the 34,545 no entering stream has a value.
83. R64-65, only passed on: off its line or no row, no stream's water is new — true. Inside round 2's fix.
84. R65, nothing: it starts — true.
85. R66, off the tree: no model on this network has it — true by definition.
86. R67, 30,346, 30,285, 792 — true: recounted. Inside round 2's fix.
87. R68, a stream enters 93 of 27,463 — false unless "straight in" (finding 3).
88. R68-69, the other 13,421 pass on the flow above them — false at 3 (finding 4).
89. R69, no model has the rest — true of this network.
90. R70-76, no size decides; area above, all streams together — true: S404.
91. R78-84, the waterbody each sits in — true of the query; not recounted.
92. R86-92, what each reads — true: recounted.
93. R94, no routed value, so the balance: 24,184 — true.
94. R95, 999,751 and 0 — true; agrees with research/pcic_scenarios.md.
95. R98-105, against the river — true: totals agree with a recount.
96. R107-114, against what enters — true.
97. R116-123, both at once and its "not comparable" — true: L168-179.
98. R125, routed over the river's — true.
99. R126-127, could be any of them; the nearest river segment can lie above a joining stream — true. Inside round 2's fix.
100. R128-133, the other kinds — true.
101. R136-141, default over entering — true: connector row recounted; "none entering" here is no stream anywhere above (747 connectors, against 715 by R52).
102. R143, connectors by source — true: 6.41 and 91.6 recounted.
103. R144, where a stream enters — numbers true; the label is the wider class (finding 3).
104. R145, none of the river's water — true but at 1 of 28,774, whose entering segment has the side channel's own code.
105. R145-146, not the land between, fwapg#53 — true.
106. R147-148, routed's known fault, fwapg#68 — true.
107. R151-153, the river beside; 59,342, 42,134, 2,264 — true: query; 42,134 not recounted.
108. R154, in no river polygon, so no mapped width: 40,027 — true.
109. R155-157, widths and shares — true: 21,432 and the median 0.319 recounted.
110. R158, more than one side channel beside them: 4,284 — false (finding 2).
111. R159, the method against the atlas — true.
112. R162-169, by the estimates they have — true: the entering columns sum to 42,466.
113. R171-174, two or more, zeros, spread — true: sums agree.
114. R177, 28 stations named for part of a river, 1 in other networks — true of the name rule; some are named for a road or a slough near.
115. R207-208, 93 pairs, 15 of them low — true of the code; not recounted.
116. R224, the other pairs — true of the 14 listed; the other 78 are not described.
117. R224-225, the rest of the names with flow — true by the names and areas listed.
118. R226, one measures a side channel beside its river — true (9 above).
119. R227-235, the monthly shares — true: they agree with one another.
120. R236-237, the snap and the nearest line — true: S361.
121. R238-241, the estimates there — true.
122. R242, one case; its share was falling — true.
123. R245-253, the nine PASS lines — true: each is a `hold()`.

### 3. Script, library and publish list comments

124. S1-3, which need a flow, whose balance is the other line's — true.
125. S7-8, one gauge in HYDAT, so none can be passed on gauges — true (9 above).
126. S10-15, the three estimates — true; S12 as 104.
127. S16-17, the river beside, definitions in the library — true.
128. S19-20, both builds held to their reports — true: S73-82.
129. S20-23, kept rows, 1.2 GB, a copy held to md5s — true: the parts are 1.16 GB.
130. S23-24, measured again when streams and banks change — true but for 15 segments of type 1250 (round 2's table).
131. S24-25, the database must be the one named; workers — true.
132. S27, a trial skips the counts and md5s — true, incomplete (finding 8).
133. S27-31, the four faults and where they report — true: logs.
134. S31-32, byte-identical on a rerun — unsupported here (not run).
135. S57, S120, S129, S149, S237, S268, S302, S333, S346, S350, S407 comments — true against the line below each.
136. L1-6, what it holds; off its line — true.
137. L9-10, one kind per edge type; 1475 and 2300 — true.
138. L32-33, secondary flow as counted at #57 and by the backlog — true.
139. L37-38, the cells — true.
140. L66-75, the walk, its stops, zero and missing — true: L75's "in no published flow that enters" is finding 1's evidence.
141. L98-99, each added once all above it is in — true.
142. L125-126, 0 everywhere unless a stream was missed — true.
143. L132, only passed on — true.
144. L142-143, width to the power n, 1 and 2 — true.
145. L153, within 1 % or 0.00001 m3/s — true.
146. L156, two zeros kept apart — true. Inside round 1's fix.
147. L165-166, river, enters, streams; first match — true.
148. L181-182, how many, and the spread where two — true.
149. L197, a town or bay named so is not — true.
150. L203, months complete at both — true.
151. L222, L239-240, L256, L276 — true.
152. L262-263, the lines a group's widths are measured on — true but for the 15 of 130.
153. L283-284, the river beside, within 5 km, ties by id — true.
154. L300-303, 5 points, island banks among them, the atlas's 30 — true: the atlas's SQL says 30.
155. L322, the mapped width of main-flow segments — true.
156. discharge_publish_own.R:92-93, reads the build, the tree and the atlas and writes a report — true; HYDAT too.

### 4. findings.md and progress.md

157. findings.md:64, the report is the record — true.
158. :64, over twice at 5,284 of 6,514 — true: none is exactly twice.
159. :64, 36,265 of 44,315 and 28,013 of 31,697, which says nothing on whether it is right — true.
160. :64, first cut: 2,830, 2,108 of them zero — true: round 1.
161. :64, second cut: 8,691, the nearest river segment is no ceiling — true: round 2.
162. :65, 4.7, 1.2, 1.4, 25, 10 % — true.
163. :66, the snap needs a connection that is not read-only — true: S350.
164. progress.md:101, nothing moved, no open decisions — unsupported here: history.
165. :102, every count the plan names from one table — true: S201-210.
166. :103, every check passed; the faults each stopped at their own — true: report and logs.
167. :103, two runs from scratch alike, a third byte-identical; the times — unsupported here: no record kept.
168. :104, pairs and widths are kept — false for the pairs (finding 9).
169. :104, lines, tree and lookup named by md5 on every run — true: S137-139.
170. :105, files written, issues after the review — true.

### 5. The four drafts

171. issue_side.md:1, 61,606 go on reading a flow — false by 2 (finding 6).
172. :1, on 15,723 the whole river's — true: where a river is paired, 12,178 of 14,961 are within 5 % of its flow.
173. :3, measured, no table changed, where the tables are — true.
174. :11, 61,606 on the river's polygon; 44,770 on the tree; 28,774 — true; 4 are on another code's polygon.
175. :15, 45,881; half under 2.9 % — true, the median over the 44,113 with a river flow.
176. :15, 7,889 as much as the nearest river segment or more — true to within 1 %; 7,722 at or above it.
177. :16, 43,752 with a known flow entering — false (finding 6).
178. :16, half under 0.3 %; none of the river's water — true, as 104.
179. :17, 21,432 in a mapped river polygon — true where the river has a width too; 21,579 are in one.
180. :17, half under 32 % or 18 % — true.
181. :19, 36,280 and 26,981 — true.
182. :20, one gauge; 4.7 %; tenfold in August; the four estimates — true.
183. :21, not measured, fwapg#53; #410 asked for it — true: #410's question 1.
184. :22, 86,569 of these types — false by 99 (finding 6).
185. :28, option A, missing where the default is read, routed row still there — true by the reader's rule.
186. :29, option B, 45,881 and 15,723 — true.
187. :30, option C, small on the tree, missing off it — true.
188. :31, option D, about a third, most likely too high by the one gauge — true as worded, from one case.
189. :33, nothing says what the flow is; takes the river's flow off 15,723 — true.
190. :35, anything but B is a rebuild and an upload — true.
191. :35, connectors' flow is known — false (finding 1).
192. :37, the comment quoted, and the file in the build's list — true: `scripts/pcic_routed_lib.R:110`; it is not in `publish_own`.
193. issue_conn.md:1, on most the default is several times too high — true: three times or more at 4,870 of 7,313.
194. :1, a connector reads the flow of the stream it carries — false as the whole flow (finding 1).
195. :7, types 1400 and 1410; the lookup gives the other polygon; both sources read from it — true.
196. :9, 7,313 — true.
197. :9, 6,566 have a stream entering — true of anywhere above; 5,677 straight in (finding 3).
198. :9, on 6,514 both are known — false: 6,565 (finding 6).
199. :10, 127, 5,284, 3,515 — true: recounted.
200. :11, 4,641, median 6.4; 2,671, median 92 — true.
201. :12, the balance's fault ours, routed's the share by area — true; fwapg#68 is written about segments on their own line.
202. :16, the sum is the flow to publish; tested; its areas add up — false as it reads (finding 1).
203. :18, 747 have nothing entering or are off the tree — true of streams; 32 of them have a segment draining in.
204. :18, missing, not zero — true: all 703 with nothing entering have land above them.
205. :19, the same rule gives them a scenario row; none today — true, in the Fraser.
206. :21, it goes with a build — true.
207. b410.new:9, measured, where, no table changed — true.
208. :11, no source says what a side channel's flow is — true.
209. :11, called the channel's own here — true: the live body says so; made with the river's area — true.
210. :11, a width share for about a third — true.
211. :11, two estimates mostly ten times apart; none near at the gauge — true.
212. :12, a connector's flow is known — false (finding 1).
213. :12, over twice on four in five — true.
214. :13, 34,545 of 65,634, 28,774 side channels — true.
215. :13, those are where a model needs a flow — unsupported (finding 5).
216. :13, waterbody connections nearly all only pass one on — false of all, true on the tree (finding 5).
217. :15, the questions as they were asked — false (finding 7).
218. b420.new:14, routed was taken to be the line's own; made with the other's area — true.
219. b420.new:29, one gauge beside its river; none near; two mostly ten times apart — true.
220. b420.new:29, connectors, whose flow is known — false (finding 1).

Total: 220 claims. 18 false (23, 38, 56, 87, 88, 110, 168, 171, 177, 184, 191, 194, 198, 202, 212, 216, 217 and 220 name them, where 38, 56, 191, 194, 202, 212 and 220 are one claim and its copies), 5 unsupported (27, 134, 164, 167, 215), the rest true.

Private text: the added lines and the four drafts were searched for home paths, host names, tunnels, addresses, session links, tokens and private repository names. None, but the database's default local login, which the neighbouring scripts carry too.

## Standing sentences elsewhere

Left as they were by this branch, and contradicted by what it found. None is in a file the branch edits; the last is in the drafts.

1. `scripts/pcic_routed_lib.R:110` — a side channel "carries only its own water (fwapg's README)". Not known: it is made with the river's polygon area. issue_side.md:37 names this one.
2. `scripts/pcic_routed_compare.R:153-154`, and the report it writes, `data/checks/pcic_routed_compare_20260717.txt:43` — "only its own water", said of a side channel. The same claim, and issue_side.md does not name it.
3. `R/wet_station_snap.R:17-18`, and `man/wet_station_snap.Rd:68-69` — "the flow routed down it is a small part of the river's". Half are under 2.9 %, but 7,889 of 44,315 are within 1 % of the nearest river segment's or above it, and connectors mostly read over twice what they carry.
4. `planning/backlog.md:2270` — "Routed PCIC, where it has a value, is the line's own." The same sentence is corrected in b420.new.
5. `research/station_snap.md:7` — "The flow routed down it is not the river's", as a general statement. At 5,370 side channels it is, within 1 %, and at three of the 29 gauges that moved (08GA009, 08MG025, 08NM163) the two values printed are equal.
6. b410.new:1 and b420.new:1, kept from the live bodies — "those segments read as missing, or as the flow of the river beside them". 24,184 of 96,431 read the other line's flow. 72,242 read routed PCIC, mostly far below the river on side channels.

Looked at and not contradicted: `R/wet_source_pick.R:9-15`, `R/wet_segment_monthly.R:67`, `R/wet_segment_traits.R:50`, `vignettes/segment-discharge.Rmd:289-291` and 365, `scripts/segment_output.R:30-40` and 326, `research/pcic_scenarios.md:102`, `research/station_temperature_fill.md:116`, 258 and 308, README.md. They say that the balance is another line's flow there and that routed is kept, which holds.
