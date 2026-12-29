# The seasonal form and groundwater traits on the temperature baseline's holdout (#342, backlog move 45)

## Outcome

Two ways to better predict a stream's temperature where there is no record were tested at the whole-station baseline's 209 held-out gauges, each under a rule committed before any of its scores. Neither is taken, so the reach model starts from the three-parameter form and the baseline's eight traits. air2stream's seasonal form (#331) gains too little where glaciers feed the stream, the one group that could adopt it. Neither measure of groundwater (#333), a gauge's own baseflow index or the published low-flow share, changes the error by as much as 1 °C-day. The floodplain trait (#332) was taken out at the gate: the published layers cover the whole basin of 40 of the 209 stations and the owner asked for 100. The findings are in [`research/station_temperature_fill.md`](../../../research/station_temperature_fill.md) and, for what a new trait on every segment would take, [`research/catchment_traits_segments.md`](../../../research/catchment_traits_segments.md).

What was learned about the method: an interval over resampled stations holds the training set fixed, so it cannot show that a gain leans on a few stations' fits. The gain outside the glacier group looked firm by its interval and fell under the margin once two stations' fits were out of the training.

## Measurement

GSDD error in °C-days, the regression on catchment traits; a gain of 10 in both pools was asked for.

| test | stations | gain, blocked | gain, leak-free | outcome |
|---|---|---|---|---|
| seasonal form, glacier cover 1 % or more | 52 | 5.2 | 4.6 | not taken |
| seasonal form, every other station (could not adopt it) | 157 | 15.9 | 15.6 | read beside the rule |
| the gauge's baseflow index as a ninth trait | 188 | −0.9 | −0.9 | does not pass |
| the published low-flow share as a ninth trait | 207 | 0.8 | 0.8 | does not pass |

- **The outside gain, corrected in review.** The first write-up called it a finding. With the two largest fitted swings (08HA002, 29.5 °C; 08MH149, 19.0 °C; the median is 2.6) out of both forms' training it is 9.3 and 9.0, and out of the seasonal form's alone 7.3 and 6.7. At the 96 natural stations it goes from 10.8 and 10.4 to 3.3 and 2.8, or −1.3 and −2.0.
- **Low-flow share at three gauges.** The frame's segment there is a side channel or a connector; with the river's own segment the gain is 0.5 in both pools, not 0.8.
- **Recovery.** On simulated stations the rule took the seasonal form in the group at swings of 3 and 6 °C and not at 1.5.
- **Plants.** A column of noise gained 0.4 and 0.1; one that lifted the intercept's held-out explained variance from 0.33 to 0.57 gained 14.0 and 15.2.
- **A slip, disclosed.** A trial of the scoring script read 29 real station-years before the recovery had passed. The rule was already committed and nothing in it or in the recovery's settings changed after.
- **Review.** Four rounds; every round after the first found a defect inside an earlier fix, all in wording or in what a check promised, and the last two were enumerations (`review-verdict.md`). No verdict and no number in a report changed.

## Evidence

- Reports: `data/checks/temp_seasonal_recover.txt`, `data/checks/temp_seasonal.txt`, `data/checks/temp_trait_candidates.txt`, `data/checks/temp_holdout_sensitivity.txt`. The two scoring reports are byte-identical on a rerun from their caches, and the sensitivity report on a second full run.
- Run logs: `data/logs/342/*`
- Rules registered at 8d7ac6f4 (seasonal) and 672d2980 (traits)
- Follow-up: #401, the seasonal form on data not yet scored

## Owed

- [ ] Write into the kriging move's issue (#239) which form's parameters the kriging predicts, and on which stations, from Phase 1's outcome

Closed by: the pull request for branch 342-backlog-move-45-the-seasonal-form-floodp
