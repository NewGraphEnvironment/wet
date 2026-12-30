#!/usr/bin/env python3
"""The backlog pass of 2026-12-29 (#404) as edits: python3 backlog_edits.py <path to backlog.md>

Edits the file in place. Every anchor must match exactly once; on any refusal nothing is written
and the exit is 1. The stand-in umbrella numbers (#90001 and #90002) are replaced once the umbrellas
are filed, and a file that already holds them is refused, so a second run changes nothing.
"""
import sys

VERIFIED = """**Verified:** 2026-12-29 against 30 open issues · **Produced by:** a read of every open issue the file did not place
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

"""

MOVES = """| - [ ] 55 | #90001 | 69: the Fraser's scenario flows published (1 issue) | open | J | — | fable then opus |
| - [ ] 56 | #90002 | 70: scenario flows on the coast, Columbia and Peace (1 issue) | **waiting** on the fwapg fork: its crosswalk job run on PCIC's CMIP6 runs, or the owner's answer there not to run it | J | 54, 55 | fable then opus |
"""

ORDER = """| 69 | #90001 | the Fraser's scenario flows published: #398 | 1 | the owner's, all stored data: where the flows go; the names and the last period's years; each model's rows or the ensemble's alone, and which a reader gets by default; how a change is stored; segments off their polygon's own line, and partial coverage; the segments at the Fraser's edge; the Fraser alone or with batch 70; and the upload | — | the flows are built and kept, so what is left is one stored form, a crate release that names it, and one loader and reader change, which batch 70 builds on |
| 70 | #90002 | scenario flows on the coast, Columbia and Peace: #399 | 1 | the owner's: TaiESM1's inland flows published or left out; and the upload | — | waits on the fwapg fork's runs, whose own questions are asked there first; it takes batch 68's rule for routed rows and batch 69's stored form |
"""

SECTIONS = """### 69. The Fraser's scenario flows published

- [ ] Carried by move 55, #90001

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

- [ ] Carried by move 56, #90002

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

"""

S332 = """- #332: upstream floodplain extent as a temperature trait; waits on published floodplain layers for 11 more watershed groups, asked for in the
  floodplain collection's repository. Today 40 of the baseline's 209 stations are covered in full and its rule needs 100. Then it is
  one more column of the side table `scripts/temp_trait_candidates.R` scores.
"""
S401 = """- #401: the seasonal form at every reach, tested on seasons and logger sites not yet scored. Its rule can be written now, and is best
  registered before the 2026 air is published, so that no 2026 score can have been seen. Scoring those seasons waits on cd's daily air cube
  for 2026, which comes about two months after the year ends, near the end of February 2027. The water is there: 154 of the baseline's 209
  stations have the whole 2026 season (read 2026-12-29).
"""
S330_OLD = "It can join move 23 as a second network model scored on the same holdout."
S330_NEW = "Once move 23 has scored the network on the holdout, it can be a second network model scored on the same one."

BEFORE, REPLACE = "before", "replace"
EDITS = [
    ("the verified block", BEFORE, "How to use this file: `/backlog-sweep` writes it.", VERIFIED),
    ("the Moves rows", BEFORE, "\nTracks are separate efforts, not moves:", MOVES),
    ("the Order rows", BEFORE, "\n### 1. Province inputs and run comparison\n", ORDER),
    ("the batch sections", BEFORE, "## Singles\n", SECTIONS),
    ("the two new singles", BEFORE, "- #330: `{mgcv}` for the temperature model", S332 + S401),
    ("#330's order against move 23", REPLACE, S330_OLD, S330_NEW),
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
