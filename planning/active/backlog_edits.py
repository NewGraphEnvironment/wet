#!/usr/bin/env python3
"""The backlog pass of 2027-01-01 (#416) as edits: python3 backlog_edits.py <path to backlog.md>

Edits the file in place. Every anchor must match exactly once; on any refusal nothing is written
and the exit is 1. The stand-in umbrella numbers (#90001 to #90004) are replaced once the umbrellas
are filed, and a file that already holds them is refused, so a second run changes nothing.
"""
import sys

VERIFIED = """**Verified:** 2027-01-01 against 34 open issues · **Produced by:** a read of every open issue the file did not place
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

"""

MOVES = """| - [ ] 57 | #90001 | 71, 72: the published files read at their new address, and where a new HYDAT release comes from (2 issues) | open | T | — | opus |
| - [ ] 58 | #90002 | 73, 74, 75: the seasonal form's rule before the 2026 air, the kriging at the logger sites, the temperature article revised (3 issues) | open | G | — | fable then opus |
| - [ ] 59 | #90003 | 76: a stream network object for a region, with a prediction site on every segment (1 issue) | open | U | — | fable then opus |
| - [ ] 60 | #90004 | 77: flow on side channels and connectors, measured (1 issue) | open | V | — | opus |
"""

ORDER = """| 71 | #90001 | the published files read at their new address: #409 | 1 | the owner's, only if an uploaded part is still answered from an old copy: the default moves with a remedy, or stays | — | five defaults and what is held to them; a publish must go on checking the bucket itself |
| 72 | #90001 | where a new HYDAT release comes from: #405 | 1 | the owner's: wet stops downloading HYDAT, or keeps one request a release | — | like batch 71 it changes where wet fetches a published file from, and it is too small for a move of its own |
| 73 | #90002 | the seasonal form's rule, registered before the 2026 air: #401 | 1 | the owner's: the margin; how an extreme fit in the training is handled; what the reach model does if the season improves and the days do not | — | dated: cd's 2026 air is due near the end of February 2027, and the rule must come first; built first in the move, since it waits on nothing in it |
| 74 | #90002 | the kriging at the logger sites: #411 | 1 | the owner's: whether to add a test that keeps a hidden station's neighbours, which needs a rule of its own | — | it needs a second network with the sites on it, and a rule before any score |
| 75 | #90002 | the temperature article revised with what the network adds: #413 | 1 | — | likely | last in the move, so the page is revised once, with batch 74's answer |
| 76 | #90003 | a stream network object for a region: #412 | 1 | the owner's: which region first; whether it is then published, and by which repository, as an issue of its own | — | the same library as the kriging's network, sourced and not edited, so it can run beside move 58 |
| 77 | #90004 | flow on side channels and connectors, measured: #410 | 1 | the owner's, once measured: whether such a segment gets a flow of its own, and by which rule | — | no published table changes, and nothing waits on it |
"""

SECTIONS = """### 71. The published files read at their new address

- [ ] Carried by move 57, #90001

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

- [ ] Carried by move 57, #90001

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

- [ ] Carried by move 58, #90002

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

- [ ] Carried by move 58, #90002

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

- [ ] Carried by move 58, #90002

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

- [ ] Carried by move 59, #90003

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

- [ ] Carried by move 60, #90004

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

"""

S401_OLD = """- #401: the seasonal form at every reach, tested on seasons and logger sites not yet scored. Its rule can be written now, and is best
  registered before the 2026 air is published, so that no 2026 score can have been seen. Scoring those seasons waits on cd's daily air cube
  for 2026, which comes about two months after the year ends, near the end of February 2027. The water is there: 154 of the baseline's 209
  stations have the whole 2026 season (read 2026-12-29).
"""
S330_OLD = "with no deliverable of its own yet. Once move 23 has scored the network on the holdout, it can be a second network model scored on the same one."
S330_NEW = ("with no deliverable of its own yet. Move 23 has scored the network on the holdout, so a second network model can be scored on the same one;\n"
            "  it joins a move when the owner picks it up.")
S214_OLD = "worked through moves 19 to 24, 31 to 33 and 45."
S214_NEW = "worked through moves 19 to 24, 31 to 33 and 45, and now 58 and 59."

BEFORE, REPLACE = "before", "replace"
EDITS = [
    ("the verified block", BEFORE, "How to use this file: `/backlog-sweep` writes it.", VERIFIED),
    ("the Moves rows", BEFORE, "\nTracks are separate efforts, not moves:", MOVES),
    ("the Order rows", BEFORE, "\n### 1. Province inputs and run comparison\n", ORDER),
    ("the batch sections", BEFORE, "## Singles\n", SECTIONS),
    ("#401's single, now batch 73", REPLACE, S401_OLD, ""),
    ("#330's order against move 23", REPLACE, S330_OLD, S330_NEW),
    ("#214's moves", REPLACE, S214_OLD, S214_NEW),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <path to backlog.md>")
    path = sys.argv[1]
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read()
    if "#90001" in text:
        sys.exit(f"REFUSE: {path} already holds this pass (#90001)")
    for name, how, anchor, new in EDITS:
        n = text.count(anchor)
        if n != 1:
            sys.exit(f"REFUSE: the anchor for {name} matches {n} times, not once; nothing written")
        put = {BEFORE: new + anchor, REPLACE: new}[how]
        text = text.replace(anchor, put)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print(f"EDITED: {path}, {len(EDITS)} edits")


if __name__ == "__main__":
    main()
