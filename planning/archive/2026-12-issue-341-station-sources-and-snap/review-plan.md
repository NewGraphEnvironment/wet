# Plan review: backlog move 44 (#341), 2026-12-27

Blockers raised: 2
Owner forks: 2

Reviewed read-only by a fresh reader against the issue, its members and the code; no database read. Each finding was checked against the code or a probe before it was folded.

1. Blocker, folded: the logger baseline's report cannot rerun with only its code line moving; its key and inputs lines move too. Confirmed in `tbl_key()`.
2. Blocker, folded: with decision 7 answered no, nothing reran reports that batches 51 and 56 stale. Confirmed: 08KH006 and 08KG003 are in Naver's box. Phase 4 now reruns them either way.
3. Ordering, folded: the join script refuses an uncommitted tree, so reader, table and join are three commits.
4. Ordering, folded: amendment and `rule_commit` in two commits; Swift's and Naver's reports before the donor run; reports committed before the bundle; code check before the costly reruns.
5. Gap, folded: the harvest script would call dropped days "by the plausibility bound".
6. Gap, folded: the bound report goes stale; days are dropped after the cap's median; the help says so.
7. Gap, folded: a segment outside the five candidates breaks the lake flag and the map helper.
8. Gap, folded: same watershed code, accepted to accepted only, limits as arguments capped at `tolerance`.
9. Gap, folded: the amendment settles the unchecked-day sensitivity, the 75 to 73 count and the "approved days" line.
10. Gap, folded: both rules are also compared on the gauges both score.
11. Gap and owner fork, folded into decision 6: the temperature frame cannot be rebuilt until the stations file is, and its three gauges would then move. `scripts/departure_pcic.R` is measured, not rerun.
12. Gap, folded: both sets of database variables in the setup.
13. Gap and owner fork, folded into decision 7: Five Mile Creek joins only if its high days are dropped, and the donor rule already reads both provincial stations.
14. Gap, folded into decision 3: #325's inputs were already refused on their frame. Confirmed.
15. Gap, folded: the three other balance gauges measured; the largest difference is 2.2 %, at 10BC001.
16. Gap, folded: every option says whether it can be undone, in plain words.
17. Assumption, folded: the all-zero test carries to real-time days, and decision 2 names the never-flowing stream.
18. Assumption, settled by measuring: January 2021 to April 2023; the owner is asked again if the dates move by more than a month.
19. Assumption, settled by measuring: the rule run over 2,269 BC gauges moves 29, listed in `findings.md`; any other goes to the owner.
20. Acceptance, folded: a planted break for the once-only assertion.
21. Acceptance, folded: the air station check is compared on one station list.
22. Checks that hold: Gosnell's reports name the live build. Nothing to change.

Declined: the reviewer's fork on whether staled reports are rerun under a no to decision 7. The issue already says tracked reports that move are rerun, so the plan does it.

## Files the plan names

R/wet_bcenv_daily.R
R/wet_station_daily.R
R/wet_station_snap.R
R/wet_temp_daily.R
CLAUDE.md
data-raw/chinook_sites_data.R
data/checks/departure_donors_20260717_20261028.txt
data/checks/station_hydat_join_20261028.txt
data/checks/station_regulation_20261028.txt
data/checks/temp_baseline_loggers.txt
data/checks/temp_baseline_own_line.txt
inst/extdata/station_sources/hydat_join_20261028.csv
inst/extdata/station_sources/regulation_20261028.csv
inst/vignette-data/chinook_sites_values.rds
research/chinook_sites.md
research/station_flow_departure.md
research/station_snap.md
research/station_sources.md
research/station_temperature_fill.md
scripts/air_station_check.R
scripts/departure_donors.R
scripts/departure_donors_rule.R
scripts/departure_pcic.R
scripts/departure_site.R
scripts/departure_site_snow.R
scripts/station_hydat_join.R
scripts/station_regulation.R
scripts/station_regulation_lib.R
scripts/station_sources_bound.R
scripts/station_sources_harvest.R
scripts/temp_baseline_loggers.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_baseline_traits.R
scripts/temp_flow_inputs.R
scripts/temp_flow_lib.R
scripts/vignette_map_lib.R
scripts/wb_output.R
tests/testthat/test-departure_donors_rule.R
tests/testthat/test-wet_station_daily.R
tests/testthat/test-wet_station_snap.R
vignettes/articles/flow-change-sparse-gauges.Rmd
