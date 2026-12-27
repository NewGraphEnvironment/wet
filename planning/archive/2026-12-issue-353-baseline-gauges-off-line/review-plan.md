# Plan review for #353 (move 46, the baseline frame's gauges off their own line and the Nadina River logger's stream), 2026-12-19
Blockers raised: 2
Owner forks: 2

A Plan agent read the draft against #353, #351, #348, the batch's text in `planning/backlog.md` and the code at origin/main 56c7ec50, and ran four read-only queries on fwapg. Each finding below was probed before it was folded or declined; where the probe was mine it says so. The reviewer could not see the frame, the scores or the caches, so it left the truth-year counts and the water balance's stations unverified: both were read from those files before the plan was drafted (`findings.md`).

## Blockers

- **B1. A longer candidate list cannot find the Nadina River above the lake.** `fwa_indexpoint()` returns one candidate a stream, its nearest point. Probed: 14 rows at 1,000 m and 20 candidates, the Nadina River's being its line through the lake (701169493, 539.1 m); 701166570 is in none. Folded: a checked segment outside the 5 is read by its id; no candidate count is added. The premise "the named river was the 8th" in #348 and #353 is the lake line, and the plan says so.
- **B2. The kept stop would fire on a widened list**, since the name leg accepts the lake line. Folded with B1: `rg_snap_pick()` still runs on the 5, and the checked row is appended after it.

## Gaps

- **G1. A segment outside `cand` gets a row of NAs** (`scripts/temp_loggers.R:112-117`, `:143-144`). Folded: the query by id returns `rg_sql_snap`'s columns and its row joins the site's candidates.
- **G2. Any Phase 4 run reads the logger inputs afresh.** Probed: `tbl_key()` covers the script's md5. Folded: the rerun reads water, air and segments again, `tbl_same_build()` must pass, and a cube that no longer matches stops the phase for the owner.
- **G3. The temperature article's bundle copies the baseline's printed scores.** Probed (`data-raw/temperature_vignette_data.R:391-407`). Folded into the frame-change branch and into decision 1 (c)'s consequences, with an owed item where the rebuild cannot run.
- **G4. The alignment check holds two score literals to the baseline's report.** Probed (`:173-176`). Folded into the frame-change branch.
- **G5. A moved gauge also changes `distance_m`, `area_ratio` and `lake`, and the move rule had no area test.** Folded: all replaced, and the picker refuses an area ratio outside the snap's tolerance.
- **G6. Two failures had no instruction** (the recovery saying FAIL; a fourth station moving in the frame comparison). Folded: each stops the phase.
- **G7. `wet_station_snap()` does not return its candidates.** Folded: the measurement reads them with `rg_sql_snap` at the snap's defaults; `stream_of()`'s file is named.
- **G8. The cited record did not say how the data directories were linked.** Folded: "Where it runs" lists each link and says a rerun adds keyed files and overwrites none.
- **G9. The placed branch omitted four edits, and `findings.md` said 28 of 32 placed.** Probed: 27. Folded: the test literal, the research sentence, `CLAUDE.md`'s paragraph, the script's header and comment; the count corrected.
- **G10. "Settled by the material" had no criterion.** Folded: text naming the reach, or a figure one candidate fits; a watershed-scale map settles nothing. Decision 4 (a) carries it.
- **G11. The plan never said which issues the pull request ends in each branch.** Folded into Phase 5.
- **G12. "#325's pull request" is PR #337.** Folded.
- **G13. The picker had no test in Phase 1.** Folded: `own_line_pick()` and its test come before the script.

## Ordering

- **O1. The frame-change branch ran the amendment before the logger's placement.** Folded: Phase 4 follows Phases 2 and 3.
- **O2. Decision 1 is answered before Phase 1 measures.** Folded: (b) and (c) stop and ask if a verdict of either pool changes in the measurement, as (a) stops on decision 2's bar.
- **O3. The upstream means must be reachable before a placement or frame commit.** Folded: the two polygons known to be missing are cut first in Phase 1, with what happens if the full run cannot be reached.
- **O4. The amendment's text should be reviewed before `rule_commit` is set.** Folded.
- **O5. Under 1 (b) the measurement script would be edited after it can no longer run.** Folded: the frame script takes the picker from the measurement script, which stays as run and refuses another frame.
- **O6. A test is red between two commits.** Folded: named as expected, in both branches where it happens.

## Assumptions

- **A1. Decision 2 (a)'s bar read two ways** ("the printed digit" and "0.05"). Folded: a statistic that prints differently from its committed report, one decimal for the gauges and two for the loggers, or a verdict whose words change.
- **A2. Phase 1 was known to need polygon 7712431.** Folded with O3; 08MH141 and 08NM050 are measured without it.
- **A3. The gauge path's glue has to be restated.** Folded: the plan says that is why the reproduction exists.
- **A4. Names other code takes from the frame script must stay.** Folded: listed in the frame-change branch.
- **A5. The frame rerun needs the pinned HYDAT file and the water balance's stations file.** Folded into "Where it runs".
- **A6. "Scores are expected to move below the printed digit" had no measurement behind it.** Folded: the sentence is gone; decision 1 says where the polygon changes and that Phase 1 measures it.
- **A7. A possible word cap on `research/station_temperature_fill.md`.** Probed: 3,886 words now, 3,817 recorded as its cap by move 38. Folded as a constraint on what the phases add.

## Scope

- **S1. Decision 1 narrowed "the polygon of the stream they sit on" without telling the owner.** Folded: the decision's text says none of the three has a usable polygon of its own, and #351's body is rewritten to say how "its own reach" was read.
- **S2. The segment number is not inert.** Probed: PR #337 reads modelled daily flow at the frame's `linear_feature_id` and keys on the frame key; 08KH006's segment is off the main-flow tree. An owner's fork, written into decision 1: (a) leaves a side channel's or a tributary's flow under those reads and files it against the snap; (b) and (c) stale PR #337's reports.
- **S3. Decision 5 was a consequence, not a fork.** Folded: the amendment is stated in decision 1 (b), (c) and in decision 4's question, and the fifth decision is gone. Decision 3 stays, conditional, because #353's gate lists it.
- **S4. Decision 4 omitted the lake line, and its option (b) rested on B1.** An owner's fork, rewritten: the four candidates with the lake line among them, and "by its name" said to mean the segment above the lake.
- **S5. #348's third box decided as mechanism.** Checked and kept: it changes no stored data and follows the move's split rule.

## Acceptance

- **C1. The planted 1 % shift might not move a printed mean over 209 stations.** Folded: judged on the planted gauge's own row and the unrounded statistic.
- **C2. No test holds the rule file to its commit.** Probed: none under `tests/testthat/`. Folded: a deliberate break in a copy of the tree.
- **C3. The frame comparison exits 1 by design when gauges move.** Probed (`scripts/temp_baseline_frame_compare.R:52`). Folded: the plan says what to read in its output.
- **C4. "Nothing staled under 1 (a)" was false once the logger is placed.** Folded: the proof is scoped to the gauges.
- **C5. The series report changes in four places.** Folded.
- **C6. Decision 4's text held the form that ends an issue by keyword.** Folded: the decisions and Phase 5 say "ends" and "named as done"; "Owed at the end" held none.

## Checked and found right

Phase 1 through the existing functions (they take in-memory frames and check no key); a new script breaks no test and owes the alignment check nothing; under decision 1 (a) with the logger unplaced nothing reruns; the amendment's commit mechanism (`held_md5()` allows an amended file at a later commit); the three gauges' segments, polygons and areas; the catchment tree's rebuild already owed; the recovery's 19 minutes; the transfer's -48.0 and -47.5 against 50; NHG_01FW014's 301 kept days, so once placed it meets "too little record to fit".

## Files the plan names

```
scripts/temp_baseline_own_line.R
tests/testthat/test-temp_baseline_own_line.R
data/checks/temp_baseline_own_line.txt
scripts/temp_baseline_traits.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_rule.R
scripts/temp_baseline_recover.R
scripts/temp_baseline.R
scripts/temp_baseline_frame_compare.R
scripts/temp_baseline_loggers_rule.R
scripts/temp_baseline_loggers.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_loggers.R
scripts/temp_fill_validate.R
scripts/pcic_routed_lib.R
scripts/station_sources_lib.R
scripts/station_regulation_rule.R
scripts/station_regulation_lib.R
scripts/wb_cv_lib.R
scripts/segment_traits.R
scripts/segment_traits_lib.R
scripts/temperature_bayesian_alignment_check.R
scripts/channel_temp_rule.R
R/wet_station_snap.R
R/wet_cv_folds.R
R/wet_segment_monthly.R
tests/testthat/test-temp_baseline_lib.R
tests/testthat/test-temp_baseline_loggers_lib.R
tests/testthat/test-temp_baseline_loggers_rule.R
tests/testthat/test-segment_traits_lib.R
tests/testthat/test-vignette_data.R
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline_recover.txt
data/checks/temp_baseline.txt
data/checks/temp_baseline_loggers.txt
data/checks/temp_loggers_nhg_15053907.txt
data/checks/segment_traits_768876badf.txt
data/checks/channel_temp_compare.txt
inst/extdata/temp_loggers/nhg_15053907_placement.csv
inst/extdata/temp_loggers/ubr_20261204_placement.csv
inst/vignette-data/temperature_values.rds
data-raw/temperature_vignette_data.R
vignettes/articles/segment-temperature.Rmd
research/station_temperature_fill.md
research/station_water_temperature.md
research/catchment_traits_segments.md
research/temperature_bayesian_alignment.md
research/pcic_channel_scale.md
research/water_balance_method.md
planning/backlog.md
CLAUDE.md
NEWS.md
```
