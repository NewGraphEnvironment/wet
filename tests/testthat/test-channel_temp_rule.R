# #240's rule (scripts/channel_temp_rule.R), registered before scripts/channel_temp_compare.R or
# any PCIC water temperature at a frame station was read. scripts/ is not shipped, so these run
# under devtools::test() only.
ct_env <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "channel_temp_rule.R"), envir = e)
  e
}

# n stations, one paired year each: PNWNAmet's error `p`, the baseline's `b` in both pools
paired_frame <- function(n, p, b, class = "natural", obs = 1500) {
  data.frame(station_number = sprintf("S%02d", seq_len(n)), year = 2012L, class = class, gsdd_obs = obs,
             pcic = obs + p, blocked = obs + b, leakfree = obs - b)
}

test_that("pool 1: a gain of exactly 10 in both pools beats the baseline", {
  e <- ct_env()
  r <- e$ct_paired(paired_frame(10, 90, 100))
  expect_equal(unname(r$gain), c(10, 10))
  expect_equal(r$verdict, "PNWNAmet beats the baseline")
  expect_equal(e$ct_paired(paired_frame(10, 90.01, 100))$verdict, "PNWNAmet does not beat the baseline")
})

test_that("pool 1: the gain must hold in both pools", {
  e <- ct_env()
  x <- paired_frame(10, 90, 100)
  x$leakfree <- x$gsdd_obs + 95   # leak-free gain 5
  r <- e$ct_paired(x)
  expect_equal(unname(r$gain), c(10, 5))
  expect_equal(r$verdict, "PNWNAmet does not beat the baseline")
})

test_that("pool 1: under 10 natural stations is too few to tell, whatever the scores", {
  e <- ct_env()
  expect_equal(e$ct_paired(paired_frame(9, 0, 500))$verdict, "too few to tell")
  x <- rbind(paired_frame(9, 0, 500), transform(paired_frame(1, 0, 500), station_number = "R01", class = "regulated"))
  r <- e$ct_paired(x)
  expect_equal(r$n_natural, 9L)
  expect_equal(r$n_stations, 10L)
  expect_equal(r$verdict, "too few to tell")
})

test_that("pool 1: regulated stations are kept out of the statistic", {
  e <- ct_env()
  nat <- paired_frame(10, 90, 100)
  reg <- transform(paired_frame(5, 900, 100), station_number = paste0("R", 1:5), class = "regulated")
  r <- e$ct_paired(rbind(nat, reg))
  expect_equal(r$stat[["pcic"]], 90)
  expect_equal(r$verdict, "PNWNAmet beats the baseline")
})

test_that("pool 1: a station's years are averaged before stations are", {
  e <- ct_env()
  x <- rbind(paired_frame(10, 100, 200), transform(paired_frame(1, 1000, 200), year = 2011L))
  # S01 has errors 100 and 1000 (mean 550), the other nine 100: mean over stations 145
  expect_equal(e$ct_paired(x)$stat[["pcic"]], (550 + 9 * 100) / 10)
})

test_that("pool 1: the NA clause leaves a station-year out and counts it", {
  e <- ct_env()
  x <- paired_frame(11, 90, 100)
  x$pcic[11] <- NA
  r <- e$ct_paired(x)
  expect_equal(r$left_out, 1L)
  expect_equal(r$n_natural, 10L)
  x$pcic[10] <- NA
  expect_equal(e$ct_paired(x)$verdict, "too few to tell")
})

test_that("pool 1 refuses years after PNWNAmet's last and repeated station-years", {
  e <- ct_env()
  expect_error(e$ct_paired(transform(paired_frame(10, 0, 0), year = 2013L)), "up to 2012")
  expect_error(e$ct_paired(rbind(paired_frame(10, 0, 0), paired_frame(1, 0, 0))), "twice")
  expect_error(e$ct_paired(transform(paired_frame(10, 0, 0), class = "dammed")), "class")
})

# n stations with `years` truth years each, obs 1500, GCM g's GSDD 1500 + off[g]
unpaired_frame <- function(n, off, years = 2015:2017, class = "natural", prefix = "S") {
  g <- names(off)
  d <- expand.grid(station_number = sprintf("%s%02d", prefix, seq_len(n)), year = years, gcm = g,
                   stringsAsFactors = FALSE)
  d$class <- class
  d$gsdd_obs <- 1500
  d$gsdd <- 1500 + off[d$gcm]
  d
}
nine <- stats::setNames(seq(-40, 40, 10), paste0("G", 1:9))

test_that("pool 2: every station inside and no bias is close enough", {
  e <- ct_env()
  r <- e$ct_unpaired(unpaired_frame(20, nine))
  expect_equal(r$share_inside, 1)
  expect_equal(r$median_bias, 0)
  expect_equal(r$verdict, "close enough to trust a change over time")
})

test_that("pool 2: a median bias of exactly 50 passes, just over does not", {
  e <- ct_env()
  # the GCMs straddle the observed mean (inside) while their median sits 50 above it
  off <- stats::setNames(c(-10, 50, 50, 50, 50, 50, 50, 50, 60), paste0("G", 1:9))
  r <- e$ct_unpaired(unpaired_frame(20, off))
  expect_equal(r$median_bias, 50)
  expect_equal(r$verdict, "close enough to trust a change over time")
  off[2:8] <- 50.5
  r <- e$ct_unpaired(unpaired_frame(20, off))
  expect_match(r$verdict, "^not close enough \\(the median bias is outside the band\\)$")
})

test_that("pool 2: a share inside of exactly 0.7 passes, under it does not", {
  e <- ct_env()
  out <- stats::setNames(seq(10, 90, 10), paste0("G", 1:9))   # all GCMs above: outside
  x <- rbind(unpaired_frame(7, nine), unpaired_frame(3, out, prefix = "T"))
  r <- e$ct_unpaired(x)
  expect_equal(r$share_inside, 0.7)
  expect_equal(r$verdict, "close enough to trust a change over time")
  x <- rbind(unpaired_frame(6, nine), unpaired_frame(4, out, prefix = "T"))
  r <- e$ct_unpaired(x)
  expect_equal(r$share_inside, 0.6)
  expect_match(r$verdict, "too few stations inside the GCMs' range")
})

test_that("pool 2: both ends of the range count as inside", {
  e <- ct_env()
  edge <- stats::setNames(c(0, seq(10, 80, 10)), paste0("G", 1:9))   # observed mean equals the minimum
  r <- e$ct_unpaired(unpaired_frame(10, edge))
  expect_true(all(r$stations$inside))
})

test_that("pool 2: an 8-GCM coast station is scored; one with 7 is counted, not scored", {
  e <- ct_env()
  eight <- nine[1:8]
  x <- rbind(unpaired_frame(10, nine), unpaired_frame(3, eight, prefix = "C"), unpaired_frame(2, nine[1:7], prefix = "D"))
  r <- e$ct_unpaired(x)
  expect_equal(r$n_natural, 13L)
  expect_equal(sum(!r$stations$scored), 2L)
  expect_true(all(r$stations$n_gcms[r$stations$scored] >= 8L))
})

test_that("pool 2: under 3 truth years a station is counted, not scored", {
  e <- ct_env()
  x <- rbind(unpaired_frame(10, nine), unpaired_frame(4, nine, years = 2015:2016, prefix = "Y"))
  r <- e$ct_unpaired(x)
  expect_equal(r$n_natural, 10L)
  expect_equal(sum(!r$stations$scored), 4L)
})

test_that("pool 2: the NA clause drops a year from every GCM and can drop the station", {
  e <- ct_env()
  x <- unpaired_frame(11, nine)
  x$gsdd[x$station_number == "S11" & x$year == 2015 & x$gcm == "G3"] <- NA
  r <- e$ct_unpaired(x)
  s11 <- r$stations[r$stations$station_number == "S11", ]
  expect_equal(s11$years_left_out, 1L)
  expect_equal(s11$n_years, 2L)
  expect_false(s11$scored)
  expect_equal(r$n_natural, 10L)
})

test_that("pool 2: regulated and unflagged stations are kept out of the verdict", {
  e <- ct_env()
  out <- stats::setNames(seq(100, 900, 100), paste0("G", 1:9))
  x <- rbind(unpaired_frame(10, nine), unpaired_frame(10, out, class = "regulated", prefix = "R"),
             unpaired_frame(2, out, class = "unflagged", prefix = "U"))
  r <- e$ct_unpaired(x)
  expect_equal(r$n_natural, 10L)
  expect_equal(r$share_inside, 1)
  expect_equal(r$verdict, "close enough to trust a change over time")
  expect_equal(sum(r$stations$scored), 22L)
})

test_that("pool 2 stops when no natural station can be scored", {
  e <- ct_env()
  expect_error(e$ct_unpaired(unpaired_frame(5, nine, class = "regulated")), "no natural station")
})

test_that("the verdict text names both pools", {
  e <- ct_env()
  txt <- e$ct_verdict_text(e$ct_paired(paired_frame(7, 0, 50)), e$ct_unpaired(unpaired_frame(20, nine)))
  expect_length(txt, 4L)
  expect_match(txt[1], "7 natural stations; a verdict needs 10\\): too few to tell$")
  expect_match(txt[3], "close enough to trust a change over time$")
})
