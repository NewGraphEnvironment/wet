# Findings — Backlog move 46: The baseline frame's gauges off their own line, and the Nadina River logger's stream (#353)

## Issue context

**If we do it:** three gauges in the whole-station temperature baseline take their catchment traits from the right polygon, or are known to be fine as they are, and the Nechako logger NHG_01FW014 gets a stream, before the seasonal form and the candidate traits are scored on that frame. **If we never do:** those gauges' traits stay the river's polygon's, unexamined, under every later score, and the logger stays unplaced.

Order: `planning/backlog.md`, move 46. One phase per batch, one PR. It waited on move 38 (#295, PR #349, merged 2026-12-19), whose logger pool rule it amends and whose `checked` placement it extends. Move 45 (#342) waits on this move, since its batches score on the frame and the logger pool.

Batch 58, "the baseline frame's gauges off their own line, and the Nadina River logger's stream": the full text is `planning/backlog.md`, "### 58.", and #353's body. Members:

| issue | title |
|---|---|
| #351 | Three gauges in the temperature baseline frame sit off their watershed's own line |
| #348 | Settle which stream the Nechako logger NHG_01FW014 is in |

#353 carries one comment, the claim notice; #351 and #348 carry none (read 2026-12-19).

## Read before the plan, 2026-12-19 (probes, not the measurement)

From the frame `df0de9be8a` as it stands where the pinned caches are, and fwapg:

| gauge | name | segment | edge type | order | polygon | gauge area, km² | polygon's upstream area, km² | area ratio | truth years |
|---|---|---|---|---|---|---|---|---|---|
| 08KH006 | Quesnel River near Quesnel | 702643498 | 1100 | 1 | 9040036 | 11,560 | 11,570.7 | 1.0009 | 12 |
| 08MH141 | Coquitlam River above Coquitlam Lake | 701621540 | 1100 | 1 | 7814152 | 49.09 | 48.90 | 0.9961 | 1 |
| 08NM050 | Okanagan River at Penticton | 707355669 | 1450 | 2 | 7670600 | 5,956 | 5,949.6 | 0.9989 | 7 |

- How each fails `routed_own_line_sql`: the two edge type 1100 segments have `blue_line_key != watershed_key` (side channels carrying the river's watershed code); 08NM050's is a 12 m connector whose own code (300.432687.631186, a tributary: 4 polygons, 1.28 km²) is not its polygon's (300.432687, the Okanagan River's).
- What else each polygon holds, by `fwa_streams_watersheds_lut`: 7814152 also holds three Coquitlam River segments on their own line (701621541, 61 m from the gauge's point, the same distance as the side channel; 701621414; 701621255). 7670600 also holds the Okanagan River segment 707355666, on its own line, 179 m away. 9040036 holds the side channel alone: the nearest Quesnel River segment (702643420, 23 m) has no lookup row, and the next (702643531, 62 m) is in polygon 7712431.
- Why the snap is on these segments: `wet_station_snap()` scores the candidates `fwa_indexpoint()` returns by how close their upstream area is to the gauge's, then distance, then `linear_feature_id` (`R/wet_station_snap.R:126-135`). The polygon is chosen by area; the segment is whichever nearby stream's nearest point falls in it. Not yet measured: the candidate lists themselves (Phase 1 prints them).
- 08KH006 and 08MH141 are also calibration gauges in the water balance's stations file, on the same segments and polygons; the frame script stops if a station that file holds is snapped elsewhere (`scripts/temp_baseline_traits.R:114-129`). 08NM050 is in neither of that file's tables.
- The frame's key covers every field, `linear_feature_id` included, so moving a gauge to another segment of the same polygon changes the key with no trait changed.
- The logger pool's transfer holds by 2.0 and 2.5 °C-days: -48.0 blocked and -47.5 leak-free against a margin of 50 (`data/checks/temp_baseline_loggers.txt`, the 295 archive's README).

The Nechako logger NHG_01FW014:

- The holder's package (version 15053907) is in wet's cache. Its site sheet (`01FW014_NadinaRiverAboveNadinaLake.pdf`, in the supplementary archive) and `Site_Metadata.txt` give: site name "Nadina River Above Nadina Lake", 53.901, -127.1039, 934 m, deployed 2022-07-14, record 2023-08-16 to 2024-06-13. Nothing else places it: no description of the reach, no photograph caption, no stream name beyond the site's. The Nadina Lake site of the same package (01FW009) is at 933 m.
- Not yet read: the package's map (`NechakoMap_WTMP.png`, same archive), the record page's description, any report it cites.
- `scripts/temp_loggers.R:91-94` stops when a `checked` segment is not among the site's candidates, and the candidates are the station regulation rule's 5 (`rg_snap_candidates`); the Nadina River above the lake (701166570) was the 8th line by distance (the 295 archive's `review-round4.md`).
- Placements as they stand: Nechako 27 of 32 (24 by name, 2 nearest, 1 checked; 4 with "no candidate on the named stream and none within 100 m", three of them lake or spillway sites; NHG_01FW014 unplaced with its own reason); Upper Bulkley 17 of 18.
- `fwa_indexpoint()` gives one candidate a stream, its nearest point. At the logger's point, with 1,000 m and 20 candidates, it returns 14 rows; the only named one is the Nadina River's line through the lake (701169493, edge type 1200, 539.1 m). The segment above the lake (701166570, 798.7 m, watershed 9823778, on its own line) is in no candidate list of any length, so a `checked` entry naming it has to be read by its id. Probed after the plan review said so (its B1).
- Main-flow tree: 701166570 and 701169493 are on it. Of the gauges' segments, 702643498 (08KH006's side channel) is not; 701621540 and 707355669 are, and so are the three river segments 702643531, 701621541 and 707355666.

What reads the frame by segment: PR #337 (#325) reads modelled daily flow (`wet_segment_daily()`) at each frame station's `linear_feature_id` and keys its inputs on the frame key, so the three gauges' flow there is their side channel's or connector's, and a frame change stales its reports. `research/water_balance_method.md:250` already lists 08KH006 and 08MH141 among the gauges carrying under 20 % of observed flow on their segment.

What else quotes the baseline's printed scores: the alignment check's `figures` (`scripts/temperature_bayesian_alignment_check.R:173-176`), and `data-raw/temperature_vignette_data.R:391-407`, which copies the station count and each run's `gsdd_mae` into the temperature article's bundle.

The logger inputs' key (`tbl_key()`, `scripts/temp_baseline_loggers_lib.R:534-538`) covers the md5 of `scripts/temp_baseline_loggers.R`, so moving `rule_commit` alone makes the next run read the water, the air and the segments afresh.

What holds the logger pool rule's fixed inputs, so what an amendment touches: `tbl_series_md5` and `tbl_gauge_frame` in `scripts/temp_baseline_loggers_rule.R:106-107`; `rule_commit` in `scripts/temp_baseline_loggers.R:37`; the frame key in `tests/testthat/test-temp_baseline_loggers_lib.R:325-330`. `scripts/temp_baseline_traits.R` is in `tbl_code_files`, in `trait_code_files` (with `data/checks/temp_baseline_frame.txt`) and in the alignment check's `scope`; it is not in `tb_code_files`, but the recovery report and the baseline's report name the frame key.

The catchment traits tree's report (`data/checks/segment_traits_768876badf.txt`) names frame `edfbc29809` at commit 930a3e36: files in its code list have changed since (the frame script and the frame report among them, under move 37), so its rebuild is already owed before this move.

First-party packages, by the staleness check: cd 0.6.13 is current and is the rule's pin. wet's installed copy is behind, which the scripts do not read (`devtools::load_all()`). Nothing this work uses needs an install.

## Corrected at the resume, 2026-12-19

The plan read "the river's own segment" at 08MH141 and 08NM050 as the one inside the gauge's present polygon (701621541, 707355666). By the picker the plan itself defines (the nearest on the named stream, on its own line, with a polygon, area within 10 %), it is 701621626 at 08MH141 (13.6 m, polygon 8898955, 49.31 km²) and 707355445 at 08NM050 (18.8 m, polygon 10637825, 5,945.4 km²). All three gauges would change polygon. Polygons 7712431, 9823778, 8898955 and 10637825 were cut from the full province run into a new bundle beside the old one (286 watersheds; `data/logs/353/cut.log`).

## The Nadina River logger: what the holder published (read 2026-12-19)

| source | what it says of NHG_01FW014 |
|---|---|
| site sheet (`01FW014_NadinaRiverAboveNadinaLake.pdf`) | name, 53.901, -127.1039, 934 m, deployed 2022-07-14; no reach, no photograph |
| site table | the same name, point and elevation |
| read-me | does not mention the site |
| map (`NechakoMap_WTMP.png`, 1742 x 1255) | the whole Nechako watershed, about 3 pixels a km; a marker is about 5 km across |
| record page (zenodo.org/records/15053907; robots.txt allows it; one request, `data/logs/353/holder_fetch.tsv`) | the data format and "A map of the sites is also attached"; names no site, cites no report |

The atlas's elevation at each candidate's nearest point: the trickle 958 m, the tributary 938.5 m, the river's line through the lake and the river above it both 928.5 m, against the sheet's 934 m. Nothing settles it under decision 4 (a): unplaced.

The wider look (20 candidates in the same 1,000 m, both series): the name leg places one site otherwise than the placement files, NHG_01FW014 itself, on the lake line 701169493. So "look further" would gain no other site, and no issue is filed for it (`data/logs/353/logger_candidates.log`).

## The three gauges measured, 2026-12-19 (`data/checks/temp_baseline_own_line.txt`)

The script reproduced both committed reports first, statistics and verdict text. Then, against "as it is":

| arrangement | gauge pool | logger pool | verdicts | by the bar |
|---|---|---|---|---|
| on the river's own segment | no rule statistic prints differently; largest shift 0.019 °C-days (the report's other means were not compared: round 3 found the leak-free regression's mean error printing 1.18 for 1.21) | regression +0.017 blocked, +0.018 leak-free; nearest-stations mean +0.002 leak-free; each crosses a second decimal | none changes | moved |
| dropped (206 gauges, 869 station-years) | regression +1.86 blocked, +1.89 leak-free | regression +1.40 and +1.98; nearest-stations mean leak-free +4.89 | none changes | moved |

- **The traits are the river's already.** At the river's own segment every trait differs from the frame's by under 0.01 of its standard deviation over the frame's gauges, and each gauge's own regression error moves by 0.1 to 2.5 °C-days.
- **The segment is not.** The flow published by default (`pick`, routed PCIC) at the snapped segment against the river's own, beside the gauge's 1981-2010 mean, m³/s: 08KH006 0.28, 221, 240; 08MH141 0.99, 8.9, 6.6; 08NM050 0.007, 21.0, 16.8. The script read the default rows alone. The water balance's flow, read after code-check round 4, is the river's at all three, since it reaches a segment through the same lookup polygon as the traits: 191.4 against 191.5, 6.04 against 6.08, 20.12 against 20.13 (`data/logs/353/own_line_balance_flow.log`).
- **Why the snap chose them.** It scores candidates by upstream area alone before distance. At 08MH141 and 08NM050 the river itself is the nearest named candidate and passes the area test (ratios 1.005 and 0.998), and loses by a fraction of a per cent (0.996 and 0.999). At 08KH006 the river's nearest segment has no lookup polygon, and `fwa_indexpoint()` offers one candidate a stream, so its next segment, 62 m away, is never offered.
- 08NM050's lake-outlet flag would turn on at the river's own segment. No rule statistic reads it, but the printed lake-outlet breakdown would move: leak-free regression 408 °C-days at 32 outlets to 398 at 33, and 278 to 279 elsewhere (from the stored scores and the report's 93.49; code-check round 1).
- The planted error (1 % on elevation at 08KH006) moved that gauge's regression error 176.76 to 175.94 and the unrounded statistic in both pools; the picker's test fails 3 checks with the own-line test dropped. Logs `data/logs/353/own_line_*`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `s.index("## Open decisions")` matched the words inside a sentence, not the heading | anchor on the whole heading line, newlines included |
