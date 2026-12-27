# Helpers for scripts/scenario_basis.R (#169, #241). The generic reader (listings, the request
# log, the rule-registration guards and the lock) is scripts/channel_scale_lib.R, sourced here,
# which took them over from this file in #240; what stays is scenario-basis's own: the long
# fetch's pacing of the gridded reads and its retries, and rule 4. The channel-scale pilot
# (scripts/channel_scale_pilot.R) keeps its own copies, because its tracked report names its
# script's commit.
source("scripts/channel_scale_lib.R", local = TRUE)

# PCIC's domain of a sub-basin outlet, from its subid's prefix (the pilot's)
domain_of <- function(subid) {
  p <- subid %/% 1e6
  ifelse(p >= 200, "Peace", ifelse(p <= 4, "Fraser", ifelse(p <= 6, "Columbia", "Coast")))
}

# The channel-scale pilot report's sites table: site id and its "wet acc" column, as printed.
pilot_wet_acc <- function(lines) {
  h <- grep("^site +HYDAT +PCIC raw +routed pub +balance pub +wet acc", lines)
  stopifnot(length(h) == 1L)
  rows <- lines[(h + 1L):(h + 6L)]
  f <- strsplit(trimws(rows), " +")
  stats::setNames(vapply(f, `[`, "", 6L), vapply(f, `[`, "", 1L))
}

# Parity: each site's annual flow, printed at two decimals, must equal the pilot's.
parity_lines <- function(q, lines) {
  want <- pilot_wet_acc(lines)
  if (!all(names(q) %in% names(want))) stop("a parity site is not in the pilot's sites table", call. = FALSE)
  got <- sprintf("%.2f", q)
  bad <- got != want[names(q)]
  if (any(bad)) {
    stop("PNWNAmet's accumulated annual flow is not the pilot's at ",
         paste0(names(q)[bad], " (", got[bad], " against ", want[names(q)][bad], ")", collapse = ", "),
         call. = FALSE)
  }
  sprintf("  %-10s %10s m3/s  pilot's wet acc %10s  equal", names(q), got, want[names(q)])
}

# The pilot report's count of scored gauges with an outlet in a domain (its Domains table).
pilot_with_outlet <- function(lines, domain) {
  h <- grep("^## Domains", lines)
  stopifnot(length(h) == 1L)
  row <- grep(paste0("^", domain, " "), lines[(h + 1L):(h + 6L)], value = TRUE)
  stopifnot(length(row) == 1L)
  as.integer(strsplit(trimws(row), " +")[[1]][3])
}

# Outlet ids and days of a pilot bulk NetCDF (its nc_read(), ids only)
nc_ids <- function(f) {
  nc <- ncdf4::nc_open(f)
  on.exit(ncdf4::nc_close(nc))
  as.integer(trimws(ncdf4::ncvar_get(nc, "basin_name")))
}

# ---- the long fetch (#241) ----------------------------------------------------------------------
# A request that got no answer, or a 5xx other than 503, is asked again after these waits, then
# stops the run. A 429 or 503 is waited on by the reader of each path.
retry_secs <- c(30, 60, 120)
transient <- function(code) length(code) == 1L && (code == 0L || (code >= 500L && code < 600L && code != 503L))

fetch_state <- new.env()
fetch_state$not_found <- integer()   # outlets whose listing was answered 404, in a row

# every logged request's status is kept for the caller: listing() does not return it
shared_fetch_log <- fetch_log
fetch_log <- function(f_log, host, what, n, code, bytes, secs, file) {
  fetch_state$code <- code
  shared_fetch_log(f_log, host, what, n, code, bytes, secs, file)
}

# ---- the gridded reads (/data/) -----------------------------------------------------------------
# wet_pcic_fetch() makes them: the package's own code is left alone, and a fetching run puts
# paced_http_disk() in place of its transport (install_paced_transport()).

# one GET to a file as wet:::wet_http_disk() makes it, with the shared reader's user agent
agent_http_disk <- function(url, path, timeout) {
  h <- curl::new_handle(useragent = pcic_user_agent, followlocation = TRUE, timeout = timeout,
                        connecttimeout = 60, failonerror = FALSE)
  res <- curl::curl_fetch_disk(url, path, handle = h)
  ra <- suppressWarnings(as.numeric(curl::parse_headers_list(res$headers)[["retry-after"]]))
  list(status = as.integer(res$status_code),
       retry_after = if (length(ra) == 1L && is.finite(ra) && ra >= 0) ra else NA_real_)
}

# the lock, and pcic_pause from the end of this process's previous request (of either path), before
# every gridded request, a retry on a 429 or 503 included
paced_http_disk <- function(url, path, timeout, send = agent_http_disk, wait = Sys.sleep) {
  pcic_lock_hold()
  if (!is.null(pcic_lock_state$last)) {
    gap <- pcic_pause - as.numeric(difftime(Sys.time(), pcic_lock_state$last, units = "secs"))
    if (gap > 0) wait(gap)
  }
  on.exit(pcic_lock_state$last <- Sys.time())
  send(url, path, timeout)
}

install_paced_transport <- function() utils::assignInNamespace("wet_http_disk", paced_http_disk, ns = "wet")

# One year of a gridded run by wet_pcic_fetch(), every request logged. A transient failure is asked
# again; a 200 that is not NetCDF, or holds other days, is not.
gridded_fetch <- function(v, bbox, y, run, dir, f_log, wait = Sys.sleep) {
  # taken here, so a refusal is raised as itself: raised inside the transport it would be logged as
  # requests that got no answer, and asked again
  pcic_lock_hold()
  what <- paste(run, v, y)
  code <- integer()
  old <- options(wet.pcic_request_log = function(url, status, bytes, secs) {
    code <<- status
    fetch_log(f_log, "services", what, 1L, status, bytes, secs, sub("\\?.*$", "", basename(url)))
  })
  on.exit(options(old))
  for (k in 0:length(retry_secs)) {
    code <- integer()
    f <- tryCatch(wet::wet_pcic_fetch(v, bbox, sprintf("%d-01-01", y), sprintf("%d-12-31", y), run = run, dir = dir),
                  error = function(e) e)
    if (!inherits(f, "error")) return(f)
    if (!transient(code) || k == length(retry_secs)) stop(f)
    message(what, ": ", conditionMessage(f), "; asked again in ", retry_secs[k + 1L], " s")
    wait(retry_secs[k + 1L])
  }
}

# The cached file of one year, or NA when it is not cached. wet_pcic_fetch() is asked with PCIC's
# base pointed at an address that refuses: a refused connection is a file not in the cache.
gridded_cached <- function(v, bbox, y, run, dir) {
  old <- options(wet.pcic_base = "http://127.0.0.1:9", wet.pcic_request_log = NULL)
  on.exit(options(old))
  tryCatch(wet::wet_pcic_fetch(v, bbox, sprintf("%d-01-01", y), sprintf("%d-12-31", y), run = run, dir = dir),
           curl_error_couldnt_connect = function(e) NA_character_)
}

# ---- the listings of the long fetch -------------------------------------------------------------
# listing() for some 48,000 outlets: no answer, or a 5xx, is asked again (a 429 or 503 is waited
# on inside it, and five refusals in a row still stop). A 404 is cached as "no series" for good,
# so three in a row stop the run and name the files to remove.
listing_retry <- function(subid, dir, f_log, fetch, wait = Sys.sleep) {
  if (file.exists(file.path(dir, paste0(subid, ".json.gz")))) return(listing(subid, dir, f_log, fetch))
  for (k in 0:length(retry_secs)) {
    fetch_state$code <- integer()
    li <- tryCatch(listing(subid, dir, f_log, fetch, wait = wait), error = function(e) e)
    if (!inherits(li, "error")) break
    if (k == length(retry_secs) || !grepl(" answered (0|5[0-9]{2})$", conditionMessage(li))) stop(li)
    message(conditionMessage(li), "; asked again in ", retry_secs[k + 1L], " s")
    wait(retry_secs[k + 1L])
  }
  fetch_state$not_found <- if (identical(as.integer(fetch_state$code), 404L)) {
    c(fetch_state$not_found, subid)
  } else {
    integer()
  }
  if (length(fetch_state$not_found) >= 3L) {
    stop("three listings in a row answered 404 and are cached as \"no series\": check PCIC is serving, then remove ",
         paste(file.path(dir, paste0(fetch_state$not_found, ".json.gz")), collapse = ", "), call. = FALSE)
  }
  li
}

# The listings whose last request in the log answered 404: those an empty "[]" in the cache stands
# for. A 404 removed and asked again with a 200 is not one, and two 404s for one outlet are one.
last_404 <- function(log) {
  if (is.null(log)) return(0L)                        # read_fetch_log() of a root with no log
  q <- log[log$what == "listing", ]
  sum(!duplicated(q$file, fromLast = TRUE) & q$code == 404)
}

# ---- rule 4: what each CMIP6 run lacks against the stored crosswalk -----------------------------
day_pass <- function(li, gcm) {
  s <- as.Date(li$start_time)
  e <- as.Date(li$end_time)
  li$num_times == as.integer(e - s) + 1L & s <= as.Date("1951-01-01") &
    e >= as.Date(if (gcm) "2099-12-31" else "2012-12-31")
}

# `xw`: the crosswalk rows (subid, flag_txt, domain); `ids`: the outlets to read, all of them but
# in a check on a part of the listings; `listing_of(subid)`: that outlet's listing; `pilot_raw`: the
# pilot's bulk cache, whose markers name outlets of the whole crosswalk.
rule4 <- function(xw, ids, listing_of, listing_files, pilot_raw, models, scenarios, domains, every = 1000L) {
  rows <- lapply(seq_along(ids), function(k) {
    if (k %% every == 0L) message(format(Sys.time(), "%H:%M:%S"), " rule 4: ", k, " of ", length(ids), " listings")
    li <- listing_of(ids[k])
    li <- li[li$variable == "streamflow", c("model", "scenario", "start_time", "end_time", "num_times")]
    if (nrow(li)) li$subid <- ids[k] else li$subid <- integer()
    li
  })
  lst <- do.call(rbind, rows)
  key <- paste(lst$subid, lst$model, lst$scenario)
  if (anyDuplicated(key)) {
    stop("two streamflow rows for one run at outlet ", lst$subid[duplicated(key)][1], call. = FALSE)
  }
  listing_md5 <- md5_text(sort(unname(tools::md5sum(listing_files))))
  x <- xw[match(ids, xw$subid), ]
  in_s <- x$flag_txt != "no_series"
  # each outlet's state for a run: "series", "fails the day test" or "none"
  state <- function(model, scenario) {
    li <- lst[lst$model == model & lst$scenario == scenario, ]
    st <- rep("none", nrow(x))
    i <- match(li$subid, x$subid)
    st[i] <- ifelse(day_pass(li, model != "PNWNAmet"), "series", "fails the day test")
    st
  }
  pnw <- state("PNWNAmet", "historical")
  disagree <- x[(pnw == "series") != in_s, c("subid", "domain", "flag_txt")]
  by_domain <- function(which) vapply(domains, function(d) sum(which & x$domain == d), 1L)
  by_flag <- function(which) {
    t <- table(x$flag_txt[which])
    if (length(t)) paste(sprintf("%s %d", names(t), t), collapse = ", ") else "none"
  }
  runs <- expand.grid(model = models, scenario = scenarios, stringsAsFactors = FALSE)
  res <- lapply(seq_len(nrow(runs)), function(r) {
    st <- state(runs$model[r], runs$scenario[r])
    has <- st == "series"
    a <- in_s & !has
    b <- !in_s & has
    a_placed <- a & x$flag_txt == "placed"
    # the listing against the pilot's bulk cache, where the pilot fetched this run
    d <- file.path(pilot_raw, gsub("[^A-Za-z0-9]+", "_", paste(runs$model[r], runs$scenario[r], "streamflow")))
    bulk_bad <- NULL
    if (dir.exists(d)) {
      kept <- unique(unlist(lapply(list.files(d, "\\.nc$", full.names = TRUE), nc_ids)))
      marks <- sub("\\.missing$", "", list.files(d, "\\.missing$"))
      cand <- xw$subid[paste0("b", xw$subid %/% 1e6) %in% unique(sub("_.*$", "", marks))]
      marked <- cand[vapply(cand, batch_name, "") %in% marks]
      if (length(marked) != length(marks)) stop("a missing marker in ", d, " names no single outlet", call. = FALSE)
      kept <- kept[kept %in% ids | !kept %in% xw$subid]
      marked <- marked[marked %in% ids]
      bulk_bad <- as.integer(c(kept[!has[match(kept, x$subid)] %in% TRUE],
                               marked[has[match(marked, x$subid)] %in% TRUE]))
    }
    verdict <- if (!any(a) && !any(b)) {
      "runs as the job stands"
    } else if (!any(a)) {
      "runs on the stored crosswalk"
    } else if (any(a_placed)) {
      "lacks series the crosswalk places"
    } else {
      "lacks series at unplaced outlets only"
    }
    if (length(bulk_bad)) verdict <- sprintf("%s; listing and bulk disagree at %d outlets", verdict, length(bulk_bad))
    a_dom <- by_domain(a)
    out <- data.frame(model = runs$model[r], scenario = runs$scenario[r], a = sum(a), b = sum(b),
                      fails_day = sum(st == "fails the day test"), no_series = sum(!has),
                      stops_job = sum(!has) > 100, a_placed = sum(a_placed),
                      whole_in = paste(domains[a_dom == 0L], collapse = ","), a_flags = by_flag(a),
                      b_flags = by_flag(b), verdict = verdict)
    out$a_domain <- list(a_dom)
    out$b_domain <- list(by_domain(b))
    out$a_placed_domain <- list(by_domain(a_placed))
    out$bulk_bad <- list(bulk_bad)
    out
  })
  list(runs = do.call(rbind, res), disagree = disagree, listing_md5 = listing_md5, n_s = sum(in_s),
       n_none = sum(!ids %in% lst$subid))
}

# the report's lines for rule4()'s result
rule4_lines <- function(r4, domains) {
  r <- r4$runs
  dom <- function(x, d) vapply(x, `[[`, 1L, d)
  in_order <- function(x) vapply(x, function(v) paste(v[domains], collapse = "/"), "")
  c(
    sprintf("listings: md5 of md5s %s", r4$listing_md5),
    sprintf("outlets whose listing holds no streamflow series at all: %d", r4$n_none),
    sprintf("outlets where PNWNAmet's listing and S disagree: %d", nrow(r4$disagree)),
    if (nrow(r4$disagree)) sprintf("  %d %s %s", r4$disagree$subid, r4$disagree$domain, r4$disagree$flag_txt),
    paste("model          scenario             A     B  fails day  no series  >100  A placed  A Fraser  A Coast",
          " A Columbia  A Peace  whole in"),
    sprintf("%-14s %-18s %5d %5d %10d %10d %5s %9d %9d %8d %11d %8d  %s", r$model, r$scenario, r$a, r$b,
            r$fails_day, r$no_series, ifelse(r$stops_job, "yes", "no"), r$a_placed, dom(r$a_domain, "Fraser"),
            dom(r$a_domain, "Coast"), dom(r$a_domain, "Columbia"), dom(r$a_domain, "Peace"), r$whole_in),
    "A by flag and verdict:",
    sprintf("  %-14s %-18s %s; %s", r$model, r$scenario, r$a_flags, r$verdict),
    sprintf("B by PCIC domain (%s) and flag, and A's placed outlets by domain:", paste(domains, collapse = ", ")),
    sprintf("  %-14s %-18s B %s; %s; A placed %s", r$model, r$scenario, in_order(r$b_domain), r$b_flags,
            in_order(r$a_placed_domain)),
    "outlets where the listing and the pilot's bulk answer disagree:",
    sprintf("  %-14s %-18s %s", r$model, r$scenario, vapply(r$bulk_bad, function(x) {
      if (is.null(x)) "no bulk cache for this run" else if (!length(x)) "none" else paste(x, collapse = " ")
    }, ""))
  )
}
