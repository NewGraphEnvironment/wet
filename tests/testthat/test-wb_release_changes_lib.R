# scripts/wb_release_changes_lib.R (#393) on toy tables. scripts/ is not shipped to R CMD check.

wrc <- function() {
  p <- testthat::test_path("..", "..", "scripts", "wb_release_changes_lib.R")
  testthat::skip_if_not(file.exists(p), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(p, envir = e)
  e
}

test_that("annual changes are paired by watershed, whatever the row order", {
  e <- wrc()
  old <- data.frame(watershed_feature_id = 1:6, runoff_mm = c(100, 200, 400, NA, 50, 0))
  new <- data.frame(watershed_feature_id = 6:1, runoff_mm = c(3, NA, 20, 440, 200, 98))
  x <- e$wrc_annual(old, new)
  expect_identical(x[c("old", "new", "both", "lost", "gained", "changed", "zero")],
                   list(old = 5L, new = 5L, both = 4L, lost = 1L, gained = 1L, changed = 3L, zero = 1L))
  expect_equal(x$d, c(-2, 0, 40, 3))
  expect_equal(x$rel, c(-2, 0, 10))
  # the published parts leave a watershed with no value out: the same answer
  expect_identical(e$wrc_annual(old[-4, ], new), x)
  expect_identical(e$wrc_annual(old, new[-2, ]), x)
  l <- e$wrc_annual_lines(x)
  expect_match(l[1], "published 5, new 5; in both 4, of which changed 3 (75.0 %); lost 1, gained 1", fixed = TRUE)
  # past 10 % is above it, not at it
  expect_match(l[4], "past 1 %: 2 (66.67 %); past 5 %: 1 (33.33 %); past 10 %: 0 (0.00 %)", fixed = TRUE)
  expect_match(l[4], "of the 3 published above 0; 1 are 0", fixed = TRUE)
  expect_error(e$wrc_annual(old[c(1:6, 1), ], new), "twice")
  expect_error(e$wrc_annual_lines(e$wrc_annual(old[4, ], new[3, ])), "no watershed")
})

test_that("the major rivers are read from an output report as the script writes it", {
  e <- wrc()
  row <- sprintf("%-8s %-36s %9.0f %9.1f %9.1f %6.2f %6.2f", c("07FD002", "08MF005"),
                 c("PEACE RIVER NEAR TAYLOR", "FRASER RIVER AT HOPE"), c(100760, 216660), c(1461.5, 2656.4),
                 c(1374.7, 2671.8), c(0.94, 1.01), 1)
  r <- e$wrc_rivers(c("# title", "station  name", row, "", "PCIC VIC-GL through wet at 08MF005: 2477 m3/s"))
  expect_identical(r, c("07FD002" = "0.94", "08MF005" = "1.01"))
  l <- e$wrc_river_lines(r, c("08MF005" = "1.02", "08NE049" = "1.04"))
  expect_identical(gsub(" +", " ", trimws(l[-1])), c("07FD002 0.94 -", "08MF005 1.01 1.02", "08NE049 - 1.04"))
  expect_error(e$wrc_rivers("no rows"), "no major river")
  # the tracked reports parse
  f <- testthat::test_path("..", "..", "data", "checks", "wb_output_20260717.txt")
  skip_if_not(file.exists(f))
  expect_length(e$wrc_rivers(readLines(f)), 7L)
})

test_that("a moved default is counted by group and way, and one in a single table is not moved", {
  e <- wrc()
  wb <- "wet_balance"
  rt <- "pcic_routed"
  old <- data.frame(linear_feature_id = 1:6, watershed_group_code = rep(c("BULK", "ATNA", "ZYMO"), each = 2),
                    source = c(wb, rt, rt, rt, wb, wb))
  new <- data.frame(linear_feature_id = c(7, 5:1), source = c(wb, wb, wb, rt, wb, rt))
  x <- e$wrc_picks(old, new)
  expect_identical(x$by_group, data.frame(group = c("ATNA", "BULK"), to_balance = c(1L, 1L), to_routed = c(0L, 1L)))
  expect_identical(c(x$old, x$new, x$only_old, x$only_new), c(6L, 6L, 1L, 1L))
  expect_match(e$wrc_pick_lines(x)[2], "moved: 3 (to the balance 2, to routed PCIC 1), in 2 watershed groups",
               fixed = TRUE)
  same <- e$wrc_picks(old, old)
  expect_identical(nrow(same$by_group), 0L)
  expect_length(e$wrc_pick_lines(same), 2L)
  expect_error(e$wrc_picks(rbind(old, old[1, ]), new), "two default sources")
  bad <- old
  bad$watershed_group_code[1] <- NA
  expect_error(e$wrc_picks(bad, new), "no watershed group")
  bad <- new
  bad$source[1] <- "vic"
  expect_error(e$wrc_picks(old, bad), "not one of the two")
})

test_that("a copy that is not the live build, or whose output report is another run's, is refused", {
  e <- wrc()
  live <- strrep("1a", 16)
  pub <- c("title", paste0("parts identical: 2 of 2; live parts md5 ", live))
  out <- c("# output", "", "province run: 042b51cc4a; annual AET: cfu; adjustment applied")
  expect_true(e$wrc_published(live, "042b51cc4a", pub, out))
  expect_error(e$wrc_published(strrep("72", 16), "042b51cc4a", pub, out), "not the live build's")
  expect_error(e$wrc_published(live, "768876badf", pub, out), "not 768876badf")
  expect_error(e$wrc_published(live, "042b51cc4a", pub[1], out), "0 live builds")
  expect_error(e$wrc_published(live, "042b51cc4a", pub, out[1:2]), "output report is of province run")
})

test_that("the tracked publish and output reports name one live build and one run", {
  e <- wrc()
  skip_if_not(file.exists(test_path("../../data/checks/discharge_publish_20260717.txt")))
  pub <- readLines(test_path("../../data/checks/discharge_publish_20260717.txt"))
  out <- readLines(test_path("../../data/checks/wb_output_20260717.txt"))
  live <- sub(".*live parts md5 ([0-9a-f]{32}).*", "\\1", grep("live parts md5", pub, value = TRUE))
  expect_true(e$wrc_published(live, "042b51cc4a", pub, out))
  # the published fit, and the run before blending, which has the same scoring code
  code <- "df3280b5c3ff52385f631bc09d3eaadd"
  expect_true(e$wrc_published_fit(pub, "042b51cc4a", code))
  expect_error(e$wrc_published_fit(pub, "768876badf", code), "768876badf with scoring code .* is not the published")
  expect_error(e$wrc_published_fit(pub, "042b51cc4a", strrep("0", 32)), "is not the published")
  expect_error(e$wrc_published_fit(pub[1:5], "042b51cc4a", code), "names 0 fits")
})

test_that("a segment table half written, or not the one its report describes, is refused", {
  e <- wrc()
  d <- withr::local_tempdir()
  code <- strrep("a", 32)
  sr <- c("# title", "", paste0("wet commit abc12345; fit 20261019, province run 47d09f, scoring code ", code),
          "picked routed: 3 (60.0 % of segments with a value); picked balance: 2, 1 of them under the cut")
  files <- function(dir, basins, time) {
    dir.create(file.path(d, dir), showWarnings = FALSE)
    f <- file.path(d, dir, paste0(basins, ".parquet"))
    file.create(f)
    Sys.setFileTime(f, time)
    f
  }
  t0 <- as.POSIXct("2026-12-31 12:00:00", tz = "UTC")
  out <- files("output", c("100", "950", "999"), t0)
  seg <- files("segment", c("100", "950"), t0 + 60)
  held <- function(report = sr, time = t0 + 120, run = "47d09f", md5 = code, output = out, segment = seg,
                   codes = c("100", "950", "999")) {
    e$wrc_new_tables(report, time, run, md5, output, segment, codes)
  }
  expect_identical(held(), "abc12345")
  expect_error(held(run = "042b51"), "another run or scoring code")
  expect_error(held(md5 = strrep("b", 32)), "another run or scoring code")
  expect_error(held(report = sr[-3]), "names 0 builds")
  expect_error(held(output = out[-1]), "does not hold the province run's drainages")
  expect_error(held(codes = character()), "does not hold the province run's drainages")
  expect_error(held(segment = character()), "holds no drainage")
  expect_error(held(codes = c("950", "999"), output = out[-1]), "one the province run lacks")
  # files written after the report: a later run cut off before its own
  expect_error(held(time = t0 + 30), "postdates its report")
  expect_error(held(output = files("output", c("100", "950", "999"), t0 + 90)), "predates the balance output")

  src <- c("pcic_routed", "pcic_routed", "pcic_routed", "wet_balance", "wet_balance")
  expect_true(e$wrc_new_picks(sr, src))
  # a drainage's file missing, a source swapped, a row of neither source
  expect_error(e$wrc_new_picks(sr, src[-(1:2)]), "1 and 2 against 3 and 2", fixed = TRUE)
  expect_error(e$wrc_new_picks(sr, rev(src)[c(1, 2, 2, 4, 5)]), "are not its report's")
  expect_error(e$wrc_new_picks(sr, c(src, "other")), "are not its report's")
  expect_error(e$wrc_new_picks(sr[-4], src), "0 times, not once")
})

test_that("the tracked segment report is read as the script writes it", {
  e <- wrc()
  f <- test_path("../../data/checks/segment_output_20260717.txt")
  skip_if_not(file.exists(f))
  sr <- readLines(f)
  expect_true(e$wrc_new_picks(sr, rep(c("pcic_routed", "wet_balance"), c(3219925, 1312918))))
  expect_error(e$wrc_new_picks(sr, rep(c("pcic_routed", "wet_balance"), c(3219925, 1312917))), "are not its report's")
})
