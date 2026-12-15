# Findings — air2stream with discharge: at the gauges, on modelled flow, and in the baseline (#325)

## Issue context

**If we do it:** we know how much of air2stream's error at a station flow explains, what that costs where discharge is modelled rather than measured, and whether a reach with no station can use it; the reach model then starts from the better of the two forms. **If we never do:** the fill, the baseline and everything scored against them rest on air temperature alone, and the miss that flow would explain (regulated rivers, snowmelt, lake outlets) stays folded into an error nobody has split.

## Problem

`wet_temp_fill()` fits air2stream in its three-parameter form, driven by daily air temperature alone (`research/station_temperature_fill.md`), and the whole-station baseline (#213) predicts those three parameters at a held-out station from its catchment traits. air2stream's other forms add discharge, as the paper the fill cites is named for (Toffolon and Piccolroaz 2015, a hybrid model of river water temperature as a function of air temperature and discharge). No record weighs them: the three-parameter form was taken, not chosen over a discharge form.

Two things now make the test cheap. The temperature stations are hydrometric stations, so each has its own daily discharge, and `wet` publishes modelled daily discharge for every Freshwater Atlas segment (`discharge/fwa/v1/segment_daily`). Even a station's own fitted parameters miss a growing season's degree days by about 100 °C-days; how much of that is flow is not known.

## Proposed Solution

Three steps, each scored on the baseline's stations, complete seasons and holdout pools, as daily error and growing-season degree days:

1. **Measured discharge at the gauges.** Fit air2stream's discharge forms at each station from its own record, beside the three-parameter form. How much of the own-parameter miss does flow explain, and where (regulated rivers, lake outlets, glacier and snowmelt streams)?
2. **Modelled discharge in its place.** Run the same fits on `wet`'s modelled daily discharge for the station's segment. The difference from step 1 is what a reach with no gauge pays for a modelled flow.
3. **The baseline again.** Predict the discharge form's parameters from catchment traits on the same holdout, and compare with the three-parameter baseline.

Which forms to try, and whether discharge enters relative to its long-term mean as in air2stream, is part of the work.

Relates to #213
Relates to #214

## Exploration at the plan gate (2026-12-15)

- The fill's air2stream is `wet:::wet_a2s_run()` / `wet:::wet_a2s_fit()` in `R/wet_temp_fill.R`:
  three parameters, open-loop, floored at 0 °C, `optim()` from two starting a3 values.
- `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R` are in `tb_code_files`
  (`scripts/temp_baseline_lib.R`); a change to either stales the baseline's recovery report.
- The baseline frame (`frame_edfbc29809`) holds 209 stations with `linear_feature_id`,
  regulation, lake and glacier flags, folds and the related-station matrix; 889 truth
  station-years.
- HYDAT 20260717 `DLY_FLOWS`: 196 of the 209 stations have daily flow, 194 reaching 2002 or
  later; 794 of the 889 truth years fall inside a station's flow years; 166 truth years are
  2025 (beyond HYDAT; provisional through `wet_station_daily()`).
- `segment_daily` is a 365-day common year of the 1981–2010 normal (`wet_segment_daily()`
  returns `linear_feature_id, doy, q_m3s, source, pick`), not a series by year.
- The baseline is to be rerun on the screened fill (#276); network kriging (#223) is scored
  through the same frame and rule.

## air2stream's forms (Toffolon and Piccolroaz 2015, read from the group library's PDF, 2026-12-15)

Printed pages of Environ. Res. Lett. 10 114011 (PDF page = printed + 1):
- Eq. 7, p. 4, "the final form of the air2stream model": dTw/dt = (1/δ){a1 + a2 Ta − a3 Tw +
  θ[a5 + a6 cos(2π(t/ty − a7)) − a8 Tw]}, δ = θ^a4.
- Eq. 6, p. 4: δ = V/V̄ = θ^(1/m) "where θ = Q/Q̄ is the dimensionless discharge"; m = 5/3 for
  Manning in a wide rectangular channel.
- Eq. 8, p. 4: the 4-parameter model, dTw/dt = (1/δ)(a1 + a2 Ta − a3 Tw), δ = θ^a4; "a
  3-parameter model derived from (8)" by δ = 1, "the simplest that can be used".
- "a 7-parameter model derived from (7)" by δ = 1 (a4 = 0), p. 4.
- Eq. 9, p. 4: the 5-parameter version, θ = 1 imposed on the 7-parameter: dTw/dt = a1 + a2 Ta −
  a3 Tw + a6 cos(2π(t/ty − a7)), "the interpretation of the parameters a1, a3 and a6 changes".
- Table 2, p. 5: versions 8-, 7-, 5-, 4-, 3-par; θ enters 8 and 7, δ = f(θ) 8 and 4. Across the
  three case studies the 8-par beats the 3-par by 0.1–0.3 °C RMSE in validation; "the effect of
  δ is minor in the three examined cases" (p. 4).

So the forms without flow are 3 and 5; with flow, 4, 7 and 8.

## Plan review (2026-12-15)

`review-plan.md`: B1 (published balance at a calibration gauge is the gauge's own shape; 113 of
the 209 frame stations are calibration gauges) went to the owner, who chose the held-out rebuild
for the verdict's `segment_pick`. The rest folded in as mechanism.

## Flow inputs (2026-12-15, `data/checks/temp_flow_inputs_20260717.txt`)

- Pick at the 209 station segments is routed PCIC at 205 and the balance at 4, so the plan
  review's B1 (the balance at a calibration gauge is the gauge's own shape) reaches 3 stations'
  modelled flow; the published balance at the 113 calibration gauges is within a median 0.0023
  (largest daily difference, θ scale) of the gauge's own observed shares on its own weights.
- 13 frame stations have no daily flow record in HYDAT 20260717 or provisional (08MG022's provisional discharge is 0 on every day, so it counts as none).
- Gauge normals: 137 on 1981–2010, 57 on complete years, 2 on every measured day.

## Real scores (2026-12-15, `data/checks/temp_flow_20260717.txt`)

- 780 station-years at 133 stations read (839 pass the flow rule; 59 leave under 365 observed
  days when their season is hidden, so a station whose record is little more than its truth year
  drops out).
- Held out, mean over stations of the mean absolute GSDD error: a2s_3 131.4, a2s_5 126.0; on
  measured flow a2s_4 128.3, a2s_7 128.5, a2s_8 125.3; on segment_pick 134.3, 131.5, 132.1 (after the review rounds' rerun, which added a2s_3's registered starts to a2s_8 and moved only a2s_8, by at most 0.4).
  Daily RMSE falls from 1.30 (a2s_3) to 1.12 (a2s_8 measured, 1.116): flow improves the days more than
  the season's degree days.
- In sample, a2s_8 on measured flow is 101.4 against a2s_3's 116.8 on the same years: most of
  the in-sample gain does not survive a held-out year.
- Held-out a2s_3 equals the fill validation's hidden-season open loop to 0.1 in the mean (131.6 and
  131.6); 584 of 780 years within 0.01, the rest in years with 1–2 missing season days, which
  the validation scores on observed days with the gaps interpolated and this run scores on the
  modelled series.
- Breakdowns (deciding nothing): flow forms on measured flow do better in glacier-fed basins
  (a2s_8 128.4 against a2s_5 135.7, 70 stations, any glacier upstream) and worse at lake outlets
  (155.2 against 125.9, 19) and regulated rivers (140.3 against 133.3, 43).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| recovery: `could not find function "tf_run_c"` | the parent process simulates too: `tf_forms_compile()` there as well as on the workers |
| recovery: `a flow series with no flow` (08MG022) | its 1,400 provisional days are all 0: a record with no day above 0 counts as no flow record |
