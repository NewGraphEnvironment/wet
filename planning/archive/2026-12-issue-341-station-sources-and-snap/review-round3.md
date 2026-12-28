# Code review, round 3: round 2's fixes, round 1's fixes, then the rest (#341)

## Checklist read

- code-check-python.md: in full (the diff has no Python).
- code-check.md: the prose of the 14 H3s under Mechanisms, table rows and evidence blocks skipped; and "Do not edit files a long test run is reading", "Documentation Staleness", "Test the cold/create path of idempotent code, not just the warm no-op". 22 other headings not read in full.
- code-check-r.md: the opening part (up to 1,800 characters) of 10 sections: Rscript reads a script as it runs; `$` on a list; `modifyList()`; never name a durable artifact by a hash; Postgres row order; a CTE used once; `match()` and NA; `bind_rows()` of all-`NULL`; as.POSIXct on a Date; `tryCatch(warning = )`. 129 not read.
- code-check-spatial.md: the opening part of 3 sections: FWA lookup area; a relation between FWA codes; a point on a polygon edge. 100 not read.
- code-check-shell.md: not read (the diff has no shell script).

index, diff and changed files read from file

The changed files were read in the diff and in the checkout; line numbers are the checkout's at b2645f01.

## Findings

1. **[severity: bug]** scripts/departure_site.R:1495, scripts/departure_site_lib.R:86-93 (inside round 2's fix, b2645f01) — the series' `joined` key is computed when the series is saved, at the end of each window set, not when the joined gauges are read. `site_joined_key()` takes the md5 of `scripts/departure_site_lib.R` and of the join table from the working tree at that moment, while the functions the run used were sourced at its start (line 262) and the days read at line 311. If the lib is edited while a run is going, the series is stamped with the new lib's md5 though the old lib made it, and all three readers then accept it. That is the case the key was added to refuse, and it fails toward acceptance. The script hashes itself at line 272 "before anything else can change it" for this reason; the lib has no such protection, and a frozen copy of the script does not freeze it.
   Probe, on a copy of the lib in a scratch directory: source it, append a changed `site_joined_daily()` to the file, call the already-sourced `site_joined_key()`, then source the changed file and call `site_joined_current()`. The key did not name the lib the run used (`FALSE`), and the reader accepted the series (`TRUE`).
   **The runs in flight are exposed now.** The Naver run holds the joined gauge. Until it ends, do not edit `scripts/departure_site_lib.R` or `inst/extdata/station_sources/hydat_join_20261028.csv`; if neither is touched, its key is right and the run need not be repeated for this. Swift's box holds no joined gauge, so its key is `NULL` either way. The fix is to compute the key once, beside `joined` at line 309 (better, the lib's md5 before it is sourced), and save that value. The fix itself changes `scripts/departure_site.R`'s md5, so every series made before it is refused: decide whether to take it before the remaining site runs start.
   - **Rule:** code-check.md "A guard that fails toward pass" (its "Provenance, and repair" paragraph) ; code-check.md "Do not edit files a long test run is reading"

2. **[severity: fragile]** scripts/departure_site_snow.R:567-569, data-raw/chinook_sites_data.R:104-107, data-raw/short_record_vignette_data.R:81 (inside round 2's fix) — the check stops one step short: the snow series is made from the site series and carries nothing that says which one. It saves `code_md5` (the snow script's own) and `release`, and both data scripts accept it on those (the Maxan one also on the site row and windows). `site_joined_current()` is called on the site series alone. So after a site run is made again (a new lib, join table or snapshot, or finding 1's fix), a snow series fitted to the earlier site series still passes, and the bundle would pair new flow changes with old snow fits. The checks against the reports do not catch it, because the snow values are held to the snow report, which is equally old. Read from: the names in the snow script's `saveRDS()`, both readers' conditions, and every use of the snow series in the two data scripts (none compares it with the site series). Today's old snow series are refused, since b2645f01 changed the snow script; the hole opens at the first site rerun after a snow run. Saving the md5 of the site series file read (or its `code_md5` and `joined`) in the snow series and comparing it closes it; otherwise the snow run must follow every site rerun by hand.
   - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** research/station_snap.md:23 (inside round 2's fix) — "in the donor test 12, by the watershed codes its leak-free pool uses" is false for six of the twelve. The donor script keeps only `wscode`, `localcode` and `accepted` from the snap (scripts/departure_donors.R:215-217, used in `related_of()`), so a move reaches the test only where a code changes. Probe: the lookup polygon's codes at each gauge's old and new segment, from the report's 29 pairs, against fwapg. The local code changes at 08KH006, 08MH141, 10BB002, 10BC001, 08NB006 and 08NJ007. Both codes are the same before and after at 08KG003, 07GC001, 08BB001, 08GA009, 08KD003 and 08NA005, so their moves cannot change anything in the donor report. The twelve are the moved gauges with at least 3 complete migration windows, which is who is in the pools, not who is affected; the counts behind that (5 with 10 or more years in 1981-2010, 7 without) do hold. The plan's next step attributes the donor report's changes from this row. Say 6: four held out (08KH006, 08MH141, 10BB002, 10BC001) and two in the box pools (08NB006, 08NJ007), and that the other six move with the same codes.
   - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: bug]** CLAUDE.md:119, last sentence (inside round 2's fix) — "the other departure scripts read HYDAT alone" is false for two of them. `scripts/station_departure.R:51` calls `wet_station_daily(stations, hydat)` with the default `sources`, which are all six (R/wet_station_daily.R:142), so `Rscript scripts/station_departure.R 08NJ168` reads the joined record, provincial days included, plus the provisional and real-time days. `scripts/departure_site_snow.R` reads no daily flow of its own: it takes the site series, which at Naver is made from the box with the joined record in it. This is the statement about the snow script that round 2's finding 1 had removed from the amendment, written again here. Only `scripts/departure_pcic.R` reads HYDAT alone. Read from: every `wet_station_daily(` call under `scripts/`, and the function's default. Say which script reads HYDAT alone, and that the snow script reads the site series.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

## The mechanism

A set or a moment is written down from the case just being fixed, and is not derived from the code that consumes it. Two lists that nearly agree are then taken for one: gauges in a pool for gauges whose codes changed (finding 3), scripts that pass `sources = "hydat"` for all departure scripts (finding 4), the files as they are at save time for the files as they were read (finding 1), series made by the site run for series that depend on it (finding 2). Rounds 1 and 2's findings are the same shape: a month never measured counted among the high ones, seven rows for every row that differs, one member of twelve.

What ends it is to name, for each statement or key, the line of code that uses the thing, and to list the set from there.

### What `site_joined_key()` covers

| what a joined gauge's rows depend on | covered by | verdict |
|---|---|---|
| provincial snapshot | `snapshot` | covered |
| which pairs join | `join_table` | covered, as of the save (finding 1) |
| station registry, stored days (manifest and reader version), bound, hours a day needs, faulty days, regulation status | the join table's columns, which `wet_hydat_joins()` compares with the package's on every call and refuses | covered; read in the function, lines 258-268 |
| `site_joined_daily()` | `lib` | covered, as of the save (finding 1) |
| HYDAT release | the series' `release`, compared by every reader | covered |
| the rest of the read path in `R/`: `wet_station_daily()`'s join and cut, `wet_bcenv_daily()`'s status and filters, `wet_window_stats()` | nothing | not covered. The same gap `code_md5` has always had for `R/`; a reader-version bump covers the stored days only |
| the snap (`R/wet_station_snap.R`), the site row, the window CSVs, fwapg, the live discharge build | nothing in this key | not about the joined record. The Maxan reader compares the row and windows; the Gosnell build digest is compared; the snap is not. All present series are refused through `code_md5`, since this branch changed the script as well as the snap |
| a series derived from the site series | nothing | finding 2 |

### Every statement the diff wrote or changed that quantifies or gives a reason, and its copies

| statement, where | verdict |
|---|---|
| "Every other gauge keeps approved days only", departure_site.R amendment | holds: the box read is `sources = "hydat"`, and only the joined gauges' rows are replaced |
| "A failed read of a joined gauge stops the run", same | holds for a skipped source, a stale join table, no provincial day, or changed approved days |
| "this script and scripts/departure_site_snow.R stop on one", same | holds, one case each: the site script stops on a joined target, the snow script on a joined snow gauge |
| "The rds carries `joined`, the record a joined gauge was read from", same | false when the lib or table changes during the run (finding 1) |
| "its readers refuse a series whose record is no longer the one read today", same | holds for the three readers of the site series, given finding 1. The fourth read of a site series, data-raw/chinook_sites_data.R:468, is of a file the loop has already checked. Not true of the snow series (finding 2) |
| "The table stands for the station registry, ...: wet refuses one built from others", lib comment | holds |
| "08NJ168, in no site's box today", both amendments | taken from round 2, not measured again |
| "the other departure scripts read HYDAT alone", CLAUDE.md | false (finding 4) |
| "`scripts/departure_site.R` and `scripts/departure_donors.R` read the joined record", research/station_sources.md:189 | holds: it names the two scripts and says nothing of the others |
| "No tracked report when it landed: every script reading these gauges' eras passed `sources = "hydat"`, and the default-sources callers read 08EE013 and 08EE003", same line | holds for the tracked reports; `scripts/station_departure.R` takes any station as an argument, but its tracked run reads those two |
| the lists of what a script refuses: departure_site_snow.R:11-13 and 95-98, chinook_sites_data.R:13-15 | not updated for the two new stops. Incomplete rather than false, so not a finding |
| the reports row, research/station_snap.md:23: 08KD003, 08KG003, 08KH006 (Naver), 08NB006 (Swift), 08EE002 (Maxan and Gosnell) | holds: the 17 moved gauges HYDAT flags natural, placed in the four boxes, give exactly these; 08EE002 has no complete migration window |
| the same row's 12 donor-test gauges | 12 in the pools holds, 5 and 7 hold, "by the watershed codes" false for 6 (finding 3) |
| the stations-file row: five calibration, two test, and `lake` at 36 refused rows; its copy in CLAUDE.md:25 | the seven agree with the compare report; the 36 taken from round 1 |
| "29 of 1,867", "7 of 453", "8 of the 37 stay", refused `lake` "TRUE at 20 and FALSE at 378", "at most 2.2 %"; copies in research/README.md | agree with the compare report (it also counts 4 refused gauges that were already `NA`) |
| the distances of the gauges that stay | taken from rounds 1 and 2 |
| Five Mile Creek: every month "but June 2021, and June 2022, which has too few days", and October 2016 | holds: the report has 27 high months, 26 of the span's 28 and 2016-10 |
| "two to four times the largest of any federal year", in the help page, R/wet_bcenv_daily.R and research | holds: the ratios to the largest federal year run from 2.1 (08NJ026, 2021) to 4.3 (08NH115, 2022) |
| "nothing in the province's files marks the days"; "823 of the 828 days are fully graded, most hours Very Good" | holds: 16,827 Very Good, 3,204 Estimated, 19 Unspecified |
| the rerun rule for the join table: wet_station_daily.R, station_hydat_join.R, CLAUDE.md, research/station_sources.md, wet_bcenv_read_key() | all five now name the faulty days |
| provisional stamps: 20 and 18 of 38 UTC-7 stations, 267 compared, 13 of the 18 with overlap, 5 in 10BE without; 08MG022 the one all-zero record of 298, 14 others with some zeros | agree with the stamps report. One station has no listed offset and is stamped 08:00; no sentence claims otherwise |
| provincial days "UTC-8, or UTC-7 for 07 and 10", with 07E, 10A, 10BA001 and 10BB002 named as UTC-8 at ECCC, R/wet_bcenv_daily.R | the station table gives 25 of 28 in 07E and all 7 in 10A at UTC-8, as said. ECCC also keeps 268 of 868 stations in 08N at UTC-7, which the comment omits; research/station_sources.md:126 says so, and that the gauges there hold one value a day, so no day moves. Not a finding |
| amendment 1's counts (75 to 73 stations, 7 of 50, 8 of 53) | taken from round 2 |

## Checked and holding

- The three readers run `site_joined_current()` after sourcing the lib and loading the package, from the repository root, so the key's relative path resolves. `NULL` is kept by `list()`, so a box with no joined gauge is told apart from a series that predates the check, and `box_gauges` is the list the joined lookup was made on (`st_all` is not reassigned between).
- The frozen copy the Naver and Swift runs execute has the md5 of the committed `scripts/departure_site.R`. No tracked file differed from b2645f01 when this was written.
- In Naver's series from before the change, 08JC017 is among no carried year's donors, under either weighting, so nothing suggests its provincial years reach a snow regression there; the new run decides it.
- The border-connector filter, the `lake` handling of accepted and refused snaps, and the all-zero rule were read again: no fault found.
- The Naver and Swift runs, the logger baseline and the donor script were not run or stopped. The test suite was not run.
- Added lines were searched for home paths, host addresses, access keys, passwords and e-mail addresses: nothing to report.
