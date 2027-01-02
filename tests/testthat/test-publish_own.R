# The one list of files the publish code's two guards exclude (#171):
# scripts/discharge_publish.R (the BUILD) and scripts/segment_daily_output.R
# source it rather than each holding a copy. scripts/ is not shipped to
# R CMD check, so these run under devtools::test() only.

scripts_dir <- function() {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  d
}

test_that("both guards source the one list and assign none of their own", {
  d <- scripts_dir()
  for (f in c("discharge_publish.R", "segment_daily_output.R")) {
    lines <- readLines(file.path(d, f))
    expect_true(any(grepl('source("scripts/discharge_publish_own.R")', lines, fixed = TRUE)), info = f)
    code <- lines[!grepl("^\\s*#", lines)]
    # no assignment, in any spelling, of a list of its own
    expect_false(any(grepl("^\\s*publish_own\\s*(<-|=)|assign\\(\\s*[\"']publish_own", code)), info = f)
  }
  # the daily script adds only itself to the shared list
  daily <- readLines(file.path(d, "segment_daily_output.R"))
  expect_identical(sum(grepl("^\\s*own\\s*(<-|=)", daily)), 1L)
  expect_true('own <- c("scripts/segment_daily_output.R", publish_own)' %in% daily)
  # and the BUILD keeps the daily script out of the list, so its daily check still sees it
  build <- readLines(file.path(d, "discharge_publish.R"))
  expect_true('daily_own <- "scripts/segment_daily_output.R"' %in% build)
})

test_that("the list names itself, the readers, and only files that exist", {
  d <- scripts_dir()
  e <- new.env()
  sys.source(file.path(d, "discharge_publish_own.R"), envir = e)
  own <- e$publish_own
  expect_type(own, "character")
  expect_false(anyDuplicated(own) > 0)
  expect_true(all(c("scripts/discharge_publish_own.R", "R/wet_segment_monthly.R", "R/wet_segment_daily.R",
                    "scripts/discharge_publish_lib.R", "scripts/discharge_publish.R") %in% own))
  # the daily script is not in the shared list
  expect_false("scripts/segment_daily_output.R" %in% own)
  root <- dirname(d)
  missing <- own[!file.exists(file.path(root, own))]
  expect_true(all(file.exists(file.path(root, own))), info = paste(missing, collapse = ", "))
  # and no file a table is built from: the scripts that build them, and the routed table's code
  expect_false(any(c("scripts/segment_output.R", "scripts/wb_output.R", "scripts/pcic_routed_lib.R",
                     "scripts/wb_fit_lib.R") %in% own))
})

# What the segment tables are built from, traced from the code (walk_reach(), helper-code_walk.R)
table_scripts <- c("scripts/segment_output.R", "scripts/wb_output.R", "scripts/segment_daily_output.R")
own_list <- function(d) {
  e <- new.env()
  sys.source(file.path(d, "discharge_publish_own.R"), envir = e)
  e$publish_own
}
# Listed files the table scripts do reach, each with why an edit to it changes no table
own_reached <- c(
  # the list itself: scripts/segment_daily_output.R sources it for its own guard
  "scripts/discharge_publish_own.R",
  # wet_segment_sources() and wet_timebase(), run at the top of scripts/pcic_routed_lib.R to name the
  # routed run and table: both guards hold the reports' `routed:` line to the run they name
  "R/wet_segment_monthly.R",
  # wet_dataset_table(), which wet_timebase() calls to split a dataset ID
  "R/wet_db_load.R",
  # wet_hydat(), through which scripts/wb_output.R opens HYDAT for the river mouths in its report: it
  # returns a path, and the file there is the release named whichever way it arrived
  "R/wet_hydat.R"
)
# The scripts that make what the table scripts read, the run and the fit. Nothing recomputes the
# run's key or the daily shape's code md5 after they are made, so for a file only these reach the
# publish code's guard is what notices a change
fit_scripts <- c("scripts/wb_inputs.R", "scripts/wb_stations.R", "scripts/wb_province.R", "scripts/wb_validate.R",
                 "scripts/wb_aet_compare.R", "scripts/wb_pooled_test.R", "scripts/wb_shape_daily.R")
# Listed files those reach: scripts/wb_shape_daily.R reads daily flow for its Chinook comparison,
# which goes to its report and cv_shape_daily.rds and not to shape_daily.rds. R/wet_hydat.R gives it
# and scripts/wb_stations.R the path of the release they name, and refuses a file of another
fit_reached <- c("R/wet_station_daily.R", "R/wet_station_list.R", "R/wet_bcenv_daily.R", "R/wet_hydat.R")
# A file changed since the tables were built that the list does not name and that neither the table
# scripts nor those behind the run and the fit reach: it stops a BUILD until it is listed
own_reach <- function(entry, root) walk_reach(entry, root, lists = "scripts/discharge_publish_own.R")
own_unplaced <- function(changed, own, reached) {
  setdiff(changed, c(own, reached, "scripts/segment_daily_output.R"))
}

test_that("no listed file is one the tables are built from", {
  d <- scripts_dir()
  reached <- own_reach(table_scripts, dirname(d))
  # the trace sees what it must: a sourced library, a function called, one called by that one
  expect_true(all(c(table_scripts, "scripts/pcic_routed_lib.R", "scripts/wb_fit_lib.R", "scripts/wb_score_md5.R",
                    "R/wet_routed_days.R", "R/wet_wb_adjust.R", "R/wet_source_pick.R", "R/wet_donor_mean.R")
                  %in% reached))
  expect_setequal(intersect(own_list(d), reached), own_reached)
  # nor one the run and the fit under them are made by
  fit <- own_reach(fit_scripts, dirname(d))
  expect_true(all(c(fit_scripts, "scripts/wb_cv_lib.R", "R/wet_ws_sample.R", "R/wet_station_doy.R") %in% fit))
  expect_setequal(intersect(own_list(d), fit), fit_reached)
})

test_that("the trace reaches a listed file once a table script uses it", {
  d <- scripts_dir()
  root <- withr::local_tempdir()
  for (k in c("R", "scripts")) file.copy(file.path(dirname(d), k), root, recursive = TRUE)
  # `line` at the end of a script, or as the first line of the first function in a file of R/
  plant <- function(to, line) {
    f <- file.path(root, to)
    was <- readLines(f)
    on.exit(writeLines(was, f))
    at <- if (startsWith(to, "R/")) grep("<- function[(].*[{]$", was)[1]
    writeLines(append(was, line, if (length(at)) at else length(was)), f)
    setdiff(intersect(own_list(d), own_reach(table_scripts, root)), own_reached)
  }
  expect_identical(plant("scripts/wb_output.R", "x <- 1"), character())
  expect_true("scripts/departure_site_lib.R" %in% plant("scripts/wb_output.R",
                                                        'source("scripts/departure_site_lib.R")'))
  # sourced by a script the table script sources
  expect_true("scripts/vignette_map_lib.R" %in% plant("scripts/wb_fit_lib.R",
                                                      'source("scripts/vignette_map_lib.R")'))
  # a package function called, and one passed by name
  expect_true("R/wet_station_daily.R" %in% plant("scripts/segment_output.R", 'y <- wet_station_daily("08EE004")'))
  expect_true("R/wet_station_list.R" %in% plant("scripts/pcic_routed_lib.R", "y <- lapply(1, wet_station_list)"))
  # named in a default argument, or in quotes
  expect_true("R/wet_station_list.R" %in% plant("scripts/wb_output.R",
                                                "g <- function(st = wet_station_list()) nrow(st); g()"))
  expect_true("R/wet_station_list.R" %in% plant("scripts/wb_output.R", 'y <- do.call("wet_station_list", list())'))
  # a file under scripts/ read as data, its path written whole or joined
  sites <- "scripts/channel_scale_sites.csv"
  expect_true(sites %in% plant("scripts/wb_output.R", 'x <- read.csv("scripts/channel_scale_sites.csv")'))
  expect_true(sites %in% plant("scripts/wb_output.R",
                               'x <- read.csv(file.path("scripts", "channel_scale_sites.csv"))'))
  # a listed file named whole counts, whatever is done with it
  rule <- "scripts/channel_temp_rule.R"
  for (line in c('x <- readLines("scripts/channel_temp_rule.R")', 'lapply("scripts/channel_temp_rule.R", "source")',
                 'dget("scripts//channel_temp_rule.R")', 'testthat::source_file("./scripts/channel_temp_rule.R")',
                 'x <- tools::md5sum(file.path(".", "scripts", "channel_temp_rule.R"))')) {
    expect_true(rule %in% plant("scripts/wb_output.R", line), info = line)
  }
  expect_true("R/wet_catalog.R" %in% plant("scripts/wb_output.R", 'x <- tools::md5sum("R/wet_catalog.R")'))
  expect_true(rule %in% plant("scripts/wb_output.R", 'x <- readLines("scripts/../scripts/channel_temp_rule.R")'))
  # inside a function of the package the tables call, in each spelling
  expect_identical(plant("R/wet_source_pick.R", "x <- 1"), character())
  for (line in c("wet_catalog()", 'do.call("wet_catalog", list())', 'match.fun("wet_catalog")()',
                 "wet:::wet_catalog()", 'asNamespace("wet")$wet_catalog()', "f <- ~ wet_catalog(.x)",
                 "g <- function(k = wet_catalog()) k")) {
    expect_true("R/wet_catalog.R" %in% plant("R/wet_source_pick.R", line), info = line)
  }
  for (line in c('source("scripts/channel_temp_rule.R")', 'readLines(file.path("scripts", "channel_temp_rule.R"))')) {
    expect_identical(plant("R/wet_source_pick.R", line), rule, info = line)
  }
  # a function called through an environment
  for (line in c('ns <- asNamespace("wet"); ns$wet_catalog()',
                 'lib <- new.env(); sys.source("scripts/pcic_routed_lib.R", lib); lib$routed_years_dir()')) {
    expect_true(any(c("R/wet_catalog.R", "R/wet_pcic_years.R") %in% plant("scripts/wb_output.R", line)), info = line)
  }
  # a script loaded by a call that writes its path out is followed, in each spelling
  for (line in c('base::source("scripts/channel_temp_rule.R")', 'source("./scripts/channel_temp_rule.R")',
                 'sys.source(envir = new.env(), file = "scripts/channel_temp_rule.R")',
                 'ex <- parse("scripts/channel_temp_rule.R")')) {
    expect_true(rule %in% plant("scripts/wb_output.R", line), info = line)
  }
  # one of the known loaders used any other way stops the trace
  for (line in c('f_rule <- "scripts/channel_temp_rule.R"; source(f_rule)',
                 'for (f in c("scripts/channel_temp_rule.R")) sys.source(f, new.env())',
                 'source(file.path("scripts", "channel_temp_rule.R"))', 'ex <- parse(f_rule)',
                 'x <- parse(text = readLines("scripts/channel_temp_rule.R"))', "eval(ex)",
                 'lapply("scripts/channel_temp_rule.R", source)', 'lapply("scripts/channel_temp_rule.R", parse)',
                 'parallel::clusterCall(cl, source, "scripts/channel_temp_rule.R")',
                 'parallel::parLapply(cl, "scripts/channel_temp_rule.R", base::source)',
                 'src <- source; src("scripts/channel_temp_rule.R")',
                 'g <- function(f, load = source) load(f); g("scripts/channel_temp_rule.R")',
                 'do.call("source", list("scripts/channel_temp_rule.R"))')) {
    expect_error(plant("scripts/wb_output.R", line), "in a way the trace cannot follow", info = line)
  }
  # the column of these tables called `source` is not a loader
  for (line in c("x <- s$source", 'x <- s[["source"]]', "x <- data.frame(source = 1)",
                 'x <- vapply(s, "[[", "", "source")')) {
    expect_identical(plant("scripts/wb_output.R", line), character(), info = line)
  }
  # a library's function nothing calls brings nothing in; called, it does
  uncalled <- "unused <- function() wet_station_list()"
  expect_identical(plant("scripts/pcic_routed_lib.R", uncalled), character())
  expect_true("R/wet_station_list.R" %in% plant("scripts/pcic_routed_lib.R", c(uncalled, "y <- unused()")))
})

test_that("a changed file that no table reads and the list does not name is reported", {
  d <- scripts_dir()
  root <- dirname(d)
  own <- own_list(d)
  reached <- union(own_reach(table_scripts, root), own_reach(fit_scripts, root))
  expect_identical(own_unplaced(c("scripts/new.R", "R/wet_ws_sample.R", "scripts/wb_validate.R",
                                  "R/wet_catalog.R", "scripts/wb_output.R",
                                  "scripts/segment_daily_output.R"), own, reached), "scripts/new.R")
  # the commits the two tables were built at, read as the guards read them
  report_commit <- function(stem) {
    f <- sort(list.files(file.path(root, "data", "checks"), paste0("^", stem, "_[0-9]{8}[.]txt$"), full.names = TRUE),
              method = "radix")
    skip_if_not(length(f) > 0, "no segment table report")
    sub("^wet commit ([0-9a-f]+)[ ;].*", "\\1", grep("^wet commit ", readLines(f[length(f)]), value = TRUE))
  }
  changed <- lapply(c("segment_output", "segment_daily_output"), function(stem) {
    commit <- report_commit(stem)
    expect_match(commit, "^[0-9a-f]{7,40}$")
    out <- suppressWarnings(system2("git", c("-C", shQuote(root), "diff", "--name-only", commit, "--", "R", "scripts"),
                                    stdout = TRUE, stderr = FALSE))
    skip_if_not(is.null(attr(out, "status")), "the commit the segment tables were built at is not in this clone")
    out
  })
  left <- own_unplaced(unique(unlist(changed)), own, reached)
  # a warning and not a failure: a new script is another change's work, and only a BUILD is stopped by it
  if (length(left)) {
    warning("scripts/discharge_publish.R would stop on ", length(left), " file(s) no segment table is built from; ",
            "read each and list it in scripts/discharge_publish_own.R: ", paste(left, collapse = ", "))
  }
})
