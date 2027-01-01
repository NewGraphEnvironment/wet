# Review of the branch, round 3

Read at 16b25b2c.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows and evidence blocks skipped), and 5 more: "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Test the cold/create path of idempotent code, not just the warm no-op" (the last two cut). 20 not read.
- `code-check-r.md`: 21 headings, evidence blocks skipped and long ones cut: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A database driver's value is not a base R type — and it fails twice", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`paste()` with a zero-length argument returns length ONE, not zero", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`data.frame()` recycles a scalar against a zero-length column", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction", "`identical()` on two reader results tests the reader, not the file", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`expect_false(identical(x, y))` cannot fail when the two are different types". 121 not read.
- `code-check-spatial.md`: 5 headings: "FWA lookup area follows watershed codes, so side channels get the river's", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "FWA `upstream_route_measure` misses the next segment's start", "A point on a polygon edge can test outside on arm64 and inside on amd64". 98 not read.
- `code-check-shell.md`: none of its 79 headings opened; the diff has no shell script.
- Limits: the index was not read line by line; headings were chosen by name from the full files. The code diff was read whole. The report diff was not read whole: the output, routed, area, acceptance and stations reports were, with the sweep's head. Of the changed files, `scripts/wb_cv_lib.R`, `scripts/wb_fit_lib.R`, the two `scripts/wb_release_changes*` files, `scripts/wb_gauge_area_compare.R`, `scripts/wb_station_area_lib.R`, `scripts/pcic_routed_compare.R` and most of `scripts/wb_stations.R` and `scripts/wb_validate.R` were read whole, the rest around each change.
- index, diff and changed files read from file, within the limits above.

## Clean

No issues found.

## The question about routed PCIC's error: the snaps, not the gauge area

The change of area at the 12 gauges explains none of it. Routed PCIC's error at a gauge is its flow over the observed flow, less one. Both are turned into depths over the same area, so the area cancels. Recomputed from `pcic.discharge_monthly` and the stations files' flows, with no area used:

| stations file | gauges | routed error |
|---|---|---|
| July's shipped | 290 | 23.097 % |
| the new release's | 290 | 22.328 % |

These are the two reports' figures. The observed flows are identical in both files. Four gauges' routed errors move, each because its snap moved to another segment, and they make up the whole change (0.769 points):

| gauge | routed error before | after | what moved it |
|---|---|---|---|
| 08KH006 | -99.9 % | -7.9 % | off a side channel onto the river (#361) |
| 08KG003 | -92.7 % | -11.8 % | the same |
| 08MH141 | -85.1 % | +34.8 % | the same |
| 08KD006 | -2.75 % | -2.79 % | the tie-break |

- **The 19 largest basins, 11.8 to 7.0 %:** 08KH006 alone (92.0 points over 19 is 4.8). It is one of the 12 gauges whose area changes, but its move here is the snap's.
- **"The 4 gauges" listed as far too low, 7 before:** the same three gauges left the list.
- **The held-out balance, 27.6 % in both reports (27.565 now):** this is where the area shows. The largest moves are at 07FD004 (+28.0 to +20.4 %) and 08NP004 (+35.0 to +31.5 %).

No text on the branch gives the area as the cause today. The research files still to be written should give the snaps.

## The place round 2 named: the output report beside a remade fit

**The planned chain cannot reach it.**

- **As it stands now.** The report was written after the last of the 24 output files, and those were written after `fits.rds`. The seven rivers' modelled flows, read back from the parquet files, print as the report's; so do the observed flows and ratios from HYDAT.
- **The chain never makes the fit again.** It starts at `scripts/segment_output.R`, which stops unless the fit's scoring md5 is the code's (it is, recomputed here) and no output file is older than `fits.rds`.
- **A remade fit takes the output with it.** `scripts/wb_validate.R` deletes `output/` when it writes `fits.rds`, so the segment table stops until `scripts/wb_output.R` runs again, and that ends by rewriting the report.
- **What is left.** `scripts/wb_output.R` would have to fail after its last drainage and before its report, on a refit of this release, and its failure be ignored. That is not in the plan.

## The mechanism, everywhere it reaches in this diff

A guard that takes a stand-in for the content or the origin of what it reads.

| place | stand-in | holds? |
|---|---|---|
| `wrc_new_tables()`, `wrc_new_picks()` | commit line, file times, counts by source | yes: run and scoring md5 are compared, and the table and its report are written in one run |
| `wrc_output_run()`, new side | the report's run | yes for the planned chain (above) |
| `wrc_output_run()`, published side | the report's run | yes: one fit of July's release was published from that run |
| `wrc_published()` | the manifest's digest | yes: run here on the set-aside tree, accepted; every part read is also held to its md5 |
| `man$fit$score_code_md5`, `man$fit$release` in `scripts/wb_release_changes.R` | fields of the copy's manifest, outside the parts' digest | yes: they are the published fit's; the first is printed and refuses the new fit's own tree, the second picks the reports the digest is then checked against |
| `wrc_published_fit()` | run directory's name and stored md5 | yes: both are compared with the publish report |
| `scripts/wb_gauge_area_compare.R`, the new release's fit | presence of the fit | yes: not held to the current code by the script, but both releases' stored scoring md5s equal the code's now, and its 238 gauges are the acceptance's. It refuses to run once the pin has moved |
| the same script's clean-tree check | empty output, git's exit status not read | same: it has run, its scoring md5 is the code's, and it cannot run again |
| `gauge_area()` | the area and its label together | yes: both columns are required to agree, and the 12 areas equal the tree's rows read here |
| `sta_has_tree()` | the table's presence | yes: `sta_area()` stops on a missing or zero area where one is needed |
| the stations report's tree and snap md5s | recorded, nothing refuses on them | yes today: recomputed here, both match, and the snap function's md5 is the sweep's "under the trial" one |
| `score_code_md5` | names the stations file by content | yes: the file itself is hashed |
| `fwapg_indexpoint_current()` | 25 joints on one river | yes: it asks for the behaviour, and 13 of 25 before the migration is a failing case |
| `fwapg_reads_exbc()`, the sweep's `breaks_ties()` | text in a definition | yes for this database; the sweep compares every definition's md5 as well |
| the sweep's rollback check | definitions and every row | yes |
| `publish_own` | a file's name on a list | yes: none of the files added is sourced by the table scripts or what they source; the one name found there is in an error message |
| the BUILD's use of the output report | row counts by drainage | yes: the BUILD then compares the parts with the output's values |

**One more mechanism named: a difference credited to one change when two moved together** (the area and the snaps). Its places:

- **`scripts/wb_gauge_area_compare.R`:** holds. It fits the middle column to separate the two. Its line on gauges whose "observed depth moved, the snap being on another polygon" names four, and the two stations files show another polygon at exactly those. 08KG003 moved segment inside one polygon and is rightly not listed.
- **`scripts/pcic_routed_compare.R`:** holds. The report says which area it uses and credits nothing to it.
- **`scripts/wb_release_changes.R`:** holds. It reports what moved and gives no cause.
- **`research/station_snap.md`:** holds. It keeps the migrations' effect apart from the seven rows and the lake values.
- **`scripts/wb_fit_lib.R`'s comment on the shipped fit:** holds. It names the release and the area and credits no figure to either.

## The two new reports against July's

- **`data/checks/wb_output_20261019.txt`:** every count equals July's, and 13 times 3,245,453 watersheds is the 42,190,889 rows. Four of the seven rivers' modelled flows move, by 0.1 to 0.3 m3/s. No observed flow or printed ratio moves.
- **`data/checks/pcic_routed_compare_20261019.txt`:** the routed table's rows, segments and total are July's. The 315 gauges are the same. The per-gauge rows give the headline errors to rounding, and the unrounded ones (22.328 and 27.565) were recomputed. "Main-flow tree's at 12 gauges" matches the stations report's 12.

## Other checks that held

- The database's four snap and catchment functions carry the definitions the sweep gave under its trial. The named-streams table has 11,681 rows and 24,797 line parts, as the research file says.
- The daily shape is the donor one, on this fit, release and AET, as the daily table requires.
- The set-aside copy holds all 24 watershed and 43 monthly segment parts the changes script reads.
- No release, run or gauge count is written into the scripts still to run, except the July constants already accepted in `scripts/segment_output.R`.
- **Private text:** the added lines of both diffs and of the planning files were searched for home-directory paths, network addresses, host names and cloud keys, and the two diffs for credentials as well. None found.

**Not run:** the test suite, the chain, and `scripts/wb_release_changes.R` itself. A rehearsal of the table chain on two drainages was running in another copy while this was written; its result was not read.
