#' Daily flow at hydrometric stations, from HYDAT through to the present
#'
#' One daily discharge series per station. Approved HYDAT flows come first;
#' after HYDAT's last approved day, ECCC provisional daily means fill in, and
#' the real-time feed covers the days since. Each day keeps the source it came
#' from and its HYDAT symbol, so a result built on the series can say what it
#' rests on (ice-affected winter flows are estimates).
#'
#' Stations of the province's non-integrated hydrometric network (numbers such
#' as `"08EE0001"`, listed by [wet_station_list()]) are read from a pinned
#' snapshot of the province's hourly files instead. Such a station keeps its
#' own number, and where it sits at a HYDAT station's site [wet_station_list()]
#' names that station (`hydat_site`). At two such sites the HYDAT gauge's
#' record stopped before the provincial one began, and the two measure the
#' same flow under a rule registered before either was read (Corkscrew Creek,
#' 08JC017 continued by 08JC0002; Five Mile Creek, 08NJ168 continued by
#' 08NH0001): there the provincial days after the gauge's last federal day
#' also come back under the HYDAT number, with `source` `"bcenv"` and the
#' provincial `status`, when `sources` holds both `"hydat"` and `"bcenv"`.
#' [wet_station_list()]'s `continues_hydat` names the gauge each provincial
#' station continues.
#'
#' The third-party gauges the BC Water Tool serves (regional districts,
#' industry, BC Hydro, research projects; numbers such as `"HRB3142"` or
#' `"ogc_1002"`, listed by [wet_station_list()]) are read from a pinned
#' snapshot of the Tool's daily files. Where such a gauge sits at a provincial
#' station's site, its record continues the provincial one instead: its days
#' before the provincial record begins (the first day the province's files hold
#' any hour of the station) come back under the provincial number, with
#' `source` `"bcwatertool"`, and none from that day on. Hakai Institute's
#' published package does the same for three Calvert and Hecate island
#' watersheds (H08KC0626, H08KC0703 and H08KC0844): its days from 2014 to
#' 2019 come back under the provincial number with `source` `"hakai"`. Its
#' other four watersheds are stations of their own, read under the package's
#' numbers (`"WTS693"`, `"WTS708"`, `"WTS819"`, `"WTS1015"`). Each station's
#' regulation, natural, regulated or unknown, is [wet_station_list()]'s
#' `regulation`.
#'
#' Ported from `ngr::ngr_hyd_q_daily()`, which joined HYDAT with about 18
#' months of real-time flow.
#'
#' @param stations Character vector of station numbers: HYDAT's
#'   (`"08EE013"`), the provincial network's (`"08EE0001"`), a Water Tool
#'   gauge's (`"HRB3142"`) or a Hakai watershed's (`"WTS693"`), mixed freely.
#' @inheritParams wet_station_select
#' @param from,to Optional first and last date (a `Date` or a string
#'   `as.Date()` reads). `NULL` means no bound.
#' @param sources Which sources to read, from `"hydat"`, `"provisional"`,
#'   `"realtime"`, `"bcenv"`, `"bcwatertool"` and `"hakai"`. The first three read HYDAT-numbered stations
#'   only, and each continues the one before it, per station, from
#'   that source's last day over its whole record: provisional days are used
#'   only after HYDAT's last day, and real-time days only after both, whatever
#'   `from` and `to` are. `"bcenv"` continues a HYDAT gauge the same way, after
#'   the last day the federal sources gave it in the call, where the
#'   provincial station at its site is joined to it and `"hydat"` is asked
#'   too. `"provisional"` reads the water-temp-bc archive of ECCC daily means
#'   (option `wet.provisional_root`, default
#'   `s3://water-temp-bc/data/canonical/Parameter=6/`) with duckdb, leaving out
#'   the provisional days of a gauge that never reads above 0 in that archive
#'   (08MG022 is the one there is, most likely a gauge that measures level
#'   only), so it comes back as no flow rather than a dry river; its days at 0
#'   are left out of `"realtime"` too when both are asked. A stream dry on some
#'   days keeps them. `"realtime"` calls [tidyhydat::realtime_ws()] for the days after the
#'   other sources end (at most about 18 months back). `"bcenv"` reads the
#'   provincial network's stations named in `snapshot`'s station registry,
#'   from the province's hourly files (Open Government Licence - British
#'   Columbia), with duckdb: a day is a local-standard-time day with at least
#'   20 hours, hours graded Unusable left out, and a day above a plausibility
#'   bound measured on HYDAT dropped. Five Mile Creek's days from 2 January
#'   2021 to 25 April 2023 (`"08NH0001"`, and `"08NJ168"` which it continues)
#'   are left out too: as a ratio to each of five nearby gauges, the flow of 2021
#'   and 2022 is two to four times the largest of any federal year, and nothing
#'   in the province's files marks the days. They are missing
#'   like any gap inside one source, so no warning names them. `"bcwatertool"` reads the Water Tool's
#'   third-party gauges from a pinned snapshot of its daily files (the terms
#'   each publisher's file states, given as `credit` by [wet_station_list()]):
#'   a day as the Tool gives it, a day above the same bound (its sub-drainage
#'   taken from the nearest HYDAT station) dropped; and the days of a Tool gauge
#'   at a provincial station's site before that station's record begins, under
#'   the provincial number. `"hakai"` reads Hakai Institute's published
#'   discharge package (Korver et al., \doi{10.21966/J99C-9C14}, CC-BY 4.0)
#'   for its own four watersheds' days, 2013 to 2019, and for the days, 2014
#'   to 2019, before three Calvert and Hecate island stations' provincial
#'   records begin, under the provincial number: a day is a Pacific Standard
#'   Time day with at least 20 of Hakai's hourly means, a day above the same
#'   bound dropped. Its file is fetched once from the
#'   package's pinned commit and kept in wet's cache. A station's own source
#'   comes first, and a second publisher's gauge at its site only for the days
#'   before it.
#' @param snapshot The provincial snapshot to read, as `YYYYMMDD`; each pinned
#'   snapshot's files are held to md5s tracked in the package. Read for
#'   stations that are not HYDAT-numbered, and for a HYDAT gauge the
#'   snapshot's provincial station continues. The Water Tool's snapshot is the one
#'   the package pins; a number both its registry and `snapshot`'s hold is
#'   refused.
#' @return `data.frame(station_number, date, q_m3s, symbol, source, status)`,
#'   one row per station-day that has a flow, ordered by station and date.
#'   `symbol` is HYDAT's daily symbol (`"B"` ice, `"E"` estimated, `"A"`
#'   partial day, `"D"` dry) or `NA`. `status` is `"approved"` for HYDAT and
#'   for an ECCC day whose approval says final, and `"provisional"` for any
#'   other ECCC day. A provincial day is `"provisional"` when every hour in it
#'   carries a grade and `"unchecked"` when any hour is graded Undefined or
#'   Unspecified: the province's files carry no approval, so none is
#'   `"approved"`. A Water Tool day is `"provisional"` where the Tool marks it
#'   quality checked and `"unchecked"` where it does not. A Hakai day is
#'   `"approved"` where Hakai accepted every hour of it after quality control
#'   (Hakai's approval, not Water Survey of Canada's) and `"provisional"`
#'   otherwise. Provisional, provincial, Tool and Hakai days carry no ice
#'   symbol, so their `NA` means "not recorded", not "open water".
#'
#'   A gap between the end of one source and the start of the next (for
#'   example an old HYDAT ending before the provisional archive begins) is
#'   left unfilled and reported with a warning when it overlaps `from`-`to`. A source that fails is skipped
#'   with a warning and the others are returned.
#' @examples
#' \dontrun{
#' # Buck Creek at the mouth, from the start of its record to last week
#' q <- wet_station_daily("08EE013")
#' table(q$source, q$status)
#'
#' # Deep Creek, a provincial station near Smithers
#' d <- wet_station_daily("08EE0001")
#' table(d$source, d$status)
#'
#' # Rosewall Creek on Vancouver Island: the province's years from 2021, and
#' # BC Conservation Foundation's 2012-2015 gauge at the site before them
#' r <- wet_station_daily("08HB0008")
#' table(format(r$date, "%Y"), r$source)
#'
#' # Five Mile Creek near Nelson: HYDAT 1983-2015, then the provincial
#' # station at the gauge's site from 2016
#' f <- wet_station_daily("08NJ168", sources = c("hydat", "bcenv"))
#' table(format(f$date, "%Y") >= "2016", f$source)
#'
#' # Calvert Island Watershed 626: Hakai's published years, 2014-2019, then the
#' # province's from 2021
#' k <- wet_station_daily("H08KC0626", sources = c("bcenv", "hakai"))
#' table(format(k$date, "%Y"), k$source)
#' }
#' @export
wet_station_daily <- function(stations, hydat = wet_hydat_path(), from = NULL, to = Sys.Date(),
                              sources = c("hydat", "provisional", "realtime", "bcenv", "bcwatertool", "hakai"),
                              snapshot = wet_bcenv_snapshot) {
  if (!is.character(stations) || !length(stations) || anyNA(stations)) {
    stop("`stations` must be a non-empty character vector of station numbers", call. = FALSE)
  }
  bad <- setdiff(sources, c("hydat", "provisional", "realtime", "bcenv", "bcwatertool", "hakai"))
  if (!length(sources) || length(bad)) {
    stop("`sources` must be some of \"hydat\", \"provisional\", \"realtime\", \"bcenv\", \"bcwatertool\", ",
         "\"hakai\"", call. = FALSE)
  }
  # numeric as.Date() needs an origin before R 4.3
  from <- if (is.null(from)) as.Date(-Inf, origin = "1970-01-01") else as.Date(from)
  to <- if (is.null(to)) as.Date(Inf, origin = "1970-01-01") else as.Date(to)
  if (from > to) stop("`from` is after `to`", call. = FALSE)
  stations <- unique(stations)
  # the federal sources read HYDAT-numbered stations; any other number is looked up in the
  # provincial snapshot's registry and the Water Tool's, which a call with HYDAT numbers
  # alone never opens
  federal <- stations[grepl(wet_hydat_number, stations)]
  other <- setdiff(stations, federal)

  # The readers return each source's whole record for the stations. Where one
  # source ends, where the next continues, and the gaps between them are all
  # taken from those rows; from/to trims only the result. A provisional flow
  # therefore never fills a hole inside HYDAT's approved record, which ECCC
  # chose not to publish, whatever window is asked for.
  out <- wet_daily_empty()
  dry <- character()
  if ("hydat" %in% sources && length(federal)) {
    out <- wet_daily_try("hydat", wet_hydat_daily(hydat, federal))
  }
  if ("provisional" %in% sources && length(federal)) {
    pv <- wet_daily_try("provisional", wet_provisional_daily(federal))
    # judged on the archive's whole record, before any day is cut, so no
    # window or HYDAT's end changes which gauges are left out
    dry <- wet_never_flowed(pv)
    pv <- pv[!(pv$station_number %in% dry & pv$status == "provisional"), ]
    out <- rbind(out, wet_daily_after(pv, out))
  }
  if ("realtime" %in% sources && length(federal)) {
    # today's daily mean is still accumulating
    end <- min(to, Sys.Date() - 1)
    rt <- lapply(federal, function(st) {
      have <- out$date[out$station_number == st]
      # the feed's whole reachable record, not from `from`: gaps are read from
      # whole records, and the final trim applies from/to. c() dispatches on
      # its first argument, so it must be a Date, never NULL
      start <- max(c(Sys.Date() - 540, if (length(have)) max(have) + 1))
      if (start > end) return(NULL)
      wet_daily_try("realtime", wet_realtime_daily(st, start, end))
    })
    rt <- do.call(rbind, c(list(wet_daily_empty()), rt))
    # the same gauge's zeros in the feed, which would otherwise come back; a day it reads above 0 stays
    rt <- rt[!(rt$station_number %in% dry & rt$status == "provisional" & rt$q_m3s <= 0), ]
    out <- rbind(out, wet_daily_after(rt, out))
  }
  # A HYDAT gauge the provincial station at its site continues (wet_hydat_joins(),
  # #227) is continued only where the call reads both HYDAT and the provincial
  # files, and only when the federal sources gave it a day here; `out` then holds
  # their whole records, so the cut is their last day whatever from/to are.
  join <- all(c("hydat", "bcenv") %in% sources) && length(federal)
  if ("bcenv" %in% sources && (length(other) || join)) {
    out <- rbind(out, wet_daily_try("bcenv", {
      joins <- if (join) wet_hydat_joins(snapshot, intersect(federal, out$station_number)) else wet_hydat_joins_empty()
      ids <- if (length(other)) intersect(other, wet_bcenv_stations(snapshot)$station_number) else character()
      read <- unique(c(ids, joins$station_number))
      d <- if (length(read)) wet_bcenv_daily(read, snapshot) else wet_daily_empty()
      rbind(d[d$station_number %in% ids, ], wet_hydat_join_days(d, joins, out))
    }))
  }
  if ("bcwatertool" %in% sources && length(other)) {
    out <- rbind(out, wet_daily_try("bcwatertool",
                                    wet_bcwatertool_station_days(other, snapshot, with_hakai = "hakai" %in% sources)))
  }
  if ("hakai" %in% sources && length(other)) {
    with_tool <- "bcwatertool" %in% sources
    out <- rbind(out, wet_daily_try("hakai", wet_hakai_station_days(other, snapshot,
                                                                    tool = if (with_tool) wet_bcwatertool_stations())))
  }
  # each source takes only days the ones before it lack; a station-day given twice means two of them disagree
  # about where a record ends, and a statistic over the series would count that day twice
  twice <- duplicated(out[c("station_number", "date")])
  if (any(twice)) {
    stop("two sources give one station-day, such as ", out$station_number[twice][1], " on ", out$date[twice][1],
         " (", paste(out$source[out$station_number == out$station_number[twice][1] &
                                  out$date == out$date[twice][1]], collapse = ", "), ")", call. = FALSE)
  }
  out <- out[order(out$station_number, out$date), ]
  wet_daily_gaps(out, from, to)
  out <- out[out$date >= from & out$date <= to, ]
  rownames(out) <- NULL
  none <- setdiff(stations, out$station_number)
  if (length(none)) warning("no flow found for: ", paste(none, collapse = ", "), call. = FALSE)
  out
}

# The joined pairs of a provincial snapshot's HYDAT join table (#227), written
# by scripts/station_hydat_join.R and shipped with the package:
# data.frame(station_number, hydat_number), one row per HYDAT gauge whose
# record the provincial station at its site continues. `numbers` are the HYDAT
# numbers asked, NULL for every row. No table means no joins. Where an asked
# number is in the table, a table built from another provincial registry, other
# stored provincial days (manifest or reader version), other read-time day rules
# (bound, hours, faulty days) or another regulation status is refused, and so is one that
# joins a HYDAT gauge twice or a provincial station to two gauges; a call that
# asks no number in it reads nothing more.
wet_hydat_joins <- function(snapshot, numbers = NULL) {
  path <- wet_station_sources_path(sprintf("hydat_join_%s.csv", snapshot))
  if (!nzchar(path)) return(wet_hydat_joins_empty())
  j <- utils::read.csv(path, na.strings = "", encoding = "UTF-8", colClasses = "character")
  hit <- if (is.null(numbers)) j else j[j$hydat_number %in% numbers, ]
  if (!nrow(hit)) return(wet_hydat_joins_empty())
  md5 <- function(f) {
    p <- wet_station_sources_path(f)
    if (nzchar(p)) unname(tools::md5sum(p)) else NA_character_
  }
  built <- list(snapshot = unique(hit$bcenv_snapshot), `station registry` = unique(hit$bcenv_registry_md5),
                `provincial days` = unique(hit$bcenv_days), `provincial day rules` = unique(hit$bcenv_read),
                `regulation status` = unique(hit$regulation_md5))
  now <- list(snapshot, md5(sprintf("bcenv_%s_hydat.csv", snapshot)), wet_bcenv_days_key(snapshot),
              wet_bcenv_read_key(), md5(sprintf("regulation_%s.csv", snapshot)))
  stale <- names(built)[!mapply(identical, built, now)]
  if (length(stale)) {
    wet_registry_conflict(paste0("the HYDAT join table ", basename(path), " was built from another ",
                                 paste(stale, collapse = ", "), " than the package holds for the provincial snapshot ",
                                 snapshot, "; rewrite it with scripts/station_hydat_join.R"))
  }
  if (!all(j$joined %in% c("TRUE", "FALSE"))) {
    wet_registry_conflict(paste0("the HYDAT join table ", basename(path), " holds a verdict other than TRUE or FALSE"))
  }
  joined <- j[j$joined == "TRUE", ]
  h <- hit[hit$joined == "TRUE", ]
  twice <- unique(h$hydat_number[h$hydat_number %in% joined$hydat_number[duplicated(joined$hydat_number)]])
  two <- unique(h$station_number[h$station_number %in% joined$station_number[duplicated(joined$station_number)]])
  if (length(twice) || length(two)) {
    wet_registry_conflict(paste0("the HYDAT join table ", basename(path), " joins ",
                                 paste(c(if (length(twice)) paste("the HYDAT station", paste(twice, collapse = ", "),
                                                                  "to two provincial stations"),
                                         if (length(two)) paste("the provincial station", paste(two, collapse = ", "),
                                                                "to two HYDAT stations")),
                                       collapse = " and ")))
  }
  out <- data.frame(station_number = h$station_number, hydat_number = h$hydat_number)
  out <- out[order(out$hydat_number, method = "radix"), ]
  rownames(out) <- NULL
  out
}

wet_hydat_joins_empty <- function() data.frame(station_number = character(), hydat_number = character())

# The provincial days `d` of joined stations (`joins`: station_number,
# hydat_number), each renamed to the HYDAT number it continues and kept after
# the last day the federal sources gave that gauge in `prior` (their whole
# records). A gauge with no federal row is not continued, so a failed HYDAT
# read never puts the whole provincial record under the HYDAT number.
wet_hydat_join_days <- function(d, joins, prior) {
  joins <- joins[joins$hydat_number %in% prior$station_number, ]
  x <- d[d$station_number %in% joins$station_number, ]
  if (!nrow(x)) return(wet_daily_empty())
  x$station_number <- joins$hydat_number[match(x$station_number, joins$station_number)]
  x <- wet_daily_after(x, prior)
  rownames(x) <- NULL
  x
}

# The Water Tool's days for the non-HYDAT numbers asked: a Tool station's own
# under its number, and a provincial station's continuing listing's days
# before the first day the provincial files hold any usable hour of it (the
# Tool registry's `continues_before`, complete day or not, so a listing that
# is the same gauge never stands in for the province's own partial days; all
# of them where the files hold none), under the provincial number. The cut
# comes from the registry, not from the rows read, so it is the same
# whichever sources are asked.
wet_bcwatertool_station_days <- function(stations, snapshot, with_hakai = FALSE) {
  tool <- wet_bcwatertool_against(wet_bcwatertool_stations(), snapshot)
  prov <- wet_bcenv_stations(snapshot)
  wet_registry_check(tool, prov, snapshot, hakai = if (with_hakai) wet_hakai_stations())
  own <- tool$station_number[is.na(tool$continues) & tool$station_number %in% stations]
  cont <- wet_continuing(tool, stations, prov)
  if (!length(own) && !nrow(cont)) return(wet_daily_empty())
  wet_continue_days(wet_bcwatertool_daily(c(own, cont$station_number)), cont)
}

# The rows of a registry `reg` that continue a provincial station among `stations`.
wet_continuing <- function(reg, stations, prov) {
  reg[!is.na(reg$continues) & reg$continues %in% intersect(stations, prov$station_number), ]
}

# Days `d` read under registry numbers, with each continuing row of `cont`
# (station_number, continues, continues_before) renamed to the provincial
# number it continues and cut before that station's record begins (all its days
# where `continues_before` is NA); rows of other numbers pass unchanged.
wet_continue_days <- function(d, cont) {
  k <- match(d$station_number, cont$station_number)
  cut <- cont$continues_before[k]
  keep <- is.na(k) | is.na(cut) | d$date < cut
  d$station_number[!is.na(k)] <- cont$continues[k[!is.na(k)]]
  d <- d[keep, ]
  rownames(d) <- NULL
  d
}

# No number may be in two registries (the provincial one, the Water Tool's
# `tool` and Hakai's `hakai`, each NULL when the call does not open it), and no
# provincial station may be continued by two publishers.
wet_registry_check <- function(tool, prov, snapshot, hakai = NULL) {
  regs <- Filter(Negate(is.null), list("the Water Tool's" = tool, "Hakai's" = hakai))
  if (length(regs) == 1L && !is.null(tool)) {
    both <- intersect(tool$station_number, prov$station_number)
    if (length(both)) {
      wet_registry_conflict(paste0("the Water Tool's station registry and the provincial snapshot ", snapshot,
                                   "'s both hold ", paste(both, collapse = ", ")))
    }
  }
  all <- c(list(provincial = prov), regs)
  num <- unlist(lapply(all, function(r) r$station_number), use.names = FALSE)
  who <- rep(names(all), vapply(all, function(r) length(r$station_number), 0L))
  dup <- unique(num[duplicated(num)])
  if (length(dup)) {
    wet_registry_conflict(paste0("the ", paste(unique(who[num %in% dup]), collapse = " and "),
                                 " station registries both hold ", paste(dup, collapse = ", ")))
  }
  cont <- unlist(lapply(regs, function(r) stats::na.omit(r$continues)), use.names = FALSE)
  twice <- unique(cont[duplicated(cont)])
  if (length(twice)) {
    wet_registry_conflict(paste0("two publishers' registries continue the provincial station ",
                                 paste(twice, collapse = ", ")))
  }
  invisible()
}

wet_registry_conflict <- function(msg) {
  stop(structure(class = c("wet_registry_conflict", "error", "condition"), list(message = msg, call = NULL)))
}

# A HYDAT station number: two digits, two letters, three digits.
wet_hydat_number <- "^[0-9]{2}[A-Z]{2}[0-9]{3}$"

# Rows of `x` dated after the last day `prior` holds for the same station.
# `prior` is always a whole record, never a from/to window of one.
wet_daily_after <- function(x, prior) {
  if (!nrow(x) || !nrow(prior)) return(x)
  last <- vapply(split(as.numeric(prior$date), prior$station_number), max, 0)
  cut <- unname(last[x$station_number])
  x[is.na(cut) | as.numeric(x$date) > cut, ]
}

# Stations whose record `d` (the archive's whole record, wet_provisional_daily())
# never reads above 0: most likely a gauge that measures level only, whose
# discharge field holds 0 (08MG022, 1,400 days, the only one of 298 on
# 2026-12-28; scripts/station_day_stamps.R, #339). A failed read gives no rows
# and so names no station.
wet_never_flowed <- function(d) {
  setdiff(unique(d$station_number), d$station_number[d$q_m3s > 0])
}

# A failing source is skipped, not fatal: the others are still worth returning.
# Two registries claiming one number is a broken package, not a failing source.
# tryCatch() nests its handlers, so the conflict is recorded and raised after it returns.
wet_daily_try <- function(source, expr) {
  conflict <- NULL
  out <- tryCatch(expr, wet_registry_conflict = function(e) {
    conflict <<- e
    NULL
  }, error = function(e) {
    warning("source \"", source, "\" skipped: ", conditionMessage(e), call. = FALSE)
    wet_daily_empty()
  })
  if (!is.null(conflict)) stop(conflict)
  out
}

# Warn where one source ends and the next starts more than a day later, when
# that gap overlaps from-to. `d` is the whole joined record, sorted. Holes
# inside a single source (a seasonal gauge's winters) are part of the record.
wet_daily_gaps <- function(d, from, to) {
  if (nrow(d) < 2) return(invisible())
  n <- nrow(d)
  i <- which(d$station_number[-1] == d$station_number[-n] & d$source[-1] != d$source[-n] &
               as.numeric(d$date[-1] - d$date[-n]) > 1)
  i <- i[d$date[i] + 1 <= to & d$date[i + 1] - 1 >= from]
  if (length(i)) {
    warning("gap between sources, left unfilled: ",
            paste(sprintf("%s %s to %s (%s -> %s)", d$station_number[i], d$date[i] + 1,
                          d$date[i + 1] - 1, d$source[i], d$source[i + 1]), collapse = "; "),
            call. = FALSE)
  }
  invisible()
}

wet_daily_empty <- function() {
  data.frame(station_number = character(), date = as.Date(character()), q_m3s = numeric(),
             symbol = character(), source = character(), status = character())
}

# DLY_FLOWS holds one row per station-month with FLOW1..31 and FLOW_SYMBOL1..31.
# Days past the end of a month are NULL there, and so are missing days: both
# are dropped rather than returned as NA. The whole record is read: a station
# has at most about 1,200 station-months.
wet_hydat_daily <- function(hydat, stations) {
  con <- wet_hydat_connect(hydat)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  d <- DBI::dbGetQuery(con, sprintf(
    "SELECT STATION_NUMBER station_number, YEAR year, MONTH month, %s, %s FROM DLY_FLOWS
     WHERE STATION_NUMBER IN (%s)",
    paste(sprintf("FLOW%d", 1:31), collapse = ", "),
    paste(sprintf("FLOW_SYMBOL%d", 1:31), collapse = ", "),
    paste(DBI::dbQuoteString(con, stations), collapse = ", ")))
  if (!nrow(d)) return(wet_daily_empty())
  q <- as.vector(t(as.matrix(d[sprintf("FLOW%d", 1:31)])))
  s <- as.vector(t(as.matrix(d[sprintf("FLOW_SYMBOL%d", 1:31)])))
  n <- nrow(d)
  date <- as.Date(sprintf("%04d-%02d-%02d", rep(d$year, each = 31), rep(d$month, each = 31),
                          rep(1:31, n)), optional = TRUE)
  keep <- !is.na(q) & !is.na(date)
  # data.frame() cannot recycle the scalar source onto zero rows
  if (!any(keep)) return(wet_daily_empty())
  data.frame(station_number = rep(d$station_number, each = 31)[keep], date = date[keep],
             q_m3s = as.numeric(q[keep]), symbol = as.character(s[keep]), source = "hydat",
             status = "approved")
}

# ECCC daily means archived monthly by water-temp-bc: the whole archive for the
# stations. The UTC calendar date of a stamp is the day the mean describes,
# whichever of two hours it is stamped at: 07:00 UTC, local midnight, at the
# UTC-7 stations of the Columbia and Kootenay basins (08N, 19) and at 10DA001;
# 08:00 UTC at every other, which is local midnight at the UTC-8 stations and
# 01:00 local standard time at 18 UTC-7 stations in the Peace and Liard (07E,
# 07F, 10B, 10C). Checked against HYDAT's own days: the same day matches best
# at every station with enough overlap to compare, 13 of those 18 among them; the
# other 5 (10BE) have none (scripts/station_day_stamps.R,
# data/checks/station_day_stamps_20261228.txt, #319).
wet_provisional_daily <- function(stations) {
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("install duckdb to read provisional flows", call. = FALSE)
  }
  root <- getOption("wet.provisional_root", "s3://water-temp-bc/data/canonical/Parameter=6/")
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  if (startsWith(root, "s3://")) {
    # the bucket is public: an explicit keyless secret keeps any AWS
    # credentials in the environment from being sent with the request
    DBI::dbExecute(con, "INSTALL httpfs; LOAD httpfs;")
    DBI::dbExecute(con, "CREATE SECRET wet_anon (TYPE s3, PROVIDER config, REGION 'us-west-2')")
  }
  d <- DBI::dbGetQuery(con, sprintf(
    "SELECT STATION_NUMBER station_number, Date date, Value q_m3s, Symbol symbol, Approval approval
     FROM read_parquet(%s) WHERE STATION_NUMBER IN (%s) AND Value IS NOT NULL",
    DBI::dbQuoteString(con, paste0(sub("/?$", "/", root), "*.parquet")),
    paste(DBI::dbQuoteString(con, stations), collapse = ", ")))
  wet_eccc_daily(d, "provisional")
}

# The last days, from ECCC's real-time web service.
wet_realtime_daily <- function(station, from, to) {
  if (!requireNamespace("tidyhydat", quietly = TRUE)) {
    stop("install tidyhydat to read real-time flows", call. = FALSE)
  }
  d <- tidyhydat::realtime_ws(station_number = station, parameters = 6, start_date = from,
                              end_date = to)
  d <- data.frame(station_number = d$STATION_NUMBER, date = d$Date, q_m3s = d$Value,
                  symbol = d$Symbol, approval = d$Approval)
  d <- wet_eccc_daily(d[!is.na(d$q_m3s), ], "realtime")
  d[d$date >= from & d$date <= to, ]
}

# An ECCC approval that says final. Also matched in SQL by wet_temp_daily().
wet_approval_final <- "^(Final|Approved)"

# Shared shaping for the two ECCC feeds. Only an approval that says final is
# "approved"; anything else, unrecognised included, stays provisional.
wet_eccc_daily <- function(d, source) {
  if (!nrow(d)) return(wet_daily_empty())
  data.frame(station_number = as.character(d$station_number), date = as.Date(d$date, tz = "UTC"),
             q_m3s = as.numeric(d$q_m3s), symbol = as.character(d$symbol), source = source,
             status = ifelse(grepl(wet_approval_final, d$approval), "approved", "provisional"))
}
