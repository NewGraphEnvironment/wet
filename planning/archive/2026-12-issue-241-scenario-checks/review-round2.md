## Checklist read

- `code-check-r.md`: 21 of 136 headings read in full, 115 not read. Read: `download.file(quiet = TRUE)` never tells you the HTTP status; `on.exit()` at a script's top level never fires; testthat counts an uncaught error under `error`; `$` on a list partial-matches; A database driver's value is not a base R type; `paste()` with a zero-length argument; `sort()` and `order()` collate by `LC_COLLATE`; A library call that dispatches on a global option; `vapply(..., USE.NAMES = FALSE)`; `match()` treats NA as a matchable VALUE; `expect_message(expr, regexp)` checks only the FIRST condition; `[[` on a named ATOMIC vector; `tempfile()` lives in the session tempdir; `sprintf("%g", x)` writes `Inf` and `NA` into SQL; Rscript reads a script as it runs; A `pkg::` call in a test; A fetcher's test helper must make the network fail; `read.delim()` quotes by default; `curl`'s `timeout` handle option; A `function(...)` mock; `tryCatch()` nests its handlers.
- `code-check-spatial.md`: 5 of 101 headings read in full, 96 not read. Read: reproject the polygon to get a lat/lon bbox; `terra::densify()` on lon/lat; THREDDS NCSS returns one time step; A label slice that ends exactly on a grid edge; `terra::project()` given only a CRS.
- `code-check-shell.md`: 3 of 77 headings read in full, 74 not read. Read: `mktemp` template; A `curl` in a parallel fan-out; `pipefail` fails `cmd | head -N | grep -q`.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Also: Do not edit files a long test run is reading; A preview flag is only safe if it previews; Documentation Staleness.
- `code-check-python.md`: not applicable (no Python).

index, diff and changed files read from file (`CLAUDE.md`: the diff's parts only)

## Findings

- **[severity: fragile]** scripts/scenario_basis.R:455-456 — The line "listings answered 404 in the request log, each cached as empty: %d" counts 404 request rows in the log (`sum(log$what == "listing" & log$code == 404)`), not listings whose cache is empty. This is one of the report lines an earlier round added ("listings answered 404").
  - How it goes wrong: after the documented recovery (three 404s in a row stop the run, the `[]` files are removed as the stop message in `listing_retry()` and Phase 3 of the task plan direct, and the refetch answers 200), the log keeps the old 404 rows. The report then says those outlets are cached as empty when they hold full listings. An outlet that answers 404 twice is also counted twice.
  - How I know: reproduced in a temp copy. The line reported 3 cached as empty with 0 empty listings on disk.
  - Why it matters: the report would tell its reader that rule 4 ran over listings with no series when it did not. It does not affect the running fetch or its cache, and the log held no 404 when I read it.
  - A possible fix is to count only outlets whose latest logged listing request answered 404: `q <- log[log$what == "listing", ]; sum(q$code == 404 & !duplicated(q$file, fromLast = TRUE))`.
  - **Rule:** code-check.md "A proxy is not the property" ; "A guard's scope, escape hatches, and remedies"
