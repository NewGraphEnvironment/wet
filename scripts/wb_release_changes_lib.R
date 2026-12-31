# What a refit moves against the published flow tables, as functions of tables already read (#393), for
# scripts/wb_release_changes.R; tested by tests/testthat/test-wb_release_changes_lib.R.

# Annual depth of runoff per watershed, before and after: `old` and `new` hold watershed_feature_id
# and runoff_mm, one row per watershed. The published parts leave out a watershed with no value and the
# fit's own tables carry it as NA, so the two are paired on the watersheds with a value, and one with a
# value on one side only is counted. `rel` is the change in % of the old value where that is above 0.
wrc_annual <- function(old, new) {
  for (x in list(old, new)) {
    if (anyNA(x$watershed_feature_id) || anyDuplicated(x$watershed_feature_id)) {
      stop("a watershed is missing or listed twice", call. = FALSE)
    }
  }
  old <- old[!is.na(old$runoff_mm), ]
  new <- new[!is.na(new$runoff_mm), ]
  b <- new$runoff_mm[match(old$watershed_feature_id, new$watershed_feature_id)]
  both <- !is.na(b)
  a <- old$runoff_mm[both]
  d <- b[both] - a
  list(old = nrow(old), new = nrow(new), both = sum(both), lost = sum(!both),
       gained = sum(!new$watershed_feature_id %in% old$watershed_feature_id),
       changed = sum(d != 0), d = d, rel = (100 * d / a)[a > 0], zero = sum(a <= 0))
}

wrc_steps <- c(1, 5, 10, 25)
wrc_annual_lines <- function(x) {
  if (!x$both || !length(x$rel)) stop("no watershed has a value above 0 in both tables", call. = FALSE)
  q <- stats::quantile(x$rel, c(0.05, 0.25, 0.5, 0.75, 0.95), names = FALSE)
  n <- vapply(wrc_steps, function(s) sum(abs(x$rel) > s), 0L)
  c(sprintf(paste("watersheds with a value: published %d, new %d; in both %d, of which changed %d (%.1f %%);",
                  "lost %d, gained %d"), x$old, x$new, x$both, x$changed,
            100 * x$changed / x$both, x$lost, x$gained),
    sprintf("change, mm: median %+.2f, median absolute %.2f, largest absolute %.1f", stats::median(x$d),
            stats::median(abs(x$d)), max(abs(x$d))),
    sprintf("change, %% of the published value: p5 %+.2f, p25 %+.2f, median %+.2f, p75 %+.2f, p95 %+.2f", q[1], q[2],
            q[3], q[4], q[5]),
    sprintf("%s (of the %d published above 0; %d are 0)",
            paste(sprintf("past %g %%: %d (%.2f %%)", wrc_steps, n, 100 * n / length(x$rel)), collapse = "; "),
            length(x$rel), x$zero))
}

# The major rivers' modelled over observed flow, by station, from a scripts/wb_output.R report: the
# second last field of each station's row. A report with no such row stops.
wrc_rivers <- function(lines) {
  l <- grep("^[0-9]{2}[A-Z]{2}[0-9]{3} ", lines, value = TRUE)
  if (!length(l)) stop("no major river in the output report", call. = FALSE)
  f <- strsplit(trimws(l), " +")
  r <- stats::setNames(vapply(f, function(x) x[length(x) - 1L], ""), vapply(f, `[`, "", 1L))
  if (anyDuplicated(names(r)) || anyNA(suppressWarnings(as.numeric(r)))) {
    stop("the major rivers' rows do not read as station and ratio", call. = FALSE)
  }
  r
}
wrc_river_lines <- function(old, new) {
  st <- union(names(old), names(new))
  g <- function(r) ifelse(st %in% names(r), r[match(st, names(r))], "-")
  c(sprintf("%-8s %9s %6s", "station", "published", "new"), sprintf("%-8s %9s %6s", st, g(old), g(new)))
}

# Segments whose default source moved: `old` and `new` hold linear_feature_id and source, one row per
# segment with a default, and `old` the watershed group. A segment with a default in one only is
# counted apart, never as moved.
wrc_picks <- function(old, new) {
  for (x in list(old, new)) {
    if (anyNA(x$source) || anyDuplicated(x$linear_feature_id)) {
      stop("a segment has two default sources, or none named", call. = FALSE)
    }
    if (!all(x$source %in% c("wet_balance", "pcic_routed"))) stop("a source is not one of the two", call. = FALSE)
  }
  now <- new$source[match(old$linear_feature_id, new$linear_feature_id)]
  mv <- !is.na(now) & now != old$source
  if (anyNA(old$watershed_group_code[mv])) stop("a moved segment has no watershed group", call. = FALSE)
  g <- sort(unique(old$watershed_group_code[mv]), method = "radix")
  by <- data.frame(group = g, to_balance = vapply(g, function(k) {
    sum(mv & old$watershed_group_code == k & now == "wet_balance")
  }, 0L, USE.NAMES = FALSE), to_routed = vapply(g, function(k) {
    sum(mv & old$watershed_group_code == k & now == "pcic_routed")
  }, 0L, USE.NAMES = FALSE), stringsAsFactors = FALSE)
  list(old = nrow(old), new = nrow(new), only_old = sum(is.na(now)),
       only_new = sum(!new$linear_feature_id %in% old$linear_feature_id), by_group = by)
}
wrc_pick_lines <- function(x) {
  b <- x$by_group
  c(sprintf("segments with a default: published %d, new %d; in the published tables only %d, in the new only %d", x$old,
            x$new, x$only_old, x$only_new),
    sprintf("default source moved: %d (to the balance %d, to routed PCIC %d), in %d watershed groups",
            sum(b$to_balance, b$to_routed), sum(b$to_balance), sum(b$to_routed), nrow(b)),
    if (nrow(b)) c(sprintf("%-5s %10s %9s", "group", "to_balance", "to_routed"),
                   sprintf("%-5s %10d %9d", b$group, b$to_balance, b$to_routed)))
}

# The copy is the published build: its parts' digest is the live one the published release's tracked
# publish report gives, and its province run the one that release's output report is of (the rivers
# are read from there). A copy checked against its own manifest alone could be any earlier build.
wrc_published <- function(digest, province_run, publish_report, output_report) {
  live <- regmatches(publish_report, regexpr("(?<=live parts md5 )[0-9a-f]{32}", publish_report, perl = TRUE))
  if (length(live) != 1L) stop("the publish report names ", length(live), " live builds, not one", call. = FALSE)
  if (!identical(digest, live)) {
    stop("the copy's parts are not the live build's: md5 ", digest, ", the publish report's ", live, call. = FALSE)
  }
  wrc_output_run(output_report, province_run)
}

# An output report is of the run it is read beside
wrc_output_run <- function(output_report, province_run) {
  run <- regmatches(output_report, regexpr("(?<=^province run: )[0-9a-f]+", output_report, perl = TRUE))
  if (!identical(run, province_run)) {
    stop("the output report is of province run ", paste(run, collapse = ", "), ", not ", province_run, call. = FALSE)
  }
  invisible(TRUE)
}

# A run directory's fit is the published one: the run and scoring code the release's tracked publish
# report names. The scoring code alone would not tell: a run made before the zones were blended has it too.
wrc_published_fit <- function(publish_report, province_run, code_md5) {
  re <- "^fit [0-9]{8} of province run ([0-9a-f]+), scoring code ([0-9a-f]{32}):.*"
  l <- grep(re, publish_report, value = TRUE)
  if (length(l) != 1L) stop("the publish report names ", length(l), " fits, not one", call. = FALSE)
  if (!identical(sub(re, "\\1", l), province_run) || !identical(sub(re, "\\2", l), code_md5)) {
    stop("province run ", province_run, " with scoring code ", code_md5, " is not the published fit: ", l,
         call. = FALSE)
  }
  invisible(TRUE)
}

# The new tables are finished ones of this fit: the segment report is the last thing scripts/segment_output.R
# writes, so it must name the run and scoring code, be no older than the tables' files, and follow a balance
# output of every drainage of the run. Gives the commit the segment table was built at.
wrc_new_tables <- function(segment_report, report_time, province_run, code_md5, output, segment, codes) {
  re <- "^wet commit ([0-9a-f]+); fit [0-9]{8}, province run ([0-9a-f]+), scoring code ([0-9a-f]{32})$"
  l <- grep(re, segment_report, value = TRUE)
  if (length(l) != 1L) stop("the segment report names ", length(l), " builds, not one", call. = FALSE)
  if (!identical(sub(re, "\\2", l), province_run) || !identical(sub(re, "\\3", l), code_md5)) {
    stop("the segment report is of another run or scoring code: ", l, call. = FALSE)
  }
  basin <- function(f) sub("[.]parquet$", "", basename(f))
  if (!length(codes) || !setequal(basin(output), codes)) {
    stop("the balance output does not hold the province run's drainages", call. = FALSE)
  }
  if (!length(segment) || !all(basin(segment) %in% codes)) {
    stop("the segment table holds no drainage, or one the province run lacks", call. = FALSE)
  }
  if (max(file.mtime(segment)) > report_time || min(file.mtime(segment)) < max(file.mtime(output))) {
    stop("the segment table postdates its report or predates the balance output", call. = FALSE)
  }
  sub(re, "\\1", l)
}

# The default rows read are all of the segment table's: as many of each source as its report counts, so a
# drainage's file missing or replaced since does not read as segments with no default
wrc_new_picks <- function(segment_report, source) {
  re <- "^picked routed: ([0-9]+) .*; picked balance: ([0-9]+),.*"
  l <- grep(re, segment_report, value = TRUE)
  if (length(l) != 1L) stop("the segment report counts the defaults ", length(l), " times, not once", call. = FALSE)
  want <- as.numeric(c(sub(re, "\\1", l), sub(re, "\\2", l)))
  got <- c(sum(source == "pcic_routed"), sum(source == "wet_balance"))
  if (!identical(as.numeric(got), want) || length(source) != sum(want)) {
    stop("the segment table's defaults are not its report's: ", paste(got, collapse = " and "), " against ",
         paste(want, collapse = " and "), call. = FALSE)
  }
  invisible(TRUE)
}
