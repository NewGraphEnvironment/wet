# The ground above each segment by the main-flow tree, and its depth of runoff (#388,
# scripts/segment_depth_lib.R), on a tree small enough to sum by hand. scripts/ is not in the
# installed package, so these run from the source tree only.
local_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("segment_depth_rule.R", "segment_depth_lib.R")) sys.source(file.path(scripts, f), envir = e)
  e
}
# 1 is the mouth; 2 above it (measured); 3 above 2; 4 (measured) and 5 join at 3; 6 (measured) above 5;
# 7 above 4; 8 is another river
tree <- data.frame(id = c(1, 2, 3, 4, 5, 6, 7, 8), dn = c(NA, 1, 2, 3, 3, 5, 4, NA), depth = c(1, 2, 3, 4, 4, 5, 5, 1))
nodes <- c(2, 4, 6)
# polygon 109 is counted in part at 3 (6 ha) and in part at 6 (4 ha); 110 is given to no segment
poly <- data.frame(wf = 101:110, id = c(1, 2, 3, 4, 5, 6, 7, 8, 3, NA), wsg = c(rep("AAAA", 5), rep("BBBB", 5)),
                   area_ha = c(5, 10, 20, 30, 40, 50, 60, 70, 10, 99), shared_ha = c(rep(0, 8), 4, 0))
shares <- data.frame(id = 6, wf = 109, share_ha = 4)
values <- function() {
  data.frame(watershed_feature_id = 101:110, p = c(1, 2, 3, 4, 5, 6, 7, 8, 9, 10) * 100, z01 = 1, zp01 = 5,
             cover = c(1, 1, 1, 1, 1, 0.5, 0, 1, 1, 1), in_bc = c(1, 1, 1, 1, 0, 1, 1, 1, 1, 1),
             watershed_group_code = poly$wsg)
}
means <- function(l, tr = tree, po = poly, v = values(), cols = c("p", "z01", "zp01")) {
  near <- l$sd_nearest(tr, nodes)
  part <- l$sd_parts(po, shares, tr, near$at)
  s <- lapply(split(part, part$wsg), function(d) l$sd_group_sums(d, v[v$watershed_group_code == d$wsg[1], ], cols))
  l$sd_means(l$sd_down(l$sd_gather(s, length(nodes)), tr$depth[match(nodes, tr$id)], near$below), cols)
}

test_that("each segment is given the nearest measured one at or below it", {
  l <- local_lib()
  n <- l$sd_nearest(tree, nodes)
  expect_identical(n$at, c(NA, 1L, 1L, 2L, 1L, 3L, 2L, NA))
  expect_identical(n$below, c(NA, 1L, 1L))
  expect_error(l$sd_nearest(tree, c(2, 99)), "not in the main-flow tree")
  expect_error(l$sd_nearest(tree, c(4, 2)), "in order")
  loop <- tree
  loop$dn[1] <- 2
  expect_error(l$sd_nearest(loop, 4), "loop")
})

test_that("a polygon counts at its segment, a shared one by its hectares, and one with no segment nowhere", {
  l <- local_lib()
  p <- l$sd_parts(poly, shares, tree, l$sd_nearest(tree, nodes)$at)
  expect_identical(p$wf, c(102, 103, 105, 104, 109, 107, 106, 109) + 0)
  expect_identical(p$node, c(1L, 1L, 1L, 2L, 1L, 2L, 3L, 3L))
  expect_equal(p$ha, c(10, 20, 40, 30, 6, 60, 50, 4))
  expect_false(any(c(101, 108, 110) %in% p$wf))
})

test_that("the means are over everything above, weighted by covered ground", {
  l <- local_lib()
  m <- means(l)
  # above 4: 104 (30 ha at 400) and 107 (60 ha, no cover)
  # above 6: 106 (50 ha, half covered, 600) and 4 ha of 109 (900)
  # above 2: those, and 102 (10, 200), 103 (20, 300), 105 (40, 500), 6 ha of 109 (900)
  expect_equal(m$upstream_area_m2, c(220, 90, 54) * 1e4)
  cov2 <- 10 + 20 + 40 + 6 + 30 + 25 + 4
  expect_equal(m$coverage, c(cov2 / 220, 30 / 90, 29 / 54))
  p6 <- 25 * 600 + 4 * 900
  expect_equal(m$p, c((10 * 200 + 20 * 300 + 40 * 500 + 6 * 900 + 30 * 400 + p6) / cov2, 400, p6 / 29))
  # the in-BC share is by area, covered or not
  expect_equal(m$bc_fraction, c(180 / 220, 1, 1))
})

test_that("ground with no cover lowers the coverage and not the depth, and none at all has no mean", {
  l <- local_lib()
  v <- values()
  v$cover[v$watershed_feature_id == 104] <- 0
  v$p[v$watershed_feature_id %in% c(104, 107)] <- NA
  m <- means(l, v = v)
  expect_identical(m$coverage[2], 0)
  expect_true(is.na(m$p[2]))
  expect_false(anyNA(m$p[-2]))
  v$cover[v$watershed_feature_id == 104] <- 1
  expect_error(means(l, v = v), "covered polygon has no value")
})

test_that("a zone absent from a group reads as share 0, and any other column missing is refused", {
  l <- local_lib()
  part <- l$sd_parts(poly, shares, tree, l$sd_nearest(tree, nodes)$at)
  a <- part[part$wsg == "AAAA", ]
  v <- values()[1:5, ]
  zero <- v
  zero[c("z01", "zp01")] <- 0
  cols <- c("p", "z01", "zp01")
  expect_identical(l$sd_group_sums(a, v[setdiff(names(v), c("z01", "zp01"))], cols), l$sd_group_sums(a, zero, cols))
  expect_error(l$sd_group_sums(a, v[setdiff(names(v), "p")], cols), "lacks p")
  expect_error(l$sd_group_sums(a, v[-2, ], cols), "no row in the sample")
})

test_that("the sums are the same to the bit whatever the row order", {
  l <- local_lib()
  v <- values()
  v$p <- v$p / 7
  v$cover <- v$cover / 3
  a <- means(l, v = v)
  withr::local_seed(1)
  for (i in 1:5) {
    expect_identical(means(l, tree[sample(8), ], poly[sample(10), ], v[sample(10), ]), a)
  }
})

test_that("the means equal wet_upstream_means() where codes and tree find the same ground", {
  l <- local_lib()
  ws <- data.frame(watershed_feature_id = c(1, 2, 3), wscode = "100", localcode = c("100.000100", "100.000200", "100.000300"),
                   area_m2 = c(1, 2, 3) * 1e4, watershed_group_code = "AAAA")
  v <- data.frame(watershed_feature_id = c(1, 2, 3), p = c(10, 20, 40), cover = c(1, 0.5, 1), in_bc = c(1, 0, 1),
                  watershed_group_code = "AAAA")
  pub <- l$sd_published_means(ws, v, NULL, want = c(3, 1), cols = "p")
  tr <- data.frame(id = 1:3, dn = c(NA, 1, 2), depth = 1:3)
  near <- l$sd_nearest(tr, c(1, 3))
  part <- l$sd_parts(data.frame(wf = 1:3, id = 1:3, wsg = "AAAA", area_ha = 1:3, shared_ha = 0), shares[0, ], tr, near$at)
  own <- l$sd_means(l$sd_down(l$sd_gather(list(l$sd_group_sums(part, v, "p")), 2), c(1, 3), near$below), "p")
  expect_identical(pub$watershed_feature_id, c(1, 3))
  expect_equal(pub[names(own)], own)
})

test_that("a segment's area comes from one of five places in the tree", {
  l <- local_lib()
  given <- data.frame(id = c(1, 2, 2, 3), wf = c(11, 12, 13, 14), own_code = c(TRUE, FALSE, FALSE, FALSE))
  k <- l$sd_from(id = 1:5, lookup = c(11, 13, 99, 98, 97), has_share = c(FALSE, FALSE, FALSE, FALSE, TRUE), given)
  expect_identical(as.character(k), l$sd_froms[c(4, 2, 3, 1, 5)])
})

test_that("bands and rows count each segment once, and a row says how many are past each line", {
  l <- local_lib()
  expect_identical(as.character(l$sd_size(c(0.5, 1, 9999, 10000))),
                   c("under 1 km2", "1 to 10", "1,000 to 10,000", "10,000 and over"))
  expect_identical(as.character(l$sd_gap_band(c(0.01, -0.011, 0.3, 5))),
                   c("within 1 %", "1 to 5 %", "25 to 50 %", "over 100 %"))
  d <- c(0, 0.02, -0.11, 0.3, Inf)
  r <- l$sd_row(d, c(0, 1, -20, 30, 5), "x")
  expect_identical(r$segments, 5L)
  expect_identical(unlist(r[l$sd_line_names], use.names = FALSE), c(4L, 3L, 3L, 2L, 2L, 1L, 1L))
  expect_equal(c(r$q25, r$q50, r$q75), c(0, 2, 30))
  expect_equal(c(r$mm25, r$mm50, r$mm75), c(0, 1, 5))
  expect_identical(l$sd_row(numeric(), numeric(), "none")$segments, 0L)
})

test_that("a shift is the share of the water that changes month or day", {
  l <- local_lib()
  a <- matrix(c(0.5, 0.5, 0), 1)
  expect_equal(l$sd_shift(a, matrix(c(0.5, 0.25, 0.25), 1)), 0.25)
  expect_equal(l$sd_shift(a, a), 0)
  w <- wet_shape_flat(1)
  v <- w
  v[1, 1:31] <- 0
  v[1, 1] <- 1
  s <- l$sd_day_shift(w, v)
  expect_equal(dim(s), c(1L, 12L))
  expect_equal(s[1, ], c(30 / 31, rep(0, 11)))
})

test_that("a polygon at a calibration gauge is told by the fit's own test", {
  l <- local_lib()
  x <- rbind(c(1, 1), c(2, 2), c(5, 5))
  fit <- list(static = c("a", "b"), sd = c(a = 2, b = 1), x = x)
  d <- data.frame(a = c(2, 4.0000000000001, 4.1, NA), b = c(1, 2, 2, 1))
  expect_identical(l$sd_at_gauge(fit, d), c(TRUE, TRUE, FALSE, FALSE))
})

test_that("the gauges are read from the count's report", {
  l <- local_lib()
  g <- l$sd_gauges(readLines(testthat::test_path("..", "..", "data", "checks", "segment_lut_area.txt")))
  expect_identical(nrow(g), 13L)
  expect_identical(sum(g$kind == "calibration"), 11L)
  expect_identical(g$id[g$station == "07FD004"], 116007147)
  expect_identical(g$station[g$kind == "short record"], c("08DA009", "10BB001"))
  expect_error(l$sd_gauges("nothing"), "names no")
})

test_that("a cache's key moves with the code behind it and with no other", {
  l <- local_lib()
  was <- list(own = l$sd_code("sd_own_job"), pub = l$sd_code("sd_published_job"))
  expect_true(all(c("sd_own_job", "sd_group_sums", "sd_read_sample", "sd_sample_cols") %in% was$own))
  expect_false("sd_row" %in% unlist(was))
  l$sd_row <- function(...) NULL
  expect_identical(l$sd_code("sd_own_job"), was$own)
  body(l$sd_group_sums)[[2]] <- quote(lack <- character())
  expect_false(identical(l$sd_code("sd_own_job"), was$own))
  expect_identical(l$sd_code("sd_published_job"), was$pub)
  l$sd_sample_cols <- function(f) "p"
  expect_false(identical(l$sd_code("sd_published_job"), was$pub))
})
