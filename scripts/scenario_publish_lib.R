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

# What the report states of the kept accumulations, from one: polygons with a value, those partly
# covered, polygon-months of zero depth, and md5s of the coverage and of the areas
sp_facts <- function(d) {
  m <- as.matrix(d[so_months])
  v <- !is.na(m[, 1])
  if (!identical(rowSums(is.na(m)), 12 * !v)) stop("a polygon has some months and not others", call. = FALSE)
  num <- function(x) md5_text(sprintf("%.17g", x))
  data.frame(value = sum(v), zero = sum(m[v, ] == 0), part = sum(d$coverage[v] < 1), coverage_md5 = num(d$coverage),
             area_md5 = num(d$upstream_area_m2))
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
