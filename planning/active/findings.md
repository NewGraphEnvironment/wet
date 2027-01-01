# Findings — Backlog sweep 2027-01-01 (#416)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was read

- The six issues the file did not place (#405, #409 to #413): bodies in full, no comments on any.
- The 19 singles' own records, and the state of what each waits on.
- Move 53's plan, findings and progress on its branch (2027-01-01): Phases 1 and 3 done and Phase 4 under way at the pushed head; its tables are made in commits not yet pushed.
- The fwapg fork's issues on a segment's share of local flow, the CMIP6 runs, side channels and floodplain, and publishing each group's network files.

## The draft's claims, each with its source

| claim | source | verdict |
|---|---|---|
| five defaults name the bucket | `R/wet_catalog.R:237`, `R/wet_segment_monthly.R:146`, `R/wet_air_daily.R:146`, `R/wet_segment_traits.R:118`, `R/wet_pcic_years.R:69` | held |
| both addresses serve the same four manifests, with ranges | one range request each, 2027-01-01: HTTP 206, ETag and size equal in all four | held |
| publish libraries are held to wet's default | `scripts/discharge_publish_lib.R:9`, `scripts/air_publish_lib.R:12`; `tests/testthat/test-wet_segment_traits.R:72`, `tests/testthat/test-scenario_publish_lib.R:84` | held |
| an upload is checked at that address | `scripts/discharge_publish.R:123`, `:158`; `scripts/air_publish.R:123`; `scripts/segment_traits.R:139`; `scripts/scenario_publish.R:131`, `:152` | held |
| parts carry no cache header; manifests carry `no-cache` | response headers of one scenario part and one air part; `scripts/discharge_publish.R:142-147` | held |
| three bundles hold the bucket's address | every string in each `inst/vignette-data/*.rds`: `segment_values`, `segment_map`, `monthly_values` | held |
| the article compares it twice | `vignettes/segment-discharge.Rmd:52`, `:61` | held; not in #409 |
| the publish report's guard takes any address | `scripts/vignette_data_lib.R:73`, `\\(.*\\)` | held |
| a table script opens HYDAT through `R/wet_hydat.R` | `scripts/wb_output.R:21`, `scripts/wb_fit_lib.R:41`; `tests/testthat/test-publish_own.R:57-65`, `:88` | held: the list's test refuses the file as it stands |
| routed PCIC off a polygon's own line is the line's own water, and the balance is the default only where routed has none | `research/water_balance_method.md:266`; `research/discharge_publish.md:154`; `data/checks/station_snap_compare_20260717.txt:32` (0.28 on the side channel, 221 on the river) | held: the first draft had both sources wrong |
| four scripts compare the address with the default, and no other script does (every use of the defaults, read 2027-01-01) | `scripts/segment_group.R:79`, `:545`, `scripts/segment_lut_area.R:57`, `scripts/wb_run_published.R:60`, `scripts/vignette_data_lib.R:69` | held; not in #409 |
| move 53 moves the default release | its branch, `scripts/wb_fit_lib.R:22`; `data-raw/temperature_vignette_data.R:129`, `data-raw/temperature_vignette_map.R:59-60` | held |
| `R/wet_hydat.R` is on no publish list, and is in two code lists, whose reports already name earlier code | `scripts/discharge_publish_own.R` (absent); `scripts/temp_flow_lib.R:183`, `scripts/temp_trait_candidates_lib.R:155` | held |
| the kriging predicts at rows of the network's own stations | `scripts/temp_kriging_lib.R:58-64`, `:100-106` | held |
| the scoring guard refuses another network | `scripts/temp_kriging_lib.R:379-391` | held |
| the 28 scored sites share no segment | `data/checks/temp_baseline_loggers.txt`, "kept sites sharing a segment: none"; the placement files against the frame: two sites on a gauge's segment, both dropped as within 0.5 km | held |
| two extreme swings, 29.5 and 19.0, next 8.8 | #401's body, from `data/checks/temp_holdout_sensitivity.txt` | held as quoted |
| every input in the chain is in place | `inst/vignette-data/temperature_chain_nodes.csv` | held |
| 52,293 segments, 11 stations in the Bulkley | `data-raw/temperature_vignette_map.R:40`; `CLAUDE.md`, the segment-temperature paragraph | held as quoted |
| 65,634 tree segments on another line's polygon, by kind | `research/catchment_traits_segments.md:40`; counted in the local database 2027-01-01: 41,774 + 13,514 + 7,245 + 3,101 | held |
| the three gauges measure the river | `data/checks/station_snap_compare_20260717.txt:27-33`; `research/station_snap.md:7`, `:21` | held: #410's body has them on side channels |

Searches on the organisation's open issues and pull requests: the new address, HYDAT and robots, side channel, SSN, local flow, CMIP6, downstream walk, cell elevation, salmon records, upstream floodplain.

## Umbrellas to file

Each body is the opening lines below, then what the umbrella printer gives for the move from `planning/backlog.md`. All four share two lines after the first:

> Order: `planning/backlog.md`, move <m>. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move <m>, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

- **"Backlog move 57: The published files at their new address, and where a new HYDAT release comes from"**
  > **If we do it:** reading the published trees costs their publisher nothing up to 1 TB a month, and a new HYDAT release is fetched in a way we have decided on. **If we never do:** each full download of the flow tree is billed, and each new release fails partway or is taken from a folder scripts are asked to leave alone.
- **"Backlog move 58: The seasonal form's rule, the kriging at the logger sites, and the temperature article revised"**
  > **If we do it:** we know whether the stream network's small gain holds outside the gauges, the seasonal form can be tested fairly on 2026, and the article says what was found. **If we never do:** the gain is known at the gauges only, a 2026 score could be seen before its rule is written, and the page shows a test still to run.
- **"Backlog move 59: A stream network object for a region"**
  > **If we do it:** anyone fitting a stream temperature model starts from one file that holds the network, the stations and a place to predict at on every segment. **If we never do:** each builds their own, and no two are the same.
- **"Backlog move 60: Flow on side channels and connectors, measured"**
  > **If we do it:** we know whether a side channel can be given a flow of its own, and by what rule. **If we never do:** those segments go on reading as missing, or as the river beside them.

The printed part of each, from the draft:

### BODY move 57, below its typed title and opening lines
**Waits on:** no other move.

#### Batch 71: The published files read at their new address

**Why here:** five defaults and what is held to them; a publish must go on checking the bucket itself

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

**Gate:** the owner's, only if an uploaded part is still answered from an old copy: the default moves with a remedy, or stays

| issue | title |
|---|---|
| #409 | Read the published fresh-bc files at their new address, fresh-bc.data.a11s.one |

#### Batch 72: Where a new HYDAT release comes from

**Why here:** like batch 71 it changes where wet fetches a published file from, and it is too small for a move of its own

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

| issue | title |
|---|---|
| #405 | wet_hydat() downloads new releases from a folder ECCC's robots.txt disallows, and gets HTTP 403 |
### BODY move 58, below its typed title and opening lines
**Waits on:** no other move.

#### Batch 73: The seasonal form's rule, registered before the 2026 air

**Why here:** dated: cd's 2026 air is due near the end of February 2027, and the rule must come first; built first in the move, since it waits on nothing in it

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

| issue | title |
|---|---|
| #401 | The seasonal form at every reach: test it on seasons and sites not yet scored |

#### Batch 74: The kriging at the logger sites

**Why here:** it needs a second network with the sites on it, and a rule before any score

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

| issue | title |
|---|---|
| #411 | Kriging on the stream network at the logger sites |

#### Batch 75: The temperature article revised with what the network adds

**Why here:** last in the move, so the page is revised once, with batch 74's answer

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

| issue | title |
|---|---|
| #413 | The segment-temperature article revised with what the stream network adds |
### BODY move 59, below its typed title and opening lines
**Waits on:** no other move.

#### Batch 76: A stream network object for a region

**Why here:** the same library as the kriging's network, sourced and not edited, so it can run beside move 58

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

| issue | title |
|---|---|
| #412 | An SSN object per region, with a prediction site on every segment |
### BODY move 60, below its typed title and opening lines
**Waits on:** no other move.

#### Batch 77: Flow on side channels and connectors, measured

**Why here:** no published table changes, and nothing waits on it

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

| issue | title |
|---|---|
| #410 | Flow on side channels and connectors: a value of their own, not the river's |

## Member bodies to edit

Each edit adds or replaces a sentence in place, and nothing else in the body moves. The umbrella numbers are written in once filed.

- **#409**, two new items in "Proposed solution": "Measure how long the new address keeps a part after it is overwritten, before the defaults move; if it keeps one, parts take a cache header or the copies are cleared after an upload first", and "Keep the publish scripts on the bucket's own address, since they verify an upload there". In the third item, add: "the two checks in `vignettes/segment-discharge.Rmd`, the expected line in `test-publish_report_live.R`, and `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/wb_run_published.R` and `scripts/vignette_data_lib.R`, which ask whether the live build is being read".
- **#410**, item 1: replace "the few gauges that sit on side channels (08KH006 Quesnel, 08KG003, 08MH141)" with "a gauge that measures a side channel, if one is found (08KH006, 08KG003 and 08MH141 were snapped to one and measure the river, `data/checks/station_snap_compare_20260717.txt`)". Item 3: replace "Count how many of those stretches are off their polygon's own line" with "routed PCIC's value on a side channel is the channel's own and is one candidate; 65,634 of the tree's segments are off their polygon's own line, 41,774 of them side channels (read 2027-01-01); find which of them a model needs a flow at".
- **#411**, under "Proposed approach", second item: replace "`scripts/temp_kriging_network.R` builds the network over the gauges' outlets, so it is built again with the sites on it." with "The sites go on a second network, built by a script of its own, because an edit to `scripts/temp_kriging_network.R` stales the gauge scores; the recovery report names the first network, so the rule says why it still stands or it is run again." Third item: replace "so a dated amendment comes before any score" with "so a dated amendment, or a rule of its own, comes before any score".
- **#412**, under "Questions": "The fwapg fork has open work on publishing each watershed group's network files, without stations or prediction sites: which of the two is published, and where."
- **#413**, under "Proposed approach", second item: replace with "Every input in the chain is already in place, so what changes is the text, the holdout figure's caption and the last section."
- **#401**, at the end of "Proposed solution": "Move 58 registers the rule and scores nothing; the scoring stays here."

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
#232
#245
#246
#252
#330
#332
#334
#336
#387
#389
#393
#394
#399
#401
#405
#407
#409
#410
#411
#412
#413
#416

frozen: 2027-01-01T04:45:16Z ab11e307c53b9e71521f38f527e45851f157e123
since: 2027-01-01T04:45:16Z ab11e307c53b9e71521f38f527e45851f157e123
state: MOVE-STATE: move 53 (#393) claimed on 393-backlog-move-53-the-next-refit-of-the-wa
state: MOVE-STATE: move 54 (#394) unclaimed
state: MOVE-STATE: move 56 (#407) unclaimed
state: MOVE-STATE: move 57 (#90001) new, no umbrella yet
state: MOVE-STATE: move 58 (#90002) new, no umbrella yet
state: MOVE-STATE: move 59 (#90003) new, no umbrella yet
state: MOVE-STATE: move 60 (#90004) new, no umbrella yet
