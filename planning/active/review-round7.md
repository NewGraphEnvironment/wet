# Review round 7: data-raw/temp_loggers_ubr.R and its tests

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). The standalone, Security and Spreadsheets headings were not read (about 30).
- code-check-r.md: "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "R's default curl user-agent fails on canada.ca, and the error names HTTP/2, not the agent". The rest were not read (about 155 headings).
- code-check-shell.md: no heading read, because the diff has no shell (about 110 headings not read).
- code-check-spatial.md: no heading read, because the diff has no spatial code (about 120 headings not read).

The probes ran on a copy of the script in the session scratchpad. Each URL went through `curl::curl_parse_url()` (R curl 8.0.0, libcurl 8.14.1), `ubr_curl_parts()`, `ubr_on_host()`, `ubr_url_canon()` and `ubr_resource_table()`. The only network traffic was one request to a throwaway server on 127.0.0.1. `NOT_CRAN=true testthat::test_file()` on the test file gives 0 failed, 0 errors and 0 skipped.

### Round 6's fixes checked and found sound

- An on-host row cannot be requested at a host other than the one it was classed on. Classification reads libcurl's parse of the resolved URL. The request host comes from `ubr_url_canon()`, whose authority must match `[a-z0-9.-]+(:[1-9][0-9]*)?`, so libcurl's host and the canonical host are the same characters. The probes covered `:0443`, `:00000000443`, `:` with no port, `https:/`, `https:///`, `%61` and `%2e` in the host, userinfo, a backslash before `@`, a trailing dot and upper case. libcurl reads every one of them as the catalogue on the default port, and the canonical form refuses each one, so all of them stop.
- A port above 65535 (`https://cat.test:65979/x`) gets through the canonical regex, but libcurl fails to parse it, so the vague rule stops it. As a redirect, the same URL is refused as off-host.
- `ubr_curl_parts()` handles NA and `""` without error (NA host, so not on-host). `switch(NA, ...)` returns `""` and cannot be reached with a port present. A missing `curl_parse_url()` (an older curl) would be caught by the `tryCatch` and fail closed: every row would stop as vague, and robots.txt would stop as off-host.
- R's `curl_parse_url()` uses no scheme guessing, but libcurl's transfer does (`CURLU_GUESS_SCHEME`). This makes no difference here: a URL with no scheme fails the parse, and the vague rule stops it.
- IDN: libcurl parses a fullwidth host raw, with no ASCII conversion. Over plain http, a request to such a host still reached the local server, because the system resolver maps the name. Off-host rows are never requested, though. Over https the certificate name check would fail, and an http listing on the catalogue's host is sent as https in canonical form. So this is the accepted IDN tradeoff and not a finding.
- A legitimate CKAN listing still stops on a `mailto:`, `doi:`, `urn:`, `file:` or scheme-less link resource. This is the documented vague rule, and nothing has been requested by then except robots.txt and the listing.

## Findings

- **[severity: fragile]** data-raw/temp_loggers_ubr.R:340-341: the vague rule decides "plainly names another host" from the script's own lenient reading. That is the very form the enumeration's rule says is never used to decide. `ubr_url_parts()` takes the authority as `[^/?#]+`, so whitespace and control characters stay in the "host". In these measured cases libcurl cannot parse the URL, the lenient host is not `cat.test`, and the row is classed `on_host = FALSE`, printed as "other host, not requested", and skipped:
  - `https://cat.te\tst/d/resource/r/download/x.csv`
  - `https://cat.test\t/d/.../y.csv`
  - `https://cat.test /d/z.csv`
  - `https://cat.test\n/d/w.csv`

  But Python's `urlsplit` (3.9.5+, the language CKAN runs on) and WHATWG browsers delete tab, CR and LF anywhere in a URL (code-check-python.md, "`urllib.parse` normalises differently on different routes"). Both read the first and last of those URLs as the catalogue's file. If any other on-host resource exists, `_complete` is then written without that file, and `ubr_version()` refuses every later fetch. That is round 6's harm, reached through the branch round 6 added. It needs a listing URL with whitespace inside its authority, which is unlikely; CKAN's `remove_whitespace` trims only the ends. One fix in keeping with "a stop is preferred to normalising": count a URL that libcurl cannot parse as plainly another host only when its lenient host matches the same strict grammar the canonical form uses (`^[a-z0-9-]+([.][a-z0-9-]+)*(:[0-9]+)?$`). Otherwise it stops. `https://www2.example.test/assets/Upper Bulkley Report.pdf` (a space in the path only) would still be listed.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:128, 137: the enumeration says every host decision follows one rule, "decide with the other system's own reading (libcurl's parser for hosts) or refuse every form where the two readings could differ". Its row "which resources are on the host" lists "a URL libcurl cannot parse stops unless it plainly names another host" as part of that rule. The code at temp_loggers_ubr.R:340-341 does neither of the two. When libcurl has no reading, it decides by the script's lenient regex (`ubr_url_parts()`, then stripping the port) and does not refuse. That makes it a third behaviour, and the header claims there is none. The enumeration is the record that ends the loop, so the row needs to say which form decides "plainly" (and the header rule needs to admit it), or the code needs the fix above so that the row becomes true as written.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

The other rows match the code as written: downloader, `request()`, robots.txt, package_show and the page, the page's links, the on-host request form, robots per resource, the redirect hop, the final 200, file names and `_complete`.

index, diff and changed files read from file
