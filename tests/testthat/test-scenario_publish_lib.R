# scripts/scenario_publish_lib.R (#398, #406): the Fraser's scenario flows as a published tree. scripts/
# is not shipped, so these run under devtools::test() only.
sp_root <- function() {
  root <- testthat::test_path("..", "..")
  testthat::skip_if_not(dir.exists(file.path(root, "scripts")), "scripts/ is not in the installed package")
  normalizePath(root)
}
sp_env <- function(root = sp_root()) {
  testthat::skip_if_not_installed("ncdf4")
  e <- new.env()
  withr::with_dir(root, sys.source("scripts/scenario_publish_lib.R", envir = e))
  e
}
sp_lines <- function(root = sp_root()) {
  readLines(file.path(root, "data", "checks", "scenario_output_20260717.txt"))
}

test_that("the tracked scenario report is read whole, and a line missing or changed is refused", {
  e <- sp_env()
  lines <- sp_lines()
  r <- e$sp_report(lines)
  expect_identical(c(r$n_poly, r$n_irr, r$n_seg, r$version), c(644710L, 676496L, 1012101L, 1L))
  expect_identical(nrow(r$runs), 48L)
  expect_identical(unique(r$runs$value), 1011999)
  expect_identical(unique(r$runs$off), 12248)
  expect_identical(anyDuplicated(r$runs$md5), 0L)
  at <- grep("^CanESM2_rcp85_r1i1p1 +2041-2070 +60 ", lines)
  expect_length(at, 1L)
  expect_identical(r$runs$md5[r$runs$run == "CanESM2_rcp85_r1i1p1" & r$runs$period == "2041-2070"],
                   sub("^.* ", "", lines[at]))
  expect_error(e$sp_report(lines[-at]), "each run and period once")
  expect_error(e$sp_report(append(lines, lines[at], at)), "each run and period once")
  expect_error(e$sp_report(lines[!startsWith(lines, "accumulation code:")]), "has 0 lines like")
})

test_that("the code, the polygons and the kept files are held to the report", {
  root <- sp_root()
  e <- sp_env(root)
  r <- e$sp_report(sp_lines(root))
  # the code as it stands is the code that made the kept accumulations
  expect_silent(withr::with_dir(root, e$sp_hold_code(r)))
  expect_error(e$sp_hold_code(r, code_md5 = strrep("0", 32)), "accumulation code is md5 0000")
  expect_error(e$sp_hold_code(r, code_md5 = r$code_md5, version = 2L), "version 2")

  ws <- data.frame(watershed_feature_id = 1:3, wscode = "100", localcode = c("100", "100.1", "100.2"),
                   area_m2 = c(1, 2, 3), lon = -122, lat = 50)
  irr <- data.frame(watershed_feature_id = 1L, id_up = 2L)
  small <- list(n_poly = 3L, n_irr = 1L, basin_md5 = e$so_basin_md5(ws, irr))
  expect_identical(e$sp_hold_basin(small, ws, irr), small$basin_md5)
  expect_error(e$sp_hold_basin(small, transform(ws, area_m2 = c(1, 2, 4)), irr), "not the scenario report's")
  expect_error(e$sp_hold_basin(small, ws, irr[0, ]), "not the scenario report's")

  d <- withr::local_tempdir()
  expect_error(e$sp_kept(r, d), "48 accumulations are not under")
  r$runs <- r$runs[1, ]
  key <- e$so_key(r$runs$run, r$runs$period, r$runs$md5, r$basin_md5, r$code_md5)
  f <- file.path(d, sprintf("%s_%s_%s.rds", r$runs$run, r$runs$period, substr(key, 1, 12)))
  saveRDS(list(key = key, d = data.frame(watershed_feature_id = 1:3)), f)
  k <- e$sp_kept(r, d)
  expect_identical(k$file, f)
  expect_identical(e$sp_read(k$file, k$key, 1:3)$watershed_feature_id, 1:3)
  expect_error(e$sp_read(k$file, k$key, 3:1), "does not hold the Fraser's polygons")
  saveRDS(list(key = "other", d = data.frame(watershed_feature_id = 1:3)), f)
  expect_error(e$sp_read(k$file, k$key, 1:3), "made from other inputs")
})

test_that("the edge is the segments whose basin and outlet disagree, each way", {
  e <- sp_env()
  seg <- data.frame(linear_feature_id = 1:6, watershed_feature_id = c(11L, 12L, 13L, 14L, 15L, NA))
  # 1 and 2 are in the basin; the domain is by the sub-basin's number
  w <- data.frame(linear_feature_id = c(6L, 4L, 3L, 2L, 1L), subid = c(1e6, 3e6, 7e6, 5e6, 2e6))
  expect_identical(e$domain_of(w$subid), c("Fraser", "Fraser", "Coast", "Columbia", "Fraser"))
  x <- e$sp_edge(seg, c(11L, 12L), w)
  expect_identical(x$linear_feature_id, c(2L, 4L, 6L))
  expect_identical(x$in_basin, c(TRUE, FALSE, FALSE))
  expect_identical(x$domain, c("Columbia", "Fraser", "Fraser"))
  expect_error(e$sp_edge(seg, 11L, rbind(w, w[1, ])), "two routed outlets")
  expect_error(e$sp_edge(seg[-1, ], 11L, w), "not in the stream network")
})

test_that("the build and the readers name one tree", {
  e <- sp_env()
  expect_identical(e$sp_id, wet_scenario_id)
  expect_true(wet_catalog_same(e$sp_url, wet_scenario_catalog_url))
  expect_identical(e$sp_ensemble, wet_scenario_forcing)
  expect_identical(names(e$so_periods), wet_scenario_periods)
  expect_identical(e$so_rcps, wet_scenario_names)
  expect_identical(e$sp_source, wet_segment_sources(e$sp_dataset)$source)
})

# ---- the tree, on helper-segment-flow.R's made-up basin in two watershed groups ----------------------
skip_no_schema <- function() {
  testthat::skip_if_not_installed("arrow")
  testthat::skip_if_not_installed("duckdb")
  testthat::skip_if_not_installed("crate")
  f <- system.file("extdata", "schemas", "nge", "discharge_scenario", "fwa", "v1", "segment_monthly.yaml",
                   package = "crate")
  testthat::skip_if_not(nzchar(f), "this crate has no scenario schema")
}
sp_build_env <- function() {
  e <- sp_env()
  sys.source(file.path(sp_root(), "scripts", "segment_flow_check_lib.R"), envir = e)
  e
}
# segment 16 in a group of its own; 15 is off its line; 18 is on a polygon with no value
sp_made_seg <- function() {
  s <- rbind(sf_segments()[1:6, ], transform(sf_segments()[1, ], linear_feature_id = 18L, watershed_feature_id = 94L))
  s$watershed_group_code[s$linear_feature_id == 16L] <- "BONP"
  s$case <- s$linear_feature_id %in% c(12L, 16L)
  s
}
sp_made_apart <- function() {
  a <- rbind(sf_apart()[1:6, ], transform(sf_apart()[1, ], linear_feature_id = 18L, watershed_feature_id = 94L))
  a$watershed_group_code[a$linear_feature_id == 16L] <- "BONP"
  a
}
sp_made_polygons <- function() {
  rbind(sf_polygons(), data.frame(watershed_feature_id = 94L, wscode = "100.1", upstream_area_m2 = 5e6))
}
# one accumulation, its depths moved by the model and the period
sp_made_acc <- function(e, model, period) {
  p <- sp_made_polygons()
  m <- outer(c(1, 1.7, 0.6, NA), 1:12, function(a, b) a * (20 + 11 * sin(b + model) + 3 * period * cos(b * model)))
  d <- data.frame(watershed_feature_id = p$watershed_feature_id, m, coverage = c(1, 0.97, 1, 0),
                  upstream_area_m2 = p$upstream_area_m2)
  stats::setNames(d, c("watershed_feature_id", e$so_months, "coverage", "upstream_area_m2"))
}
sp_made_tree <- function(e, dir) {
  acc <- lapply(1:6, function(m) stats::setNames(lapply(1:4, function(p) sp_made_acc(e, m, p)), names(e$so_periods)))
  seg <- e$sp_segments(sp_made_seg(), acc[[1]][[1]])
  values <- lapply(acc, lapply, e$so_segment, seg)
  ens <- lapply(stats::setNames(nm = names(e$so_periods)), function(p) e$sp_ensemble_values(lapply(values, `[[`, p)))
  files <- file.path(dir, c(sprintf("model%d.parquet", 1:6), "ensemble.parquet"))
  for (i in 1:6) e$sp_part_write(values[[i]], seg, files[i], FALSE)
  e$sp_part_write(ens, seg, files[7], TRUE)
  rule <- e$sfc_rule(sp_made_apart(), sp_made_polygons())
  list(acc = acc, seg = seg, values = values, ens = ens, files = files, rule = rule,
       expected = e$sp_expected(rule, acc[[1]][[1]]))
}
faults <- function(x) x$check[x$differing > 0]

test_that("the segments published are on their polygon's line with a value, in the parts' order", {
  e <- sp_build_env()
  s <- e$sp_segments(sp_made_seg(), sp_made_acc(e, 1, 1))
  expect_identical(s$linear_feature_id, c(16L, 11L, 12L, 13L, 14L))   # BONP before SALR; not 15, not 18
  x <- e$sp_expected(e$sfc_rule(sp_made_apart(), sp_made_polygons()), sp_made_acc(e, 1, 1))
  expect_identical(x$linear_feature_id, s$linear_feature_id)
})

test_that("a part's rows are its segments, periods and months in order, and pass every check", {
  skip_no_schema()
  e <- sp_build_env()
  b <- sp_made_tree(e, withr::local_tempdir())
  x <- as.data.frame(arrow::read_parquet(b$files[2]))
  expect_identical(names(x), e$sp_cols)
  expect_identical(nrow(x), 5L * 4L * 13L)
  expect_identical(x$month, rep(0:12, 20))
  expect_identical(x$period[1:52], rep(names(e$so_periods), each = 13))
  expect_identical(unique(x$linear_feature_id), b$seg$linear_feature_id)
  # one value by hand: segment 12, the third period, June, in the case so over the tree's area
  k <- x$linear_feature_id == 12L & x$period == "2041-2070" & x$month == 6L
  mm <- b$acc[[2]][[3]]$m06[1]
  expect_equal(x$runoff_mm[k], mm)
  expect_equal(x$q_m3s[k], mm / 1000 * 41.93e6 / (30 * 86400))
  expect_identical(x$area_source[k], "mainflow_tree")
  expect_identical(unique(x$coverage[x$linear_feature_id == 13L]), 0.97)
  for (i in 1:6) {
    r <- e$sp_check_part(b$files[i], b$expected, b$rule, b$acc[[i]], FALSE)
    expect_identical(faults(r), character())
    expect_true(all(r$compared > 0))
  }
  r <- e$sp_check_part(b$files[7], b$expected, b$rule, NULL, TRUE)
  expect_identical(faults(r), character())
  # the same frames write the same bytes
  again <- withr::local_tempfile(fileext = ".parquet")
  e$sp_part_write(b$values[[2]], b$seg, again, FALSE)
  expect_identical(unname(tools::md5sum(again)), unname(tools::md5sum(b$files[2])))
})

test_that("the ensemble is each month's own median of the six, and the check restates it", {
  skip_no_schema()
  e <- sp_build_env()
  b <- sp_made_tree(e, withr::local_tempdir())
  v <- vapply(b$values, function(x) x[["2070-2099"]]$q_m3s[3, 8], 0)
  expect_identical(b$ens[["2070-2099"]]$q_m3s[3, 8], sum(sort(v)[3:4]) / 2)
  check <- function() e$sp_check_ensemble(b$files[7], b$files[1:6], c("BONP", "SALR"), 1L)
  ok <- check()
  expect_identical(faults(ok), character())
  expect_identical(ok$compared, c(260, 260))
  # one value a last digit off, and a segment's coverage
  bad <- b$ens
  bad[[2]]$q_m3s[2, 5] <- bad[[2]]$q_m3s[2, 5] * (1 + 2^-52)
  bad[[4]]$coverage[1] <- 0.5
  e$sp_part_write(bad, b$seg, b$files[7], TRUE)
  expect_identical(check()$differing, c(1, 13))
  # models that differ in more than their flow have no ensemble
  x <- lapply(b$values, `[[`, 1)
  x[[4]]$coverage[2] <- 0.1
  expect_error(e$sp_ensemble_values(x), "differ in a segment, its coverage or its area")
})

test_that("each plant is seen by the check that names it", {
  skip_no_schema()
  e <- sp_build_env()
  b <- sp_made_tree(e, withr::local_tempdir())
  seen <- function(plant) {
    e$sp_part_write(b$values[[1]], b$seg, b$files[1], FALSE, plant)
    faults(e$sp_check_part(b$files[1], b$expected, b$rule, b$acc[[1]], FALSE))
  }
  each <- "each segment's 13 rows a period, and no other"
  expect_true(each %in% seen("segment"))
  expect_identical(seen("value"), "depth = flow over the rule's area")   # under the volumes' 1e-9 of the year
  expect_true("a month's depth, the accumulation's" %in% seen("period"))
  expect_identical(seen("default"), "not the default, on any row")
  expect_identical(seen("group"), "the segment's watershed group")
  expect_error(e$sp_plant(data.frame(linear_feature_id = 1, period = "a"), "other"), "no plant called")
  expect_identical(faults(e$sp_check_part(b$files[2], b$expected, b$rule, b$acc[[2]], FALSE)), character())
  # a part of another run, and a group missing
  expect_true("a month's depth, the accumulation's" %in%
                faults(e$sp_check_part(b$files[2], b$expected, b$rule, b$acc[[3]], FALSE)))
  more <- rbind(b$expected, transform(b$expected[5, ], watershed_group_code = "ZZZZ", linear_feature_id = 99L))
  expect_true("row groups, each one watershed group's" %in% faults(e$sp_check_part(b$files[2], more, b$rule, b$acc[[2]], FALSE)))
})

test_that("rows the schema would change are refused", {
  skip_no_schema()
  e <- sp_build_env()
  b <- sp_made_tree(e, withr::local_tempdir())
  x <- e$sp_rows(b$values[[1]], b$seg, 1:2, FALSE)
  expect_silent(e$sp_conform(x))
  expect_error(e$sp_conform(transform(x, month = as.numeric(month))), "fix the frame")
  expect_error(e$sp_conform(transform(x, q_m3s = NA_real_)), "fix the frame")
  expect_error(e$sp_conform(x[9:1]), "fix the frame")
})

test_that("checks add up by name and print a verdict", {
  e <- sp_build_env()
  a <- data.frame(check = c("x", "y"), compared = c(10, 5), differing = c(0, 1), largest = c(0, 2e-13))
  r <- e$sp_add_checks(list(a, transform(a, differing = 0, largest = 1e-14)))
  expect_identical(r$compared, c(20, 10))
  expect_identical(e$sp_check_line(r), c("x: compared 20, differing 0, largest difference 1.0e-14 -> pass",
                                         "y: compared 10, differing 1, largest difference 2.0e-13 -> FAIL"))
  # nothing compared is no pass
  expect_match(e$sp_check_line(transform(a[1, ], compared = 0)), "FAIL$")
})

test_that("the report's gauge lines are read whole and made again as printed", {
  e <- sp_env()
  lines <- sp_lines()
  g <- e$sp_gauge_rows(lines)
  expect_identical(nrow(g), 73L * 6L)
  one <- g[g$station_number == "08JA015" & g$rcp == "rcp45" & g$period == "2011-2040", ]
  expect_identical(unlist(one[4:8], use.names = FALSE), c("3.117", "+0.059", "+1.9", "-2.4", "+7.4"))
  # six models whose change is known: flows 1 to 6, up by 10 to 60 %
  models <- names(e$so_cmip5)
  q <- rbind(data.frame(forcing = models, period = "1981-2010", q_m3s = 1:6),
             data.frame(forcing = models, period = "2041-2070", q_m3s = 1:6 * (1 + 1:6 / 10)),
             data.frame(forcing = "ensemble", period = "1981-2010", q_m3s = 3.5))
  q <- cbind(station_number = "08AA001", rcp = "rcp85", q)
  got <- e$sp_gauge_made(q, data.frame(station_number = "08AA001", rcp = "rcp85", period = "2041-2070"))
  expect_identical(unlist(got[4:8], use.names = FALSE), c("3.500", "+1.250", "+35.0", "+10.0", "+60.0"))
})

test_that("the gauge bundle is the one named by its md5, now or in the history", {
  e <- sp_env()
  d <- withr::local_tempdir()
  git <- function(...) system2("git", c("-C", shQuote(d), "-c", "user.name=t", "-c", "user.email=t@t", ...),
                               stdout = FALSE, stderr = FALSE)
  git("init", "-q")
  f <- file.path(d, "b.rds")
  md5 <- function() unname(tools::md5sum(f))
  saveRDS(1:3, f)
  first <- md5()
  git("add", "b.rds")
  git("commit", "-q", "--no-verify", "-m", "one")
  expect_identical(e$sp_bundle(first, "b.rds", d), f)
  saveRDS(4:9, f)
  git("add", "b.rds")
  git("commit", "-q", "--no-verify", "-m", "two")
  expect_identical(readRDS(e$sp_bundle(first, "b.rds", d)), 1:3)
  expect_error(e$sp_bundle(strrep("0", 32), "b.rds", d), "no committed b.rds")
})

test_that("the upload guard's file list is what the build runs and reads", {
  e <- sp_env()
  # every script it sources and they source, and every object of the package any of them names
  scripts <- character()
  todo <- "scripts/scenario_publish.R"
  named <- character()
  while (length(todo)) {
    scripts <- c(scripts, todo[1])
    ex <- parse(file.path(sp_root(), todo[1]), keep.source = TRUE)
    pd <- utils::getParseData(ex)
    named <- c(named, pd$text[pd$token %in% c("SYMBOL", "SYMBOL_FUNCTION_CALL")])
    todo <- setdiff(c(todo[-1], walk_scripts(ex)), scripts)
  }
  file_of <- walk_wet_files(sp_root())
  got <- c(scripts, unique(file.path("R", file_of[walk_wet(intersect(named, names(file_of)), file_of)])))
  # its declaration and the reports it holds its inputs to, whose names it makes
  read <- c("inst/receipt/discharge_scenario_fwa_v1.yaml",
            sprintf("data/checks/%s_%s.txt", c("scenario_output", "scenario_basis", "segment_output"), e$sp_release))
  expect_true(all(file.exists(file.path(sp_root(), read))))
  expect_setequal(e$sp_code_files, c(got, read))
})

test_that("a watershed group past the writer's cap takes several row groups, and each is checked", {
  skip_no_schema()
  e <- sp_build_env()
  b <- sp_made_tree(e, withr::local_tempdir())
  f <- withr::local_tempfile(fileext = ".parquet")
  # 52 rows a segment, so no group of two segments fits one
  e$sp_part_write(b$values[[1]], b$seg, f, FALSE, cap = 60L)
  r <- arrow::ParquetFileReader$create(f)
  expect_gt(r$num_row_groups, length(unique(b$expected$watershed_group_code)))
  for (i in seq_len(r$num_row_groups)) {
    expect_length(unique(as.data.frame(r$ReadRowGroup(i - 1L))$watershed_group_code), 1L)
  }
  x <- e$sp_check_part(f, b$expected, b$rule, b$acc[[1]], FALSE, cap = 60L)
  expect_true(all(x$differing == 0))
  expect_identical(x$compared[-1], e$sp_check_part(b$files[1], b$expected, b$rule, b$acc[[1]], FALSE)$compared[-1])
  # read as if each group fitted one, the rows are not where the check looks
  x <- e$sp_check_part(f, b$expected, b$rule, b$acc[[1]], FALSE)
  expect_true("row groups, each one watershed group's" %in% x$check[x$differing > 0])
})
