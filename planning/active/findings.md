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

**Small creeks are in few places.** PSF's 68 test sites on orders 1 and 2 are in 8 drainage groups: 27, 27, 5, 3, 3, 1, 1, 1. They are on 54 distinct reaches. 50 of them were collected by Fisheries and Oceans Canada. 21 stand on an assumed clock, which moves a daily mean by about 0.06 °C or less on 95 days in 100. Most of their seasons are 2020 to 2024.

**PSF stations close together.** 72 pairs of the 345 are within 0.5 km, 51 share a reach with another. Repeats by readings are already out, so these differ.

**Time.** `bam()` (mgcv 1.9.3) with a term per station, 627 made-up station labels and 1,373 coefficients: 7 processor seconds on 213,417 rows (every fifth day). Without the station terms: 5 seconds on 1,067,085 rows. Nothing was scored.
