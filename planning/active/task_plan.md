# Task: Backlog move 60: Flow on side channels and connectors, measured (#420)

**If we do it:** we know whether a side channel can be given a flow of its own, and by what rule. **If we never do:** those segments go on reading as missing, or as the river beside them.

One batch, 77, one member, #410. 96,431 segments are off their watershed polygon's own line, so the balance gives them another line's flow. The batch finds which of them need a flow and whether anything we hold says what it is. It changes no published table.

## Decided at the gate

Mechanism, decided in this plan (2027-01-01); nothing here is the owner's to answer before the build:

- **Measure, with no pass mark.** One gauge in HYDAT measures a side channel beside its river (08GE001), so no estimate can be passed or failed on the gauges. The report gives the spread between the estimates and the one measured case. The owner's question is asked in the issue this batch files, as #420 says.
- **The third estimate is "the water that enters the segment by the main-flow tree"**, not the land beside it. The tree already says which streams drain through a side channel or a connector, so their published flow can be added up now. It is a floor on a side channel: it holds none of the river's own water entering at the top. The land between the channels stays out until the fwapg fork settles which channel it drains to, and the report and the filed issue say that part was not measured: #410 asked for the water from the channel's own side of the land, and this stands in for it.
- **The width share uses widths measured here,** bank to bank in the atlas's river polygons. The atlas database's own channel width table cannot be used: its mapped widths are made for main flow only, and its modelled ones come from the river's upstream area, so a share from them is the river compared with itself.
- **Two exponents for the width share, 1 and 2,** reported side by side: flow in proportion to width (equal depth and speed), and to its square (width growing as the square root of flow). The share is `w_side^n / (w_side^n + w_main^n)`; it reads high where several side channels run abreast, and the report says so. The spread between the two is part of the answer.
- **"The river" is one segment.** A side channel's river is the nearest main-flow segment of type 1250 or 1000, whichever is nearer, ties by id, on its own line with the same watershed code, within 5 km. Its width, and its published flow, are what the side channel's are set beside, the same source on both sides. Side channels with none are counted and left out. (Plan review: the two never share a river polygon, so a pair by polygon finds nothing.)
- **A connector is not a side channel.** It carries a stream across another's polygon, often through a run of connectors with streams joining between, so its flow is what enters it by the tree. It is counted and reported apart.
- **A library beside the script,** `scripts/side_channel_flow_lib.R`, so the tests can source the functions, as the repo's other measurement scripts do. Not in the issue's `Touches` line.
- **No file a published tree is built from is edited,** comments included, `R/wet_source_pick.R` and `scripts/pcic_routed_lib.R` among them: an edit stales the build. Wording there that the measurement disproves is listed in the issue filed.

## Phase 1: The definitions, tested

- [x] Before building: the backlog's members re-check for batch 77, as /planning-init step 4 gives it
- [x] `tests/testthat/test-side_channel_flow.R`, failing first: the kind of each segment; the water entering by the tree, on a small made-up network (a tributary into a side channel, a side channel into another, a connector, a segment nothing enters, a child with no published flow, one with no lookup row, a segment off the tree); the width share at both exponents, its bounds and a missing width; the routed value classed as the river's, the entering water's, both, neither, zero or not comparable
- [x] `scripts/side_channel_flow_lib.R` (`scf_*`): one kind per segment (side channel; connector; waterbody connection; other), from edge type and whether the segment sits in a polygon of another watershed code. Side channel: 1100, 1150, 1300, 1350, 2300, and 1475 (a line down a lake's arm) as its own line in the tables. Connector: 1400 and 1410. Waterbody connection: 1450. Other: 1000, 1050, 1200. The table is kept by edge type, by same watershed code or another, and by on the tree or not, so research's split and the backlog's, which differ in 1475, 2300 and 1450, are both sums of its cells. An edge type not listed stops the run, and each kind's total is checked against the cells it is made of
- [x] The walk's rules, each with a test: it stops at the first own-line segment and takes its published default; it passes through an off-line segment and through one with no lookup row (2,941 on the tree); nothing entering is 0 water and counted apart, out of every ratio; off the tree is `NA`; a missing flow among those entering makes the sum `NA`, not smaller. The land of the segments passed through is added up too, since its water is in no published flow that enters
- [x] The library added to `scripts/discharge_publish_own.R` here, and the script in Phase 2 once it exists, since the test wants every listed file on disk; `tests/testthat/test-publish_own.R` passes

## Phase 2: Which segments need a flow

- [x] `scripts/side_channel_flow.R`: every off-line segment read by watershed group on `WET_WORKERS` connections (4), with its kind, its place in the main-flow tree, the waterbody it sits in and its length. The whole tree's `linear_feature_id` and `downstream_id` are read, on a trial too, because 89 off-line segments have a stream entering from another watershed group. The live discharge build is read through the manifest, held to the digest its tracked report names at HEAD and verified before and after, as `scripts/segment_lut_area.R` does. The report names the main-flow tree and the lookup by md5 (`sla_tree_sql`, `sla_lut_sql`), and by an md5 of `linear_feature_id` and `downstream_id` made in the new library, since the first does not cover them and the script asks for `WET_FWAPG_COMMIT`, held to the live build's
- [x] Checks that stop a province run (a trial skips them and says so): 96,431 in all; 58,705, 8,126 and 29,600 by research's split; 65,634 on the tree, and 41,774, 13,514, 7,245 and 3,101 by the backlog's
- [x] Counted by kind, in segments and km: on the tree or not; a stream enters it (at least one segment draining straight into it is on its own line), only the segment above does, or nothing; the area entering by size (under 1 km², 1 to 10, over 10); in a river, lake or wetland polygon, or none. What each group means is said in the report: on the tree, with a stream entering, a temperature model on that network has the segment and some of its water is known; on the tree with nothing entering but the segment above, it only carries that on; off the tree, no model on that network has it, and a flow there serves a reader or a habitat model only. No threshold of size decides it
- [x] One line on what is outside the 96,431: 86,569 segments of the five side-channel edge types have no lookup row (134 on the tree), so read as missing
- [x] What each kind reads today: the default source, and how many have no value from routed PCIC, so read the river's flow; and that the scenario tree has no row for any of them

## Phase 3: What the flow is, by each estimate

- [x] **Routed PCIC as published.** Against routed PCIC at the river's segment as defined above, and against the routed flow that enters by the tree: how many are within 1 % of the river's, of the entering water's, of both or of neither, how many are zero, and how many cannot be compared (either side missing, or nothing entering), by kind. The share of local runoff there is made with the river's polygon area, so "the line's own water" is tested, not assumed
- [x] **The water that enters by the tree:** the published default flow of each own-line stream draining into the segment, added down the tree. At connectors, the published default over this, by size of the gap. Said beside it: routed PCIC on a stream partway up its own polygon has the known fault of a share taken further down the river, open in the fwapg fork
- [x] The walk's check, which stops the run, on a trial too: the same walk on the tree's areas, the area at the segments it stops at, plus the land of those it passes through, plus the segment's own `local_area_ha`, is its `upstream_area_ha` to 0.01 ha
- [x] **Waterbody connections** get no estimate of their own: the entering water and routed PCIC are reported there, and the report says whether they need a flow
- [x] **The width share:** bank to bank at 5 points a segment, for off-line side channels in a river polygon and for the river's segment as defined above, each to the banks of its own river polygon; the distance between the two; the share at exponents 1 and 2; how many side channels have no river polygon, so no mapped width. The check of the method, which stops the run: on type 1250 segments whose atlas width is the mapped one (`FWA_RIVERS_POLY`), the median of our width over the atlas's is within 2 % of 1, and nine in ten are within 20 %. Set here before any is compared; if the 5 points cannot meet it, use the atlas job's 30, never a wider limit
- [x] **The spread:** at segments where two or more estimates exist, each over the river's flow, and the largest over the smallest
- [x] **The gauges.** HYDAT and the three non-HYDAT registries searched by name and drainage area, the search and its near misses listed in the report. 08GE001 (Klinaklini West Channel, 1977 to 1984) beside 08GE002 (the main channel): the measured share by month, and by year for 1980 to 1982, the only years with every month at both, over the two channels' sum, and each estimate at its segment beside the measured mean. The report names the segment used, 86106629, where the snap puts the gauge, 217 m off; the line nearest the gauge (86106616, 11 m) has no lookup row and no value of any kind. It says the gauge ran 1977 to 1984 while its share was falling, and the estimates are for 1981 to 2010. One case, said as one
- [x] `WET_SCF_PLANT` faults (an edge type changed before the table is made, a child dropped from the tree, widths scaled before the atlas check, a pair's river width swapped for the side channel's, caught by holding each pair's width to that segment's own), each stopping the run at the check meant for it; reports under `<WET_DATA_ROOT>/logs/420/`. `WET_SCF_GROUPS=KLIN,QUES` is a trial. The kind fault is run on the province, where its check is
- [x] `data/checks/side_channel_flow.txt`, byte-identical on a rerun. Aim for about 2 minutes on 4 workers: the width check alone reads 185,157 segments, about a minute of it. Time the trial before the province run, and run the faults side by side within the same 4 workers

## Phase 4: Written down, and the question filed

- [x] `research/water_balance_method.md`: the finding, and the sentence that routed PCIC off its own line is the line's own water, corrected to what Phase 3 measures
- [x] `research/catchment_traits_segments.md` and `research/discharge_publish.md`: which off-line segments a model needs a flow at; what a row reads there
- [x] `research/README.md` and `CLAUDE.md`: the script, its report and its finding, in a few lines
- [x] Nothing under `R/`, `man/`, `inst/` or `vignettes/` is edited, and under `scripts/` only the two new files and `scripts/discharge_publish_own.R`: several of the rest are in the published trees' code lists. The same sentence in `scripts/pcic_routed_lib.R` is listed in the issue filed; `planning/backlog.md` is the next sweep's
- [x] File the issue a yes would open, naming move 60 and placed nowhere in the backlog: the owner's question from #420 with the options and what each changes for a reader, today's flow and the scenarios' both, the measured numbers, and a recommendation
- [x] If Phase 3 confirms that the published default on connectors is not the stream's own flow, file that as its own issue naming move 60, and the share's side of it in the fwapg fork, on the open issue there about the same share if it fits, else linked to it
- [x] #410 and #420 bodies brought up to what was found
- [x] `NEWS.md` bullet under the development heading; `Bump: patch` in the pull request

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the counts against numbers measured apart; the width method against the atlas table's mapped main-flow widths; the walk against the tree's own upstream area; each planted fault stops its check; two runs give one report, byte for byte. If the live discharge build changes before the merge, merge `origin/main` and run again, since the report names the build.
