# The long fetch and rule 4 of scripts/scenario_basis_lib.R (#241). No test makes a request: the lib
# is loaded into its own environment with PCIC's host set to an address that refuses, the listing
# transport (h_curl) and the gridded one (wet:::wet_http_disk) stubbed, and the lock in a temporary
# directory. scripts/ is not shipped, so these run under devtools::test() only.
sb_env <- function(env = parent.frame()) {
  root <- testthat::test_path("..", "..")
  testthat::skip_if_not(dir.exists(file.path(root, "scripts")), "scripts/ is not in the installed package")
  testthat::skip_if_not_installed("ncdf4")
  e <- new.env()
  withr::with_dir(root, sys.source("scripts/scenario_basis_lib.R", envir = e))
  # the lib's reader is the one in this environment, so its transport and pause can be replaced
  testthat::expect_identical(environment(e$polite_request), e)
  e$pcic_host <- "http://127.0.0.1:9"
  e$pcic_pause <- 0
  e$calls <- list()
  e$h_curl <- function(url, file, body = NULL, timeout = 1800) stop("a request was made with no stub answer: ", url)
  p <- file.path(withr::local_tempdir(.local_envir = env), "pcic.lock")
  withr::local_options(wet.pcic_lock = p, wet.pcic_base = "http://127.0.0.1:9", .local_envir = env)
  withr::defer(e$pcic_lock_release(), envir = env)
  e
}

listing_body <- function(file, rows = data.frame(model = "PNWNAmet", scenario = "historical", variable = "streamflow",
                                                 start_time = "1950-01-01", end_time = "2012-12-31",
                                                 num_times = 23011L)) {
  writeLines(jsonlite::toJSON(rows), file)
}

# a listing transport answering with `codes` in turn (the last repeats), a listing body on a 200
listing_stub <- function(e, codes) {
  e$h_curl <- function(url, file, body = NULL, timeout = 1800) {
    k <- length(e$calls) + 1L
    e$calls[[k]] <- url
    code <- codes[min(k, length(codes))]
    if (code == 200L) listing_body(file)
    list(code = code, secs = 0, bytes = if (file.exists(file)) file.size(file) else 0, retry_after = NA_real_)
  }
}

bbox <- c(-123, 54, -122.99, 54.01)

nc_year <- function(path, variable = "RUNOFF") {
  days <- seq(as.Date("1981-01-01"), as.Date("1981-12-31"), by = "day")
  r <- terra::rast(nrows = 1, ncols = 1, nlyrs = length(days), xmin = -123.03125, xmax = -122.96875,
                   ymin = 53.96875, ymax = 54.03125, crs = "EPSG:4326")
  terra::values(r) <- seq_along(days)
  terra::time(r) <- days
  terra::writeCDF(r, path, varname = variable, overwrite = TRUE)
}

refused_connection <- function() {
  stop(structure(list(message = "Could not connect to server", call = NULL),
                 class = c("curl_error_couldnt_connect", "curl_error", "error", "condition")))
}

test_that("a gridded request is paced pcic_pause from the previous one and holds the lock", {
  e <- sb_env()
  e$pcic_pause <- 10
  sent <- 0L
  send <- function(url, path, timeout) {
    sent <<- sent + 1L
    list(status = 200L, retry_after = NA_real_)
  }
  waited <- numeric()
  wait <- function(s) waited <<- c(waited, s)
  e$paced_http_disk("u", "p", 1, send = send, wait = wait)
  expect_length(waited, 0L)
  expect_true(dir.exists(getOption("wet.pcic_lock")))
  e$paced_http_disk("u", "p", 1, send = send, wait = wait)
  expect_equal(sent, 2L)
  expect_length(waited, 1L)
  expect_gt(waited, 5)
  expect_lte(waited, 10)
})

test_that("a gridded request is not sent while another reader holds the lock", {
  e <- sb_env()
  lk <- getOption("wet.pcic_lock")
  dir.create(lk)
  writeLines(c("pid 4242", "host elsewhere", "start 2026-12-19T00:00:00Z"), file.path(lk, "owner"))
  sent <- 0L
  expect_error(e$paced_http_disk("u", "p", 1, send = function(...) sent <<- sent + 1L), "one reader at PCIC at a time")
  expect_equal(sent, 0L)
})

test_that("install_paced_transport() puts the paced transport and its user agent under wet_pcic_fetch()", {
  e <- sb_env()
  old <- wet:::wet_http_disk
  withr::defer(utils::assignInNamespace("wet_http_disk", old, ns = "wet"))
  seen <- character()
  e$agent_http_disk <- function(url, path, timeout) {
    seen <<- c(seen, url)
    writeLines("busy", path)
    list(status = 404L, retry_after = NA_real_)
  }
  e$install_paced_transport()
  expect_error(wet_pcic_fetch("RUNOFF", bbox, "1981-01-01", "1981-12-31", dir = withr::local_tempdir()), "HTTP 404")
  expect_length(seen, 1L)
  expect_true(startsWith(seen, "http://127.0.0.1:9"))
  expect_match(e$pcic_user_agent, "^wet \\(\\+https://github.com/NewGraphEnvironment/wet\\)$")
})

test_that("a 5xx or no answer on a gridded year is asked again after 30, 60 and 120 s, each logged", {
  e <- sb_env()
  dir <- withr::local_tempdir()
  f_log <- file.path(dir, "log.tsv")
  calls <- 0L
  waited <- numeric()
  local_mocked_bindings(wet_http_disk = function(url, path, timeout) {
    calls <<- calls + 1L
    if (calls == 2L) stop("Recv failure: Connection was reset")
    writeLines("broken", path)
    list(status = 500L, retry_after = NA_real_)
  })
  expect_message(
    expect_error(e$gridded_fetch("RUNOFF", bbox, 1981, "TPS_gridded_obs_init", dir, f_log,
                                 wait = function(s) waited <<- c(waited, s)), "HTTP 500"),
    "asked again"
  )
  expect_equal(calls, 4L)
  expect_equal(waited, c(30, 60, 120))
  expect_equal(e$read_fetch_log(f_log)$code, c("500", "0", "500", "500"))
})

test_that("a year that follows a 502 is kept", {
  e <- sb_env()
  dir <- withr::local_tempdir()
  calls <- 0L
  local_mocked_bindings(wet_http_disk = function(url, path, timeout) {
    calls <<- calls + 1L
    if (calls == 1L) {
      writeLines("bad gateway", path)
      return(list(status = 502L, retry_after = NA_real_))
    }
    nc_year(path)
    list(status = 200L, retry_after = NA_real_)
  })
  suppressMessages(
    f <- e$gridded_fetch("RUNOFF", bbox, 1981, "TPS_gridded_obs_init", dir, file.path(dir, "log.tsv"),
                         wait = function(s) NULL)
  )
  expect_true(file.exists(f))
  expect_equal(calls, 2L)
})

test_that("a 200 that is not NetCDF, or a 404, is not asked again", {
  e <- sb_env()
  dir <- withr::local_tempdir()
  for (answer in list(list(status = 200L, body = "<html>"), list(status = 404L, body = "no"))) {
    calls <- 0L
    local_mocked_bindings(wet_http_disk = function(url, path, timeout) {
      calls <<- calls + 1L
      writeLines(answer$body, path)
      list(status = answer$status, retry_after = NA_real_)
    })
    expect_error(e$gridded_fetch("RUNOFF", bbox, 1981, "TPS_gridded_obs_init", dir, file.path(dir, "log.tsv"),
                                 wait = function(s) stop("waited")), "NetCDF|404")
    expect_equal(calls, 1L)
  }
})

test_that("gridded_cached gives the cached file, or NA from a refused connection, and asks nothing else", {
  e <- sb_env()
  dir <- withr::local_tempdir()
  local_mocked_bindings(wet_http_disk = function(url, path, timeout) {
    expect_true(startsWith(url, "http://127.0.0.1:9"))
    refused_connection()
  })
  expect_identical(e$gridded_cached("RUNOFF", bbox, 1981, "TPS_gridded_obs_init", dir), NA_character_)
  ix <- wet_pcic_index(bbox, "1981-01-01", "1981-12-31")
  f <- file.path(dir, sprintf("TPS_gridded_obs_init_RUNOFF_t%d-%d_y%d-%d_x%d-%d.nc", ix$time[1], ix$time[2],
                              ix$lat[1], ix$lat[2], ix$lon[1], ix$lon[2]))
  file.create(f)
  expect_identical(e$gridded_cached("RUNOFF", bbox, 1981, "TPS_gridded_obs_init", dir), f)
  local_mocked_bindings(wet_http_disk = function(url, path, timeout) stop("some other failure"))
  expect_error(e$gridded_cached("RUNOFF", bbox, 1982, "TPS_gridded_obs_init", dir), "some other failure")
})

test_that("with fetching off, listing_retry() makes no request", {
  e <- sb_env()
  listing_stub(e, 200L)
  dir <- withr::local_tempdir()
  expect_error(
    e$listing_retry(1000001L, dir, file.path(dir, "log.tsv"), fetch = FALSE, wait = function(s) stop("waited")),
    "fetching is off"
  )
  expect_length(e$calls, 0L)
})

test_that("a listing answered 500, or not at all, is asked again; one answered 422 is not", {
  e <- sb_env()
  listing_stub(e, c(500L, 0L, 200L))
  dir <- withr::local_tempdir()
  waited <- numeric()
  wait <- function(s) waited <<- c(waited, s)
  li <- suppressMessages(e$listing_retry(1000001L, dir, file.path(dir, "log.tsv"), TRUE, wait = wait))
  expect_equal(li$model, "PNWNAmet")
  expect_equal(waited, c(30, 60))
  expect_length(e$calls, 3L)

  e$calls <- list()
  listing_stub(e, 422L)
  expect_error(e$listing_retry(1000002L, dir, file.path(dir, "log.tsv"), TRUE, wait = function(s) stop("waited")),
               "answered 422")
  expect_length(e$calls, 1L)
})

test_that("a listing refused five times is not retried again by listing_retry()", {
  e <- sb_env()
  listing_stub(e, 429L)
  dir <- withr::local_tempdir()
  expect_error(e$listing_retry(1000001L, dir, file.path(dir, "log.tsv"), TRUE, wait = function(s) NULL),
               "refused five times")
  expect_length(e$calls, 5L)
})

test_that("three listings in a row answered 404 stop the run and name their files; a 200 resets the count", {
  e <- sb_env()
  dir <- withr::local_tempdir()
  f_log <- file.path(dir, "log.tsv")
  ask <- function(id) e$listing_retry(id, dir, f_log, TRUE, wait = function(s) NULL)
  listing_stub(e, 404L)
  ask(1L)
  ask(2L)
  listing_stub(e, 200L)
  e$calls <- list()
  ask(3L)
  listing_stub(e, 404L)
  ask(4L)
  ask(5L)
  ask(1L)   # cached: not a request, so it does not count
  err <- tryCatch(ask(6L), error = conditionMessage)
  expect_match(err, "three listings in a row answered 404")
  for (id in 4:6) expect_match(err, paste0(id, ".json.gz"), fixed = TRUE)
  expect_no_match(err, "/3.json.gz", fixed = TRUE)
})

test_that("last_404() counts the listings still answered 404, not the 404 requests", {
  e <- sb_env()
  log <- data.frame(what = c("listing", "listing", "listing", "listing", "listing", "run RUNOFF 1981"),
                    code = c(404L, 404L, 200L, 404L, 404L, 404L),
                    file = c("1.json.gz", "2.json.gz", "2.json.gz", "3.json.gz", "3.json.gz", "x.nc"))
  expect_equal(e$last_404(log), 2L)                  # 1 and 3: 2 was asked again, and 3 is one listing
  expect_equal(e$last_404(log[0, ]), 0L)
  expect_equal(e$last_404(NULL), 0L)
})

# ---- rule 4 -------------------------------------------------------------------------------------
# Five outlets: 1000001 (Fraser, placed), 5000001 (Columbia, placed), 8000001 (Coast, placed),
# 9000001 (Coast, no_series) and 2000001 is Peace (200000000 and up). GCM "g" lacks a placed series at
# the coast and has one outside S.
r4_case <- function(e) {
  ids <- c(1000001L, 5000001L, 8000001L, 9000001L, 200000001L)
  xw <- data.frame(subid = ids, flag_txt = c("placed", "placed", "placed", "no_series", "placed"),
                   domain = e$domain_of(ids))
  row <- function(model, scenario, end, n) {
    data.frame(model = model, scenario = scenario, variable = "streamflow", start_time = "1950-01-01", end_time = end,
               num_times = n)
  }
  pnw <- row("PNWNAmet", "historical", "2012-12-31", 23011L)
  g <- row("g", "historical, ssp245", "2099-12-31", 54787L)
  none <- pnw[0, ]
  listings <- list(rbind(pnw, g), rbind(pnw, g), pnw, rbind(none, g),
                   rbind(pnw, row("g", "historical, ssp245", "2099-12-31", 100L)))
  names(listings) <- ids
  list(ids = ids, xw = xw, listing_of = function(id) listings[[as.character(id)]])
}

test_that("rule 4 reports A, B and placed A by domain and flag, and the listing and bulk disagreements", {
  e <- sb_env()
  x <- r4_case(e)
  f <- withr::local_tempfile()
  writeLines("x", f)
  raw <- withr::local_tempdir()
  d <- file.path(raw, "g_historical_ssp245_streamflow")
  dir.create(d)
  writeLines("", file.path(d, paste0(e$batch_name(1000001L), ".missing")))   # marked missing, but listed with a series
  res <- e$rule4(x$xw, x$ids, x$listing_of, f, raw, "g", "historical, ssp245",
                 c("Fraser", "Coast", "Columbia", "Peace"))
  r <- res$runs
  expect_equal(r$a, 2L)                                                     # 8000001 (none) and 200000001 (fails)
  expect_equal(r$fails_day, 1L)
  expect_equal(r$b, 1L)                                                     # 9000001, outside S
  expect_equal(unname(r$a_domain[[1]]), c(0L, 1L, 0L, 1L))
  expect_equal(unname(r$b_domain[[1]]), c(0L, 1L, 0L, 0L))
  expect_equal(unname(r$a_placed_domain[[1]]), c(0L, 1L, 0L, 1L))
  expect_equal(r$a_flags, "placed 2")
  expect_equal(r$b_flags, "no_series 1")
  expect_equal(r$whole_in, "Fraser,Columbia")
  expect_equal(r$bulk_bad[[1]], 1000001L)
  expect_match(r$verdict, "^lacks series the crosswalk places; listing and bulk disagree at 1 outlets$")
  expect_equal(res$n_s, 4L)
  expect_equal(nrow(res$disagree), 0L)
  expect_equal(res$n_none, 0L)
})

test_that("rule 4 counts, and its report prints, the outlets whose listing holds no streamflow series", {
  e <- sb_env()
  x <- r4_case(e)
  f <- withr::local_tempfile()
  writeLines("x", f)
  dom <- c("Fraser", "Coast", "Columbia", "Peace")
  empty <- function(id) if (id %in% x$ids[c(2, 4)]) x$listing_of(x$ids[3])[0, ] else x$listing_of(id)
  res <- e$rule4(x$xw, x$ids, empty, f, withr::local_tempdir(), "g", "historical, ssp245", dom)
  expect_equal(res$n_none, 2L)
  expect_in("outlets whose listing holds no streamflow series at all: 2", e$rule4_lines(res, dom))
})

test_that("rule 4's report has a row per run in each of its tables, with the counts by domain", {
  e <- sb_env()
  x <- r4_case(e)
  f <- withr::local_tempfile()
  writeLines("x", f)
  dom <- c("Fraser", "Coast", "Columbia", "Peace")
  res <- e$rule4(x$xw, x$ids, x$listing_of, f, withr::local_tempdir(), c("g", "h"),
                 c("historical, ssp245", "historical, ssp585"), dom)
  l <- e$rule4_lines(res, dom)
  # four runs, each once in the main table and once under each of the three headings after it
  for (run in c("g +historical, ssp245", "h +historical, ssp245", "g +historical, ssp585", "h +historical, ssp585")) {
    expect_length(grep(run, l), 4L)
  }
  row <- l[grep("^g +historical, ssp245", l)]
  expect_match(row, "^g +historical, ssp245 +2 +1 +1 +2 +no +2 +0 +1 +0 +1  Fraser,Columbia$")
  expect_true(any(grepl("B 0/1/0/0; no_series 1; A placed 0/1/0/1$", l)))
  expect_true(any(grepl("no bulk cache for this run$", l)))
})

test_that("rule 4 keeps a run with no bulk cache apart from one that agrees, over part of the outlets", {
  e <- sb_env()
  x <- r4_case(e)
  f <- withr::local_tempfile()
  writeLines("x", f)
  raw <- withr::local_tempdir()
  d <- file.path(raw, "g_historical_ssp245_streamflow")
  dir.create(d)
  # a marker for an outlet outside the part read is not a disagreement
  writeLines("", file.path(d, paste0(e$batch_name(8000001L), ".missing")))
  res <- e$rule4(x$xw, x$ids[1:2], x$listing_of, f, raw, c("g", "h"), "historical, ssp245", "Fraser")
  expect_identical(res$runs$bulk_bad[[1]], integer())
  expect_null(res$runs$bulk_bad[[2]])
  expect_equal(res$runs$verdict[1], "runs as the job stands")
})
