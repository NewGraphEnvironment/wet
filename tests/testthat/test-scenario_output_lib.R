# scripts/scenario_output_lib.R (#382): the Fraser's scenario flows from PCIC's gridded CMIP5 runs.
# No test makes a request: PCIC's base is an address that refuses, and the lib is loaded into an
# environment of its own. scripts/ is not shipped, so these run under devtools::test() only.
so_root <- function() {
  root <- testthat::test_path("..", "..")
  testthat::skip_if_not(dir.exists(file.path(root, "scripts")), "scripts/ is not in the installed package")
  normalizePath(root)
}
so_env <- function(root = so_root(), env = parent.frame()) {
  testthat::skip_if_not_installed("ncdf4")
  e <- new.env()
  withr::with_dir(root, sys.source("scripts/scenario_output_lib.R", envir = e))
  e$pcic_pause <- 0
  withr::local_options(wet.pcic_lock = file.path(withr::local_tempdir(.local_envir = env), "pcic.lock"),
                       wet.pcic_base = "http://127.0.0.1:9", .local_envir = env)
  withr::defer(e$pcic_lock_release(), envir = env)
  e
}
report_lines <- function(root, stem) {
  readLines(file.path(root, "data", "checks", paste0(stem, "_20260717.txt")))
}
# a line changed by one character: its last one
one_off <- function(lines, pattern) {
  i <- grep(pattern, lines)
  stopifnot(length(i) >= 1L)
  l <- lines[i[1]]
  last <- substr(l, nchar(l), nchar(l))
  lines[i[1]] <- paste0(substr(l, 1, nchar(l) - 1L), if (last == "0") "1" else "0")
  lines
}

# ---- the runs, the periods and the files ---------------------------------------------------------

test_that("the six models and their members are scripts/scenario_basis.R's", {
  root <- so_root()
  e <- so_env(root)
  ex <- parse(file.path(root, "scripts", "scenario_basis.R"), keep.source = FALSE)
  k <- vapply(ex, function(x) is.call(x) && identical(x[[1]], as.name("<-")) && identical(x[[2]], as.name("cmip5")), NA)
  expect_identical(sum(k), 1L)
  expect_identical(e$so_cmip5, eval(ex[[which(k)]][[3]]))
  expect_identical(nrow(e$so_runs), 12L)
  expect_true("CCSM4_rcp85_r2i1p1" %in% e$so_runs$run)
  expect_identical(names(e$so_periods), c("1981-2010", "2011-2040", "2041-2070", "2070-2099"))
  expect_identical(lengths(e$so_periods, use.names = FALSE), rep(30L, 4))
})

test_that("so_need() names 2,856 one-year files, 2,136 of them after 2010, 2070 once", {
  e <- so_env()
  e$gridded_cached <- function(v, bbox, y, run, dir) if (y <= 2010) paste(run, v, y) else NA_character_
  n <- e$so_need(c(-123, 54, -122.99, 54.01), "nowhere")
  expect_identical(nrow(n), 2856L)
  expect_identical(anyDuplicated(n[c("run", "v", "y")]), 0L)
  expect_identical(sum(is.na(n$file)), 2136L)
  expect_identical(sum(n$y == 2070), 24L)
  expect_identical(range(n$y), c(1981L, 2099L))
  # the fetch asks for the last year of every run first
  o <- e$so_fetch_order(n[is.na(n$file), ])
  expect_identical(nrow(o), 2136L)
  expect_true(all(o$y[1:24] == 2099L))
  expect_setequal(o$run[1:24], e$so_runs$run)
  expect_false(is.unsorted(o$y[-(1:24)]))
})

# ---- the accumulation, on a made-up basin --------------------------------------------------------
# A main stem of two polygons, 1 below 2, with a tributary, 3, joining between them; 4 is on the main
# stem above 2, its centroid on a cell with no value.
toy_ws <- function() {
  data.frame(watershed_feature_id = 1:4, watershed_group_code = "SALR",
             wscode = c("100", "100", "100.300000", "100"),
             localcode = c("100.100000", "100.500000", "100.300000", "100.700000"),
             area_m2 = c(3.1e6, 5.7e6, 7.3e6, 2.9e6),
             lon = c(-123, -122.9375, -122.9375, -122.875), lat = 54)
}
toy_bbox <- c(-123.01, 53.99, -122.87, 54.01)
# one year of one variable where wet_pcic_fetch() looks for it: three cells, constant through the
# year at `x` mm a day, the third with no value
toy_year <- function(dir, run, v, y, x) {
  a <- sprintf("%d-01-01", y)
  b <- sprintf("%d-12-31", y)
  ix <- wet_pcic_index(toy_bbox, a, b)
  days <- seq(as.Date(a), as.Date(b), by = "day")
  r <- terra::rast(nrows = 1, ncols = 3, nlyrs = length(days), xmin = -123.03125, xmax = -122.84375,
                   ymin = 53.96875, ymax = 54.03125, crs = "EPSG:4326")
  terra::values(r) <- matrix(c(x, NA), 3, length(days))
  terra::time(r) <- days
  f <- file.path(dir, sprintf("%s_%s_t%d-%d_y%d-%d_x%d-%d.nc", run, v, ix$time[1], ix$time[2], ix$lat[1], ix$lat[2],
                              ix$lon[1], ix$lon[2]))
  terra::writeCDF(r, f, varname = v)
  f
}
toy_run <- function(dir, run = "g_rcp45_r1") {
  c(toy_year(dir, run, "RUNOFF", 1983, c(1.3, 0.4)), toy_year(dir, run, "RUNOFF", 1984, c(1.7, 0.6)),
    toy_year(dir, run, "BASEFLOW", 1983, c(0.21, 0.35)), toy_year(dir, run, "BASEFLOW", 1984, c(0.19, 0.45)))
}

test_that("so_depths() is a hand sum of RUNOFF and BASEFLOW over the covered upstream area", {
  e <- so_env()
  dir <- withr::local_tempdir()
  toy_run(dir)
  ws <- toy_ws()
  d <- e$so_depths("g_rcp45_r1", 1983:1984, toy_bbox, dir, ws, NULL)
  expect_named(d, c("watershed_feature_id", sprintf("m%02d", 1:12), "coverage", "upstream_area_m2"))
  # mm a day in each year, the two components added: cell 1, cell 2
  cell <- rbind(`1983` = c(1.3 + 0.21, 0.4 + 0.35), `1984` = c(1.7 + 0.19, 0.6 + 0.45))
  jan <- 31 * colMeans(cell)
  feb <- (28 * cell[1, ] + 29 * cell[2, ]) / 2
  a <- ws$area_m2
  at1 <- function(x) (x[1] * a[1] + x[2] * (a[2] + a[3])) / (a[1] + a[2] + a[3])
  expect_equal(d$m01, c(at1(jan), jan[2], jan[2], NA), tolerance = 1e-6)
  expect_equal(d$m02, c(at1(feb), feb[2], feb[2], NA), tolerance = 1e-6)
  expect_equal(d$upstream_area_m2, c(sum(a), a[2] + a[4], a[3], a[4]))
  expect_equal(d$coverage, c(sum(a[1:3]) / sum(a), a[2] / (a[2] + a[4]), 1, 0))
})

test_that("the covered mean times coverage is wet_upstream_mean()'s total mean, and a wrong one is seen", {
  e <- so_env()
  dir <- withr::local_tempdir()
  toy_run(dir)
  ws <- toy_ws()
  m <- e$so_monthly("g_rcp45_r1", 1983:1984, toy_bbox, dir)
  d <- e$so_accumulate(m, ws, NULL)
  expect_lt(e$so_identity(d, m, ws, NULL, month = 7L), 1e-12)
  bad <- d
  bad$m07[2] <- bad$m07[2] * 1.001
  expect_gt(e$so_identity(bad, m, ws, NULL, month = 7L), 5e-4)
  # a value where the other function has none is not passed over
  bad <- d
  bad$m07[4] <- 1
  expect_error(e$so_identity(bad, m, ws, NULL, month = 7L), "no value")
})

test_that("the pairwise oracle gives the same depths, and a wrong one is seen", {
  e <- so_env()
  dir <- withr::local_tempdir()
  toy_run(dir)
  ws <- toy_ws()
  m <- e$so_monthly("g_rcp45_r1", 1983:1984, toy_bbox, dir)
  d <- e$so_accumulate(m, ws, NULL)
  up <- list(1:4, c(2, 4), 3, 4)
  pairs <- data.frame(watershed_feature_id = rep(1:4, lengths(up)), id_up = unlist(up))
  pairs$area_up_m2 <- ws$area_m2[pairs$id_up]
  o <- e$so_oracle(d, m, ws, pairs)
  expect_identical(o$n, 4L)
  expect_lt(o$depth, 1e-12)
  expect_lt(o$area, 1e-12)
  bad <- d
  bad$m03[1] <- bad$m03[1] * 1.001
  expect_gt(e$so_oracle(bad, m, ws, pairs)$depth, 5e-4)
  expect_gt(e$so_oracle(d, m, ws, pairs[-2, ])$area, 1e-3)
})

# ---- the cache -----------------------------------------------------------------------------------

test_that("so_cache() makes an accumulation once, and again when what it rests on moves", {
  e <- so_env()
  dir <- withr::local_tempdir()
  root <- withr::local_tempdir()
  files <- toy_run(dir)
  ws <- toy_ws()
  made <- 0L
  get <- function(ws, files) {
    e$so_cache(root, "g_rcp45_r1", "1983-1984", files, e$so_basin_md5(ws, NULL), "code", function() {
      made <<- made + 1L
      e$so_depths("g_rcp45_r1", 1983:1984, toy_bbox, dir, ws, NULL)
    })
  }
  a <- get(ws, files)
  b <- get(ws, files)
  expect_identical(made, 1L)
  expect_identical(a$d, b$d)
  expect_identical(c(a$made, b$made), c(TRUE, FALSE))
  expect_identical(a$files_md5, e$so_files_md5(files))
  moved <- ws
  moved$area_m2[3] <- moved$area_m2[3] + 1e-3
  expect_true(get(moved, files)$made)
  # the same files under one byte changed
  cat("x", file = files[1], append = TRUE)
  expect_true(get(ws, files)$made)
  expect_identical(made, 3L)
})

test_that("the cache key moves with the version constant and the code, not with a comment in the lib", {
  root <- so_root()
  copy <- withr::local_tempdir()
  for (k in c("R", "scripts")) file.copy(file.path(root, k), copy, recursive = TRUE)
  key <- function() {
    e <- so_env(copy)
    withr::with_dir(copy, e$so_key("run", "1981-2010", "files", "basin", e$so_code_md5()))
  }
  first <- key()
  f <- file.path(copy, "scripts", "scenario_output_lib.R")
  was <- readLines(f)
  writeLines(c("# another comment", was), f)
  expect_identical(key(), first)
  i <- grep("^so_version <- [0-9]+L", was)
  expect_length(i, 1L)
  writeLines(replace(was, i, "so_version <- 999L"), f)
  expect_false(identical(key(), first))
  writeLines(was, f)
  cat("\n", file = file.path(copy, "R", "wet_upstream_sums.R"), append = TRUE)
  expect_false(identical(key(), first))
})

test_that("the code in the key is every file of R/ the accumulation reaches", {
  root <- so_root()
  e <- so_env(root)
  file_of <- walk_wet_files(root)
  reached <- walk_wet(c("wet_pcic_monthly", "wet_ws_sample", "wet_upstream_means"), file_of)
  expect_setequal(e$so_code_files, file.path("R", unique(unname(file_of[reached]))))
})

# ---- a segment's flow ----------------------------------------------------------------------------

test_that("a segment takes its polygon's depth, and the tree's area where it is measured further down", {
  e <- so_env()
  s <- sf_segments()
  codes <- data.frame(wf = s$watershed_feature_id, s[c("own_line", "sl", "pl", "poly_lower")])
  s$case <- e$sla_class(codes) == "downstream"
  p <- sf_polygons()
  d <- data.frame(watershed_feature_id = p$watershed_feature_id)
  d[sprintf("m%02d", 1:12)] <- outer(c(1, 0.6, 0.4), 11 + 7 * sin(1:12))
  d$coverage <- c(1, 0.8, 1)
  d$upstream_area_m2 <- p$upstream_area_m2
  o <- e$so_segment(d, s[1:6, ])
  expect_identical(o$linear_feature_id, 11:16)
  expect_identical(dim(o$q_m3s), c(6L, 13L))
  # the polygon's depth and coverage on every segment of it, the case and the side channel included
  expect_identical(o$runoff_mm[2, ], o$runoff_mm[1, ])
  expect_identical(o$runoff_mm[5, ], o$runoff_mm[1, ])
  expect_equal(o$runoff_mm[1, 1], sum(d[1, sprintf("m%02d", 1:12)]))
  expect_identical(o$coverage, c(1, 1, 0.8, 0.8, 1, 1))
  expect_identical(o$area_source, c("polygon", "mainflow_tree", "polygon", "polygon", "polygon", "mainflow_tree"))
  # flow: the depth over the polygon's area, and over the tree's in the case
  flow <- function(mm, area, days) mm / 1000 * area / (days * 86400)
  expect_equal(o$q_m3s[1, 8], flow(d$m07[1], 117.31e6, 31))
  expect_equal(o$q_m3s[2, 8], flow(d$m07[1], 41.93e6, 31))
  expect_equal(o$q_m3s[5, 8], flow(d$m07[1], 117.31e6, 31))
  expect_equal(o$q_m3s[3, 3], flow(d$m02[2], 23.77e6, 28.25))
  # the twelve months' volumes are the year's
  expect_equal(as.vector(o$q_m3s[, -1] %*% wet_month_days()), o$q_m3s[, 1] * 365.25)
  # a segment whose polygon is not in the accumulation is refused, not dropped
  expect_error(e$so_segment(d[-3, ], s[1:6, ]), "polygon")
})

test_that("a change is a period's value less the same run's baseline, its percent undefined on zero", {
  e <- so_env()
  x <- e$so_change(c(2, 0, 4, NA), c(3, 1, 3, 1))
  expect_identical(x$dq, c(1, 1, -1, NA))
  expect_identical(x$pct, c(50, NA, -25, NA))
  expect_error(e$so_change(1:3, 1:2), "length")
})

test_that("the ensemble is the median, lowest and highest, on an odd and an even count", {
  e <- so_env()
  x <- rbind(c(5, 1, 9, 2), c(-1, -7, 3, 8))
  expect_identical(e$so_ensemble(x), list(median = c(3.5, 1), lowest = c(1, -7), highest = c(9, 8)))
  expect_identical(e$so_ensemble(x[, 1:3]), list(median = c(5, -1), lowest = c(1, -7), highest = c(9, 3)))
  # a row short of a model has no statistic
  x[2, 1] <- NA
  expect_identical(e$so_ensemble(x)$median, c(3.5, NA))
  expect_identical(e$so_ensemble(x)$highest, c(9, NA))
})

# ---- the references outside the build ------------------------------------------------------------

test_that("each run's 1981-2010 files are held to rule 5's report", {
  root <- so_root()
  e <- so_env(root)
  l <- report_lines(root, "scenario_basis")
  run <- "HadGEM2-ES_rcp85_r1i1p1"
  md5 <- "8cf6c9efe918ec4da4e3b0d71306b975"
  expect_match(e$so_hold_files(run, 60L, md5, l), "rule 5's")
  expect_error(e$so_hold_files(run, 60L, md5, one_off(l, paste0("^  ", run))), run)
  expect_error(e$so_hold_files(run, 59L, md5, l), run)
  expect_error(e$so_hold_files("HadGEM2-ES_rcp26_r1i1p1", 60L, md5, l), "rcp26")
  pnw <- "428be6535b76330eb3e37c903a22fd03"
  expect_match(e$so_hold_files(e$so_pnw_run, 60L, pnw, l), "rule 5's")
  expect_error(e$so_hold_files(e$so_pnw_run, 60L, pnw, one_off(l, "^PNWNAmet gridded files")), "TPS_gridded")
  # every run has its line
  expect_true(all(vapply(e$so_runs$run, function(r) sum(startsWith(l, paste0("  ", r, ": "))) == 1L, NA)))
})

test_that("the tree, the lookup and the case are held to the segment report, and its count for a basin is read", {
  root <- so_root()
  e <- so_env(root)
  l <- report_lines(root, "segment_output")
  rd <- list(tree_md5 = "178f5c304b0db6c6f289eb91bcd3b1a9", lut_md5 = "1b725daa5a92306c20615d4275861e60",
             case_md5 = "bc22406403b6d03ae4088b4e21768146")
  expect_length(e$so_hold_inputs(rd, l), 3L)
  for (p in c("^main-flow tree: ", "^lookup: ", "^segments further down their river: ")) {
    expect_error(e$so_hold_inputs(rd, one_off(l, p)), sub("\\^", "", sub(": $", "", p)))
  }
  expect_identical(e$so_basin_segments(l, "100"), 1012101L)
  expect_error(e$so_basin_segments(l, "101"), "101")
})

test_that("the bundle and the gauges are rule 5's", {
  root <- so_root()
  e <- so_env(root)
  l <- report_lines(root, "scenario_basis")
  f <- file.path(root, "inst", "vignette-data", "monthly_values.rds")
  md5 <- unname(tools::md5sum(f))
  expect_silent(e$so_hold_bundle(md5, l))
  expect_error(e$so_hold_bundle(md5, one_off(l, "^bundle: ")), "bundle")
  g <- e$so_gauges(l)
  expect_identical(nrow(g), 73L)
  expect_identical(g$station_number[1], "08JA015")
  expect_identical(sum(g$glacier > 0.05), 11L)
  expect_error(e$so_gauges(l[-grep("^08MF062 ", l)]), "72")
})

test_that("the pilot's parity refuses a site changed by one character", {
  root <- so_root()
  e <- so_env(root)
  l <- report_lines(root, "channel_scale_pilot")
  q <- c(salmon = 20.45, hope = 2476.28)
  expect_length(e$parity_lines(q, l), 2L)
  expect_error(e$parity_lines(q, sub("20.45", "20.46", l, fixed = TRUE)), "salmon")
})

# ---- the fetch -----------------------------------------------------------------------------------

test_that("so_fetch() asks for each file once, in order, and stops at the first failure", {
  e <- so_env()
  dir <- withr::local_tempdir()
  asked <- character()
  e$gridded_fetch <- function(v, bbox, y, run, dir, f_log) {
    asked <<- c(asked, paste(run, v, y))
    if (length(asked) == 3L) stop("PCIC answered HTTP 404")
    "file"
  }
  need <- data.frame(run = "r", v = c("RUNOFF", "BASEFLOW"), y = c(2099L, 2099L, 2011L, 2011L))
  expect_error(suppressMessages(e$so_fetch(need, toy_bbox, dir, "log")), "404")
  expect_identical(asked, c("r RUNOFF 2099", "r BASEFLOW 2099", "r RUNOFF 2011"))
})

test_that("the common and leap years' size bands are read, and a file outside its own is named and stops the build", {
  e <- so_env()
  dir <- withr::local_tempdir()
  f <- file.path(dir, c("a", "b", "c", "d"))
  for (i in 1:4) writeBin(raw(c(365, 366, 366, 100)[i]), f[i])
  y <- c(1981L, 1984L, 2012L, 2099L)
  ref <- e$so_size_bands(f[1:2], y[1:2])
  expect_identical(e$so_size_out(f[3:4], y[3:4], ref), f[4])
  # the build's use of them: a later file cut short stops it, one not yet cached does not
  n <- data.frame(y = c(y, 2050L), file = c(f, NA))
  n$y[3] <- 1988L
  expect_error(e$so_hold_sizes(n), "1 cached files .*: d$")
  expect_identical(e$so_hold_sizes(n[-4, ]), 0L)
  writeBin(raw(365), f[4])
  expect_identical(e$so_hold_sizes(n), 1L)
  # 2100 is not reached, and 2000 is a leap year
  expect_identical(e$so_leap(c(1981, 1984, 2000, 2099)), c(FALSE, TRUE, TRUE, FALSE))
})
