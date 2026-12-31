# The Fraser's scenario flows as a published tree (#398, #406), for scripts/scenario_publish.R; tested by
# tests/testthat/test-scenario_publish_lib.R.
#
# The stored form is the owner's (2026-12-31): a tree of its own, discharge_scenario/fwa/v1; the pathways
# rcp45 and rcp85; the source pcic_gridded; four periods, the last 2070-2099; each of the six models and an
# `ensemble` row, their median, which is the default; no change stored; no row for a segment off its
# polygon's own line; the covered part's depth over the whole upstream area; and the polygon's basin
# deciding which segments are the Fraser's.
#
# The flows are scripts/scenario_output.R's: this reads the accumulations it kept, holds each to the line
# its tracked report gives it, and makes none.
source("scripts/scenario_output_lib.R", local = TRUE)   # so_*, sfl_*, sla_*, domain_of()

sp_id <- "discharge_scenario/fwa/v1"             # the readers' wet_scenario_id, which a test holds it to
sp_unit <- "segment_monthly"
sp_dataset <- paste(sp_id, sp_unit, sep = "/")
sp_bucket <- "fresh-bc"
sp_url <- sprintf("https://%s.s3.us-west-2.amazonaws.com/%s/manifest.json", sp_bucket, sp_id)
sp_source <- "pcic_gridded"
sp_ensemble <- "ensemble"
sp_basin <- "100"
sp_drainage <- c(`100` = "Fraser River")
sp_source_description <- paste(
  "The Pacific Climate Impacts Consortium's gridded runoff and baseflow (VIC-GL, driven by CMIP5 climate models",
  "downscaled by BCCAQ), accumulated down the Freshwater Atlas by wet: each fundamental watershed's upstream mean",
  "depth over the part of the ground above it that has a value, over the whole of the upstream area. Flow is that depth",
  "over the polygon's upstream area, except on a segment whose watershed polygon, on the segment's own line, is coded",
  "further down the river: there it is over the segment's own area, from the main-flow tree (area_source mainflow_tree).",
  "A segment off its polygon's own line has no row. Six models a",
  "pathway, one run each, and `ensemble`, the median of the six in each month and in the year, each taken apart, which",
  "is the default (pick). A change is a period less the same scenario and forcing's 1981-2010, taken within a",
  "model: the ensemble's two medians subtracted are not the median of the models' changes. The runs carry no",
  "glacier model, so change at glacier-fed sites lacks glacier retreat; nothing here scores a change, and the six",
  "models' range is not a probability. The Fraser's basin alone: how its segments meet the flow of the basins around",
  "it has not been checked.")
sp_source_citation <- paste(
  "Pacific Climate Impacts Consortium, University of Victoria, (January 2020). VIC-GL BCCAQ CMIP5: Gridded Hydrologic",
  "Model Output. Downloaded from https://services.pacificclimate.org/ on 19 December 2026 (1981-2010) and",
  "28 December 2026 (2011-2099).")
# The release the reference reports carry, not the shipped one, which a refit moves
sp_release <- "20260717"

# ---- what the tracked scenario report says ---------------------------------------------------------
sp_one <- function(lines, re) {
  x <- grep(re, lines, value = TRUE)
  if (length(x) != 1L) stop("the scenario report has ", length(x), " lines like ", re, call. = FALSE)
  regmatches(x, regexec(re, x))[[1]][-1]
}

# list(n_poly, n_irr, basin_md5, code_md5, version, n_seg, runs): `runs` a row per run and period, with
# its files' md5 of md5s and the counts of the report's Segments table
sp_report <- function(lines) {
  b <- sp_one(lines, "^polygons and irregular pairs: ([0-9]+) and ([0-9]+), md5 ([0-9a-f]{32})$")
  k <- sp_one(lines, "^accumulation code: md5 ([0-9a-f]{32}), version ([0-9]+)$")
  n <- sp_one(lines, "^segments with a polygon in the Fraser: ([0-9]+), ")
  id <- "^([^ ]+_rcp[0-9]+_r[0-9]+i[0-9]+p[0-9]+) +([0-9]{4}-[0-9]{4}) +"
  rows <- function(re, cols) {
    m <- regmatches(lines, regexec(paste0(id, re, "$"), lines))
    m <- do.call(rbind, m[lengths(m) > 0L])
    stats::setNames(as.data.frame(m[, -1, drop = FALSE], stringsAsFactors = FALSE), c("run", "period", cols))
  }
  f <- rows("([0-9]+) +([0-9a-f]{32})", c("files", "md5"))
  s <- rows("([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+)", c("value", "zero", "tree", "off", "part"))
  want <- as.vector(outer(so_runs$run, names(so_periods), paste))
  if (!setequal(paste(f$run, f$period), want) || nrow(f) != length(want) ||
        !identical(f[c("run", "period")], s[c("run", "period")])) {
    stop("the scenario report does not name each run and period once, with its files and its counts", call. = FALSE)
  }
  num <- c("value", "zero", "tree", "off", "part")
  s[num] <- lapply(s[num], as.numeric)
  list(n_poly = as.integer(b[1]), n_irr = as.integer(b[2]), basin_md5 = b[3], code_md5 = k[1],
       version = as.integer(k[2]), n_seg = as.integer(n), runs = cbind(f[c("run", "period", "md5")], s[num]))
}

# The code that would make an accumulation today is the code that made the kept ones
sp_hold_code <- function(rep, code_md5 = so_code_md5(), version = so_version) {
  if (!identical(code_md5, rep$code_md5) || !identical(as.integer(version), rep$version)) {
    stop("the accumulation code is md5 ", code_md5, ", version ", version, "; the scenario report's is ",
         rep$code_md5, ", version ", rep$version, call. = FALSE)
  }
  invisible(code_md5)
}

# The polygons and pairs of this database are the ones the kept accumulations were made over
sp_hold_basin <- function(rep, ws, irr, md5 = so_basin_md5(ws, irr)) {
  if (nrow(ws) != rep$n_poly || nrow(irr) != rep$n_irr || !identical(md5, rep$basin_md5)) {
    stop("this database's Fraser polygons and irregular pairs (", nrow(ws), " and ", nrow(irr), ", md5 ", md5,
         ") are not the scenario report's", call. = FALSE)
  }
  invisible(md5)
}

# Where each run and period's accumulation is kept, from the report's lines: `runs` with `key` and `file`
sp_kept <- function(rep, root) {
  x <- rep$runs
  x$key <- mapply(so_key, x$run, x$period, x$md5, MoreArgs = list(basin_md5 = rep$basin_md5, code_md5 = rep$code_md5),
                  USE.NAMES = FALSE)
  x$file <- file.path(root, sprintf("%s_%s_%s.rds", x$run, x$period, substr(x$key, 1, 12)))
  gone <- !file.exists(x$file)
  if (any(gone)) {
    stop(sum(gone), " accumulations are not under ", root, " (scripts/scenario_output.R makes them): ",
         paste(basename(x$file[gone]), collapse = ", "), call. = FALSE)
  }
  x
}

# One kept accumulation, refused unless it carries its key and a row for each polygon in order
sp_read <- function(file, key, polygons) {
  x <- readRDS(file)
  if (!identical(x$key, key)) stop(file, " was made from other inputs than the scenario report names", call. = FALSE)
  if (!identical(x$d$watershed_feature_id, polygons)) stop(file, " does not hold the Fraser's polygons", call. = FALSE)
  x$d
}

# ---- the Fraser's edge -----------------------------------------------------------------------------
# Segments whose polygon's basin and routed outlet's PCIC domain disagree about the Fraser. `seg` is every
# segment of the network (linear_feature_id, watershed_feature_id), `weights` pcic.segment_weights
# (linear_feature_id, subid): data.frame(linear_feature_id, watershed_feature_id, domain, in_basin).
sp_edge <- function(seg, polygons, weights) {
  if (anyDuplicated(weights$linear_feature_id)) stop("a segment has two routed outlets", call. = FALSE)
  i <- match(weights$linear_feature_id, seg$linear_feature_id)
  if (anyNA(i)) stop("a routed segment is not in the stream network", call. = FALSE)
  x <- data.frame(linear_feature_id = weights$linear_feature_id, watershed_feature_id = seg$watershed_feature_id[i],
                  domain = domain_of(weights$subid))
  x$in_basin <- x$watershed_feature_id %in% polygons
  x <- x[!is.na(x$domain) & x$in_basin != (x$domain == "Fraser"), ]
  x <- x[order(!x$in_basin, x$linear_feature_id), ]
  rownames(x) <- NULL
  x
}

# ---- an accumulation to its rows -------------------------------------------------------------------
# The segments published: a lookup polygon in the basin that has a value, on that polygon's own line
# (the owner's answers 7 and 9), in the order the parts are written. `seg` is sfl_segments()'s.
sp_segments <- function(seg, d) {
  i <- match(seg$watershed_feature_id, d$watershed_feature_id)
  s <- seg[seg$own_line & !is.na(d$m01[i]), ]
  s <- s[order(s$watershed_group_code, s$linear_feature_id, method = "radix"), ]
  rownames(s) <- NULL
  s
}

# The six models' values at one period, each so_segment()'s, to the ensemble's: the median of each
# month and of the year, each apart. Coverage and the area are the segment's, one in every model.
sp_ensemble_values <- function(x) {
  one <- x[[1]]
  same <- vapply(x, function(m) identical(m[c("linear_feature_id", "coverage", "area_source")],
                                          one[c("linear_feature_id", "coverage", "area_source")]), NA)
  if (!all(same)) stop("the models differ in a segment, its coverage or its area", call. = FALSE)
  for (k in c("runoff_mm", "q_m3s")) {
    one[[k]] <- do.call(cbind, lapply(seq_len(13L), function(m) {
      so_ensemble(do.call(cbind, lapply(x, function(v) v[[k]][, m])))$median
    }))
  }
  one
}

# The rows of segments `i`: by segment, period and month. `values` is a list by period of so_segment()'s.
sp_rows <- function(values, seg, i, pick) {
  np <- length(values)
  n <- 13L * np
  stack <- function(k) {
    a <- array(NA_real_, c(13L, np, length(i)))
    for (p in seq_len(np)) a[, p, ] <- t(values[[p]][[k]][i, , drop = FALSE])
    as.vector(a)
  }
  by_seg <- function(k) as.vector(vapply(values, function(v) v[[k]][i], values[[1]][[k]][i]))
  per <- rep(rep(seq_len(np), each = 13L), length(i))                    # the period of each row
  at <- rep(seq_along(i), each = n) + (per - 1L) * length(i)             # and its place in by_seg()
  data.frame(linear_feature_id = rep(seg$linear_feature_id[i], each = n),
             watershed_group_code = rep(seg$watershed_group_code[i], each = n), month = rep(0:12, np * length(i)),
             runoff_mm = stack("runoff_mm"), q_m3s = stack("q_m3s"), coverage = by_seg("coverage")[at],
             area_source = by_seg("area_source")[at], period = names(values)[per], pick = pick)
}

sp_cols <- c("linear_feature_id", "watershed_group_code", "month", "runoff_mm", "q_m3s", "coverage", "area_source",
             "period", "pick")
# Held to crate's schema: nothing it would change is let through
sp_conform <- function(x) {
  y <- as.data.frame(crate::crt_schema_conform(x, "nge", sp_dataset))
  what <- function(d) list(names(d), vapply(d, function(v) class(v)[1], ""), vapply(d, anyNA, NA))
  if (!identical(what(y), what(x)) || !identical(names(x), sp_cols) || anyNA(x)) {
    stop(sp_dataset, ": the rows are not the schema's as they stand; fix the frame, not the schema", call. = FALSE)
  }
  y
}

sp_part_key <- function(rcp, forcing) {
  sprintf("%s/scenario=%s/forcing=%s/source=%s/part-%s.parquet", sp_unit, rcp, forcing, sp_source, sp_basin)
}

# The faults the checks must see, each put into the first watershed group of a part (WET_SP_PLANT)
sp_plants <- c("segment", "value", "period", "default", "group")
sp_plant <- function(x, plant) {
  if (is.null(plant)) return(x)
  id <- x$linear_feature_id == x$linear_feature_id[1]
  p <- unique(x$period)[2:3]
  switch(plant,
    segment = x[!id, ],
    value = transform(x, q_m3s = ifelse(id & month == 7L & period == p[1], q_m3s * (1 + 1e-9), q_m3s)),
    period = transform(x, period = ifelse(period == p[1], p[2], ifelse(period == p[2], p[1], period))),
    default = transform(x, pick = ifelse(id & month == 0L & period == p[1], !pick, pick)),
    group = transform(x, watershed_group_code = ifelse(id, "ZZZZ", watershed_group_code)),
    stop("no plant called ", plant, call. = FALSE)
  )
}

# The rows Arrow's writer puts in one row group at most, whatever it is asked for: 11 of the Fraser's 69
# watershed groups have more, and take two or, one of them, four
sp_row_group_max <- 1048576L

# One part, each row group one watershed group's, so a read of one group opens its own alone. No time, host or path is
# written into the file. `values` is a list by period of so_segment()'s over `seg`.
sp_part_write <- function(values, seg, path, pick, plant = NULL, cap = sp_row_group_max) {
  stopifnot(identical(names(values), names(so_periods)),
            all(vapply(values, function(v) identical(v$linear_feature_id, seg$linear_feature_id), NA)))
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  tmp <- paste0(path, ".tmp")
  sink <- arrow::FileOutputStream$create(tmp)
  w <- NULL
  n <- 0
  for (g in unique(seg$watershed_group_code)) {
    x <- sp_conform(sp_rows(values, seg, which(seg$watershed_group_code == g), pick))
    if (n == 0) x <- sp_plant(x, plant)
    tab <- arrow::Table$create(x)
    if (is.null(w)) {
      props <- arrow::ParquetWriterProperties$create(names(x), compression = "zstd", write_statistics = TRUE)
      w <- arrow::ParquetFileWriter$create(tab$schema, sink, properties = props)
    }
    w$WriteTable(tab, chunk_size = min(nrow(x), cap))
    n <- n + nrow(x)
  }
  w$Close()
  sink$close()
  if (!file.rename(tmp, path)) stop("could not move ", tmp, call. = FALSE)
  n
}

# ---- the checks, on the parts as written -----------------------------------------------------------
# Each returns rows of data.frame(check, compared, differing, largest). `rule` is sfc_rule()'s
# (scripts/segment_flow_check_lib.R), from the check's own read of the database and the province run's
# polygons, and `acc` one run's accumulations by period.
sp_tally <- function() {
  t <- list()
  list(add = function(name, r) t[[name]] <<- if (is.null(t[[name]])) r else sfc_sum(t[[name]], r),
       get = function() {
         data.frame(check = names(t), compared = vapply(t, `[[`, 0, "compared"),
                    differing = vapply(t, `[[`, 0, "differing"), largest = vapply(t, `[[`, 0, "max_abs_diff"),
                    row.names = NULL)
       })
}
sp_count <- function(bad) c(compared = length(bad), differing = sum(bad %in% c(TRUE, NA)), max_abs_diff = 0)

# The segments a part must hold, by the rule restated and one accumulation's values
sp_expected <- function(rule, d) {
  e <- rule[rule$own & !is.na(d$m01[match(rule$watershed_feature_id, d$watershed_feature_id)]), ]
  e[order(e$watershed_group_code, e$linear_feature_id, method = "radix"), ]
}

# A part against the accumulations it was made from (`acc` NULL for the ensemble's, whose values are held to
# the models' rows by sp_check_ensemble()): the segments, periods and months it must hold and no
# other, its watershed groups, depths, coverage, flows, areas and default.
sp_check_part <- function(path, expected, rule, acc, default, cap = sp_row_group_max) {
  t <- sp_tally()
  f <- arrow::ParquetFileReader$create(path)
  groups <- unique(expected$watershed_group_code)
  # which watershed group each row group is to hold: as many as its rows fill, in the groups' order
  rows <- as.vector(table(factor(expected$watershed_group_code, groups))) * 13 * length(so_periods)
  holds <- rep(seq_along(groups), ceiling(rows / cap))
  t$add("row groups, each one watershed group's", sp_count(f$num_row_groups != length(holds)))
  for (i in seq_along(groups)) {
    at <- which(holds == i)
    at <- at[at <= f$num_row_groups]
    if (!length(at)) next
    x <- as.data.frame(f$ReadRowGroups(at - 1L))
    e <- expected[expected$watershed_group_code == groups[i], ]
    t$add("the segment's watershed group",
          sp_count(x$watershed_group_code != e$watershed_group_code[match(x$linear_feature_id, e$linear_feature_id)]))
    t$add("a period of the four", sp_count(!x$period %in% names(so_periods)))
    t$add(if (default) "the default, on every row" else "not the default, on any row", sp_count(x$pick != default))
    r <- rule[rule$watershed_group_code == groups[i], ]
    for (p in names(so_periods)) {
      xp <- x[x$period == p, ]
      ids <- rep(e$linear_feature_id, each = 13L)
      want <- data.frame(linear_feature_id = ids, month = rep(0:12, nrow(e)), v = 0)
      t$add("each segment's 13 rows a period, and no other",
            wet_values_compare(cbind(xp, v = numeric(nrow(xp))), want, value = "v", tol = 0))
      if (!is.null(acc)) {
        d <- acc[[p]][match(e$watershed_feature_id, acc[[p]]$watershed_feature_id), ]
        m <- rbind(Reduce(`+`, d[so_months]), t(as.matrix(d[so_months])))
        want$runoff_mm <- as.vector(m)
        want$coverage <- rep(d$coverage, each = 13L)
        y <- want$month == 0L
        t$add("a month's depth, the accumulation's", wet_values_compare(xp[xp$month != 0L, ], want[!y, ],
                                                                        value = "runoff_mm", tol = 0))
        t$add("the year's depth, the months' sum", wet_values_compare(xp[xp$month == 0L, ], want[y, ],
                                                                      value = "runoff_mm", tol = sfc_tol))
        t$add("coverage, the accumulation's", wet_values_compare(xp, want, value = "coverage", tol = 0))
        t$add("the months' volumes, the year's", sp_check_volumes(xp))
      }
      # a segment the rule does not know is counted above, and has no area to be held to
      k <- xp$linear_feature_id %in% r$linear_feature_id
      t$add("depth = flow over the rule's area", sfc_check_depth(xp[k, ], r, sp_source))
      t$add("area_source, the rule's", sfc_check_mark(xp[k, ], r, sp_source))
    }
  }
  t$get()
}

sp_check_volumes <- function(x) {
  x <- x[order(x$linear_feature_id, x$month), ]
  if (nrow(x) %% 13L || !identical(x$month, rep(0:12, nrow(x) / 13L))) return(sp_count(rep(TRUE, nrow(x))))
  q <- matrix(x$q_m3s, 13L)
  d <- abs(colSums(q[-1, , drop = FALSE] * wet_month_days()) / 365.25 - q[1, ])
  c(compared = ncol(q), differing = sum(!(d <= 1e-9 * q[1, ]) %in% TRUE), max_abs_diff = max(0, d))
}

# The ensemble's part against the models' parts as written: each value the mean of the third and fourth
# smallest of the six, and the segment's coverage and area. Written out in SQL, not so_ensemble().
sp_check_ensemble <- function(path, models, groups, threads = 2L) {
  stopifnot(length(models) == 6L)
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, sprintf("SET threads = %d", threads))
  files <- paste(sprintf("'%s'", models), collapse = ", ")
  t <- sp_tally()
  for (g in groups) {
    r <- DBI::dbGetQuery(con, sprintf("
      WITH m AS (
        SELECT linear_feature_id, period, month, count(*) AS n, list_sort(list(q_m3s)) AS q,
               list_sort(list(runoff_mm)) AS r, min(coverage) AS c0, max(coverage) AS c1,
               min(area_source) AS a0, max(area_source) AS a1
        FROM read_parquet([%s], hive_partitioning = false) WHERE watershed_group_code = '%s' GROUP BY 1, 2, 3),
      e AS (SELECT * FROM read_parquet('%s', hive_partitioning = false) WHERE watershed_group_code = '%s')
      SELECT count(*)::DOUBLE AS compared,
             count(*) FILTER (WHERE m.n IS DISTINCT FROM 6 OR e.q_m3s IS DISTINCT FROM (m.q[3] + m.q[4]) / 2 OR
                              e.runoff_mm IS DISTINCT FROM (m.r[3] + m.r[4]) / 2)::DOUBLE AS value,
             count(*) FILTER (WHERE e.coverage IS DISTINCT FROM m.c0 OR e.coverage IS DISTINCT FROM m.c1 OR
                              e.area_source IS DISTINCT FROM m.a0 OR
                              e.area_source IS DISTINCT FROM m.a1)::DOUBLE AS area,
             coalesce(max(abs(e.q_m3s - (m.q[3] + m.q[4]) / 2)), 0)::DOUBLE AS largest
      FROM m FULL JOIN e USING (linear_feature_id, period, month)", files, g, path, g))
    t$add("the six models' median, flow and depth",
          c(compared = r$compared, differing = r$value, max_abs_diff = r$largest))
    t$add("coverage and area, the models'", c(compared = r$compared, differing = r$area, max_abs_diff = 0))
  }
  t$get()
}

# Checks of many parts, added up by name
sp_add_checks <- function(x) {
  x <- do.call(rbind, x)
  k <- factor(x$check, unique(x$check))
  data.frame(check = levels(k), compared = as.vector(tapply(x$compared, k, sum)),
             differing = as.vector(tapply(x$differing, k, sum)), largest = as.vector(tapply(x$largest, k, max)))
}
sp_check_line <- function(x) {
  sprintf("%s: compared %s, differing %s, largest difference %s -> %s", x$check, sp_big(x$compared),
          sp_big(x$differing), ifelse(x$largest == 0, "0", sprintf("%.1e", x$largest)),
          ifelse(x$differing == 0 & x$compared > 0, "pass", "FAIL"))
}
sp_big <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

# ---- the gauges, against the scenario report -------------------------------------------------------
# The report's line for each gauge, pathway and period: the six models' median 1981-2010 annual flow and
# their changes, as printed
sp_gauge_rows <- function(lines) {
  re <- paste0("^([0-9]{2}[A-Z]{2}[0-9]{3})  RCP ([48])[.]5  ([0-9]{4}-[0-9]{4}) +[0-9.]+[* ] +([0-9.]+) +",
               "([-+][0-9.]+|-) +([-+][0-9.]+|-) +([-+][0-9.]+|-) +([-+][0-9.]+|-)  (all up|all down|-)$")
  m <- regmatches(lines, regexec(re, lines))
  m <- do.call(rbind, m[lengths(m) > 0L])
  x <- stats::setNames(as.data.frame(m[, 2:9]), c("station_number", "rcp", "period", "base", "dq", "median", "lowest",
                                                  "highest"))
  x$rcp <- paste0("rcp", x$rcp, "5")
  x
}

# The same line from the tree's rows: `q` the year's flow, data.frame(station_number, rcp, forcing, period, q_m3s)
sp_gauge_made <- function(q, want) {
  pc <- function(v, d) ifelse(is.na(v), "-", sprintf("%+.*f", d, v + 0))
  key <- function(...) paste(..., sep = "|")
  at <- function(forcing, period) q$q_m3s[match(key(want$station_number, want$rcp, forcing, period),
                                                key(q$station_number, q$rcp, q$forcing, q$period))]
  models <- names(so_cmip5)
  ch <- lapply(models, function(m) so_change(at(m, so_base), at(m, want$period)))
  dq <- so_ensemble(do.call(cbind, lapply(ch, `[[`, "dq")))
  pct <- so_ensemble(do.call(cbind, lapply(ch, `[[`, "pct")))
  data.frame(want[c("station_number", "rcp", "period")], base = sprintf("%.3f", at(sp_ensemble, so_base)),
             dq = pc(dq$median, 3), median = pc(pct$median, 1), lowest = pc(pct$lowest, 1),
             highest = pc(pct$highest, 1))
}

# The gauge bundle rule 5 read, by its md5: the file as it stands, or the copy in git history once a
# refit has made it again. Returns a path.
sp_bundle <- function(md5, path = file.path("inst", "vignette-data", "monthly_values.rds"), repo = ".") {
  if (identical(unname(tools::md5sum(file.path(repo, path))), md5)) return(file.path(repo, path))
  git <- function(...) system2("git", c("-C", shQuote(repo), ...), stdout = TRUE)
  tmp <- tempfile(fileext = ".rds")
  for (h in git("log", "--format=%H", "--", shQuote(path))) {
    system2("git", c("-C", shQuote(repo), "show", shQuote(paste0(h, ":", path))), stdout = tmp)
    if (identical(unname(tools::md5sum(tmp)), md5)) return(tmp)
  }
  stop("no committed ", path, " has md5 ", md5, call. = FALSE)
}

# The files the build reads and runs: a PUBLISH is refused if one changed since the tree was built
# (tests/testthat/test-scenario_publish_lib.R derives the list from the code)
sp_code_files <- c(
  file.path("scripts", c("scenario_publish.R", "scenario_publish_lib.R", "scenario_output_lib.R",
                         "scenario_basis_lib.R", "channel_scale_lib.R", "pcic_routed_lib.R", "segment_lut_area_lib.R", "segment_flow_lib.R",
                         "segment_flow_check_lib.R")),
  file.path("R", c("wet_air_daily.R", "wet_catalog.R", "wet_climr_normals.R", "wet_db_load.R", "wet_doy_month.R",
                   "wet_mm_to_m3s.R", "wet_pcic_fetch.R", "wet_pcic_index.R", "wet_pcic_monthly.R", "wet_pcic_url.R",
                   "wet_pcic_years.R", "wet_routed_days.R", "wet_runoff_monthly.R", "wet_segment_monthly.R",
                   "wet_segment_traits.R", "wet_source_pick.R", "wet_upstream_mean.R", "wet_upstream_means.R",
                   "wet_upstream_sums.R", "wet_values_compare.R", "wet_ws_fetch.R", "wet_ws_sample.R")),
  "inst/receipt/discharge_scenario_fwa_v1.yaml",
  sprintf("data/checks/%s_%s.txt", c("scenario_output", "scenario_basis", "segment_output"), sp_release)
)
