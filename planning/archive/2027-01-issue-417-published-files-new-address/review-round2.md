# Review round 2 (#417)

Reviewed 8f31e28b..2f020cb1 on 2027-01-02.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under "Mechanisms" (table rows and evidence blocks skipped), and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". 20 of 39 headings not read.
- `code-check-r.md`: "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file", "`expect_false(identical(x, y))` cannot fail when the two are different types", "A fetcher's test helper must make the network fail, not just mock the reader", "A `function(...)` mock hides arguments the real callee no longer accepts". The longest of these were read for their first 3,500 characters. 136 of 145 not read.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count". 79 of 81 not read.
- `code-check-spatial.md`: "GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request", "Test HTTP range support by a 206, not by `Accept-Ranges`"; the diff has no spatial call. 101 of 103 not read.
- The index was read for its headings, not every first sentence. Large scripts were read around their changed lines.

## Findings

- **[severity: fragile]** tests/testthat/test-catalog_address.R:83-85 (the file list) and :95-99 (the exact list of exceptions) — the scan reads testthat's own failure snapshots, so one failure in `test-wet_catalog.R` makes this test fail on every later run, for a reason that is not in the code. `list.files(file.path(root, "tests"), recursive = TRUE)` takes in `tests/testthat/_problems/*.R`, which a non-interactive `devtools::test()` writes for each failed expectation and never clears. The folder is gitignored, so `git status` does not show it, and it holds seven such files in this worktree now. A snapshot is the failed block's code, so one from either block that holds the three allowed comparisons (lines 363, 364 and 393) carries a default given directly to `expect_identical()` under another file name, and `expect_identical(found, list("tests/testthat/test-wet_catalog.R" = ...))` then fails. Reproduced in a scratch copy of the tree, with testthat 3.3.2's own snapshot writer on line 364: `found` gains `tests/testthat/_problems/test-wet_catalog-364.R` with two comparisons, beside the expected entry. It stays there after the first failure is fixed, until someone deletes the folder by hand, and the plan's closing round of planted defects is likely to set it off: a planted defect that fails `test-wet_catalog.R` there leaves the unplanted tree failing this test. None of the seven files present now holds such a comparison, so the test passes today. Leave `_problems/` out of the files read.
  - **Rule:** code-check-r.md "testthat's failure snapshots land in `tests/` and ride in on `git add -A`"

## Checked, no finding

- The text of `wet_hydat()`'s message as an uncaught error prints it, for a cache path with spaces and for a Windows-style path: the message prints whole, and the line to run quotes and escapes the path. About 620 characters plus three times the path, so R's 1,000-byte limit on a printed error is met only past a path of about 125 characters; the default cache is well under it. A folder that exists already changes no step. The page named and the zip's name are those in tidyhydat 1.0.1's code; the page was not requested.
- No caller of the three removed helpers is left, and nothing in `R/`, `scripts/`, `data-raw/`, `README.md` or `research/` still says wet downloads HYDAT; the older `NEWS.md` entry is a dated record.
- `R/wet_hydat.R` in `publish_own`: `scripts/wb_output.R` uses HYDAT only after its output files are written, for the mouths in the report; `scripts/wb_stations.R` and `scripts/wb_shape_daily.R` are the only fit scripts that open it. The reworded comments say what the checks cover.
- Every other place that compares or prints a manifest's address. The readers, `wet_db_load()` and the scripts with a fetched build use the address they were given and check parts by md5. An option set to either address gives the live build in the three scripts that ask, and a local manifest or another host does not.
- The two stored addresses `test-vignette_data.R:128` compares come from bundles the article already requires to have one build date, so a rebuild moves both.
- One anonymous HEAD for each of the four manifests at both addresses: 200, with equal sizes and ETags, and passed to the bucket each time at the new address. The cache policy itself was not read again; it rests on `findings.md`.
- The changed sentences of `CLAUDE.md`, `NEWS.md`, `research/discharge_publish.md`, `research/pcic_scenarios.md`, `research/README.md`, `?wet_catalog`, the comments and the article, against the code.
- Added lines searched for home-directory paths, host labels, loopback addresses, ports, cloud account numbers and access keys: none.
- Run: `test-catalog_address.R`, `test-wet_hydat.R`, `test-wet_catalog.R`, `test-wet_pcic_years.R`, `test-publish_report_live.R` and `test-publish_own.R`: no failure or skip, 598 passes, and one warning, the known one. The whole suite, `R CMD check` and the article's render were not run.

index, diff and changed files read from file
