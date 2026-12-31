# The stream network under the kriging of air2stream's parameters (#223,
# scripts/temp_kriging_network_lib.R). scripts/ is not in the installed package, so these run from
# the source tree only.
local_tkg_network <- function() {
  f <- testthat::test_path("..", "..", "scripts", "temp_kriging_network_lib.R")
  testthat::skip_if_not(file.exists(f), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(f, envir = e)
  e
}

# Two outlets. Network 1: 1 is the outlet; 2 and 3 meet above it; 4 and 5 above 2; 6 and 9 above 3;
# 7 and 8 above 5. Network 11: 12 above 11, 13 above 12. 20 is a tree with no station.
toy_tree <- function() {
  data.frame(
    linear_feature_id = c(1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 20),
    downstream_id = c(NA, 1, 1, 2, 2, 3, 5, 5, 3, NA, 11, 12, NA),
    downstream_method = c(NA, rep("node", 8), NA, "node", "node", NA),
    upstream_area_ha = c(100, 60, 40, 15, 45, 30, 40, 5, 10, 9, 8, 7, 3)
  )
}

test_that("the subset is every station's path to its outlet and the segments that flow into it", {
  l <- local_tkg_network()
  s <- l$tkg_subset(toy_tree(), c(4, 6, 12))
  expect_identical(s$linear_feature_id, c(1, 2, 3, 4, 5, 6, 9, 11, 12, 13))
  expect_identical(s$linear_feature_id[s$role == "path"], c(1, 2, 3, 4, 6, 11, 12))
  expect_identical(s$linear_feature_id[s$role == "joining"], c(5, 9, 13))   # not 7 and 8, which join 5
  expect_identical(s$downstream_id, c(NA, 1, 1, 2, 2, 3, 3, NA, 11, 12))
  expect_identical(s$outlet, c(rep(1, 7), rep(11, 3)))
  # the order the tree and the stations come in changes nothing
  t2 <- toy_tree()[c(13:1), ]
  expect_identical(l$tkg_subset(t2, c(12, 6, 4)), s)
  expect_error(l$tkg_subset(toy_tree(), c(4, 99)), "99")
})

test_that("a step across a gap between lines ends the network there, and is counted", {
  l <- local_tkg_network()
  t <- toy_tree()
  t$downstream_method[t$linear_feature_id == 2] <- "junction"
  t$downstream_method[t$linear_feature_id == 9] <- "line"
  s <- l$tkg_subset(t, c(4, 6))
  expect_identical(s$outlet[match(c(4, 2, 6, 1), s$linear_feature_id)], c(2, 2, 1, 1))
  expect_true(is.na(s$downstream_id[s$linear_feature_id == 2]))
  expect_false(9 %in% s$linear_feature_id)
  expect_identical(l$tkg_gaps(t, s), data.frame(linear_feature_id = c(2, 9), downstream_id = c(1, 3),
                                                downstream_method = c("junction", "line"),
                                                on_path = c(TRUE, FALSE)))
  expect_identical(nrow(l$tkg_gaps(toy_tree(), l$tkg_subset(toy_tree(), 4))), 0L)
})

test_that("a subset can be cut at a segment inside a tree", {
  l <- local_tkg_network()
  s <- l$tkg_subset(toy_tree(), c(4, 6), cut = 2)
  # 6 does not drain through 2, so it is not in the cut
  expect_identical(s$linear_feature_id, c(2, 4, 5))
  expect_identical(s$role, c("path", "path", "joining"))
  expect_true(is.na(s$downstream_id[1]))
})

test_that("an additive function value is the shares multiplied down to 1, counted over the whole tree", {
  l <- local_tkg_network()
  t <- toy_tree()
  s <- l$tkg_subset(t, c(4, 6, 12))
  a <- stats::setNames(l$tkg_afv(t, s), s$linear_feature_id)
  expect_equal(a[["1"]], 1)
  expect_equal(a[["2"]], 0.6)
  expect_equal(a[["4"]], 0.6 * 15 / 60)
  expect_equal(a[["5"]], 0.6 * 45 / 60)
  expect_equal(a[["6"]], 0.4 * 30 / 40)
  expect_equal(unname(a[c("11", "12", "13")]), c(1, 1, 1))
  # the shares come from the tree, so a subset missing a joining segment still gets the tree's value
  expect_equal(l$tkg_afv(t, s[s$linear_feature_id != 5, ])[4], 0.6 * 15 / 60)
  t$upstream_area_ha[t$linear_feature_id %in% c(4, 5)] <- 0
  expect_error(l$tkg_afv(t, s), "no area")
})

test_that("distances run along the stream, and only within a network", {
  l <- local_tkg_network()
  s <- l$tkg_subset(toy_tree(), c(4, 6, 2, 12, 7))
  s$length <- 10 * s$linear_feature_id
  sites <- data.frame(station_number = c("a", "b", "c", "d", "e", "f"), linear_feature_id = c(4, 6, 2, 12, 7, 4),
                      up_m = c(5, 20, 8, 1, 30, 25))
  d <- l$tkg_distance(s, sites)
  expect_identical(dimnames(d$total), list(sites$station_number, sites$station_number))
  # from the outlet: a 10 + 20 + 5, b 10 + 30 + 20, c 10 + 8, e 10 + 20 + 50 + 30, f 10 + 20 + 25
  expect_equal(d$total["a", "c"], 17)              # on one path
  expect_equal(d$total["a", "f"], 20)              # on one segment
  expect_equal(d$total["a", "b"], 25 + 50)         # meet at the top of 1
  expect_equal(d$total["a", "e"], 5 + 80)          # meet at the top of 2
  expect_true(all(is.na(d$total["d", c("a", "b", "c", "e", "f")])))
  expect_equal(unname(diag(d$total)), rep(0, 6))
  expect_true(isSymmetric(d$total))
  fc <- d$connected
  expect_true(isSymmetric(fc))
  expect_false(any(diag(fc)))
  expect_identical(names(which(fc["c", ])), c("a", "e", "f"))
  expect_identical(names(which(fc["a", ])), c("c", "f"))
  expect_false(any(fc["d", ]))
  expect_identical(l$tkg_connected(s, sites), fc)
  sites$up_m[1] <- 41
  expect_error(l$tkg_distance(s, sites), "off its segment")
})

test_that("pairs that differ between two connection matrices are named", {
  l <- local_tkg_network()
  a <- matrix(FALSE, 3, 3, dimnames = list(c("x", "y", "z"), c("x", "y", "z")))
  b <- a
  b["x", "y"] <- b["y", "x"] <- TRUE
  expect_identical(l$tkg_pairs_differ(a, a), character(0))
  expect_identical(l$tkg_pairs_differ(a, b), "x-y")
  expect_error(l$tkg_pairs_differ(a, b[3:1, 3:1]), "order")
})

test_that("the own-line report gives the three gauges' river segments and nothing else", {
  l <- local_tkg_network()
  f <- testthat::test_path("..", "..", "data", "checks", "temp_baseline_own_line.txt")
  testthat::skip_if_not(file.exists(f), "data/checks/ is not in the installed package")
  want <- c("08KH006" = 702643531, "08MH141" = 701621626, "08NM050" = 707355445)
  expect_identical(l$tkg_own_line(f), want)
  bad <- withr::local_tempfile(lines = sub("^ 08MH141 (701621626)", " 08MH999 \\1", readLines(f)))
  expect_error(l$tkg_own_line(bad), "08MH999")
})

test_that("a network is refused when its key, its code or its content is not what the report names", {
  l <- local_tkg_network()
  root <- withr::local_tempdir()
  code <- withr::local_tempfile(lines = "one")
  recipe <- list(code = l$tkg_md5_files(code), frame = "abc", tree = "def", lines = "123", placement = "456",
                 ssnbler = "x", ssn2 = "y")
  net <- list(recipe = recipe, stations = data.frame(station_number = "a", afv = 0.123456789012),
              total = matrix(0, 1, 1), connected = matrix(FALSE, 1, 1))
  key <- l$tkg_network_key(recipe)
  expect_match(key, "^[0-9a-f]{10}$")
  expect_false(identical(key, l$tkg_network_key(utils::modifyList(recipe, list(tree = "deg")))))
  dir <- file.path(root, "temp_kriging", paste0("network_", key))
  dir.create(file.path(dir, "stations.ssn", "distance", "obs"), recursive = TRUE)
  writeLines("d", file.path(dir, "stations.ssn", "distance", "obs", "dist.net1.RData"))
  net$files <- l$tkg_ssn_files(file.path(dir, "stations.ssn"))
  net$key <- key
  saveRDS(net, file.path(dir, "network.rds"))
  report <- withr::local_tempfile(lines = c("title", paste("network:", key), paste("content:", l$tkg_content(net))))
  got <- l$tkg_network_read(root, report, code)
  expect_identical(got$stations, net$stations)
  expect_identical(got$ssn, file.path(dir, "stations.ssn"))
  # the code moved
  writeLines("two", code)
  expect_error(l$tkg_network_read(root, report, code), "changed since")
  writeLines("one", code)
  # the content moved
  moved <- net
  moved$stations$afv <- 0.2
  saveRDS(moved, file.path(dir, "network.rds"))
  expect_error(l$tkg_network_read(root, report, code), "no longer holds")
  # a recipe that is not the key's
  moved <- net
  moved$recipe$tree <- "other"
  saveRDS(moved, file.path(dir, "network.rds"))
  expect_error(l$tkg_network_read(root, report, code), "no longer holds")
  # a distance matrix that moved
  saveRDS(net, file.path(dir, "network.rds"))
  writeLines("e", file.path(dir, "stations.ssn", "distance", "obs", "dist.net1.RData"))
  expect_error(l$tkg_network_read(root, report, code), "distance matrices")
  unlink(dir, recursive = TRUE)
  expect_error(l$tkg_network_read(root, report, code), "not here")
})
