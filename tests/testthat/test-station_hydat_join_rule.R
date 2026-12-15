# A HYDAT gauge continued by the provincial station at its site (#227,
# scripts/station_hydat_join_rule.R). scripts/ is not in the installed package, so these run
# from the source tree only.
local_join_rule <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(file.path(scripts, "station_sources_lib.R"), envir = e)
  sys.source(file.path(scripts, "station_hydat_join_rule.R"), envir = e)
  e
}

# Daily flow over whole calendar years, constant within a month at q(year, month).
days_of <- function(years, q) {
  d <- seq(as.Date(sprintf("%d-01-01", min(years))), as.Date(sprintf("%d-12-31", max(years))), by = "day")
  d <- d[as.integer(format(d, "%Y")) %in% years]
  data.frame(date = d, q_m3s = q(as.integer(format(d, "%Y")), as.integer(format(d, "%m"))))
}

# Era values from yearly ratios: each year's months all at that year's ratio.
vals_of <- function(r, hydat, prov, months = 1:12) {
  mk <- function(v) {
    if (!length(v)) return(data.frame(year = integer(), month = integer(), ratio = numeric()))
    data.frame(year = rep(seq_along(v), each = length(months)), month = rep(months, length(v)),
               ratio = rep(v, each = length(months)))
  }
  r$hj_era_values(mk(hydat), mk(prov))
}

test_that("the constants are the owner's answers", {
  r <- local_join_rule()
  expect_equal(r$hj_min_months, 3L)
  expect_equal(r$hj_min_years, 3L)
  expect_equal(r$hj_baseline_years, 1981:2010)
  expect_equal(r$hj_baseline_min_years, 10L)
})

test_that("a candidate is natural, at a baseline HYDAT gauge that stopped before it began", {
  r <- local_join_rule()
  base <- data.frame(station_number = "08ZZ0001", hydat_site = "08ZZ001", first = as.Date("2016-01-01"),
                     regulation = "natural", hydat_last = as.Date("2015-12-31"), baseline = TRUE)
  expect_equal(r$hj_candidates(base)$station_number, "08ZZ0001")
  edit <- function(...) utils::modifyList(base, list(...))
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(hydat_site = NA_character_)))), 0)
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(regulation = "unknown")))), 0)
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(regulation = "regulated")))), 0)
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(baseline = FALSE)))), 0)
  # the HYDAT gauge's last day must be before the provincial first, not on it
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(hydat_last = as.Date("2016-01-01"))))), 0)
  expect_equal(nrow(r$hj_candidates(as.data.frame(edit(hydat_last = as.Date(NA))))), 0)
  two <- rbind(edit(station_number = "08ZZ0009"), base)
  expect_equal(r$hj_candidates(as.data.frame(two))$station_number, c("08ZZ0001", "08ZZ0009"))
})

test_that("a month counts only where every day of it has a flow", {
  r <- local_join_rule()
  d <- days_of(2016, function(y, m) m)
  m <- r$hj_months(d)
  expect_equal(m$month, 1:12)
  expect_equal(m$q, as.numeric(1:12))
  # a leap-year February needs its 29th
  expect_equal(r$hj_months(d[d$date != as.Date("2016-02-29"), ])$month, c(1, 3:12))
  # a missing value is a missing day
  d$q_m3s[d$date == as.Date("2016-07-04")] <- NA
  expect_equal(r$hj_months(d)$month, c(1:6, 8:12))
  expect_equal(nrow(r$hj_months(d[0, ])), 0)
  expect_error(r$hj_months(rbind(d, d[1, ])), "twice")
})

test_that("a ratio needs both months counted and the reference above zero", {
  r <- local_join_rule()
  rec <- data.frame(year = 2017L, month = 1:3, q = c(2, 4, 6))
  ref <- data.frame(year = 2017L, month = c(1L, 3L, 4L), q = c(1, 0, 5))
  p <- r$hj_pairs(rec, ref)
  expect_equal(p$month, 1L)
  expect_equal(p$ratio, 2)
})

test_that("only calendar months with a ratio in both eras are compared, and a year needs three", {
  r <- local_join_rule()
  hydat <- data.frame(year = rep(2000:2003, each = 4), month = rep(c(1L, 2L, 3L, 4L), 4), ratio = 1)
  prov <- data.frame(year = rep(2017:2020, each = 4), month = rep(c(2L, 3L, 4L, 5L), 4), ratio = 2)
  v <- r$hj_era_values(hydat, prov)
  expect_equal(v$months, 2:4)
  expect_equal(v$hydat$n_months, rep(3L, 4))
  expect_equal(v$prov$n_months, rep(3L, 4))
  # a year left with two compared months does not count
  prov2 <- prov[!(prov$year == 2018 & prov$month == 2), ]
  expect_equal(r$hj_era_values(hydat, prov2)$prov$year, c(2017L, 2019L, 2020L))
  # a year's value is the median of its compared months; January is not compared
  hydat$ratio[hydat$year == 2000] <- c(9, 1, 5, 2)
  expect_equal(r$hj_era_values(hydat, prov)$hydat$value[1], 2)
})

test_that("the reference is the nearest gauge that spans both eras, ties by station number", {
  r <- local_join_rule()
  spans <- vals_of(r, c(1, 1, 1), c(1, 1, 1))
  short <- vals_of(r, c(1, 1, 1), c(1, 1))
  table <- list(A = short, B = spans, C = spans, D = spans)
  read <- character()
  values_of <- function(s) {
    read <<- c(read, s)
    table[[s]]
  }
  cands <- data.frame(station_number = c("D", "C", "B", "A"), distance_km = c(9, 5, 5, 1))
  ref <- r$hj_reference(cands, values_of)
  expect_equal(ref$station_number, "B")
  expect_equal(ref$distance_km, 5)
  expect_equal(ref$tried, 2L)
  expect_equal(read, c("A", "B"))
  # a gauge with no HYDAT days is passed over
  table$B <- NULL
  expect_equal(r$hj_reference(cands, values_of)$station_number, "C")
  expect_null(r$hj_reference(cands[cands$station_number == "A", ], values_of))
})

test_that("a pair joins where the provincial median lies inside the HYDAT years' range", {
  r <- local_join_rule()
  ref_of <- function(hydat, prov) list(station_number = "R", distance_km = 1, vals = vals_of(r, hydat, prov))
  v <- r$hj_verdict(ref_of(c(1, 2, 3), c(1.5, 2.5, 9)))
  expect_true(v$joined)
  expect_equal(v$reason, "inside the HYDAT years' range")
  expect_equal(c(v$prov_median, v$hydat_min, v$hydat_max, v$n_hydat, v$n_prov), c(2.5, 1, 3, 3, 3))
  # the range's ends are inside
  expect_true(r$hj_verdict(ref_of(c(1, 2, 3), c(3, 3, 3)))$joined)
  expect_true(r$hj_verdict(ref_of(c(1, 2, 3), c(1, 1, 1)))$joined)
  out <- r$hj_verdict(ref_of(c(1, 2, 3), c(3.01, 3.5, 4)))
  expect_false(out$joined)
  expect_equal(out$reason, "outside the HYDAT years' range")
  expect_false(r$hj_verdict(ref_of(c(1, 2, 3), c(0.5, 0.9, 0.99)))$joined)
})

test_that("too few counted years, or no reference, leaves a pair unjoined with its reason", {
  r <- local_join_rule()
  few <- r$hj_verdict(list(station_number = "R", distance_km = 1, vals = vals_of(r, c(1, 2, 3), c(2, 2))))
  expect_false(few$joined)
  expect_equal(few$reason, "too few years")
  expect_equal(few$n_prov, 2)
  few_h <- r$hj_verdict(list(station_number = "R", distance_km = 1, vals = vals_of(r, c(1, 3), c(2, 2, 2))))
  expect_false(few_h$joined)
  expect_equal(few_h$reason, "too few years")
  none <- r$hj_verdict(NULL)
  expect_false(none$joined)
  expect_equal(none$reason, "no reference spans both eras")
  expect_true(is.na(none$prov_median))
  # a reference missing an era is not one the search takes
  expect_null(r$hj_reference(data.frame(station_number = "R", distance_km = 1),
                             function(s) vals_of(r, c(1, 2, 3), numeric())))
})
