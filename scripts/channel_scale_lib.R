# The shared reader of PCIC's hydromosaic (#240): listings and bulk series of outlet
# timeseries, the request log, the rule-registration guards and the lock that keeps one reader
# at PCIC at a time. Sourced by scripts/scenario_basis_lib.R (#169) and
# scripts/channel_temp_compare.R (#240). The channel-scale pilot
# (scripts/channel_scale_pilot.R, #168) keeps its own copies, because its tracked report names
# its script's commit.
#
# PCIC's robots.txt disallows /hydromosaic for every agent; the owner chose to read it politely
# (#240, decision 1a, 2026-12-17): one request at a time, at least pcic_pause seconds apart
# (the owner, 2026-12-17), a wait on every 429 and 503 (its Retry-After when sent), a user agent
# naming wet and its repository, every request logged, and only when the caller turns fetching
# on. With fetching off, a listing or batch not in the cache stops the script.
#
# The lock. Before its first request a process takes `pcic.lock/` (a directory, created
# atomically) under <data root>/channel_scale/, its `owner` file naming pid, host and start
# time, and holds it until pcic_lock_release() or its exit. A lock left by a process that is
# gone on this host is stale and is removed with a message; a lock held by a live process, or
# by another host, refuses. Only scripts that source this lib honour it: wet_pcic_fetch()'s
# gridded reads (/data/) do not take it by themselves; scripts/scenario_basis.R's fetch run
# takes it for its own.

pcic_host <- "https://services.pacificclimate.org"
pcic_user_agent <- "wet (+https://github.com/NewGraphEnvironment/wet)"
pcic_pause <- 10   # seconds from one request's end to the next one's start

md5_text <- function(x) {
  f <- tempfile()
  on.exit(unlink(f))
  writeLines(x, f)
  unname(tools::md5sum(f))
}

# the pilot's name for a bulk batch's files: its subid prefix and the md5 of its sorted ids
batch_name <- function(ids) {
  paste0("b", ids[1] %/% 1e6, "_", substr(md5_text(paste(sort(ids), collapse = ",")), 1, 12))
}

# the rule block of a script's lines, between its two marker lines
rule_block <- function(lines) {
  a <- grep("^# ---- rules registered before any flow value was read", lines)
  b <- grep("^# ---- end of registered rules", lines)
  stopifnot(length(a) == 1L, length(b) == 1L, b > a)
  lines[a:b]
}

# the first commit of `path` whose rule block is the one in the working copy
rule_registration <- function(path, git) {
  want <- md5_text(rule_block(readLines(path)))
  for (h in git("log", "--reverse", "--format=%H %ct", "--", path)) {
    sha <- strsplit(h, " ")[[1]]
    if (identical(md5_text(rule_block(git("show", paste0(sha[1], ":", path)))), want)) {
      return(list(sha = substr(sha[1], 1, 7),
                  utc = as.POSIXct(as.numeric(sha[2]), origin = "1970-01-01", tz = "UTC")))
    }
  }
  stop("the rule block as run is in no commit of ", path, call. = FALSE)
}

# ---- the lock -----------------------------------------------------------------------------------
pcic_lock_state <- new.env()
pcic_lock_path <- function() {
  getOption("wet.pcic_lock", file.path(Sys.getenv("WET_DATA_ROOT", "data"), "channel_scale", "pcic.lock"))
}
pcic_pid_alive <- function(pid) isTRUE(tools::pskill(pid, 0L))
pcic_lock_hold <- function(path = pcic_lock_path(), alive = pcic_pid_alive) {
  if (identical(pcic_lock_state$held, path) && dir.exists(path)) return(invisible(path))
  me <- c(pid = as.character(Sys.getpid()), host = Sys.info()[["nodename"]])
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  for (k in 1:2) {
    if (dir.create(path, showWarnings = FALSE)) {
      writeLines(c(paste("pid", me[["pid"]]), paste("host", me[["host"]]),
                   paste("start", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))), file.path(path, "owner"))
      pcic_lock_state$held <- path
      reg.finalizer(pcic_lock_state, function(e) pcic_lock_release(), onexit = TRUE)
      return(invisible(path))
    }
    f_owner <- file.path(path, "owner")
    own <- if (file.exists(f_owner)) readLines(f_owner, warn = FALSE) else character()
    field <- function(k) sub(paste0("^", k, " "), "", grep(paste0("^", k, " "), own, value = TRUE))
    pid <- suppressWarnings(as.integer(field("pid")))
    host <- field("host")
    if (length(host) != 1L || length(pid) != 1L || is.na(pid)) {
      stop("the PCIC lock ", path, " names no owner: remove it by hand once no reader is running", call. = FALSE)
    }
    if (!identical(host, me[["host"]])) {
      stop("the PCIC lock ", path, " is held by pid ", pid, " on ", host, " since ", field("start"),
           ": one reader at PCIC at a time", call. = FALSE)
    }
    if (alive(pid)) {
      stop("the PCIC lock ", path, " is held by pid ", pid, " on this host since ", field("start"),
           ": one reader at PCIC at a time", call. = FALSE)
    }
    message("the PCIC lock ", path, " was left by pid ", pid, ", which is gone: removed")
    unlink(path, recursive = TRUE)
  }
  stop("could not take the PCIC lock ", path, call. = FALSE)
}
pcic_lock_release <- function() {
  path <- pcic_lock_state$held
  if (is.null(path)) return(invisible(FALSE))
  f_owner <- file.path(path, "owner")
  own <- if (file.exists(f_owner)) readLines(f_owner, warn = FALSE) else character()
  if (paste("pid", Sys.getpid()) %in% own) unlink(path, recursive = TRUE)
  pcic_lock_state$held <- NULL
  invisible(TRUE)
}

# ---- one request, and its log -------------------------------------------------------------------
h_curl <- function(url, file, body = NULL, timeout = 1800) {
  h <- curl::new_handle(timeout = timeout, connecttimeout = 60, useragent = pcic_user_agent,
                        followlocation = TRUE)
  if (!is.null(body)) {
    curl::handle_setheaders(h, `Content-Type` = "application/json")
    curl::handle_setopt(h, customrequest = "POST", postfields = body)
  }
  t0 <- Sys.time()
  r <- tryCatch(curl::curl_fetch_disk(url, file, handle = h), error = function(e) NULL)
  ra <- if (is.null(r)) NA_real_ else {
    v <- suppressWarnings(as.numeric(curl::parse_headers_list(r$headers)[["retry-after"]]))
    if (length(v) == 1L && is.finite(v) && v >= 0) v else NA_real_
  }
  list(code = if (is.null(r)) 0L else r$status_code, secs = as.numeric(Sys.time() - t0, units = "secs"),
       bytes = if (file.exists(file)) file.size(file) else 0, retry_after = ra)
}

fetch_log <- function(f_log, host, what, n, code, bytes, secs, file) {
  row <- data.frame(utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), host = host, what = what,
                    n = n, code = code, bytes = bytes, secs = round(secs, 2), file = file)
  dir.create(dirname(f_log), recursive = TRUE, showWarnings = FALSE)
  utils::write.table(row, f_log, sep = "\t", quote = FALSE, row.names = FALSE,
                     col.names = !file.exists(f_log), append = file.exists(f_log))
}

read_fetch_log <- function(f_log) {
  if (!file.exists(f_log)) return(NULL)
  utils::read.delim(f_log, quote = "", na.strings = character(), comment.char = "",
                    colClasses = "character")
}

# Refuses a run whose fetch log holds a request made before the rules were registered.
# Returns the first logged request's time, or NULL when nothing was logged.
fetch_guard <- function(log, reg_utc) {
  if (is.null(log) || !nrow(log)) return(NULL)
  t <- as.POSIXct(log$utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  if (anyNA(t)) stop("the fetch log holds an unreadable time", call. = FALSE)
  if (any(t < reg_utc)) {
    stop("the fetch log holds ", sum(t < reg_utc), " request(s) made before the rules were registered (",
         format(reg_utc, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC"), ")", call. = FALSE)
  }
  min(t)
}

# One request, logged, holding the lock, at least pcic_pause seconds after this process's
# previous one ended, waiting on a 429 or 503 (its Retry-After, else 60 s doubling) and stopping
# after five such refusals in a row. Returns h_curl()'s answer.
polite_request <- function(url, file, f_log, what, n, logged_as, body = NULL, timeout = 1800, wait = Sys.sleep) {
  pcic_lock_hold()
  for (k in 1:5) {
    if (!is.null(pcic_lock_state$last)) {
      gap <- pcic_pause - as.numeric(difftime(Sys.time(), pcic_lock_state$last, units = "secs"))
      if (gap > 0) wait(gap)
    }
    r <- h_curl(url, file, body = body, timeout = timeout)
    pcic_lock_state$last <- Sys.time()
    fetch_log(f_log, "services", what, n, r$code, r$bytes, r$secs, logged_as)
    if (!r$code %in% c(429L, 503L)) return(r)
    if (k == 5L) stop(what, " refused five times in a row (", r$code, ")", call. = FALSE)
    wait(if (is.na(r$retry_after)) 60 * 2^(k - 1L) else r$retry_after)
  }
}

# ---- listings -----------------------------------------------------------------------------------
listing_cols <- c("model", "scenario", "variable", "start_time", "end_time", "num_times")

# Each outlet's listing: the series hydromosaic holds there. Kept gzipped under `dir`
# once read; a cached one is read without a request. With `fetch = FALSE` a listing not
# in the cache stops the script instead of asking for it.
listing <- function(subid, dir, f_log, fetch, host = pcic_host, wait = Sys.sleep) {
  f <- file.path(dir, paste0(subid, ".json.gz"))
  if (!file.exists(f)) {
    if (!fetch) stop("listing of outlet ", subid, " is not in ", dir, " and fetching is off", call. = FALSE)
    dir.create(dir, recursive = TRUE, showWarnings = FALSE)
    tmp <- tempfile(fileext = ".json", tmpdir = dir)
    on.exit(unlink(tmp), add = TRUE)
    r <- polite_request(sprintf("%s/hydromosaic/outlets/%d/timeseries", host, subid), tmp, f_log, "listing", 1L,
                        basename(f), timeout = 120, wait = wait)
    if (r$code == 404L) {
      writeLines("[]", tmp)
    } else if (r$code != 200L) {
      stop("listing of outlet ", subid, " answered ", r$code, call. = FALSE)
    }
    listing_store(tmp, f, subid)
  }
  listing_read(f)
}

# a listing body checked and moved into the cache, gzipped; a 200 that is not a listing (an
# HTML page, a cut body) is refused, not cached
listing_store <- function(src, f, subid) {
  body <- tryCatch(jsonlite::fromJSON(src), error = function(e) NULL)
  if (!(is.list(body) && length(body) == 0L) &&
        !(is.data.frame(body) && all(listing_cols %in% names(body)))) {
    stop("listing of outlet ", subid, " answered 200 with no listing in it; not cached", call. = FALSE)
  }
  con <- gzfile(paste0(f, ".tmp"), "w")
  writeLines(readLines(src, warn = FALSE), con)
  close(con)
  if (!file.rename(paste0(f, ".tmp"), f)) stop("could not move ", f, " into place", call. = FALSE)
  invisible(f)
}

listing_read <- function(f) {
  con <- gzfile(f, "r")
  txt <- readLines(con, warn = FALSE)
  close(con)
  x <- jsonlite::fromJSON(paste(txt, collapse = "\n"))
  if (!length(x)) {
    return(data.frame(model = character(), scenario = character(), variable = character(),
                      start_time = character(), end_time = character(), num_times = integer()))
  }
  x[listing_cols]
}

# Seeds the listing cache `dir` from the channel-scale pilot's plain .json listings in `from`,
# for the outlets `subids` that `dir` lacks and `from` holds. No request. Returns the outlets
# seeded.
listing_seed <- function(subids, dir, from) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  src <- file.path(from, paste0(subids, ".json"))
  dst <- file.path(dir, paste0(subids, ".json.gz"))
  todo <- !file.exists(dst) & file.exists(src)
  for (k in which(todo)) listing_store(src[k], dst[k], subids[k])
  subids[todo]
}

# ---- bulk series --------------------------------------------------------------------------------
# Outlet ids, days, values and PCIC's served domain of a bulk NetCDF. `time_note` is NA, or says
# the time axis was read as hours under a days label (below).
nc_read <- function(f, variable) {
  nc <- ncdf4::nc_open(f)
  on.exit(ncdf4::nc_close(nc))
  ids <- as.integer(trimws(ncdf4::ncvar_get(nc, "basin_name")))
  tv <- as.vector(ncdf4::ncvar_get(nc, "time"))
  tu <- ncdf4::ncatt_get(nc, "time", "units")$value
  # days, or hours in whole days. Read 2026-12-17 in PNWNAmet's water_temp: the Peace, Columbia,
  # Kettle and Okanagan files count hours since 1950-01-01 at midnight, the Fraser file days, and
  # the coast file is labelled days while its values step by 24, so it counts hours. A days label
  # whose every step is exactly 24 from a whole day is read as hours and noted; check_days() then
  # holds the days to the outlet's listing, whose end may carry the same mislabel.
  if (!grepl("^(days|hours) since [0-9]{4}-[0-9]{2}-[0-9]{2}( 00:00(:00)?)?$", tu)) {
    stop(f, ": time is in ", tu, ", not days or hours since a midnight", call. = FALSE)
  }
  origin <- as.Date(sub("^[a-z]+ since ([0-9-]+).*$", "\\1", tu))
  time_note <- NA_character_
  if (startsWith(tu, "days") && length(tv) > 1L && all(diff(tv) == 24) && tv[1] %% 24 == 0) {
    tu <- sub("^days", "hours", tu)
    time_note <- "labelled days, counted in hours"
  }
  if (startsWith(tu, "hours")) {
    if (any(tv %% 24 != 0)) stop(f, ": a time step is not a whole day of hours", call. = FALSE)
    tv <- tv %/% 24
  }
  cal <- ncdf4::ncatt_get(nc, "time", "calendar")
  if (cal$hasatt && !tolower(cal$value) %in% c("standard", "gregorian", "proleptic_gregorian")) {
    stop(f, " is on a ", cal$value, " calendar", call. = FALSE)
  }
  v <- ncdf4::ncvar_get(nc, variable, collapse_degen = FALSE)
  dn <- vapply(nc$var[[variable]]$dim, function(d) d$len, 1)
  if (length(dn) != 2) stop(f, ": ", variable, " is not two-dimensional", call. = FALSE)
  if (dn[1] == length(ids) && dn[2] == length(tv)) v <- t(v) else stopifnot(dn[1] == length(tv), dn[2] == length(ids))
  dom <- ncdf4::ncatt_get(nc, 0, "domain")
  list(ids = ids, dates = origin + tv, v = matrix(v, nrow = length(tv)),
       domain = if (dom$hasatt) dom$value else NA_character_, time_note = time_note)
}

# PCIC's served domain of each outlet, from the `domain` attribute of every NetCDF under
# `dirs` (any variable, any run): a named character vector, subid to domain. An outlet two
# files give different domains stops it.
served_domains <- function(dirs) {
  f <- sort(list.files(dirs, "[.]nc$", recursive = TRUE, full.names = TRUE))
  d <- do.call(rbind, lapply(f, function(x) {
    nc <- ncdf4::nc_open(x)
    on.exit(ncdf4::nc_close(nc))
    dom <- ncdf4::ncatt_get(nc, 0, "domain")
    data.frame(id = as.integer(trimws(ncdf4::ncvar_get(nc, "basin_name"))),
               domain = if (dom$hasatt) dom$value else NA_character_)
  }))
  if (is.null(d)) return(stats::setNames(character(), character()))
  d <- unique(d[!is.na(d$domain), ])
  if (anyDuplicated(d$id)) stop("outlet ", d$id[duplicated(d$id)][1], " has two served domains", call. = FALSE)
  d <- d[order(d$id), ]
  stats::setNames(d$domain, d$id)
}

# Each outlet's batch key: its served domain where `served` knows it, else the one domain the
# known outlets of its subid prefix share, else its prefix alone (a key whose batch may mix
# domains, which hydromosaic answers with a 422 and bulk() halves).
batch_key <- function(ids, served) {
  pre <- ids %/% 1e6
  known <- as.integer(names(served))
  by_pre <- tapply(unname(served), known %/% 1e6, function(x) if (length(unique(x)) == 1L) x[1] else NA_character_)
  key <- unname(served[as.character(ids)])
  infer <- is.na(key) & as.character(pre) %in% names(by_pre)
  key[infer] <- by_pre[as.character(pre[infer])]
  key[is.na(key)] <- paste0("prefix ", pre[is.na(key)])
  key
}

# The batches of one run: by batch key, sorted ids, at most `batch_max` each.
bulk_batches <- function(ids, served, batch_max = 500L) {
  ids <- sort(unique(ids))
  out <- list()
  for (p in split(ids, batch_key(ids, served))) {
    for (b in split(p, ceiling(seq_along(p) / batch_max))) out[[length(out) + 1L]] <- b
  }
  out
}

bulk_run_dir <- function(dir, model, scenario, variable) {
  file.path(dir, gsub("[^A-Za-z0-9]+", "_", paste(model, scenario, variable)))
}

# The batches of one run whose answer is not yet in the cache (no .nc, .missing or .split):
# each is at least one request.
bulk_plan <- function(ids, model, scenario, variable, dir, served, batch_max = 500L) {
  d <- bulk_run_dir(dir, model, scenario, variable)
  b <- bulk_batches(ids, served, batch_max)
  done <- vapply(b, function(x) {
    nm <- batch_name(x)
    any(file.exists(file.path(d, paste0(nm, c(".nc", ".missing", ".split")))))
  }, TRUE)
  b[!done]
}

# One run's series at `ids`, in the batches bulk_batches() gives; a batch hydromosaic answers
# with a 422 is halved (a split marker kept), an outlet with no series alone is returned
# missing (a missing marker kept). Each NetCDF is kept; a kept one is reused. A request that
# fails in transfer (no answer, or a status other than 200 and 422) is tried three times in all,
# 30 s then 60 s apart; a 429 or 503 is waited on (polite_request()); a 200 whose file does not read
# is kept as <batch>.nc.bad and stops the script, not asked again. With `fetch = FALSE` a batch
# not in the cache stops the script.
bulk <- function(ids, model, scenario, variable, dir, f_log, fetch, served = stats::setNames(character(), character()),
                 host = pcic_host, batch_max = 500L, wait = Sys.sleep) {
  d <- bulk_run_dir(dir, model, scenario, variable)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  out <- list()
  missing <- integer()
  read <- character()
  get_batch <- function(b) {
    nm <- batch_name(b)
    f <- file.path(d, paste0(nm, ".nc"))
    fm <- file.path(d, paste0(nm, ".missing"))
    fs <- file.path(d, paste0(nm, ".split"))
    halve <- function() {
      h <- length(b) %/% 2
      get_batch(b[seq_len(h)])
      get_batch(b[-seq_len(h)])
    }
    if (file.exists(paste0(f, ".bad"))) {
      stop("batch ", nm, " of ", model, " ", scenario, " ", variable, " has a kept answer that did not read (",
           f, ".bad): look at it and resolve it before asking again", call. = FALSE)
    }
    if (file.exists(fs)) return(invisible(halve()))
    if (file.exists(fm)) {
      missing <<- c(missing, b)
      return(invisible())
    }
    if (!file.exists(f)) {
      if (!fetch) stop("batch ", nm, " of ", model, " ", scenario, " ", variable, " is not in ", d,
                       " and fetching is off", call. = FALSE)
      body <- jsonlite::toJSON(list(subids = as.character(b), model = model, scenario = scenario,
                                    variable = variable, format = "netcdf"), auto_unbox = TRUE)
      # a one-outlet request still sends an array
      if (length(b) == 1L) body <- sub('"subids":"([0-9]+)"', '"subids":["\\1"]', body)
      tmp <- paste0(f, ".tmp")
      code <- 0L
      for (try in 1:3) {
        r <- polite_request(paste0(host, "/hydromosaic/bulk-downloads"), tmp, f_log, paste(model, scenario, variable),
                            length(b), basename(f), body = as.character(body), wait = wait)
        code <- r$code
        if (code == 422L) break
        if (code == 200L) {
          # a 200 that does not read is the same answer next time: kept to look at, never asked again
          ok <- tryCatch({
            nc_read(tmp, variable)
            TRUE
          }, error = function(e) conditionMessage(e))
          if (isTRUE(ok)) break
          bad <- paste0(f, ".bad")
          file.rename(tmp, bad)
          stop("batch ", nm, " of ", model, " ", scenario, " ", variable, " answered 200 with a file that does not read (",
               ok, "); kept as ", bad, call. = FALSE)
        }
        code <- -1L
        if (try < 3L) wait(try * 30)
      }
      if (code == 200L) {
        if (!file.rename(tmp, f)) stop("could not move ", f, " into place", call. = FALSE)
      } else {
        unlink(tmp)
        if (code == 422L && length(b) == 1L) {
          writeLines("", fm)
          missing <<- c(missing, b)
          return(invisible())
        }
        if (code != 422L) stop("bulk download failed for ", nm, " of ", model, " ", scenario, call. = FALSE)
        writeLines("", fs)
        return(invisible(halve()))
      }
    }
    x <- nc_read(f, variable)
    if (!setequal(x$ids, b)) stop(f, " holds other outlets than its batch", call. = FALSE)
    out[[length(out) + 1]] <<- x
    read <<- c(read, f)
  }
  for (b in bulk_batches(ids, served, batch_max)) get_batch(b)
  list(series = out, missing = sort(missing), files = sort(read))
}

# The bulk files among `files` (each read for the run `what`, "<model> <scenario> <variable>")
# with no 200 row for that run and file name in the fetch log `log` at or after `after`: files
# that reached the cache some other way. A batch name repeats across runs, so the run is matched.
bulk_unlogged <- function(files, what, log, after) {
  stopifnot(length(files) == length(what))
  if (!length(files)) return(character())
  if (is.null(log) || !nrow(log)) return(files)
  t <- as.POSIXct(log$utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  if (anyNA(t)) stop("the fetch log holds an unreadable time", call. = FALSE)
  ok <- paste(log$what, log$file, sep = "\r")[log$code == "200" & t >= after]
  files[!paste(what, basename(files), sep = "\r") %in% ok]
}

# A bulk series checked against each outlet's listing row for its run: the days the listing
# names, both ends, and none missing. `li` is a function of an outlet id giving its listing.
# For a file read as hours under a days label (nc_read()'s time_note), the listing's end may
# carry the same mislabel, start + 24 (n - 1) days: PCIC's coast listing of PNWNAmet's water_temp
# ends 3461-12-25 (read 2026-12-17). Its start and count must still match.
check_days <- function(x, li, model, scenario, variable) {
  if (any(diff(x$dates) != 1)) stop("a ", model, " ", scenario, " ", variable, " series leaves a gap", call. = FALSE)
  ends <- max(x$dates)
  if (!is.null(x$time_note) && !is.na(x$time_note)) ends <- c(ends, min(x$dates) + 24 * (length(x$dates) - 1L))
  for (j in seq_along(x$ids)) {
    l <- li(x$ids[j])
    l <- l[l$model == model & l$scenario == scenario & l$variable == variable, ]
    if (nrow(l) != 1L || l$num_times != length(x$dates) || as.Date(l$start_time) != min(x$dates) ||
          !as.Date(l$end_time) %in% ends) {
      stop("outlet ", x$ids[j], "'s ", model, " ", scenario, " ", variable, " series is not its listing's",
           call. = FALSE)
    }
  }
  invisible(x)
}
