# DFO Pacific Region's Upper Bulkley River water temperature loggers: fetch the
# catalogue's files once, by hand, then pin them from wet's cache (#251, #215)
#
# Usage, from the package root:
#   Rscript data-raw/temp_loggers_ubr.R fetch    # a person, from their own shell
#   Rscript data-raw/temp_loggers_ubr.R          # the pin, from the cache only
#
# The program's monitoring data are published on the Skeena Salmon Data
# Catalogue (a CKAN site) as `upper-bulkley-water-temperature-monitoring-data`,
# under the Open Data Commons PDDL. The catalogue's robots.txt allows every
# agent but refuses AI agents by name, so the owner decided (#235) that a
# person runs the fetch once, the files are pinned with fetch = FALSE and
# backed up privately, and agent sessions read only the cached copy.
#
# Mode `fetch` is the only code in wet that requests the catalogue, and its one
# requesting function, ubr_request(), refuses when CLAUDECODE or AI_AGENT is
# set (as the script does before it touches the cache). It needs base R, curl
# and jsonlite, and loads no package source. In order:
#   1. The version is the UTC date the fetch began (yyyymmdd): an unfinished
#      fetch's directory (no _complete in it) when one exists, so a run cut
#      short resumes under its first date; else today. A finished fetch of any
#      date stops the run: the files are fetched once.
#   2. robots.txt is read and kept, again on every run. Each path is requested only where the
#      group that applies to user agent `wet` (that group when the file names
#      it, else `*`) allows it, and requests wait the file's Crawl-delay when
#      it is longer than 10 s.
#   3. The listing: CKAN's package_show (kept as package_show.json) where
#      robots allows it, else the dataset's page (kept as dataset.html, its
#      resource links read from it); where neither is allowed, the run stops
#      having requested only robots.txt.
#   4. Before any download: the resource table, a resource on another host
#      listed and not requested, and a stop when two resources would land under
#      one file name or a resource's path is disallowed.
#   5. Each resource is downloaded once into
#      <cache>/temp_loggers/ubr/<version>/ through a partial file moved into
#      place; a file already there is not requested again. Redirects are
#      followed one hop at a time (at most 5), each held to the catalogue's
#      host and to robots.txt before it is requested; any other status but
#      200 stops the run. A resource is on the catalogue's host by host alone,
#      and one listed there over http is requested over https.
#   6. Every request is logged (UTC time, URL, the URL the downloader reports,
#      status, a redirect's Location, bytes, md5) to <WET_DATA_ROOT>/logs/269/ubr_fetch.tsv and to fetch_log.tsv
#      beside the files; _complete is written last.
# The first line printed is `FETCH run: <n> resources listed`, the last
# `FETCH done: <n> files in <dir>`.
#
# With no argument the script pins from the cache and requests nothing from the
# catalogue (it reads the ECCC water temperature archive's station list from its
# public bucket, as the Nechako pin does). In order:
#   1. Every file the fetch logged with status 200 is held to its logged bytes
#      and md5.
#   2. The clock table, ubr_<version>_clock.csv (decision 12 of #269, as
#      corrected in the build): each current raw export (the raw zip's site
#      folders, not "Older Versions") gets a clock from its own stamps first
#      (skipped and repeated hours at the clock changes mean Pacific local time;
#      a change spanned with neither, the fixed offset it states), from its
#      stated zone second, and from readings equal to an overlapping settled
#      file's third; each reading of the aggregated hourly file then takes the
#      clock of the raw file that covers its stamp (where covering files' clocks
#      disagree, of the one holding its value), and runs of one clock become rows.
#      A reading with no settled clock is in no row, and wet drops it.
#   3. The manifest ubr_<version>.csv (every file fetch = FALSE, its URL as
#      fetched; the raw members the clock was read from; the by-site hourly
#      files scripts/temp_loggers.R compares with the aggregated one) and the registry
#      ubr_<version>_sites.csv (the Nechako registry's columns; clock_offset 0,
#      since the clock table puts readings in UTC), refusing an id shaped like a
#      HYDAT number or held by the ECCC archive.
#   4. With WET_BACKUP=1, the files are backed up to
#      s3://fresh-bc/temp_loggers/ubr/<version>/, each object held to its size
#      and md5.
# The first line printed is `PIN run: <n> files of <version> held to the fetch
# log`. When this file is sys.source()d (tests/testthat/test-temp_loggers_ubr.R),
# only the functions are defined.

ubr_host <- "https://data.skeenasalmon.info"
ubr_dataset <- "upper-bulkley-water-temperature-monitoring-data"
ubr_delay <- 10
ubr_agent <- "wet"
ubr_series <- "ubr"
ubr_log_cols <- c("time_utc", "url", "effective_url", "status", "location", "bytes", "md5")
ubr_max_hops <- 5
# files the fetch itself writes beside the resources
ubr_own_files <- c("robots.txt", "package_show.json", "dataset.html", "fetch_log.tsv", "_complete")

ubr_cache_root <- function() file.path(tools::R_user_dir("wet", "cache"), "temp_loggers", ubr_series)

ubr_agent_refuse <- function() {
  agent <- c(CLAUDECODE = Sys.getenv("CLAUDECODE"), AI_AGENT = Sys.getenv("AI_AGENT"))
  if (any(nzchar(agent))) {
    stop("the fetch refuses to run under an AI agent (set: ", paste(names(agent)[nzchar(agent)], collapse = ", "),
         "): the catalogue refuses AI agents, so a person runs `Rscript data-raw/temp_loggers_ubr.R fetch` ",
         "from their own shell", call. = FALSE)
  }
  invisible(TRUE)
}

# The one function that sends a request. A downloader takes (url, dest), writes
# the body to dest and returns list(status, url, location): the URL it fetched
# and a redirect's Location header. It follows no redirect itself, so the
# fetch can hold each hop to the catalogue's host and to robots.txt.
ubr_request <- function(url, dest) {
  ubr_agent_refuse()
  h <- curl::new_handle(useragent = ubr_agent, followlocation = FALSE)
  r <- curl::curl_fetch_disk(url, dest, handle = h)
  loc <- curl::parse_headers_list(r$headers)$location
  list(status = r$status_code, url = r$url, location = if (is.null(loc)) NA_character_ else loc)
}

# A URL's scheme, host (lower case, userinfo, a trailing dot and its scheme's
# default port dropped) and path with its query; NA parts where it is not an
# absolute http(s) URL. Lenient, for deciding which host a URL names; what is
# sent is ubr_url_canon()'s form.
ubr_url_parts <- function(u) {
  m <- regmatches(u, regexec("^([A-Za-z]+)://([^/?#]+)([^#]*)", u))
  part <- function(i) vapply(m, function(x) if (length(x) == 4L) x[i] else NA_character_, "")
  scheme <- tolower(part(2))
  # userinfo and a trailing dot are not part of the host a request reaches
  host <- sub("[.](:[0-9]*)?$", "\\1", sub("^.*@", "", tolower(part(3))))
  host <- ifelse(scheme == "https", sub(":443$", "", host), ifelse(scheme == "http", sub(":80$", "", host), host))
  path <- part(4)
  path[!is.na(path) & !nzchar(path)] <- "/"
  ok <- scheme %in% c("http", "https")
  list(scheme = ifelse(ok, scheme, NA), host = ifelse(ok, host, NA), path = ifelse(ok, path, NA))
}

# Which host a URL reaches, as libcurl reads it (curl::curl_parse_url() parses
# and sends nothing): scheme, host (lower case, a trailing dot dropped) and
# whether the port is the scheme's default. NA host where libcurl cannot parse
# it. Every decision on which host a URL reaches is made on this, so what is
# decided is what libcurl would do.
ubr_curl_parts <- function(u) {
  p <- lapply(u, function(x) tryCatch(curl::curl_parse_url(x), error = function(e) NULL))
  scheme <- vapply(p, function(r) if (is.null(r$scheme)) NA_character_ else tolower(r$scheme), "")
  host <- vapply(p, function(r) {
    # a host outside ASCII is no host here: tolower() maps two non-ASCII letters to ASCII ones
    if (is.null(r$host) || grepl("[^!-~]", r$host, useBytes = TRUE)) NA_character_ else sub("[.]$", "", tolower(r$host))
  }, "")
  default <- vapply(seq_along(p), function(i) {
    r <- p[[i]]
    if (is.null(r$port)) return(TRUE)
    identical(as.character(r$port), switch(scheme[i], https = "443", http = "80", ""))
  }, NA)
  list(scheme = scheme, host = host, default_port = default)
}

# Whether a URL reaches the catalogue: its host, over http(s), on the default port.
ubr_on_host <- function(u, host = ubr_host) {
  p <- ubr_curl_parts(u)
  !is.na(p$host) & p$host == ubr_curl_parts(host)$host & p$scheme %in% c("http", "https") & p$default_port
}

ubr_url_path <- function(u) ubr_url_parts(u)$path

# A `%XX` that encodes an unreserved character (RFC 3986: A-Z a-z 0-9 - . _ ~).
ubr_pct_unreserved <- "%(2[DEde]|3[0-9]|4[1-9A-Fa-f]|5[0-9Aa]|5[Ff]|6[1-9A-Fa-f]|7[0-9Aa]|7[Ee])"

ubr_pct_upper <- function(x) gsub("(%[0-9A-Fa-f]{2})", "\\U\\1", x, perl = TRUE)

# A robots.txt rule's path in the form URLs are compared in (RFC 9309, 2.2.2):
# a `%XX` of an unreserved character decoded, other hex upper-cased, a bare `%`
# read as `%25`, and each byte outside printable ASCII, or a space,
# percent-encoded. `*` and `$` keep
# their meaning.
ubr_robots_path <- function(x) {
  vapply(x, function(p) {
    # one pass, left to right: a decoded octet is not read again, and a `%` not
    # followed by two hex digits is a literal `%`
    m <- gregexpr("%[0-9A-Fa-f]{2}|%", p)
    regmatches(p, m) <- lapply(regmatches(p, m), function(t) {
      vapply(t, function(k) {
        if (k == "%") return("%25")
        if (grepl(paste0("^", ubr_pct_unreserved, "$"), k, perl = TRUE)) {
          return(rawToChar(as.raw(strtoi(substring(k, 2), 16L))))
        }
        toupper(k)
      }, "", USE.NAMES = FALSE)
    })
    b <- charToRaw(p)
    odd <- as.integer(b) > 0x7e | as.integer(b) <= 0x20
    out <- ifelse(odd, sprintf("%%%02X", as.integer(b)), vapply(b, function(z) rawToChar(z), ""))
    ubr_pct_upper(paste(out, collapse = ""))
  }, "", USE.NAMES = FALSE)
}

# The one form of a URL the fetch checks and requests: absolute http(s), scheme
# and host in lower case, the default port dropped, the fragment dropped, `/`
# before a path that is only a query; a scheme-relative or root-relative URL is
# resolved against `base`. NA where it is anything else, or where libcurl or
# the server would read it as another path or host than the text says: a dot
# segment (`.`, `..`, `%2e`), an encoded slash or backslash, a backslash,
# userinfo, a host with a trailing dot or characters outside [a-z0-9.-], an
# empty or zero-padded port; and,
# so the form is the one libcurl sends and the one robots.txt is compared in
# (RFC 9309, 2.2.2), any path or query character outside RFC 3986's unreserved,
# reserved and `%XX` (non-ASCII, a space, `"<>\^`{|}`), or a `%XX` that encodes
# an unreserved character, which a server decodes into another path. Hex
# digits are upper-cased. Robots and host checks read this form, and request()
# refuses any other, so what is checked is what is sent.
ubr_url_canon <- function(u, base = ubr_host) {
  b <- ubr_url_parts(base)
  vapply(u, function(x) {
    if (is.na(x) || !nzchar(x)) return(NA_character_)
    # tested as written: tolower() maps two non-ASCII letters to ASCII ones
    if (grepl("[^!-~]", x, useBytes = TRUE)) return(NA_character_)
    if (startsWith(x, "//")) {
      x <- paste0(b$scheme, ":", x)
    } else if (startsWith(x, "/")) {
      x <- paste0(b$scheme, "://", b$host, x)
    }
    m <- regmatches(x, regexec("^([A-Za-z]+)://([^/?#]*)([^#]*)(#.*)?$", x))[[1]]
    if (length(m) != 5L) return(NA_character_)
    scheme <- tolower(m[2])
    auth <- tolower(m[3])
    path <- m[4]
    if (!scheme %in% c("http", "https")) return(NA_character_)
    if (!grepl("^[a-z0-9-]+([.][a-z0-9-]+)*(:[1-9][0-9]*)?$", auth)) return(NA_character_)
    auth <- sub(if (scheme == "https") ":443$" else ":80$", "", auth)
    if (!nzchar(path) || startsWith(path, "?")) path <- paste0("/", path)
    if (!grepl("^([A-Za-z0-9._~!$&'()*+,;=:@/?-]|%[0-9A-Fa-f]{2})*$", path, useBytes = TRUE) ||
          grepl(ubr_pct_unreserved, path, perl = TRUE)) {
      return(NA_character_)
    }
    path <- ubr_pct_upper(path)
    p <- sub("[?].*$", "", path)
    if (grepl("%2F|%5C", p) || grepl("(^|/)[.][.]?(/|$)", p)) return(NA_character_)
    paste0(scheme, "://", auth, path)
  }, "", USE.NAMES = FALSE)
}

# A redirect's Location against the URL that answered it, in the canonical form.
ubr_location <- function(loc, from) {
  if (is.na(loc) || !nzchar(loc)) return(NA_character_)
  ubr_url_canon(loc, from)
}

# robots.txt: the group for `agent` when one names it, else `*`; its rules and
# Crawl-delay. A group is one or more User-agent lines and the lines after them.
ubr_robots <- function(lines, agent = ubr_agent) {
  if (length(lines)) {  # a byte-order mark, as bytes or as a marked character
    lines[1] <- sub("^\xef\xbb\xbf", "", lines[1], useBytes = TRUE)
    lines[1] <- sub("^\ufeff", "", lines[1])
  }
  lines <- sub("#.*$", "", lines)
  lines <- trimws(lines)
  lines <- lines[nzchar(lines)]
  key <- tolower(trimws(sub(":.*$", "", lines)))
  val <- trimws(sub("^[^:]*:", "", lines))
  groups <- list()
  cur <- NULL
  prev_agent <- FALSE
  for (i in seq_along(lines)) {
    if (key[i] == "user-agent") {
      if (!prev_agent) {
        cur <- length(groups) + 1L
        groups[[cur]] <- list(agents = character(), rules = data.frame(allow = logical(), path = character()),
                              delay = NA_real_)
      }
      groups[[cur]]$agents <- c(groups[[cur]]$agents, tolower(val[i]))
      prev_agent <- TRUE
    } else {
      prev_agent <- FALSE
      if (is.null(cur)) next
      if (key[i] %in% c("allow", "disallow")) {
        groups[[cur]]$rules <- rbind(groups[[cur]]$rules, data.frame(allow = key[i] == "allow", path = val[i]))
      } else if (key[i] == "crawl-delay") {
        groups[[cur]]$delay <- suppressWarnings(as.numeric(val[i]))
      }
    }
  }
  pick <- function(a) Filter(function(g) a %in% g$agents, groups)
  g <- pick(tolower(agent))
  if (!length(g)) g <- pick("*")
  if (!length(g)) return(list(rules = data.frame(allow = logical(), path = character()), delay = NA_real_))
  list(rules = do.call(rbind, lapply(g, `[[`, "rules")),
       delay = suppressWarnings(max(vapply(g, `[[`, 0, "delay"), na.rm = TRUE)))
}

# Whether robots allows `path` (a canonical URL's path and query): each rule's
# path is brought into the same form first. The longest matching rule wins, Allow on a tie;
# no matching rule allows. `*` matches any run of characters and a final `$`
# anchors the end; an empty Disallow allows everything.
ubr_allowed <- function(robots, path) {
  r <- robots$rules
  r <- r[nzchar(r$path), , drop = FALSE]
  if (!nrow(r)) return(TRUE)
  r$path <- ubr_robots_path(r$path)
  rx <- vapply(r$path, function(p) {
    end <- endsWith(p, "$")
    if (end) p <- substr(p, 1, nchar(p) - 1)
    parts <- strsplit(p, "*", fixed = TRUE)[[1]]
    parts <- gsub("([][{}()+?.\\\\^$|])", "\\\\\\1", parts)
    body <- paste(parts, collapse = ".*")
    if (endsWith(p, "*")) body <- paste0(body, ".*")
    paste0("^", body, if (end) "$" else "")
  }, "")
  hit <- vapply(rx, function(x) grepl(x, path, perl = TRUE), NA)
  if (!any(hit)) return(TRUE)
  len <- nchar(r$path)[hit]
  allow <- r$allow[hit]
  best <- len == max(len)
  any(allow[best])
}

# The resources a listing names: name, url, id, file (the URL path's last part,
# decoded) and whether the URL is on the catalogue's host.
ubr_resources_json <- function(path) {
  x <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  if (!isTRUE(x$success)) stop("package_show did not succeed: ", path, call. = FALSE)
  res <- x$result$resources
  if (!length(res)) stop("package_show lists no resources", call. = FALSE)
  str <- function(v) if (is.null(v)) NA_character_ else as.character(v)
  data.frame(name = vapply(res, function(r) str(r$name), ""), url = vapply(res, function(r) str(r$url), ""),
             id = vapply(res, function(r) str(r$id), ""))
}

# An attribute's HTML character references decoded in one pass, left to right
# (a decoded `&` starts no new reference): the five XML names and numeric
# references to printable ASCII; any other reference stops the run.
ubr_html_unescape <- function(x) {
  named <- c(amp = "&", quot = "\"", apos = "'", lt = "<", gt = ">")
  rx <- "&(#[0-9]+|#[xX][0-9A-Fa-f]+|[A-Za-z][A-Za-z0-9]*);"
  m <- gregexpr(rx, x, perl = TRUE)
  regmatches(x, m) <- lapply(regmatches(x, m), function(t) {
    vapply(t, function(k) {
      name <- substr(k, 2, nchar(k) - 1)
      if (name %in% names(named)) return(named[[name]])
      code <- if (grepl("^#[xX]", name)) strtoi(substring(name, 3), 16L) else
        if (startsWith(name, "#")) strtoi(substring(name, 2), 10L) else NA_integer_
      if (is.na(code) || code < 32L || code > 126L) {
        stop("an HTML character reference the script does not read: ", k, call. = FALSE)
      }
      intToUtf8(code)
    }, "", USE.NAMES = FALSE)
  })
  x
}

ubr_resources_html <- function(path) {
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  href <- regmatches(html, gregexpr("href=\"[^\"]*/resource/[^\"/]+/download/[^\"]*\"", html))[[1]]
  href <- unique(ubr_html_unescape(sub("\"$", "", sub("^href=\"", "", href))))
  if (!length(href)) stop("the dataset page links no resource downloads", call. = FALSE)
  data.frame(name = curl::curl_unescape(basename(sub("[?#].*$", "", href))), url = href,
             id = sub("^.*/resource/([^/]+)/download/.*$", "\\1", href))
}

# The resource table, after resolving a root- or scheme-relative URL. A row is
# on the catalogue's host when libcurl would reach it there (ubr_on_host()),
# and is then requested in ubr_url_canon()'s form, over https as the catalogue
# serves itself; another host's when its whole authority is a plain host name
# other than the catalogue's (letters, digits, dots and hyphens, an optional
# port: no userinfo, backslash, percent, space or non-ASCII, on which libcurl,
# a browser and Python's urlsplit can disagree), and is then listed as listed
# and never requested. Any other row stops the run: the catalogue's host name
# on another port or scheme, an on-host URL the canonical form refuses, and
# any authority readers could disagree on. `listed` keeps the URL as listed.
ubr_resource_table <- function(res, host = ubr_host) {
  if (anyNA(res$url) || !all(nzchar(res$url))) stop("a listed resource has no URL", call. = FALSE)
  res$listed <- res$url
  b <- ubr_url_parts(host)
  resolved <- ifelse(startsWith(res$url, "//"), paste0(b$scheme, ":", res$url),
                     ifelse(startsWith(res$url, "/"), paste0(b$scheme, "://", b$host, res$url), res$url))
  res$on_host <- ubr_on_host(resolved, host)
  auth <- regmatches(resolved, regexec("^[A-Za-z][A-Za-z0-9+.-]*://([^/?#]*)", resolved))
  auth <- vapply(auth, function(m) if (length(m) == 2L) m[2] else NA_character_, "")
  # tested as written, before folding case: tolower() maps two non-ASCII letters to ASCII ones
  other <- !is.na(auth) & grepl("^[A-Za-z0-9-]+([.][A-Za-z0-9-]+)*[.]?(:[0-9]+)?$", auth, useBytes = TRUE) &
    sub("[.]?(:[0-9]+)?$", "", tolower(auth)) != b$host
  canon <- ubr_url_canon(res$url, host)
  odd <- res$url[!(other | res$on_host) | (other & res$on_host) | (res$on_host & is.na(canon))]
  if (length(odd)) stop("resource URLs the script does not accept: ", paste(odd, collapse = ", "), call. = FALSE)
  parts <- ubr_url_parts(canon)
  res$url[res$on_host] <- paste0(b$scheme, "://", parts$host[res$on_host], parts$path[res$on_host])
  res$file <- curl::curl_unescape(basename(sub("[?#].*$", "", res$url)))
  res
}

# Stops before any download: a clash of file names among the resources fetched,
# a name the fetch writes itself or that is not a plain file name, and a path
# robots does not allow. A name must be printable ASCII and is compared case-
# folded: the cache may sit on a filesystem that folds case and Unicode
# normalisation (macOS by default), where Data.csv and data.csv, or the NFC and
# NFD spellings of an accented name, are one file; on ASCII names, folding
# case is all that filesystem does.
ubr_resource_check <- function(res, robots) {
  get <- res[res$on_host, , drop = FALSE]
  folded <- tolower(get$file)
  bad <- get$file[!grepl("^[ -~]+$", get$file, useBytes = TRUE) | grepl("[/\\\\]", get$file) |
                    startsWith(get$file, ".") | folded %in% tolower(ubr_own_files)]
  if (length(bad)) stop("resources with no usable file name: ", paste(unique(bad), collapse = ", "), call. = FALSE)
  dup <- unique(get$file[folded %in% folded[duplicated(folded)]])
  if (length(dup)) {
    stop("two resources would land under one file name: ", paste(dup, collapse = ", "), call. = FALSE)
  }
  no <- get$url[!vapply(ubr_url_path(get$url), function(p) ubr_allowed(robots, p), NA)]
  if (length(no)) stop("robots.txt does not allow: ", paste(no, collapse = ", "), call. = FALSE)
  invisible(get)
}

ubr_log_append <- function(row, paths) {
  for (p in paths) {
    dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
    new <- !file.exists(p)
    utils::write.table(row[ubr_log_cols], p, sep = "\t", quote = FALSE, row.names = FALSE, col.names = new,
                       append = !new, na = "")
  }
}

# The version: an unfinished fetch's directory, else `today`; a finished one stops.
ubr_version <- function(root, today) {
  d <- if (dir.exists(root)) list.files(root, pattern = "^[0-9]{8}$") else character()
  done <- d[file.exists(file.path(root, d, "_complete"))]
  if (length(done)) {
    stop("the catalogue was fetched already (", paste(done, collapse = ", "), " in ", root,
         "): the files are fetched once", call. = FALSE)
  }
  if (length(d) > 1L) stop("more than one unfinished fetch in ", root, ": ", paste(d, collapse = ", "), call. = FALSE)
  if (length(d) == 1L) d else today
}

ubr_fetch <- function(root = ubr_cache_root(), log_path, download = ubr_request,
                      today = format(Sys.time(), "%Y%m%d", tz = "UTC"), sleep = Sys.sleep, host = ubr_host) {
  version <- ubr_version(root, today)
  dir <- file.path(root, version)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  unlink(list.files(dir, pattern = "^[.]partial-", full.names = TRUE, all.files = TRUE))
  # robots.txt is read again on every run, a resume included (RFC 9309 asks a
  # copy be used no longer than 24 h); each copy's md5 is in the log
  unlink(file.path(dir, "robots.txt"))
  logs <- c(log_path, file.path(dir, "fetch_log.tsv"))
  delay <- ubr_delay
  last <- NULL
  robots <- NULL  # set once robots.txt is read; robots.txt itself is always requested
  stamp <- function(t) format(t, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  # One request: wait, download, log (a failure in transit too), and return the
  # downloader's answer with the partial file's path.
  request <- function(url) {
    if (!identical(ubr_url_canon(url, host), url)) stop("not in the form the fetch checks: ", url, call. = FALSE)
    if (!is.null(last)) {
      wait <- delay - as.numeric(difftime(Sys.time(), last, units = "secs"))
      if (wait > 0) sleep(wait)
    }
    partial <- tempfile(".partial-", tmpdir = dir)
    failed <- NULL
    r <- tryCatch(download(url, partial), error = function(e) {
      failed <<- conditionMessage(e)
      NULL
    }, interrupt = function(e) {
      failed <<- "interrupted"
      NULL
    })
    last <<- Sys.time()
    ok <- file.exists(partial)
    ubr_log_append(data.frame(time_utc = stamp(last), url = url,
                              effective_url = if (is.null(r$url)) NA_character_ else r$url,
                              status = if (is.null(r$status)) NA_integer_ else r$status,
                              location = if (is.null(r$location)) NA_character_ else r$location,
                              bytes = if (ok) file.size(partial) else NA,
                              md5 = if (ok) unname(tools::md5sum(partial)) else NA), logs)
    if (!is.null(failed)) {  # logged, then raised outside the handler
      unlink(partial)
      stop("the request for ", url, " failed: ", failed, call. = FALSE)
    }
    r$partial <- partial
    r
  }
  # A file: each redirect hop held to the catalogue's host and to robots.txt
  # before it is requested, at most ubr_max_hops of them.
  get <- function(url, file) {
    dest <- file.path(dir, file)
    if (file.exists(dest)) return(dest)
    hop <- url
    for (n in 0:ubr_max_hops) {
      r <- request(hop)
      status <- as.integer(r$status)
      if (isTRUE(status %in% c(301L, 302L, 303L, 307L, 308L))) {
        unlink(r$partial)
        to <- ubr_location(if (is.null(r$location)) NA_character_ else r$location, hop)
        if (is.na(to)) stop(hop, " redirected to a location the script does not resolve: ", r$location, call. = FALSE)
        if (!ubr_on_host(to, host)) {
          stop(url, " was redirected off the catalogue's host, to ", to, call. = FALSE)
        }
        if (!is.null(robots) && !ubr_allowed(robots, ubr_url_path(to))) {
          stop(url, " was redirected to a path robots.txt does not allow: ", to, call. = FALSE)
        }
        hop <- to
        next
      }
      if (!identical(status, 200L)) {
        unlink(r$partial)
        stop("HTTP ", r$status, " for ", hop, call. = FALSE)
      }
      if (is.null(r$url) || !ubr_on_host(r$url, host)) {
        unlink(r$partial)
        stop(url, " was redirected off the catalogue's host, to ", r$url, call. = FALSE)
      }
      if (!file.rename(r$partial, dest)) stop("could not move ", file, " into ", dir, call. = FALSE)
      return(dest)
    }
    stop(url, " redirected more than ", ubr_max_hops, " times", call. = FALSE)
  }

  robots <- ubr_robots(readLines(get(paste0(host, "/robots.txt"), "robots.txt"), warn = FALSE))
  if (is.finite(robots$delay) && robots$delay > delay) delay <- robots$delay

  api <- paste0("/api/3/action/package_show?id=", ubr_dataset)
  page <- paste0("/dataset/", ubr_dataset)
  res <- if (ubr_allowed(robots, api)) {
    ubr_resources_json(get(paste0(host, api), "package_show.json"))
  } else if (ubr_allowed(robots, page)) {
    ubr_resources_html(get(paste0(host, page), "dataset.html"))
  } else {
    stop("robots.txt allows neither ", api, " nor ", page, ": only robots.txt was requested", call. = FALSE)
  }
  res <- ubr_resource_table(res, host)
  fetch <- ubr_resource_check(res, robots)
  if (!nrow(fetch)) stop("the listing names no resource on the catalogue's host: nothing to fetch", call. = FALSE)
  message("FETCH run: ", nrow(res), " resources listed")
  for (i in seq_len(nrow(res))) {
    message(sprintf("  %s  %s  %s", if (res$on_host[i]) "fetch" else "other host, not requested", res$file[i],
                    res$listed[i]))
  }
  for (i in seq_len(nrow(fetch))) get(fetch$url[i], fetch$file[i])
  writeLines(format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), file.path(dir, "_complete"))
  message("FETCH done: ", nrow(fetch), " files in ", dir)
  invisible(dir)
}

# The finished fetch the pin reads, or a stop saying to run the fetch first.
ubr_fetched <- function(root = ubr_cache_root()) {
  d <- if (dir.exists(root)) list.files(root, pattern = "^[0-9]{8}$") else character()
  d <- d[file.exists(file.path(root, d, "_complete"))]
  if (!length(d)) {
    stop("no finished fetch in ", root, ": run `Rscript data-raw/temp_loggers_ubr.R fetch` first, from your own ",
         "shell", call. = FALSE)
  }
  if (length(d) > 1L) stop("more than one finished fetch in ", root, ": ", paste(d, collapse = ", "), call. = FALSE)
  file.path(root, d)
}

# ---- the pin: the holder's raw files and the clock table ------------------------------------
#
# The pin reads the cache only. The series is read from the holder's aggregated hourly file,
# whose stamps keep each raw file's wall clock as written; the raw files (the zip of the
# programme's original logger exports) say which clock each run of stamps is on: decision 12 of
# issue 269 and its correction, findings in research/station_water_temperature.md.

# Files of the raw zip the clock is built from: the current exports of each site folder
# ("<Key>-<alias>/"), not the holder's "Older Versions", the operating system's own files,
# Excel lock files, or anything but CSV and XLSX.
ubr_raw_members <- function(names) {
  keep <- grepl("[.](csv|xlsx)$", names, ignore.case = TRUE) &
    !grepl("(^|/)(__MACOSX|Older Versions)(/|$)", names) & !grepl("(^|/)[~.][^/]*$", names)
  names[keep]
}

ubr_num <- function(v) suppressWarnings(as.numeric(v))

# Stamps written as text, in the file's dominant format (the one that parses the most of them);
# rows a spreadsheet turned into dates with day and month swapped (days 1 to 12: YYYY-DD-MM H:MM)
# are read back; rows in any other format are NA. NA throughout when no format reads half.
ubr_text_time <- function(s) {
  # %p reads AM and PM by the locale's names: the C locale's, whatever the session's
  old <- Sys.getlocale("LC_TIME")
  on.exit(Sys.setlocale("LC_TIME", old), add = TRUE)
  Sys.setlocale("LC_TIME", "C")
  s <- gsub("[\u00a0[:space:]]+", " ", trimws(s))
  s <- sub("([0-9])(AM|PM)$", "\\1 \\2", s)
  fm <- c("%y-%m-%d %I:%M:%S %p", "%y-%m-%d %H:%M:%S", "%m/%d/%y %I:%M:%S %p", "%m/%d/%y %H:%M:%S",
          "%d-%m-%Y %H:%M", "%Y-%m-%d %H:%M:%S", "%Y-%m-%d %H:%M", "%m/%d/%Y %H:%M", "%m-%d-%Y %H:%M:%S")
  filled <- !is.na(s) & nzchar(s)
  tt <- lapply(fm, function(f) as.POSIXct(s, format = f, tz = "UTC"))
  n <- vapply(tt, function(t) sum(!is.na(t[filled])), 0)
  if (!sum(filled) || max(n) < 0.5 * sum(filled)) return(as.POSIXct(rep(NA_real_, length(s)), tz = "UTC"))
  out <- tt[[which.max(n)]]
  sw <- is.na(out) & filled & grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{1,2}:[0-9]{2}$", s)
  out[sw] <- as.POSIXct(s[sw], format = "%Y-%d-%m %H:%M", tz = "UTC")
  out
}

ubr_serial_time <- function(v) as.POSIXct(round(ubr_num(v) * 86400), origin = "1899-12-30", tz = "UTC")

# The zone a file states, from its header text: list(kind, clock), kind "gmt" (HOBOware's
# "Date Time, GMT-07:00": the offset when the file was exported, not necessarily the clock),
# "pst" (HOBOconnect's "(PST)"), "local" (HOBOconnect's "(PST/PDT)" or "(PDT)"), "wsc" (a Water
# Survey export: Pacific standard time) or "none"; clock the offset it names ("-7"), "local" or NA.
ubr_zone <- function(txt, wsc = FALSE) {
  txt <- paste(txt[!is.na(txt)], collapse = " ")
  g <- regmatches(txt, regexpr("GMT[-+][0-9]{2}:[0-9]{2}", txt))
  if (length(g)) return(list(kind = "gmt", clock = as.character(as.integer(substr(g, 4, 6)))))
  if (grepl("\\((PST/PDT|PDT)\\)", txt)) return(list(kind = "local", clock = "local"))
  if (grepl("\\(PST\\)", txt)) return(list(kind = "pst", clock = "-8"))
  if (wsc) return(list(kind = "wsc", clock = "-8"))
  list(kind = "none", clock = NA_character_)
}

# One raw file: list(file, site, kind, stated, time, t), `time` every parsed stamp as written (UTC
# digits), `t` its reading (NA kept, since the clock is read from the stamps). The header row is
# the first with a cell starting "Date"; a Water Survey export (08EE or WSC in its first rows or
# sheet name) may have none, its stamps then in the first column. Stops on a file with neither.
ubr_raw_read <- function(path, member = basename(path)) {
  if (grepl("[.]csv$", path, ignore.case = TRUE)) {
    x <- utils::read.csv(path, header = FALSE, colClasses = "character", check.names = FALSE, fill = TRUE,
                         encoding = "UTF-8", col.names = paste0("V", 1:60), na.strings = character())
    sheets <- character()
  } else {
    sheets <- readxl::excel_sheets(path)
    x <- as.data.frame(suppressMessages(readxl::read_excel(path, sheet = 1, col_names = FALSE, col_types = "text")))
  }
  x[] <- lapply(x, function(v) trimws(sub("^\ufeff", "", v)))
  wsc <- any(grepl("08EE|WSC", c(unlist(x[seq_len(min(2L, nrow(x))), ]), sheets)))
  hi <- which(apply(x, 1, function(r) any(grepl("^Date", r))))[1]
  if (is.na(hi)) {
    if (!wsc) stop(member, ": no date header", call. = FALSE)
    hi <- 0L
  }
  body <- x[(hi + 1):nrow(x), , drop = FALSE]
  dc <- if (hi > 0) which(grepl("^Date", unlist(x[hi, ])))[1] else 1L
  dv <- body[[dc]]
  dv[is.na(dv)] <- ""
  serial <- mean(grepl("^[0-9]+([.][0-9]+)?$", dv[nzchar(dv)])) > 0.95
  tt <- if (serial) ubr_serial_time(dv) else ubr_text_time(dv)
  v <- ubr_num(body[[dc + 1L]])
  side <- if (length(sheets) > 1L) {
    unlist(lapply(sheets[-1], function(sh) {
      unlist(suppressMessages(readxl::read_excel(path, sheet = sh, col_names = FALSE, n_max = 3, col_types = "text")))
    }))
  }
  z <- ubr_zone(c(unlist(x[seq_len(max(1L, hi)), ]), side), wsc)
  ok <- !is.na(tt)
  list(file = member, site = NA_character_, kind = z$kind, stated = z$clock, time = tt[ok], t = v[ok])
}

# The second Sunday of March and first Sunday of November, as days since 1970.
ubr_change_days <- function(y) {
  sunday <- function(m, k) {
    first <- as.Date(sprintf("%d-%02d-01", y, m))
    first + (7L - as.integer(format(first, "%u"))) %% 7L + 7L * (k - 1L)
  }
  list(spring = as.numeric(sunday(3L, 2L)), autumn = as.numeric(sunday(11L, 1L)))
}

# What a file's stamps do at the clock changes they span (a change day with stamps in at least
# 20 distinct hours): c(spanned, skips, repeats). A skip is a spring day with stamps at 01:00 and
# 03:00 and none at 02:00; a repeat an autumn day with more stamps at 01:00 than at 03:00.
ubr_changes <- function(time) {
  out <- c(spanned = 0, skips = 0, repeats = 0)
  if (!length(time)) return(out)
  d <- as.numeric(time) %/% 86400
  h <- (as.numeric(time) %% 86400) %/% 3600
  for (y in sort(unique(as.integer(format(time, "%Y", tz = "UTC"))))) {
    cd <- ubr_change_days(y)
    for (w in c("spring", "autumn")) {
      i <- d == cd[[w]]
      if (length(unique(h[i])) < 20L) next
      out["spanned"] <- out["spanned"] + 1
      if (w == "spring" && any(h[i] == 1) && any(h[i] == 3) && !any(h[i] == 2)) out["skips"] <- out["skips"] + 1
      if (w == "autumn" && sum(h[i] == 1) > sum(h[i] == 3)) out["repeats"] <- out["repeats"] + 1
    }
  }
  out
}

# Pacific local offset of wall-clock stamps by the 2007 rule (-7 or -8; NA in the skipped and
# repeated hours), as wet:::wet_logger_pacific() reads them.
ubr_local_offset <- function(time) {
  y <- as.integer(format(time, "%Y", tz = "UTC"))
  s <- as.numeric(time)
  off <- rep(-8, length(s))
  for (yy in unique(y)) {
    cd <- ubr_change_days(yy)
    i <- y == yy
    sp <- cd$spring * 86400
    au <- cd$autumn * 86400
    off[i & s >= sp + 3 * 3600 & s < au + 3600] <- -7
    off[i & ((s >= sp + 2 * 3600 & s < sp + 3 * 3600) | (s >= au + 3600 & s < au + 2 * 3600))] <- NA
  }
  off
}

# Stamps as written to UTC seconds under a clock ("local" or an offset); NA where a local stamp
# was skipped or repeated.
ubr_to_utc <- function(time, clock) {
  stopifnot(length(clock) == 1L, !is.na(clock))
  # by value: a clock taken from a named vector keeps its name, which identical() would see
  off <- if (clock[[1]] == "local") ubr_local_offset(time) else rep(as.numeric(clock[[1]]), length(time))
  as.numeric(time) - off * 3600
}

# A file's clock from its own stamps and its stated zone, rules 1 to 3 (decision 12 as corrected):
# list(clock, evidence), clock NA where these rules leave it open.
ubr_file_clock <- function(f) {
  ch <- ubr_changes(f$time)
  tag <- sprintf("%d clock changes spanned, %d skipped, %d repeated", ch[["spanned"]], ch[["skips"]], ch[["repeats"]])
  if (ch[["skips"]] + ch[["repeats"]] > 0) return(list(clock = "local", evidence = paste0("stamps: ", tag)))
  if (ch[["spanned"]] > 0) {
    if (f$kind %in% c("gmt", "pst", "wsc")) {
      return(list(clock = f$stated, evidence = paste0("stamps: ", tag, "; stated ", f$kind, " ", f$stated)))
    }
    return(list(clock = NA_character_, evidence = paste0("stamps: ", tag, "; no fixed offset stated")))
  }
  if (f$kind == "local") return(list(clock = "local", evidence = "stated local time; no clock change spanned"))
  if (f$kind %in% c("pst", "wsc")) {
    return(list(clock = "-8", evidence = paste("stated", f$kind, "-8; no clock change spanned")))
  }
  if (f$kind == "gmt") {
    lo <- unique(stats::na.omit(ubr_local_offset(f$time)))
    if (length(lo) == 1L && lo == as.numeric(f$stated)) {
      return(list(clock = f$stated, evidence = paste("stated gmt", f$stated, "equals Pacific time over the file")))
    }
  }
  list(clock = NA_character_, evidence = "no clock change spanned; no zone that settles it")
}

# Rule 4: an open file takes the clock under which its readings equal an overlapping settled
# file's at the same instant (to the minute, within 0.0015 degC): the candidate with the most
# equal readings, if at least `min_equal` and at least three times every candidate that puts the
# file's stamps at other instants. Candidates: -7, -8 and local, or only the fixed ones where the
# file spans a clock change without skipping or repeating. list(clock, evidence).
ubr_neighbour_clock <- function(f, settled, min_equal = 24) {
  ch <- ubr_changes(f$time)
  cand <- if (ch[["spanned"]] > 0) c("-7", "-8") else c("-7", "-8", "local")
  eq <- stats::setNames(numeric(length(cand)), cand)
  over <- eq
  for (g in settled) {
    gu <- round(ubr_to_utc(g$time, g$clock) / 60)
    for (c in cand) {
      u <- round(ubr_to_utc(f$time, c) / 60)
      m <- match(u, gu, incomparables = NA)  # a skipped or repeated hour is NA on both sides
      ok <- !is.na(m) & !is.na(f$t) & !is.na(g$t[m])
      over[c] <- over[c] + sum(ok)
      eq[c] <- eq[c] + sum(abs(f$t[ok] - g$t[m[ok]]) < 0.0015)
    }
  }
  best <- names(eq)[which.max(eq)]
  same <- vapply(cand, function(c) isTRUE(all.equal(ubr_to_utc(f$time, c), ubr_to_utc(f$time, best))), TRUE)
  rival <- if (any(!same)) max(eq[!same]) else 0
  tag <- paste(sprintf("%s %d of %d", cand, eq, over), collapse = ", ")
  if (eq[best] >= min_equal && eq[best] >= 3 * rival) {
    best <- cand[same][1]  # a fixed offset before local where both read the same
    return(list(clock = best, evidence = paste0("readings equal an overlapping file's: ", tag)))
  }
  list(clock = NA_character_, evidence = paste0("not settled by overlapping files: ", tag))
}

# The clock of every raw file of one site: rules 1 to 3, then rule 4 against the files they
# settled. Returns the files with $clock and $evidence set.
ubr_site_clocks <- function(files) {
  for (i in seq_along(files)) files[[i]][c("clock", "evidence")] <- ubr_file_clock(files[[i]])
  open <- which(vapply(files, function(f) is.na(f$clock), TRUE))
  settled <- files[!is.na(vapply(files, function(f) f$clock, ""))]
  for (i in open) {
    f <- files[[i]]
    lim <- range(as.numeric(f$time)) + c(-1, 1) * 86400
    nb <- Filter(function(g) length(g$time) && max(as.numeric(g$time)) >= lim[1] && min(as.numeric(g$time)) <= lim[2],
                 settled)
    files[[i]][c("clock", "evidence")] <- if (length(nb)) {
      ubr_neighbour_clock(f, nb)
    } else {
      list(clock = NA_character_, evidence = paste(f$evidence, "; no overlapping settled file"))
    }
  }
  files
}

# Each of one site's aggregated readings (`a`: time as written, t) given the clock of the raw
# file it came from: the files whose stamps reach within an hour of it; where those files'
# clocks put it at different instants, or one of them has no clock, only the files holding its
# value within that hour. It gets no clock where those still disagree, where one of them has no
# clock, where no file covers it, or where its file is local and the stamp skipped or repeated.
# data.frame(time, clock, file), one row per reading.
ubr_assign <- function(a, files) {
  n <- nrow(a)
  s <- as.numeric(a$time)
  fc <- vapply(files, function(f) if (is.na(f$clock)) NA_character_ else f$clock, "", USE.NAMES = FALSE)
  fn <- vapply(files, function(f) f$file, "", USE.NAMES = FALSE)
  use <- which(vapply(files, function(f) length(f$time) > 0, TRUE))
  clock <- rep(NA_character_, n)
  file <- rep(NA_character_, n)
  if (!length(use)) return(data.frame(time = a$time, clock = clock, file = file))
  cov <- matrix(vapply(use, function(k) {
    r <- range(as.numeric(files[[k]]$time))
    s >= r[1] - 3600 & s <= r[2] + 3600
  }, logical(n)), nrow = n)
  inst <- matrix(vapply(use, function(k) {
    if (is.na(fc[k])) rep(NA_real_, n) else ubr_to_utc(a$time, fc[k])
  }, numeric(n)), nrow = n)
  open <- is.na(fc[use])
  holds <- function(k, i) {
    f <- files[[k]]
    w <- abs(as.numeric(f$time) - s[i]) < 3600
    any(abs(f$t[w] - a$t[i]) < 0.0015, na.rm = TRUE)
  }
  nc <- rowSums(cov)
  one <- which(nc == 1L)
  k1 <- max.col(cov[one, , drop = FALSE], ties.method = "first")
  ok <- !is.na(inst[cbind(one, k1)])  # an open file's reading, or a local stamp skipped or repeated
  clock[one[ok]] <- fc[use[k1[ok]]]
  file[one[ok]] <- fn[use[k1[ok]]]
  for (i in which(nc > 1L)) {
    j <- which(cov[i, ])
    if (any(open[j]) || length(unique(inst[i, j])) > 1L) {
      # the files that hold this reading's value decide; an open one among them leaves it unknown
      j <- j[vapply(use[j], holds, TRUE, i = i)]
      if (!length(j) || any(open[j])) next
    }
    u <- inst[i, j]
    if (anyNA(u) || length(unique(u)) > 1L) next
    clock[i] <- fc[use[j[1]]]
    file[i] <- paste(sort(unique(fn[use[j]]), method = "radix"), collapse = " | ")
  }
  data.frame(time = a$time, clock = clock, file = file)
}

# The clock table's rows for one site: runs of consecutive readings sharing a clock and files.
# Runs are cut over every reading, a reading with no clock among them, and only then are the
# runs without a clock dropped, so a refused reading between two of one clock stays out of every
# row (a run spans every stamp from its first to its last).
ubr_clock_rows <- function(station, asg, evidence) {
  if (!nrow(asg)) return(NULL)
  asg <- asg[order(asg$time, method = "radix"), ]
  key <- paste(asg$clock, asg$file)
  run <- cumsum(c(TRUE, key[-1] != key[-length(key)]))
  keep <- !is.na(asg$clock)
  asg <- asg[keep, ]
  run <- run[keep]
  if (!nrow(asg)) return(NULL)
  first <- !duplicated(run)
  last <- !duplicated(run, fromLast = TRUE)
  data.frame(station_number = station, from = format(asg$time[first], "%Y-%m-%d %H:%M:%S", tz = "UTC"),
             to = format(asg$time[last], "%Y-%m-%d %H:%M:%S", tz = "UTC"), clock = asg$clock[first],
             file = asg$file[first], evidence = unname(evidence[sub(" [|] .*$", "", asg$file[first])]))
}

ubr_aggregated <- "ubr_water_temp_all_sites_2017-2025.csv"
ubr_raw_zip <- "ubr-water-temp-raw-data-files-2016-2025.zip"
ubr_bysite_zip <- "hourly-water-temp.-data-by-site-2016-2025.zip"
ubr_sites_file <- "ubr_watertemp_monitoring_sites_march2025.xlsx"
ubr_hydat_release <- "20260717"

# The resources the fetch logged (status 200, not the fetch's own files): data.frame(file, bytes,
# md5, url), each cached file held to its logged bytes and md5.
ubr_logged_files <- function(dir) {
  log <- utils::read.delim(file.path(dir, "fetch_log.tsv"), colClasses = "character", na.strings = "",
                           quote = "", comment.char = "")
  stopifnot(identical(names(log), ubr_log_cols))
  log <- log[log$status == "200", ]
  log$file <- utils::URLdecode(basename(sub("[?#].*$", "", log$effective_url)))
  log <- log[!log$file %in% c(ubr_own_files, "package_show"), ]
  stopifnot(nrow(log) > 0L, !anyDuplicated(log$file))
  out <- data.frame(file = log$file, bytes = as.numeric(log$bytes), md5 = log$md5, url = log$effective_url)
  for (i in seq_len(nrow(out))) wet:::wet_bcenv_check(file.path(dir, out$file[i]), out$bytes[i], out$md5[i])
  out[order(out$file, method = "radix"), ]
}

# The pin: manifest, clock table and registry under inst/extdata/temp_loggers/, from the cache.
ubr_pin <- function(out_dir = file.path("inst", "extdata", "temp_loggers")) {
  dir <- ubr_fetched()
  version <- basename(dir)
  files <- ubr_logged_files(dir)
  message("PIN run: ", nrow(files), " files of ", version, " held to the fetch log")
  listing <- jsonlite::fromJSON(file.path(dir, "package_show.json"))$result
  licence <- listing$license_title
  credit <- sprintf(paste("%s %s. %s; Skeena Salmon Data Catalogue (%s), read %s,",
                          "%s/dataset/%s"), listing$author, listing$title, listing$organization$title, licence,
                    format(as.Date(version, "%Y%m%d")), ubr_host, ubr_dataset)

  # the raw files the clock is built from
  ex <- tempfile("ubr_")
  on.exit(unlink(ex, recursive = TRUE), add = TRUE)
  inner <- ubr_raw_members(utils::unzip(file.path(dir, ubr_raw_zip), list = TRUE)$Name)
  utils::unzip(file.path(dir, ubr_raw_zip), files = inner, exdir = ex)
  folder <- sub("/.*$", "", inner)
  stopifnot(grepl("^[0-9]+-[a-z0-9-]+$", folder), grepl("^[^/]+/[^/]+$", inner))
  raw_site <- sub("^[0-9]+-", "", folder)

  # the series as read, and the sites
  agg <- wet:::wet_logger_read(file.path(dir, ubr_aggregated))
  sl <- as.data.frame(readxl::read_excel(file.path(dir, ubr_sites_file)))
  stopifnot(all(c("STATION_NA", "Alias", "LATITUDE", "LONGITUDE", "Elev_m") %in% names(sl)))
  codes <- sort(unique(agg$site), method = "radix")
  if (!setequal(codes, sl$Alias) || !setequal(unique(raw_site), codes)) {
    stop("the aggregated file's sites, the site list's aliases and the raw folders differ", call. = FALSE)
  }
  ids <- stats::setNames(wet:::wet_logger_id(ubr_series, codes), codes)
  if (anyDuplicated(ids)) {
    stop("two site codes give one id: ", paste(ids[duplicated(ids)], collapse = ", "), call. = FALSE)
  }

  # the clock, site by site
  rows <- list()
  read <- list()
  evid <- list()
  skipped <- character()
  twins <- integer()
  for (k in codes) {
    fs <- list()
    for (m in inner[raw_site == k]) {
      f <- tryCatch(ubr_raw_read(file.path(ex, m), m), error = function(e) conditionMessage(e))
      if (is.character(f)) {
        skipped <- c(skipped, f)
        next
      }
      f$site <- k
      fs[[m]] <- f
    }
    fs <- ubr_site_clocks(fs)
    read[[k]] <- fs
    ev <- vapply(fs, function(f) f$evidence, "")
    names(ev) <- vapply(fs, function(f) f$file, "")
    evid[[k]] <- ev
    a <- agg[agg$site == k & !is.na(agg$t), ]
    asg <- ubr_assign(a, fs)
    # two readings the clocks put at one instant (the holder merged overlapping exports by their
    # stamps as written) are both refused: which logger the hour belongs to is not known
    u <- rep(NA_real_, nrow(asg))
    for (cl in unique(stats::na.omit(asg$clock))) {
      w <- which(asg$clock %in% cl)
      u[w] <- ubr_to_utc(asg$time[w], cl)
    }
    twin <- !is.na(u) & (duplicated(u) | duplicated(u, fromLast = TRUE))
    asg$clock[twin] <- NA
    twins <- c(twins, stats::setNames(sum(twin), k))
    rows[[k]] <- ubr_clock_rows(ids[[k]], asg, ev)
    # every reading the assignment refused lies outside the site's rows, every other inside one
    r <- rows[[k]]
    inside <- if (is.null(r)) rep(FALSE, nrow(asg)) else {
      p <- findInterval(as.numeric(asg$time), as.numeric(as.POSIXct(r$from, tz = "UTC")))
      ok <- p > 0
      ok[ok] <- as.numeric(asg$time[ok]) <= as.numeric(as.POSIXct(r$to[p[ok]], tz = "UTC"))
      ok
    }
    if (!identical(inside, !is.na(asg$clock))) {
      stop("the clock table's rows for ", k, " do not hold exactly the readings given a clock", call. = FALSE)
    }
  }
  clock <- do.call(rbind, unname(rows))
  clock <- clock[order(clock$station_number, clock$from, method = "radix"), ]
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  # the manifest: the holder's files, then the raw members the clock was read from and the by-site
  # hourly files the report compares with the aggregated file
  by <- utils::unzip(file.path(dir, ubr_bysite_zip), list = TRUE)$Name
  by <- by[grepl("^[a-z0-9-]+_[0-9]{4}-[0-9]{4}[.]csv$", by)]
  if (!setequal(sub("_[0-9]{4}-[0-9]{4}[.]csv$", "", by), codes)) {
    stop("the by-site hourly files are not one per site", call. = FALSE)
  }
  bex <- file.path(ex, "bysite")
  utils::unzip(file.path(dir, ubr_bysite_zip), files = by, exdir = bex)
  member_rows <- function(zip, names, root) {
    p <- file.path(root, names)
    data.frame(file = paste0(zip, "/", names), bytes = file.size(p), md5 = unname(tools::md5sum(p)),
               url = NA_character_, fetch = NA)
  }
  mem <- rbind(member_rows(ubr_raw_zip, inner, ex), member_rows(ubr_bysite_zip, by, bex))
  man <- rbind(data.frame(file = files$file, bytes = files$bytes, md5 = files$md5, url = files$url, fetch = FALSE), mem)
  man <- man[order(man$file, method = "radix"), ]
  man_path <- file.path(out_dir, sprintf("%s_%s.csv", ubr_series, version))
  utils::write.csv(man, man_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  clock_path <- file.path(out_dir, sprintf("%s_%s_clock.csv", ubr_series, version))
  utils::write.csv(clock, clock_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")

  # the registry
  s <- data.frame(code = codes, station_number = unname(ids))
  i <- match(codes, sl$Alias)
  s$name <- sl$STATION_NA[i]
  s$lon <- as.numeric(sl$LONGITUDE[i])
  s$lat <- as.numeric(sl$LATITUDE[i])
  s$elevation_m <- as.numeric(sl$Elev_m[i])
  stopifnot(!anyNA(s[c("name", "lon", "lat", "elevation_m")]))
  k <- wet:::wet_logger_clock_table(ubr_series, version, s$station_number)
  utc <- wet:::wet_logger_clock(agg[!is.na(agg$t), ], k, ids)
  span <- lapply(codes, function(cd) as.Date(range(utc$time[utc$site == cd]), tz = "UTC"))
  s$first_reading <- as.Date(vapply(span, function(r) as.numeric(r[1]), 0), origin = "1970-01-01")
  s$last_reading <- as.Date(vapply(span, function(r) as.numeric(r[2]), 0), origin = "1970-01-01")
  hy <- hydat_stations(wb_hydat(ubr_hydat_release))  # nolint: object_usage_linter. (sourced by the main block)
  nearest <- function(lon, lat, ref) {
    xr <- albers(ref$lon, ref$lat)  # nolint: object_usage_linter.
    xs <- albers(lon, lat)  # nolint: object_usage_linter.
    j <- vapply(seq_along(lon), function(i) which.min((xr[, 1] - xs[i, 1])^2 + (xr[, 2] - xs[i, 2])^2), 0L)
    list(id = ref$station_number[j], km = sqrt((xr[j, 1] - xs[, 1])^2 + (xr[j, 2] - xs[, 2])^2))
  }
  nh <- nearest(s$lon, s$lat, hy)
  s$nearest_hydat <- nh$id
  s$subdrainage <- substr(nh$id, 1, 3)
  a <- tidyhydat::allstations
  s$day_offset <- as.numeric(a$standard_offset[match(s$nearest_hydat, a$STATION_NUMBER)])
  stopifnot(!anyNA(s$day_offset))
  con <- DBI::dbConnect(duckdb::duckdb())
  invisible(DBI::dbExecute(con, "INSTALL httpfs; LOAD httpfs;"))
  invisible(DBI::dbExecute(con, "CREATE SECRET wet_anon (TYPE s3, PROVIDER config, REGION 'us-west-2')"))
  archive <- DBI::dbGetQuery(con, paste0("SELECT DISTINCT STATION_NUMBER s FROM read_parquet(",
                                         "'s3://water-temp-bc/data/canonical/Parameter=5/*.parquet') ORDER BY s"))$s
  DBI::dbDisconnect(con, shutdown = TRUE)
  bad <- s$station_number[grepl(wet:::wet_hydat_number, s$station_number) | s$station_number %in% archive]
  if (length(bad)) stop("ids shaped like HYDAT's or held by the ECCC archive: ", paste(bad, collapse = ", "),
                        call. = FALSE)
  ne <- nearest(s$lon, s$lat, hy[hy$station_number %in% archive, ])
  s$nearest_eccc <- ne$id
  s$eccc_km <- round(ne$km, 2)
  reg <- data.frame(station_number = s$station_number, code = s$code, record = version, member = ubr_aggregated,
                    name = s$name, lon = s$lon, lat = s$lat, elevation_m = s$elevation_m, clock_offset = 0,
                    day_offset = s$day_offset, subdrainage = s$subdrainage, nearest_hydat = s$nearest_hydat,
                    nearest_eccc = s$nearest_eccc, eccc_km = s$eccc_km, first_reading = s$first_reading,
                    last_reading = s$last_reading, licence = licence, credit = credit, prior_record = NA_character_,
                    prior_code = NA_character_, prior_member = NA_character_)
  reg <- reg[order(reg$station_number, method = "radix"), ]
  reg_path <- file.path(out_dir, sprintf("%s_%s_sites.csv", ubr_series, version))
  utils::write.csv(reg, reg_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")

  # what each check holds, read back through wet's own readers
  invisible(wet:::wet_logger_manifest(ubr_series, version))
  invisible(wet:::wet_logger_clock_table(ubr_series, version, reg$station_number))
  message("wrote ", man_path, ": ", nrow(files), " files, ", length(inner), " raw members, ", length(by),
          " by-site hourly files")
  message("wrote ", clock_path, ": ", nrow(clock), " runs; readings ", nrow(utc), " of ", sum(!is.na(agg$t)),
          " put in UTC")
  if (length(skipped)) message("raw files not read: ", paste(skipped, collapse = "; "))
  message("readings refused because another reading of the site lands on the same instant: ",
          paste(sprintf("%s %d", names(twins)[twins > 0], twins[twins > 0]), collapse = ", "))
  for (cd in codes) {
    fs <- read[[cd]]
    for (f in fs) message(sprintf("  %-30s %-45s %-6s %s", cd, f$file, f$clock, f$evidence))
  }
  message("wrote ", reg_path, ": ", nrow(reg), " sites")
  invisible(list(manifest = man, clock = clock, registry = reg))
}

# The private backup of the holder's files, each object held to its size and md5 (as the Nechako
# pin's): s3://fresh-bc/temp_loggers/ubr/<version>/<file> and <file>.md5.
ubr_backup <- function(dir = ubr_fetched()) {
  files <- ubr_logged_files(dir)
  version <- basename(dir)
  aws <- function(...) {
    out <- suppressWarnings(system2("aws", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(out, "status"))) stop("aws ", paste(c(...), collapse = " "), ": ", paste(out, collapse = "\n"),
                                            call. = FALSE)
    out
  }
  for (i in seq_len(nrow(files))) {
    key <- sprintf("temp_loggers/%s/%s/%s", ubr_series, version, files$file[i])
    md5_file <- tempfile(fileext = ".md5")
    writeLines(sprintf("%s  %s", files$md5[i], files$file[i]), md5_file)
    b64 <- jsonlite::base64_enc(as.raw(strtoi(substring(files$md5[i], seq(1, 31, 2), seq(2, 32, 2)), 16L)))
    aws("s3api", "put-object", "--bucket", "fresh-bc", "--key", key, "--body", file.path(dir, files$file[i]),
        "--content-md5", b64)
    aws("s3api", "put-object", "--bucket", "fresh-bc", "--key", paste0(key, ".md5"), "--body", md5_file)
    head <- aws("s3api", "head-object", "--bucket", "fresh-bc", "--key", key)
    head <- jsonlite::fromJSON(paste(head, collapse = "\n"))
    if (!isTRUE(head$ContentLength == files$bytes[i]) || !identical(gsub('"', "", head$ETag), files$md5[i])) {
      stop("the backup of ", key, " does not hold its size and md5", call. = FALSE)
    }
  }
  message("backed up ", nrow(files), " files to s3://fresh-bc/temp_loggers/", ubr_series, "/", version, "/")
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (identical(args, "fetch")) {
    ubr_agent_refuse()  # before the cache gains a version directory; ubr_request() refuses again
    data_root <- Sys.getenv("WET_DATA_ROOT", "data")
    ubr_fetch(log_path = file.path(data_root, "logs", "269", "ubr_fetch.tsv"))
  } else if (!length(args)) {
    devtools::load_all(quiet = TRUE)
    source("scripts/station_sources_lib.R")  # for albers and hydat_stations
    source("scripts/wb_fit_lib.R")  # for wb_hydat
    ubr_pin()
    if (identical(Sys.getenv("WET_BACKUP"), "1")) ubr_backup()
  } else {
    stop("usage: Rscript data-raw/temp_loggers_ubr.R [fetch]", call. = FALSE)
  }
}
