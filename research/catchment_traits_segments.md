# Catchment traits on every stream segment

**Verified:** 2026-12-04 (the province build, its checks and the mutation table); 2026-12-07 (the point paragraph's province figures, from the air tree's comparison); 2026-12-19 (the two published trees' points, and the reader's time over HTTPS); 2026-12-22 (segments measured further down their river, counted); 2026-12-25 (their area built, checked and compared with the build before) · **Issues:** #249 (the product), from move 32 (#270); crate#86 (the schema, released in crate 0.24.0); #274 (`wet_db_load()` loads it into Postgres, 2026-12-05, move 33, #280); #283 and #296 (the air tree's point, pinned with the same constant); #302 and #308 (the two published trees' points compared, the lib saying it is shared); #364 (the segments measured further down their river, counted in move 47, #366); #373 (their area mended, move 49, #378; crate#98 for the column, crate 0.27.0); #332 and #333 ("Adding a trait", 2026-12-28, move 45, #342) · **Produced by:** `scripts/segment_traits.R` → `data/checks/segment_traits_768876badf.txt`; `scripts/segment_point_trees.R` → `data/checks/segment_point_trees.txt` (the two published trees' points); `scripts/segment_lut_area.R` → `data/checks/segment_lut_area.txt` (the segments measured further down their river); `scripts/segment_area_compare.R` → `data/checks/segment_area_compare.txt` (the tree before and after); `tests/testthat/test-segment_traits_lib.R` and `test-wet_segment_traits.R` on made-up basins and the bundled example; the midpoint diagnosis, the mutation table and the shared-polygon counts in `planning/archive/2026-12-issue-270-*/findings.md`; run logs `data/logs/270/segment_traits_*`

**Status:** built for the province at wet b3a715f8 (twice, byte-identical; parts md5 9e1dbd86), every check passing; published on 2026-12-25 over the build of 930a3e36 (md5 e03da9dd, first published on 2026-12-15), its parts the live ones (`data/checks/segment_traits_768876badf.txt`, "The live build"). The earlier parts are kept until every flow row takes the same rule: the balance's do since #374, routed PCIC's wait on fwapg (#387).

## What it is

The whole-station temperature baseline (#213, `research/station_temperature_fill.md`) predicts a station's air2stream parameters from eight catchment traits. To run a model like it at a reach with no station, the same traits must exist there, computed the same way, with a point to predict at. wet publishes them for every Freshwater Atlas segment as one tree, `catchment/fwa/v1`, with one dataset, `segment_traits`: one row per segment of `whse_basemapping.fwa_stream_networks_sp` (4,907,441, not only the main-flow tree's 4,510,368), one part per watershed group (246), read with `wet_segment_traits(segments, groups)`.

From Postgres (2026-12-05, #274): `wet_db_load(conn, catalog, "catchment/fwa/v1/segment_traits", groups = )` writes the named groups' parts (or every part, with `groups = NULL`) to `catchment.fwa_v1_segment_traits`, keyed on `(scenario, forcing, source, linear_feature_id)`, with each loaded part in `catchment.wet_load`, so SQL readers join the traits by segment. A load replaces the scenario's rows, so a group load holds only those groups. Tested on the example tree built from the bundled `inst/extdata/traits_example.csv`; the province tree has not yet been loaded. A table loaded from the parts before `area_source` is refused by its columns and left as it is: drop it and load again.

Each row carries the segment, its watershed group, the polygon its traits were read at (`watershed_feature_id`), a status, the point, the eight traits under the frame's names, and the two shares that say how much of the upstream area the means saw:

| column | what it is |
|---|---|
| `elev`, `e_km`, `n_km` | mean elevation (m, GLO-90) and mean easting and northing (km, BC Albers) upstream |
| `snowmelt_doy_50`, `swe_max` | mean day of year by which half the snow has melted, and mean peak snow water equivalent (mm, capped at 3,000), upstream, from ERA5-Land 1981–2010 normals |
| `log_area` | log10 of the upstream area in km², accumulated over the fundamental watershed polygons to the outlet of the segment's polygon, or, on the 53,833 segments measured further down their river, the main-flow tree's at the segment (below) |
| `area_source` | which of the two `log_area` is: `polygon` or `mainflow_tree` |
| `glacier`, `lake_cover` | glacier, and lake and reservoir, area upstream over the upstream area |
| `bc_fraction`, `coverage` | the shares of the upstream area inside BC and on the water balance's analysis mask, which stops at the border |
| `point_x`, `point_y` | the segment's midpoint, WGS 84 degrees |

## The recipe, and why it reads a polygon

At a station, `wet_station_snap()` gives the fundamental watershed polygon that `fwa_streams_watersheds_lut` holds for the station's segment, and `scripts/temp_baseline_traits.R` reads the province run's upstream means at that polygon and sums glacier and lake area over the polygons upstream of it. So the station recipe is a polygon's traits, computed at the polygon's outlet, and the product does the same at every segment: the segment's polygon from the same lookup, then that polygon's eight traits. One trait leaves the recipe on 1.2 % of main-flow segments, the area ("Segments measured further down their river"). Segments that share a polygon share the other seven traits whatever point is published, and the area too where `area_source` is `polygon`: 2,187,565 of the main-flow tree's 4,507,427 segments with a polygon (48.5 %) share it with another tree segment, at most 387 on one polygon.

The five means come from the province run's upstream files unchanged. Glacier and lake cover are summed over every polygon upstream with `wet_upstream_sums()`, the range sums over watershed codes the province run accumulates with, and its irregular pairs (`wet_upstream_irregular()`), over the province run's upstream area; the stations' own loop, one pairwise test per polygon, does not scale to 3.2 million polygons. Cover is published as computed: 94 polygons exceed 1, by float rounding alone (the largest by 8.9e-15).

The point is the midpoint along the segment's line, at half its length in BC Albers, taken to degrees by EPSG:1188, which takes NAD83 as WGS 84 with no shift. The step is pinned because, left to PROJ, the database's PostGIS applies the US Washington–Oregon HARN grid (shipped with its proj-data) to points whose area meets that grid's, while sf, without the grid, does not: over every segment, on a database holding the grid, 92,881 (1.9 %) moved, all south of 49.464° N, the largest by 2.48e-5 degrees (2.27 m; `data/checks/air_point_compare_2025.txt`, from the air tree, whose midpoints are the same). The air tree's points are made with the same constant, read from `scripts/segment_traits_lib.R` (#283, #296); that file is now in the air build's code list as well, so an edit to it stales both trees, and its header and the comment on the constant say so (#302). Read side by side on 2026-12-19, the two published trees agree: 4,907,441 segments in both, none in one only, in the same watershed groups, and every `point_x` and `point_y` exactly equal (`scripts/segment_point_trees.R`, `data/checks/segment_point_trees.txt`, byte-identical on a rerun).

## Which rows stand as their own

`trait_status` is the first rule a segment meets:

| status | rule | traits | all segments | main-flow tree |
|---|---|---|---:|---:|
| `no_watershed` | no lookup row | null | 369,217 | 2,941 |
| `other_line` | the lookup polygon is another line's: side channels, and connectors in another stream's polygon | kept, flagged | 96,431 | 65,634 |
| `partial` | `bc_fraction` or `coverage` under 0.95 | as computed | 60,872 | 60,872 |
| `no_value` | a trait not finite | as computed | 0 | 0 |
| `own` | none of the above | as computed | 4,380,921 | 4,380,921 |

Every segment off the main-flow tree is `no_watershed` or `other_line`. On the tree, the `no_watershed` and `other_line` counts equal the ones measured on the database before the build (2,941 and 65,634). Of the frame's 209 kept stations, 206 are `own` and 3 `other_line`, whose traits are the river's (`station_temperature_fill.md`).

**Which `other_line` segments a model on the tree needs a flow at** (#420, 2027-01-02, `data/checks/side_channel_flow.txt`). Of the 65,634 on the tree, 34,545 have a stream on its own line draining straight into them: 28,774 side channels, 5,677 connectors, 93 waterbody connections and 1 other. Those are the ones where a stream's water is new. Another 30,346 are reached only by segments that are off their own line too or have no lookup row, and pass their flow on (at 792 of them two or more join), and 743 have nothing entering. The 30,797 off the tree are on no temperature network. What the flow is on a side channel is not settled by anything held here (`water_balance_method.md` §0, "What a segment off its own line carries"); on a connector it is the water that enters, of which the streams' published flow is a part.

`own` says the polygon is on the segment's own line. It does not say the polygon's outlet is at the segment.

## Segments measured further down their river

*Measured 2026-12-22 (`data/checks/segment_lut_area.txt`, #364); built into the tree on 2026-12-25 (#373).*

The lookup gives a segment the polygon that carries its own two watershed codes. Where no polygon does, it gives the polygon the segment's midpoint lies in. A polygon that spans several local codes carries the lowest of them, so a segment partway up it reads everything upstream of an outlet coded below the segment. On the upper Bulkley (blue line 360873822) five segments read 1,103 km² at that outlet where the river's own area is 1,056 km² at one and 882 km² at the other four, so going down the river the polygons' area grows, shrinks and grows again.

Such a segment is on its polygon's own line, and its polygon's local code is below its own. There are 53,833 on the main-flow tree (1.2 %), 20,620 km in all 246 watershed groups; 52,280 read `own` and 1,553 `partial`. They are not only wide rivers: 8,457 are double-line river (edge type 1250), 6,197 lines the atlas draws through lakes, wetlands and reservoirs (1200), 18,389 single line, 6,794 wetland and 13,996 other types. Both conditions are needed: 17,159 other main-flow segments have a polygon coded below them in the same watershed code but lie off its line, and keep the polygon's area. Against the area the main-flow tree carries for each segment:

| | segments | over 1 % off | over 5 % | over 25 % | over 100 % |
|---|---:|---:|---:|---:|---:|
| measured further down their river | 53,833 | 46,477 | 37,102 | 20,971 | 7,415 |
| on a polygon of their own codes | 4,387,945 | 38,113 | 19,611 | 7,128 | 1,078 |

All but 97 of those over 1 % off read high. The gap is widest in small basins: 7,268 of the 7,560 segments under 1 km² are over 5 % off, and 371 of the 3,600 of 1,000 km² and more. The other traits are the same polygon's.

Along the main-flow tree's lines, the polygons' area falls by more than 1 % going downstream at 4,053 places. A size class read along a river can flip there. Taking a running maximum downstream makes the area grow, but it keeps the values that read high and carries them downstream until the river's own area reaches them.

**The rule, the owner's (2026-12-22), built in #373:** these segments take the main-flow tree's own area, every other segment keeps the area it had, and `area_source` says which on each row: `mainflow_tree` or `polygon`, nothing where there is no polygon. Only the area moves. The other seven traits, `bc_fraction` and `coverage` stay the polygon's, so a marked row holds an area at the segment beside means and shares at the polygon's outlet. Blanking those was the alternative, and would have taken usable traits from the 52,280 segments that read `own`. It is a correction inside `v1`, not a new version: the column is still the segment's upstream area, and crate's note on dataset IDs says when a mended column stays in its version.

Falls going downstream drop from 4,053 to 1,773, and on the Bulkley from 6 to none. The rule mends 2,642 of the 4,053 and leaves 1,411, most of them between two segments whose polygons carry their own codes. Of the 1,773 left, 1,294 are between two segments that both keep the polygon's area and 479 are where the two areas meet. It adds 362, each where a segment with the tree's area meets one with its polygon's; half of those are under 4.4 %, 36 are over 25 % and 12 over 50 %. Two narrower rules were measured and not taken: leaving the 812 estimates (below) at the polygon's area gives 2,111 falls, 410 of them new, and leaving alone the 577 segments beside a new fall gives 1,522 and none new, but keeps 577 areas that are wrong.

The tree's area has limits of its own. It gives a whole polygon to the highest segment lying in it, so 37,135 of the 53,833 hold no polygon and carry only what flows in from above, and 15,687 hold the polygon the lookup gives them. At 812 of them (1,898 on the whole tree) it is a share of a polygon by length, an estimate; 788 of those had more than double it. The smallest areas are very small: 15 of these segments are under 0.001 km², as are 377 elsewhere on the network.

"Further down" is by watershed code. On the ground, the lowest segment of the line that carries the polygon's code is below the segment for 52,764, above it for 578, on lines whose local codes run out of order, and nowhere on the line for 491.

For water temperature, 5 of the baseline frame's 209 gauges are on such a segment, none more than 0.2 % off, and 2 of the 44 placed loggers, one 5.2 % off (NHG_01NE003). The baseline and its scores stand as they are. For flow, so are 11 of the 336 accepted calibration gauges (07FD004 the furthest off, 6.3 %), 2 of the 117 short-record test gauges, and 16 of the 204 stations outside HYDAT placed for their regulation status (08MB0001 the furthest, 27 %).

## What the checks prove, and what they do not

Every check reads the parts as written, not the frames handed to the writer, and compares them with a source apart from the code that made them, except where a bullet says what it shares. Each was run again on a copy with one mutation and turned red there (the tables are in the findings of #270's archive and, for the area, station and shared-polygon checks as they are since #373, of #378's):

- **The recipe is the stations':** at the frame's 209 kept stations, the polygon and the eight traits read through `wet_segment_traits()` equal the frame's (the five means identical, log area within a relative 1e-12 and cover within 1e-9; largest difference 1.1e-14), but for the area at five gauges on a segment measured further down its river (08JB002, 08LE020, 08LF033, 08NE039, 08NL050), which is held to the main-flow tree's. The check names the five and fails if the stations on such a segment are any others.
- **The area is the rule's:** `log_area` and `area_source` recomputed for all 4,907,441 rows by the rule stated a second time, the codes compared as plain text where the build compares them as `ltree`, the tree's area by a query of its own and the polygon's from the province run's files. Beside it, every value was compared with the build before: no other column differs on any row, and `log_area` differs on none outside the 53,833 (`scripts/segment_area_compare.R`, `data/checks/segment_area_compare.txt`).
- **The accumulation is right where no station sits:** glacier and lake cover by the stations' pairwise sum at a seeded sample of polygons in every basin, over the codes and upstream area read again from the province run's files (15,084 values, largest difference 1.1e-14). The sample adds the polygons with an irregular polygon upstream as `wet_upstream_irregular()` names them, the same pairs the build summed with, so a pair that function missed is reached only by the random draws.
- **Every segment is accounted for:** the row count equals the stream table's, every main-flow tree segment has a row, and no key repeats.
- **A status is what its rule says:** recomputed for all 4,907,441 rows by the rule stated a second time in the check, from the segment's watershed group, blue line, watershed key and code, fetched apart from the build's query, and the polygon's code and two shares from the province run's upstream files, and, for `no_value`, the published traits themselves; each row's stored shares are held to those files too.
- **The point is the midpoint:** recomputed with sf at 2,000 seeded segments under the same datum step (largest difference 9.2e-14 degrees). The build script counts it through `trait_check_points()` (#308), which counts a missing or NA recomputed point once.
- **The parts agree with themselves:** each polygon carries one set of traits over every segment that reads it (its area left out on the rows that hold the tree's), and one segment from every part read through `wet_segment_traits()` equals the part as read back. Neither reads a source outside the parts: they test the join and the reader, not the values.
- **The build repeats:** two builds at one commit gave byte-identical parts and reports.

They do not prove the traits right as traits. The station check and the product read one province run, so a fault in that run's means is in both. The frame's stations are 209 year-round gauges, mostly on rivers; the pairwise check covers cover, not the five means or log area, away from them. And seven of the traits are a polygon's, so a segment partway up a long polygon gets the means and shares of the polygon outlet's basin beside its own area ("Segments measured further down their river").

## The alternative not taken

Summing traits down the main-flow tree, segment by segment, would give each segment its own upstream area and cover a segment with no lookup row. It would also be a second recipe, so a model fitted on the stations' traits would be run on traits computed another way. The polygon recipe is the stations' own, so the product inherits the frame's numbers exactly where the two meet. One trait on one set of segments leaves it since #373: `log_area`, where the polygon is measured further down the river. There the station recipe gives another place's area, and at the frame's five gauges in that set the two differ by 0.2 % at most.

## Adding a trait

No trait has been added since the eight: the two groundwater measures tested on the whole-station holdout did not help (#333), and floodplain cover waits on its layers (#332). A trait that passes there would need, on every segment:

- **A value per fundamental watershed, or per polygon.** A share of area (glacier, lake or floodplain cover) needs only its area in each fundamental watershed, which `trait_ws()` sums upstream as it does the two covers. A mean needs a sample per watershed through the province run's recipe. A measure read from a gauge's own record, as a baseflow index is, exists at gauges alone and cannot be carried this way.
- **A layer over the province**, or a status saying where it is missing. The published floodplain layers cover 23 of the 246 watershed groups, and the whole upstream basin of 40 of the baseline frame's 209 stations, whose basins touch 163 groups. The holdout's rule asks for 100 stations, which 11 more groups would reach.
- **The product rebuilt:** the column in the crate schema and a crate release, the trait among the build's checks (the frame's stations read back equal), every part built and uploaded again, and the baseline refitted with it.

## Size and time

246 parts, 4,907,441 rows, 328 MB. A build takes about 6 min on an idle machine (one at 7 min 41 s, two at 5 min 50 s, before the area rule) and took 9 to 16 min with it on a busy one; on a local copy the reader takes 0.02 s for one segment and 0.17 s for a watershed group of 32,472 segments.

Over HTTPS, on the published tree, `wet_segment_traits()` takes about 0.7 s for one segment, 0.8 s for the 32,472 segments of BULK (its part is 2.2 MB) and 0.4 s for the 2,382 of a small group (LKEL, 164 KB): the median of three repeats in one R session, measured on 2026-12-19, each call asserting that it returned the segments asked for. A call that opens a new connection to a part pays for the group's size and the round trips, not for the tree's 246 parts, since only the asked groups' parts are read. The first call in a fresh R session, which includes DuckDB's `INSTALL httpfs`, took 1.7 s for one segment; BULK's first call in a session that had already installed it took 1.8 s. The figures vary with the connection, so no report tracks them.
