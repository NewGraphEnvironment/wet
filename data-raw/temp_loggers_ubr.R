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
# With no argument the script pins from the cache and requests nothing. When
# this file is sys.source()d (tests/testthat/test-temp_loggers_ubr.R), only the
# functions are defined.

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

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (identical(args, "fetch")) {
    ubr_agent_refuse()  # before the cache gains a version directory; ubr_request() refuses again
    data_root <- Sys.getenv("WET_DATA_ROOT", "data")
    ubr_fetch(log_path = file.path(data_root, "logs", "269", "ubr_fetch.tsv"))
  } else if (!length(args)) {
    dir <- ubr_fetched()
    stop("the pin from ", dir, " is not built yet (#251)", call. = FALSE)
  } else {
    stop("usage: Rscript data-raw/temp_loggers_ubr.R [fetch]", call. = FALSE)
  }
}
