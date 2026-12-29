# The area a gauge's observed depth is over (#389): gauge_area() in scripts/wb_cv_lib.R, taken by
# parse() because the script runs a fit when sourced, and scripts/wb_station_area_lib.R, which
# scripts/wb_stations.R reads the area with. scripts/ is not shipped to R CMD check.

script_path <- function(f) {
  p <- testthat::test_path("..", "..", "scripts", f)
  testthat::skip_if_not(file.exists(p), "scripts/ is not in the installed package")
  p
}
# the one top-level assignment to `name` in the parsed script
assigned <- function(ex, name) {
  hit <- Filter(function(e) {
    is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(name))
  }, ex)
  stopifnot(length(hit) == 1L)
  hit[[1]]
}
gauge_area_fun <- function() {
  ex <- as.list(parse(script_path("wb_cv_lib.R"), keep.source = FALSE))
  e <- new.env()
  eval(assigned(ex, "gauge_area"), e)
  e$gauge_area
}
area_lib <- function() {
  e <- new.env(parent = asNamespace("wet"))
  sys.source(script_path("segment_lut_area_lib.R"), envir = e)
  sys.source(script_path("wb_station_area_lib.R"), envir = e)
  e
}
# two gauges on their polygon's own code and one partway up its polygon
gauges <- function() {
  data.frame(station_number = c("08AA001", "08AA002", "08AA003"), upstream_area_m2 = c(5e8, 3.3886e8, 2e7),
             gauge_area_m2 = c(NA, 3.188e8, NA), area_source = c("polygon", "mainflow_tree", "polygon"))
}

test_that("a gauge partway up its polygon takes the tree's area and keeps the polygon's", {
  f <- gauge_area_fun()
  out <- f(gauges())
  expect_identical(out$upstream_area_m2, c(5e8, 3.188e8, 2e7))
  expect_identical(out$polygon_area_m2, c(5e8, 3.3886e8, 2e7))
  # nothing else moves, rows included
  expect_identical(out[names(gauges())[-2]], gauges()[-2])
  # none in the case: both areas are the polygon's
  g <- gauges()[c(1, 3), ]
  expect_identical(f(g)$upstream_area_m2, g$upstream_area_m2)
  expect_identical(f(g)$polygon_area_m2, g$upstream_area_m2)
})

test_that("the observed depth scales by the ratio of the two areas", {
  f <- gauge_area_fun()
  # with_predictors() itself, on a made-up run of one basin
  wp <- assigned(as.list(parse(script_path("wb_cv_lib.R"), keep.source = FALSE)), "with_predictors")
  dir <- withr::local_tempdir()
  dir.create(file.path(dir, "upstream"))
  g <- gauges()
  saveRDS(data.frame(watershed_feature_id = 1:3, wscode = "100", localcode = "100", area_m2 = 1,
                     upstream_area_m2 = g$upstream_area_m2, bc_fraction = 1, coverage = 1, z01 = 1, zp01 = 900),
          file.path(dir, "upstream", "100.rds"))
  st <- data.frame(g[c("station_number", "gauge_area_m2", "area_source")], watershed_feature_id = 1:3,
                   drainage_area_gross_km2 = c(500, 320, 20))
  mon <- data.frame(station_number = rep(g$station_number, 13), month = rep(0:12, each = 3), q_m3s = 7,
                    share = 1 / 12)
  run <- function(st) {
    e <- new.env(parent = asNamespace("wet"))
    e$gauge_area <- f
    e$key_dir <- dir
    eval(wp, e)
    e$with_predictors(st, mon)
  }
  new <- run(st)
  old <- run(transform(st, gauge_area_m2 = NA_real_, area_source = "polygon"))
  expect_equal(new$obs, old$obs * c(1, 3.3886 / 3.188, 1), tolerance = 1e-12)
  expect_equal(new$obs[2], 7 * 365.25 * 86400 / 3.188e8 * 1000, tolerance = 1e-12)
  expect_equal(new$area_km2, c(500, 318.8, 20), tolerance = 1e-12)
  expect_equal(new$polygon_area_m2, g$upstream_area_m2)
  expect_equal(new$area_ratio_fwa[2], 318.8 / 320, tolerance = 1e-12)
  # shares and predictors do not depend on the area
  same <- c("share_01", "share_12", "z01", "zp01", "bc_fraction", "coverage")
  expect_identical(new[same], old[same])
})

test_that("a stations file with no gauge area, or a bad one, stops", {
  f <- gauge_area_fun()
  g <- gauges()
  for (k in c("gauge_area_m2", "area_source")) expect_error(f(g[setdiff(names(g), k)]), "scripts/wb_stations.R")
  for (a in list(0, -1, NA_real_, Inf, NaN)) {
    x <- g
    x$gauge_area_m2[2] <- a
    expect_error(f(x), "08AA002")
  }
  # an area on a gauge marked as the polygon's, and a mark that is neither
  x <- g
  x$gauge_area_m2[1] <- 4e8
  expect_error(f(x), "08AA001")
  for (m in c(NA, "tree")) {
    x <- g
    x$area_source[3] <- m
    expect_error(f(x), "08AA003")
  }
})

test_that("the stations file's area is the tree's in the case and NA elsewhere", {
  e <- area_lib()
  st <- data.frame(station_number = paste0("08AA00", 1:6), linear_feature_id = c(11, 12, 13, 14, NA, 12),
                   watershed_feature_id = c(1L, 2L, 3L, 4L, NA, 2L))
  seg <- data.frame(linear_feature_id = c(14, 13, 12, 11), watershed_feature_id = c(4L, 3L, 2L, 1L),
                    own_line = c(FALSE, TRUE, TRUE, TRUE), sl = c("100.2", "100.1", "100.5", "100.3"),
                    pl = c("100.1", "100.4", "100.4", "100.3"), poly_lower = c(TRUE, FALSE, TRUE, FALSE),
                    area_tree_m2 = c(1e6, 2e6, 3e6, 4e6))
  out <- e$sta_area(st, seg)
  # same code, downstream, upstream, off its line, no segment, a second gauge on one segment
  expect_identical(out$gauge_area_m2, c(NA, 3e6, NA, NA, NA, 3e6))
  expect_identical(out$area_source, c("polygon", "mainflow_tree", "polygon", "polygon", NA, "mainflow_tree"))
  expect_identical(out[names(st)], st)
  # a snapped segment the read does not return, or returns twice
  expect_error(e$sta_area(st, seg[-3, ]), "12")
  expect_error(e$sta_area(st, rbind(seg, seg[1, ])), "twice")
  # the snap's polygon is not the lookup's
  bad <- st
  bad$watershed_feature_id[2] <- 9L
  expect_error(e$sta_area(bad, seg), "08AA002")
  # in the case with no area in the tree; outside it the tree is not asked
  for (a in list(NA_real_, 0, -5)) {
    x <- seg
    x$area_tree_m2[3] <- a
    expect_error(e$sta_area(st, x), "08AA002")
  }
  x <- seg
  x$area_tree_m2[4] <- NA
  expect_no_error(e$sta_area(st, x))
})

test_that("the segments read from the database are the segment tables' own", {
  e <- area_lib()
  conn <- local_fwapg()
  skip_if_not(e$sta_has_tree(conn), "no main-flow tree in this database")
  sys.source(script_path("segment_flow_lib.R"), envir = e)
  own <- wet:::wet_own_line_sql
  # the upper Bulkley's five segments of #364, two others of the group and one listed twice
  ids <- c(17076630, 17077989, 17078112, 17077858, 17077857)
  all <- e$sfl_group_segments(conn, "BULK", own)
  # and four off their polygon's own line whose polygon is coded further down all the same: only the
  # own-line test keeps them out of the case
  off <- c(17065123, 17070801, 17071231, 17071321)
  ids <- c(ids, off, all$linear_feature_id[!all$case][1:200], ids[1])
  seg <- e$sta_segments(conn, ids)
  expect_identical(seg$linear_feature_id, sort(unique(ids)))
  i <- match(seg$linear_feature_id, all$linear_feature_id)
  class <- e$sla_class(data.frame(wf = seg$watershed_feature_id, seg[c("own_line", "sl", "pl", "poly_lower")]))
  expect_identical(class == "downstream", all$case[i])
  k <- match(off, seg$linear_feature_id)
  expect_true(all(seg$poly_lower[k]))
  expect_false(any(seg$own_line[k] | class[k] == "downstream"))
  expect_identical(seg$area_tree_m2, all$area_tree_m2[i])
  expect_match(e$sta_tree_md5(seg), "^[0-9a-f]{32}$")
  x <- seg
  x$area_text[1] <- paste0(x$area_text[1], "1")
  expect_false(identical(e$sta_tree_md5(x), e$sta_tree_md5(seg)))
  expect_match(e$sta_snap_md5(conn), "^[0-9a-f]{32}$")
})
