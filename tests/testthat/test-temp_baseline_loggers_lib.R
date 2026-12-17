# The logger pool's functions (#253, scripts/temp_baseline_loggers_lib.R), on made-up data.
# scripts/ is not in the installed package, so these run from the source tree only.
local_tbl_lib <- function() {
  scripts <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(scripts), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_baseline_lib.R", "temp_baseline_rule.R", "temp_baseline_loggers_rule.R",
              "temp_baseline_loggers_lib.R")) {
    sys.source(file.path(scripts, f), envir = e)
  }
  # what the script takes from the scripts that own it, by the lib's own loader
  withr::with_dir(testthat::test_path("..", ".."), e$tbl_code_loader(e))
  e
}

# a gauge frame of `n` stations with real-shaped traits, each on its own stream, folds of four;
# areas are whole and shares of 1024ths, so a share made again from areas is the same to the bit
toy_frame <- function(l, n = 40) {
  withr::with_seed(1, {
    st <- data.frame(station_number = sprintf("08E%s%03d", rep(LETTERS[1:10], each = n / 10), seq_len(n)),
                     lon = -127 + seq_len(n) * 0.1, lat = 54, linear_feature_id = 1000 + seq_len(n),
                     watershed_feature_id = 2000 + seq_len(n), wscode = sprintf("100.%06d", seq_len(n)),
                     localcode = sprintf("100.%06d", seq_len(n)), area_km2 = round(10^runif(n, 1, 4)), bc_fraction = 1,
                     coverage = 1, elev = runif(n, 300, 1800), e_km = runif(n, 600, 1700),
                     n_km = runif(n, 450, 1500), snowmelt_doy_50 = runif(n, 90, 170), swe_max = runif(n, 50, 900),
                     glacier = sample(100, n, TRUE) / 1024, lake_cover = sample(100, n, TRUE) / 1024)
    st$log_area <- log10(st$area_km2)
    th <- cbind(eq0 = 3 - st$elev / 1000 + rnorm(n, 0, 0.1), eq1 = 0.7 + 2 * st$lake_cover + rnorm(n, 0, 0.02),
                rate = -2 + rnorm(n, 0, 0.1))
  })
  # station 6 lies upstream of station 1, in the next fold
  st$wscode[6] <- st$localcode[6] <- "100.000001.000010"
  st$fold <- substr(st$station_number, 1, 4)
  fr <- list(stations = st, fit = data.frame(station_number = st$station_number, l$tb_theta_inv(th)))
  rel <- l$tbl_related(st, st)
  diag(rel) <- FALSE
  fr$related <- rel
  fr
}

test_that("a gauge passed as a site gets tb_cv()'s own prediction, in both pools and by every candidate", {
  l <- local_tbl_lib()
  fr <- toy_frame(l)
  x <- l$tbl_x(fr$stations)
  th <- l$tbl_gauge_theta(fr)
  fold <- fr$stations$fold
  expect_equal(sum(fr$related), 2)   # so the leak-free pool differs from the blocked one
  cv <- stats::setNames(lapply(l$tb_pools, function(p) l$tb_cv(x, th, fold, fr$related, p)), l$tb_pools)
  for (p in l$tb_pools) {
    got <- l$tbl_cv_test(x, th, fold, x, fold, fr$related, p)
    for (m in l$tb_methods) expect_equal(got[[m]], cv[[p]][[m]], tolerance = 1e-10)
  }
  expect_false(isTRUE(all.equal(cv$blocked$mean$mean, cv$leakfree$mean$mean)))
  # and the script's check of the same is able to fail
  expect_true(l$tbl_gauges_same(fr, cv))
  off <- cv
  off$leakfree$donor$sd[3, 2] <- off$leakfree$donor$sd[3, 2] * (1 + 1e-6)
  expect_error(l$tbl_gauges_same(fr, off), "leakfree donor sd")
  other <- fr
  other$related[1, 20] <- TRUE
  expect_error(l$tbl_gauges_same(other, cv), "does not rebuild")
})

test_that("each pool trains on the rows the rule names, and a fold no gauge has trains on every row", {
  l <- local_tbl_lib()
  fr <- toy_frame(l)
  fold <- fr$stations$fold
  rel <- rep(FALSE, 40)
  rel[c(1, 30)] <- TRUE
  expect_identical(which(!l$tbl_train(fold, "08EB", rel, "blocked")), 5:8)
  expect_identical(which(!l$tbl_train(fold, "08EB", rel, "leakfree")), c(1L, 5:8, 30L))
  expect_true(all(l$tbl_train(fold, "08KE", rel, "blocked")))
  x <- l$tbl_x(fr$stations)
  th <- l$tbl_gauge_theta(fr)
  new <- x[3, , drop = FALSE] + 0.01
  rownames(new) <- "S"
  none <- matrix(FALSE, 1, 40, dimnames = list("S", rownames(x)))
  got <- l$tbl_cv_test(x, th, fold, new, "08KE", none, "blocked")
  expect_equal(got$mean$mean[1, ], colMeans(th))
  expect_equal(got$mean$df, 39)
  expect_equal(got$regression$mean, l$tb_predict("regression", x, th, new)$mean)
})

test_that("inputs that do not line up are refused", {
  l <- local_tbl_lib()
  fr <- toy_frame(l)
  x <- l$tbl_x(fr$stations)
  th <- l$tbl_gauge_theta(fr)
  f <- fr$stations$fold
  rel <- fr$related
  expect_error(l$tbl_cv_test(x, th[-1, ], f, x, f, rel), "line up")
  expect_error(l$tbl_cv_test(x, th, f, x, f[-1], rel), "line up")
  expect_error(l$tbl_cv_test(x, th, f, x[, 8:1], f, rel), "line up")
  expect_error(l$tbl_cv_test(x, th, f, x, f, t(rel)[, 40:1]), "not in one order")
  expect_error(l$tbl_cv_test(x, th[40:1, ], f, x, f, rel), "not in one order")
  na <- rel
  na[1, 1] <- NA
  expect_error(l$tbl_cv_test(x, th, f, x, f, na), "complete")
  expect_error(l$tbl_cv_test(x, th, f, x, replace(f, 1, NA), rel), "complete")
})

test_that("a site is related to the gauges above it, below it and on its own watershed, and to no other", {
  l <- local_tbl_lib()
  g <- data.frame(station_number = c("below", "above", "same", "beside", "elsewhere"),
                  wscode = c("100.000001", "100.000001.000010.000005", "100.000001.000010", "100.000001.000020",
                             "200"),
                  localcode = c("100.000001.000002", "100.000001.000010.000005", "100.000001.000010",
                                "100.000001.000020", "200"))
  s <- data.frame(station_number = "S", wscode = "100.000001.000010", localcode = "100.000001.000010")
  expect_identical(l$tbl_related(s, g)["S", ],
                   c(below = TRUE, above = TRUE, same = TRUE, beside = FALSE, elsewhere = FALSE))
})

test_that("the fold is the nearest HYDAT station's sub-sub-drainage, and half a kilometre is near", {
  l <- local_tbl_lib()
  expect_identical(l$tbl_fold(c("08KE016", "10AA001")), c("08KE", "10AA"))
  expect_error(l$tbl_fold(c("08KE016", NA)), "not a HYDAT")
  expect_error(l$tbl_fold("NHG_01FW001"), "not a HYDAT")
  expect_identical(l$tbl_near(c(0, 0.498, 0.5, 0.5000001, 1)), c(TRUE, TRUE, TRUE, FALSE, FALSE))
  # BC Albers kilometres: a hundredth of a degree of latitude is 1.11 km
  a <- data.frame(station_number = "A", lon = -126, lat = 54)
  b <- data.frame(station_number = c("B", "C"), lon = -126, lat = c(54, 54.01))
  km <- l$tbl_distance_km(a, b)
  expect_identical(dimnames(km), list("A", c("B", "C")))
  expect_equal(km[[1, "B"]], 0)
  expect_equal(km[[1, "C"]], 1.113, tolerance = 0.005)
})

test_that("a shoulders-only season is missing days in the shoulders and nowhere else", {
  l <- local_tbl_lib()
  season <- function(y, from, to, less = "") {
    d <- seq(as.Date(paste0(y, "-", from)), as.Date(paste0(y, "-", to)), by = "day")
    data.frame(station_number = "A", date = d[format(d, "%m-%d") != less])
  }
  w <- rbind(season(2018, "05-16", "09-30"),            # both shoulders missing: in
             season(2019, "05-17", "09-30"),            # 16 May missing too: out
             season(2020, "03-01", "11-30"),            # whole: a truth year, so out
             season(2021, "05-16", "09-30", "07-10"),   # a summer day missing: out
             season(2022, "03-01", "09-29"),            # 30 September missing: out
             season(2023, "04-01", "11-30"),            # one shoulder in part: in
             season(2024, "12-01", "12-31"),            # nothing in the season: out
             season(2025, "03-01", "11-30"))            # whole and reading one value: passed in as out
  ty <- data.frame(station_number = "A", year = c(2020L, 2025L))
  expect_identical(l$tbl_shoulders(w, ty, l$tk$hidden_days),
                   data.frame(station_number = "A", year = c(2018L, 2023L)))
  expect_identical(nrow(l$tbl_shoulders(w[w$date < as.Date("2018-01-01"), ], ty, l$tk$hidden_days)), 0L)
})

# ---- a dry run of the whole path on a toy frame and toy sites -----------------------------------
# air and water a site's own parameters give, with a little noise, over 2020 - 2022
toy_site <- function(l, id, par, seed) {
  d <- seq(as.Date("2020-01-01"), as.Date("2022-12-31"), by = "day")
  withr::with_seed(seed, {
    a <- 4 - 13 * cos(2 * pi * (as.integer(format(d, "%j")) - 15) / 365.25) + rnorm(length(d), 0, 2)
    w <- wet_a2s_run(par[1], par[2], par[3], a) + rnorm(length(d), 0, 0.2)
  })
  list(air = data.frame(id = id, date = d, variable = "tmean", value = a),
       water = data.frame(station_number = id, date = d, t_mean_c = pmax(w, 0)))
}
toy_inputs <- function(l, fr) {
  id <- c("A", "B", "C", "NEAR", "SHLD", "UNPL", "OTHR", "SHRT", "OUTB")
  n <- length(id)
  sites <- data.frame(station_number = id, series = c("aaa", "bbb")[c(1, 1, 2, 1, 2, 2, 1, 1, 1)],
                      name = paste("Creek", id), lon = -126.95 + seq_len(n) * 0.1, lat = 54.2,
                      nearest_hydat = c("08EA001", "08KE016", rep("08EB005", n - 2)), placed = id != "UNPL",
                      leg = "name", snap_m = 5, linear_feature_id = 5000 + seq_len(n), unplaced = "")
  sites$lon[4] <- fr$stations$lon[9]
  sites$lat[4] <- fr$stations$lat[9]
  sites$linear_feature_id[4] <- fr$stations$linear_feature_id[9]   # on a gauge's own segment
  sites$linear_feature_id[6] <- NA
  sites$unplaced[6] <- "no candidate"
  sites$linear_feature_id[3] <- sites$linear_feature_id[2]         # two sites on one segment
  seg <- data.frame(linear_feature_id = sites$linear_feature_id, stream_order = c(2, 6, 6, 4, 3, NA, 3, 3, 3),
                    edge_type = 1000, watershed_feature_id = 7000 + seq_len(n),
                    wscode = sprintf("300.%06d", seq_len(n)), localcode = sprintf("300.%06d", seq_len(n)),
                    own_line = id != "OTHR")
  seg$wscode[1] <- seg$localcode[1] <- "100.000001.000010.000005"  # upstream of gauges 1 and 6
  g <- fr$stations[9, ]
  seg[4, c("watershed_feature_id", "wscode", "localcode")] <- g[c("watershed_feature_id", "wscode", "localcode")]
  seg <- seg[!is.na(seg$linear_feature_id) & !duplicated(seg$linear_feature_id), ]
  cols <- c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max")
  up <- data.frame(watershed_feature_id = seg$watershed_feature_id, fr$stations[11:17, cols], bc_fraction = 1,
                   coverage = 1, upstream_area_m2 = c(2e7, 3e8, 1e9, 5e8, 6e8, 7e8, 8e8))
  k <- up$watershed_feature_id == g$watershed_feature_id
  up[k, cols] <- g[cols]
  up$upstream_area_m2[k] <- g$area_km2 * 1e6
  up$bc_fraction[up$watershed_feature_id == 7009] <- 0.5
  par <- list(c(0.6, 0.12, 0.15), c(0.4, 0.10, 0.12), c(0.5, 0.11, 0.14))
  d <- lapply(which(sites$placed), function(i) toy_site(l, id[i], par[[(i - 1) %% 3 + 1]], i))
  water <- do.call(rbind, lapply(d, `[[`, "water"))
  md <- format(water$date, "%m-%d")
  water <- water[!(water$station_number == "SHLD" & (md < "05-16" | md > "09-30") & md >= "03-01" & md <= "11-30"), ]
  water <- water[!(water$station_number == "SHRT" & water$date > as.Date("2020-12-20")), ]
  water <- water[!(water$station_number == "A" & water$date >= as.Date("2022-10-01")), ]   # A: 2022 shoulders-only
  ws <- function(col) stats::setNames(data.frame(g$wscode, g$localcode, 1), c("wscode", "localcode", col))
  gl <- ws("glacier_m2")
  gl$glacier_m2 <- g$glacier * g$area_km2 * 1e6
  lk <- ws("lake_m2")
  lk$lake_m2 <- g$lake_cover * g$area_km2 * 1e6
  list(sites = sites, segments = seg, up = up, gl = gl, lk = lk, water = water,
       air = do.call(rbind, lapply(d, `[[`, "air")))
}
# the gauge pool's stored scores, two years a station
toy_gauge_scores <- function(l, fr, off) {
  k <- expand.grid(station_number = fr$stations$station_number, year = 2010:2011, run = l$tbl_run_names(),
                   stringsAsFactors = FALSE)
  k$gsdd_obs <- 1000
  k$gsdd <- 1000 + unname(off[k$run])
  list(scores = k)
}

test_that("the path from sites to report runs on a toy frame, and every section says what the sites hold", {
  testthat::skip_if_not_installed("gsdd")
  l <- local_tbl_lib()
  fr <- toy_frame(l)
  i <- toy_inputs(l, fr)
  f <- l$tbl_frame(i$sites, i$segments, i$up, i$gl, i$lk, fr$stations, i$water, i$air, l$tk)
  d <- f$sites
  expect_identical(stats::setNames(d$kept, d$station_number),
                   c(A = TRUE, B = TRUE, C = TRUE, NEAR = FALSE, SHLD = FALSE, UNPL = FALSE, OTHR = FALSE,
                     SHRT = FALSE, OUTB = FALSE))
  expect_match(d$reason[4], "^0.00 km from 08EC009, a gauge the frame keeps$")
  expect_identical(d$reason[5:9], c("no truth year", "not placed: no candidate",
                                    "its segment is not on its watershed's own line", "too little record to fit",
                                    "50 % of the basin inside BC"))
  expect_identical(d$n_years[1:3], c(2L, 3L, 3L))
  expect_identical(d$n_fold[1:3], c(4L, 0L, 4L))

  # the site on a gauge's segment gets the gauge's own row, and a trait off by its last bits is caught
  expect_identical(l$tbl_identity(d, f$related, fr), "08EC009")
  off <- d
  off$elev[4] <- off$elev[4] * (1 + 1e-12)
  expect_error(l$tbl_identity(off, f$related, fr), "NEAR is on 08EC009's segment.*elev")
  rel <- f$related
  rel["NEAR", "08EA001"] <- TRUE
  expect_error(l$tbl_identity(d, rel, fr), "related")

  gauge <- l$tbl_gauge_pool(toy_gauge_scores(l, fr, c(benchmark = 100, `blocked mean` = 400,
                                                      `blocked regression` = 300, `blocked donor` = 310,
                                                      `leakfree mean` = 400, `leakfree regression` = 300,
                                                      `leakfree donor` = 310)))
  expect_equal(gauge$benchmark, 100)
  r <- l$tbl_score(f, fr, gauge, l$tk)
  expect_identical(rownames(r$stat$by_station), c("A", "B", "C"))
  # A is related to gauges 1 and 6; its leak-free run trains without them and its blocked run does not
  expect_identical(names(which(f$related["A", ])), c("08EA001", "08EB006"))
  expect_false(isTRUE(all.equal(r$theta[["blocked mean"]]["A", ], r$theta[["leakfree mean"]]["A", ])))
  expect_equal(r$theta[["blocked mean"]]["B", ], r$theta[["leakfree mean"]]["B", ])
  # a site's statistic is its own mean absolute error
  b <- r$scores[r$scores$station_number == "B" & r$scores$run == "leakfree donor", ]
  expect_equal(r$stat$by_station["B", "leakfree donor"], mean(abs(b$gsdd - b$gsdd_obs)))
  expect_identical(r$shoulders, data.frame(station_number = c("A", rep("SHLD", 3)), year = c(2022L, 2020:2022)))
  expect_true(all(r$shoulders_rmse > 0))
  expect_lt(r$shoulders_rmse[["benchmark"]], 1)

  lines <- l$tbl_report(r, c("gauge frame: 0123456789", "logger key: abcdef0123"))
  expect_identical(lines, l$tbl_report(l$tbl_score(f, fr, gauge, l$tk), lines[2:3]))
  expect_match(lines, "^sites 9; placed 8; kept 3, truth station-years 8; scored 3 on 8 station-years; left out .* 0$",
               all = FALSE)
  expect_match(lines, "^kept sites sharing a segment, all of them in: B, C$", all = FALSE)
  expect_match(lines, "fold holds no gauge.*: 1$", all = FALSE)
  expect_true("No verdict: 3 scored sites, under the 10 the rule needs" %in% lines)
  expect_false(any(grepl("bootstrap", lines)))
  expect_match(lines, "over the 4 shoulders-only seasons at 2 sites:$", all = FALSE)
  for (h in c("## Scores by run", "## The rule's outcomes", "## Beside the rule", "by series", "by stream order",
              "by tercile of upstream area", "## Scored sites", "## Dropped sites \\(6\\)")) {
    expect_length(grep(h, lines), 1)
  }
  # with sites enough, the outcomes and the interval are printed, and the interval holds its difference
  l$tbl_min_sites <- 3
  r <- l$tbl_score(f, fr, gauge, l$tk)
  expect_true(r$verdict$enough)
  expect_identical(r$verdict$baseline, "regression")
  expect_equal(r$verdict$transfer$diff, c(blocked = unname(r$stat$statistic["blocked regression"]) - 300,
                                          leakfree = unname(r$stat$statistic["leakfree regression"]) - 300))
  expect_true(all(r$boot[1, ] <= r$verdict$transfer$diff & r$boot[2, ] >= r$verdict$transfer$diff))
  lines <- l$tbl_report(r, "head")
  expect_match(lines, "^2[.] Transfer, regression, logger pool less gauge pool", all = FALSE)
  expect_match(lines, "^90 % bootstrap interval on the transfer difference \\(10000 resamples", all = FALSE)
})

test_that("terciles split by rank, and a stream of order 5 is in the larger bin", {
  l <- local_tbl_lib()
  expect_identical(l$tbl_order_bin(c(1, 4, 5, 8)), c("1 to 4", "1 to 4", "5 and over", "5 and over"))
  expect_identical(l$tbl_tercile(c(5, 5, 1, 9, 10, 2)),
                   c("middle", "middle", "smallest", "largest", "largest", "smallest"))
})

test_that("the bootstrap interval is the resampled sites' mean less a fixed gauge score", {
  l <- local_tbl_lib()
  b <- cbind(`blocked regression` = c(100, 200, 300, 400), `leakfree regression` = 250)
  q <- l$tbl_boot(b, c(`blocked regression` = 250, `leakfree regression` = 200))
  expect_equal(q[, "leakfree regression"], c(50, 50))
  expect_equal(q[1, "blocked regression"], -q[2, "blocked regression"], tolerance = 0.1)
  expect_lt(q[1, "blocked regression"], 0)
  expect_identical(q, l$tbl_boot(b, c(`blocked regression` = 250, `leakfree regression` = 200)))
  expect_error(l$tbl_boot(b, c(a = 1, b = 2)))
})

# ---- what a run reads, and the code it runs ------------------------------------------------------
test_that("the rule's series give every registry site with its tracked placement", {
  l <- local_tbl_lib()
  s <- l$tbl_sites()
  expect_identical(unique(s$series), c("nhg", "ubr"))
  expect_identical(as.vector(table(s$series)), c(32L, 18L))
  expect_identical(as.vector(table(s$series[s$placed])), c(27L, 17L))
  expect_false(anyDuplicated(s$station_number) > 0)
  expect_false(anyNA(s$linear_feature_id[s$placed]))
  expect_true(all(is.na(s$linear_feature_id[!s$placed]) & nzchar(s$unplaced[!s$placed])))
  # a series with no clock table still names its other files
  expect_named(l$tbl_series_files("nhg", "15053907"), c("manifest", "sites", "placement"))
  expect_named(l$tbl_series_files("ubr", "20261204"), c("manifest", "sites", "placement", "clock"))
  expect_error(l$tbl_series_files("nhg", "1"), "lacks a manifest")
  expect_match(l$tbl_segments_sql(c(3, 17107483, 3), "TRUE"), "IN \\(3, 17107483\\)")
})

test_that("the rule's inputs are the ones a run may read", {
  l <- local_tbl_lib()
  f <- withr::local_tempfile(fileext = ".txt")
  air <- paste0("inputs water_2002_2025_20261203.rds (md5 d759be610ebb9eae4e90988855ec7330), ",
                "air_2002_2025_20261203_cd0.6.13.rds (md5 b2456462ae805a8527e9a98172f8bb27)")
  good <- c("gsdd 0.3.0.9007", air)
  writeLines(good, f)
  v <- c(nhg = "15053907", ubr = "20261204")
  go <- function(frame = "df0de9be8a", versions = v, cd = "0.6.13", gsdd = "0.3.0.9007") {
    l$tbl_inputs_fixed(frame, f, versions, cd, gsdd)
  }
  expect_true(go())
  expect_true(go(versions = c(v, mor = "1")))   # a series wet gains later stays out
  expect_error(go("edfbc29809"), "names gauge frame df0de9be8a")
  expect_error(go(versions = replace(v, "ubr", "20270101")), "other versions")
  expect_error(go(versions = v["nhg"]), "other versions")
  expect_error(go(cd = "0.6.14"), "installed 0.6.14")
  expect_error(go(gsdd = "0.3.1"), "installed 0.3.1")
  # what the gauges' report says it read and computed with is held too
  writeLines(sub("cd0.6.13", "cd0.6.12", good), f)
  expect_error(go(), "read with 0.6.12")
  writeLines(sub("b2456462", "c2456462", good), f)
  expect_error(go(), "read with 0.6.13 c2456462")
  writeLines(sub("^gsdd .*", "gsdd 0.3.0.9006", good), f)
  expect_error(go(), "GSDD is gsdd 0.3.0.9007")
  # a tracked file of a series that moved under the same version
  writeLines(good, f)
  l$tbl_series_md5 <- "0"
  expect_error(go(), "changed since it was registered")
})

test_that("the rule's inputs are what the tree holds", {
  l <- local_tbl_lib()
  root <- testthat::test_path("..", "..")
  expect_identical(wet_logger_versions[names(l$tbl_series)], l$tbl_series)
  expect_identical(l$tbl_series_md5_of(), l$tbl_series_md5)
  txt <- readLines(file.path(root, "data/checks/temp_baseline.txt"))
  expect_true(all(c(paste("frame:", l$tbl_gauge_frame), paste("gsdd", l$tbl_gsdd)) %in% txt))
  expect_true(any(grepl(sprintf("_cd%s[.]rds [(]md5 %s[)]$", l$tbl_cd, l$tbl_gauge_air_md5), txt)))
})

test_that("air from another cube build than the gauges' is refused, year by year", {
  l <- local_tbl_lib()
  a <- data.frame(id = "x", date = as.Date(c("2020-01-01", "2020-01-02", "2021-01-01")), value = 1,
                  checksum = c("a", "a", "b"))
  g <- rbind(a, transform(a, id = "y"))
  expect_true(l$tbl_same_build(a, g))
  expect_error(l$tbl_same_build(transform(a, checksum = c("a", "a", "c")), g), "another cube build.* in 2021")
  expect_error(l$tbl_same_build(a[1:2, ], g), "in 2021")
  expect_error(l$tbl_same_build(transform(a, checksum = c("a", "z", "b")), g), "not of one known build")
  expect_error(l$tbl_same_build(transform(a, checksum = c("a", "a", NA)), g), "not of one known build")
})

test_that("inputs with a site missing, a day twice or another key are refused, and a warning stops a read", {
  l <- local_tbl_lib()
  placed <- data.frame(station_number = c("A", "B"))
  d <- as.Date("2020-01-01")
  ok <- list(key = "k", water = data.frame(station_number = c("A", "B"), date = d, t_mean_c = 1),
             air = data.frame(id = c("A", "B"), date = d, value = 1))
  expect_true(l$tbl_inputs_whole(ok, "k", placed))
  expect_error(l$tbl_inputs_whole(ok, "j", placed), "another run's")
  x <- ok
  x$water <- ok$water[1, ]
  expect_error(l$tbl_inputs_whole(x, "k", placed), "no water read for B")
  x$water <- ok$water[c(1, 2, 2), ]
  expect_error(l$tbl_inputs_whole(x, "k", placed), "twice")
  x <- ok
  x$air$value[2] <- NA
  expect_error(l$tbl_inputs_whole(x, "k", placed), "no air read for B")
  expect_identical(l$tbl_strict(1 + 1), 2)
  expect_error(l$tbl_strict(as.numeric("x")), "a warning while reading")
})

test_that("the stored gauge scores are held to the frame, the code and the committed report", {
  l <- local_tbl_lib()
  l$tb_committed <- function(f) TRUE
  fr <- toy_frame(l)
  fr$key <- "0123456789"
  gs <- toy_gauge_scores(l, fr, c(benchmark = 100, `blocked mean` = 400, `blocked regression` = 300,
                                  `blocked donor` = 310, `leakfree mean` = 400, `leakfree regression` = 300,
                                  `leakfree donor` = 310))
  st <- l$tbl_gauge_pool(gs)
  gs$frame <- fr$key
  gs$code <- "abc"
  gs$summary <- data.frame(run = names(st$statistic), gsdd_mae = unname(st$statistic))
  gs$verdict <- l$tb_verdict(st$scores, st$benchmark)
  f <- withr::local_tempfile(fileext = ".txt")
  said <- c(paste("frame:", fr$key), "code: abc",
            utils::capture.output(print(gs$summary, row.names = FALSE, digits = 3)), gs$verdict$text)
  writeLines(said, f)
  expect_equal(l$tbl_gauge_held(gs, fr, "abc", f), st)
  expect_error(l$tbl_gauge_held(gs, fr, "xyz", f), "another run's")
  expect_error(l$tbl_gauge_held(gs, list(key = "9999999999"), "abc", f), "another run's")
  writeLines(sub("300", "301", said), f)
  expect_error(l$tbl_gauge_held(gs, fr, "abc", f), "does not report the stored")
  writeLines(said, f)
  bad <- gs
  bad$scores$gsdd <- bad$scores$gsdd + 1
  expect_error(l$tbl_gauge_held(bad, fr, "abc", f), "not their own scores'")
  l$tb_committed <- function(f) FALSE
  expect_error(l$tbl_gauge_held(gs, fr, "abc", f), "not committed")
})

test_that("a code file that moves while it is loaded stops the run, whichever list names it", {
  l <- local_tbl_lib()
  tmp <- withr::local_tempdir()
  withr::local_dir(tmp)
  files <- c(l$tbl_code_files, l$tb_code_files)
  for (d in unique(dirname(files))) dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (f in files) writeLines(f, f)
  md5 <- unname(tools::md5sum(l$tbl_code_lib))
  tb <- function(lib_md5, envir) l$tb_code_md5()
  none <- function(envir) NULL
  ok <- l$tbl_code_load(md5, "x", load = none, tb_load = tb)
  expect_identical(ok, list(gauge = l$tb_code_md5(), logger = l$tbl_code_md5()))
  expect_identical(l$tbl_code_same(ok), ok)
  expect_error(l$tbl_code_load("0", "x", load = none, tb_load = tb), "between its hash and its source")
  for (f in c("scripts/temp_baseline_traits.R", "scripts/temp_fill_validate.R", "R/wet_bcenv.R")) {
    move <- function(envir) cat("moved\n", file = f, append = TRUE)
    expect_error(l$tbl_code_load(md5, "x", load = move, tb_load = tb), "changed while it was being loaded")
    expect_error(l$tbl_code_same(ok), "changed while this ran")
    writeLines(f, f)
  }
  expect_identical(l$tbl_code_same(ok), ok)
})

test_that("tbl_code_files is what the logger script sources, takes and reaches, less the gauges' own list", {
  testthat::skip_if_not_installed("codetools")
  l <- local_tbl_lib()
  root <- testthat::test_path("..", "..")
  own <- c("scripts/temp_baseline_loggers.R", "scripts/temp_baseline_loggers_lib.R",
           "scripts/temp_baseline_loggers_rule.R")
  ex <- stats::setNames(lapply(file.path(root, own), parse, keep.source = FALSE), own)
  listed <- function(d) sort(grep(d, l$tbl_code_files, value = TRUE), method = "radix")
  # the scripts: the script itself, and every path it or its lib sources or takes from
  scripts <- function(ex) {
    sort(setdiff(unique(c(own[1], unlist(lapply(ex, walk_scripts)))), l$tb_code_files), method = "radix")
  }
  expect_identical(scripts(ex), listed("^scripts/"))
  planted <- ex
  planted[[1]] <- c(planted[[1]], parse(text = 'tb_take("scripts/wb_cv_lib.R", "share_related", tk)'))
  expect_identical(setdiff(scripts(planted), listed("^scripts/")), "scripts/wb_cv_lib.R")
  # the package: the files of every wet object the three name, or that what they take names, reach
  file_of <- walk_wet_files(root)
  tk <- unlist(lapply(as.list(l$tk), function(o) if (is.function(o)) all.names(body(o))))
  r_files <- function(ex) {
    entry <- intersect(unique(c(unlist(lapply(ex, all.names)), tk)), names(file_of))
    # wet_md5_text() builds the md5 itself, so a change to it moves every md5: it needs no entry
    at <- file_of[setdiff(walk_wet(entry, file_of), "wet_md5_text")]
    sort(setdiff(unique(paste0("R/", at)), l$tb_code_files), method = "radix")
  }
  expect_identical(r_files(ex), listed("^R/"))
  planted <- ex
  planted[[2]] <- c(planted[[2]], parse(text = "f <- function() wet:::wet_zone_soft()"))
  expect_identical(setdiff(r_files(planted), listed("^R/")), "R/wet_zone_soft.R")
})

test_that("tbl_key moves with the script and every file of the package its reads go through", {
  testthat::skip_if_not_installed("codetools")
  l <- local_tbl_lib()
  root <- normalizePath(testthat::test_path("..", ".."))
  at <- withr::local_tempdir()
  for (f in c(l$tbl_code_files, grep("[.]csv$", list.files(file.path(root, "inst"), recursive = TRUE), value = TRUE))) {
    f <- if (file.exists(file.path(root, f))) f else file.path("inst", f)
    dir.create(dirname(file.path(at, f)), recursive = TRUE, showWarnings = FALSE)
    file.copy(file.path(root, f), file.path(at, f))
  }
  withr::local_dir(at)
  key <- l$tbl_key("q")
  expect_identical(l$tbl_key("q"), key)
  expect_false(l$tbl_key("r") == key)
  for (f in c("scripts/temp_baseline_loggers.R", grep("^R/", l$tbl_code_files, value = TRUE))) {
    was <- readLines(f)
    writeLines(c(was, "# moved"), f)
    expect_false(l$tbl_key("q") == key, label = f)
    file.copy(file.path(root, f), f, overwrite = TRUE)
  }
  expect_identical(l$tbl_key("q"), key)
})
