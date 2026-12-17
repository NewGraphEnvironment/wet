# Findings — Backlog move 38: The temperature baseline on the logger pool (#295)

## Issue context

**If we do it:** the whole-station temperature baseline is scored on the small-stream logger sites as a second pool beside the gauges, the kind of stream most reaches with no station are. **If we never do:** the baseline is known only on year-round gauges, mostly on rivers.

Order: `planning/backlog.md`, move 38. Run `/planning-init <this issue>`: one phase, one PR. Its phases are already written in the member's body under `## Plan`, from move 31's plan gate (2026-12-04): the plan reads them against the code as it then stands. Where that plan says the pull request names move 31, it names this move (38) instead: move 31 has merged. It starts once move 37 has merged, which rescores the gauge pool and makes what both frames compute top-level functions of `scripts/temp_baseline_traits.R`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 38, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 45: the temperature baseline on the logger pool

**Why here:** it scores the logger sites beside the gauges move 37 rescores, under a rule registered before any score in its own rule file, with its own script, lib and report, both logger series scored once (the Nechako and the Upper Bulkley, which move 31 loaded). No phase of it edits a file the recovery's code list names. Split from move 31, so it joins a move other than that one. The Bayesian alignment check reruns on the rows it moves.

**Touches:** a new `scripts/temp_baseline_loggers.R`, a new `scripts/temp_baseline_loggers_lib.R`, a new `scripts/temp_baseline_loggers_rule.R`, a new `tests/testthat/test-temp_baseline_loggers_rule.R`, a new `tests/testthat/test-temp_baseline_loggers_lib.R`, a new `data/checks/temp_baseline_loggers.txt`, `scripts/temperature_bayesian_alignment_check.R`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`, and the alignment check's new dated log under the checks folder

**Decided at the gate:** the plan in the member's body; the logger pool's rule registered before any score (the sites that enter, how a seasonal record is scored, the thresholds drafted at move 31's gate).

| issue | title |
|---|---|
| #253 | Score the whole-station temperature baseline on the small-stream logger pool |



## Measured while planning (2026-12-17, read-only)

- Placed logger sites: 45 (Nechako 28 of 32, Upper Bulkley 17 of 18), on 44 distinct segments (Buck Creek above and below Bessemer Creek share 17107483). Every segment has a `fwa_streams_watersheds_lut` polygon on its own line; edge types 1000 (22), 1250 (21), 1450 (1); stream order 1: 2, 3: 2, 4: 5, 5: 12, 6: 15, 7: 3, 8: 5 (per segment).
- The gauge frame `df0de9be8a` keeps 08EE003 and 08EE013, so the two Upper Bulkley sites beside them (0.02 and 0.42 km in the registry) drop by the 0.5 km test. 08JA023 (Skins Lake Spillway) is dropped from the frame as not snapped; Nadina Lake is 0.498 km from 08JB007, which the frame keeps. Both logger sites there are unplaced.
- Folds of the placed sites by `nearest_hydat`: 08JA 10, 08JB 6, 08JC 6, 08JE 7, 08KE 3 (Nechako); 08EE 17, 08ED 1 (Upper Bulkley). Gauges in those folds: 08JA 1, 08JB 4, 08JC 2, 08JE 1, 08KE none, 08EE 6, 08ED 2.
- Truth years on logger days (`truth_years()` of `scripts/temp_fill_validate.R` on `wet_temp_daily()` of the placed sites, 2002–2025; a count, no score): at least 16 sites hold one (15 after the distance drop), from 1 to 6 each. The run's summary lines were cut by a `tail`; the per-site table's last 16 entries were read. So the 10-site floor of the drafted rule is not at risk on truth years alone.
- `wet_temp_daily()` on the 45 placed sites takes about 10 minutes cold on the machine that holds the validation's pinned caches.
- The gauge code md5 recomputed from the tree is `a67cac25…`, the tracked reports' (the review's probe), and cd 0.6.13 is installed.
- The alignment check requires every `wet_fill_prepare()` call in a scope script to pass `365, 0.1^2` by position as literals or that file's own constants (`scripts/temperature_bayesian_alignment_check.R:464-487`).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The truth-year count's summary lines were lost to `tail -15` on a 10-minute run | Read the per-site table that survived; enough to settle the 10-site question |
