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

## Errors Encountered

| Error | Resolution |
|-------|------------|
