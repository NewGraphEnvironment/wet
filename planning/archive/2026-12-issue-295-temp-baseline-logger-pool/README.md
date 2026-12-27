# Move 38: the temperature baseline on the logger pool (#295)

## Outcome

Batch 45 (#253): the whole-station water temperature baseline, trained on the 209 gauges, is scored at logger sites that never train, under a rule registered in a commit of its own (20845f71) before any logger site was fitted, predicted or scored. At 28 of 50 sites the gauge score holds, within the registered margin of 50 °C-days in both pools, narrowly and on the side of a smaller miss. The sites are outside the gauge network and mostly on mid-sized streams; none is on stream order 1 or 2, so small streams stay untested. The baseline stays the gauges' regression. Before the rule locked its inputs, review found two Nechako loggers on the wrong stream. The owner chose to correct both; one was (NHG_01FW006), and the other (NHG_01FW014) was left unplaced, because what the question told the owner about it was wrong and its point settles no stream (#348). Findings: `research/station_temperature_fill.md`, "The logger sites".

## Measurement

- Regression, mean GSDD error over 28 sites (62 seasons): 245.9 °C-days blocked and 250.4 leak-free, against 293.9 and 298.0 at the gauges; the differences, -48.0 and -47.5, against a margin of 50. The 90 % bootstrap intervals are -88.2 to -8.0 and -90.3 to -5.7.
- Own parameters 90.3 (gauges 97.5); population mean 327.9 and 333.5; nearest-stations mean 245.1 and 245.0, which the gauge rule would name on these sites alone.
- Placed sites 44 (45 before): 8 on stream order 3 or 4, 36 on order 5 to 8. NHG_01FW006 moved from a 0.25 km² trickle to a 128 km² stream 24 m from its point.
- Two reads afresh of the archive, the cube and the atlas gave byte-identical inputs and reports. A reviewer remade all 28 sites' scores without the baseline's code, agreeing to 4e-10.
- Wrong turns: NHG_01FW014 was first "corrected" to a lake tributary taken for the Nadina River (review round 4); a scripted edit cut four decisions from the plan, caught in review before any commit; the cached inputs' key claimed to cover more than it did (round 5), so the first "run twice" had shown the scores repeat but not the reads.
- The review took five rounds and ended by enumeration (`review-enumeration.md`).

## Evidence

`data/logs/295/` in the main checkout: `loggers_run*.log`, `temp_loggers_nhg*.log`, `tests_branch.log`.

Closed by: the pull request for branch 295-backlog-move-38-the-temperature-baseline
