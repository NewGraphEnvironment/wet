# air2stream with discharge (#325, scripts/temp_flow_rule.R). scripts/ is not in the installed
# package, so these run from the source tree only.
local_tf_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "temp_flow_rule.R"), envir = e)
  e
}
# a3, a5: the forms without flow; measured, modelled: c(a2s_4, a2s_7, a2s_8) on each
tf_scores <- function(a3, a5, measured, modelled, extra = NULL) {
  out <- data.frame(form = c("a2s_3", "a2s_5", rep(c("a2s_4", "a2s_7", "a2s_8"), 2)),
                    input = c("none", "none", rep(c("measured", "segment_pick"), each = 3)),
                    gsdd_mae = c(a3, a5, measured, modelled))
  rbind(out, extra)
}

test_that("the threshold and the forms are the registered ones", {
  r <- local_tf_rule()
  expect_identical(r$tf_margin, 10)
  expect_identical(r$tf_noflow, c("a2s_3", "a2s_5"))
  expect_identical(r$tf_flow, c("a2s_4", "a2s_7", "a2s_8"))
  expect_identical(r$tf_measured, "measured")
  expect_identical(r$tf_modelled, "segment_pick")
})

test_that("no flow form beats the best form without flow by 10: flow explains nothing", {
  r <- local_tf_rule()
  v <- r$tf_verdict(tf_scores(100, 105, c(91, 95, 92), c(99, 98, 97)))
  expect_false(v$flow_explains)
  expect_false(v$reach_can_use)
  expect_false(any(v$qualifies))
  expect_equal(v$start, "a2s_3")
  expect_equal(v$best_noflow, "a2s_3")
})

test_that("exactly 10 counts, and 9.9 does not", {
  r <- local_tf_rule()
  v <- r$tf_verdict(tf_scores(100, 105, c(90, 95, 95), c(90, 95, 95)))
  expect_true(v$flow_explains)
  expect_true(v$reach_can_use)
  expect_equal(v$qualifies, c(a2s_4 = TRUE, a2s_7 = FALSE, a2s_8 = FALSE))
  expect_equal(v$start, "a2s_4")
  expect_equal(unname(v$gain[, "a2s_4"]), c(10, 10))
  v <- r$tf_verdict(tf_scores(100, 105, c(90.1, 95, 95), c(90.1, 95, 95)))
  expect_false(v$flow_explains)
  expect_equal(v$start, "a2s_3")
})

test_that("a seasonal control that wins takes the credit flow would have had", {
  r <- local_tf_rule()
  # against a2s_3 alone the flow forms would gain 20; against a2s_5 they gain 0
  v <- r$tf_verdict(tf_scores(100, 80, c(80, 81, 82), c(85, 86, 87)))
  expect_equal(v$best_noflow, "a2s_5")
  expect_false(v$flow_explains)
  expect_false(v$reach_can_use)
  expect_equal(v$start, "a2s_5")
  # a seasonal form better by less than 10 is the best form without flow, but the reach model
  # stays on the three-parameter form
  v <- r$tf_verdict(tf_scores(100, 95, c(99, 99, 99), c(99, 99, 99)))
  expect_equal(v$best_noflow, "a2s_5")
  expect_equal(v$start, "a2s_3")
  # equal at one decimal: a2s_3 is the best form without flow
  expect_equal(r$tf_verdict(tf_scores(100.02, 99.98, c(99, 99, 99), c(99, 99, 99)))$best_noflow, "a2s_3")
})

test_that("measured flow alone, or modelled flow alone, is not enough for the reach model", {
  r <- local_tf_rule()
  v <- r$tf_verdict(tf_scores(100, 105, c(80, 95, 95), c(95, 95, 95)))
  expect_true(v$flow_explains)
  expect_false(v$reach_can_use)
  expect_equal(v$start, "a2s_3")
  v <- r$tf_verdict(tf_scores(100, 105, c(95, 95, 95), c(80, 95, 95)))
  expect_false(v$flow_explains)
  expect_true(v$reach_can_use)
  expect_equal(v$start, "a2s_3")
  # both verdicts hold, but by different forms: no form qualifies
  v <- r$tf_verdict(tf_scores(100, 105, c(80, 95, 95), c(95, 80, 95)))
  expect_true(v$flow_explains && v$reach_can_use)
  expect_false(any(v$qualifies))
  expect_equal(v$start, "a2s_3")
})

test_that("the qualifying form with the lowest modelled score starts the reach model, fewer parameters on a tie", {
  r <- local_tf_rule()
  v <- r$tf_verdict(tf_scores(100, 105, c(70, 75, 60), c(85, 80, 82)))
  expect_equal(v$start, "a2s_7")
  v <- r$tf_verdict(tf_scores(100, 105, c(70, 75, 60), c(80.04, 85, 79.96)))
  expect_equal(v$start, "a2s_4")
  # a lower modelled score that does not qualify on measured flow is passed over
  v <- r$tf_verdict(tf_scores(100, 105, c(85, 95, 70), c(88, 60, 89)))
  expect_equal(v$qualifies, c(a2s_4 = TRUE, a2s_7 = FALSE, a2s_8 = TRUE))
  expect_equal(v$start, "a2s_4")
})

test_that("printed inputs ride along and decide nothing", {
  r <- local_tf_rule()
  extra <- data.frame(form = "a2s_4", input = c("gauge_normal", "segment_routed"), gsdd_mae = c(1, 1))
  v <- r$tf_verdict(tf_scores(100, 105, c(95, 95, 95), c(95, 95, 95), extra))
  expect_false(v$flow_explains || v$reach_can_use)
  expect_match(v$text, "The reach model starts from: a2s_3", fixed = TRUE, all = FALSE)
})

test_that("malformed scores are refused", {
  r <- local_tf_rule()
  ok <- tf_scores(100, 105, c(95, 95, 95), c(95, 95, 95))
  expect_error(r$tf_verdict(ok[-1, ]), "a2s_3 none")
  expect_error(r$tf_verdict(ok[ok$input != "segment_pick", ]), "segment_pick")
  bad <- ok
  bad$input[1] <- "measured"
  expect_error(r$tf_verdict(bad), "input \"none\"")
  bad <- ok
  bad$gsdd_mae[3] <- NA
  expect_error(r$tf_verdict(bad), "finite")
  expect_error(r$tf_verdict(rbind(ok, ok[3, ])), "two scores")
  bad <- ok
  bad$form[3] <- "a2s_6"
  expect_error(r$tf_verdict(bad), "form must be one of")
  bad <- ok
  bad$input[3] <- "nowcast"
  expect_error(r$tf_verdict(bad), "flow form one of")
})
