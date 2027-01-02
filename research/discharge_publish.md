# Published discharge: where it lives and how it is named

**Verified:** 2027-01-02 ("What is published now", "How a build is checked" and the annual-pick counts under "Postgres", on the build uploaded that day: its report, its live manifest and all 760 files read anonymously, #393; "Where", the address readers start from, every file of the four trees checked there before that upload had replaced any part, and the parts it overwrote after it, #409); 2026-12-31 ("Scenarios: a tree of their own", the keys' values and the bucket's access, #398); 2026-12-28 (the depth of runoff on segments measured further down their river, against the live build, #388); 2026-12-27 ("What is published now", "How a build is checked", "Flow on segments measured further down their river" and "Postgres", the join onto a network cut from the FWA, on the build of that day, #374); 2026-12-15 ("What is published now": the live manifest and receipt read anonymously after the blended build's upload, #291); 2026-12-07 (the join onto a network cut from the FWA, "Postgres", against a local load of the 2026-10-24 build and link's minimal build, #292); 2026-12-05 (the blended BUILD, nothing uploaded, and its report, #266); 2026-11-28 (the segment chain and a BUILD rerun at 0.7.0 with nothing uploaded, and every live object checked against the manifest, #208; the naming rule restated for a second variable, a dataset with no time step and one keyed by grid cell, #216); 2026-11-27 (re-read: the live manifest and `receipt.json`, anonymously; the build report and the daily report; the load, reader, layout and check claims against the code. Not re-read: the database and reader timings, the bucket's settings and documentation, and the hydromosaic listing, which carry their own dates or none) · **Issues:** #7, #57, #59, #64, #70, #77, #88, #94, #99, #101, #102, #103, #108, #117, #160, #161, #163, #164, #165, #208, #216, #266, #274, #279, #291, #292, #364, #374, #387, #388, #393, #398, #409; fwapg#24, fwapg#25, fwapg#68 · **Produced by:** `scripts/discharge_publish.R` (BUILD and PUBLISH) → `data/checks/discharge_publish_20261019.txt`; `scripts/segment_daily_output.R` → `data/checks/segment_daily_output_20260717.txt` and `segment_daily_output_20261019.txt`; `scripts/wb_release_changes.R` → `data/checks/wb_release_changes_20261019.txt`; `scripts/discharge_network_join.R` → `data/checks/discharge_network_join_20260717.txt`; `scripts/segment_depth.R` → `data/checks/segment_depth_20260717.txt`; plan-mode discussion on #7 (`planning/archive/2026-10-issue-7-publish-discharge/findings.md`). Each earlier build's history is in its issue's archive README.

## What is published now

The live manifest is `https://fresh-bc.data.a11s.one/discharge/fwa/v1/manifest.json`, or the same file at the bucket's own address, `https://fresh-bc.s3.us-west-2.amazonaws.com/discharge/fwa/v1/manifest.json` ("Where", below). It names the build of 2027-01-01 (UTC), uploaded on 2027-01-02 (#393): wet e482b727, segment table 84e71f1b, daily table 4270ff77, fit 20261019 of province run `47d09f623f` (scoring code `7dd01a127ea7e09de4b6a9da82e26de9`), crate 0.29.0, written with arrow 25.0.1 and duckdb 1.5.6. The balance is fitted on HYDAT 2026-10-19, with a gauge partway up its polygon taking its depth over its own area (`research/water_balance_method.md`, section 0). 303 of the 512 parts changed, and every file was checked through an anonymous read of the public manifest.

It holds the `historical` scenario in 512 parts, 33.43 GB:

| dataset | parts | rows | GB |
|---|---|---|---|
| `segment_monthly` | 43 | 102,790,688 | 1.16 |
| `watershed_monthly` | 24 | 41,904,356 | 0.73 |
| `segment_daily` (one per watershed group and source) | 445 | 2,886,046,240 | 31.54 |

The largest part is `wet_balance` SETN in `segment_daily`, 373 MB. Beside the parts are `receipt.json` and the `fit/` files (247 of them, 1.46 GB: the refit's `fits.rds` and 246 group samples). The parts' digest is `fad0752471d0bd5c933b0f5a55744492`.

The sources, as the manifest's `sources` entries record them:

- **`pcic_routed`:** `pcic.discharge_monthly`, run PNWNAmet historical 1981–2010, built by fwapg at 5d50cc1 (40,524,444 rows over 3,377,037 segments, total 179,854,603.510890 m³/s). That is fwapg#24's rebuild, which places the Nechako Reservoir.
- **`wet_balance`:** the fit of release 20261019 on province run `47d09f623f`, the zone adjustment blended across zone lines, with `cfu` actual evapotranspiration, which the BUILD refuses to change until the manifest's `wet_balance` description, the README and this file are rewritten for the new one (#85). The description says the adjustment is blended and gives the band; `fit/`'s says the samples' zone shares, and those shares times annual P, are blended.

**Against the build before it** (wet 79ce4296, live from 2026-12-27 to 2027-01-02, fitted on HYDAT 2026-07-17; `data/checks/wb_release_changes_20261019.txt` and the two manifests):

- **Flow hardly moves.** The annual depth of runoff changes by a median of 0.01 mm, in absolute terms, over 3,223,412 watersheds. 14,808 (0.46 %) move by more than 1 % and 1,390 (0.04 %) by more than 10 %; the largest change is 17.7 mm. At the seven major rivers the output report scores, modelled over observed flow reads the same to two decimals.
- **The default source moves on 27 of 4,532,843 segments**, 21 to the balance and 6 to routed PCIC, in seven watershed groups.
- **The 303 parts that changed are 24.4 GB:** every balance part, monthly, daily and per watershed, and the ten routed parts (three monthly, seven daily) that hold one of those 27 segments. The other 209 are byte-identical. Of the 247 fit files only `fits.rds` changed. Routed PCIC, the main-flow tree and the lookup are the same, by fingerprint and md5.

The articles' bundles, and the reports that read the published tables, still stand on that build or an earlier one. #423 reruns the bundles and most of the reports, and names the rest as records of the build they read.

That earlier build brought `area_source` and the balance's flow over the segment's own area on the segments measured further down their river (#374, below). Against the one before it (wet a1f0a66c, 2026-12-05), no `pick`, depth, coverage, period or routed flow differs, and the balance's flow is the earlier one times the two areas' ratio on 699,400 monthly and 19,637,000 daily rows (`scripts/segment_flow_compare.R`, `data/checks/segment_flow_compare_20260717.txt`). The build before that (wet a0318b7, 2026-11-15) had the zone adjustment as a per-zone indicator; the blend moved the default pick at 10,656 of 4,532,843 segments (`data/checks/wb_refit_changes_20260717.txt`).

**What a build costs.** The BUILD took 4 h 47 min on two worker processes, comparing 27,113,574,390 values, each 0 differing (the table below), and wrote about 35 GB; the one before it took 4 h 17 min on four. The upload of 24.4 GB took 2 h. The daily table took 9 h 42 min on two workers, after a first run on four was stopped with the machine out of memory; the one before it took 172 minutes on four. A worker needs up to about 8 GB, so set `WET_WORKERS` by the free memory, not by the processors. The daily table's merge writes a second copy of every piece before the script removes the pieces, so have about 85 GB free. `WET_DAILY_REUSE=1` takes up a run that was cut off: every piece is worked out again and a kept one is used only where each value is equal, at about a quarter of the cost.

A PUBLISH uploads only the parts whose live ETag is not already their md5. It runs from a commit holding the BUILD's report, which it reads at HEAD, and refuses when any file under `R/` or `scripts/` changed since the build's commit (no exclusions), so a branch's upload runs before `main` is merged into it.

## Naming: one identifier per dataset

A dataset ID is `<variable>/<network>/<version>/<unit>_<timebase>`. The first is `discharge/fwa/v1/segment_monthly`. Every other name comes from the ID by one rule:

| where | name |
|---|---|
| S3 prefix | `s3://fresh-bc/discharge/fwa/v1/segment_monthly/` |
| manifest | `s3://fresh-bc/discharge/fwa/v1/manifest.json`, one per variable, network and version |
| `wet_catalog()` `dataset` column | `discharge/fwa/v1/segment_monthly` |
| crate schema | `crt_schema_conform(df, "nge", "discharge/fwa/v1/segment_monthly")`, at `inst/extdata/schemas/nge/discharge/fwa/v1/segment_monthly.yaml` |
| local build | `data/publish/discharge/fwa/v1/segment_monthly/` |
| Postgres | `discharge.fwa_v1_segment_monthly`: the variable becomes the schema, and the rest is joined with `_` |

Each level means one thing:

- **`<variable>`:** what is measured. `discharge`, and `air_temperature` (#216: a copy of cd's daily ERA5-Land air temperature for the cells Freshwater Atlas segments read, keyed for the FWA so it is read with this tree's tooling; cd still publishes the cube itself, see `research/air_temperature_segments.md`). Later `water_temperature` and `oxygen_saturation`, which are hydromosaic's `water_temp` and `DO_sat`. Never a bare `temperature`, which would not say which.
- **`<network>`:** the hydrographic network the rows are keyed to. `fwa` (BC Freshwater Atlas: `linear_feature_id`, `watershed_feature_id`). A national product would be `chn` (NRCan's Canadian Hydrospatial Network). The network decides the ID columns and the coverage, so two networks can never share a dataset. One exception, decided for #216 (crate's `decisions/nge/20261127_air_temperature_fwa.md`): `air_temperature/fwa/v1/cell_daily` is keyed by ERA5-Land grid cell, because it holds only the cells FWA segments read, is reached only through `segment_cell` under the same manifest, and is rebuilt with it.
- **`<version>`:** the schema version. Data are rebuilt and overwritten in place within a version. It bumps only when a column is renamed or changes meaning, and then v2 lands beside v1. Mending the rows where a column is not what it is published as is a correction inside the version, by the rule in crate's note on dataset IDs: the column's name, type and units stay, every other row keeps its value, and the mended rows can be told apart in the data. The first is the catchment tree's upstream area (#373).
  - **Decided for v2 (#71, 2026-10-14):** `pick` is renamed `is_default` when a v2 is cut for another reason, not on its own, since a rename alone would move the S3 prefix, the crate schema, the Postgres table and fresh's query. `is_default` follows fresh's `is_`/`has_` pattern; `q_pick` was set aside because under the product's `<quantity>_<unit>` pattern (`q_m3s`, `runoff_mm`) it reads as a flow.
- **`<unit>_<timebase>`:** the feature a row describes and the time step of its values. A dataset with no time step names what a row maps to in the second word: `air_temperature/fwa/v1/segment_cell`, a segment's cell (#216).
  - `segment_monthly`: one row per FWA segment and calendar month, a mean over a period, with month 0 the annual.
  - `watershed_monthly`: the same per fundamental watershed.
  - Seasons are averages of months.
  - A daily or per-year product gets its own dataset (`segment_daily`; later `segment_yearly`).
  - **`segment_daily` (decided in #70, published since #99):** one row per FWA segment, source and day of a 365-day common year (`doy` 1–365, 29 February folded into 28, the `doy` convention of `wet_flow_window()`), the mean flow of that day over the period, in `q_m3s` and `runoff_mm` (mm/day) as the monthly rows; no annual row. For the balance the days are the published months laid out with the within-month shape `scripts/wb_shape_daily.R` ships (`q[d] = Q[m] · n[m] · w[d]`), so a calendar month's days average to its `segment_monthly` row, and its daily depths sum to the monthly depth except in February (28 of the month's 28.25 days). For routed PCIC each day is routed from fwapg#25's sub-basin climatology (`pcic.subbasin_daily`, `cdo ydaymean`, 366 bins folded to 365 by `n_days` before routing) and the segment's weights (`pcic.segment_weights`), then clamped at zero and rounded to 5 decimals as fwapg makes its months (`wet:::wet_routed_days()`), so a month's days need not average to its published month (see "Routed days, against fwapg's months" below). Weeks (fixed day-of-year bins, fwapg#25) and month-day windows are derived on read (`wet_flow_window()`), never stored. Built by `scripts/segment_daily_output.R`; schema crate#33.

## Layout: Hive keys, then part files

```
discharge/fwa/v1/segment_monthly/scenario=historical/forcing=PNWNAmet/source=pcic_routed/part-100.parquet
discharge/fwa/v1/segment_monthly/scenario=historical/forcing=climr/source=wet_balance/part-100.parquet
```

Flow under an emissions pathway is a tree of its own, `discharge_scenario/fwa/v1`, laid out the same way (below).

| key | meaning | values |
|---|---|---|
| `scenario` | the emissions pathway | `historical` here; `rcp45` and `rcp85`, later `ssp245` and `ssp585`, in `discharge_scenario/fwa/v1` |
| `forcing` | the climate data that drove the estimate | `PNWNAmet` (PCIC's historical run); a GCM spelled as PCIC spells it (`MPI-ESM1-2-HR`); `climr` (the balance's 1981–2010 normals); `ensemble` (the median of a pathway's models, in `discharge_scenario/fwa/v1`) |
| `source` | who produced the estimate, and by what method: `<group>_<method>` | `pcic_routed` (PCIC's Raven routing over VIC-GL, placed on the FWA by fwapg#6), `wet_balance` (wet's open water balance), `pcic_gridded` (PCIC's gridded runoff and baseflow accumulated down the FWA by wet, in `discharge_scenario/fwa/v1`), later `poisson_<method>` (Poisson Consulting) |

- **Why two keys, `scenario` and `forcing`.** PCIC's projections are 9 GCMs × 2 SSPs. With one key the GCM would have to be parsed out of a string, and GCM names contain hyphens. As two keys they match hydromosaic's own `(scenario, model)`.
- **Why `forcing` and not `model`.** "Model" would be confused with the hydrology model, which `source` already names.
- **`climr` names the balance's climate input**, not every input: its actual evapotranspiration is `cfu` (CGIAR floored by Fu-Budyko), chosen by #15 and decided again on HYDAT 2026-07-17 (#81) and on HYDAT 2026-10-19 (#393). The manifest's source description gives the whole recipe.
- **`period` is a column, not a key.** In `historical`, routed and balance rows are both 1981–2010. A part of the scenario tree holds four periods.
- **Sources share one dataset**, so one read returns them side by side for the same segment, and reading one directory returns one source. The partition keys live in the path and are dropped from the file columns.
- **In v1, `pick` is unique per (scenario, feature, month).** `wet_db_load()` refuses a load that breaks this. In the scenario tree it is unique per (scenario, period, feature, month), and `wet_db_load()` holds a load from that tree to that.
- **`pick` is a relation across sources.** It is TRUE on the default source for a segment (`wet_source_pick()`). It is computed across every source of a scenario, so it spans `forcing` in `historical`. A rebuild of a scenario therefore rewrites every source's part files, and a new source (Poisson) means a rebuild.
- **`part-<code>.parquet`** holds one FWA top-level drainage in a monthly dataset: the first field of `fwa_watershed_code`. For example 100 is the Fraser, 200 the Mackenzie (Peace and Liard), 300 the Columbia, 900–960 coastal, and 999 spans 246 watershed groups. The manifest labels each code. Readers go through the manifest, not file names.
- **`watershed_group_code` is a column, and rows are sorted by it**, with row groups of about a watershed group's size. A read filtered to one group then skips the other row groups on their statistics, without a join to the FWA.
- **A daily part holds one watershed group** (`part-<GROUP>.parquet`, decided at #99's plan gate, 2026-10-20). At about 28 times the monthly rows a part per drainage would reach about 6 GB (the balance's part-200), past S3's 5 GB single PUT, which is what lets each part's ETag be its md5. A part's rows are sorted by segment and day, in row groups of 2,048 segments' days, so a read of a few segments skips most of its group's part. `wet_segment_daily()` needs `groups` to read the parts and opens only those groups'; the manifest labels each daily code with its group's name.

## Scenarios: a tree of their own

Mean flow under an emissions pathway is `discharge_scenario/fwa/v1/segment_monthly`, with its own manifest and receipt (the owner, 2026-12-31, #398; crate's `decisions/nge/20261231_discharge_scenario_fwa.md`). Until then this file planned projections as more partitions of `discharge/fwa/v1/segment_monthly`; none was ever published. The reasons:

- **A tree is published whole.** One manifest lists every part, and a PUBLISH deletes what it does not list. In one tree, every later build of the past would have to carry the scenario parts, which it does not make, or remove them.
- **The default row's rule differs.** A scenario holds several periods, so its default is one per period.
- **It can be withdrawn** without touching the flows people already read.

`forcing=ensemble` is the median of the pathway's models, each month and the year taken apart, and is the default. It was published on 2026-12-31. The tree's contents, limits and checks are in [`pcic_scenarios.md`](pcic_scenarios.md).

## Where: `s3://fresh-bc/`, not a new bucket

- **fresh-bc holds freshwater data for BC.** The bucket's own documentation sends *published* datasets to `stac-*-bc` buckets, but those are STAC catalogues, and this is not one.
- **Variable-first prefix.** The same doc scopes fresh-bc prefixes by producer (`bcfishpass/`, `fwapg/`) so they do not become dumping grounds. `discharge/` is a variable instead, chosen so that discharge from several producers sits in one place, with the producer in `source`. The exception is recorded in the bucket's documentation, where the policy change that opens the prefix is also tracked.
- **Access.** Anonymous `s3:GetObject` on `discharge/*` and, since 2026-12-31, `discharge_scenario/*`, and no `s3:ListBucket`. Readers therefore use `manifest.json`, which names every key, rather than globbing.
- **Two addresses, one set of files** (#409). Readers start at `https://fresh-bc.data.a11s.one/`, where wet's defaults point and a download costs the publisher nothing up to 1 TB a month. It serves the bucket's own objects: keys, sizes and ETags are the same, and on 2027-01-02, before that day's upload had replaced any part, every file the four manifests list (760, 323, 247 and 15) matched its size and md5 there. The bucket's address, `https://fresh-bc.s3.us-west-2.amazonaws.com/`, still answers, and each of wet's options takes it.
- **The readers' address keeps no copy between requests.** Its cache setting is the delivery network's "CachingDisabled" (shortest, default and longest time kept all 0; read 2027-01-02), and three reads in a row of one part of each tree were each passed to the bucket. The upload of 2027-01-02 showed the same: within an hour of it, every one of the 303 parts it overwrote matched the new manifest there, and all had been asked for at that address earlier the same day. If copies are ever kept there, a read after an upload could pair a new manifest with an old part, so parts need a cache header, or the copies a clearing after each upload, before readers stay on it.
- **The publish scripts stay on the bucket's address**, for which parts are live and for the check after an upload, so that check does not depend on the setting. The publish reports therefore name the bucket's address; a bundle or another report names the one it was made from. `wet_catalog_same()` is how the code says the two are one tree.
- **The manifest is rewritten whole by each publish**, from one local tree, so that tree must hold every scenario meant to stay published. Its `sources` entries carry what each source's rows were built from, and each dataset names its crate schema at a crate release.
- **Overwrites.** Bucket versioning is on (read 2026-12-31; it was suspended when read on 2026-10-24), and a lifecycle rule on each published tree's prefix removes a replaced version after 30 days. So a republish keeps the bytes it replaces, and their storage, for that long; an anonymous reader gets the current version alone. A bucket lifecycle rule moves objects to Standard-IA after 30 days. Losing a replaced build after its 30 days is acceptable because every file is rebuilt from code and inputs, and the manifest records the wet commit, fit release and routed-table fingerprint that built it.

## Beside the parts: the receipt and the fit

A build lists two more kinds of file beside its parts, both written by the BUILD and named in `manifest.json` with their bytes and md5, so PUBLISH uploads and verifies them as it does the parts:

- **`receipt.json`**, the build's provenance record in crate's shared shape (`crate::crt_receipt_write()`, crate#43): the output (`discharge/fwa/v1`), the recipe (the full wet commit; the settings and inputs `inst/receipt/discharge_fwa_v1.yaml` declares: the crate release whose schemas the parts conform to, the province run, the fit as `<release>/<scoring md5>`, the HYDAT release, routed PCIC's monthly and daily fingerprints and the fwapg commit that built them, and since #374 the md5s naming the main-flow tree, the lookup and the segments measured further down their river) and its `recipe_id`, each file's bytes and SHA-256, row counts per dataset, and the context (time, toolchain; no host, since it is published). The manifest's `receipt` entry carries its `recipe_id`, and `wet_db_load()` records that id beside each part it loads. Compare two builds' receipts with `crate::crt_receipt_compare()`: identical when recipe and every file agree. No table is fingerprinted (the daily dataset's 2.9 billion rows are past crate#50's limit) and no tolerance is declared, because a rerun on the same inputs and software writes the same bytes (#76). The receipt sits **beside** the manifest, not in its place: the manifest stays the catalog at `manifest_version = 1`, so a wet installed before it still reads it, and its md5s stay the S3 ETags the verification checks; a receipt holds SHA-256. The receipt's bytes change with every BUILD (its time), so no PUBLISH skips it, and it is served `no-cache`. The live one has `recipe_id` `84804592002d385b0dc04218949026970afbeaa40aaffec8b6df446ff4d2eb41`; crate hashed the 759 files it lists in 202 s.
- **`fit/`**: the shipped fit (`fit/fits.rds`) and each watershed group's sample of the province run's layers (`fit/sample/part-<GROUP>.parquet`, all 246 groups, each read back `identical()` to the rds it was written from), with the fit's release, province run, scoring code, a description of the data the samples derive from and a citation in the manifest's `fit` entry. `scripts/segment_group.R` rebuilds one group's balance rows and pick from them on any machine with fwapg (`research/segment_group.md`).

`wet_catalog()` returns both as attributes (`receipt`, `fit`), `NULL` for a build published without them. The parts' digest (`tree parts md5`, `wet_catalog_digest()`) covers the parts alone, so the vignette data guards and the departure reports that hold it do not move with these files. The report gives the fit and receipt their own lines (`tree fit and receipt md5`, the receipt's `recipe_id`), which PUBLISH requires of a committed report as it requires the parts' digest.

## How a build is checked

The BUILD reads every written part back and compares it, value by value, with what it was built from (`wet_values_compare()`). It reports compared, differing and largest difference for each check, and fails on any difference. Row and `pick` counts alone would not see a value that moved. Every published flow (`q_m3s`) is checked against its source. Of the other columns, the segment parts' `runoff_mm`, `coverage`, `area_source` and `pick` are checked against the segment table, and `runoff_mm`, `area_source` and `pick` are made again from the parts and the rule restated (`scripts/segment_flow_check_lib.R`, #374), which shares no derivation with the tables' code; `period`, `watershed_group_code` (filled from fwapg and checked only for NA), and the watershed parts' `runoff_mm`, `coverage` and `bc_fraction`, are not checked value by value.

The live build's checks (`data/checks/discharge_publish_20261019.txt`):

| check | compared | differing | largest difference |
|---|---|---|---|
| routed months 1–12 = fwapg's `pcic.discharge_monthly` (run PNWNAmet historical 1981–2010) | 40,524,444 | 0 | 0 |
| routed month 0 = mean of its 12 months | 3,377,037 | 0 | 9.1e-13 m³/s |
| balance (13 months) = the fit's `output/` through `fwa_streams_watersheds_lut`, over the segment's own area where it is measured further down its river; on `q_m3s`, and on `runoff_mm` and `coverage` as they are | 58,889,207 each | 0 | 0 |
| segment parts = the segment table, on each of `q_m3s`, `runoff_mm`, `coverage`, `area_source`, `pick` | 102,790,688 | 0 | 0 |
| segment `runoff_mm` = the row's flow over the area it stands on | 102,790,688 | 0 | 3.0e-8 mm |
| segment `area_source` and `pick` = the rule's, made again | 102,790,688 each | 0 | 0 |
| watershed parts = the fit's `output/` | 41,904,356 | 0 | 0 |
| daily routed days = routed again from `pcic.subbasin_daily` and `pcic.segment_weights` (one sum per distinct upstream set, not the build's path), after rounding | 1,232,618,505 | 0 | 0 |
| daily balance = the fit's `output/` months laid on `shape_daily.rds` through the lut | 1,653,427,735 | 0 | 0 |
| daily balance, plain mean of each month's days = the `segment_monthly` parts | 54,359,268 | 0 | 3.6e-12 m³/s |
| daily parts = the daily table, on each of `q_m3s`, `runoff_mm`, `coverage`, `area_source`, `pick` | 2,886,046,240 | 0 | 0 |
| daily `runoff_mm` = the row's flow over the area it stands on | 2,886,046,240 | 0 | 2.3e-10 mm |
| daily `area_source` and `pick` = the rule's, made again | 2,886,046,240 each | 0 | 0 |

The routed months' total, rounded to 1e-6 m³/s per value, equals the table's fingerprint (179,854,603.510890 m³/s). The scaled flows and the depths made again meet within a relative 1e-12. Two checks meet within a relative 1e-9 because each compares a mean recomputed another way: routed month 0 against the mean of its twelve months (R's `mean()` and a sum over 12 round differently in the last bits), and each balance month's day mean against its published month. Every other check is exact (the routed days after rounding, below). The lut join re-does the segment table's join, so it catches indexing errors, not errors in the lut itself. No routed day sat one rounding step from its recomputation at a tie.

The segment-discharge article reads its routed values at the calibration gauges, every segment's `pick` for its map, and the Bulkley segments' months and days from the published parts, in three bundles (`segment_values.rds`, `segment_map.rds`, `monthly_values.rds`). The three scripts that build them (`data-raw/segment_vignette_data.R`, `segment_vignette_map.R`, `monthly_vignette_data.R`) refuse unless the committed publish report names the live build with no check failed (`vd_published()`). The report records `tree parts md5`, the digest of its own tree (`wet_catalog_digest()`: md5 of the sorted `<key> <md5>` lines), and its live-build line ends in the live parts' digest; both must be the live manifest's. PUBLISH uploads a tree only under a committed report naming that tree's digest, and after the upload writes the live-build line from the verified manifest (`publish_report_live()`), leaving the report for a commit, so no BUILD follows an upload. A tree rebuilt at the report's commit from other inputs can therefore neither be uploaded nor read under the older report. `segment_vignette_data.R` also refuses unless each gauge's routed value equals fwapg's mean of twelve months, and takes the segment counts from the tracked segment report, which must be identical to its copy at the commit the report's build ran at (the build reads only committed reports, so that is the report it checked). The live manifest's `segment_commit` can be earlier, because a rerun of `segment_output.R` whose parts all match the live ones is not republished.

## Routed days, against fwapg's months

Routed PCIC's days are made in wet, not read from fwapg, because fwapg keeps per-segment months and weeks but only per-sub-basin days (fwapg#25). `scripts/segment_daily_output.R` reads the run's `pcic.subbasin_daily` (13,961,436 rows and 38,146 sub-basins; 366 day-of-year bins) and `pcic.segment_weights` (3,377,037 rows) once, each held to the run's fingerprint in `pcic.runs`. It folds 29 February into 28 February by the bins' `n_days` and routes each day as fwapg routes a month, `max(Σ q_acc[upstream] + q_local · share, 0)`, rounded to 5 decimals half away from zero as Postgres rounds the numeric (`wet:::wet_routed_days()`). R's `round()` on the double can land one step away at a tie in the 15-significant-digit decimal, so `wet_routed_round()` decides values near a tie from that decimal string (probed in #99).

- **The days reproduce fwapg's months.** The `n_days`-weighted mean of a month's unclamped days, clamped and rounded, equals `pcic.discharge_monthly` on all 40,524,444 segment-months, with no difference even at a rounding tie (the script refuses any difference but one 1e-5 step at a tie, which it counts). The same held for `pcic.discharge_weekly` in five groups on an earlier fwapg build (#99's probe, not re-run).
- **The clamp, per day.** 14,577,433 of 1,232,618,505 routed segment-days are clamped at zero (1.183 %), and 53,610 of 99,306,645 mid-network, by fwapg's `qa_report_clamped.sql` definition (0.054 %). The worst day mid-network is 16 May (944 segments). The rule set before measuring (#99) was to publish whatever the daily share was and to state it as a weakness above 0.1 % mid-network; it is under. fwapg's own month and week clamp shares were last measured on the earlier build (0.978 % and 0.977 % of months and weeks, 0.049 % and 0.048 % mid-network, against 1.092 % and 0.050 % for wet's days then), and are not re-measured on 5d50cc1.
- **A month's published days need not average to its published month.** The days are clamped one by one, so where a clamp bites their mean is at or above the clamped month. A reader's plain mean of a month's days also counts the folded 28 February as one day of 28, where the month counts it by how often the period holds 28 and 29 February (37 of February's 847 day-years in 1981–2010). Of 40,524,444 segment-months, 1,908,991 (4.711 %) have a plain day mean more than 1e-5 m³/s from the published month, 1,036,583 of them in February. The largest is 197.24528 m³/s above the month, the largest below 0.12366 m³/s. Outside February the period holds every day equally often, so a plain mean there can sit below the month only by rounding (at most 1e-5).
- **The balance's days do average to its months.** They are the published months laid on the fit's daily shape, so over 38,680,224 watershed-months the day mean meets the month within 1.2e-15 relative, and the daily depths sum to the monthly depth (28/28.25 of it in February) within 1.3e-15.

## Flow on segments measured further down their river

*Built into the tables on 2026-12-27 (#374) after the count of 2026-12-22 (#364; `scripts/segment_lut_area.R`, `data/checks/segment_lut_area.txt`).*

The balance reaches a segment through `fwa_streams_watersheds_lut`, as the flow at the outlet of the segment's polygon. On 53,833 main-flow segments that polygon is on the segment's own line but coded below the segment, so the flow there was the river's further down (`research/catchment_traits_segments.md` has the why, the count by kind and size, and the area each is compared with). The owner decided on 2026-12-22 that these segments take the main-flow tree's area. The catchment tree does since #373, and the balance's flow since #374.

**The rule.** On those segments the balance's `q_m3s`, every month and day, is the flow at the polygon's outlet times the main-flow tree's area over the polygon's. `runoff_mm` and `coverage` stay the polygon's: the depth is the outlet basin's, which the scaling takes to hold upstream too. It nearly always does ("Does the depth hold upstream?", below). `area_source` reads `mainflow_tree` on those rows and `polygon` on every other row, routed ones included.

- The counts are of the build of 2026-12-27, which brought the rule. 53,800 of them have a balance row. The balance was the `pick` on 20,497 (20,496 in the live build), where its mean annual flow moved by a median of -14.3 %, by more than 5 % on 14,503, and was at least halved on 2,946.
- 33,314 published routed PCIC (33,315 in the live build) and 22 have neither source.
- Side channels and connectors off their polygon's line are not adjusted, whatever their codes: the balance is another line's flow there and is the default only where routed PCIC has none.

**Routed PCIC is not adjusted, and its flow does use this area.** fwapg shares the flow generated above each of PCIC's outlets among segments by the upstream area of their polygons (NewGraphEnvironment/fwapg#68), so on these segments routed flow is the one at the polygon's outlet too, except on the 715 of them that hold one of PCIC's outlets. The owner decided on 2026-12-26 to mend the balance now and leave routed rows as they were until fwapg's shares are mended and its runs republished (#387).

**`pick` is as it was.** It is chosen on routed PCIC's flow and the balance's at the polygon's outlet, before the balance is scaled. Read against the scaled flow, the rule would have given another default on 603 segments of that build, 600 to routed PCIC and 3 to the balance. That is #387's to settle, once both flows are at the segment.

**Does the depth hold upstream?** *Measured 2026-12-28 on the build then live, wet 79ce4296 (#388; `scripts/segment_depth.R`, `data/checks/segment_depth_20260717.txt`), under a rule registered before any depth was read (`scripts/segment_depth_rule.R`).* The shipped fit was applied to the ground above each of the 53,833 segments, found by walking the main-flow tree, and its annual depth set against the published one. Both flows are over the segment's own area, so a difference in depth is the same difference in flow. The owner's line was that a segment's own depth is worth carrying if at least 1 in 10 of the segments whose default is the balance are off by more than 10 %.

- **It is not worth it by that rule:** 437 of 19,980 are off by more than 10 % (2.2 %), and 1,070 by more than 5 % (5.4 %). Kept apart are 517 whose area is a share of a polygon by length or whose own ground is under half covered.
- Over all 52,800 segments counted, whichever source is the default, 1,292 are off by more than 10 % (2.4 %). The middle half differ by -0.1 to +0.7 %.
- The misses are where the two areas are far apart: 11.5 % of the segments whose polygon drains more than twice their own area are off by more than 10 %, and 0.3 % of those where the areas are within 25 %. By size they are most common under 1 km² (6.1 %).
- At the polygon's outlet the two ways of finding the ground, by watershed codes and by the tree, nearly always agree. At 20,366 of the 20,491 polygons a tree segment stands at the outlet, and there the two ways give an area and a depth within 1 % on 19,397. Counted only where the two agree, 2.0 % are off by more than 10 %.
- Carrying the segment's own depth would move more than 5 % of the year's water to another month on 749 of the 52,800 counted. Over all 53,800 with a published depth, those kept apart included, it would take 8 under a coverage of 0.95 and 83 up to it, and leave 4 with no value. `pick` would not move, since it is made at the polygon's outlet.

What this does not show: which depth is right. It compares two model depths and scores neither against a gauge. The control tests the tree's ground at the polygon's outlet, not at the segment; on 15,687 segments the tree counts the whole polygon at the segment, land beside or below it included, and the misses are more common there (3.8 % past 10 %, where the balance is the default, against 1.6 % where only ground from above counts), so part of them may be the tree's. The owner kept the published depth in the tables (2026-12-28, #388).

**Records of the build before.** The gauge scores (`research/monthly_error.md`) stand on the accumulated area at the gauge's polygon, not on the published segment flow (#389), so the rule moves none of them.

## Why not STAC

#1's D4 proposed a STAC Collection with the table extension. It was a proposal and never approved. For a province-wide table, STAC's spatial and temporal search does nothing: every item's footprint would be all of BC. The two jobs STAC was doing here are done by `manifest.json`:

- naming every key, so readers need no listing;
- carrying provenance: checksum, rows, build commit.

A STAC catalogue can still be generated from the manifest later if discovery through a STAC API is wanted.

## Postgres

`wet_db_load()` writes one scenario of a dataset into the table the dataset ID names (`discharge.fwa_v1_segment_monthly`). The segment table holds all rows (both sources, 13 months) with `scenario`, `forcing`, `source` and `pick` as columns. fresh joins:

```sql
select linear_feature_id, q_m3s as mad_m3s
from discharge.fwa_v1_segment_monthly
where scenario = 'historical' and month = 0 and pick
```

In the live build that subquery selects 4,532,843 rows (3,219,910 routed, 1,312,933 balance; the build report's count over its tree, which is the live one). The build before it had 3,219,925 and 1,312,918.

A table loaded from a build before 2026-12-27 has no `area_source` column, so `wet_db_load()` refuses to load this build into it and names the columns: drop the table and load it again.

`wet_segment_monthly()` reads the same table per segment and source, keyed on `linear_feature_id`; without a database it reads the parts through duckdb instead. It warns where `wet_load` records a subset for the scenario read (the table comment, which names the last load alone, answers only where there is no such record), and stops on a scenario or source the table does not hold, except that an absent source of the historical tables, loaded for some watershed groups with every forcing, reads as missing: it can have no segment there. Over HTTPS (2026-10-14), one segment took 3.3 s with its watershed group named and 27 s without: the parts are sorted by group, and a random ID fell inside about 131 of the 507 row groups' ID ranges, so a read of many IDs with no group reads nearly the whole tree.

**Which parts a table holds.** Each load also writes one row per loaded part to `discharge.wet_load` (in the dataset's schema): `dataset, scenario, key, md5, rows, subset, manifest, built, wet_commit, recipe_id, loaded_at`, primary key `(dataset, scenario, key)`, the dataset and scenario's rows replaced in the same transaction as the data and written before its checks, so a refused load leaves them as they were. The table comment is unchanged word for word, because downstream code parses it, but it names only the scenario loaded last; the load table keeps every dataset and scenario's load, so a consumer reading only the historical rows can key on the historical load. A load of the annual picks (`months = 0, pick_only = TRUE`) from the build then live into a scratch database took 102 s for 43 parts and 4,532,843 rows, and its `wet_load` rows carried the catalog's keys and md5s, the manifest, build time, wet commit, the receipt's `recipe_id` and the subset (2026-11-15).

### On a network cut from the FWA (link's minimal network)

*Verified 2026-12-27 against the build then live (wet 79ce4296) loaded in a local fwapg and link's minimal build there (`data/checks/discharge_network_join_20260717.txt`, #374; first measured on the 2026-10-24 build, #292).*

**The join is the annual-pick query above, by `linear_feature_id`, on a network cut from the FWA as link cuts its networks.** link's pipeline cuts its full and minimal networks with fresh's `frs_break_apply()` under `segment_id = "id_segment"` (`R/lnk_pipeline_break.R`). That call shortens each row it breaks in place and inserts the pieces above the break with the row's `linear_feature_id` copied from it (fresh's `R/frs_break.R`), so each piece lies inside one FWA line and keeps that line's key. The report measures the join on link's minimal build (link 0.78.1, cut token `cut-min`, fresh 0.52.0; 4,987,761 segments in 241 watershed groups). Every segment's key is an FWA line, on the segment's own blue line. Every segment starts no lower than that line's downstream measure and ends no higher than the line's top, within 1 mm. The line's top is its upstream measure or the next FWA segment's downstream measure on its blue line, whichever is higher, since the two need not meet. Of the FWA's 3,124,152 such seams, 136,746 are more than 1 mm apart, in either direction, and one is more than 10 mm apart: there the next segment starts 35.65 m above the line's upstream measure, so the bound is that much looser at that one seam. The minimal network's ids are stable only while its cut token and inputs are unchanged (`cut-min` was retired at link 0.93.0 for `cut-min-2`), and the FWA key is what survives a rebuild. So a reader joins on the key, and nothing is published per minimal segment.

**Coverage is partial.** Of the FWA's 4,907,441 lines (`fwa_stream_networks_sp`), 374,598 have no annual-pick row, so no segment cut from them takes a value. Most of them are construction lines: 207,972 of the 226,087 "other flow/inferred connection" lines (edge type 1400), 72,603 connections (1450) and 33,152 double-line river secondary-flow lines (1350). Another 50,282 are secondary-flow single lines (1100). Only 2,806 of the 3,143,314 single-line main-flow lines (1000) lack a row. On the minimal build, 4,979,466 segments have a row and 8,295 do not.

**Zeros.** 7,131 of the 3,219,925 routed rows and 27,702 of the 1,312,918 balance rows hold 0 m³/s, and 36,694 minimal segments take a 0. link reads a 0 as no value (`nullif(q_m3s, 0)` in `R/lnk_discharge.R`).

**The main-stem fill is link's, not wet's.** wet's rows hold no value on the lines with no row above. Since link 0.58.0 a bundle that sets `discharge_fill: true` fills river-polygon main stems (edge type 1250) that have no value, by link's rule (link 0.70.0 records it as `q-wet-fill`, with `discharge_source: wet`). It does this only in watershed groups whose classification reads discharge (`.lnk_discharge_fill_applied()`). A reader who needs those flows takes them from a link run of such a bundle, not from this table. No minimal-network bundle reads wet's discharge with the fill yet (NewGraphEnvironment/link#598).

**Which build a reader took.** The values are those of the build loaded, and `discharge.wet_load` names it (or, for a load by an older wet, the table comment). The blended build, live from 2026-12-15 to 2026-12-27, moved the month-0 `pick` at 10,656 segments; the one after it, live to 2027-01-02, moved none, and changed the default annual flow on 20,186 of the 20,497 segments above (276 hold 0 in both builds and 35 the same flow); the live build moved it at 27. A threshold tuned on an earlier build picks its floors on values a table reloaded from the live build no longer holds, so rerun that tuning after the reload.

**For a whole network**, load the annual picks (`wet_db_load(months = 0, pick_only = TRUE)`) and join in SQL. `wet_segment_monthly()` suits a few segments or one named group. Given many IDs and no group, it reads nearly the whole tree, and on a table loaded as a subset it warns.

**Cost of a load** (earlier builds of the same two tables, not re-timed). A whole load into tables dropped first took 23.9 min for the segments (20 GB with indexes) and 10.7 min for the watersheds (8.5 GB), on 2026-10-13. The annual-default query took 6.7 s for the whole province and 0.7 s joined to one watershed group, through a partial index `(scenario, linear_feature_id) WHERE month = 0 AND pick`; without it, 197 s (#7). `wet_db_load()` creates that index only when it creates the table. Two later reloads into the existing tables took about 2 and then 4 times as long as that first load (#77, #103). After the first, a plain `VACUUM ANALYZE` left the tables at 39 GB and 17 GB: it marks the deleted rows' space for reuse by a later load but does not return it, and a reload cannot reuse the space of rows it deletes itself. `VACUUM FULL`, or dropping the tables first, returns it.

**A dataset with no time column** (2026-12-05, #274). The catchment traits (`catchment/fwa/v1/segment_traits`, `research/catchment_traits_segments.md`) load through the same function into `catchment.fwa_v1_segment_traits`, keyed on `(scenario, forcing, source, linear_feature_id)` with no time column or `period`, their load record in their own schema's `catchment.wet_load`. The feature ID column is named by the dataset's unit (`segment` → `linear_feature_id`, `watershed` → `watershed_feature_id`), not found by pattern, since the traits carry both. A discharge load's filter, key, subset string and comment are unchanged.

## Evidence

- **hydromosaic API** (`https://beehive.pacificclimate.org/hydromosaic/`, 2026-10-12; not re-read, since PCIC's robots.txt disallows `/hydromosaic`, `research/pcic_hydrology.md`):
  - `/variables` lists `streamflow`, `water_temp` and `DO_sat`.
  - `/outlets` lists 68,716 outlets.
  - `/outlets/4008184/timeseries` lists 19 series per variable: one `historical` (PNWNAmet, 1950–2012) and 9 GCMs × `historical, ssp245` and `historical, ssp585` (1950–2100). The GCMs are CNRM-ESM2-1, FGOALS-g3, IPSL-CM6A-LR, MIROC-ES2L, MPI-ESM1-2-HR, MRI-ESM2-0, NorESM2-LM, TaiESM1 and UKESM1-0-LL.
- **fresh-bc policy** (`aws s3api get-bucket-policy`, 2026-10-12): anonymous GetObject on `bcfishpass/*`, `bcgw/*` and `fwapg/extras/*`. `discharge/*` was added on 2026-10-13 (GetObject only, no ListBucket); an unsigned GET of a probe returned 200 (#7 comment). Default encryption is SSE-S3 (`get-bucket-encryption`: AES256, 2026-10-12), so a single-PUT part's ETag is its md5, which `wet_catalog_verify()` relies on.
- **The live build** (2027-01-02, unsigned): the manifest's parts digest equals the tracked report's, all 760 files match the manifest's sizes and md5s, and `receipt.json` answers with the 153,468 bytes and md5 the manifest names.
- **Drainage codes:** `split_part(fwa_watershed_code, '-', 1)` over `whse_basemapping.fwa_stream_networks_sp` in the local fwapg.
