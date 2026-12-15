# Code check, round 3 (#326)

## Checklist read
- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped), with "A proxy is not the property" and "A guard's scope, escape hatches, and remedies" (its compression and terminate-by-enumeration paragraphs) read closely. Of `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read: no heading names a tool, shape or pattern this diff uses (about 30 headings not read).
- code-check-r.md: read "Moving prose into a code chunk hides it from tools that scan the document", "Numeric routines that err at their edge, and `round()`", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it", "A `data-raw/` script must load the source tree, not the installed package". About 150 headings not read.
- code-check-shell.md: no heading read; the diff has no shell code (about 110 headings not read).
- code-check-spatial.md: no heading read; the diff touches no spatial code (about 120 headings not read).

What was checked, beyond reading:
- Each logger series' placed sites against the Freshwater Atlas stream order of the segment they are placed on (`inst/extdata/temp_loggers/{nhg_15053907,ubr_20261204}_placement.csv`, `linear_feature_id` joined to `whse_basemapping.fwa_stream_networks_sp.stream_order` on the local fwapg). Of 45 placed sites, 2 sit on order 1 or 2: Nechako (28 placed) orders 1:2, 3:1, 4:3, 5:4, 6:11, 7:3, 8:4; upper Bulkley (17 placed) orders 3:2, 4:2, 5:8, 6:4, 8:1. By site name, 7 Nechako sites are on the Nechako River and 4 upper Bulkley sites on the Bulkley River. The article's federal stations in the basin: 1 of 11 on order 1 or 2 (`v$stations$stream_order`).
- Body prose recounted with the `wordcount` chunk's own steps: 1,348, under 1,350.
- The air, catchment and discharge manifests answer 200 anonymously today.
- `#219`, `#223`, `#215`, `#253` open; `#269` closed.

## Findings

- **[bug]** vignettes/articles/segment-temperature.Rmd:573-574 — "Most reaches are small streams and few gauges sit on one, as in the basin above, so the gauges say least about them. The small-stream loggers are a second pool to test on." The article defines small as stream order 1 or 2 (its guard at line 233-237, `share_small`, `on_small`). On that definition the loggers do not fill the gap the sentence names: 2 of the 45 placed logger sites sit on order 1 or 2 (4 %), fewer in share than the basin's federal gauges (1 of 11, 9 %), and the median placed site is on an order-6 stream, 11 of them on the Nechako and Bulkley rivers themselves. "Small-stream loggers" is the series' name in the repo and the issues, not a measured property; read beside "the gauges say least about [small streams]", the sentence tells the reader the loggers answer that, and the placement files say they do not. No guard holds the logger half of the bullet. The map sentence at 327-328 ("`wet` also reads small-stream temperature loggers ...; they are a second set of records to test against") carries the same label but makes no claim about where they sit, so it holds as a name; this bullet is the one that turns the label into a claim. A fix that keeps the owner's point: say the loggers are a second pool, mostly on mid-sized streams and rivers, or drop "small-stream" here and say what they add (other sites, seasonal records), and hold the share of placed loggers on order 1–2 in the chunk. The upstream premise is the issues': #269's and #253's bodies say the logger sites are "the kind of stream most reaches with no station are", and #215's says the pool scores "small streams as well as rivers"; this goes to the owner.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** research/temperature_network_model.md:52 — "What the holdout cannot say: its stations are year-round gauges, mostly on rivers, so skill on small streams is untested until logger records are in (#215)." The branch changed the daily-observations row (line 19) to say the loggers are in and re-dated the header for it, so this line now says something is pending that the same file says has landed, and it carries the premise of the finding above: the logger records being in does not make skill on order 1–2 streams testable, since 2 of 45 placed sites are there. A copy of the changed fact the branch did not revise.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (enumerate every copy of a changed fact)

- **[fragile]** research/temperature_network_model.md:13-27 ("What we can bring", "Each input as a file, with its columns") — the article and the chain now draw discharge at every reach as an input to the network model, and the network bullet cites the Nechako model's use of it, but the research file's inventory of inputs has no discharge row (`wet_segment_daily()`: `linear_feature_id`, `doy`, `q_m3s`, `source`, the 1981–2010 day-of-year mean). The branch edited this table and its header, so the file that is the durable record of what the model can start from now lists one input fewer than the article. Absent rather than wrong; it matters because CLAUDE.md's paragraph says "every input to the network model is in place, discharge at every reach among them" and a later session reading the research file would not find it.
  - **Rule:** none

## Mechanism

All six earlier findings and the three above share one assumption: a sentence recording that a piece changed was written from the summary of the change (the issue body, the owner's approved text, the series' name) rather than from the artifact the sentence is about. "Above it" came from where the boxes used to be, not the CSV's coordinates; "are tested" and "every piece but the network model" came from "the baseline is done", not from which rows of the report and which states of the CSV exist; "daily discharge" came from the issue's phrase, not `wet_segment_daily()`'s definition; "small-stream loggers ... a second pool" for small streams came from the series' label, not from where the placement files put the sites. In each case a label or summary stands in for a definition the repo holds (code-check.md "A proxy is not the property"; the compression paragraph of "A guard's scope, escape hatches, and remedies": a sentence that gained a tense, a quantifier or a scope from a summary is unsupported until the source is read).

Where it reaches: every sentence that names a piece's state (in place, tested, built, open), every sentence that names a dataset by a label (small-stream, daily, every reach), every positional or relational claim about the diagram, and every copy of those in CLAUDE.md, `research/temperature_network_model.md`, the data script's header, `planning/active/task_plan.md` and the issue bodies (#326, #253, #215, #269).

## Enumeration

Every sentence the branch wrote or changed, and each copy elsewhere of a fact it changed. Line numbers at 7e418a97.

| # | where | claim | verdict |
|---|---|---|---|
| A1 | Rmd:157-158 | `wet` gives water temperature at a few hundred stations; the article is about getting it to every reach | holds: the archive's Parameter 5 holds 306 stations (CLAUDE.md, Data Sources); guard Rmd:113 holds the validated stations at 200–500 |
| A2 | Rmd:158 | it shows where the work starts, what it aims for, how it will be tested | holds: the network model is untested (#223 open) |
| A3 | Rmd:159-161 | GSDD can be computed at a few hundred stations | holds: guard Rmd:113 |
| A4 | Rmd:233 | chunk comment: few gauges sit on a small stream | holds: guard Rmd:237, 1 of 11 on order ≤2 |
| A5 | Rmd:327 | `wet` reads small-stream temperature loggers in the upper Bulkley and the Nechako | holds as the series' name (`wet_logger_versions`, R/wet_logger_daily.R:29; 16 of 18 upper Bulkley sites in BULK, one on the Morice); see F1 for the label as a property |
| A6 | Rmd:327-328 | a second set of records to test against, not drawn on this map | holds: a purpose (#253 open); `map$stations` holds federal stations only |
| A7 | Rmd:407-410 | caption: in place (green), what a network model would add (blue), a process model (purple), dashed | holds: CSV states, guard Rmd:386-387 |
| A8 | Rmd:412-415 | alt: the baseline, network, air temperature and discharge at every reach feed the model | holds: edges CSV, guard Rmd:384 |
| A9 | Rmd:442-443 | `wet_segment_traits()` gives traits for every reach | holds: R/wet_segment_traits.R:1-30 (every segment, `trait_status` flags gaps); manifest 200 |
| A10 | Rmd:443-444 | `wet_air_daily()` gives daily air temperature at every reach | holds: R/wet_air_daily.R (every segment's cell, days from 1950); manifest 200 |
| A11 | Rmd:450-451 | the model can draw on everything that feeds it: network, stations and fills, traits, air and discharge at every reach, the baseline | holds: edges CSV (direct feeds; the rest through the baseline arrow "all of the above") |
| A12 | Rmd:454-456 | weekly network models fitted for the Nechako and Skeena; this work follows them; method and time step open | holds: both report extracts model weekly change |
| A13 | Rmd:456-458 | the Nechako model scaled each week's change by discharge relative to its average, from PCIC's modelled runoff | holds: fish-passage-22b extract lines 44-50, 57-61, 126-136 (ΔW divided by θ^a4, θ = d / site mean; baseflow plus surface runoff) |
| A14 | Rmd:458-459 | the Skeena model left discharge out because that runoff does not cover the Skeena | holds: skeena-stream-temp-25 extract lines 56-59 |
| A15 | Rmd:460-461 | `wet_segment_daily()` gives the mean discharge on each day of the year at every reach | holds: R/wet_segment_daily.R (doy 1–365, 1981–2010 normal, every segment) |
| A16 | Rmd:461 | whether flow adds to air temperature here is open | holds: no model fitted |
| A17 | Rmd:499-500 | chunk comment: each the mean over stations of a station's MAE in a season's GSDD, rounded to 5 | holds: data/checks/temp_baseline.txt:9 |
| A18 | Rmd:506-508 | chunk comment: "from catchment traits" is the rule's pick, the better of the two; each figure holds leak-free; every station scored | holds: report "Baseline: regression", 293.9 < 308.2, leak-free 298.0 and 414.1, left out 0 |
| A19 | Rmd:531-534 | the baseline's two are tested at stations with a complete season, on daily temperature and GSDD; a third goes through the same test | holds: report line 5 (889 complete station-years), `rmse` column; #223 open |
| A20 | Rmd:566 | heading "What is still uncertain?" | holds |
| A21 | Rmd:568-569 | own fit misses a season's GSDD by about 100 on average | holds: benchmark 97.5 |
| A22 | Rmd:569-571 | from traits about 295, with the average settings about 415, at 209 stations | holds: 293.9, 412.8, stations 209 (wording "hiding each in turn" accepted) |
| A23 | Rmd:572 | where the network lands between those is what the test measures | holds: #223 open |
| A24 | Rmd:573-574 | most reaches are small, few gauges sit on one, so the gauges say least about them | holds: guard Rmd:237 |
| A25 | Rmd:574 | the small-stream loggers are a second pool to test on (for small streams) | **wrong: F1**, 2 of 45 placed loggers on order ≤2 |
| A26 | Rmd:676 | cap 1,350, 1,200 when first written | holds: recount 1,348 |
| C1 | CLAUDE.md:81 | opens by saying `wet` gives temperature at a few hundred stations and is about every reach | holds: A1 |
| C2 | CLAUDE.md:81 | no checklist and no PCIC scores | holds: no PCIC value read by the article |
| C3 | CLAUDE.md:81 | since #326 every input to the network model is in place, discharge among them | holds: `model`'s feeds `air_reach`, `baseline`, `discharge`, `network` all `in_place` |
| C4 | CLAUDE.md:81 | the baseline's errors (own, traits, population mean, rounded to 5) read from its report into the bundle | holds: data-raw/temperature_vignette_data.R:390-405, Rmd:509-512 |
| C5 | CLAUDE.md:81 | revised when #223 and #219 have run | holds: both open |
| C6 | CLAUDE.md:81 | reads the baseline's scores from data/checks/temp_baseline.txt (`baseline`) | holds |
| C7 | CLAUDE.md:81 | word cap 1,350 (1,200 until #326) | holds: Rmd:676 |
| C8 | CLAUDE.md:81 | prose compares models with station records, never "scores" one against another | holds: "score" appears only in a chunk comment (Rmd:508) |
| D1 | data-raw/temperature_vignette_data.R:29-31 | `baseline`: stations, the rule's pick, each run's GSDD MAE | holds (also carries `left_out` and `report`) |
| D2 | data-raw/temperature_vignette_data.R:76-77 | inputs include data/checks/temp_baseline.txt; `vd_commit()` refuses an uncommitted `data/checks/` | holds: scripts/vignette_data_lib.R:20 |
| R1 | research/temperature_network_model.md:3 | daily observations row verified 2026-12-15 | holds |
| R2 | research/temperature_network_model.md:19 | `wet_temp_daily()` columns; in place for gauges and the Nechako and upper Bulkley loggers (#215, #269) | holds: R/wet_temp_daily.R:90-97 (`source` `"nhg"`, `"ubr"`); the label "small-stream" as above |
| R3 | research/temperature_network_model.md:52 | skill on small streams untested until logger records are in | **wrong: F2**, stale against R2 and against the placements |
| R4 | research/temperature_network_model.md:13-27 | each input as a file | **missing: F3**, no discharge row |
| R5 | research/temperature_network_model.md:69 | most reaches are small streams with no station on them | holds |
| R6 | research/station_temperature_fill.md:169,171 | no logger series held out; no small-stream loggers in the holdout | holds: #253 open |
| P1 | planning/active/findings.md | Nechako discharge from PCIC baseflow and runoff (ACCESS1-0 rcp85, 2019-2021); Skeena left it out | holds: extracts as A13, A14 |
| P2 | planning/active/findings.md | 97.5, 293.9 (298.0), 412.8 (414.1), 209, none left out; rounded 100, 295, 415 | holds: report lines 5, 12-17 |
| P3 | planning/active/task_plan.md:3 | "daily discharge at every segment landed" | wrong as round 2's finding (a day-of-year normal), but it quotes the issue's frame; for the issue-body reconcile at merge, with #326's "daily discharge at the gauges and at every segment" |
| X1 | README.md:46 | the steps from stations to every reach are not all built yet | holds: the network model is not |
| X2 | inst/cartography/wet_temperature.csv | `building` class removed | holds: no reference left in R/, tests/, vignettes/, inst/, data-raw/, scripts/ (round 1) |

## Notes (not findings)
- The chain marks the baseline box "a station's model predicted where there is no station" `in_place`. The method is built and scored at held-out stations (`scripts/temp_baseline_lib.R`, data/checks/temp_baseline.txt), and the arrow to the network model carries "the baseline's result"; no prediction at reaches is produced or exported. Owner-approved state; noted so the reply can say it was seen.

index, diff and changed files read from file
