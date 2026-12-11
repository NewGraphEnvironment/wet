# What pinning the air tree's segment point datum step moved (#296): the set-aside build of
# b2de756e, whose points took the step the database's PROJ chose, against the tree built since
# with the step pinned (trait_point_pipeline), segment by segment: points moved, the largest
# shift, segments whose cell or status changed, by watershed group, and the used cells.
#
#   Rscript scripts/air_point_compare.R <set-aside manifest.json>
#
# The set-aside tree is read through its own manifest, its segment_cell parts verified against
# it and its parts digest held to the one the committed report named before this move
# (data/checks/air_publish_2025.txt at old_report_at); the new tree is read from
# <WET_DATA_ROOT>/publish/air_temperature/fwa/v1/manifest.json, verified likewise and held to the
# report at HEAD (each report failing no check); the set-aside manifest must name its point
# "midpoint" and the new one trait_point. It reads two trees and makes nothing in either, so it is
# not in air_code_files; it can be rerun only while the set-aside copy exists. Writes
# data/checks/air_point_compare_2025.txt, which holds no path or time. Needs arrow and terra; no
# database.

devtools::load_all(quiet = TRUE)
source("scripts/air_publish_lib.R")
source("scripts/air_point_compare_lib.R")
source("scripts/segment_traits_lib.R")  # trait_point, which the rebuilt tree's manifest must name
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !file.exists(args[1])) {
  stop("usage: Rscript scripts/air_point_compare.R <set-aside manifest.json>")
}
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
last_year <- as.integer(substr(air_mask_day, 1, 4))
f_build <- file.path("data", "checks", sprintf("air_publish_%d.txt", last_year))
f_report <- file.path("data", "checks", sprintf("air_point_compare_%d.txt", last_year))
old_report_at <- "ee38c4e13eddf02b7253a6f8867813fac87b4d9c"  # origin/main when #296 branched

git_show <- function(rev) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0(rev, ":", f_build))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show ", rev, ":", f_build, " failed: ", paste(x, collapse = " "))
  x
}
report_md5 <- function(lines) {
  # a build that failed a check still writes its tree, manifest and report: refuse it, as PUBLISH does
  if (any(grepl("FAIL", lines))) stop("the report names a failed check")
  m <- sub("^tree parts md5 ([0-9a-f]{32})$", "\\1", grep("^tree parts md5 [0-9a-f]{32}$", lines, value = TRUE))
  if (length(m) != 1L) stop("the report names no single tree parts md5")
  m
}

read_tree <- function(manifest, want_md5, want_point, label) {
  cat_t <- wet_catalog(manifest)
  md5 <- wet:::wet_catalog_digest(cat_t)
  if (md5 != want_md5) stop("the ", label, " tree's parts md5 is ", md5, ", its report names ", want_md5)
  point <- attr(cat_t, "source_provenance")[[air_source]]$point
  if (!identical(point, want_point)) {
    stop("the ", label, " tree's manifest names its point \"", format(point), "\", not \"", want_point, "\"")
  }
  seg <- cat_t[cat_t$dataset == paste(air_id, "segment_cell", sep = "/"), ]
  if (!nrow(seg)) stop("the ", label, " tree lists no segment_cell part")
  files <- wet:::wet_catalog_files(seg)
  v <- wet:::wet_catalog_verify(files[files$key %in% seg$key, ])
  if (!all(v$ok)) {
    stop("the ", label, " tree's segment_cell parts do not verify: ", paste(v$key[!v$ok], collapse = ", "))
  }
  cols <- c("linear_feature_id", "watershed_group_code", "cell_id", "cell_status", "point_x", "point_y")
  x <- do.call(rbind, lapply(seg$href, function(f) as.data.frame(arrow::read_parquet(f))[cols]))
  x$linear_feature_id <- as.numeric(x$linear_feature_id)
  x$cell_id <- as.integer(x$cell_id)
  list(md5 = md5, x = x)
}

# the set-aside tree is the build before the pin, the new one a build with it (on a database
# without the HARN grid the two trees' parts can be byte-identical: then nothing moved)
old <- read_tree(args[1], report_md5(git_show(old_report_at)), "midpoint", "set-aside")
new <- read_tree(file.path(data_root, "publish", air_id, "manifest.json"), report_md5(git_show("HEAD")), trait_point,
                 "new")
cmp <- apc_compare(old$x, new$x)
writeLines(apc_lines(cmp, old$md5, new$md5), f_report)
message("wrote ", f_report, ": ", cmp$moved[1], " points moved, ", cmp$cell_changed, " cells changed")
