# The temperature download's tables (#425, scripts/temp_dataset_lib.R), on made-up sites and a toy
# network whose answers are worked out by hand. scripts/ is not in the installed package, so these
# run from the source tree only.

local_tds <- function() {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  e <- new.env()
  for (f in c("temp_baseline_lib.R", "temp_baseline_loggers_lib.R", "temp_kriging_network_lib.R", "temp_dataset_lib.R")) {
    sys.source(file.path(d, f), envir = e)
  }
  e
}

# ---- sources ------------------------------------------------------------------------------------
made_source <- function(id, sites, days = 3L) {
  list(source_id = id, what = "Made-up water temperature", licence = "Made up", credit = paste("Credit", id),
       url = "none", read_date = as.Date("2027-01-01"), read = function() {
         date <- as.Date("2020-05-01") + seq_len(days) - 1L
         list(
           sites = data.frame(id = sites, name = paste("Site", sites), kind = "logger", lon = -125, lat = 54,
                              test_group = "08AA", linear_feature_id = seq_along(sites), placed_by = "name",
                              not_placed = NA_character_, regulated = NA_character_, lake_outlet = NA, more = 1),
           water = data.frame(id = rep(sites, each = days), date = rep(date, length(sites)), t_mean_c = 5,
                              t_min_c = 4, t_max_c = 6, n_hours = 24L, status = "provisional"),
           air = data.frame(id = rep(sites, each = days), date = rep(date, length(sites)), t_air_c = 9)
         )
       })
}
# a source that gives no site, as the network's does
made_credit <- function() {
  s <- made_source("land", "x")
  s$read <- NULL
  s
}

test_that("sources bind to one table of sites and one of days, and a third is one more entry", {
  l <- local_tds()
  two <- list(made_source("b", c("B2", "B1")), made_source("a", "A1"), made_credit())
  g <- l$tds_gather(two)
  expect_identical(g$sites$id, c("A1", "B1", "B2"))
  expect_identical(g$sites$source, c("a", "b", "b"))
  expect_identical(names(g$sites), c(l$tds_read_cols$sites, "source"))
  expect_identical(nrow(g$water), 9L)
  expect_identical(g$source$source_id, c("b", "a", "land"))
  three <- l$tds_gather(c(two, list(made_source("c", "C1"))))
  expect_identical(three$sites$id, c("A1", "B1", "B2", "C1"))
  expect_identical(three$sites[three$sites$source != "c", ], g$sites)
  expect_identical(three$water[three$water$id != "C1", ], g$water)
  expect_identical(nrow(three$source), 4L)
})

test_that("a source with something missing or a site held twice stops the build and is named", {
  l <- local_tds()
  ok <- made_source("a", "A1")
  for (k in c("licence", "credit", "url", "read_date", "what")) {
    bad <- made_source("bad", "B1")
    bad[[k]] <- NULL
    expect_error(l$tds_gather(list(ok, bad)), paste("source bad has no", k))
  }
  bad <- made_source("bad", "B1")
  bad$credit <- ""
  expect_error(l$tds_gather(list(ok, bad)), "source bad has no credit")
  drop <- function(part, col) {
    s <- made_source("bad", "B1")
    r <- s$read()
    r[[part]][[col]] <- NULL
    s$read <- function() r
    s
  }
  expect_error(l$tds_gather(list(ok, drop("sites", "test_group"))), "source bad gives no sites test_group")
  expect_error(l$tds_gather(list(ok, drop("water", "n_hours"))), "source bad gives no water n_hours")
  expect_error(l$tds_gather(list(ok, drop("air", "t_air_c"))), "source bad gives no air t_air_c")
  expect_error(l$tds_gather(list(ok, made_source("bad", "A1"))), "A1 is in two sources: a, bad")
  expect_error(l$tds_gather(list(ok, made_source("bad", c("B1", "B1")))), "source bad lists B1 twice")
  expect_error(l$tds_gather(list(ok, made_source("a", "B1"))), "id of its own")
  stray <- made_source("bad", "B1")
  r <- stray$read()
  r$water$id[2] <- "B9"
  stray$read <- function() r
  expect_error(l$tds_gather(list(ok, stray)), "source bad has water for B9")
  r <- made_source("bad", "B1")$read()
  r$water$date[2] <- r$water$date[1]
  stray$read <- function() r
  expect_error(l$tds_gather(list(ok, stray)), "source bad repeats a day of water")
})

# ---- the network ----------------------------------------------------------------------------------
# Two rivers. 1 is the first's last reach; 2 and 3 flow into it; 4 and 5 into 2; 6 into 3, across a
# gap. 11 is the second's last reach, and 12 flows into it.
toy_network <- function() {
  data.frame(linear_feature_id = c(1, 2, 3, 4, 5, 6, 11, 12), downstream_id = c(NA, 1, 1, 2, 2, 3, NA, 11),
             downstream_method = c(NA, "node", "node", "node", "node", "line", NA, "node"))
}

test_that("each reach's end is where its water leaves the network, gaps crossed", {
  l <- local_tds()
  t <- toy_network()
  expect_identical(l$tds_ends(t), c(1, 1, 1, 1, 1, 1, 11, 11))
  o <- c(5, 8, 1, 3, 7, 2, 6, 4)
  expect_identical(l$tds_ends(t[o, ]), c(1, 1, 1, 1, 1, 1, 11, 11)[o])
  # a long river, whose path no small number of steps walks
  long <- data.frame(linear_feature_id = 1:1000, downstream_id = c(NA, 1:999))
  expect_identical(l$tds_ends(long), rep(1L, 1000))
})

test_that("a repeated reach, a step to nowhere and a loop of any length stop it", {
  l <- local_tds()
  t <- toy_network()
  expect_error(l$tds_ends(rbind(t, t[3, ])), "holds a reach twice")
  bad <- t
  bad$downstream_id[4] <- 99
  expect_error(l$tds_ends(bad), "does not hold: 99")
  for (n in c(1, 2, 3, 4, 5, 8)) {  # lengths a doubled step can and cannot come back to itself on
    ring <- data.frame(linear_feature_id = 100 + seq_len(n), downstream_id = 100 + c(seq_len(n)[-1], 1))
    expect_error(l$tds_ends(rbind(t[1:2], ring)), "holds a loop", info = n)
  }
})

# ---- what a holdout leaves out --------------------------------------------------------------------
# Sites on the toy network: LOW on reach 1, UP2 on 2, UP4 on 4 and its twin on the same reach, SIS on
# 3, a sister of 2; FAR on the other river; NONE with no reach. Codes as the atlas writes them: the
# river is 100, 2 and 4 are the tributary 100.500000, 3 the tributary 100.700000.
toy_sites <- function() {
  data.frame(
    id = c("LOW", "UP2", "UP4", "TWIN", "SIS", "FAR", "NONE"),
    linear_feature_id = c(1, 2, 4, 4, 3, 12, NA),
    wscode = c("100", "100.500000", "100.500000", "100.500000", "100.700000", "200", NA),
    localcode = c("100.100000", "100.500000", "100.500000.400000", "100.500000.400000", "100.700000", "200.300000", NA),
    test_group = c("08AA", "08AA", "08AB", "08AC", "08AD", "08AE", "08AE"),
    lon = c(-125, -125, -125, -125, -125.1, -120, NA), lat = c(54, 54.1, 54.2, 54.2, 54, 50, NA)
  )
}

test_that("sites are connected up and down a river and on one reach, not across to a sister", {
  l <- local_tds()
  skip_if_not_installed("codetools")
  s <- toy_sites()
  c1 <- l$tds_connected(s, toy_network())
  m <- c1$connected
  expect_true(isSymmetric(m))
  yes <- function(a) sort(colnames(m)[m[a, ] == "yes"])
  expect_identical(yes("LOW"), c("SIS", "TWIN", "UP2", "UP4"))
  expect_identical(yes("UP2"), c("LOW", "TWIN", "UP4"))
  expect_identical(yes("UP4"), c("LOW", "TWIN", "UP2"))  # its twin on the same reach too
  expect_identical(yes("SIS"), "LOW")
  expect_identical(yes("FAR"), character())
  expect_identical(unique(m["NONE", ]), "unknown")
  expect_identical(c1$codes_only, character())
  expect_identical(c1$walk_only, character())
})

test_that("a pair only the codes or only the walk connects is connected, and listed", {
  l <- local_tds()
  s <- toy_sites()
  s$wscode[5] <- "300"  # SIS coded as another river: only the walk sees it above LOW
  s$localcode[5] <- "300"
  a <- l$tds_connected(s, toy_network())
  expect_identical(a$connected["LOW", "SIS"], "yes")
  expect_identical(a$walk_only, "LOW-SIS")
  expect_identical(a$codes_only, character())
  t <- toy_network()
  t$downstream_id[2] <- 11  # reach 2 drains to the other river: only the codes see UP2 above LOW
  b <- l$tds_connected(toy_sites(), t)
  expect_identical(b$connected["LOW", "UP2"], "yes")
  expect_setequal(b$codes_only, c("LOW-UP2", "LOW-UP4", "LOW-TWIN"))
  # a reach with no watershed has no code, and is still walked
  s <- toy_sites()
  s$wscode[2] <- s$localcode[2] <- NA
  expect_identical(l$tds_connected(s, toy_network())$connected["UP2", "LOW"], "yes")
  s$linear_feature_id[6] <- 99
  expect_error(l$tds_connected(s, toy_network()), "not in the network")
})

test_that("the leave-out table holds every other site, and each holdout's rule reads from it", {
  l <- local_tds()
  testthat::skip_if_not_installed("sf")
  s <- toy_sites()
  km <- l$tds_km(s)
  out <- l$tds_leave_out(c("UP2", "FAR", "LOW"), s, l$tds_connected(s, toy_network())$connected, km)
  expect_identical(nrow(out), 18L)  # 3 scored, 6 others each
  expect_false(any(out$id == out$other_id))
  expect_identical(unique(out$id), c("FAR", "LOW", "UP2"))
  # a shared group; a group and its connected sites; an unknown one is left out of the second alone
  expect_identical(l$tds_left_out(out, "LOW", "blocked"), "UP2")
  expect_identical(sort(l$tds_left_out(out, "LOW", "leakfree")), c("NONE", "SIS", "TWIN", "UP2", "UP4"))
  expect_identical(sort(l$tds_left_out(out, "UP2", "leakfree")), c("LOW", "NONE", "TWIN", "UP4"))
  expect_identical(l$tds_left_out(out, "FAR", "blocked"), "NONE")
  expect_identical(l$tds_left_out(out, "FAR", "leakfree"), "NONE")
  expect_error(l$tds_left_out(out, "SIS", "blocked"), "not a scored site")
  # kilometres, by hand: a tenth of a degree of latitude is 11.1 km; none to a site with no location
  at <- function(a, b) out$km[out$id == a & out$other_id == b]
  expect_equal(at("LOW", "UP2"), 11.13, tolerance = 0.01)
  expect_identical(at("UP2", "LOW"), at("LOW", "UP2"))
  expect_identical(at("LOW", "NONE"), NA_real_)
  expect_error(l$tds_leave_out("XX", s, l$tds_connected(s, toy_network())$connected, km), "not a site")
  s$test_group[3] <- NA
  expect_error(l$tds_leave_out("LOW", s, l$tds_connected(s, toy_network())$connected, km), "no group")
})

# ---- flags ------------------------------------------------------------------------------------------
test_that("an edge day and a one-value season are flagged, and no value moves", {
  l <- local_tds()
  date <- seq(as.Date("2020-01-01"), as.Date("2021-12-31"), by = "day")
  w <- rbind(data.frame(id = "A", date = date), data.frame(id = "B", date = date))
  edge <- data.frame(station_number = c("A", "B"), date = as.Date(c("2020-06-10", "2020-06-10")))
  f <- l$tds_flags(w, edge, data.frame(station_number = "B", year = 2020L))
  expect_identical(which(f == "edge_day"), which(w$id == "A" & w$date == as.Date("2020-06-10")))
  one <- w$id == "B" & w$date >= as.Date("2020-03-01") & w$date <= as.Date("2020-11-30")
  expect_identical(which(f == "one_value_season"), which(one))  # its edge day among them
  expect_identical(sum(is.na(f)), nrow(w) - 1L - 275L)
  none <- data.frame(station_number = character(), year = integer())
  expect_true(all(is.na(l$tds_flags(w, edge[0, ], none))))
  edge$date[1] <- as.Date("2022-01-01")
  expect_error(l$tds_flags(w, edge, none), "not in the record: A 2022-01-01")
})

test_that("a gauge too short to screen, and a logger, say so", {
  l <- local_tds()
  s <- data.frame(id = c("08AA001", "08AA002", "NHG_1"), kind = c("gauge", "gauge", "logger"))
  expect_identical(l$tds_edge_screened(s, c("08AA001", "NHG_1")), c(TRUE, FALSE, FALSE))
})

# ---- scores -----------------------------------------------------------------------------------------
test_that("the statistic is the mean over sites of each site's mean error, not over seasons", {
  l <- local_tds()
  season <- data.frame(id = c("A", "A", "A", "B"), year = c(2018L, 2019L, 2020L, 2020L), gsdd_obs = 1000)
  pred <- data.frame(id = season$id, year = season$year, gsdd_pred = c(1010, 980, 1030, 900))
  # A misses by 10, 20 and 30, so 20; B by 100; their mean is 60, where the mean over seasons is 40
  expect_identical(l$tds_statistic(season, pred), 60)
  expect_identical(l$tds_statistic(season, pred[4:1, ]), 60)
  expect_error(l$tds_statistic(season, pred[-1, ]), "every scored season")
  pred$gsdd_pred[2] <- NA
  expect_error(l$tds_statistic(season, pred), "every scored season")
})

test_that("stored scores become a season table and a score table", {
  l <- local_tds()
  sc <- expand.grid(run = c("leakfree donor", "benchmark", "blocked mean"), year = c(2020L, 2019L),
                    station_number = c("B", "A"), stringsAsFactors = FALSE)
  sc$gsdd <- seq_len(nrow(sc))
  sc$rmse <- 1
  sc$bias <- 0
  sc$gsdd_obs <- ifelse(sc$station_number == "A", 10, 20) + sc$year
  t <- l$tds_scores(sc, "gauge")
  expect_identical(t$season$id, c("A", "A", "B", "B"))
  expect_identical(t$season$gsdd_obs, c(2029, 2030, 2039, 2040))
  expect_identical(t$score$holdout[1:3], c("own", "blocked", "leakfree"))
  expect_identical(t$score$candidate[1:3], c("own", "mean", "donor"))
  i <- sc$station_number == "B" & sc$year == 2019 & sc$run == "blocked mean"
  expect_identical(t$score$gsdd_pred[t$score$id == "B" & t$score$year == 2019 & t$score$holdout == "blocked"],
                   sc$gsdd[i])
  sc$gsdd_obs[1] <- 0
  expect_error(l$tds_scores(sc, "gauge"), "two observed values")
  sc$run[1] <- "leakfree"
  expect_error(l$tds_scores(sc, "gauge"), "not <holdout> <candidate>")
})

# ---- the dictionary and the files -------------------------------------------------------------------
toy_dictionary <- function() {
  data.frame(table = "t", column = c("id", "n", "x", "d", "ok"), type = c("string", "int32", "double", "date", "bool"),
             unit = NA, meaning = "made up")
}
toy_table <- function() {
  data.frame(id = c("a", "b"), n = c(1, NA), x = c(0.1, 2), d = as.Date(c("2020-01-01", NA)), ok = c(TRUE, NA))
}

test_that("a column missing, extra, out of order or of another type stops the write", {
  l <- local_tds()
  d <- toy_dictionary()
  t <- toy_table()
  expect_identical(l$tds_described(t, "t", d), t)
  expect_error(l$tds_described(t[-2], "t", d), "t lacks the column n")
  expect_error(l$tds_described(cbind(t, z = 1), "t", d), "does not describe: z")
  expect_error(l$tds_described(t[c(2, 1, 3:5)], "t", d), "another order")
  expect_error(l$tds_described(t, "u", d), "no table u")
  for (k in names(t)) {
    bad <- t
    bad[[k]] <- if (k == "id") 1 else "x"
    expect_error(l$tds_described(bad, "t", d), paste0("t.", k, " is not of the type"), fixed = TRUE, info = k)
  }
  t$n[1] <- 1.5
  expect_error(l$tds_described(t, "t", d), "t.n is not of the type int32", fixed = TRUE)
})

test_that("the shipped dictionary describes every column once, and one that does not is refused", {
  l <- local_tds()
  f <- testthat::test_path("..", "..", "inst", "extdata", "temp_dataset", "column.csv")
  d <- l$tds_dictionary(f)
  expect_identical(unique(d$table), c("station", "water_daily", "air_daily", "network", "test_season",
                                      "test_leave_out", "test_score", "source", "column"))
  expect_identical(d$column[d$table == "column"], names(d))
  expect_identical(d$column[d$table == "source"], l$tds_source_cols)
  expect_false(any(grepl("[^ -~]", unlist(d[!is.na(d)]))))
  tmp <- withr::local_tempfile(fileext = ".csv")
  write <- function(x) utils::write.csv(x, tmp, row.names = FALSE, na = "")
  for (k in c("meaning", "type")) {
    bad <- d
    bad[[k]][4] <- NA
    write(bad)
    expect_error(l$tds_dictionary(tmp), "does not describe station.source", fixed = TRUE)
  }
  write(rbind(d, d[7, ]))
  expect_error(l$tds_dictionary(tmp), "once, with a type")
})

test_that("a table is written with the dictionary's types, the same bytes each time", {
  l <- local_tds()
  testthat::skip_if_not_installed("arrow")
  a <- withr::local_tempdir()
  b <- withr::local_tempdir()
  f <- l$tds_write(toy_table(), "t", toy_dictionary(), a)
  g <- l$tds_write(toy_table(), "t", toy_dictionary(), b)
  expect_identical(unname(tools::md5sum(f)), unname(tools::md5sum(g)))
  back <- arrow::read_parquet(f, as_data_frame = FALSE)
  expect_identical(vapply(back$schema$fields, function(x) x$type$ToString(), ""),
                   c("string", "int32", "double", "date32[day]", "bool"))
  expect_equal(as.data.frame(back), toy_table())
})

test_that("the zip and the manifest are the same bytes whenever they are made", {
  l <- local_tds()
  testthat::skip_if(Sys.which("zip") == "")
  testthat::skip_if_not(getRversion() >= "4.5.0", "tools::sha256sum() came with R 4.5")
  made <- lapply(1:2, function(i) {
    d <- withr::local_tempdir(.local_envir = parent.frame(2))
    writeLines("one", file.path(d, "README.md"))
    writeBin(as.raw(1:50), file.path(d, "t.parquet"))
    Sys.setFileTime(file.path(d, "t.parquet"), Sys.time() - 1e5 * i)
    l$tds_manifest(d, c("README.md", "t.parquet"), c(NA, 2))
    z <- l$tds_zip(d, c("README.md", "manifest.json", "t.parquet"), file.path(d, "all.zip"))
    list(dir = d, md5 = unname(tools::md5sum(c(z, file.path(d, "manifest.json")))))
  })
  expect_identical(made[[1]]$md5, made[[2]]$md5)
  m <- jsonlite::read_json(file.path(made[[1]]$dir, "manifest.json"))
  expect_identical(vapply(m$files, `[[`, "", "name"), c("README.md", "t.parquet"))
  expect_null(m$files[[1]]$rows)
  expect_identical(m$files[[2]]$rows, 2L)
  expect_identical(m$version, "v1")
  expect_identical(utils::unzip(file.path(made[[1]]$dir, "all.zip"), list = TRUE)$Name,
                   c("README.md", "manifest.json", "t.parquet"))
})
