# Functions of the zone adjustment candidates (#199, scripts/wb_zone_candidates_lib.R). scripts/ is
# not in the installed package, so these run from the source tree only. The distance and share
# tests moved with their functions to test-wet_zone_soft.R (#263).
local_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  testthat::skip_if_not_installed("terra")
  e <- new.env()
  sys.source(file.path(scripts, "wb_zone_candidates_lib.R"), envir = e)
  e
}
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
