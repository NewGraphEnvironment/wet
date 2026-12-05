# Code check, round 3: staged diff for #269 Phase 1 (`data-raw/temp_loggers_ubr.R`, its tests, plan bookkeeping), with round 2's fixes

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: read "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`", "A URL handed to a reader goes through R's 60 s connection timeout", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`read.delim()` quotes by default, so a `"` in a field silently swallows rows", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`curl`'s `timeout` handle option drops the fraction of a second", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "R's default curl user-agent fails on canada.ca, and the error names HTTP/2, not the agent"; the rest not read.
- `code-check-shell.md`: no heading read (the diff holds no shell); all headings not read.
- `code-check-spatial.md`: no heading read (no spatial code); all headings not read.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows and evidence blocks skipped; under "Rules that stand alone", "Percent-encode a URL at construction, not at consumption".

Probes ran on a copy of the script in the session scratchpad with a fake downloader, plus one libcurl probe against a throwaway `python3 -m http.server` on 127.0.0.1; no request went to any real host.

## Mechanism

Every guard is evaluated on the script's own text form of a thing, while the effect lands on another system's canonical form of the same thing, and the two forms are assumed to coincide:

- the URL string as listed or as sent in a Location header, against the path libcurl actually sends (it removes dot segments, `%2e%2e` included, and puts a `/` before a bare query) and the path the server resolves;
- R's string for a file name, against the file the cache filesystem resolves (APFS folds case and Unicode normalisation);
- the regex's parse of a URL into scheme, host and path, against what a URL means to the listing's producer (CKAN may list a root-relative or scheme-relative URL; a host may be written as an FQDN with a trailing dot).

Each earlier round fixed one axis where the two forms parted: case in file names (r1), the redirected URL (r2), scheme and default port (r2). The two lists that happen to agree are "the URLs robots.txt was checked against" and "the URLs libcurl requested", and "the names checked for a clash" and "the files on disk". Only an exact-string agreement is enforced; the canonicalisation on the far side is not reproduced.

| where | what is compared | covered? |
|---|---|---|
| request: robots.txt (`get(paste0(host, "/robots.txt"))`) | host per hop | covered (robots check on it is the accepted tradeoff) |
| request: `package_show` and the dataset page | robots on a constant path string; host per hop; final host | covered (the strings hold no dot segment) |
| request: each resource, first hop (`ubr_resource_check()`, line 232) | robots against `ubr_url_path()` of the listed string | **not covered**: dot segments, `%2e%2e` and a bare `?query` path are checked raw and requested normalised (finding 1) |
| request: each redirect hop (line 316) | robots against `ubr_url_path(to)` | **not covered**, same as above (finding 1); host check covered |
| request: final 200 (line 326) | host of curl's effective URL | covered (redundant now that curl follows nothing) |
| host: a resource's `on_host` (line 212) | `ubr_url_parts()` host, only for an absolute `http(s)://` URL | **not covered** for a root-relative or scheme-relative URL in `package_show` (the HTML reader resolves root-relative hrefs and refuses the rest; the JSON reader does neither) or a trailing-dot host: classed "other host" and skipped (finding 2). Anything with userinfo, a backslash or an encoded host parses to a host that differs, so it fails safe (not requested) |
| host: a redirect hop (line 313) | `ubr_url_host(to)` | covered; an unresolvable Location stops |
| name: clash and own-name check (lines 225-228) | `tolower()` | case covered; **Unicode normalisation not covered** (finding 3) |
| name: resume skip `file.exists(dest)` (line 304) | the filesystem's own identity | correct only as far as the clash check is; inherits finding 3 |
| name: `.partial-` cleanup against the leading-dot refusal | prefix | covered |
| `_complete`: off-host resource absent | intended | covered by design (listed in the kept listing) |
| `_complete`: same-host resource misclassed off-host | finding 2 | **not covered** |
| `_complete`: second of two names one file on disk | finding 3 | **not covered** |
| `_complete`: HTML fallback, a resource whose page link does not match `/resource/<id>/download/` in a double-quoted `href` | never enters the table, so neither fetched nor printed as listed | not covered, fallback path only (the API is used where robots allows it, and `dataset.html` is kept); no finding raised |
| `_complete`: truncated 200, transport error, Ctrl-C | curl raises, logged, stop | covered |

## Findings

- **[severity: fragile]** `data-raw/temp_loggers_ubr.R:232` and `:316` with `:87-97` — robots.txt is checked against the URL path as a string, but libcurl normalises the path before sending it. Measured with R curl on libcurl 8.14.1 against a local server: `/dataset/d/../../private/x.csv` and `/dataset/%2e%2e/private/y.csv` were each sent as `GET /private/...`. On the copy, with `Disallow: /private/`, `ubr_allowed()` returned TRUE for both raw paths, and a full `ubr_fetch()` over a listing holding `https://cat.test/dataset/d/../../private/x.csv` requested it, saved `x.csv` and wrote `_complete`. A Location header takes the same route through `ubr_url_path(to)`. A URL with a bare query and no path (`https://host?x=1`) gives the path `?x=1`, which no rule beginning with `/` matches, so `Disallow: /` allows it while curl sends `/?x=1`. This is round 2's finding one axis over: the robots check reads a different string from the one requested. Remove dot segments (RFC 3986 §5.2.4, after decoding `%2e`) and prefix `/` to a path that starts with `?` before the robots check, or refuse any listed or redirected URL whose path holds a `.`/`..` segment or `%2e`.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check-python.md "`urllib.parse` normalises differently on different routes"

- **[severity: fragile]** `data-raw/temp_loggers_ubr.R:182-190` with `:207-215` — the JSON reader takes each resource `url` as given, and `ubr_url_parts()` parses only an absolute `http(s)://` URL. A root-relative (`/dataset/d/resource/r2/download/b.csv`) or scheme-relative (`//host/...`) URL in `package_show`, or an FQDN with a trailing dot (`https://host./...`), gets host NA or a different host, is printed "other host, not requested", and is skipped. On the copy, a listing of one absolute and three such same-host resources fetched one file and wrote `_complete`. Round 1's fix for relative links went into the HTML reader (`ubr_resources_html()` resolves a root-relative href and refuses any other) and not the JSON reader beside it, so the two readers' contracts differ on the same input. Resolve a root-relative or scheme-relative URL against the catalogue in the JSON reader as the HTML reader does, and refuse any URL that is not absolute after that, so it is not filed as off-host.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/temp_loggers_ubr.R:225-228` with `:304` — the clash check folds case with `tolower()` but not Unicode normalisation, and APFS, where the cache sits on macOS, treats the NFC and NFD spellings of a name as one file. Measured on this Mac under `~/Library/Caches`: a file written as `café.csv` (NFC) answered `file.exists()` for `café.csv` (NFD), and `ubr_resource_check()` passed two resources `caf%C3%A9.csv` and `cafe%CC%81.csv`. The second would then find `file.exists(dest)` TRUE at line 304, go unrequested, and `_complete` would be written without it. Same mechanism as round 1's case finding; unlikely in this catalogue's file names, but it fails silently. Compare `tolower(utf8::utf8_normalize(x))` or, base only, refuse any non-ASCII file name before the check.
  - **Rule:** code-check.md "A proxy is not the property"

No contradiction found between the planning files and the code.

index, diff and changed files read from file
