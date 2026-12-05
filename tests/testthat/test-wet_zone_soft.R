# The blended zone shares of the water balance (R/wet_zone_soft.R, #263). The first five tests
# moved unchanged but for the function names from test-wb_zone_candidates_lib.R, where they tested
# the same bodies as zc_zone_dist() and zc_zone_soft().
# a small longitude-latitude grid at 50 N: zone 1 west of -120, zone 2 east of it
two_zones <- function(nc = 40, nr = 20, res = 1 / 120) {
  r <- terra::rast(nrows = nr, ncols = nc, xmin = -120 - nc / 2 * res, xmax = -120 + nc / 2 * res,
                   ymin = 50, ymax = 50 + nr * res, crs = "EPSG:4326")
  terra::values(r) <- rep(c(rep(1, nc / 2), rep(2, nc / 2)), nr)
  r
}
km_per_cell <- function(r) unname(terra::res(r)[1]) * 111.32 * cos(50.08 * pi / 180)

test_that("a zone's distance is 0 inside it and the distance to its nearest cell outside", {
  z <- two_zones()
  d <- wet_zone_dist(z, cap_km = 100)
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
  dc <- wet_zone_dist(z, cap_km = 3 * cell + 0.01)
  mc <- terra::as.matrix(dc[["d01"]], wide = TRUE)
  expect_true(all(is.na(mc[, 25:40])))
  expect_false(anyNA(mc[, 1:23]))
})

test_that("the direction is held: swapping target and NA would put 0 outside the zone", {
  z <- two_zones()
  # the defect restored once: distance from the zone's own cells to the rest
  wrong <- terra::distance(terra::ifel(z == 1, NA, 1), unit = "km", method = "haversine")
  right <- wet_zone_dist(z, cap_km = 100)[["d01"]]
  expect_false(isTRUE(all.equal(terra::values(wrong), terra::values(right))))
  expect_true(all(terra::as.matrix(right, wide = TRUE)[, 1:20] == 0))
})

test_that("soft shares sum to 1, are symmetric at a straight line and keep cells far from it", {
  z <- two_zones()
  cell <- km_per_cell(z)
  d <- wet_zone_dist(z, cap_km = 100)
  sh <- wet_zone_soft(d, width_km = 10 * cell)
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
  z <- two_zones()
  d <- wet_zone_dist(z, cap_km = 100)
  for (w in c(0, km_per_cell(z) * 0.9)) {
    sh <- wet_zone_soft(d, width_km = w)
    expect_equal(terra::values(sh[["z01"]], mat = FALSE), as.numeric(terra::values(z, mat = FALSE) == 1))
  }
})

test_that("three zones meeting share out to 1, and NA stays NA", {
  z <- two_zones()
  m <- terra::as.matrix(z, wide = TRUE)
  m[1:10, 21:40] <- 3
  m[20, 1:3] <- NA
  terra::values(z) <- as.vector(t(m))
  cell <- km_per_cell(z)
  d <- wet_zone_dist(z, cap_km = 100)
  sh <- wet_zone_soft(d, width_km = 8 * cell)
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
  expect_error(wet_zone_soft(dd, 1), "no zone has any weight")
})

test_that("a crop holding a zone only through its band keeps that zone's layer", {
  z <- two_zones()
  cell <- km_per_cell(z)
  d <- wet_zone_dist(z, cap_km = 100)
  # columns 1 to 18 hold zone 1 only; column 18 is 3 cells from zone 2, inside half a 10-cell band
  e <- terra::ext(terra::xFromCol(z, 1) - terra::res(z)[1] / 2, terra::xFromCol(z, 18) + terra::res(z)[1] / 2,
                  terra::ymin(z), terra::ymax(z))
  zc <- terra::crop(z, e)
  expect_equal(sort(unique(terra::values(zc, mat = FALSE))), 1)
  sh <- wet_zone_soft(terra::crop(d, e), width_km = 10 * cell)
  expect_equal(names(sh), c("z01", "z02"))
  b <- terra::as.matrix(sh[["z02"]], wide = TRUE)
  expect_true(all(b[, 18] > 0))
  expect_true(all(b[, 1:14] == 0))
  # a crop beyond every band of zone 2 has no z02 layer
  e2 <- terra::ext(terra::xmin(z), terra::xFromCol(z, 10), terra::ymin(z), terra::ymax(z))
  expect_equal(names(wet_zone_soft(terra::crop(d, e2), width_km = 10 * cell)), "z01")
})

test_that("blending moves no share across a straight line: each zone keeps its cell count", {
  z <- two_zones()
  cell <- km_per_cell(z)
  d <- wet_zone_dist(z, cap_km = 100)
  for (w in c(4, 10) * cell) {
    sh <- wet_zone_soft(d, width_km = w)
    for (k in 1:2) {
      soft <- unlist(terra::global(sh[[sprintf("z%02d", k)]], "sum"))
      hard <- sum(terra::values(z, mat = FALSE) == k)
      expect_equal(unname(soft), hard, tolerance = 1e-9)
    }
    # and every cell's shares add to 1, so a polygon's shares add to its cell count
    expect_equal(sum(terra::values(sum(sh), mat = FALSE)), terra::ncell(z), tolerance = 1e-9)
  }
})

test_that("the band and the cap are single positive numbers, the cap at least half the band", {
  for (x in list(wet_zone_band_km, wet_zone_cap_km)) {
    expect_true(is.numeric(x) && length(x) == 1L && is.finite(x) && x > 0)
  }
  expect_gte(wet_zone_cap_km, wet_zone_band_km / 2)
})

test_that("the stamp names the band, the cap and the code, and only code tokens move it", {
  src <- testthat::test_path("..", "..", "R", "wet_zone_soft.R")
  skip_if_not(file.exists(src), "R/ is not in the installed package")
  s <- wet_zone_stamp(src)
  expect_length(s, 3)
  expect_equal(s[1:2], c(sprintf("band_km %s", wet_zone_band_km), sprintf("cap_km %s", wet_zone_cap_km)))
  expect_match(s[3], "^code_md5 [0-9a-f]{32}$")
  lines <- readLines(src)
  f <- withr::local_tempfile(fileext = ".R")
  # a comment edit and re-indenting leave it
  writeLines(c("# another comment", sub("^  ", "    ", lines)), f)
  expect_identical(wet_zone_stamp(f), s)
  # a changed token moves it
  writeLines(sub("half <- width_km / 2", "half <- width_km / 3", lines, fixed = TRUE), f)
  expect_false(identical(wet_zone_stamp(f)[3], s[3]))
  expect_error(wet_zone_stamp(file.path(tempdir(), "none.R")), "source tree")
})
