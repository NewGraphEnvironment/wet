# The screen for days beside a gap in a water-temperature record (#222), and the
# margin it ships by. Sourced by scripts/temp_fill_validate.R, which holds this
# file to its registering commit by md5, and tested by
# tests/testthat/test-temp_edge_rule.R. Needs nothing.
#
# Registered in a commit of its own, before wet_temp_fill() could screen and
# before any screened fill was scored. The form, the reach and both constants
# were the owner's answers at the plan gate (#236, "Answered at the plan gate,
# 2026-12-03"); the arm for a day with no peer was asked and answered the same
# day. Nothing below may change after the first scored run; an amendment made
# after scores were seen is listed apart, at the end of this header, with the
# verdict as registered beside it.
#
# ---- the rule ---------------------------------------------------------------
#
# Departure. A station's departure on an observed day is its daily mean water
# temperature less open-loop air2stream fitted to its observed days, as
# wet_temp_fill() fits it (S_t in its documentation).
#
# Gap. A run of at least te_gap (3) missing days between a station's first and
# last observed day. Its edges are the last observed day before it and the
# first observed day after it; nothing further in (one day each side).
#
# Test of an edge. Before a gap, the change in departure from day t-1 to the
# edge t; after a gap, from the edge t to t+1. A test needs both days observed.
# The station's spread is the scaled median absolute deviation (constant
# 1.4826) of its one-day changes in departure that touch no edge. The edge's z
# is the absolute change over that spread. A peer is another fitted station of
# the same pool (WSC sub-drainage) observed on both days of the test, with a
# spread above 0; its z is its own change on those two days over its own spread.
#
# An edge is dropped when its z exceeds te_k (4) and the median of its peers'
# z is below te_j (1). An edge with no peer is kept (te_no_peer, "keep"). Flags
# come once, from every station's first fit; the flagged days are dropped and
# those stations fitted again; nothing iterates.
#
# Ship. Scored on the fill validation's holdouts (scripts/temp_fill_validate.R:
# each truth station-year hidden in four shapes), the fill with the screen
# against the fill without it, paired by station-year. The screen ships, as
# wet_temp_fill()'s default, when for every shape (te_shapes) both hold:
#   S1. the mean over station-years of daily RMSE with the screen is no more
#       than te_rmse_margin (0.01 degC) above the mean without it;
#   S2. GSDD mean absolute error with the screen, over the station-years where
#       both arms have a GSDD, is no more than te_gsdd_margin (1 degC-day)
#       above the error without it.
# A bound met exactly passes. Otherwise the screen ships off by default.
#
# Disclosed, known before registration: data/checks/temp_edge_screen.txt (on
# the archive read 2026-12-03: 2,064 testable edges; z beyond 4 on 6.1 % of
# days before a gap and 4.8 % after against 2.7 % of other days; 113 edges at
# z >= 4, 63 of them with peers below 1 and 4 with no peer; 08EE012's
# 24 August 2020 at z 24.8 with 16 peers at a median 0.56), and the October
# validation (data/checks/temp_fill_validate.txt at 2026-10-07). Not known: any
# screened fill or score.
#
# Amendment 1 (2026-12-04, from code review, after the first scored run at
# 332557c7). A station the drop would leave with fewer observed days than the
# fill needs (wet_temp_fill()'s `min_days`) keeps its days, unscreened, so the
# screen never turns a fitted station into an unfitted one and never removes a
# reading from the output. te_flag_reference() flags before this exemption.
# Verdict as registered, before the amendment: SHIPS on every shape; on the
# archive the exemption fires at no station's whole record (the smallest margin
# above 365 days among the flagged stations is 79 days).

te_gap <- 3
te_k <- 4
te_j <- 1
te_no_peer <- "keep"
te_rmse_margin <- 0.01
te_gsdd_margin <- 1
te_shapes <- c("season", "shoulders", "gap30", "gap7")

# The rule's flags, written apart from the package's screen so the two can be
# held to each other on constructed series. `dep` is a list of data frames
# (date, dep: the departure, NA on a missing day) named by station, each on a
# daily calendar; `group` names each station's pool. Returns one row per
# dropped edge: station_number, date, side.
te_flag_reference <- function(dep, group) {
  mad_scaled <- function(x) 1.4826 * stats::median(abs(x - stats::median(x)))
  info <- list()
  for (s in names(dep)) {
    d <- dep[[s]]$dep
    dt <- dep[[s]]$date
    n <- length(d)
    seen <- which(!is.na(d))
    edge_b <- integer()
    edge_a <- integer()
    if (length(seen) >= 2) {
      t <- seen[1]
      while (t < seen[length(seen)]) {
        if (!is.na(d[t]) && is.na(d[t + 1])) {
          u <- t + 1
          while (is.na(d[u])) u <- u + 1
          if (u - t - 1 >= te_gap) {
            edge_b <- c(edge_b, t)
            edge_a <- c(edge_a, u)
          }
          t <- u
        } else {
          t <- t + 1
        }
      }
    }
    edges <- c(edge_b, edge_a)
    chg <- rep(NA_real_, n)
    for (t in seq_len(n)[-1]) chg[t] <- d[t] - d[t - 1]
    use <- vapply(seq_len(n), function(t) {
      t > 1 && !is.na(chg[t]) && !(t %in% edges) && !((t - 1) %in% edges)
    }, logical(1))
    sp <- if (sum(use) >= 2) mad_scaled(chg[use]) else NA_real_
    info[[s]] <- list(date = dt, chg = chg, spread = sp, before = edge_b, after = edge_a)
  }
  out <- list()
  for (s in names(info)) {
    x <- info[[s]]
    if (!is.finite(x$spread) || x$spread <= 0) next
    tests <- rbind(data.frame(t = x$before, end = x$before, side = rep("before", length(x$before))),
                   data.frame(t = x$after, end = x$after + 1, side = rep("after", length(x$after))))
    for (i in seq_len(nrow(tests))) {
      e <- tests$end[i]
      if (e > length(x$chg) || is.na(x$chg[e])) next
      z <- abs(x$chg[e]) / x$spread
      if (!(z > te_k)) next
      day <- x$date[e]
      pz <- numeric()
      for (p in setdiff(names(info)[group[names(info)] == group[[s]]], s)) {
        y <- info[[p]]
        if (!is.finite(y$spread) || y$spread <= 0) next
        k <- match(day, y$date)
        if (is.na(k) || is.na(y$chg[k])) next
        pz <- c(pz, abs(y$chg[k]) / y$spread)
      }
      if (!length(pz) && te_no_peer == "keep") next
      if (length(pz) && !(stats::median(pz) < te_j)) next
      out[[length(out) + 1]] <- data.frame(station_number = s, date = x$date[tests$t[i]],
                                           side = tests$side[i])
    }
  }
  if (!length(out)) {
    return(data.frame(station_number = character(), date = as.Date(character()), side = character()))
  }
  r <- do.call(rbind, out)
  r <- r[order(r$station_number, r$date, r$side, method = "radix"), ]
  rownames(r) <- NULL
  r
}

# The verdict. `scores` holds one row per station-year, shape and arm:
# station_number, year, shape, arm ("screen" or "noscreen"), rmse (degC) and
# gsdd_err (degC-days, NA where there is none). Returns one row per shape with
# both differences and its pass, and the attribute "ship" (TRUE when every
# shape passes).
te_verdict <- function(scores) {
  need <- c("station_number", "year", "shape", "arm", "rmse", "gsdd_err")
  if (!all(need %in% names(scores))) stop("scores need: ", paste(need, collapse = ", "), call. = FALSE)
  if (!all(te_shapes %in% scores$shape)) stop("scores lack a shape", call. = FALSE)
  rows <- lapply(te_shapes, function(sh) {
    a <- scores[scores$shape == sh & scores$arm == "screen", ]
    b <- scores[scores$shape == sh & scores$arm == "noscreen", ]
    k <- match(paste(a$station_number, a$year), paste(b$station_number, b$year))
    if (anyNA(k) || nrow(a) != nrow(b) || anyDuplicated(k)) {
      stop("shape ", sh, ": the two arms do not pair by station-year", call. = FALSE)
    }
    b <- b[k, ]
    d_rmse <- mean(a$rmse) - mean(b$rmse)
    both <- !is.na(a$gsdd_err) & !is.na(b$gsdd_err)
    d_gsdd <- mean(abs(a$gsdd_err[both])) - mean(abs(b$gsdd_err[both]))
    data.frame(shape = sh, n = nrow(a), rmse_screen = mean(a$rmse), rmse_noscreen = mean(b$rmse),
               d_rmse = d_rmse, n_gsdd = sum(both), gsdd_mae_screen = mean(abs(a$gsdd_err[both])),
               gsdd_mae_noscreen = mean(abs(b$gsdd_err[both])), d_gsdd = d_gsdd,
               pass = d_rmse <= te_rmse_margin && d_gsdd <= te_gsdd_margin)
  })
  v <- do.call(rbind, rows)
  attr(v, "ship") <- all(v$pass)
  v
}
