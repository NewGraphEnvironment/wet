# Plan review of #365's sweep (2026-12-21)

Blockers raised: 1
Owner forks: 1

Plan agent, run synchronously at the park (spawned 2026-12-21T15:30Z). Each finding was probed before it was folded or declined.

## Findings and verdicts

- **B1 (Blocker), move 23's wait was lifted after the pass read it.** Probed: the fwapg fork's network check closed at 2026-12-21T15:18:48Z. Folded: move 23's row reads `open` (it still waits on move 45), batch 25's prose says the check closed, and the `**Verified:**` line records it.
- **G1, batch 59 stales the published trees' build checks.** Probed: `R/wet_catalog.R` is in `trait_code_files` (`scripts/segment_traits_lib.R:209`) and `air_code_files` (`scripts/air_publish_lib.R:30`); `R/wet_segment_traits.R` in `trait_code_files`. Folded into batch 59's prose and gate.
- **G2, batch 56's list of snap callers was short, and `scripts/station_snap_sweep.R` already measures the snap.** Folded: the prose names every caller by group, and the measurement uses `scripts/station_snap_sweep.R` taught to compare two versions of the snap, or a new script if that cannot be done (decided in the plan: mechanism).
- **G3, batch 56's Touches lacked files its prose edits.** Folded: `research/station_snap.md`, `scripts/station_regulation_lib.R` (its comment's line reference), `research/station_sources.md`, and, only where the gate reaches them, `scripts/wb_stations.R`, `data/checks/stations_wb_20260717.txt`, `scripts/temp_baseline_traits.R`, `data/checks/temp_baseline_frame.txt`. The registered regulation rule file is left out: its copy of the picker stays as registered.
- **G4, #364's lookup also reaches the snap.** Probed: `R/wet_station_snap.R:64-66` takes each candidate's area through `fwa_streams_watersheds_lut`. Folded: batch 60 counts accepted snaps too.
- **G5, batch 60's Touches incomplete.** Folded: `tests/testthat/test-segment_traits_lib.R`, `data/checks/segment_output_20260717.txt`, `CLAUDE.md`, and the air tree's build report (named in words: its file name reads as a project slug to the public-text scan). `scripts/temp_baseline_traits.R` is not added there: a frame change is move 45's order, below.
- **O1 (Ordering), batch 60 can change the baseline frame move 45 scores on.** Probed: `trait_check_frame()` (`scripts/segment_traits_lib.R:241`). Folded: move 45 waits on move 47.
- **O2, batch 59 rekeys the donor cache.** Folded as a sentence in batch 59 (the cache is built again if move 47 lands after move 44's donor rerun); batch 53's text is left alone.
- **O3 (the owner fork the review counted), two rules for one lookup problem at two gates.** Folded as sequencing, not put to the owner: move 44 waits on move 47, so batch 56's snap rule is set with batch 60's count in hand. Each rule stays its own batch's gate.
- **A1, the #364 measurement agrees with the code; name the issue's four segments and correct #364.** Folded: batch 60 names the five high segments and the candidates for the issue's four, says the own-line test passes them as `own`, adds routed `runoff_mm` and `pick` to the discharge reader, and Phase 2 edits #364's body with the measurement.
- **A2, batch 56 re-asked the frame question move 46 answered.** Probed: move 46's archive, decision 5 (the owner, 2026-12-20: leave the three gauges). Folded: the gate quotes it.
- **AC1, gates in builder terms.** Folded: each gate says what changes and whether it can be undone.
- **AC2, the #341 edit's anchor was ambiguous.** Folded: anchored on "computed for another stream with nothing saying so".
- Public wording: clean.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
R/wet_station_snap.R
R/wet_catalog.R
R/wet_segment_traits.R
scripts/segment_traits_lib.R
scripts/segment_output.R
scripts/station_snap_sweep.R
scripts/station_regulation_lib.R
scripts/temp_baseline_own_line.R
scripts/air_publish_lib.R
