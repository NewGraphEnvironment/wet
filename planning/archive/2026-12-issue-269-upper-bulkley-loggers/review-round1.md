# Branch review, round 1 (#269)

## Checklist read

- code-check-python.md: opened and skimmed. Not read line by line, because the diff has no Python.
- code-check-r.md: read the sections for `on.exit()` at a script's top level; a `data-raw/` script must load the source tree; Tests that silently do not run; A `skip_if_not()` skips only its own `test_that()` block; as.POSIXct on a Date / on character; as.POSIXct on character infers ONE format for the whole vector; `nzchar(NA)`; `paste()` with a zero-length argument; CSV whitespace; `sort()` and `order()` collate by `LC_COLLATE`; A library call that dispatches on a global option is not a pure function; `match()` treats NA as a matchable VALUE; `ifelse()` with an all-NA test; `read.delim()` quotes by default; `system2(stdout = TRUE)`; `[[` on a named ATOMIC vector; `unlist()` prefixes a `split()` group's name. The remaining 119 of its 136 headings were not read.
- code-check-shell.md: no section read (0 of 77). The diff adds no shell code; the `aws` calls go through `system2()`, which is covered under the R rule.
- code-check-spatial.md: no section read (0 of 101). The diff adds no spatial code. The placement file was written by the existing `place` path.
- code-check.md: read the prose of all 14 H3s under `## Mechanisms`, skipping the table rows.

The probes ran in a detached worktree in the session scratchpad, reading the real cached files. That worktree has since been removed.

## Findings

- **[severity: bug]** `data-raw/temp_loggers_ubr.R:812-823` (`ubr_clock_rows`), together with `ubr_assign` at `:762-810` and the shipped `inst/extdata/temp_loggers/ubr_20261204_clock.csv`.
  - **What happens:** `ubr_clock_rows()` drops the readings that `ubr_assign()` left without a clock (`asg <- asg[!is.na(asg$clock), ]`) before it cuts runs. Suppose a refused reading sits between two readings that share one clock and file key. The run then spans it, and `wet_logger_clock()` gives it that run's clock.
  - **Which rule this breaks:** `ubr_assign()` refuses a reading when an open file (no settled clock) holds its value, or when covering files disagree. The comments say such a reading "is in no row, and wet drops it" (script header step 2; `wet_logger_clock_table()`'s comment), and the stated rule is "an open one among them leaves it unknown". The shipped table does not keep that rule.
  - **Measured on the cached files:** at `maxan-cr-below-foxy`, `ubr_assign()` gives NA to 133 readings, but every one of them falls inside a clock-table row. 5 of the 133 are repeated-hour stamps, which the package drops anyway. The other 128 are ordinary PDT stamps from May to October 2021. They lie inside run 76 (`2021-05-03 18:00:00` to `2021-10-30 01:00:00`, local), so wet puts them in UTC as local time.
  - **Where the open file comes from:** in this overlap the open file is `maxan-cr-below-foxy_2020-21.xlsx`, the export that `findings.md` names as the contradiction the rule cannot place.
  - **Every other site:** the counts of readings left without a clock agree (below McQuarrie: 4,449 against 4,447; the 2 extra are repeated-hour stamps).
  - **Why the report cannot see it:** the "4,447 in no run (no export with a settled clock holds them)" line in `data/checks/temp_loggers_ubr_20261204.txt` comes from `scripts/temp_loggers.R`, which counts readings that fall outside the table. A reading absorbed into a run never shows there.
  - **Impact here and later:** the local clock is probably right for these 128 readings, since the aggregated file follows the 2021-25 export. But the guarantee the code and the docs state does not hold, and any later disagreement inside one run would be absorbed the same way, with no trace.
  - **Possible fix:** cut runs before dropping the NA rows, so the key includes NA and a refused reading ends a run. Then hold the table's coverage to `ubr_assign()`'s count in the pin.
  - **Rule:** code-check.md "Serialization loses meaning silently" ; code-check.md "Verification that reads its own output"

- **[severity: fragile]** `data-raw/temp_loggers_ubr.R:562-575` (`ubr_text_time`).
  - **What happens:** the stamp formats include `%I ... %p`. `%p` is read from `LC_TIME`, and `strptime` ignores trailing characters.
  - **Measured on R here:** in `ru_RU.UTF-8`, `as.POSIXct("21-07-01 01:00:00 PM", format = "%y-%m-%d %I:%M:%S %p")` gives 01:00, and the AM stamp gives NA. Meanwhile `"%y-%m-%d %H:%M:%S"` parses every stamp, because it ignores the trailing " PM". That format therefore wins `which.max(n)`, and every PM stamp is read 12 hours early, with no error.
  - **Which files are affected:** at least 10 current raw CSVs write AM/PM stamps (Morice 2017-19, McQuarrie, Buck Cr 2018-19, among others).
  - **Consequence:** a pin rerun under a non-English `LC_TIME` would read those files' clock-change evidence from scrambled stamps and silently write a different clock table. Nothing checks the files for duplicate stamps.
  - **Possible fix:** pin `Sys.setlocale("LC_TIME", "C")` in the pin, or anchor each stamp's shape with a regex before choosing a format.
  - **Rule:** code-check-r.md "as.POSIXct on character infers ONE format for the whole vector" ; code-check-r.md "A library call that dispatches on a global option is not a pure function"

Index, diff and changed files read from file.
