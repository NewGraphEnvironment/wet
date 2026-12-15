# Task: air2stream with discharge: at the gauges, on modelled flow, and in the baseline (#325)

`wet_temp_fill()` fits air2stream in its three-parameter form, driven by daily air temperature alone (`research/station_temperature_fill.md`), and the whole-station baseline (#213) predicts those three parameters at a held-out station from its catchment traits. air2stream's other forms add discharge, as the paper the fill cites is named for (Toffolon and Piccolroaz 2015, a hybrid model of river water temperature as a function of air temperature and discharge). No record weighs them: the three-parameter form was taken, not chosen over a discharge form.

Two things now make the test cheap. The temperature stations are hydrometric stations, so each has its own daily discharge, and `wet` publishes modelled daily discharge for every Freshwater Atlas segment (`discharge/fwa/v1/segment_daily`). Even a station's own fitted parameters miss a growing season's degree days by about 100 °C-days; how much of that is flow is not known.

## Context

`wet_temp_fill()` and the whole-station baseline (#213) use air2stream's three-parameter form,
driven by air temperature alone. Nobody chose it over the discharge forms that Toffolon and
Piccolroaz (2015) are named for. Even a station's own fitted parameters miss a growing season's
degree days (GSDD) by about 100 °C-days. This work measures how much of that miss flow explains
at the gauges, and what a reach with no gauge pays for using modelled flow instead. The result
decides which form the reach model (#214) starts from.

## Decided at the gate (owner, 2026-12-15)

- **Scope: steps 1 and 2 here.** Step 3 (the discharge form's parameters predicted from traits
  on the holdout) becomes its own issue. It runs only if this issue's verdict is that flow
  helps, and only after the baseline's rerun on the screened fill (#276).
- **Threshold: 10 °C-days**, the margin #213's rule used. Held out, the discharge form must
  beat the best form without flow by at least 10 °C-days, on measured flow and on modelled flow
  alike, before the reach model starts from it. Exactly 10 counts.
- Decided in the plan (mechanism):
  - **Held-out scoring.** Each truth year is hidden at its station, the forms are refitted on
    the station's other observed days, and the hidden year is scored. More parameters always
    win in sample, so in-sample scores decide nothing.
  - **A form with a seasonal term but no flow is a control.** "Flow explains" means beating the
    best form without flow (three-parameter or seasonal), not just the three-parameter form.
    Otherwise seasonality would get credit for what flow is said to explain.
  - **Three flow inputs.** `segment_daily` is a 365-day 1981–2010 normal, not a series by year.
    So the station runs on: (a) its measured daily flow; (b) its own day-of-year normal flow;
    (c) the published `segment_daily` normal at its segment (`pick`, both sources reported).
    **Amended 2026-12-15 (owner, after the plan review's B1):** at a calibration gauge, where
    pick is the balance, the balance's days are the gauge's own observed shares and shape, so
    there the verdict's `segment_pick` rebuilds them from the fit's held-out shares
    (`cv_share`) and daily shape (`cv_shape_daily.rds`); published pick, routed and balance are
    printed beside it, deciding nothing.
    (a)→(b) is what losing year-to-year flow costs, and (b)→(c) is the model's error. Flow
    enters as Q/Q̄ of its own series, as in air2stream, so a modelled series' scale error
    cancels and only its shape counts.
  - **Measured flow comes through `wet_station_daily()`** (HYDAT 20260717, then provisional for
    2025). Gaps of up to 3 days are interpolated, as for air. Longer gaps take the day-of-year
    normal, counted and reported per station-year.
  - **The code goes in new files** (`scripts/temp_flow*.R`). It touches nothing in
    `tb_code_files` (`R/wet_temp_fill.R`, `scripts/temp_fill_validate.R`, the baseline
    scripts). Editing those would stale the baseline's recovery report while #276 and #223 are
    queued on it. The discharge forms stay out of the package API until the reach model adopts
    one.
  - **Review fixes (2026-12-15, `review-plan.md`)**: series built once from the whole record
    and masked over the hidden window; a station-year needs 365 observed days left; 2025 years
    are in where provisional flow covers their season; measured flow pinned to
    `sources = c("hydat", "provisional")`, `to = 2025-12-31`; flow forms in compiled code on
    parallel workers.
  - **Stations, truth years and air are the baseline frame's** (`frame_edfbc29809`, its
    archive caches): 209 stations, 889 truth station-years. Measured on 2026-12-15: 196 of the
    209 have HYDAT daily flow, and 794 of the 889 truth years fall inside HYDAT's flow years.
    The rest are 2025 years (provisional) or stations with no flow, which are reported and left
    out.
  - **Runs on the machine that holds the baseline frame and its archive caches** (the
    main checkout's `data/temp_baseline/` and `data/temp_fill/`), with the group library's
    PDFs and `pdftotext`. `segment_daily` is read from the published parts over httpfs.

## Phase 1: Forms and the rule, registered before any score
- [x] Read Toffolon and Piccolroaz (2015) from the group library's PDF. Quote each air2stream
      form's equation (the three-parameter form, the seasonal form without flow, the
      flow-scaled forms and the full form) with its page, and how θ = Q/Q̄ is defined.
- [x] Write `scripts/temp_flow_rule.R`, holding the verdict as functions:
      - Statistic: the mean over stations of each station's mean absolute GSDD error over its
        held-out truth years, as #213 takes it.
      - Verdict "flow explains" (measured): the best flow form beats the best form without flow
        by at least 10.
      - Verdict "a reach can use it" (modelled): the same holds on `segment_daily` flow.
      - The reach model starts from a flow form only when both verdicts hold.
      - Printed beside them, deciding nothing: daily RMSE, the gauge-normal input, and
        breakdowns by regulation, lake outlet, glacier cover and sub-drainage.
- [x] Write the rule into the header of `scripts/temp_flow.R`, and note the registering
      commit there.
- [x] Add `tests/testthat/test-temp_flow_rule.R`, which tests each verdict, the boundary at 10,
      and a seasonal control that wins.
- [x] `/code-check`; commit: the registration commit.

## Phase 2: Flow inputs per station
- [x] Write `scripts/temp_flow_lib.R` (`tf_*`). For every frame station and its calendar
      (`wet:::wet_fill_prepare()`'s, as the baseline runs), build the three series:
      - measured, through `wet_station_daily()`;
      - the gauge's day-of-year normal: its 1981–2010 mean where it has at least 20 complete
        years, else its record's;
      - `segment_daily` at the frame's `linear_feature_id`, through `wet_segment_daily()`,
        29 February folded as `doy` does.
- [x] Cache the series under `<WET_DATA_ROOT>/temp_flow/`, keyed on the frame, release and code.
- [x] Report coverage: stations and truth years with flow, normal-filled days, segments with no
      routed or balance value.

## Phase 3: The flow forms, and recovery on simulated stations
- [x] Write `tf_run()` and `tf_fit()`: the registered forms, open-loop, floored at 0 °C,
      least-squares fitted from several starts, as `wet:::wet_a2s_fit()` fits the
      three-parameter form. Check them against `wet:::wet_a2s_run()` on the three-parameter
      form.
- [x] Recovery: simulate stations on the frame's real air and flow from known parameters, then
      check that:
      - the fit returns the parameters;
      - the held-out statistic and the verdict say "flow explains" where flow drives the series
        and not where it does not;
      - a seasonal-only truth is credited to the seasonal control.
      Record PASS or FAIL in `data/checks/temp_flow_recover.txt`. The real scores refuse
      without a committed PASS that names the code.
- [x] `/code-check`; commit.

## Phase 4: Real scores at the gauges
- [x] Run `scripts/temp_flow.R`: every form on every input, with each truth year held out, and
      the verdicts as the rule writes them. Report `data/checks/temp_flow_<release>.txt`,
      byte-identical on a rerun from cache. Run logs go under `data/logs/325/` in the main
      checkout.
- [x] Check the 3-parameter form's held-out score beside `scripts/temp_fill_validate.R`'s
      season holdout, on the station-years both have (a sanity line, deciding nothing).
- [x] `/code-check`; commit.

## Phase 5: Write-up and the split
- [x] Add a section to `research/station_temperature_fill.md` (the answer first, then the
      table and the breakdowns), and update its header line and "Not done".
- [x] Add the `scripts/temp_flow.R` entry to `CLAUDE.md`.
- [x] File the step-3 issue. It carries this gate's decisions and runs only when the verdict
      says flow helps and #276's rerun has landed. Link it from #325 and #214.
- [x] Write `## Plan` / `## Decisions` into #325's body.
- [x] `/planning-archive`, then `/gh-pr-push`.

## Owed at the end (reported, done after merge)

- [x] Not owed: the verdict says flow does not help, so the step-3 issue (#328) was filed as
      decided and closed as not planned.

## Validation

- [x] Tests pass (`devtools::test()`, with `test-temp_flow_rule.R`): 5,243 passed, 0 failed, 0 errors, 5 skipped (2026-12-15).
- [x] `/code-check` clean: branch mode, 5 rounds, ended by enumeration (`review-verdict.md`).
- [x] PWF checkboxes match landed work.
- [x] `/planning-archive` on completion.

Verification:
- The rule's tests restore each wrong verdict and see it fail.
- The recovery report passes, and the check is shown able to fail (a simulated flow signal the
  verdict must find).
- The real report is byte-identical on a rerun.
- The three-parameter form's own-fit score, `wet:::wet_a2s_fit()` on the whole record, gives the
  baseline benchmark's 97.5 °C-days in sample on its 889 truth years at 209 stations; held out,
  it equals `scripts/temp_fill_validate.R`'s season holdout (`open`) on the station-years both
  score.
- The hidden season is NA in every training series (a test).
