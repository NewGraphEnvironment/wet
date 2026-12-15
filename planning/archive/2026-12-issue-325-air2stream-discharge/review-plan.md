# Plan review (Plan agent, 2026-12-15), with what was done about each finding

The reviewer's findings, condensed; each line ends with the disposition.

## Blocker
- **B1. At calibration gauges the published balance daily flow is the gauge's own shape.** At a
  calibration gauge the donor's nearest match is the gauge itself, so the published months are its
  own observed shares (`research/water_balance_method.md`, "What a donor publishes"); the daily
  shape's donor covers all 315 gauges. Flow enters as Q/Q̄, so (c) ≈ (b) there and the modelled
  verdict is optimistic. **Verified**: 113 of the 209 frame stations are calibration gauges
  (`cv_aet-cfu.rds`); held-out shares (`cv_share`) and daily shapes (`cv_shape_daily.rds`) are
  stored for all 315. → **Fork to the owner** (what the modelled verdict reads).
- **B2. 97.5 is in sample**, own parameters fitted to the whole record (`scripts/temp_baseline.R`),
  over 209 stations; a multi-start fit will not match it. → **Folded**: a2s_3 is
  `wet:::wet_a2s_fit()` itself, and the verification reads: in sample 97.5 exactly on 889 truth
  years at 209 stations; held-out a2s_3 beside `temp_fill_validate.R`'s season holdout.
- **B3. The hold-out calendar can clip the hidden season**: `wet_fill_prepare()` bounds the
  calendar by the kept days when `from`/`to` are NULL. → **Folded**: each station's series is built
  once from its whole record and `y` is masked over the hidden window; a test asserts the hidden
  days are NA in the training `y`.

## Gap
- **G1. Too little record left after a hold-out.** → **Folded**: a station-year is read only when
  the record left has at least 365 observed days (the validation's and the fill's `min_days`);
  counted.
- **G2. Best of three flow forms against two without flow favours flow.** → Settled at the gate
  (the best flow form against the best form without flow); not re-opened. Noted in the write-up.
- **G3. Euler stability when a3/δ > 1 at low flow.** → Already in the registration: a parameter
  set whose multiplier on W[t-1] leaves (0, 1) on any day is refused; θ floored at 0.01.
- **G4. Segment reads need watershed groups.** → Phase 2 takes each segment's group from fwapg.
- **G5. Pin the measured-flow read.** → **Folded**: `sources = c("hydat", "provisional")`,
  `to = 2025-12-31`, HYDAT 20260717.
- **G6. Gauge normal underspecified.** → Registered ("complete year" defined; fallback order).
  The normal and Q̄ include the hidden year's flow; flow is a forcing like air, not the target, so
  this leaks no temperature.
- **G7. Compute budget.** → The flow forms run in compiled code (Rcpp) on parallel workers.

## Assumption
- **A1. 2025 truth years.** → **Folded**: in when provisional flow covers their season (the read
  set's 10 % rule decides); counted by reason otherwise.
- **A2. Day boundaries and 29 February.** → Flow looked up by `doy` on the common year (29 February
  as 28 February); the cosine runs on continuous time. The one-hour day offset is noted.
- **A3. `tb_code_files` has nine files.** → No phase edits any; the new guard hashes them plus the
  new files, `R/wet_station_daily.R` and `R/wet_segment_daily.R`.

## Ordering / Acceptance
- Registration before any number: done in Phase 1. Recovery gets a stated parameter tolerance;
  #325's existing `## Decisions` is updated, not duplicated.
