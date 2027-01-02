# Findings — A first estimate of growing-season degree days for every reach in the Skeena (#427)

## Issue context

**If we do it:** every stream reach in the Skeena gets a first estimate of its growing-season degree days, with the error stated, so any species' requirement can be laid over it afterwards. **If we never do:** the method stays tested at stations only, and nobody can look at a reach between them.

## Problem

The pieces for a prediction at any reach are built: catchment traits, daily air temperature, and degree days from a daily series. They have been run together at stations to score the method, never over a whole region. #214 is the roadmap to every reach in BC.

## Proposed approach

The Skeena, all of it: about 270,000 Freshwater Atlas reaches. It has 25 federal stations with water temperature, 17 of them in the scored set, and stream loggers in the Upper Bulkley.

1. Train on every public station we can use, about 256: the 209 scored gauges, 19 more with at least a year of days, and 28 logger sites. The scores stay those of the 209, with each station hidden in turn.
2. Predict air2stream's three settings at each reach from its catchment traits, run it on that reach's daily air temperature, and sum the growing season's degree days.
3. Keep the degree days and their error for each reach, and nothing else: no classes and no species. One example figure lays a published requirement over the map, the cutthroat trout lines of 800 and 900 degree days (Coleman and Fausch 2007, Colorado), labelled as an example from Colorado.
4. Check the result against the Skeena's own stations, each hidden in turn, and print what was missed and where.
5. Time the run and its disk use, as the estimate for all of BC.

## What it will not say

- It is a first estimate. Away from stations the method misses a season by about 290 degree days on average.
- Small headwater streams are the least certain: most stations are on rivers.
- It says nothing about salmon: no growing-season degree-day requirement has been found for them yet.

## Questions for the plan

- Which years: a recent normal, or each year on its own.

## Acceptance

- A table and a map layer of degree days and their error for every Skeena reach the method can predict, and a count of those it cannot, with the reason.
- The check at the Skeena's stations in a tracked report.
- The time and disk the run took.

Relates to #214, #425, #330


## Measured while planning, 2027-01-01

Read from the published trees as built here (catchment parts md5 `9e1dbd86`, air parts as `data/checks/air_publish_2025.txt` names them), the baseline's frame `df0de9be8a` and its stored scores, and fwapg. One-off probes, none tracked; Phase 2 and 3 measure them again.

**The reaches.** 272,621 segments have a watershed code starting 400, in 12 watershed groups (BABL, BABR, BULK, KISP, KLUM, LKEL, LSKE, MORR, MSKE, SUST, USKE, ZYMO) and one reach each in SPAT, TAKL and WORC. All are in both published trees and all have an air cell of their own, 905 cells.

| trait status | reaches |
|---|---|
| own | 257,761 |
| no watershed | 9,527 |
| another line's polygon | 5,207 |
| partial | 126 |

`area_source` is the main-flow tree's on 1,434. Lines drawn through a lake, by `waterbody_key` in the lakes layer: 20,151 of edge type 1200, 5,475 of 1450, 231 of 1300, 170 of 1475, 24 of 1400; 27 more in reservoirs. The `own` reaches are 184,222 distinct sets of polygon, basin size and air cell.

**Size against the stations.** The smallest scored gauge drains 5.35 km² and nine drain under 20. Of the Skeena's `own` reaches 27,040 drain under 0.1 km², 122,117 from 0.1 to 1, 55,482 from 1 to 5.35, 34,535 from 5.35 to 50 and 18,587 over 50: 79 % are under the smallest. The other traits are past the stations' range on under 1 % each (lake cover 0.85 %, elevation 0.96 %, glacier 0.2 %, snowmelt date 0.1 %, the rest none).

**What the regression does there.** Fitted on the 209, basin size moves the equilibrium intercept by 0.53 °C per tenfold (t 4.4), lake cover by 18.6 °C per unit share (t 4.5). Holding every trait inside the stations' range, in place of using it as it is, changes the 2016 to 2025 average by a median of +249 degree days under 0.1 km², +157 from 0.1 to 1, +55 from 1 to 5.35 and 0 above.

Used as they are, some small basins that are mostly lake or ice read up to 4,681; the highest season observed at a scored station is 4,476, the lowest 590. 1,666 of the reaches that could be predicted are past the stations' largest lake or glacier share. Over the other 230,632 the highest is 2,688, and 2 come out at 0. So holding those two shares removes the absurd values, and size needs no cap for that.

Without the 26,078 lines through lakes and reservoirs 232,298 reaches could be predicted: 48,872 drain at least as much as the smallest scored gauge, 79.0 % less.

**What hidden stations say** (stored scores, regression, whole test group hidden; positive is predicted too warm).
- By basin size: under 20 km² miss 391, lean +163 (9 gauges); 20 to 50, 293 and +129 (9); 50 to 200, 301 and +132 (41); 200 to 1,000, 307 and −134 (60); over 1,000, 272 and −4 (90).
- The 17 scored gauges numbered 08E: miss 198 on average, lean −69. 08EG016 (Kloiya River) is not on Skeena water (code 910.784071), so the Skeena has 16: miss 207, lean −70. 08ED001's reach is a line through a lake (edge type 1200). Worst: 08EC004 Pinkut Creek (regulated) −507, 08EB003 Skeena at Glen Vowell +454 (one season), 08EE003 Bulkley near Houston −352.
- Averaging a gauge's seasons: the miss of the average is 280 against 294 a season (own parameters: 63 against 97). At the 79 gauges with 5 seasons or more, 234 against 261.

**Who could train** (the table built for #425, read where it is): besides the 209, 17 gauges have a reach of their own line, the traits and at least 365 days, one of them 08LG048, whose sensor reads one value; 11 more have a year of days and under 95 % of the basin inside BC or on the grids. 44 loggers have a reach, two of them beside a gauge. So up to 209 + 16 + 42.

**Degree days, fast.** `gsdd` is too slow to call once a reach and year: 400 reaches over 10 years had not finished in 5 minutes. A compiled run and sum took 8 processor seconds for all 257,761 reaches over 10 years, and differed from `wet_temp_gsdd()` by at most 5e-13 on 30 reaches over 2 years. gsdd's rule, as read in 0.3.0.9007: 7-day means of 1 March to 30 November; a season starts where the mean first passes above 5 °C and ends where it first falls below 4 °C, or on 30 November if it never does; every such season is summed, days at or below 0 counting 0; no start gives 0. So 200 draws are about half an hour of processor time, less once repeated sets are run once.

**An existing comparison.** `research/station_temperature_fill.md`, "GSDD against the Skeena network model", already holds the station fill's degree days beside a published network model.

**The error range at hidden stations.** 200 draws of the three settings a gauge, from the regression's predictive spread with its residual correlation (intercept and slope −0.59, slope and rate 0.33), plus one of the stations' own-fit season errors, at the 889 seasons of the 209 gauges, means over gauges:

| | blocked | leak-free |
|---|---|---|
| seasons inside the 90 % range, settings alone | 89.6 % | 89.0 % |
| with the own-fit error | 91.2 % | 91.3 % |
| width of that range, degree days | 1,318 | 1,309 |
| stated typical miss, against the real one | 322, 293 | 322, 297 |

With the own-fit error it holds 94 % at gauges under 50 km², 88 % from 50 to 1,000 and 94 % over 1,000; 98 to 99 % at the 17 numbered 08E, where the stated miss is 281 to 287 and the real one 193 to 196. So the range needs no correction factor. The stated miss hardly ranks the gauges: by thirds of it the real miss is 275, 327 and 278 blocked, 260, 296 and 336 leak-free.
