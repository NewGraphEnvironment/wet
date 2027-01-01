# Review of the branch, round 2

Read at 431d89dd.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and 4 more: "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files". 21 not read.
- `code-check-r.md`: 24 headings: "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `skip_if_not()` skips only its own `test_that()` block", "Tests that silently do not run", "`paste()` with a zero-length argument returns length ONE, not zero", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`identical()` on two reader results tests the reader, not the file", "`data.frame()` recycles a scalar against a zero-length column", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`", "A database driver's value is not a base R type — and it fails twice", "A `function(...)` mock hides arguments the real callee no longer accepts", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA", "A CTE used once can re-run for every outer row", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction". 118 not read.
- `code-check-spatial.md`: 5 headings, long ones cut: "FWA lookup area follows watershed codes, so side channels get the river's", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "FWA `upstream_route_measure` misses the next segment's start", "A point on a polygon edge can test outside on arm64 and inside on amd64". 98 not read.
- `code-check-shell.md`: none of its 79 headings opened; the diff has no shell script.
- Limits: every heading of the index was read. The code diff was read whole. The report diff was skimmed: its file list, its verdict lines, the acceptance, the area comparison, the stations report and the sweep. Of the changed files, the parts around each change were read, not every file whole.
- index, diff and changed files read from file, within the limits above.

## Tokens against what the guarded code reads

First the round 1 fix, then the rest of the branch.

| token | computed from | guarded code reads | not covered |
|---|---|---|---|
| segment report's `wet commit ...` line, `wrc_new_tables()` | the run key and scoring md5 `scripts/segment_output.R` held the fit to when it built | the fit, `segment/`, `output/` | the release in the line is not compared; the report's file name and the scoring md5 (which hashes the release's stations file) carry it |
| segment report's file time | the write after the last drainage | every `segment/` file | a report whose time git set later no longer shows files written after it. The count by source then still catches a missing drainage (below) |
| `segment/` times against `output/` times | the files | `output/`, for the annual depths | a changed `output/` file carrying an old time |
| `output/`'s drainages against the run's `upstream/` | file names | every `output/` file | the rows inside a file; `scripts/segment_output.R` checks those before it writes its report |
| `segment/`'s drainages, a subset of the run's | file names | every `segment/` file | a missing drainage. Covered by the count |
| count of defaults by source, `wrc_new_picks()` | the report's tally of `s$source` per segment | the month-0 rows with `pick`, one per segment with a default | which segments they are. Times and commit cover a replaced table |
| `wrc_output_run()` on the new output report | the report's run key | the seven major rivers' ratios | the fit: the output report names no scoring code, so one left from an earlier fit of the same release and run would pass. The one report for this release (committed at 2036d825, while this round was being written) is of the output the chain uses, and `scripts/wb_output.R` rewrites it whenever it finishes. So this is reached only if the fit is made again and its output is then taken without the report. Not counted as a finding |
| `wrc_published()`: parts digest, run | the copy's manifest, July's tracked reports | the copy's monthly parts, each held to its md5 | nothing found |
| `score_code_md5` | the scoring files, the stations file, the decision files | the fit in every script of the chain | the run, held by its directory |
| `gauge_area()`'s column pair | the stations file | the gauge's area | whether the area is right, checked where it is made |
| main-flow tree md5 and `fwa_indexpoint()` md5 in the stations report | the snapped segments' areas; one function's definition | also the lookup, the codes and the own-line test | recorded only; nothing refuses on them |
| routed fingerprint and fwapg commit | the routed rows; an environment variable | `scripts/pcic_routed_compare.R`, `scripts/segment_output.R` | the commit is stated by the caller, as before this branch |

## Clean

No issues found.

## Checked and holding

**The round 1 fix**

- **The formats are the ones written.** Both patterns match exactly one line each of the tracked July segment report, and `scripts/segment_output.R:289` and `:305` write those lines with the same format strings.
- **It accepts a good table.** On stand-in files for the run's 24 drainages, with no segment file for 999 (the one drainage with no segment) and `output/` times older and cut to whole seconds, as a copy that keeps times leaves them, it returned the report's commit. The segment files are renamed into place before the report is opened, so their times are always the earlier.
- **It refuses what it should.** On the same files it stopped on a drainage missing from `output/`, a segment file newer than the report, and an `output/` file newer than the segment table. A drainage missing from `segment/` passes `wrc_new_tables()` and is stopped by the count: in July's report every drainage with segments has at least 332 defaults.
- **The count is over the same rows.** The report sums `s$source` over each drainage's segments. The table holds 13 picked rows for each such segment, asserted at `scripts/segment_output.R:206`, and `month0()` keeps one of them. July's by-drainage picks sum to the report's 3,219,925 and 1,312,918.
- **A temporary file from a cut-off run or copy.** One left by `tempfile()` is named as no drainage and is refused; a hidden one is not listed.
- **The new side's own stop cannot fire on this run.** The 24 `upstream/` files hold 3,245,453 watersheds, none missing and none in two files, so `wrc_annual()`'s refusal of a repeated watershed is not met.

**The rest of the chain**

- **What moves in the depths is real, not rounding.** For the first finished drainage of the new output against the set-aside published part: 644,698 watersheds in both, 586,699 changed, 6 of them by less than 1e-9 mm; median 0.024 mm, largest 10.7 mm.
- **Order and commits.** Each table script refuses uncommitted reports, and the plan commits each report before the next step. A report committed between two steps touches no file under `R/` or `scripts/`, so it stales no table.
- **`scripts/discharge_publish_own.R`.** Every file the branch adds was searched for in `R/`, `scripts/` and `data-raw/`: none is sourced by the three table scripts or what they source.
- **`scripts/pcic_routed_compare.R`.** The pick compares depths over the polygon's area, which is `scripts/segment_output.R`'s comparison of flows at the polygon's outlet; the errors are over the gauge's area.

**Numbers read back**

- `research/station_snap.md`, against the sweep's report: 490 stations, one snap moved; 114 and 110 of 2,304 candidates; 76 ties at 64 stations; catchments empty 6 then 5 and in error 2 then 1, so 482 before and 6 left; 30 border positions; 11,681 rows and 457,126 to 24,797 line parts. The database now holds the function definitions and the row and part counts the trial gave.
- "Beside the seven rows and 36 `lake` values": the calibration half was read from the two stations files (08KD006 and five others change segment, 16 `lake` values). The test half was not re-read.
- The gauges in the case: 12 of 336 and 2 of 119 in the stations report, 12 in the validation report and in the area comparison.

**Tests run:** `test-wb_release_changes_lib.R`, `test-publish_own.R` and `test-wb_gauge_area.R`, 0 failed. In the last, the database block skipped here.

**Private text:** the added lines of both diffs were searched for host names, home-directory paths, network addresses, credentials and private repositories. None found.

**Not run:** the full suite, the chain, and `scripts/wb_release_changes.R` itself on this commit; the new functions were run on stand-in files, not on the new tables, which do not exist yet.
