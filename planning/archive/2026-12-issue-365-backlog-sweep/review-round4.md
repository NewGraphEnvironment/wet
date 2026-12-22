# Code check, round 4 (enumeration): branch 365-backlog-sweep-2026-12-21 against origin/main (a121b47c)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, and "Documentation Staleness"; the other headings not read (24).
- code-check-spatial.md: "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; the rest not read (96).
- code-check-r.md and code-check-shell.md: no heading matches the diff, which holds no R or shell code; 136 and 77 not read beyond the index.
- index, diff and changed files read from file

## Enumeration

Sources, once: "search" is a `git grep` over `R/`, `scripts/`, `data-raw/` and `tests/` at a121b47c; "query" is a read-only query on the local fwapg, 2026-12-22 UTC; "own-line report" is `data/checks/temp_baseline_own_line.txt`; "PR #337" is its branch as fetched today. The live bodies of #239, #341, #342, #363, #364 and #366 equal the copies the fragments were cut from.

| fragments | verdict | evidence |
|---|---|---|
| 1, 20, 21 | ok | 43 issues open now, #366 filed after the count; PR #337 open, `mergedAt` null |
| 2, 3 | ok | #361's body says move 46 found it; #363 and #364 name knowledge's run |
| 4, 5 | ok | `R/wet_station_snap.R`, `wet_snap_pick()`: smallest absolute log area ratio; the own-line report's three gauges |
| 6, 7 | ok | `R/wet_segment_traits.R`:93, `R/wet_catalog.R`:332 and 361; `NAMESPACE` exports `wet_catalog` alone of them |
| 8, 9, 104, 105, 106, 230 | ok | manifest `built` 2026-12-04T22:59:28Z; query: the five ids, edge type 1250, 1,103.4 km² through polygon 7653647 (local code 400.431358.758376), 1,050.5 to 1,056.4 just below, 886.0 above |
| 10, 103, 108, 174, 175, 194, 228, 231 | ok | same query; the fork's main-flow tree gives the five 881.7 km², so 1,103 is the wrong value |
| 11, 17, 22 | not a claim | headings and the pass's issue number |
| 12 | ok | #241's branch is on origin with a plan and reviews under `planning/active/` |
| 13 | ok | PR #362 merged 2026-12-20 |
| 14, 42, 163 | ok | fwapg#19 closed 2026-12-21; row 23 still lists move 45 |
| 15, 41, 54, 153 | ok | the snap joins the lookup (`R/wet_station_snap.R`:64); row 41's readers are among the search's; rows 44 and 45 wait on 47 |
| 16 | ok | the research-file size and section check flags seven files today |
| 18 | ok | fwapg#33 and #60 (no lookup row, or missed), #53 (side-channel codes), all open |
| 19 | ok | knowledge#448 closed; its script on the default branch calls the three internals |
| 23, 24, 25, 26, 27, 28 | ok | the Moves table: row 44's members are #335, #321, #317, #319, #339, #345, #361, #316 (8); `list` and `free` on a copy read rows 44, 45 and 47 |
| 29, 45, 145, 161 | ok | titles of #345 and #361, the batch's heading |
| 30, 70, 71, 158, 159 | ok | 5 + 3 = 8 of 336 + 117 = 453 (#361, `data/checks/stations_wb_20260717.txt`); the wait on a newer HYDAT release is in the Singles list |
| 31 | ok | `wet_snap_pick()` and `wet_snap_lake()` in one file; the donor cache's key lists `R/` (`scripts/departure_donors.R`:70) |
| 32, 33, 34, 37, 38, 39, 72, 73, 74, 99, 100, 101 | ok | rows 59 and 60 and their sections agree with row 47 |
| 35, 36, 82, 215 | ok | the choices left to the owner; both files are in the trees' code lists |
| 40, 136, 242 | **finding 1** | what a rebuild of the discharge tables reruns is not said |
| 43, 164 | ok | batch 25's section and #239; move 31's split |
| 44, 46, 51 | not a claim | fragments of a heading |
| 47, 147 | ok | #361; own-line report, ratios 0.996 against 1.005 and 0.999 against 0.998 |
| 48, 148 | ok | own-line report: 0.276, 0.991, 0.007 against 221.4, 8.93, 21.0 m³/s; 61.5, 13.6, 18.8 m |
| 49 | ok | #361: 191.4 against 191.5, 6.04 against 6.08, 20.12 against 20.13 |
| 50, 149 | ok | #361 names all eight; accepted 336 in the stations report |
| 52 | ok | own-line report's candidates |
| 53 | ok | **round 3's rewording holds**: candidate 702643420, the river, 23 m, no polygon; `wet_snap_pick()` drops it as unusable; one candidate a stream |
| 55, 150 | ok | an instruction; 08GE001 is the side-channel gauge #361 names |
| 56, 151 | ok | the search for `wet_station_snap(`: `wb_stations.R`, `wb_output.R`, five departure files, `temp_baseline_traits.R`, `air_station_check.R`, `channel_scale_pilot.R`, `vignette_map_lib.R` and `data-raw/`; the sweep script is the instrument |
| 57, 152 | ok | `scripts/temp_loggers.R`:36-37 and 79-84 use `rg_sql_snap` and `rg_snap_pick()` |
| 58 | ok | what the two files are to say: `scripts/station_regulation_lib.R`:144 cites the snap's lines, and both files are in Touches |
| 59 | ok | #361; the function is called only in its own script |
| 60, 155 | ok | `scripts/departure_donors.R`:70 |
| 61, 62 | ok | the Singles list, #76 and #334 |
| 63, 64 | ok | own-line report, "on the river's own segment": every difference under 0.02 °C-days |
| 65, 66, 154, 160 | ok | #361 found by move 46; members match row 56 |
| 67, 68, 156, 157 | ok | every path exists |
| 69 | ok | #345's reader is knowledge's script |
| 75, 76, 77, 78, 79, 213, 214 | ok | the functions' comments (`R/wet_catalog.R`:326 and 356); knowledge's script calls all three |
| 80, 81, 165, 166 | ok | `R/wet_db_load.R`:73 types the URL; `R/wet_air_daily.R`:146 |
| 83, 84, 216 | ok | **round 3's rewording holds**: `trait_code_files` (`scripts/segment_traits_lib.R`:206-214) holds both, `air_code_files` (`scripts/air_publish_lib.R`:29-35) holds `R/wet_catalog.R`; no other code list on main names either |
| 85 | ok | **round 3's rewording holds**: 37 files outside `scripts/discharge_publish_own.R` changed since the monthly table's commit 87aa0663, `R/wet_segment_traits.R` among them already; `R/wet_catalog.R` is excluded |
| 86, 87 | ok | **round 3's rewording holds**: PR #337, `scripts/temp_flow_lib.R`:181-183; batch 52's gate asks the rerun |
| 88 | ok | `scripts/departure_donors.R`:70; row 44 waits on 47 |
| 89, 90, 129, 130, 131 | ok | #363 and #364 name knowledge's run; members match rows 59 and 60 |
| 91, 92, 217 | ok | paths exist bar the help page introduced as new |
| 93, 94, 95, 96, 97, 98, 218 | not a claim | choices left to the owner |
| 102, 227 | not a claim | structural |
| 107 | ok | query: 886.0 km² for all five candidates |
| 109, 193 | ok | `routed_own_line_sql` (`scripts/pcic_routed_lib.R`:123); query: all five true |
| 110, 116 | ok | the reader list is to be taken from a search |
| 111, 112, 232 | ok | `scripts/segment_traits.R`:226; `scripts/segment_output.R`: balance and area by the lookup's polygon, routed depth over that area, `wet_source_pick()` on the two flows |
| 113, 233 | ok | **round 3's rewording holds**: `scripts/segment_daily_output.R`:126, `scripts/discharge_publish.R`:307, `scripts/segment_group.R`:414 |
| 114, 234 | ok | `R/wet_station_snap.R`:64, `scripts/station_regulation_lib.R`:157 |
| 115, 235 | ok | `scripts/temp_baseline_loggers_lib.R`:82-96 |
| 117, 118, 119, 236, 237 | ok | a count and a choice; the fork's tree carries `upstream_area_ha` per segment, made from the watershed polygons |
| 120, 121, 238, 239 | ok | the frame check at `trait_tol` in `scripts/segment_traits_lib.R`; row 45 waits on 47 |
| 122 | ok | both lists hold the file |
| 123, 124, 125 | ok | `scripts/segment_traits.R`:375 (the run must be the frame's) and :67 (the report's name); the run difference is `CLAUDE.md`'s |
| 126 | ok | **round 3's rewording holds**: batch 58's list; `tbl_gauge_frame` in `scripts/temp_baseline_loggers_rule.R`:107 |
| 127, 128 | ok | `CLAUDE.md`:180 is the marker, the rule sits at 2085 |
| 132, 240 | ok | paths exist bar the script introduced as new |
| 133 | **finding 1** | the conditional Touches stop at the publish report |
| 134, 135, 137, 138, 139, 241 | not a claim | choices left to the owner |
| 140, 141, 142, 144, 146 | ok | #341's added clauses match #345 and #361 |
| 143, 162 | ok | the rows' `waits on` cells, move for move |
| 167, 168, 169, 170, 171 | ok | the issue's own account; 1,050 to 1,103 either side holds in the query |
| 172, 173, 176, 177, 192 | ok | query: 1,057.0 at 215,017 to 1,050.5 at 217,489, 886.0 at 217,683, 881.6 at 220,313; polygon and codes as written |
| 178, 179, 180, 181 | not a claim | table heads |
| 182, 183, 184, 185, 186, 187, 188, 189, 190, 191 | ok | query: each id at its measure |
| 195 | ok | **round 3's rewording holds**: the search; the logger placement reads the lookup through `rg_sql_snap` |
| 196, 197 | ok | row 60; knowledge is a public repository |
| 198, 199, 200 | ok | both trees that read the lookup are the catchment and discharge trees; the air tree has no match |
| 201, 202, 203, 204, 205, 206, 207, 208 | ok | rows 44, 45 and 47; batches 27 and 60 both list `CLAUDE.md` |
| 209, 210 | not a claim | the standing instruction |
| 211, 212, 225, 226, 229 | not a claim | headings |
| 219, 220, 221, 222, 243, 244, 245, 246 | not a claim | table heads |
| 223, 224, 247, 248 | ok | the issues' live titles |

Checked by script: the first column names 1 to 248, none missing and none twice.

## Findings

- **[severity: fragile]** planning/backlog.md:1469 (Touches) and 1472-1474 (gate), repeated in Order row 60 (line 385) and in #366, batch 60 (fragments 40, 133, 136, 242) — the owner is asked whether to rebuild and republish the discharge segment tables "in this move or as its own issue", and the text says what that overwrites but not what it reruns. The conditional Touches end at `data/checks/discharge_publish_20260717.txt`. This hits passages round 3's fix reworded. The file already holds the missing list for the same act: move 28's republish needed batch 40 (line 996), a move of its own, for it.
  - What reads the live discharge build and names it: the article bundles (`segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `chinook_sites_values.rds` under `inst/vignette-data/`), the Gosnell site and snow reports, the group rebuild reports, and the coverage and gauge comparison reports. The segment and monthly bundles, the Gosnell, group and coverage reports record build a1f0a66c or its digest 7282f2f3; the gauge comparison's table must equal the monthly bundle's.
  - `data-raw/chinook_sites_data.R`:468-470 stops when the live digest is not the one the Gosnell report read, so after a republish that bundle cannot be rebuilt until those reports are rerun.
  - The catchment half has a smaller case: `data/checks/segment_point_trees.txt` names the catchment tree's digest, and a republish that changes a part moves it.
  - Why it matters: a rebuild here replaces the build the articles say they were made from, with the earlier parts gone. A session that follows the Touches opens its PR with the articles and reports still naming the replaced build, and the owner chooses "in this move" without knowing it brings batch 40's work. Batch 56 states the same kind of cost for a refit ("which reruns every report the fit feeds"), and batch 60 states it for a frame change.
  - Fix: in batch 60, its gate and #366, one sentence: a republish of the discharge tables reruns what batch 40 lists, and one of the catchment tree reruns `scripts/segment_point_trees.R`. Add "the files batch 40 lists for a discharge republish" and `data/checks/segment_point_trees.txt` to the conditional Touches.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and not a finding

- A frame change also stops PR #337's inputs reader, which compares frames. That chain is already on an older frame than main's, and batch 52's gate asks whether it reruns, so nothing changes for the reader of batch 60.
- Every other round 3 rewording (batch 59, batch 56 on 08KH006, #364's last sentence, #239's Order line) holds against its source.
- No host, credential, client detail or private repository in the backlog text or the issue bodies.
