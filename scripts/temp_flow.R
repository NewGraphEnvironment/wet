# air2stream with discharge at the gauges (#325): how much of air2stream's held-out error at a
# temperature station flow explains, measured and modelled.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_flow.R
#
# ---- The rule -------------------------------------------------------------------------------
# Registered in this header and in scripts/temp_flow_rule.R before any form was fitted to a real
# station; the threshold is the owner's (2026-12-15), the margin #213's rule used. Registered at
# <the commit that adds this header>.
#
# Stations and truth. The whole-station baseline's holdout frame (scripts/temp_baseline_traits.R,
#   read by tb_frame_read()): its stations, its truth station-years (1 March - 30 November
#   observed with no gap longer than 2 days) and the archive caches it was built from,
#   data/temp_fill/water_2002_2025.rds and air_2002_2025.rds. Each station runs on the calendar
#   wet:::wet_fill_prepare() gives it (its whole record, air interpolated across gaps of up to 3
#   days), from that calendar's first day, as the baseline runs.
# Forms. Toffolon and Piccolroaz (2015), equations 7-9 (p. 4) and Table 2 (p. 5), with
#   theta = Q / Qbar the dimensionless discharge and delta = theta^a4:
#     dW/dt = (1 / delta) {a1 + a2 A - a3 W + theta [a5 + a6 cos(2 pi (t / ty - a7)) - a8 W]}
#   a2s_8  all eight parameters
#   a2s_7  delta = 1
#   a2s_4  delta = theta^a4, a5 = a6 = a8 = 0
#   a2s_5  dW/dt = a1 + a2 A - a3 W + a6 cos(2 pi (t / ty - a7)): no flow, a seasonal term
#   a2s_3  dW/dt = a1 + a2 A - a3 W: no flow, the form wet_temp_fill() fits
#   Daily steps as wet:::wet_a2s_run(): W[t] = max(0, W[t-1] + dW), dW from A[t], theta[t] and
#   W[t-1]; t in days since 1970-01-01 and ty = 365.25; the first day at the form's equilibrium
#   (dW = 0), floored at 0. A parameter set under which the multiplier on W[t-1],
#   1 - (a3 + theta[t] a8) / delta[t], leaves (0, 1) on any day is refused. theta is floored at
#   0.01, so a dry day leaves delta defined.
# Fit. Least squares of the open-loop run on the observed days. a2s_3 is wet:::wet_a2s_fit()
#   itself. Each other form is fitted by Nelder-Mead (stats::optim(), maxit 4000) from the
#   optima of the forms nested in it, their added parameters at null (a4 = a5 = a6 = a8 = 0) or,
#   for the seasonal term, at a6 = +1 and -1 with a7 = 0.6, and once more from the best of those.
# Flow inputs. Each flow form runs on each of:
#   measured         the station's daily discharge from wet_station_daily() (HYDAT 20260717, then
#                    provisional; sources "hydat" and "provisional", to 2025-12-31), gaps of up to
#                    3 days interpolated; a longer gap, and a day outside the record, takes
#                    gauge_normal's value and is counted
#   gauge_normal     the station's mean discharge by day of year (29 February as 28 February) over
#                    its complete years (measured flow on every day) in 1981-2010 when it has at
#                    least 20 there, else over its complete years in its record, else over every
#                    measured day
#   segment_routed   the published discharge/fwa/v1/segment_daily normal at the frame's
#   segment_balance  linear_feature_id (wet_segment_daily()), by day of year as above: routed
#                    PCIC and the water balance, as published
#   segment_pick     the published source pick takes there (the owner's choice, 2026-12-15),
#                    except where that is the balance at one of the fit's calibration gauges,
#                    whose published days are the gauge's own observed shares and shape: there the
#                    balance's days are rebuilt from the fit's held-out monthly shares (cv_share,
#                    cv_aet-<AET>.rds) laid on its held-out daily shape (cv_shape_daily.rds), what
#                    a reach with no gauge gets. The fit is the one the published build names.
#   theta is each series over its own mean on the station's calendar, so a series' scale cancels
#   and only its shape counts.
# Held out. Each station's series is built once from its whole record. Each truth year's
#   1 March - 30 November observed days are hidden (the season shape of
#   scripts/temp_fill_validate.R), every form is fitted again on the station's other observed
#   days, run over the whole calendar, and the hidden season scored: daily RMSE and bias, and its
#   GSDD (gsdd_year(), taken from scripts/temp_fill_validate.R) against the observed year's.
# Read set. A station-year is read when the record left after its season is hidden has at least
#   365 observed days (wet_temp_fill()'s min_days), its station has measured flow, its season's
#   measured flow has at most 10 % of its days (27 of 275) from gauge_normal (so a 2025 year is in
#   where provisional flow covers it), its segment has a segment_pick value, and the observed year
#   and every run the verdict reads (a2s_3, a2s_5, and each flow form on measured and on
#   segment_pick) have a GSDD. The rest are counted by reason.
#
# The statistic, for each form and input: the mean, over stations, of the station's mean absolute
# GSDD error over its read truth years (degC-days), tb_statistic()'s.
#
# 1. The best form without flow is the lower of a2s_3 and a2s_5 (a2s_3 when they are equal at one
#    decimal).
# 2. Flow explains when some flow form on measured flow beats that best form by at least 10
#    degC-days.
# 3. A reach can use it when some flow form on segment_pick flow beats it by at least 10.
# 4. A flow form qualifies when it beats it by at least 10 on measured flow and on segment_pick
#    flow alike. The reach model (#214) starts from the qualifying form with the lowest
#    segment_pick score, the one with fewer parameters when two are equal at one decimal. With
#    none, it starts from the best form without flow, which is a2s_5 only when a2s_5 beats a2s_3
#    by at least 10.
# 5. A difference exactly on 10 counts.
#
# Printed beside the rule and deciding nothing: daily RMSE and bias; gauge_normal, segment_routed
# and segment_balance as published, on the read station-years they have; every form fitted to the
# whole record
# (in sample), with a2s_3 on the baseline's truth years, which must give the baseline benchmark's
# 97.5 degC-days; held-out a2s_3 beside the hidden-season open-loop score of
# scripts/temp_fill_validate.R on the station-years both have; and the statistic by WSC
# sub-drainage, lake outlet, glacier cover and HYDAT's regulation flag.
#
# Recovery first. This script refuses to score unless data/checks/temp_flow_recover.txt is HEAD's
# copy, says PASS, and names the md5 of the code as this run loaded it. The recovery is
# scripts/temp_flow_recover.R: the forms fitted to stations simulated on real air and flow from
# known parameters.
# ---------------------------------------------------------------------------------------------
