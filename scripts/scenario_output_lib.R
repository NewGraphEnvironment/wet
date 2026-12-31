# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382), for scripts/scenario_output.R;
# tested by tests/testthat/test-scenario_output_lib.R.
#
# What is built, fixed before any value after 2010 was read:
#   runs      PCIC's twelve CMIP5 gridded runs: the six models rule 5 of scripts/scenario_basis.R
#             scored, each with its member, under RCP 4.5 and RCP 8.5.
#   periods   1981-2010, each run's own baseline, and 2011-2040, 2041-2070 and 2070-2099 (#382). The
#             year 2070 is in both of the last two.
#   depth     RUNOFF + BASEFLOW. A month is the mean over the period's years of the month's total in
#             a cell (wet_pcic_monthly()), taken at each fundamental watershed's centroid and
#             accumulated over the Fraser's polygons as the mean over the covered part of the area
#             upstream (wet_upstream_means()). The year is the twelve months' sum.
#   flow      the depth over the polygon's upstream area, at 365.25 days for the year and
#             wet_month_days() for a month, as the water balance's published rows.
#   segment   the polygon the lookup gives it, as a balance row: its depth and coverage, and its flow,
#             but over the main-flow tree's area where the segment is measured further down its river
#             (scripts/segment_flow_lib.R, #374). A segment off its polygon's own line carries the
#             polygon's flow, as a balance row does.
#   change    a period's value less the same run's own 1981-2010, in flow and as a percent of it; the
#             percent is undefined where the baseline is zero.
#   ensemble  over the six models of one pathway: the median, the lowest and the highest.
#
# Each run and period's accumulation is kept under <data root>/scenario_output/ (so_cache()). No
# per-segment table is written here: scripts/scenario_publish.R stores the flows (#398).
source("scripts/scenario_basis_lib.R", local = TRUE)     # the fetch and its manners, parity_lines()
source("scripts/segment_lut_area_lib.R", local = TRUE)   # sla_*, which segment_flow_lib.R needs
source("scripts/segment_flow_lib.R", local = TRUE)       # sfl_*

# ---- the runs, the periods and their files -------------------------------------------------------
# scripts/scenario_basis.R's `cmip5`, which a test holds this to
so_cmip5 <- c(`ACCESS1-0` = "r1i1p1", CanESM2 = "r1i1p1", CCSM4 = "r2i1p1", `CNRM-CM5` = "r1i1p1",
              `HadGEM2-ES` = "r1i1p1", `MPI-ESM-LR` = "r3i1p1")
so_rcps <- c("rcp45", "rcp85")
so_runs <- expand.grid(gcm = names(so_cmip5), rcp = so_rcps, stringsAsFactors = FALSE)
so_runs$run <- sprintf("%s_%s_%s", so_runs$gcm, so_runs$rcp, so_cmip5[so_runs$gcm])
so_pnw_run <- "TPS_gridded_obs_init"
so_periods <- list(`1981-2010` = 1981:2010, `2011-2040` = 2011:2040, `2041-2070` = 2041:2070,
                   `2070-2099` = 2070:2099)
so_base <- "1981-2010"
so_vars <- c("RUNOFF", "BASEFLOW")
so_months <- sprintf("m%02d", 1:12)

# The Fraser's box as scripts/scenario_basis.R works it out. A cached file is found by the box it was
# asked for, so the 720 files of 1981-2010 are found only if this is the same one.
so_bbox <- function(conn) {
  e <- DBI::dbGetQuery(conn, "
    SELECT ST_XMin(e) xmin, ST_YMin(e) ymin, ST_XMax(e) xmax, ST_YMax(e) ymax
    FROM (SELECT ST_Extent(geom) e FROM whse_basemapping.fwa_watersheds_poly WHERE wscode_ltree <@ '100'::ltree) x")
  ext <- terra::project(terra::ext(unlist(e)[c("xmin", "xmax", "ymin", "ymax")]), "EPSG:3005", "EPSG:4326")
  c(ext$xmin, ext$ymin, ext$xmax, ext$ymax) + c(-1, -1, 1, 1) * 0.0625
}

# The cached file of each year of a run and variable, NA where it is not cached; no request is made.
# Call it before install_paced_transport(): after, a probe of an uncached file would take the lock and
# the pause.
so_files <- function(run, years, bbox, dir) {
  unlist(lapply(so_vars, function(v) vapply(years, function(y) gridded_cached(v, bbox, y, run, dir), "")))
}

# Every one-year file of the twelve runs, each once, with its cached path or NA
so_need <- function(bbox, dir) {
  n <- expand.grid(run = so_runs$run, v = so_vars, y = sort(unique(unlist(so_periods, use.names = FALSE))),
                   stringsAsFactors = FALSE)
  n$file <- mapply(function(v, y, run) gridded_cached(v, bbox, y, run, dir), n$v, n$y, n$run, USE.NAMES = FALSE)
  n
}

# The order the files are asked for: every run's last year first, so a run that stops short is known
# in minutes, then year by year
so_fetch_order <- function(need) {
  need[order(need$y != 2099L, need$y, match(need$run, so_runs$run), match(need$v, so_vars)), ]
}

# Ask for each file of `need` in turn, by scripts/scenario_basis_lib.R's paced and logged reader. The
# first that fails stops the run; a file already kept is not asked for again by the next.
so_fetch <- function(need, bbox, dir, f_log) {
  for (i in seq_len(nrow(need))) {
    gridded_fetch(need$v[i], bbox, need$y[i], need$run[i], dir, f_log)
    if (i %% 24L == 0L) message(format(Sys.time(), "%H:%M:%S"), " ", i, " of ", nrow(need), " files")
  }
}

so_leap <- function(y) y %% 4 == 0 & (y %% 100 != 0 | y %% 400 == 0)

# The sizes of a year's file, common years and leap years apart, from files known to be whole; and the
# files outside their band by more than 0.1 %, a third of the difference between the two
so_size_bands <- function(files, years) {
  s <- file.size(files)
  list(common = range(s[!so_leap(years)]), leap = range(s[so_leap(years)]))
}
so_size_out <- function(files, years, bands) {
  s <- file.size(files)
  b <- do.call(rbind, bands)[ifelse(so_leap(years), "leap", "common"), , drop = FALSE]
  files[is.na(s) | s < b[, 1] * 0.999 | s > b[, 2] * 1.001]
}

# Every cached file of `need` after 2010 is as long as a whole one, by the files of 1981-2010, which
# rule 5's report names by md5. Nothing outside the build names the later files, and one cut short can
# pass the reader's checks: its header gives every day, and the days it lacks read as zero.
so_hold_sizes <- function(need) {
  is_base <- need$y %in% so_periods[[so_base]]
  later <- need[!is_base & !is.na(need$file), ]
  bands <- so_size_bands(need$file[is_base], need$y[is_base])
  bad <- so_size_out(later$file, later$y, bands)
  if (length(bad)) {
    stop(length(bad), " cached files are not the size of a whole year's: look at each, and remove it to have it ",
         "fetched again: ", paste(basename(bad), collapse = ", "), call. = FALSE)
  }
  nrow(later)
}

# ---- the accumulation ----------------------------------------------------------------------------
so_monthly <- function(run, years, bbox, dir) {
  wet_pcic_monthly("RUNOFF", bbox, years, run = run, dir = dir) +
    wet_pcic_monthly("BASEFLOW", bbox, years, run = run, dir = dir)
}

so_accumulate <- function(m, ws, irr) {
  cen <- wet_ws_sample(m, ws[, c("watershed_feature_id", "lon", "lat")], "centroid")
  out <- wet_upstream_means(ws, cen, cols = so_months, irregular_pairs = irr)
  out[c("watershed_feature_id", so_months, "coverage", "upstream_area_m2")]
}

# One run and period: a row per polygon of `ws` (wet_ws_fetch()), the twelve months' depths in mm, the
# share of the area upstream that has a value, and that area
so_depths <- function(run, years, bbox, dir, ws, irr) so_accumulate(so_monthly(run, years, bbox, dir), ws, irr)

# The largest relative difference between one month's covered mean times coverage and
# wet_upstream_mean()'s total-area mean, the form rule 5 used, over every polygon
so_identity <- function(d, m, ws, irr, month) {
  cen <- wet_ws_sample(m[[month]], ws[, c("watershed_feature_id", "lon", "lat")], "centroid")
  tot <- wet_upstream_mean(ws, cen, "total", irregular_pairs = irr)
  stopifnot(identical(tot$watershed_feature_id, d$watershed_feature_id))
  a <- d[[so_months[month]]] * d$coverage
  if (!identical(is.na(a), is.na(tot$value))) stop("one function has no value where the other has one", call. = FALSE)
  so_rel(a, tot$value)
}

# the largest |a - b| over the larger of the two, 0 where both are 0
so_rel <- function(a, b) {
  k <- !is.na(a) & !is.na(b) & (a != 0 | b != 0)
  if (!any(k)) stop("nothing to compare", call. = FALSE)
  max(abs(a[k] - b[k]) / pmax(abs(a[k]), abs(b[k])))
}

# The slow pairwise join (wet_upstream_pairs(), one watershed group) against the accumulation: the
# largest relative difference in the area upstream and in the twelve months' depths
so_oracle <- function(d, m, ws, pairs) {
  cen <- wet_ws_sample(m, ws[, c("watershed_feature_id", "lon", "lat")], "centroid")
  i <- match(pairs$id_up, cen$watershed_feature_id)
  if (anyNA(i)) stop("the join reaches a polygon outside the basin", call. = FALSE)
  w <- pairs$area_up_m2 * cen$cover[i]
  v <- as.matrix(cen[i, so_months])
  v[!(cen$cover[i] > 0), ] <- 0
  s <- rowsum(cbind(area = pairs$area_up_m2, w = w, v * w), pairs$watershed_feature_id)
  j <- match(as.integer(rownames(s)), d$watershed_feature_id)
  depth <- s[, so_months, drop = FALSE] / s[, "w"]
  depth[!(s[, "w"] > 0), ] <- NA
  got <- as.matrix(d[j, so_months])
  if (!identical(unname(is.na(depth)), unname(is.na(got)))) {
    stop("the join has no value where the accumulation has one, or the other way", call. = FALSE)
  }
  list(n = nrow(s), area = so_rel(s[, "area"], d$upstream_area_m2[j]), depth = so_rel(as.vector(got), as.vector(depth)))
}

# ---- the accumulations' cache --------------------------------------------------------------------
# An accumulation is keyed on what makes it: its files, the polygons and irregular pairs, the files of
# R/ it calls (a test derives them) and so_version, which is raised by hand when so_monthly() or
# so_accumulate() changes what it returns. The rest of this file is not in the key, so a fix to a
# check or a report line leaves the accumulations standing.
so_version <- 1L
so_code_files <- file.path("R", c("wet_pcic_fetch.R", "wet_pcic_index.R", "wet_pcic_monthly.R", "wet_pcic_url.R",
                                  "wet_runoff_monthly.R", "wet_upstream_means.R", "wet_upstream_sums.R",
                                  "wet_ws_sample.R"))
so_code_md5 <- function() md5_text(unname(tools::md5sum(so_code_files)))

# rule 5's name for a set of files: the md5 over their sorted md5s
so_files_md5 <- function(files) {
  if (anyNA(files)) stop("a file is not cached", call. = FALSE)
  md5_text(sort(unname(tools::md5sum(files))))
}
so_basin_md5 <- function(ws, irr) {
  num <- function(x) sprintf("%.17g", x)
  md5_text(c(paste(ws$watershed_feature_id, ws$wscode, ws$localcode, num(ws$area_m2), num(ws$lon), num(ws$lat)),
             paste(irr$watershed_feature_id, irr$id_up)))
}
so_key <- function(run, period, files_md5, basin_md5, code_md5) {
  md5_text(c(run, period, files_md5, basin_md5, code_md5, paste("version", so_version)))
}

# list(d, key, files_md5, made): the accumulation read from the cache, or made by `make()` and kept
so_cache <- function(root, run, period, files, basin_md5, code_md5, make) {
  files_md5 <- so_files_md5(files)
  key <- so_key(run, period, files_md5, basin_md5, code_md5)
  f <- file.path(root, sprintf("%s_%s_%s.rds", run, period, substr(key, 1, 12)))
  made <- !file.exists(f)
  if (made) {
    dir.create(root, recursive = TRUE, showWarnings = FALSE)
    tmp <- tempfile(fileext = ".rds", tmpdir = root)
    on.exit(unlink(tmp))
    saveRDS(list(key = key, d = make()), tmp)
    if (!file.rename(tmp, f)) stop("could not move ", f, " into place", call. = FALSE)
  }
  x <- readRDS(f)
  if (!identical(x$key, key)) stop(f, " was made from other inputs than its name says", call. = FALSE)
  list(d = x$d, key = key, files_md5 = files_md5, made = made)
}

# ---- polygons to segments ------------------------------------------------------------------------
# One accumulation at each segment of `seg` (sfl_segments()'s rows): `runoff_mm` and `q_m3s`, a row a
# segment and a column for the year and each month, with `coverage` and `area_source`
so_segment <- function(d, seg) {
  i <- match(seg$watershed_feature_id, d$watershed_feature_id)
  if (anyNA(i)) stop(sum(is.na(i)), " segments' polygon is not in the accumulation", call. = FALSE)
  mm <- unname(as.matrix(d[so_months]))
  mm <- cbind(rowSums(mm), mm)[i, , drop = FALSE]
  area <- d$upstream_area_m2[i]
  ratio <- sfl_ratio(seg, area)
  days <- rep(c(365.25, wet_month_days()), each = nrow(seg))
  list(linear_feature_id = seg$linear_feature_id, runoff_mm = mm,
       q_m3s = sfl_flow(wet_mm_to_m3s(mm, area, days = days), ratio),
       coverage = d$coverage[i], area_source = sfl_area_source(ratio))
}

# a period's flow against the same run's baseline: the difference, and it as a percent
so_change <- function(base, x) {
  if (length(base) != length(x)) stop("two sets of different length", call. = FALSE)
  dq <- x - base
  pct <- 100 * dq / base
  pct[base %in% 0] <- NA_real_
  list(dq = dq, pct = pct)
}

# `x`: a row a place, a column a model. A row short of a model has no statistic.
so_ensemble <- function(x) {
  n <- ncol(x)
  s <- matrix(x[order(row(x), x)], ncol = n, byrow = TRUE)   # each row sorted, its NAs last
  s[is.na(s[, n]), ] <- NA
  list(median = (s[, (n + 1L) %/% 2L] + s[, n %/% 2L + 1L]) / 2, lowest = s[, 1L], highest = s[, n])
}

# ---- the references outside the build ------------------------------------------------------------
# `lines` is the tracked report each reads: scripts/scenario_basis.R's (rule 5) or
# scripts/segment_output.R's.

# a run's 1981-2010 files are the ones rule 5 read
so_hold_files <- function(run, n, md5, lines) {
  want <- if (identical(run, so_pnw_run)) {
    sprintf("PNWNAmet gridded files (%s, %d one-year files): md5 of md5s %s", run, n, md5)
  } else {
    sprintf("  %s: %d one-year files, md5 of md5s %s", run, n, md5)
  }
  if (sum(lines == want) != 1L) stop(run, "'s 1981-2010 files are not the ones rule 5's report names", call. = FALSE)
  sprintf("  %-24s %d one-year files, md5 of md5s %s: rule 5's", run, n, md5)
}

# the main-flow tree, the lookup and the segments measured further down their river are the ones the
# published flow tables were built on
so_hold_inputs <- function(rd, lines) {
  want <- sfl_input_lines(rd)
  bad <- !want %in% lines
  if (any(bad)) {
    stop("this database is not the one the published flow tables were built on; not the segment report's: ",
         paste(want[bad], collapse = "; "), call. = FALSE)
  }
  want
}

# the segment report's count of a basin's segments, from its "By basin" table
so_basin_segments <- function(lines, code) {
  h <- grep("^## By basin", lines)
  stopifnot(length(h) == 1L)
  row <- grep(paste0("^", code, " +[0-9]"), lines[(h + 1L):length(lines)], value = TRUE)
  if (length(row) != 1L) stop("the segment report has no one row for basin ", code, call. = FALSE)
  as.integer(strsplit(row, " +")[[1]][2])
}

# the gauge bundle is the one rule 5 read
so_hold_bundle <- function(md5, lines) {
  if (sum(lines == paste("bundle: inst/vignette-data/monthly_values.rds md5", md5)) != 1L) {
    stop("the gauge bundle is not the one rule 5's report names on its bundle line", call. = FALSE)
  }
  invisible(md5)
}

# rule 5's gauges and the glacier share of the area above each, from its table of PNWNAmet at each
# gauge, whose length its own "gauges:" line gives
so_gauges <- function(lines) {
  h <- grep("^station +area ratio +glacier ", lines)
  n <- grep("^gauges: [0-9]+ Fraser gauges ", lines, value = TRUE)
  n <- as.integer(sub("^gauges: ([0-9]+) .*$", "\\1", n))
  stopifnot(length(h) == 1L, length(n) == 1L)
  row <- lines[(h + 1L):length(lines)]
  row <- row[seq_len(which(!grepl("^[0-9]{2}[A-Z]{2}[0-9]{3} ", row))[1] - 1L)]
  if (length(row) != n) stop(length(row), " gauges in rule 5's table, ", n, " on its gauges line", call. = FALSE)
  f <- strsplit(row, " +")
  data.frame(station_number = vapply(f, `[`, "", 1L), glacier = as.numeric(vapply(f, `[`, "", 3L)))
}
