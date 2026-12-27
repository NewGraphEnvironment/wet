# Findings — Backlog sweep 2026-12-27 (#391)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read

- The three issues the file did not place (#387, #388, #389): bodies in full, no comments on any. All split from move 50.
- The 17 singles' own records, and the state of what each waits on.
- Moves 44 and 51's parked plans, on their branches: nothing built on either.
- The published build's manifest (built 2026-12-27T06:10:50Z) and one watershed group's sample from its `fit/`.
- ECCC's HYDAT download page (2026-12-27): `Hydat_sqlite3_20261019.zip`.

## The draft's claims, each with its source

| claim | source | verdict |
|---|---|---|
| #388: the published flow is the polygon's depth over the segment's own area | `scripts/segment_flow_lib.R` header, `sfl_ratio()` | held |
| #388: the table lists the polygons above each segment | `fwapg.mainflow_tree_area_polygons`: 3,245,453 rows, one per polygon, 2,971,723 segments | false: one segment per polygon; walk `downstream_id` in `fwapg.mainflow_tree_area` |
| the measurement runs without a province run | manifest `fit` entry: `fits.rds` and 246 samples; ADMS's part holds climate, AET, elevation, snow and zone columns, `cover` and `in_bc` | held |
| 812 segments' area is a share by length; a whole polygon goes to the highest segment in it | `data/checks/segment_lut_area.txt`, "How the tree came by its area in the case" | held |
| 11 of 336 accepted calibration gauges, 07FD004 6.3 %, the rest under 3 % | the same report, "Who reads such a segment" (08NP004 next, 2.67 %) | held |
| #389: the stations file's area is what the fit's depths are over | `scripts/wb_cv_lib.R:44-51`: `upstream_area_m2`, from the run's `upstream/` files, by the stations file's polygon | false: the area is the province run's |
| the four scripts #389 names take the area from one place | each sources `scripts/wb_cv_lib.R` and reads `cal$upstream_area_m2` or a column of it | held |
| the bundle's guard compares at one decimal | `data-raw/segment_vignette_data.R:77` and `:174` | held |
| the acceptance script reads both fits from one run, current under today's code, the newer release later | `scripts/wb_fit_accept.R:42-61`, `wb_key_dir()` in `scripts/wb_fit_lib.R` | held |
| #334's edits change the run key and the scores | `scripts/wb_province.R:61-70` (`code_files`), `scripts/wb_score_md5.R` | held |
| #76's tie-break is in the local database | the live `fwa_indexpoint()` orders by `blue_line_key, distance_to_stream` alone | false: a migration comes first |
| the station statuses read the default flow | `scripts/station_regulation.R:221-242` | held |
| the scenario report names a bundle both rebuilds remake | `data/checks/scenario_basis_20260717.txt:9` | held |
| two checks stop on a run they do not know | `scripts/wb_small_basin.R:159`, `scripts/wb_gauge_diversion.R:404` | held |
| #76 was left for the next release's refit | the closing comment on #133, 2026-10-27; `research/station_snap.md` | held |
| 33,314 routed defaults; 185 and 263 defaults move; 715 segments and 33 of 772 outlets | `data/checks/segment_lut_area.txt`; #387's body; `research/discharge_publish.md` | held as quoted; the estimates are #387's own |
| the last build took 7.3 hours and 45 minutes to upload | move 50's archive: 11 min, 172 min and 4 h 17 min, on four workers of a shared machine; 45 min | held |
| the catchment tree's earlier parts are kept until #387 | move 50's archive, "Owed" | held |

Search used on the organisation's open issues and pull requests: segment area, runoff depth, published flow, cell elevation, salmon records. No open pull request on any of them.

## Umbrellas to file

Each body is the head below, then what the umbrella printer gives for the move from `planning/backlog.md`.

### Move 52: "Backlog move 52: A segment's own depth of runoff, measured"

> **If we do it:** we know how far the published depth of runoff is from a segment's own, on the 53,833 segments partway up a river, and whether the flow there needs it. **If we never do:** that flow stands on an assumption nobody has measured.
>
> Order: `planning/backlog.md`, move 52. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 52, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

### Move 53: "Backlog move 53: The next refit of the water balance"

> **If we do it:** one refit puts the calibration gauges on the area above them and takes the snap and the wording that were held for it. **If we never do:** each stays wrong or waits for a rebuild of its own, and the balance stays on a HYDAT release that is no longer served.
>
> Order: `planning/backlog.md`, move 53. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> (the split sentence, naming move 53)

### Move 54: "Backlog move 54: Routed PCIC's flow at the segment"

> **If we do it:** the default flow on a segment partway up a river is the flow there, whichever source it comes from. **If we never do:** where routed PCIC is the default it stays the flow further down the river.
>
> Order: `planning/backlog.md`, move 54. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> (the split sentence, naming move 54)

## Member bodies to edit

Each edit is a sentence in place, and nothing else in the body moves. The umbrella numbers are written in once filed.

- **#388:** "The main-flow tree lists the polygons upstream of each segment (`fwapg.mainflow_tree_area_polygons`)" becomes "The main-flow tree gives each polygon to one segment (`fwapg.mainflow_tree_area_polygons`), so the polygons above a segment come from walking `downstream_id` in `fwapg.mainflow_tree_area` upstream"; "and the province run holds each polygon's inputs" becomes "and the published build's `fit/` holds each polygon's inputs". Add: "Move 52; moves 53 and 54 wait on its answer."
- **#389:** "The stations file's area is the polygon's (`scripts/wb_stations.R`). It is what the fit's observed depths are over, and what these four scripts turn ..." becomes "The fit's observed depths are over the province run's accumulated area at the gauge's polygon (`scripts/wb_cv_lib.R`), and that is what these four scripts turn ..."; "Changing the stations file stales the fit" becomes "Changing the stations file or `scripts/wb_cv_lib.R` stales the fit". Add: "Move 53, which waits on moves 44 and 52."
- **#387:** add: "Move 54. It also waits on move 52, whose answer may change the depth the balance's flow stands on, and so `pick`."
- **#76:** add: "Move 53 carries the refit this waits on."
- **#334:** "Not placed in `planning/backlog.md`: the next `/backlog-sweep` places it." becomes "Move 53 carries the refit this rides."

## Frozen set

#14
#67
#76
#111
#113
#118
#124
#137
#140
#214
#215
#217
#223
#232
#239
#245
#246
#252
#316
#317
#319
#321
#330
#331
#332
#333
#334
#335
#336
#339
#341
#342
#345
#361
#382
#385
#387
#388
#389
#391

frozen: 2026-12-27T19:48:08Z e6e4ae5a4a80dabe653499c5dee3635bcaf92449
since: 2026-12-27T19:58:55Z e6e4ae5a4a80dabe653499c5dee3635bcaf92449
state: MOVE-STATE: move 23 (#239) unclaimed
state: MOVE-STATE: move 44 (#341) claimed on 341-backlog-move-44-station-sources-on-the-b
state: MOVE-STATE: move 45 (#342) unclaimed
state: MOVE-STATE: move 51 (#385) claimed on 385-backlog-move-51-scenario-flows-per-segme
state: MOVE-STATE: move 52 (#90001) new, no umbrella yet
state: MOVE-STATE: move 53 (#90002) new, no umbrella yet
state: MOVE-STATE: move 54 (#90003) new, no umbrella yet
