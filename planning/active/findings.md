# Findings — Station temperatures, the stream network and the scoring test in one download (#425)

## Issue context

**If we do it:** anyone can fit a stream temperature model for the whole province and compare it with the baseline from one download. **If we never do:** each modeller gathers and cleans the same records again, and the results can't be compared.

- Daily water temperature at the stations, cleaned, with each record's source and credit
- Daily air temperature at the same stations
- All 303 gauges and 50 small-stream logger sites, partial records included, with 209 gauges marked as the scoring test: their reach, catchment traits where they can be worked out, test groups and scored seasons
- The stream network for the province: each reach and the one it flows into
- A short page that reads the files, fits a simple model and scores it beside the baseline

The files carry a version, so a score always names the data it used. More stations can be added later by the same scripts, as a new version, with the scoring test unchanged. The reach files are already published (`wet_segment_traits()`, `wet_air_daily()`).

Relates to #214, #330


## Read while planning (2027-01-01)

- **Pinned water read** (`water_2002_2025_20261203.rds`): 541,664 rows, 303 gauges, 2002-04-30 to 2025-12-31; days per gauge 19 to 6,393, median 800. This is the issue's 303.
- **Air beside it:** 302 gauges, mean air only. The one without, 08NHX18, is not in tidyhydat's station table, so it has no coordinates either.
- **Not in HYDAT 20260717:** 07FA008, 08FB012 and 08NHX18. The first two have coordinates in tidyhydat's station table; where both hold a gauge the two locations agree within a metre.
- **Frame `df0de9be8a`:** 209 gauges, 889 seasons. Of the other 94 gauges, 50 had a complete season (49 dropped with a reason, and 08NHX18, which never reached the frame because it has no air); 44 never had one (the plan review's count).
- **Loggers:** 50 sites, 44 placed (59,105 days), 28 scored on 62 seasons. The cached inputs hold the 44 placed only.
- **Main-flow tree** (`fwapg.mainflow_tree_area`): 4,510,368 rows; steps `node` 4,483,174, `junction` 93, `line` 4, none 27,097.
- **The catalogue's part keys** need `scenario=/forcing=/source=` folders (`wet_part_parse()` in `R/wet_catalog.R`), and `wet_receipt_write()` and `wet_manifest_write()` both parse them.
- **The public bucket** opens named folders one at a time; `water_temperature/` is not among them. No network table is published there.
- **Federal water data terms** (the water office's disclaimer page): may be distributed or copied with an acknowledgement; the raw information may not be bundled and resold.
- **Not measured:** how long a `mgcv::bam()` fit takes on the 209 gauges' days. One trial did not finish in a minute on a machine at load 79.
- **Beside this work:** move 57 (#417) moves the published files' default address, so the page and README take whichever is the default when they are written; move 58 (#418) revises the segment-temperature article; move 59 (#419) builds an SSN object for a region, which is another product; #330 is the `mgcv` model itself, which this feeds.

## Found while building (2027-01-01)

- `tkg_outlet()` in `scripts/temp_kriging_network_lib.R` never returns on a network that holds a loop. The main-flow tree holds none, so no result rests on it; the file is in a record's code list, so it is not edited here. `tds_ends()` stops on a loop, tested at lengths 1 to 8
- `tests/testthat/test-publish_own.R` warns of 20 scripts that `scripts/discharge_publish.R` would stop on and that are in neither of its lists (the departure donors, station and temperature-flow scripts among them). The warning was there before this branch, and none of the 20 is this branch's
- The federal water office's disclaimer (https://wateroffice.ec.gc.ca/disclaimer_info_e.html, read 2027-01-01) says its official products are water level and discharge, other parameters are outputs without a standard level of quality assurance, and a byline acknowledging Environment Canada is required. The download's README says so
- The six logger sites with no reach have days too: NHG_01FW003 1,198, NHG_01FW009 667, NHG_01FW010 998, NHG_01FW014 301, NHG_02FW002 1,963, UBR_GROUNDWATERSIDECHANNEL 482
- `tests/testthat/test-wet_station_daily.R`, "live: Buck Creek runs from HYDAT through provisional to real-time", stops with "start_date is after end_date" on a day when the provisional archive already holds yesterday: the test then asks the real-time feed for a range that starts after it ends. Met on 2027-01-02 in `devtools::check()`; the file is as on main
- The gauge snap's three misplaced gauges, the atlas's two wrong lengths and the areas on connectors are in `research/temperature_test_data.md`, "What the review of version 1 found"
