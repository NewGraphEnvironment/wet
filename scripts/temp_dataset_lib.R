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
      if (length(v) != 1L || is.na(v) || !nzchar(format(v))) stop("the source ", s$source_id, " has no ", k,
                                                                  call. = FALSE)
    }
  }
  got <- lapply(Filter(function(s) is.function(s$read), sources), function(s) {
    r <- s$read()
    for (part in names(tds_read_cols)) {
      miss <- setdiff(tds_read_cols[[part]], names(r[[part]]))
      if (length(miss)) stop("the source ", s$source_id, " gives no ", part, " ", paste(miss, collapse = ", "),
                             call. = FALSE)
      r[[part]] <- as.data.frame(r[[part]])[tds_read_cols[[part]]]
    }
    if (anyDuplicated(r$sites$id)) {
      stop("the source ", s$source_id, " lists ", r$sites$id[duplicated(r$sites$id)][1], " twice", call. = FALSE)
    }
    for (part in c("water", "air")) {
      lost <- setdiff(r[[part]]$id, r$sites$id)
      if (length(lost)) stop("the source ", s$source_id, " has ", part, " for ", lost[1], ", not one of its sites",
                             call. = FALSE)
      if (anyDuplicated(r[[part]][c("id", "date")])) stop("the source ", s$source_id, " repeats a day of ", part,
                                                          call. = FALSE)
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
    stop("the network holds a loop, above ", format(tree$linear_feature_id[to[loop][1]], scientific = FALSE),
         call. = FALSE)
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
# The sites whose sensor reads one value from their first day to their last, in `water` (id, t_min_c,
# t_max_c).
tds_one_value <- function(water) {
  id <- factor(water$id)
  names(which(tapply(water$t_min_c, id, min) == tapply(water$t_max_c, id, max)))
}
# A flag per row of `water` (id, date); no value moves. `edge`: station_number and date, the days
# wet_temp_fill() screened. `one_value`: the sites above, flagged on every day; where both apply the
# flag is theirs.
tds_flags <- function(water, edge, one_value) {
  key <- paste(water$id, water$date)
  want <- paste(edge$station_number, edge$date)
  if (!all(want %in% key)) stop("a screened day is not in the record: ", want[!want %in% key][1], call. = FALSE)
  out <- ifelse(key %in% want, "edge_day", NA_character_)
  out[water$id %in% one_value] <- "one_value"
  out
}
# Whether each site could be screened at all: a gauge with a fit, which takes 365 days, and another
# such gauge in its sub-drainage to be compared with (a day with no peer is always kept).
tds_edge_screened <- function(sites, fitted) {
  pool <- substr(fitted, 1, 3)
  sites$kind == "gauge" & sites$id %in% fitted[pool %in% pool[duplicated(pool)]]
}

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
  if (!identical(names(d), c("table", "column", "type", "unit", "meaning"))) {
    stop(f, " has other columns", call. = FALSE)
  }
  bad <- is.na(d$table) | is.na(d$column) | is.na(d$meaning) | !d$type %in% names(tds_types) |
    duplicated(d[c("table", "column")])
  if (any(bad)) {
    stop(f, " does not describe ", d$table[bad][1], ".", d$column[bad][1], " once, with a type and a meaning",
         call. = FALSE)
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
  if (length(extra)) stop(table, " has a column the dictionary does not describe: ", paste(extra, collapse = ", "),
                          call. = FALSE)
  if (!identical(names(x), d$column)) stop(table, " has its columns in another order than the dictionary",
                                           call. = FALSE)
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
  Sys.chmod(f, "0644", use_umask = FALSE)
  Sys.setFileTime(f, as.POSIXct("2027-01-01 00:00:00", tz = "UTC"))
  zip <- file.path(normalizePath(dirname(zip)), basename(zip))
  unlink(zip)
  st <- withr::with_dir(dir, withr::with_envvar(c(TZ = "UTC", ZIPOPT = NA, ZIP = NA), {
    system2("zip", c("-X", "-D", "-q", "-n", ".parquet", shQuote(zip), shQuote(files)))
  }))
  if (!identical(st, 0L)) stop("zip failed with status ", st, call. = FALSE)
  invisible(zip)
}

# ---- version 1's own facts --------------------------------------------------------------------------
tds_zip_name <- paste0("water_temperature_fwa_", tds_version, ".zip")
tds_reaches <- 4510368
# Three gauges whose reach was read off the atlas by hand. The snap chooses by area alone, and took the
# next creek over for Premier Creek (Sybil Creek, 366 m off, where Premier Creek's own line is under a
# metre off) and for Two Forty Creek (Two Forty-One Creek, 455 m off, its own 3 m off), and a side
# channel for the Fraser at Steveston, whose watershed polygon is the river's.
tds_by_hand <- c("08MH028" = 701650957, "08NM240" = 707348289, "08OA003" = 59137319)
tds_bucket <- "fresh-bc"
tds_url <- paste0("https://fresh-bc.s3.us-west-2.amazonaws.com/", tds_id)

# The sources of version 1, in the order the table lists them. `read` names the sources that give
# sites and the function each is read by. A logger series' terms and credit are its registry's.
tds_sources <- function(read) {
  day <- as.Date
  one <- function(source_id, what, licence, credit, url, read_date) {
    list(source_id = source_id, what = what, licence = licence, credit = credit, url = url, read_date = day(read_date),
         read = read[[source_id]])
  }
  series <- function(k, what, read_date) {
    s <- wet:::wet_logger_sites(k, tbl_series[[k]])
    m <- wet:::wet_logger_manifest(k, tbl_series[[k]])
    own <- unique(s[c("licence", "credit")])
    if (nrow(own) != 1L) stop("the series ", k, " has more than one licence or credit", call. = FALSE)
    one(k, what, own$licence, own$credit, sub("^.*(https?://[^ ,]+)$", "\\1", own$credit), read_date)
  }
  federal <- paste("May be distributed or copied with an acknowledgement; the raw information may not be bundled and",
                   "resold (https://wateroffice.ec.gc.ca/disclaimer_info_e.html, read 2027-01-01)")
  era5_land <- function(id, what, read_date) {
    one(id, what, "CC BY 4.0",
        paste("Munoz-Sabater, J., Dutra, E., Agusti-Panareda, A., et al. (2021). ERA5-Land: a state-of-the-art global",
              "reanalysis dataset for land applications. Earth System Science Data, 13, 4349-4383,",
              "https://doi.org/10.5194/essd-13-4349-2021. Contains modified Copernicus Climate Change Service",
              "information"),
        "https://doi.org/10.24381/cds.e2161bac", read_date)
  }
  list(
    one("eccc", "Water temperature at the 303 gauges: near real-time, provisional", federal,
        paste("Environment and Climate Change Canada, Water Survey of Canada. Near real-time water temperature,",
              "as archived by water-temp-bc (https://www.newgraphenvironment.com/water-temp-bc/)"),
        "https://wateroffice.ec.gc.ca/", "2026-12-03"),
    series("nhg", "Water temperature at the 32 Nechako loggers", "2026-11-27"),
    series("ubr", "Water temperature at the 18 Upper Bulkley loggers", "2026-12-04"),
    one("hydat",
        paste("The gauges' names, locations, drainage areas and regulation flag; 07FA008 and 08FB012 are not in it,",
              "and theirs are from the station list of the R package tidyhydat"), federal,
        "Environment and Climate Change Canada, Water Survey of Canada. HYDAT, release of 2026-07-17",
        "https://collaboration.cmc.ec.gc.ca/cmc/hydrometrics/www/", "2026-09-28"),
    era5_land("era5_land", "Daily mean air temperature", "2026-12-03"),
    era5_land("era5_land_snow", "The snow behind the traits snowmelt_doy_50 and swe_max", "2026-10-14"),
    one("fwa", "The stream network, and the traits log_area, glacier, lake_cover, e_km and n_km",
        "Open Government Licence - British Columbia",
        "Contains information licensed under the Open Government Licence - British Columbia",
        "https://www2.gov.bc.ca/gov/content/data/geographic-data-services/topographic-data/freshwater", "2026-04-22"),
    one("fwapg", "The Freshwater Atlas as a database, with its upstream and downstream functions", "MIT",
        "Norris, S. fwapg: PostgreSQL tools for working with the BC Freshwater Atlas",
        "https://github.com/smnorris/fwapg", "2026-04-22"),
    one("glo90", "The elevation behind the trait elev", "Copernicus DEM licence, free with attribution",
        "European Space Agency (2021). Copernicus Global Digital Elevation Model GLO-90",
        "https://doi.org/10.5270/ESA-c5d3d65", "2026-09-26"),
    one("new_graph",
        paste("The network's steps from reach to reach and its upstream areas, the sites' reaches, the traits, the",
              "scoring test and the baseline's scores"), "CC BY 4.0",
        "New Graph Environment Ltd. (2027). Stream temperature in British Columbia, version 1",
        "https://github.com/NewGraphEnvironment/wet", "2027-01-01")
  )
}

# One md5 over a data frame: its column names, and each column's values as bytes.
tds_md5 <- function(x) {
  f <- tempfile()
  on.exit(unlink(f))
  con <- file(f, open = "wb")
  writeBin(names(x), con)
  for (v in x) {
    if (is.character(v)) {
      k <- sort(unique(v), method = "radix")
      writeBin(k, con)
      v <- match(v, k)
    }
    v <- as.numeric(v)
    v[is.na(v)] <- -1
    writeBin(v, con, endian = "little")
  }
  close(con)
  unname(tools::md5sum(f))
}

# The counts the README gives, from the tables themselves.
tds_counts <- function(tables) {
  s <- tables$station
  season <- tables$test_season
  per <- function(pool) length(unique(season$id[season$pool == pool]))
  vapply(list(
    n_sites = nrow(s), n_gauges = sum(s$kind == "gauge"), n_loggers = sum(s$kind == "logger"), n_test = per("gauge"),
    n_scored_loggers = per("logger"), n_no_reach = sum(is.na(s$linear_feature_id)),
    n_gaps = sum(!is.na(tables$network$downstream_gap_m)),
    gap_km = round(max(tables$network$downstream_gap_m, na.rm = TRUE) / 1000),
    n_connectors = sum(tables$network$edge_type == 6010), n_no_order = sum(is.na(tables$network$stream_order)),
    n_partial = sum(s$trait_status %in% "partial"), n_neighbour = sum(s$air_cell %in% "neighbour")
  ), function(x) format(x, big.mark = ","), "")
}

# The download's README: the source under inst/extdata/temp_dataset/, its {fields} filled in.
tds_readme <- function(out, fields, f = file.path("inst", "extdata", "temp_dataset", "README.md")) {
  x <- readLines(f, encoding = "UTF-8")
  for (k in names(fields)) x <- gsub(paste0("{", k, "}"), fields[[k]], x, fixed = TRUE)
  if (any(grepl("[{][a-z_]+[}]", x))) stop("the README has a field nothing fills", call. = FALSE)
  writeLines(x, out)
}

# The report's line that names a build's files: its manifest, which lists every table, and its zip.
tds_files_line <- function(root) {
  sprintf("files: manifest md5 %s, zip md5 %s", unname(tools::md5sum(file.path(root, "manifest.json"))),
          unname(tools::md5sum(file.path(root, tds_zip_name))))
}

# ---- publishing ---------------------------------------------------------------------------------------
# What an upload has to send: the rows of `local` (name, md5) whose live copy is absent or another
# file's. `live` (name, md5) is the signed-in listing of the version's folder. A live manifest means
# the version is published, and a published version never changes.
tds_upload_plan <- function(local, live) {
  if ("manifest.json" %in% live$name) {
    stop("version ", tds_version, " is live, and a published version never changes: a correction is the next version",
         call. = FALSE)
  }
  stray <- setdiff(live$name, local$name)
  if (length(stray)) stop("the version's folder holds a file this build does not: ", paste(stray, collapse = ", "),
                          call. = FALSE)
  local[!(local$md5 == live$md5[match(local$name, live$name)]) %in% TRUE, ]
}
# Send what is missing, read every file back with no login, and only then the manifest, read back
# too. `put(name)` uploads one file and `get_md5(name)` is the md5 of what a stranger downloads.
tds_upload <- function(local, live, put, get_md5) {
  send <- tds_upload_plan(local, live)
  for (f in setdiff(send$name, "manifest.json")) put(f)
  back <- function(names) {
    for (f in names) {
      if (!identical(get_md5(f), local$md5[local$name == f])) {
        stop("read back with no login, ", f, " is not the file sent", call. = FALSE)
      }
    }
  }
  back(setdiff(local$name, "manifest.json"))
  put("manifest.json")
  back("manifest.json")
  invisible(send$name)
}
# Whether a receipt is the one of the build the report names, which cannot name it by md5, since it
# holds the time: made at the report's commit, of the manifest's files.
tds_receipt_is <- function(receipt, manifest, commit) {
  name <- vapply(manifest$files, `[[`, "", "name")
  parts <- receipt$result$parts
  identical(receipt$recipe$code$wet$commit, commit) && setequal(names(parts), name) &&
    identical(unname(vapply(parts[name], `[[`, "", "sha256")), vapply(manifest$files, `[[`, "", "sha256"))
}
tds_publish_run <- function(root, f_report, git) {
  report <- tryCatch(git("show", paste0("HEAD:", f_report)), error = function(e) character())
  if (!length(report) || any(grepl("FAIL", report)) || sum(report == tds_files_line(root)) != 1L) {
    stop("the report at HEAD, ", f_report, ", does not name these files with every check passed: ",
         tds_files_line(root), call. = FALSE)
  }
  commit <- sub("^wet commit ", "", grep("^wet commit [0-9a-f]{40}$", report, value = TRUE))
  changed <- c(git("diff", "--name-only", commit, "HEAD", "--", tds_code_files),
               git("diff", "--name-only", "HEAD", "--", tds_code_files))
  if (length(changed)) stop("changed since the files were built: ", paste(unique(changed), collapse = ", "),
                            ": build again", call. = FALSE)
  m <- jsonlite::read_json(file.path(root, "manifest.json"))
  name <- c(vapply(m$files, `[[`, "", "name"), tds_zip_name, "receipt.json", "manifest.json")
  local <- data.frame(name = name, md5 = unname(tools::md5sum(file.path(root, name))))
  i <- seq_along(m$files)
  if (!identical(local$md5[i], vapply(m$files, `[[`, "", "md5"))) {
    stop("the files are not the manifest's", call. = FALSE)
  }
  if (!tds_receipt_is(jsonlite::read_json(file.path(root, "receipt.json")), m, commit)) {
    stop("receipt.json is not the receipt of the build the report names", call. = FALSE)
  }
  aws <- function(...) {
    x <- suppressWarnings(system2("aws", shQuote(c("s3api", ...)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(x, "status"))) stop("aws ", ..1, " failed: ", paste(x, collapse = " "), call. = FALSE)
    paste(x, collapse = "\n")
  }
  listed <- jsonlite::fromJSON(aws("list-objects-v2", "--bucket", tds_bucket, "--prefix", paste0(tds_id, "/"),
                                   "--query", "{k: Contents[].Key, e: Contents[].ETag}", "--output", "json"))
  live <- data.frame(name = sub(paste0("^", tds_id, "/"), "", as.character(listed$k)),
                     md5 = gsub("\"", "", as.character(listed$e)))
  sent <- tds_upload(local, live, put = function(f) {
    message("put ", f)
    hex <- local$md5[local$name == f]
    aws("put-object", "--bucket", tds_bucket, "--key", paste(tds_id, f, sep = "/"), "--body", file.path(root, f),
        "--content-md5", jsonlite::base64_enc(as.raw(strtoi(substring(hex, seq(1, 31, 2), seq(2, 32, 2)), 16L))),
        "--content-type", switch(tools::file_ext(f), json = "application/json", md = "text/markdown; charset=utf-8",
                                 zip = "application/zip", "application/vnd.apache.parquet"))
  }, get_md5 = function(f) {
    to <- tempfile()
    on.exit(unlink(to))
    r <- curl::curl_fetch_disk(paste(tds_url, f, sep = "/"), to, handle = curl::new_handle(useragent = "wet"))
    if (r$status_code != 200L) {
      stop("reading ", f, " with no login gave HTTP ", r$status_code,
           ": is the folder water_temperature/ open to the public?", call. = FALSE)
    }
    unname(tools::md5sum(to))
  })
  message("published ", tds_id, ": ", length(sent), " files sent, ", nrow(local), " read back with no login")
}

# What a build rests on, derived from the code by test: the download's scripts, what they source or
# take from, its dictionary, README and receipt declaration, and the package's files they reach.
tds_code_files <- c(
  "R/wet_air_daily.R", "R/wet_bcenv.R", "R/wet_catalog.R", "R/wet_climr_normals.R", "R/wet_cv_folds.R",
  "R/wet_hydat.R", "R/wet_logger_daily.R", "R/wet_segment_monthly.R", "R/wet_segment_traits.R",
  "R/wet_station_daily.R", "R/wet_station_select.R", "R/wet_station_snap.R", "R/wet_temp_daily.R",
  "R/wet_temp_fill.R", "R/wet_temp_gsdd.R", "inst/extdata/temp_dataset/README.md",
  "inst/extdata/temp_dataset/column.csv", "inst/receipt/water_temperature_fwa_v1.yaml",
  "scripts/segment_traits_lib.R", "scripts/temp_baseline_lib.R", "scripts/temp_baseline_loggers_lib.R",
  "scripts/temp_baseline_loggers_rule.R", "scripts/temp_baseline_traits.R", "scripts/temp_dataset.R",
  "scripts/temp_dataset_check_lib.R", "scripts/temp_dataset_lib.R", "scripts/temp_fill_validate.R",
  "scripts/temp_kriging_network_lib.R"
)
