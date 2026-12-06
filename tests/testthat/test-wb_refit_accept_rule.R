# The same-release refit's acceptance rule (#263, scripts/wb_refit_accept_rule.R). scripts/ is not
# in the installed package, so these run from the source tree only.
local_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "wb_refit_accept_rule.R"), envir = e)
  e
}
# values that print as the candidates' 20 km line
ref <- c(hw = 30.57, nes = 17.80, small = 40.42, small_med = 16.5, step = 6.27)

test_that("the rule holds the owner's answer and the candidates' 20 km line", {
  r <- local_rule()
  expect_equal(r$rf_band_km, 20)
  expect_equal(r$rf_share_tol, 1e-9)
  expect_equal(r$rf_aet, "cfu")
  expect_equal(r$rf_pooled, "none")
  expect_equal(r$rf_reference, c(hw = "30.57", nes = "17.80", small = "40.42", small_med = "+16.5%", step = "6.27"))
  expect_equal(r$rf_reference_arm, "headwater")
  # the line as the report prints it
  line <- grep("^20 km ", readLines(testthat::test_path("..", "..", "data", "checks",
                                                        "wb_zone_candidates_20260717.txt")), value = TRUE)
  expect_length(line, 1)
  f <- strsplit(trimws(line), " +")[[1]]
  expect_equal(unname(r$rf_reference), f[c(3:7)])
  expect_equal(f[9], r$rf_reference_arm)
})

test_that("a refit that prints as the 20 km line, with its decisions held, ships", {
  r <- local_rule()
  r1 <- c(r$rf_r1_run(0, 0, TRUE), r$rf_r1_scores(ref, "headwater"))
  expect_true(all(r1))
  expect_equal(r$rf_verdict(r1, r$rf_r2("cfu", "none")), "ships")
})

test_that("the share tolerance met exactly passes, and just past it fails", {
  r <- local_rule()
  expect_true(all(r$rf_r1_run(1e-9, 1e-9, TRUE)))
  expect_false(r$rf_r1_run(1e-9 * (1 + 1e-6), 0, TRUE)[["shares"]])
  expect_false(r$rf_r1_run(0, 1e-9 * (1 + 1e-6), TRUE)[["sums"]])
  expect_false(r$rf_r1_run(0, 0, FALSE)[["others"]])
  expect_error(r$rf_r1_run(NA_real_, 0, TRUE), "NA or not finite")
  expect_error(r$rf_r1_run(0, Inf, TRUE), "NA or not finite")
  expect_error(r$rf_r1_run(0, 0, NA), "NA or not finite")
})

test_that("each score is compared at its printed precision, one at a time", {
  r <- local_rule()
  # within the printed digit passes: 30.574 prints 30.57
  expect_true(all(r$rf_r1_scores(replace(ref, "hw", 30.574), "headwater")))
  for (k in names(ref)) {
    bumped <- ref
    bumped[[k]] <- bumped[[k]] + if (k == "small_med") 0.1 else 0.01
    s <- r$rf_r1_scores(bumped, "headwater")
    expect_false(s[[k]], info = k)
    expect_true(all(s[setdiff(names(s), k)]), info = k)
  }
  expect_false(r$rf_r1_scores(ref, "margin")[["arm"]])
  expect_false(r$rf_r1_scores(ref, NA_character_)[["arm"]])
  # the median's sign is printed: -16.5 is not +16.5
  expect_false(r$rf_r1_scores(replace(ref, "small_med", -16.5), "headwater")[["small_med"]])
  expect_error(r$rf_r1_scores(ref[-1], "headwater"))
  expect_error(r$rf_r1_scores(replace(ref, "hw", NA), "headwater"))
})

test_that("an R1 failure does not ship, an R2 failure goes to the owner, and neither reads ships", {
  r <- local_rule()
  ok1 <- c(r$rf_r1_run(0, 0, TRUE), r$rf_r1_scores(ref, "headwater"))
  bad1 <- replace(ok1, "step", FALSE)
  for (r2 in list(r$rf_r2(NA_character_, "none"), r$rf_r2("fu", "none"), r$rf_r2("cfu", "uninformative"),
                  r$rf_r2("cfu", "all"), r$rf_r2(NA_character_, "uninformative"))) {
    v <- r$rf_verdict(ok1, r2)
    expect_match(v, "^decision to the owner: R2 fails")
    expect_false(identical(v, "ships"))
  }
  expect_match(r$rf_verdict(bad1, r$rf_r2("cfu", "none")), "^does not ship: R1 fails \\(step\\)")
  # both failing: R1 is reported, and it does not ship
  expect_match(r$rf_verdict(bad1, r$rf_r2("fu", "none")), "^does not ship")
  expect_error(r$rf_verdict(replace(ok1, "hw", NA), r$rf_r2("cfu", "none")))
})

test_that("R3 is the later-release margin, met exactly passing", {
  r <- local_rule()
  expect_true(r$rf_r3(30.5, 31.5))
  expect_false(r$rf_r3(30.5, 31.5 + 1e-9))
  expect_true(r$rf_r3(30.72, 30.57))
})
