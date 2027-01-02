# The two addresses of the published files (#409): readers start at one, the publish scripts
# write and check at the other, and whatever asks whether a manifest is the live one goes through
# wet_catalog_same(), which takes either. scripts/ is not shipped to R CMD check, so the tests
# that read it run under devtools::test() only.

source_root <- function() {
  root <- testthat::test_path("..", "..")
  testthat::skip_if_not(dir.exists(file.path(root, "scripts")), "scripts/ is not in the installed package")
  root
}

test_that("every publish script names the live tree by the bucket's own address, and it is wet's own tree", {
  root <- source_root()
  libs <- list(
    publish = list(file = "discharge_publish_lib.R", script = "discharge_publish.R", default = wet_catalog_url),
    air = list(file = "air_publish_lib.R", script = "air_publish.R", default = wet_air_catalog_url),
    trait = list(file = "segment_traits_lib.R", script = "segment_traits.R", default = wet_traits_catalog_url),
    sp = list(file = "scenario_publish_lib.R", script = "scenario_publish.R", default = wet_scenario_catalog_url)
  )
  # what a script's code holds: every name and string in it, those of arguments and their defaults
  # included, and the arguments of every call to wet_catalog(), with or without its package
  held <- function(ex) {
    names <- strings <- calls <- character()
    walk <- function(e) {
      if (is.name(e)) names <<- c(names, as.character(e))
      if (is.character(e)) strings <<- c(strings, e)
      if (is.call(e) && deparse(e[[1]])[1] %in% c("wet_catalog", "wet::wet_catalog", "wet:::wet_catalog")) {
        args <- vapply(as.list(e)[-1], function(a) paste(deparse(a), collapse = " "), "")
        calls <<- c(calls, paste(c(names(args), args), collapse = " "))
      }
      if (is.call(e) || is.expression(e) || is.pairlist(e)) {
        names <<- c(names, names(e))
        for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
      }
    }
    walk(ex)
    list(names = names, strings = strings, calls = calls)
  }
  for (k in names(libs)) {
    # the lines that make the address, run on their own
    e <- new.env()
    for (x in as.list(parse(file.path(root, "scripts", libs[[k]]$file), keep.source = FALSE))) {
      if (is.call(x) && identical(x[[1]], as.name("<-")) &&
            as.character(x[[2]])[1] %in% paste0(k, c("_bucket", "_id", "_url"))) eval(x, e)
    }
    url <- e[[paste0(k, "_url")]]
    expect_true(startsWith(url, "https://fresh-bc.s3.us-west-2.amazonaws.com/"), info = k)
    expect_true(wet_catalog_same(url, libs[[k]]$default), info = k)
    # the script uses that address; it holds no default's name, no option that overrides one and no
    # address of the readers'
    x <- held(parse(file.path(root, "scripts", libs[[k]]$script), keep.source = FALSE))
    expect_true(paste0(k, "_url") %in% x$names, info = k)
    expect_identical(grep("catalog_url|catalog_tree|a11s[.]one", c(x$names, x$strings), value = TRUE), character(),
                     info = k)
    # and wet_catalog(), only ever called, is given that address or a tree built here, never left to
    # its default or a tree's name
    expect_identical(sum(c(x$names, x$strings) %in% "wet_catalog"), length(x$calls), info = k)
    expect_identical(setdiff(x$calls, c(paste0(k, "_url"), "f_pending", "file.path(root, \"manifest.json\")")),
                     character(), info = k)
  }
})

# Every comparison with one of the four defaults as a direct argument, as text. An argument of an
# argument is not looked at, so identical(wet_catalog_same(x, wet_catalog_url), live) passes, and
# so does a default inside c(), or one passed under another name or to another function.
address_compared <- function(ex) {
  defaults <- c("wet_catalog_url", "wet_air_catalog_url", "wet_traits_catalog_url", "wet_scenario_catalog_url")
  compare <- c("identical", "expect_identical", "expect_equal", "setequal", "expect_setequal", "all.equal",
               "==", "!=", "%in%")
  bare <- function(e) {
    if (is.call(e) && is.name(e[[1]]) && as.character(e[[1]]) %in% c("::", ":::")) e <- e[[3]]
    if (is.name(e)) as.character(e) else ""
  }
  out <- character()
  walk <- function(e) {
    if (is.call(e) && bare(e[[1]]) %in% compare) {
      args <- as.list(e)[-1]
      if (any(vapply(args, function(a) bare(a) %in% defaults, NA))) {
        out <<- c(out, paste(trimws(deparse(e)), collapse = " "))
      }
    }
    if (is.call(e) || is.expression(e) || is.pairlist(e)) {
      for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
    }
  }
  walk(ex)
  out
}

# the code of a script, or of the R chunks of an article
address_code <- function(f) {
  lines <- readLines(f, warn = FALSE)
  if (grepl("[.]Rmd$", f)) {
    open <- grepl("^\\s*```+\\s*\\{r\\b", lines)
    fence <- grepl("^\\s*```", lines)
    inside <- FALSE
    keep <- logical(length(lines))
    for (i in seq_along(lines)) {
      if (!inside && open[i]) {
        inside <- TRUE
      } else if (inside && fence[i]) {
        inside <- FALSE
      } else {
        keep[i] <- inside
      }
    }
    lines <- lines[keep]
  }
  parse(text = lines, keep.source = FALSE, encoding = "UTF-8")
}

test_that("no default is given directly to a comparison: wet_catalog_same() is asked", {
  root <- source_root()
  files <- unlist(lapply(c("R", "scripts", "data-raw", "vignettes", "tests"), function(d) {
    list.files(file.path(root, d), "[.](R|Rmd)$", recursive = TRUE, full.names = TRUE)
  }))
  # testthat copies a failed test into _problems/, the allowed lines below among them
  files <- files[basename(dirname(files)) != "_problems"]
  rel <- substring(files, nchar(root) + 2L)
  # what the comparison replaced is among what is read
  expect_true(all(c("scripts/segment_group.R", "scripts/segment_lut_area.R", "scripts/wb_run_published.R",
                    "scripts/vignette_data_lib.R", "vignettes/segment-discharge.Rmd",
                    "tests/testthat/test-wet_catalog.R") %in% rel))
  found <- lapply(stats::setNames(files, rel), function(f) address_compared(address_code(f)))
  found <- found[lengths(found) > 0]
  # the tests of what the default itself is
  expect_identical(found, list("tests/testthat/test-wet_catalog.R" = c(
    'expect_identical(attr(wet_catalog(), "manifest"), wet_catalog_url)',
    "expect_identical(asked, wet_catalog_url)",
    "expect_identical(asked, wet_scenario_catalog_url)"
  )))
})

test_that("the search finds a comparison planted in a script or an article", {
  planted <- c("if (!identical(x, wet:::wet_catalog_url)) stop()",
               'f <- function(a = attr(x, "manifest") == wet_air_catalog_url) a',
               "stopifnot(wet_traits_catalog_url != x)", "testthat::expect_equal(x, wet_scenario_catalog_url)",
               "x %in% wet:::wet_catalog_url")
  for (line in planted) {
    f <- withr::local_tempfile(fileext = ".R")
    writeLines(c("y <- 1", line), f)
    expect_length(address_compared(address_code(f)), 1L)
    f <- withr::local_tempfile(fileext = ".Rmd")
    writeLines(c("Prose, with a `quote", "```{r a, echo = FALSE}", "y <- 1", line, "```", "more (prose", "```bash",
                 "x == (", "```"), f)
    expect_length(address_compared(address_code(f)), 1L)
  }
  f <- withr::local_tempfile(fileext = ".R")
  writeLines("identical(wet:::wet_catalog_same(x, wet:::wet_catalog_url), live)", f)
  expect_length(address_compared(address_code(f)), 0L)
})
