## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of the 14 H3s under Mechanisms, and "Documentation Staleness"; 24 headings not read
- code-check-r.md: "A CTE used once can re-run for every outer row", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "An `information_schema` lookup by the literal table name misses what Postgres resolves"; 135 not read
- code-check-shell.md: none applies to the added prose; 78 not read
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "A name is not a key: `GNIS_NAME` matches features all over BC"; 99 not read

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1820-1825 (the "#76 needs the database changed first" bullet, changed in round 1; the same text in #393) — The bullet says the snap tests know the new `fwa_indexpoint()` only by its argument, so changing that reads as enough. Two of the four live snap tests assert results the present migration file does not give.
  - I ran the present file's query, read-only, at the four tests' stations.
  - 07FA007 (`tests/testthat/test-wet_station_snap.R:129-139`) asserts `fwa_locatealong()` finds a point at both stream-head candidates, 223047489 and 223047585. It finds none at either. None of the three migration files changes `fwa_locatealong()`, so this fails by either route.
  - 08LB050 (`:153-164`) asserts a catchment of 287.5 km². At the measure the present file gives, the local `fwa_watershedatmeasure()` still raises "2nd arg isn't within [0,1]". The route that applies all three files replaces that function and was not tried.
  - 08KD006 and 07EA001 give the asserted segment and one located point each. 08KD006's catchment comes back at 2,861.2 km². So #76's own effect holds.
  - Today these tests skip. Once the argument check is changed they run and go red after the database change, and `research/station_snap.md`'s "Two more things come back" no longer holds. The bullet should say those two expectations go or change too.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** planning/backlog.md:1849 — Batch 67's Touches lists `inst/vignette-data/chinook_sites_values.rds` but not the two reports it cannot be rebuilt without: `data/checks/departure_site_gosnell_bulk_20260717.txt` and `data/checks/departure_site_gosnell_morr_20260717.txt`.
  - `data-raw/chinook_sites_data.R:466-469` stops unless the live build's digest is the one the Gosnell run read. `scripts/departure_site.R:1151` prints that digest in the report. So any upload means rerunning both reports first.
  - The line's closing phrase does not cover them. They are not the fit's, the tables' or the diagnostics' reports, and they keep July's date on a newer release (`scripts/departure_site.R:238`). The gate line saying reports not rerun "stay as records of the July release" would let a builder leave them.
  - Moves 34 and 50 each changed both files, and batch 68's Touches lists both.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/backlog.md:1832-1835 and :1849 (the bullet and the Touches line changed in round 1) — The present gauge count is also fixed in a test the batch does not list. `tests/testthat/test-vignette_data.R:84` and `:187` expect 315 gauges in `segment_values.rds` and `monthly_values.rds`, both of which this batch rebuilds.
  - A newer release that adds or drops one calibration gauge turns the suite red. The bullet names only three scripts as holding the count.
  - **Rule:** code-check.md "One fact derived twice"

Private text: the diff's added lines were searched for home paths, host names, loopback addresses, ports, credentials, account names and private repository names. Nothing to flag.

## Claims table

Not re-read here: the research check's eight flags, the province archive's header (`research/station_sources.md:118` records the 2023-06-09 date as of 2026-11-27), and what #137 waits on. "R1" marks a sentence round 1 changed.

| line | claim | source | verdict |
|---|---|---|---|
| 304-306 | #387 to #389 split from move 50 | the three bodies | held |
| 304 | 40 open issues | the frozen set counts 40; GitHub now lists 43, the three umbrellas added | held |
| 306-308 | #387's counts; the fork's issue is open with no pull request | `segment_lut_area.txt`; `discharge_publish.md`; the fork's one open pull request is on another subject | held |
| 308-310 R1 | a polygon goes to one segment at most; walk the tree | local database: 3,245,453 rows, as many distinct polygons, 3,192,165 with a segment | held |
| 310-311 | the fit's depths use the run's accumulated area; both bodies say so | `wb_cv_lib.R:26-51`; #388, #389 | held |
| 311-312 | ECCC serves 2026-10-19; no backup yet | ECCC's directory listing; the backup store holds 20251014 and 20260717 | held |
| 313-315 | move 50 and PR #337 merged; moves 44 and 45 no longer wait on it | merges aac7fc96 and faa506af; rows 383 and 384 | held |
| 315-316 | moves 44 and 51 claimed, nothing built | both branches on origin; move 44's plan read | held |
| 317 | what #111 and #246 wait on is open | GitHub, both open | held |
| 318-319 | `station_snap.md` is edited by batch 56 | batch 56's Touches | held |
| 319-321 | four sibling repositories each hold an open reload issue | GitHub: four, all open, all filed 2026-12-27 | held |
| 391-393 | moves 52 to 54: states, waits, counts | rows 467 to 469, the batches, #392 to #394 | held, consistent |
| 467-469 | the three Order rows | the batch texts; 185 + 263 = 448 | held |
| 1772-1777 | 53,833; polygon's depth over the segment's area; changes nothing published | report; `segment_flow_lib.R:1-12` | held |
| 1779-1780 | walk `downstream_id` | above 07FD004's segment: 969 segments, 31,880.39 ha, the tree's own area | held |
| 1780-1782 R1 | 53,288 to no segment; 1,116 with `shared_ha`; hold each walk to `upstream_area_ha` | local database: 53,288 and 1,116 (12 are in both) | held |
| 1782-1785 | `fit/` holds the fit and every group's sample | `findings.md`, 246 samples | held |
| 1785-1786 | whole polygon to the highest segment; 812 by share | report, "How the tree came by its area" | held |
| 1787-1790 | 11 and 2 gauges; 702643531 for 08KH006 | report; move 44's findings; local database: own line, polygon coded below, 11,558.4 against 11,620.9 km² | held |
| 1792 | batch 66's Touches | four new files; the rest exist | held |
| 1801-1803 | 11 of 336, 2 of 117, 6.3 %, under 3 % | report: 6.29, then 2.67 | held |
| 1803-1806 | #76 left on 2026-10-27; #334's files key the run and the scores | `station_snap.md`; `wb_province.R:61-70`; `wb_score_md5.R` | held |
| 1806-1807 | the window is fixed at 1981 to 2010 | `wb_stations.R`, `years` | held |
| 1811-1815 | one edit reaches the fit and all four scripts; the guard compares at one decimal | `wb_cv_lib.R`; `segment_vignette_data.R:173-175`; #389 | held |
| 1816-1818 | both sides of the acceptance rule carry the new area | `wb_fit_accept.R`, `score_md5_for()` | held |
| 1819 | the snap would add 08KH006 | local database: of the seven gauges that move, only 08KH006 lands on such a segment | held |
| 1820 R1 | the local function has no tie-break | live definition | held |
| 1820-1821 R1 | one file of three; alone it replaces one function | the fork's migrations; the file's one `CREATE` | held |
| 1821-1823 R1 | the update script applies all three; two functions replaced, one table refilled | `migrate.sh`; no `fwapg.db_version` here; the two files | held |
| 1823-1825 R1 | the file changed and drops the argument the tests and the sweep know it by | present md5 8b1c6a37 against 98d84a33; `helper-fwapg.R:49-52`; `station_snap_sweep.R:86,242` | held, but short: finding 1 |
| 1826-1829 | one run, no stale fit, a later release only; the refit rule is for one candidate | `wb_fit_accept.R`; `wb_refit_accept_rule.R` | held |
| 1830-1831 | two checks stop on a run they do not know | `wb_small_basin.R:156-159`; `wb_gauge_diversion.R:401-405` | held |
| 1832-1834 R1 | two scripts stop until a second amendment | `geoglows_crosswalk.R` and `runoff_products_compare.R`, `rp_release` checks; the rule file has one amendment | held |
| 1834 R1 | the crosswalk matches on the gauges' areas | `geoglows_crosswalk.R:165-169` | held |
| 1834-1835 R1 | the three hold 315 and 283 | `geoglows_crosswalk.R:169` (315); `runoff_products_compare.R:164,167,190` (both); `wally_compare.R:116` (283) | held, but a test holds 315 too: finding 3 |
| 1836-1837 | what move 44's answers leave | its decisions 5 and 6 | held |
| 1838-1839 | two pull requests last time; 7.3 hours; 45 minutes | merges 0fa1388d and 2e70b289; move 50's archive: 11 + 172 + 257 minutes, 45 | held |
| 1840-1841 | the catchment tree and the baseline read an earlier run; the frame after | report: run 768876badf; move 44's decision 6 | held |
| 1842-1843 | #111's folds are hashed into the scores | `wb_score_md5.R` lists `R/wet_cv_folds.R`; #111 | held |
| 1845-1846 | the three searches | the third reaches `departure_site.R` (finding 2); none is sure to reach the counts in finding 3 | held as a method |
| 1849 R1 | batch 67's Touches | files changed by moves 28, 34 and 50, compared by script; the eleven added entries exist | incomplete: findings 2 and 3 |
| 1853-1854 | the newest's rule is written, July's is not | `wb_fit_accept.R`; `wb_refit_accept_rule.R` | held |
| 1855-1856 R1 | one file is undone by the older function; all three need copies | same signature and result columns, so replaced in place; the two other files | held |
| 1857-1858 | the published flow's climate is the polygon's | `segment_flow_lib.R` | held |
| 1859-1861 R1 | same default; several departure and station scripts stop off July's | `departure_site.R:238`, `departure_site_snow.R:108`, `departure_pcic.R:295`, `station_sources_bound.R:32`, `_harvest.R:68`, `_probe.R:38` | held |
| 1862-1864 | what sharing a build saves and costs | the reload issues | held |
| 1870-1876 | 33,314; about 21,000; 185 and 263 | report; #387 (20,961) | held |
| 1878-1880 | `pick` needs both flows; 715; 33 of 772 | `segment_flow_lib.R`; `discharge_publish.md`; #387 | held |
| 1882-1883 | most stations outside HYDAT here read routed PCIC | report: 14 of 16 | held |
| 1883 | the earlier parts are kept | move 50's archive, "Owed" | held |
| 1886 | batch 68's Touches | files changed by move 50, compared by script; every listed file exists | no plain omission found |
| Singles | #76, #325, #334 removed; every open issue is named | the open issue list | held |
| Closed | #325 closed by PR #337 | #325 closed; merge faa506af | held |
| umbrellas | #392 to #394 carry the batches' text | every batch line compared by script | identical, headings apart |
