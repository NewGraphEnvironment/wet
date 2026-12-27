# scripts/segment_lut_area_lib.R (#364): the class of a segment by its lookup polygon's code, the
# area gap, the falls along a line and the flow at the tree's area, on a made-up line.

lut_lib <- function() {
  lib <- testthat::test_path("..", "..", "scripts", "segment_lut_area_lib.R")
  testthat::skip_if_not(file.exists(lib), "scripts/ is not in the installed package")
  e <- new.env(parent = asNamespace("wet"))
  sys.source(lib, envir = e)
  e
}

# A line of six segments from the mouth up, in the reach order the Bulkley shows: the third and
# the fifth read the polygon coded at the second's local code.
lut_line <- function() {
  data.frame(
    id = 1:6, blk = 10, drm = c(0, 100, 200, 300, 400, 500), len = 100,
    on_tree = TRUE, own_line = TRUE, wf = c(91, 92, 92, 94, 92, 96),
    sl = c("1.1", "1.2", "1.3", "1.4", "1.5", "1.6"), pl = c("1.1", "1.2", "1.2", "1.4", "1.2", "1.6"),
    poly_lower = c(FALSE, FALSE, TRUE, FALSE, TRUE, FALSE),
    a_lut = c(110, 105, 105, 90, 105, 80), a_tree = c(110, 105, 100, 90, 85, 80)
  )
}

test_that("a segment's class says where its polygon is coded", {
  e <- lut_lib()
  x <- lut_line()
  expect_identical(e$sla_class(x), c("same code", "same code", "downstream", "same code", "downstream", "same code"))
  x$pl[4] <- "1.5"                       # another code, not below the segment's
  x$own_line[2] <- FALSE                 # the polygon is another line's, whatever its code
  x$wf[1] <- NA                          # no row in the lookup
  x$pl[1] <- NA
  x$own_line[1] <- NA
  x$poly_lower[1] <- NA
  x$sl[6] <- NA                          # a segment with no local code cannot be compared
  x$poly_lower[6] <- NA
  expect_identical(e$sla_class(x), c("no polygon", "off its line", "downstream", "upstream", "downstream",
                                     "no local code"))
  expect_true(all(e$sla_class(x) %in% e$sla_classes))
})

test_that("the class read the other way round is not the class", {
  e <- lut_lib()
  x <- lut_line()
  y <- x
  y$poly_lower <- !x$poly_lower
  expect_identical(sum(e$sla_class(x) == "downstream"), 2L)
  expect_identical(sum(e$sla_class(y) == "downstream"), 0L)
})

test_that("the gap is the published area over the tree's, less one", {
  e <- lut_lib()
  x <- lut_line()
  expect_equal(e$sla_gap(x$a_lut, x$a_tree), c(0, 0, 0.05, 0, 105 / 85 - 1, 0))
  expect_equal(e$sla_gap(50, 100), -0.5)
  expect_error(e$sla_gap(1, 0), "positive")
  g <- e$sla_gap_table(data.frame(len = c(500, 1500, 1000), gap = c(0.02, -0.3, 1.5)), "all")
  expect_identical(g$segments, 3L)
  expect_identical(g$km, 3)
  expect_identical(unlist(g[e$sla_gap_names], use.names = FALSE), c(3L, 2L, 2L, 2L, 1L, 1L))
})

test_that("a fall is a place the area drops by more than 1 % going downstream", {
  e <- lut_lib()
  x <- lut_line()
  # going down as published: 80 > 105 rises, 105 > 90 falls, 90 > 105 rises, 105 > 105, 105 > 110
  f <- e$sla_falls(x$blk, x$drm, x$id, x$a_lut)
  expect_identical(c(f$places, f$lines), c(1L, 1L))
  expect_identical(f$by_line, c("10" = 1L))
  # and says which pair of neighbours falls: the fourth of five, counted up from the mouth
  expect_identical(f$fall, c(FALSE, FALSE, FALSE, TRUE, FALSE))
  # the tree's area only grows
  expect_identical(e$sla_falls(x$blk, x$drm, x$id, x$a_tree)$places, 0L)
  # a drop of exactly 1 % of the area below is not one, a larger is
  expect_identical(e$sla_falls(c(1, 1), c(0, 9), 1:2, c(100, 101))$places, 0L)
  expect_identical(e$sla_falls(c(1, 1), c(0, 9), 1:2, c(100, 101.1))$places, 1L)
  # neighbours on two lines are not compared, and the row order does not matter
  expect_identical(e$sla_falls(c(1, 2), c(0, 9), 1:2, c(100, 200))$places, 0L)
  o <- c(4, 1, 6, 2, 5, 3)
  expect_identical(e$sla_falls(x$blk[o], x$drm[o], x$id[o], x$a_lut[o])$places, 1L)
  expect_error(e$sla_falls(1, 0, 1, NA_real_), "area")
})

test_that("the rule's area is the tree's in the case and the published one elsewhere", {
  e <- lut_lib()
  x <- lut_line()
  expect_identical(e$sla_rule_area(e$sla_class(x), x$a_lut, x$a_tree), c(110, 105, 100, 90, 85, 80))
})

test_that("the balance scales with area, and the pick is made again on it", {
  e <- lut_lib()
  # routed 0.15 against a balance of 1: far low as published, not at 60 % of the area
  p <- e$sla_picks(q_routed = c(0.15, 0.15, NA, 2, NA), q_balance = c(1, 1, 1, 1, NA),
                   a_lut = c(100, 100, 100, 100, 100), a_tree = c(60, 99, 50, 100, 90), far_low = 0.2)
  expect_equal(p$q_balance_tree, c(0.6, 0.99, 0.5, 1, NA))
  expect_identical(p$now, c("wet_balance", "wet_balance", "wet_balance", "pcic_routed", NA))
  expect_identical(p$then, c("pcic_routed", "wet_balance", "wet_balance", "pcic_routed", NA))
})

test_that("the edge types are grouped once each", {
  e <- lut_lib()
  expect_identical(e$sla_kind(c(1200, 1250, 1000, 1050, 1450, 2000)),
                   c("line through a lake or wetland (1200)", "double-line river (1250)", "single line (1000)", "wetland (1050)",
                     "other edge types", "other edge types"))
})

test_that("a group's md5s roll up to one whatever order they were read in (#373)", {
  e <- lut_lib()
  g <- c("BULK", "ADMS", "ZYMO")
  m <- c("b1", "a1", "z1")
  one <- e$sla_md5_all(g, m)
  expect_match(one, "^[0-9a-f]{32}$")
  expect_identical(e$sla_md5_all(g[c(3, 1, 2)], m[c(3, 1, 2)]), one)
  expect_false(identical(e$sla_md5_all(g, m[c(2, 1, 3)]), one))
  # as the count rolled it up before the function existed, so its tracked md5 still names the tree
  expect_identical(one, wet_md5_text(sort(paste(g, m), method = "radix")))
  expect_error(e$sla_md5_all(c("BULK", "BULK"), c("a", "b")), "twice")
  expect_error(e$sla_md5_all("BULK", NA_character_), "md5")
})
