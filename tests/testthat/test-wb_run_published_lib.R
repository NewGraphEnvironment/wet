# scripts/wb_run_published_lib.R (#370): what scripts/wb_run_published.R calls identical, equivalent
# and different, shown on planted differences.

wrp_lib <- function() {
  lib <- testthat::test_path("..", "..", "scripts", "wb_run_published_lib.R")
  testthat::skip_if_not(file.exists(lib), "scripts/ is not in the installed package")
  e <- new.env(parent = globalenv())
  sys.source(lib, envir = e)
  e
}
smp <- function() {
  data.frame(watershed_feature_id = 1:4, p_yr = c(500, 1000, NA, 2000), z8 = c(0, 0.5, 1, 1), wsg = "BULK")
}

test_that("a sample is identical, equivalent within 1e-9 relative, and different above it", {
  e <- wrp_lib()
  a <- smp()
  expect_identical(e$wrp_table("BULK", a, smp(), "watershed_feature_id")$verdict, "identical")
  b <- smp()
  b$p_yr[2] <- 1000 * (1 + 5e-10)
  r <- e$wrp_table("BULK", a, b, "watershed_feature_id")
  expect_identical(c(r$item, r$verdict), c("BULK$p_yr", "equivalent"))
  expect_equal(r$rel, 5e-10, tolerance = 1e-3)
  b$p_yr[2] <- 1000 * (1 + 5e-9)
  expect_identical(e$wrp_table("BULK", a, b, "watershed_feature_id")$verdict, "different")
  # the worst column decides, whichever comes first
  b$z8[2] <- 0.5 * (1 + 5e-10)
  r <- e$wrp_table("BULK", a, b, "watershed_feature_id")
  expect_identical(r$verdict, c("different", "equivalent"))
  expect_identical(e$wrp_worst(r$verdict), "different")
})

test_that("a missing, reordered or retyped row or column is different", {
  e <- wrp_lib()
  a <- smp()
  v <- function(b) e$wrp_table("BULK", a, b, "watershed_feature_id")$verdict
  expect_identical(v(a[-2, ]), "different")
  expect_identical(v(a[c(2, 1, 3, 4), ]), "different")
  expect_identical(v(a[-3]), "different")
  expect_identical(v(a[c(1, 3, 2, 4)]), "different")
  b <- a
  b$p_yr[3] <- 0                       # a value where the other has none
  expect_identical(v(b), "different")
  b <- a
  b$p_yr[3] <- NaN                     # NaN is not NA
  expect_identical(v(b), "different")
  b <- a
  b$p_yr[1] <- Inf
  expect_identical(v(b), "different")
  b <- a
  b$watershed_feature_id <- as.numeric(b$watershed_feature_id)
  expect_identical(v(b), "different")
  b <- a
  b$wsg[4] <- "SALR"
  expect_identical(v(b), "different")
})

test_that("an object names each element that moved", {
  e <- wrp_lib()
  a <- list(wb = list(coef = data.frame(zone = c("8", "9"), b = c(1, 2))), aet = "cfu", n = 315L)
  expect_identical(e$wrp_object("fits.rds", a, a)$verdict, "identical")
  b <- a
  b$wb$coef$b[2] <- 2 + 1e-12
  b$n <- 314L
  r <- e$wrp_object("fits.rds", a, b)
  expect_identical(r$item, c("fits.rds$wb$coef$b", "fits.rds$n"))
  expect_identical(r$verdict, c("equivalent", "different"))
  b <- a
  names(b)[2] <- "AET"
  expect_identical(e$wrp_object("fits.rds", a, b)$verdict, "different")
  b <- a
  b$aet <- "fu"
  expect_identical(e$wrp_object("fits.rds", a, b)$item, "fits.rds$aet")
})

test_that("a basin's output is compared as the build publishes it", {
  e <- wrp_lib()
  out <- data.frame(watershed_feature_id = rep(c(7L, 3L, 5L), 13), month = rep(0:12, each = 3), runoff_mm = 1:39 / 7,
                    discharge_m3s = 1:39 / 3, coverage = 1, bc_fraction = rep(c(1, 0.5, 1), 13))
  out$discharge_m3s[out$watershed_feature_id == 5] <- NA
  pub <- out[!is.na(out$discharge_m3s), ]
  names(pub)[4] <- "q_m3s"
  pub <- pub[order(pub$watershed_feature_id, pub$month), ]
  expect_identical(e$wrp_output("999", out, pub, 1)$verdict, "identical")
  expect_match(e$wrp_output("999", out, pub, 0)$why, "13 rows with no flow")
  expect_identical(e$wrp_output("999", out, pub[-1, ], 1)$verdict, "different")
  b <- pub
  b$q_m3s[5] <- b$q_m3s[5] * (1 + 5e-10)
  r <- e$wrp_output("999", out, b, 1)
  expect_identical(c(r$item, r$verdict), c("999$q_m3s", "equivalent"))
  b$bc_fraction[1] <- 0.6
  expect_identical(e$wrp_output("999", out, b, 1)$verdict, c("equivalent", "different"))
})
