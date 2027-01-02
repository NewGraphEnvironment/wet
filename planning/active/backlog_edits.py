#!/usr/bin/env python3
"""The backlog pass of 2027-01-02 (#432) as edits: python3 backlog_edits.py <path to backlog.md>

Edits the file in place. Every anchor must match exactly once; on any refusal nothing is written
and the exit is 1. The stand-in umbrella numbers (#90001 and #90002) are replaced once the umbrellas
are filed, and a file that already holds them is refused, so a second run changes nothing. A wait
edit on a move that has ticked since is skipped and printed (this pass has none).
"""
import sys

VERIFIED = """**Verified:** 2027-01-02 against 46 open issues · **Produced by:** a read of every open issue the file did not place
(#423 and #424, filed by move 53 and split from it, so each joins another move; #425, #427, #428 and #429, each with a plan and a
branch of its own; #430, found while move 57 was built; #431; none has a comment but the claims) and of the singles · each premise read against `origin/main` at
8f31e28b and against move 53's branch (PR #426), where both of its issues begin: #423's line numbers and counts are as it gives
them there, and two things differ: `scripts/station_hydat_join.R` asks that every file under `R/` be committed but records none of them, so
it is due again only if the regulation statuses change, and a test the issue does not name holds the monthly bundle to the scenario check's report
(`tests/testthat/test-scenario_output_lib.R`); #424's three gauges change no score by more than 0.02 °C-days when they move
(`data/checks/temp_baseline_own_line.txt`); #430's one ask is already on that branch; #431's two ways of taking a measure agree within
2.1 mm on all 53,376 segments of three watershed groups (BULK, SALR, ADMS), and at the two segments it names `length_metre` is not the line's length (416.8 against 241.6 m, 137.0 against 218.6 m) ·
since the last pass, its own pull request merged (PR #422) and no move did; moves 53 and 57 to 60 are claimed, so none takes a fold (read 2027-01-02) · what waits
outside this file, read on 2027-01-02: the fwapg fork's issues on a segment's share of local flow (move 54) and on the CMIP6 runs
(move 56) are open with no pull request, the open work #111, #137, #246 and #332 wait on is still open, and the province's archive
for 2019 to 2021 is unchanged (#232, its header still dated 2023-06-09) · the research check (eight files flagged by words, the same
eight the last pass settled: no issue) · open issues and pull requests across the organisation on the flow tables, the snap and the
temperature stations: a sibling repository holds an open issue to load the flow tables again after the next upload, and the fwapg fork has open work
that changes how `fwa_indexpoint()` takes a measure, which #431 follows · #432

"""

MOVES = """| - [ ] 61 | #90001 | 78: diagnostics and article bundles on the refit, and the snap's measure read from the stream (2 issues) | **waiting** on PR #426 | D | 53 | opus |
| - [ ] 62 | #90002 | 79: the temperature baseline's gauge frame on the new stations file (1 issue) | **waiting** on #401, #425, #427 and #429 | G | 53, 58 | opus |
"""

ORDER = """| 78 | #90001 | diagnostics and article bundles on the refit, and the snap's measure: #423, #431 | 2 | the owner's, only if a registered check's verdict changes on the new fit | — | everything in #423 reads the build PR #426 uploads, as batches 39 and 40 read the one before; #431 edits the snap's file and its test, which PR #426 edits too, and is too small for a move of its own |
| 79 | #90002 | the temperature baseline's gauge frame on the new stations file: #424 | 1 | the owner's: whether the frame is made again at all; whether its three gauges move to their river; which scores are made again | — | a new frame makes every score that names the old one a record, so it follows the work that still reads it |
"""

SECTIONS = """### 78. Diagnostics and article bundles on the refit, and the snap's measure

- [ ] Carried by move 61, #90001

#423 is the second half of move 53's refit: the diagnostic reports, the four article bundles, the segment-discharge article and the README figure
read the fit on HYDAT 2026-10-19 and the flow tables built from it. It waits on PR #426, which merges only after the owner has
uploaded those tables. What moves is small, and the issue lists it in seven phases with their line numbers.

#431 makes both ways `wet_station_snap()` takes a measure give the same one: the query that looks for a gauge's river works the
measure out from `length_metre`, where the fwapg fork's `fwa_indexpoint()` will read it from the stream. The two agree within
1 cm but on two segments, so no gauge's place changes, and it can land before or after the fork's migration.

What the work meets, read for this pass.

- **#431 has two uploads to stay behind.** `R/wet_station_snap.R` is not on the discharge build's list of files that no flow table
  reads, so an edit before move 53's upload would stop it; after PR #426 that is past. It is on the code list of #425's download too, whose
  upload refuses a changed file. So it lands after that upload as well, or the download is built again. If that upload has not run when the rest is
  ready, #431 is taken out of this move and left open for the next pass. It moves no gauge, so nothing in #423 waits for it.
- **The monthly bundle comes before the diagnostics that read it.** `scripts/gauge_monthly_compare.R`, `scripts/runoff_products_compare.R` and
  `scripts/wally_compare.R` stop on a bundle made from another fit, and `scripts/pcic_coverage.R` reads it with no check, so it would print July's
  errors. `data-raw/monthly_vignette_data.R` reads none of their reports. The issue lists the bundles last.
- **`scripts/wb_term_diagnose.R` comes before `scripts/wb_small_basin.R`,** which reads what it saves for the release.
- **#431 needs a test that can fail:** at segment 111006060 the two measures are up to 175 m apart, by the fork's count. Its `geom` is a single line
  already, so the merge the query makes is not needed. Five scripts work a measure out the same way
  (`scripts/station_regulation_lib.R`, `scripts/wb_gauge_diversion.R`, `scripts/vignette_map_lib.R`, `scripts/station_snap_sweep.R` and
  `scripts/temp_baseline_own_line.R`, the last a record). The issue asks for none of them, and the plan says whether any follows.
- **A count that stops two scripts:** 283 shared gauges are 286 on the new fit, and `scripts/runoff_products_compare.R` and
  `scripts/wally_compare.R` stop on any other number. The 315 calibration gauges are as many as before.
- **Registered checks take a dated amendment first,** each stating the new fit's numbers before it runs:
  `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R` and `scripts/runoff_products_rule.R`.
- **The new monthly bundle parts from the scenario check's report.** `tests/testthat/test-scenario_output_lib.R` holds
  `inst/vignette-data/monthly_values.rds` to the md5 that report names, and fails once the bundle is made again.
  `scripts/scenario_output.R` stops for the same reason. `sp_bundle()` in `scripts/scenario_publish_lib.R` already finds the older copy in
  git by its md5, so the test and the script can read it that way. Both libraries are in the scenario tree's code list: an edit to
  either means that tree is built again before its next upload. The report is not made again.
- **The coverage report** looks for the channel-scale and scenario reports under its own release's date, and those two stay July's.
- **The two Gosnell site reports run again on July's release,** because the comparison article's data script stops unless they read the live build.
- **`scripts/station_hydat_join.R` is due only if the regulation statuses change,** since its table records their md5 and no code.
- **`scripts/wb_small_basin.R` is in the catchment tree's code list,** so that tree is built again before its next upload; none is waiting.
- **Two reports need more than the live build.** `scripts/segment_lut_area.R` stops unless the province run it finds is the one the live
  catchment tree names, `768876badf`, with the new stations file beside it. `scripts/discharge_network_join.R` reads the flow table loaded in
  Postgres, which is loaded again after the upload.
- **Comment lines.** The three in `scripts/segment_output.R`, `scripts/segment_daily_output.R` and `scripts/segment_group.R` may be made here, since the
  upload is past. The one in `scripts/wb_validate.R` is hashed into the scores, so it waits for a rescore. The two notes on the daily script's
  disk use and key check wait for the next table build.

If it is two pull requests, the bundles and the article are the first and the other diagnostics the second. #389 is marked done by hand once the
gauge comparison and the bundles have landed. If PR #426 is closed unmerged, the next pass places #431 alone and asks again about #423.
#423 was split from move 53, so it joins a move other than that one. Members: #423, #431.

**Touches:** `R/wet_station_snap.R`, `tests/testthat/test-wet_station_snap.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`, `scripts/wb_term_diagnose.R`, `scripts/runoff_products_rule.R`, `tests/testthat/test-runoff_products_rule.R`, `scripts/geoglows_crosswalk.R`, `scripts/runoff_products_compare.R`, `scripts/wally_compare.R`, `scripts/pcic_coverage.R`, `scripts/segment_daily_output.R`, `scripts/segment_output.R`, `scripts/segment_group.R`, `scripts/scenario_output.R`, `tests/testthat/test-scenario_output_lib.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `tests/testthat/test-vignette_data.R`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `data/checks/segment_lut_area.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, a new `data/checks/gauge_monthly_compare_20261019.txt`, a new `data/checks/wb_small_basin_20261019.txt`, a new `data/checks/wb_gauge_diversion_20261019.txt`, a new `data/checks/wb_term_diagnose_20261019.txt`, a new `data/checks/geoglows_crosswalk_20261019.txt`, a new `data/checks/runoff_products_compare_20261019.txt`, a new `data/checks/wally_compare_20261019.txt`, a new `data/checks/pcic_coverage_20261019.txt`, a new `data/checks/segment_group_BULK_20261019.txt`, a new `data/checks/segment_group_BULK_published_20261019.txt`, a new `data/checks/segment_group_SALR_20261019.txt`, a new `data/checks/segment_depth_20261019.txt`, a new `data/checks/discharge_network_join_20261019.txt`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/discharge_publish.md`, `research/segment_group.md`, `research/wally.md`, `research/runoff_products.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/station_sources.md`, `research/station_snap.md`, `research/catchment_traits_segments.md`, `research/pcic_coverage.png`, `research/README.md`, `CLAUDE.md`; only if the regulation statuses change, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`; only if the other scripts follow #431, `scripts/station_regulation_lib.R`, `scripts/vignette_map_lib.R`, `scripts/station_snap_sweep.R`; only if the finder of the older bundle moves, `scripts/scenario_output_lib.R`, `scripts/scenario_publish_lib.R`; only if the per-year PCIC report is to run on July's release again, `scripts/departure_pcic.R` and `scripts/pcic_routed_lib.R`, which is in the catchment, scenario and logger code lists

Gate (the owner's):

- Asked only if it arises: if a registered check gives another verdict on the new fit, what follows from it? The plan shows the verdict before and after. No published flow table changes here.

### 79. The temperature baseline's gauge frame on the new stations file

- [ ] Carried by move 62, #90002

#424: the water temperature baseline rests on a frame of 209 gauges, `df0de9be8a`, made in December 2026. Three of them, 08KH006,
08MH141 and 08NM050, sit on a side channel or a connector beside their river. `wet_station_snap()` now puts such a gauge on the river, so
`scripts/temp_baseline_traits.R` stops where its snap differs from the older stations file, and the frame cannot be made again until it reads
one that holds the new places. Move 53 made July's stations file again with them.

What a rebuild meets, read for this pass.

- **Moving the three changes almost nothing.** Scored both ways in `data/checks/temp_baseline_own_line.txt`: no score at the gauges
  or the logger sites moves by more than 0.02 °C-days, and no verdict changes. Leaving them out costs 1.9 at the
  gauges and up to 4.9 at the logger sites. So the rebuild does not improve the
  baseline. It lets the frame take a new gauge, a newer archive read or a new air cube.
- **What it makes a record of.** The frame's key is over all it holds, so the recovery, the scores, the logger pool, the seasonal form, the
  groundwater traits, the kriging and PCIC's water temperature comparison would each describe the frame before. Each rule that names it takes a dated amendment
  or stays as that record. The kriging's recovery alone took about 11 hours.
- **It waits for the work that still reads the old frame.** #425's build refuses any other, and its upload refuses once the frame's script has changed. #427 takes the gauges' stored
  fits and must first return the scores made on it. #429 runs the logger report again on it. In move 58 the kriging at the
  logger sites refuses a recovery made on another, and the seasonal rule names it, so it has to stand until that rule is scored on the 2026 season,
  which is #401's last step and waits on air due near the end of February 2027. #428 reads it too, and both #427 and move 58 start after #428.
  A frame made in the middle would stop each of them.
- **HYDAT stays July's** for the temperature scripts, the owner's answer in move 53: the run is made with `WET_HYDAT_RELEASE=20260717`, on July's
  stations file as move 53 made it again.
- **It needs the province run's upstream means** at the stations' watersheds. The run move 53 made equals the one before it in every file.
- **Other records.** The frame script and its report are in the catchment tree's code list, so that tree is built again before its next upload.
  `data/checks/segment_lut_area.txt` names the frame too. The temperature article's bundle takes the baseline's scores from `data/checks/temp_baseline.txt`, and
  move 58 plans that it stops unless the kriging's report is on the same frame. So a new baseline with the old kriging leaves that bundle
  unbuildable, and PCIC's temperature comparison stops too. Version 1 of #425's download keeps the
  frame it was made on, since a published version never changes.

If PR #426 is closed unmerged, the next pass asks again about this batch. Split from move 53, so it joins a move other than that one. Members: #424.

**Touches:** `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `scripts/temp_baseline_loggers_rule.R`, `tests/testthat/test-temp_baseline_loggers_rule.R`, `tests/testthat/test-temp_baseline_loggers_lib.R`, `data/checks/temp_baseline_loggers.txt`, `data/checks/segment_lut_area.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`, a new dated report of the alignment check; only if the tests that stand on the frame are scored again, `scripts/temp_seasonal_rule.R`, `data/checks/temp_seasonal_recover.txt`, `data/checks/temp_seasonal.txt`, `scripts/temp_trait_candidates_rule.R`, `data/checks/temp_trait_candidates.txt`, `data/checks/temp_holdout_sensitivity.txt`, `scripts/temp_kriging_rule.R`, `data/checks/temp_kriging_network.txt`, `data/checks/temp_kriging_recover.txt`, `data/checks/temp_kriging.txt`, `scripts/channel_temp_rule.R`, `data/checks/channel_temp_compare.txt`, `inst/vignette-data/temperature_values.rds`, `vignettes/articles/segment-temperature.Rmd`

Gate (the owner's):

- Is the frame made again now, or kept as the record of what was scored on it? #428 may by then have chosen a model trained on far more stations. Making it again
  costs the reruns above, and the old scores stay in git. Keeping it costs nothing until a gauge, a year or a cube has to be added.
- If it is made again, do the three gauges move to their river? That is what the script now does, and keeping them where they are
  needs a special case. They stayed by the owner's answer of 2026-12-20. The kriging and #425's
  download already place them there.
- Which of the tests that stand on the old frame are scored again, and which stay as its record? The kriging, about 11 hours, goes with the baseline
  if the temperature article is to be built again.

"""

SINGLES = """- #425: station temperatures, the stream network and the scoring test in one download; planned and building on its own branch
  (`425-station-temperatures-the-stream-network`), outside any move. Its upload is the owner's.
- #427: a first estimate of growing-season degree days for every reach in the Skeena; planned on its own branch
  (`427-a-first-estimate-of-growing-season-degre`), and starts after #428, by its plan gate.
- #428: the temperature models trained on every station we can use; planned and building on its own branch
  (`428-retrain-the-stream-temperature-models-on`). #427 and move 58 start after it.
- #429: logger stamps in Pacific local time from 2026 on; planned on its own branch (`429-read-logger-stamps-in-pacific-local-time`).
- #430: the live Buck Creek test on a day the archive already holds; the one check it asks for is on move 53's branch (PR #426), so it is
  closed by hand once that merges.
"""

S330_OLD = """Move 23 has scored the network on the holdout, so a second network model can be scored on the same one;
  it joins a move when the owner picks it up."""
S330_NEW = """Move 23 has scored the network on the holdout, so a second network model can be scored on the same one.
  #428 scores a regression on days made with it, without the network; what is left after that joins a move when the owner picks it up."""
S214_OLD = "worked through moves 19 to 24, 31 to 33 and 45, and now 58 and 59."
S214_NEW = "worked through moves 19 to 24, 31 to 33 and 45, now 58, 59 and 62, and #425, #427 and #428 on branches of their own."

BEFORE, REPLACE = "before", "replace"
EDITS = [
    ("the verified block", BEFORE, "How to use this file: `/backlog-sweep` writes it.", VERIFIED),
    ("the Moves rows", BEFORE, "\nTracks are separate efforts, not moves:", MOVES),
    ("the Order rows", BEFORE, "\n### 1. Province inputs and run comparison\n", ORDER),
    ("the batch sections", BEFORE, "## Singles\n", SECTIONS),
    ("#330 beside #428", REPLACE, S330_OLD, S330_NEW),
    ("#214's moves and branches", REPLACE, S214_OLD, S214_NEW),
    ("the new singles", BEFORE, "\n## Closed and transferred\n", SINGLES),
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
