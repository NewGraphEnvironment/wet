# scripts/segment_traits_lib.R (#249, move 32): the eight catchment traits for every polygon of a
# basin, each segment's status and the checks that hold them to sources apart from the code that
# made them, on a made-up basin. scripts/ is not shipped to R CMD check, so these run under
# devtools::test() only. Expected upstream sums come from the brute-force oracle in
# helper-fwa-upstream.R, never from trait_ws().

trait_lib <- function() {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  testthat::skip_if_not_installed("arrow")
  e <- new.env()
  sys.source(file.path(d, "temp_baseline_lib.R"), envir = e)
  sys.source(file.path(d, "segment_traits_lib.R"), envir = e)
  sys.source(file.path(d, "segment_lut_area_lib.R"), envir = e)  # the area rule trait_rows() applies (#373)
  e
}

# A basin of twelve polygons: a main stem (100) with three tributaries, two of them with their
# own tributary, and one irregular polygon (12: local code 100.300000, not under its watershed
# code 100.600000). Glacier on some, lakes on others, polygon 9 with neither upstream, polygon 7
# partly outside BC, polygon 11 with no covered area upstream (its means NA).
fixture_basin <- function() {
  ws <- data.frame(
    watershed_feature_id = 1:12,
    wscode = c("100", "100", "100", "100.300000", "100.300000", "100.300000.500000", "100.600000",
               "100.600000", "100.600000.400000", "100", "100.800000", "100.600000"),
    localcode = c("100", "100.300000", "100.600000", "100.300000", "100.300000.500000", "100.300000.500000",
                  "100.600000", "100.600000.400000", "100.600000.400000", "100.800000", "100.800000",
                  "100.300000"),
    area_m2 = c(5e6, 4e6, 3e6, 2e6, 2.5e6, 1e6, 3.5e6, 1.5e6, 0.75e6, 2e6, 1.25e6, 0.5e6)
  )
  b <- brute_upstream(ws, "area_m2")
  up <- ws
  up$upstream_area_m2 <- b$sums
  up$elev <- seq(500, 1600, by = 100)
  up$e_km <- seq(1000, 1011)
  up$n_km <- seq(600, 611)
  up$snowmelt_doy_50 <- seq(120, 175, by = 5)
  up$swe_max <- seq(50, 600, by = 50)
  up$bc_fraction <- c(rep(1, 6), 0.9, rep(1, 5))
  up$coverage <- 1
  up[11, c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max")] <- NA
  up$coverage[11] <- 0
  gl <- data.frame(watershed_feature_id = c(6L, 9L, 11L, 12L, 4L), glacier_m2 = c(4e5, 0, 2e5, 1e5, 0))
  lk <- data.frame(watershed_feature_id = c(2L, 5L, 8L, 12L), lake_m2 = c(3e5, 1e5, 2.5e5, 5e4))
  gl <- cbind(gl, ws[match(gl$watershed_feature_id, ws$watershed_feature_id), c("wscode", "localcode")])
  lk <- cbind(lk, ws[match(lk$watershed_feature_id, ws$watershed_feature_id), c("wscode", "localcode")])
  list(ws = ws, up = up, pairs = b$pairs, gl = gl, lk = lk)
}

# Segments: on their polygon's own line, a side channel (another blue line), a connector in
# another stream's polygon (another code), one with no lookup row, and four for the area rule
# (#373): 109 in the case (partway up polygon 2, coded below it), 110 in the case on a partial
# polygon, 111 on a polygon coded above it and 112 carrying polygon 2's own code. 105, off its
# line, has a polygon coded below it and is not in the case. `a_tree`, the main-flow tree's area
# in km2, is never the polygon's, so a rule applied to the wrong row shows.
fixture_segments <- function(fx) {
  s <- data.frame(
    linear_feature_id = 101:112,
    watershed_group_code = "TEST",
    watershed_feature_id = c(1L, 6L, 7L, 11L, 3L, 9L, 9L, NA, 2L, 7L, 3L, 2L),
    blue_line_key = c(1L, 6L, 7L, 11L, 99L, 9L, 9L, 8L, 2L, 7L, 3L, 2L),
    watershed_key = c(1L, 6L, 7L, 11L, 3L, 9L, 9L, 8L, 2L, 7L, 3L, 2L),
    wscode = c("100", "100.300000.500000", "100.600000", "100.800000", "100", "100.600000.400000",
               "100.600000", "100.600000", "100", "100.600000", "100", "100"),
    point_x = -120 - (1:12) / 100, point_y = 50 + (1:12) / 100,
    sl = c("100", "100.300000.500000", "100.600000", "100.800000", "100.900000", "100.600000.400000",
           "100.600000.700000", "100.600000", "100.450000", "100.600000.200000", "100.500000", "100.300000"),
    a_tree = seq(1.5, 12.5, by = 1)
  )
  s$a_tree[c(5, 7, 8)] <- NA  # not on the main-flow tree
  s$pl <- fx$ws$localcode[match(s$watershed_feature_id, fx$ws$watershed_feature_id)]
  s$poly_lower <- code_below(s$pl, s$sl)
  s
}

# `a` sorts before `b` as C-order text, whatever the locale; NA where either is
code_below <- function(a, b) {
  k <- sort(unique(c(a, b)), method = "radix")
  match(a, k) < match(b, k)
}
fixture_case <- c(109L, 110L)

fixture_rows <- function(e, fx, change = identity) {
  poly <- e$trait_ws(fx$up, fx$gl, fx$lk, fx$pairs)
  seg <- change(fixture_segments(fx))
  seg$own_line <- e$trait_own_line(seg$blue_line_key, seg$watershed_key, seg$wscode,
                                   poly$wscode[match(seg$watershed_feature_id, poly$watershed_feature_id)])
  e$trait_rows(seg, poly)
}

test_that("the library's trait names are the baseline's, in its order", {
  e <- trait_lib()
  expect_identical(e$trait_names, e$tb_traits)
  expect_identical(e$trait_cols, c("linear_feature_id", "watershed_group_code", "watershed_feature_id",
                                   "trait_status", "point_x", "point_y", e$tb_traits[1:6], "area_source",
                                   e$tb_traits[7:8], "bc_fraction", "coverage"))
  expect_identical(e$tb_traits[6], "log_area")
})

test_that("trait_ws() gives cover from the oracle's upstream sums, irregular polygons included", {
  e <- trait_lib()
  fx <- fixture_basin()
  poly <- e$trait_ws(fx$up, fx$gl, fx$lk, fx$pairs)
  expect_identical(poly$watershed_feature_id, fx$up$watershed_feature_id)
  g <- fx$ws
  g$glacier_m2 <- 0
  g$glacier_m2[match(fx$gl$watershed_feature_id, g$watershed_feature_id)] <- fx$gl$glacier_m2
  g$lake_m2 <- 0
  g$lake_m2[match(fx$lk$watershed_feature_id, g$watershed_feature_id)] <- fx$lk$lake_m2
  expect_equal(poly$glacier, brute_upstream(g, "glacier_m2")$sums / fx$up$upstream_area_m2, tolerance = 1e-12)
  expect_equal(poly$lake_cover, brute_upstream(g, "lake_m2")$sums / fx$up$upstream_area_m2, tolerance = 1e-12)
  # the irregular polygon is counted where FWA_Upstream counts it: at the outlet, not under either branch
  expect_equal(poly$glacier[1], sum(fx$gl$glacier_m2) / fx$up$upstream_area_m2[1], tolerance = 1e-12)
  expect_identical(poly$glacier[poly$watershed_feature_id == 7L], 0)
  expect_identical(poly$glacier[poly$watershed_feature_id == 9L], 0)
  expect_identical(poly$log_area, log10(fx$up$upstream_area_m2 / 1e6))
  for (k in c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max", "bc_fraction", "coverage")) {
    expect_identical(poly[[k]], fx$up[[k]])
  }
  expect_identical(names(poly), c("watershed_feature_id", "wscode", "localcode", "upstream_area_m2",
                                  e$trait_names, "bc_fraction", "coverage"))
})

test_that("trait_ws() refuses a cache row whose codes are not its polygon's, and pairs from elsewhere", {
  e <- trait_lib()
  fx <- fixture_basin()
  bad <- fx$gl
  bad$wscode[1] <- "100.900000"
  expect_error(e$trait_ws(fx$up, bad, fx$lk, fx$pairs), "codes")
  expect_error(e$trait_ws(fx$up, fx$gl, fx$lk, fx$pairs[0, ]), "irregular")
  dup <- fx$up[c(1, 1:12), ]
  expect_error(e$trait_ws(dup, fx$gl, fx$lk, fx$pairs), "unique")
})

test_that("trait_status() takes the first rule a row meets, and nulls only where it says", {
  e <- trait_lib()
  x <- data.frame(watershed_feature_id = c(NA, 1, 1, 1, 1, 1), own_line = c(NA, FALSE, TRUE, TRUE, TRUE, FALSE),
                  bc_fraction = c(NA, 0.5, 0.9, 1, 1, 1), coverage = c(NA, 1, 1, 1, 1, 1))
  for (k in e$trait_names) x[[k]] <- c(NA, NaN, 1, Inf, 1, 1)
  # row 2 is off its line, partial and has a NaN: off its line comes first
  expect_identical(e$trait_status(x), c("no_watershed", "other_line", "partial", "no_value", "own", "other_line"))
  expect_identical(e$trait_statuses, c("no_watershed", "other_line", "partial", "no_value", "own"))
  # a coverage under the bar is partial too, and an NA share is never read as inside
  y <- x[5, ]
  y$coverage <- 0.94
  expect_identical(e$trait_status(y), "partial")
  y$coverage <- NA
  expect_identical(e$trait_status(y), "partial")
})

test_that("trait_rows() joins segments to their polygon's traits and nulls the segments with none", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  expect_identical(names(r), e$trait_cols)
  expect_identical(r$linear_feature_id, sort(fixture_segments(fx)$linear_feature_id))
  # 104's polygon has no covered area upstream: partial comes before no_value
  expect_identical(r$trait_status, c("own", "own", "partial", "partial", "other_line", "own", "other_line",
                                     "no_watershed", "own", "partial", "own", "own"))
  nw <- r$trait_status == "no_watershed"
  expect_true(all(is.na(as.matrix(r[nw, c("watershed_feature_id", e$trait_names, "bc_fraction", "coverage")]))))
  # an other_line row keeps the traits of the polygon it reads
  expect_identical(r$elev[r$linear_feature_id == 105L], 700)
})

test_that("a segment measured further down its river takes the tree's area, and no other row moves (#373)", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  seg <- fixture_segments(fx)
  poly_area <- log10(fx$up$upstream_area_m2 / 1e6)[match(r$watershed_feature_id, fx$up$watershed_feature_id)]
  case <- r$linear_feature_id %in% fixture_case
  expect_identical(r$log_area[case], log10(seg$a_tree[match(fixture_case, seg$linear_feature_id)]))
  expect_false(any(r$log_area[case] == poly_area[case]))
  # same code, off its line, coded upstream, no polygon: the polygon's area bit for bit
  expect_identical(r$log_area[!case], poly_area[!case])
  expect_identical(r$area_source, ifelse(is.na(r$watershed_feature_id), NA, ifelse(case, "mainflow_tree", "polygon")))
  # the other seven traits and the shares are the polygon's on every row, in the case or not
  i <- match(109L, r$linear_feature_id)
  k <- match(112L, r$linear_feature_id)
  same <- setdiff(names(r), c("linear_feature_id", "point_x", "point_y", "log_area", "area_source"))
  expect_equal(r[i, same], r[k, same], ignore_attr = TRUE)
  expect_identical(r$trait_status[r$linear_feature_id == 110L], "partial")
})

test_that("a segment in the case with no usable tree area is refused, one outside it is not (#373)", {
  e <- trait_lib()
  fx <- fixture_basin()
  for (v in c(NA, 0, -1, Inf)) {
    expect_error(fixture_rows(e, fx, function(s) {
      s$a_tree[s$linear_feature_id == 109L] <- v
      s
    }), "no area above zero in the main-flow tree")
  }
  expect_no_error(fixture_rows(e, fx, function(s) {
    s$a_tree[s$linear_feature_id == 101L] <- NA
    s
  }))
})

test_that("trait_tol is equality at zero and a relative bar otherwise", {
  e <- trait_lib()
  expect_true(e$trait_equal(0, 0, "cover"))
  expect_false(e$trait_equal(0, 1e-300, "cover"))
  expect_true(e$trait_equal(0.25, 0.25 * (1 + 1e-10), "cover"))
  expect_false(e$trait_equal(0.25, 0.25 * (1 + 1e-8), "cover"))
  expect_true(e$trait_equal(2.5, 2.5 + 1e-13, "log_area"))
  expect_false(e$trait_equal(2.5, 2.5 + 1e-10, "log_area"))
  expect_true(e$trait_equal(700, 700, "mean"))
  expect_false(e$trait_equal(700, 700 + 1e-12, "mean"))
  expect_false(e$trait_equal(NA, 1, "mean"))
  expect_true(e$trait_equal(NA_real_, NA_real_, "mean"))
  # an infinite value equals itself at most, never a number
  for (k in c("mean", "log_area", "cover")) {
    expect_false(e$trait_equal(2.5, Inf, k))
    expect_false(e$trait_equal(-Inf, 2.5, k))
    expect_false(e$trait_equal(NA, Inf, k))
  }
  expect_identical(e$trait_equal(c(1, NA, 1, NA), c(1, 1, NA, NA), "log_area"), c(TRUE, FALSE, FALSE, TRUE))
})

# A frame on the fixture: two stations whose traits are computed as the frame script computes
# them (the pairwise sum over the cache), one of them with no glacier upstream.
fixture_frame <- function(e, fx) {
  poly <- fx$up
  st <- poly[poly$watershed_feature_id %in% c(1L, 9L), ]
  cover <- function(w, col) {
    w <- w[w[[col]] > 0, ]
    vapply(seq_len(nrow(st)), function(i) {
      sum(w[[col]][wet:::wet_fwa_upstream(st$wscode[i], st$localcode[i], w$wscode, w$localcode)])
    }, numeric(1)) / st$upstream_area_m2
  }
  st$log_area <- log10(st$upstream_area_m2 / 1e6)
  st$glacier <- cover(fx$gl, "glacier_m2")
  st$lake_cover <- cover(fx$lk, "lake_m2")
  st$linear_feature_id <- c(101L, 106L)
  st$station_number <- c("00AA001", "00AA002")
  st
}

# What the area checks read, fetched apart from the build: the segment's own columns, its lookup
# polygon, whether that polygon is coded below it, and the tree's area in hectares.
fixture_apart <- function(fx) {
  seg <- fixture_segments(fx)
  data.frame(linear_feature_id = seg$linear_feature_id, watershed_group_code = seg$watershed_group_code,
             lut_watershed_feature_id = seg$watershed_feature_id, blue_line_key = seg$blue_line_key,
             watershed_key = seg$watershed_key, wscode = seg$wscode, code_below = seg$poly_lower,
             tree_ha = seg$a_tree * 100)
}
fixture_codes <- function(fx) fx$up[c("watershed_feature_id", "wscode", "upstream_area_m2", "bc_fraction", "coverage")]

test_that("trait_check_frame() passes on the recipe and fails on a moved trait, a zero pair included", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  st <- fixture_frame(e, fx)
  expect_identical(st$glacier[2], 0)
  want <- e$trait_area_want(fixture_apart(fx), fixture_codes(fx))
  check <- function(st, r, gauges = character()) e$trait_check_frame(st, r, want, gauges)
  ok <- check(st, r)
  expect_identical(ok$differing, 0L)
  expect_identical(ok$compared, 2L * 10L)
  r2 <- r
  r2$lake_cover[r2$linear_feature_id == 101L] <- r2$lake_cover[r2$linear_feature_id == 101L] * (1 + 1e-6)
  expect_identical(check(st, r2)$differing, 1L)
  r3 <- r
  r3$glacier[r3$linear_feature_id == 106L] <- 1e-12
  expect_identical(check(st, r3)$differing, 1L)
  r4 <- r
  r4$watershed_feature_id[r4$linear_feature_id == 106L] <- 8L
  expect_identical(check(st, r4)$differing, 1L)
  r5 <- r[r$linear_feature_id != 101L, ]
  expect_identical(check(st, r5)$differing, 10L)
})

test_that("the frame check holds the named gauges to the tree's area, and the set of them to the case (#373)", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  want <- e$trait_area_want(fixture_apart(fx), fixture_codes(fx))
  # a third station, on polygon 2 at segment 109: in the case, its frame area the polygon's
  st <- fixture_frame(e, fx)
  add <- st[1, ]
  p <- e$trait_ws(fx$up, fx$gl, fx$lk, fx$pairs)
  k <- c("watershed_feature_id", e$trait_names)
  add[k] <- p[p$watershed_feature_id == 2L, k]
  add$linear_feature_id <- 109L
  add$station_number <- "00AA003"
  st <- rbind(st, add)
  expect_identical(e$trait_check_frame(st, r, want, "00AA003")$differing, 0L)
  # not named: its area is not the frame's, and the case holds a station the list does not
  expect_identical(e$trait_check_frame(st, r, want, character())$differing, 2L)
  # a gauge named that is not in the case, and one named that the frame does not hold
  expect_gt(e$trait_check_frame(st, r, want, c("00AA001", "00AA003"))$differing, 0L)
  expect_identical(e$trait_check_frame(st, r, want, c("00AA003", "00AA009"))$differing, 1L)
  # the tree's area not published at the named gauge
  r2 <- r
  r2$log_area[r2$linear_feature_id == 109L] <- add$log_area
  expect_identical(e$trait_check_frame(st, r2, want, "00AA003")$differing, 1L)
  # the published mark swapped, missing or something else, at a named gauge or at another
  for (id in c(109L, 101L)) for (v in c(if (id == 109L) "polygon" else "mainflow_tree", NA, "tree")) {
    r3 <- r
    r3$area_source[r3$linear_feature_id == id] <- v
    expect_identical(e$trait_check_frame(st, r3, want, "00AA003")$differing, 1L)
  }
  expect_identical(e$trait_area_gauges, c("08JB002", "08LE020", "08LF033", "08NE039", "08NL050"))
})

test_that("trait_check_area() restates the rule apart and counts each wrong row once (#373)", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  want <- e$trait_area_want(fixture_apart(fx), fixture_codes(fx))
  expect_identical(want$linear_feature_id[want$case], fixture_case)
  ok <- e$trait_check_area(r, want)
  expect_identical(c(ok$compared, ok$differing), c(nrow(r), 0L))
  at <- function(id) r$linear_feature_id == id
  moved <- function(id, k, v) {
    x <- r
    x[[k]][at(id)] <- v
    e$trait_check_area(x, want)$differing
  }
  poly2 <- r$log_area[at(112L)]
  expect_identical(moved(109L, "log_area", poly2), 1L)                 # in the case, left at the polygon's
  expect_identical(moved(112L, "log_area", poly2 * (1 + 1e-9)), 1L)    # outside it, moved
  expect_identical(moved(101L, "log_area", log10(1.5)), 1L)            # outside it, given the tree's
  expect_identical(moved(109L, "area_source", "polygon"), 1L)
  expect_identical(moved(101L, "area_source", "mainflow_tree"), 1L)
  expect_identical(moved(108L, "area_source", "polygon"), 1L)          # no polygon, no source
  expect_identical(moved(101L, "log_area", NA), 1L)
  expect_identical(e$trait_check_area(r[!at(109L), ], want)$differing, 1L)     # a missing row, once
  expect_identical(e$trait_check_area(r, want[!at(101L), ])$differing, 1L)     # a row with no segment
  # both faults on one row are one row
  x <- r
  x$log_area[at(109L)] <- poly2
  x$area_source[at(109L)] <- "polygon"
  expect_identical(e$trait_check_area(x, want)$differing, 1L)
  # the class read the other way round in the build
  y <- fixture_rows(e, fx, function(s) {
    s$poly_lower <- !s$poly_lower
    s
  })
  expect_identical(e$trait_check_area(y, want)$differing, 3L)  # 109 and 110 left, 111 moved
  # a segment in the case the tree has no area for differs whatever was published
  w <- fixture_apart(fx)
  w$tree_ha[w$linear_feature_id == 109L] <- NA
  expect_identical(e$trait_check_area(r, e$trait_area_want(w, fixture_codes(fx)))$differing, 1L)
})

test_that("a polygon carries one set of traits, its area aside where the row's is the tree's (#373)", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  ok <- e$trait_check_shared(r)
  expect_identical(c(ok$compared, ok$differing), c(length(unique(stats::na.omit(r$watershed_feature_id))), 0L))
  moved <- function(id, k, v) {
    x <- r
    x[[k]][x$linear_feature_id == id] <- v
    e$trait_check_shared(x)$differing
  }
  # 105 and 111 share polygon 3 and neither is in the case
  expect_identical(moved(111L, "log_area", 0.5), 1L)
  expect_identical(moved(111L, "log_area", NA), 1L)
  # 109 is in the case and shares polygon 2 with 112: any other trait moved on it is seen, its area is not
  expect_identical(moved(109L, "elev", 1), 1L)
  expect_identical(moved(109L, "lake_cover", NA), 1L)
  expect_identical(moved(109L, "log_area", 0.5), 0L)
  # the same row said to read the polygon is held to it
  expect_identical(moved(109L, "area_source", "polygon"), 1L)
})

test_that("trait_check_pairwise() holds the range sums to the pairwise sum, and fails without the irregular pairs", {
  e <- trait_lib()
  fx <- fixture_basin()
  poly <- e$trait_ws(fx$up, fx$gl, fx$lk, fx$pairs)
  ok <- e$trait_check_pairwise(poly, fx$gl, fx$lk, fx$pairs, n = 5)
  expect_identical(ok$differing, 0L)
  # every polygon with an irregular polygon upstream other than itself is in the sample
  irr_a <- unique(fx$pairs$watershed_feature_id[fx$pairs$watershed_feature_id != fx$pairs$id_up])
  expect_true(all(irr_a %in% ok$ids))
  # traits made without the irregular pairs: polygon 12's glacier and lake drop out of 1
  bad <- suppressWarnings(e$trait_ws(fx$up, fx$gl, fx$lk, NULL))
  expect_gt(e$trait_check_pairwise(bad, fx$gl, fx$lk, fx$pairs, n = 5)$differing, 0L)
  # the sample is seeded: the same ids twice
  expect_identical(e$trait_check_pairwise(poly, fx$gl, fx$lk, fx$pairs, n = 5)$ids, ok$ids)
})

test_that("trait_check_status() recomputes each status from columns fetched apart and fails on a swap", {
  e <- trait_lib()
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  seg <- fixture_segments(fx)
  apart <- data.frame(linear_feature_id = seg$linear_feature_id, watershed_group_code = seg$watershed_group_code,
                      lut_watershed_feature_id = seg$watershed_feature_id,
                      blue_line_key = seg$blue_line_key, watershed_key = seg$watershed_key, wscode = seg$wscode)
  codes <- fx$up[c("watershed_feature_id", "wscode", "bc_fraction", "coverage")]
  ok <- e$trait_check_status(r, apart, codes)
  expect_identical(ok$compared, nrow(r))
  expect_identical(ok$differing, 0L)
  r2 <- r
  r2$trait_status[r2$linear_feature_id == 101L] <- "other_line"
  expect_identical(e$trait_check_status(r2, apart, codes)$differing, 1L)
  r3 <- r
  r3$trait_status[r3$linear_feature_id == 105L] <- "own"
  expect_identical(e$trait_check_status(r3, apart, codes)$differing, 1L)
  r4 <- r
  r4$watershed_feature_id[r4$linear_feature_id == 102L] <- 5L
  expect_identical(e$trait_check_status(r4, apart, codes)$differing, 1L)
  expect_identical(e$trait_check_status(r[-1, ], apart, codes)$differing, 1L)
  r7 <- r
  r7$watershed_group_code[1] <- "OTHR"
  expect_identical(e$trait_check_status(r7, apart, codes)$differing, 1L)
  # a fault in the rule the build applies, present where the check runs too: the check states the
  # rule apart, so rows written under a lowered bar still differ
  e2 <- trait_lib()
  e2$trait_min_frac <- 0.5
  r5 <- fixture_rows(e2, fx)
  expect_false(identical(r5$trait_status, r$trait_status))
  expect_gt(e2$trait_check_status(r5, apart, codes)$differing, 0L)
  # a fault in the shares the build passed through: bc_fraction taken from coverage moves the
  # stored status with it, and the check, reading the shares from the upstream files, sees both
  e3 <- trait_lib()
  ws3 <- e3$trait_ws
  e3$trait_ws <- function(...) {
    p <- ws3(...)
    p$bc_fraction <- p$coverage
    p
  }
  r6 <- fixture_rows(e3, fx)
  expect_false(identical(r6$trait_status, r$trait_status))
  expect_gt(e3$trait_check_status(r6, apart, codes)$differing, 0L)
})

test_that("trait_orphans() counts cache area on polygons in no basin of the run", {
  e <- trait_lib()
  fx <- fixture_basin()
  expect_identical(e$trait_orphans(fx$gl, "glacier_m2", fx$up$watershed_feature_id)$differing, 0L)
  extra <- rbind(fx$gl, data.frame(watershed_feature_id = 99L, glacier_m2 = 1, wscode = "200", localcode = "200"))
  expect_identical(e$trait_orphans(extra, "glacier_m2", fx$up$watershed_feature_id)$differing, 1L)
  zero <- rbind(fx$gl, data.frame(watershed_feature_id = 99L, glacier_m2 = 0, wscode = "200", localcode = "200"))
  expect_identical(e$trait_orphans(zero, "glacier_m2", fx$up$watershed_feature_id)$differing, 0L)
})

test_that("trait_caches() takes the cache paths and keys from the scripts that own them, under the root", {
  e <- trait_lib()
  root <- withr::local_tempdir()
  testthat::local_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("fwa_glaciers_poly", statement) && !grepl("JOIN", statement)) {
        return(data.frame(n = 10L, m2 = 1234.4))
      }
      data.frame(tbl = c("fwa_lakes_poly", "fwa_manmade_waterbodies_poly"), n = c(5L, 2L), m2 = c(10.2, 3.7))
    },
    .package = "DBI"
  )
  k <- e$trait_caches(conn = NULL, root = root, scripts = testthat::test_path("..", "..", "scripts"))
  expect_identical(dirname(k$f_gl), file.path(root, "wb_small_basin"))
  expect_identical(dirname(k$f_lk), file.path(root, "temp_baseline"))
  expect_identical(k$f_gl, file.path(root, "wb_small_basin", sprintf("glacier_ws_%s.rds", k$gl_key)))
  key <- substr(wet:::wet_md5_text(paste(k$q_glacier, 10L, "1234", sep = "|")), 1, 10)
  expect_identical(k$gl_key, key)
  expect_match(k$q_lake, "fwa_manmade_waterbodies_poly")
  expect_identical(k$routed_own_line_sql, "(s.blue_line_key = s.watershed_key AND s.wscode_ltree = w.wscode_ltree)")
  expect_false(dir.exists(file.path(root, "wb_small_basin")))
})

has_trait_schema <- function() {
  if (!requireNamespace("crate", quietly = TRUE)) return(FALSE)
  f <- system.file("extdata", "schemas", "nge", "catchment", "fwa", "v1", "segment_traits.yaml", package = "crate")
  nzchar(f) && any(grepl("name: area_source", readLines(f), fixed = TRUE))  # the release with the column (#373)
}

test_that("part keys parse back to the tree's dataset and group", {
  e <- trait_lib()
  k <- e$trait_part_key("BULK")
  expect_identical(k, "segment_traits/scenario=historical/forcing=ERA5-Land/source=wet_upstream/part-BULK.parquet")
  expect_identical(wet_part_parse(k, e$trait_id)$dataset, "catchment/fwa/v1/segment_traits")
  expect_identical(names(e$trait_arrow_types), e$trait_cols)
})

test_that("trait_conform() keeps the frame and refuses nulls the status does not allow", {
  e <- trait_lib()
  skip_if_not(has_trait_schema(), "crate lacks the segment_traits schema")
  fx <- fixture_basin()
  r <- fixture_rows(e, fx)
  y <- e$trait_conform(r[rev(seq_len(nrow(r))), ])
  expect_identical(y$linear_feature_id, sort(r$linear_feature_id))
  expect_type(y$watershed_feature_id, "integer")
  bad <- r
  bad$elev[bad$trait_status == "no_watershed"] <- 1
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$coverage[bad$trait_status == "own"][1] <- NA
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$trait_status[1] <- "moved"
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$area_source[bad$trait_status == "own"][1] <- NA
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$area_source[bad$trait_status == "no_watershed"] <- "polygon"
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$area_source[1] <- "tree"
  expect_error(e$trait_conform(bad))
  bad <- r
  bad$watershed_group_code[1] <- "OTHR"
  expect_error(e$trait_conform(bad))
  expect_error(e$trait_conform(r[c(1, seq_len(nrow(r))), ]))
  expect_error(e$trait_conform(r[, rev(names(r))]), "columns must be")
})

test_that("a written part reads back as the frame, typed, and the same frame writes the same bytes", {
  e <- trait_lib()
  skip_if_not(has_trait_schema(), "crate lacks the segment_traits schema")
  fx <- fixture_basin()
  y <- e$trait_conform(fixture_rows(e, fx))
  root <- withr::local_tempdir()
  p1 <- e$trait_part_write(y, root, "TEST")
  m1 <- unname(tools::md5sum(p1))
  back <- as.data.frame(arrow::read_parquet(p1))
  expect_equal(back, y, ignore_attr = TRUE)
  sch <- arrow::read_parquet(p1, as_data_frame = FALSE)$schema
  expect_identical(sch$GetFieldByName("linear_feature_id")$type$ToString(), "int32")
  expect_identical(sch$GetFieldByName("trait_status")$type$ToString(), "string")
  expect_identical(sch$GetFieldByName("area_source")$type$ToString(), "string")
  e$trait_part_write(y, root, "TEST")
  expect_identical(unname(tools::md5sum(p1)), m1)
  expect_error(e$trait_part_write(y, root, "OTHR"))
})

test_that("the upload guard's file list is what the build runs and reads", {
  e <- trait_lib()
  d <- testthat::test_path("..", "..")
  scripts <- c("scripts/segment_traits.R", "scripts/segment_traits_lib.R")
  sourced <- unique(unlist(lapply(scripts, function(f) {
    l <- readLines(file.path(d, f))
    sub('^.*source\\("([^"]+)"\\).*$', "\\1", grep('^[^#]*source\\("scripts/', l, value = TRUE))
  })))
  taken <- file.path("scripts", names(e$trait_taken))
  ns <- asNamespace("wet")
  fns <- Filter(function(n) is.function(get(n, ns)), ls(ns, all.names = TRUE))
  # wet functions the running scripts call, and those the taken assignments call
  run_code <- lapply(unique(c(scripts, sourced)), function(f) parse(file.path(d, f), keep.source = TRUE))
  taken_code <- unlist(lapply(names(e$trait_taken), function(f) {
    ex <- parse(file.path(d, "scripts", f), keep.source = FALSE)
    Filter(function(x) {
      is.call(x) && identical(x[[1]], as.name("<-")) && is.name(x[[2]]) &&
        as.character(x[[2]]) %in% e$trait_taken[[f]]
    }, as.list(ex))
  }))
  names_in <- function(x) {
    if (is.expression(x)) {
      pd <- getParseData(x)
      return(pd$text[pd$token %in% c("SYMBOL_FUNCTION_CALL", "SYMBOL")])
    }
    all.names(x)
  }
  called <- unique(intersect(c(unlist(lapply(run_code, names_in)), unlist(lapply(taken_code, all.names))), fns))
  seen <- character()
  while (length(called <- setdiff(called, seen))) {
    seen <- c(seen, called)
    called <- unique(unlist(lapply(called, function(n) intersect(all.names(body(get(n, ns))), fns))))
  }
  files <- unique(vapply(seen, function(n) {
    sf <- utils::getSrcFilename(get(n, ns), full.names = FALSE)
    if (length(sf)) file.path("R", sf) else NA_character_
  }, ""))
  files <- files[!is.na(files)]
  # tracked inputs a script function reads: the frame report behind tb_frame_read()
  run_names <- unique(unlist(lapply(run_code, names_in)))
  derived <- sort(unique(c(scripts, sourced, taken, files,
                           if ("wet_receipt_write" %in% seen) "inst/receipt/catchment_fwa_v1.yaml",
                           if ("tb_frame_read" %in% run_names) e$tb_frame_report)))
  expect_setequal(e$trait_code_files, derived)
})

test_that("the point check passes equal points and counts a moved, missing or NA point once each (#308)", {
  e <- trait_lib()
  stored <- data.frame(linear_feature_id = c(10, 20, 30), point_x = c(-123.1, -124.2, -125.3),
                       point_y = c(49.1, 50.2, 54.3))
  expect_identical(e$trait_point_tol, 1e-7)
  ok <- e$trait_check_points(stored, stored[3:1, ])
  expect_identical(c(ok$compared, ok$differing), c(3L, 0L))
  expect_identical(ok$largest, 0)
  expect_match(e$trait_check_line("midpoint", ok), "-> pass$")
  # one point moved by about the shift the HARN grid makes (the largest on the province, 2.48e-5 degrees)
  m <- stored
  m$point_x[2] <- m$point_x[2] + 2.3e-5
  r <- e$trait_check_points(stored, m)
  expect_identical(r$differing, 1L)
  expect_equal(r$largest, 2.3e-5, tolerance = 1e-6)
  expect_match(e$trait_check_line("midpoint", r), "-> FAIL$")
  # just inside the tolerance passes
  m <- stored
  m$point_y[1] <- m$point_y[1] + 0.5e-7
  expect_identical(e$trait_check_points(stored, m)$differing, 0L)
  # a sampled segment the recomputed points lack counts once, and the largest still reads
  gone <- e$trait_check_points(stored, stored[-3, ])
  expect_identical(c(gone$compared, gone$differing), c(3L, 1L))
  expect_identical(gone$largest, 0)
  # an NA recomputed coordinate counts once, the line says FAIL (it is no error), and the others still count
  m <- stored
  m$point_y[3] <- NA
  na <- e$trait_check_points(stored, m)
  expect_identical(na$differing, 1L)
  expect_match(e$trait_check_line("midpoint", na), "-> FAIL$")
  # a missing row and an NA row are two differences, a moved one a third
  m <- stored[-1, ]
  m$point_y[m$linear_feature_id == 30] <- NA
  m$point_x[m$linear_feature_id == 20] <- m$point_x[m$linear_feature_id == 20] + 1e-5
  expect_identical(e$trait_check_points(stored, m)$differing, 3L)
  # nothing recomputed at all: every sampled segment differs, the largest is NA and the line still prints
  none <- e$trait_check_points(stored, stored[0, ])
  expect_identical(none$differing, 3L)
  expect_true(is.na(none$largest))
  expect_match(e$trait_check_line("midpoint", none), "largest difference - -> FAIL$")
})

test_that("the build script counts its point check through trait_check_points(), read from the code (#308)", {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  code <- getParseData(parse(file.path(d, "segment_traits.R"), keep.source = TRUE))
  calls <- code$text[code$token == "SYMBOL_FUNCTION_CALL"]
  expect_true("trait_check_points" %in% calls)
  # the old inline count, which an NA in the differences turned into NA, and its missing-row term, are gone
  syms <- code$text[code$token == "SYMBOL"]
  expect_false("d_pt" %in% syms)
})
