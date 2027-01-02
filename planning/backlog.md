# wet backlog: move order

**Verified:** 2026-11-10 against 35 open issues · **Produced by:** a read of every open issue
body (`gh issue list --state open`) and its comments · each older premise grepped against the
tree at b783bc9 (#55: `R/wet_station_snap.R` still says `fresh::frs_point_snap()` wraps the snap;
#74: `data-raw/segment_vignette_data.R` and `data-raw/segment_vignette_map.R` load httpfs without
installing it; #51: `scripts/wb_inputs.R` and `scripts/wb_term_diagnose.R` drop only NA periods;
#108: the live manifest, built 2026-10-24 at b4bbc50, gives the clamp but not the February fold;
#23: the CGIAR and DEM cache keys hold the grid and method only) · the province run key
(`scripts/wb_province.R` hashes the input file names) and `scripts/wb_score_md5.R`'s hashed files,
which decide which changes stale the fit · open issues and pull requests in crate, fwapg, knowledge
and link on each batch's subject

**Verified:** 2026-11-22 against 24 open issues · **Produced by:** a read of every open issue the file did
not place (#171, #176, #177, #178, #181, #182) and its comments, and #67, open after move 4 merged · each premise
grepped against the tree at ddfae39 (#171: `scripts/segment_daily_output.R`'s `own` still lacks `R/wet_segment_daily.R`,
`scripts/vignette_data_lib.R` and `scripts/segment_group.R`; #177: neither segment reader returns `pick`) · the
research-file size and section check (four files flagged as grown into logs: `water_balance_method.md`, `discharge_publish.md`,
`station_flow_departure.md`, `monthly_error.md`) · open issues and pull requests in knowledge, fwapg and fresh on each
new batch's subject

**Verified:** 2026-11-23 against 34 open issues · **Produced by:** a read of every open issue the file did
not place (#190, #191, #192, each split from move 8 at its plan gate) and its comments, and #144's body, edited at the
same gate to say it was split from move 8 too · each premise grepped against move 8's branch (`research/station_sources.md`,
"Two copies that part in 2021" and "Also found"; `R/wet_station_select.R` leaves out stations with no HYDAT regulation
record) · the tree unchanged since ddfae39 but for this file · the research-file size and section check (the same four files flagged,
each already carried by #181, #183, #184 or #185) · open issues and pull requests across the organisation on the provincial
portal, Hakai, station regulation and the station list (none outside this repository)

**Verified:** 2026-11-25 against 25 open issues · **Produced by:** a read of every open issue the file did
not place (#44, #178, #190, #192, #198, #199, #202) and its comments · move 7's wait read against
`research/pcic_channel_scale.md`, whose verdict (2026-11-23) is in: the coast, Columbia and Peace build on CMIP6 routed
through fwapg's crosswalk, the Fraser falls back to CMIP5 gridded, to be scored first, so move 7 opens · the
research-file size and section check (six files flagged; three new issues filed for the three no issue carried: #205 `pcic_hydrology.md`
and #206 `fwapg_mad_method.md` by age, #207 `station_sources.md` by size) · open issues and pull requests across the
organisation on Hakai, the Aquarius portal, the zone adjustment, non-HYDAT donors and the publish chain (none outside this
repository)

**Verified:** 2026-11-26 against 43 open issues · **Produced by:** a read of every open issue the file did
not place (#4 and #205, left open in batch 10 when move 7 merged; #213 to #219 and #222 to #227; #232 and #233, split
from move 17 while the pass was open) and its comments · each premise read against the tree at faf26fd (#224:
`R/wet_temp_daily.R` takes `avg()` twice with no order; #226: `data/checks/wb_term_diagnose_20260717.txt` names the old
cache key; #227: `R/wet_station_list.R` documents `hydat_site` and no join) · #213 closed by its own pull request (PR
#231) before the file was written, so the two moves that read what it built are open · the research-file size and section check (five
files flagged, each already carried by #181, #183, #184, #206 or #207) · open issues and pull requests across the
organisation on water temperature, the stream network check, daily air temperature and the station registries: the
network check on every watershed group is still open on the fwapg fork, which move 23 waits on, and cd has an open
defect on areas over sea cells, which batch 23's edges will meet

**Verified:** 2026-12-02 against 40 open issues · **Produced by:** a read of every open issue the file did
not place (#44, left open in batch 18 when move 16 merged; #244 to #249, #251 to #253, #258, #261 and #263, filed since
the last pass; and #215, #217 and #232, left open by the moves that carried them) and its comments · the merged
pull requests of the moves the file still showed open: move 19 (PR #256), move 21 (PR #259) and move 22 (PR #254) merged
and are ticked here; move 12 (PR #262) did four of its five files, and #189 stays open with #261 as its one member (the
owner, 2026-11-28); move 26 (PR #250) did #233, and #232 waits on the province republishing its 2019–2021 archive (the
owner, in #242) · each premise read against the tree at 1afc90d (#76: `wet_station_snap()` breaks its own ties, and the
fwapg fork's tie-break in `fwa_indexpoint()` it waited on was closed on 2026-11-19; the owner deferred its one effect,
08KD006's new snap, to the next HYDAT release's refit on 2026-10-27 (#133), so it stays a single; #247:
`scripts/temp_fill_validate.R` and `research/station_temperature_fill.md` still state the 59.95° N edge) · the research
check (six files flagged: `water_balance_method.md` is #261's; `runoff_prior_art.md`, by age, gets a re-verify
issue in batch 33; `chinook_sites.md`, `discharge_publish.md` and `station_sources.md`, by words alone, were consolidated
between 2026-11-26 and 2026-11-28 (moves 17 and 12), and the method move 12 recorded keeps known facts over the word count; and `temperature_bayesian_alignment.md`, by
words alone, is one row per modelling choice, held to its lines by a check script: no issue for those four) · open issues
and pull requests across the organisation on the zone adjustment and the publish chain, GEOGLOWS, terra's exact extract,
logger temperatures and per-segment traits: cd's cell
elevation (which #246 waits on) is open in cd, and crate has an open rename of the source family its schema IDs carry,
which batch 37's dataset ID meets · #255

**Verified:** 2026-12-04 against 45 open issues · **Produced by:** a read of every open issue the file did
not place (#274, filed by move 32; #276 and #277, filed by move 20) and its comments · each premise read against the
tree at 7af3553 (#274: `wet_timebase()` in `R/wet_segment_monthly.R` stops on any timebase but `monthly` and `daily`;
#276: `scripts/temp_baseline_lib.R`'s `tb_code_files` names `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R`,
which move 20's pull request (PR #278) edits, and the baseline scripts and `scripts/temp_fill_parity.R` read the
October caches by name; #277: the live test in `tests/testthat/test-wet_station_daily.R` reads 08EE013, Buck Creek, not
08EE004 as its body said, and expects all three sources) · the open moves' branches: move 26's claim names the branch
of its first pull request, merged on 2026-11-28 (PR #250), and batch 30 has no branch yet; moves 28 and 32 are in
flight, and move 20's pull request edits `R/wet_temp_fill.R`, which move 32's catchment build guards, so that build runs
after it merges (it merged on 2026-12-04, before this pass was written, closing #222, #224, #236 and #247) · the air temperature tree is built and not uploaded (its build report cannot read its live
manifest), which #274's edit to `R/wet_db_load.R` meets · the research check (seven files flagged:
`water_balance_method.md`, by words alone, was consolidated by move 12 and verified 2026-12-03; `runoff_prior_art.md`, by
age, is #265's in batch 33; `chinook_sites.md`, `discharge_publish.md`, `station_sources.md` and
`temperature_bayesian_alignment.md`, by words alone, as the last pass found: no issue for those five; and, after move 20's merge,
`station_temperature_fill.md`, by words alone, grown by that pull request and verified by it on 2026-12-03: no issue
filed, since the owner's go covered none, left for the next pass) · open issues and
pull requests across the organisation on catchment traits, the database loader, the temperature baseline and ECCC's
real-time feed: none outside this repository bears on the three; the network check move 23 waits on and cd's cell
elevation (#246) are both still open · #279, filed since the report, is left for the next pass · #275

**Verified:** 2026-12-04, a second pass, against 47 open issues · **Produced by:** a read of every open issue the file
did not place (#279, filed on the owner's decision at a plan gate in link; #282; #283, filed by move 32; #284 and #285,
filed by move 28) and its comments · each premise read against the tree at 05072d9 and against the branches of moves 28
and 32 (#283: `scripts/air_publish.R` still takes `ST_Transform(..., 4326)` of each midpoint, and move 32's branch defines
`trait_point_pipeline` in `scripts/segment_traits_lib.R`, which is not on the default branch yet; #284 and #285: move
28's branch edits `research/monthly_error.md` and `research/water_balance_method.md` and none of the four article
bundles, and `scripts/runoff_products_compare.R` and `scripts/wally_compare.R` each hold `inst/vignette-data/monthly_values.rds`
to the fit's held-out annual, which only batch 40 rebuilds, so that report's rebuild (move 29's, now move 40's) waits on move 34; #282: eight archive READMEs name
the internal repository the research check lives in or its script, and 66 lines across 43 archived planning files name
the repository, beside absolute local paths in 54 lines) · the air tree is built and not uploaded (its build
report cannot read its live manifest), which #283's edit to `scripts/air_publish.R` meets as #274's edit to
`R/wet_db_load.R` does · the research check (the same seven files flagged as the last pass found:
`runoff_prior_art.md`, by age, is #265's; the other six by words alone, each organised by topic around the current
state and verified since 2026-11-27, `station_temperature_fill.md` among them, whose sections batch 36 rewrites: no
issue) · open issues and pull requests across the organisation on the minimal network, the air tree and zone blending:
knowledge has an open retune of its flow thresholds on wet's discharge on the minimal network, and link's move whose
plan gate asked for #279 is in flight; both bear on batch 42, and nothing outside this repository bears on the others · at
the go (2026-12-05), move 32 had merged (PR #287): `trait_point_pipeline` is on the default branch, #270 is closed, and
#249 stays open until its tree's upload, so it is placed as a single · in review, move 31 had merged (PR #289): #269
and #251 are closed, and #276 and #253, each its own pull request planned in its body, are placed in moves 37 and 38
(the owner, 2026-12-05) · then move 28 merged (PR #288) without its upload: #266 is closed, and #263 and #44 stay open
until the upload, so they are placed as singles · move 33 was in flight (PR #290, batch 38 alone), so batch 41 is carried
by a move of its own, 39, and batch 38's Touches gain the files that pull request also edits, its archive among them (the owner, 2026-12-06) ·
move 29 went in flight with two pull requests, the first (PR #298) closing #267, and the second filed as #297, which the
owner placed in a move of its own, 40, taking the waits the pass had given move 29 (2026-12-06) · #286

**Verified:** 2026-12-07 against 52 open issues, re-listed at the go on 2026-12-11 against 48 · **Produced by:** a read
of every open issue the file did not place (#301, split from move 36; #302, filed by move 39) and their comments · each
premise read against the tree at 9018a94 and against the branches of moves 36 and 39 (#301: move 36's pull request, PR
#303, rewords the eight archive READMEs and adds a `CLAUDE.md` line for new ones, the owner's answers at its gate on
2026-12-07; #302: move 39's branch sources `scripts/segment_traits_lib.R` from `scripts/air_publish.R` and adds it to
`air_code_files`, so the edit #302 asks for would stale both trees' code lists, as move 39's pull request, PR #306,
merged) · between the report and the go, moves 35 and 36 merged (PRs #304 and #303), closing #279, #282, #292 and
#293; batch 41 gained the files move 39's pull request, PR #306, edits, so the moves not yet started that edit them wait
on move 39; PR #306 then merged during this pass's review, closing #296 and leaving #283 open until the air tree's upload
(a single); move 33 is in flight (PR #290) · the research check (eight files flagged: the seven
the last pass found, each settled there, and `station_water_temperature.md`, by words and by age: its header date is
2026-10-06, and only its logger and duckdb sections were re-verified since; #113 and #215 name the file for the duckdb
note and the logger rows only; a consolidate and re-verify issue is filed as #309) · open issues and pull requests across
the organisation on the air and catchment trees' points and on the archive's wording: none outside this repository ·
#305

**Verified:** 2026-12-13 against 50 open issues · **Produced by:** a read of every open issue the file did not place
(#309, filed by the last pass) and its comments · its premise read against the tree at 27dab75
(`research/station_water_temperature.md` still dates its first four sections 2026-10-06, while `R/wet_temp_daily.R` last
changed on 2026-12-05 and the two reports the file cites were written on 2026-10-06) · the open moves' claims: move 26's
names the branch of its first pull request (PR #250), merged on 2026-11-28 with no pull request open from it since, so this
pass releases the claim and move 26 is the next free move; move 33's pull request (PR #290) is built and held until the two
trees' uploads · nothing merged since the last pass's go but PR #306, which that pass records, and its own pull request (PR #310) · the research check
(the same eight files flagged as the last pass found, each settled there: `station_water_temperature.md` is the file this
pass places, and `runoff_prior_art.md` is batch 46's) · open issues and pull requests across the organisation on the station
water temperature archive: the archive's repository has one open on a sync that could delete prefixes held only in the
bucket and one on provisional daily flows changed after archiving; neither changes the temperature read · #311

**Verified:** 2026-12-14 against 52 open issues, re-listed at the go on 2026-12-14 against 54 (#316 and #317, filed
since the report, left for the next pass) · **Produced by:** a read of every open issue the file did not place
(#312, filed on 2026-12-14 after the last pass's report and before its build filed move 43's umbrella, and naming move 43's
member, whose batch leaves `CLAUDE.md` and the research index alone) and its comments · its premise read against the tree at cefa3c0 (`CLAUDE.md`'s "Data Sources" gives the
water temperature archive 306 stations, measured 2026-10-03, while `research/station_water_temperature.md`'s duckdb note
read 344 stations over 2002–2025 on 2026-12-03; the file's row in `research/README.md` names none of its logger sections)
· nothing merged since the last pass but its own pull request (PR #314) · the open moves' claims: moves 26 and 43 are
claimed, move 43's build open as PR #318 and move 26's under way on its branch; move 33's pull request (PR #290) is held
until the two trees' uploads ·
moves 24 and 25 no longer wait on PCIC's answer on bulk reads: none had come by mid-December 2026, the date the owner set,
and how PCIC's paths are read is settled when each move is planned (the owner, 2026-12-14) ·
the research check (the same eight files flagged as the last pass
found, each settled there) · open issues and pull requests across the organisation on the station water temperature
archive: the archive's repository has nothing new since the last pass, and its two open issues on the subject (a sync that
could delete prefixes held only in the bucket, provisional flows changed after archiving) change nothing in the
temperature read · #315

**Verified:** 2026-12-15 against 59 open issues · **Produced by:** a read of every open issue the file did not place
(#316, #317, #319, #321, #325, #330, #331, #332, #333, #334, #335, and #336, filed during the pass) and their comments · each premise read against the tree
at d7e3573f (#317: `R/wet_temp_daily.R` still gives UTC-7 as "the Peace and parts of the Kootenays"; #319: the comment
above `wet_provisional_daily()` in `R/wet_station_daily.R` still says every stamp is 08:00 UTC, local midnight; #316:
`scripts/departure_site.R` and `scripts/departure_donors.R` still read `sources = "hydat"`, and 08JC017 or 08NJ168 is named in
Naver Creek's site reports, the donor report and the per-year PCIC report; #335: the regulation report still names the
catalog digest of the build before the blended one; #334: both headers and the `zp<k>` line unchanged) · the three
published trees: the blended discharge build (a1f0a66c), the air tree rebuilt with the pinned point (cb9767d6) and the
catchment tree (930a3e36) were uploaded on 2026-12-15, and their tracked reports record each live, so move 42 no longer
waits, move 33's pull request (PR #290) merged after them (closing #280 and #274), #263, #44 and #283 have no ask left, and #249
has one, the reader timed over HTTPS · ECCC now serves HYDAT 2026-10-19, and no move refits on it, the trigger the owner set for #76
on 2026-10-27 · #325 was planned and built on its own branch outside any move, its pull request opened during the pass (PR
#337) · #316 reads provincial days, which `scripts/departure_site.R`'s registered rule ("HYDAT approved days only") and the
donor rule both exclude · the open moves' claims: moves 34 and 37 are claimed and under
way, their pull requests open (PR #338, PR #340) · the research check (seven files flagged, each settled by an earlier pass; `station_water_temperature.md` is no longer
flagged after move 43) · open issues and pull requests across the organisation on the new subjects: the organisation's
stream temperature issue reads the same roadmap as #214; the floodplain collection's repository has open work on a
layer audit and side channels, none on an upstream share; the water temperature archive's repository has no open work on
its stamps · #339 (`wet_station_daily()` reads an all-zero provisional discharge record as flow) was filed after the
report and is left for the next pass; it edits `R/wet_station_daily.R`, which batch 52 (move 44) also edits ahead of
batch 53's donor rerun · #329

**Verified:** 2026-12-16 against 56 open issues, re-listed at the go on 2026-12-17 against 53 (#276, #294 and #312 closed
since the report, by move 37's pull request) · **Produced by:** a read of every open issue the file did not place
(#339, #344 and #345, filed since the last pass's report) and their comments · each premise read against the tree at
33f396ea (#339: `wet_provisional_daily()` in `R/wet_station_daily.R` returns every provisional day as read, an all-zero
record included; #344: the `**Issues:**` list in the header of `research/discharge_publish.md` names no #274, while its "A dataset
with no time column" paragraph cites it; #345: `wet_snap_lake()` in `R/wet_station_snap.R` computes `lake` on every picked
candidate without reading `accepted`, which `wet_snap_pick()` has already set, so a refused snap carries a flag computed for
another stream; wet's analyses read `lake` only on accepted snaps) · since the last pass, move 34 merged (PR #338), the last pass's own pull request (PR
#343) and, after the report, move 37 (PR #340); #325's pull request (PR #337) is open, and moves 24 and 38 are claimed · on #325's branch `R/wet_station_daily.R` is one of the files its inputs cache
is keyed on, so once PR #337 merges any edit batch 52 makes to it stales #325's three reports and the cache move 45 reads:
move 44 now waits on PR #337 too · the research check
(the same seven files flagged as the last pass found, each settled by an earlier pass; `runoff_prior_art.md`, by age, is
#265's in batch 46) · open issues and pull requests across the organisation on the provisional discharge archive and the
station snap: the water temperature archive's repository has one open issue on its discharge parameter, on stored
provisional values replaced after archiving, and none on all-zero records or day stamps; knowledge's low-flow work in
life-stage windows, merged on 2026-12-17 after the report, reads `wet_station_snap()`'s `lake`, setting it to `NA` where a
snap is refused, so batch 56's choice reaches it and either leaves that harmless · #346

**Verified:** 2026-12-19 against 53 open issues · **Produced by:** a read of every open issue the file did not place
(#348 and #351, filed since the last pass's report, both by move 38's build) and their comments · each premise read
against `origin/main` at 4d4a5161 and move 38's branch (PR #349): #351: `routed_own_line_sql` in `scripts/pcic_routed_lib.R` is the
own-line test, which `scripts/temp_baseline_traits.R` does not make, and move 38's third review round names the three kept
gauges it fails (08MH141, 08KH006, 08NM050), two of them side channels carrying under a fifth of their segment's
observed flow by `research/water_balance_method.md`; #348: on `origin/main` the Nechako placement file still places
NHG_01FW014 by the nearest leg on a 0.06 km² trickle 78 m away, and move 38's branch leaves it unplaced with its reason ·
both edits reach move 38's logger pool rule, which holds the gauge frame's key and one md5 over the series' files, the
placement file among them, so after move 38's merge either is a dated amendment to that rule, and one amendment serves
both; the frame script and the frame report are in the catchment tree's code list, so a frame change stales that tree ·
since the last pass, move 24 merged (PR #350); PR #337 (#325) and move 38's pull request (PR #349) are open, and moves 44
and 45 still wait on PR #337 · the research check (the same seven files flagged as the last pass found, each settled by
an earlier pass) · open issues and pull requests across the organisation on side channels and on the Nechako logger: the
fwapg fork has open work on side channels, asking among other things whether some side-channel codes are wrong, which
bears on why a gauge's segment reads as off its own line and which the new move does not wait on; knowledge's age-0
length work reads station temperatures and none of the placement; nothing open on the Nadina River's loggers · #352

**Verified:** 2026-12-20 against 42 open issues · **Produced by:** a read of every open issue the file did not place
(#355, filed on 2026-12-19 by move 40's plan) and its comments · its premise read against `origin/main` at da2d8d91
(`scripts/pcic_coverage.R` and `data/checks/pcic_coverage_20260717.txt` still print "GEOGLOWS v2: no report scores it
yet") and against move 25's branch, which already replaces the line in the script and plans the report's rerun, under
the owner's answer at its plan gate (2026-12-19) that its pull request closes #355 too, so #355 joins batch 27 and the
batch's Touches gain the files that branch edits · since the last pass's report, its own pull request (PR #354), move 38
(PR #349), move 40 (PR #356), move 41 (PR #357) and move 42 (PR #358) merged; PR #337 (#325) is still open, so moves 44
and 45 still wait on it; moves 25 and 46 are claimed, move 25 building on its branch and move 46 parked · the research
check (seven files flagged, by words alone: the six an earlier pass settled, and `station_water_temperature.md`, at 3,045
words after move 38's logger edits and re-read by move 43 on 2026-12-14, settled by the same method, so no issue;
`runoff_prior_art.md` is no longer flagged after move 40) · open issues and pull requests across the organisation on
GEOGLOWS and the PCIC coverage report: none outside this repository bears on #355; the fwapg fork's open question on
routing PCIC's flow on the FWA bears on scenarios, not on the line · #113's upstream report was closed as fixed on
2026-11-19, the fix shipping in duckdb-r 2.0.1 (released 2026-11-25), so no reply is owed; its retest and the research
note's update remain · #359

**Verified:** 2026-12-21 against 42 open issues · **Produced by:** a read of every open issue the file did not place
(#361, filed by move 46; #363 and #364, filed from knowledge's segment low-flow run) and their comments · each premise read
against `origin/main` at a121b47c (#361: `wet_station_snap()` keeps the candidate with the smallest absolute log area ratio,
and `data/checks/temp_baseline_own_line.txt` records the three temperature gauges it names; #363: `wet_traits_catalog_url`,
`wet_catalog_verify()` and `wet_catalog_digest()` are internal, and of the three readers' catalogue functions only
`wet_catalog()` is exported) · #364 measured in the published catchment tree's BULK part (built 2026-12-04T22:59:28Z)
against the local fwapg: along the upper Bulkley, five double-line main-flow segments between route measures 215,473 and
219,823 m read 1,103 km², among segments reading 1,050 to 1,056 below and 886 above, because the stream-to-watershed
lookup gives them a river polygon of the Bulkley coded at a local code downstream of their own; so the outliers read high,
not low as the issue has it, and a running maximum taken downstream would keep the wrong values · the open moves: PR #337
(#325) is still open, so moves 44 and 45 still wait on it; move 25 is claimed and building; move 46 merged (PR #362); the
fwapg fork closed its network check on every watershed group on 2026-12-21, so move 23 opens, still waiting on move 45 · in
review, the snap reads each candidate's area through the same lookup (`R/wet_station_snap.R`), so batch 60's measurement
decides part of batch 56's rule, and moves 44 and 45 wait on move 47 · the
research check (the seven files the last pass settled, flagged by words alone: no issue) · open issues and pull requests
across the organisation on the snap, the watershed lookup and the catalogue: the fwapg fork has open issues on stream
segments the lookup has no row for and on side-channel codes, which bear on #361's second cause and on #364's lookup;
knowledge's low-flow work that reads the catalogue internals is closed, its script in place · re-listed before writing
(2026-12-22 UTC): the same 42 issues open, PR #337 not merged · #365

**Verified:** 2026-12-22 against 45 open issues · **Produced by:** a read of every open issue the file did not place
(#368, filed by the last pass's review; #370, filed while move 47 was planned) and their comments · each premise measured
at 01ae2839 (#368: 37 files outside `publish_own` have changed since both table reports' commits, and none of them is sourced
by `scripts/segment_output.R`, `scripts/wb_output.R`, `scripts/segment_daily_output.R` or what those source, nor holds a
function they call, directly or through another function under `R/`; #370: the run key worked out from today's code and the
cached inputs' names is `042b51cc4a`, no scoring file has changed since the fit was made, and what was removed with the run
is its whole directory, the fit's `output/`, `segment/` and `segment_daily/` included, while the published `fits.rds` and a
copy of `aet_winner.txt`, `shape_daily.rds` and the shipped variant's held-out files are held) · the open moves: move 47 is planned
and parked with its forks before the owner; PR #337 (#325) is open and now conflicts with main, so moves 44 and 45 still
wait on it; move 25 is claimed and building · the singles that wait on something outside this file: nothing they wait on has
moved · the research check (the seven files the last passes settled, flagged by words alone: no issue) · open issues and pull
requests across the organisation on the discharge build and the province run: none bears on either issue · re-listed
before writing (2026-12-22 UTC): the same 45 issues open, PR #337 not merged · #369

**Verified:** 2026-12-24 against 42 open issues · **Produced by:** a read of every open issue the file did not place
(#373 and #374, both filed on 2026-12-22 by move 47 to build the rule the owner chose there, and split from it, so each joins
a move other than that one) and their comments · each premise read against `origin/main` at 312a0f2d
(`data/checks/segment_lut_area.txt` gives every count both issues quote; `scripts/segment_lut_area_lib.R` holds the rule and
nothing published applies it; both live manifests are the ones that report read; #374's wait on #370 is met, the shipped
run made again by move 48, without its segment tables) · found by the read: `scripts/segment_lut_area.R` takes the
published area from the catchment tree's `log_area` for the flow counts too, so once that tree is rebuilt the script can no
longer count the flow tables' case, which batch 63 settles before batch 64 needs it · since the last pass, moves 47 (PR #375) and 48 (PR
#376) merged; move 25 is claimed, its last requests (the outlet listings) about 85 % in, and nothing on its branch names either issue; PR
#337 (#325) is open, unchanged since 2026-12-15 and in conflict with main, so moves 44 and 45 still wait on it and move 23
on move 45 · the singles that wait on something outside this file: nothing they wait on has moved · the research check (the
same seven files flagged as the last pass found, by words alone, each settled by an earlier pass: no issue) · open issues and pull requests across
the organisation on segment area, the watershed lookup and the two trees' schemas: the fwapg fork has open issues on
streams the lookup has no row for, which are outside this rule, and a rebuild of the lookup that follows its fix would
change the counts both batches must reproduce, so each names the lookup and the main-flow tree it read; crate has nothing
open on either schema but its open rename of the source family the schema IDs carry; knowledge has open work on a script that
reads the catchment tree and records its build · re-listed before writing (2026-12-24 UTC): the same 42 issues open, PR #337 not
merged · #377

**Verified:** 2026-12-26 against 39 open issues · **Produced by:** a read of every open issue the file did not place
(#382, filed on 2026-12-26 by move 25 to build the scenarios its two checks cleared, and split from it, so it joins a move
other than that one) and its comments · its premises read against `origin/main` at 6707a795: `data/checks/scenario_basis_20260717.txt`
gives the checks' numbers and `research/pcic_channel_scale.md` the transfer cost; the 1981–2010 files of all 12 CMIP5 runs are cached (720 files, 10.6 GiB), and the three later
periods are 2,136 more, about 31 GiB at the same size; fwapg's crosswalk job takes a model and a scenario already, still
fetches three batches at once with no pause between requests, and stops at more than 100 outlets with no series, so
TaiESM1 stops it; what #382 does not say, read for this pass: the loader refuses a scenario with
two default rows for one segment and month, and the segment reader one with two rows from one source, so neither takes
several periods in a scenario as it stands, which the batch says · since the last
pass, moves 49 (PR #381) and 25 (PR #383) merged, so nothing move 50 waits on is left; it is claimed, and its plan is written with nothing built; PR
#337 (#325) is open, unchanged since 2026-12-15, so moves 44 and 45 still wait on it and move 23 on move 45 · the singles
that wait on something outside this file: nothing seen to have moved · the research check (the same seven files flagged as the last
pass found, by words alone, each settled by an earlier pass: no issue) · open issues and pull requests across the
organisation on scenarios and PCIC's routed runs: the fwapg fork has none for running the CMIP6 runs through its job, and an
open question on routing PCIC's flow on the FWA instead, which could replace that job if PCIC publishes gridded runoff for those runs; cd has an open exploration of future
climate that asks to share scenario names, periods and models with wet; crate has none · re-listed before writing
(2026-12-26 UTC): the same 39 issues open, PR #337 not merged · #384

**Verified:** 2026-12-27 against 40 open issues · **Produced by:** a read of every open issue the file did not place
(#387, #388 and #389, filed on 2026-12-26 by move 50 and split from it, so each joins a move other than that one; none has a
comment) and of the singles · each premise read against `origin/main` at e6e4ae5a: #387's counts are
`data/checks/segment_lut_area.txt`'s and `research/discharge_publish.md`'s, and what it waits on, the fwapg fork's issue on a
segment's share of local flow, is open with no pull request; #388 had `fwapg.mainflow_tree_area_polygons` listing the polygons
above each segment, but the table gives a polygon to one segment at most, and what is above a segment is found by walking the
tree; #389 had the fit's depths over the stations file's area, but `scripts/wb_cv_lib.R` takes them over the province run's
accumulated area at the gauge's polygon, and the four scripts it names all take that area from there (both bodies now say so) · ECCC serves HYDAT
2026-10-19 (its download page, read 2026-12-27), and no backup of it is kept yet; #76 and #334 were left for that refit, and #389
needs the same rescore, so the three make a batch · since the last pass, move 50 and PR #337 (#325) merged, so moves 44 and
45 no longer wait on that pull request; moves 44 and 51 are claimed, each with its plan parked and nothing built, so neither
takes a fold · the singles that wait on something outside this file, read again on 2026-12-27: the province's archive for 2019 to
2021 is unchanged (#232, its header still dated 2023-06-09), and the open work #111, #137 and #246 wait on is still open · the
research check (eight files flagged: seven by words alone, each settled by an earlier pass, and `station_snap.md` by age, which
batch 56 edits: no issue) · open issues and pull requests across the organisation on segment area, runoff depth and
the published flow: four sibling repositories each hold an open issue to load the build of 2026-12-27 again, so every upload
costs each of them a reload, and batches 67 and 68 each weigh sharing one · #391

**Verified:** 2026-12-29 against 30 open issues · **Produced by:** a read of every open issue the file did not place
(#332, taken out of move 45 at its gate; #398 and #399, filed by move 51; #401, filed by move 45; none has a comment) and of
the singles · each premise read against `origin/main` at b8fc19d0: #398's row counts follow from the 1,011,999 Fraser segments with a
value, the loader's and the reader's stops are where it says, and the published schema (crate 0.28.0) asks for exactly one default
row per segment, month and scenario; #399's 16 whole runs and TaiESM1's 14,577 missing coast outlets are
`data/checks/scenario_basis_20260717.txt`'s; #401's gains are `data/checks/temp_seasonal.txt`'s and
`data/checks/temp_holdout_sensitivity.txt`'s · measured for #401, days alone and no score: 154 of the baseline's 209 stations
have the whole 2026 season (March to November, no gap over two days) in the water temperature archive, and the daily air cube
has no 2026 yet, since a year appears about two months after it ends · since the last pass, moves 44 (PR #397), 45 (PR #403), 51 (PR #400)
and 52 (PR #402) merged; moves 23 and 53 were claimed when this was read, so neither takes a fold · what waits outside
this file, read again on 2026-12-29: the fwapg fork's issues on a segment's share of local flow (move 54) and on the CMIP6 runs
(#399) are open with no pull request, the open work #111, #137, #246 and #332 wait on is still open, and the province's
archive for 2019 to 2021 is unchanged (#232, its header still dated 2023-06-09) · the research check (the seven files the last
pass found, flagged by words alone, each settled by an earlier pass: no issue) · open issues and pull requests across the
organisation on scenarios and on air2stream: cd's exploration of future climate is open and asks to share scenario names,
periods and models · #404

**Verified:** 2027-01-01 against 34 open issues · **Produced by:** a read of every open issue the file did not place
(#405, filed by move 53; #409; #410, filed beside move 55; #411, #412 and #413, filed by move 23 and split from it, so each joins
another move; none has a comment) and of the singles · each premise read against `origin/main` at 34949689 (only the conventions in `CLAUDE.md` have changed since): #409 names five
defaults, and things it does not name compare with them (three of the four publish libraries, two checks in `vignettes/segment-discharge.Rmd`, one
test, and four scripts that ask whether the live build is being read); both addresses answered a range request for each of the four manifests with the
same ETag and size; #405's two calls are in `R/wet_hydat.R`; #410's third question is largely answered already, since
`research/catchment_traits_segments.md` counts 65,634 main-flow tree segments on another line's polygon (counted again in the
database, the same), and the three gauges it offers as evidence were snapped to a side channel and measure the river
(`data/checks/station_snap_compare_20260717.txt`); #411's 28 sites share no segment with each other, and the kriging's guard refuses any network but the one
its recovery ran on; #413's chain already shows every input in place · since the last pass, moves 23 (PR #414) and 55 (PR #415)
merged; move 53 is claimed and building on its branch, so it takes no fold · what waits outside this file, read on 2027-01-01:
the fwapg fork's issues on a segment's share of local flow (move 54) and on the CMIP6 runs (move 56) are open with no pull
request, the open work #111, #137, #246 and #332 wait on is still open, and the province's archive for 2019 to 2021 is unchanged
(#232, its header still dated 2023-06-09) · the research check (eight files flagged by words: the seven an earlier pass settled,
and `pcic_scenarios.md`, grown by move 55 and verified by it on 2026-12-31, each section a topic's current state: no issue) · open
issues and pull requests across the organisation on the published address, side channels and stream networks: the fwapg fork has
open work on publishing each watershed group's network files, which batch 76 meets, and on which channel the land beside a side
channel drains to, which bears on batch 77 · #416

How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
a blocker outside this file (the owner, another repo, a PR, a count).
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and leaves it out of this file: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than the one it was split from.
`/gh-pr-merge` step 9c ticks the move on merge, and opens a move `**waiting** on PR #N` (this
repo's PR, and no other condition) when that PR merges; `/compact-prep` names the next, skipping a
move whose `waits on` names a move not yet ticked. A plan that defers one of its batches sets that
section's first line to `- [ ] Not yet in a move`: the tick leaves it open and says so, and `next`
names it once the move is done, for the next pass to place. A `NONE` from
the next-move check that names batch sections means those batches have no move yet, and a
plain `NONE` is not the end either while an open issue is named nowhere here (`/compact-prep`
counts them): run `/backlog-sweep` again, the backlog is not finished.

## Moves

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| - [x] 1 | #163 | 1, 2: province inputs and run comparison, the fit's own rules (6 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/170 | — | — | — |
| - [x] 2 | #164 | 3: the published build's record (4 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/172 | — | — | — |
| - [x] 3 | #165 | 4, 5: article bundles and maps, docs (4 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/173 | — | — | — |
| - [x] 4 | #166 | 6: monthly error at the gauges (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/175 | — | — | — |
| - [x] 5 | #167 | 8: PCIC's per-year files at the sites (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/180 | — | — | — |
| - [x] 6 | #168 | 9: the channel-scale pilot (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/193 | A | — | opus |
| - [x] 7 | #169 | 10: scenarios and coverage (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/228 | A | 6 | fable then opus |
| - [x] 8 | #179 | 7: stations beyond HYDAT (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/194 | B | — | opus |
| - [x] 9 | #186 | 11: the readers return pick, one list of non-inputs (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/197 | C | — | sonnet |
| - [x] 10 | #187 | 12: Swift and Naver creeks under their own windows (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/212 | D | 18 | opus |
| - [x] 11 | #188 | 13: small-basin error and the zone adjustment (4 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/200 | E | — | fable then opus |
| - [x] 12 | #189 | 14: research files around the current state, the water balance file (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/272 | D | 10, 18 | opus |
| - [x] 13 | #195 | 15: second sources for the provincial stations (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/201 | B | 8, 9 | opus |
| - [x] 14 | #196 | 16: regulation per non-HYDAT station (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/203 | B | 13 | fable then opus |
| - [x] 15 | #208 | 17: re-run the segment chain and a publish BUILD after 0.4.40 (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/260 | F | — | sonnet |
| - [x] 16 | #209 | 18, 28: zone adjustment candidates, the term check rerun (4 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/264 | F | 15 | fable then opus |
| - [x] 17 | #210 | 19: provincial station records, current copy and Hakai's early years (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/234 | B | — | opus |
| - [x] 18 | #211 | 20: natural non-HYDAT stations as donors (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/229 | D | — | fable then opus |
| - [x] 19 | #235 | 21: small-stream logger records (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/256 | G | — | opus |
| - [x] 20 | #236 | 22: the temperature reader and the fill (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/278 | G | 19 | opus |
| - [x] 21 | #237 | 23: daily air temperature at every segment (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/259 | H | — | fable then opus |
| - [x] 22 | #238 | 24: what we can bring, written down, and the baseline read against Bayesian practice (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/254 | I | — | opus |
| - [x] 23 | #239 | 25: kriging on the stream network (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/414 | G | 20, 31, 37, 38, 45 | fable then opus |
| - [x] 24 | #240 | 26: PCIC's water temperature at the stations (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/350 | J | 34 | opus |
| - [x] 25 | #241 | 27: the registered scenario checks, and the research file re-read (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/383 | J | 24, 34, 40 | sonnet |
| - [x] 26 | #242 | 30: a HYDAT gauge continued at its site, the live chaining test (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/320 | B | 17 | opus |
| - [x] 27 | #243 | 31: the runoff products no report covers yet (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/257 | K | — | opus |
| - [x] 28 | #266 | 32: ship zone-line blending, the refit and republish (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/288 | D | 12 | fable then opus |
| - [x] 29 | #267 | 33: GEOGLOWS at the gauges, the terra wording, the prior-art file re-read (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/298 | L | 12, 28 | opus |
| - [x] 30 | #268 | 34: the Maxan article's test said plainly (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/273 | M | — | sonnet |
| - [x] 31 | #269 | 35, 36: the Upper Bulkley logger series, the baseline rerun on the screened fill and on the logger pool (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/289 | G | 20 | fable then opus |
| - [x] 32 | #270 | 37: catchment traits per segment (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/287 | N | — | fable then opus |
| - [x] 33 | #280 | 38: the catchment traits in Postgres (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/290 | O | 32, 34, 35, 36, 37, 38, 39, 40 | opus |
| - [x] 34 | #291 | 39, 40: diagnostics on the blended fit, the bundles and reports on the blended build (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/338 | D | 28, 36, 39 | fable then opus |
| - [x] 35 | #292 | 42: mean annual discharge on link's minimal network (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/304 | D | 28 | opus |
| - [x] 36 | #293 | 43: archived planning text that names internal tooling (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/303 | P | — | sonnet |
| - [x] 37 | #294 | 44, 50: the temperature baseline rerun on the screened fill, the station water temperature pointers (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/340 | G | 36, 39, 43 | opus |
| - [x] 38 | #295 | 45: the temperature baseline on the logger pool (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/349 | G | 36, 37, 39 | opus |
| - [x] 39 | #296 | 41: the air tree's segment point (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/306 | Q | — | opus |
| - [x] 40 | #299 | 46: GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: move 29's second pull request (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/356 | L | 29, 34, 36, 37, 38, 39 | opus |
| - [x] 41 | #307 | 47: the rest of the archived planning text (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/357 | P | 33, 34, 36, 37, 38, 39, 40 | sonnet |
| - [x] 42 | #308 | 48, 57: the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed, the discharge file's header (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/358 | Q | 33, 34, 37, 38, 39, 40, 41 | sonnet |
| - [x] 43 | #313 | 49: the station water temperature file re-read (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/318 | R | — | sonnet |
| - [x] 44 | #341 | 51, 52, 53, 56: station sources on the blended build, the UTC-7 day stamps and all-zero provisional records, the joined gauges in the departure scripts, the snap's lake flag and its gauges off their own line (8 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/397 | B | 34, 37, 38, 40, 41, 42, 47 | opus |
| - [x] 45 | #342 | 54, 55: the seasonal form and groundwater traits on the temperature baseline holdout (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/403 | G | 34, 37, 38, 40, 41, 42, 44, 46, 47 | fable then opus |
| - [x] 46 | #353 | 58: the baseline frame's gauges off their own line, and the Nadina River logger's stream (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/362 | G | 38 | fable then opus |
| - [x] 47 | #366 | 59, 60: the catchment tree's manifest and catalogue checks exported, segment area on double-line rivers (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/375 | N | — | opus |
| - [x] 48 | #371 | 61, 62: the shipped province run and its fit made again, the discharge build's code check (2 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/376 | S | — | opus |
| - [x] 49 | #378 | 63: the catchment tree's area on segments measured further down their river (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/381 | N | — | opus |
| - [x] 50 | #379 | 64: the flow tables on the same segments (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/390 | D | 25, 49 | fable then opus |
| - [x] 51 | #385 | 65: scenario flows per segment, from PCIC's gridded runs in the Fraser and its routed runs elsewhere (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/400 | J | 50 | fable then opus |
| - [x] 52 | #392 | 66: a segment's own depth of runoff, measured (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/402 | D | 50 | opus |
| - [x] 53 | #393 | 67: the next refit: a newer HYDAT release, gauges on the area above them, and the snap and wording held for it (3 issues) | done: https://github.com/NewGraphEnvironment/wet/pull/426 | D | 44, 52 | fable then opus |
| - [ ] 54 | #394 | 68: routed PCIC's flow at the segment (1 issue) | **waiting** on the fwapg fork: a segment's share of local flow taken by its own area, and the routed runs published again | D | 52 | opus |
| - [x] 55 | #406 | 69: the Fraser's scenario flows published (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/415 | J | — | fable then opus |
| - [ ] 56 | #407 | 70: scenario flows on the coast, Columbia and Peace (1 issue) | **waiting** on the fwapg fork: its crosswalk job run on PCIC's CMIP6 runs, or the owner's answer there not to run it | J | 54, 55 | fable then opus |
| - [ ] 57 | #417 | 71, 72: the published files read at their new address, and where a new HYDAT release comes from (2 issues) | open | T | — | opus |
| - [ ] 58 | #418 | 73, 74, 75: the seasonal form's rule before the 2026 air, the kriging at the logger sites, the temperature article revised (3 issues) | open | G | — | fable then opus |
| - [ ] 59 | #419 | 76: a stream network object for a region, with a prediction site on every segment (1 issue) | open | U | — | fable then opus |
| - [x] 60 | #420 | 77: flow on side channels and connectors, measured (1 issue) | done: https://github.com/NewGraphEnvironment/wet/pull/435 | V | — | opus |

Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
(labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.

## Order

| # | tracking | batch | issues | gate | headless | why here |
|---|---|---|---:|---|---|---|
| 1 | #163 | province inputs and run comparison: #23, #51, #24, #21 | 4 | the DEM's key; whether the compare script replaces `scripts/wb_upstream_order.R` | — | new cache keys change the province run key, so the whole chain reruns once, with the compare script as its oracle |
| 2 | #163 | the fit's own rules: #158, #47 | 2 | a tolerance on the zero-distance test; the main-stem gate's rule, registered before scoring; whether the override retires | — | both change hashed scoring code, so each stales the fit; one rescore carries both |
| 3 | #164 | the published build's record: #108, #161, #88, #160 | 4 | the receipt in place of the manifest or beside it; the load table's schema; which parts of the fit are published | — | one format change and one PUBLISH of the manifest, receipt and fit; the parts' bytes do not change |
| 4 | #165 | article bundles and maps: #74, #155 | 2 | which layers move onto fresh's fetchers; the layer comparison's tolerance | — | one regeneration of `inst/vignette-data/` against one live build |
| 5 | #165 | docs: #97, #55 | 2 | none beyond the README decisions already recorded | — | no build of their own; the site rebuilds with move 3 |
| 6 | #166 | monthly error at the gauges: #6, #67, #162 | 3 | tracked report or article section; the region unit; the owner approves any text sent to PCIC | — | one report over the same held-out balance, routed PCIC and observed months |
| 7 | #179 | stations beyond HYDAT: #142, #144 | 2 | keep, flag or drop ungraded values; which copy at shared sites; credit lines | — | both feed `wet_station_daily()` and meet at six sites; split from #167, where they add no donor at the chinook sites |
| 8 | #167 | PCIC's per-year files at the sites: #135, #147 | 2 | the `covariance_pick` rule at the sites, registered before any run | — | `covariance_pick` at the sites needs the per-year files at every run |
| 9 | #168 | the channel-scale pilot: #9 | 1 | the six sites; whether it also reads water temperature | — | the oracle batch 10 waits on |
| 10 | #169 | scenarios and coverage: #4, #5, #205 | 3 | CMIP6 channel-scale, CMIP5 or both by domain; publish scenarios as a new dataset or not | — | both rescope from batch 9's verdict |
| 11 | #186 | the readers return pick, one list of non-inputs: #177, #171 | 2 | fix #171 now (one daily rerun and BUILD) or defer it; `pick`'s place in both readers | — | the publish side's readers and guards; #177 edits a file #171's list lacks |
| 12 | #187 | Swift and Naver creeks under their own windows: #182 | 1 | the knowledge commit to pin; a guard that the Bulkley and Morice chinook rows match `c97c4d0`'s | — | moves wet's one pin on the life history table, which every Bulkley and Morice reader follows |
| 13 | #188 | small-basin error and the zone adjustment: #176, #178, #44, #185 | 4 | the rule, registered before any candidate is scored; which candidates; the hosted WALLY tool only where its terms allow | — | one oracle, the held-out balance at the gauges; both candidates change the zone adjustment and share one rescore |
| 14 | #189 | research files around the current state: #261 | 1 | — | likely | what is left of one method over the files the research check flagged: the water balance file |
| 15 | #195 | second sources for the provincial stations: #144 | 1 | which copy at the six shared sites, and one rule for a second publisher's earlier record under a provincial number; whether the province's portal is read (its click-through disclaimer is the owner's to accept); Hakai's record from its published data package or by request (outward contact, through the owner) | — | one chaining rule in `wet_station_daily()` and one registry and snapshot rebuild serve all three; #190 says which provincial copy is current before the Tool's copy is set beside it; all three split from move 8 |
| 16 | #196 | regulation per non-HYDAT station: #191 | 1 | the natural, regulated and unknown rule, registered before it is applied; which registers; whether a status can differ by window | — | one column over the registry batch 15 settles, provincial and Tool stations both; the prerequisite for any non-HYDAT donor (#118) |
| 17 | #208 | re-run the segment chain and a publish BUILD after 0.4.40: #198 | 1 | none beyond #198's order | — | owed since 0.4.40; move 16's republish, if a candidate ships, starts from a checked baseline |
| 18 | #209 | zone adjustment candidates: #199, #44, #178 | 3 | band widths and trait set fixed before scoring; the ship rule, registered before its numbers; WALLY's hosted tool only where its terms allow | — | one oracle and one rescore and refit chain under one registered rule serve both candidates |
| 19 | #210 | provincial station records, current copy and Hakai's early years: #190, #192, #207 | 3 | accept the Aquarius portal's click-through disclaimer or not; Hakai's published data package or a request to Hakai (outward contact, through the owner) | — | both continue provincial records through `wet_station_daily()`'s chaining rule, rebuild one registry and edit `research/station_sources.md` |
| 20 | #211 | natural non-HYDAT stations as donors: #202 | 1 | where they enter a donor pool; usable years for seasonal records; weighing provisional days; a registered rule first or not | — | the donor pool move 14's gate deferred |
| 21 | #235 | small-stream logger records: #215 | 1 | a source of `wet_temp_daily()` or a sibling reader; which series first; a held series only with its holder's agreement, asked through the owner | — | one inventory, one reader shape, one placement and one logger QA serve every series |
| 22 | #236 | the temperature reader and the fill: #224, #222, #247 | 3 | an ordered aggregate or a single-threaded read; the screening rule for days beside a gap, registered before it is applied; whether the whole-station baseline is rerun here | — | both change what the fill is fitted on; one validation rerun and one rebuild of the article's bundle |
| 23 | #237 | daily air temperature at every segment: #216 | 1 | stored data, the owner's: the dataset's ID, keys and schema; which point of a segment takes the cell | — | one lookup and one published copy of each cell's series serve every reach |
| 24 | #238 | what we can bring, written down, and the baseline read against Bayesian practice: #217, #218 | 2 | the first file's name and wording, proposed to the owner before it is written; where the books are read from | — | one reading of the baseline's scripts and scores serves both files |
| 25 | #239 | kriging on the stream network: #223 | 1 | where the SSN build lives; a basin with more than one outlet; the tail-down part of the simulation first | — | reuses the baseline's frame, statistic and registered rule |
| 26 | #240 | PCIC's water temperature at the stations: #219 | 1 | the rule, registered before any number; whether the pilot's cache already holds the temperature series | — | reuses the channel-scale pilot's fetcher and the baseline's truth set |
| 27 | #241 | the registered scenario checks, and the research file re-read: #4, #205, #355 | 3 | a failed Fraser check returns to the owner; the scenario build is filed as its own issue | — | #4 and #205 both read paths PCIC's robots.txt disallows, so one logged session serves both |
| 28 | #209 | the term check under the current PCIC fetch: #226 | 1 | none beyond #226's order | — | the small-basin check the candidates are read beside cannot run until this cache is rekeyed; same machine, same fit |
| 29 | #242 | a newer provincial pin, and Hakai's other four watersheds: #232, #233 | 2 | the snapshot date; the check that the new copy's early 2021 is the portal's | — | one registry rebuild and one regulation rerun; both split from move 17 |
| 30 | #242 | a HYDAT gauge continued by the provincial station at its site, the live chaining test: #227, #277 | 2 | the owner's: provincial days under the HYDAT number, or a helper; a same-flow check first | — | extends the chaining rule moves 13 and 17 settle, and both edit the station-flow test file |
| 31 | #243 | the runoff products no report covers yet: #225 | 1 | the metric and gauge set, registered before any number; questions for the Province go through the owner | — | one gauge set, one metric and one disagreement log serve three products |
| 32 | #266 | ship zone-line blending, the refit and republish: #263, #44 | 2 | how a refit on the same HYDAT release is accepted; the band; how move 16's registered record stays reproducible once its helpers move; the chinook sites bundle and site reports rebuilt or left on the old build; the upload, the owner's | — | one province run, rescore, refit, outputs and publish ships the candidate move 16's rule passed |
| 33 | #267 | GEOGLOWS at the gauges, the terra wording, the prior-art file re-read: #244, #258, #265 | 3 | the crosswalk's eligibility rule and its tests, registered before any flow is read, as an amendment to the registered rule; GEOGLOWS in the existing script or its own; the attribution its licence asks for | — | one runoff products report, rebuilt once on the fit move 28 ships |
| 34 | #268 | the Maxan article's test said plainly: #248 | 1 | — | likely | one article edit, no rerun |
| 35 | #269 | the Upper Bulkley logger series: #251 | 1 | the owner runs the one fetch by hand; the site ids | — | the series reuses move 19's pinned manifest, registry, logger QA and placement |
| 36 | #269 | the baseline rerun on the screened fill, and on the logger pool: #276, #253 | 2 | the gauge pool rescored under the rule as registered, or under a dated amendment, before the logger pool's rule is written; #276 its own pull request, which can start now (move 31's plan gate, 2026-12-04); landing after the catchment tree's upload or rerunning its BUILD; the logger pool's rule, registered before any score; which sites enter; how a seasonal record is scored; the Nechako alone or with the Upper Bulkley sites | — | one frame, one recovery rerun and one scoring on the fits move 20 changes serve both pools, and the Skeena comparison reads the same fill |
| 37 | #270 | catchment traits per segment: #249 | 1 | stored data, the owner's: the dataset's ID, keys and schema; the point a prediction is made at | — | the station recipe run once over every segment, checked at the stations |
| 38 | #280 | the catchment traits in Postgres: #274 | 1 | stored data, the owner's: the table's key; whether it lands after the air and catchment trees' uploads or reruns both builds | — | one change to the loader's timebase and id column, tested on move 32's example tree |
| 39 | #291 | diagnostics on the blended fit: #285 | 1 | each registered check rerun on a later fit as registered or under a dated amendment; `scripts/wb_share_snow.R`'s guard rethought or the script kept as #16's record; the two wording edits filed as their own issue, to ride the next province run and rescore | — | the diagnostics `research/` cites read the fit move 28 replaced; one machine and one fit serve all of them |
| 40 | #291 | bundles and reports on the blended build: #284 | 1 | the three reports rerun, or each named as the record of the build it read; the segment-discharge article's sentences on the gate | — | everything here reads the live build, so one pass after the upload, and it shares `research/monthly_error.md` with batch 39, whose WALLY rerun reads its monthly bundle |
| 41 | #296 | the air tree's segment point, pinned as the catchment tree's: #283 | 1 | where the one constant both trees read lives; before the air tree's upload with a BUILD rerun, or after it with a republish | — | `scripts/air_publish.R` is in the air build's code list, so the edit meets the air tree built and not uploaded |
| 42 | #292 | mean annual discharge on link's minimal network: #279 | 1 | the owner's: a published table keyed to the minimal network's segments, a documented join onto them, or nothing in wet while knowledge rebuilds its flows by link's join; a published table waits on move 28's upload | — | one decision on where the join lives, read by knowledge's retune |
| 43 | #293 | archived planning text that names internal tooling: #282 | 1 | the archive READMEs alone, as the issue asks, or every archived planning file, with the absolute local paths; where "keep new READMEs to that wording" is written down | — | one wording pass over the archive |
| 44 | #294 | the temperature baseline rerun on the screened fill: #276 | 1 | the plan in the member's body, written at move 31's plan gate; under the rule as registered, or a dated amendment since the truth years come from another archive; landing after the catchment tree's upload (landed 2026-12-15) or rerunning its BUILD | — | `scripts/temp_baseline.R` refuses to score until the recovery reruns on the fill move 20 ships, and the kriging (#223) is scored through the same path |
| 45 | #295 | the temperature baseline on the logger pool: #253 | 1 | the plan in the member's body; the logger pool's rule registered before any score, in its own rule file | — | it scores the logger sites beside the gauges batch 44 rescores, so it follows it |
| 46 | #299 | GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: #297 | 1 | the plan in the member's body and in move 29's archive; any edit to the registered amendment after the first GEOGLOWS discharge value is read is a dated Amendment 2 | — | one runoff products rebuild on the blended fit serves all three of batch 33's members, after move 34 rebuilds the monthly bundle |
| 47 | #307 | the rest of the archived planning text: #301 | 1 | the owner's: whether to reword at all, or the rule for new archive READMEs is enough; if reworded, which classes and whether archives written after it are in scope | — | one wording pass over the archive, after move 36's READMEs |
| 48 | #308 | the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed: #302, #249 | 2 | whether the comment goes in `scripts/segment_traits_lib.R`, which stales both trees' code lists, or stays in `CLAUDE.md` and the research files; the comparison standalone or built on move 39's point comparison | — | both asks read both published trees, uploaded on 2026-12-15 |
| 49 | #313 | the station water temperature file re-read: #309 | 1 | — | likely | one research file re-read against the reader and the archive as they stand; no open move edits it |
| 50 | #294 | the station water temperature pointers: #312 | 1 | — | likely | two water temperature pointer lines in the files batch 44 edits for the same subject, `CLAUDE.md` and `research/README.md`; they read the file move 43 re-reads, so the move waits on it |
| 51 | #341 | station sources on the blended build: #335, #321 | 2 | a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days); the join's registered rule changes only by a dated amendment | — | one session over the regulation snapshot, the provincial days and HYDAT; the regulation rerun changes the status md5 the join table records, so the join reruns once, after #321 says what its two years are |
| 52 | #341 | the UTC-7 stations' day stamps and all-zero records in the readers: #317, #319, #339 | 3 | the owner's: an all-zero provisional record dropped, flagged in `status` or documented, since each changes or explains what `wet_station_daily()` returns; and whether #325's input chain reruns on the archive as it then stands or keeps its reports as its record | — | #319 and #339 need one read of the archive's provisional records by station, and #317 is a help fix from the same re-read; they follow PR #337's merge, whose input cache is keyed on `R/wet_station_daily.R`; their edits under `R/` land before batch 53's donor rerun, whose cache is keyed on every file there |
| 53 | #341 | the joined gauges in the departure scripts: #316 | 1 | the owner's: provincial days admitted by a dated amendment to the site script's registered rule ("HYDAT approved days only") and to the donor rule, each day counted once | — | reads the join batch 51 checks, and rebuilds the donor test's cache once, after batches 52 and 56 |
| 54 | #342 | the seasonal form at glacier and snowmelt streams: #331 | 1 | the rule registered before any score: the group, the margin, the holdout; predicted parameters or the logger pool | — | reuses the discharge work's forms and the baseline's frame and holdout, in new scripts only, so the recovery's hashed code is untouched |
| 55 | #342 | groundwater as a baseline trait: #333 | 1 | the groundwater measure, picked once each candidate is read; the rule registered before any score; a trait that passes enters the published catchment tree only through its own issue | — | one side table keyed to the baseline's frame, scored on batch 54's holdout by new scripts |
| 56 | #341 | the snap: the lake flag on a refused snap, and gauges off their watershed's own line: #345, #361 | 2 | the owner's: `lake` set to `NA` on a refused snap, or the help saying what it describes (a caller outside wet reads it; either is undone by a later edit); the rule for a candidate off its watershed's own line, which moves up to 8 of the 453 accepted stations; and whether the stations file and fit are rebuilt now (a refit, rerunning every report the fit feeds) or the change rides the next HYDAT release's refit, the baseline's three gauges staying where move 46's gate left them | — | both change what `wet_station_snap()` picks or returns, in one file and its test, landing before batch 53's donor rerun so its cache is built once; the snap's area rule follows batch 60's measurement |
| 57 | #308 | the discharge file's header: #344 | 1 | — | likely | a one-line edit to the discharge research file's header, adding the issue that loaded the catchment tree into Postgres, in the move that writes up the catchment tree's reader |
| 58 | #353 | the baseline frame's gauges off their own line, and the Nadina River logger's stream: #351, #348 | 2 | the owner's: the three gauges kept on the river's polygon, reassigned or dropped, with a margin for "a score moves"; a frame change landing before or after the catchment tree's next upload; the logger's stream from the holder's published sheet, a question to the holder only on the owner's word for its wording, and #348 closed or kept if neither settles it; a dated amendment to the logger pool's rule for both | — | both correct what move 38's logger pool rule holds fixed (the gauge frame and the series' files), so one amendment and one rerun serve them, before move 45 scores on the frame and the logger pool |
| 59 | #366 | the catchment tree's manifest and the catalogue checks, exported: #363 | 1 | the owner's, since another repository reads them: the manifest URL and both helpers exported as they are (a promise only a deprecation undoes), a way for `wet_catalog()` to name the tree, or all three left internal and said so (undone by exporting later); and, since both files are in the published trees' build checks, landing before each tree's next BUILD or rerunning it | — | three internals an outside reader reaches through `wet:::`, all in the catalogue and catchment reader files |
| 60 | #366 | segment area on double-line rivers: #364 | 1 | the owner's, once the count is in: the area such a segment takes (from its own codes, from the main-flow tree, or the lookup as it stands, documented); a rebuild of the catchment tree (and of the air tree if the shared lib changes) and of the discharge segment tables, each overwriting a published tree in place and rerunning what reads it, in this move or its own issue; a change to the baseline's frame, which amends the logger pool's registered rule; a lookup defect reported to the fwapg fork | — | one province-wide read of the lookup's river polygons against each segment's own codes serves every reader of the lookup (the catchment tree, the monthly and daily segment tables, the snap and the logger sites), before batch 56 sets the snap's rule and before move 45 scores on the frame |
| 61 | #371 | the shipped province run and its fit made again: #370 | 1 | none expected: the key, the samples and the fit each have a published value to meet; the owner's only if one differs | — | the next flow rebuild, a group rebuild from the full run and any refit that keeps the shipped inputs start from this run, and it is on no machine |
| 62 | #371 | the discharge build's code check: #368 | 1 | — | likely | the next flow rebuild's other prerequisite: once the tables are made again, the list decides whether a later change to an unrelated file stops the build |
| 63 | #378 | the catchment tree's area on segments measured further down their river: #373 | 1 | the owner's: whether a row says which area it carries (a column or a status, or the help alone), one answer for both trees; the shares and means left at the polygon's outlet beside an area at the segment; the 362 new falls and the 812 estimated areas, accepted or left as published; a correction inside `v1` or a `v2` beside it, one answer for both trees; when to upload, since the two trees disagree until batch 64's | — | the rule is decided and its functions are written; this tree is the smaller of the two builds and waits on nothing, so the shared answers are settled here |
| 64 | #379 | the flow tables on the same segments: #374 | 1 | the owner's: whether the balance keeps its polygon's depth of runoff with the new area; the upload, which changes the default source on 603 segments if that depth is kept | — | one rebuild of the monthly and daily tables, one upload and one round of the reruns a republish needs |
| 65 | #385 | scenario flows per segment: #382 | 1 | the owner's, all stored data: a new dataset or new partitions of the published one, and the scenario names the Fraser's older pathways take; the source name for a gridded run wet accumulates; the period labels; which rows are published, each model's or the ensemble's alone, and its statistic; how a change is stored; the default source per period; whether TaiESM1 is used inland or left out; the Fraser first, or the whole province at once; how fwapg's job reads PCIC; and the upload | — | one stored form and one loader and reader change serve both products; it follows batch 64, whose answer on depth of runoff, area column and code the scenario flows take; PR #337 shares `CLAUDE.md` alone, so whichever merges second brings main in |
| 66 | #392 | a segment's own depth of runoff, measured: #388 | 1 | the owner's: at the plan, how large a difference is worth rebuilding the tables for; once measured, whether the tables should carry the segment's own depth, which would be its own issue | — | it needs no province run and nothing outside this file; its answer tells batch 67 which climate to fit 11 gauges on, and both batches whether their rebuild has a further issue to take in |
| 67 | #393 | the next refit: #389, #76, #334 | 3 | the owner's: a newer HYDAT release, or the shipped one scored again; the snap's database change; the climate used at the gauges whose area changes; which scripts move to the newer release; what shares its rebuild; and the upload | — | each of the three needs the stations file, the province run or every score made again, and one refit pays for all of it once; it follows move 44, whose snap rule the stations file takes |
| 68 | #394 | routed PCIC's flow at the segment: #387 | 1 | the owner's: the default source made again, about 448 segments by a first estimate; what shares its rebuild; the upload; and deleting the catchment tree's earlier parts | — | waits on the fwapg fork; the default source compares both flows at the segment, so it follows batch 66's answer |
| 69 | #406 | the Fraser's scenario flows published: #398 | 1 | the owner's, all stored data: where the flows go; the names and the last period's years; each model's rows or the ensemble's alone, and which a reader gets by default; how a change is stored; segments off their polygon's own line, and partial coverage; the segments at the Fraser's edge; the Fraser alone or with batch 70; and the upload | — | the flows are built and kept, so what is left is one stored form, a crate release that names it, and one loader and reader change, which batch 70 builds on |
| 70 | #407 | scenario flows on the coast, Columbia and Peace: #399 | 1 | the owner's: TaiESM1's inland flows published or left out; and the upload | — | waits on the fwapg fork's runs, whose own questions are asked there first; it takes batch 68's rule for routed rows and batch 69's stored form |
| 71 | #417 | the published files read at their new address: #409 | 1 | the owner's, only if an uploaded part is still answered from an old copy: the default moves with a remedy, or stays | — | five defaults and what is held to them; a publish must go on checking the bucket itself |
| 72 | #417 | where a new HYDAT release comes from: #405 | 1 | the owner's: wet stops downloading HYDAT, or keeps one request a release | — | like batch 71 it changes where wet fetches a published file from, and it is too small for a move of its own |
| 73 | #418 | the seasonal form's rule, registered before the 2026 air: #401 | 1 | the owner's: the margin; how an extreme fit in the training is handled; what the reach model does if the season improves and the days do not | — | dated: cd's 2026 air is due near the end of February 2027, and the rule must come first; built first in the move, since it waits on nothing in it |
| 74 | #418 | the kriging at the logger sites: #411 | 1 | the owner's: whether to add a test that keeps a hidden station's neighbours, which needs a rule of its own | — | it needs a second network with the sites on it, and a rule before any score |
| 75 | #418 | the temperature article revised with what the network adds: #413 | 1 | — | likely | last in the move, so the page is revised once, with batch 74's answer |
| 76 | #419 | a stream network object for a region: #412 | 1 | the owner's: which region first; whether it is then published, and by which repository, as an issue of its own | — | the same library as the kriging's network, sourced and not edited, so it can run beside move 58 |
| 77 | #420 | flow on side channels and connectors, measured: #410 | 1 | the owner's, once measured: whether such a segment gets a flow of its own, and by which rule | — | no published table changes, and nothing waits on it |

### 1. Province inputs and run comparison

- [x] Carried by move 1, #163 (merged in https://github.com/NewGraphEnvironment/wet/pull/170)

#23 keys the CGIAR crop and the DEM on their source data, which renames those inputs and so
changes the province run key: the whole chain (rescore every variant, compare, `wb_validate.R`,
outputs, segment tables, BUILD, PUBLISH) reruns under a new key. #24's committed comparison script
is the oracle that the new run holds the same values, and the same run closes the byte-for-byte
report check #21 left open. `scripts/wb_inputs.R` reruns here anyway, so #51's climr check rows are
fixed in the same pass. #21 and #24 cover a failure that has already happened twice: a first-draft
run comparison passed when it should have failed (in the work for #18 and #19).

Touches `R/wet_cgiar_aet.R`, `R/wet_dem_glo90.R`, `scripts/wb_inputs.R`,
`scripts/wb_term_diagnose.R`, a new `scripts/wb_run_compare.R`, `data/checks/`. Gate: the DEM's key
(tile list with ETags or sizes, or a pinned snapshot); whether the compare script replaces
`scripts/wb_upstream_order.R`.

### 2. The fit's own rules

- [x] Carried by move 1, #163 (merged in https://github.com/NewGraphEnvironment/wet/pull/170)

#158 (donor shares at a calibration gauge turn on an exact-zero distance) makes every rebuild by
another route differ from the published values at calibration gauges, the group builds of #157
among them. #47 scores the main stems in the gate; the shipped fit keeps its zone adjustment only
through a recorded override. Both change files `scripts/wb_score_md5.R` hashes, so each stales the
fit; under one rescore they cost one chain.

Touches `R/wet_donor_mean.R` (shared with `wet_shape_predict()`), `scripts/wb_validate.R`,
`scripts/wb_cv_lib.R`, the fit's `adjust_override.txt`. Gate: a tolerance on the zero-distance test,
or none; the main-stem rule, registered before it is scored on both fits; whether the override
retires.

### 3. The published build's record

- [x] Carried by move 2, #164 (merged in https://github.com/NewGraphEnvironment/wet/pull/172)

#108 (the February fold in the manifest's daily description), #161 (the shared provenance receipt
through crate), #88 (record which parts a database load holds) and #160 (publish the shipped fit
beside the product) all change what the manifest holds or what a reader keeps of it, so one format
change and one PUBLISH carry them. Move 2 follows move 1 so the fit published is the refit one.

Touches `R/wet_manifest_write.R`, `R/wet_catalog.R`, `R/wet_db_load.R`,
`scripts/discharge_publish.R`, `scripts/segment_group.R`, `DESCRIPTION`. Gate: the receipt in place
of the manifest or beside it, and how long `wet_catalog()` reads both; the load table's name and
columns; which parts of the fit are published. Open work in crate on the receipt (a newer form,
`file:checksum`, a table fingerprint that fails on large tables) can change what the receipt holds,
and link reads the table comment; search both repos' open issues for "receipt" and "discharge"
before the plan.

### 4. Article bundles and maps

- [x] Carried by move 3, #165 (merged in https://github.com/NewGraphEnvironment/wet/pull/173)

#74 (install httpfs in the recipe, and run the recipe from the data script) and #155 (map layers
rebuild differently on the same FWA) both regenerate `inst/vignette-data/` under
`scripts/vignette_data_lib.R` and `scripts/vignette_map_lib.R`. The data scripts refuse unless the
tracked publish report names the live build, so this waits on move 2's publish.

Touches `data-raw/segment_vignette_data.R`, `data-raw/segment_vignette_map.R`,
`scripts/vignette_map_lib.R`, every `data-raw/*_map.R`, `inst/vignette-data/`. Gate: which layers
move onto fresh's fetchers; the layer comparison's tolerance on another database. Open work in
knowledge on chinook timing windows can change the life-history tables the bundles read.

### 5. Docs

- [x] Carried by move 3, #165 (merged in https://github.com/NewGraphEnvironment/wet/pull/173)

#97 (README ecosystem table and links) and #55 (`wet_station_snap()` docs: fresh's snap no longer
wraps `fwa_indexpoint()`). Small, with no build of their own; the site rebuilds with move 3.

Touches `README.md`, `R/wet_station_snap.R`, `man/`. Gate: none beyond the recorded README
decisions.

### 6. Monthly error at the gauges

- [x] Carried by move 4, #166 (merged in https://github.com/NewGraphEnvironment/wet/pull/175)

#6 (modelled monthly flow against HYDAT by region and season), #67 (routed PCIC low in March–April,
high in July–August) and #162 (DFO's Fraser threat-layer benchmark) read the same held-out balance
(`cv_share`), routed PCIC at the same gauge segments and the same observed months, so one report
script serves them; #162 names the months to lead with (August and September minimum flows). #162
carries #3's remaining caveat, now closed.

Touches a new report script under `scripts/`, `data/checks/`, `research/`. Gate: a tracked report or
an article section; the region unit; the owner approves any text sent to PCIC. Open work in fwapg
places more PCIC outlets, which changes the gauge set.

### 7. Stations beyond HYDAT

- [x] Carried by move 8, #179 (merged in https://github.com/NewGraphEnvironment/wet/pull/194)

#142 (the province's non-integrated hydrometric network) and #144 (the BC Water Tool's third-party
gauges) both feed `wet_station_daily()`, share the QA and regulation questions, and meet at six
sites.

**Touches:** `R/wet_station_daily.R`, `research/station_sources.md`, and new readers, with a report under the checks folder (named at the plan gate)

Gate: keep, flag or drop ungraded values; which copy at the shared sites; each series' credit line.

Split from move 5 at its plan gate (2026-11-18): counted against the four chinook site boxes, these
networks hold no station with a 1981–2010 baseline, so they add no donor there (#167's body).

Split again at move 8's own plan gate (2026-11-22): #142 lands here; #144 is its own PR after it and is carried by
batch 15, with #190, #191 and #192, which move 8 filed for what it left out (#190 and #192 split from batch 15 at move 13's
resume, 2026-11-23, for the next sweep to place).

### 8. PCIC's per-year files at the sites

- [x] Carried by move 5, #167 (merged in https://github.com/NewGraphEnvironment/wet/pull/180)

#135 caches PCIC's per-year files as `wet_hydat()` caches HYDAT, so #147's `covariance_pick` at the
chinook sites runs without a hand-made directory.

Touches a new internal fetcher, `scripts/departure_site.R`, `scripts/departure_pcic.R`,
`data-raw/chinook_sites_data.R`, the comparison article. Gate: the rule for `covariance_pick` at the
sites, registered before any run; whether the Morice and upper Fraser boxes are covered.

### 9. The channel-scale pilot

- [x] Carried by move 6, #168 (merged in https://github.com/NewGraphEnvironment/wet/pull/193)

#9 compares PCIC's channel-scale output (VIC-GL-Raven, CMIP6) at about six FWA sites with wet's
accumulation, routed PCIC and HYDAT. It is the oracle batch 10 waits on.

**Touches:** `research/pcic_channel_scale.md`, and a new pilot script

Gate: the six sites; whether it also
reads water temperature. Open work in fwapg asks whether to run Raven routing on the FWA itself.

### 10. Scenarios and coverage

- [x] Carried by move 7, #169 (merged in https://github.com/NewGraphEnvironment/wet/pull/228)

#205 re-verifies `research/pcic_hydrology.md`, which this move's choice of PCIC products rewrites.

#4 (scenario period means) and #5 (coverage and comparison map) both rescope from #9's verdict and
both need each PCIC product's coverage per watershed group.

**Touches:** new scenario readers and scripts, a dataset ID and crate schema if scenarios are published, a coverage report and map (all new files, named at the plan gate)

Gate: CMIP6 channel-scale, CMIP5 or both by domain; whether scenarios
are published as a new dataset.

### 11. The readers return pick, and one list of non-inputs

- [x] Carried by move 9, #186 (merged in https://github.com/NewGraphEnvironment/wet/pull/197)

#177 (the segment readers return `pick` beside `source`) and #171 (the daily table's list of files that are not inputs of
the monthly table lacks `R/wet_segment_daily.R`, `scripts/vignette_data_lib.R` and `scripts/segment_group.R`). #177 edits
one of those files, so a fix to it alone trips the daily guard.

**Touches:** `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `tests/testthat/`

Gate: fix #171 now (one edit to `scripts/segment_daily_output.R` forces a daily rerun of about 132 minutes and a BUILD where
the full province run is; nothing uploads if every part is identical) or defer it to the next move that reruns the daily
table; where `pick` sits in both readers' columns.

### 12. Swift and Naver creeks under their own windows

- [x] Carried by move 10, #187 (merged in https://github.com/NewGraphEnvironment/wet/pull/212)

#182 scores Swift (UFRA) and Naver (COTR) creeks under their own cited chinook windows beside the Bulkley's. It moves wet's
one pin on the knowledge life history table (`c97c4d0`), which every Bulkley and Morice reader follows.

**Touches:** `data-raw/life_history_data.R`, `scripts/departure_sites.csv`, `inst/vignette-data/`, `data/checks/departure_site_swift_ufra_20260717.txt`, `data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_swift_ufra_20260717.txt`, `data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data-raw/chinook_sites_data.R`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `research/chinook_sites.md`

Gate: the knowledge commit to pin; a guard that the Bulkley and Morice chinook rows at that commit equal those at
`c97c4d0`, or differ only in their notes, so the Maxan parity gate cannot break silently. Open work in the knowledge
repository reviews the Skeena timing rows: it keeps the Bulkley spawning row with a note and may revise the Morice rows
(search its open issues for "Life history timing, Skeena").

### 13. Small-basin error and the zone adjustment

- [x] Carried by move 11, #188 (merged in https://github.com/NewGraphEnvironment/wet/pull/200)

#176 diagnoses why the balance runs about 14 % high at gauges under 100 km²; #178 sets WALLY's flows beside ours and tests
its per-zone trait regression as a candidate adjustment; #44 blends the adjustment across zone lines; #185 consolidates
`research/monthly_error.md` so the diagnosis revises it in place. One oracle (the held-out balance at the gauges), and both
candidates change the zone adjustment, so one rescore under one registered rule scores them.

**Touches:** `research/monthly_error.md`, `R/wet_wb_fit.R`, `scripts/wb_validate.R`, and a new diagnosis script and its report under the checks folder, named at the plan gate

Gate: the rule, registered in a script's header before any candidate is scored; which candidates enter; the hosted WALLY
tool used only where its written terms allow.

### 14. Research files around the current state

- [x] Carried by move 12, #189 (merged in https://github.com/NewGraphEnvironment/wet/pull/272)

PR #262 did four of the five files (#183, #184, #206, and `research/chinook_sites.md` for #181, closed as superseded).
#261 carries the fifth, `research/water_balance_method.md`, with the method #189 used written into its body: no file under
`R/`, `scripts/`, `inst/`, `data/` or `data-raw/` edited, no rerun, every kept number checked against its tracked report.
#189 stays open with #261 as its one member, so move 12 ticks when #261's pull request merges (the owner, 2026-11-28).
#261 needs a stronger builder than the four files had, so the move's model is now opus.

**Touches:** `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`, `planning/archive/`

Gate: none beyond the method in #261's body.

### 15. Second sources for the provincial stations

- [x] Carried by move 13, #195 (merged in https://github.com/NewGraphEnvironment/wet/pull/201)

#144 (the BC Water Tool's third-party gauges, read through the pinned-snapshot pattern #142 set), #190 (which copy of the
province's 2021–2026 discharge is current, read against the province's Aquarius portal) and #192 (Hakai's 2013–2020 record
at its three Calvert and Hecate stations). All three were split from move 8. #144's six shared sites and #192's earlier
years ask one question: how a second publisher's record continues a provincial station under its number, which
`wet_station_daily()` answers today only for HYDAT numbers. One rule serves both. #190 says whether the pinned provincial
snapshot is the current copy before the Tool's copy is set beside it, and a newer snapshot rebuilds the registry this batch
extends anyway.

Split at move 13's resume (2026-11-23): this batch carries #144 and the chaining rule (the owner chose to chain a second
publisher's earlier days under the provincial number). #190 waits on the owner accepting the Aquarius portal's
disclaimer, and #192 on Hakai's data route; each is its own issue again, its owner question in its body, for the next
`/backlog-sweep` to place.

**Touches:** `R/wet_station_daily.R`, `R/wet_station_list.R`, `data-raw/station_sources_snapshot.R`, `inst/extdata/station_sources/`, `research/station_sources.md`, `tests/testthat/test-wet_station_daily.R`, `tests/testthat/test-wet_station_list.R`, and new readers with their tests and a report under the checks folder (named at the plan gate)

Gate: which copy at the six shared sites, and the rule for a second publisher's earlier record under a provincial number
(#144 lists the options; move 8's gate recommended provincial only); whether the province's portal is read, which needs the
owner to accept its click-through disclaimer; Hakai's record from its published data package or by asking Hakai, an outward
request that goes through the owner (if it would wait on a reply, #192 is split off again). Waits on move 8, which lands the
station registry, the snapshot cache and `wet_station_list()`.

### 16. Regulation per non-HYDAT station

- [x] Carried by move 14, #196 (merged in https://github.com/NewGraphEnvironment/wet/pull/203)

#191 gives each station in the registry a regulation status (natural, regulated or unknown) from what sits upstream of its
snapped point: dams, reservoirs and licensed diversions, placed on the FWA as `scripts/wb_gauge_diversion.R` places water
licences for the calibration gauges. Until then `wet_station_select()` leaves every non-HYDAT station out as a donor, so this
is the prerequisite for any provincial or third-party donor under #118. It follows batch 15 so the status is computed once,
over the provincial and the Tool's stations both.

**Touches:** `R/wet_station_list.R`, `R/wet_station_select.R`, `data-raw/station_sources_snapshot.R`, `inst/extdata/station_sources/`, `research/station_sources.md`, `tests/testthat/test-wet_station_select.R`, and a new placement script with its report under the checks folder (named at the plan gate)

Gate: the rule for natural, regulated and unknown, registered in a script's header before it is applied; which registers
enter (the provincial dam register, licensed diversions, reservoirs) and under what licence; whether a status can differ by
window (a diversion that runs only in summer); where donor selection reads it.

### 17. Re-run the segment chain and a publish BUILD after 0.4.40

- [x] Carried by move 15, #208 (merged in https://github.com/NewGraphEnvironment/wet/pull/260)

#198: `scripts/segment_output.R`, `scripts/segment_daily_output.R`, then `WET_FWAPG_COMMIT=5d50cc1 scripts/discharge_publish.R`
BUILD on the machine with the full province run, expecting every part byte-identical to the live manifest and no upload, then
the modified reports committed.

**Touches:** `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`

Gate: none beyond #198's order.

### 18. Zone adjustment candidates

- [x] Carried by move 16, #209 (merged in https://github.com/NewGraphEnvironment/wet/pull/264)

#199 scores zone-line blending (#44) and a trait regression (#178's fourth item) under one rule registered before its
numbers, on the shipped fit's folds; #178's other open ask, a hand check of a few sites in WALLY's hosted tool, goes with it
where the tool's terms allow. Waits on move 15, which checks the publish chain this move reruns if a candidate ships.

**Touches:** `R/wet_wb_fit.R`, `R/wet_wb_adjust.R`, `scripts/wb_validate.R`, `scripts/wb_province.R`, `research/monthly_error.md`, `research/wally.md`, `data/checks/discharge_publish_20260717.txt`, and a new candidate script with its report under the checks folder (named at the plan gate)

Gate: the band widths and trait set, fixed before scoring; the ship rule (#199's draft: no more than 1.0 point worse
headwater MAE under blocked CV, and the candidate does what it is for); the hosted tool's terms.

### 19. Provincial station records, current copy and Hakai's early years

- [x] Carried by move 17, #210 (merged in https://github.com/NewGraphEnvironment/wet/pull/234)

#190 says which copy of the province's 2021–2026 discharge is current, from its Aquarius portal; #192 adds Hakai's 2013–2020
record at its three Calvert and Hecate stations under the chaining rule move 13 landed; #207 consolidates
`research/station_sources.md`, which both edit. Both were split from move 13.

**Touches:** `R/wet_station_daily.R`, `data-raw/station_sources_snapshot.R`, `inst/extdata/station_sources/`, `research/station_sources.md`, `tests/testthat/test-wet_station_daily.R`

Gate: accept the portal's click-through disclaimer or not (#190); Hakai's published data package, or a request to Hakai for
a scripted read, which is outward contact through the owner (#192).

### 20. Natural non-HYDAT stations as donors

- [x] Carried by move 18, #211 (merged in https://github.com/NewGraphEnvironment/wet/pull/229)

#202 lets departures at an ungauged or short-record site borrow from the natural stations outside HYDAT, the donor pool move
14's gate left HYDAT-only.

**Touches:** `R/wet_station_select.R`, `R/wet_window_extend.R`, `scripts/departure_site.R`, `scripts/departure_site_lib.R`, `tests/testthat/test-wet_station_select.R`, `research/chinook_sites.md`

Gate: where these stations enter a donor pool; what counts as a usable year for short and seasonal records; how provisional
days are weighed against HYDAT's approved ones; whether a registered rule comes before any shipped number.

### 21. Small-stream logger records

- [x] Carried by move 19, #235 (merged in https://github.com/NewGraphEnvironment/wet/pull/256)

#215 inventories the small-stream water temperature records that are known and not in wet, reads each that may be read into
the `wet_temp_*` shape, places each site on the network and screens it as loggers need. Later series are then data edits.

**Touches:** `research/station_water_temperature.md`, and a new reader with its tests, a registry and a check report (named at the plan gate)

Gate: a source of `wet_temp_daily()` or a sibling reader; which series first, starting from records already public under an
open licence; a series someone else holds comes in only with its holder's agreement, asked through the owner; whether a
catalogue that refuses automated clients is read at all.

### 22. The temperature reader and the fill

- [x] Carried by move 20, #236 (merged in https://github.com/NewGraphEnvironment/wet/pull/278)

#224 makes two reads of the archive identical; #222 screens the days beside a gap before the fit and the fill, under a rule
registered before it is applied. #224 goes first, so the validation rerun compares exactly. #247 corrects the edge of cd's
daily cube in two of the files this batch edits. The fill and `scripts/temp_fill_validate.R` are in the Bayesian alignment
check's scope, so the build reruns `scripts/temperature_bayesian_alignment_check.R` and updates the rows it moves. A defect
#224 finds in `wet_station_daily()`'s provisional path is filed as its own issue, not fixed here. Waits on move 19, which edits
the same research file.
The lanes check reads a clash with move 10 on the bundle folder; this batch writes `temperature_values.rds` alone, which
move 10 does not, so it does not wait on it.

**Touches:** `R/wet_temp_daily.R`, `R/wet_temp_fill.R`, `tests/testthat/test-wet_temp_daily.R`, `tests/testthat/test-wet_temp_fill.R`, `scripts/temp_fill_validate.R`, `data/checks/temp_fill_validate.txt`, `data-raw/temperature_vignette_data.R`, `inst/vignette-data/temperature_values.rds`, `vignettes/articles/segment-temperature.Rmd`, `research/station_temperature_fill.md`, `research/station_water_temperature.md`, `research/temperature_bayesian_alignment.md`

Gate: an ordered aggregate or a single-threaded read, from a timing on the whole archive; the screening rule; whether the
whole-station baseline is rerun on the new fits in this move or in its own.

### 23. Daily air temperature at every segment

- [x] Carried by move 21, #237 (merged in https://github.com/NewGraphEnvironment/wet/pull/259)

#216 gives every segment of the main-flow tree its ERA5-Land cell and publishes each cell's daily series once, so a
temperature prediction can run at a reach with no station.

**Touches:** `inst/receipt/`, and a new function with its tests, a build script and a check report (named at the plan gate)

Gate (stored data, the owner's): the dataset's ID, keys and schema; which point of a segment takes the cell; how segments
with no cell are listed. A capability cd lacks becomes an issue there that this move waits on.

### 24. What we can bring, written down, and the baseline read against Bayesian practice

- [x] Carried by move 22, #238 (merged in https://github.com/NewGraphEnvironment/wet/pull/254)

#217 writes down, in one file, what we can bring to a network model and what we are hoping for from one; #218 reads the
baseline and the fill against the standard Bayesian texts and says what each shortcut costs. Both read what #213 built.

**Touches:** `research/README.md`, and two new research files and a check script with its dated log (named at the plan gate)

Gate: the first file's name and wording, proposed to the owner before it is written, since #217's title and body predate
the wording settled for the roadmap (#214); where the books' local copies are read from; who outside reads the first file,
through the owner.

### 25. Kriging on the stream network

- [x] Carried by move 23, #239 (merged in https://github.com/NewGraphEnvironment/wet/pull/414)

#223 runs kriging on the stream network on #213's holdout under #213's registered rule, which says what the network adds
beyond catchment traits. It builds the two things nothing builds yet: stations placed on the network, and an SSN object per
basin. Waited on the network check on every watershed group that holds a temperature station (the fwapg fork closed it on
2026-12-21); waits on move 20, which changes
the fits it reads, and on moves 37 and 38, which rerun the baseline's recovery and scores on the screened fill (#276), the path this
kriging is scored through, and score it on the logger pool (#253); move 31 split them out when it merged. It also waits on move 45, which settles
the seasonal form and the traits the kriging predicts and is built from, and edits its research file (the owner, 2026-12-16).

**Touches:** `scripts/temp_baseline.R`, `research/station_temperature_fill.md`, and a new build script and a check report (named at the plan gate)

Gate: where the SSN build lives; how a basin with more than one outlet is handled; the tail-down part of the simulation,
before any real score.

### 26. PCIC's water temperature at the stations

- [x] Carried by move 24, #240 (merged in https://github.com/NewGraphEnvironment/wet/pull/350)

#219 compares PCIC's channel-scale water temperature with station records wherever a station's segment holds a placed
outlet, in daily error and in degree days, with the baseline's truth set and breakdowns. Waits on move 34, whose
channel-scale rerun moves `research/pcic_channel_scale.md`. How PCIC's paths are read is settled when the move is planned:
no answer on bulk reads had come by mid-December 2026 (the owner, 2026-12-14).

**Touches:** `scripts/channel_scale_pilot.R`, `research/pcic_channel_scale.md`, and a new comparison script with its report (named at the plan gate)

Gate: the rule, registered in the script's header before any number; whether the pilot's cache already holds the
temperature series; one reader at PCIC at a time, each request logged.

### 27. The registered scenario checks, and the research file re-read

- [x] Carried by move 25, #241 (merged in https://github.com/NewGraphEnvironment/wet/pull/383)

#4's two registered checks (what each CMIP6 run lacks against the stored crosswalk; the CMIP5 runs against PNWNAmet at the
Fraser gauges) are run, and #205's four claims still dated September are re-read. The scenario build is more than one PR:
the plan files it as its own issue. Waits on move 24, so one session reads from PCIC at a time; how PCIC's paths are read
is settled when the move is planned (the owner, 2026-12-14).

**Touches:** `scripts/scenario_basis.R`, `data/checks/scenario_basis_20260717.txt`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`, `scripts/scenario_basis_lib.R`, a new `tests/testthat/test-scenario_basis_lib.R`, `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_channel_scale.md`, `research/README.md`, `CLAUDE.md`, and `research/pcic_coverage.png` only if the coverage group table's md5 moves

Gate: under rule 5's fail, the choice in the Fraser returns to the owner with both generations' scores. `scripts/scenario_basis.R`
reads only the gauge table of `inst/vignette-data/monthly_values.rds` (segment, area, observed and routed flow), none of
which batch 40's rebuild of that bundle (move 34) changes, so it does not wait on it for that; it waits on move 34 because a
rerun there of the coverage report moves `research/pcic_scenarios.md`, which this batch edits; and on move 40 (#297, move 29's
second pull request), which edits one line of it (the owner, 2026-12-06).

The 2026-12-20 pass folds in #355: the coverage report still says no report scores GEOGLOWS v2, which move 40 made
false. Move 25 reruns that report after rules 4 and 5 and has already replaced the line on its branch, and the owner
decided at its plan gate (2026-12-19) that its pull request closes #355. Since the same rerun reports rules 4 and 5
as run, more than #355's one line moves in that report: its check reads as the GEOGLOWS line written as its neighbours.
Members add #355.

### 28. The term check under the current PCIC fetch

- [x] Carried by move 16, #209 (merged in https://github.com/NewGraphEnvironment/wet/pull/264)

#226 reruns the dry-interior term check, whose cache key moved when the PCIC fetch changed, so the small-basin check runs
again. Expected to change one line of one report.

**Touches:** `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_small_basin_20260717.txt`

Gate: none beyond #226's order.

### 29. A newer provincial pin, and Hakai's other four watersheds

- [x] Carried by move 26, #242 (merged in https://github.com/NewGraphEnvironment/wet/pull/250 for #233; #232 waits on the province, under Singles)

#232 pins a newer copy of the province's files and rebuilds what it feeds; #233 adds Hakai's other four Calvert and Hecate
watersheds as stations of their own. Both rebuild the registries and rerun the regulation status once. Both were split from
move 17, which this move waits on.

**Touches:** `data-raw/station_sources_snapshot.R`, `inst/extdata/station_sources/`, `scripts/station_regulation.R`, `scripts/station_sources_hakai.R`, `scripts/station_sources_harvest.R`, `research/station_sources.md`

Gate: the snapshot date; the check on the picked stations that the new copy's January to September 2021 is the portal's;
whether the regulation rule's version moves when a third registry is hashed.

### 30. A HYDAT gauge continued by the provincial station at its site, and the live chaining test

- [x] Carried by move 26, #242 (merged in https://github.com/NewGraphEnvironment/wet/pull/320)

#227: at two sites a natural HYDAT gauge with a 1981–2010 baseline gains recent years from the provincial station there.
#277: the live test of the HYDAT, provisional and real-time chain (Buck Creek, 08EE013) fails on a day ECCC's real-time feed
holds nothing past the provisional archive; it asserts the chaining property instead and skips the real-time expectation,
saying why, on such a day (its `max(d$date)` expectation too), with an offline test on stand-in sources that still fails
when a source repeats or skips days. Found during move 20, which does not
touch station flow; it joins here because #227 edits the same test file.

**Touches:** `R/wet_station_daily.R`, `R/wet_station_list.R`, `inst/extdata/station_sources/`, `tests/testthat/test-wet_station_daily.R`, `research/station_sources.md`

Gate (the owner's, since it changes what a caller reads): provincial days under the HYDAT number, or a helper that joins
them; a same-flow check before any join; how provisional days are labelled beside HYDAT's.

### 31. The runoff products no report covers yet

- [x] Carried by move 27, #243 (merged in https://github.com/NewGraphEnvironment/wet/pull/257)

#225 compares GEOGLOWS v2, TerraClimate runoff and the 1961–1990 runoff isolines with the balance and HYDAT at the same
gauges, with a disagreement log. The BC Water Tool's modelled estimates wait on the Province's release, so the plan files
them as their own issue.

**Touches:** `research/runoff_prior_art.md`, and a new comparison script with its report and a disagreement log (named at the plan gate)

Gate: the metric and gauge set, registered before any number; the questions for the Province go through the owner.

### 32. Ship zone-line blending: the refit and republish

- [x] Carried by move 28, #266 (merged in https://github.com/NewGraphEnvironment/wet/pull/288)

#263 ships the candidate move 16 named under its registered rule, zone-line blending at a 20 km band: the soft shares go
into the province run, which makes a new run key, and the whole chain follows (every AET variant rescored, the comparison,
the pooled test, `scripts/wb_validate.R`, the daily shape, the outputs, the segment tables, the publish BUILD and upload, the
three descriptions the publish guards, the runoff map and the article bundles). #44 closes when it lands. The publish guard
(`scripts/discharge_publish.R`) refuses a BUILD when any file under `R/` or `scripts/` outside the exclusions in
`scripts/discharge_publish_own.R` has changed since the segment tables' commit. The rerun of every segment table here clears
that, but any move that merges between the tables and the BUILD and adds or edits such a file (moves 20, 26, 31 and 32
each would) means the tables are rebuilt again. Move 29 reads the fit this replaces and waits on it.
Moves 31 and 32 read only trait layers of the province run, which are not zone layers, so they do not wait; once this has
merged they run on its run. Waits on move 12, which rewrites the water balance research
file whose figures this refit changes.

**Touches:** `scripts/wb_province.R`, a new `R/wet_zone_soft.R`, `scripts/wb_zone_candidates_lib.R`, `scripts/wb_zone_candidates.R`, `tests/testthat/test-wb_zone_candidates_lib.R`, `scripts/wb_fit_accept.R`, `scripts/wb_fit_lib.R`, `scripts/discharge_publish.R`, `scripts/discharge_publish_own.R`, `README.md`, `research/discharge_publish.md`, `research/water_balance_method.md`, `research/wb_runoff_annual.png`, `data/checks/wb_province_run.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt`, `data/checks/wb_output_20260717.txt`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `data/checks/wb_validation_aet-cfu_20260717.txt`, `data/checks/wb_validation_aet-cgiar_20260717.txt`, `data/checks/wb_validation_aet-cmod16_20260717.txt`, `data/checks/wb_validation_aet-fu_20260717.txt`, `data/checks/wb_validation_aet-fu15_20260717.txt`, `data/checks/wb_validation_aet-fu20_20260717.txt`, `data/checks/wb_validation_aet-fu35_20260717.txt`, `data/checks/wb_validation_aet-lc_20260717.txt`, `data/checks/wb_validation_aet-mod16_20260717.txt`, `data/checks/wb_validation_aet-tc_20260717.txt`

Gate: how a refit on the same HYDAT release is accepted (`scripts/wb_fit_accept.R` takes only a later release, and the
candidates were scored under cfu alone); the band (20 km named, 5 and 10 km also passed); how move 16's registered record
stays reproducible once `zc_zone_soft()` and `zc_zone_dist()` leave the library whose md5 keys its caches; the chinook sites
bundle and site reports rebuilt on the new build or left on the old one; the upload is the owner's.

### 33. GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read

- [x] Carried by move 29, #267 (merged in https://github.com/NewGraphEnvironment/wet/pull/298)

#244 scores GEOGLOWS v2's uncorrected retrospective flow at the calibration gauges through a crosswalk to TDX-Hydro reaches,
under the rule `scripts/runoff_products_rule.R` registers, with its rows in the disagreement log. #258 rewords three places
that state an inferred cause for terra's slow exact extract on a projected CRS, as the per-polygon cost that was measured,
which moves the runoff products report's code line, so one rebuild of that report serves both. #265 re-reads
`research/runoff_prior_art.md`, last verified 2026-09-26, whose ranked products include GEOGLOWS. Waits on move 12, which
revises `research/README.md` and `CLAUDE.md`, and on move 28: the report reads the shipped fit's held-out balance, so it is
rebuilt once, on the fit move 28 ships, and all three products sit beside the same fit. Move 29 is in flight: its plan gate (2026-12-06) split it into two pull requests. The first (PR #298) registers the
rule's amendment and builds the reach crosswalk, and closes #267; the rest of this batch, the runoff products rebuild that
scores GEOGLOWS, the terra wording and the prior-art re-read, is #297, carried by move 40 (batch 46), which takes the
waits that rebuild needs, with moves 25 and 33 waiting on it (the owner, 2026-12-06).

**Touches:** `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, a new `scripts/geoglows_crosswalk.R`, a new `data/checks/geoglows_crosswalk_20260717.txt` (PR #298's files, narrowed by the pass of 2026-12-04; the rest of this batch's files are batch 46's)

Gate: the crosswalk's eligibility rule (drainage area within 10 % of the gauge's accumulated FWA area) and its tests,
registered before any flow is read, as a dated amendment to the registered rule; GEOGLOWS in the existing script or its own; the attribution its licence asks for.

### 34. The Maxan article's test said plainly

- [x] Carried by move 30, #268 (merged in https://github.com/NewGraphEnvironment/wet/pull/273)

#248 opens the Maxan article's section on how five summers can say this with one sentence on how both routes were tested
(a gauge's record hidden and predicted from its neighbours), and says in a clause that the score on Maxan's own five summers
compares only the year-to-year pattern. No rerun; the bundle's guards stay.

**Touches:** `vignettes/short-record-flow.Rmd`

Gate: none.

### 35. The Upper Bulkley logger series

- [x] Carried by move 31, #269 (merged in https://github.com/NewGraphEnvironment/wet/pull/289)

#251 adds the Upper Bulkley River water temperature monitoring program's hourly logger records, published under the Open
Data Commons PDDL, as the second logger series: a script the owner runs once by hand fetches the files, which are pinned with
`fetch = FALSE` and backed up privately, then a registry, placement and check report as for the Nechako series. Waits on move
20, which edits the same research file.

**Touches:** `R/wet_logger_daily.R`, `R/wet_temp_daily.R`, `tests/testthat/test-wet_logger_daily.R`, `inst/extdata/temp_loggers/`, `scripts/temp_loggers.R`, a new `data-raw/temp_loggers_ubr.R`, `research/station_water_temperature.md`, and the series' check report (named at the plan gate)

Gate: the owner runs the fetch; the site ids under move 19's rule.

### 36. The baseline rerun on the screened fill, and on the logger pool

- [x] Carried by #276 and #253, each its own pull request naming move 31 (#269), their phases written into their bodies under `## Plan` when move 31's first pull request (batch 35) was built, 2026-12-04 (merged in https://github.com/NewGraphEnvironment/wet/pull/289)

#276 reruns the baseline's frame, recovery and scores on the fill move 20 ships (screened days beside a gap, an ordered
read, the pinned validation caches), pointing the baseline scripts and `scripts/temp_fill_parity.R` at the validation's
caches, and reruns the Skeena comparison; until it does, `scripts/temp_baseline.R` refuses to score, because the code its
recovery report names has changed. It was filed by move 20 and joins a move other than that one. It reads no logger
series, so it can ship ahead of batch 35's hand fetch. Two of the scripts it edits (`scripts/temp_baseline_traits.R`,
`scripts/temp_baseline_lib.R`), and the frame it rebuilds, are what move 32's catchment build reads and guards, so landing it before that tree's upload refuses the upload. The rescore moves
figures the Bayesian alignment check holds, which reruns and writes a new dated log.
Move 31's plan gate (2026-12-04) cut the move into three pull requests: batch 35 on move 31's branch, then #276 and #253, each its own pull request naming move 31.
#253 scores the whole-station temperature baseline on the logger sites as a second pool beside the gauges, under a rule
registered before any score, as the baseline's was. It reads batch 35's series, so its pool can hold the Nechako and Upper
Bulkley sites, and the fits move 20 changes. A change to the baseline's scripts stales the recovery report, which reruns
first; the Bayesian alignment check reruns on the rows it moves. The traits come from the province run the frame names; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28,
and if 28 has merged first the frame is built where its run is.

**Touches:** `scripts/temp_baseline_traits.R`, `scripts/temp_baseline.R`, `scripts/temp_baseline_lib.R`, `scripts/temp_baseline_rule.R`, `scripts/temp_baseline_recover.R`, `scripts/temp_fill_parity.R`, `scripts/temperature_bayesian_alignment_check.R`, `tests/testthat/test-temp_baseline_rule.R`, `tests/testthat/test-temp_baseline_lib.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `data/checks/temp_fill_skeena_parity.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, and the alignment check's new dated log under the checks folder

Gate: the gauge pool rescored under the rule as registered (#276), or under a dated Amendment 3 since the truth years come
from another archive, before the logger pool's rule is written; #276 its own pull request, which can start
now (move 31's plan gate, 2026-12-04; if `R/wet_temp_daily.R` joins the recovery's code list, batch 35's edit to it
stales the recovery again); landing after the catchment tree's upload or rerunning its BUILD; the logger pool's rule, registered
before any score; which logger sites enter (placed sites only, a site beside a gauge counted once); how a
seasonal record is scored; the Nechako alone or with the Upper Bulkley sites.

### 37. Catchment traits per segment

- [x] Carried by move 32, #270 (merged in https://github.com/NewGraphEnvironment/wet/pull/287)

#249 computes the baseline's eight catchment traits upstream of every segment of the main-flow tree by the station recipe,
with the point a prediction is made at, shows at every station of the holdout frame that the segment's traits equal the
frame's, lists the segments with none and why, and publishes the rows as wet's per-segment products are. It reads the
province run's upstream means, so it runs where the full run is, on move 28's run if that has merged and the
shipped run otherwise; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28.

**Touches:** a new `scripts/segment_traits.R`, `inst/receipt/`, `research/temperature_network_model.md`, and the reader and the check report a new published tree needs (named at the plan gate; the loader is #274's, batch 38)

Gate (stored data, the owner's): the dataset's ID, keys and schema, with crate's open rename of its source family in view;
the point a prediction is made at (the segment's downstream end or its midpoint); whether the station recipe in
`scripts/temp_baseline_traits.R` is called as it stands or made a shared function, which would clash with move 31.

### 38. The catchment traits in Postgres

- [x] Carried by move 33, #280 (merged in https://github.com/NewGraphEnvironment/wet/pull/290)

#274 lets `wet_db_load()` load `catchment/fwa/v1/segment_traits`, a dataset with no time column and two id columns, into
its own schema (`catchment.fwa_v1_segment_traits`, as `wet_dataset_table()` derives it, with each loaded part recorded in
`catchment.wet_load`): one named no-time case in `wet_timebase()` keyed on the unit word `segment_traits` (the tests rename
the dataset's first part), its stop kept for every other word; a load with no time term; the id column named for the
dataset; and a test on move 32's example tree. The loader is called `wet_db_load(conn, catalog, dataset, ...)`, and a second
load of the same parts replaces them, leaving the row count and the load table's rows unchanged. Move 32's test that the
loader refuses this dataset flips, its roxygen ("published discharge", a key with a time column) is rewritten, and the
sentence move 32 writes in `CLAUDE.md` saying the loader does not load it yet is corrected. Filed by move 32, which
publishes the dataset and its reader, so it joins a move other than that one and waits on it. `R/wet_db_load.R`
and `R/wet_catalog.R` are in the air temperature build's code list, and all three are in move 32's catchment build's,
so an edit to them refuses either tree's upload while it is built and not uploaded. All three are on the
discharge publish guard's exclusions, so this move rebuilds no segment table.

**Touches:** `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_traits.R`, `man/wet_db_load.Rd`, `CLAUDE.md`, `research/discharge_publish.md`, `research/catchment_traits_segments.md`, a new `planning/archive/2026-12-issue-280-catchment-traits-postgres/` (the last four added by the pass of 2026-12-04 from move 33's pull request, PR #290, which is built and held until both trees' uploads; move 33 waits on the other moves that edit them, and rebases)

Gate (stored data, the owner's): the table's key (proposed: scenario, forcing, source and `linear_feature_id`); whether it
lands after both the air and the catchment trees' uploads, or reruns both builds with it.

### 39. Diagnostics on the blended fit

- [x] Carried by move 34, #291 (merged in https://github.com/NewGraphEnvironment/wet/pull/338)

#285 brings the diagnostics `research/` cites onto the fit move 28 ships, with zone-line blending, on the release already
shipped: `scripts/wb_small_basin.R`, which refuses a fit whose medians or scoring md5 it does not reproduce, so it cannot
run on the refit as it stands (`research/monthly_error.md`, "By basin size"); `scripts/wb_term_diagnose.R` and
`scripts/wb_gauge_diversion.R` ("The dry interior" in `research/water_balance_method.md`); `scripts/wally_compare.R`
(`research/wally.md`); and `scripts/wb_share_snow.R`, whose guard refuses any fit whose held-out annual differs from the
fit set aside before the snow layers, which blending moves by design. Each statement is read with its date, and a
script reruns only where its statement would change. `scripts/wally_compare.R` holds `inst/vignette-data/monthly_values.rds`
to the fit's held-out annual, so it reruns after batch 40 rebuilds that bundle. The runoff products report is move 40's
(batch 46, #297, move 29's second pull request): it is rebuilt once, on the fit move 28 ships and the bundle batch 40
rebuilds, and batch 46 reads #285's statement on it, so this batch leaves it there. Filed by move 28, so it joins a move other than that one and waits on it.
The two wording edits #285 names, in `R/wet_zone_soft.R` with `scripts/wb_province.R`'s header and in `R/wet_wb_fit.R`'s
`zp<k>` line, each change a hashed file (the province run key, the scoring md5), so they ride the next province run and
rescore, not this batch.

**Touches:** `scripts/wb_small_basin.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_gauge_diversion.R`, `scripts/wally_compare.R`, `scripts/wb_share_snow.R`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/wally.md`, `research/README.md`, `data/checks/wb_small_basin_20260717.txt`, `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_gauge_diversion_20260717.txt`, `data/checks/wally_compare_20260717.txt`, `data/checks/wb_share_snow_20260717.txt`

Gate: each registered check (small basins, term check, licensed use, WALLY) rerun on a later fit as registered or under a
dated amendment; `scripts/wb_share_snow.R`'s guard rethought for a later fit, or the script kept as #16's record of the
fit it read; the two wording edits filed as their own issue to ride the next province run and rescore.

### 40. The article bundles and reports on the blended build

- [x] Carried by move 34, #291 (merged in https://github.com/NewGraphEnvironment/wet/pull/338)

#284 rebuilds what reads the live build once move 28's publish BUILD is uploaded: the article bundles
(`inst/vignette-data/segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `chinook_sites_values.rds`), the Gosnell
site reports and the comparison article's Gosnell numbers (rebuilt on the new build, as move 28's plan gate answered on
2026-12-03), the segment-discharge article's gate check (the refit keeps the adjustment by the headwater arm, not the margin
arm), the two resampled group rebuilds (BULK, SALR, the first run of the sampler copy move 28 edited) and the published one
for BULK, and the monthly gauge, PCIC coverage and channel-scale reports, rerun or named as the record of the build each
read. The bundle scripts hold the tracked publish report to the live build, so they cannot run before the upload, and
after it `data-raw/chinook_sites_data.R` refuses until the Gosnell reports are rerun on the new build.
Filed by move 28, so it joins a move other than that one. Rerunning the gauge comparison revises
`research/monthly_error.md`, which batch 39 revises too, and batch 39's WALLY rerun reads the monthly bundle this batch
rebuilds, so the two are one move, this batch's monthly bundle first. A rerun of the coverage or channel-scale report moves
the PCIC research files moves 24 and 25 edit, so they wait on this one.

**Touches:** `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/departure_site_snow_gosnell_bulk_20260717.txt`, `data/checks/departure_site_snow_gosnell_morr_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/channel_scale_pilot_20260717.txt`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_coverage.png`, `research/chinook_sites.md`, `research/segment_group.md`, `CLAUDE.md`

Gate: the three reports rerun, or each named as the record of the build it read (a rerun of the coverage or channel-scale
report moves the PCIC research files moves 24 and 25 also edit); the segment-discharge article's sentences on the gate and its word cap
(recorded in `CLAUDE.md`). The
upload was the owner's, and the move waited on it; it landed on 2026-12-15.

### 41. The air tree's segment point, pinned as the catchment tree's

- [x] Carried by move 39, #296 (merged in https://github.com/NewGraphEnvironment/wet/pull/306)

#283 makes each air tree segment's point (the midpoint that picks its ERA5-Land cell) with the datum step pinned, as move
32's catchment tree does, through one constant both trees read, so one segment has one point on any database whatever grids
its PROJ ships. Today `ST_Transform(..., 4326)` applies the US Washington–Oregon HARN grid where the database holds it, about
2 % of segments, all south of 49.46° N, moved by up to about 2 m. `scripts/air_publish.R` is in the air build's code list,
so the edit refuses the upload of the tree already built: one air BUILD rerun before the upload, or one republish after it,
and its report counts the segments whose cell moves. Move 32 landed the constant (PR #287). Filed by move 32, so it joins a
move other than that one; it was first folded into move 33, which was already built (PR #290, batch 38 alone, merged only
after both trees' uploads, the owner's decision at its gate), so it is a move of its own.

**Touches:** `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R`, `research/air_temperature_segments.md`, and the air build's two check reports for 2025 (its publish report and its station check); `scripts/air_point_compare.R`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, a new `planning/archive/2026-12-issue-296-air-point-datum/`, and its point comparison's report (the last seven added by the pass of 2026-12-07 from move 39's pull request, PR #306; the moves not yet started that edit them wait on it)

Gate: where the one constant lives (`scripts/segment_traits_lib.R`, where move 32 landed it, or a file both builds read, which enters both code lists, so an edit to it refuses the catchment tree's upload while that tree is built and not uploaded);
before the air tree's upload with a BUILD rerun, or after it with a republish.

### 42. Mean annual discharge on link's minimal network

- [x] Carried by move 35, #292 (merged in https://github.com/NewGraphEnvironment/wet/pull/304)

#279 makes wet's mean annual discharge readable on link's minimal network, the network knowledge tunes its habitat
thresholds on, so the thresholds are tuned on the discharge link classifies on. The minimal network is the full network with
fewer cuts, and it keeps every FWA segment end, so each of its segments lies inside one FWA segment and could take that
segment's published value. Whether wet publishes a table keyed to the minimal network's segments, documents the join, or
leaves the join to knowledge's retune is open. knowledge has an open retune of its flow thresholds on wet's discharge on the
minimal network, which reads what this decides. Waits on move 28, which revises the publish research file and changes the
values a reader takes.

**Touches:** `research/discharge_publish.md`, and the table or reader the gate picks (named at the plan gate)

Gate (the owner's, since it may add stored data): a published table keyed to the minimal network's segments, a documented
join, or nothing in wet (a published table reads the uploaded build, so it waits on move 28's upload too); the main-stem
fill link applies, kept in link or described here.

### 43. Archived planning text that names internal tooling

- [x] Carried by move 36, #293 (merged in https://github.com/NewGraphEnvironment/wet/pull/303)

#282 rewords the lines in archived planning files that name an internal checker or the repository holding it, describing
each check by what it does ("the research-file staleness check"), and keeps new archive READMEs to that wording. No rerun
and no code.

**Touches:** `planning/archive/`, `CLAUDE.md` (if the gate writes the wording rule there)

Gate: the archive READMEs alone (eight name the repository or the checker's script), as the issue asks, or every archived
planning file (66 lines in 43 files name the repository), with the absolute local paths in 54 lines; where "keep new
archive READMEs to that wording" is written down (a line in `CLAUDE.md`'s working conventions, or nowhere in this repo). The
archives of moves that merge after it (move 33's, built in PR #290 and held until two uploads, among them) are covered only by
that rule, or by a later pass.

### 44. The temperature baseline rerun on the screened fill

- [x] Carried by move 37, #294 (merged in https://github.com/NewGraphEnvironment/wet/pull/340)

#276 reruns the whole-station temperature baseline's frame, recovery and scores on the fill move 20 ships (screened days
beside a gap, an ordered read, the pinned validation caches), pointing the baseline scripts and `scripts/temp_fill_parity.R`
at the validation's caches, and reruns the Skeena comparison; until it does, `scripts/temp_baseline.R` refuses to score,
because the code its recovery report names has changed. Its phases are in its body under `## Plan`, written at move 31's
plan gate (2026-12-04), which cut batch 36 into move 31's pull request and one each for this and batch 45; the plan says its
pull request names move 31, which has merged, so it names move 37. Split from move 31, so it joins a move other than that one. `scripts/temp_baseline_traits.R`, `scripts/temp_baseline_lib.R` and the frame
it rebuilds are what the catchment build (move 32) reads and guards, so landing it before that tree's upload refuses the
upload, and the build's frame check reruns on the merged tree. The kriging (#223, move 23) is scored through the same
path, so move 23 waits on this move. The rescore moves figures the Bayesian alignment check holds, which reruns and writes
a new dated log.

**Touches:** `scripts/temp_baseline_traits.R`, `scripts/temp_baseline.R`, `scripts/temp_baseline_lib.R`, `scripts/temp_baseline_recover.R`, `scripts/temp_fill_validate.R`, `scripts/temp_fill_parity.R`, `scripts/temperature_bayesian_alignment_check.R`, `tests/testthat/test-temp_baseline_lib.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `data/checks/temp_fill_skeena_parity.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder

Gate: the plan in the member's body; the gauge pool rescored under the rule as registered, or under a dated Amendment 3
since the truth years come from another archive; landing after the catchment tree's upload or rerunning its BUILD (that upload
landed on 2026-12-15).

### 45. The temperature baseline on the logger pool

- [x] Carried by move 38, #295 (merged in https://github.com/NewGraphEnvironment/wet/pull/349)

#253 scores the whole-station temperature baseline on the logger sites as a second pool beside the gauges, under a rule
registered before any score in its own rule file, with its own script, lib and report, both logger series scored once
(the Nechako and the Upper Bulkley, which move 31 loaded). Its phases are in its body under `## Plan`, written at move 31's
plan gate (which says its pull request names move 31, merged, so it names move 38); no phase of it edits a file the recovery's code list names, so it follows batch 44, which makes what both
frames compute top-level functions of `scripts/temp_baseline_traits.R`. Split from move 31, so it joins a move other than
that one. The Bayesian alignment check reruns on the rows it moves.

**Touches:** a new `scripts/temp_baseline_loggers.R`, a new `scripts/temp_baseline_loggers_lib.R`, a new `scripts/temp_baseline_loggers_rule.R`, a new `tests/testthat/test-temp_baseline_loggers_rule.R`, a new `tests/testthat/test-temp_baseline_loggers_lib.R`, a new `data/checks/temp_baseline_loggers.txt`, `scripts/temperature_bayesian_alignment_check.R`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder

Gate: the plan in the member's body; the logger pool's rule registered before any score (the sites that enter, how a
seasonal record is scored, the thresholds drafted at move 31's gate).

### 46. GEOGLOWS scored at the gauges, the terra wording, and the prior-art re-read

- [x] Carried by move 40, #299 (merged in https://github.com/NewGraphEnvironment/wet/pull/356)

#297 is move 29's second pull request, filed by its first (PR #298, which closes #267) as move 29's plan gate decided
(2026-12-06): `scripts/runoff_products_compare.R` scores GEOGLOWS v2 through the reach crosswalk the first built, under the
registered amendment, beside TerraClimate, the isolines, the held-out balance and routed PCIC, in one report rebuilt on the
blended fit; the terra wording is re-measured and reworded; `research/runoff_prior_art.md` is re-read. It closes #244, #258
and #265 when it merges, and the rebuild reads #285's ask for the runoff products research statement and its date (batch 39
leaves it here). The report holds `inst/vignette-data/monthly_values.rds` to the fit's held-out annual, which only batch 40
rebuilds on the blended fit, so it waits on move 34; it waits on moves 36, 37 and 38 for `CLAUDE.md` and
`research/README.md` (the owner's order, 2026-12-06). Split from move 29, so it joins a move
other than that one, and waits on it for the crosswalk.

**Touches:** `scripts/runoff_products_compare.R`, `research/runoff_products.md`, `research/runoff_prior_art.md`, `research/README.md`, `research/pcic_scenarios.md`, `research/water_balance_method.md`, `CLAUDE.md`, `data/checks/runoff_products_compare_20260717.txt`

Gate: the plan in the member's body and in move 29's archive; any edit to the registered amendment after the first GEOGLOWS
discharge value is read is a dated Amendment 2.

### 47. The rest of the archived planning text

- [x] Carried by move 41, #307 (merged in https://github.com/NewGraphEnvironment/wet/pull/357)

#301 is the remainder of move 36's pass, which reworded the eight archive READMEs that named an internal checker or the
repository holding it: lines in archived planning files, mostly the working and review records of each issue, that name a
checker or helper script or the repository holding them (at least 115 lines in 61 files), and local filesystem paths (at
least 141 lines in 85 files), counted on 2026-12-06 by a search that misses some forms; not counted, other internal tools
and scripts named by name, machine names and local config files (some READMEs among them) and internal commands;
`planning/backlog.md` and a hand-written line of `CLAUDE.md` name that repository too. Split from move 36, so it joins a
move other than that one, and follows it, merged, for the archive and `CLAUDE.md`. A no at its gate closes #301 with the
owner's words, and the move is ticked with #301's address in place of a pull request's.

**Touches:** `planning/archive/`, `planning/backlog.md`, `CLAUDE.md`

Gate (the owner's): whether these records are worth rewording at all, since git history keeps the old wording either
way, or the rule for new archive READMEs is enough; if reworded, which classes, and whether archives written after it are
in scope.

### 48. The shared point said in the catchment lib, and the two trees' points compared

- [x] Carried by move 42, #308 (merged in https://github.com/NewGraphEnvironment/wet/pull/358)

#302 is move 39's follow-up: once the catchment tree is uploaded, `scripts/segment_traits_lib.R` says that the air build
reads `trait_point_pipeline`, and the two published trees' `point_x` and `point_y` are compared segment for segment
through `wet_catalog()` (expected: none differ). Filed by move 39, so it joins a move other than that one, and waits on
it for the rebuilt air tree; the owner's two uploads, which it waited on, landed on 2026-12-15. Since move 39 the lib is in both trees' code lists, so a
comment in it stales both. #249's last ask joins it: the catchment reader, `wet_segment_traits()`, timed over HTTPS on
the published tree and written into `research/catchment_traits_segments.md`, which this batch edits and whose tree it reads
through `wet_catalog()`; move 32 shipped every other ask of #249. The "not yet published" status line of
`research/air_temperature_segments.md` is rewritten for the upload with it (the catchment file's was rewritten when move 33 merged).

**Touches:** `scripts/segment_traits_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, `research/air_temperature_segments.md`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, a new `scripts/segment_point_trees.R`, and its check report under the checks folder

Gate: the comment in the lib (stales both trees' code lists, so each republish reruns its BUILD) or the sentence left
to `CLAUDE.md` and the research files, where move 39's pull request put it; the comparison as a committed script and
report, standalone or built on move 39's point comparison lib.

### 49. The station water temperature file re-read

- [x] Carried by move 43, #313 (merged in https://github.com/NewGraphEnvironment/wet/pull/318)

#309 re-reads the first four sections of `research/station_water_temperature.md` ("The archive", "Junk readings and the
`valid` range", "Days", "Baseline") against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's
`canonical/Parameter=5/` as they stand, dates each, holds the coverage and day-boundary figures to their reports (the plan
says whether either reruns), cuts what a later section supersedes, and points "Not yet done" at the issue that holds each
item. The duckdb note is #113's and the logger rows #215's, and this batch leaves both. Filed by the pass of 2026-12-07; no
open move edits the file, so it is a move of its own.
`CLAUDE.md` (its archive figures are dated 2026-10-03) and the file's row in `research/README.md` are left, and the reader's
code and documentation (`R/wet_temp_daily.R`, `R/wet_window_stats.R`) are read, not edited: a change any of them needs is
filed as its own issue naming move 43, since open moves edit the first two.

**Touches:** `research/station_water_temperature.md`, `scripts/temp_coverage.R`, `scripts/temp_day_boundary.R`, `data/checks/temp_coverage_report.txt`, `data/checks/temp_day_boundary_report.txt` (the two scripts and their reports only where the plan reruns them)

Gate: none for the owner; whether either report reruns is the plan's, recorded with its reason.

### 50. The station water temperature pointers

- [x] Carried by move 37, #294 (merged in https://github.com/NewGraphEnvironment/wet/pull/340)

#312 takes the water temperature archive's station count and its read date from `research/station_water_temperature.md`,
as move 43 leaves it, into `CLAUDE.md`'s "Data Sources" line, which gives 306 stations measured 2026-10-03, and rewrites
the file's row in `research/README.md` to name its logger sections. It takes its figures from move 43's merged file and
from the count move 43 posts on #312, and covers any other `CLAUDE.md` sentence on the archive that move 43's pull request
names as stale, so move 37 waits on move 43. Filed after the last pass's report and naming move 43's member, so it joins
a move other than move 43. Move 34 edits both files
first, for the water balance, and shares nothing else with it; move 37 edits both for the water temperature baseline
(batch 44), so it carries the batch. Moves 38, 40 and 45 edit `research/README.md` too and wait on move 37, so they rebase on it.

**Touches:** `CLAUDE.md`, `research/README.md`

Gate: none for the owner.

### 51. Station sources on the blended build: regulation statuses and Five Mile Creek's provincial years

- [x] Carried by move 44, #341 (merged in https://github.com/NewGraphEnvironment/wet/pull/397)

#335 reruns `scripts/station_regulation.R` from its WFS snapshot on the blended build (no new request): its report names the
catalog digest of the build before blending, and a station moves only where its licensed share crosses 10 % of a `pick`
that is the balance. The statuses are diffed, and "Regulation per non-HYDAT station" in `research/station_sources.md` is
revised where a count moves. #321 finds why 08NH0001's 2021 and 2022 provincial years, joined under 08NJ168 (Five Mile Creek),
sit two to three times above every HYDAT year against the reference gauge: a rating change or gauge move, the reference
gauge in the November 2021 atmospheric river, or the days' provincial status. It is read before batch 53 reads the joined
record as one series. The join table records the regulation table's md5, and `wet_hydat_joins()` refuses a joined number
when it differs, so the join reruns after the regulation rerun, once #321 has said what its two years are. The donor test
reads the regulation table too (its cache key covers the station sources folder), so batch 53's donor report moves for
this reason and for #316's, which the plan attributes apart. #335 was filed by move 34, so it joins a move other than that one.

**Touches:** `scripts/station_regulation.R`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `scripts/station_hydat_join.R`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `scripts/station_hydat_join_rule.R`, `tests/testthat/test-station_hydat_join_rule.R` (only under an amendment), `research/station_sources.md`, and a new `scripts/station_hydat_join_years.R` with its report under the checks folder (named at the plan gate)

Gate: a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days), never decided
by the plan; the join's registered rule changes only by a dated amendment.

### 52. The UTC-7 stations' day stamps and all-zero records in the readers

- [x] Carried by move 44, #341 (merged in https://github.com/NewGraphEnvironment/wet/pull/397)

#317 names the basins UTC-7 covers in `wet_temp_daily()`'s documentation (the Peace, the Liard, and the Columbia and
Kootenay basins, as move 43's re-read measured on the archive), where it says "the Peace and parts of the Kootenays". #319
corrects the comment above `wet_provisional_daily()` in `R/wet_station_daily.R`, which says every daily flow stamp is 08:00
UTC, local midnight: at the 16 UTC-7 stations with flow in the Peace and the Liard it is 01:00 local standard time. It then
measures whether those days' date labels match the day each mean covers. Both came from move 43's re-read and need one
read of the archive's stamps by station. Their edits under `R/` land before batch 53 reruns the donor test, whose cache is
keyed on every file there, so that cache is built once. `R/wet_bcenv_daily.R`'s header gives UTC-7 for the provincial files
as the Peace and Liard drainages, and the plan reads it against the same table. #339 joins them: `wet_station_daily()`
returns 08MG022's provisional discharge (Harrison River below Morris Creek, no HYDAT discharge) as 0 on every one of its
1,400 days, most likely a level-only gauge. The same read of the archive's provisional discharge by station counts the
stations whose every day is 0, and the reader drops them, flags them in `status` or documents the case. #325's inputs
script drops such a record itself; the plan says whether that filter stays once #325's pull request (PR #337) has merged.
#339 was filed by #325's work, which no move carries. On #325's branch `R/wet_station_daily.R` is one of the files
`scripts/temp_flow_lib.R` keys its inputs cache on, so once PR #337 merges, any edit this batch makes to the reader (the
comment fix included) stales `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`,
`data/checks/temp_flow_20260717.txt` and the cache move 45 reads: this batch follows that merge (move 44 waits on PR
#337), and its plan reruns #325's chain or leaves those reports as #325's record. If #339 is documented or flagged, the
text also goes where wet describes the provisional source (`CLAUDE.md`'s "Station flow after HYDAT",
`research/station_flow_departure.md`).

**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, `CLAUDE.md`, `research/station_flow_departure.md`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt`, `research/station_temperature_fill.md` (each of the last eight only where the gate's choices reach it; the research file quotes the three reports' numbers on #325's branch), and a new `scripts/station_day_stamps.R` with its report under the checks folder, if the label check is kept as a script (named at the plan gate)

Gate: #339's choice is the owner's (drop, flag or document an all-zero provisional record), since each changes or
explains what `wet_station_daily()` returns; whether #325's input chain reruns on the archive as it then stands or its
reports stay as #325's record; and, if the label check finds days labelled a day off, the fix, which
changes what it returns at those stations, goes to the owner too.

### 53. The joined gauges in the departure scripts

- [x] Carried by move 44, #341 (merged in https://github.com/NewGraphEnvironment/wet/pull/397)

#316 has `scripts/departure_site.R` and `scripts/departure_donors.R` read the two HYDAT gauges the provincial station at their
site continues (Corkscrew Creek, 08JC017 by 08JC0002; Five Mile Creek, 08NJ168 by 08NH0001) with `c("hydat", "bcenv")`
where `wet_station_list()`'s `continues_hydat` names the gauge, so a departure there reads the gauge's own 1981–2010
baseline into recent years. The donor test also reads 08JC0002 and 08NH0001 as candidate donors under their own numbers, so
each day is counted once across a station's own and joined numbers. Both scripts' registered rules read HYDAT approved
days only (the site script's header, registered at efc23f1 and amended dc33a61, which every site report prints), so
provincial days enter only by a dated amendment to each, the owner's to approve. The tracked reports whose box holds either
gauge are rerun: Naver Creek's two site reports and their two snow reports (08JC017) and the donor report; where Naver's
numbers move, the chinook sites bundle and the comparison article follow. The bundle refuses a site series made by
another version of the site script, so an edit to it reruns all seven site runs and their snow runs, and the plan says
whether the reports' rule line changes at every site or only where a box holds a joined gauge. `scripts/departure_pcic.R`
scores 1951–2012, before any provincial day, so it stays #122's record. Split from move 26, so it joins a move other than that one. It follows batch 51, which
says what Five Mile Creek's two provincial years are, and batches 52 and 56, whose `R/` edits rekey the donor test's cache. Move 34
rebuilds the chinook sites bundle and edits the comparison article and `research/chinook_sites.md`, so this move waits on it.

**Touches:** `scripts/departure_site.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`, `tests/testthat/test-departure_donors_rule.R`, `data/checks/departure_site_naver_bulk_20260717.txt`, `data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_naver_bulk_20260717.txt`, `data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data/checks/departure_donors_20260717_20261028.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `research/chinook_sites.md`, `research/station_sources.md`, `CLAUDE.md`

Gate (the owner's, two registered rules): provincial days admitted by a dated amendment to `scripts/departure_site.R`'s
header rule and to `scripts/departure_donors_rule.R`, each day counted once across a station's own and joined numbers.

### 54. The seasonal form at glacier and snowmelt streams

- [x] Carried by move 45, #342 (merged in https://github.com/NewGraphEnvironment/wet/pull/403)

#331 tests air2stream's five-parameter seasonal form, which needs no discharge, where glaciers or late snowmelt drive the
water: in #325's breakdown (seen after its run, so not a test) the seasonal term cut the air-only form's growing-season
degree-day error at the 70 glacier stations from 144.9 to 135.7 °C-days. A rule registered before any score names the group
(glacier share upstream, and the snowmelt date or not), the margin and the holdout; the five parameters are predicted from
catchment traits and scored on data those numbers were not drawn from (the whole-station holdout's predicted parameters, or
the logger pool), beside the three-parameter baseline in the group and outside it. It reuses #325's forms (`scripts/temp_flow_forms.R`, `scripts/temp_flow_lib.R`, read, not
edited), so the move waits on PR #337's merge, and the baseline's frame and holdout as moves 37, 38 and 46 leave them. As PR
#337 did, it is new scripts only, so no file the recovery report hashes changes and neither the recovery nor the baseline
reruns. The kriging (move 23) predicts the same parameters, so it waits on this move.

**Touches:** `research/station_temperature_fill.md`, `research/README.md`, `CLAUDE.md`, and a new `scripts/temp_seasonal.R` with its rule, lib, test and report (named at the plan gate)

Gate: the rule registered before any score: the group, the margin, the holdout; scored on predicted parameters or on the
logger pool.

### 55. Groundwater as a baseline trait

- [x] Carried by move 45, #342 (#332 dropped at the gate, 2026-12-28) (merged in https://github.com/NewGraphEnvironment/wet/pull/403)

#333 first finds a measure of groundwater contribution (a baseflow index from separating flow at the gauges, aquifer or
surficial geology mapping, or a modelled baseflow share), and a groundwater term in the equation comes later, only if the
trait points that way. It is held in one side table keyed to the baseline's frame (new scripts only, as batch 54), and
scored on the whole-station holdout under a rule registered before any score. It closes once its rule is scored and its
follow-up is filed as its own issue. The floodplain trait this batch also held was taken out at the gate on 2026-12-28: the
published floodplain layers cover the whole upstream basin of 40 of the frame's 209 stations, so it waits on layers for the
other watershed groups, and scores later as one more column of the same side table.

**Touches:** `research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, and a new `scripts/temp_trait_candidates.R` with its rules, side table and report (named at the plan gate)

Gate: the groundwater measure, picked once each candidate is read; the rule registered before any score; a trait that passes enters
`wet_segment_traits()` and the published catchment tree only through its own issue (stored data, the owner's).

### 56. The snap: the lake flag on a refused snap, and gauges off their watershed's own line

- [x] Carried by move 44, #341 (merged in https://github.com/NewGraphEnvironment/wet/pull/397)

#345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the
refused candidate's upstream area, not the gauge's, so it can be `TRUE` or `FALSE` for a stream the gauge is not on
(08KD001 `TRUE`, 08EC014 `FALSE` in knowledge's low-flow run, which now sets it to `NA` where a snap is refused). wet's
analyses read `lake` only on accepted snaps, so no wet output moves.

#361: the snap keeps the candidate whose upstream area is closest to the gauge's, and a side channel or a short connector
that the watershed lookup gives the river's polygon carries the river's area, so it can win by a fraction of a per cent. At
three temperature gauges (08KH006, 08MH141, 08NM050) the published `pick` there is routed PCIC on the side channel or
connector, 0.007 to 0.99 m³/s, where the river's own segment, 14 to 62 m away, reads 8.9 to 221; the balance's flow is the
river's at all three, since it reaches a segment through the lookup polygon. In the water balance's stations file, 5 of the
336 accepted calibration stations and 3 of the 117 accepted test stations are off their watershed's own line. Two causes: at
08MH141 and 08NM050 the river is a candidate and loses inside the area tolerance; at 08KH006 `fwa_indexpoint()` offers one
candidate a stream, and the river's, its nearest segment, has no lookup polygon, so the snap drops it and the river's next
segment is never offered (the fwapg fork has an open issue on the segments the lookup has no row for). The snap takes each
candidate's area through the same lookup batch 60 measures, so the batch reads that measurement before it sets its rule, and
move 44 waits on move 47. The batch decides how the snap treats a candidate off its own line (prefer one on it within the
area tolerance, or look further along the named stream), leaves a gauge on a side channel by name where it is (08GE001), and
measures which stations move, with `scripts/station_snap_sweep.R` taught to compare two versions of the snap, or a new script
if that cannot be done (the plan says which), over every station a caller snaps: the water balance's stations
(`scripts/wb_stations.R`, and the gauge comparison in `scripts/wb_output.R`), the departure scripts and their snow libs, the
temperature baseline's frame, the article bundles and maps under `data-raw/` and `scripts/vignette_map_lib.R`, the air
station check, and the channel-scale pilot (`scripts/channel_scale_pilot.R`, whose tracked report names its commit, so it is
measured and not rerun). The station regulation table keeps its own copy of the picker under its registered rule, and
`scripts/temp_loggers.R` places the logger sites with that copy, so neither moves with the snap nor is rebuilt; the copy
stops matching, which the lib's comment and `research/station_sources.md` say. `own_line_pick()` in
`scripts/temp_baseline_own_line.R` is a measuring rule that nothing uses to place a station. Both edits are under `R/`, so
they land before batch 53 reruns the donor test, whose cache is keyed on every file there, as batch 52's do. The stations
file and the fit are rebuilt only on the owner's word; the next HYDAT release's refit, which #76 and #334 ride, is where a
rebuilt stations file would otherwise go. Move 46's gate left the three temperature gauges where they are in the baseline's
frame (the owner, 2026-12-20: their scores moved by hundredths of a °C-day). #361 was filed by move 46, so it joins a move
other than that one. Members: #345, #361.

**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `research/station_snap.md`, `scripts/station_regulation_lib.R` (its comment's line reference), `research/station_sources.md`, and the comparison's report under the checks folder; only where the gate reaches them, `scripts/wb_stations.R`, `data/checks/stations_wb_20260717.txt`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`

Gate (the owner's): `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped
candidate and means something only where `accepted`; a caller outside wet reads it, and either is undone by a later edit.
For #361, the rule for a candidate off its watershed's own line, shown with the stations it moves (up to 8 of the 453
accepted), and whether the stations file and the fit are rebuilt in this move (a refit, which reruns every report the fit
feeds) or the change rides the next HYDAT release's refit; the baseline's three gauges stay where move 46's gate left them
unless the owner reopens that answer.

### 57. The discharge file's header

- [x] Carried by move 42, #308 (merged in https://github.com/NewGraphEnvironment/wet/pull/358)

#344: the `**Issues:**` list in the header of `research/discharge_publish.md` names no #274, though its "A dataset with no
time column" paragraph (the catchment traits loaded into Postgres) cites it. The plan adds it in order, between #266 and
#279, and touches nothing else. Found in the review of move 34's merge, so it joins a move other than that one: move
42, which writes up the catchment tree's reader.

**Touches:** `research/discharge_publish.md`

Gate: none for the owner.

### 58. The baseline frame's gauges off their own line, and the Nadina River logger's stream

- [x] Carried by move 46, #353 (merged in https://github.com/NewGraphEnvironment/wet/pull/362)

Two corrections move 38's review found in what its logger pool rule holds fixed. #351: three of the 209 gauges the
whole-station baseline's frame keeps (08MH141, 08KH006, 08NM050) sit on segments `routed_own_line_sql` reads as off their
watershed's own line, so the stream-to-watershed lookup gives them another line's polygon and the frame takes their
traits from it; the logger pool tests own-line for its sites and the gauge frame does not. Two of the three are side
channels carrying under a fifth of their segment's observed flow, so the river's polygon the lookup gives may be the
right catchment, and a side channel may have no polygon of its own; the catchment tree already keeps such segments'
traits and flags them `other_line`. The batch first reads what each gauge's traits would be from the polygon of the
stream it sits on (the province run's upstream means for those polygons, from the full run or a bundle cut to them) and
how far each pool's scores move; only on the owner's choice does the frame's code change, which reruns the recovery, the
baseline, the logger pool and the Bayesian alignment check, and stales the catchment tree, whose code list names the
frame script and its report. #348: the Nechako logger NHG_01FW014 ("Nadina River above Nadina Lake") is left unplaced by
move 38, its coordinates settling no stream; the batch finds the stream from the holder's site sheet or report, puts its
segment in `checked`, reruns `place` and the series report. `place` reads the 5 nearest candidates by the station
regulation rule's registered constant, and the named river was the 8th, so placing it there needs a count local to
`scripts/temp_loggers.R`, not a change to that rule. The site has no complete growing season, so no score moves. Either
edit changes what move 38's logger pool rule fixes (the gauge frame's key, and the md5 over the series' files), so the
two land as one dated amendment, which moves the commit the logger script names, and one logger pool rerun. Records that
name the frame as it stands (move 24's channel temperature report among them) stay as their own builds' record. Both
issues name move 38's umbrella, so they join a move other than that one, and the move waits on move 38; move 45 waits on
it, since its batches score on the frame and the logger pool. Members: #351, #348.

**Touches:** each only where the gate's choices reach it: `scripts/temp_loggers.R`, `inst/extdata/temp_loggers/nhg_15053907_placement.csv`, `data/checks/temp_loggers_nhg_15053907.txt`, `scripts/temp_baseline_loggers_rule.R`, `scripts/temp_baseline_loggers.R`, `data/checks/temp_baseline_loggers.txt`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `scripts/temperature_bayesian_alignment_check.R`, `research/temperature_bayesian_alignment.md`, `research/station_temperature_fill.md`, `research/station_water_temperature.md`, `research/catchment_traits_segments.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder

Gate (the owner's): the three gauges kept on the river's polygon (as the catchment tree keeps `other_line` segments),
reassigned to the polygon of the stream they sit on, or dropped, read beside how far each pool's scores move and a margin
set first (the baseline rule's 10 °C-day displacement, or another); a frame change landing before the catchment tree's
next upload, with its BUILD rerun, or after it; the logger's stream from the holder's published site sheet, a question
to the holder only on the owner's word for its wording, and if neither settles it #348 closed with that reason or kept
open; a dated amendment to the logger pool's rule moving its series md5, and its gauge frame key if the frame changes.

### 59. The catchment tree's manifest and the catalogue checks, exported

- [x] Carried by move 47, #366 (merged in https://github.com/NewGraphEnvironment/wet/pull/375)

#363: a reader that checks the catchment tree's manifest before it reads (knowledge's segment low-flow script) reaches three
internals through `wet:::`: `wet_traits_catalog_url`, the manifest's URL; `wet_catalog_verify()`, each part's size and ETag
against the manifest's md5; and `wet_catalog_digest()`, the md5 of the sorted key and md5 lines, which that script records.
`wet_catalog()` is exported, and its default URL is the discharge tree's, so a caller names the catchment tree's manifest
through an internal or by typing its URL, as `?wet_db_load`'s example does. The air tree's URL, `wet_air_catalog_url` in
`R/wet_air_daily.R`, is internal in the same way, so the gate settles both trees' names together. The batch exports the three
as they behave now (or gives `wet_catalog()` a way to name the tree in place of the URL), each with an example that runs and
a place in the reference index, or says in the help that they stay internal. Both files are in the published trees' build
checks: `R/wet_catalog.R` in the catchment and air trees' code lists, `R/wet_segment_traits.R` in the catchment tree's, so
the edit lands before each of those two trees' next BUILD or reruns it. The discharge build's guard already counts other
files changed since its tables were made, so the edit adds no rerun there. Once PR #337 merges, the edit to `R/wet_catalog.R`
also stales #325's inputs cache, which `scripts/temp_flow_lib.R` keys on that file: any rerun of that chain comes after this
batch, and whether it reruns stays batch 52's gate. The departure donor cache is keyed on every file under `R/`, and move 44,
whose donor rerun builds it, waits on this move, so it is built once. Filed from knowledge's run, which no move carries.
Members: #363.

**Touches:** `R/wet_catalog.R`, `R/wet_segment_traits.R`, `NAMESPACE`, `man/wet_catalog.Rd`, `tests/testthat/test-wet_catalog.R`, `_pkgdown.yml`, and a new `man/wet_catalog_verify.Rd` (the plan names the help pages); only where the gate reaches it, `R/wet_air_daily.R`

Gate (the owner's, since another repository reads them): the URL and both helpers exported as they are, which is a promise to
that reader that only a deprecation undoes; a way for `wet_catalog()` to name the tree in place of the URL; or all three left
internal and said so, which exporting later undoes. Whether the air tree's URL is named the same way. Whether the edit waits
for each tree's next BUILD or reruns them.

### 60. Segment area on double-line rivers

- [x] Carried by move 47, #366 (merged in https://github.com/NewGraphEnvironment/wet/pull/375)

#364: along the upper Bulkley above the Morice, the catchment tree's upstream area (`log_area`) does not grow steadily
downstream. Measured for this pass in the published BULK part (built 2026-12-04T22:59:28Z) against the local fwapg: five
double-line main-flow segments (edge type 1250; 17076630, 17077989, 17078112, 17077858, 17077857) between route measures
215,473 and 219,823 m read 1,103 km², among segments reading 1,050 to 1,056 below and 886 above, because the
stream-to-watershed lookup gives them a river polygon of the Bulkley coded at a local code downstream of their own, whose
upstream area is the river's at that code. The issue's four 886 km² segments are among 17077784, 17077792, 17077852, 17077840
and 17077861, the river's own area there. So the outliers read high, not low as the issue has it, and a running maximum taken
downstream would keep the wrong values. The own-line test compares the blue line and the watershed code only, so these
segments pass as `own`. Every reader of the lookup meets the same polygon: the catchment traits; the discharge segment table
(the balance reaches a segment through it, routed `runoff_mm` is divided by its area, and `pick` compares the two); the daily
table (`scripts/segment_daily_output.R`), the publish's value checks (`scripts/discharge_publish.R`) and the one-group
rebuild (`scripts/segment_group.R`), which each read it themselves, so a rule in the segment table's script alone fails the
publish; the snap, which takes each candidate's area through it, and the station regulation rule's copy of the picker; and
the logger pool, which gives each logger site its polygon by it (`scripts/temp_baseline_loggers_lib.R`). The batch takes its
list of readers from a search for the lookup's name, not from this text. The batch counts the case province-wide first
(double-line main-flow segments whose lookup polygon is coded off their own local code, the area gap, and how many are a
frame gauge's, a placed logger site's or an accepted snap's segment), then the owner decides how such a segment takes its
area: from its own codes, from the fwapg fork's main-flow tree, which builds each tree segment's area from the watershed
polygons, or the lookup as it stands, documented; a change to the lookup itself is the fwapg fork's to make. The catchment
build checks the published traits at the baseline frame's stations, so a rule that changes a frame gauge's segment changes
the frame too, which move 45 scores on: move 45 waits on this move. An edit to `scripts/segment_traits_lib.R` stales both the
catchment and the air trees' code lists. A rebuild of the catchment tree passes its own checks only on the province run the
baseline's frame is on (`768876badf`; the shipped fit is on `042b51cc4a`, which differs from it in the zone shares alone): it
is built where that run is still held, or the frame is first rebuilt on the shipped run, and the report then takes that run's
name. Any change to the frame, by that rebuild or by a rule that changes a frame gauge's segment, reruns what batch 58 lists
(the recovery, the baseline, the logger pool and the Bayesian alignment check) and needs a dated amendment to the logger
pool's registered rule, which fixes the frame, so it is the owner's. A republish of the discharge tables leaves every output
that read the build before it to be rerun or named as that build's record. The plan takes that list from two searches, not
from this text: the scripts, articles and README that call `wet_catalog()`, `wet_catalog_digest()`, `vd_published()`,
`wet_segment_monthly()` or `wet_segment_daily()`, or read the table loaded from the build in Postgres, and what reads the
bundles they write under the vignette data folder, the README's figure among them. Move 25 reruns one of them, the PCIC
coverage report, which refuses to run until the publish report on its branch is the live build's, so a republish here goes
after move 25 merges, or move 25 brings it in first. A republish of the catchment or the air tree reruns
`scripts/segment_point_trees.R`, which expects one catchment report under the checks folder, so a report under a new run's
name replaces the old one. The main-flow case is written in wet's own part of `CLAUDE.md`, above the generated conventions;
the shared rule there on side channels' lookup area is generated, so it changes only at its source, by an issue. Filed from
knowledge's run, which no move carries; the issue's body is corrected with the measurement, since knowledge's reader acts on
its reading. Members: #364.

**Touches:** `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `CLAUDE.md`, and a new `scripts/segment_lut_area.R` with its report under the checks folder (named at the plan gate); only where the gate's choices reach them, `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `data/checks/segment_traits_768876badf.txt` (or the report under the rebuilt run's name), `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, the files batch 58 lists for a frame change, the outputs those two searches find for a discharge republish, `data/checks/segment_point_trees.txt`, and the air tree's build report

Gate (the owner's, once the count is in): the area such a segment takes, shown with how many segments change and by how much;
a rebuild of the catchment tree (and of the air tree, if `scripts/segment_traits_lib.R` changes) and of the discharge segment
tables, monthly and daily, each overwriting a published tree in place (the earlier parts are not kept), in this move, with
the reruns a republish needs, or as its own issue; for the catchment tree, which province run it is built on, and so whether
the frame is rebuilt first; a frame change, with the reruns and the amendment to the logger pool's rule it needs; a lookup
defect reported to the fwapg fork.

### 61. The shipped province run and its fit made again

- [x] Carried by move 48, #371 (merged in https://github.com/NewGraphEnvironment/wet/pull/376)

#370: the full province run behind the shipped fit, `042b51cc4a`, was built in a worktree that was removed before the run was
moved into the main checkout, so it is on no machine; `data/wb/` where the full runs are kept holds `768876badf`, whose zone
shares are not the published ones. Measured for this pass: the key worked out from today's code and the cached inputs' names
is `042b51cc4a`, so a rerun of `scripts/wb_province.R 4` should land on it (about 19 min from an empty directory, by the
first run's log), as long as no file the key hashes changes first: #334's wording edits are such a change and stay out. More
was lost than the issue lists. The fit directory went with the run, so a flow rebuild also needs `fits.rds`,
`aet_winner.txt`, `pooled_variant.txt` and `shape_daily.rds`, then `output/`, which `scripts/wb_output.R` makes from the
run's upstream means in about 4 min; the diagnostics and the article bundles read `cv_aet-cfu.rds` too. No scoring file has
changed since the fit was made, and `pooled_variant.txt` is held with the older run's fit, so the scoring chain is run again
(two passes, about 10 min, and the daily shape, 1 min) and held to the published `fits.rds`: copying the held `fits.rds` back
would prove nothing about the run.

The batch makes the run in a directory of its own, after comparing the R, terra, GDAL and sf versions with those the refit's
archive records, since the key hashes file names and code, not the database's polygons or the software. It then checks, before
anything moves: `scripts/wb_refit_accept.R --run`, which holds `sample/`, `upstream/` and the run's rasters to the older run
in every column but the zone shares, and those to move 16's cached shares (still held); and a new script for what no check
does yet, every group's sample against the published `fit/` samples, the fit against the published `fits.rds` by content, and
`output/` against the published watershed parts. `identical()` is expected; a difference within 1e-9 relative, the bar
`scripts/segment_group.R` uses, is attributed and reported. The chain's tracked reports carry no commit, so each should come
back byte-identical. `data/checks/wb_province_run.txt` stays as the first run's log.

Then the run moves into the main checkout in one step with the older run's move, once nothing is found running against
`data/wb`: every script that finds the run by `wb_key_dir()` or `trait_run_dir()` stops when there are two complete ones, so
`768876badf` goes one directory deeper, as earlier runs did. It is set aside, never deleted: the temperature baseline's frame
and the catchment tree are checked on it. After the move a script that needs the older run, or that is a record of the fit
before blending, stops or fails where it finds the shipped run in its place, and `scripts/temp_baseline_traits.R` would build
a frame on the shipped run without a word. The batch takes the list from a read of every script that finds the run, not from
here, then tries once, and writes in `CLAUDE.md`, how such a script is pointed at the set-aside run (a checkout whose own
`data/wb` links that run alone), with no edit to `scripts/segment_traits_lib.R`, which would stale both trees. The monthly
and daily segment tables are not made again here: a rerun writes a new commit into the two reports the publish and the
article bundles are held to, the daily one takes 39 GB and over two hours, and the next flow rebuild makes both. `CLAUDE.md`
says what each place holds, and its rule on removing a worktree, which names run logs only, names the runs under `data/wb`
and built trees under `data/publish` too: this is the second time a removed worktree took what the record cites. Two open
moves need this batch first only if the owner answers so at their gates: move 47, if the flow tables change now, and move 44,
if batch 56 rebuilds the stations file and the fit in that move. Filed while planning move 47, so it joins a move other than
that one. Members: #370.

**Touches:** `CLAUDE.md`, `research/water_balance_method.md` (its line on which reruns reproduced), and a new `scripts/wb_run_published.R` with its report under the checks folder (named at the plan gate); only if a rerun moves them, `data/checks/wb_output_20260717.txt`, `data/checks/wb_validation_20260717.txt`, `data/checks/wb_aet_compare_20260717.txt`, `data/checks/wb_pooled_test_20260717.txt`, `data/checks/wb_shape_daily_20260717.txt` and the validation report of each variant

Gate: none expected, since each step has a published value to meet. A sample, a coefficient or an output value further
from the published one than 1e-9 relative goes to the owner with its size, before anything is moved into the main checkout.

### 62. The discharge build's code check

- [x] Carried by move 48, #371 (merged in https://github.com/NewGraphEnvironment/wet/pull/376)

#368: `scripts/discharge_publish.R` stops when a file under `R/` or `scripts/` has changed since a segment table's commit,
but for those on `publish_own` (`scripts/discharge_publish_own.R`), a list last extended for the zone adjustment candidates,
with the work since not added. `scripts/segment_daily_output.R` holds the monthly table to the same list. Measured for this
pass at 01ae2839: 37 files, the same for both tables, and none is sourced by the three table scripts or what they source, nor
holds a function they call, directly or through another function under `R/`, `R/wet_station_daily.R` and
`R/wet_station_list.R` included. The batch repeats that trace on the tree it is built on, since the open moves and PR #337
add scripts of their own, reads by eye what a trace cannot see (a function called by a built name, code run when the package
loads), and adds the files that pass, grouped by the work they belong to, batch 61's new script among them. A file that fails
stays off the list. The list falls behind each time a script is added, so the plan decides how that is caught before a build:
a check that derives the tables' reach from their `source()` calls, as the air and catchment trees' tests derive their code
lists, and names each file added or changed since the tables' commits that is neither reached nor listed (unbounded, it would
also name 91 files unchanged since, among them the scripts that make the run and the fit, where a change should stop a
build). As a test that fails, it would turn PR #337 and moves 23, 44, 45 and 47 red once they bring main in, since each adds
scripts and none lists the list among its files; so it reports without failing, or the batch adds the line to each open
move's umbrella and Touches. The tables themselves were removed with the run (batch 61), so the next flow rebuild makes them
again whatever the list says; the list then decides whether a later change to an unrelated file stops the build after it.
Filed by the last pass's review, which no move carries. Members: #368.

**Touches:** `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`

Gate: none for the owner.

### 63. The catchment tree's area on segments measured further down their river

- [x] Carried by move 49, #378 (merged in https://github.com/NewGraphEnvironment/wet/pull/381)

#373 builds the rule the owner chose on 2026-12-22: a segment on its polygon's own line, whose lookup polygon has a local
code below the segment's own, takes `log_area` from the main-flow tree's `upstream_area_ha`; every other segment keeps the
area it has. That is 53,833 main-flow segments, 37,102 of them now more than 5 % off (`data/checks/segment_lut_area.txt`).
The rule's functions exist (`sla_class()`, `sla_rule_area()`); the build and its checks do not use them. The tree is built
on the province run the live one names, `768876badf`, which is set aside and reached from a worktree of links, as
`CLAUDE.md` says. The main-flow tree carries no fwapg commit, so the build and its receipt name it by an md5 of what they read, as the count does, and name the lookup beside it, which that md5 does not cover.

What the build meets. The station check holds `log_area` to the temperature baseline's frame within a relative 1e-12, and
five of the 209 gauges are in the case (08JB002, 08LE020, 08LF033, 08NE039, 08NL050, all within 0.2 %); the owner left the
baseline as it is, so the check names those five and holds them to the tree's area. The status and share checks restate the rule from the lookup,
so the area needs a check of its own that does not pass through the build's code: every row in the case equal to the tree's
area, every other row equal to the live build's. The check that each polygon carries one set of traits (`chk_shared` in `scripts/segment_traits.R`) counts
`log_area` in the set, so it would fail: it leaves the area out in the case, and the help and the research file, which say segments on one polygon share their traits, are reworded, and so is `research/temperature_network_model.md`, which says every segment's traits are read at its polygon. crate's schema describes `log_area` as accumulated over the polygons, so its wording
(and a column, if the owner wants one) goes in a crate release first, since the build reads the schema at the installed release's
tag. `trait_code_files` sits in `scripts/segment_traits_lib.R`, so the edit stales the air tree's code list as well: that
tree is not rebuilt here, and its next upload needs a build. `scripts/segment_lut_area.R` takes the published area from
this tree, for its flow counts too, so after the upload it finds no gap and cannot count what batch 64 changes: the batch gives it the polygon's area from the province run
(`upstream_area_m2`, which both builds read and neither upload changes), or keeps the 2026-12-22 report as the record before and makes the script a check
that the rule holds. Today the two trees agree on these segments, both at the polygon's outlet; they disagree from this tree's upload until batch 64's. Every file in `trait_code_files`, the help in `R/wet_segment_traits.R` and `R/wet_segment_monthly.R` among them, is edited before the build, since the upload refuses a listed file changed since, so the help is worded to be true before and after the upload. If this tree is uploaded when built, the help of both trees says they differ until batch 64 uploads, and batch 64 takes that out; the flow readers' files also key PR #337's inputs cache, so the edit stales it if that has merged. If it is held, batch 64 uploads it. It can be held only with neither a column nor a `v2`: either changes what `wet_segment_traits()` asks for, and a test holds the reader to the build, so the merged reader would fail on the live tree until the upload. After the upload `scripts/segment_point_trees.R` reruns, since it holds the live digest; knowledge's reader records the
build it read, so it is told of the new one by an issue there. Split from move 47, so it joins a move other than that one.
Members: #373.

**Touches:** `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `scripts/segment_lut_area.R`, `scripts/segment_lut_area_lib.R`, `tests/testthat/test-segment_lut_area_lib.R`, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_point_trees.txt`, `inst/receipt/catchment_fwa_v1.yaml`, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`; only if this tree is uploaded before batch 64's, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `research/discharge_publish.md`; only if the answer is a `v2`, `DESCRIPTION` and the files that name the dataset IDs, which the plan lists by a search; only if a column or a status is added, `data-raw/traits_example_data.R`, `inst/extdata/traits_example.csv`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-wet_db_load.R`, `DESCRIPTION`

Gate (the owner's): whether a row says which area it carries, by a column or a status (stored data, and a crate schema change
that the flow tables would follow) or by the help alone; whether a row may hold an area at the segment beside shares and means at the
polygon's outlet, with the help saying so, or those go to missing; whether the 362 places where the rule makes a new fall
(it mends 2,642 of 4,053 and leaves 1,411) and the 812 segments whose tree area is a share of a polygon by length are
accepted and said in the help, or keep the published area; whether the change is a correction inside `v1`, which overwrites
the published tree in place (the earlier parts are not kept, so undoing it means building them again), or a change of meaning, which by `research/discharge_publish.md`'s
version rule lands as `v2` beside `v1` and keeps the old numbers readable, one answer for both trees (on the flow tables a `v2` also renames `pick` to `is_default`, as that file records, which changes the S3 prefix, crate's schema, the Postgres table and the query fresh reads it with); and whether this tree
is uploaded when built, the two trees disagreeing until batch 64's upload, or, with neither a column nor a `v2`, held until then.

### 64. The flow tables on the same segments

- [x] Carried by move 50, #379 (merged in https://github.com/NewGraphEnvironment/wet/pull/390)

#374 applies the same rule to the flow tables: the balance's flow at a segment in the case is taken over the main-flow
tree's area, routed PCIC's `runoff_mm` is over that area too, and `pick` is made again. 20,497 segments publish the balance
there, 14,874 of them on an area more than 5 % off; with the balance's depth of runoff kept, 600 would publish routed PCIC
in its place and 3 the other way. It waits on move 49, whose gate settles whether a row says which area it carries and
whose batch settles how the case is counted once the catchment tree has changed; and on move 25, whose coverage report
refuses a live build other than the one its branch names and which edits the script this batch reruns. Two more of batch 63's answers carry over. If its tree was held, this batch uploads that tree before the flow tables, from a checkout where no file in `trait_code_files` has changed since its build, and takes that batch's steps after the upload; if it was uploaded, this batch takes the note that the trees differ out of both trees' help. And its answer on the 362 falls and the 812 areas sets which segments the rule covers here, and so the 600 and the 3.

What the build meets. The rebuilt province run holds no segment tables (move 48), so the monthly and the daily table are made
first (13 minutes, then about 2.4 hours and 39 GB, by the zone-blending refit's record), with the rule in both. Four build and
publish scripts make the lookup join themselves and all need the rule: `scripts/segment_output.R`, `scripts/segment_daily_output.R`,
`scripts/discharge_publish.R`, whose value checks remake the balance through the lookup, and `scripts/segment_group.R`.
`scripts/segment_lut_area_lib.R` is on the list of files no segment table reads (`scripts/discharge_publish_own.R`), so a table
script that sources it takes it off, or the list's test fails. The build and its receipt name the main-flow tree by its md5 and the lookup beside it, as batch 63's do. Where batch 63's answer marks the row, by a column or a status, or is a `v2`, the flow tables' schemas go in a crate release before the tables are made, since the build refuses a column or a schema the installed release does not hold. The watershed parts are per polygon and do not change: the
batch shows it by comparing the 24 `watershed_monthly` parts' md5s with the live manifest's, since the build prints only a total.

After the upload, what read the build before it is rerun or kept as that build's record. The plan takes the list from three searches (what calls `wet_catalog()`, `wet_catalog_digest()`, `vd_published()` or a segment reader, or reads the table loaded in Postgres; what reads the bundles those write; and the prose that states the pick counts or what area `runoff_mm` is over), not from here. This pass's reading of them: the three bundles of the
segment-discharge article, the article itself and the README's map; the Gosnell site's two departure reports and the comparison
article's bundle; the coverage report, and its map, since the group table counts the picks; the network join; the group rebuild's three reports; the
gauge comparison, which must equal the article's gauge table; and `data/checks/temp_baseline_own_line.txt`,
`data/checks/wb_run_published_20260717.txt` and `data/checks/runoff_products_compare_20260717.txt`, which name the build or a
bundle's md5 and can stay as records with that said. #374 expects the article's checks to meet the change at the
gauges; read for this pass, they do not: they read only routed PCIC at the calibration gauges, whose flow does not use the area, and the published balance on
three Bulkley segments, none in the case. The four scripts that work out routed PCIC's runoff at the gauges (`scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R` and the article's two data scripts) take the stations file's area, not the published `runoff_mm`, so its scores there stay as they are unless the plan changes that area, and then in all of them at once and before the tables are made: it would move 8 calibration gauges, 07FD004 the furthest, 6.3 %. `scripts/station_regulation.R` reads the build too, two of its
stations in the case publishing the balance (HRB2634, 08LG0013): batch 51 reruns it and the station join in move 44, so this
batch reruns them only if move 44 has merged first. PR #337's inputs read the published days, and its inputs cache is keyed
on both segment readers' files, so if it has merged, this batch's help edits alone stale that cache, which move 45 reads, and its three
reports: they are rerun or kept as its record, as batch 52's gate has it. Split from move 47, so it joins a move other than that
one. Members: #374.

**Touches:** `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/discharge_publish.R`, `scripts/segment_group.R`, `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R`, `inst/receipt/discharge_fwa_v1.yaml`, `scripts/segment_lut_area.R`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_lut_area.txt`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `man/figures/readme-pick.png`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `research/pcic_coverage.png`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `research/discharge_publish.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`; only if the row is marked or the answer is a `v2`, `tests/testthat/helper-discharge.R`, `DESCRIPTION` and what else names the tables' columns or dataset IDs, which the plan lists by a search; only if batch 63's tree was held, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_point_trees.txt`; only if it was uploaded first, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`; only if move 44 has merged first, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv` and `data/checks/station_hydat_join_20261028.txt`; only if PR #337 has merged, its three reports (`temp_flow_inputs`, `temp_flow_recover` and `temp_flow` under the checks folder)

Gate (the owner's): whether the balance keeps the polygon's depth of runoff over the new area, so its flow is today's scaled
by area and 603 segments change their default source, or takes the segment's own depth, which nothing works out today, so it
is new work with its own count; and the upload, which under batch 63's answer overwrites the published flows in place (undone only by building the old tables again) or lands beside them as a `v2`, with `pick` renamed `is_default` and the files that name the dataset IDs added to what this batch touches. Which older
reports are rerun and which stay as the record of the build they read is the plan's.

### 65. Scenario flows per segment

- [x] Carried by move 51, #385 (merged in https://github.com/NewGraphEnvironment/wet/pull/400)

#382 builds what move 25's two checks cleared: mean flow per segment for 2011–2040, 2041–2070 and 2070–2099, annual and
monthly, each as a value and as a change from the same run's own 1981–2010. PCIC's gridded CMIP5 runs serve the Fraser (six
models under two pathways) and its routed CMIP6 runs the coast, Columbia and Peace (nine models under two pathways, TaiESM1
with nothing on the coast). It waits on move 50 for three things: the owner's answer on whether a flow on a segment measured
further down its river keeps its polygon's depth of runoff, the flow tables' `area_source` column, and the code that applies
the area rule. The Fraser's flows need all three; the routed half needs them only for its depth of runoff and the column.

It is probably more than one pull request, in two halves that can be built apart. The Fraser half needs nothing from fwapg:
2,136 more gridded files (about 31 GiB, one request at a time at least 10 s apart, under the shared reader's lock, by the
transport in `scripts/scenario_basis_lib.R`), accumulated month by month as `scripts/scenario_basis.R` does. The rest needs
fwapg's crosswalk job run for up to 18 runs, about 17 GiB each. That job reads another of PCIC's hosts, whose robots.txt
refuses every agent, three batches at once with no pause and no lock, so how it should read them is the owner's to settle
before the first request. No issue in the fwapg fork carries that work, so the plan files one there, and reads the fork's
open question on routing PCIC's flow on the FWA instead, which could replace the job if PCIC publishes gridded runoff for
the CMIP6 runs. One session reads from PCIC at a time.

What the build meets, read for this pass. `wet_db_load()` refuses a scenario with more than one default row per segment and
month, and `wet_segment_monthly()` stops on a second row for a segment, month and source. So several periods in one scenario
need both changed, and several models need the reader changed, and the loader too if each model has a default row. The reader
also asks for every source it knows, and stops where a scenario lacks one, so a new source needs a rule per scenario or the
historical read breaks. crate's schema allows several periods in a projection's partition, but says one default row per
segment, month and scenario, and names neither an RCP pathway nor a source for gridded runoff wet accumulates, so a crate
release comes first in either half. The published dataset has one manifest, rewritten whole from one local tree, so new
partitions, or a new dataset in the same tree, need the historical parts, 33 GB, in the tree that publishes them, and
`scripts/discharge_publish.R` empties that tree at each build and writes the historical scenario alone. They also change the
live build's digest with no historical value moved, so what batch 64 reruns or keeps as a record is gone through again. A
separate tree avoids that, but needs its own variable name and probably the bucket opened to anonymous reads of it.
`R/wet_catalog.R` and `R/wet_db_load.R` are in the air and catchment trees' code lists, and `R/wet_segment_monthly.R` in the
catchment tree's, so an edit stales each tree's next upload; `R/wet_catalog.R` and `R/wet_segment_monthly.R` also key PR
#337's inputs cache, if that has merged. cd's open exploration of future climate asks to share names, periods and models, so
the answers here are told there. Split from move 25, so it joins a move other than that one. Members: #382.

**Touches:** a new `scripts/scenario_output.R`, a new `scripts/scenario_output_lib.R`, a new `tests/testthat/test-scenario_output_lib.R`, a new `data/checks/scenario_output_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_monthly.R`, `DESCRIPTION`, `research/pcic_scenarios.md`, `research/pcic_hydrology.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`; only if the shared test tree gains a scenario, `tests/testthat/helper-discharge.R`, `inst/extdata/discharge_manifest.json`; only if the answer is new partitions or a new dataset in the published tree, `scripts/discharge_publish.R`, `scripts/discharge_publish_lib.R`, `tests/testthat/test-publish_report_live.R`, `inst/receipt/discharge_fwa_v1.yaml`, `data/checks/discharge_publish_20260717.txt`, and the records that name the live digest, which the plan lists by a search; only if it is a separate tree, a new `scripts/scenario_publish.R`, a new `data/checks/scenario_publish_20260717.txt` and a receipt declaration named for that tree's ID

Gate (the owner's): new `scenario=` partitions of the published dataset, a new dataset in the same tree, or a separate tree
with its own variable name and bucket access; in any of them, the scenario names the Fraser's CMIP5 pathways take beside the
CMIP6 ones, and the `source` name for a gridded run wet accumulates, which is neither of today's two; the period labels, since
2070–2099 and 2041–2070 share a year; whether each model's rows are published or the ensemble's alone, and its statistic (the
median and the range over models); how a change is stored (a column, rows of its own, or worked out on read; in flow or in
percent); the default source per period; whether TaiESM1 is used in the Columbia and Peace, which needs fwapg's job changed
for it, or left out everywhere; how fwapg's job reads PCIC; whether the Fraser is built and published first or everything at
once, which would make this move wait on fwapg's job; and the upload. How the two generations differ where the Fraser meets
the coast and the Columbia is measured before the second of the two is published, and a Fraser published alone says that
check has not been run.

### 66. A segment's own depth of runoff, measured

- [x] Carried by move 52, #392 (merged in https://github.com/NewGraphEnvironment/wet/pull/402)

#388 measures how far the balance's depth of runoff at a segment's polygon is from the segment's own, on the 53,833 main-flow
segments whose polygon is measured further down their river. Since move 50 the flow published there is the polygon's depth over the
segment's own area, which assumes the depth upstream is the same. The batch reports the difference by basin size and by
how far apart the two areas are. It changes nothing published: a yes to carrying the segment's own depth, with what that does to
`runoff_mm`, `coverage`, the monthly shares and the daily shape, is its own issue naming this move. The next pass places that issue
with or ahead of the first of batches 67 and 68 to rebuild the tables, so they are built once.

What the measurement meets, read for this pass. `fwapg.mainflow_tree_area_polygons` gives a polygon to one segment at most, so the
polygons above a segment come from walking `downstream_id` in `fwapg.mainflow_tree_area` upstream. 53,288 of its 3,245,453
polygons are given to no segment, and 1,116 count in part at other segments (`shared_ha`), so each walk is held to the
tree's own `upstream_area_ha` before a depth is worked out from it. The published build's `fit/`
holds the fit and every watershed group's sample of the layers it reads, so the measurement can run
from those and a database that holds the tree, with no province run. The tree gives a whole polygon to the highest segment
lying in it, and 812 of the segments take a share of a polygon by length, an estimate, so the report keeps those apart. The rule
that draws the sample of segments is written before any depth is read. The 11 accepted calibration gauges and two short-record
test gauges on these segments today are measured whether the sample draws them or not, since batch 67 needs them, and so is
segment 702643531, where move 44's recommended snap would put 08KH006. Split from move 50, so it joins a move
other than that one. Members: #388.

**Touches:** a new `scripts/segment_depth.R`, a new `scripts/segment_depth_lib.R`, a new `tests/testthat/test-segment_depth_lib.R`, a new `data/checks/segment_depth_20260717.txt`, `scripts/discharge_publish_own.R`, `research/discharge_publish.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's, twice): at the plan, before any depth is read, how large a difference is worth rebuilding the flow tables for;
once the numbers are in, whether the tables should carry the segment's own depth, shown with what that would change
in the published columns.

### 67. The next refit: a newer HYDAT release, gauges on the area above them, and the snap and wording held for it

- [x] Carried by move 53, #393 (merged in https://github.com/NewGraphEnvironment/wet/pull/426)

One refit of the water balance takes three things that each need it. #389: today 11 of the 336 accepted calibration gauges, and
2 of the 117 accepted short-record test gauges, stand on a segment measured further down its river, so their depths are over a larger or smaller area than the one above the gauge, 6.3 % at
07FD004 and under 3 % at the rest. #76: 08KD006's new snap, which the owner left for the next HYDAT release's refit on
2026-10-27. #334: the wording on zone shares and `zp<k>`, in files whose md5s name the province run and the scores, so
an edit alone makes both again. The refit also takes whatever move 44 decides on gauges snapped off their river. ECCC serves
HYDAT 2026-10-19, and only until its next release, so the refit takes whichever is served when it starts: the window is fixed at
1981 to 2010, so a later one brings revisions and no new years. A backup is kept before anything reads it.

What the refit meets, read for this pass.

- **#389's area is in `scripts/wb_cv_lib.R`,** not the stations file: the fit takes the province run's accumulated area
  at the gauge's polygon, and the four scripts #389 names take it from there, so one edit there changes the fit and all four.
  The run holds no area above the gauge, so that is read from the main-flow tree and carried, most simply in the stations
  file. The guard on routed PCIC's error compares at the one decimal `scripts/pcic_routed_compare.R` prints, which the
  change does not move, so both compare at more first.
- **What #389 does to the fit is measured apart.** Both sides of the acceptance rule would carry the new area, so it judges the
  release alone. The shipped release is scored before and after the change, and the difference in held-out error,
  overall and at those gauges, is reported beside the verdict.
- **The gauges are listed again** on the stations file the refit makes: move 44's recommended snap would add 08KH006.
- **#76 needs the database changed first.** The local fwapg does not hold the tie-break in `fwa_indexpoint()`. The fork has it as one
  migration file of three. That file alone replaces one function. The fork's own update script would apply all three here, since
  this database records no version: they also replace both `fwa_watershedatmeasure()` functions and refill
  `whse_basemapping.fwa_named_streams`. `research/station_snap.md`, the live snap tests and `scripts/station_snap_sweep.R` were all
  written for an earlier version of that file, so they are held to the present one, in a trial, before the owner is asked.
- **The acceptance script reads both fits from one province run,** and refuses one not current under today's scoring code
  (`scripts/wb_fit_accept.R`). #334's edits give the run a new key, so the shipped release's fit is made again under
  the new run before the newer one is compared with it. The script takes only a later release. A refit on the shipped one needs
  an acceptance rule of its own, registered before any score, since `scripts/wb_refit_accept_rule.R` was written for one candidate.
- **Two checks stop on a province run they do not know** (`scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`):
  each takes a dated amendment.
- **The comparison with other groups' products stops on either release.** `scripts/runoff_products_compare.R` holds each gauge's area to
  its polygon's, which #389 parts, and its registered rule names both that area and the July release. So
  `scripts/runoff_products_rule.R` takes a second dated amendment, then `scripts/geoglows_crosswalk.R`, which matches on the gauges'
  areas, is run again, and then the comparison.
- **On a newer release the coverage report needs one edit:** `scripts/pcic_coverage.R` looks for the channel-scale and scenario reports under its
  own release's date, and those two stay July's.
- **Any upload makes the two Gosnell site reports run again,** on July's release: the comparison article's data script stops unless
  they read the live build.
- **Move 44's answers change what is left.** If it makes the stations file and the fit again itself, this batch is
  #389 and #334, and #76 too unless the database was changed first. If it leaves the snap as it is, #76 is 08KD006 alone.
- **It is probably two pull requests,** as the last refit was (moves 28 and 34): the refit, the tables and the upload, then the
  diagnostics and the article bundles. The last build of the flow tables took about 7.3 hours on a shared machine, and 45 minutes more to upload.
- **What it leaves alone:** the catchment tree and the temperature baseline read an earlier province run and are not made again. The
  tree's code list names `scripts/wb_small_basin.R` and the logger baseline's names `scripts/wb_fit_lib.R`, both edited here, so each report then
  stands as a record of the code before. Once the
  stations file is, the baseline's gauge frame can be rebuilt, and the owner is asked then about its three gauges.
- **One more may ride:** if fwapg has settled its downstream walk by then, #111 may change the fit's folds, which are
  hashed into the scores too. It stays a single until then.

The plan lists what reads the release, the run or the build by four searches: the release's date, `wb_release()`, `wb_hydat()` and
`wb_shipped_release` in `scripts/`, `data-raw/`, `R/` and the tests; what sources `scripts/wb_cv_lib.R`; what calls the catalogue or a segment reader; and the gauge counts, 315 and 283,
written as numbers in the scripts and the tests. #389 was split from move 50, so
it joins a move other than that one. Members: #389, #76, #334.

**Touches:** `scripts/wb_cv_lib.R`, `scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_stations.R`, `scripts/wb_fit_lib.R`, `scripts/wb_province.R`, `R/wet_zone_soft.R`, `R/wet_wb_fit.R`, `man/wet_wb_fit.Rd`, `scripts/wb_fit_accept.R`, `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`, `scripts/discharge_publish.R`, `scripts/segment_output.R`, `inst/receipt/discharge_fwa_v1.yaml`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-wet_station_daily.R`, `tests/testthat/test-publish_report_live.R`, `data/checks/wb_province_run.txt`, `data/checks/segment_lut_area.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/monthly_map.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `research/wb_runoff_annual.png`, `research/station_snap.md`, `research/water_balance_method.md`, `research/monthly_error.md`, `research/discharge_publish.md`, `research/segment_group.md`, `research/wally.md`, `research/runoff_products.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/temperature_bayesian_alignment.md`, `research/README.md`, `CLAUDE.md`, `tests/testthat/helper-fwapg.R`, `tests/testthat/test-wet_station_snap.R`, `scripts/station_snap_sweep.R`, `data/checks/station_snap_sweep_20260717.txt`, `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_compare.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `scripts/wally_compare.R`, `scripts/pcic_coverage.R`, `tests/testthat/test-vignette_data.R`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/discharge_network_join_20260717.txt`, a new report of `scripts/temperature_bayesian_alignment_check.R`, and each of the fit's, the tables' and the diagnostics' reports, new under a newer release's date or rewritten under the shipped one's; only if the shipped release is scored again, a new `scripts/wb_refit_area_rule.R` and a new `tests/testthat/test-wb_refit_area_rule.R`

Gate (the owner's):

- Which federal data: the newest release, or the July one the balance uses now? The newest brings recent corrections, under a rule
  for accepting it that is already written. July moves nothing else to a new release, but its rule has to be written first.
- May the local database take the change #76 needs? The one file is undone by loading the older function again. All three also
  replace two more functions and refill a table, so a copy of each is kept first.
- At the gauges whose area changes, is the climate the one read at the polygon, as published flow there has it, or the
  one above the gauge, as batch 66 measures it? The second fits those gauges on what the flow tables do not yet carry.
- Which other scripts move to the newest release? The departure, station and temperature scripts read the same default, and
  several of the departure and station ones stop on any release but July's: each keeps July's by its setting, or its rule is amended. Reports
  not rerun stay as records of the July release, the two Gosnell ones aside.
- Does the refit wait so that one build and one upload also carry batch 68, or the segment's own depth if move 52's
  answer was yes? Waiting saves a build and a reload in every repository that reads the flows, and holds the refit back.
- The upload, which replaces the published flows. The old ones come back only from a copy kept first.

### 68. Routed PCIC's flow at the segment

- [ ] Carried by move 54, #394

#387 gives routed PCIC's rows what move 50 gave the balance's. On the 53,833 segments whose polygon is measured further down their
river, fwapg shares a sub-basin's flow by the polygon's area, so routed flow there is the one at the polygon's outlet. It is the
default on 33,314 of them, and by a first estimate over 5 % too high on about 21,000. The mend is the fwapg fork's: the share
taken by the segment's own area, and the routed runs published again. This batch then loads the runs, scores them at the gauges,
builds the monthly and daily tables with routed `runoff_mm` over the segment's own area and `area_source` reading
`mainflow_tree` on both sources' rows, and makes `pick` again from both flows at the segment: a first estimate moves 185
defaults to routed PCIC and 263 to the balance.

It waits on the fork, and on move 52, since `pick` compares the balance's flow at the segment: if move 52's answer is that this flow needs the
segment's own depth, `pick` is made after that depth is in the tables, or it is made twice. On 715 of the segments a PCIC outlet sits on the segment itself, so its share does not set the flow; 33 of the 772
outlets there publish a flow off by a factor of 2 or more from PCIC's own, which is where the outlet was placed and
is checked apart. Reports that name fwapg's commit and the routed run's fingerprint are rerun or kept as records of the runs
before. Every station status that rests on the default flow is worked out again, since most of
the stations outside HYDAT on these segments read routed PCIC. The catchment tree's earlier parts are kept until this batch lands. Split from move 50, so it joins a move other than that
one. Members: #387.

**Touches:** `scripts/segment_flow_lib.R`, `scripts/segment_flow_check_lib.R`, `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/segment_flow_compare.R`, `scripts/discharge_publish.R`, `inst/receipt/discharge_fwa_v1.yaml`, `inst/extdata/discharge_manifest.json`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `tests/testthat/helper-discharge.R`, `tests/testthat/helper-segment-flow.R`, `tests/testthat/test-segment_flow_lib.R`, `tests/testthat/test-segment_flow_check_lib.R`, `scripts/pcic_routed_compare.R`, `data/checks/pcic_routed_compare_20260717.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md`, `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_flow_compare_20260717.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `research/discharge_publish.md`, `research/segment_group.md`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/catchment_traits_segments.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- The default source made again, shown with the segments it moves.
- Whether one build and one upload also carry batch 67, or the segment's own depth if move 52's answer was yes.
- The upload, which replaces the published flows. The old ones come back only from a copy kept first.
- Deleting the catchment tree's earlier parts once this is live, which cannot be undone.

### 69. The Fraser's scenario flows published

- [x] Carried by move 55, #406 (merged in https://github.com/NewGraphEnvironment/wet/pull/415)

#398 publishes what move 51 built: mean flow for 1981–2010, 2011–2040, 2041–2070 and 2070–2099 on the Fraser's 1,012,101
segments, from PCIC's twelve gridded CMIP5 runs (six models under two pathways). The accumulations are kept, one per run and
period, on the machine that made them, so no answer at the gate needs a request to PCIC; a last period of 2071–2099 would be one
accumulation a run made again from the files already there, a mean of 29 years where `scripts/scenario_output.R` counts a period
built only at 30. No per-segment table was written, so the step from polygon to segment is run once the form is chosen.

What the build meets, read for this pass.

- **A crate release comes first.** The published schema asks for exactly one default row per segment, month and scenario. It
  names the scenarios `historical`, `ssp245` and `ssp585`, no RCP pathway, and the sources `pcic_routed` and `wet_balance`,
  neither of them a gridded run wet accumulates. It already lets a partition hold several periods, and names `ensemble` as a
  forcing.
- **The loader and the readers.** `wet_db_load()` refuses a second default row for a segment and month in one scenario, whatever
  its period. `wet_segment_monthly()` stops on a second row for a segment, month and source, and asks for both of today's
  sources unless told otherwise, stopping where a scenario lacks one, so a new source needs a rule per scenario or the
  historical read breaks. Several models need the reader changed, and the loader too if each model has a default row. Its source
  lookup, `wet_segment_sources()`, is the daily reader's too.
- **The published tree.** `scripts/discharge_publish.R` empties its local tree at each build and writes the historical scenario
  alone, and one manifest lists the whole tree. So new partitions, or a new dataset in that tree, need the historical parts, 33
  GB, beside them, and they change the live build's digest, which the plan searches the tracked reports for; the two Gosnell
  site reports are run again after any such upload. A tree of its own avoids both, and needs a variable name, a name in
  `wet_catalog(tree = )`, a receipt declaration, and probably the bucket opened to anonymous reads of it.
- **An upload deletes what its own build does not hold.** With a tree of its own this batch shares nothing with move 53's upload
  of the historical flows. In the published tree, move 53's or move 54's upload would delete the scenario parts, since today's
  build holds the historical scenario alone. Under that answer this batch builds and uploads after move 53, on that live build,
  and every later build of the tree carries the scenario parts.
- **`scripts/scenario_output.R` reads July's release and today's gauge bundle.** It finds its reference reports by the shipped
  release, which the refit's first pull request moves: from then on it is run with `WET_HYDAT_RELEASE=20260717`. It also holds
  `inst/vignette-data/monthly_values.rds` to the md5 rule 5's report names, and the refit's second pull request makes that bundle
  again. From then on it needs the bundle as rule 5 read it too, and it refuses one that is not committed: so it runs in a
  checkout that holds that bundle, or is edited to read it from elsewhere. Rule 5's report is not made again.
- **The Fraser's edge.** This half takes the segments whose polygon is in the Fraser's basin; batch 70's goes by the PCIC domain
  of a segment's outlet. The segments where the two disagree are counted here, from the polygons and the stored crosswalk, with
  no CMIP6 run, so no flow published here is withdrawn later.
- **What a published set says of itself:** these runs have no glacier model, so change at glacier-fed sites lacks glacier
  retreat; and each change is within one run, against its own 1981–2010, never the other pathway's or the historical run's.
- **Other records.** `R/wet_catalog.R` and `R/wet_db_load.R` are in the air and catchment trees' code lists, and
  `R/wet_segment_monthly.R` in the catchment tree's, so an edit stales each tree's next upload. All three are in the code list
  of `scripts/temp_trait_candidates_lib.R`, and `R/wet_catalog.R` and both segment readers key the inputs of
  `scripts/temp_flow_inputs.R`; both reports then stand as records of the code before.

cd's open exploration of future climate asks to share scenario names, periods and models, so the answers here are told there. If
the owner wants the Fraser and batch 70 published at once, this batch settles the form and builds the readers, #398 stays open,
and the next pass places its upload with batch 70. The last period's years are told to the fwapg fork before it builds a period
of its own. Named by move 51, so it joins a move other than that one. Members: #398.

**Touches:** `scripts/scenario_output.R`, `scripts/scenario_output_lib.R`, `tests/testthat/test-scenario_output_lib.R`, `tests/testthat/test-worker_exports.R`, `data/checks/scenario_output_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_catalog.R`, `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_catalog.Rd`, `man/wet_db_load.Rd`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_monthly.R`, `tests/testthat/test-wet_segment_daily.R`, `DESCRIPTION`, `research/pcic_scenarios.md`, `research/discharge_publish.md`, `research/README.md`, `README.md`, `CLAUDE.md`; only if the shared test tree gains a scenario, `tests/testthat/helper-discharge.R`, `inst/extdata/discharge_manifest.json`; only if the answer is new partitions or a new dataset in the published tree, `scripts/discharge_publish.R`, `scripts/discharge_publish_lib.R`, `tests/testthat/test-publish_report_live.R`, `inst/receipt/discharge_fwa_v1.yaml`, the publish report under the release then shipped, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, and the records that name the live digest, which the plan lists by a search; only if it is a tree of its own, a new `scripts/scenario_publish.R`, a new `scripts/scenario_publish_lib.R`, a new `tests/testthat/test-scenario_publish_lib.R`, a new `data/checks/scenario_publish_20260717.txt` and a receipt declaration named for that tree's ID

Gate (the owner's):

- Where do the scenarios go: into the published tree, as new parts of today's dataset or a dataset beside it, or into a tree of
  their own? In the published tree they share its uploads: every later upload has to carry them or it deletes them, and this
  batch waits for move 53's. A tree of their own leaves today's flows alone, can be deleted if it is wrong, and needs a name and
  probably the bucket opened to anonymous reads of it, both of which are asked here too.
- What are they called? Anyone who reads them types the names of the two pathways and of the source, so a later change breaks
  their code.
- Is the last period 2070–2099, as built, which shares the year 2070 with the one before, or 2071–2099, which shares none and
  averages 29 years?
- Is each model published (631 million rows over the four periods) or the ensemble alone (105 million, one row a pathway)? The
  ensemble alone hides how far the models disagree beyond the statistic chosen, and adding the models later is another build and
  upload. If the ensemble is published, which statistic: the scenario report gives the median, lowest and highest of the six.
- Which row does a reader get who asks for one: the ensemble's, or one model's? The schema allows one default per segment, month
  and scenario.
- Is a change published beside the flow, or left for the reader to work out? As a column of today's dataset it rewrites every
  historical part too, and every database that has loaded them drops the table and loads it again. In flow or in percent, which
  has no value where the baseline is zero.
- Are rows published for the 12,248 segments off their polygon's own line, side channels among them, each carrying that line's
  flow?
- Where part of the upstream area lies outside PCIC's cells (5,239 segments), is the flow the covered depth over the whole area,
  as built, or the mean over the whole area, as the check that cleared these runs scored it?
- Which product takes the segments at the Fraser's edge where the two halves disagree, shown with the count?
- The Fraser alone now, saying its boundary with the coast and the Columbia has not been checked, or at once with batch 70,
  which has no date?
- The upload. A tree of its own is undone by deleting it; the published tree comes back only from a copy kept first.

### 70. Scenario flows on the coast, Columbia and Peace

- [ ] Carried by move 56, #407

#399 gives the coast, Columbia and Peace the same periods from PCIC's routed CMIP6 runs, placed on the atlas by the fwapg fork's
crosswalk job, as routed PCIC's 1981–2010 is. Rule 4 found 16 of the 18 runs whole; TaiESM1's two have no series on the coast.
The fork has an open issue for the runs and has tried none: about 17 GiB of daily series a run, fetched once, then a build for
each of the four periods, about an hour each by its own estimate.

It waits on that work, and on two moves here. Batch 68 says what depth of runoff and `area_source` a routed row takes on a
segment measured further down its river. Batch 69 says what form a scenario row is stored in, the last period's years, and which
product takes the segments at the Fraser's edge. The fork's own order matters too: its mend to a segment's share of local flow,
which move 54 waits on, rebuilds the crosswalk's weights, which every run shares, so a CMIP6 run built before it is built again,
though not fetched again. So is a last period built before batch 69 settles its years, if it settles on others. 1981–2010 is built for every run because
each change is taken within one run. If the owner's answer in the fork is not to run the job, this move goes back to a pass.

Three answers are the owner's before the fork's first request, so they are asked where that work is planned and not at this
move's gate. How the job reads PCIC: three requests at once with no pause, as it is written, about 1.5 hours a run by its own
estimate, or one at a time at least 10 s apart, as wet's readers do: about 13 hours of transfer a run at the pilot's pace, and
about 4 more of pauses at its 37 outlets a request. The robots.txt of the host it asks refuses every agent, and one session
reads from PCIC at a time. Whether TaiESM1 is run inland, which needs the job changed, or left out. And whether to run the job
at all, or wait on the fork's open question of routing PCIC's runoff on the atlas itself, which needs gridded runoff for the
CMIP6 runs; PCIC's gridded portal held none on 2026-11-25.

What wet builds: the loaded runs read by model, scenario and period, and the difference between the two generations of runs
where the Fraser meets the coast and the Columbia, measured before the second half is published. `wet_segment_sources()` names
one fwapg run today, and `scripts/pcic_routed_lib.R` stops unless there is exactly one. So the new runs are read by arguments of
their own; a second row there would change that file, which both flow tables are built with. Where the Fraser's parts
are already published, its upload holds them too, or it deletes them. The limits it states: TaiESM1 has no coast, and PCIC's routed network does
not reach the Liard, the Yukon and Alsek headwaters, the Hay or, almost entirely, the Skagit. Named by move 51, so it joins a
move other than that one. Members: #399.

**Touches:** a new `scripts/scenario_routed.R`, a new `scripts/scenario_routed_lib.R`, a new `tests/testthat/test-scenario_routed_lib.R`, a new `data/checks/scenario_routed_20260717.txt`, `scripts/discharge_publish_own.R`, `R/wet_segment_monthly.R`, `man/wet_segment_monthly.Rd`, `tests/testthat/test-wet_segment_monthly.R`, `tests/testthat/test-worker_exports.R`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_hydrology.md`, `research/discharge_publish.md`, `research/README.md`, `README.md`, `CLAUDE.md`, and the publish script and report batch 69 leaves, which the plan names

Gate (the owner's):

- TaiESM1 inland, if the fork made its runs: its Columbia and Peace flows published, or left out so the coast, Columbia and
  Peace have the same models. Its own rows can be added by a later upload; an ensemble published without it would then change.
- The upload, asked with what would undo it, which depends on batch 69's answers.

### 71. The published files read at their new address

- [ ] Carried by move 57, #417

#409 points wet's five default addresses at `https://fresh-bc.data.a11s.one/`, where the same files are served with a free monthly
allowance. Keys, sizes and ETags are the bucket's: read on 2027-01-01 for the four manifests, each answering a range request. The
bucket's own address keeps working, and each option still takes it.

What the change meets, read for this pass.

- **The publish scripts use the same constants to check an upload.** `scripts/discharge_publish_lib.R` and
  `scripts/air_publish_lib.R` stop unless their address is wet's default, and tests hold the catchment and scenario ones to it. Each
  script asks that address which parts are live already, and verifies the upload there. A part is overwritten in place and carries no
  cache header, so a copy kept by the network between could answer for the old bytes. Three requests for one part on 2027-01-01
  were each passed to the bucket, which does not show what happens after an overwrite. So the publish libraries keep the bucket's address, and
  what holds them to wet's default is rewritten to say that the two name one tree.
- **How long a part is kept is measured before the default moves.** A reader just after an upload could get a new manifest beside an old
  part, and the segment readers do not check parts. Move 53's upload overwrites the flow tables' parts, so the default also waits until that
  upload is done, or until the measurement shows nothing is kept. If a part is kept, the default does not move until parts carry a
  cache header or the copies are cleared after each upload.
- **Stored addresses.** `segment_values.rds`, `segment_map.rds` and `monthly_values.rds` hold the bucket's address, and
  `tests/testthat/test-vignette_data.R` and two checks in `vignettes/segment-discharge.Rmd` compare it with the default. `scripts/segment_group.R`,
  `scripts/segment_lut_area.R`, `scripts/wb_run_published.R` and `scripts/vignette_data_lib.R` ask whether the live build is being read by the
  same comparison, so they would refuse, or file their report as a local tree's, for someone who sets the option to the bucket. One internal comparison that
  takes either address as the same source serves all of them, and no bundle is rebuilt for this.
- **Tracked reports stay as they are.** They name the bucket's address, and the guard that reads the publish report's line takes any
  address in it. `tests/testthat/test-publish_report_live.R` expects wet's default there, so its expected line takes the publish one.
- **Code lists.** `R/wet_catalog.R` is in the air, catchment and scenario trees' lists, and each of the other four files
  in at least one, so each tree is built again before its next upload. None of these three is waiting to be uploaded. The five files are all on
  the discharge build's list of files that no flow table reads.
- **A move that is building may hold an older copy.** Move 53 uploads from its own branch. Its publish report will name the bucket's
  address, which the comparison above accepts.

A table loaded by `wet_db_load()` after this names the new address in its comment. The one program known to compare that comment
has taken both since 2026-12-31 (#409). The release note says the default is new and the old address still works. Members: #409.

**Touches:** `R/wet_catalog.R`, `R/wet_segment_monthly.R`, `R/wet_air_daily.R`, `R/wet_segment_traits.R`, `R/wet_pcic_years.R`, `man/wet_catalog.Rd`, `scripts/discharge_publish_lib.R`, `scripts/air_publish_lib.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/wb_run_published.R`, `scripts/vignette_data_lib.R`, `tests/testthat/test-wet_pcic_years.R`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-scenario_publish_lib.R`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-vignette_data.R`, `tests/testthat/test-publish_report_live.R`, `vignettes/segment-discharge.Rmd`, `research/discharge_publish.md`, `research/pcic_scenarios.md`, `research/README.md`, `CLAUDE.md`; only if parts are kept and take a cache header, `scripts/discharge_publish.R`, `scripts/air_publish.R`, `scripts/segment_traits.R`, `scripts/scenario_publish.R`

Gate (the owner's), only if the measurement shows that parts are kept:

- May the default move with a remedy in place, or does it stay on the bucket? Without one, a read just after an upload can mix old and new files. A move
  is undone by pointing the default back.

### 72. Where a new HYDAT release comes from

- [ ] Carried by move 57, #417

#405: `wet_hydat()` fetches a missing release by script from a folder the host's `robots.txt` asks every agent to leave alone, in about six requests, and on
2026-12-29 that was refused twice. One plain request on 2026-12-31 was served. Every release wet pins has a backup, so only the
first fetch of a new one is affected.

- **Stopping the download** leaves the checks as they are: the file is whole, and its `VERSION` is the release asked for. The error names
  the file, the page to get it from and the cache path. The helpers that reach ECCC go, and with them the message that says which
  release it serves now.
- **Keeping one request** means wet's own request for the named file, since tidyhydat's function reads the index again. A release
  ECCC no longer serves then shows as a missing file.
- **Tests skip on one class of error** (`tests/testthat/helper-hydat.R`), which either answer keeps; its comment says a release still served is downloaded.
- **`R/wet_hydat.R` is not on the discharge build's list of files that no flow table reads,** so a publish build over tables made before the edit
  refuses. The list's test refuses the file as it stands, because `scripts/wb_output.R` and `scripts/wb_stations.R` open HYDAT through it. Either
  `own_reached` and `fit_reached` in `tests/testthat/test-publish_own.R` both gain it, one with the reason an edit moves no table and the
  other with the reason it changes neither the run nor the fit, or the tables are made again before the next build. Move 53 does not meet this while its branch takes no merge between its tables and its upload.
- **No report goes out of date by this.** The file is in the code lists of `scripts/temp_flow_lib.R` and
  `scripts/temp_trait_candidates_lib.R`, as files of batch 71 are. The reports made under those lists, `data/checks/temp_holdout_sensitivity.txt`
  among them, already name earlier code than main's (read 2027-01-01), and none is made again for this.

Found by move 53, so it joins a move other than that one. Members: #405.

**Touches:** `R/wet_hydat.R`, `tests/testthat/test-wet_hydat.R`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-publish_own.R`, `scripts/discharge_publish_own.R`, `CLAUDE.md`

Gate (the owner's):

- Does wet stop downloading HYDAT, so that a person fetches each new release in a browser and wet checks it? Or does it keep one request
  for the file, sent when a person asks for a release, from a folder the publisher asks scripts not to read? Stopping costs a few
  minutes at each new release. Either can be changed later.

### 73. The seasonal form's rule, registered before the 2026 air

- [ ] Carried by move 58, #418

#401 asks whether air2stream's seasonal form should replace the three-parameter form at reaches with no record, on data that has not
already pointed at the answer. That data is the 2026 season at the gauges, whose water is in the archive at 154 of the 209 stations
(read 2026-12-29), and the logger sites. The air comes with cd's daily cube for 2026, due near the end of February 2027.

This batch writes the rule and its test, and registers them in a commit of their own before that air is published. It scores nothing:
no 2026 season, and no logger site under the seasonal form. The rule takes all stations as one
set, and says how the two sources are read together, so that the logger
sites, which could be scored today, cannot settle the margin. `scripts/temp_seasonal_lib.R` is reused and not edited. Two stations
train the seasonal form with swings of 29.5 and 19.0 °C where the next is 8.8, and leaving them out takes the gain under the margin, so
the rule has to say what is done with such a fit.

Scoring the seasonal form at the logger sites is an amendment to their own rule, `scripts/temp_baseline_loggers_rule.R`. It is written
with the scoring, so that file is not edited here. This batch is built first in its move, and its questions are asked first: it waits on nothing.

#401 stays open when this batch lands, and the next pass places the scoring. Filed by move 45, so it joins a move other than that one.
Members: #401.

**Touches:** a new `scripts/temp_seasonal_reach_rule.R`, a new `tests/testthat/test-temp_seasonal_reach_rule.R`, `scripts/discharge_publish_own.R`, `research/station_temperature_fill.md`, `CLAUDE.md`

Gate (the owner's):

- How large a gain, in °C-days of a season, is worth changing the form at every reach? The earlier test used 10.
- What is done with a station whose own fit is extreme: left out of the training by a stated limit, held to that limit, or kept?
- If the season's total improves and the daily temperatures do not, does the reach model change form?

Once a 2026 score has been seen, none of these can be changed without weakening the test.

### 74. The kriging at the logger sites

- [ ] Carried by move 58, #418

#411 reads the kriging where the baseline was read a second time: the 28 small-stream logger sites that never train. At the gauges the network
took 4.1 °C-days off the regression's miss in blocked cross-validation and 1.1 leak-free, and a 90 % interval on each includes zero.

What the run meets, read for this pass.

- **The network has to hold the sites.** `tkg_predict()` predicts at rows of the network's own station table, and the built network
  holds the 209 gauges alone. Its key covers `scripts/temp_kriging_network.R` and `scripts/temp_kriging_network_lib.R`, so
  editing either stales the gauge scores and the recovery. So a new script builds a second network from the same library and leaves both files alone.
- **The recovery names the first network,** and the scoring guard refuses another. The recovery took about 11 hours on six processes. The
  plan shows that the gauges' stream distances in the second network are identical to the first's, and says in its rule
  that the recovery then stands, or it runs the recovery again.
- **The network takes one station a segment.** No two of the 28 scored sites share one. Of the other placed sites, two sit on a gauge's segment and
  one on a scored site's, so the network holds the scored sites and not every placed one.
- **The rule comes first,** committed before any site is predicted. A rule file of its own is the cheaper way: an amendment to
  `scripts/temp_baseline_loggers_rule.R` means the logger report and the alignment check are run again, and the report's script stops
  unless the one complete province run it finds is the one the baseline's frame names.
- **What it cannot say** is what a close neighbour is worth: at 17 of the 28 the nearest training gauge is neither up- nor downstream, nor on
  the site's watershed.

Split from move 23, so it joins a move other than that one. Members: #411.

**Touches:** a new `scripts/temp_kriging_loggers.R`, a new `scripts/temp_kriging_loggers_lib.R`, a new `scripts/temp_kriging_loggers_rule.R`, a new `tests/testthat/test-temp_kriging_loggers_rule.R`, a new `tests/testthat/test-temp_kriging_loggers_lib.R`, a new `data/checks/temp_kriging_loggers.txt`, `tests/testthat/test-worker_exports.R`, `scripts/discharge_publish_own.R`, `research/station_temperature_fill.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`; only if the rule is an amendment, `scripts/temp_baseline_loggers_rule.R`, `scripts/temp_baseline_loggers.R`, `tests/testthat/test-temp_baseline_loggers_rule.R`, `data/checks/temp_baseline_loggers.txt`, `research/temperature_bayesian_alignment.md` and a new dated report of the alignment check

Gate (the owner's):

- Is a second test added, one that hides a station and keeps its neighbours? A yes tells us whether a new station helps the reaches near it,
  which nothing measured so far says. It adds a second test and delays the article. A no leaves that question open, and it can be asked again later.

### 75. The temperature article revised with what the network adds

- [ ] Carried by move 58, #418

#413: `vignettes/articles/segment-temperature.Rmd` shows kriging on the network as a test still to come, and it has been run. The page then says
what the network added, in the reader's words, with the numbers read from `data/checks/temp_kriging.txt` into the bundle as the
baseline's are, and batch 74's answer where it has one. It also says that PCIC's modelled water temperature has now been compared with
the stations (`data/checks/channel_temp_compare.txt`).

- **The chain has little left to move.** In `inst/vignette-data/temperature_chain_nodes.csv` every input is `in_place` already; what is not
  is PCIC's model, drawn as a comparison, and the network model with the degree days it gives. So the change is in the text, the
  holdout figure's caption and the last section.
- **The bundle's script refuses a changed recipe or year,** and keeps the committed file when nothing but dates moves. Adding the kriging's scores is a
  new element beside `baseline`. Every other element stays identical only under `WET_HYDAT_RELEASE=20260717`, the release the page's
  numbers stand on, since move 53 moves the default and the map's script holds the bundle to its release.
- **The page's own rules hold:** it is about the method, assigns no piece to anyone, compares models with station records and never
  one with another, and leaves the method and the time step open. The word cap is 1,350.

Split from move 23, so it joins a move other than that one. Members: #413.

**Touches:** `vignettes/articles/segment-temperature.Rmd`, `vignettes/articles/segment-temperature.bib`, `data-raw/temperature_vignette_data.R`, `inst/vignette-data/temperature_values.rds`, `inst/vignette-data/temperature_chain_nodes.csv`, `tests/testthat/test-vignette_data.R`, `CLAUDE.md`

Gate: none.

### 76. A stream network object for a region

- [ ] Carried by move 59, #419

#412 builds one SSN object for a region: every segment of the main-flow tree, the stations on it, and a prediction site at each segment's
published midpoint. Whoever fits a network model of stream temperature then starts from a file, and everyone starts from the same one.

What the build meets, read for this pass.

- **The library is sourced, not edited.** `scripts/temp_kriging_network_lib.R` is in the kriging network's key, so an edit there stales the gauge scores. It
  takes the stations' paths to their outlets; a whole region needs every segment, which is new code beside it.
- **Size sets the region.** 49,076 lines took 34 minutes and 3.6 GB on a busy machine. The Bulkley's basin holds 52,293 segments and 11
  temperature stations, and has run clean through the network check, so it is close in size to what has been
  built. SSN2's distance matrices grow with the square of the sites, so what one model can hold in memory is measured and
  reported with the object.
- **65,634 of the tree's segments carry another stream's catchment traits,** side channels above all, flagged `other_line` in the published traits. Their
  prediction sites are kept and carry the flag, so a model can leave them out.
- **The fwapg fork has open work on the same files:** each watershed group's network, checked there, published on the public bucket,
  with no stations or prediction sites. The plan reads it first, so that the two do not publish one network in two forms.
- **What is checked:** additive function values against the whole tree's, distances against a walk by hand, flow connection against the
  tree, and the region built two times from scratch with the same result. How a region with more than one outlet is held is the plan's
  to propose; the kriging's network made each outlet a network of its own.
- **SSNbler is the fork's build,** as the kriging's network is: the released one reports false errors on these lines.

Split from move 23, so it joins a move other than that one. Members: #412.

**Touches:** a new `scripts/ssn_region.R`, a new `scripts/ssn_region_lib.R`, a new `tests/testthat/test-ssn_region_lib.R`, a new `data/checks/ssn_region.txt`, `tests/testthat/test-worker_exports.R`, `scripts/discharge_publish_own.R`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- Which region first? The Bulkley is the article's example and close in size to what has been built. A larger basin has more stations and may not
  fit in memory as one model.
- Is the object published, and from here or beside the network files the fwapg fork means to publish? A yes is an issue of its own, and this batch
  ends with the object built and checked. Once others build on a published file, its form is hard to change.

### 77. Flow on side channels and connectors, measured

- [x] Carried by move 60, #420 (merged in https://github.com/NewGraphEnvironment/wet/pull/435)

#410: 96,431 segments are off their watershed polygon's own line, side channels and connectors, so the balance and PCIC's gridded runoff
give them another line's flow. Routed PCIC, where it has a value, is the line's own. The batch finds out which of them need a flow, and whether anything we hold says what it is. It changes no published table.

What is known, read for this pass.

- **How many sit on the temperature network is counted:** 65,634 of the 96,431 (`research/catchment_traits_segments.md`). By kind, counted in
  the database on 2027-01-01: 41,774 side channels, 13,514 waterbody connections, 7,245 network connectors and 3,101 others. What is left of that question is which of them a model needs a flow at.
- **The gauges named as evidence do not sit on side channels.** 08KH006, 08KG003 and 08MH141 were placed on one by the snap and
  measure the river. Since move 44 the snap puts each on the river beside it (`data/checks/station_snap_compare_20260717.txt`). So the batch first
  looks for a gauge that does measure a side channel, by name and drainage area, and says so if there is none.
- **Three estimates can be tried without a gauge:** routed PCIC's value on the segment, where it has one (72,242 of these segments have
  both sources); a share of the river's flow by mapped channel width; and the water from the segment's own side of the land. The
  last needs to know which channel that land drains to, which is open work in the fwapg fork.
- **What a row reads today:** the historical tables keep routed PCIC where it has a value, with no depth of runoff. Where it has none the
  default is the balance, which is the river's flow. The scenario tree has no row for such a segment.

A yes to a flow of its own is a change to what is published, and its own issue. Filed beside move 55, so it joins a move other than that
one. Members: #410.

**Touches:** a new `scripts/side_channel_flow.R`, a new `tests/testthat/test-side_channel_flow.R`, a new `data/checks/side_channel_flow.txt`, `scripts/discharge_publish_own.R`, `research/water_balance_method.md`, `research/catchment_traits_segments.md`, `research/discharge_publish.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- Does a side channel get a flow of its own, by which rule, or does it stay as it is, with the reason written down? Asked in the issue a yes
  would open: this batch ends with the measurement, and nothing published changes.

## Singles

- #14: transboundary flow; no shared cost with any batch.
- #67: routed PCIC's seasonal shape; its one open ask is the note to PCIC, which goes only with the owner's approval of its wording. Its checks were done in move 4.
- #111: waits on fwapg's decision on the default downstream walk.
- #113: the duckdb icu autoload; the upstream report was closed as fixed on 2026-11-19, the fix shipping in duckdb-r
  2.0.1, so no reply is owed. What is left is a retest on 2.0.1, the research note updated with it, and whether the
  `epoch_ms()` workaround and the `LOAD icu` advice can go.
- #118: the frame; closes with its components.
- #124: CABIN; stands alone.
- #137: the chinook section in the Maxan article; waits on knowledge's per-stream salmon records table. The article is unlisted on the site but linked from the comparison article.
- #140: BC Hydro data, by request only.
- #214: the stream temperature roadmap; open while its items are, and worked through moves 19 to 24, 31 to 33 and 45, and now 58 and 59.
- #215: small-stream logger records; move 19 loaded the first series and move 31 the second (PR #289); it stays open for
  the series not yet read.
- #217: what we can bring to a network model; the file is written (move 22), and it stays open until a reader outside our
  team has read it, whom the owner picks.
- #232: a newer provincial pin; waits on the province republishing the archive that holds January to September 2021 (a
  header read of its Last-Modified tells), then builds under the plan move 26 archived.
- #245: the BC Water Tool's modelled estimates; waits on the Province releasing them, then scored under the rule `scripts/runoff_products_rule.R` registers.
- #246: each cell's elevation in the air temperature lookup; waits on cd publishing the cell elevation on its daily cube's grid.
- #252: a second Skeena logger series; held until the owner settles the issue's wording and scope.
- #336: the fill's refit with `rho` on its cap carries a departure across the year before a station's record (found by
  move 37); the owner picks among its options, none chosen. Whichever ships edits `R/wet_temp_fill.R`, in the baseline's
  code list, so it reruns the fill's validation and the baseline's recovery; it is placed in a move once chosen.
- #332: upstream floodplain extent as a temperature trait; waits on published floodplain layers for 11 more watershed groups, asked for in the
  floodplain collection's repository. Today 40 of the baseline's 209 stations are covered in full and its rule needs 100. Then it is
  one more column of the side table `scripts/temp_trait_candidates.R` scores.
- #330: `{mgcv}` for the temperature model (smooth terms, hierarchical GAMs, neighbourhood cross-validation, the stream
  network as a Markov random field or a distance smoother): a candidate method for the reach model on the roadmap (#214),
  with no deliverable of its own yet. Move 23 has scored the network on the holdout, so a second network model can be scored on the same one;
  it joins a move when the owner picks it up.

## Closed and transferred

- #76: done, marked by hand after move 53's pull request (PR #426, batch 67), which relates to it and does not close it: province runs reproduce to
  the bit, the snap's tie-break is in the database, and the flow tables that carry 08KD006's new snap are live since 2027-01-02.
- #325: closed since the last pass by its own pull request (PR #337): measured flow does not improve the temperature model, so the reach model starts from the three-parameter form.
- #294: closed since the report, by move 37's pull request (PR #340), which carried batches 44 and 50.
- #276: closed since the report, by PR #340 (batch 44): the whole-station baseline and the Skeena comparison rerun on the screened fill.
- #312: closed since the report, by PR #340 (batch 50): `CLAUDE.md`'s station count and the research index row follow the findings file.
- #263: closed by this pass's pull request: done, its last ask the upload of the blended build, live since 2026-12-15 (a1f0a66c).
- #44: closed by this pass's pull request: done with #263's upload; the map without steps at zone lines is live.
- #283: closed by this pass's pull request: done, the air tree rebuilt with the pinned point live since 2026-12-15 (cb9767d6).
- #280: closed since the report, by move 33's pull request (PR #290), which carried batch 38.
- #274: closed since the report, by PR #290 (batch 38): `wet_db_load()` loads the catchment traits into Postgres.
- #313: closed since the report, by move 43's pull request (PR #318), which carried batch 49.
- #309: closed since the report, by PR #318 (batch 49): the station water temperature file's first four sections re-read against the code and the archive.
- #292: closed since the report, by move 35's pull request (PR #304), which carried batch 42.
- #279: closed since the report, by PR #304 (batch 42): wet's annual pick joins onto link's minimal network, its join checked and written up.
- #296: closed during this pass's review, by move 39's pull request (PR #306), which carried batch 41.
- #293: closed since the report, by move 36's pull request (PR #303), which carried batch 43.
- #282: closed since the report, by PR #303 (batch 43): the eight archive READMEs reworded, and a `CLAUDE.md` rule for new ones; the rest is #301, batch 47.
- #270: closed since the report, by move 32's pull request (PR #287), which carried batch 37.
- #266: closed since the report, by move 28's pull request (PR #288), which carried batch 32.
- #269: closed since the report, by move 31's pull request (PR #289), which carried batch 35.
- #251: closed since the report, by PR #289 (batch 35): the Upper Bulkley logger series is read through a clock table.
- #236: closed since the report, by move 20's pull request (PR #278), which carried batch 22.
- #224: closed since the report, by PR #278 (batch 22): two reads of the archive are identical.
- #222: closed since the report, by PR #278 (batch 22): the days beside a gap are screened under a registered rule.
- #247: closed since the report, by PR #278 (batch 22): the cube's edge corrected in the fill's notes.
- #213: closed by its own pull request (PR #231), the whole-station baseline; #223 carries the kriging split from it.
- #3: superseded by #57 and #99, which publish monthly and daily flow per segment; its remaining caveat is carried by #162 in batch 6.
- #37: done: the repo is public. The remaining deprecation of the ngr copy of the daily flow reader belongs in ngr.
