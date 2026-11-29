## Outcome

Backlog move 16 (#209): batch 28 (#226) and batch 18 (#199, carrying #44 and #178). #45's dry-interior term check was rerun under #169's PCIC fetch with PCIC's base pointed at a refusing address: its cache key moved (7589068ca4 to 114b40232c) and every cached value and the diagnose file were identical, so `scripts/wb_small_basin.R` runs again with its report unchanged. Then one rule was registered (`scripts/wb_zone_candidates_rule.R`, 5c9b0174, with the owner's widths and tests from the plan gate) before `scripts/wb_zone_candidates.R` existed, and both candidates were scored beside the shipped fit without touching anything the fit is made from. **Zone-line blending passes** at 5, 10 and 20 km and is named at 20 km; 40 km fails on nested MAE. Its refit and republish is filed as #263, which also carries the umbrella's "Before the next publish BUILD" note and how a refit on the same release is accepted. **The trait regression does not enter**: check B with WALLY's slope and solar exposure (computed on the 30″ DEM, no cast shadows) stays undecided. WALLY's hosted tool was declined (the owner's decision). Neither candidate removes the small-basin bias: blending raises the small gauges' median. Findings: `research/monthly_error.md`, `research/water_balance_method.md`, `research/wally.md`.

## Measurement

- The term check (#226): new-key caches `identical()` to the old key's at all three basins; the report differs in one cache key; no request logged.
- The candidates (`data/checks/wb_zone_candidates_20260717.txt`, 315 calibration gauges, blocked folds of the shipped fit). Baseline headwater MAE 30.72 %, nested 17.62 %, small (under 100 km²) 40.41 %, small median +14.3 %, median step in adjustment across a zone line 147.65 mm over 21,739 cell pairs.
  - 5 km: 30.70 / 17.58 / 40.42 %, step 23.09 mm, passes.
  - 10 km: 30.65 / 17.59 / 40.53 %, step 11.25 mm, passes.
  - 20 km: 30.57 / 17.80 / 40.42 %, small median +16.5 %, step 6.27 mm, passes and named.
  - 40 km: 30.58 / 18.69 / 40.07 %, step 5.37 mm, fails A4 (nested).
  - Check B′ (nine traits): median +4.1 %, interval −11.6 to +15.5 %, small MAE 40.4 to 34.5 %, larger 22.8 to 22.8: undecided, so the trait regression did not enter.
  - Isoline bands over the 64 zone lines read: median |difference between the strips 10 km either side| 43 mm for the 1961–1990 isolines, 60 mm raw P − AET, 105 mm the shipped balance (per cell, unfloored).
- Changed by the numbers: blending goes to a ship issue (#263); #44 stays open on it; #178 closes; the small-basin bias stays open with no candidate.
- Wrong turns, kept: the first full run stopped because two gauges share a watershed (fd82e0fd); the fix then broke parity 2 by comparing a de-duplicated frame with the per-gauge one (00f166a3). Code review found the DEM check first missing, then dropping a gap (rounds 1 and 2), and the isoline column floored per cell where the shipped method floors per watershed (round 3); each fix was rerun and the report reproduced byte for byte.

## Evidence

`data/logs/209/` in the main checkout of the machine holding #45's caches (`wb_term_diagnose.log`, `wb_small_basin.log`, `diagnose_20260717_before.rds`) and of the machine with the full province run (`zc_*`: the smoke test, the four full runs, and the paired reruns after each code-check round; the final pair is `zc_cc3_a.log` and `zc_cc3_b.log` at db2992e5).

Closed by: the PR for branch `209-backlog-move-16-zone-adjustment-candidat` (Closes #209, #226, #199, #178; #44 waits on #263).
