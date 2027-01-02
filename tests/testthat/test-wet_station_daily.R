test_that("HYDAT daily flows unpivot to one row per station-day that has a value", {
  h <- local_hydat()
  d <- wet_station_daily("08AA001", h, sources = "hydat")
  expect_named(d, c("station_number", "date", "q_m3s", "symbol", "source", "status"))
  expect_s3_class(d$date, "Date")
  # 1980-1984 is 1827 days; July 1984 lost days 20-31 and March 1982 days 1-5
  expect_equal(nrow(d), 1827 - 12 - 5)
  expect_false(anyNA(d$q_m3s))
  expect_false(any(d$date %in% as.Date(sprintf("1984-07-%02d", 20:31))))
  # flow equals the month number
  expect_equal(d$q_m3s, as.numeric(format(d$date, "%m")))
  expect_true(all(d$source == "hydat") && all(d$status == "approved"))
  expect_false(is.unsorted(d$date))
})

test_that("days past the end of a month never appear, leap days do", {
  h <- local_hydat()
  # a value on 30 February 1983, a day that does not exist (real HYDAT leaves
  # it NULL, so only this test carries it)
  con <- DBI::dbConnect(RSQLite::SQLite(), h)
  DBI::dbExecute(con, "UPDATE DLY_FLOWS SET FLOW30 = 99
                       WHERE STATION_NUMBER = '08AA001' AND YEAR = 1983 AND MONTH = 2")
  DBI::dbDisconnect(con)
  d <- wet_station_daily("08AA001", h, sources = "hydat")
  feb <- d[format(d$date, "%m") == "02", ]
  expect_equal(as.vector(table(format(feb$date, "%Y"))), c(29, 28, 28, 28, 29))
  expect_false(99 %in% d$q_m3s)
})

test_that("HYDAT symbols are carried per day", {
  h <- local_hydat()
  d <- wet_station_daily("08AA001", h, sources = "hydat")
  ice <- d$symbol %in% "B"
  expect_equal(d$date[ice], seq(as.Date("1981-01-01"), as.Date("1981-01-31"), by = "day"))
  expect_equal(d$date[d$symbol %in% "E"], as.Date("1983-06-15"))
  expect_equal(sum(!is.na(d$symbol)), 32)
})

test_that("from and to bound the dates, and stations come back in order", {
  h <- local_hydat()
  expect_warning(
    d <- wet_station_daily(c("08AA004", "08AA001"), h, from = "1982-12-30", to = "1983-01-02",
                           sources = "hydat"),
    "no flow found for: 08AA004")
  # the seasonal station has no winter record
  expect_equal(unique(d$station_number), "08AA001")
  expect_equal(d$date, seq(as.Date("1982-12-30"), as.Date("1983-01-02"), by = "day"))
  e <- wet_station_daily("08AA004", h, sources = "hydat")
  expect_equal(range(e$date), as.Date(c("1980-05-01", "1984-10-31")))
})

test_that("a station with no record returns zero rows of the same shape", {
  h <- local_hydat()
  expect_warning(d <- wet_station_daily("08ZZ999", h, sources = "hydat"), "08ZZ999")
  expect_equal(nrow(d), 0)
  expect_named(d, c("station_number", "date", "q_m3s", "symbol", "source", "status"))
  expect_s3_class(d$date, "Date")
})

test_that("HYDAT rows that all fall outside from/to give zero rows, not an error", {
  h <- local_hydat()
  expect_warning(d <- wet_station_daily("08AA001", h, from = "1984-12-31", to = "1984-12-31",
                                        sources = "hydat"), NA)
  expect_equal(nrow(d), 1)
  # 1984 rows are read for the year, but 08AA004 has none on this day
  w <- capture_warnings(e <- wet_station_daily("08AA004", h, from = "1984-12-31",
                                               to = "1984-12-31", sources = "hydat"))
  expect_false(any(grepl("skipped", w)))
  expect_match(w, "no flow found", all = FALSE)
  expect_equal(nrow(e), 0)
})

test_that("bad inputs are refused", {
  h <- local_hydat()
  expect_error(wet_station_daily(character(), h, sources = "hydat"), "stations")
  expect_error(wet_station_daily(NA_character_, h, sources = "hydat"), "stations")
  expect_error(wet_station_daily("08AA001", h, sources = "hydat", from = "1984-01-01",
                                 to = "1983-01-01"), "from")
  expect_error(wet_station_daily("08AA001", h, sources = "nope"), "sources")
})

# Both network readers fail unless a test says otherwise.
local_offline <- function(env = parent.frame()) {
  local_mocked_bindings(
    wet_provisional_daily = function(...) stop("no network in tests"),
    wet_realtime_daily = function(...) stop("no network in tests"),
    .env = env)
}

# Each station's sources come in chain order, each starting after the one before
# it ends, and no station-day comes twice. With `held` (station_number, date,
# source: each source's own days, as a stand-in or a probe gives them), a source
# whose first returned day is not the first day it holds after the one before it
# ends has skipped days at the seam. A gap where the next source holds nothing
# passes: the reader leaves it unfilled and warns about it.
expect_chained <- function(d, held = NULL) {
  chain <- c("hydat", "provisional", "realtime", "bcwatertool", "hakai", "bcenv")
  bad <- character()
  twice <- duplicated(d[c("station_number", "date")])
  if (any(twice)) bad <- c(bad, sprintf("%s repeats %s", d$station_number[twice], d$date[twice]))
  other <- setdiff(d$source, chain)
  if (length(other)) bad <- c(bad, paste("not a chained source:", paste(other, collapse = ", ")))
  for (st in unique(d$station_number)) {
    x <- d[d$station_number == st, ]
    srcs <- chain[chain %in% x$source]
    for (i in seq_along(srcs)[-1]) {
      end <- max(x$date[x$source == srcs[i - 1]])
      first <- min(x$date[x$source == srcs[i]])
      if (first <= end) {
        bad <- c(bad, sprintf("%s: %s starts %s, before %s ends %s", st, srcs[i], first, srcs[i - 1], end))
      }
      if (!is.null(held)) {
        h <- held$date[held$station_number == st & held$source == srcs[i] & held$date > end]
        if (length(h) && first > min(h)) {
          bad <- c(bad, sprintf("%s: %s skips its held days from %s to %s", st, srcs[i], min(h), first - 1))
        }
      }
    }
  }
  testthat::expect(!length(bad), paste(utils::head(bad, 5), collapse = "; "))
  invisible(d)
}

eccc_rows <- function(station, dates, q, hour = 8, approval = "Provisional/Provisoire") {
  data.frame(station_number = station,
             date = as.POSIXct(paste(dates, sprintf("%02d:00:00", hour)), tz = "UTC"),
             q_m3s = q, symbol = NA_character_, approval = approval)
}

test_that("ECCC timestamps become the day they describe, and status follows Approval", {
  d <- eccc_rows("08AA001", c("2025-03-01", "2025-03-02"), c(1, 2), hour = c(8, 7),
                 approval = c("Provisional/Provisoire", "Final/Finales"))
  e <- wet_eccc_daily(d, "provisional")
  expect_equal(e$date, as.Date(c("2025-03-01", "2025-03-02")))
  expect_equal(e$status, c("provisional", "approved"))
  expect_equal(e$source, c("provisional", "provisional"))
})

test_that("an ECCC approval that is not final stays provisional", {
  d <- eccc_rows("08AA001", c("2025-03-01", "2025-03-02", "2025-03-03"), 1,
                 approval = c("Final/Finales", NA, "Something new"))
  expect_equal(wet_eccc_daily(d, "provisional")$status, c("approved", "provisional", "provisional"))
  expect_named(wet_eccc_daily(d[0, ], "provisional"), names(wet_daily_empty()))
})

test_that("a trailing HYDAT month with only an impossible day does not move HYDAT's end", {
  h <- local_hydat()
  local_offline()
  con <- DBI::dbConnect(RSQLite::SQLite(), h)
  row <- DBI::dbGetQuery(con, "SELECT * FROM DLY_FLOWS WHERE STATION_NUMBER = '08AA001'
                               AND YEAR = 1984 AND MONTH = 2")
  row$YEAR <- 1985L
  row[sprintf("FLOW%d", 1:31)] <- NA_real_
  row$FLOW30 <- 5
  DBI::dbAppendTable(con, "DLY_FLOWS", row)
  DBI::dbDisconnect(con)
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    days <- as.character(seq(as.Date("1984-12-20"), as.Date("1985-01-10"), by = "day"))
    wet_eccc_daily(eccc_rows("08AA001", days, 100), "provisional")
  })
  d <- wet_station_daily("08AA001", h, sources = c("hydat", "provisional"))
  expect_false(any(duplicated(d$date)))
  expect_equal(min(d$date[d$source == "provisional"]), as.Date("1985-01-01"))
})

test_that("provisional flows continue HYDAT and never fill a hole inside it", {
  h <- local_hydat()
  local_offline()
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    days <- c(as.character(as.Date("1984-07-25")),
              as.character(seq(as.Date("1984-12-20"), as.Date("1985-01-10"), by = "day")))
    wet_eccc_daily(eccc_rows("08AA001", days, 100), "provisional")
  })
  d <- wet_station_daily("08AA001", h, to = "1985-01-10", sources = c("hydat", "provisional"))
  expect_false(as.Date("1984-07-25") %in% d$date)
  dec <- d[d$date >= as.Date("1984-12-20") & d$date <= as.Date("1984-12-31"), ]
  expect_true(all(dec$source == "hydat") && all(dec$q_m3s == 12))
  jan <- d[d$date >= as.Date("1985-01-01"), ]
  expect_equal(jan$date, seq(as.Date("1985-01-01"), as.Date("1985-01-10"), by = "day"))
  expect_true(all(jan$source == "provisional") && all(jan$status == "provisional"))
})

test_that("a window inside a HYDAT hole still gets no provisional flow there", {
  h <- local_hydat()
  local_offline()
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    days <- c("1984-07-25", as.character(seq(as.Date("1984-12-20"), as.Date("1985-01-10"),
                                             by = "day")))
    wet_eccc_daily(eccc_rows("08AA001", days, 100), "provisional")
  })
  # the whole window sits in July 1984, where HYDAT lost days 20-31
  d <- wet_station_daily("08AA001", h, from = "1984-07-01", to = "1984-07-31",
                         sources = c("hydat", "provisional"))
  expect_false(as.Date("1984-07-25") %in% d$date)
  # the internal cutoff attribute does not reach the result
  p <- wet_station_daily("08AA001", h, to = "1985-01-10", sources = "provisional")
  expect_null(attr(p, "last"))
  expect_true(all(d$source == "hydat"))
})

test_that("a gauge the archive never reads above 0 gives no provisional flow, in any window", {
  h <- local_hydat()
  local_offline()
  days <- as.character(seq(as.Date("1985-01-01"), as.Date("1985-01-10"), by = "day"))
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    d <- rbind(eccc_rows("08AA001", days, 0), eccc_rows("08AA004", days, c(0, 0, 3, rep(0, 7))))
    wet_eccc_daily(d[d$station_number %in% stations, ], "provisional")
  })
  # after HYDAT: the federal record stands, and no zero follows it
  d <- wet_station_daily("08AA001", h, to = "1985-01-10", sources = c("hydat", "provisional"))
  expect_equal(max(d$date), as.Date("1984-12-31"))
  # alone: no flow found, not a dry river
  expect_warning(e <- wet_station_daily("08AA001", h, sources = "provisional"), "no flow found for: 08AA001")
  expect_equal(nrow(e), 0)
  # a stream with flow on one day keeps its zeros, even in a window that holds only zeros
  k <- wet_station_daily("08AA004", h, sources = "provisional")
  expect_equal(k$q_m3s, c(0, 0, 3, rep(0, 7)))
  w <- wet_station_daily("08AA004", h, from = "1985-01-05", to = "1985-01-07", sources = "provisional")
  expect_equal(w$q_m3s, c(0, 0, 0))
})

test_that("an approved zero is kept, whatever the rest of the record reads", {
  h <- local_hydat()
  local_offline()
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    wet_eccc_daily(rbind(eccc_rows("08AA001", "1985-01-01", 0, approval = "Final/Finales"),
                         eccc_rows("08AA001", "1985-01-02", 0)), "provisional")
  })
  d <- wet_station_daily("08AA001", h, sources = "provisional")
  expect_equal(d$date, as.Date("1985-01-01"))
  expect_equal(d$status, "approved")
})

test_that("real-time does not bring an all-zero gauge's zeros back, and a failed archive read judges nothing", {
  h <- local_hydat()
  feed <- function(q) function(station, from, to) {
    wet_eccc_daily(eccc_rows(station, as.character(Sys.Date() - 5:3), q), "realtime")
  }
  zeros <- function(stations) wet_eccc_daily(eccc_rows("08AA001", as.character(Sys.Date() - 30:11), 0), "provisional")
  src <- c("provisional", "realtime")
  local_mocked_bindings(wet_provisional_daily = zeros, wet_realtime_daily = feed(0))
  expect_warning(d <- wet_station_daily("08AA001", h, sources = src), "no flow found")
  expect_equal(nrow(d), 0)
  # a day the feed reads above 0 is flow
  local_mocked_bindings(wet_realtime_daily = feed(c(0, 2, 0)))
  d <- wet_station_daily("08AA001", h, sources = src)
  expect_equal(d$q_m3s, 2)
  # the archive not read: the feed's zeros are returned as read
  local_mocked_bindings(wet_provisional_daily = function(...) stop("no network in tests"), wet_realtime_daily = feed(0))
  expect_warning(d <- wet_station_daily("08AA001", h, sources = src), "\"provisional\" skipped")
  expect_equal(d$q_m3s, c(0, 0, 0))
})

test_that("real-time never fills a provisional hole before a window's end", {
  h <- local_hydat()
  local_offline()
  called <- FALSE
  local_mocked_bindings(
    wet_provisional_daily = function(stations) {
      days <- as.character(Sys.Date() - c(30:20, 17:11))
      wet_eccc_daily(eccc_rows("08AA001", days, 5), "provisional")
    },
    wet_realtime_daily = function(station, from, to) {
      called <<- TRUE
      wet_eccc_daily(eccc_rows(station, as.character(seq(from, to, by = "day")), 7), "realtime")
    })
  # the window ends inside the provisional hole (days 19-18 before today)
  d <- wet_station_daily("08AA001", h, from = Sys.Date() - 30, to = Sys.Date() - 18,
                         sources = c("provisional", "realtime"))
  expect_false(called)
  expect_true(all(d$source == "provisional"))
})

test_that("real-time starts the day after the last earlier source and stops before today", {
  h <- local_hydat()
  local_offline()
  got <- NULL
  local_mocked_bindings(
    wet_provisional_daily = function(stations) {
      wet_eccc_daily(eccc_rows("08AA001", as.character(Sys.Date() - 30:11), 5), "provisional")
    },
    wet_realtime_daily = function(station, from, to) {
      got <<- list(station = station, from = from, to = to)
      wet_eccc_daily(eccc_rows(station, as.character(seq(from, to, by = "day")), 7), "realtime")
    })
  d <- suppressWarnings(wet_station_daily("08AA001", h, from = Sys.Date() - 30,
                                          to = Sys.Date() + 5))
  expect_equal(got$from, Sys.Date() - 10)
  expect_equal(got$to, Sys.Date() - 1)
  expect_equal(max(d$date), Sys.Date() - 1)
  expect_equal(sum(d$source == "realtime"), 10)
})

test_that("real-time alone still gets Dates when nothing came before it", {
  h <- local_hydat()
  local_offline()
  got <- NULL
  local_mocked_bindings(wet_realtime_daily = function(station, from, to) {
    got <<- from
    wet_daily_empty()
  })
  suppressWarnings(wet_station_daily("08AA001", h, sources = "realtime"))
  expect_s3_class(got, "Date")
  expect_equal(got, Sys.Date() - 540)
})

test_that("a gap at a seam between sources is warned about and left unfilled", {
  h <- local_hydat()
  local_offline()
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    wet_eccc_daily(eccc_rows("08AA001", c("1985-01-05", "1985-01-06"), 100), "provisional")
  })
  expect_warning(
    d <- wet_station_daily("08AA001", h, to = "1985-01-06", sources = c("hydat", "provisional")),
    "08AA001 1985-01-01 to 1985-01-04 \\(hydat -> provisional\\)")
  expect_equal(nrow(d[d$source == "provisional", ]), 2)
  # a window starting inside the gap still hears about it
  expect_warning(
    wet_station_daily("08AA001", h, from = "1985-01-02", to = "1985-01-06",
                      sources = c("hydat", "provisional")),
    "1985-01-01 to 1985-01-04")
  # one wholly after it does not
  expect_no_warning(wet_station_daily("08AA001", h, from = "1985-01-05", to = "1985-01-06",
                                      sources = c("hydat", "provisional")))
})

test_that("a window starting inside a real-time hole reports no seam gap", {
  h <- local_hydat()
  local_offline()
  t0 <- Sys.Date()
  local_mocked_bindings(
    wet_provisional_daily = function(stations) {
      wet_eccc_daily(eccc_rows("08AA001", as.character(t0 - 90:60), 5), "provisional")
    },
    wet_realtime_daily = function(station, from, to) {
      days <- c(t0 - 59:40, t0 - 29:1)
      days <- days[days >= from & days <= to]
      wet_eccc_daily(eccc_rows(station, as.character(days), 7), "realtime")
    })
  expect_no_warning(wet_station_daily("08AA001", h, sources = c("provisional", "realtime")))
  expect_no_warning(d <- wet_station_daily("08AA001", h, from = t0 - 35,
                                           sources = c("provisional", "realtime")))
  expect_equal(min(d$date), t0 - 29)
})

test_that("holes inside one source are not warned about", {
  h <- local_hydat()
  expect_no_warning(wet_station_daily("08AA004", h, sources = "hydat"))
})

test_that("a failing source is skipped with a warning and the rest returned", {
  h <- local_hydat()
  local_offline()
  expect_warning(
    d <- wet_station_daily("08AA001", h, to = "1990-01-01", sources = c("hydat", "provisional")),
    "source \"provisional\" skipped: no network in tests")
  expect_true(all(d$source == "hydat"))
  expect_equal(max(d$date), as.Date("1984-12-31"))
})

test_that("a station with no flow anywhere is named in a warning", {
  h <- local_hydat()
  expect_warning(d <- wet_station_daily(c("08AA001", "08ZZ999"), h, sources = "hydat"),
                 "no flow found for: 08ZZ999")
  expect_equal(unique(d$station_number), "08AA001")
})

# Stand-in provisional and real-time records for 08AA001, whose HYDAT ends on
# 1984-12-31: each holds days before the source ahead of it ends, which the
# reader must cut, and the provisional one has a hole of its own.
chain_held <- function(t0 = Sys.Date()) {
  pv <- c(seq(as.Date("1984-12-20"), as.Date("1985-01-10"), by = "day"), t0 - 600:20)
  rt <- t0 - 560:1
  rbind(data.frame(station_number = "08AA001", date = pv, source = "provisional"),
        data.frame(station_number = "08AA001", date = rt, source = "realtime"))
}

local_chain_stand_ins <- function(held, env = parent.frame()) {
  local_mocked_bindings(
    wet_provisional_daily = function(stations) {
      p <- held[held$source == "provisional", ]
      wet_eccc_daily(eccc_rows("08AA001", as.character(p$date), 5), "provisional")
    },
    wet_realtime_daily = function(station, from, to) {
      r <- held$date[held$source == "realtime" & held$date >= from & held$date <= to]
      wet_eccc_daily(eccc_rows(station, as.character(r), 7), "realtime")
    },
    .env = env)
}

test_that("a whole stand-in chain is chained: no source repeats or skips a held day", {
  h <- local_hydat()
  held <- chain_held()
  local_chain_stand_ins(held)
  d <- wet_station_daily("08AA001", h)
  expect_equal(unique(d$source), c("hydat", "provisional", "realtime"))
  held <- rbind(held, data.frame(station_number = "08AA001", date = d$date[d$source == "hydat"], source = "hydat"))
  expect_chained(d, held)
  expect_equal(min(d$date[d$source == "provisional"]), as.Date("1985-01-01"))
  expect_equal(min(d$date[d$source == "realtime"]), Sys.Date() - 19)
})

test_that("the chaining check fails on a repeated day, an early start and a skipped held day", {
  h <- local_hydat()
  held <- chain_held()
  local_chain_stand_ins(held)
  d <- wet_station_daily("08AA001", h)
  held <- rbind(held, data.frame(station_number = "08AA001", date = d$date[d$source == "hydat"], source = "hydat"))
  # the reader refuses a repeated day itself, so the repeating chain is built by hand
  rep_day <- d[d$date == as.Date("1985-01-01"), ]
  rep_day$source <- "hydat"
  expect_failure(expect_chained(rbind(d, rep_day)), "repeats 1985-01-01")
  # provisional starting on a day HYDAT also ends after, without repeating one
  early <- d
  early$source[early$date == as.Date("1984-12-30")] <- "provisional"
  expect_failure(expect_chained(early), "provisional starts 1984-12-30, before hydat ends 1984-12-31")
  # provisional's first held day after HYDAT ends, dropped at the seam
  skip1 <- d[d$date != as.Date("1985-01-01"), ]
  expect_success(expect_chained(skip1))
  expect_failure(expect_chained(skip1, held), "provisional skips its held days from 1985-01-01 to 1985-01-01")
  # a gap the next source does not hold is not a skip
  expect_success(expect_chained(skip1, held[held$date != as.Date("1985-01-01"), ]))
  expect_failure(expect_chained(transform(d, source = ifelse(source == "realtime", "other", source))),
                 "not a chained source: other")
})

test_that("live: Buck Creek runs from HYDAT through provisional to real-time", {
  skip_on_cran()
  skip_on_ci()
  skip_if_offline()
  skip_if_not_installed("duckdb")
  skip_if_not_installed("tidyhydat")
  # needs a HYDAT that reaches the provisional archive's start (2024-10);
  # tidyhydat's default copy may be older, so the release is pinned
  h <- local_hydat_pinned("20261019")
  w <- character()
  d <- withCallingHandlers(wet_station_daily("08EE013", h, from = "2024-01-01"), warning = function(cnd) {
    w <<- c(w, conditionMessage(cnd))
    invokeRestart("muffleWarning")
  })
  # tidyhydat::realtime_ws() stops with this message when the feed holds no day
  # in the range asked; the reader turns it into a skipped-source warning. Any
  # other skipped source is a fault.
  empty <- "No data exists for this station query"
  skipped <- grep("skipped", w, value = TRUE)
  fault <- skipped[!(startsWith(skipped, "source \"realtime\" skipped") & grepl(empty, skipped, fixed = TRUE))]
  expect_equal(fault, character())
  expect_true(all(c("hydat", "provisional") %in% d$source))
  expect_chained(d)
  # the feed as wet_realtime_daily() reads it, from the day after the last day
  # the archive holds (and within the feed's reach) to yesterday
  last <- max(d$date[d$source != "realtime"])
  start <- max(Sys.Date() - 540, last + 1)
  # just after the archive's refresh it can hold yesterday already: then the feed has no day to add,
  # and none may have come back
  if (start > Sys.Date() - 1) {
    expect_false("realtime" %in% d$source)
    skip(paste0("the provisional archive already holds ", last, ", so the real-time feed has no day to add"))
  }
  probe <- tryCatch({
    p <- tidyhydat::realtime_ws(station_number = "08EE013", parameters = 6, start_date = start,
                                end_date = Sys.Date() - 1)
    p <- p[!is.na(p$Value), ]
    data.frame(station_number = "08EE013", date = unique(as.Date(p$Date, tz = "UTC")), source = "realtime")
  }, error = function(e) e)
  if (!"realtime" %in% d$source) {
    if (inherits(probe, "error") && grepl(empty, conditionMessage(probe), fixed = TRUE)) {
      skip(paste0("ECCC's real-time feed holds nothing after ", last,
                  ", the provisional archive's last day for 08EE013"))
    }
    if (inherits(probe, "error")) stop("real-time probe failed: ", conditionMessage(probe))
    if (!nrow(probe)) skip(paste0("ECCC's real-time feed holds no flow after ", last, " for 08EE013"))
    fail(paste0("the real-time feed holds ", nrow(probe), " days after ", last, ", and none came back"))
  } else {
    if (inherits(probe, "error")) stop("real-time probe failed: ", conditionMessage(probe))
    expect_chained(d, probe)
    expect_gt(max(d$date), Sys.Date() - 10)
  }
})

# The provincial reader and registry stood in for: 08ZZ0001 is a provincial station.
local_bcenv_stub <- function(env = parent.frame()) {
  calls <- new.env()
  calls$daily <- list()
  local_mocked_bindings(
    wet_bcenv_stations = function(snapshot) data.frame(station_number = c("08ZZ0001", "08ZZ0002")),
    wet_bcenv_daily = function(stations, snapshot) {
      calls$daily[[length(calls$daily) + 1]] <- stations
      data.frame(station_number = "08ZZ0001", date = as.Date("2020-06-02") + 0:2, q_m3s = c(2, 3, 4),
                 symbol = NA_character_, source = "bcenv", status = c("provisional", "unchecked", "provisional"))
    },
    .env = env)
  calls
}

test_that("a call with HYDAT numbers alone opens neither registry nor either reader", {
  h <- local_hydat()
  local_mocked_bindings(wet_bcenv_stations = function(...) stop("registry opened"),
                        wet_bcenv_daily = function(...) stop("provincial reader called"),
                        wet_bcwatertool_stations = function(...) stop("Tool registry opened"),
                        wet_bcwatertool_daily = function(...) stop("Tool reader called"))
  w <- capture_warnings(d <- wet_station_daily("08AA001", h, sources = c("hydat", "bcenv", "bcwatertool")))
  expect_length(w, 0)
  expect_true(all(d$source == "hydat"))
})

test_that("a provincial number is read from the provincial source, and never asked of the federal ones", {
  h <- local_hydat()
  calls <- local_bcenv_stub()
  asked <- character()
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    asked <<- c(asked, stations)
    wet_daily_empty()
  })
  d <- wet_station_daily(c("08AA001", "08ZZ0001"), h, to = NULL, sources = c("hydat", "provisional", "bcenv"))
  expect_equal(asked, "08AA001")
  expect_equal(calls$daily, list("08ZZ0001"))
  p <- d[d$station_number == "08ZZ0001", ]
  expect_equal(p$q_m3s, c(2, 3, 4))
  expect_true(all(p$source == "bcenv"))
  expect_equal(p$status, c("provisional", "unchecked", "provisional"))
  expect_equal(unique(d$station_number), c("08AA001", "08ZZ0001"))
})

test_that("from and to trim provincial days too; a number in neither source is warned about", {
  h <- local_hydat()
  calls <- local_bcenv_stub()
  expect_warning(d <- wet_station_daily(c("08ZZ0001", "XX0001"), h, from = "2020-06-03", sources = "bcenv"),
                 "no flow found for: XX0001")
  expect_equal(d$date, as.Date(c("2020-06-03", "2020-06-04")))
  # only numbers in the registry reach the reader
  expect_equal(calls$daily, list("08ZZ0001"))
})

test_that("without \"bcenv\" a provincial number gets no flow, and the reader is not called", {
  h <- local_hydat()
  local_mocked_bindings(wet_bcenv_stations = function(...) stop("registry opened"),
                        wet_bcenv_daily = function(...) stop("provincial reader called"))
  expect_warning(d <- wet_station_daily("08ZZ0001", h, sources = "hydat"), "no flow found for: 08ZZ0001")
  expect_equal(nrow(d), 0)
})

test_that("a failing provincial source is skipped with a warning", {
  h <- local_hydat()
  local_mocked_bindings(wet_bcenv_stations = function(...) stop("no registry here"))
  w <- capture_warnings(d <- wet_station_daily(c("08AA001", "08ZZ0001"), h, sources = c("hydat", "bcenv")))
  expect_match(w, "source \"bcenv\" skipped: no registry here", all = FALSE)
  expect_true(all(d$source == "hydat"))
})

test_that("live: Deep Creek's provincial record is read from the pinned snapshot", {
  skip_if_not_installed("duckdb")
  tryCatch(wet_bcenv(), wet_bcenv_unavailable = function(e) skip(conditionMessage(e)))
  d <- wet_station_daily("08EE0001", sources = "bcenv", to = NULL)
  expect_gt(nrow(d), 500)
  expect_true(all(d$source == "bcenv") && all(d$status %in% c("provisional", "unchecked")))
  expect_false(anyDuplicated(d$date) > 0)
  s <- wet_station_list()
  expect_equal(range(d$date), c(s$first[s$station_number == "08EE0001"], s$last[s$station_number == "08EE0001"]))
})

# A HYDAT join table (#227) stood in for, with the shipped files' provenance
# unless a test overrides it; every other extdata file is the shipped one.
join_row <- function(station_number, hydat_number, joined = TRUE, registry = NULL, days = NULL, rules = NULL,
                     regulation = NULL) {
  md5 <- function(f) unname(tools::md5sum(wet_station_sources_path(f)))
  data.frame(station_number = station_number, hydat_number = hydat_number, joined = joined,
             bcenv_snapshot = "20261028",
             bcenv_registry_md5 = if (is.null(registry)) md5("bcenv_20261028_hydat.csv") else registry,
             bcenv_days = if (is.null(days)) wet_bcenv_days_key("20261028") else days,
             bcenv_read = if (is.null(rules)) wet_bcenv_read_key() else rules,
             regulation_md5 = if (is.null(regulation)) md5("regulation_20261028.csv") else regulation)
}

local_join_table <- function(rows, env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  real <- wet_station_sources_path
  if (!is.null(rows)) utils::write.csv(rows, file.path(dir, "hydat_join_20261028.csv"), row.names = FALSE, na = "")
  local_mocked_bindings(wet_station_sources_path = function(f) {
    if (!startsWith(f, "hydat_join_")) return(real(f))
    p <- file.path(dir, f)
    if (file.exists(p)) p else ""
  }, .env = env)
}

# Provincial 08ZZ0001 continues 08AA001, whose HYDAT ends on 1984-12-31; its days
# start before that, and `start` moves its first day.
local_join_bcenv <- function(env = parent.frame(), start = as.Date("1984-12-20")) {
  calls <- new.env()
  calls$daily <- list()
  calls$stations <- 0L
  local_mocked_bindings(
    wet_bcenv_stations = function(snapshot) {
      calls$stations <- calls$stations + 1L
      data.frame(station_number = c("08ZZ0001", "08ZZ0002"))
    },
    wet_bcenv_daily = function(stations, snapshot) {
      calls$daily[[length(calls$daily) + 1]] <- stations
      days <- seq(start, as.Date("1985-01-10"), by = "day")
      d <- data.frame(station_number = "08ZZ0001", date = days, q_m3s = 50, symbol = NA_character_, source = "bcenv",
                      status = rep_len(c("provisional", "unchecked"), length(days)))
      d[d$station_number %in% stations, ]
    },
    wet_provisional_daily = function(...) stop("no network in tests"),
    wet_realtime_daily = function(...) stop("no network in tests"),
    .env = env)
  calls
}

test_that("a joined gauge's record continues with the provincial days after its federal end", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08AA001"))
  calls <- local_join_bcenv()
  d <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv"))
  j <- d[d$source == "bcenv", ]
  expect_equal(j$date, seq(as.Date("1985-01-01"), as.Date("1985-01-10"), by = "day"))
  expect_true(all(j$station_number == "08AA001"))
  expect_true(all(j$status %in% c("provisional", "unchecked")) && "unchecked" %in% j$status)
  expect_true(all(is.na(j$symbol)))
  expect_equal(max(d$date[d$source == "hydat"]), as.Date("1984-12-31"))
  held <- data.frame(station_number = "08AA001", date = seq(as.Date("1984-12-20"), as.Date("1985-01-10"), by = "day"),
                     source = "bcenv")
  expect_chained(d, held)
  # HYDAT numbers alone: the provincial registry is never opened, one reader call
  expect_equal(calls$stations, 0L)
  expect_equal(calls$daily, list("08ZZ0001"))
  # the provincial number still reads under its own number, all its days, in the same one call
  calls$daily <- list()
  b <- wet_station_daily(c("08AA001", "08ZZ0001"), h, to = NULL, sources = c("hydat", "bcenv"))
  expect_equal(calls$daily, list("08ZZ0001"))
  expect_equal(range(b$date[b$station_number == "08ZZ0001"]), as.Date(c("1984-12-20", "1985-01-10")))
  expect_equal(b[b$station_number == "08AA001", ], d, ignore_attr = TRUE)
})

test_that("there is no join without both \"hydat\" and \"bcenv\", or without a federal day", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08AA001"))
  calls <- local_join_bcenv()
  expect_true(all(wet_station_daily("08AA001", h, to = NULL, sources = "hydat")$source == "hydat"))
  expect_warning(none <- wet_station_daily("08AA001", h, to = NULL, sources = "bcenv"), "no flow found for: 08AA001")
  expect_equal(nrow(none), 0)
  expect_length(calls$daily, 0)
  # a federal day from the archive is not enough without "hydat"
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    wet_eccc_daily(eccc_rows("08AA001", as.character(as.Date("1984-12-25") + 0:6), 100), "provisional")
  })
  p <- wet_station_daily("08AA001", h, to = NULL, sources = c("provisional", "bcenv"))
  expect_true(all(p$source == "provisional"))
  expect_length(calls$daily, 0)
  # HYDAT failing: no federal day, so the whole provincial record is not put under the gauge
  local_mocked_bindings(wet_hydat_daily = function(...) stop("HYDAT unreadable"))
  w <- capture_warnings(f <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv")))
  expect_match(w, "source \"hydat\" skipped", all = FALSE)
  expect_match(w, "no flow found for: 08AA001", all = FALSE)
  expect_equal(nrow(f), 0)
  expect_length(calls$daily, 0)
})

test_that("the join keeps only a gauge with a federal row, and only days after its last", {
  d <- data.frame(station_number = "08ZZ0001", date = as.Date("1984-12-30") + 0:3, q_m3s = 1, symbol = NA_character_,
                  source = "bcenv", status = "provisional")
  joins <- data.frame(station_number = "08ZZ0001", hydat_number = "08AA001")
  prior <- data.frame(station_number = "08AA001", date = as.Date("1984-12-31"), q_m3s = 2, symbol = NA_character_,
                      source = "hydat", status = "approved")
  x <- wet_hydat_join_days(d, joins, prior)
  expect_equal(x$date, as.Date(c("1985-01-01", "1985-01-02")))
  expect_equal(unique(x$station_number), "08AA001")
  expect_equal(nrow(wet_hydat_join_days(d, joins, prior[0, ])), 0)
  prior$station_number <- "08AA004"
  expect_equal(nrow(wet_hydat_join_days(d, joins, prior)), 0)
})

test_that("a joined gauge HYDAT lacks is not continued", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08ZZ999"))
  local_join_bcenv()
  expect_warning(d <- wet_station_daily("08ZZ999", h, to = NULL, sources = c("hydat", "bcenv")),
                 "no flow found for: 08ZZ999")
  expect_equal(nrow(d), 0)
})

test_that("the joined days are the same with and without \"provisional\"", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08AA001"))
  local_join_bcenv()
  without <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv"))
  # an archive whose days all fall inside HYDAT's record: all cut
  local_mocked_bindings(wet_provisional_daily = function(stations) {
    wet_eccc_daily(eccc_rows("08AA001", as.character(as.Date("1984-12-25") + 0:6), 100), "provisional")
  })
  with <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "provisional", "bcenv"))
  expect_identical(with, without)
})

test_that("a pair that did not join is not joined", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08AA001", joined = FALSE))
  calls <- local_join_bcenv()
  d <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv"))
  expect_true(all(d$source == "hydat"))
  expect_length(calls$daily, 0)
})

test_that("a stale or conflicting join table is refused for a number in it, and ignored for others", {
  h <- local_hydat()
  local_join_bcenv()
  ask <- function(st) wet_station_daily(st, h, to = NULL, sources = c("hydat", "bcenv"))
  bad <- list(registry = join_row("08ZZ0001", "08AA001", registry = strrep("0", 32)),
              days = join_row("08ZZ0001", "08AA001", days = "0000000000_v2"),
              rules = join_row("08ZZ0001", "08AA001", rules = "0000000000"),
              regulation = join_row("08ZZ0001", "08AA001", regulation = strrep("0", 32)),
              twice = rbind(join_row("08ZZ0001", "08AA001"), join_row("08ZZ0002", "08AA001")),
              two = rbind(join_row("08ZZ0001", "08AA001"), join_row("08ZZ0001", "08AA004")))
  msg <- c(registry = "another station registry", days = "another provincial days", rules = "another provincial day rules",
           regulation = "another regulation status", twice = "the HYDAT station 08AA001 to two provincial stations",
           two = "the provincial station 08ZZ0001 to two HYDAT stations")
  for (k in names(bad)) {
    local({
      local_join_table(bad[[k]])
      expect_error(ask("08AA001"), msg[[k]], class = "wet_registry_conflict")
      expect_no_warning(d <- ask("08AA002"))
      expect_true(all(d$source == "hydat"))
    })
  }
})

test_that("no join table means no joins, and no warning", {
  h <- local_hydat()
  local_join_table(NULL)
  calls <- local_join_bcenv()
  expect_no_warning(d <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv")))
  expect_true(all(d$source == "hydat"))
  expect_length(calls$daily, 0)
  expect_equal(nrow(wet_hydat_joins("20261028", "08AA001")), 0)
})

test_that("from and to trim the joined days, and a seam gap is warned about", {
  h <- local_hydat()
  local_join_table(join_row("08ZZ0001", "08AA001"))
  local_join_bcenv(start = as.Date("1985-01-05"))
  expect_warning(d <- wet_station_daily("08AA001", h, to = NULL, sources = c("hydat", "bcenv")),
                 "08AA001 1985-01-01 to 1985-01-04 \\(hydat -> bcenv\\)")
  expect_equal(min(d$date[d$source == "bcenv"]), as.Date("1985-01-05"))
  expect_no_warning(w <- wet_station_daily("08AA001", h, from = "1985-01-06", to = "1985-01-08",
                                           sources = c("hydat", "bcenv")))
  expect_equal(w$date, as.Date("1985-01-06") + 0:2)
  expect_true(all(w$source == "bcenv" & w$station_number == "08AA001"))
})

test_that("the day rules' key follows the bound, the hours a day needs and the faulty days", {
  k <- wet_bcenv_read_key()
  expect_match(k, "^[0-9a-f]{10}$")
  local({
    local_mocked_bindings(wet_bcenv_bound = replace(wet_bcenv_bound, ".default", 1))
    expect_false(identical(wet_bcenv_read_key(), k))
  })
  # and the days left out as a gauge's fault
  expect_identical(wet_bcenv_read_key(), k)
  local_mocked_bindings(wet_bcenv_faults = transform(wet_bcenv_faults, to = "2023-04-26"))
  expect_false(identical(wet_bcenv_read_key(), k))
})

test_that("the shipped join table is valid and joins each gauge to the station at its site", {
  j <- wet_hydat_joins(wet_bcenv_snapshot)
  expect_equal(j$station_number, c("08JC0002", "08NH0001"))
  expect_equal(j$hydat_number, c("08JC017", "08NJ168"))
  reg <- wet_bcenv_stations(wet_bcenv_snapshot)
  expect_equal(reg$hydat_site[match(j$station_number, reg$station_number)], j$hydat_number)
  expect_equal(wet_hydat_joins(wet_bcenv_snapshot, "08NJ168")$station_number, "08NH0001")
  expect_equal(nrow(wet_hydat_joins(wet_bcenv_snapshot, "08EE013")), 0)
})

test_that("live: Five Mile Creek's HYDAT record continues with the provincial station's years", {
  skip_on_cran()
  skip_if_not_installed("duckdb")
  skip_if_not_installed("tidyhydat")
  tryCatch(wet_bcenv(), wet_bcenv_unavailable = function(e) skip(conditionMessage(e)))
  h <- local_hydat_pinned("20260717")
  expect_warning(d <- wet_station_daily("08NJ168", h, to = NULL, sources = c("hydat", "bcenv")),
                 "08NJ168 2015-07-22 to 2016-07-28 \\(hydat -> bcenv\\)")
  expect_equal(max(d$date[d$source == "hydat"]), as.Date("2015-07-21"))
  p <- d[d$source == "bcenv", ]
  expect_gt(nrow(p), 2000)
  expect_true(all(p$station_number == "08NJ168"))
  expect_true(all(p$status %in% c("provisional", "unchecked")))
  expect_true(all(format(p$date, "%Y") >= "2016"))
  own <- wet_station_daily("08NH0001", sources = "bcenv", to = NULL)
  expect_equal(p[c("date", "q_m3s", "status")], own[c("date", "q_m3s", "status")], ignore_attr = TRUE)
  # the days the gauge read too high (#321) are missing under both numbers, the days either side kept
  for (x in list(p, own)) {
    expect_false(any(x$date >= as.Date("2021-01-02") & x$date <= as.Date("2023-04-25")))
    expect_true(all(as.Date(c("2021-01-01", "2023-04-26")) %in% x$date))
  }
  expect_chained(d)
})

# The Water Tool's registry and reader stood in for, beside a provincial
# registry: TST1 is a Tool station of its own; 4601 continues provincial
# 08ZZ0001 (whose record begins 2021-10-01) and 4602 continues 08ZZ0002 (no
# hour in the provincial files).
local_bcwatertool_stub <- function(env = parent.frame(), prov_first = as.Date(c("2021-10-02", NA))) {
  calls <- new.env()
  calls$daily <- list()
  local_mocked_bindings(
    wet_bcenv_stations = function(snapshot) data.frame(station_number = c("08ZZ0001", "08ZZ0002"), first = prov_first),
    wet_bcenv_daily = function(stations, snapshot) {
      data.frame(station_number = "08ZZ0001", date = as.Date("2021-10-01") + 0:1, q_m3s = c(7, 8),
                 symbol = NA_character_, source = "bcenv", status = "provisional")
    },
    wet_bcwatertool_stations = function(snapshot = "20261028") {
      data.frame(station_number = c("4601", "4602", "TST1"), continues = c("08ZZ0001", "08ZZ0002", NA),
                 continues_before = as.Date(c("2021-10-01", NA, NA)), bcenv_snapshot = "20261028",
                 bcenv_days = wet_bcenv_days_key("20261028"))
    },
    wet_bcwatertool_daily = function(stations, ...) {
      calls$daily[[length(calls$daily) + 1]] <- stations
      d <- data.frame(station_number = rep(c("4601", "4602", "TST1"), each = 3),
                      date = as.Date(c("2015-11-09", "2015-11-10", "2021-10-01", "2015-01-01", "2015-01-02",
                                       "2015-01-03", "2020-06-01", "2020-06-02", "2020-06-03")),
                      q_m3s = 1:9, symbol = NA_character_, source = "bcwatertool", status = "provisional")
      d[d$station_number %in% stations, ]
    },
    .env = env)
  calls
}

test_that("a Water Tool number is read from the Tool's source under its own number", {
  h <- local_hydat()
  calls <- local_bcwatertool_stub()
  d <- wet_station_daily(c("08AA001", "TST1"), h, to = NULL, sources = c("hydat", "bcwatertool"))
  expect_equal(calls$daily, list("TST1"))
  t <- d[d$station_number == "TST1", ]
  expect_equal(t$q_m3s, 7:9)
  expect_true(all(t$source == "bcwatertool"))
})

test_that("a provincial station's record is continued by the Tool gauge at its site, before it begins only", {
  h <- local_hydat()
  calls <- local_bcwatertool_stub()
  w <- capture_warnings(d <- wet_station_daily("08ZZ0001", h, to = NULL, sources = c("bcenv", "bcwatertool")))
  expect_equal(calls$daily, list("4601"))
  expect_equal(d$date, as.Date(c("2015-11-09", "2015-11-10", "2021-10-01", "2021-10-02")))
  expect_equal(d$source, c("bcwatertool", "bcwatertool", "bcenv", "bcenv"))
  expect_equal(d$q_m3s, c(1, 2, 7, 8))
  expect_true(all(d$station_number == "08ZZ0001"))
  # the years between the two publishers are a gap between sources
  expect_match(w, "gap between sources.*08ZZ0001 2015-11-11 to 2021-09-30 \\(bcwatertool -> bcenv\\)", all = FALSE)
  # the cut is where the provincial record begins, from the registry, whichever sources are asked;
  # not the provincial first complete day (2021-10-02 here), which would read the province's own partial day
  d2 <- wet_station_daily("08ZZ0001", h, to = NULL, sources = "bcwatertool")
  expect_equal(d2$date, as.Date(c("2015-11-09", "2015-11-10")))
})

test_that("a provincial station the province's files hold no hour of takes all its continuing gauge's days", {
  h <- local_hydat()
  calls <- local_bcwatertool_stub()
  d <- wet_station_daily("08ZZ0002", h, to = NULL, sources = "bcwatertool")
  expect_equal(d$q_m3s, 4:6)
  expect_true(all(d$station_number == "08ZZ0002"))
})

test_that("a continuing gauge's own number gets nothing, and without \"bcwatertool\" there is no chain", {
  h <- local_hydat()
  calls <- local_bcwatertool_stub()
  expect_warning(d <- wet_station_daily("4601", h, to = NULL, sources = "bcwatertool"), "no flow found for: 4601")
  expect_equal(nrow(d), 0)
  local_mocked_bindings(wet_bcwatertool_stations = function(...) stop("Tool registry opened"))
  d <- wet_station_daily("08ZZ0001", h, to = NULL, sources = "bcenv")
  expect_true(all(d$source == "bcenv"))
})

test_that("a provincial number no Tool gauge continues never calls the Tool's reader", {
  h <- local_hydat()
  local_bcwatertool_stub()
  local_mocked_bindings(
    wet_bcwatertool_stations = function(...) {
      data.frame(station_number = "TST1", continues = NA_character_, continues_before = as.Date(NA),
                 bcenv_snapshot = "20261028",
                 bcenv_days = wet_bcenv_days_key("20261028"))
    },
    wet_bcwatertool_daily = function(...) stop("Tool reader called"))
  w <- capture_warnings(d <- wet_station_daily("08ZZ0001", h, to = NULL))
  expect_false(any(grepl("skipped", w)))
  expect_true(all(d$source == "bcenv"))
})

test_that("a number held by both registries is refused, not skipped", {
  h <- local_hydat()
  local_bcwatertool_stub()
  local_mocked_bindings(
    wet_bcwatertool_stations = function(...) {
      data.frame(station_number = "08ZZ0001", continues = NA_character_, bcenv_snapshot = "20261028",
                 bcenv_days = wet_bcenv_days_key("20261028"))
    })
  expect_error(wet_station_daily("TST1", h, sources = "bcwatertool"), "both hold 08ZZ0001",
               class = "wet_registry_conflict")
  expect_error(wet_station_list(), "both hold 08ZZ0001")
})

test_that("the Tool registry is read only beside the provincial snapshot it was built against", {
  h <- local_hydat()
  local_bcwatertool_stub()
  w <- capture_warnings(d <- wet_station_daily(c("08AA001", "TST1"), h, sources = c("hydat", "bcwatertool"),
                                               snapshot = "20991231"))
  expect_match(w, "built against the provincial snapshot 20261028, not 20991231", all = FALSE)
  expect_true(all(d$source == "hydat"))
  expect_error(wet_station_list("bcwatertool", snapshot = "20991231"), "built against the provincial snapshot")
})

test_that("a Tool registry built on other provincial days is refused", {
  h <- local_hydat()
  local_bcwatertool_stub()
  key <- wet_bcenv_days_key("20261028")
  local_mocked_bindings(
    wet_bcwatertool_stations = function(...) {
      data.frame(station_number = "TST1", continues = NA_character_, continues_before = as.Date(NA),
                 bcenv_snapshot = "20261028", bcenv_days = key)
    },
    wet_bcenv_days_key = function(snapshot) "0000000000_v9")
  w <- capture_warnings(d <- wet_station_daily("TST1", h, sources = "bcwatertool"))
  expect_match(w, "built on the provincial days .* not 0000000000_v9", all = FALSE)
  expect_equal(nrow(d), 0)
})

test_that("a station-day two sources both give is refused, not counted twice", {
  h <- local_hydat()
  local_bcwatertool_stub()
  local_mocked_bindings(
    wet_bcwatertool_stations = function(...) {
      data.frame(station_number = "4601", continues = "08ZZ0001", continues_before = as.Date("2021-10-02"),
                 bcenv_snapshot = "20261028", bcenv_days = wet_bcenv_days_key("20261028"))
    })
  expect_error(wet_station_daily("08ZZ0001", h, to = NULL, sources = c("bcenv", "bcwatertool")),
               "two sources give one station-day, such as 08ZZ0001 on 2021-10-01 \\(bcenv, bcwatertool\\)")
})

test_that("a failing Tool source is skipped with a warning", {
  h <- local_hydat()
  local_bcwatertool_stub()
  local_mocked_bindings(wet_bcwatertool_daily = function(...) stop("no Tool cache here"))
  w <- capture_warnings(d <- wet_station_daily(c("08AA001", "TST1"), h, sources = c("hydat", "bcwatertool")))
  expect_match(w, "source \"bcwatertool\" skipped: no Tool cache here", all = FALSE)
  expect_true(all(d$source == "hydat"))
})

test_that("live: Rosewall Creek's provincial record is continued by BC Conservation Foundation's years", {
  skip_if_not_installed("duckdb")
  tryCatch({
    wet_bcenv()
    reg <- wet_bcwatertool_stations()
    wet_bcwatertool(reg$id[reg$station_number == "4602"])
  }, wet_snapshot_unavailable = function(e) skip(conditionMessage(e)))
  d <- suppressWarnings(wet_station_daily("08HB0008", sources = c("bcenv", "bcwatertool"), to = NULL))
  s <- wet_station_list()
  r <- s[s$station_number == "08HB0008", ]
  first <- min(d$date[d$source == "bcenv"])
  expect_true(all(d$date[d$source == "bcwatertool"] < first))
  expect_equal(format(range(d$date[d$source == "bcwatertool"]), "%Y"), c("2012", "2015"))
  expect_equal(min(d$date), r$first)
  expect_match(r$credit, "; days before 2021-09-30: Data from BC Conservation Foundation", fixed = TRUE)
})

# Hakai's package and registry stood in for, beside a provincial registry:
# WTS9001 continues provincial 08ZZ0001, whose record begins 2021-10-01; the
# Tool's registry holds TST1 alone. The fixture's hours end at their label,
# in PST: 2015-01-01 is 24 accepted hours of 1 m^3/s; 2015-01-02 has one
# estimated hour, one SVD hour (dropped) and 22 more, so 23 hours of 2;
# 2015-01-03 has 19 hours; 2015-01-04 is far above the 08K bound; and
# 2021-10-01 to 2021-10-02 fall on and after the cut. With `own`, WTS9002, a
# watershed of its own, adds 2015-01-01: 24 hours of 5 m^3/s, one of them with
# no Qrate ("NA", dropped), so 23 hours.
hakai_fixture <- function(flag_extra = NULL, own = FALSE, qrate_extra = NULL) {
  hrs <- function(day, n = 24) format(as.POSIXct(paste(day, "00:00"), tz = "UTC") + 3600 * seq_len(n),
                                      "%Y-%m-%dT%H:%M:%SZ")
  t <- c(hrs("2015-01-01"), hrs("2015-01-02"), hrs("2015-01-03", 19), hrs("2015-01-04"), hrs("2021-10-01"),
         hrs("2021-10-02"))
  q <- rep(c(1, 2, 3, 1000, 3, 3), c(24, 24, 19, 24, 24, 24))
  flag <- rep("AV", length(t))
  flag[25] <- "EV: noisy data corrected"
  flag[26] <- "SVD: sensor out of water"
  flag[30] <- "AV:EV:10/12 AV:2/12 EV"
  if (!is.null(flag_extra)) flag[1] <- flag_extra
  x <- data.frame(Watershed = "WTS9001", Datetime = t, Qlevel = "2", Qflag = flag, Qrate = as.character(q))
  if (!is.null(qrate_extra)) x$Qrate[1] <- qrate_extra
  if (own) {
    o <- data.frame(Watershed = "WTS9002", Datetime = hrs("2015-01-01"), Qlevel = "2", Qflag = "AV",
                    Qrate = rep("5", 24))
    o$Qrate[3] <- "NA"
    x <- rbind(x, o)
  }
  x$Qrate_min <- x$Qrate
  x$Qrate_max <- x$Qrate
  f <- tempfile(fileext = ".csv")
  utils::write.csv(x, f, row.names = FALSE, quote = FALSE)
  f
}

hakai_registry <- function(continues = "08ZZ0001", days = wet_bcenv_days_key("20261028"), own = FALSE) {
  r <- data.frame(station_number = "WTS9001", watershed = "9001", name = "Test Watershed 9001", lon = -128,
                  lat = 51.6, continues = continues, continues_before = as.Date("2021-10-01"),
                  first = as.Date("2015-01-01"), last = as.Date("2015-01-02"), licence = "CC-BY 4.0",
                  credit = "Hakai test credit", bcenv_snapshot = "20261028", bcenv_days = days)
  if (own) {
    r <- rbind(r, data.frame(station_number = "WTS9002", watershed = "9002", name = "Test Watershed 9002",
                             lon = -128.1, lat = 51.7, continues = NA_character_, continues_before = as.Date(NA),
                             first = as.Date("2015-01-01"), last = as.Date("2015-01-01"), licence = "CC-BY 4.0",
                             credit = "Hakai test credit", bcenv_snapshot = "20261028", bcenv_days = days))
  }
  r
}

local_hakai_stub <- function(env = parent.frame(), file = hakai_fixture(), registry = hakai_registry()) {
  calls <- new.env()
  calls$daily <- list()
  local_mocked_bindings(
    wet_bcenv_stations = function(snapshot) data.frame(station_number = c("08ZZ0001", "08ZZ0002")),
    wet_bcenv_daily = function(stations, snapshot) {
      data.frame(station_number = "08ZZ0001", date = as.Date("2021-10-01") + 0:1, q_m3s = c(7, 8),
                 symbol = NA_character_, source = "bcenv", status = "provisional")
    },
    wet_bcwatertool_stations = function(snapshot = "20261028") {
      data.frame(station_number = "TST1", continues = NA_character_, continues_before = as.Date(NA),
                 bcenv_snapshot = "20261028", bcenv_days = wet_bcenv_days_key("20261028"))
    },
    wet_bcwatertool_daily = function(stations, ...) wet_daily_empty(),
    wet_hakai_stations = function(version = "8318556d2baf") registry,
    wet_hakai = function(...) {
      calls$daily[[length(calls$daily) + 1]] <- "read"
      file
    },
    .env = env)
  calls
}

test_that("a provincial station's record is continued by Hakai's days before it begins, under its number", {
  h <- local_hydat()
  local_hakai_stub()
  w <- capture_warnings(d <- wet_station_daily("08ZZ0001", h, to = NULL))
  expect_equal(d$date, as.Date(c("2015-01-01", "2015-01-02", "2021-10-01", "2021-10-02")))
  expect_equal(d$source, c("hakai", "hakai", "bcenv", "bcenv"))
  expect_true(all(d$station_number == "08ZZ0001"))
  # the PST day of the hours labelled 01:00 to the next 00:00; the SVD hour left out
  expect_equal(d$q_m3s[1:2], c(1, 2))
  # every hour accepted at level 2 is approved; an estimated or mixed hour makes the day provisional
  expect_equal(d$status[1:2], c("approved", "provisional"))
  # the years between the package and the provincial record are a gap between sources
  expect_match(w, "gap between sources.*08ZZ0001 2015-01-03 to 2021-09-30 \\(hakai -> bcenv\\)", all = FALSE)
})

test_that("Hakai's days follow the hours rule and the 08K bound", {
  local_hakai_stub()
  d <- wet_hakai_daily("WTS9001")
  # 2015-01-03 has 19 hours; 2015-01-04 sits far above 205.26 times the median complete day
  expect_false(any(d$date %in% as.Date(c("2015-01-03", "2015-01-04"))))
  expect_true(all(as.Date(c("2015-01-01", "2015-01-02", "2021-10-01")) %in% d$date))
  h <- wet_hakai_hours(hakai_fixture(), "WTS9001")
  expect_equal(sum(as.Date(h$label - 3600, tz = "UTC") == as.Date("2015-01-02")), 23)
  expect_true(as.Date("2015-01-04") %in% wet_hakai_shape(wet_hakai_days(h), bound = Inf)$date)
})

test_that("a Hakai quality code wet does not know is refused, not read", {
  expect_error(wet_hakai_hours(hakai_fixture("XQ: unknown"), "WTS9001"), "a quality code wet does not know")
  expect_error(wet_hakai_hours(hakai_fixture("no code here"), "WTS9001"), "carries no quality code")
})

test_that("a provincial station two publishers continue is refused, not skipped", {
  h <- local_hydat()
  local_hakai_stub()
  local_mocked_bindings(
    wet_bcwatertool_stations = function(snapshot = "20261028") {
      data.frame(station_number = "4601", continues = "08ZZ0001", continues_before = as.Date("2021-10-01"),
                 bcenv_snapshot = "20261028", bcenv_days = wet_bcenv_days_key("20261028"))
    })
  expect_error(wet_station_daily("08ZZ0001", h, to = NULL), "continue the provincial station 08ZZ0001",
               class = "wet_registry_conflict")
  # a number Hakai's registry and the provincial one both hold
  local_hakai_stub(registry = transform(hakai_registry(), station_number = "08ZZ0002"))
  expect_error(wet_station_daily("08ZZ0001", h, sources = "hakai"), "both hold 08ZZ0002",
               class = "wet_registry_conflict")
})

test_that("a Hakai registry row of its own reads, and one with a cut but nothing to continue is refused", {
  read_reg <- function(r) {
    f <- tempfile(fileext = ".csv")
    utils::write.csv(r, f, row.names = FALSE, na = "")
    local_mocked_bindings(wet_station_sources_path = function(x) if (grepl("_hydat", x)) f else "m",
                          wet_hakai_manifest = function(version) NULL)
    wet_hakai_stations()
  }
  s <- read_reg(hakai_registry(own = TRUE))
  expect_equal(s$station_number, c("WTS9001", "WTS9002"))
  expect_equal(s$continues, c("08ZZ0001", NA))
  bad <- hakai_registry(own = TRUE)
  bad$continues_before[2] <- as.Date("2021-10-01")
  expect_error(read_reg(bad), "a cut only where it continues a provincial station")
  expect_error(read_reg(rbind(hakai_registry(), hakai_registry())), "one row per watershed")
})

test_that("Hakai's own station is read under its own number, its hour with no Qrate left out", {
  h <- local_hydat()
  local_hakai_stub(file = hakai_fixture(own = TRUE), registry = hakai_registry(own = TRUE))
  d <- wet_station_daily("WTS9002", h, to = NULL)
  expect_equal(d$station_number, "WTS9002")
  expect_equal(d$date, as.Date("2015-01-01"))
  expect_equal(d$source, "hakai")
  expect_equal(d$q_m3s, 5)
  hrs <- wet_hakai_hours(hakai_fixture(own = TRUE), "WTS9002")
  expect_equal(nrow(hrs), 23)
  # asked beside the continued station, each comes back under its own number
  w <- capture_warnings(d <- wet_station_daily(c("08ZZ0001", "WTS9002"), h, to = NULL, sources = c("bcenv", "hakai")))
  expect_setequal(unique(d$station_number), c("08ZZ0001", "WTS9002"))
  expect_equal(sum(d$station_number == "08ZZ0001" & d$source == "hakai"), 2)
  # "NA" alone means no value: any other Qrate that is not a number is still refused
  expect_error(wet_hakai_hours(hakai_fixture(qrate_extra = "abc"), "WTS9001"), "not a finite number")
  expect_error(wet_hakai_hours(hakai_fixture(qrate_extra = "Inf"), "WTS9001"), "not a finite number")
})

test_that("an own Hakai number another registry holds is refused", {
  h <- local_hydat()
  reg <- hakai_registry(own = TRUE)
  reg$station_number[2] <- "TST1"
  local_hakai_stub(file = hakai_fixture(own = TRUE), registry = reg)
  expect_error(wet_station_daily("TST1", h, to = NULL), "both hold TST1", class = "wet_registry_conflict")
  reg$station_number[2] <- "08ZZ0002"
  local_hakai_stub(file = hakai_fixture(own = TRUE), registry = reg)
  expect_error(wet_station_daily("08ZZ0002", h, sources = "hakai"), "both hold 08ZZ0002",
               class = "wet_registry_conflict")
})

test_that("a Hakai registry built on other provincial days is refused", {
  h <- local_hydat()
  local_hakai_stub(registry = hakai_registry(days = "0000000000_v9"))
  w <- capture_warnings(d <- wet_station_daily("08ZZ0001", h, to = NULL, sources = c("bcenv", "hakai")))
  expect_match(w, "Hakai station registry was built on the provincial days 0000000000_v9", all = FALSE)
  expect_true(all(d$source == "bcenv"))
  expect_error(wet_station_list("hakai"), "built on the provincial days 0000000000_v9")
})

test_that("a cached Hakai file whose md5 is not the manifest's is refused, and a missing one fetched", {
  cache <- withr::local_tempdir()
  good <- hakai_fixture()
  man <- data.frame(file = "2013-2019_Discharge_Hourly.csv", bytes = file.size(good),
                    md5 = unname(tools::md5sum(good)), url = "https://example.invalid/x/8318556d2baf/f.csv")
  local_mocked_bindings(wet_hakai_manifest = function(version) man)
  dir <- file.path(cache, "station_sources", "hakai", "8318556d2baf")
  dir.create(dir, recursive = TRUE)
  writeLines("not the package", file.path(dir, man$file))
  expect_error(wet_hakai("8318556d2baf", cache))
  unlink(file.path(dir, man$file))
  local_mocked_bindings(curl_download = function(url, destfile, ...) file.copy(good, destfile, overwrite = TRUE),
                        .package = "curl")
  expect_message(p <- wet_hakai("8318556d2baf", cache), "fetching Hakai's discharge package")
  expect_equal(unname(tools::md5sum(p)), man$md5)
})

test_that("a provincial number Hakai does not continue never calls the Hakai reader", {
  h <- local_hydat()
  calls <- local_hakai_stub()
  w <- capture_warnings(d <- wet_station_daily("08ZZ0002", h, to = NULL))
  expect_length(calls$daily, 0)
  expect_false(any(grepl("skipped", w)))
  # and without "hakai" there is no chain
  d <- wet_station_daily("08ZZ0001", h, to = NULL, sources = c("bcenv", "bcwatertool"))
  expect_true(all(d$source == "bcenv"))
  expect_length(calls$daily, 0)
})

test_that("the shipped registries hold no number twice and continue no provincial station twice", {
  snapshot <- wet_bcenv_snapshot
  expect_no_error(wet_registry_check(wet_bcwatertool_stations(), wet_bcenv_stations(snapshot), snapshot,
                                     hakai = wet_hakai_stations()))
  h <- wet_hakai_stations()
  expect_setequal(stats::na.omit(h$continues), c("H08KC0626", "H08KC0703", "H08KC0844"))
  expect_true(all(stats::na.omit(h$continues) %in% wet_bcenv_stations(snapshot)$station_number))
  # the package's other four watersheds are stations of their own
  expect_setequal(h$station_number[is.na(h$continues)], c("WTS693", "WTS708", "WTS819", "WTS1015"))
  expect_true(all(is.na(h$continues_before[is.na(h$continues)])))
})

test_that("live: Calvert Island Watershed 626's provincial record is continued by Hakai's package", {
  skip_if_not_installed("duckdb")
  tryCatch({
    wet_bcenv()
    wet_hakai()
  }, wet_snapshot_unavailable = function(e) skip(conditionMessage(e)))
  w <- capture_warnings(d <- wet_station_daily("H08KC0626", sources = c("bcenv", "hakai"), to = NULL))
  k <- d[d$source == "hakai", ]
  expect_equal(format(range(k$date), "%Y"), c("2014", "2019"))
  expect_true(all(k$date < min(d$date[d$source == "bcenv"])))
  expect_true(all(k$status %in% c("approved", "provisional")) && any(k$status == "approved"))
  expect_match(w, "H08KC0626 2019-10-01 to 2021-09-30 \\(hakai -> bcenv\\)", all = FALSE)
  s <- wet_station_list()
  r <- s[s$station_number == "H08KC0626", ]
  expect_equal(r$first, min(d$date))
  expect_match(r$licence, "; days before 2021-09-30: CC-BY 4.0", fixed = TRUE)
  expect_match(r$credit, "https://doi.org/10.21966/J99C-9C14", fixed = TRUE)
})

test_that("live: Hakai's own watersheds are read under their own numbers", {
  skip_if_not_installed("duckdb")
  tryCatch(wet_hakai(), wet_snapshot_unavailable = function(e) skip(conditionMessage(e)))
  own <- c("WTS693", "WTS708", "WTS819", "WTS1015")
  d <- wet_station_daily(own, sources = "hakai", to = NULL)
  expect_setequal(unique(d$station_number), own)
  expect_true(all(d$source == "hakai"))
  expect_true(all(format(d$date, "%Y") %in% as.character(2013:2019)))
  s <- wet_station_list("hakai")
  expect_setequal(s$station_number, own)
  rng <- lapply(split(d$date, d$station_number), range)
  expect_equal(s$first, do.call(c, lapply(s$station_number, function(n) rng[[n]][1])))
  expect_equal(s$last, do.call(c, lapply(s$station_number, function(n) rng[[n]][2])))
})
