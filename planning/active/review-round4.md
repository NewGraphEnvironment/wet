# Code review, round 4: every statement and every guard (#341)

Read at 1577c165 against `origin/main`. An enumeration, not a sample. Runs of `scripts/departure_site.R` and `scripts/temp_baseline_loggers.R` were in flight and were left alone.

**For the runs in flight: no code defect in `scripts/departure_site.R`, `scripts/departure_site_lib.R` or `scripts/departure_site_snow.R`.** Finding 1 is one sentence in the first file's header. It changes no number, so the runs need not stop for it.

## Checklist read

- code-check-python.md: in full (the diff has no Python).
- code-check.md: the prose of the 14 H3s under Mechanisms, table rows and evidence blocks skipped; "Do not edit files a long test run is reading", "Documentation Staleness", "Test the cold/create path of idempotent code, not just the warm no-op", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Secrets in Committed Files". 18 of 39 not read.
- code-check-r.md: the opening part (up to 2,600 characters, evidence skipped) of 31 sections, among them Postgres row order, a CTE used once, a database driver's value, `system2(stdout = TRUE)`, as.POSIXct on a Date, `clusterApply()`, duckdb and `icu`, `sort()` and `order()`, `stats::aggregate()`, `match()` and NA, `modifyList()`, `$` on a list, `tryCatch()`, `identical()` on two reader results, Rscript reads a script as it runs, a `function(...)` mock, `tolerance`, and tests under `R CMD check`. 108 of 139 not read.
- code-check-spatial.md: the opening part of 9 sections (the four FWA rules, the main stem's downstream end, a point on a polygon edge, a name is not a key, a coordinate stored as an attribute, GDAL's reservation and PSOCK workers). 94 of 103 not read.
- code-check-shell.md: 2 sections (Git plumbing calls; reading a file line by line). 76 of 78 not read (the diff has no shell script).

index, diff and changed files read from file

## Findings

1. **[severity: fragile]** scripts/departure_site.R:240-242 and scripts/departure_donors_rule.R:183-184 — "joined only because the reader leaves out its days from 2021-01-02 to 2023-04-25" is false of the join. The registered join rule joins 08NH0001 to 08NJ168 with those days in as well: `data/checks/station_hydat_join_years_20261028.txt` lines 153-154 read JOINED both ways (13.15 over 10 years with them, 11.16 over 8 without, in a range of 7.08 to 18.47), the shipped table joined the pair before this branch, and research/station_sources.md:187 says it "joined too". Both amendments use "joined" for that join (`continues_hydat`). What is true is that the owner lets these two scripts read the joined record because those days are left out.
  - **Inside an earlier fix:** yes, round 1's (08aa950d reworded this clause in both files and kept "only because").
  - **What a correction costs:** in the donor rule, a new `rule_commit` in `scripts/departure_donors.R`, free now since that script has not been run. In `scripts/departure_site.R` any edit changes the md5 every series is checked against, so all the site runs would be made again. Correct the donor rule before its run, and leave the site header for the next edit that has to rerun the sites, or correct both now if few runs are done.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

2. **[severity: bug]** research/station_snap.md:71 and :73 — rerunning `scripts/wb_stations.R` on a migrated database "would change 08KD006's ... and nothing else", and until the refit it "does not reproduce `stations_20260717.rds` at that one row; this is the known difference". Since 0630b8d5 it also differs at the seven moved gauges and in `lake` at 36 refused rows, as line 21 of the same file and CLAUDE.md:25 say. Whoever runs the refit from this section would take the other rows for an unexplained change. Measured: the stations file holds the old segments at the seven, and 16 calibration and 20 test rows refused with `lake` TRUE or FALSE.
  - **Inside an earlier fix:** yes, round 1's (d36e75db corrected line 21 and CLAUDE.md:25 and left these two copies).
  - **Rule:** code-check.md "Documentation Staleness"

3. **[severity: bug]** CLAUDE.md:68 — `scripts/departure_donors.R` is said to test "under the rule in `scripts/departure_donors_rule.R` (registered at a7455e45 before the script existed; the script refuses another version ...)". Its `rule_commit` is now 08aa950d, Amendment 1, so it refuses the a7455e45 file, runs the amended rule and reports both versions. The plan's box for CLAUDE.md is ticked, so nothing left in it would catch this. research/chinook_sites.md:151 has the same sentence, but the plan still holds that file's revision open.
  - **Inside an earlier fix:** no (ee10de5c and 9f22b079).
  - **Rule:** code-check.md "Documentation Staleness"

4. **[severity: bug]** CLAUDE.md:134 — of `scripts/temp_baseline_traits.R`: "run on the shipped run it does not stop, it builds another frame and rewrites its tracked report". Since the snap moves gauges it does stop, before it writes any frame or report, and it stops the same way from the worktree on a set-aside run that this sentence recommends, because the snap comes from the code and not the run. CLAUDE.md:25 and research/station_snap.md:22 say it stops and that the frame cannot be rebuilt until the refit, so the project file contradicts itself, and this copy sends a reader to a set-up that cannot work. Checked: the script's comparison with the stations file (its lines 114-128, ahead of every write but `dir.create()`); the file and the tracked frame both hold 08KH006 on 702643498, and the live snap now returns 702643531.
  - **Inside an earlier fix:** no (0630b8d5 changed the snap; round 1's d36e75db and the later rounds did not reach this copy).
  - **Rule:** code-check.md "Documentation Staleness"

The mechanism is round 3's again, in its quieter half. Findings 2 to 4 are copies: the fact was corrected where the change was being made, and the other places that state it were not looked for by what they claim. Finding 1 is a reason written from the decision, where the report it rests on says otherwise.

Private text: the added lines outside `planning/` were searched for home paths, host names, addresses, logins, keys and private repository names. The one hit is the documented default of a local database variable, already used across the scripts.

## Set A: statements

One row per fact, with every copy the branch wrote or changed and each older copy found by searching for the claim. "Now" means measured in this round. "Holds by reading" means the sentence describes code and was compared with that code; the script was not run.

| # | statement | where | verdict |
|---|---|---|---|
| | **The site amendment** (`scripts/departure_site.R`:232-259) | | |
| 1 | The two pairs: 08JC017 by 08JC0002, 08NJ168 by 08NH0001 | departure_site.R amendment; departure_donors_rule.R amendment; departure_donors.R header; CLAUDE.md:119; research/station_sources.md (join section); dd_joins comment | holds: `hydat_join_20261028.csv` and `wet_hydat_joins()` give these two and no other |
| 2 | 08JC017 is in Naver Creek's box; 08NJ168 is in no site's box | departure_site.R; departure_donors_rule.R | holds, measured now: HYDAT coordinates against the four boxes of `departure_sites.csv` |
| 3 | Five Mile Creek is "joined only because" the reader leaves out its days | departure_site.R:240-242; departure_donors_rule.R:183-184 | **false as written: finding 1** |
| 4 | Each day counts once; provincial stations are read under the HYDAT number alone | departure_site.R; departure_donors_rule.R; lib comment on `site_joined_daily()` | holds: read `site_joined_daily()` (stops on a repeated station-day), `dd_once()`, `dd_outside()` |
| 5 | Every other gauge keeps approved days only; every statistic, pool, threshold and verdict rule is unchanged | departure_site.R; departure_donors_rule.R (twice) | holds: the box read is `sources = "hydat"`, only the joined rows are replaced, and no threshold changes in the diff |
| 6 | A failed read of a joined gauge stops the run | departure_site.R; lib comment | holds: a skipped-source warning, a stale join table, no provincial day, or approved days that differ each stop |
| 7 | The report says so only where the box holds such a gauge, so other sites' reports do not change | departure_site.R; report template line | holds by reading: the added text is empty when `joined` is empty (it is the line under the title, not the first) |
| 8 | A joined target or snow gauge is not covered: this script and the snow script stop on one | departure_site.R; departure_site_snow.R comment | holds: one stop in each, read |
| 9 | The rds carries `joined`, the record a joined gauge was read from, or NULL; its readers refuse a series whose record is not today's | departure_site.R; lib comment on `site_joined_key()`; lib comment on `site_joined_current()` | holds since 1577c165: the key is taken beside the read, the lib's md5 when it is sourced; the three readers of a site series call the check |
| 10 | "The table stands for the station registry, the stored days, the days left out on reading and the regulation status" | lib comment | holds: `wet_hydat_joins()` compares each with the package's |
| 11 | What had been seen before the amendment: approved-days reports only, 08JC017's 10 baseline years, no joined carry or score | departure_site.R; departure_donors_rule.R | holds: 10 complete migration years in 1981-2010, measured; the tracked reports predate ee10de5c |
| | **The donor amendment** (`scripts/departure_donors_rule.R`:163-205) and script header | | |
| 12 | The population falls from 75 stations to 73 | departure_donors_rule.R | holds, measured now: 52 provincial and 23 Water Tool stations are natural, both joined stations among them |
| 13 | +0.0317 leave-one-gauge-out, +0.0147 leak-free; 08NH0001 the only outside station behind 7 of 50 and 8 of 53 | departure_donors_rule.R | holds, measured now: tracked report lines 36, 38, 70, and its per-gauge rows (7 and 8 name 08NH0001 alone) |
| 14 | "Window-years with no unchecked day only" covers the joined gauges' years too | departure_donors_rule.R; departure_donors.R | holds: `checked` is taken from `dat$joined` |
| 15 | Read apart, the gauge's years since 2016 stood outside its baseline and its station entered as a stranger | departure_donors_rule.R | holds: the script as registered read HYDAT only and listed both stations as candidates |
| 16 | The report gives both verdicts on the same inputs, over all gauges each scores and those both score; sections 1 to 6 the amended rule's, 7 the two | departure_donors_rule.R; departure_donors.R header; report template lines (2) | holds by reading; the script has not been run |
| 17 | The script refuses a rule file other than `rule_commit`'s; an amendment moves `rule_commit` | departure_donors.R:4; CLAUDE.md:68; research/chinook_sites.md:151 | holds in the script; **CLAUDE.md:68 is stale: finding 3** |
| 18 | The run stops when the pools at 08KA012 and 08KE014 differ from the Swift and Naver reports' count lines | departure_donors.R header | holds by reading; needs both new site reports first, as the plan orders them |
| | **Five Mile Creek's days** | | |
| 19 | Days from 2021-01-02 to 2023-04-25 are left out, 828 of them | R/wet_station_daily.R (and man); R/wet_bcenv_daily.R; CLAUDE.md:119; research/station_sources.md:131, 196; departure_site.R; departure_donors_rule.R | holds: `wet_bcenv_faults`, the years report's span, and the harvest's 828 |
| 20 | Two to four times the largest of any federal year, at five nearby gauges, in 2021 and 2022 | R/wet_station_daily.R (and man); R/wet_bcenv_daily.R; research/station_sources.md | holds: 2.1 to 4.3 in the years report |
| 21 | Nothing in the province's files marks the days; 823 of 828 fully graded, most hours Very Good | R/wet_station_daily.R (and man); R/wet_bcenv_daily.R; research/station_sources.md:197 | holds: the years report's grade lines (16,827 Very Good hours) |
| 22 | Every month high but June 2021, and June 2022 with too few days; October 2016 high | station_hydat_join_years.R header; research/station_sources.md | holds: 26 of the span's 28 months, plus 2016-10 |
| 23 | The years on either side sit within or just above the range; 2023's rest is 18.30 against 17.14 | research/station_sources.md | holds: the by-year table of the years report |
| 24 | January 2022 reads 7.63 against a highest federal January day of 0.848 | research/station_sources.md | holds: the years report |
| 25 | With the days in, the join's median was 13.15 over 10 years and it joined too; without, 11.16 over 8 | research/station_sources.md:187; years report lines 153-154; join report and csv | holds; it is what contradicts finding 1's sentence |
| 26 | They are dropped after the bound's median is taken, so no cap moves, and come back by deleting the row | R/wet_bcenv_daily.R; research/station_sources.md:131; station_sources_bound.R comment; test comment | holds: the filter follows the cap; the bound script passes `faults = NULL` and its constants did not move |
| 27 | They are missing like any gap inside one source, so no warning names them | R/wet_station_daily.R (and man) | holds: the seam warning compares sources only |
| 28 | A row is the owner's decision; the years script holds the table to the days it measures | R/wet_bcenv_daily.R; CLAUDE.md:119; station_hydat_join_years.R header | holds: the script stops on another span |
| 29 | The years script reads stored days before any read-time rule, writes no time, decides nothing | station_hydat_join_years.R header (3 sentences); report line | holds by reading |
| 30 | The test's definitions: references, monthly ratio, high month, excursion, high day, end days | station_hydat_join_years.R header (6 sentences) | holds: each compared with its code |
| | **The join table and its staleness** | | |
| 31 | A change to the bound, the hours, the faulty days or the regulation status means rerunning the join script | R/wet_station_daily.R comment; R/wet_bcenv_daily.R comment; station_hydat_join.R header; CLAUDE.md:35, 119; research/station_sources.md | holds: `wet_bcenv_read_key()` hashes the first three (read key and days key reproduced now), and the table carries the regulation md5 |
| 32 | The departure site and donor scripts read the joined record; the others that name their sources read HYDAT alone | CLAUDE.md:119 last sentence; research/station_sources.md:189 | holds since 1577c165: every `wet_station_daily()` call in `scripts/` and `data-raw/` read |
| | **The harvest, the bound and the regulation rerun** | | |
| 33 | 215,168 days under the shipped rules, 208 dropped by the bound, 828 as a fault, 110 passing; 66.5 % unchecked | research/station_sources.md (2 sentences); harvest report lines; harvest script header | holds: the tracked harvest report, whose code md5 is the script's; 215,168 - 208 - 828 = 214,132 |
| 34 | No status moves of 261; the counts of natural, regulated and unknown | research/station_sources.md; regulation report; plan and progress | holds: the shipped csv against `origin/main`'s, all 261 statuses equal, and the counts tabulated now |
| 35 | The regulation picker keeps its registered rule and does not move a snap | station_regulation_lib.R:144-147; research/station_snap.md:26 | holds: it runs its own copy of the query |
| | **Provisional days and their stamps** | | |
| 36 | A gauge the archive never reads above 0 gives no provisional flow; 08MG022 is the one of 298; 14 others hold some zeros and keep them | R/wet_station_daily.R (and man); `wet_never_flowed()` comment; CLAUDE.md:114; research/station_flow_departure.md | holds: the stamps report (1,400 days), and the filter read |
| 37 | It is judged on the archive's whole record, whatever `from` and `to` are; a failed read names no station | code comments (2); research/station_flow_departure.md; test comment | holds: `dry` is set before any cut; zero rows give an empty set |
| 38 | Its zeros are left out of the real-time feed too when both are asked; a day the feed reads above 0 stays | R/wet_station_daily.R (and man); code comment | holds: the `rt` filter |
| 39 | 07:00 UTC at 20 of the 38 UTC-7 stations (08N, 19, and 10DA001), 08:00 UTC at the other 18 (07E, 07F, 10B, 10C) | R/wet_station_daily.R comment; research/station_flow_departure.md | holds: the stamps report |
| 40 | The label is HYDAT's day at every station compared (267), 13 of the 18 among them; 5 in 10BE have no overlap | R/wet_station_daily.R comment; research/station_flow_departure.md; CLAUDE.md:114 | holds: the stamps report |
| 41 | The stamps script reads the archive once, needs 60 days, and a rerun on another day reads other rows | station_day_stamps.R header (4 sentences); CLAUDE.md:114 | holds by reading |
| 42 | UTC-7 for most stations in the Peace and the Liard and for part of the Columbia and Kootenay | R/wet_temp_daily.R (and man) | holds, counted now from `tidyhydat::allstations`: 40 of 65 in area 07, 25 of 34 in area 10, 268 of 868 in 08N |
| 43 | The provincial files hold four stations in areas 07 and 10, all UTC-7 at ECCC; most of 07E, all of 10A, 10BA001 and 10BB002 are UTC-8 | R/wet_bcenv_daily.R comment | holds, counted now: 07FA0001, 07FC0001, 07FC0002, 10CD0001; 25 of 28, 7 of 7, and those two |
| 44 | UTC-7 is "the Peace and parts of the Kootenays" (an old copy, not edited) | R/wet_temp_fill.R:84 (and man) | imprecise and already recorded for a later change, since an edit there stales the temperature recovery report; not a finding |
| | **The snap** | | |
| 45 | The rule: an accepted snap off its watershed's own line goes to the nearest own-line segment of the same code, within 500 m and 2 %, accepted too; else it stays | R/wet_station_snap.R (and man); code comments (4); CLAUDE.md:25; research/station_snap.md; station_snap_compare.R header | holds: `wet_snap_off()`, `wet_snap_river()`, `wet_snap_move()` read, and 13 gauges snapped live now |
| 46 | 29 of 1,867 matched gauges move, 7 of 453 the balance uses or tests on; no other changes | CLAUDE.md:25; research/station_snap.md (2); research/README.md; compare report | holds: the compare report; the filter added after it (edge type 6010) changes none, every target being of type 1000, 1050, 1200 or 1250 |
| 47 | Quesnel River near Quesnel: 0.28 against 221; the river's nearest segment has no lookup polygon and so is no candidate | research/station_snap.md (2); R/wet_station_snap.R (and man) | holds: the compare report, and 702643531 returned live |
| 48 | Why 2 %: 07GC001's own-river candidate has 9 % more area | research/station_snap.md | holds, probed live with `river_dev = 0.1`: +9.2 % |
| 49 | 8 of the 37 stay, at the distances given | research/station_snap.md; compare report | holds, measured now: 779, 634 and 697 m; 1,936, 1,538, 2,120 and 2,732 m; 08NH093 none within 3 km |
| 50 | `lake` is `NA` where refused; it had been TRUE at 20 and FALSE at 378; unchanged at accepted gauges but 08NM050 | R/wet_station_snap.R (and man); CLAUDE.md:25; research/station_snap.md; research/README.md | holds: the compare report, and 08KD001 and 08NM050 live |
| 51 | The balance's published flow differs by at most 2.2 % between the two segments (10BC001); routed 0.014 against 40.7 at 07GC001 | research/station_snap.md | holds: the compare report |
| 52 | A rerun of `scripts/wb_stations.R` differs at the seven moved rows and in `lake` at 36 | CLAUDE.md:25; research/station_snap.md:21, 71, 73 | holds in the first two (measured now: 16 and 20 refused rows, none `NA`); **:71 and :73 are stale: finding 2** |
| 53 | `scripts/temp_baseline_traits.R` stops where its snap differs from the stations file | CLAUDE.md:25; research/station_snap.md:22; CLAUDE.md:134 | holds in the first two; **CLAUDE.md:134 says it does not stop: finding 4** |
| 54 | The site and donor reports' row: which moved gauges are in which box, the six whose watershed code changes, the six that keep theirs | research/station_snap.md:23 | holds, measured now: complete migration years and boxes for the moved natural gauges; codes compared before and after |
| 55 | The other rows of that table: air check, channel scripts, logger sites, article maps | research/station_snap.md:24-27 (4) | holds: callers of `wet_station_snap()` listed now; the map gauges and the article's eleven temperature stations hold none of the 29 |
| 56 | At its own segment each trait of the three temperature gauges differs by under 0.01 standard deviation; the pick there is not the river's flow (#361) | research/station_temperature_fill.md:116, 214 | holds: `temp_baseline_own_line.txt`, on the frame that is still the tracked one |
| 57 | The distance search runs first in its own query; 6010 is left out as `fwa_indexpoint()` leaves it out | R/wet_station_snap.R comments (2); test comment | holds: the SQL read, and the function's definition in the database |
| 58 | `wet_own_line_sql` is `routed_own_line_sql`, held by a test | code comment; research/station_snap.md | holds: the two strings and the test read |
| 59 | What the compare script checks and when it stops; byte-identical on one database and build | station_snap_compare.R header (5 sentences); CLAUDE.md:25 | holds by reading; not rerun |
| 60 | `vm_catchments()` takes the measure on the snapped segment itself, equal at every gauge drawn | vignette_map_lib.R comment; research/station_snap.md:27 | holds: read, with its three callers; none draws a moved gauge |
| | **Records left as they are** | | |
| 61 | The discharge-in-air2stream reports read flow as at v0.16.1; the later edits stale the inputs key | CLAUDE.md (air2stream paragraph) | holds, checked now: `R/wet_station_daily.R` is identical at v0.16.1 and at `origin/main`, and changed on the branch |

## Set B: guards

| # | guard | computed from | what would pass wrongly |
|---|---|---|---|
| 1 | `site_lib_md5` (1577c165) | md5 of the lib when it is sourced | a lib edited during a run is recorded as run; a run started outside the root gives `NA`, which `site_joined_key()` stops on |
| 2 | `site_joined_key()` (1577c165) | provincial snapshot, join table md5, lib md5; NULL with no joined gauge | a change to the rest of the read path in `R/` passes; already recorded in round 3, and the script's own md5 has always had that gap |
| 3 | `joined_key` in `departure_site.R`:310 | taken beside `joined`, before the read | an edit between the two lines; not reachable in practice |
| 4 | `site_joined_current()` | the saved key against today's | none found: a series with no `box_gauges`, no key or another key is refused. The series now on disk for Naver predates the key and is refused |
| 5 | `site_snow_current()` | md5 of the site rds on disk against the one the snow run recorded | none found: NULL is refused, and a site rerun changes the file |
| 6 | `site_series` in `departure_site_snow.R` | md5 taken just before `readRDS()`, per window set | a file replaced between the two lines; a site run and its snow run are sequential |
| 7 | Readers: `chinook_sites_data.R` (`read_series()` and its loop), `short_record_vignette_data.R`, `departure_site_snow.R` | the two checks above, after `code_md5`, release, site and windows | none found: file names are built the same way on both sides, and the later re-read in the first is of a checked file |
| 8 | Stop on a joined target | the site row against the join table | none found |
| 9 | Stop on a joined snow gauge | the snow gauges against the join table | an extension's donor chain is not checked, but it needs 30 years and 08JC017 has 10 to 15 |
| 10 | `site_joined_daily()`'s stops | skipped-source warnings, approved days equal, provincial days the same set, no repeated station-day | a skipped-source warning reworded in `R/` would pass the pattern, and the provincial-day check then stops it |
| 11 | `wet_bcenv_faulty()` in the reader | `wet_bcenv_faults`, both ends inclusive | none: an empty table or NULL leaves every day |
| 12 | `wet_bcenv_read_key()` | bound, hours, fault rows | none: changing a row changes the key (test read) |
| 13 | `wet_hydat_joins()`'s refusals | registry, days key, read key, regulation md5 | the HYDAT release the table was made at is not compared; recorded earlier, and the pinned release is the table's |
| 14 | `wet_never_flowed()` with the provisional and real-time filters | the archive's whole record | a gauge whose real record so far is all zero: the owner's rule takes it as no flow |
| 15 | `wet_snap_off()` | `own_line` of the picked candidate | `NA` counts as off, so it is looked at and not passed |
| 16 | `wet_snap_river()`'s filters | edge type, distance, own line, watershed code | none found; `river_dist` is capped at `tolerance` by the caller |
| 17 | `wet_snap_move()` | distance, both area limits, own line, tie by id | none: `NA` in any test is not a move |
| 18 | `lake` only where accepted | `out$accepted` | none; zero accepted rows return safely |
| 19 | `departure_donors.R`: the rule file at `rule_commit` | md5 of the file in the tree against the commit's | none |
| 20 | `departure_donors.R`: cache key and the stops on its inputs | release, snapshot, rule, script, tables, `R/` files; joins equal `dd_joins`, day status never `NA`, `dd_once()` under each version | fwapg and installed packages are outside the key, as the project file says |
| 21 | `departure_donors.R`: parity with the Swift and Naver reports | the count lines of the two tracked reports | a report from before this branch: Naver's pool counts could then differ and stop the run, which is the safe side |
| 22 | `dd_once()` | station-days on both sides, joined numbers folded | none found: a repeat on one side also stops |
| 23 | `dd_outside()` | `dd_joins` | none |
| 24 | `station_hydat_join_years.R`'s stops | the measured span against `wet_bcenv_faults`' rows for 08NH0001 | a row for another station; the header says it is about this one |
| 25 | `station_snap_compare.R`'s 10 checks and stops | `expected`, 500 m, 2 %, acceptance, every other column, the live digest before and after | none: an `NA` check stops the run |
| 26 | `station_day_stamps.R`'s non-empty read and 60-day floor | rows read | none |
| 27 | `station_sources_harvest.R`: the bound's and the fault's drops taken apart | three reads, with and without `faults` | none: the counts add up |
| 28 | `station_sources_bound.R` with `faults = NULL` | the caps | none: it reads what the reader's median reads |
| 29 | `vm_catchments()`: measure on the snapped segment, 10 % area | the cut area against the gauge's | none found |
| 30 | Tests: donor rule (3 blocks) and joined site series (7) | fixtures of both rules, an edited lib, a missing key | each asserts a stop on the defect it names; read, not run |
| 31 | Tests: provincial reader (1) and station days (3 new, 2 changed) | fixtures, and two live reads | read, not run |
| 32 | Tests: the snap (6) | fixtures at each side of each limit, live gauges, a border connector | read, not run; the live values equal those I got |

No guard was found to pass something it should refuse, beyond the gaps earlier rounds recorded (rows 2 and 13).

## Size of the sets

Set A: 182 statements in 61 groups, all walked. Set B: 32 guards, all walked.

Not measured: no test file, donor, site or snow script was run, and the snap comparison and the stamps report were read as tracked rather than made again. What the site and donor runs will print is not in Set A, since those reports do not exist yet; their template lines are.
