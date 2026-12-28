# scripts/departure_site_lib.R's joined gauges (#316): scripts/ is not shipped, so these run
# under devtools::test() only
site_env <- function() {
  f <- testthat::test_path("..", "..", "scripts", "departure_site_lib.R")
  testthat::skip_if_not(file.exists(f), "scripts/ is not in the installed package")
  e <- new.env()
  sys.source(f, envir = e)
  e
}
rows <- function(id, from, n, source = "hydat", q = 1) {
  data.frame(station_number = id, date = as.Date(from) + seq_len(n) - 1, q_m3s = q, symbol = NA_character_,
             source = source, status = if (source == "hydat") "approved" else "unchecked")
}

test_that("a joined gauge's rows are its approved days then the provincial ones; every other gauge is unchanged", {
  e <- site_env()
  daily <- rbind(rows("08AA001", "2000-01-01", 5), rows("08JC017", "2000-01-01", 3), rows("08ZZ001", "2000-01-01", 4))
  joined <- data.frame(station_number = "08JC0002", hydat_number = "08JC017")
  got <- NULL
  read <- function(stations, hydat, to, sources) {
    got <<- list(stations = stations, sources = sources)
    warning("gap between sources, left unfilled: 08JC017")
    rbind(rows("08JC017", "2000-01-01", 3), rows("08JC017", "2001-01-01", 2, "bcenv", 9))
  }
  expect_no_warning(d <- e$site_joined_daily(daily, joined, "h", read))
  expect_equal(got, list(stations = "08JC017", sources = c("hydat", "bcenv")))
  expect_equal(d$station_number, rep(c("08AA001", "08JC017", "08ZZ001"), c(5, 5, 4)))
  expect_equal(d[d$station_number != "08JC017", ], daily[daily$station_number != "08JC017", ], ignore_attr = TRUE)
  expect_equal(d$q_m3s[d$station_number == "08JC017"], c(1, 1, 1, 9, 9))
})

test_that("a joined gauge whose provincial read fails, or changes its approved days, stops the run", {
  e <- site_env()
  daily <- rows("08JC017", "2000-01-01", 3)
  joined <- data.frame(station_number = "08JC0002", hydat_number = "08JC017")
  failed <- function(...) {
    warning("source \"bcenv\" skipped: no snapshot")
    daily
  }
  expect_error(e$site_joined_daily(daily, joined, "h", failed), "record failed")
  expect_error(e$site_joined_daily(daily, joined, "h", function(...) daily), "no provincial day")
  other <- function(...) rbind(rows("08JC017", "2000-01-01", 3, q = 2), rows("08JC017", "2001-01-01", 2, "bcenv"))
  expect_error(e$site_joined_daily(daily, joined, "h", other), "not HYDAT's")
  twice <- function(...) rbind(daily, rows("08JC017", "2000-01-03", 1, "bcenv"))
  expect_error(e$site_joined_daily(daily, joined, "h", twice), "held twice")
})

test_that("only a gauge a provincial station continues is joined", {
  e <- site_env()
  expect_equal(e$site_joined(c("08KE014", "08JC017"))$hydat_number, "08JC017")
  expect_equal(nrow(e$site_joined(c("08KE014", "08EE013"))), 0)
})

test_that("a series made from another provincial record of its joined gauges is refused", {
  testthat::skip_if_not(dir.exists(testthat::test_path("..", "..", "scripts")), "scripts/ is not in the installed package")
  withr::local_dir(testthat::test_path("..", ".."))
  e <- new.env()
  sys.source(file.path("scripts", "departure_site_lib.R"), envir = e)
  x <- list(box_gauges = c("08KE014", "08JC017"), joined = e$site_joined_key(c("08KE014", "08JC017")))
  expect_named(x$joined, c("snapshot", "join_table", "lib"))
  expect_true(e$site_joined_current(x, "f"))
  for (k in names(x$joined)) {
    y <- x
    y$joined[[k]] <- "other"
    expect_error(e$site_joined_current(y, "f"), "another provincial record")
  }
  # read before the join was: no key, though the box holds a joined gauge; and a series that says neither
  expect_error(e$site_joined_current(x["box_gauges"], "f"), "another provincial record")
  expect_error(e$site_joined_current(list(), "f"), "another provincial record")
  # a box with no joined gauge has no key
  expect_true(e$site_joined_current(list(box_gauges = "08EE013", joined = NULL), "f"))
})

test_that("the key names the lib a run sourced, not the one on disk when it is called", {
  testthat::skip_if_not(dir.exists(testthat::test_path("..", "..", "scripts")), "scripts/ is not in the installed package")
  d <- withr::local_tempdir()
  dir.create(file.path(d, "scripts"))
  f <- file.path(d, "scripts", "departure_site_lib.R")
  file.copy(testthat::test_path("..", "..", "scripts", "departure_site_lib.R"), f)
  withr::local_dir(d)
  ran <- new.env()
  sys.source(f, envir = ran)
  cat("# an edit made during the run\n", file = f, append = TRUE)
  x <- list(box_gauges = "08JC017", joined = ran$site_joined_key("08JC017"))
  now <- new.env()
  sys.source(f, envir = now)
  expect_error(now$site_joined_current(x, "f"), "another provincial record")
  expect_true(ran$site_joined_current(x, "f"))
})

test_that("a snow series fitted to another site series is refused", {
  e <- site_env()
  f <- withr::local_tempfile(fileext = ".rds")
  saveRDS(1, f)
  s <- list(site_series = unname(tools::md5sum(f)))
  expect_true(e$site_snow_current(s, f))
  saveRDS(2, f)
  expect_error(e$site_snow_current(s, f), "another")
  expect_error(e$site_snow_current(list(), f), "another")
})
