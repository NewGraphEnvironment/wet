# #243's rule (scripts/runoff_products_rule.R), registered before
# scripts/runoff_products_compare.R or any product value existed. scripts/ is
# not shipped, so these run under devtools::test() only.
rp_env <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "runoff_products_rule.R"), envir = e)
  e
}

test_that("rp_error is modelled over observed, in %", {
  e <- rp_env()
  expect_equal(e$rp_error(c(120, 80, 100), c(100, 100, 100)), c(20, -20, 0))
  expect_error(e$rp_error(1, 0))
  expect_error(e$rp_error(1:2, 1))
})

test_that("rp_verdict reaches each branch", {
  e <- rp_env()
  bal_in <- c(-5, 0, 5, 2, -3)       # median 0
  bal_out <- c(40, 45, 50, 55, 60)   # median 50
  expect_equal(e$rp_verdict(c(40, 45, 50, 55, 60), bal_in), "theirs")
  expect_equal(e$rp_verdict(c(-40, -45, -50, -55, -60), bal_in), "theirs")
  expect_equal(e$rp_verdict(bal_in, bal_out), "ours")
  expect_equal(e$rp_verdict(-bal_out, bal_out), "unresolved")     # +50 against -50
  expect_equal(e$rp_verdict(c(52, 55, 60, 65, 70), bal_out), "not material")  # both off, 10 apart
  expect_equal(e$rp_verdict(c(-19, -18, -18, -17, -19), c(19, 18, 18, 17, 19)),
               "not material")      # 36 points apart, both inside
  expect_equal(e$rp_verdict(c(40, 45, 50, 55), bal_in[1:4]), "too few")
  expect_equal(e$rp_verdict(c(40, 45, 50, 55), bal_in[1:4], check_n = FALSE), "theirs")
})

test_that("the boundaries: exactly 20 % is within, exactly 20 points is not material", {
  e <- rp_env()
  zero <- rep(0, 5)
  # product at exactly +20 %: within, so both inside
  expect_equal(e$rp_verdict(rep(20, 5), rep(-10, 5)), "not material")
  # 30 points apart, product just outside: theirs
  expect_equal(e$rp_verdict(rep(20.5, 5), rep(-9.5, 5)), "theirs")
  # exactly 20 points apart, product outside and balance inside: not material
  expect_equal(e$rp_verdict(rep(30, 5), rep(10, 5)), "not material")
  expect_equal(e$rp_verdict(rep(30.01, 5), rep(10, 5)), "theirs")
  expect_equal(e$rp_verdict(rep(-30.01, 5), rep(-10, 5)), "theirs")
  expect_equal(e$rp_verdict(rep(21, 5), zero), "theirs")
  expect_equal(e$rp_verdict(zero, rep(21, 5)), "ours")
})

test_that("the period test turns a theirs into unresolved (period) only when the ratio brings it inside", {
  e <- rp_env()
  p <- c(40, 45, 50, 55, 60)
  b <- rep(0, 5)
  expect_equal(e$rp_verdict(p, b, err_period = p - 35), "unresolved (period)")   # median 15
  expect_equal(e$rp_verdict(p, b, err_period = p - 20), "theirs")                # median 30
  expect_equal(e$rp_verdict(p, b, err_period = NA), "theirs (period untested)")
  # applies to theirs only
  expect_equal(e$rp_verdict(b, p, err_period = b), "ours")
  expect_equal(e$rp_verdict(-p, p, err_period = rep(0, 5)), "unresolved")
})

test_that("rp_judge marks a verdict one left-out gauge changes as unstable", {
  e <- rp_env()
  b <- rep(0, 5)
  expect_equal(e$rp_judge(c(40, 45, 50, 55, 60), b), "theirs")
  # median 22 with all five; leaving out 25 brings it to 20, exactly the cut
  x <- c(10, 18, 22, 25, 30)
  expect_equal(e$rp_verdict(x, b), "theirs")
  expect_equal(e$rp_judge(x, b), "unstable (theirs)")
  expect_equal(e$rp_judge(c(40, 45), b[1:2]), "too few")
  expect_equal(e$rp_judge(c(40, 45), b[1:2], check_n = FALSE), "theirs")
  # the period values are left out with their gauge
  expect_equal(e$rp_judge(c(40, 45, 50, 55, 60), b, err_period = c(0, 5, 10, 15, 50)),
               "unresolved (period)")
  expect_equal(e$rp_judge(c(40, 45, 50, 55, 60), b, err_period = NA), "theirs (period untested)")
})

test_that("rp_period_ratio needs rp_period_min gauges", {
  e <- rp_env()
  expect_equal(e$rp_period_ratio(c(1.1, 0.9, 1.2)), 1.1)
  expect_true(is.na(e$rp_period_ratio(c(1.1, 0.9))))
  expect_true(is.na(e$rp_period_ratio(c(1.1, NA, 0.9))))
  expect_error(e$rp_period_ratio(c(1, 2, -1)))
})

# ---- amendment 1: GEOGLOWS v2 (#244, #267) ----------------------------------------------------

test_that("the text registered at a5e867c is a byte prefix of the rule file", {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  reg <- tempfile()
  st <- suppressWarnings(system2("git", c("-C", scripts, "show",
                                          "a5e867cfa56718631ff26dc478c843b4687cea45:scripts/runoff_products_rule.R"),
                                 stdout = reg, stderr = FALSE))
  testthat::skip_if_not(identical(st, 0L), "the registering commit is not in this clone")
  a <- readBin(reg, "raw", file.size(reg))
  b <- readBin(file.path(scripts, "runoff_products_rule.R"), "raw", file.size(file.path(scripts, "runoff_products_rule.R")))
  expect_gt(length(b), length(a))
  expect_identical(b[seq_along(a)], a)
})

test_that("rp_xwalk_eligible: within 10 % of the FWA area, the bound included", {
  e <- rp_env()
  expect_equal(e$rp_xwalk_eligible(c(110, 90, 100, 110.01, 89.99), 100), c(TRUE, TRUE, TRUE, FALSE, FALSE))
  expect_equal(e$rp_xwalk_eligible(c(1100, 900), 1000), c(TRUE, TRUE))
  expect_error(e$rp_xwalk_eligible(100, 0))
  expect_error(e$rp_xwalk_eligible(c(100, NA), 100))
  expect_error(e$rp_xwalk_eligible(100, c(100, 100)))
})

test_that("rp_xwalk_pick reaches each branch", {
  e <- rp_env()
  # no reach near the gauge at all
  x <- e$rp_xwalk_pick(integer(), numeric(), numeric(), 100)
  expect_equal(x$status, "no candidate")
  expect_true(is.na(x$river_id))
  # a reach just beyond the radius is not a candidate; exactly the radius is
  x <- e$rp_xwalk_pick(7L, 1000.01, 100, 100)
  expect_equal(x$status, "no candidate")
  x <- e$rp_xwalk_pick(7L, 1000, 100, 100)
  expect_equal(x[c("river_id", "status")], list(river_id = 7L, status = "matched"))
  # candidates, none eligible: reported with the candidate nearest in area
  x <- e$rp_xwalk_pick(c(1L, 2L, 3L), c(5, 50, 500), c(20, 300, 130), 100)
  expect_equal(x$status, "no eligible reach")
  expect_true(is.na(x$river_id))
  expect_equal(x$ratio, 1.3)
  expect_equal(x$dist_m, 500)
  # one eligible among several
  x <- e$rp_xwalk_pick(c(1L, 2L, 3L), c(5, 50, 500), c(20, 108, 130), 100)
  expect_equal(x$river_id, 2L)
  expect_equal(x$ratio, 1.08)
  expect_equal(x$dist_m, 50)
})

test_that("rp_xwalk_pick: nearest in area first, then nearest in distance, then the smaller id", {
  e <- rp_env()
  # the reach closest in area wins over a nearer one
  expect_equal(e$rp_xwalk_pick(c(1L, 2L), c(10, 900), c(108, 101), 100)$river_id, 2L)
  # equal area: the nearer wins, in either order
  expect_equal(e$rp_xwalk_pick(c(1L, 2L), c(20, 10), c(97, 97), 100)$river_id, 2L)
  expect_equal(e$rp_xwalk_pick(c(2L, 1L), c(10, 20), c(97, 97), 100)$river_id, 2L)
  # area is judged on the log scale: 108 (x 1.08) beats 92 (/ 1.087)
  expect_equal(e$rp_xwalk_pick(c(1L, 2L), c(10, 20), c(92, 108), 100)$river_id, 2L)
  # equal area and distance: the smaller id, in either order
  expect_equal(e$rp_xwalk_pick(c(9L, 4L), c(10, 10), c(102, 102), 100)$river_id, 4L)
  expect_equal(e$rp_xwalk_pick(c(4L, 9L), c(10, 10), c(102, 102), 100)$river_id, 4L)
  # an ineligible reach closer in distance never wins
  expect_equal(e$rp_xwalk_pick(c(1L, 2L), c(0, 999), c(111, 109), 100)$river_id, 2L)
  expect_error(e$rp_xwalk_pick(c(1L, 1L), c(1, 2), c(100, 100), 100))
  expect_error(e$rp_xwalk_pick(1L, NA, 100, 100))
})

test_that("rp_depth_mm converts m3/s over m2 to mm a year on 365.25-day years", {
  e <- rp_env()
  # 1 m3/s over 31.5576 km2 is 1,000 mm a year (31,557,600 s in 365.25 days)
  expect_equal(e$rp_depth_mm(1, 31.5576e6), 1000)
  expect_equal(e$rp_depth_mm(c(1, 2), 31.5576e6), c(1000, 2000))
  expect_error(e$rp_depth_mm(1, 0))
  expect_equal(e$rp_geo_years, 1981:2010)
})

test_that("nothing the amendment appends rebinds a name the registered text defines", {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  reg <- tempfile(fileext = ".R")
  st <- suppressWarnings(system2("git", c("-C", scripts, "show",
                                          "a5e867cfa56718631ff26dc478c843b4687cea45:scripts/runoff_products_rule.R"),
                                 stdout = reg, stderr = FALSE))
  testthat::skip_if_not(identical(st, 0L), "the registering commit is not in this clone")
  e1 <- new.env()
  sys.source(reg, envir = e1)
  e2 <- rp_env()
  # what the amendment adds is new and prefixed, so it shadows nothing the registered
  # functions read (base functions included)
  added <- setdiff(ls(e2, all.names = TRUE), ls(e1, all.names = TRUE))
  expect_gt(length(added), 0)
  expect_true(all(startsWith(added, "rp_")), info = paste(added, collapse = ", "))
  for (n in ls(e1, all.names = TRUE)) {
    a <- get(n, e1)
    b <- get(n, e2)
    if (is.function(a)) {
      # the code, and the environment it finds the constants in: the one the file was sourced into
      expect_true(identical(a, b, ignore.environment = TRUE), info = n)
      expect_identical(environment(b), e2, info = n)
    } else {
      expect_identical(b, a, info = n)
    }
  }
})

test_that("rp_xwalk_pick refuses a river_id that is not numeric", {
  e <- rp_env()
  expect_error(e$rp_xwalk_pick(c("9", "10"), c(10, 10), c(102, 102), 100))
  expect_equal(e$rp_xwalk_pick(c(9, 10), c(10, 10), c(102, 102), 100)$river_id, 9)
})

test_that("rp_geo_mean is the unweighted mean of 1981-2010 and needs every year finite", {
  e <- rp_env()
  yr <- 1940:2024
  q <- as.numeric(yr)
  expect_equal(e$rp_geo_mean(q, yr, NaN), mean(1981:2010))
  expect_equal(e$rp_geo_mean(rev(q), rev(yr), -9999), mean(1981:2010))
  q2 <- q
  q2[yr == 1995] <- NaN
  expect_error(e$rp_geo_mean(q2, yr, NaN), "lacks")
  expect_error(e$rp_geo_mean(q[yr != 2010], yr[yr != 2010], NaN), "lacks")
  expect_error(e$rp_geo_mean(c(q, 1), c(yr, 1990), NaN))
  # a null fill is refused where the fill is used
  expect_error(e$rp_geo_mean(q, yr, NULL))
  # a raw fill value is missing, not a flow
  q3 <- q
  q3[yr == 2000] <- -9999
  expect_error(e$rp_geo_mean(q3, yr, -9999), "lacks")
  # a negative value no fill names stops the run, rather than being scored
  expect_error(e$rp_geo_mean(q3, yr, NaN), "negative")
  expect_error(e$rp_geo_mean(q3, yr, -1), "negative")
  # a sentinel that reaches the comparison as a double, not float32, is still missing
  q4 <- q
  q4[yr == 2000] <- -9999.9
  expect_error(e$rp_geo_mean(q4, yr, e$rp_geo_fill(-9999.9)), "lacks")
  expect_error(e$rp_geo_mean(q, yr))
  # a NaN or infinite fill value: good data goes through, and a NaN is missing
  expect_equal(e$rp_geo_mean(q, yr, NaN), mean(1981:2010))
  # only a fill as rp_geo_fill() returns it: never 0, infinite or unrounded
  expect_error(e$rp_geo_mean(q, yr, Inf), "finite negative")
  expect_error(e$rp_geo_mean(q, yr, 0), "negative")
  expect_error(e$rp_geo_mean(q, yr, -9999.9), "rp_geo_fill")
  expect_error(e$rp_geo_mean(q2, yr, NaN), "lacks")
  # a fill value as a string is refused: rp_geo_fill() reads it first
  expect_error(e$rp_geo_mean(q3, yr, "-9999"))
})

test_that("rp_geo_plumbing_pick takes the smallest, the quartiles and the largest by area", {
  e <- rp_env()
  # nine reaches, areas 10..90, in scrambled order: ranks 1, 3, 5, 7, 9
  id <- c(5, 3, 9, 1, 7, 2, 8, 4, 6)
  expect_equal(e$rp_geo_plumbing_pick(id, id * 10), c(1, 3, 5, 7, 9))
  # ten reaches: floor(1 + 9 p + 0.5) = 1, 3, 6, 8, 10
  expect_equal(e$rp_geo_plumbing_pick(10:1, (10:1) * 10), c(1, 3, 6, 8, 10))
  # eight reaches: 1 + 7 p = 1, 2.75, 4.5, 6.25, 8 rounds half up to 1, 3, 5, 6, 8
  expect_equal(e$rp_geo_plumbing_pick(1:8, 1:8), c(1, 3, 5, 6, 8))
  # a reach two gauges share counts once; equal areas order by river_id
  expect_equal(e$rp_geo_plumbing_pick(c(4, 4, 2, 3), c(5, 5, 5, 1)), c(3, 2, 4))
  # fewer than five distinct reaches: every one
  expect_equal(e$rp_geo_plumbing_pick(c(20, 10), c(1, 2)), c(20, 10))
  expect_error(e$rp_geo_plumbing_pick(c("1", "2"), c(1, 2)))
})

test_that("rp_xwalk_lonlat to rp_xwalk_albers is BC Albers with no datum step", {
  testthat::skip_if_not_installed("sf")
  e <- rp_env()
  m <- rbind(c(-126, 45), c(-123.1, 49.3))
  xy <- sf::sf_project(e$rp_xwalk_lonlat, e$rp_xwalk_albers, m, keep = TRUE)
  # the projection's origin, and a point near Vancouver as projected on 2026-12-06 (sf 1.1.2, PROJ 9.5.1)
  expect_lt(max(abs(xy[1, ] - c(1e6, 0))), 1e-6)
  expect_lt(max(abs(xy[2, ] - c(1211046.64824, 480285.140427))), 1e-3)
  # the same as EPSG:3005's own parameters
  crs <- sf::st_crs(3005)$proj4string
  for (k in c("+lat_0=45", "+lon_0=-126", "+lat_1=50", "+lat_2=58.5", "+x_0=1000000", "+y_0=0")) {
    expect_true(grepl(k, crs, fixed = TRUE), info = k)
    expect_true(grepl(k, e$rp_xwalk_albers, fixed = TRUE), info = k)
  }
})

test_that("rp_xwalk_merc_lonlat inverts EPSG:3857's spherical Mercator", {
  e <- rp_env()
  r <- 6378137
  ll <- rbind(c(0, 0), c(-126, 49), c(-139.5, 60), c(-114.1, 48.3), c(180, 0))
  fwd <- cbind(ll[, 1] * pi / 180 * r, r * log(tan(pi / 4 + ll[, 2] * pi / 360)))
  expect_lt(max(abs(e$rp_xwalk_merc_lonlat(fwd) - ll)), 1e-9)
  expect_equal(e$rp_xwalk_merc_lonlat(cbind(20037508.342789244, 0))[1, 1], 180, tolerance = 1e-12)
  expect_error(e$rp_xwalk_merc_lonlat(c(1, 2)))
  testthat::skip_if_not_installed("sf")
  # PROJ's EPSG:3857 inverse agrees, to well under a millimetre on the ground
  p <- sf::sf_project("EPSG:3857", "EPSG:4326", fwd[2:4, ], keep = TRUE, warn = FALSE)
  expect_lt(max(abs(e$rp_xwalk_merc_lonlat(fwd[2:4, ]) - p)), 1e-8)
})

test_that("rp_geo_fill reads a Zarr v2 fill_value as one number, and refuses null", {
  e <- rp_env()
  expect_error(e$rp_geo_fill(NULL), "null")
  expect_identical(e$rp_geo_fill(-9999L), -9999)
  expect_identical(e$rp_geo_fill(-32767), -32767)
  expect_true(is.nan(e$rp_geo_fill("NaN")))
  expect_true(is.nan(e$rp_geo_fill(NaN)))
  # refused: a fill of 0 (a real flow), any non-negative, or infinite
  expect_error(e$rp_geo_fill(0), "finite negative")
  expect_error(e$rp_geo_fill(5), "finite negative")
  expect_error(e$rp_geo_fill("Infinity"), "finite negative")
  expect_error(e$rp_geo_fill("-Infinity"), "finite negative")
  # tested once rounded to float32: values that round to -0 or -Inf are refused
  expect_error(e$rp_geo_fill(-1e-50), "finite negative")
  expect_error(e$rp_geo_fill(-1e39), "finite negative")
  expect_error(e$rp_geo_fill(-3.40282357e+38), "finite negative")
  expect_identical(e$rp_geo_fill(-3.4028234663852886e+38), readBin(as.raw(c(0xff, 0xff, 0x7f, 0xff)), "double", size = 4))
  # Q is float32 in both stores, so the rounded fill is the stored sentinel
  expect_identical(e$rp_geo_dtype, c("<f4", ">f4"))
  # rounded to float32, so two parsers one double ULP apart give one fill
  f <- e$rp_geo_fill(-9999.9)
  expect_identical(f, readBin(writeBin(-9999.9, raw(), size = 4), "double", size = 4))
  expect_identical(e$rp_geo_fill(f), f)
  a <- jsonlite::fromJSON("-3.4028234663852886e+38")
  expect_identical(e$rp_geo_fill(a), e$rp_geo_fill(as.numeric("-3.4028234663852886e+38")))
  # a sentinel read raw from float32 data equals it
  raw32 <- readBin(writeBin(-9999.9, raw(), size = 4), "double", size = 4)
  expect_true(e$rp_geo_missing(c(1, raw32), f)[2])
  expect_error(e$rp_geo_fill("-9999.0"), "not a number")
  expect_error(e$rp_geo_fill(c(1, 2)))
})

test_that("rp_geo_daily_mean is the mean of the 30 calendar years' daily means", {
  e <- rp_env()
  day <- seq(as.Date("1979-06-01"), as.Date("2012-03-01"), by = "day")
  yr <- as.integer(format(day, "%Y"))
  q <- as.numeric(yr) + ifelse(format(day, "%m") == "01", 100, 0)  # January runs high
  want <- mean(vapply(1981:2010, function(y) mean(q[yr == y]), 0))
  expect_equal(e$rp_geo_daily_mean(q, day, NaN), want)
  expect_equal(e$rp_geo_daily_mean(rev(q), rev(day), NaN), want)
  # the mean of the years' means, not of all days: leap years weigh no more
  expect_false(isTRUE(all.equal(want, mean(q[yr >= 1981 & yr <= 2010]))))
  q2 <- q
  q2[day == as.Date("1996-02-29")] <- -1
  expect_error(e$rp_geo_daily_mean(q2, day, -1), "lacks")
  expect_error(e$rp_geo_daily_mean(q[day != as.Date("2010-12-31")], day[day != as.Date("2010-12-31")], NaN), "lacks")
  expect_error(e$rp_geo_daily_mean(q, as.character(day), NaN))
  expect_error(e$rp_geo_daily_mean(q2, day, NaN), "negative")
  expect_error(e$rp_geo_daily_mean(q, day, NULL))
})

test_that("rp_geo_json refuses a JSON object that repeats a name, at any depth", {
  e <- rp_env()
  f <- tempfile(fileext = ".json")
  writeLines('{"zarr_format": 2, "order": "C", "shape": [1, 2]}', f)
  expect_identical(e$rp_geo_json(f)$order, "C")
  writeLines('{"zarr_format": 2, "order": "C", "order": "F"}', f)
  expect_error(e$rp_geo_json(f), "repeats the name order")
  writeLines('{"metadata": {"Q/.zarray": {"dtype": "<f4", "dtype": "<f8"}}}', f)
  expect_error(e$rp_geo_json(f), "repeats the name dtype")
  writeLines('{"metadata": {"Q/.zarray": {"a": 1}, "Q/.zarray": {"a": 2}}}', f)
  expect_error(e$rp_geo_json(f), "repeats")
  # an array of objects with the same names is not a repeat
  writeLines('{"filters": [{"id": "a"}, {"id": "b"}]}', f)
  expect_length(e$rp_geo_json(f)$filters, 2)
})

test_that("rp_geo_meta_same compares metadata as JSON objects, names in any order", {
  e <- rp_env()
  f1 <- tempfile(fileext = ".json")
  f2 <- tempfile(fileext = ".json")
  writeLines('{"shape": [6838900], "dtype": "<i4", "compressor": {"id": "blosc", "cname": "lz4"}, "fill_value": null}', f1)
  writeLines('{"fill_value": null, "compressor": {"cname": "lz4", "id": "blosc"}, "dtype": "<i4", "shape": [6838900]}', f2)
  expect_true(e$rp_geo_meta_same(e$rp_geo_json(f1), e$rp_geo_json(f2)))
  writeLines('{"shape": [6838900], "dtype": "<i8", "compressor": {"id": "blosc", "cname": "lz4"}, "fill_value": null}', f2)
  expect_false(e$rp_geo_meta_same(e$rp_geo_json(f1), e$rp_geo_json(f2)))
  # an array's order is its meaning
  writeLines('{"_ARRAY_DIMENSIONS": ["time", "river_id"]}', f1)
  writeLines('{"_ARRAY_DIMENSIONS": ["river_id", "time"]}', f2)
  expect_false(e$rp_geo_meta_same(e$rp_geo_json(f1), e$rp_geo_json(f2)))
  # a nested value that differs
  writeLines('{"compressor": {"id": "blosc", "cname": "lz4"}}', f1)
  writeLines('{"compressor": {"id": "blosc", "cname": "zstd"}}', f2)
  expect_false(e$rp_geo_meta_same(e$rp_geo_json(f1), e$rp_geo_json(f2)))
})

test_that("rp_geo_zarray and rp_geo_zattrs pin how Q is decoded", {
  e <- rp_env()
  za <- jsonlite::fromJSON('{"zarr_format": 2, "shape": [85, 6838900], "chunks": [85, 5000], "dtype": "<f4",
    "order": "C", "filters": null, "fill_value": "NaN",
    "compressor": {"id": "blosc", "cname": "lz4", "clevel": 5, "shuffle": 1, "blocksize": 0}}', simplifyVector = FALSE)
  expect_true(is.nan(e$rp_geo_zarray(za, c(85, 6838900))))
  expect_true(is.nan(e$rp_geo_zarray(za, c(NA, 6838900))))
  bad <- function(k, v) {
    x <- za
    x[k] <- list(v)
    x
  }
  expect_error(e$rp_geo_zarray(za, c(84, 6838900)), "shape")
  expect_error(e$rp_geo_zarray(bad("dtype", "<f8"), c(85, 6838900)), "dtype")
  expect_error(e$rp_geo_zarray(bad("order", "F"), c(85, 6838900)), "order")
  expect_error(e$rp_geo_zarray(bad("filters", list(list(id = "delta"))), c(85, 6838900)), "filters")
  expect_error(e$rp_geo_zarray(bad("compressor", list(id = "zlib")), c(85, 6838900)), "compressor")
  expect_error(e$rp_geo_zarray(bad("zarr_format", 3L), c(85, 6838900)), "zarr_format")
  expect_error(e$rp_geo_zarray(bad("dimension_separator", "_"), c(85, 6838900)), "dimension_separator")
  expect_error(e$rp_geo_zarray(bad("fill_value", NULL), c(85, 6838900)), "null")
  expect_equal(e$rp_geo_zarray(bad("compressor", NULL), c(85, 6838900)), NaN)
  zt <- list("_ARRAY_DIMENSIONS" = list("time", "river_id"), long_name = "Discharge at catchment outlet",
             aggregation_method = "mean", units = "m3 s-1")
  expect_true(e$rp_geo_zattrs(zt))
  expect_true(e$rp_geo_zattrs(zt[1]))
  expect_error(e$rp_geo_zattrs(c(zt, scale_factor = 10)), "scale_factor")
  expect_error(e$rp_geo_zattrs(c(zt, missing_value = 2)), "missing_value")
  zu <- zt
  zu$units <- "ft3 s-1"
  expect_error(e$rp_geo_zattrs(zu), "units")
  zd <- zt
  zd[["_ARRAY_DIMENSIONS"]] <- list("river_id", "time")
  expect_error(e$rp_geo_zattrs(zd), "dimensions")
  # river_id: a whole-number dtype, no fill read, its own dimension and attributes
  zr <- za
  zr$shape <- list(6838900)
  zr$dtype <- "<i8"
  zr$fill_value <- NULL
  expect_null(e$rp_geo_zarray(zr, 6838900, e$rp_geo_rid_dtype))
  zr$dtype <- "<f8"
  expect_error(e$rp_geo_zarray(zr, 6838900, e$rp_geo_rid_dtype), "dtype")
  expect_error(e$rp_geo_zarray(za, c(85, 6838900), e$rp_geo_rid_dtype), "dtype")
  rt <- list("_ARRAY_DIMENSIONS" = list("river_id"))
  expect_true(e$rp_geo_zattrs(rt, "river_id", e$rp_geo_rid_attrs))
  expect_error(e$rp_geo_zattrs(c(rt, scale_factor = 2), "river_id", e$rp_geo_rid_attrs), "scale_factor")
  expect_error(e$rp_geo_zattrs(c(rt, units = "m3 s-1"), "river_id", e$rp_geo_rid_attrs), "units")
  expect_error(e$rp_geo_zattrs(rt), "dimensions")
})
