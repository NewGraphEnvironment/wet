## Outcome

Two leftovers of move 38's review, both settled without changing a score, a frame or a placement. Three of the 209 gauges in the whole-station temperature baseline's frame (08KH006, 08MH141, 08NM050) sit on a side channel or a connector, because the station snap matches upstream area and such a segment can be looked up to the river's own polygon. Their catchment traits are therefore the river's already, and the owner chose to leave them (#351). What is wrong is the segment: the flow published by default there (routed PCIC) is not the river's, though the water balance's is. That is #361, against the snap, where it also reaches the water balance's stations. The Nechako logger NHG_01FW014, "Nadina River above Nadina Lake", stays unplaced: nothing in its holder's data package or on the package's record page settles which stream it is in (#348). Written up in `research/station_temperature_fill.md`, "A station with no record", and `research/station_water_temperature.md`, "The Nechako loggers".

## Measurement

From `data/checks/temp_baseline_own_line.txt`, which first reproduces both committed score reports:

- With the three gauges on the river's own segment, no verdict changes and every rule statistic of the gauge pool prints as published. Three of the logger pool's move in their second decimal (245.87 to 245.89, 250.44 to 250.46, 245.02 to 245.03 °C-days). The bar set before the run was any printed digit, so the build stopped there and asked; the answer was to leave them.
- With the three dropped, the rule's statistics move by up to 1.9 °C-days in the gauge pool and 4.9 in the logger pool, and no verdict changes.
- Mean annual flow published by default (routed PCIC) at the snapped segment against the river's own: 0.28 and 221 m³/s at 08KH006, 0.99 and 8.9 at 08MH141, 0.007 and 21.0 at 08NM050. The water balance's is the river's at all three: 191.4 and 191.5, 6.04 and 6.08, 20.12 and 20.13.
- 5 of the 336 accepted calibration stations and 3 of the 117 accepted test stations in the water balance's stations file are off their own line.
- With 20 candidates in place of 5, the name leg would place one logger site differently: NHG_01FW014 itself, on the river's line through the lake.

Wrong turn kept: the plan, and the question the owner answered, said the river's own segment shares the gauge's polygon at two of the three. By the rule the plan itself defined it does at none. The picker's first probe showed it, before the script was written. And the first account of the flow, the issue against the snap and the question put to the owner with it, said modelled flow at these segments is wrong: that is true of the default source alone, which is all the script read.

## Evidence

`data/logs/353/` in the main checkout: `own_line_*` (two byte-identical runs, the planted 1 % error, the picker's test with its own-line check removed, the water balance census), `logger_candidates.log`, `holder_fetch.tsv`, `cut.log`.

Closed by: the pull request for branch 353-backlog-move-46-the-baseline-frame-s-gau
