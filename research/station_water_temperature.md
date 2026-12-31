# Water temperature at hydrometric stations: the archive, the daily rule and the baseline

**Verified:** 2026-12-14; "Logger records" 2026-11-27, "The Upper Bulkley loggers" 2026-12-04; "duckdb note" 2026-12-03 · **Issues:** #36 (from #25; uses water-temp-bc#19's canonical store); #235 and #215 for the loggers, #251 and #269 for the Upper Bulkley series; #224 for the repeatable read; #309 and #313 for the 2026-12-14 re-read · **Produced by:** `scripts/temp_coverage.R` → `data/checks/temp_coverage_report.txt` and `scripts/temp_day_boundary.R` → `data/checks/temp_day_boundary_report.txt`, both run 2026-12-14 (archive to 2026-12-02, `tidyhydat` 1.0.1), the outputs of the queries behind the other claims in `planning/archive/2026-12-issue-313-*/findings.md`; design probes in `planning/archive/2026-10-issue-36-*/`; for the loggers `scripts/temp_logger_thresholds.R` → `data/checks/temp_logger_thresholds.txt` and `scripts/temp_loggers.R` → `data/checks/temp_loggers_nhg_15053907.txt` and `data/checks/temp_loggers_ubr_20261204.txt`, the Upper Bulkley pin `data-raw/temp_loggers_ubr.R` (run logs `data/logs/269/`)

## The archive

water-temp-bc's `canonical/Parameter=5/` is ECCC water temperature, read by `wet_temp_daily()` with duckdb and a keyless S3 secret. Since water-temp-bc#19 folded `historic/` into it, it is the only read path. Figures through "Baseline" are from 2026-12-14 unless dated.

- 17,898,896 readings at 344 stations, 2002-04-30 to 2026-12-02. The read of 2026-10-06 held 306 stations to 2026-10-01; no earlier year's kept days changed.
- `Date` is a `TIMESTAMP WITH TIME ZONE` holding UTC; no (station, `Date`) key repeats. `Symbol` is empty, so there is no ice flag.
- Cadence is 84 % hourly and 15 % every 5, 10 or 15 minutes; 79 % of stamps sit on the hour.
- Almost all of it is from 2011 on: before that only 08HB034 (2002–2009) and 08GF007 (2009–2010) have readings, fewer than 900 in 2009 and 2010 together.
- `Approval` is ECCC's code `4` (2002–2010), code `1` (2009–2022), `Provisional/Provisoire` (2022 on) or NULL (50,890 rows, 2023–2025); their meanings were not published with the bulk dump. None matches `wet_approval_final`, `^(Final|Approved)`, the rule `wet_station_daily()` uses, so every day, a logger's too, is `"provisional"` for now.

## Junk readings and the `valid` range

1.9 % of readings fall outside −1…35 °C: 121,239 below and 218,606 above. Of those, 194,827 are ECCC sentinels (`99999` is 185,911); 74,015 more are below −5 °C; 46,384 are in −5…−1 °C, 96 % in October–April, a logger in air or ice; 24,619 others exceed 35 °C. `wet_temp_daily(valid = c(-1, 35))` keeps readings in the range, ends included, before it counts hours, so a day of sentinels does not pass the hour rule. 12,817 readings in −1…−0.5 are kept as plausible offset at 0 °C. No range removes a logger out of the water in summer.

## Days

- **Local standard time, per station.** UTC midnight is 16:00 PST, near the diurnal maximum, so UTC days would split each peak. Offsets come from `tidyhydat::allstations$standard_offset`: UTC−8 for 299 archive stations and UTC−7 for 42, in the Peace (07E, 07F), Liard (10B–10D) and Columbia and Kootenay (08N) basins; water-temp-bc's `stations_realtime.parquet` agrees at the 291 stations it lists (2026-12-14). Three stations are in neither (08DA013, 08DB015, 08NHX18), taken as UTC−8 with a warning when days come back for one. Daylight saving is ignored.
- **Why midnight.** `scripts/temp_day_boundary.R` → `data/checks/temp_day_boundary_report.txt`, on 189,409 open-water days (May–September, diurnal range of hourly means ≥ 1 °C): with the split at local midnight, 16.5 % of days have their maximum or minimum in the day's first or last hour; splits at 03:00, 06:00, 12:00 and 18:00 give 18.6 %, 48.8 %, 17.1 % and 56.5 %. At midnight the maximum falls in hours 15–18 on 60 % of days and the minimum in hours 6–8 on 62 %. Noon is within 0.6 points of midnight, so the data rule out 06:00 and 18:00 but do not choose midnight over noon. Midnight is the calendar day.
- **The hour rule.** A day counts when at least 20 of its 24 hours have a valid reading: 648,336 station-days have one and 633,901 (97.77 %) pass; the median and 10th-percentile day have 24 hours. Short days are dropped, not filled.
- **The means.** `t_mean_c` is the mean of hourly means, so four 15-minute readings in one hour count once; it is an ordered aggregate (the duckdb note). `t_min_c` and `t_max_c` are over readings; the day-boundary report's extremes are of hourly means.
- **Loggers** differ in clock and three more rules: "Logger records".

## Baseline

A station has a usable year with at least 300 kept days, and a usable window-year when the window lies inside its first and last kept day with at least 80 % of its days kept (`wet_window_stats(min_frac = 0.8)`). A decade is usable when at least 8 of its 10 years are. The windows are rows of `inst/vignette-data/life_history_bulk.csv`. The counts are of ECCC archive stations, no logger series. Stations by decade, 2026-12-14:

| decade | whole year | Chinook migration (05-01–08-01) | spawning (08-01–09-15) | fry migration (07-15–09-07) |
|---|---|---|---|---|
| 2003–2012 | 0 | 0 | 0 | 0 |
| 2011–2020 | 26 | 34 | 35 | 35 |
| 2014–2023 | 53 | 58 | 67 | 63 |
| 2016–2025 | 69 | 81 | 86 | 86 |

So **a temperature departure is taken against 2016–2025, never 1981–2010**. Wherever it sits beside a flow departure on 1981–2010, the output and the prose must state both baselines. Windows clear the bar at more stations than whole years because many sensors run part of the year: of 261 stations with readings in 2024, 117 had 100 to 299 days with a reading in range (UTC dates, no hour rule).

The departure is cd's, in degrees C: `wet_window_stats(value = "t_mean_c", level_anomaly = "absolute", unit = "degC")`, then `cd_baseline(x, 2016:2025)` and `cd_anomaly()`.

## Logger records

**Rules registered:** 2026-11-27, before any logger day was screened · **Issues:** #235 (move 19), #215 · **Produced by:** `scripts/temp_logger_thresholds.R` → `data/checks/temp_logger_thresholds.txt`

Small-stream loggers are read by `wet_temp_daily()` from pinned published packages (`R/wet_logger_daily.R`). Their days are made as the archive's are (the `valid` range, local standard time, hourly means, at least 20 hours, `t_mean_c` the mean of hourly means), with three more rules that apply to logger series only, set among them in this order (the hour rule keeps its place between the first two):

1. **Stuck runs, on readings' hourly means.** In May–September, a run of consecutive hours whose hourly means are identical (to 10⁻⁶ °C) and above 0.5 °C is dropped when it lasts more than **154 hours**. Near 0 °C a constant value is ice cover, so it is kept.
2. **The hour rule**, as for the archive.
3. **Deployment ends.** A deployment is a run of readings with no gap longer than 6 hours; its first and last calendar days are dropped, so a logger's half-days in air at installation and retrieval do not count.
4. **Air days.** In May–September, a day whose range of hourly means exceeds its month's threshold is dropped: **12.09 °C in May, 13.86 in June, 16.83 in July, 16.59 in August, 18.38 in September**. Outside those months no threshold is measured and none applies.

Each dropped day is counted by reason in the series' check report. Where a series ships quality flags of its own, they are read and reported beside these rules, not used in their place.

**How the thresholds were measured** (the owner's rule, decision 5 in #235). On the archive's open-water days (May–September, diurnal range of hourly means at least 1 °C, the definition `scripts/temp_day_boundary.R` uses): the air threshold is the 99.9th percentile, by month, of the diurnal range at stations under 1,000 km² gross drainage area (every station in a month where those hold fewer than 1,000 station-days; none did), rounded up to 0.01 °C; the stuck threshold is the 99.9th percentile of the longest run per station-year, over every station, rounded up to a whole hour. The archive is mostly rivers, whose daily ranges are smaller than small streams', so its air thresholds may sit below what a small-stream reference would give, and drop some of a small stream's real wide-range days; the direction was not measured.

**Amendment 1** (the owner, 2026-11-27, after the first measurement and before any screening). Unscreened, the tails were the archive's own faulty sensors: 08LG048 held 4.00 °C for 3,314 hours and 07FA004 8.50 °C for 676, and 135 open-water days held a range above 20 °C. Those gave a stuck threshold of 687 hours and an August air threshold of 24.97 °C, so the percentiles measured the faults the rules exist to catch. The rule assumed a reference free of those faults; the archive is ECCC's provisional data, which `wet_temp_daily()` screens only by range. The reference is now screened first by bounds set wide of anything flowing water does: the 6 station-years holding a run of 168 hours or more are left out of both measures, and so are 135 further days with a range above 20 °C. The report gives the unscreened values beside the shipped ones.

### The series

What is known of each small-stream logger series, from what its holder publishes (2026-11-27; the Upper Bulkley row 2026-12-04):

| series | holder | licence | sites | years | step | read? |
|---|---|---|---|---|---|---|
| Nechako, Zenodo 10.5281/zenodo.15053907 | UNBC Northern Hydrometeorology Group | CC BY 4.0 | 32 | 2019-06-27 to 2024-12-15 | 15 min | yes: `"nhg"`, ids `NHG_<site code>` |
| Nechako, Zenodo 10.5281/zenodo.6426024 | the same | CC BY 4.0 | 24, all in the record above | 2019–2021 | 15 min | pinned and compared only |
| Upper Bulkley River monitoring, Skeena Salmon Data Catalogue | DFO Pacific Region (author Westcott, B.) | ODC PDDL | 18 (one a groundwater side channel) | 2016-07-21 to 2025-12-31 | hourly (one site on the half hour 2018–2020, one every 12 hours) | yes: `"ubr"`, ids `UBR_<site alias>` with characters outside 0-9A-Z dropped; the catalogue's robots.txt refuses AI agents by name, so a person fetched it once (2026-12-04) and it is pinned without fetching |
| Upper Bulkley dashboard, Tableau Public | Skeena Knowledge Trust | none stated | — | — | — | no: a view of the monitoring program above, read from the program's own files instead |
| Morice temperature monitoring, Skeena Salmon Data Catalogue | Morice Water Monitoring Trust | CC non-commercial | 7 | July–September 2023 | — | not yet (#252) |
| Weigert Creek (Elk River) | — | — | — | — | — | no published record found; the Elk River Alliance publishes tributary loggers on the Columbia Basin Water Hub, with no Weigert site among those read |
| Skeena logger networks (Pacific Salmon Commission, Skeena Fisheries Commission, Gitksan Watershed Authorities) | as named | — | — | — | — | not published; not read |

### The Nechako loggers

From `data/checks/temp_loggers_nhg_15053907.txt`. Both records stamp readings in UTC; days take Pacific standard time. The later record holds every site of the earlier one, so it supplies every day, and the earlier record is read only to compare. On the readings both hold, 87 % are equal at the same time. At Chedakuz Creek the earlier record's stamps fit the later record far better moved an hour back (18,684 equal readings against 9,936), and at Endako River somewhat better (15,581 against 14,496); the earlier files also stamp an hour twice at the autumn and spring clock changes, so its "UTC" carries a daylight-saving shift over part of its span. At Whitesail Middle Creek the two records agree on about a sixth of the readings however they are lined up, so they differ there for some other reason, unresolved. Day means differ by up to 0.51 °C at Whitesail and Chedakuz and by at most 0.08 °C elsewhere.

- 34,778 site-days with a valid reading, 34,017 kept: 650 dropped by the hour rule, 100 as deployment ends, 11 as air days, none as stuck runs. The holder's flags (icing, spikes, site visits) touch 3,153 kept days, which the rules keep.
- 30 complete growing seasons at 22 sites, and 24 more that need only their shoulders filled, at 18 sites. 31 of 32 sites hold the 365 kept days `wet_temp_fill()` needs by default.
- 27 sites sit on the Freshwater Atlas, 24 on their named stream, 2 on the nearest stream within 100 m and one, Glacier Creek above Nadina Lake, on a stream read off the atlas, which does not name it; all on the main-flow tree. Until 2026-12-17 that site and the Nadina River above Nadina Lake were each placed on the nearest line, a trickle that is not their stream (#295). The second stays unplaced (#348): its point lies 329 m from an unnamed tributary of the lake (51 km²), 539 m from the river's line through the lake and 799 m from the river above it (118 km²), so it settles neither stream. Nothing in the holder's data package or on its record page settles it either (read 2026-12-19): the site sheet and the site table give its name, point and 934 m; the read-me and the record page do not mention it, and the page cites no report; and the package's map shows the whole Nechako watershed, one marker covering several kilometres. The atlas puts the tributary at 938.5 m and the river at 928.5 m at their nearest points, which separates neither from 934 m. It can be placed if the holder says which reach it is in. Nor are the four lake sites placed.
- Two sites sit beside ECCC temperature stations, Skins Lake Spillway 0.46 km from 08JA023 and Nadina Lake 0.50 km from 08JB007, so a pool that takes both counts each place twice.
- A logger pools in `wet_temp_fill()` with its sub-drainage, the nearest HYDAT station's: 08J at 29 sites, 08K at the three on the lower Nechako near Prince George.

### The Upper Bulkley loggers

From `data/checks/temp_loggers_ubr_20261204.txt` and the pin's run logs (`data/logs/269/`). wet reads the holder's aggregated hourly file (`ubr_water_temp_all_sites_2017-2025.csv`: 744,065 readings with a value at 18 sites), which equals the holder's by-site hourly files at every reading. The holder publishes no quality flags.

**The clock changes between deployments, so a clock table places each reading.** The aggregated file keeps each raw export's stamps as written (on the autumn change it keeps the first of the two 01:00 readings; the spring 02:00 is blank). The raw exports are on three clocks:

- **Pacific local time** (PST in winter, PDT in summer) for most: their stamps skip 02:00 on the spring-forward Sunday and stamp 01:00 twice on the fall-back Sunday. Of the 46 HOBOware exports with a `GMT-07:00` or `GMT-08:00` header that span a clock change, 38 do so, every `GMT-08:00` one among them: the header gives the offset in force when the file was exported, not the clock of its stamps. Against the Water Survey's sensor at Buck Creek at Houston (08EE013), those summers sit an hour ahead of standard time, as PDT does.
- **Fixed UTC-7** for the other 8, the 2019-20 season's exports, whose stamps neither skip nor repeat across both changes; and for 5 summer-only `GMT-07:00` exports, which read the same as Pacific time over their span.
- **Fixed UTC-8** for the Water Survey's exports and the HOBOconnect `(PST)` exports, and for two copies of McQuarrie Creek's 2020-21 `(PST)` export that state no zone, by the readings they share with it.

The pin (`data-raw/temp_loggers_ubr.R`) settles each of the 95 current raw exports in this order: its stamps at the clock changes it spans; the offset it states, where it spans none and that offset reads the same as Pacific time over its span, or where it is a Water Survey or `(PST)` export; then the clock under which its readings equal an overlapping settled export's at the same instant. Each aggregated reading takes the clock of the export it came from, where two exports with different clocks cover it, the one holding its value; the runs become `inst/extdata/temp_loggers/ubr_20261204_clock.csv` (309 runs: 254 local, 17 at UTC-7, 38 at UTC-8; a reading given no clock ends a run and lies in none). wet then puts each reading in UTC, with Pacific daylight time by the 2007 rule written out in the code, so a newer time-zone database cannot move a reading.

- 739,415 readings placed. Left out, 4,650: 4,447 at Bulkley River below McQuarrie Creek, April to October 2021, from an export that states `GMT-08:00`, spans no clock change and overlaps its neighbour at one reading; 128 at Maxan Creek below Foxy Creek in summer 2021 that the export no rule settles there also holds; 12 at Buck Creek above Bridge 1 where overlapping exports put the same stamp at different instants; 59 at a local export's skipped or repeated hour; and 4, two pairs at Buck Creek at Houston and Buck Creek below Bessemer Creek that the clocks put at one instant (the holder merged overlapping exports by their stamps as written), where which logger the hour belongs to is not known.
- **Settled against its stated zone:** Bulkley River below McQuarrie Creek's 2022-24 export states `(PST/PDT)` but shows no repeated hour across the 2022 autumn change, and its readings equal its 2021-22 neighbour's at UTC-7 (28 of 49 overlapping, against 2 at UTC-8), so its November 2022 to March 2023 readings are read at UTC-7.
- **Unresolved:** at Maxan Creek below Foxy Creek, two exports hold the same summer 2021 readings an hour apart, which no pair of standard clocks gives. The aggregated file follows the later export, read as local time; if that export's 2021 stamps are wrong, that summer's day boundary there is an hour off.
- 31,176 site-days with a valid reading, 30,697 kept: 432 dropped by the hour rule (337 at the groundwater side channel, read every 12 hours), 47 as deployment ends, none as stuck runs or air days.
- 34 complete growing seasons at 11 sites, and 19 more that need only their shoulders filled, at 10 sites. All 18 sites hold 365 kept days.
- 17 sites sit on their named stream on the Freshwater Atlas, all on the main-flow tree; the groundwater side channel is not placed.
- Two sites are the Water Survey's own sensors: Bulkley River near Houston, 0.02 km from 08EE003 (93 % of its readings equal the ECCC archive's), and Buck Creek at Houston, 0.42 km from 08EE013 (from 2021). A pool that takes them with the archive counts each place twice.
- Every site pools with sub-drainage 08E, the nearest HYDAT station's.

## Not yet done

- Degree days for every reach: the roadmap #214; the network model, `temperature_network_model.md` (#217). Kriging air2stream's parameters on the network is scored, and adds little where the near stations are hidden too (#223, `station_temperature_fill.md`).
- PCIC's channel-scale temperature at the gauges (`pcic_channel_scale.md`): #219. PCIC's coast-only VIC-GL-dynWat hazard indices (`pcic_hydrology.md`) have no issue. The baseline on the logger pool: #253.
- No highest seven-day mean (MWAT-style): `wet_window_stats()` has `min7`, the lowest, and `max`, the highest daily value; a window's highest daily maximum is a second call on `t_max_c`.

## duckdb note

**Two reads of the same archive are identical** since #224. Before it, duckdb's `avg()` over hourly means of `avg()` over readings ran in parallel in no fixed order, and a float sum depends on its order: two reads of the whole archive (344 stations, 2002–2025, 541,664 station-days; 2026-12-03, duckdb 1.5.6, 10 threads) differed in `t_mean_c` on 278,684 station-days, by 1.4e-14 °C at most (24,346 of the 47,430 at sub-drainage 08E; 22,201 when #220 first measured it on 2026-11-25), while `t_min_c`, `t_max_c` and `n_hours` were identical. Both means are now ordered aggregates, `avg(v ORDER BY sec, v)` over an hour's readings and `avg(v_mean ORDER BY hh)` over a day's hours, and three reads of the whole archive were identical. Of the three fixes tried (`data/logs/236/`), ordered aggregates and hourly means summed in R both took a median 32 s over three interleaved reads and a single thread 49 s; against the unordered read, interleaved over four rounds, the ordered read takes a median 35 s and the unordered one 17 s. A file built from the daily means can now be compared with a checksum.

In the R client, duckdb 1.5.2 and 1.5.6, `epoch()` on a `TIMESTAMPTZ` autoloads the icu extension, and the query that triggers that autoload binds its arithmetic unreliably. Measured 2026-10-06, `epoch(TIMESTAMPTZ '2020-01-01 00:00:00+00') + 1.5` in 15 fresh R processes on 1.5.6:

- 9 binder errors, `No function matches … '+(DOUBLE, DECIMAL(2,1))'` with an empty candidate list (once with the operator name missing);
- 3 silently wrong results, epoch − 1.5;
- 2 R aborts;
- 1 `INTERNAL Error`.

1.5.2 gave 14 errors and 1 wrong result in 15 runs. The same query succeeds once icu is loaded: run again on the same connection, or after an explicit `LOAD icu`, it was clean every time. The 1.5.6 command-line binary does not show it, because it loads icu at startup. `epoch_ms()` needs no extension, so `wet_temp_daily()` uses integer `epoch_ms()` arithmetic and never loads icu. Any other duckdb query on a `TIMESTAMPTZ` that needs icu (`year()`, casts to `DATE`, …) should `LOAD icu` first. An earlier reading, that this needed a prior database in the session to have shut down, was wrong: it fails on the first connection.

Reported upstream as duckdb/duckdb-r#2883 (2026-10-06).
