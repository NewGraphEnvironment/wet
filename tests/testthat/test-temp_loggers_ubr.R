# data-raw/temp_loggers_ubr.R fetches the Upper Bulkley files from a catalogue
# that refuses AI agents, so it runs once, by a person (#251). Its functions
# take the downloader as an argument: these tests pass a fake that writes a
# body and returns a status (libcurl reports status 0 for a file:// URL, so no
# test can go through the real one), and check the real one refuses under an
# agent. data-raw/ is not in the installed package, so these run under
# devtools::test() only.

ubr_lib <- function() {
  f <- testthat::test_path("..", "..", "data-raw", "temp_loggers_ubr.R")
  testthat::skip_if_not(file.exists(f), "data-raw/ is not in the installed package")
  e <- new.env()
  sys.source(f, envir = e)
  e
}

ubr_test_host <- "https://cat.test"

# A fake downloader over `pages` (url -> list(body, status, url, location,
# error)); it records each request and stops on one it was not given.
ubr_fake <- function(pages) {
  calls <- character()
  dl <- function(url, dest) {
    calls <<- c(calls, url)
    p <- pages[[url]]
    if (is.null(p)) stop("unexpected request: ", url, call. = FALSE)
    if (!is.null(p$error)) stop(p$error, call. = FALSE)
    writeLines(if (is.null(p$body)) "x" else p$body, dest)
    list(status = if (is.null(p$status)) 200L else p$status, url = if (is.null(p$url)) url else p$url,
         location = if (is.null(p$location)) NA_character_ else p$location)
  }
  list(dl = dl, calls = function() calls)
}

ubr_res_url <- function(id, file, host = ubr_test_host) sprintf("%s/dataset/d/resource/%s/download/%s", host, id, file)

ubr_listing <- function(res) {
  as.character(jsonlite::toJSON(list(success = TRUE, result = list(resources = res)), auto_unbox = TRUE))
}

ubr_pages <- function(e, robots = "User-agent: *\nAllow: /", resources = NULL) {
  if (is.null(resources)) {
    resources <- list(list(name = "a", url = ubr_res_url("r1", "a.csv"), id = "r1"),
                      list(name = "b", url = ubr_res_url("r2", "b.csv"), id = "r2"))
  }
  p <- list()
  p[[paste0(ubr_test_host, "/robots.txt")]] <- list(body = robots)
  p[[paste0(ubr_test_host, "/api/3/action/package_show?id=", e$ubr_dataset)]] <- list(body = ubr_listing(resources))
  for (r in resources) p[[r$url]] <- list(body = paste("data of", r$name))
  p
}

ubr_run <- function(e, fake, root, today = "20261204") {
  e$ubr_fetch(root = root, log_path = file.path(root, "log", "ubr_fetch.tsv"), download = fake$dl, today = today,
              sleep = function(s) NULL, host = ubr_test_host)
}

test_that("a fetch lists, downloads, logs and finishes", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  fake <- ubr_fake(ubr_pages(e))
  expect_message(dir <- ubr_run(e, fake, root), "FETCH run: 2 resources listed")
  expect_equal(basename(dir), "20261204")
  expect_true(file.exists(file.path(dir, "_complete")))
  expect_setequal(list.files(dir), c("robots.txt", "package_show.json", "a.csv", "b.csv", "fetch_log.tsv",
                                     "_complete"))
  log <- utils::read.delim(file.path(root, "log", "ubr_fetch.tsv"), colClasses = "character")
  expect_equal(names(log), e$ubr_log_cols)
  expect_equal(log$url, fake$calls())
  expect_identical(log, utils::read.delim(file.path(dir, "fetch_log.tsv"), colClasses = "character"))
  expect_equal(log$md5[log$url == ubr_res_url("r1", "a.csv")], unname(tools::md5sum(file.path(dir, "a.csv"))))
  expect_equal(e$ubr_fetched(root), dir)
  expect_error(ubr_run(e, fake, root, today = "20261205"), "fetched already")
})

test_that("a resource on another host is listed and not requested", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = ubr_res_url("r1", "a.csv"), id = "r1"),
              list(name = "far", url = "https://elsewhere.test/far.pdf", id = "r9"))
  fake <- ubr_fake(ubr_pages(e, resources = res))
  expect_message(ubr_run(e, fake, root), "other host, not requested  far.pdf")
  expect_false("https://elsewhere.test/far.pdf" %in% fake$calls())
  expect_false(file.exists(file.path(root, "20261204", "far.pdf")))
})

test_that("a name clash stops before the first download", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = ubr_res_url("r1", "a.csv"), id = "r1"),
              list(name = "a again", url = ubr_res_url("r2", "a.csv"), id = "r2"))
  fake <- ubr_fake(ubr_pages(e, resources = res))
  expect_error(ubr_run(e, fake, root), "one file name: a.csv")
  expect_equal(basename(sub("[?].*$", "", fake$calls())), c("robots.txt", "package_show"))
})

test_that("names that differ only in case clash, and one of the fetch's own names is refused", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = ubr_res_url("r1", "Data.csv"), id = "r1"),
              list(name = "b", url = ubr_res_url("r2", "data.csv"), id = "r2"))
  fake <- ubr_fake(ubr_pages(e, resources = res))
  expect_error(ubr_run(e, fake, root), "one file name: Data.csv, data.csv")
  expect_length(fake$calls(), 2L)
  res <- list(list(name = "a", url = ubr_res_url("r1", "Robots.txt"), id = "r1"))
  expect_error(ubr_run(e, ubr_fake(ubr_pages(e, resources = res)), withr::local_tempdir()),
               "no usable file name: Robots.txt")
})

test_that("a listing with nothing on the catalogue's host finishes no fetch", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "far", url = "https://elsewhere.test/far.pdf", id = "r9"))
  expect_error(ubr_run(e, ubr_fake(ubr_pages(e, resources = res)), root), "nothing to fetch")
  expect_false(file.exists(file.path(root, "20261204", "_complete")))
  expect_error(e$ubr_fetched(root), "first")
})

test_that("a page link the script cannot resolve stops", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e, robots = "User-agent: *\nDisallow: /api/")
  page <- "<a href=\"d/resource/r1/download/a.csv\">a</a>"
  p[[paste0(ubr_test_host, "/dataset/", e$ubr_dataset)]] <- list(body = page)
  expect_error(ubr_run(e, ubr_fake(p), root), "does not accept: d/resource/r1/download/a.csv")
})

test_that("a request that fails in transit is logged before the run stops", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e)
  p[[ubr_res_url("r1", "a.csv")]]$error <- "Connection reset by peer"
  expect_error(ubr_run(e, ubr_fake(p), root), "failed: Connection reset by peer")
  log <- utils::read.delim(file.path(root, "log", "ubr_fetch.tsv"), colClasses = "character", na.strings = "")
  expect_equal(nrow(log), 3L)
  expect_equal(log$url[3], ubr_res_url("r1", "a.csv"))
  expect_true(is.na(log$status[3]))
  expect_false(file.exists(file.path(root, "20261204", "a.csv")))
})

test_that("a disallowed resource path stops before the first download", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  fake <- ubr_fake(ubr_pages(e, robots = "User-agent: *\nDisallow: /dataset/d/resource/r2/"))
  expect_error(ubr_run(e, fake, root), "does not allow")
  expect_length(fake$calls(), 2L)
})

test_that("robots that disallow the API fall back to the page, and disallowing both stops", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e, robots = "User-agent: ClaudeBot\nDisallow: /\n\nUser-agent: *\nDisallow: /api/\nCrawl-delay: 2")
  page <- paste0("<a href=\"/dataset/d/resource/r1/download/a.csv\">a</a>",
                 "<a href=\"", ubr_res_url("r2", "b.csv"), "\">b</a><a href=\"/about\">x</a>")
  p[[paste0(ubr_test_host, "/dataset/", e$ubr_dataset)]] <- list(body = page)
  fake <- ubr_fake(p)
  expect_message(dir <- ubr_run(e, fake, root), "FETCH run: 2 resources listed")
  expect_false(any(grepl("/api/", fake$calls())))
  expect_true(file.exists(file.path(dir, "dataset.html")))
  expect_setequal(intersect(list.files(dir), c("a.csv", "b.csv")), c("a.csv", "b.csv"))

  root2 <- withr::local_tempdir()
  fake2 <- ubr_fake(ubr_pages(e, robots = "User-agent: *\nDisallow: /api/\nDisallow: /dataset/"))
  expect_error(ubr_run(e, fake2, root2), "only robots.txt was requested")
  expect_equal(fake2$calls(), paste0(ubr_test_host, "/robots.txt"))
})

test_that("a group naming `wet` is the one read, and robots rules match by longest path", {
  e <- ubr_lib()
  r <- e$ubr_robots(c("User-agent: *", "Disallow: /", "", "User-agent: GPTBot", "User-agent: wet",
                      "Disallow: /private", "Allow: /private/ok$", "Crawl-delay: 30"))
  expect_true(e$ubr_allowed(r, "/dataset/x"))
  expect_false(e$ubr_allowed(r, "/private/a"))
  expect_true(e$ubr_allowed(r, "/private/ok"))
  expect_false(e$ubr_allowed(r, "/private/ok/more"))
  expect_equal(r$delay, 30)
  star <- e$ubr_robots(c("User-agent: *", "Disallow: /*.pdf$", "Disallow:"))
  expect_false(e$ubr_allowed(star, "/x/report.pdf"))
  expect_true(e$ubr_allowed(star, "/x/report.pdf.html"))
  expect_true(e$ubr_allowed(e$ubr_robots(character()), "/anything"))
  # a byte-order mark before the first line (R 4.5's readLines() drops one; other readers may not)
  bytes <- rawToChar(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("User-agent: *")))
  expect_false(e$ubr_allowed(e$ubr_robots(c(bytes, "Disallow: /")), "/dataset/x"))
  expect_false(e$ubr_allowed(e$ubr_robots(c("\ufeffUser-agent: *", "Disallow: /")), "/dataset/x"))
})

test_that("a resumed run reads robots.txt again, requests only the missing file and keeps the first run's version", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e)
  p[[ubr_res_url("r2", "b.csv")]]$status <- 503L
  expect_error(ubr_run(e, ubr_fake(p), root, today = "20261204"), "HTTP 503")
  expect_false(file.exists(file.path(root, "20261204", "_complete")))
  expect_false(file.exists(file.path(root, "20261204", "b.csv")))
  expect_length(list.files(file.path(root, "20261204"), pattern = "partial", all.files = TRUE), 0L)
  expect_error(e$ubr_fetched(root), "run `Rscript data-raw/temp_loggers_ubr.R fetch` first")

  fake <- ubr_fake(ubr_pages(e))
  expect_message(dir <- ubr_run(e, fake, root, today = "20261205"), "FETCH done: 2 files")
  expect_equal(basename(dir), "20261204")
  expect_equal(fake$calls(), c(paste0(ubr_test_host, "/robots.txt"), ubr_res_url("r2", "b.csv")))
  expect_false(dir.exists(file.path(root, "20261205")))
  log <- utils::read.delim(file.path(dir, "fetch_log.tsv"), colClasses = "character")
  expect_equal(log$status, c("200", "200", "200", "503", "200", "200"))
})

test_that("a status other than 200 stops", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e)
  p[[paste0(ubr_test_host, "/robots.txt")]]$status <- 404L
  fake <- ubr_fake(p)
  expect_error(ubr_run(e, fake, root), "HTTP 404")
  expect_length(fake$calls(), 1L)
})

test_that("a redirect off the catalogue's host is refused", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e)
  p[[ubr_res_url("r1", "a.csv")]]$url <- "https://bucket.elsewhere.test/a.csv"
  expect_error(ubr_run(e, ubr_fake(p), root), "redirected off the catalogue's host")
  expect_false(file.exists(file.path(root, "20261204", "a.csv")))
})

test_that("a redirect is followed one hop at a time, each held to the host and robots", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  p <- ubr_pages(e, robots = "User-agent: *\nDisallow: /private/")
  p[[ubr_res_url("r1", "a.csv")]] <- list(status = 302L, location = "/files/a.csv")
  p[[paste0(ubr_test_host, "/files/a.csv")]] <- list(body = "data of a")
  fake <- ubr_fake(p)
  expect_message(dir <- ubr_run(e, fake, root), "FETCH done: 2 files")
  expect_equal(readLines(file.path(dir, "a.csv")), "data of a")
  log <- utils::read.delim(file.path(dir, "fetch_log.tsv"), colClasses = "character", na.strings = "")
  hop <- log[log$url == ubr_res_url("r1", "a.csv"), ]
  expect_equal(hop$status, "302")
  expect_equal(hop$location, "/files/a.csv")
  expect_true(paste0(ubr_test_host, "/files/a.csv") %in% log$url)

  p[[ubr_res_url("r1", "a.csv")]]$location <- "/private/a.csv"
  p[[paste0(ubr_test_host, "/private/a.csv")]] <- list(body = "kept?")
  fake <- ubr_fake(p)
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "path robots.txt does not allow")
  expect_false(paste0(ubr_test_host, "/private/a.csv") %in% fake$calls())

  p[[ubr_res_url("r1", "a.csv")]]$location <- "https://bucket.elsewhere.test/a.csv"
  fake <- ubr_fake(p)
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "redirected off the catalogue's host")
  expect_false("https://bucket.elsewhere.test/a.csv" %in% fake$calls())

  p[[ubr_res_url("r1", "a.csv")]]$location <- "files/a.csv"
  expect_error(ubr_run(e, ubr_fake(p), withr::local_tempdir()), "does not resolve: files/a.csv")

  p[[ubr_res_url("r1", "a.csv")]]$location <- ubr_res_url("r1", "a.csv")
  fake <- ubr_fake(p)
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "redirected more than 5 times")
  expect_equal(sum(fake$calls() == ubr_res_url("r1", "a.csv")), 6L)
})

test_that("a resource is on the catalogue's host by host alone, and http is requested over https", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = "http://CAT.test/dataset/d/resource/r1/download/a.csv", id = "r1"),
              list(name = "b", url = "https://cat.test:443/dataset/d/resource/r2/download/b.csv", id = "r2"))
  p <- ubr_pages(e, resources = res)
  p[["http://CAT.test/dataset/d/resource/r1/download/a.csv"]] <- NULL
  p[["https://cat.test:443/dataset/d/resource/r2/download/b.csv"]] <- NULL
  p[[ubr_res_url("r1", "a.csv")]] <- list(body = "data of a")
  p[[ubr_res_url("r2", "b.csv")]] <- list(body = "data of b")
  fake <- ubr_fake(p)
  expect_message(dir <- ubr_run(e, fake, root), "FETCH done: 2 files")
  expect_equal(fake$calls()[3:4], c(ubr_res_url("r1", "a.csv"), ubr_res_url("r2", "b.csv")))
  expect_true(all(file.exists(file.path(dir, c("a.csv", "b.csv")))))
})

test_that("what is checked is what is sent: one canonical form for every URL", {
  e <- ubr_lib()
  canon <- function(x) e$ubr_url_canon(x, ubr_test_host)
  expect_equal(canon(c("https://Cat.Test:443/a/b.csv?x=1#frag", "/d/x", "//cat.test/y", "https://cat.test?x=1",
                       "http://cat.test:80/z", "https://cat.test/a..b/c.csv")),
               c("https://cat.test/a/b.csv?x=1", "https://cat.test/d/x", "https://cat.test/y",
                 "https://cat.test/?x=1", "http://cat.test/z", "https://cat.test/a..b/c.csv"))
  # libcurl or the server would read each of these as another path or host than its text
  odd <- c("https://cat.test/d/../private/x", "https://cat.test/d/%2E%2e/p", "https://cat.test/./a",
           "https://cat.test/d/..", "https://cat.test/a%2fb", "https://cat.test/a%5Cb", "https://cat.test/a\\b",
           "https://u@cat.test/a", "https://cat.test./a", "d/x.csv", "ftp://x/y", "")
  expect_true(all(is.na(canon(odd))))

  # root- and scheme-relative URLs in the JSON listing are the catalogue's own
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = "/dataset/d/resource/r1/download/a.csv", id = "r1"),
              list(name = "b", url = "//cat.test/dataset/d/resource/r2/download/b.csv", id = "r2"),
              list(name = "c", url = "ftp://elsewhere.test/c.csv", id = "r3"))
  p <- ubr_pages(e, resources = res)
  p[[ubr_res_url("r1", "a.csv")]] <- list(body = "a")
  p[[ubr_res_url("r2", "b.csv")]] <- list(body = "b")
  fake <- ubr_fake(p)
  expect_message(dir <- ubr_run(e, fake, root), "other host, not requested  c.csv")
  expect_true(all(file.exists(file.path(dir, c("a.csv", "b.csv")))))

  # a dot segment in a listed URL, or in a redirect, stops before it is requested
  res <- list(list(name = "x", url = "https://cat.test/dataset/d/../../private/x.csv", id = "r1"))
  fake <- ubr_fake(ubr_pages(e, robots = "User-agent: *\nDisallow: /private/", resources = res))
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "does not accept")
  expect_length(fake$calls(), 2L)
  p <- ubr_pages(e, robots = "User-agent: *\nDisallow: /private/")
  p[[ubr_res_url("r1", "a.csv")]] <- list(status = 302L, location = "/dataset/%2e%2e/private/a.csv")
  fake <- ubr_fake(p)
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "does not resolve")
  expect_false(any(grepl("private", fake$calls())))
})

test_that("the canonical form is the one libcurl sends and robots compares", {
  e <- ubr_lib()
  canon <- function(x) e$ubr_url_canon(x, ubr_test_host)
  # a server decodes an encoded unreserved character into another path; libcurl encodes non-ASCII and refuses a space
  odd <- c("https://cat.test/%70rivate/x.csv", "https://cat.test/x%7e", "https://cat.test/a%2e%2e/x",
           "https://cat.test/caf\u00e9.csv", "https://cat.test/a b.csv", "https://cat.test/a\"b")
  expect_true(all(is.na(canon(odd))))
  expect_equal(canon(c("https://cat.test/a%c3%a9.csv", "https://cat.test/d/x.csv?a=1&b=2")),
               c("https://cat.test/a%C3%A9.csv", "https://cat.test/d/x.csv?a=1&b=2"))
  r <- e$ubr_robots(c("User-agent: *", "Disallow: /%70rivate/", "Disallow: /caf\u00e9", "Disallow: /q%3fx"))
  expect_false(e$ubr_allowed(r, "/private/x"))
  expect_false(e$ubr_allowed(r, "/caf%C3%A9.csv"))
  expect_false(e$ubr_allowed(r, "/q%3Fx"))
  expect_true(e$ubr_allowed(r, "/ok"))
  # a robots rule is decoded once, and a bare `%` is a literal one
  expect_equal(e$ubr_robots_path(c("/%4%331", "/100%", "/%70rivate/*.pdf$")),
               c("/%25431", "/100%25", "/private/*.pdf$"))
  expect_false(e$ubr_allowed(e$ubr_robots(c("User-agent: *", "Disallow: /", "Allow: /%4%331")), "/C1/x"))
  expect_true(e$ubr_allowed(e$ubr_robots(c("User-agent: *", "Disallow: /100%")), "/100%C3%A9"))
  # an encoded letter in a listed URL stops before it is requested
  res <- list(list(name = "x", url = "https://cat.test/%70rivate/x.csv", id = "r1"))
  fake <- ubr_fake(ubr_pages(e, robots = "User-agent: *\nDisallow: /private/", resources = res))
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "does not accept")
  expect_length(fake$calls(), 2L)
})

test_that("a dataset page's links are read with their HTML character references decoded", {
  e <- ubr_lib()
  expect_equal(e$ubr_html_unescape(c("/a?x=1&amp;y=2", "/b&#39;c", "/d&#x2F;e", "/f&quot;")),
               c("/a?x=1&y=2", "/b'c", "/d/e", "/f\""))
  expect_error(e$ubr_html_unescape("/a&nbsp;b"), "does not read: &nbsp;")
  expect_error(e$ubr_html_unescape("/a&#233;b"), "does not read: &#233;")
  # every reference is read, not the first in each link; and a decoded `&` starts no new one
  expect_error(e$ubr_html_unescape("/a.csv?x=1&amp;y=2&nbsp;z"), "does not read: &nbsp;")
  expect_equal(e$ubr_html_unescape(c("/b&#38;#39;c", "/c&#38;amp;d", "/e&f")), c("/b&#39;c", "/c&amp;d", "/e&f"))
  root <- withr::local_tempdir()
  p <- ubr_pages(e, robots = "User-agent: *\nDisallow: /api/")
  p[[paste0(ubr_test_host, "/dataset/", e$ubr_dataset)]] <-
    list(body = "<a href=\"/dataset/d/resource/r1/download/a.csv?v=1&amp;w=2\">a</a>")
  p[[paste0(ubr_test_host, "/dataset/d/resource/r1/download/a.csv?v=1&w=2")]] <- list(body = "a")
  fake <- ubr_fake(p)
  expect_message(dir <- ubr_run(e, fake, root), "FETCH done: 1 files")
  expect_true(paste0(ubr_test_host, "/dataset/d/resource/r1/download/a.csv?v=1&w=2") %in% fake$calls())
  expect_true(file.exists(file.path(dir, "a.csv")))
})

test_that("another host's URL is listed as listed, and an on-host URL out of form stops", {
  e <- ubr_lib()
  root <- withr::local_tempdir()
  res <- list(list(name = "a", url = ubr_res_url("r1", "a.csv"), id = "r1"),
              list(name = "rep", url = "https://www2.example.test/assets/Upper Bulkley Report.pdf", id = "r2"),
              list(name = "b", url = "https://example.test/%7Euser/caf\u00e9.pdf", id = "r3"))
  fake <- ubr_fake(ubr_pages(e, resources = res))
  expect_message(dir <- ubr_run(e, fake, root), "other host, not requested  Upper Bulkley Report.pdf")
  expect_true(file.exists(file.path(dir, "a.csv")))
  expect_equal(sum(grepl("example.test", fake$calls())), 0L)
  expect_equal(e$ubr_on_host(c("https://cat.test:443/a", "http://CAT.test/a", "https://cat.test:8443/a",
                               "https://cat.test\\@evil.test/x", "ftp://cat.test/y"), ubr_test_host),
               c(TRUE, TRUE, FALSE, FALSE, FALSE))
  # libcurl reaches the catalogue at each of these, so none may be skipped as another host's
  near <- c("https://u@cat.test/x.csv", "https://cat.test./y.csv", "https://CAT.test/a b.csv", "x/y.csv",
            "https://cat.test:/d/a2.csv", "https://cat.test:0443/d/b.csv", "https:/cat.test/d/c.csv",
            "https://cat.test:8443/x.csv", "ftp://cat.test/y", "https:/www2.example.test/a b.pdf",
            # libcurl cannot parse these, and a browser or Python's urlsplit drops the tab or newline
            "https://cat.te\tst/a.csv", "https://cat.test\t/a.csv", "https://cat.test /a.csv",
            "https://cat.test\n/a.csv",
            # a browser ends the authority at a backslash, libcurl reads it as userinfo; and any other
            # authority that is not a plain host name
            "https://cat.test\\@other.test/d/b.csv", "https://cat.test\\@other.test/d/c d.csv",
            "https://cat.test%5C@other.test/x", "https://u@other.test/x", "https://\uff43at.test/x",
            # tolower() maps U+0130 and U+212A to ASCII letters, which no URL reader does
            "https://cat.t\u0130st/x.csv", "https://foo.\u0130nfo/y.pdf", "https://\u212Aat.test/z")
  expect_true(all(e$ubr_curl_parts(near[5:7])$host == "cat.test"))
  expect_true(is.na(e$ubr_location("https://cat.t\u0130st/x", "https://cat.test/a")))
  expect_true(is.na(e$ubr_curl_parts("https://cat.t\u0130st/x")$host))
  for (u in near) {
    res <- list(list(name = "a", url = ubr_res_url("r1", "a.csv"), id = "r1"), list(name = "x", url = u, id = "r9"))
    fake <- ubr_fake(ubr_pages(e, resources = res))
    expect_error(ubr_run(e, fake, withr::local_tempdir()), "does not accept")
    expect_length(fake$calls(), 2L)
  }
})

test_that("a file name outside printable ASCII is refused before any download", {
  e <- ubr_lib()
  res <- list(list(name = "nfc", url = ubr_res_url("r1", "caf%C3%A9.csv"), id = "r1"),
              list(name = "nfd", url = ubr_res_url("r2", "cafe%CC%81.csv"), id = "r2"))
  fake <- ubr_fake(ubr_pages(e, resources = res))
  expect_error(ubr_run(e, fake, withr::local_tempdir()), "no usable file name")
  expect_length(fake$calls(), 2L)
})

test_that("the real request function refuses under either agent variable", {
  e <- ubr_lib()
  for (v in c("CLAUDECODE", "AI_AGENT")) {
    withr::local_envvar(c(CLAUDECODE = NA, AI_AGENT = NA))
    withr::local_envvar(stats::setNames(list("1"), v))
    expect_error(e$ubr_request("https://cat.test/robots.txt", withr::local_tempfile()),
                 paste0("refuses to run under an AI agent \\(set: ", v))
    expect_error(e$ubr_agent_refuse(), v)
  }
})

# ---- the pin's clock (decision 12 of #269) ---------------------------------------------------

# A raw file as ubr_raw_read() returns it: hourly stamps (as written) from `start` for `n` hours,
# with the clock change hours of a local-time export removed or doubled when `local`.
raw_file <- function(e, start, n, kind = "gmt", stated = "-8", local = FALSE, t = NULL, file = "f.csv") {
  time <- as.POSIXct(start, tz = "UTC") + (seq_len(n) - 1) * 3600
  if (local) {
    off <- e$ubr_local_offset(time)
    utc <- as.numeric(time) - ifelse(is.na(off), -8, off) * 3600
    # a local export: every instant once, stamped with the wall clock of its own moment
    inst <- seq(min(utc), max(utc), by = 3600)
    wall <- inst + ifelse(inst >= sapply(as.integer(format(as.POSIXct(inst, origin = "1970-01-01", tz = "UTC"), "%Y")),
                                         function(y) e$ubr_change_days(y)$spring * 86400 + 10 * 3600) &
                            inst < sapply(as.integer(format(as.POSIXct(inst, origin = "1970-01-01", tz = "UTC"), "%Y")),
                                          function(y) e$ubr_change_days(y)$autumn * 86400 + 9 * 3600), -7, -8) * 3600
    time <- as.POSIXct(wall, origin = "1970-01-01", tz = "UTC")
  }
  if (is.null(t)) t <- round(5 + sin(seq_along(time) / 3), 3)
  list(file = file, site = "s", kind = kind, stated = stated, time = time, t = rep_len(t, length(time)))
}

test_that("a clock carrying a name is read by its value", {
  e <- ubr_lib()
  t <- as.POSIXct("2020-07-01 12:00", tz = "UTC")
  expect_equal(e$ubr_to_utc(t, c(some_file.csv = "local")), as.numeric(t) + 7 * 3600)
  expect_equal(e$ubr_to_utc(t, c(some_file.csv = "-8")), as.numeric(t) + 8 * 3600)
})

test_that("the pin's Pacific daylight time is the package's", {
  e <- ubr_lib()
  h <- seq(as.POSIXct("2016-01-01", tz = "UTC"), as.POSIXct("2025-12-31 23:30", tz = "UTC"), by = 1800)
  p <- wet:::wet_logger_pacific(h)
  expect_equal(e$ubr_local_offset(h), ifelse(p == "dst", -7, ifelse(p == "std", -8, NA_real_)))
})

test_that("a file whose stamps skip and repeat at the clock changes is local", {
  e <- ubr_lib()
  f <- raw_file(e, "2018-01-01 00:00", 24 * 365, local = TRUE)
  ch <- e$ubr_changes(f$time)
  expect_equal(unname(ch), c(2, 1, 1))
  expect_equal(e$ubr_file_clock(f)$clock, "local")
  # a gauge-style file: every hour once across both changes is fixed, at the offset it states
  g <- raw_file(e, "2018-01-01 00:00", 24 * 365, kind = "gmt", stated = "-7")
  expect_equal(unname(e$ubr_changes(g$time)), c(2, 0, 0))
  expect_equal(e$ubr_file_clock(g)$clock, "-7")
  expect_equal(e$ubr_file_clock(modifyList(g, list(kind = "wsc", stated = "-8")))$clock, "-8")
  expect_true(is.na(e$ubr_file_clock(modifyList(g, list(kind = "none", stated = NA_character_)))$clock))
})

test_that("a file spanning no clock change settles only where its zone reads the same either way", {
  e <- ubr_lib()
  summer <- raw_file(e, "2018-05-01 00:00", 24 * 60, kind = "gmt", stated = "-7")
  expect_equal(e$ubr_file_clock(summer)$clock, "-7")
  # HOBOware's GMT-08:00 in summer could be a fixed clock or the export's offset: left open
  expect_true(is.na(e$ubr_file_clock(modifyList(summer, list(stated = "-8")))$clock))
  expect_equal(e$ubr_file_clock(modifyList(summer, list(kind = "pst", stated = "-8")))$clock, "-8")
  expect_equal(e$ubr_file_clock(modifyList(summer, list(kind = "local", stated = "local")))$clock, "local")
})

test_that("an open file takes the clock under which it matches an overlapping settled file", {
  e <- ubr_lib()
  ref <- raw_file(e, "2018-05-01 00:00", 24 * 30, kind = "pst", stated = "-8", file = "ref.csv")
  ref$clock <- "-8"
  # the same readings stamped an hour later: UTC-7
  f <- modifyList(ref, list(time = ref$time + 3600, kind = "none", stated = NA_character_, file = "f.csv"))
  r <- e$ubr_neighbour_clock(f, list(ref))
  expect_equal(r$clock, "-7")
  f8 <- modifyList(f, list(time = ref$time))
  expect_equal(e$ubr_neighbour_clock(f8, list(ref))$clock, "-8")
  # too few equal readings, or a rival as good: open
  short <- modifyList(f8, list(time = f8$time[1:10], t = f8$t[1:10]))
  expect_true(is.na(e$ubr_neighbour_clock(short, list(ref))$clock))
  flat <- modifyList(f8, list(t = rep(0.024, length(f8$t))))
  ref_flat <- modifyList(ref, list(t = rep(0.024, length(ref$t))))
  expect_true(is.na(e$ubr_neighbour_clock(flat, list(ref_flat))$clock))
})

test_that("each aggregated reading takes its own file's clock; disagreement and open files drop it", {
  e <- ubr_lib()
  a1 <- raw_file(e, "2018-06-01 00:00", 48, kind = "pst", stated = "-8", t = 1, file = "a.csv")
  a1$clock <- "-8"
  b1 <- raw_file(e, "2018-06-02 12:00", 48, kind = "gmt", stated = "-7", t = 2, file = "b.csv")
  b1$clock <- "-7"
  agg <- data.frame(time = c(a1$time, b1$time[13:48]), t = c(a1$t, b1$t[13:48]))
  out <- e$ubr_assign(agg, list(a1, b1))
  # the overlap (2 June 12:00 to 23:00) is held by both files at different instants: each reading
  # goes to the file holding its value
  expect_true(all(out$clock[1:48] == "-8"))
  expect_true(all(out$clock[49:84] == "-7"))
  # a value both files hold, at instants that differ, is dropped
  b2 <- modifyList(b1, list(t = rep(1, 48)))
  out2 <- e$ubr_assign(agg, list(a1, b2))
  expect_true(all(is.na(out2$clock[37:48])))
  # an open file holding the value makes the reading unknown; one not holding it does not
  b3 <- modifyList(b2, list(clock = NA_character_))
  out3 <- e$ubr_assign(agg, list(a1, b3))
  expect_true(all(is.na(out3$clock[37:48])))
  expect_true(all(is.na(out3$clock[49:84])))
  b4 <- modifyList(b1, list(clock = NA_character_))
  out4 <- e$ubr_assign(agg, list(a1, b4))
  expect_true(all(out4$clock[1:48] == "-8"))
  # the pin passes the files as a named list: a clock taken from it keeps its name
  local_a <- modifyList(a1, list(clock = "local"))
  named <- e$ubr_assign(agg[1:24, ], list(a.csv = local_a))
  expect_true(all(named$clock == "local"))
  # a refused reading between two readings of one clock splits their run and is in no row
  gap <- out
  gap$clock[10] <- NA
  gr <- e$ubr_clock_rows("UBR_S", gap, c(a.csv = "ea", b.csv = "eb"))
  expect_equal(nrow(gr), 3L)
  expect_equal(gr$to[1], format(gap$time[9], "%Y-%m-%d %H:%M:%S"))
  expect_equal(gr$from[2], format(gap$time[11], "%Y-%m-%d %H:%M:%S"))
  rows <- e$ubr_clock_rows("UBR_S", out, c(a.csv = "ea", b.csv = "eb"))
  expect_equal(rows$clock, c("-8", "-7"))
  expect_equal(rows$evidence, c("ea", "eb"))
})

test_that("stamps a spreadsheet swapped are read back, and junk files are left out", {
  e <- ubr_lib()
  # AM and PM are read in the C locale whatever the session's
  withr::with_locale(c(LC_TIME = "ru_RU.UTF-8"), {
    expect_equal(format(e$ubr_text_time(c("10/28/19 03:00:00 PM", "10/28/19 04:00:00 AM")), "%H:%M"),
                 c("15:00", "04:00"))
  })
  s <- c("10/28/19 03:00:00  PM", "10/28/19 04:00:00  PM", "2019-01-11 0:00", "11/13/19 12:00:00  AM")
  expect_equal(format(e$ubr_text_time(s), "%Y-%m-%d %H:%M"),
               c("2019-10-28 15:00", "2019-10-28 16:00", "2019-11-01 00:00", "2019-11-13 00:00"))
  expect_equal(e$ubr_zone("Date Time, GMT-07:00"), list(kind = "gmt", clock = "-7"))
  expect_equal(e$ubr_zone("Date-Time (PST/PDT)"), list(kind = "local", clock = "local"))
  expect_equal(e$ubr_zone("Date-Time (PST)"), list(kind = "pst", clock = "-8"))
  expect_equal(e$ubr_zone("Value", wsc = TRUE), list(kind = "wsc", clock = "-8"))
  expect_equal(e$ubr_raw_members(c("1-a/a_2016-17.csv", "1-a/Older Versions/a_2015.csv", "1-a/.DS_Store",
                                   "__MACOSX/1-a/._a.csv", "1-a/~$a.xlsx", "1-a/a_2020-21.xlsx", "1-a/notes.txt")),
               c("1-a/a_2016-17.csv", "1-a/a_2020-21.xlsx"))
})
