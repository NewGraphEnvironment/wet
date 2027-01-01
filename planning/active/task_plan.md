# Task: Station temperatures, the stream network and the scoring test in one download (#425)

**If we do it:** anyone can fit a stream temperature model for the whole province and compare it with the baseline from one download. **If we never do:** each modeller gathers and cleans the same records again, and the results can't be compared.

What the issue asks for: daily water temperature at the stations, cleaned, with each record's source and credit; daily air temperature at the same stations; all 303 gauges and 50 small-stream logger sites, partial records included, with 209 gauges marked as the scoring test (their reach, catchment traits where they can be worked out, test groups and scored seasons); the stream network for the province, each reach and the one it flows into; and a short page that reads the files, fits a simple model and scores it beside the baseline. The files carry a version, and stations can be added later by the same scripts, as a new version, with the scoring test unchanged.

## Decided at the gate

Nobody approved a plan in this pane: the phases were drafted on 2027-01-01, reviewed the same day (`review-plan.md`; each phase says what the review changed) and parked for the coordinator's plan gate. The owner's questions are under "Open decisions". What follows is mechanism, decided in the plan, each with its reason; the builder corrects any the code disproves and says so in the final report.

- **Version 1 is the read the baseline was scored on.** The water is the archive as read on 2026-12-03 (`fill_read_date`, days to 2025-12-31: 541,664 station-days at 303 gauges) and the air the read beside it. A later archive read holds more gauges; it is a later version. So a score on version 1 and the tracked baseline rest on the same numbers. Locations, drainage areas and the regulation flag are HYDAT 20260717's, the frame's release, named in the script and not taken from `wb_shipped_release`, which another branch moves.
- **A published version never changes.** The other trees are overwritten in place inside `v1`; this one is not, because a score has to name the data it used. A correction or a new source is the next version. The publish step refuses a version whose manifest is already live.
- **Plain files and one zip.** One parquet file per table, a `README.md`, a `manifest.json` and one zip of them all. The manifest lists the version and the tables and README (rows, bytes, md5, sha256) and holds no time; it does not list the zip it sits in, nor `receipt.json`, which holds the build's time. Those two's md5s are in the report, and the zip's on the page. No `scenario=/forcing=/source=` folders: a modeller opens a file by its name. So `wet_catalog()`, `wet_manifest_write()` and `wet_receipt_write()`, which parse those folders, are not used and not changed.
- **No new exported function and no schema in crate.** The files open with any parquet reader, and no table of ours is keyed on them. The columns are held by a dictionary that ships in the download (`column.parquet`: table, column, type, unit, meaning) and that the build checks every table against. The receipt is still written through crate's receipt functions, with a declaration in `inst/receipt/`.
- **Values are flagged, never dropped.** "Cleaned" is what `wet_temp_daily()` does (implausible readings, the 20-hour day, the logger rules). A day the gap fill's edge screen rejects and a season where the sensor reads one value stay in the table with a `flag`, because the scoring test reads the values as they are. Edge days are `attr(wet_temp_fill(temp, air, pool), "screened")` over the gauges, pooled by the first 3 characters of the number, as the tracked validation ran it (63 days at 29 gauges). The 48 gauges under 365 days cannot be tested and the loggers were scored with no screen, so neither is screened: `station` has an `edge_screened` column that says so. A one-value season is the frame script's rule on complete seasons (08LG048 in 2025). Where both apply, the flag names the season.
- **The network is the main-flow tree as it stands:** 4,510,368 reaches, one way down from each (4,483,174 steps at a shared node, 97 across a gap between two lines, 27,097 ends; read 2027-01-01). Side channels outside the tree are not in it, and the README says so. It carries no additive function values or distances: both follow from length, area and the step down.
- **A gauge's reach is today's snap** (`wet_station_snap()`), so the three gauges whose frame segment is a side channel or connector (08KH006, 08MH141, 08NM050) sit on the river, which the network holds. Their traits and scores are the frame's and do not move.
- **Traits:** the 209 test gauges carry the frame's own values, which the baseline was scored on. Every other placed site carries its reach's published row in `catchment/fwa/v1/segment_traits`, with `trait_status`; no province run is needed. `traits_from` says which.
- **The leave-out rule covers every site, not only the 209.** A model may train on the short records and the loggers, and one of those beside a held-out site would give the answer away. So a table holds each scored site (the 209 gauges and the 28 loggers) against every one of the 353 sites: same test group, connected (`yes`, `no`, `unknown`), km apart. The rule, in the README and the page: **blocked** leaves out every site in the same test group; **leak-free** also leaves out every site that is connected or unknown. A site with no reach is unknown to all, so it never trains in the leak-free test. Kilometres are information and decide nothing. The 209 by 209 part must be the frame's, pair for pair.
- **Two words are kept apart in every table:** `pool` is `gauge` or `logger`, the set of sites scored; `holdout` is `own`, `blocked` or `leakfree`, what was left out.
- **The loggers' 62 scored seasons at 28 sites are included, marked as the second pool,** as the tracked logger report has them. The scoring test proper is the 889 seasons at the 209 gauges.
- **The baseline's predictions ship too,** per station and season, so the download alone gives its scores.
- **A new source is one reader.** The build loops over a list; each entry has a function returning sites and days in fixed columns, with licence and credit. A test adds a made-up third source and nothing else changes.
- **The page's model is fixed before it is scored and is not tuned.** It is an example, not a candidate under any registered rule, and the page shows what it gets, better or worse than the baseline.
- **Terms read on 2027-01-01:** the federal water office lets its information be distributed or copied with an acknowledgement, and not resold raw in a bundle; the README says it is not for resale in raw form; the Nechako loggers are CC BY 4.0, the Upper Bulkley loggers PDDL. Both logger series are read from our cached copies, with no request to their hosts.
- **The upload is the owner's,** one command, before the merge. The build never uploads.

## Open decisions

1. **Where does the download live, and what does its version number mean?** It becomes the address people cite, so it is hard to change afterwards.
   - (a) Recommended: a new folder for water temperature on our public bucket, beside the flow, air and catchment files. Version 1 never changes; new stations come out as version 2, and version 1 stays. It needs the folder opened to the public once, a one-line change made outside this repository. A public file can be deleted later, but not taken back from those who have it.
   - (b) the same folder, and a copy of each version on Zenodo, which gives it a DOI to cite. Each new version is one more upload there. A Zenodo record cannot be deleted by us once it is published.
   If not answered: everything is built for (a) and nothing is uploaded.
2. **Do you read the page before anyone else can see it?** The page shows how to read the files, fit a simple model and score it. This repository is public, so anything sent to it can be read, even before it is merged.
   - (a) Recommended: yes. The build sends you the finished page and waits for your yes. The page, its scores and any new wording about the network model stay private until then; the code and the data checks go up as they are finished. You can change any of it before it is seen.
   - (b) no. The page goes up with the rest and you read it before merging. It is not on the website yet, but anyone can find it, and the first wording stays in the history after a change.
   If not answered: you read it first, as (a).
3. **Under what terms is the collection shared, and who is named as its author?** It mixes records under three sets of terms: the federal gauges (credit needed, no resale of the raw records), the Nechako loggers (credit needed) and the Upper Bulkley loggers (public domain).
   - (a) Recommended: each record keeps its source's terms and credit, listed in the download. What we add (the reaches, the test, the scores) may be used by anyone who credits New Graph Environment Ltd. (CC BY 4.0). Terms given on a public version cannot be withdrawn from copies already taken.
   - (b) the same, but what we add is public domain (CC0), with credit asked for and not required. This cannot be withdrawn either.
   If not answered: the files are built and nothing is uploaded.

## Phase 1: The tables, as functions tested on small made-up data

What the review changed here: the leave-out table covers the scored loggers and has a rule for unknown; how a flag is made is named; the pinned files are read directly, since `fill_load()` drops the gauge with no air; the files a build rests on are a tested list.

- [ ] Read "Answered at the plan gate" in #425's body, if it is there, and move what it answers from "Open decisions" into "Decided at the gate"
- [ ] `git fetch` and merge `origin/main` if it moved
- [ ] Tests first, `tests/testthat/test-temp_dataset_lib.R` (skipped where `scripts/` is not shipped), on made-up stations and a toy network with answers worked out by hand:
  - sources: two made-up sources and then a third give one site table and one day table; a source that lacks a column, repeats a site another holds, or has no licence or credit stops the build naming it
  - network: each reach's step down and its end; a reach listed two times, a step to a reach not in the table, and a loop each stop it
  - leave-out table: a shared test group; upstream, downstream, sister tributaries and the same reach; a site with no reach gives unknown; the sites each holdout leaves out, by the rule, for a gauge and for a logger
  - flags: an edge day and a one-value season are marked and their values unchanged; a gauge too short to screen says so
  - dictionary: a missing, extra, retyped or undescribed column stops it
  - scores: the station mean of absolute degree-day errors by hand, and that it is not the mean over seasons
- [ ] `scripts/temp_dataset_lib.R` (`tds_*`), which only defines. It takes, and does not copy, what exists: `fill_read_date`, `fill_files()`, `truth_years()` and `gsdd_year()` from `scripts/temp_fill_validate.R` and `stuck_sd` and `truth_split()` from `scripts/temp_baseline_traits.R`, by `tb_take()`; `tb_frame_read(dir = )` with the folder under `WET_DATA_ROOT`; `tbl_sites()`, `tbl_related()`, `tbl_distance_km()`; `tkg_down()`, `tkg_outlet()`, `tkg_connected()`. No file in `tb_code_files`, `tbl_code_files`, `tkg_code_files`, `trait_code_files` or `air_code_files` is edited
- [ ] `tds_code_files`: what a build rests on, the two scripts, the files they take from, the dictionary, the README's source and the receipt's declaration among them; derived by a test, as the air and catchment trees' lists are
- [ ] The tables and their columns, in `inst/extdata/temp_dataset/column.csv`, the dictionary's source:
  - `station`: id, name, kind (gauge or logger), source, lon, lat, first and last day, days; reach (`linear_feature_id`), metres up it, watershed group, how placed or why not; the eight traits, `traits_from`, `trait_status`; test group; `test` (the 209); `edge_screened`; HYDAT's regulation flag; lake outlet
  - `water_daily`: id, date, mean, minimum, maximum, hours read, status, flag
  - `air_daily`: id, date, mean air temperature (ERA5-Land), 2002 to 2025
  - `network`: reach, the reach it flows into, how they join, length, upstream area, stream order, watershed group, blue line and measure, and the end its water reaches
  - `test_season`: id, year, `pool`, observed degree days, taken from the two stored score files
  - `test_leave_out`: scored site (209 and 28), other site (all 353 but itself), same test group, connected (`yes`, `no`, `unknown`), km apart
  - `test_score`: id, year, `pool`, `holdout`, candidate (own fit, mean, regression, donor), predicted degree days, daily error and bias
  - `source`: source, licence, credit, link, date read; the air, the network (Freshwater Atlas, and fwapg, by Simon Norris, which the tree is computed from) and the traits each have a row

## Phase 2: The build, its checks and its report

What the review changed here: three gauges are missing from HYDAT 20260717, not one; no check compares an output with itself; flags, locations and logger groups have checks; the upload can be finished after a failed read.

Run where the pinned archive read, the holdout frame, the stored scores and the logger caches are, with a database that holds the main-flow tree's area build; `WET_DATA_ROOT` names the main checkout's `data/`.

- [ ] `scripts/temp_dataset.R`: BUILD by default into `<WET_DATA_ROOT>/publish/water_temperature/fwa/v1/`; `WET_PUBLISH=1` uploads. Refuses uncommitted code, another frame than `data/checks/temp_baseline_frame.txt` names, another cd version than the air cache's, and a database whose tree is not 4,510,368 reaches
  - gauges: the pinned read, by `readRDS()` of the two files `fill_files()` names. Location from HYDAT 20260717, else from `tidyhydat::allstations` (07FA008 and 08FB012, which have air and no drainage area, so no reach: "not in HYDAT 20260717"). 08NHX18 has neither a location nor air in our sources: it keeps its days, and the README lists it
  - loggers: all 50 through `wet_temp_daily()`, the 6 with no reach included. Air for the 44 placed is the scored cache's; for the other 6 it is read from cd's cube at their coordinates
  - written with pinned row order, types and compression, no time, host or path in any file; the zip's entries in one order with one fixed timestamp. The time of the build is in `receipt.json`, beside the zip and not in it
- [ ] Checks that read the written files and do not pass through the code that made them; any failure stops the build and is printed as FAIL:
  1. water: every gauge value is the pinned read's; the 44 placed loggers' values are the stored logger inputs' (59,105 days, the ones scored); the other 6 are a fresh read, which the report says is a check of the writing alone; 303 and 50 sites
  2. air: a seeded sample of station-days read again from cd's cube with terra; 08NHX18 the only site with no air
  3. network: count, no repeats, every step lands on a reach in the table, no loop, upstream area never falls at a shared node; 1,000 seeded walks to the end equal to a recursive query's
  4. places: 08NHX18 the only site with no location; every placed site's reach is in the network, and its point within the snap's distance of that line
  5. traits: the 209 equal the frame's; the published segment rows agree with them within `trait_tol` at the 206 whose reach is the frame's, the known area gauges aside
  6. test: 209 gauges, 889 seasons, 28 loggers, 62 seasons; the gauges' test groups and connected pairs the frame's, the loggers' groups the stored logger frame's; connected pairs of every site by watershed codes against a walk of the tree, each difference listed and marked connected
  7. observed degree days (stored with the scores) against `gsdd_year()` on `water_daily` as written
  8. the baseline from the files alone: 97.5, 412.8, 293.9 and 308.2 °C-days blocked, 414.1, 298.0 and 319.7 leak-free at the gauges, and the logger report's seven scores, at the reports' precision
  9. flags: 63 edge days at 29 gauges and 08LG048's 2025 season, the numbers the tracked reports give, and no other
  10. the zip unpacked in an empty folder: every file's md5 is the manifest's
- [ ] `WET_TDS_PLANT=<check>` puts one fault in a copy of the files for each check; each stops on its own check. Logs under `<WET_DATA_ROOT>/logs/425/`
- [ ] Report `data/checks/temp_dataset_v1.txt`: inputs with their md5s, rows and bytes per file, sites by kind and by why they have no reach, flags counted, each check with what it compared, and the files' digest
- [ ] PUBLISH: needs the report committed with no FAIL and naming these files, and no file in `tds_code_files` changed since the build; refuses where the version's manifest is already live, read from the signed-in listing (with no login a missing file and a closed folder both answer 403); uploads each file as one part with its md5 checked; reads every one back with no login; only then puts the manifest and reads that. Tested against a made-up listing: a live version is refused, a part-finished upload goes on
- [ ] `inst/receipt/water_temperature_fwa_v1.yaml`
- [ ] The download's README, from `inst/extdata/temp_dataset/README.md`: what each file is, the leave-out rule for both holdouts, how a score is computed, what is not in it (side channels, days after 2025, filled gaps), that some sites are on lakes, the terms and credits as decision 3 is answered, how to cite it, the `gsdd` version the scores used and how to install it, and that every other reach's traits and air are already published (`wet_segment_traits()`, `wet_air_daily()`). It names no web address of the files, since version 1 never changes and the published address may (#417)
- [ ] `scripts/discharge_publish_own.R` lists the new scripts, under the test that shows no table script reaches them
- [ ] `/code-check` before the long run; then two builds from scratch: every file and the zip byte for byte the same, `receipt.json` aside. The report committed

## Phase 3: The page

What the review changed here: everything about the example model is fixed in one commit before a score; where the page's results are kept is named; what waits for the owner is named.

- [ ] The model, committed before any score: daily mean water temperature as a smooth of the last 7 days' mean air by day of year, plus smooths of the traits, with `mgcv::bam()`. That commit also fixes the smooths' sizes; the training sites (every site with a reach, all eight traits and air, short records and loggers included, less those the leave-out table drops); flagged days left out of training and kept in scoring; both holdouts, at the gauges and at the loggers. It stays on this machine until decision 2 is answered. Time one fit first, without scoring; if all the fits would take over an hour, fit on every fifth day and say so
- [ ] `vignettes/articles/temperature-test-data.Rmd`, short (cap 700 words): what is in the download; read it; fit the model; leave out a test group and predict it; score it; one table of its score beside the baseline's, and one map of the sites on the province with the test gauges marked. It uses `arrow`, `mgcv` and `gsdd` and not wet, so it works for someone who has only the download. Predicted degree days through `gsdd` by the same season rule as `wet_temp_gsdd()`, held equal to `gsdd_year()` on every scored season. Its download and fit chunks are shown and not run when the site is built
- [ ] `data-raw/temperature_test_data.R` runs the page's own code as written, on the zip unpacked in an empty folder, in both holdouts, and stores what the page prints in `inst/vignette-data/temperature_test_values.rds` and `temperature_test_map.rds`, added to the list and size limit in `tests/testthat/test-vignette_data.R`; `data-raw/vignette_bib.R` writes its `.bib`; the map through `scripts/vignette_map_lib.R`; `mgcv` in `Suggests`
- [ ] The writing rules: no one is assigned work, no comparison with anyone else's model, the method left open, credits as citations. Listed in the Articles menu, and linked from the segment-temperature article only if move 58 (#418), which revises that article, has merged
- [ ] Rendered and read at phone width, and by a fresh reader with none of this context, who must be able to say how to score a model of their own
- [ ] Draft the wording for `research/temperature_network_model.md` and for the roadmap (#214), so the owner sees all of it at once
- [ ] Decision 2 as answered: under (a), send the rendered page and that wording and wait for the yes. Until it comes, push none of: the article, its `.bib`, `data-raw/temperature_test_data.R`, the two stored files, the model's commit, that wording. Phase 4 goes on meanwhile, on commits that come before those

## Phase 4: Documents and the pull request

- [ ] `research/temperature_test_data.md`: what the download holds, the version rule, how a source is added, why the leave-out table covers every site; its row in `research/README.md`. In `research/temperature_network_model.md` only the rows that now have a file, and "most of these files are on our machines"; in the wording the owner has seen
- [ ] `CLAUDE.md`, above the conventions marker: the two scripts, what stales a build, the version rule; the prefix in "Published by wet"
- [ ] `NEWS.md`, one bullet under a development heading; the pull request body carries `Bump: minor`
- [ ] Tests, lintr per file against `origin/main`, `pkgdown::check_pkgdown()`, `devtools::check()`; `/code-check branch`
- [ ] `/planning-archive`, `/gh-pr-push`. The pull request says: open the folder to the public, upload with the command it gives, then merge, in that order

## Owed at the end (reported, done after merge)

- [ ] The page's code run once more on the published zip, with no login
- [ ] The roadmap's lines on what is in place (#214), in wording the owner has seen

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the functions by made-up data with hand-worked answers; the files by ten checks, each shown to fail on a planted fault, and by two identical builds; the scoring test by giving the tracked baseline's scores from the download alone; the page by running its own code on the zip in an empty folder; that the baseline's record is untouched, by no file in its code lists being in the branch's diff.
