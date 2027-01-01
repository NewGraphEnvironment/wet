# Review of the daily table's taking up a cut-off run, round 4

Read at 4270ff77.

## Checklist read

- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and 2 more: "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op". 23 not read.
- `code-check-r.md`: 8 headings: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`identical()` on two reader results tests the reader, not the file", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`data.frame()` recycles a scalar against a zero-length column", "`bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template must take its types from the rows' source", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete". 134 not read.
- `code-check-python.md`, `code-check-shell.md`, `code-check-spatial.md`: none opened; the change is R and has no spatial call.
- Limits: the index was not read line by line; headings were chosen by name from the full files. `scripts/segment_daily_output.R`, its test, `tests/testthat/test-worker_exports.R` and `scripts/discharge_publish_own.R` were read whole, `tests/testthat/test-publish_own.R` and `scripts/discharge_publish.R` in the parts that bear on the daily table.
- index, diff and changed files read from file, within the limits above.

## What the comparison covers, against what is read later

| input read later | read by | covered by |
|---|---|---|
| the nine columns, names and order | merge; BUILD's `cols_day` check | `piece_holds()`: names identical |
| row count | merge, `by_group$rows`, BUILD's tally | `num_rows` against `nrow(out)`; the merged rows are not counted against the tally, but every piece is held or written whole |
| every value, its type, its row order | merge (sorted again), BUILD's value checks | a column at a time, type included |
| missing values | `runoff_mm`, `coverage` | null equals null; `NaN` equals neither null nor `NaN`, so it is written anew, which is the safe side |
| sign of a zero | nothing | not covered: `-0` reads equal to `0`; no consumer tells them apart |
| chunks and row groups | nothing | ignored by the comparison; the merge writes its own |
| R's own metadata in the file | `as.data.frame()` at the merge | not covered; both runs write a plain data frame by the same call, so there is nothing in it to differ |
| one row per segment, source and day; no missing `pick` or flow; one default | BUILD | skipped for a kept piece. The earlier script made the same check before its write (read at 84e71f1b), and equal values pass it equally. The merge checks duplicates again and the BUILD the default |
| which pieces there are | merge | the set of file names against this run's tally, both ways |

No input that reaches the table is left uncovered in a way that could change it.

## Clean

No issues found.

## What was checked

- **A piece cut off while it was written.** The earlier run wrote straight to the final name. Files cut at 0, 4 and 100 bytes and one byte short, and one with its middle zeroed, all read as not held, and are written anew.
- **Equality.** On toy rows with arrow 25.0.1, a file written as the earlier run wrote it holds, as does one in many row groups. `NA` after arithmetic is stored as null and compares equal. An id stored as double does not hold.
- **The workers.** The four new names are exported, and `piece_holds()` and `piece_write()` use nothing else of the script's. `test-segment_daily_pieces.R` (18 expectations) and `test-worker_exports.R` (28) pass, run alone.
- **The end of the run.** A `.tmp` file is never in the merge's list, is removed at the start of a run that reuses pieces and goes with the folder at the end. The 114 pieces there are all named `<group>_<drainage>`, with no `.tmp` among them.
- **`reuse` off.** The folder is removed first, so no piece exists, none is compared, and each is written after the same check as before. The one difference is the write to `.tmp` and the rename.
- **The BUILD.** Its monthly check leaves this script out by name. Its daily check compares from the commit the daily report names, which is this one. Since the monthly table's commit, 84e71f1b, this script is the only file changed under `R/` or `scripts/`. The report's lines the BUILD reads are unchanged, and the group files are written at the merge, so their times pass.
- **Left-over workers.** No process of the stopped run is still writing to the folder.

## Limits

- The run was about five minutes in and had compared no piece yet, so this does not show that a real kept piece is found equal. If one is not, the log says so and it is written anew, which costs time and not correctness.
- Until the run ends and the table is built and uploaded, `scripts/segment_daily_output.R` must not be edited. Rscript reads it as it goes, and the BUILD refuses a daily table whose script changed after its commit.
