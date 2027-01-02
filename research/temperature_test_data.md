# Station temperatures, the stream network and the scoring test in one download

**Verified:** 2027-01-01 · **Issues:** #425 (this download), from the roadmap #214; it rests on the whole-station baseline (#213, #294) and the logger pool (#253) · **Produced by:** `scripts/temp_dataset.R` → `data/checks/temp_dataset_v1.txt`

`water_temperature/fwa/v1/` holds daily water and air temperature at every station and logger wet reads (one gauge has no air), the province's stream network, and the holdout the baseline was scored on: one parquet file a table, a README, a manifest, and one zip of them all. Its columns are described in `inst/extdata/temp_dataset/column.csv`, which ships in the download as `column.parquet`; its README's source is beside it. The counts, sizes and checks are in the report.

## The version rule

**A published version never changes.** wet's other trees are overwritten in place inside `v1`. This one is not, because a score has to name the data it used. A correction, a later read of the archive or a new source is the next version, and the old one stays. The publish step refuses a version whose manifest is live, and puts the manifest last, after every file has been read back with no login, so a half-finished upload is never a version.

**Version 1 is the read the baseline was scored on:** the archive as read on 2026-12-03, the air read beside it, holdout frame `df0de9be8a`, the stored scores, and HYDAT 20260717. A score on version 1 and the tracked baseline rest on the same numbers, and check 8 of the report works the baseline's scores out from the files alone.

## The scoring test

- **Two sets of sites, scored apart** (`pool`): the 209 gauges of the frame on 889 seasons, which are the test, and 28 logger sites on 62 seasons.
- **Two holdouts** (`holdout`): `blocked` leaves out every site of the same test group, `leakfree` those and every connected site. `own` marks the fit to a site's own record.
- **The leave-out table covers every site, not only the 209.** A model may train on short records and loggers, and one of those beside a held-out site would give the answer away. So each of the 237 scored sites has a row against each of the 352 others.
- **Connected** is told two ways, the watershed codes and a walk down the network, and either one says yes; the report lists the pairs only one of them finds. A site with no reach is `unknown` to all, and the leak-free holdout leaves it out.

The test moves to later versions unchanged: the same gauges, groups and seasons.

## Adding a source

`tds_sources()` in `scripts/temp_dataset_lib.R` lists the sources, each with its terms, credit, link and read date. One that gives sites also has a function returning three tables, `sites`, `water` and `air`, in the columns of `tds_read_cols`. `tds_gather()` binds them and stops on a source with a field or column missing, or a site another source holds. A test adds a made-up third source and nothing else changes. A new source makes a new version, so `tds_version` moves with it.

## What is not in it

- Side channels, but for the stretches that keep a tributary joined to main flow: the network is the main-flow tree (`edge_type` tells the two apart).
- Filled gaps. `wet_temp_fill()` fills them, and a model that wants them can.
- A dataset ID keyed by scenario, forcing and source. The files are opened by name, so `wet_catalog()` does not read this tree.
- Traits and air for the other reaches, which are published already for almost all of them (`wet_segment_traits()`, `wet_air_daily()`).

## What a rebuild needs

The pinned reads, the frame, the stored scores, the loggers' cached files, the local build of the published catchment tree, cd at the version the air was read with, and a database holding the main-flow tree's area build. `tds_code_files` lists the code a build rests on, derived by test. `WET_TDS_PLANT=all` puts one fault in a copy of the files for each of the ten checks, and each has to stop on its own.

## What the review of version 1 found

Every sentence of the README and every `meaning` of the dictionary was checked against the built files, because a published version is never corrected. What it turned up that outlives this download:

- **The gauge snap chooses by drainage area alone**, and put three gauges on a neighbouring stream: 08OA003 (Premier Creek) on Sybil Creek, 366 m off, though Premier Creek's own line is under a metre off; 08NM240 (Two Forty Creek) on Two Forty-One Creek, 455 m off, its own 3 m off; and 08MH028 (the Fraser at Steveston) on Cannery Channel, whose watershed polygon is the river's. `tds_by_hand` places all three. None is a test gauge, and the build now looks for the same thing at every gauge.
- **The five averaged traits leave out what is off the water balance's grid**, which stops near the BC border and the coast. At the 11 `partial` sites under 95 % of the basin is inside BC or on the grid, as little as 46 % on it (07FD007). `glacier` and `lake_cover` are shares of the whole basin but count only what the Freshwater Atlas draws, so they read low where a basin crosses the border: the atlas cuts its lakes and glaciers there (142 lakes and 330 glaciers touch the line, and none has any area past it beyond rounding). `log_area` is the whole basin.
- **The atlas's `length_metre` is wrong at two reaches:** 868144444 reads 261,255 m for a line of 410 m, and 831802657 reads 137 m for 219 m. The download gives the line's own length. Every other reach of the network agrees within 1 m.
- **`upstream_area_ha` is far too low on some connectors** (`edge_type` 6010): the land crossed is added at the next reach.
