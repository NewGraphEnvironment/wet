# What the shipped fit's flow tables move against the published ones (#393).
#
#   Rscript scripts/wb_release_changes.R <a copy of the published tree: the directory of its manifest.json>
#
# Run after scripts/wb_output.R and scripts/segment_output.R on a refit, before its upload. It refuses a
# copy that is not the live build the published release's publish report names. It reads the copy's
# month-0 parts (every part it reads held to the manifest's md5) and the new fit's output/ and segment/,
# held to the new release's segment report (its run and scoring code, the files' times, the count of
# defaults by source), so a table half written or replaced since stops it,
# and reports the watersheds whose annual depth of runoff moved, the major rivers' modelled over observed
# flow beside the published release's output report, and the segments whose default source moved, by
# watershed group. It decides nothing. scripts/wb_refit_accept.R --changes did the same for #263's refit
# on one release, and stops on any other.
#
# Report: data/checks/wb_release_changes_<release>.txt.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !file.exists(file.path(args[1], "manifest.json"))) {
  stop("usage: Rscript scripts/wb_release_changes.R <a copy of the published tree>")
}
devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/wb_release_changes_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
git <- function(...) {
  out <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(out, "status"))) stop("git ", paste(c(...), collapse = " "), " failed", call. = FALSE)
  out
}
dirty <- git("status", "--porcelain", "--untracked-files=all", "--", "R", "scripts", "DESCRIPTION")
if (length(dirty)) stop("uncommitted code: ", paste(dirty, collapse = "; "), call. = FALSE)
release <- wb_release()
if (!identical(release, wb_shipped_release)) stop("the new fit must be the shipped one", call. = FALSE)
key_dir <- wb_key_dir()
fit_dir <- wb_fit_dir(key_dir, release)
code_md5 <- readRDS(file.path(fit_dir, "fits.rds"))$code_md5

# ---- the published tree -------------------------------------------------------------------------
pub <- normalizePath(args[1])
man <- jsonlite::fromJSON(file.path(pub, "manifest.json"))
stopifnot(identical(man$id, "discharge/fwa/v1"))
old_release <- man$fit$release
if (identical(man$fit$score_code_md5, code_md5)) stop("the copy is the new fit's own tree", call. = FALSE)
# one output report per release: on one release the major rivers would be the new fit's on both sides
if (identical(old_release, release)) {
  stop("the published tables are on this release too, HYDAT ", release, call. = FALSE)
}
cat_pub <- wet_catalog(file.path(pub, "manifest.json"))
wrc_output_run(readLines(wb_report("wb_output", release)), basename(normalizePath(key_dir)))
wrc_published(wet_catalog_digest(cat_pub), man$fit$province_run,
              readLines(wb_report("discharge_publish", old_release)), readLines(wb_report("wb_output", old_release)))
part <- function(dataset) {
  p <- cat_pub[cat_pub$dataset == paste0(man$id, "/", dataset), ]
  f <- file.path(pub, p$key)
  if (!nrow(p) || !all(file.exists(f))) stop("the copy lacks parts of ", dataset, call. = FALSE)
  if (!identical(unname(tools::md5sum(f)), p$md5)) stop("a part of ", dataset, " is not the manifest's", call. = FALSE)
  p$file <- f
  p
}
month0 <- function(files, cols) {
  x <- lapply(files, function(f) {
    y <- as.data.frame(arrow::read_parquet(f, col_select = tidyselect::all_of(c("month", cols))))
    y[y$month == 0, cols]
  })
  do.call(rbind, x)
}
ws <- part("watershed_monthly")
sg <- part("segment_monthly")
stamp("the copy's monthly parts are the manifest's")
new_files <- function(d) {
  f <- sort(list.files(file.path(fit_dir, d), "[.]parquet$", full.names = TRUE), method = "radix")
  if (!length(f)) stop(file.path(fit_dir, d), " holds no table", call. = FALSE)
  f
}

f_sr <- wb_report("segment_output", release)
sr <- readLines(f_sr)
new_ws <- new_files("output")
new_sg <- new_files("segment")
built_at <- wrc_new_tables(sr, file.mtime(f_sr), basename(normalizePath(key_dir)), code_md5, new_ws, new_sg,
                           sub("[.]rds$", "", list.files(file.path(key_dir, "upstream"), "[.]rds$")))

ann <- wrc_annual(month0(ws$file, c("watershed_feature_id", "runoff_mm")),
                  month0(new_ws, c("watershed_feature_id", "runoff_mm")))
stamp("annual runoff compared at ", ann$both, " watersheds")
default_of <- function(files, source, cols) {
  x <- do.call(rbind, Map(function(f, s) {
    y <- month0(f, setdiff(cols, if (!is.na(s)) "source"))
    y <- y[y$pick, ]
    if (!is.na(s)) y$source <- rep(s, nrow(y))
    y[setdiff(cols, "pick")]
  }, files, source))
  rownames(x) <- NULL
  x
}
new_default <- default_of(new_sg, NA_character_, c("linear_feature_id", "source", "pick"))
wrc_new_picks(sr, new_default$source)
picks <- wrc_picks(default_of(sg$file, sg$source, c("linear_feature_id", "watershed_group_code", "source", "pick")),
                   new_default)

writeLines(c(
  sprintf("# What the refit on HYDAT %s moves against the published flow tables (#393)", release), "",
  sprintf("published: HYDAT %s, province run %s, scoring code %s, built %s; parts md5 %s", old_release,
          man$fit$province_run, man$fit$score_code_md5, man$built, wet_catalog_digest(cat_pub)),
  sprintf("new: HYDAT %s, province run %s, scoring code %s; segment table built at %s", release, basename(key_dir),
          code_md5, built_at),
  "",
  "## Annual depth of runoff per watershed (month 0)", wrc_annual_lines(ann), "",
  "## Major rivers: modelled over observed mean annual discharge (the output reports)",
  wrc_river_lines(wrc_rivers(readLines(wb_report("wb_output", old_release))),
                  wrc_rivers(readLines(wb_report("wb_output", release)))),
  "",
  "## Segments whose default source moved (month 0)", wrc_pick_lines(picks)
), wb_report("wb_release_changes", release))
stamp("wrote ", wb_report("wb_release_changes", release))
