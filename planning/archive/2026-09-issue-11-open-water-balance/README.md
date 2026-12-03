# #11 Open province-wide runoff estimate: water balance after Chapman et al. 2018

## Outcome

`wet` now builds its own open estimate of mean annual and monthly runoff and discharge for every FWA fundamental watershed in BC (3,245,453 watersheds), with the code shipped. It reimplements Chapman, Kerr & Wilford (2018), the BC Water Tools method, so that other groups' products can be scored against it (#5).

It is validated out of sample with blocked cross-validation at 290 HYDAT stations.

The headline finding is that Chapman's zone adjustment helps only slightly out of sample:
- blocked-CV MAE 33.1 % against 34.7 % for raw P − AET;
- in-sample, 22.6 %;
- Chapman's published figure, likely in-sample, is 16.1 %.

The adjustment passes its gate only under a pooled-zone variant added after the pre-set specification failed (46.4 % against 39.8 % on headwater stations). **Which to ship is left open for the maintainer.** The output currently applies the adjustment; `keep_adjust` flips it.

Durable record: [`research/water_balance_method.md`](../../../research/water_balance_method.md) section 0, and the map [`research/wb_runoff_annual.png`](../../../research/wb_runoff_annual.png).

## Measurement

**Inputs** (`data/checks/wb_inputs.txt`, `climr_eccc.txt`):
- Everything is on CGIAR's 30″ grid over BC, 1,428 × 3,012 cells.
- climr 1981–2010 normals, built by averaging MSWX anomalies and downscaling once. This matches climr's per-year point average within 0.1 %, and costs a thirtieth of the time.
- Against 57 ECCC WMO normals: MAP ratio median 1.03, MAT difference median about 0 °C.

**Stations** (`stations_wb.txt`):
- 352 natural stations selected, 309 snapped (median area ratio 1.000), 290 calibrated on, 93 blocked folds.
- 21 lake outlets, tested on the FWA network.

**Skill** (`wb_validation.txt`): MAE of annual runoff, raw → adjusted, under blocked CV.
- All stations: 34.7 % → 33.1 %.
- Headwater: 39.8 % → 38.1 %.
  - with their own zone in the fold (n = 118): 34.1 % → 30.9 %;
  - pooled (n = 100): 46.4 % → 46.6 %.
- Monthly shares: median NSE 0.87.

**Major rivers** (`wb_output.txt`): modelled over observed mean annual flow is 0.86–1.17. Fraser at Hope 1.05; PCIC through `wet` 0.93.

**Runtime:** province sampling 6.4 min (4 workers); accumulation 4.5 min; validation about 4 min.

**What changed because of the numbers:**
- The ClimateNA → MSWX switch (a coastal NA gap).
- The pooled-zone variant (the gate).
- The ET experiment redirected at the semi-arid interior, where CGIAR AET is far too low next to climr's P.

**Wrong turns, kept:**
- climr's "Empty tile" warning was dismissed as ocean. It turned out to be about 160 k blank coastal land cells.
- A `typeof()` guard on integer64 could never fail.
- The lake-outlet flag went through three definitions.
- Pooling was fixed once from locations, which collapsed zone 07 in one fold; it was reverted.
- The gate was PASS (ClimateNA), then FAIL (MSWX, pre-set specification), then PASS (post-hoc variant, nested).
- Each is in `findings.md` and the `review-*.md` files.

## Evidence

- `data/checks/wb_*.txt`, `data/checks/stations_wb.txt` and `data/checks/climr_eccc.txt` (tracked).
- The review rounds, `review-*.md`, in this directory.
- Run outputs, gitignored and regenerable with `scripts/wb_inputs.R`, `wb_stations.R`, `wb_province.R`, `wb_validate.R`, `wb_output.R` and `wb_map.R`: `data/wb/5c2feaefad/`.

## Open

- Follow-ups filed as #14 (transboundary area), #15 (ET in the semi-arid interior, which carries the land-cover experiment) and #16 (snow predictors for the monthly shares). The upstream note for climr is drafted in `issue_drafts_followup.md` and not posted.
- The terra `rasterize(filename = , INT1U)` NA-as-0 defect was filed after approval as rspatial/terra#2195 (it reproduces on 1.9.50, for any integer datatype).

Closed by: PR from `11-open-province-wide-runoff-estimate-water` (Relates to #11, #5, #6)

## From research/water_balance_method.md (moved by #189)

Moved verbatim from `research/water_balance_method.md` section 0 when #261 rewrote it around the shipped fit (only what this README did not already say; figures are as they stood, not corrected).

### Skill with CGIAR AET, as built in #11 (`data/checks/wb_validation_aet-cgiar.txt`)

Annual runoff; percentages are mean absolute error. This table is the #11 model. The model that ships since #15 is scored in the next section.

| Model | All 290 | Headwater | Nested | Within ±20 % | Monthly NSE on shares (median) |
|---|---|---|---|---|---|
| Raw P − AET, no fitting | 34.7 % | 39.8 % | 19.4 % | 47 % | — |
| **Adjusted, blocked CV (headline)** | **33.1 %** | **38.1 %** | 17.9 % | 50 % | 0.87 |
| Adjusted, leave-one-out | 32.3 % | 37.8 % | 15.5 % | 54 % | 0.88 |
| Adjusted, in-sample | 22.6 % | 25.5 % | 13.8 % | 58 % | 0.88 |
| (transparency) every fold forced to one fitted "other" level for pooled zones | 39.1 % | 46.4 % | 16.9 % | 52 % | 0.87 |

**Pooled zones (decided in #43).** Zones with fewer than 8 dominant gauges are pooled.
- **The pre-set specification** gave them one fitted "other" level. Under it the gate **fails**: headwater blocked CV 46.4 % against raw 39.8 %. The level's ~+170 mm intercept lands on dry pooled zones (17, 06, 04).
- **The "none" variant** (no adjustment for pooled zones) was added **after** seeing that result. An inner blocked CV on each fold's training stations then chose between the two, and all 93 folds (and the all-station fit) chose "none". The gate passes: 38.1 % against 39.8 %.
- **This was mildly optimistic.** Nesting guards the choice between the candidates, not the decision to offer "none". Which result decides what ships was left to the maintainer; flipping to raw P − AET is one line (`keep_adjust`).
- **Settled in #43 on gauges no fit uses** (see "Refit on HYDAT 2026-07-17" below): "none" is fixed by a pre-registered test on short-record gauges, so the caveat is retired.

- **Chapman's published figures:** MAE 16.1 %, 77.8 % within ±20 %, monthly NSE 0.92. They come from 45 gauges in two plains zones, and are likely in-sample or near it. Our in-sample 22.6 %, over 20 fitted zone levels, is the comparable number.
- **The error is concentrated.** Basins under 100 km² run at about 59 % MAE raw. The semi-arid interior plateaus (zones 15, 17, 23, 24) run +56 % to +234 % raw: CGIAR AET, capped by its own WorldClim P, is far too low next to climr's P there. Example: Greata Creek has P 746 mm and AET 281 mm, against 50 mm observed. The #15 experiment below addresses this.

- **Large rivers are good.** Basins over 10,000 km² score 21 % raw MAE. At the major-river mouths (`data/checks/wb_output.txt`) the ratio of modelled to observed flow is 0.86–1.17:
  - Fraser at Hope 1.05 (PCIC through `wet`: 0.93), Thompson 1.17.
  - Columbia at Birchbank 1.05, although only 86 % of its basin is in BC.
  - Stikine 1.05, Peace 0.94, Skeena 0.86, Nass 0.86.
