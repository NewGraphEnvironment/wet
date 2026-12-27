## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). No other section of the file.
- code-check-r.md: "Rscript reads a script as it runs", "`curl`'s `timeout` handle option", "A fetcher's test helper must make the network fail", "A `pkg::` call in a test", "A library call that dispatches on a global option", "R's default curl user-agent", "Under `R CMD check`, tests run from a temp dir" (each cut at 1,500 characters). The other headings were not read; their index headings were.
- code-check-shell.md and code-check-spatial.md: no full section read; index headings only. The diff is R with no shell and no new geometry operation.
- index (every heading), diff and changed files read from file.

No request was made to PCIC and `WET_SCENARIO_FETCH` was never set. The only repo file written is this one. Probes: the new test file (14 tests, 0 failed, 0 errors, 0 skipped); `rule4()` and `rule4_lines()` over six runs with NULL, empty and non-empty `bulk_bad` in two orders (rows and columns correct); `gridded_cached()` before and after `install_paced_transport()` against 127.0.0.1:9 (NA both times); `rule_registration()` (still 4fd260e); read-only queries of the local database (`subid` is an integer; no run of three consecutive `no_series` outlets).

Both round 1 fixes hold: the report's rule 4 lines come from `rule4_lines()` and print a row per run, and `gridded_fetch()` takes the lock before its retry loop.

## Clean

No issues found.
