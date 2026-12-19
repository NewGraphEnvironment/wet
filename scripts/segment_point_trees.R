# The two published trees' segment points, side by side (#308, #302): the air tree's segment_cell
# and the catchment tree's segment_traits each hold one point per Freshwater Atlas segment, made
# by the same constant (trait_point_pipeline, which scripts/air_publish.R sources from
# scripts/segment_traits_lib.R), so each segment should have the same point in both.
#
#   Rscript scripts/segment_point_trees.R
#
# Reads both live manifests anonymously (wet_catalog(): the whole catalog's parts digest first,
# held to the "live parts md5" the tracked report of each tree names, each report read from git at
# HEAD and refused if it holds a FAIL), keeps the one dataset of each, checks its parts by a HEAD
# request (size and ETag against the manifest's md5, not a download), and reads only
# linear_feature_id, watershed_group_code, point_x and point_y through duckdb. Counts the segments
# in one tree only, those whose watershed group differs and the points that differ at all and over
# each apc_tol, and writes data/checks/segment_point_trees.txt (no path or time) before it exits
# non-zero on any difference. It reads two trees and makes nothing in either, so it is in neither
# air_code_files nor trait_code_files. Needs duckdb (with httpfs) and a network; no database.
# Its comparison is tested by tests/testthat/test-air_point_compare_lib.R.

devtools::load_all(quiet = TRUE)
source("scripts/air_publish_lib.R")
source("scripts/air_point_compare_lib.R")
source("scripts/segment_traits_lib.R")
if (!requireNamespace("duckdb", quietly = TRUE)) stop("install duckdb to read the parquet parts")
last_year <- as.integer(substr(air_mask_day, 1, 4))
f_air <- file.path("data", "checks", sprintf("air_publish_%d.txt", last_year))
f_catchment <- Sys.glob(file.path("data", "checks", "segment_traits_*.txt"))
if (length(f_catchment) != 1L) {
  stop("expected one data/checks/segment_traits_*.txt, found ", length(f_catchment))
}
f_report <- file.path("data", "checks", "segment_point_trees.txt")

# a tracked report as it stands at HEAD, refused when it holds a failed check, with the live
# build's parts digest it names
report_live_md5 <- function(f) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0("HEAD:", f))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show HEAD:", f, " failed: ", paste(x, collapse = " "))
  if (any(grepl("FAIL", x))) stop(f, " names a failed check")
  m <- regmatches(x, regexpr("live parts md5 [0-9a-f]{32}$", x))
  if (length(m) != 1L) stop(f, " names no single live parts md5")
  sub("^live parts md5 ", "", m)
}

# one tree's four columns for its one dataset: the catalog's digest held to the report's, the
# dataset's parts verified, then read through duckdb
read_tree <- function(manifest, want_md5, dataset, label) {
  cat_t <- wet_catalog(manifest)
  md5 <- wet:::wet_catalog_digest(cat_t)
  if (md5 != want_md5) stop("the ", label, " tree's parts md5 is ", md5, ", its report names ", want_md5)
  seg <- cat_t[cat_t$dataset == dataset, ]
  if (!nrow(seg)) stop("the ", label, " tree lists no ", dataset, " part")
  files <- wet:::wet_catalog_files(seg)
  v <- wet:::wet_catalog_verify(files[files$key %in% seg$key, ])
  if (!all(v$ok)) stop("the ", label, " tree's parts do not verify: ", paste(v$key[!v$ok], collapse = ", "))
  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(duck, "INSTALL httpfs; LOAD httpfs;")
  x <- DBI::dbGetQuery(duck, sprintf(
    "SELECT linear_feature_id, watershed_group_code, point_x, point_y FROM read_parquet([%s], hive_partitioning = false)",
    wet:::wet_sql_in(duck, seg$href)))
  x$linear_feature_id <- as.numeric(x$linear_feature_id)
  list(md5 = md5, x = x, parts = nrow(seg))
}

air <- read_tree(air_url, report_live_md5(f_air), paste(air_id, "segment_cell", sep = "/"), "air")
catchment <- read_tree(trait_url, report_live_md5(f_catchment), trait_dataset, "catchment")
cmp <- apc_trees(air$x, catchment$x)
writeLines(apc_trees_lines(cmp, air$md5, catchment$md5), f_report)
message("wrote ", f_report, ": ", cmp$both, " segments in both trees, ", cmp$differing, " points differing")
if (!apc_trees_ok(cmp)) quit(status = 1L)
