# The checks on the temperature download's files (#425), run by scripts/temp_dataset.R on what it
# wrote. Each reads the files back and holds them to a source, `ref`, that did not pass through the
# code that made them: nothing here calls scripts/temp_dataset_lib.R. It only defines. A check
# returns lines made by tdc_line() and its like, each saying "pass" or "FAIL"; tdc_plant() puts one fault in a
# copy of the files for each check, and each must then stop on its own check.

tdc_read <- function(dir, table, cols = NULL) {
  f <- file.path(dir, paste0(table, ".parquet"))
  if (is.null(cols)) return(as.data.frame(arrow::read_parquet(f)))
  as.data.frame(arrow::read_parquet(f, col_select = tidyselect::all_of(cols)))
}

tdc_line <- function(what, compared, differing, largest = NULL) {
  ok <- isTRUE(compared > 0 && differing == 0)  # a comparison that came out NA has not passed
  sprintf("%s: compared %s, differing %s%s -> %s", what, format(compared, big.mark = ",", scientific = FALSE),
          format(differing, big.mark = ",", scientific = FALSE),
          if (is.null(largest)) "" else sprintf(", largest difference %.3g", largest), if (ok) "pass" else "FAIL")
}
# a count that must be one number
tdc_count <- function(what, got, want) {
  sprintf("%s: %s, expected %s -> %s", what, format(got, big.mark = ",", scientific = FALSE),
          format(want, big.mark = ",", scientific = FALSE),
          if (identical(as.numeric(got), as.numeric(want))) "pass" else "FAIL")
}
# a set of names that must be one set
tdc_set <- function(what, got, want) {
  show <- function(x) if (length(x)) paste(sort(x, method = "radix"), collapse = ", ") else "none"
  sprintf("%s: %s -> %s", what, show(got), if (setequal(got, want)) "pass" else paste0("FAIL, expected ", show(want)))
}
tdc_same <- function(a, b) (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
# rows of `want` whose row of `got`, matched on `key`, is missing or differs in any of `cols`, and
# rows of `got` that `want` lacks
tdc_rows <- function(got, want, key, cols) {
  k <- function(x) do.call(paste, c(lapply(x[key], format, trim = TRUE, scientific = FALSE), sep = "|"))
  kg <- k(got)
  kw <- k(want)
  i <- match(kw, kg)
  bad <- is.na(i)
  for (v in cols) bad <- bad | !tdc_same(got[[v]][i], want[[v]])
  sum(bad) + sum(!kg %in% kw) + sum(duplicated(kg))
}

# 1. Water. `gauge` and `logger` are the pinned read and the scored logger days, `fresh` the days of
# the sites with no reach, which no earlier file holds.
tdc_water <- function(dir, ref) {
  w <- tdc_read(dir, "water_daily")
  s <- tdc_read(dir, "station", c("id", "kind", "first_date", "last_date", "n_days"))
  cols <- c("t_mean_c", "t_min_c", "t_max_c", "n_hours", "status")
  part <- function(x) w[w$id %in% x$id, ]
  n <- table(factor(w$id, levels = s$id))
  has <- s[s$n_days > 0, ]
  span <- vapply(split(as.numeric(w$date), factor(w$id, levels = has$id)), range, numeric(2))
  c(
    tdc_line("every gauge day is the pinned read's, in five columns", nrow(ref$gauge),
             tdc_rows(part(ref$gauge), ref$gauge, c("id", "date"), cols)),
    tdc_line("every day of a placed logger is the scored one", nrow(ref$logger),
             tdc_rows(part(ref$logger), ref$logger, c("id", "date"), cols)),
    tdc_line("every day of a logger with no reach is a fresh read's (a check of the writing alone)", nrow(ref$fresh),
             tdc_rows(part(ref$fresh), ref$fresh, c("id", "date"), cols)),
    tdc_count("days of no other site", nrow(w) - nrow(ref$gauge) - nrow(ref$logger) - nrow(ref$fresh), 0),
    tdc_count("gauges", sum(s$kind == "gauge"), 303), tdc_count("loggers", sum(s$kind == "logger"), 50),
    tdc_line("each site's first day, last day and number of days", nrow(s),
             sum(s$n_days != as.vector(n)) + sum(as.numeric(has$first_date) != span[1, ]) +
               sum(as.numeric(has$last_date) != span[2, ]))
  )
}

# 2. Air: seeded days read again from the cube's own files with terra, at every site. A site whose
# own cell has no data takes the cell cd moved it to, named in `ref$cells` (id, x, y).
tdc_air <- function(dir, ref) {
  a <- tdc_read(dir, "air_daily")
  s <- tdc_read(dir, "station", c("id", "lon", "lat", "air_cell"))
  days <- seq(ref$window[1], ref$window[2], by = "day")
  n <- table(a$id)
  again <- anyDuplicated(match(a$id, names(n)) * 1e6 + as.numeric(a$date))
  pick <- withr::with_seed(425, sort(sample(days, 60)))
  x <- merge(s[s$id %in% a$id, ], ref$cells, by = "id")
  cells <- cbind(ifelse(x$moved, x$x, x$lon), ifelse(x$moved, x$y, x$lat))
  a <- a[a$date %in% pick, ]
  # whether the cell under each site holds data, asked of the cube and not of cd
  under <- is.na(terra::extract(terra::rast(ref$cube(2010L))[[1]], as.matrix(x[c("lon", "lat")]))[[1]])
  off <- 0
  worst <- 0
  for (y in unique(format(pick, "%Y"))) {
    r <- terra::rast(ref$cube(as.integer(y)))
    d <- pick[format(pick, "%Y") == y]
    v <- terra::extract(r[[match(format(d), names(r))]], cells)
    for (k in seq_along(d)) {
      got <- a$t_air_c[a$date == d[k]][match(x$id, a$id[a$date == d[k]])]
      e <- abs(got - v[[k]])
      off <- off + sum(is.na(e) | e > 1e-5)
      worst <- max(worst, e, na.rm = TRUE)
    }
  }
  c(
    tdc_line(sprintf("air on %d seeded days read from the cube with terra, at every site with air (%d moved a cell)",
                     length(pick), sum(x$moved)), length(pick) * nrow(x), off, worst),
    tdc_line("every site with air has every day of the window once", length(n),
             sum(n != length(days)) + again),
    tdc_line("air_cell is neighbour exactly where the cell under the site holds no data", nrow(x),
             sum(!tdc_same(x$air_cell, ifelse(under, "neighbour", "own"))) + sum(!is.na(s$air_cell) & !s$id %in% x$id)),
    tdc_set("sites with no air", setdiff(s$id, names(n)), "08NHX18")
  )
}

# 3. The network. `ref$n` is the database's own count, `ref$walks` and `ref$rows` answers of its own
# to seeded reaches: the end a recursive query walks to, and the reach's columns.
tdc_network <- function(dir, ref) {
  t <- tdc_read(dir, "network")
  i <- match(t$downstream_id, t$linear_feature_id)
  step <- !is.na(t$downstream_id)
  # no loop: taking away every reach nothing flows into, again and again, leaves none
  left <- rep(TRUE, nrow(t))
  into <- tabulate(i[step & !is.na(i)], nrow(t))
  now <- which(into == 0L)
  while (length(now)) {
    left[now] <- FALSE
    b <- i[now]
    b <- b[!is.na(b)]
    # only the reaches just below are looked at, or each round would cost the whole table
    below <- unique(b)
    into[below] <- into[below] - tabulate(match(b, below), length(below))
    now <- below[into[below] == 0L]
  }
  node <- step & !is.na(i) & t$downstream_method %in% "node"
  gap <- which(step & !t$downstream_method %in% "node")
  line <- function(id) sf::st_geometry(ref$looked_lines)[match(id, ref$looked_lines$linear_feature_id)]
  long <- as.numeric(sf::st_length(line(ref$rows$linear_feature_id))) -
    t$length_m[match(ref$rows$linear_feature_id, t$linear_feature_id)]
  apart <- as.numeric(sf::st_distance(line(t$linear_feature_id[gap]), line(t$downstream_id[gap]), by_element = TRUE))
  w <- ref$walks
  cols <- setdiff(names(ref$rows), "linear_feature_id")
  c(
    tdc_count("reaches", nrow(t), 4510368), tdc_count("reaches in the database", ref$n, nrow(t)),
    tdc_line("no reach is held twice", nrow(t), sum(duplicated(t$linear_feature_id))),
    tdc_line("every step lands on a reach in the table, and has a way of joining", sum(step),
             sum(is.na(i[step])) + sum(is.na(t$downstream_method) == step)),
    tdc_line("the gap at every step that is not at a shared point, against sf", length(gap),
             sum(!(abs(apart - t$downstream_gap_m[gap]) <= 0.06)) + sum(!is.na(t$downstream_gap_m[-gap])),
             max(abs(apart - t$downstream_gap_m[gap]))),
    tdc_line("length of seeded reaches, of those beside a gap and of two the atlas's own column gets wrong, against sf",
             nrow(ref$rows), sum(!(abs(long) <= 0.001)), max(abs(long))),
    tdc_line("no reach is in a loop", nrow(t), sum(left)),
    tdc_line("the upstream area never falls at a shared point", sum(node),
             sum(!(t$upstream_area_ha[node] <= t$upstream_area_ha[i[node]] * (1 + 1e-9)))),
    tdc_line("every column of seeded reaches against a query of its own", nrow(ref$rows) * length(cols),
             tdc_rows(t[t$linear_feature_id %in% ref$rows$linear_feature_id, ], ref$rows, "linear_feature_id", cols)),
    tdc_line("the end of seeded reaches against a recursive query's walk", nrow(w),
             sum(!tdc_same(t$end_id[match(w$linear_feature_id, t$linear_feature_id)], w$end_id))),
    tdc_line("an end is its own end, and every reach shares the end of the one below it", nrow(t),
             sum(t$end_id[!step] != t$linear_feature_id[!step]) +
               sum(t$end_id[step] != t$end_id[i[step]], na.rm = TRUE))
  )
}

# 4. Places, against the reaches' own lines (`ref$lines`, sf in BC Albers, linear_feature_id).
tdc_places <- function(dir, ref) {
  s <- tdc_read(dir, "station")
  ids <- tdc_read(dir, "network", "linear_feature_id")$linear_feature_id
  p <- s[!is.na(s$linear_feature_id), ]
  pt <- sf::st_transform(sf::st_as_sf(p[c("lon", "lat")], coords = c("lon", "lat"), crs = 4326), 3005)
  ln <- sf::st_geometry(ref$lines)[match(p$linear_feature_id, ref$lines$linear_feature_id)]
  far <- as.numeric(sf::st_distance(pt, ln, by_element = TRUE))
  stream <- ref$lines$gnis_name[match(s$linear_feature_id, ref$lines$linear_feature_id)]
  plain <- function(x) gsub("[^A-Z ]", "", chartr("\u00c9\u00c8", "EE", toupper(x)))
  other <- s$kind == "gauge" & !is.na(stream) & !mapply(grepl, plain(stream), plain(s$name), fixed = TRUE)
  # metres up the line, which the atlas draws from its lower end
  up <- as.numeric(mapply(function(a, b) {
    sf::st_line_project(sf::st_sfc(a, crs = 3005), sf::st_sfc(b, crs = 3005))
  }, lapply(ln, function(g) sf::st_zm(g)), sf::st_geometry(pt)))
  c(
    tdc_set("sites with no location", s$id[is.na(s$lon) | is.na(s$lat)], "08NHX18"),
    tdc_line("every site's reach is in the network", nrow(p), sum(!p$linear_feature_id %in% ids)),
    tdc_line("every site has a reach or a reason", nrow(s), sum(is.na(s$linear_feature_id) == is.na(s$not_placed))),
    tdc_line("distance from site to reach against sf, each within the snap's 1,000 m", nrow(p),
             sum(!(abs(far - p$reach_distance_m) <= 0.06 & p$reach_distance_m <= 1000)),
             max(abs(far - p$reach_distance_m))),
    tdc_line("metres up the reach against sf", nrow(p), sum(!(abs(up - p$reach_up_m) <= 0.06)),
             max(abs(up - p$reach_up_m))),
    tdc_line("each site's location and regulation flag, read again from HYDAT and the loggers' own tables",
             nrow(ref$where),
             tdc_rows(s[!is.na(s$lon), ], ref$where, "id", c("lon", "lat", "regulated"))),
    tdc_line("each logger's reach, read again from the loggers' own tables", sum(s$kind == "logger"),
             sum(!tdc_same(s$linear_feature_id, ref$where$reach[match(s$id, ref$where$id)])[s$kind == "logger"])),
    tdc_set("sites on a reach whose traits are another stream's", s$id[s$trait_status %in% "other_line"], character()),
    tdc_set("gauges placed by hand", s$id[s$kind == "gauge" & s$placed_by %in% "checked"],
            c("08MH028", "08NM240", "08OA003")),
    tdc_set("gauges with another stream's line nearer, by 30 m or more, that drains half to twice as much", ref$nearer,
            "08EE012"),  # at the mouth of its own creek, so the creek it joins is the nearer line
    # each held against the gauge's distance and area: nine on or beside a lake or reservoir they are named for,
    # the Chilliwack, which the atlas calls the Vedder there, and Cedar Creek, whose nearest line is Blakeny Creek
    tdc_set("gauges on a stream the atlas gives a name that is not in theirs", s$id[other],
            c("08HC006", "08HD025", "08HD031", "08HD033", "08JB007", "08MH001", "08MH149", "08MH166", "08ND026",
              "08NH127", "08NM143")),
    tdc_set("test gauges on another reach than the frame's",
            ref$frame$station_number[!tdc_same(s$linear_feature_id[match(ref$frame$station_number, s$id)],
                                               ref$frame$linear_feature_id)],
            c("08KH006", "08MH141", "08NM050"))
  )
}

# 5. Traits, against the frame's and the published parts read with arrow (`ref$reach`). At the gauges
# of `ref$area` the published area is the reach's and the frame's the polygon's.
tdc_traits <- function(dir, ref) {
  s <- tdc_read(dir, "station")
  tr <- ref$traits
  f <- ref$frame
  i <- match(f$station_number, s$id)
  r <- ref$reach
  other <- s[!is.na(s$linear_feature_id) & !s$test, ]
  j <- match(other$linear_feature_id, r$linear_feature_id)
  same <- f$linear_feature_id == s$linear_feature_id[i]
  k <- match(f$linear_feature_id, r$linear_feature_id)
  off <- 0
  worst <- 0
  for (v in tr) {
    use <- same & !(v == "log_area" & f$station_number %in% ref$area)
    e <- abs(f[[v]][use] - r[[v]][k[use]]) / pmax(1, abs(f[[v]][use]))
    off <- off + sum(!(e <= 1e-9))
    worst <- max(worst, e, na.rm = TRUE)
  }
  placed <- !is.na(s$linear_feature_id)
  c(
    tdc_line("the test gauges' traits are the frame's", length(tr) * nrow(f),
             sum(vapply(tr, function(v) sum(!tdc_same(s[[v]][i], f[[v]])), 0)) + sum(s$traits_from[i] != "test")),
    tdc_line("every other placed site's traits are its reach's published row", (length(tr) + 1) * nrow(other),
             sum(vapply(c(tr, "trait_status"), function(v) sum(!tdc_same(other[[v]], r[[v]][j])), 0)) +
               sum(other$traits_from != "reach")),
    tdc_line(sprintf("the published rows give the frame's traits at the %d test gauges on its reach, area at %s aside",
                     sum(same), paste(ref$area, collapse = ", ")),
             sum(same) * length(tr) - length(ref$area), off, worst),
    tdc_line("a site with no reach has no trait", sum(!placed),
             sum(!is.na(s[!placed, c(tr, "traits_from", "trait_status")])))
  )
}

# Whether each row of the leave-out table `lo` should read yes, no or unknown, told without the code
# that made it: `s` and `t` are the station and network tables as written, `up` the pairs of reaches
# (a, b) the database's own function calls one upstream of the other. Each site's reach is followed
# down `t` a step at a time, every site at once.
tdc_related <- function(lo, s, t, up) {
  reach <- unique(s$linear_feature_id[!is.na(s$linear_feature_id)])
  n <- length(reach)
  m <- diag(TRUE, n)  # two sites on one reach
  below <- match(t$downstream_id, t$linear_feature_id)
  is_site <- match(seq_len(nrow(t)), match(reach, t$linear_feature_id))
  now <- match(reach, t$linear_feature_id)
  for (k in seq_len(50000)) {
    now <- below[now]
    if (all(is.na(now))) break
    hit <- which(!is.na(is_site[now]))
    m[cbind(hit, is_site[now[hit]])] <- TRUE
  }
  if (!all(is.na(now))) return(rep(NA_character_, nrow(lo)))  # a loop
  m[cbind(match(up$a, reach), match(up$b, reach))] <- TRUE
  m <- m | t(m)
  a <- match(s$linear_feature_id[match(lo$id, s$id)], reach)
  b <- match(s$linear_feature_id[match(lo$other_id, s$id)], reach)
  ifelse(is.na(a) | is.na(b), "unknown", ifelse(m[cbind(a, b)], "yes", "no"))
}

# 6. The test: the frame's gauges, groups and connected pairs, and the stored logger frame's.
tdc_test <- function(dir, ref) {
  s <- tdc_read(dir, "station", c("id", "kind", "test", "test_group", "linear_feature_id"))
  season <- tdc_read(dir, "test_season")
  lo <- tdc_read(dir, "test_leave_out")
  f <- ref$frame
  g <- f$station_number
  pair <- paste(lo$id, lo$other_id)
  at <- function(a, b) match(paste(a, b), pair)
  m <- expand.grid(a = seq_along(g), b = seq_along(g))
  m <- m[m$a != m$b, ]
  i <- at(g[m$a], g[m$b])
  lg <- ref$logger_sites
  ml <- expand.grid(a = seq_len(nrow(lg)), b = seq_along(g))
  j <- at(lg$station_number[ml$a], g[ml$b])
  none <- s$id[is.na(s$linear_feature_id)]
  grp <- function(x) s$test_group[match(x, s$id)]
  related <- tdc_related(lo, s, tdc_read(dir, "network", c("linear_feature_id", "downstream_id")), ref$upstream)
  c(
    tdc_set("the sites marked as the test are the frame's: differing",
            setdiff(union(s$id[s$test], g), intersect(s$id[s$test], g)),
            character()),
    tdc_count("test gauges", sum(s$test), 209),
    tdc_count("gauge seasons", sum(season$pool == "gauge"), 889),
    tdc_count("gauges with a season", length(unique(season$id[season$pool == "gauge"])), 209),
    tdc_count("logger seasons", sum(season$pool == "logger"), 62),
    tdc_count("loggers with a season", length(unique(season$id[season$pool == "logger"])), 28),
    tdc_line("the scored seasons are the frame's and the logger frame's", nrow(season),
             tdc_rows(season, ref$truth, c("id", "year"), character())),
    tdc_line("test groups against the frame's", length(g), sum(!tdc_same(grp(g), f$fold))),
    tdc_line("test groups against the logger frame's", nrow(ref$logger_all),
             sum(!tdc_same(grp(ref$logger_all$station_number), ref$logger_all$fold))),
    tdc_count("rows of the leave-out table: 237 scored sites, 352 others each", nrow(lo), 237 * 352),
    tdc_line("no pair is held twice, nor a site with itself", nrow(lo),
             sum(duplicated(pair)) + sum(lo$id == lo$other_id)),
    tdc_line("connected pairs of the test gauges against the frame's", length(i),
             sum(!tdc_same(lo$connected[i], ifelse(ref$related[cbind(m$a, m$b)], "yes", "no")))),
    tdc_line("loggers and test gauges connected against the logger frame's", length(j),
             sum(!tdc_same(lo$connected[j], ifelse(ref$logger_related[cbind(ml$a, ml$b)], "yes", "no")))),
    tdc_line("a pair shares a group where the two groups are one", nrow(lo),
             sum(!tdc_same(lo$same_group, grp(lo$id) == grp(lo$other_id)))),
    tdc_line("unknown exactly where a site has no reach", nrow(lo),
             sum((lo$connected == "unknown") != (lo$other_id %in% none | lo$id %in% none))),
    tdc_line("every pair against the network table walked down and the database's own upstream function", nrow(lo),
             sum(!tdc_same(lo$connected, related) | is.na(related))),
    tdc_line("connected one way is connected the other, where both are scored", sum(lo$other_id %in% lo$id),
             sum(!tdc_same(lo$connected, lo$connected[match(paste(lo$other_id, lo$id), pair)])[lo$other_id %in% lo$id]))
  )
}

# 7. Observed degree days, made from the days as written by `ref$gsdd_year` on `ref$map` (lapply, or
# a parallel one).
tdc_degree_days <- function(dir, ref) {
  season <- tdc_read(dir, "test_season")
  w <- tdc_read(dir, "water_daily", c("id", "date", "t_mean_c"))
  w <- split(w[w$id %in% season$id, ], w$id[w$id %in% season$id])
  # a hundred seasons a job: starting a process costs more than a season does
  k <- seq_len(nrow(season))
  got <- unlist(ref$map(unname(split(k, (k - 1L) %/% 100L)), function(rows) {
    vapply(rows, function(i) {
      x <- w[[season$id[i]]]
      g <- ref$gsdd_year(x$date, x$t_mean_c, season$year[i])
      if (length(g) == 1L) g else NA_real_
    }, 0)
  }))
  e <- abs(got - season$gsdd_obs)
  tdc_line("observed degree days of every scored season, from the days as written", nrow(season),
           sum(!(e <= 1e-9 * pmax(1, season$gsdd_obs))), max(e, na.rm = TRUE))
}

# 8. The baseline's scores from the files alone, at the tracked reports' precision (`ref$reported`:
# pool, run, and the value as the report prints it).
tdc_baseline <- function(dir, ref) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  f <- function(t) DBI::dbQuoteString(con, file.path(dir, paste0(t, ".parquet")))
  got <- DBI::dbGetQuery(con, sprintf("
    SELECT pool, run, avg(mae) AS mae, count(*)::int AS sites FROM (
      SELECT p.pool, CASE WHEN p.holdout = 'own' THEN 'benchmark' ELSE p.holdout || ' ' || p.candidate END AS run,
             p.id, avg(abs(p.gsdd_pred - s.gsdd_obs)) AS mae
      FROM read_parquet(%s) p JOIN read_parquet(%s) s USING (id, year, pool) GROUP BY ALL)
    GROUP BY ALL", f("test_score"), f("test_season")))
  r <- ref$reported
  i <- match(paste(r$pool, r$run), paste(got$pool, got$run))
  say <- vapply(seq_len(nrow(r)), function(k) {
    digits <- nchar(sub("^[^.]*[.]?", "", r$value[k]))
    v <- formatC(got$mae[i[k]], format = "f", digits = digits)
    sprintf("%s, %s: %s degree days at %d sites, the report's %s -> %s", r$pool[k], r$run[k], v, got$sites[i[k]],
            r$value[k],
            if (identical(v, r$value[k])) "pass" else "FAIL")
  }, "")
  c(say, tdc_count("sets of predictions", nrow(got), nrow(r)))
}

# 9. Flags, against the tracked reports: days per gauge (`ref$edge`: station_number, days) and the
# one-value seasons (`ref$stuck`: "<id> <year>"), whose gauges read one value throughout.
tdc_flags <- function(dir, ref) {
  w <- tdc_read(dir, "water_daily", c("id", "date", "t_mean_c", "flag"))
  s <- tdc_read(dir, "station", c("id", "kind", "n_days", "edge_screened"))
  e <- table(w$id[w$flag %in% "edge_day"])
  long <- s$kind == "gauge" & s$n_days >= 365
  values <- tapply(round(w$t_mean_c, 6), w$id, function(v) length(unique(v)))
  one <- names(values)[values == 1]
  c(
    tdc_count("flagged days beside a gap", sum(e), sum(ref$edge$days)),
    tdc_line("flagged days at each gauge against the fill's report", nrow(ref$edge),
             sum(!tdc_same(as.vector(e[ref$edge$station_number]), ref$edge$days)) +
               sum(!names(e) %in% ref$edge$station_number)),
    tdc_set("gauges that read one value on every day (named in the README)", one, unique(sub(" .*$", "", ref$stuck))),
    tdc_line("those gauges are flagged on every day, and no other site's day is", sum(w$id %in% one),
             sum(w$id %in% one != (w$flag %in% "one_value"))),
    tdc_count("days of 08LG048 (the README's number)", sum(w$id == "08LG048" & w$t_mean_c == 4), 586),
    tdc_count("days of 08NG065 in 2013 with a mean above 28 degrees (the README's number)",
              sum(w$id == "08NG065" & format(w$date, "%Y") == "2013" & w$t_mean_c > 28), 55),
    tdc_set("flags in use", stats::na.omit(unique(w$flag)), c("edge_day", "one_value")),
    tdc_count("gauges with 365 days or more, those the fill's report fitted", sum(long), ref$screened),
    tdc_line("edge_screened is TRUE at those with another in their sub-drainage, and nowhere else", nrow(s),
             sum(s$edge_screened != (long & substr(s$id, 1, 3) %in% names(which(table(substr(s$id[long], 1, 3)) > 1)))))
  )
}

# 10. The zip, unpacked in an empty folder, and the dictionary in it against the files' own types.
tdc_files <- function(dir, ref) {
  out <- tempfile("unzipped")
  dir.create(out)
  on.exit(unlink(out, recursive = TRUE))
  utils::unzip(file.path(dir, ref$zip), exdir = out)
  m <- jsonlite::read_json(file.path(out, "manifest.json"))
  name <- vapply(m$files, `[[`, "", "name")
  f <- file.path(out, name)
  d <- tdc_read(out, "column")
  tables <- sub("[.]parquet$", "", grep("[.]parquet$", name, value = TRUE))
  as_type <- c(string = "string", int32 = "int32", double = "double", float = "float", date = "date32[day]",
               bool = "bool")
  # never arrow::open_dataset(): it stops in a session that has loaded terra
  whole <- lapply(stats::setNames(nm = tables), function(t) {
    x <- arrow::read_parquet(file.path(out, paste0(t, ".parquet")), as_data_frame = FALSE)
    list(schema = x$schema, rows = x$num_rows)
  })
  off <- vapply(tables, function(t) {
    s <- whole[[t]]$schema
    w <- d[d$table == t, ]
    as.integer(!identical(s$names, w$column) ||
                 !identical(unname(vapply(s$fields, function(x) x$type$ToString(), "")), unname(as_type[w$type])))
  }, 1L)
  rows <- vapply(m$files, function(o) if (is.null(o$rows)) NA_real_ else as.numeric(o$rows), 0)
  have <- vapply(name, function(x) {
    if (endsWith(x, ".parquet")) as.numeric(whole[[sub("[.]parquet$", "", x)]]$rows) else NA_real_
  }, 0)
  c(
    tdc_set("files in the zip", list.files(out), c(name, "manifest.json")),
    tdc_line("each file unpacked has the manifest's md5, sha256, size and rows", length(f),
             sum(unname(tools::md5sum(f)) != vapply(m$files, `[[`, "", "md5")) +
               sum(unname(tools::sha256sum(f)) != vapply(m$files, `[[`, "", "sha256")) +
               sum(file.size(f) != vapply(m$files, function(o) as.numeric(o$bytes), 0)) + sum(!tdc_same(rows, have))),
    tdc_line("the manifest in the zip is the one beside it", 1L,
             as.integer(!identical(unname(tools::md5sum(file.path(out, "manifest.json"))),
                                   unname(tools::md5sum(file.path(dir, "manifest.json")))))),
    tdc_line("the files beside the zip are the ones in it", length(f),
             sum(unname(tools::md5sum(f)) != unname(tools::md5sum(file.path(dir, name))))),
    tdc_line("each table's columns and types are the dictionary's", length(tables),
             sum(off) + sum(!unique(d$table) %in% tables))
  )
}

tdc_checks <- list(water = tdc_water, air = tdc_air, network = tdc_network, places = tdc_places, traits = tdc_traits,
                   test = tdc_test, degree_days = tdc_degree_days, baseline = tdc_baseline, flags = tdc_flags,
                   files = tdc_files)
tdc_titles <- c(water = "Water", air = "Air", network = "Network", places = "Places", traits = "Traits",
                test = "The test",
                degree_days = "Observed degree days", baseline = "The baseline from the files alone", flags = "Flags",
                files = "The zip and the dictionary")

# One fault for each check, in the copy of the files in `dir`. Returns what it did.
tdc_plant <- function(check, dir) {
  edit <- function(table, change) {
    f <- file.path(dir, paste0(table, ".parquet"))
    t <- arrow::read_parquet(f, as_data_frame = FALSE)
    x <- change(as.data.frame(t))
    unlink(f)  # a link to the built file, never the built file itself
    arrow::write_parquet(arrow::arrow_table(x, schema = t$schema), f, compression = "zstd")
  }
  switch(check,
    water = {
      edit("water_daily", function(x) {
        x$t_mean_c[1000] <- x$t_mean_c[1000] + 0.001
        x
      })
      "one day's mean 0.001 degrees higher"
    },
    air = {
      edit("air_daily", function(x) {
        i <- x$id == x$id[1]
        x$t_air_c[i] <- c(x$t_air_c[i][-1], 0)
        x
      })
      "one site's air a day early"
    },
    network = {
      edit("network", function(x) {
        i <- which(!is.na(x$downstream_id))[1]
        x$downstream_id[match(x$downstream_id[i], x$linear_feature_id)] <- x$linear_feature_id[i]
        x
      })
      "a reach made to flow into the one above it"
    },
    places = {
      edit("station", function(x) {
        i <- which(!is.na(x$linear_feature_id))[1:2]
        x$linear_feature_id[i] <- x$linear_feature_id[rev(i)]
        x
      })
      "two sites' reaches exchanged"
    },
    traits = {
      edit("station", function(x) {
        i <- which(x$test)[1]
        x$glacier[i] <- x$glacier[i] + 1e-6
        x
      })
      "one test gauge's glacier cover 0.000001 higher"
    },
    test = {
      edit("test_leave_out", function(x) {
        # a site that is never scored: only the walk and the database can tell
        x$connected[which(x$connected == "yes" & !x$other_id %in% x$id)[1]] <- "no"
        x
      })
      "a connected site that is never scored called not connected"
    },
    degree_days = {
      edit("test_season", function(x) {
        x$gsdd_obs[10] <- x$gsdd_obs[10] + 0.01
        x
      })
      "one season's observed degree days 0.01 higher"
    },
    baseline = {
      edit("test_score", function(x) {
        i <- x$pool == "gauge" & x$candidate == "regression" & x$holdout == "blocked"
        x$gsdd_pred[i] <- x$gsdd_pred[i] + 5
        x
      })
      "the baseline's predictions 5 degree days higher"
    },
    flags = {
      edit("water_daily", function(x) {
        x$flag[which(x$flag == "edge_day")[1]] <- NA
        x
      })
      "one flagged day with its flag taken off"
    },
    files = {
      edit("test_score", function(x) x[-1, ])
      "a table beside the zip one row shorter than the one in it"
    },
    stop("no check called ", check, call. = FALSE)
  )
}
