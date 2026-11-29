# Functions of the zone adjustment candidates (#199, scripts/wb_zone_candidates_lib.R). scripts/ is
# not in the installed package, so these run from the source tree only.
local_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  testthat::skip_if_not_installed("terra")
  e <- new.env()
  sys.source(file.path(scripts, "wb_zone_candidates_lib.R"), envir = e)
  e
}
# a small longitude-latitude grid at 50 N: zone 1 west of -120, zone 2 east of it
two_zones <- function(nc = 40, nr = 20, res = 1 / 120) {
  r <- terra::rast(nrows = nr, ncols = nc, xmin = -120 - nc / 2 * res, xmax = -120 + nc / 2 * res,
                   ymin = 50, ymax = 50 + nr * res, crs = "EPSG:4326")
  terra::values(r) <- rep(c(rep(1, nc / 2), rep(2, nc / 2)), nr)
  r
}
km_per_cell <- function(r) unname(terra::res(r)[1]) * 111.32 * cos(50.08 * pi / 180)

test_that("a zone's distance is 0 inside it and the distance to its nearest cell outside", {
  lib <- local_lib()
  z <- two_zones()
  d <- lib$zc_zone_dist(z, cap_km = 100)
  expect_equal(names(d), c("d01", "d02"))
  m1 <- terra::as.matrix(d[["d01"]], wide = TRUE)
  m2 <- terra::as.matrix(d[["d02"]], wide = TRUE)
  expect_true(all(m1[, 1:20] == 0))
  expect_true(all(m2[, 21:40] == 0))
  # the 5th cell east of the line is 5 cells from zone 1's last column, centre to centre
  cell <- km_per_cell(z)
  expect_equal(m1[10, 25], 5 * cell, tolerance = 0.01)
  expect_equal(m2[10, 16], 5 * cell, tolerance = 0.01)
  # the cap leaves NA beyond it
  dc <- lib$zc_zone_dist(z, cap_km = 3 * cell + 0.01)
  mc <- terra::as.matrix(dc[["d01"]], wide = TRUE)
  expect_true(all(is.na(mc[, 25:40])))
  expect_false(anyNA(mc[, 1:23]))
})

test_that("the direction is held: swapping target and NA would put 0 outside the zone", {
  lib <- local_lib()
  z <- two_zones()
  # the defect restored once: distance from the zone's own cells to the rest
  wrong <- terra::distance(terra::ifel(z == 1, NA, 1), unit = "km", method = "haversine")
  right <- lib$zc_zone_dist(z, cap_km = 100)[["d01"]]
  expect_false(isTRUE(all.equal(terra::values(wrong), terra::values(right))))
  expect_true(all(terra::as.matrix(right, wide = TRUE)[, 1:20] == 0))
})

test_that("soft shares sum to 1, are symmetric at a straight line and keep cells far from it", {
  lib <- local_lib()
  z <- two_zones()
  cell <- km_per_cell(z)
  d <- lib$zc_zone_dist(z, cap_km = 100)
  sh <- lib$zc_zone_soft(d, width_km = 10 * cell)
  expect_equal(names(sh), c("z01", "z02"))
  s <- terra::values(sum(sh), mat = FALSE)
  expect_true(all(abs(s - 1) < 1e-12))
  a <- terra::as.matrix(sh[["z01"]], wide = TRUE)
  b <- terra::as.matrix(sh[["z02"]], wide = TRUE)
  # equal distance either side of the line, mirrored shares
  expect_equal(a[, 20], b[, 21], tolerance = 1e-9)
  expect_equal(a[, 18], b[, 23], tolerance = 1e-9)
  # half a band is 5 cells: a cell 6 or more cells from the other zone keeps share 1
  expect_true(all(a[, 1:14] == 1))
  expect_true(all(b[, 27:40] == 1))
  expect_true(all(a[, 20] < 1 & a[, 20] > 0.5))
})

test_that("a band narrower than a cell is the indicator", {
  lib <- local_lib()
  z <- two_zones()
  d <- lib$zc_zone_dist(z, cap_km = 100)
  for (w in c(0, km_per_cell(z) * 0.9)) {
    sh <- lib$zc_zone_soft(d, width_km = w)
    expect_equal(terra::values(sh[["z01"]], mat = FALSE), as.numeric(terra::values(z, mat = FALSE) == 1))
  }
})

test_that("three zones meeting share out to 1, and NA stays NA", {
  lib <- local_lib()
  z <- two_zones()
  m <- terra::as.matrix(z, wide = TRUE)
  m[1:10, 21:40] <- 3
  m[20, 1:3] <- NA
  terra::values(z) <- as.vector(t(m))
  cell <- km_per_cell(z)
  d <- lib$zc_zone_dist(z, cap_km = 100)
  sh <- lib$zc_zone_soft(d, width_km = 8 * cell)
  expect_equal(names(sh), c("z01", "z02", "z03"))
  s <- terra::values(sum(sh), mat = FALSE)
  expect_true(all(abs(s - 1) < 1e-12))
  # the corner where three meet carries all three
  v <- terra::extract(sh, cbind(terra::xFromCol(z, 21), terra::yFromRow(z, 10)))
  expect_true(all(unlist(v) > 0))
  # a hole in the zone raster has a share from its distances (masking is the caller's)
  expect_false(anyNA(terra::values(sh[["z01"]])))
  # a cell no zone weighs is NA
  dd <- d
  terra::values(dd) <- NA
  expect_error(lib$zc_zone_soft(dd, 1), "no zone has any weight")
})

test_that("slope is percent rise over run, and a south face is brighter than a north face", {
  lib <- local_lib()
  r <- terra::rast(nrows = 30, ncols = 30, xmin = 0, xmax = 30000, ymin = 0, ymax = 30000, crs = "EPSG:3005")
  # a plane rising 10 m per 100 m to the north: a 10 % slope facing south
  terra::values(r) <- 0.1 * terra::crds(r, na.rm = FALSE)[, 2]
  t <- lib$zc_terrain(r)
  expect_equal(names(t), c("slope", "solar"))
  expect_equal(stats::median(terra::values(t[["slope"]]), na.rm = TRUE), 10, tolerance = 1e-6)
  south <- stats::median(terra::values(t[["solar"]]), na.rm = TRUE)
  terra::values(r) <- -terra::values(r)  # now facing north
  north <- stats::median(terra::values(lib$zc_terrain(r)[["solar"]]), na.rm = TRUE)
  expect_gt(south, north)
  # with the sun at 45 degrees from the south, a 10 % south face: cos(45 - atan(0.1))
  expect_equal(south, cos(pi / 4 - atan(0.1)), tolerance = 1e-6)
  expect_gte(min(terra::values(t[["solar"]]), na.rm = TRUE), 0)
})

test_that("the mask fill leaves values only on the mask and fills its holes", {
  lib <- local_lib()
  r <- terra::rast(nrows = 6, ncols = 6, xmin = 0, xmax = 6, ymin = 0, ymax = 6)
  terra::values(r) <- 1:36
  bad <- terra::rast(r)
  terra::values(bad) <- c(rep(TRUE, 6), rep(FALSE, 30))
  x <- r
  x[15] <- NA
  f <- lib$zc_fill_mask(x, bad)
  expect_equal(unname(f$filled), 1)
  v <- terra::values(f$x, mat = FALSE)
  expect_true(all(is.na(v[1:6])))
  expect_false(anyNA(v[7:36]))
  expect_equal(v[15], mean(c(8, 9, 10, 14, 16, 20, 21, 22)))
})

test_that("the frame replaces every zone column, in zone order, and leaves the input alone", {
  lib <- local_lib()
  d <- data.frame(watershed_feature_id = 1:3, obs = 1, z01 = c(1, 0, 0.5), zp01 = 1, z07 = 0, zp07 = 0, z02 = 1,
                  zp02 = 1, zone = "01")
  sh <- data.frame(watershed_feature_id = 3:1, z10 = c(0.2, 0, 0), zp10 = 1, z03 = 0.8, zp03 = 2, z05 = 0,
                   zp05 = 0, z09 = c(0, 1, 1), zp09 = 3)
  out <- lib$zc_frame(d, sh)
  expect_equal(grep("^zp?[0-9]+$", names(out), value = TRUE), c("z03", "zp03", "z09", "zp09", "z10", "zp10"))
  expect_equal(out$z10, c(0, 0, 0.2))
  expect_equal(out$zone, d$zone)
  expect_true("z07" %in% names(d))
  expect_error(lib$zc_frame(d, sh[1:2, ]), "have no shares")
  sh$z03[1] <- NA
  expect_error(lib$zc_frame(d, sh), "NA")
})

test_that("step pairs share an edge, cross a zone line and differ in the shipped adjustment", {
  lib <- local_lib()
  zone <- matrix(c(1, 1, 2,
                   1, 3, 2,
                   NA, 3, 3), 3, byrow = TRUE)
  ship <- matrix(c(0, 0, 0,
                   0, 5, 0,
                   9, 5, 5), 3, byrow = TRUE)
  p <- lib$zc_step_pairs(zone, ship)
  # edges across zones: (1,2)-(1,3) 1|2, (2,1)-(2,2) 1|3, (2,2)-(2,3) 3|2, (1,2)-(2,2) 1|3,
  # (2,3)-(3,3) 2|3, (1,3)-(2,3) is 2|2 and the NA cell has none
  expect_equal(nrow(p$pairs) + p$n_equal, 5)
  expect_equal(p$n_equal, 1)  # (1,2)-(1,3): zones 1 and 2 both adjust by 0
  ab <- cbind(ship[p$pairs[, "a"]], ship[p$pairs[, "b"]])
  expect_true(all(ab[, 1] != ab[, 2]))
})

test_that("the nested trait score is held out: a fold's observations do not move its own values", {
  lib <- local_lib()
  set.seed(1)
  n <- 60
  d <- data.frame(station_number = sprintf("S%02d", 1:n), watershed_feature_id = 1:n, obs = runif(n, 200, 800),
                  slope = runif(n), solar = runif(n))
  d$z01 <- as.numeric(1:n <= 30)
  d$z02 <- 1 - d$z01
  d$p_yr <- runif(n, 400, 1200)
  d$zp01 <- d$z01 * d$p_yr
  d$zp02 <- d$z02 * d$p_yr
  d$raw <- d$obs * runif(n, 0.7, 1.3)
  fold <- rep(1:6, each = 10)
  cva <- function(dd, ff, v) {
    ann <- rep(NA_real_, nrow(dd))
    for (f in unique(ff)) {
      tr <- ff != f
      ann[!tr] <- wet_wb_adjust(wet_wb_fit(dd[tr, ], min_gauges = 3, pooled_adjust = v), dd[!tr, ])
    }
    ann
  }
  a <- lib$zc_nested(d, fold, c("slope", "solar"), "none", cva)
  d2 <- d
  d2$obs[fold == 3] <- d2$obs[fold == 3] * 2
  b <- lib$zc_nested(d2, fold, c("slope", "solar"), "none", cva)
  expect_equal(a$value[fold == 3], b$value[fold == 3])
  expect_false(isTRUE(all.equal(a$value[fold == 1], b$value[fold == 1])))
  expect_false(anyNA(a$value))
})
