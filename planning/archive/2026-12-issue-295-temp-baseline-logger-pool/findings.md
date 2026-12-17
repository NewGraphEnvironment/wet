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

## Two Nechako sites on the wrong stream (2026-12-17, review round 3, probed)

Of the 4 sites placed by the "nearest" leg, two are on order 1 trickles beside the stream they are named for: NHG_01FW006 on segment 701179145 (0.25 km², 15.1 m) where 701178968 (order 5, 128.3 km², watershed 10366167) runs 24.2 m away, and NHG_01FW014 on 701170735 (0.06 km², 78.3 m) where 701170730 (order 5, 51.3 km², watershed 10133107) runs 329.4 m away. The other two (NHG_01FW007, 195 km²; NHG_01NE002, 42 km²) are right. They are also the only two placed sites on order 1 or 2, so no logger site is on a small stream by the article's definition. **Corrected by review round 4:** the Nadina River above the lake is named on the atlas (blue line 356363472, 118 km² where it enters the lake, 799 m from the point), and 701170730 is another stream, an unnamed tributary with its own mouth, so the point does not settle NHG_01FW014's stream and it is left unplaced. The snap read only the 5 nearest streams, and the river is the 8th. All 44 sites then placed were listed against their names, stream orders, areas and the largest stream within 300 m: each is on its named stream, or the only sizeable one at its point. The full province run holds both larger watersheds, wholly inside BC and on the grids. The holder's metadata gives coordinates to 4 decimals and no drainage area.

## The logger pool's scores (2026-12-17, `data/checks/temp_baseline_loggers.txt`, rule 20845f71, logger key 945071b640, f2191e5704 since review round 5 with the same data and scores)

- 44 of 50 sites placed, 28 kept with 62 truth station-years (19 Nechako, 9 Upper Bulkley), all 28 scored, none left out. Dropped: 6 unplaced, 2 beside 08EE003 and 08EE013, 14 with no truth year. The earlier count of "at least 16 sites with a truth year" came from a table cut short; it is 30 before the distance test.
- Baseline (regression): 245.9 blocked and 250.4 leak-free, against 293.9 and 298.0 at the gauges. Own parameters 90.3 against 97.5. Population mean 327.9 and 333.5; donor 245.1 and 245.0.
- Outcome 1: on the logger pool both trait candidates displace the mean (regression by 82.0 and 83.1, donor by 82.8 and 88.5); read on the loggers alone the rule would name the donor; not close (gap 154.8 and 154.8). The baseline stays the gauge pool's regression.
- Outcome 2: the transfer difference is -48.0 blocked and -47.5 leak-free, within 50 in both, so the gauge score **holds** at sites outside the gauge network. It holds narrowly and on the good side: the loggers are scored better than the gauges, not worse. The 90 % bootstrap interval is -88.2 to -8.0 and -90.3 to -5.7, so the registered margin is inside the interval: another draw of sites could fall outside 50.
- By size: the regression misses by 278.6 (blocked) at the smallest third (16 to 128 km2), 217.7 in the middle and 241.8 at the largest. At the 6 sites on order 3 or 4 it is 192.1. The thirds do not rank by size leak-free (264.8, 216.0, 268.5). No site is on order 1 or 2, so small streams stay untested.
- 17 of the 28 sites have a nearest frame gauge neither upstream nor downstream of them, nor on their watershed; 1 site (Nechako at Miworth) has no gauge in its fold. The sites are in two basins, and several are on one river (three on the Nechako), so they are not 28 independent tests.
- Identity checks passed: the two sites on 08EE013's and 08EE003's segments remake those gauges' frame rows exactly, and every gauge passed through the logger path gets its stored prediction.

Held to another path, none of it through the logger lib (2026-12-17):

- UBR_FOXYCR's benchmark error, from `wet_temp_fill(screen = FALSE)`'s own parameters and the recursion written out by hand: 76.5 °C-days over 2020 to 2024, the report's 76.5.
- NHG_01NE004's leak-free training set, from fwapg's `FWA_Upstream` in both directions: 11 related gauges, the report's 11, and the mean of the remaining gauges' parameters equal to the stored prediction at every digit printed.
- The transfer difference, from the two tracked reports' tables: -48.03 and -47.56, the report's -48.0 and -47.5 (the tables' second decimal is rounded).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The truth-year count's summary lines were lost to `tail -15` on a 10-minute run | Read the per-site table that survived; enough to settle the 10-site question |
| A scripted edit of `task_plan.md` matched an inline mention of `## Open decisions` and cut decisions 7, 9, 10 and the "Decided in this plan" list | Found by review round 2 before any commit; restored from HEAD and the edit redone on the heading line |
| `system.file()` given several names leaves out the absent one | One call per name in `tbl_series_files()` |
| The Nechako series report halted on a syntax error that is in no version of the script | Its header had been edited while it ran (`Rscript` reads a script as it goes); rerun untouched |
