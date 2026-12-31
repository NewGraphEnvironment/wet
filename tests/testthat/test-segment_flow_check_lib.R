# scripts/segment_flow_check_lib.R (#374): each check passes on a build made by the rule and turns red
# on a planted row of each kind, on helper-segment-flow.R's made-up basin.

# every check on one build, named; `rule` may be a wrong one
sf_checks <- function(e, new, old, rule, time = "month") {
  out <- lapply(stats::setNames(names(new), names(new)), function(src) {
    x <- new[[src]]
    c(list(depth = e$sfc_check_depth(x, rule, src, time), mark = e$sfc_check_mark(x, rule, src)),
      if (src == "wet_balance") list(flow = e$sfc_check_flow(x, old$wet_balance, rule, time)),
      if (time == "month") list(pick = e$sfc_check_pick(
        x, e$sfc_routed_default(new$pcic_routed, new$wet_balance, rule, 0.2), src)))
  })
  vapply(unlist(out, recursive = FALSE), `[[`, 0, "differing")
}
red <- function(x) names(x)[x > 0]

test_that("the rule restated finds the case and its ratio", {
  e <- segment_flow_libs()
  r <- e$sfc_rule(sf_apart(), sf_polygons())
  expect_identical(r$linear_feature_id, 11:16)  # 17 has no polygon
  expect_identical(r$case, c(FALSE, TRUE, FALSE, FALSE, FALSE, TRUE))
  expect_identical(r$own, c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE))
  expect_equal(r$ratio, c(1, 41.93 / 117.31, 1, 1, 1, 7.07 / 9.13))
  expect_error(e$sfc_at(r, 17L), "no polygon")
  r$ratio[2] <- NA
  expect_error(e$sfc_at(r, 12L), "no area")
})

test_that("a build made by the rule passes every check, by month and by day", {
  e <- segment_flow_libs()
  rule <- e$sfc_rule(sf_apart(), sf_polygons())
  for (time in c("month", "doy")) {
    old <- sf_monthly(time)
    expect_identical(red(sf_checks(e, sf_build(e, old), old, rule, time)), character())
  }
  new <- sf_build(e, sf_monthly())
  k <- e$sfc_check_flow(new$wet_balance, sf_monthly()$wet_balance, rule)
  expect_identical(k[["compared"]], 6 * 13)
  expect_identical(e$sfc_routed_default(new$pcic_routed, new$wet_balance, rule, 0.2),
                   data.frame(linear_feature_id = 11:16, routed = c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE)))
})

test_that("each planted fault turns the check that names it red", {
  e <- segment_flow_libs()
  rule <- e$sfc_rule(sf_apart(), sf_polygons())
  old <- sf_monthly()
  new <- sf_build(e, old)
  run <- function(src, id, col, f) {
    x <- new
    k <- x[[src]]$linear_feature_id == id & x[[src]]$month == 4L
    if (col == "pick") k <- x[[src]]$linear_feature_id == id
    x[[src]][[col]][k] <- f(x[[src]][[col]][k])
    red(sf_checks(e, x, old, rule))
  }
  other <- function(v) if (v == "polygon") "mainflow_tree" else "polygon"
  # the mark swapped, on a balance row in the case and out of it, and on a routed row in the case
  expect_identical(run("wet_balance", 12L, "area_source", other), "wet_balance.mark")
  expect_identical(run("wet_balance", 11L, "area_source", other), "wet_balance.mark")
  expect_identical(run("pcic_routed", 12L, "area_source", other), "pcic_routed.mark")
  expect_identical(run("pcic_routed", 11L, "area_source", function(v) NA), "pcic_routed.mark")
  # a flow scaled outside the case, by a last digit too, and one left as it was inside it
  expect_setequal(run("wet_balance", 11L, "q_m3s", function(v) v * 0.9), c("wet_balance.flow", "wet_balance.depth"))
  expect_identical(run("wet_balance", 13L, "q_m3s", function(v) v * (1 + 2^-52)), "wet_balance.flow")
  expect_setequal(run("wet_balance", 12L, "q_m3s", function(v) v / (41.93 / 117.31)),
                  c("wet_balance.flow", "wet_balance.depth"))
  # a routed depth put over the tree's area, or given to a segment off its line
  expect_identical(run("pcic_routed", 12L, "runoff_mm", function(v) v * 117.31 / 41.93), "pcic_routed.depth")
  expect_identical(run("pcic_routed", 15L, "runoff_mm", function(v) 1), "pcic_routed.depth")
  # a pick made on the scaled flow: 12's routed flow is under 0.2 of the balance's at the outlet only
  expect_identical(run("wet_balance", 12L, "pick", `!`), "wet_balance.pick")
  expect_identical(run("pcic_routed", 12L, "pick", `!`), "pcic_routed.pick")
  q0 <- function(src) new[[src]]$q_m3s[new[[src]]$linear_feature_id == 12L & new[[src]]$month == 0L]
  expect_gt(q0("pcic_routed"), 0.2 * q0("wet_balance"))
  # a row missing
  x <- new
  x$wet_balance <- x$wet_balance[-20, ]
  expect_true("wet_balance.flow" %in% red(sf_checks(e, x, old, rule)))
  # the class read the other way round
  a <- sf_apart()
  a$code_below <- !a$code_below
  expect_setequal(red(sf_checks(e, new, old, e$sfc_rule(transform(a, tree_ha = 100), sf_polygons()))),
                  c(paste0("wet_balance.", c("depth", "mark", "flow", "pick")), "pcic_routed.pick"))
})

test_that("PCIC's gridded runs are held to the balance's rule, and no other source is (#398)", {
  e <- segment_flow_libs()
  expect_identical(e$sfc_scaled, c("wet_balance", "pcic_gridded"))
  rule <- e$sfc_rule(sf_apart(), sf_polygons())
  x <- sf_build(e, sf_monthly())$wet_balance
  differing <- function(src) c(e$sfc_check_depth(x, rule, src)[["differing"]], e$sfc_check_mark(x, rule, src)[["differing"]])
  expect_identical(differing("pcic_gridded"), c(0, 0))
  # the balance's rows read as routed PCIC's: segments 12 and 16 are in the case, 15 is off its line
  expect_identical(differing("pcic_routed"), c(39, 26))
})

test_that("two builds are compared row by row, each planted difference counted once", {
  skip_if_not_installed("duckdb")
  e <- segment_flow_libs()
  duck <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
  rule <- e$sfc_rule(sf_apart(), sf_polygons())
  duckdb::duckdb_register(duck, "rule", rule)
  for (time in c("month", "doy")) {
    old <- sf_monthly(time)
    new <- sf_build(e, old)
    n_t <- if (time == "month") 13 else 365
    cmp <- function(src, f = identity, g = identity) {
      duckdb::duckdb_register(duck, "o", g(old[[src]]))
      duckdb::duckdb_register(duck, "n", f(new[[src]]))
      on.exit(for (v in c("o", "n")) duckdb::duckdb_unregister(duck, v))
      e$sfc_compare(duck, "o", "n", "rule", src, time)
    }
    ok <- cmp("wet_balance")
    expect_identical(unlist(ok[e$sfc_faults], use.names = FALSE), numeric(4))
    expect_identical(c(ok$rows, ok$scaled, ok$moved), c(6, 2, 2) * n_t)
    ok <- cmp("pcic_routed")
    expect_identical(unlist(ok[c(e$sfc_faults, "scaled", "moved")], use.names = FALSE), numeric(6))
    expect_identical(ok$rows, 5 * n_t)
    at <- function(id, col, v) {
      function(x) {
        i <- which(x$linear_feature_id == id)[2]
        x[[col]][i] <- if (is.function(v)) v(x[[col]][i]) else v
        x
      }
    }
    bad <- function(src, f) {
      z <- cmp(src, f)
      stats::setNames(unlist(z[e$sfc_faults]), e$sfc_faults)[unlist(z[e$sfc_faults]) > 0]
    }
    expect_identical(bad("wet_balance", at(11L, "q_m3s", function(v) v * (1 + 2^-52))), c(flow = 1))
    expect_identical(bad("wet_balance", at(12L, "q_m3s", function(v) v * 1.1)), c(flow = 1))
    expect_identical(bad("wet_balance", at(12L, "q_m3s", NA_real_)), c(flow = 1))
    expect_identical(bad("pcic_routed", at(12L, "q_m3s", function(v) v * 0.9)), c(flow = 1))
    expect_identical(bad("pcic_routed", at(12L, "runoff_mm", function(v) v * 2)), c(other = 1))
    expect_identical(bad("pcic_routed", at(11L, "coverage", 1)), c(other = 1))
    expect_identical(bad("wet_balance", at(12L, "pick", FALSE)), c(other = 1))
    expect_identical(bad("wet_balance", at(16L, "area_source", "polygon")), c(mark = 1))
    expect_identical(bad("pcic_routed", at(12L, "area_source", "mainflow_tree")), c(mark = 1))
    expect_identical(bad("wet_balance", at(13L, "area_source", NA_character_)), c(mark = 1))
    expect_identical(bad("wet_balance", function(x) x[-3, ]), c(one_side = 1))
    expect_identical(cmp("wet_balance", g = function(x) x[-3, ])$one_side, 1)
  }
})
