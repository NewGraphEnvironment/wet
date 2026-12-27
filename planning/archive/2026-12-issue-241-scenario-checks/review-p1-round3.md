## Checklist read

- code-check-python.md: not opened. It is marked "read in full", but the diff holds no Python.
- code-check-r.md: read the sections for "A library call that dispatches on a global option", "A fetcher's test helper must make the network fail", "testthat 3e `expect_message()`", "`on.exit()` at a script's top level never fires", "Rscript reads a script as it runs", "`tryCatch()` nests its handlers", "`source()`ing a config", "`curl`'s `timeout` handle option", "A `function(...)` mock hides arguments", "`tempfile()` lives in the session tempdir", "A `skip_if_not()` skips only its own block", "Tests that silently do not run", "A `pkg::` call in a test", "Under `R CMD check`", "`bind_rows()` of all-`NULL`", "`ifelse()` with an all-NA test", "testthat counts an uncaught error". The other headings of its 136 were not read.
- code-check-shell.md: none of its 77 headings read (the diff has no shell).
- code-check-spatial.md: none of its 101 headings read in full (headings scanned by keyword; none names a pattern the diff adds).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped; the other headings were not read.
- index, diff and changed files read from file (the index was read in part, its first headings).

## Clean

No issues found.

What was probed, with no request to PCIC:

- `tests/testthat/test-scenario_basis_lib.R` passes with its stubbed transports.
- The rule block still resolves to 4fd260e.
- The installed curl raises `curl_error_couldnt_connect` for a refused connection, the class `gridded_cached()` catches.
- `rule4()` over 48,716 stubbed listings took about 17 s; reading a cached listing takes about 3 ms.
- Against the local database and the pilot's cache, `subid` comes back as integer and each of the 74 missing markers of the one run that has any resolves to a single outlet.
