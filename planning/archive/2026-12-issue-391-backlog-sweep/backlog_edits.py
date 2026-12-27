#!/usr/bin/env python3
"""The backlog pass of 2026-12-27 (#391) as edits: python3 backlog_edits.py <path to backlog.md>

Edits the file in place. Every anchor must match exactly once; on any refusal nothing is written
and the exit is 1. The stand-in umbrella numbers (#90001 to #90003) are replaced once the umbrellas
are filed, and a file that already holds them is refused, so a second run changes nothing.
"""
import sys

VERIFIED = """**Verified:** 2026-12-27 against 40 open issues · **Produced by:** a read of every open issue the file did not place
(#387, #388 and #389, filed on 2026-12-26 by move 50 and split from it, so each joins a move other than that one; none has a
comment) and of the singles · each premise read against `origin/main` at e6e4ae5a: #387's counts are
`data/checks/segment_lut_area.txt`'s and `research/discharge_publish.md`'s, and what it waits on, the fwapg fork's issue on a
segment's share of local flow, is open with no pull request; #388 has `fwapg.mainflow_tree_area_polygons` listing the polygons
above each segment, but the table gives each polygon to one segment, and what is above a segment is found by walking the
tree; #389 has the fit's depths over the stations file's area, but `scripts/wb_cv_lib.R` takes them over the province run's
accumulated area at the gauge's polygon, and the four scripts it names all take that area from there · ECCC serves HYDAT
2026-10-19 (its download page, read 2026-12-27), and no backup of it is kept yet; #76 and #334 were left for that refit, and #389
needs the same rescore, so the three make a batch · since the last pass, move 50 and PR #337 (#325) merged, so moves 44 and
45 no longer wait on that pull request; moves 44 and 51 are claimed, each with its plan parked and nothing built, so neither
takes a fold · the singles that wait on something outside this file, read again on 2026-12-27: the province's archive for 2019 to
2021 is unchanged (#232, its header still dated 2023-06-09), and the open work #111, #137 and #246 wait on is still open · the
research check (eight files flagged: seven by words alone, each settled by an earlier pass, and `station_snap.md` by age, which
batch 56 edits: no issue) · open issues and pull requests across the organisation on segment area, runoff depth and
the published flow: four sibling repositories each hold an open issue to load the build of 2026-12-27 again, so every upload
costs each of them a reload, and batches 67 and 68 each weigh sharing one · #391

"""

MOVES = """| - [ ] 52 | #90001 | 66: a segment's own depth of runoff, measured (1 issue) | open | D | 50 | opus |
| - [ ] 53 | #90002 | 67: the next refit: a newer HYDAT release, gauges on the area above them, and the snap and wording held for it (3 issues) | open | D | 44, 52 | fable then opus |
| - [ ] 54 | #90003 | 68: routed PCIC's flow at the segment (1 issue) | **waiting** on the fwapg fork: a segment's share of local flow taken by its own area, and the routed runs published again | D | 52 | opus |
"""

ORDER = """| 66 | #90001 | a segment's own depth of runoff, measured: #388 | 1 | the owner's: at the plan, how large a difference is worth rebuilding the tables for; once measured, whether the tables should carry the segment's own depth, which would be its own issue | — | it needs no province run and nothing outside this file; its answer tells batch 67 which climate to fit 11 gauges on, and both batches whether their rebuild has a further issue to take in |
| 67 | #90002 | the next refit: #389, #76, #334 | 3 | the owner's: a newer HYDAT release, or the shipped one scored again; the snap's database change; the climate used at the gauges whose area changes; which scripts move to the newer release; what shares its rebuild; and the upload | — | each of the three needs the stations file, the province run or every score made again, and one refit pays for all of it once; it follows move 44, whose snap rule the stations file takes |
| 68 | #90003 | routed PCIC's flow at the segment: #387 | 1 | the owner's: the default source made again, about 448 segments by a first estimate; what shares its rebuild; the upload; and deleting the catchment tree's earlier parts | — | waits on the fwapg fork; the default source compares both flows at the segment, so it follows batch 66's answer |
"""

SECTIONS = """### 66. A segment's own depth of runoff, measured

- [ ] Carried by move 52, #90001

#388 measures how far the balance's depth of runoff at a segment's polygon is from the segment's own, on the 53,833 main-flow
segments whose polygon is measured further down their river. Since move 50 the flow published there is the polygon's depth over the
segment's own area, which assumes the depth upstream is the same. The batch reports the difference by basin size and by
how far apart the two areas are. It changes nothing published: a yes to carrying the segment's own depth, with what that does to
`runoff_mm`, `coverage`, the monthly shares and the daily shape, is its own issue naming this move. The next pass places that issue
with or ahead of the first of batches 67 and 68 to rebuild the tables, so they are built once.

What the measurement meets, read for this pass. `fwapg.mainflow_tree_area_polygons` gives each polygon to one segment, so the
polygons above a segment come from walking `downstream_id` in `fwapg.mainflow_tree_area` upstream. The published build's `fit/`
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

- [ ] Carried by move 53, #90002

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
- **#76 needs the database changed first.** The local fwapg does not hold the tie-break in `fwa_indexpoint()`, and the migration
  that brings it would bring a second one, on `fwa_watershedatmeasure()`, with it. `research/station_snap.md` has both.
- **The acceptance script reads both fits from one province run,** and refuses one not current under today's scoring code
  (`scripts/wb_fit_accept.R`). #334's edits give the run a new key, so the shipped release's fit is made again under
  the new run before the newer one is compared with it. The script takes only a later release. A refit on the shipped one needs
  an acceptance rule of its own, registered before any score, since `scripts/wb_refit_accept_rule.R` was written for one candidate.
- **Two checks stop on a province run they do not know** (`scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`):
  each takes a dated amendment.
- **Move 44's answers change what is left.** If it makes the stations file and the fit again itself, this batch is
  #389 and #334, and #76 too unless the database was changed first. If it leaves the snap as it is, #76 is 08KD006 alone.
- **It is probably two pull requests,** as the last refit was (moves 28 and 34): the refit, the tables and the upload, then the
  diagnostics and the article bundles. The last build of the flow tables took about 7.3 hours on a shared machine, and 45 minutes more to upload.
- **What it leaves alone:** the catchment tree and the temperature baseline read an earlier province run and are not made again. Once the
  stations file is, the baseline's gauge frame can be rebuilt, and the owner is asked then about its three gauges.
- **One more may ride:** if fwapg has settled its downstream walk by then, #111 may change the fit's folds, which are
  hashed into the scores too. It stays a single until then.

The plan lists what reads the release, the run or the build by three searches: the release's date in `scripts/`, `data-raw/`, `R/`
and the tests; what sources `scripts/wb_cv_lib.R`; and what calls the catalogue or a segment reader. #389 was split from move 50, so
it joins a move other than that one. Members: #389, #76, #334.

**Touches:** `scripts/wb_cv_lib.R`, `scripts/pcic_routed_compare.R`, `scripts/gauge_monthly_compare.R`, `scripts/wb_stations.R`, `scripts/wb_fit_lib.R`, `scripts/wb_province.R`, `R/wet_zone_soft.R`, `R/wet_wb_fit.R`, `man/wet_wb_fit.Rd`, `scripts/wb_fit_accept.R`, `scripts/wb_small_basin.R`, `scripts/wb_gauge_diversion.R`, `scripts/discharge_publish.R`, `scripts/segment_output.R`, `inst/receipt/discharge_fwa_v1.yaml`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-wet_station_daily.R`, `tests/testthat/test-publish_report_live.R`, `data/checks/wb_province_run.txt`, `data/checks/segment_lut_area.txt`, `data/checks/scenario_basis_20260717.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `README.md`, `research/wb_runoff_annual.png`, `research/station_snap.md`, `research/water_balance_method.md`, `research/monthly_error.md`, `research/discharge_publish.md`, `research/segment_group.md`, `research/wally.md`, `research/runoff_products.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/README.md`, `CLAUDE.md`, and each of the fit's, the tables' and the diagnostics' reports, new under a newer release's date or rewritten under the shipped one's; only if the shipped release is scored again, a new `scripts/wb_refit_area_rule.R` and a new `tests/testthat/test-wb_refit_area_rule.R`

Gate (the owner's):

- Which federal data: the newest release, or the July one the balance uses now? The newest brings recent corrections, under a rule
  for accepting it that is already written. July moves nothing else to a new release, but its rule has to be written first.
- May the local database take the change #76 needs? Undoing it means loading the two older functions again.
- At the gauges whose area changes, is the climate the one read at the polygon, as published flow there has it, or the
  one above the gauge, as batch 66 measures it? The second fits those gauges on what the flow tables do not yet carry.
- Which other scripts move to the newest release? The departure, station and temperature scripts read the same default. Reports
  not rerun stay as records of the July release.
- Does the refit wait so that one build and one upload also carry batch 68, or the segment's own depth if move 52's
  answer was yes? Waiting saves a build and a reload in every repository that reads the flows, and holds the refit back.
- The upload, which replaces the published flows. The old ones come back only from a copy kept first.

### 68. Routed PCIC's flow at the segment

- [ ] Carried by move 54, #90003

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

**Touches:** `scripts/segment_flow_lib.R`, `scripts/segment_flow_check_lib.R`, `scripts/segment_output.R`, `scripts/segment_daily_output.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/segment_flow_compare.R`, `scripts/discharge_publish.R`, `inst/receipt/discharge_fwa_v1.yaml`, `inst/extdata/discharge_manifest.json`, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `tests/testthat/helper-discharge.R`, `tests/testthat/helper-segment-flow.R`, `tests/testthat/test-segment_flow_lib.R`, `tests/testthat/test-segment_flow_check_lib.R`, `scripts/pcic_routed_compare.R`, `data/checks/pcic_routed_compare_20260717.txt`, `data/checks/scenario_basis_20260717.txt`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `research/station_sources.md`,  `data/checks/segment_output_20260717.txt`, `data/checks/segment_daily_output_20260717.txt`, `data/checks/discharge_publish_20260717.txt`, `data/checks/segment_flow_compare_20260717.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/discharge_network_join_20260717.txt`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `man/figures/readme-pick.png`, `research/discharge_publish.md`, `research/segment_group.md`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/chinook_sites.md`, `research/catchment_traits_segments.md`, `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`

Gate (the owner's):

- The default source made again, shown with the segments it moves.
- Whether one build and one upload also carry batch 67, or the segment's own depth if move 52's answer was yes.
- The upload, which replaces the published flows. The old ones come back only from a copy kept first.
- Deleting the catchment tree's earlier parts once this is live, which cannot be undone.

"""

S76 = """- #76: the `fwa_indexpoint()` tie-break; the fwapg fork's fix is closed, and the owner deferred its one effect, 08KD006's
  new snap, to the next HYDAT release's refit (2026-10-27, #133); it rides that refit, which reruns `scripts/wb_stations.R`
  on a migrated database.
"""
S325 = """- #325: air2stream with discharge at the gauges, planned and built on its own branch outside any move; its pull request,
  PR #337, closes it (the reach model starts from the three-parameter form). Moves 44 and 45 wait on its merge.
"""
S334 = """- #334: the zone-share wording and the `zp<k>` documentation. Each edit changes a hashed file (the province run key, the
  scoring md5), so it rides the next province run and rescore, with #76's refit on a newer HYDAT release (ECCC serves
  2026-10-19), which no move plans yet. It does not ride move 48's rerun, which has to keep the shipped key, `042b51cc4a`.
"""
C325 = """- #325: closed since the last pass by its own pull request (PR #337): measured flow does not improve the temperature model, so the reach model starts from the three-parameter form.
"""

BEFORE, REPLACE, AFTER = "before", "replace", "after"
EDITS = [
    ("the verified block", BEFORE, "How to use this file: `/backlog-sweep` writes it.", VERIFIED),
    ("the Moves rows", BEFORE, "\nTracks are separate efforts, not moves:", MOVES),
    ("the Order rows", BEFORE, "\n### 1. Province inputs and run comparison\n", ORDER),
    ("the batch sections", BEFORE, "## Singles\n", SECTIONS),
    ("#76's single, now in batch 67", REPLACE, S76, ""),
    ("#325's single, closed", REPLACE, S325, ""),
    ("#334's single, now in batch 67", REPLACE, S334, ""),
    ("#325's closing", AFTER, "## Closed and transferred\n\n", C325),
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
        put = {BEFORE: new + anchor, AFTER: anchor + new, REPLACE: new}[how]
        text = text.replace(anchor, put)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print(f"EDITED: {path}, {len(EDITS)} edits")


if __name__ == "__main__":
    main()
