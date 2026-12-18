# The shared hydromosaic reader (scripts/channel_scale_lib.R, #240): the fetch switch, the lock
# and domain batching. Every request goes to a stubbed transport (h_curl replaced in the lib's
# environment); none reaches PCIC. scripts/ is not shipped, so these run under devtools::test()
# only.
cs_env <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  testthat::skip_if_not_installed("ncdf4")
  e <- new.env()
  sys.source(file.path(scripts, "channel_scale_lib.R"), envir = e)
  e$calls <- list()
  e$pcic_pause <- 0   # the pacing test sets its own
  e$h_curl <- function(url, file, body = NULL, timeout = 1800) {
    stop("a request was made with no stub answer: ", url)
  }
  e
}

# A stub transport: each call is recorded, and `answer(url, body, k)` returns list(code, write,
# retry_after), where `write(file)` writes the body.
stub <- function(e, answer) {
  e$h_curl <- function(url, file, body = NULL, timeout = 1800) {
    k <- length(e$calls) + 1L
    e$calls[[k]] <- list(url = url, body = body)
    a <- answer(url, body, k)
    if (!is.null(a$write)) a$write(file)
    list(code = a$code, secs = 0, bytes = if (file.exists(file)) file.size(file) else 0,
         retry_after = if (is.null(a$retry_after)) NA_real_ else a$retry_after)
  }
}

# a hydromosaic-shaped bulk NetCDF: basin_name[outlet] as text, water_temp[outlet, time]
write_nc <- function(file, ids, domain, days = 3L, variable = "water_temp", units = "days since 1950-01-01",
                     step = 1) {
  d_out <- ncdf4::ncdim_def("outlet", "", seq_along(ids), create_dimvar = FALSE)
  d_chr <- ncdf4::ncdim_def("nchar", "", 1:12, create_dimvar = FALSE)
  d_t <- ncdf4::ncdim_def("time", units, step * (0:(days - 1L)), calendar = "gregorian")
  v_b <- ncdf4::ncvar_def("basin_name", "", list(d_chr, d_out), prec = "char")
  v_w <- ncdf4::ncvar_def(variable, "degC", list(d_out, d_t), missval = -9999, prec = "double")
  nc <- ncdf4::nc_create(file, list(v_b, v_w))
  ncdf4::ncvar_put(nc, v_b, as.character(ids))
  ncdf4::ncvar_put(nc, v_w, matrix(seq_len(length(ids) * days), length(ids)))
  ncdf4::ncatt_put(nc, 0, "domain", domain)
  ncdf4::nc_close(nc)
}

listing_json <- function(file) {
  writeLines(jsonlite::toJSON(data.frame(model = "PNWNAmet", scenario = "historical", variable = "water_temp",
                                         start_time = "1950-01-01", end_time = "1950-01-03", num_times = 3L)), file)
}

local_lock <- function(env = parent.frame()) {
  p <- file.path(withr::local_tempdir(.local_envir = env), "pcic.lock")
  withr::local_options(wet.pcic_lock = p, .local_envir = env)
  p
}

test_that("with fetching off, a listing not in the cache stops and asks nothing", {
  e <- cs_env()
  local_lock()
  stub(e, function(url, body, k) list(code = 200L, write = listing_json))
  dir <- withr::local_tempdir()
  expect_error(e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = FALSE), "fetching is off")
  expect_length(e$calls, 0L)
  expect_false(file.exists(file.path(dir, "log.tsv")))
})

test_that("with fetching on, a listing is asked once, logged, cached and read without a request", {
  e <- cs_env()
  lk <- local_lock()
  stub(e, function(url, body, k) list(code = 200L, write = listing_json))
  dir <- withr::local_tempdir()
  f_log <- file.path(dir, "log.tsv")
  li <- e$listing(1000001L, dir, f_log, fetch = TRUE)
  expect_equal(li$variable, "water_temp")
  expect_length(e$calls, 1L)
  expect_match(e$calls[[1]]$url, "/hydromosaic/outlets/1000001/timeseries$")
  expect_equal(nrow(e$read_fetch_log(f_log)), 1L)
  expect_true(dir.exists(lk))
  e$listing(1000001L, dir, f_log, fetch = TRUE)
  expect_length(e$calls, 1L)
  e$pcic_lock_release()
  expect_false(dir.exists(lk))
})

test_that("a 429 is waited on for its Retry-After, then asked again", {
  e <- cs_env()
  local_lock()
  stub(e, function(url, body, k) if (k == 1L) list(code = 429L, retry_after = 7) else list(code = 200L, write = listing_json))
  waited <- numeric()
  dir <- withr::local_tempdir()
  e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = TRUE, wait = function(s) waited <<- c(waited, s))
  expect_equal(waited, 7)
  expect_length(e$calls, 2L)
  expect_equal(e$read_fetch_log(file.path(dir, "log.tsv"))$code, c("429", "200"))
})

test_that("a 200 that is not a listing is refused, not cached", {
  e <- cs_env()
  local_lock()
  stub(e, function(url, body, k) list(code = 200L, write = function(f) writeLines("<html>busy</html>", f)))
  dir <- withr::local_tempdir()
  expect_error(e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = TRUE), "no listing in it")
  expect_false(file.exists(file.path(dir, "1000001.json.gz")))
})

test_that("listing_seed copies the pilot's listings, gzipped, with no request", {
  e <- cs_env()
  from <- withr::local_tempdir()
  dir <- withr::local_tempdir()
  listing_json(file.path(from, "1000001.json"))
  expect_equal(e$listing_seed(c(1000001L, 1000002L), dir, from), 1000001L)
  expect_equal(e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = FALSE)$model, "PNWNAmet")
  expect_length(e$calls, 0L)
})

test_that("with fetching off, a bulk batch not in the cache stops and asks nothing", {
  e <- cs_env()
  local_lock()
  dir <- withr::local_tempdir()
  expect_error(e$bulk(c(5000001L, 5000002L), "PNWNAmet", "historical", "water_temp", dir, file.path(dir, "log.tsv"),
                      fetch = FALSE), "fetching is off")
  expect_length(e$calls, 0L)
})

test_that("bulk batches by served domain, one request each, and reuses the kept files", {
  e <- cs_env()
  local_lock()
  served <- c(`5000001` = "Columbia", `5000002` = "Kettle", `5000003` = "Columbia", `9000001` = "BCCOAST")
  stub(e, function(url, body, k) {
    ids <- as.integer(jsonlite::fromJSON(body)$subids)
    dom <- unique(served[as.character(ids)])
    if (length(dom) != 1L) return(list(code = 422L))
    list(code = 200L, write = function(f) write_nc(f, ids, dom))
  })
  dir <- withr::local_tempdir()
  b <- e$bulk(c(5000001L, 5000002L, 5000003L, 9000001L), "PNWNAmet", "historical", "water_temp", dir,
              file.path(dir, "log.tsv"), fetch = TRUE, served = served)
  expect_length(e$calls, 3L)
  expect_setequal(lapply(e$calls, function(x) sort(as.integer(jsonlite::fromJSON(x$body)$subids))),
                  list(c(5000001L, 5000003L), 5000002L, 9000001L))
  expect_setequal(unlist(lapply(b$series, `[[`, "ids")), c(5000001L, 5000002L, 5000003L, 9000001L))
  expect_equal(vapply(b$series, `[[`, "", "domain")[order(vapply(b$series, function(x) x$ids[1], 1L))],
               c("Columbia", "Kettle", "BCCOAST"))
  e$bulk(c(5000001L, 5000002L, 5000003L, 9000001L), "PNWNAmet", "historical", "water_temp", dir,
         file.path(dir, "log.tsv"), fetch = FALSE, served = served)
  expect_length(e$calls, 3L)
})

test_that("an outlet of a mixed prefix with no known domain is halved on a 422 and the split kept", {
  e <- cs_env()
  local_lock()
  truth <- c(`5000001` = "Columbia", `5000002` = "Kettle")
  stub(e, function(url, body, k) {
    ids <- as.integer(jsonlite::fromJSON(body)$subids)
    dom <- unique(truth[as.character(ids)])
    if (length(dom) != 1L) return(list(code = 422L))
    list(code = 200L, write = function(f) write_nc(f, ids, dom))
  })
  dir <- withr::local_tempdir()
  served <- c(`5000100` = "Columbia", `5000200` = "Kettle")   # prefix 5 is mixed: nothing inferred
  expect_equal(e$batch_key(c(5000001L, 5000002L), served), c("prefix 5", "prefix 5"))
  b <- e$bulk(c(5000001L, 5000002L), "PNWNAmet", "historical", "water_temp", dir, file.path(dir, "log.tsv"),
              fetch = TRUE, served = served)
  expect_length(e$calls, 3L)
  expect_equal(length(list.files(dir, "[.]split$", recursive = TRUE)), 1L)
  e$calls <- list()
  e$bulk(c(5000001L, 5000002L), "PNWNAmet", "historical", "water_temp", dir, file.path(dir, "log.tsv"),
         fetch = FALSE, served = served)
  expect_length(e$calls, 0L)
})

test_that("batch_key infers a domain from a prefix whose known outlets share one", {
  e <- cs_env()
  served <- c(`8000001` = "BCCOAST", `9000001` = "BCCOAST", `5000001` = "Columbia", `5000002` = "Kettle")
  expect_equal(e$batch_key(c(8000001L, 8000002L, 5000003L, 3000001L), served), c("BCCOAST", "BCCOAST", "prefix 5", "prefix 3"))
  expect_length(e$bulk_batches(c(8000002L, 9000002L), served), 1L)   # two prefixes of one served domain: one batch
})

test_that("bulk_plan counts the batches not in the cache", {
  e <- cs_env()
  dir <- withr::local_tempdir()
  served <- c(`9000001` = "BCCOAST", `9000002` = "BCCOAST", `2000001` = "Fraser")
  expect_length(e$bulk_plan(c(9000001L, 9000002L, 2000001L), "PNWNAmet", "historical", "water_temp", dir, served), 2L)
  d <- e$bulk_run_dir(dir, "PNWNAmet", "historical", "water_temp")
  dir.create(d, recursive = TRUE)
  writeLines("", file.path(d, paste0(e$batch_name(2000001L), ".missing")))
  expect_length(e$bulk_plan(c(9000001L, 9000002L, 2000001L), "PNWNAmet", "historical", "water_temp", dir, served), 1L)
})

test_that("the lock refuses a live holder on this host and any holder on another", {
  e <- cs_env()
  lk <- local_lock()
  dir.create(lk)
  writeLines(c("pid 4242", paste("host", Sys.info()[["nodename"]]), "start 2026-12-17T00:00:00Z"), file.path(lk, "owner"))
  expect_error(e$pcic_lock_hold(lk, alive = function(pid) TRUE), "held by pid 4242 on this host")
  writeLines(c("pid 4242", "host elsewhere", "start 2026-12-17T00:00:00Z"), file.path(lk, "owner"))
  expect_error(e$pcic_lock_hold(lk, alive = function(pid) FALSE), "held by pid 4242 on elsewhere")
  expect_true(dir.exists(lk))
})

test_that("a lock left by a process that is gone is removed, with a message, and taken", {
  e <- cs_env()
  lk <- local_lock()
  dir.create(lk)
  writeLines(c("pid 4242", paste("host", Sys.info()[["nodename"]]), "start 2026-12-17T00:00:00Z"), file.path(lk, "owner"))
  expect_message(e$pcic_lock_hold(lk, alive = function(pid) FALSE), "which is gone: removed")
  expect_true(any(grepl(paste0("^pid ", Sys.getpid(), "$"), readLines(file.path(lk, "owner")))))
  e$pcic_lock_release()
  expect_false(dir.exists(lk))
})

test_that("a request is not made while another reader holds the lock", {
  e <- cs_env()
  lk <- local_lock()
  dir.create(lk)
  writeLines(c("pid 4242", "host elsewhere", "start 2026-12-17T00:00:00Z"), file.path(lk, "owner"))
  stub(e, function(url, body, k) list(code = 200L, write = listing_json))
  dir <- withr::local_tempdir()
  expect_error(e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = TRUE), "one reader at PCIC at a time")
  expect_length(e$calls, 0L)
})

test_that("check_days holds a series to its listing's days", {
  e <- cs_env()
  f <- withr::local_tempfile(fileext = ".nc")
  write_nc(f, c(9000001L, 9000002L), "BCCOAST")
  x <- e$nc_read(f, "water_temp")
  li <- function(id) data.frame(model = "PNWNAmet", scenario = "historical", variable = "water_temp",
                                start_time = "1950-01-01", end_time = "1950-01-03", num_times = 3L)
  expect_silent(e$check_days(x, li, "PNWNAmet", "historical", "water_temp"))
  bad <- function(id) transform(li(id), num_times = 4L)
  expect_error(e$check_days(x, bad, "PNWNAmet", "historical", "water_temp"), "not its listing's")
})

test_that("requests are paced at least pcic_pause seconds apart, the first not delayed", {
  e <- cs_env()
  local_lock()
  e$pcic_pause <- 10
  stub(e, function(url, body, k) list(code = 200L, write = listing_json))
  waited <- numeric()
  dir <- withr::local_tempdir()
  w <- function(s) waited <<- c(waited, s)
  e$listing(1000001L, dir, file.path(dir, "log.tsv"), fetch = TRUE, wait = w)
  expect_length(waited, 0L)
  e$listing(1000002L, dir, file.path(dir, "log.tsv"), fetch = TRUE, wait = w)
  expect_length(waited, 1L)
  expect_gt(waited, 5)
  expect_lte(waited, 10)
  expect_match(e$pcic_user_agent, "^wet \\(\\+https://github.com/NewGraphEnvironment/wet\\)$")
})

test_that("a 200 whose file does not read is kept as .bad, stops the run and is not asked again", {
  e <- cs_env()
  local_lock()
  stub(e, function(url, body, k) list(code = 200L, write = function(f) writeLines("not a netcdf", f)))
  dir <- withr::local_tempdir()
  expect_error(e$bulk(9000001L, "PNWNAmet", "historical", "water_temp", dir, file.path(dir, "log.tsv"), fetch = TRUE,
                      served = c(`9000001` = "BCCOAST")), "answered 200 with a file that does not read")
  expect_length(e$calls, 1L)
  expect_length(list.files(dir, "[.]nc[.]bad$", recursive = TRUE), 1L)
  expect_length(list.files(dir, "[.]nc$", recursive = TRUE), 0L)
  expect_error(e$bulk(9000001L, "PNWNAmet", "historical", "water_temp", dir, file.path(dir, "log.tsv"), fetch = TRUE,
                      served = c(`9000001` = "BCCOAST")), "kept answer that did not read")
  expect_length(e$calls, 1L)
})

test_that("nc_read takes a time axis in days, or in hours of whole days, and refuses anything else", {
  e <- cs_env()
  f <- withr::local_tempfile(fileext = ".nc")
  write_nc(f, 9000001L, "Columbia", units = "hours since 1950-01-01 00:00:00", step = 24)
  expect_equal(e$nc_read(f, "water_temp")$dates, as.Date("1950-01-01") + 0:2)
  g <- withr::local_tempfile(fileext = ".nc")
  write_nc(g, 9000001L, "Columbia", units = "hours since 1950-01-01 00:00:00", step = 12)
  expect_error(e$nc_read(g, "water_temp"), "not a whole day of hours")
  h <- withr::local_tempfile(fileext = ".nc")
  write_nc(h, 9000001L, "Columbia", units = "minutes since 1950-01-01")
  expect_error(e$nc_read(h, "water_temp"), "not days or hours")
})

test_that("a days label stepping by 24 is read as hours, noted, and held to the listing", {
  e <- cs_env()
  f <- withr::local_tempfile(fileext = ".nc")
  write_nc(f, 9000001L, "BCCOAST", units = "days since 1950-01-01 00:00:00", step = 24)
  x <- e$nc_read(f, "water_temp")
  expect_equal(x$dates, as.Date("1950-01-01") + 0:2)
  expect_equal(x$time_note, "labelled days, counted in hours")
  li <- function(id) data.frame(model = "PNWNAmet", scenario = "historical", variable = "water_temp",
                                start_time = "1950-01-01", end_time = "1950-01-03", num_times = 3L)
  expect_silent(e$check_days(x, li, "PNWNAmet", "historical", "water_temp"))
  # a listing whose end carries the same mislabel (1950-01-01 + 48 days) passes for a noted file
  li_mis <- function(id) transform(li(id), end_time = "1950-02-18")
  expect_silent(e$check_days(x, li_mis, "PNWNAmet", "historical", "water_temp"))
  expect_error(e$check_days(x, function(id) transform(li(id), end_time = "1950-02-19"), "PNWNAmet", "historical",
                            "water_temp"), "not its listing's")
  g <- withr::local_tempfile(fileext = ".nc")
  write_nc(g, 9000001L, "Fraser")
  xg <- e$nc_read(g, "water_temp")
  expect_true(is.na(xg$time_note))
  # the mislabelled end is no excuse for a file read as labelled
  expect_error(e$check_days(xg, li_mis, "PNWNAmet", "historical", "water_temp"), "not its listing's")
  h <- withr::local_tempfile(fileext = ".nc")
  write_nc(h, 9000001L, "BCCOAST", units = "days since 1950-01-01 00:00:00", step = 2)
  expect_error(e$check_days(e$nc_read(h, "water_temp"), li, "PNWNAmet", "historical", "water_temp"), "gap")
})

test_that("bulk_unlogged names a file with no 200 for its own run after the given time", {
  e <- cs_env()
  log <- data.frame(utc = c("2026-12-17T13:00:00Z", "2026-12-17T14:00:00Z", "2026-12-17T14:00:00Z", "2026-12-17T14:00:00Z"),
                    host = "services", what = c("A h water_temp", "A h water_temp", "B s water_temp", "C s water_temp"),
                    n = "1", code = c("200", "200", "422", "200"), bytes = "1", secs = "1",
                    file = c("old.nc", "b1.nc", "b2.nc", "b3.nc"))
  after <- as.POSIXct("2026-12-17 13:30:00", tz = "UTC")
  files <- c("A/b1.nc", "A/old.nc", "B/b2.nc", "B/b3.nc", "C/b3.nc")
  what <- c("A h water_temp", "A h water_temp", "B s water_temp", "B s water_temp", "C s water_temp")
  # old.nc before the time, b2.nc a 422, B's b3.nc logged only under run C
  expect_equal(e$bulk_unlogged(files, what, log, after), c("A/old.nc", "B/b2.nc", "B/b3.nc"))
  expect_equal(e$bulk_unlogged(files, what, NULL, after), files)
  expect_equal(e$bulk_unlogged(character(), character(), log, after), character())
})
