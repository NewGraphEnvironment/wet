# Review round 8: data-raw/temp_loggers_ubr.R and its tests

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). The standalone, Security and Spreadsheets headings were not read (about 30).
- code-check-r.md: "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`". The rest were not read (about 160 headings).
- code-check-shell.md: no heading read, because the diff has no shell (about 110 not read).
- code-check-spatial.md: no heading read, because the diff has no spatial code (about 120 not read).

The probes ran on a copy of the script in the session scratchpad (R curl 8.0.0, libcurl 8.14.1). Readings were compared across three parsers: `curl::curl_parse_url()`, Node's WHATWG `URL` (the parser browsers use) and Python's `urlsplit` (run with `-I`). The run went through the real `ubr_fetch()` with a fake downloader. No network request was sent.

### Round 7's fix checked

- Tab, CR, LF and space anywhere in the authority now stop the run: in the userinfo, the host and around the port.
- A leading space and a leading tab inside `ht\ttps` also stop, because the auth regex does not match and libcurl does not parse them.
- A URL with two `@` (`https://a@b@other.test/x`) is read by WHATWG, by Python and by the fix's greedy userinfo as `other.test`. libcurl cannot parse it, because it splits at the first `@`, and the row is listed as another host's. Every reader that reads it agrees.
- The catalogue's name with an out-of-range port, a trailing dot or a percent-encoded host is not "plain", so it stops.
- R's default regex (TRE) does not let `$` match before a final newline, so `cat.test\n` cannot pass the grammar.

## Findings

- **[severity: fragile]** data-raw/temp_loggers_ubr.R:347 and 336-337: a backslash in the userinfo puts a catalogue file under "other host, not requested", and the run still writes `_complete`. WHATWG treats `\` as the end of the authority in an http(s) URL. Python and libcurl read it as part of the userinfo. Two branches reach this:
  - Round 7's userinfo grammar `[!-~]*@` admits `\`. libcurl cannot parse `https://cat.test\@other.test/dataset/d/resource/r3/download/c d.csv`. The fix reads it as userinfo `cat.test\` with host `other.test`, so the row counts as "plain" and is listed as another host's. A browser (Node's `URL`) reads host `cat.test`, path `/@other.test/.../c%20d.csv`. This contradicts the fix's own comment (lines 341-345), which says no browser could take such a URL for the catalogue's.
  - The parseable form `https://cat.test\@other.test/dataset/d/resource/r2/download/b.csv` goes through the libcurl branch. libcurl reads host `other.test` with user `cat.test\`, so the row is not on the host and not near it, and it is listed and skipped. A browser reads host `cat.test`, path `/@other.test/...`. So the readings differ, and the script decides from one of them instead of refusing.

  Measured end to end: a listing with `a.csv` on the host and both rows above finished with `FETCH done: 1 files` and `_complete` written. Both rows were printed as "other host, not requested". From then on `ubr_version()` refuses every later fetch. This is round 6's and round 7's harm, reached through the character a browser reads differently from libcurl and Python. A CKAN listing holding this form is unlikely. A fix in keeping with "a stop is preferred to normalising": stop on any listed URL that is not on the host and whose authority text (`[^/?#]*` after `://`) contains `\`, in both branches. Equivalently, leave `\` out of the userinfo class and add the same check to rows libcurl parses as another host. A percent-encoded `%5C` in the userinfo needs no change: all three parsers read it as userinfo.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:137: the row "which resources are on the host" says the rule for a URL libcurl cannot parse is "a refusal of every authority a browser or Python's `urlsplit` could read differently: whitespace, control characters". That is false for `\` in the userinfo (above), which a browser reads differently and which is not refused. The row's libcurl branch has the same gap. A URL that libcurl parses as another host while a browser reads it as the catalogue's is decided by libcurl's reading. It is not refused, but the header rule (line 128) and round 7's rationale both treat a browser's reading as one that could differ. The enumeration is the record that ends the loop, so it is wrong until the code is fixed, or until it states that only libcurl's reading counts for parseable URLs and names `\` as an accepted case.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

The other rows match the code as written: downloader, `request()`, robots.txt, package_show and the page, the page's links, the on-host request form, robots per resource, the redirect hop (its canonical form admits no `\` or userinfo, so libcurl and a browser agree there), the final 200, file names and `_complete`. The fullwidth host (`https://ｃａｔ.test/...`, which a browser maps to the catalogue by IDNA) diverges the same way. It is covered by the accepted tradeoff for non-ASCII off-host hosts, so it is not reported.

index, diff and changed files read from file
