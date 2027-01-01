# The station temperatures, the stream network and the scoring test as one download (#425): the
# functions scripts/temp_dataset.R builds the tables with. It only defines. It calls
# scripts/temp_baseline_lib.R (tb_*), scripts/temp_baseline_loggers_lib.R (tbl_*) and
# scripts/temp_kriging_network_lib.R (tkg_*), so the three are sourced beside it, and wet's
# internals, so the package is loaded by the time they run. The checks on the written files are
# scripts/temp_dataset_check_lib.R, which calls nothing here. Tested by
# tests/testthat/test-temp_dataset_lib.R.

# A published version never changes: a correction or a new source is the next one.
tds_version <- "v1"
tds_id <- paste0("water_temperature/fwa/", tds_version)
# The HYDAT release the holdout frame was made from, by name: wb_shipped_release moves.
tds_release <- "20260717"
tds_window <- as.Date(c("2002-01-01", "2025-12-31"))

# ---- sources ------------------------------------------------------------------------------------
# A source is a list: `source_id`, `what`, `licence`, `credit`, `url`, `read_date`, and, where it
# gives sites, `read`, a function of no argument returning a list of three data frames, `sites`,
# `water` and `air`, with the columns below. Adding a source is adding one such list.
tds_source_cols <- c("source_id", "what", "licence", "credit", "url", "read_date")
tds_read_cols <- list(
  sites = c("id", "name", "kind", "lon", "lat", "test_group", "linear_feature_id", "placed_by", "not_placed",
            "regulated", "lake_outlet"),
  water = c("id", "date", "t_mean_c", "t_min_c", "t_max_c", "n_hours", "status"),
  air = c("id", "date", "t_air_c")
)

# Every source's rows, bound: `sites` (with its `source`), `water`, `air`, and `source`, the table
# of sources. A source with a field or a column missing, a site two sources hold, or a day of a
# site its source does not list stops, naming the source.
tds_gather <- function(sources) {
  ids <- vapply(sources, function(s) if (is.character(s$source_id)) s$source_id else "", "")
  if (any(!nzchar(ids)) || anyDuplicated(ids)) stop("every source needs an id of its own", call. = FALSE)
  for (s in sources) {
    for (k in tds_source_cols) {
      v <- s[[k]]
      if (length(v) != 1L || is.na(v) || !nzchar(format(v))) stop("the source ", s$source_id, " has no ", k, call. = FALSE)
    }
  }
  got <- lapply(Filter(function(s) is.function(s$read), sources), function(s) {
    r <- s$read()
    for (part in names(tds_read_cols)) {
      miss <- setdiff(tds_read_cols[[part]], names(r[[part]]))
      if (length(miss)) stop("the source ", s$source_id, " gives no ", part, " ", paste(miss, collapse = ", "), call. = FALSE)
      r[[part]] <- as.data.frame(r[[part]])[tds_read_cols[[part]]]
    }
    if (anyDuplicated(r$sites$id)) {
      stop("the source ", s$source_id, " lists ", r$sites$id[duplicated(r$sites$id)][1], " twice", call. = FALSE)
    }
    for (part in c("water", "air")) {
      lost <- setdiff(r[[part]]$id, r$sites$id)
      if (length(lost)) stop("the source ", s$source_id, " has ", part, " for ", lost[1], ", not one of its sites", call. = FALSE)
      if (anyDuplicated(r[[part]][c("id", "date")])) stop("the source ", s$source_id, " repeats a day of ", part, call. = FALSE)
    }
    r$sites$source <- rep(s$source_id, nrow(r$sites))
    r
  })
  bind <- function(part, key) {
    x <- do.call(rbind, lapply(got, `[[`, part))
    x <- x[do.call(order, c(unname(as.list(x[key])), method = "radix")), ]
    rownames(x) <- NULL
    x
  }
  sites <- bind("sites", "id")
  twice <- unique(sites$id[duplicated(sites$id)])
  if (length(twice)) {
    stop(twice[1], " is in two sources: ", paste(sites$source[sites$id == twice[1]], collapse = ", "), call. = FALSE)
  }
  source <- do.call(rbind, lapply(sources, function(s) as.data.frame(s[tds_source_cols])))
  rownames(source) <- NULL
  list(sites = sites, water = bind("water", c("id", "date")), air = bind("air", c("id", "date")), source = source)
}

# ---- the network ----------------------------------------------------------------------------------
# The last reach each reach's water passes through, following every step down, those across a gap
# between two lines included. `tree`: linear_feature_id and downstream_id, NA at an end. The step is
# doubled, so a path of any length is walked in log2(n) rounds; a loop never ends, and stops it.
tds_ends <- function(tree) {
  if (anyDuplicated(tree$linear_feature_id)) stop("the network holds a reach twice", call. = FALSE)
  below <- match(tree$downstream_id, tree$linear_feature_id)
  lost <- !is.na(tree$downstream_id) & is.na(below)
  if (any(lost)) {
    stop("the network steps to a reach it does not hold: ", format(tree$downstream_id[lost][1], scientific = FALSE),
         call. = FALSE)
  }
  to <- ifelse(is.na(below), seq_along(below), below)
  for (i in seq_len(ceiling(log2(length(to) + 1)))) to <- to[to]
  loop <- !is.na(below[to])
  if (any(loop)) {
    stop("the network holds a loop, above ", format(tree$linear_feature_id[to[loop][1]], scientific = FALSE), call. = FALSE)
  }
  tree$linear_feature_id[to]
}

# ---- what a holdout leaves out --------------------------------------------------------------------
# For every pair of `sites` (id, linear_feature_id, wscode, localcode: the last two of the reach's
# watershed), "yes", "no" or "unknown": one is upstream of the other, or both are on one reach.
# Two ways of telling, and either says yes: the watershed codes (tbl_related()), and a walk down
# `tree` (tkg_connected()). `codes_only` and `walk_only` are the pairs one of them alone connects.
# A site with no reach is unknown to all.
tds_connected <- function(sites, tree) {
  n <- nrow(sites)
  out <- matrix("unknown", n, n, dimnames = list(sites$id, sites$id))
  p <- which(!is.na(sites$linear_feature_id))
  at <- data.frame(station_number = sites$id[p], linear_feature_id = sites$linear_feature_id[p],
                   wscode = sites$wscode[p], localcode = sites$localcode[p])
  has <- !is.na(at$wscode) & !is.na(at$localcode)
  codes <- matrix(FALSE, length(p), length(p), dimnames = list(at$station_number, at$station_number))
  codes[has, has] <- tbl_related(at[has, ], at[has, ])
  codes <- codes | t(codes)
  diag(codes) <- FALSE
  # the reaches below any of the sites: all a walk from one to another can pass
  below <- match(tree$downstream_id, tree$linear_feature_id)
  now <- unique(match(at$linear_feature_id, tree$linear_feature_id))
  if (anyNA(now)) stop("a site's reach is not in the network", call. = FALSE)
  on <- logical(nrow(tree))
  while (length(now)) {
    on[now] <- TRUE
    now <- unique(below[now])
    now <- now[!is.na(now)]
    now <- now[!on[now]]
  }
  walk <- tkg_connected(tree[on, c("linear_feature_id", "downstream_id")], at)
  out[p, p] <- ifelse(codes | walk, "yes", "no")
  list(connected = out, codes_only = tkg_pairs_differ(codes & !walk, codes & FALSE),
       walk_only = tkg_pairs_differ(walk & !codes, codes & FALSE))
}

# Kilometres between every two sites, NA where one has no location.
tds_km <- function(sites) {
  out <- matrix(NA_real_, nrow(sites), nrow(sites), dimnames = list(sites$id, sites$id))
  has <- which(!is.na(sites$lon) & !is.na(sites$lat))
  at <- data.frame(station_number = sites$id[has], lon = sites$lon[has], lat = sites$lat[has])
  out[has, has] <- tbl_distance_km(at, at)
  out
}

# A row for each scored site and each other site, by `connected` and `km` above.
tds_leave_out <- function(scored, sites, connected, km) {
  if (!all(scored %in% sites$id)) stop("a scored site is not a site", call. = FALSE)
  scored <- sort(scored, method = "radix")
  n <- nrow(sites)
  out <- data.frame(id = rep(scored, each = n), other_id = rep(sites$id, length(scored)))
  i <- cbind(match(out$id, rownames(connected)), match(out$other_id, colnames(connected)))
  g <- sites$test_group
  out$same_group <- g[match(out$id, sites$id)] == g[match(out$other_id, sites$id)]
  out$connected <- connected[i]
  out$km <- round(km[i], 3)
  out <- out[out$id != out$other_id, ]
  rownames(out) <- NULL
  if (anyNA(out[c("same_group", "connected")])) stop("a pair of sites has no group or connection", call. = FALSE)
  out
}

# The sites a model may not train on when `id` is held out. blocked: every site in its test group.
# leakfree: those, and every site connected to it or not known not to be. (And never `id` itself.)
tds_left_out <- function(leave_out, id, holdout = c("blocked", "leakfree")) {
  holdout <- match.arg(holdout)
  d <- leave_out[leave_out$id == id, ]
  if (!nrow(d)) stop(id, " is not a scored site", call. = FALSE)
  d$other_id[d$same_group | (holdout == "leakfree" & d$connected != "no")]
}

# ---- flags ------------------------------------------------------------------------------------------
# A flag per row of `water` (id, date); no value moves. `edge`: station_number and date, the days
# wet_temp_fill() screened. `seasons`: station_number and year, the complete seasons (1 March to 30
# November) whose sensor reads one value. Where both apply the flag names the season.
tds_flags <- function(water, edge, seasons) {
  key <- paste(water$id, water$date)
  want <- paste(edge$station_number, edge$date)
  if (!all(want %in% key)) stop("a screened day is not in the record: ", want[!want %in% key][1], call. = FALSE)
  out <- ifelse(key %in% want, "edge_day", NA_character_)
  md <- format(water$date, "%m-%d")
  hit <- paste(water$id, format(water$date, "%Y")) %in% paste(seasons$station_number, seasons$year) &
    md >= "03-01" & md <= "11-30"
  out[hit] <- "one_value_season"
  out
}
# Whether each site was screened at all: a gauge with a fit, which takes 365 days.
tds_edge_screened <- function(sites, fitted) sites$kind == "gauge" & sites$id %in% fitted

# ---- the scores -------------------------------------------------------------------------------------
# The stored long scores of one pool (station_number, run, year, rmse, bias, gsdd, gsdd_obs; `run` is
# "benchmark" or "<holdout> <candidate>") as the two tables.
tds_scores <- function(sc, pool) {
  own <- sc$run == "benchmark"
  part <- strsplit(sc$run, " ", fixed = TRUE)
  if (any(lengths(part) != ifelse(own, 1L, 2L))) stop("a stored run is not <holdout> <candidate>", call. = FALSE)
  score <- data.frame(id = sc$station_number, year = as.integer(sc$year), pool = pool,
                      holdout = ifelse(own, "own", vapply(part, `[`, "", 1L)),
                      candidate = ifelse(own, "own", vapply(part, function(p) p[length(p)], "")),
                      gsdd_pred = sc$gsdd, rmse_c = sc$rmse, bias_c = sc$bias)
  score <- score[order(score$id, score$year, match(score$holdout, c("own", "blocked", "leakfree")),
                       match(score$candidate, c("own", "mean", "regression", "donor")), method = "radix"), ]
  season <- unique(data.frame(id = sc$station_number, year = as.integer(sc$year), pool = pool, gsdd_obs = sc$gsdd_obs))
  season <- season[order(season$id, season$year, method = "radix"), ]
  if (anyDuplicated(season[c("id", "year")])) stop("a season has two observed values", call. = FALSE)
  rownames(score) <- rownames(season) <- NULL
  list(season = season, score = score)
}

# The test's statistic: each site's mean absolute error in degree days over its seasons, then the
# mean over sites. `pred`: id, year and gsdd_pred, one row per season of `season`.
tds_statistic <- function(season, pred) {
  i <- match(paste(season$id, season$year), paste(pred$id, pred$year))
  if (anyNA(i) || nrow(pred) != nrow(season) || anyNA(pred$gsdd_pred)) {
    stop("the prediction does not hold every scored season once", call. = FALSE)
  }
  mean(tapply(abs(pred$gsdd_pred[i] - season$gsdd_obs), season$id, mean))
}

# ---- the dictionary and the files -------------------------------------------------------------------
tds_types <- c(string = "character", int32 = "numeric", double = "numeric", float = "numeric", date = "Date",
               bool = "logical")
tds_dictionary <- function(f = file.path("inst", "extdata", "temp_dataset", "column.csv")) {
  d <- utils::read.csv(f, colClasses = "character", na.strings = "", encoding = "UTF-8")
  if (!identical(names(d), c("table", "column", "type", "unit", "meaning"))) stop(f, " has other columns", call. = FALSE)
  bad <- is.na(d$table) | is.na(d$column) | is.na(d$meaning) | !d$type %in% names(tds_types) |
    duplicated(d[c("table", "column")])
  if (any(bad)) {
    stop(f, " does not describe ", d$table[bad][1], ".", d$column[bad][1], " once, with a type and a meaning", call. = FALSE)
  }
  d
}
# `x` has the table's columns, in the dictionary's order, each of its type.
tds_described <- function(x, table, dictionary) {
  d <- dictionary[dictionary$table == table, ]
  if (!nrow(d)) stop("the dictionary has no table ", table, call. = FALSE)
  miss <- setdiff(d$column, names(x))
  if (length(miss)) stop(table, " lacks the column ", paste(miss, collapse = ", "), call. = FALSE)
  extra <- setdiff(names(x), d$column)
  if (length(extra)) stop(table, " has a column the dictionary does not describe: ", paste(extra, collapse = ", "), call. = FALSE)
  if (!identical(names(x), d$column)) stop(table, " has its columns in another order than the dictionary", call. = FALSE)
  for (i in seq_len(nrow(d))) {
    v <- x[[d$column[i]]]
    want <- tds_types[[d$type[i]]]
    ok <- if (want == "numeric") is.numeric(v) && !inherits(v, "Date") else inherits(v, want)
    if (ok && d$type[i] == "int32") ok <- all(is.na(v) | (v == round(v) & abs(v) < 2^31))
    if (!ok) stop(table, ".", d$column[i], " is not of the type ", d$type[i], call. = FALSE)
  }
  invisible(x)
}
# One parquet file, its types the dictionary's. The same rows give the same bytes.
tds_write <- function(x, table, dictionary, dir, rows_per_group = 500000L) {
  tds_described(x, table, dictionary)
  type <- dictionary$type[dictionary$table == table]
  to <- list(string = arrow::utf8(), int32 = arrow::int32(), double = arrow::float64(), float = arrow::float32(),
             date = arrow::date32(), bool = arrow::bool())
  cols <- Map(function(v, ty) arrow::Array$create(if (ty == "double") as.numeric(v) else unname(v))$cast(to[[ty]]),
              as.list(x), type)
  f <- file.path(dir, paste0(table, ".parquet"))
  arrow::write_parquet(do.call(arrow::arrow_table, cols), f, compression = "zstd", chunk_size = rows_per_group)
  invisible(f)
}

# The manifest: the version, and each file's rows, size and two checksums. It holds no time, and
# lists neither the zip it sits in nor the receipt, which holds the time of the build.
tds_manifest <- function(dir, files, rows) {
  f <- file.path(dir, files)
  one <- lapply(seq_along(files), function(i) {
    list(name = files[i], rows = if (is.na(rows[i])) NULL else rows[i], bytes = file.size(f[i]),
         md5 = unname(tools::md5sum(f[i])), sha256 = unname(tools::sha256sum(f[i])))
  })
  one <- lapply(one, function(o) o[!vapply(o, is.null, NA)])
  out <- file.path(dir, "manifest.json")
  writeLines(jsonlite::toJSON(list(id = tds_id, version = tds_version, files = one), auto_unbox = TRUE, pretty = TRUE,
                              digits = NA), out)
  invisible(out)
}
# The zip of `files`, in the order given, every entry with one fixed time and mode. Parquet is
# compressed already and is stored as it is.
tds_zip <- function(dir, files, zip) {
  f <- file.path(dir, files)
  Sys.chmod(f, "0644")
  Sys.setFileTime(f, as.POSIXct("2027-01-01 00:00:00", tz = "UTC"))
  zip <- file.path(normalizePath(dirname(zip)), basename(zip))
  unlink(zip)
  st <- withr::with_dir(dir, withr::with_envvar(c(TZ = "UTC", ZIPOPT = NA), {
    system2("zip", c("-X", "-D", "-q", "-n", ".parquet", shQuote(zip), shQuote(files)))
  }))
  if (!identical(st, 0L)) stop("zip failed with status ", st, call. = FALSE)
  invisible(zip)
}
