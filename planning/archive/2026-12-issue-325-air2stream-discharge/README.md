## Outcome

air2stream's five forms (Toffolon and Piccolroaz 2015, Table 2) were scored at the whole-station baseline's temperature stations. Each truth year was held out and the forms refitted, under a rule registered before any fit (`scripts/temp_flow.R`'s header and `scripts/temp_flow_rule.R`, at b71536b0; threshold 10 °C-days of GSDD error, the owner's). Flow explains nothing under that rule. The best flow form beats the best form without flow by 0.7 °C-days on measured flow and loses on modelled flow, so the reach model (#214) starts from the three-parameter form `wet_temp_fill()` already fits. Step 3, the discharge form in the trait baseline, was filed as decided (#328) and closed as not planned, because the verdict says flow does not help. The write-up is `research/station_temperature_fill.md`, "Does discharge explain the miss?".

Two things were learned along the way:
- The plan review found that the published water balance at a calibration gauge is that gauge's own observed shape. The owner chose to rebuild it from the fit's held-out shares and shape there. In the event, routed PCIC is the pick at 205 of the 209 station segments, so the rebuild reached 3 stations.
- The branch's code review ran five rounds. Rounds 2 and 3 found gaps inside the previous round's guard fixes, all of one mechanism: a guard token named what a result was built from (a hand-kept file list, a release, a manifest time, a version string) while the code read the live thing. Round 3 enumerated every code and data read; round 4's re-walk left one read uncovered (the published parts, now held to their manifest before and after the read); round 5's enumeration found none.

## Measurement

Held out a year at a time, 780 station-years at 133 stations. The figure is the mean over stations of each station's mean absolute GSDD error, in °C-days:

| Form | Flow input | Error |
|---|---|---|
| a2s_3 | none | 131.4 |
| a2s_5 | none | 126.0 |
| a2s_4 | measured | 128.3 |
| a2s_7 | measured | 128.5 |
| a2s_8 | measured | 125.3 |
| a2s_4 / a2s_7 / a2s_8 | segment pick | 134.3 / 131.5 / 132.1 |

- Daily RMSE falls from 1.30 to 1.12 °C on measured flow, while GSDD error falls 6 °C-days.
- In sample, a2s_8 on measured flow is 101.4 against a2s_3's 116.8 on the same years, so most of the in-sample gain does not survive a held-out year.
- In sample, a2s_3 reproduces the whole-station baseline's benchmark, 97.5 on 889 truth years.
- Held out, a2s_3 equals the fill validation's hidden-season open loop to 0.1 in the mean.
- The recovery on 30 simulated stations passed: flow was found where it drove the water (by 23.0) and nowhere else, and a seasonal truth was credited to a2s_5.

The wrong turns, in order:
- The first recovery failed because the parent process had not compiled the run.
- The second failed on 08MG022, whose provisional discharge is 0 on all 1,400 of its days; such a record now counts as no flow.
- Each of review rounds 1–4 changed code the scores depend on, so the inputs, the recovery and the scores were rebuilt each time. Two scoring runs were stopped part-way because their code was being fixed.
- The final scores took 82 minutes on 8 workers. Only a2s_8 moved from the first run (a2s_3's registered starts added), by at most 0.4, and the verdict did not change.

## Evidence

Run logs: `data/logs/325/` in the main checkout (`inputs_run*`, `recover_run*`, `score_run*`). Reports: `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt`, each byte-identical on a rerun from its cache.

Closed by: the pull request for branch 325-air2stream-with-discharge-at-the-gauges
