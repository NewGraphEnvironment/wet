# wet_hydat() against a temporary cache. It downloads nothing (#405), so no test needs the network.
version_file <- function(path, date) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  con <- DBI::dbConnect(RSQLite::SQLite(), path)
  DBI::dbWriteTable(con, "VERSION", data.frame(Version = "1.0", Date = date))
  DBI::dbDisconnect(con)
  invisible(path)
}

test_that("a cached release is returned", {
  cache <- withr::local_tempdir()
  f <- version_file(file.path(cache, "hydat", "20260717", "Hydat.sqlite3"), "2026-07-17 08:08:08")
  expect_equal(wet:::wet_hydat("20260717", cache_dir = cache), f)
  expect_equal(wet:::wet_hydat("20260717", cache_dir = cache, integrity = TRUE), f)
})

test_that("a cached file holding another release is refused", {
  cache <- withr::local_tempdir()
  version_file(file.path(cache, "hydat", "20260717", "Hydat.sqlite3"), "2025-10-14 15:09:54")
  err <- expect_error(wet:::wet_hydat("20260717", cache_dir = cache), "holds HYDAT 20251014, not 20260717")
  # a broken cache is not "unavailable": a live test must fail on it, not skip
  expect_false(inherits(err, "wet_hydat_unavailable"))
})

test_that("a missing release stops and tells a person how to get it (#405)", {
  # tidyhydat's two calls that ask ECCC about or for a HYDAT: neither is made
  if (requireNamespace("tidyhydat", quietly = TRUE)) {
    local_mocked_bindings(hy_remote = function(...) stop("ECCC was asked"),
                          download_hydat = function(...) stop("ECCC was asked"), .package = "tidyhydat")
  }
  cache <- file.path(withr::local_tempdir(), "cache")
  err <- expect_error(wet:::wet_hydat("20261019", cache_dir = cache), class = "wet_hydat_unavailable")
  said <- function(x) expect_match(conditionMessage(err), x, fixed = TRUE)
  # the file, the page to get it from, and that only the newest release is there
  said("Hydat_sqlite3_20261019.zip")
  said("https://collaboration.cmc.ec.gc.ca/cmc/hydrometrics/www/")
  said("only its newest release")
  # what to do with it: the folder first, then the file by its name there
  said("unzip")
  said(file.path(cache, "hydat", "20261019"))
  said(file.path(cache, "hydat", "20261019", "Hydat.sqlite3"))
  # the copy an older release comes from
  said("s3://fresh-bc/hydat/20261019/")
  # nothing is made in the cache
  expect_false(dir.exists(cache))
  # the line to run once on the new file is code that runs the full check on this cache
  line <- grep("integrity = TRUE", strsplit(conditionMessage(err), "\n", fixed = TRUE)[[1]], value = TRUE)
  expect_length(line, 1L)
  checked <- NULL
  local_mocked_bindings(wet_hydat_check = function(f, release, integrity = FALSE) {
    checked <<- list(f, release, integrity)
  })
  version_file(file.path(cache, "hydat", "20261019", "Hydat.sqlite3"), "2026-10-19 08:08:08")
  eval(parse(text = line))
  expect_identical(checked, list(file.path(cache, "hydat", "20261019", "Hydat.sqlite3"), "20261019", TRUE))
})

test_that("the line to run names no cache when it is wet's own", {
  # wet's own cache, moved to an empty directory for this test
  withr::local_envvar(R_USER_CACHE_DIR = withr::local_tempdir())
  err <- expect_error(wet:::wet_hydat("20261019"), class = "wet_hydat_unavailable")
  expect_match(conditionMessage(err), "wet:::wet_hydat(\"20261019\", integrity = TRUE)", fixed = TRUE)
})

test_that("a release must be YYYYMMDD", {
  cache <- withr::local_tempdir()
  expect_error(wet:::wet_hydat("2026-07-17", cache_dir = cache), "YYYYMMDD")
  expect_error(wet:::wet_hydat(20260717, cache_dir = cache), "YYYYMMDD")
  expect_error(wet:::wet_hydat(c("20260717", "20251014"), cache_dir = cache), "YYYYMMDD")
  expect_error(wet:::wet_hydat(NA_character_, cache_dir = cache), "YYYYMMDD")
})

# a HYDAT of many pages: its VERSION, and a long table
paged_file <- function(cache) {
  f <- file.path(cache, "hydat", "20260717", "Hydat.sqlite3")
  version_file(f, "2026-07-17 08:08:08")
  con <- DBI::dbConnect(RSQLite::SQLite(), f)
  on.exit(DBI::dbDisconnect(con))
  DBI::dbWriteTable(con, "BIG", data.frame(x = seq_len(2e5) / 7))
  f
}

test_that("a truncated cached file is refused, not read", {
  cache <- withr::local_tempdir()
  f <- paged_file(cache)
  writeBin(readBin(f, "raw", file.size(f))[seq_len(4096 * 20)], f)
  err <- expect_error(wet:::wet_hydat("20260717", cache_dir = cache), "is not a whole HYDAT")
  expect_false(inherits(err, "wet_hydat_unavailable"))
})

test_that("the full check finds damage inside a file of the right size, which the default does not", {
  cache <- withr::local_tempdir()
  f <- paged_file(cache)
  expect_equal(wet:::wet_hydat("20260717", cache_dir = cache, integrity = TRUE), f)
  # in one page in the middle of BIG, the first row's pointer made the second's: size, page count
  # and VERSION stay as they were, and only a read of every page sees it
  b <- readBin(f, "raw", file.size(f))
  page <- 4096 * 200
  expect_identical(b[page + 1], as.raw(13))   # a page of a table's rows
  b[page + 9:10] <- b[page + 11:12]
  writeBin(b, f)
  expect_equal(wet:::wet_hydat("20260717", cache_dir = cache), f)
  err <- expect_error(wet:::wet_hydat("20260717", cache_dir = cache, integrity = TRUE), "is not a whole HYDAT")
  expect_match(conditionMessage(err), "quick_check", fixed = TRUE)
  expect_false(inherits(err, "wet_hydat_unavailable"))
})
