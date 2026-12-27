## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of the 14 H3s under Mechanisms, and "Documentation Staleness"; 24 headings not read
- code-check-r.md: "A CTE used once can re-run for every outer row", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; 137 not read
- code-check-shell.md: none applies to the added prose; 78 not read
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "A point on a polygon edge can test outside on arm64 and inside on amd64"; 99 not read

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:1818-1819 and :1845 (the same text in #393) — What the #76 database change brings, and what undoing it takes, are both wrong, and the second is put to the owner as the cost of a yes.
  - The text says the migration that brings the `fwa_indexpoint()` tie-break "would bring a second one, on `fwa_watershedatmeasure()`, with it", and that undoing it "means loading the two older functions again".
  - They are separate files in the fwapg fork. `202610240132__indexpoint_tiebreak.sql` applied alone changes no `fwa_watershedatmeasure()`; `research/station_snap.md`, the source cited, tried it alone and says the other "is not applied here".
  - If the fork's `db/migrate.sh` is used instead, it brings two others, not one. The local database has no `db_version` table (probed), so the runner starts at 0 and applies all three files: `202610131654__watershedatmeasure_drop_exbc`, the tie-break and `202611131236__namedstreams`. The last one truncates and refills the table `whse_basemapping.fwa_named_streams`, which no function reload undoes. The `fwa_watershedatmeasure` file itself replaces two functions, one in `whse_basemapping` and one in `postgisftw`.
  - So the undo is one function (the file alone) or three functions and a table (the runner). The gate should name the route and its own undo.
  - The tie-break file has also changed since `research/station_snap.md` measured it. The sweep used the version at b088b43 (md5 `98d84a33…`), which held 14 function definitions and added arguments. The file on the fork's branches now (md5 `8b1c6a37…`) replaces `fwa_indexpoint()` alone, with the old arguments. I ran its query read-only at 08KD006: it gives 703862887, the new snap expected, so #76's effect holds there. The note's other results (measures, 08LB050's catchment, the 114 candidates) are not of this file.
  - `tests/testthat/helper-fwapg.R:49-52` reads a database as current only if the function has the argument `include_disconnected`, which the present file does not add. After the migration the live snap tests would still skip, and would fail under `WET_FWAPG_CURRENT=true`. `tests/testthat/helper-fwapg.R` and `tests/testthat/test-wet_station_snap.R` are not in batch 67's Touches.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: bug]** planning/backlog.md:1824-1825, :1839 and the gate line on which other scripts move (same text in #393) — The list of what stops is short on the branch where a newer release ships.
  - "Two checks stop on a province run they do not know" holds for the run key. On a newer HYDAT release, two more of the fit's diagnostics stop: `scripts/geoglows_crosswalk.R:66` and `scripts/runoff_products_compare.R:94`, both "the rule names HYDAT 20260717" (`rp_release`, `scripts/runoff_products_rule.R:128`).
  - That rule file is registered, so moving it takes a dated Amendment 2. Neither the rule file nor the two scripts are in Touches, while `research/runoff_products.md` is, and Touches promises the diagnostics' reports "new under a newer release's date".
  - Running them with the old release set does not get round it: `scripts/runoff_products_compare.R:159-170` holds the fit to the article bundle, which this batch rebuilds on the new one.
  - Both also hard-code the present gauges: 315 (`scripts/geoglows_crosswalk.R:169`, `scripts/runoff_products_compare.R:164,167`) and 283 shared (`scripts/runoff_products_compare.R:190`, `scripts/wally_compare.R:116`). A release or snap that changes the calibration set stops all three. The crosswalk picks a reach by FWA area, so #389's new areas alone, on either release, make it stale (`hold_crosswalk()`).
  - The gate line says the departure, station and temperature scripts "read the same default". Several refuse any release but 20260717, so once the default moves they stop unless `WET_HYDAT_RELEASE` is set: `scripts/departure_site.R:238`, `scripts/departure_site_snow.R:108`, `scripts/departure_pcic.R:295`, `scripts/departure_donors.R:56`, `scripts/station_sources_bound.R:32`, `scripts/station_sources_harvest.R:68`, `scripts/station_sources_probe.R:38`, `data-raw/chinook_sites_data.R:81`, `data-raw/short_record_vignette_data.R:57`, `data-raw/snow_pilot_data.R:41`. `inst/vignette-data/chinook_sites_values.rds`, in Touches, is made by one of them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1839 — Batch 67's Touches misses `research/temperature_bayesian_alignment.md` and that check's new dated log under `data/checks/`.
  - `scripts/temperature_bayesian_alignment_check.R:105` holds the row `related_pairs` to the line its anchor stands on in `scripts/wb_cv_lib.R`, and the research file cites `scripts/wb_cv_lib.R:227` (line 138). #389's edit is in `with_predictors()`, near line 44, so any net change in line count makes the row wrong and the check fail.
  - `CLAUDE.md` asks for the rerun on any change to a file in that check's `choices`. Batch 58 lists both files for the same reason.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:309 and :1779 (also in #388 and #392) — "`fwapg.mainflow_tree_area_polygons` gives each polygon to one segment" is false for 53,288 of its 3,245,453 polygons.
  - Those rows have a null `linear_feature_id` and `method`, 842,833 ha in all (probed on the local database). The true statement is at most one segment.
  - A builder who asserts one segment per polygon stops, and one who joins on the segment drops them without a word. The report should say that this ground is above no segment in the tree.
  - The table also carries `shared_ha`, above 0 on 1,116 polygons: the part of a polygon counted at other segments. The sum above a segment is `area_ha - shared_ha` over the walked segments' polygons plus their `shared_area_ha`, not the whole polygons.
  - The walk itself works: above 07FD004's segment it gives 969 segments and 31,880.39 ha, exactly the tree's area.
  - **Rule:** none

Private text: the diff's added lines were searched for home paths, host names, loopback addresses, ports and credentials. Nothing found.

## Claims table

Not re-read here: the HYDAT download page, whether a backup exists, the province archive's header, and the research check's eight flags. They rest on `planning/active/findings.md` and `task_plan.md`.

| line | claim | source | verdict |
|---|---|---|---|
| 304-306 | #387, #388, #389 filed 2026-12-26, split from move 50, no comments | the three issues | held |
| 306-308 | #387's counts are the report's and the research file's; its wait is open | `segment_lut_area.txt`; `discharge_publish.md:145`; the fork's issue, open (its pull requests not listed) | held; the 185, 263 and 21,000 estimates are #387's own |
| 308-310 | the table gives each polygon to one segment; walk the tree | local database | false for 53,288 polygons; the walk holds |
| 310-311 | the fit's depths are over the run's accumulated area at the gauge's polygon | `wb_cv_lib.R:26-51` | held |
| 311 | the four scripts take that area from there; both bodies say so | each sources `wb_cv_lib.R` and reads `cal`; #388, #389 | held |
| 311-314 | HYDAT 2026-10-19 served, no backup | findings.md | not re-read |
| 313 | #389 needs the same rescore | `wb_score_md5.R` hashes `wb_cv_lib.R` and the stations file | held |
| 314-315 | move 50 and PR #337 merged since the last pass | `git log --merges` | held |
| 315-316 | moves 44 and 51 claimed, plans parked, nothing built | both branches' `task_plan.md` | held |
| 317-318 | the work #111, #137, #246 wait on is open | GitHub: #111's and #246's open; #137's not opened | held for two |
| 320-322 | four sibling repositories each hold an open reload issue | GitHub search: four, all 2026-12-27 | held |
| 391-393 | states, waits, issue counts of moves 52 to 54 | Order rows 66 to 68, the batches, the umbrellas | held, consistent |
| 467 | needs no province run; batch 67's 11 gauges | published `fit/` (`discharge_publish.R:495-522`); report | held |
| 468 | each of the three needs the stations file, the run or every score | #389 scores, #76 stations file, #334 run key and scores | held |
| 469 | about 448 segments | 185 + 263 | held |
| 1772-1775 | 53,833; polygon's depth over the segment's own area | report; `segment_flow_lib.R:1-12` | held |
| 1781-1783 | `fit/` holds the fit and every group's sample | `discharge_publish.R:495-522`; findings.md, 246 samples | held |
| 1783-1784 | whole polygon to the highest segment; 812 by share, an estimate | report, "How the tree came by its area" | held |
| 1785-1787 | 11 and 2 gauges; 702643531 for 08KH006 | report; local database (11,620.87 against 11,558.37 km², polygon coded below, own line); move 44's plan | held |
| 1799-1801 | 11 of 336, 2 of 117, 6.3 %, under 3 % at the rest | report: 6.29 %, next 2.67 % | held |
| 1801-1802 | 08KD006's snap left for the refit on 2026-10-27 | #133's last comment | held |
| 1802-1803 | #334's files key the run and the scores | `wb_province.R:61-70`, `wb_score_md5.R` | held |
| 1804-1805 | window 1981 to 2010 | `wb_stations.R`, `years` | held |
| 1809-1810 | one edit changes the fit and all four | as line 310 | held |
| 1811-1813 | guard at one decimal, which the change does not move | `segment_vignette_data.R:169-175`; #389, 23.097 to 23.145 % | held |
| 1814-1816 | both sides of the acceptance rule carry the new area | `wb_fit_accept.R`, `score_md5_for()` on both | held |
| 1817 | the snap would add 08KH006 | as line 1785 | held |
| 1818 | the local `fwa_indexpoint()` has no tie-break | live definition: `ORDER BY blue_line_key, distance_to_stream` | held |
| 1818-1819 | the migration brings a second one with it | the fork's migrations; `station_snap.md` | false |
| 1820-1823 | one run, refuses a stale fit, a later release only; the refit rule is for one candidate | `wb_fit_accept.R:42-61`; `wb_refit_accept_rule.R` header | held |
| 1824-1825 | two checks stop on a run they do not know | `wb_small_basin.R:156-159`, `wb_gauge_diversion.R:401-405` | held for the run key; two more stop on a newer release |
| 1826-1827 | what move 44's answers leave | its plan, decisions 5 and 6 | held |
| 1828-1829 | moves 28 and 34; 7.3 hours, 45 minutes | the two merges' files; move 50's archive: 11 + 172 + 257 min, 45 min | held |
| 1830-1831 | catchment tree on an earlier run; the frame after the stations file | report: run 768876badf; move 44's plan | held |
| 1832-1833 | the folds are hashed into the scores; #111 | `wb_score_md5.R` lists `R/wet_cv_folds.R`; #111 | held |
| 1839 | batch 67's Touches | files changed by moves 28, 34 and 50 | incomplete: findings 1 to 3 |
| 1843-1844 | the newest's rule is written, July's is not | `wb_fit_accept.R`; `wb_refit_accept_rule.R` | held |
| 1845 | undoing means loading the two older functions | the fork's migrations and `migrate.sh` | false |
| 1846-1847 | the published flow's climate is the polygon's | `segment_flow_lib.R` | held |
| 1848-1849 | departure, station and temperature scripts read the same default | `wb_release()` callers | held, but ten refuse another release |
| 1858-1861 | 33,314; over 5 % too high on about 21,000 | report; #387: 20,961 | held |
| 1861-1865 | the rebuild; 185 and 263 | #387 | held |
| 1867-1870 | `pick` compares both flows; 715; 33 of 772 | `segment_flow_lib.R`; `discharge_publish.md:145`; #387 | held |
| 1871-1872 | most stations outside HYDAT here read routed PCIC | report: 14 of 16 | held |
| 1872 | the catchment tree's earlier parts kept | move 50's archive, "Owed" | held |
| 1874 | batch 68's Touches | files changed by move 50; reports naming the commit | no plain omission found |
| Singles | #76, #325, #334 removed; 17 left; every open issue named | open issue list against the file | held |
| Closed | #325 closed by PR #337; flow does not improve the model | #325 closed; `git log`; #325's verdict | held |
| umbrellas | #392, #393, #394 carry the batches' text | each batch line compared with the bodies | identical |
