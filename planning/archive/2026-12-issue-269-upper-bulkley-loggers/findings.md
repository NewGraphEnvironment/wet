# Findings — Backlog move 31: The Upper Bulkley logger series, and the baseline on the logger pool (#269)

## Issue context

**If we do it:** a second small-stream logger series is in wet, and the whole-station temperature baseline is scored on the logger sites as well as the gauges, so its error is known on the kind of stream most reaches with no station are. **If we never do:** every baseline score comes from year-round gauges, mostly on rivers.

Order: `planning/backlog.md`, move 31. Run `/planning-init <this issue>`: one phase per batch, one PR. It starts once move 20 has merged: both edit the temperature research files, and move 20 changes the fits the baseline is scored on.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 31, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 35: the Upper Bulkley logger series

**Why here:** the series reuses move 19's pinned manifest, site registry, logger QA and placement. A script written here fetches the program's files once, run by hand by the owner; the files are pinned with `fetch = FALSE` and backed up privately, and agent sessions read only that copy.

**Touches:** `R/wet_logger_daily.R`, `R/wet_temp_daily.R`, `tests/testthat/test-wet_logger_daily.R`, `inst/extdata/temp_loggers/`, `scripts/temp_loggers.R`, a new `data-raw/temp_loggers_ubr.R`, `research/station_water_temperature.md`, and the series' check report (named at the plan gate)

**Decided at the gate:** the owner runs the fetch; the site ids under move 19's rule.

| issue | title |
|---|---|
| #251 | Upper Bulkley River logger temperatures in wet: DFO's monitoring data, fetched once by hand |

## Batch 36: the baseline on the logger pool

**Why here:** it scores the pool batch 35 completes, on the fits move 20 changes. A change to the baseline's scripts stales its recovery report, which reruns first, and the Bayesian alignment check reruns on the rows it moves. The traits come from the province run the frame names; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28, and if 28 has merged first the frame is built where its run is.

**Touches:** `scripts/temp_baseline_traits.R`, `scripts/temp_baseline.R`, `scripts/temp_baseline_lib.R`, `scripts/temp_baseline_rule.R`, `tests/testthat/test-temp_baseline_rule.R`, `data/checks/temp_baseline_frame.txt`, `data/checks/temp_baseline_recover.txt`, `data/checks/temp_baseline.txt`, `research/station_temperature_fill.md`, `research/temperature_bayesian_alignment.md`

**Decided at the gate:** the rule, registered before any score; which logger sites enter (placed sites only, a site beside a gauge counted once); how a seasonal record is scored; the Nechako alone or with the Upper Bulkley sites.

| issue | title |
|---|---|
| #253 | Score the whole-station temperature baseline on the small-stream logger pool |


### Comments on #269

One, 2026-12-04: the dispatch claim (`in-flight`). It asks for nothing.

### The members

- #251, Upper Bulkley River logger temperatures in wet: no comments. Done when the series loads through `wet_temp_daily()` under the registered logger QA with its check report, and its row in `research/station_water_temperature.md` carries holder, licence and counts.
- #253, score the whole-station temperature baseline on the small-stream logger pool: no comments. To settle in the plan: the rule, registered before any score; traits from the placement and the province run; the Nechako alone or with the Upper Bulkley.

## What planning read (2026-12-04, at 72ce51af)

- `R/wet_logger_daily.R`: the manifest's URL check is Zenodo's (`/records/<version>/`); members are zip members; one reader format; version digits only; registry ids `^<SERIES>_[0-9A-Z]+$` and equal to `<SERIES>_<toupper(code)>`.
- `data-raw/temp_loggers_nhg.R`: fetch, manifest, backup and registry in one script, `fetch = TRUE` because a Zenodo record never changes.
- `scripts/temp_loggers.R`: `place` and the report; the earlier Nechako record, the two-record comparison and the flag legend are written in.
- `scripts/temp_baseline_traits.R`, `temp_baseline_recover.R`, `temp_baseline.R`: read `water_2002_2025.rds`, `air_2002_2025.rds` and `validate_scores.rds` by name; own fits from `wet:::wet_fill_prepare()` with no screen.
- `scripts/temp_baseline_lib.R`: `tb_code_files` holds the lib, the rule, the recovery and scoring scripts, `scripts/temp_fill_validate.R`, `R/wet_temp_fill.R`, `R/wet_temp_gsdd.R`, `R/wet_donor_mean.R`, `R/wet_cv_folds.R`. `tb_cv()` builds each pool from `fold` and `related` alone.
- `scripts/temp_fill_validate.R`: `fill_read_date <- "20261203"`, `fill_inputs()`, `truth_years()`, `gsdd_year()`; the screened preparation is built from `wet_fill_flags()`, `wet_fill_swap()`; the package's own is `wet_fill_screen()`.
- `R/wet_cv_folds.R`: a fold is the first four characters of the station number.
- `data/checks/temp_baseline.txt` (frame `edfbc29809`, 209 stations, 889 station-years): baseline regression, 293.9 blocked and 298.0 leak-free °C-days against a benchmark of 97.5; not close.
- `data/checks/temp_loggers_nhg_15053907.txt`: 32 sites, 28 placed, 34,017 kept days, 30 complete growing seasons at 22 sites, 24 more needing only shoulders at 18 sites, 31 sites with 365 kept days; `NHG_01FW009` and `NHG_01FW010` within 0.5 km of ECCC stations.
- #276 (open, in no move): the baseline's rerun and the Skeena comparison on the screened fill, left stale by move 20.
- Move 32's branch (`origin/270-…`, no pull request yet): takes `q_lake`, `lk_table`, `lk_key`, `f_lk` from `scripts/temp_baseline_traits.R` with `tb_take()`, lists that file in its upload guard, and checks its rows against the frame the tracked frame report names.
- `scripts/temperature_bayesian_alignment_check.R`: `scope` holds the five baseline files; every top-level numeric constant in scope needs a registry row.
- `vignettes/articles/segment-temperature.Rmd` line 326 says small-stream loggers are not in wet yet; the Nechako series has been since move 19. Its wording is the owner's; reported, not in this move.

## At the resume (2026-12-04)

- Nothing the plan names moved on `origin/main` since the park (every `git diff --name-only` printed nothing); the branch was current.
- #269's body (author OWNER) answers all four open decisions with (a); recorded as decisions 8 to 11 in `task_plan.md`.
- The catalogue is the Skeena Salmon Data Catalogue, a CKAN site (`research/station_sources.md` names its host), so its listing is CKAN's `package_show`.
- Phase 0 under decision 8 (a): the database holds `whse_basemapping.fwa_stream_networks_mainflow_tree` (4,510,368 rows, read 2026-12-04); the baseline's links and pinned-cache checks go to #276 with Phase 4.
- The batch 35 members check printed `FREE #251`.
- No Upper Bulkley file is in wet's cache (`temp_loggers/` holds `nhg` only), so the build stops after Phase 1 for the owner's fetch.
- Under an agent, `fetch` mode would have made an empty version directory in the cache before `ubr_request()` refused, which would then have fixed the owner's version to that day; the script now refuses before it touches the cache, and `ubr_request()` refuses again.

## The Upper Bulkley files (the owner's fetch, 2026-12-04)

Fetched 2026-12-04 17:08 to 17:10 UTC by the owner's run: robots.txt and CKAN's `package_show` (the API path is allowed to every agent but those robots.txt names; its `*` group carries `Content-Signal: search=yes,ai-train=no,use=reference`), then 11 resources, every request 200, about 10 s apart, `_complete` written; version `20261204`. Two listed resources are links to other hosts (the dashboard, the map portal) and were not requested.

- **Holder and licence** (from the listing): "Upper Bulkley Water Temperature Monitoring Data and Reports", Fisheries and Oceans Canada Pacific Region, author Westcott, B.; ODC PDDL; listing modified 2026-10-06.
- **Files:** the aggregated hourly CSV (`ubr_water_temp_all_sites_2017-2025.csv`, 56 MB: `"",Date_time,Temperature_Celsius,Site`, 889,718 rows, 18 sites, 2016-07-21 18:00 to 2025-12-31 23:00, 145,653 NA temperatures); the same by site (a zip of 18 CSVs, `Date_time,Temperature_Celsius`, with a Read.Me); daily maximum and MWMT, aggregated and by site; the raw files in their original format (a zip, 96 current files by site plus "Older Versions"); air temperature at three sites (xlsx); the site coordinates (an xlsx though listed as CSV: `STATION_NA, EASTING, NORTHING, LATITUDE, LONGITUDE, ORGANIZATI, TYPE_OF_MO, SSDC_URL, Key, Alias, Aspect, Elev_m, Start Date, End Date, Status`, 18 sites); the 2016-21 data report and its appendices (PDF); a station map (JPEG); deployment and tracking forms (zip).
- **Site codes:** the files' `Site` is the coordinates file's `Alias` (`buck-cr-above-bessemer`); `Key` is a number 1 to 18. Under decision 11 (a) the id is `UBR_<alias without characters outside 0-9A-Z>` (`UBR_BUCKCRABOVEBESSEMER`), `code` the alias.
- **The raw zip holds files to leave out at the pin:** `__MACOSX/`, `.DS_Store`, Excel lock files (`~$…xlsx`), "Older Versions" folders, `Book1.csv` (a copy of the site list), and `_corrected`/`_error` variants beside a site's own file.
- **Step:** hourly; one site (`ubr-below-bulkley-lk`) stamps on the half hour from 2018-06-24 to 2020-10-25 (20,493 rows).
- **Two sites are Water Survey gauges' own sensors:** at `bulkley-river-near-houston` 93 % of readings equal 08EE003's in the ECCC archive to 3 decimals at the same Pacific standard hour, and at `buck-cr-at-houston` 56 % equal 08EE013's (all of them from 2021).

### The clock

The by-site Read.Me (Skeena Knowledge Trust, 2022-12-15): "These date-times were recorded in GMT-7:00 or UTC-8:00 (local time)."

- The aggregated file is a regular grid (no stamp repeated, 02:00 present on spring-forward Sundays), built with lubridate and filled with NA, so the grid cannot tell the clock.
- **The aggregated file keeps each raw file's stamps as written:** in every raw CSV deployment that overlaps it, 100 % of readings are equal at the same stamp, and 2 % to 54 % at a stamp an hour either way.
- **The raw files state their offset per deployment, and it changes within a site:** of the 96 current raw files, 36 state `GMT-07:00`, 17 `GMT-08:00`, 12 `PST`, 3 are Water Survey exports with no zone (equal to the gauge at UTC-8), and 28 state none (mostly the 2022-25 xlsx). At most sites the 2016-17 deployment is `GMT-08:00` and 2017-20 are `GMT-07:00`. There are overlapping and duplicate files (`_error`, `_corrected`, `Book1.csv`, `2021-25` beside `2022-24`).
- **The stated `GMT-07:00` is real:** against 08EE013 by summer (May to September), `buck-cr-at-houston` lines up best one hour ahead of Pacific standard time in 2018, 2019 and 2020 (its `GMT-07:00` deployments) and at the same hour, equal to the gauge, in 2021, 2022 and 2025; `bulkley-river-near-houston` (the gauge's own export) is equal at the same hour from 2018 on.
- **Corrected the same day (after decision 12): a HOBOware header's offset is the offset at export, not the clock.** Of the 95 current raw files (a prototype reader reads all 95: seven date formats, day and month swapped on spreadsheet-converted rows with days 1 to 12, Excel serials, Water Survey exports), 76 span a clock change with readings that day. Most `GMT-07:00` and `GMT-08:00` HOBOware files skip 02:00 on the spring-forward Sunday and stamp 01:00 twice on the fall-back Sunday: their stamps are Pacific local time (PST in winter, PDT in summer), which is why the `GMT-07:00` summers sat an hour ahead of the gauge. The nine 2019-20 files (stated `GMT-07:00`) show neither: fixed UTC-7. The Water Survey exports and the HOBOconnect `(PST)` exports show neither: fixed UTC-8. The aggregated file keeps each stamp as written: on the fall-back day it keeps the first of the two 01:00 readings, and the spring-forward 02:00 is NA.
- **The rule that settles every file:** (1) a file whose stamps skip or repeat at a clock change is local; (2) a file that spans a change with neither is fixed, at the offset it states (Water Survey and `(PST)`: UTC-8); (3) a file spanning no change takes its stated offset, which for a stated `GMT-0X` equal to Pacific local time over its whole span reads the same either way; (4) a file that states nothing usable takes the clock under which its readings equal an overlapping settled file's at the same instant (`bulkley-river-below-mcquarrie_2022-24`: UTC-7, 28 of 49 equal against 2 at UTC-8, and no fall-back repeat; the McQuarrie 2020-21 `.xlsx` and `_corrected.csv`: the same 4,127 readings at the same wall-clock times as the `(PST)` `.csv`, so UTC-8). Each aggregated reading then takes the clock of the raw file that holds its value at its stamp, and a reading two files with different clocks both hold is dropped.
- **What the pin settles (`data/logs/269/ubr_pin_3.log`):** 94 of the 95 current raw files read (`Book1.csv` is a copy of the site list); 58 local, 14 fixed UTC-7, 21 fixed UTC-8, 2 open; after round 1 of the branch review (refused readings had been swallowed into runs), 739,419 of the aggregated file's 744,065 readings put in UTC (310 runs, `data/logs/269/ubr_pin_6.log`); after round 3 (two readings at one instant refused), 739,415 (309 runs, `ubr_pin_7.log`). Open: `bulkley-river-below-mcquarrie_2020-21.xlsx` (states `GMT-08:00`, spans no clock change, overlaps its neighbour at one reading), the source of 4,447 aggregated readings, April to October 2021, which are left out; and `maxan-cr-below-foxy_2020-21.xlsx`, which the aggregated file did not use.
- **One contradiction the rule cannot place:** at `maxan-cr-below-foxy` the 2020-21 export and the 2021-25 export hold the same readings in summer 2021, the 2020-21 export stamping each an hour later. No pair of standard clocks gives that, so one of the two exports' 2021 stamps is not what its file says. The aggregated file follows the 2021-25 export (equal at every stamp), read as local; if it is wrong there, that summer's day boundary at one site is an hour off.
- **So no one `clock_offset` per site fits.** The plan's Phase 2 stops here (an offset that changes between deployments); the fork is under `task_plan.md`'s `## Open decisions`.

Measured with scratch probes over the cache only (the archive's hours from move 19's cache, `eccc_hours.rds`, read 2026-11-27); no request.

## What is not known until the owner's fetch

The Upper Bulkley dataset's file names, sizes, columns, site codes, time step, time format, flags, years and clock. #251's body says: an aggregated CSV of about 56 MB, the same by site, the raw files, a site coordinates CSV, and the program's 2016–21 data report; hourly, from 2016; Open Data Commons PDDL.

## Guards and the defect each was shown to catch

(filled as each guard lands)

| guard | defect restored | went red? |
|---|---|---|
| the request refuses under an agent (`ubr_request()`) | the `ubr_agent_refuse()` call removed | yes: "the real request function refuses under either agent variable" |
| a file-name clash stops before the first download | the duplicate check made `FALSE` | yes: "a name clash stops before the first download" |
| an off-host redirect is refused | the effective-host check made `FALSE` | yes: "a redirect off the catalogue's host is refused" |
| an off-host resource is listed and not requested | `on_host` forced `TRUE` | yes: "a resource on another host is listed and not requested" |
| any status but 200 stops | the status check made `FALSE` | yes: the resume test and "a status other than 200 stops" |
| a resumed run keeps its first version | the version always today | yes: the resume test |
| a disallowed resource path stops before any download | the robots check on resources made `FALSE` | yes: "a disallowed resource path stops before the first download" |
| robots that disallow the API fall back to the page | the listing always the API | yes: the fallback test |
| (the test's own `expect_message()` reads later messages) | its regexp changed to one no message matches | yes: the off-host test |
| names that differ only in case clash (round 1) | the comparison made exact | yes: the case test |
| one of the fetch's own names, in another case, is refused (round 1) | the own-name check made exact | yes: the case test |
| a request that fails in transit is logged (round 1) | its log row removed | yes: the transit test |
| no `_complete` when nothing on the host is fetched (round 1) | the empty check made `FALSE` | yes: the nothing-to-fetch test |
| a page link neither root-relative nor absolute stops (round 1) | the check made `FALSE` | yes: the unresolved-link test |
| a byte-order mark before robots.txt's first line (round 1) | both strips removed (either alone covers both forms in a UTF-8 locale) | yes: the robots test; R 4.5's `readLines()` already drops a file's BOM, so the test passes the vector |
| each redirect hop is held to robots.txt before it is requested (round 2) | the hop's robots check made `FALSE` | yes: the redirect test |
| each redirect hop is held to the catalogue's host before it is requested (round 2) | the hop's host check made `FALSE` | yes: the redirect test |
| at most 5 redirects (round 2) | the cap raised to 50 | yes: the redirect test |
| a same-host resource listed over http is fetched, over https (round 2) | the upgrade removed | yes: the host test |
| hosts compare without the default port and case (round 2) | `:443` kept; case kept | yes: the host test, each |
| dot segments refused in the canonical form (round 3) | the pattern made never to match | yes: the canonical-form test |
| encoded slash or backslash refused (round 3) | the pattern made never to match | yes: the canonical-form test |
| userinfo and a trailing-dot host refused (round 3) | the host pattern made `.` | yes: the canonical-form test |
| `/` before a query-only path (round 3) | removed | yes: the canonical-form test |
| root- and scheme-relative listing URLs resolved (round 3) | the root-relative branch removed | yes: three tests |
| printable-ASCII file names (round 3) | the check removed | yes: the ASCII test |
| a redirect's Location in the canonical form (round 3) | `ubr_location()` taking a Location as given | yes: the redirect and canonical-form tests |
| characters outside RFC 3986's set refused (round 4) | the character check made `FALSE` | yes: both canonical-form tests |
| an encoded unreserved character refused (round 4) | that check made `FALSE` | yes: both canonical-form tests |
| hex upper-cased in the canonical form (round 4) | removed | yes: both canonical-form tests |
| robots rules brought into the canonical form (round 4) | removed | yes: the libcurl/robots test |
| HTML character references decoded in page links (round 4) | the decoding removed | yes: the HTML test |
| robots.txt read again on every run (round 4) | the removal of the kept copy dropped | yes: the resume test |
| every HTML reference read, in one pass (round 5) | a second pass; the first reference only | yes: the HTML test, each |
| a robots rule decoded once, a bare `%` literal (round 5) | the bare `%` kept bare | yes: the libcurl/robots test |
| an on-host URL out of the canonical form stops (round 5) | the check dropped | yes: three tests |
| a URL naming no host stops (round 5) | the check dropped | yes: two tests |
| userinfo and a trailing dot do not hide the catalogue's host (round 5) | each strip removed | yes: the host-listing test, each |
| another host's URL is not held to the strict form (round 5) | the strict form required of every row | yes: the host-listing test |
| the catalogue's host name on another port or scheme stops (round 6) | the stop dropped | yes: the host-listing test |
| a URL libcurl cannot parse stops unless it plainly names another host (round 6) | the stop dropped | yes: two tests |
| libcurl's trailing-dot host is the catalogue's (round 6) | the dot kept | yes: the host-listing test |
| only the default port is the catalogue (round 6) | the port ignored | yes: the host-listing test |
| an empty or zero-padded port refused in the canonical form (round 6) | any digits accepted | yes: the host-listing test |
| another host's row only where the authority is a plain host name (rounds 7, 8) | round 6's lenient rule; userinfo allowed | yes: the host-listing test, each |
| a row neither on the host nor plainly another's stops (round 8) | the stop dropped | yes: two tests |
| the canonical form tests its input's bytes before folding case (round 9) | the byte test removed | yes: the host-listing test |
| the plain-host test reads the authority's bytes before folding case (round 9) | the test made on the folded authority | yes: the host-listing test |
| `ubr_curl_parts()` gives no host for a non-ASCII one (round 9) | the byte test removed | yes: the host-listing test |

## /code-check on Phase 1: the mechanism and its enumeration

Rounds 1 to 9 kept finding one mechanism (round 3 named it): each guard checked the script's own text form of a thing while the effect landed on another system's canonical form of it (libcurl's parse and normalised path, a redirect's target, APFS's folded file names, CKAN's relative URLs, a browser's reading of HTML references, RFC 9309's comparison). Rounds 2 and 4 to 9 each found a defect inside the previous round's fix, so a clean round does not end the loop; the end is this enumeration, taken from `data-raw/temp_loggers_ubr.R` at round 9's fixes, and the rule each row now follows: what is requested is decided by libcurl's own reading and sent only in a form every reader agrees on (the canonical form), and a row is skipped as another host's only in a form every reader agrees on (a plain host name); every other form stops. Rounds 6 to 8 showed that a blacklist of parser quirks does not converge, so both are whitelists, and each tests the bytes as written (round 9: `tolower()` maps U+0130 and U+212A to ASCII letters, so a test after folding case let a non-ASCII host through).

| member of the set | where | in which form | covered |
|---|---|---|---|
| the downloader is called | one site, inside `request()` | `request()` refuses a URL that is not `ubr_url_canon()` of itself | yes, by construction (with the table's canonicalisation removed, this is what stops the run: shown by hand) |
| `request()` is called | one site, in `get()`, per hop | the URL `get()` was given, or a hop's canonical Location | yes |
| `get()`: robots.txt | a constant URL, requested again on every run, a resume included | canonical; no robots check (always allowed, accepted) | yes (round 4: a resume had reused a copy of any age) |
| `get()`: package_show, the dataset page | constant URLs | robots on the constant path | yes |
| the dataset page's links | `ubr_resources_html()` | HTML character references decoded in one left-to-right pass, every reference read (any it does not read stops) | yes (rounds 4, 5) |
| which resources are on the host | `ubr_resource_table()` | after resolving a root- or scheme-relative URL: on the host when libcurl would reach it there (`ubr_on_host()`: the catalogue's host, over http(s), on the default port); another host's only when the whole authority is a plain host name (letters, digits, dots, hyphens, an optional port: no userinfo, backslash, percent, space or non-ASCII, on which libcurl, browsers and Python's `urlsplit` disagree) other than the catalogue's, and then listed as listed and never put through the strict form; a link of another scheme (`ftp://`) whose authority is a plain other host is listed the same way, never requested; every other row stops (the catalogue's host name on another port or scheme, an unparseable or ambiguous authority, a link with no `scheme://` authority, such as `mailto:` or a bare path) | yes (rounds 5 to 8) |
| what an on-host resource is requested as | `ubr_resource_table()` | `ubr_url_canon()`, which refuses any character libcurl would encode or reject, any `%XX` a server decodes into another path, dot segments, encoded slashes, userinfo, a trailing-dot host, an empty or zero-padded port; one it refuses stops; over https | yes (rounds 3, 4, 6) |
| robots on each resource | `ubr_resource_check()` | the canonical URL's path, each rule brought into that form in one pass (RFC 9309, 2.2.2; a bare `%` is `%25`) | yes (rounds 3, 4, 5) |
| a redirect hop | `get()` | the Location in the canonical form (`ubr_location()`), then `ubr_on_host()` (libcurl's parse) and robots before it is requested | yes (rounds 2, 3, 6) |
| the final 200's host | `get()` | `ubr_on_host()` on the URL libcurl reports | yes (round 6) |
| file-name comparisons | clash, own names, the resume skip | printable ASCII only, compared case-folded: on ASCII, case is all the filesystem folds | yes (rounds 1, 3) |
| `_complete` | one site, after the loop over every on-host resource | each either returns its own file (names unique as folded), renames its 200 body, or stops | yes; another host's resource absent by design; an HTML link the download pattern misses is not listed (`dataset.html` is kept, and the pin reads the listing) |

Every text transform in the script, from `grep -n "tolower\|toupper\|trimws\|curl_unescape"` at round 9's fixes (checked against the code in round 10), and why a decision after it holds:
- `ubr_url_canon()`: folds scheme and authority only after its byte-level ASCII test refused anything else.
- the table's plain-host test: reads the authority's bytes; `tolower(auth)` is computed for every row (R's `&` does not short-circuit) but decides only where the byte test passed.
- `ubr_curl_parts()`: no host for a non-ASCII one; its scheme fold is on libcurl's ASCII scheme.
- `ubr_url_parts()`: its scheme and host folds read only the catalogue's constant URL and canonical output, both ASCII.
- the robots rule hex fold (`toupper`): on hex digits.
- the file names: `curl_unescape()` gives the name, `tolower()` folds it before the printable-ASCII byte test, and the fold is used only where that test passes (the two are combined with `|`, so a non-ASCII name is refused either way); a name that is not valid UTF-8 (`%FF`) makes `tolower()` stop the run, before any download, with R's own message.
- robots.txt: the directive-key and agent-name folds (`trimws`, `tolower`) decide only which line is a Disallow and which group applies; a non-ASCII key read as `disallow` only refuses more, and `wet` and `*` contain neither letter `tolower()` maps.

Two mutations stay green and are equivalent, not unguarded: classifying the table by the lenient host instead of libcurl's is still caught by the same-host-name stop, which is libcurl's; and a redirect hop's URL is canonical, where the lenient and libcurl hosts agree (round 6 checked that).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| At 13:46 UTC GitHub's API rate limit was spent; `gh api ... --jq .body > file` wrote the 403's JSON into the file, the append went after it, and `gh issue edit --body-file` (output sent to `/dev/null`) succeeded, replacing #269's body with that text | Restored at 13:53 from the body's own last revision (12:56 UTC, read through GraphQL `userContentEdits`), not the copy read at 12:28, which two later edits had moved; read back identical. A body read now goes to a file whose exit status is checked before any edit |
| The first plan edit replaced from the first `## Open decisions` in the file, a mention inside a sentence, and deleted decisions 1 to 7 (round 1) | Rebuilt from HEAD, matching the heading at the start of a line |

## Phase 2's guards, each with its defect restored (2026-12-04)

In a detached copy of the branch, one mutation at a time, the named test file run with `NOT_CRAN=true`:

| guard | mutation | failures |
|---|---|---|
| id drops non-ASCII before upper-casing | `gsub()` after `toupper()` | 1 |
| reader refuses a stamp of the wrong length | length check removed | 1 (after the trailing-`Z` case was added) |
| clock table refuses overlapping runs | check removed | 1 |
| manifest takes https only | check removed | 1 |
| record rule only on fetched rows | applied to every top-level row | 6 |
| local run's repeated hour dropped | `"repeated"` never set | 2 |
| years outside 2007-2025 refused | check off | 1 |
| shared file cut to the site's code | cut removed | 1 (after the no-clock-table test was added; with a clock table the id map drops other sites' readings too) |
| a clock carrying a name read by value | `identical()` back | 1 (after the direct test was added; `ubr_assign()` builds unnamed clocks) |
| neighbour rule's minimum and margin | `eq >= 1` | 1 |
| skip or repeat means local | rule off | 1 |
| an open file blocks the readings it holds | `any(open[j])` removed | 0: equivalent, an open file's instant is NA, so the disagreement branch takes the reading to the value check |
