# Code review, round 1: Phases 1 to 3 (#341)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the 14 H3s under Mechanisms; and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Test the cold/create path of idempotent code, not just the warm no-op", "A link to a repo-hosted artifact must be *tracked*, not merely present". 20 other headings not read in full.
- code-check-r.md: 26 sections: Postgres row order; a CTE used once; a database driver's value; `system2(stdout = TRUE)`; as.POSIXct on a Date; `clusterApply()`; duckdb and `icu`; `sort()` and `order()`; `stats::aggregate()`; `match()` and NA; `paste()` zero length; `ifelse()` all NA; `data.frame()` recycling; `tolerance`; a `pkg::` call in a test; `nzchar(NA)`; `skip_if_not()`; tests that silently do not run; `tryCatch()` nesting; never name a durable artifact by a hash; a `function(...)` mock; `::text` values; tests under `R CMD check`; `sprintf("%g")` in SQL; `identical()` on two reader results; `c()` dispatch. 113 not read.
- code-check-spatial.md: 8 sections: the three on FWA lookup area, watershed codes and main flow; `upstream_route_measure`; a point on a polygon edge; a name is not a key; a coordinate stored as an attribute; a main stem's downstream end. 95 not read.
- code-check-shell.md: "Git plumbing calls whose default answers a different question", its first 9,000 characters only. 77 not read (the diff has no shell script).

index, diff and changed files read from file

The changed code was read in the diff and, for the readers, the snap and their callers, in the checkout; line numbers are the checkout's at 9f22b079.

## What each guard covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| `wet_bcenv_read_key()` | `wet_bcenv_bound` (names and values), `wet_bcenv_min_hours`, every column of `wet_bcenv_faults` | the logic itself: the drop of negative days, `wet_bcenv_cap()`'s median, `wet_bcenv_faulty()`'s ends, the status rule. The registry, stored days and regulation table have their own columns in the join table. The HYDAT release is a column there too, but `wet_hydat_joins()` does not compare it. CLAUDE.md and the research file say other code changes are not recorded. No finding |
| checks in `scripts/station_snap_compare.R` | 29 hard-coded ids; 500 m and 2 % as literals; the old function from git at one commit; the live build's digest; the HYDAT release | the database: neither the FWA tables nor which `fwa_indexpoint()` it holds is named in the report. The limits are not read from `formals()`, which is right for an agreed contract. The checks do not compare the stations file, so they cannot see finding 3 |
| span check in `scripts/station_hydat_join_years.R` | first and last measured day against the 08NH0001 rows of `wet_bcenv_faults` | a row for any other station; the plausibility bound (none of the 828 days exceeds it: the harvest report counts 828 dropped after the bound). A second 08NH0001 row does stop it. The months behind the span have a hole it does not report (finding 1) |

## Findings

1. **[severity: bug]** research/station_sources.md:193, scripts/station_hydat_join_years.R:14-17 — "in every month from January 2021 to April 2023 but June 2021" is false for June 2022, which was never measured. June 2022 has 17 complete days and the test needs 20 common days, so it has no ratio at any reference. The report shows it: the span is 28 months, 27 months are high in all, and one of those is October 2016, so 26 of the 28 are high, not 27. The report's line "inside it, not high: 2021-06" also leaves June 2022 out without saying so. Probe: complete days per month from `wet_bcenv_days_read()` gave 28 in 2021-06 and 17 in 2022-06, and 2022-06 has no row in the report's month list or its complete-months list. Say "but June 2021, and June 2022, which has too few days", and have the report name span months with no ratio. The task plan's Phase 1 line repeats the claim.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: bug]** R/wet_station_daily.R:71 (and man/wet_station_daily.Rd:50), R/wet_bcenv_daily.R:80, research/station_sources.md:131 — "two to four times too high against five nearby gauges" understates the error. Two to four is the 2021 and 2022 yearly ratio over the **largest** federal year (2.1 to 4.3), as research/station_sources.md:193 correctly says; these three places drop that condition. Against the usual ratio the excess is larger. Probe: median daily ratio over the 828 days divided by the median federal yearly ratio is 3.7 (08NE087), 6.7 (08NH115), 4.1 (08NJ026), 5.0 (08NJ130) and 4.3 (08NJ160); the middle half of days, against the federal median of the calendar month, runs from 2.4 to 21.5 times across the five. In January 2022 the gauge averages 7.63 m3/s against a federal mean of 0.213, about 36 times. A reader of the help page would think the days could be scaled back by 2 to 4.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** CLAUDE.md:25, research/station_snap.md:21 — a rerun of `scripts/wb_stations.R` does not differ from the shipped stations file at seven rows only. The other half of this change sets `lake` to `NA` on refused snaps, and the script saves refused stations too. Probe: `stations_20260717.rds` holds 16 refused calibration and 20 refused test stations, every one with `lake` TRUE (3) or FALSE (33) and none `NA`; the new `wet_station_snap()` on five of them returned `NA` where the file holds FALSE. So 43 rows differ: seven by segment and 36 by `lake`. Whoever runs the refit and compares would read the 36 as unexplained.
   - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: bug]** research/station_snap.md:12 — "08MF047, 08MF064, 08NH064, 08NH093 and 08NM162 have no such segment" is false for at least three of the five, and the split from the three "more than 500 m away" does not hold. Probe with the branch's own `wet_snap_river()` at 3,000 m: the river's own-line segment, same watershed code and area within 2 %, is at 1,936 m for 08MF047 (0.0 %), 1,538 m for 08MF064 (0.0 %) and 2,120 m for 08NH064 (+0.3 %). 08NM162 has one at 1,124 m that fails on area (-3.4 %) and one at 2,732 m that passes (-1.7 %). Only 08NH093 has none within 3 km. These stay for the same reason as the first three, distance. State the radius searched, or give the distances. findings.md carries the same split.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** R/wet_station_snap.R:133 — `wet_snap_river()` does not exclude edge type 6010, which fwapg's `fwa_indexpoint()` refuses ("do not use 6010 lines, only return nearest stream inside BC"), so a snap near the border can move from a BC stream to a border connector the picker would never offer. 96 segments of type 6010 pass the own-line test. Probe: a station at each of four side-channel segments on the Similkameen (707539219, 707539246, 707539513, 707539566), with the segment's own area as its drainage area, snaps to 707539566 or 707539513 with `river_dist = 0` and moves to 863099262, edge type 6010, with the defaults, `accepted = TRUE`. None of the 29 HYDAT gauges lands on one, so no report is wrong today; the function is exported and takes any station. Add `s.edge_type <> 6010` to the distance search.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

6. **[severity: fragile]** R/wet_bcenv_daily.R:27-31 — the new comment says the part of 07E that ECCC keeps at UTC-8 is what needs looking at if a station appears. It is not the only part: the reader gives every 07 and 10 station UTC-7, and `tidyhydat::allstations` holds UTC-8 for all 7 BC stations in 10A (10AC001 to 10AC006, 10AD001) and for 10BA001 and 10BB002, beside the 25 in 07E. The four stations in the files are UTC-7 as stated, so no day is wrong now, but a provincial station in the Dease or upper Kechika would be put on the wrong day with this comment saying it is safe.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

7. **[severity: fragile]** R/wet_station_daily.R:243-244, scripts/station_hydat_join.R:17-19 — two copies of what makes the join table stale still list the read-time day rules as the bound and the hours only. The key now covers `wet_bcenv_faults`, and the CLAUDE.md, research and `wet_bcenv_read_key()` copies were updated. Someone who edits a fault row and reads the join script's own header would not know to rerun it, and every read of 08JC017 or 08NJ168 with both sources then stops.
   - **Rule:** code-check.md "Documentation Staleness"

## Checked and holding

- The regulation rerun: no status moved over 261 stations; no use or storage share crossed 10 %; the nearest is 08LG0015's storage, 0.0977 to 0.0994. All 19 stations whose printed flow changed publish the balance as `pick`, and only HRB2634 and 08LG0013 among them read `mainflow_tree`.
- The md5s in the join table, the bound report and the harvest report are those of the files; the read key is `cadac25cae`.
- The harvest counts add up (215,168 - 208 - 828 = 214,132; 66.5 % unchecked), as do the stamp report's 20 + 18 of 38 stations, 267 compared, and 13 of 18.
- The snap report's counts (29 = 5 + 2 + 10 + 12; 453 = 336 + 117 accepted), the 2 % reason at 07GC001 (the river's nearest segment is 9.2 % larger) and Quesnel's nearest river segment having no lookup polygon.
- `vm_catchments()`'s measure equals `fwa_indexpoint()`'s at 15 accepted gauges in the Bulkley and upper Fraser (largest difference 2e-11 m).
- With `NOT_CRAN=true`, `test-wet_bcenv_daily.R` passes (54 checks, no skip) and `test-wet_station_snap.R` passes (59 checks, the live river-gauge test among them; 5 blocks skipped, all because the database here predates fwapg#41 or is not declared current). `test-wet_station_daily.R` was stopped unfinished after seven minutes, so it is not reported either way.
- Added lines were searched for home paths, host names, addresses, credentials and private repository names: nothing to report beyond the package's documented default connection settings.
