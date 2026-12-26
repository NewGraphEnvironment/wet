## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). No other section of the file.
- code-check-r.md: "`$` on a list partial-matches", "`paste()` with a zero-length argument", "Under `R CMD check`, tests run from a temp dir", "A library call that dispatches on a global option", "A scalar helper called from `glue()` or `mutate()`", "`data.frame()` recycles a scalar", "Rscript reads a script as it runs", "A `pkg::` call in a test", "A fetcher's test helper must make the network fail", "`c()` dispatches", "`bind_rows()` of all-`NULL`", "`curl`'s `timeout`", "A `function(...)` mock", "`tryCatch()` nests its handlers" (each section cut at 1,800 characters). The other headings were not read; their index lines were.
- code-check-shell.md and code-check-spatial.md: no full section read; index headings only. The diff is R with no shell and no new geometry operation.
- index, diff and changed files read from file.

No request was made to PCIC. `WET_SCENARIO_FETCH` was never set. No repo file was edited apart from this one. The probes used stubbed transports, the local database (read only) and the local caches (read only). The new test file passes (13 tests, 0 failed, 0 errors).

## Findings

- **[severity: bug]** scripts/scenario_basis.R:450-457 — the report's main rule 4 table prints no rows. The call reads `r4$runs$a_fraser`, `a_coast`, `a_columbia` and `a_peace`. `rule4()` in `scripts/scenario_basis_lib.R` no longer returns those columns: they are now inside the list column `a_domain`. Each `$` gives `NULL`, `sprintf()` with a `NULL` argument returns `character(0)`, and every row vanishes with no error or warning.
  - Reproduced by evaluating the script's report section with a `rule4()` result: the header `model scenario A B ... whole in` is followed directly by "A by flag and verdict:".
  - Why it matters: A, B, fails day, no series, >100, A placed, A by domain and whole in are the registered rule 4 result. The report would be written after the roughly six-day listing run, and `pcic_coverage.R` would read rule 4 as run.
  - The new tests call `rule4()` only, so nothing reaches this.
  - Fix: `vapply(r4$runs$a_domain, `[[`, 1L, "Fraser")`, and likewise for Coast, Columbia and Peace.
  - The rest of the report section evaluated as expected with stubbed `r4` and `r5` inputs, RCP 8.5 scored included. `rule4()` itself, run on the pilot's 247 listings, gives the expected TaiESM1 result (74 under each SSP) and no bulk disagreement.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** scripts/scenario_basis_lib.R:121-134 (`gridded_fetch`) with 107-115 (`paced_http_disk`) — a lock refusal on the gridded path is logged and retried as if it were a request that got no answer. `pcic_lock_hold()` is first called inside the transport, so `wet_pcic_fetch()`'s error handler logs status 0, `transient(0)` is TRUE, and the refusal is retried after 30, 60 and 120 s.
  - Reproduced with another reader's lock in a temporary directory: four rows with `code` 0 and `bytes` 0 were written to the request log, and no request was sent.
  - Why it matters: the request log is the record of what was asked of PCIC, and the report counts its rows ("requests logged: N") and derives the "PCIC access:" line and, possibly, "first fetch:" from it. Those rows would claim requests that never happened. The listing path does not do this (its retry regex excludes the lock message).
  - Fix: call `pcic_lock_hold()` in the script's fetch block before the first `gridded_fetch()`, or in `gridded_fetch()` before the retry loop, so the refusal is raised outside the logged `tryCatch`.
  - **Rule:** none
