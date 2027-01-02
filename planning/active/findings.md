# Findings — Retrain the stream temperature models on every station we can use (#428)

## Issue context

**If we do it:** our stream temperature model learns from about 690 stations across BC instead of 209, with far more on small creeks. That gives us the best version we can build of the model that predicts every stream in the province. **If we never do:** everything we predict keeps resting on 209 federal gauges, mostly on rivers, while the records to do better sit unused.

## Stations

- 320 we already hold: federal gauges, and loggers in the Nechako and Upper Bulkley.
- 372 new ones from the Pacific Salmon Foundation (PSF) Stream Temperature Database, 110 of them on small creeks (stream orders 1 and 2), where we have 11.
- At our federal gauges, fill about 85,000 missing days from PSF's copy of the same Environment Canada readings, where the two agree on the days both hold.

## Models

- Retrain air2stream, the model we use now.
- Train a simpler statistical model on the same stations, to check that air2stream is the right choice.

## Test

- Hide each site and its neighbours in turn, and predict its growing-season degree days.
- Report rivers and small creeks separately.
- Write down how we'll choose between the models before looking at the scores.

## Done when

Both models are scored with and without the PSF stations, and one is chosen for every stream in BC.

## Credit

Results name PSF, with its citation, and whoever collected each record. No PSF records are published here.

Relates to #214, #330, #425, #427


## Measured while planning, 2027-01-02

One-off probes on the pinned reads, the station table built for #425 (manifest md5 `d483e6d552d9338c4d149061b14b14fa`), the published catchment traits as built here, and PSF's station files, list of 2027-01-01. Counts and timings only: no model predicted a station. Phase 2 measures them again.

**The federal read.** The pinned read has 303 gauges and 541,664 days; a read of 2027-01-01, cut to 2002 to 2025, has 300 gauges and 540,729 days. Every shared day is equal; the 935 days more are at the 3 gauges the later read does not list.

**PSF's stations.** 372 are usable by the count behind the issue, which needs 365 days or one complete season, 2026 included, and no traits. Inside the window 360 have 365 days or more, and none has a complete season with fewer. By trait status, of the 372: 357 own, 13 partial (under 95 % of the basin in BC or on the grids), 2 on another line's polygon. 345 can train, 104 on stream orders 1 and 2. 228 have a complete season (637 seasons), 68 of them on orders 1 and 2 (174 seasons).

| stream order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|
| can train | 59 | 45 | 56 | 63 | 56 | 56 | 7 | 1 | 2 |
| can be tested | 37 | 31 | 45 | 42 | 37 | 30 | 4 | 1 | 1 |

Upstream area of the 345: 0.11 to 146,000 km², median 40; 88 are under 5.35 km², the smallest of the 209 gauges. 81 sit lower than any of the 209 (mean basin elevation), 16 have more lake cover. Glacier cover is inside the gauges' range at all.

**What we hold.** 270 of our 353 sites have the days and the traits (226 gauges, 44 loggers; 2 of the loggers are beside a gauge), 269 without 08LG048, whose sensor reads one value. 237 are test sites. Only 1 test site and 2 training sites of ours are on orders 1 and 2. The issue counts 11: some of those are large rivers or reservoirs that a nearest-line placement put on a side trickle, some have under 365 days before 2026, some have no reach.

**Fourteen gauges with no reach** but enough days, 11 with a complete season: 08EC014, 08HA016, 08HA068, 08HD024, 08HD026, 08MA003, 08ME003, 08ME030, 08MH029, 08NK031, 08NM242, 08NM249, 08NM250, 08NN029. Ten have an area ratio outside 10 % (0.39 to 1.88), four no drainage area.

**The fill.** 84,214 days in the window at 155 stations, 66,762 of them at 113 of the 209. They would complete 108 more seasons at the 209 and give 16 sites a first one. They lift 8 sites past 365 days.

**The hiding.** 615 sites in 75 drainage groups; 465 test sites in 73. Distinct sets of left-out sites: 73 by group, 106 with connected sites too. Distance from a test site to the nearest left in training, hidden the stricter way: median 34 km with PSF's stations and 37 without; 13 km at small creeks, where 10 have one within 5 km.

**Small creeks are in few places.** PSF's 68 test sites on orders 1 and 2 are in 8 drainage groups, 54 of them in two. They are on 54 distinct reaches. 50 of them were collected by Fisheries and Oceans Canada. 21 stand on an assumed clock, which moves a daily mean by about 0.06 °C or less on 95 days in 100. Most of their seasons are 2020 to 2024.

**PSF stations close together.** 72 pairs of the 345 are within 0.5 km, 51 share a reach with another. Repeats by readings are already out, so these differ.

**Time.** `bam()` (mgcv 1.9.3) with a term per station, 627 made-up station labels and 1,373 coefficients: 7 processor seconds on 213,417 rows (every fifth day). Without the station terms: 5 seconds on 1,067,085 rows. Nothing was scored.

## Found while writing Phase 2 (2027-01-02)

- **Gauges with no reach, read against the atlas.** 18 have 365 days or more in 2002 to 2025. Nine are on a stream of their name and are used: 07FA008, 08HA016, 08HA068, 08MA003, 08ME030, 08NM242, 08NM249, 08NM250, 08NN029. Two are on one and stay out: 08NK031 (a dam's forebay) and 08ME003 (the atlas's reach is below Cayoosh Creek, 1,888 km² against HYDAT's 1,002). Seven are on no stream of their name. 08EC014, 08HD024, 08HD026 and 08MH029, in the earlier fourteen, have under 365 days in the window.
  - Areas that differ from HYDAT's at the nine: 08MA003's atlas basin (1,752 km²) takes in Beece Creek (225) where HYDAT has 1,528; 08NM242's 4.06 km² is about the sum of the atlas's Dennis Creek (1.7) and an unnamed neighbour (2.3); 08NN029's 1,300 km² looks wrong beside the atlas's 506.
- **Small creeks we hold.** Of the 11 the issue counts, several are large rivers or reservoirs that a nearest-line placement put on a side trickle (the Stellako and Quesnel rivers, Buttle Lake, Revelstoke Reservoir). The count made here, on the station table's reaches, replaces it in the issue.
- **`mgcv::bam()` labels.** With `discrete = TRUE` a random slope is named `s(a7,site)`, without it `s(site,a7)`, and `predict(exclude = )` ignores a label that matches nothing, so a typed label keeps one station's slope with no error. The rule takes the labels from the fit, and predicts with `discrete = FALSE`, since a discretised prediction can depend on the other rows asked for.
- **wet_fill_prepare()** also makes each station's smoothing fit, which this work does not use and which takes most of the time over 853 stations; the inputs script makes the calendar with it and air2stream's fit alone.

## From a reading of the scripts before the scores (2027-01-02)

A fresh reader found nothing that would make a first run wrong, and five things worth fixing, all fixed before any score:

- Kept scores were named by the code and the inputs' files, not by what was made from them, so an edit to the scoring script, or a changed database, would have reused old scores. They are now named by an md5 of everything they are made from.
- The planted leak passed if either model saw it. Both must, in every case. In a trial each did, 16 of 16.
- The leak check drew PSF's stations alone. It now takes, of each class, one site we hold and one of PSF's.
- A hidden small count came back by subtraction from another table. Stream orders 7 and over are one class now.
- **Two loggers we hold share readings.** NHG_01FW011 and NHG_01FW013, about 100 km apart, hold the same daily means to the last digit on 170 of their 754 common days, 2023-06-28 to 2024-01-26 (checked again here). The holder's record has one block under two loggers, and which it belongs to is not known. NHG_01FW013 is a test site on its 2020 season, so those days of it train under the other's number in every run. That is 1 of 474 test sites, not its scored season, and the same for both models: the rule stands as registered.
