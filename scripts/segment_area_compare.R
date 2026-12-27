# What giving segments measured further down their river the main-flow tree's own area changed in the
# catchment tree (#373): the set-aside build before the rule against the build with it, row by row.
# Every other column must be identical on every row, and log_area on every row whose area_source is not
# mainflow_tree; then how far the area moved on the rest, by size and by watershed group, and on the
# upper Bulkley's five segments.
#
#   Rscript scripts/segment_area_compare.R <set-aside manifest.json>
#
# The set-aside tree is held to the parts digest the tracked report named at old_report_at, and the new
# one, <WET_DATA_ROOT>/publish/catchment/fwa/v1/manifest.json, to the report at HEAD (each report failing
# no check), and every part of both to its manifest. It can be rerun only while the set-aside copy
# exists. Writes data/checks/segment_area_compare.txt, which holds no path or time, before it exits
# non-zero on a failed check. It reads two trees and makes nothing in either, so it is not in
# trait_code_files. Needs arrow; no database.

devtools::load_all(quiet = TRUE)
source("scripts/segment_traits_lib.R")
source("scripts/segment_area_compare_lib.R")
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !file.exists(args[1])) {
  stop("usage: Rscript scripts/segment_area_compare.R <set-aside manifest.json>")
}
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
f_build <- Sys.glob(file.path("data", "checks", "segment_traits_*.txt"))
stopifnot(length(f_build) == 1L)
f_report <- file.path("data", "checks", "segment_area_compare.txt")
old_report_at <- "39b30613ea7eb86c6ce2f1683ead35b0d3008c20"  # origin/main when #378 branched
bulkley <- c(17076630, 17077989, 17078112, 17077858, 17077857)

report_md5 <- function(rev) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0(rev, ":", f_build))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show ", rev, ":", f_build, " failed: ", paste(x, collapse = " "))
  if (any(grepl("FAIL", x))) stop("the report at ", rev, " names a failed check")
  m <- sub("^tree parts md5 ([0-9a-f]{32})$", "\\1", grep("^tree parts md5 [0-9a-f]{32}$", x, value = TRUE))
  if (length(m) != 1L) stop("the report at ", rev, " names no single tree parts md5")
  m
}
read_tree <- function(manifest, want_md5, label) {
  cat_t <- wet_catalog(manifest)
  md5 <- wet_catalog_digest(cat_t)
  if (md5 != want_md5) stop("the ", label, " tree's parts md5 is ", md5, ", its report names ", want_md5)
  parts <- cat_t[cat_t$dataset == trait_dataset, ]
  v <- wet_catalog_verify(cat_t)
  if (!all(v$ok)) stop("the ", label, " tree's parts do not verify: ", paste(v$key[!v$ok], collapse = ", "))
  list(md5 = md5, x = do.call(rbind, lapply(parts$href, function(f) as.data.frame(arrow::read_parquet(f)))))
}
old <- read_tree(args[1], report_md5(old_report_at), "set-aside")
new <- read_tree(file.path(data_root, "publish", trait_id, "manifest.json"), report_md5("HEAD"), "new")
cmp <- sac_compare(old$x, new$x)
if (!all(bulkley %in% cmp$case$linear_feature_id)) {
  stop("the upper Bulkley's five segments do not all carry the tree's area")
}
writeLines(sac_lines(cmp, old$md5, new$md5, bulkley, "The upper Bulkley (blue line 360873822)"), f_report)
message("wrote ", f_report, ": ", nrow(cmp$case), " rows with the main-flow tree's area, ", cmp$outside,
        " changed outside them, ", sum(cmp$other), " differences in other columns")
if (!sac_ok(cmp)) quit(status = 1L)
