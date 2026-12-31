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

test_that("what the report states of an accumulation is counted from it", {
  e <- sp_env()
  m <- matrix(1, 4, 12, dimnames = list(NULL, e$so_months))
  m[4, ] <- NA
  m[2, 3] <- 0
  d <- data.frame(watershed_feature_id = 1:4, m, coverage = c(1, 0.5, 1, 0), upstream_area_m2 = 1:4)
  f <- e$sp_facts(d)
  expect_identical(c(f$value, f$zero, f$part), c(3L, 1L, 1L))
  expect_false(identical(e$sp_facts(transform(d, coverage = c(1, 0.6, 1, 0)))$coverage_md5, f$coverage_md5))
  d$m05[1] <- NA
  expect_error(e$sp_facts(d), "some months and not others")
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
  expect_identical(e$sp_url, wet_scenario_catalog_url)
  expect_identical(e$sp_ensemble, wet_scenario_forcing)
  expect_identical(names(e$so_periods), wet_scenario_periods)
  expect_identical(e$so_rcps, wet_scenario_names)
  expect_identical(e$sp_source, wet_segment_sources(e$sp_dataset)$source)
})
