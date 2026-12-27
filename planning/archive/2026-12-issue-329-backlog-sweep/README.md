## Outcome

The backlog sweep of 2026-12-15 placed the open issues the file did not yet place, and the owner said yes to its
report, answering both open decisions with the recommended option (the issue body, 2026-12-16): #76 and #334 stay
singles riding a refit no move plans yet, and move 23 (kriging) waits on move 45. The build wrote `planning/backlog.md`.
It added two moves: move 44 (#341) with batches 51 to 53, on station sources on the blended build, the UTC-7 day stamps
and the joined gauges in the departure scripts; and move 45 (#342) with batches 54 and 55, on the seasonal form,
floodplain share and groundwater on the temperature baseline holdout, waiting on PR #337. It folded #249's last ask into
move 42 (#308's body edited), opened move 42 now the uploads have landed, and placed #325, #330, #334 and #336 as singles.
It commented the closure reasons on #263, #44 and #283, which this pass's pull request closes. Main had moved between
the park and the build: move 33 merged (PR #290), closing #274 and #280, and #339 was filed after the report, so it is
left for the next pass. What was learned: text written against the world at the report goes stale by the build, and
searching only for the facts known to have changed misses counts and move lists that changed without naming them. The
review's four rounds found nine such sentences, two of them inside an earlier fix, and ended on a check of every
statement of which moves wait on which against the parser and the lanes check.

## Measurement

Frozen set: 59 open issues, all placed (the coverage check, with the sweep's own #329 exempt). Step 5's re-list at the
build: 58 open, with #274 and #280 closed and #339 new. The lanes check over the file: 14 new clashes, all with moves 44
and 45 (16 at the report; move 33's merge took its two out of the count), and no `UNKNOWN`. The tick check ticks every
open move on a copy. The public scan read the file and the three drafted bodies clean; its one hit in the plan was this
repo's own tracked report, read as a project slug.

Closed by: the pull request for branch 329-backlog-sweep-2026-12-15
