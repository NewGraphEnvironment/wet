# scripts/segment_flow_lib.R (#374): the balance's flow on a segment measured further down its river,
# on helper-segment-flow.R's made-up basin.

test_that("a segment in the case takes the balance's flow over the tree's area, and no other number moves", {
  e <- segment_flow_libs()
  old <- sf_monthly()
  new <- sf_build(e, old)
  b <- new$wet_balance
  k <- b$linear_feature_id %in% c(12L, 16L)
  expect_identical(b$area_source, ifelse(k, "mainflow_tree", "polygon"))
  ratio <- ifelse(b$linear_feature_id == 12L, 41.93 / 117.31, 7.07 / 9.13)
  expect_equal(b$q_m3s[k], (old$wet_balance$q_m3s * ratio)[k], tolerance = 1e-14)
  # the same code, coded upstream and off its line: bit for bit
  expect_identical(b$q_m3s[!k], old$wet_balance$q_m3s[!k])
  same <- setdiff(names(old$wet_balance), "q_m3s")
  expect_identical(b[same], old$wet_balance[same])
  # routed rows only gain the mark
  r <- new$pcic_routed
  expect_identical(r[names(old$pcic_routed)], old$pcic_routed)
  expect_true(all(r$area_source == "polygon"))
})

test_that("a matrix of days is scaled row by row", {
  e <- segment_flow_libs()
  q <- matrix(c(1.1, 2.3, 3.7, 4.9, 5.3, 6.1), 3)
  out <- e$sfl_flow(q, c(NA, 0.31, NA))
  expect_identical(out[c(1, 3), ], q[c(1, 3), ])
  expect_identical(out[2, ], q[2, ] * 0.31)
  expect_identical(e$sfl_flow(q, rep(NA_real_, 3)), q)
  expect_error(e$sfl_flow(q, 1), "nrow")
})

test_that("a segment in the case with no area to stand on is refused", {
  e <- segment_flow_libs()
  s <- data.frame(sf_segments()[1:2, ], case = c(FALSE, TRUE))
  expect_identical(is.na(e$sfl_ratio(s, c(5, 5))), c(TRUE, FALSE))
  for (a in list(NA, 0, -1, Inf)) {
    x <- s
    x$area_tree_m2[2] <- a
    expect_error(e$sfl_ratio(x, c(5, 5)), "no area above zero")
    expect_error(e$sfl_ratio(s, c(5, a)), "no area above zero")
  }
  s$area_tree_m2[1] <- NA  # outside the case the tree is not asked
  expect_no_error(e$sfl_ratio(s, c(NA, 5)))
  s$case[1] <- NA
  expect_error(e$sfl_ratio(s, c(5, 5)), "case is missing")
})

test_that("one group's segments and case, read from the database, are the check's own", {
  e <- segment_flow_libs()
  conn <- local_fwapg()
  tree <- "SELECT to_regclass('whse_basemapping.fwa_stream_networks_mainflow_tree')::text"
  skip_if(is.na(DBI::dbGetQuery(conn, tree)[[1]]),
          "no main-flow tree in this database")
  own <- "(s.blue_line_key = s.watershed_key AND s.wscode_ltree = w.wscode_ltree)"
  s <- e$sfl_group_segments(conn, "BULK", own)
  # the upper Bulkley's five segments of #364
  five <- s[match(c(17076630, 17077989, 17078112, 17077858, 17077857), s$linear_feature_id), ]
  expect_true(all(five$case))
  expect_equal(five$area_tree_m2 / 1e6, c(1056.0, 881.7, 881.7, 881.7, 881.7), tolerance = 1e-4)
  # the check's own query and rule find the same case
  a <- DBI::dbGetQuery(conn, e$sfc_sql, params = list("BULK"))
  expect_identical(a$linear_feature_id, s$linear_feature_id)
  w <- DBI::dbGetQuery(conn, "SELECT watershed_feature_id::int AS watershed_feature_id, wscode_ltree::text AS wscode,
                              1::float8 AS upstream_area_m2 FROM whse_basemapping.fwa_watersheds_poly
                              WHERE watershed_group_code = 'BULK'")
  r <- e$sfc_rule(a, w)
  expect_identical(r$linear_feature_id[r$case], s$linear_feature_id[s$case])
})
