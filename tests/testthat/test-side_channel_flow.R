# What a segment off its watershed polygon's own line is, what enters it by the main-flow tree, and the
# estimates of its flow (#420, scripts/side_channel_flow_lib.R), on networks small enough to sum by
# hand. scripts/ is not in the installed package, so these run from the source tree only.
local_scf <- function() {
  f <- testthat::test_path("..", "..", "scripts", "side_channel_flow_lib.R")
  testthat::skip_if_not(file.exists(f), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(f, envir = e)
  e
}

# 1 is the mouth and the river is 1, 2, 3, 15. Side channel 10 leaves the river and rejoins at 1, with
# tributary 20 into it and side channel 11 (tributaries 21 and 22) into it. Connector 12 carries stream
# 23 to the river at 2. Nothing enters 13, and only 13 enters 14. 16 has no lookup row: 24 enters it, and
# it enters side channel 17. 25, with no published flow, enters side channel 18.
net <- data.frame(
  id =    c(1,   2,  3,  15, 10, 11, 12, 13, 14, 16, 17, 18, 20, 21, 22, 23, 24, 25),
  dn =    c(NA,  1,  2,  3,  1,  10, 2,  14, 3,  17, 3,  3,  10, 11, 11, 12, 16, 18),
  line =  c("own", "own", "own", "own", "off", "off", "off", "off", "off", "none", "off", "off",
            "own", "own", "own", "own", "own", "own"),
  local = c(5,   5,  5,  90, 1,  2,  0,  3,  0,  4,  0,  0,  10, 20, 30, 40, 50, 60),
  q =     c(9,   8,  7,  6,  NA, NA, NA, NA, NA, NA, NA, NA, 1,  2,  3,  4,  5,  NA)
)
net$up <- c(325, 257, 212, 90, 63, 52, 40, 3, 3, 54, 54, 60, 10, 20, 30, 40, 50, 60)

test_that("the made-up network's own areas add up", {
  sum_up <- function(i) net$local[i] + sum(vapply(which(net$dn == net$id[i]), sum_up, 0))
  expect_equal(vapply(seq_len(nrow(net)), sum_up, 0), net$up)
})

test_that("each edge type has one kind, and one not listed stops", {
  l <- local_scf()
  expect_identical(
    as.character(l$scf_kind(c(1100, 1150, 1300, 1350, 2300, 1475, 1400, 1410, 1450, 1000, 1050, 1200))),
    rep(c("side channel", "connector", "waterbody connection", "other"), c(6, 2, 1, 3))
  )
  expect_identical(levels(l$scf_kind(1100)), l$scf_kinds)
  expect_error(l$scf_kind(c(1100, 1425)), "1425")
  expect_error(l$scf_kind(NA_real_), "edge type")
})

test_that("both splits are sums of the one table, and the kinds' totals are the table's", {
  l <- local_scf()
  x <- data.frame(edge_type = c(1100, 1100, 1475, 2300, 1450, 1450, 1410, 1410, 1000),
                  same_code = c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, TRUE, FALSE),
                  on_tree = c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE), len = 1000)
  t <- l$scf_cells(x)
  expect_identical(sum(t$n), nrow(x))
  expect_equal(sum(t$km), 9)
  # research's: secondary flow by type, then another code's watershed, then the rest
  expect_identical(l$scf_split_research(t), c(`side channels` = 3L, `another code's watershed` = 3L,
                                              `waterbody connections` = 3L))
  # the backlog's, on the tree only: 2300 and 1475 are others there
  expect_identical(l$scf_split_backlog(t), c(`side channels` = 1L, `waterbody connections` = 2L,
                                             connectors = 2L, others = 3L))
  expect_identical(l$scf_kind_totals(t), c(`side channel` = 4L, connector = 2L, `waterbody connection` = 2L,
                                           other = 1L))
})

test_that("the water entering is each own-line stream's, added down through what is passed", {
  l <- local_scf()
  w <- l$scf_walk(net[c("id", "dn", "line", "local")], cbind(q = net$q, up = net$up))
  expect_identical(w$id, net$id[net$line != "own"])
  at <- function(id, k) w[[k]][match(id, w$id)]
  # a tributary into a side channel, and a side channel into another: 1 + (2 + 3), stopping at each own-line stream
  expect_equal(at(11, "q"), 5)
  expect_equal(at(10, "q"), 6)
  expect_equal(at(12, "q"), 4)
  # nothing enters 13, and only 13 enters 14: no water, and no stream
  expect_equal(at(c(13, 14), "q"), c(0, 0))
  expect_equal(at(c(13, 14), "streams"), c(0, 0))
  # passed through a segment with no lookup row
  expect_equal(at(c(16, 17), "q"), c(5, 5))
  # a stream with no published flow makes the sum missing, not smaller
  expect_true(is.na(at(18, "q")))
  expect_equal(at(18, "streams"), 1)
  expect_equal(at(10, "streams"), 3)
  expect_equal(at(c(10, 14, 17), "direct"), c(1, 0, 0))
  expect_equal(at(c(10, 13, 14, 17), "above"), c(1, 0, 1, 1))
  # the land of the segments passed through, which no stream's flow holds
  expect_equal(at(c(10, 11, 14, 17), "passed"), c(2, 0, 3, 4))
  expect_identical(at(99, "q"), NA_real_)
})

test_that("the walk's areas are the tree's own, and a stream left out is caught", {
  l <- local_scf()
  tree <- net[c("id", "dn", "line", "local", "up")]
  off <- function(t) l$scf_area_gap(l$scf_walk(t, cbind(up = t$up)), t)
  expect_equal(off(tree), rep(0, 8))
  expect_true(any(abs(off(tree[tree$id != 21, ])) > 0.01))
  # and the land passed through is needed: 14 drains 13's land and nothing else
  w <- l$scf_walk(tree, cbind(up = tree$up))
  w$passed <- 0
  expect_true(any(abs(l$scf_area_gap(w, tree)) > 0.01))
})

test_that("a loop, a repeated segment and an unknown line stop the walk", {
  l <- local_scf()
  loop <- net[c("id", "dn", "line", "local")]
  loop$dn[loop$id == 10] <- 11
  expect_error(l$scf_walk(loop, cbind(q = net$q)), "loop")
  expect_error(l$scf_walk(rbind(net, net[1, ])[c("id", "dn", "line", "local")], cbind(q = c(net$q, 1))), "twice")
  bad <- net[c("id", "dn", "line", "local")]
  bad$line[1] <- "side"
  expect_error(l$scf_walk(bad, cbind(q = net$q)), "line")
})

test_that("what enters a segment is named, off the tree apart", {
  l <- local_scf()
  w <- l$scf_walk(net[c("id", "dn", "line", "local")], cbind(q = net$q))
  expect_identical(as.character(l$scf_enters(c(10, 13, 14, 17, 99), w)),
                   c("a stream", "nothing", "only the segment above", "only the segment above", "not on the tree"))
  expect_identical(levels(l$scf_enters(10, w)), l$scf_enter_levels)
})

test_that("the width share is between 0 and 1, a half at equal widths, and missing where a width is", {
  l <- local_scf()
  expect_equal(l$scf_width_share(c(10, 30, 10), c(30, 10, 10), 1), c(0.25, 0.75, 0.5))
  expect_equal(l$scf_width_share(c(10, 30, 10), c(30, 10, 10), 2), c(0.1, 0.9, 0.5))
  expect_identical(l$scf_width_share(c(NA, 10), c(10, NA), 1), c(NA_real_, NA_real_))
  # two banks at one place have no width to share by
  expect_identical(l$scf_width_share(0, 0, 1), NA_real_)
  expect_equal(l$scf_width_share(0, 5, 2), 0)
  expect_error(l$scf_width_share(-1, 5, 1), "negative")
  expect_error(l$scf_width_share(1:2, 1:3, 1), "length")
})

test_that("a routed value is classed by what it is within 1 % of", {
  l <- local_scf()
  q <-      c(100.5, 5.04, 10, 50, 0, 50, 50, NA, 50)
  river <-  c(100, 100, 10, 100, 100, NA, 100, 100, 50)
  enters <- c(5, 5, 10.05, 5, 5, 5, NA, 5, 0)
  streams <- c(1, 1, 1, 1, 1, 1, 1, 1, 0)
  expect_identical(as.character(l$scf_class(q, river, enters, streams)),
                   c("the river's", "the entering water's", "both", "neither", "zero", "not comparable",
                     "not comparable", "no routed value", "not comparable"))
  expect_identical(levels(l$scf_class(1, 1, 1, 1)), l$scf_classes)
  # published flow is rounded to 5 decimals, so small flows are the same within that
  expect_true(l$scf_same(0.00003, 0.00004))
  expect_false(l$scf_same(0.00003, 0.00006))
  expect_identical(l$scf_same(1, NA), NA)
  expect_error(l$scf_class(1, 1:2, 1, 1), "length")
})

test_that("two zeros are not an agreement", {
  l <- local_scf()
  expect_identical(as.character(l$scf_against(c(0, 1, 2, 1, 0, 1, NA, 1), c(0, 1.005, 1, 2, 1, 0, 1, 1), c(rep(TRUE, 7), FALSE))),
                   c("both zero", "within 1 %", "above", "below", "below", "above", "not comparable", "not comparable"))
})

test_that("the spread is the largest estimate over the smallest, where there are two", {
  l <- local_scf()
  s <- l$scf_spread(cbind(a = c(0.1, 0.2, NA, 0), b = c(0.4, NA, NA, 0.5), c = c(0.2, NA, NA, 0.1)))
  expect_identical(s$n, c(3L, 1L, 0L, 3L))
  expect_equal(s$ratio, c(4, NA, NA, Inf))
  # one width at two exponents is one estimate, and both shares are in the spread once there is another
  s <- l$scf_spread(cbind(a = c(NA, 0.1, NA), w1 = c(0.4, 0.4, NA), w2 = c(0.2, 0.2, NA)), c("a", "w", "w"))
  expect_identical(s$n, c(1L, 2L, 0L))
  expect_equal(s$ratio, c(NA, 4, NA))
})

test_that("a pair of gauges shares only the months complete at both", {
  l <- local_scf()
  m <- function(y, q, full = 1L) data.frame(year = y, month = rep(1:12, length(y) / 12), q = q, full = full)
  side <- m(rep(1980:1981, each = 12), 1)
  main <- m(rep(1980:1981, each = 12), 3)
  side$full[13] <- 0L
  p <- l$scf_gauge_share(side, main)
  expect_identical(nrow(p$months), 23L)
  expect_equal(p$by_month$share, rep(0.25, 12))
  expect_identical(p$by_month$n[1:2], c(1L, 2L))
  # a year needs every month at both
  expect_identical(p$by_year$year, 1980L)
  expect_equal(p$by_year$share, 0.25)
  # and two records that never meet share none
  p <- l$scf_gauge_share(side, m(rep(1990, 12), 3))
  expect_identical(c(nrow(p$months), nrow(p$by_month), nrow(p$by_year)), c(0L, 0L, 0L))
})

test_that("a gauge's name is matched on whole words, a place's name apart", {
  l <- local_scf()
  n <- c("KLINAKLINI RIVER WEST CHANNEL (OVERFLOW) NEAR THE MOUTH", "SALMON RIVER NEAR SALMON ARM",
         "CRAIGFLOWER CREEK BELOW BURNSIDE ROAD", "North Arm Fraser River", "HOPE SLOUGH NEAR ROSEDALE",
         "WARM CREEK")
  expect_identical(l$scf_name_match(n), c(TRUE, FALSE, FALSE, TRUE, TRUE, FALSE))
})
