## Checklist read

- code-check-python.md: in full (no Python in this diff).
- code-check.md: the prose of all 14 H3s under "Mechanisms", table rows skipped. The other H3s not read.
- code-check-r.md: "Postgres row order is never fixed unless the query fixes it, …" (to 9,000 characters); the opening lines only of "A database driver's value is not a base R type — and it fails twice", "`match()` treats NA as a matchable VALUE, …", "A library call that dispatches on a global option is not a pure function", "`vapply(..., USE.NAMES = FALSE)` …", "Rscript reads a script as it runs, …", "A `skip_if_not()` skips only its own `test_that()` block", "`on.exit()` at a script's top level never fires". The rest not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, …" in full; the opening lines only of "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "A name is not a key: …", "A point on a polygon edge …", "FWA `upstream_route_measure` misses the next segment's start". The rest not read.
- code-check-shell.md: none read (no shell in this diff).

index, diff and changed files read from file (the index by search, its headings also being in CLAUDE.md; the diff byte-identical to `git diff origin/main...HEAD`; the script, its test, its report and the planning files read whole in the worktree at 1da2e68b, the other changed files at their changed lines).

## Findings

- **[severity: bug]** NEWS.md:3 (claim 3) and research/station_temperature_fill.md:116 (claim 12) — "Modelled flow read at their segments is not the river's" is false for one of the two flows wet publishes there. (The NEWS half is round 3's fix, which took the research file's wording.) wet publishes two modelled flows on every segment. `pcic_routed`, which is the default (`pick`) at all three, is not the river's. `wet_balance` is: it reaches a segment through `fwa_streams_watersheds_lut`, so a segment off its watershed's own line gets the river's polygon's balance, the same reason its traits are the river's. `R/wet_source_pick.R` says so in its header. Mean annual flow in the locally loaded segment table (month 0; the 2026-10-24 build, whose routed values are the report's), snapped segment against the river's own, m³/s:

  | gauge | `pcic_routed` (pick) | `wet_balance` |
  |---|---|---|
  | 08KH006 | 0.28, 221.4 | 192.03, 192.17 |
  | 08MH141 | 0.99, 8.93 | 6.01, 6.06 |
  | 08NM050 | 0.007, 20.99 | 17.56, 17.59 |

  The script reads only the rows where `pick` is true, so its report measured the first column alone, and its table names the source. The mechanism is the one of the earlier seven: the sentence dropped the name of the set measured. It matters because a reader would set the balance aside at these gauges, where it is the usable flow. Wording that holds for all three gauges against that table: "The flow published by default at their segments (`pick`, routed PCIC) is not the river's (#361)."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing found in the script's or the test's behaviour, and no security issue: no host, path or credential of ours in the diff (the script's connection defaults are the sibling scripts' own). This is the only claim of the 37 that fails, at its two places.

## Round 3's fixes, commit 1da2e68b

| fix | verdict |
|---|---|
| NEWS and the fill's research file: the sentence on how far the scores move cut | nothing false introduced; "no verdict changes" holds by the report's verdict texts in both pools |
| NEWS: "is the side channel's, not the river's" became "is not the river's" | repairs 08NM050, but too wide by source (the finding) |
| NEWS: the logger sentence cut to "stays unplaced (#348)" | holds |
| the tributary at 938.5 m and the river at 928.5 m | holds: 938.532 and 928.5 |
| findings.md, the arrangement table | holds: largest gauge-pool shift 0.0189; 1.21 to 1.18 is round 3's own probe, the 1.21 being in `temp_baseline.txt`; the 1.18 not recomputed here |

One note, not a finding: with that sentence gone, neither text says that the owner's bar was crossed (three logger-pool statistics print 0.01 to 0.02 °C-days differently). Both say only that no verdict changes, which is true, and the research file links the report that says "moved".

## Claims walked (37 of 37)

"Report" is `data/checks/temp_baseline_own_line.txt`. "Probe" is a read-only query of the local fwapg or a read of the frame, made in this round.

| # | source | verdict |
|---|---|---|
| 1 | heading | holds |
| 2 | Report, "Where they sit" and traits (24 rows, largest 0.0077 of a standard deviation), verdict texts. Probe over all 209 gauges: the only ones on edge type 1100 or 1450 are these three, so "the three gauges" is exact by edge type too. "The baseline stands" is the owner's decision | holds |
| 3 | Report, flow (pick only); probe of both sources | **WIDE** (the finding): true of routed PCIC, false of the balance |
| 4 | no placement file in the diff; the placement table still has 27 of 32 placed | holds |
| 5 | the script refuses any other frame; no other script, test or package file names it (searched); report's arrangements | holds |
| 6 | `temp_baseline.txt`: 293.9 and 298.0; 97.5; 412.8 and 414.1. Against main: the same three numbers, nothing lost | holds |
| 7 | `temp_baseline.txt`, the definition of `gsdd_mae`; 209 stations | holds |
| 8 | a gap of 196 to 201 against a band of 100; against main only "a per-reach estimate from" is gone | holds |
| 9 | Report: 206 on their own line, 3 off | holds |
| 10 | Report and probe: edge types 1100, 1100, 1450; 12.26 m | holds |
| 11 | Report, candidates (area ratios 1.001, 0.9961, 0.9989, each the closest to 1) and traits; verdict texts | holds |
| 12 | Lake outlets: report `lake TRUE`; 407.5 at 32 and 93.49 give 397.98 at 33. Flow: as claim 3 | first half holds; flow **WIDE** (the finding) |
| 13 | claim 7's definition, thirty lines up in the same section; the RMSE half is unchanged | holds |
| 14 | `temp_baseline.txt`, "Baseline: regression" | holds |
| 15 | 118.9, 116.2, 104.6, 94.4; 298.0 against 319.7. The four margins dropped from the sentence can be read off the table above it | holds |
| 16 | 196.4 (201 %), 200.5 (206 %) | holds |
| 17 | `temp_baseline_recover.txt`: 1600 parameter sets. "Network-shared" stands for "shared between flow-connected stations" | holds |
| 18 | same report, nine z values from -4.13 to -8.55, all three pools passing as leaky; the dropped "half-broken pool" is the parenthesis's one-sided pools | holds |
| 19 | main's sentence less a clause; #223 not read (no web) | holds |
| 20 | Probe: of 209 gauges four are on order 1 or 2, 08LE108 (East Canoe Creek, order 2) and the three off-line river gauges; of 44 placed logger sites the lowest order is 3 | holds |
| 21 | Probe: 329.4, 539.1, 798.7 m; 51.30 and 118.28 km²; no name on the tributary, whose mouth is in Nadina Lake; the 539 m line is edge type 1200 | holds |
| 22 | Package unzipped: the sheet and `Site_Metadata.txt` give the name, the point and 934 m; the read-me has no mention; the data file holds readings and flags only. Map, 1742 x 1255, shows the whole watershed: 150 km is 473 pixels, so a marker of about 17 is about 5 km. The record page by `holder_fetch.tsv` (2026-12-19) and rounds 1 and 2, not re-read | holds |
| 23 | Probe: 938.532 and 928.5; differences of 4.5 and 5.5 m from 934 | holds |
| 24 | a statement of what would settle it | holds |
| 25 | `segment_traits_768876badf.txt`: 209 kept, `other_line` 3; report, traits | holds |
| 26 | script and report | holds |
| 27 | the script writes its report and `data/temp_baseline/own_line/` only; searched for its name | holds |
| 28 | the first check after the frame is read | holds |
| 29 | `routed_own_line_sql` and the enumeration in the script; probe: each of the three is in a polygon of the river's line | holds |
| 30 | `wet_station_snap()`'s order (area, distance, id); report, candidates | holds |
| 31 | `own_line_pick()`, and `near` taken within the snap's tolerance | holds |
| 32 | `gauge_pool()`, `tbl_frame()`, `tbl_score()`, `arr` | holds |
| 33 | the loop over `base` before any other arrangement is scored, and the 1e-12 check against the stored scores | holds (the rule's statistics, as claim 34 defines them) |
| 34 | `moved()`, `own_line_digits`; `task_plan.md`, the bar | holds |
| 35 | the `plant` branch; `own_line_plant.log`: 176.7575 to 175.9429, PLANT SEEN, and it quits before the report. "The unrounded statistics" is the accepted loose phrasing | holds |
| 36 | the script's inputs: cached logger inputs or a stop, HYDAT, `wet_catalog()`, `upstream_read()` | holds |
| 37 | the report in `own_line_run1.log` and in `own_line_run2.log`, each compared byte for byte with the committed file | holds |

The list leaves out NEWS's opening sentence, "No function changed": no file under `R/` is in the diff, so it holds.

### planning/active/findings.md, numbers

All match their sources except that three were not recomputed, as they are round 3's or round 1's probes or need the web: 1.21 to 1.18, 278 to 279 (my arithmetic from the rounded report gives 279.25, consistent), and the record page's row.

| numbers | source | verdict |
|---|---|---|
| the probe table's segments, edge types, orders, areas, ratios, years | report, frame | hold |
| the three polygons' other segments (701621541, 701621414, 701621255; 707355666; none) and 702643420 with no lookup row | probe | hold |
| 4 polygons, 1.28 km² | report | hold |
| 14 rows at the logger's point, one of them named | probe: 14 streams within 1,000 m, one named | hold |
| 27 of 32, 17 of 18 | placement tables | hold |
| 286 watersheds in the cut | `cut.log` | hold |
| 958, 938.5, 928.5, 928.5 m | probe | hold |
| one site placed otherwise with 20 candidates | `logger_candidates.log` | hold |
| +0.017, +0.018, +0.002; +1.86, +1.89, +1.40, +1.98, +4.89; 206 and 869 | report | hold |
| 0.1 to 2.5 °C-days | report: 0.14 to 2.47 | hold |
| 0.28, 221, 240; 0.99, 8.9, 6.6; 0.007, 21.0, 16.8 | report | hold (the default source's) |
| ratios 1.005, 0.998, 0.996, 0.999 | report | hold |
| the plant, and 3 failures with the own-line test dropped | the two logs | hold |
