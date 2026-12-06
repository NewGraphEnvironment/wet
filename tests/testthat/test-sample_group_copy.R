# scripts/segment_group.R keeps a copy of scripts/wb_province.R's sample_group() (the province
# run's key hashes that script, so it is not edited to share it). Since the zone shares were
# blended (#263) the two must still sample alike; this holds the copy equal by parse(). scripts/
# is not in the installed package, so it runs from the source tree only.
sample_group_def <- function(file) {
  exprs <- parse(file, keep.source = FALSE)
  hit <- Filter(function(e) {
    is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name("sample_group"))
  }, as.list(exprs))
  testthat::expect_length(hit, 1)
  hit[[1]][[3]]
}

test_that("segment_group.R's sample_group() is wb_province.R's, as parsed", {
  scripts <- testthat::test_path("..", "..", "scripts")
  skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  prov <- sample_group_def(file.path(scripts, "wb_province.R"))
  copy <- sample_group_def(file.path(scripts, "segment_group.R"))
  expect_identical(deparse(copy), deparse(prov))
  # the copy reads the blended shares, not the indicator
  expect_true(any(grepl("wet_zone_soft", deparse(prov), fixed = TRUE)))
})
