# Is the province run under data/wb, with its fit and its output, the one the
# published discharge was made from? (#370)
#
#   WET_RUN_HELD=<dir> Rscript scripts/wb_run_published.R
#
# For a run made again after the one behind the published build was lost. The run
# is the one complete run under data/wb (wb_key_dir()) and the published side is
# the live build at s3://fresh-bc/discharge/fwa/v1, read through its manifest.
# Compared, each to a verdict (scripts/wb_run_published_lib.R: identical,
# equivalent within 1e-9 relative, or different):
#   - every watershed group's sample with fit/sample/part-<GROUP>.parquet;
#   - <fit>/fits.rds with fit/fits.rds, by md5 and by content;
#   - <fit>/output/<CODE>.parquet with the watershed_monthly parts, every value
#     of runoff, flow, coverage and BC fraction, a row with no flow left out as
#     scripts/discharge_publish.R leaves it out;
#   - with WET_RUN_HELD, a directory of copies kept from the lost fit, each of
#     aet_winner.txt, cv_aet-cfu.rds, shape_daily.rds and cv_shape_daily.rds in
#     it with the fit's own (nothing published holds these).
# Not published, so not compared: upstream/ and the run's rasters, which
# scripts/wb_refit_accept.R --run holds to the older run, and the map raster
# <fit>/runoff_annual.tif, which scripts/wb_output.R writes beside output/.
#
# It refuses a run or a fit other than the one the manifest names, a manifest
# other than the live one, and an uncommitted or untracked file under R/ or
# scripts/. Every published file is checked against the manifest before the first
# read and after the last, and the manifest must be the same build at both ends.
# Fetched files go to wet's cache. WET_RUN_WORKERS (default 6) workers.
#
# Writes data/checks/wb_run_published_<release>.txt, then exits 1 if anything is
# different.

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/wb_run_published_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
git <- function(...) {
  x <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed", call. = FALSE)
  x
}
dirty <- git("status", "--porcelain", "--untracked-files=all", "--", "R", "scripts")
if (length(dirty)) stop("commit these first, so the recorded commit made the report:\n", paste(dirty, collapse = "\n"))
code_commit <- substr(git("log", "-1", "--format=%H", "--", "R", "scripts"), 1, 8)
workers <- as.integer(Sys.getenv("WET_RUN_WORKERS", "6"))
if (is.na(workers) || workers < 1L) stop("WET_RUN_WORKERS must be a whole number, 1 or more")
held <- Sys.getenv("WET_RUN_HELD")
held_files <- c("aet_winner.txt", "cv_aet-cfu.rds", "shape_daily.rds", "cv_shape_daily.rds")
if (nzchar(held)) {
  held_have <- held_files[file.exists(file.path(held, held_files))]
  if (!length(held_have)) stop("WET_RUN_HELD=", held, " holds none of ", paste(held_files, collapse = ", "))
}

# ---- the run, and the build it must be the run of -------------------------------------------
release <- wb_release()
key_dir <- wb_key_dir()
run <- basename(key_dir)
fit_dir <- wb_fit_dir(key_dir, release)
wb_zone_check(key_dir)
source("scripts/wb_score_md5.R")  # score_code_md5
if (!wet:::wet_catalog_same(getOption("wet.catalog_url", wet:::wet_catalog_url), wet:::wet_catalog_url)) {
  stop("the option wet.catalog_url names a manifest other than the live one")
}
cat_pub <- wet_catalog()
fit <- attr(cat_pub, "fit")
if (is.null(fit)) stop("the live build publishes no fit")
prov <- attr(cat_pub, "provenance")
bal <- attr(cat_pub, "source_provenance")$wet_balance
if (!identical(c(fit$province_run, bal$province_run), c(run, run)) ||
      !identical(c(fit$release, bal$fit_release), c(release, release))) {
  stop("the live build's fit is ", fit$release, " of run ", fit$province_run, " and its balance ", bal$fit_release,
       " of run ", bal$province_run, "; this is ", release, " of ", run)
}
fits <- readRDS(file.path(fit_dir, "fits.rds"))
if (!identical(c(fits$code_md5, score_code_md5), rep(fit$score_code_md5, 2))) {
  stop("scoring md5: the fit's ", fits$code_md5, ", this tree's ", score_code_md5, ", the published fit's ",
       fit$score_code_md5)
}

# ---- what is published -----------------------------------------------------------------------
files <- fit$files
files$dataset <- paste0(attr(cat_pub, "id"), "/fit")  # wet_part_fetch()'s cache path
smp <- files[files$role == "sample", ]
smp$code <- sub("^fit/sample/part-([A-Z]{4})[.]parquet$", "\\1", smp$key)
f_fits <- files[files$role == "fits", ]
parts <- cat_pub[cat_pub$dataset == "discharge/fwa/v1/watershed_monthly" & cat_pub$source == "wet_balance", ]
if (nrow(f_fits) != 1L || !nrow(smp) || !nrow(parts) || !all(grepl("^[A-Z]{4}$", smp$code)) ||
      anyDuplicated(smp$code) || anyDuplicated(parts$code)) {
  stop("the manifest does not list one fits.rds, one sample per group and one watershed part per basin")
}
cols <- c("dataset", "key", "href", "bytes", "md5")
pub <- rbind(files[cols], as.data.frame(parts)[cols])

cl <- parallel::makePSOCKcluster(workers)
invisible(parallel::clusterCall(cl, function(p) {
  setwd(p)
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/wb_run_published_lib.R")
  NULL
}, normalizePath(".")))
verify <- function(when) {
  v <- do.call(rbind, parallel::clusterApplyLB(cl, split(pub, seq_len(nrow(pub)) %% (4 * workers)),
                                               function(x) wet_catalog_verify(x)))
  if (nrow(v) != nrow(pub) || !all(v$ok)) {
    stop("published files do not match the manifest ", when, " the read (a publish under way?): ",
         paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
  }
  stamp(nrow(v), " published files match the manifest ", when, " the read")
}
verify("before")

# ---- the samples --------------------------------------------------------------------------------
here <- sub("[.]rds$", "", list.files(file.path(key_dir, "sample"), "[.]rds$"))
res <- list()
only <- c(setdiff(here, smp$code), setdiff(smp$code, here))
res$sample <- do.call(rbind, c(
  lapply(sort(only, method = "radix"), function(g) wrp_row(g, "different", Inf, "a sample on one side only")),
  parallel::clusterApplyLB(cl, split(smp, seq_len(nrow(smp)))[order(-smp$bytes)], function(p, dir) {
    f <- file.path(dir, "sample", paste0(p$code, ".rds"))
    if (!file.exists(f)) return(NULL)
    b <- as.data.frame(arrow::read_parquet(wet:::wet_part_fetch(p, tools::R_user_dir("wet", "cache"))))
    wrp_table(p$code, as.data.frame(readRDS(f)), b, "watershed_feature_id")
  }, dir = key_dir)))
stamp("samples compared")

# ---- the fit --------------------------------------------------------------------------------------
by_file <- function(name, a, b) {
  same <- identical(unname(tools::md5sum(a)), unname(tools::md5sum(b)))
  read <- if (grepl("[.]rds$", name)) readRDS else readLines
  r <- wrp_object(name, read(a), read(b))
  if (all(r$verdict == "identical")) r$why <- if (same) "same md5" else "another md5, the same content"
  r
}
res$fits <- by_file("fits.rds", file.path(fit_dir, "fits.rds"),
                    wet:::wet_part_fetch(f_fits, tools::R_user_dir("wet", "cache")))
if (nzchar(held)) {
  res$held <- do.call(rbind, lapply(held_have, function(f) {
    if (!file.exists(file.path(fit_dir, f))) return(wrp_row(f, "different", Inf, "not in this fit"))
    by_file(f, file.path(fit_dir, f), file.path(held, f))
  }))
}
stamp("fit compared")

# ---- the output ------------------------------------------------------------------------------------
wr <- readLines(wb_report("wb_output", release))
if (!any(grepl(paste0("^province run: ", run, ";"), wr))) stop("the balance report is not of run ", run)
by_basin <- utils::read.table(text = grep("^[0-9]{3} +[0-9]+ ", wr, value = TRUE),
                              colClasses = c("character", rep("numeric", 5)))
codes <- sub("[.]parquet$", "", list.files(file.path(fit_dir, "output"), "[.]parquet$"))
if (!setequal(by_basin$V1, codes)) stop("the balance report and output/ hold different basins")
only <- c(setdiff(codes, parts$code), setdiff(parts$code, codes))
res$output <- do.call(rbind, c(
  lapply(sort(only, method = "radix"), function(g) wrp_row(g, "different", Inf, "a basin on one side only")),
  parallel::clusterApplyLB(cl, split(as.data.frame(parts), seq_len(nrow(parts)))[order(-parts$bytes)],
                           function(p, dir, n_na) {
    f <- file.path(dir, "output", paste0(p$code, ".parquet"))
    if (!file.exists(f)) return(NULL)
    want <- c("watershed_feature_id", "month", "runoff_mm", "q_m3s", "coverage", "bc_fraction")
    b <- as.data.frame(arrow::read_parquet(wet:::wet_part_fetch(p, tools::R_user_dir("wet", "cache")),
                                           col_select = want))
    wrp_output(p$code, as.data.frame(arrow::read_parquet(f)), b, n_na[[p$code]])
  }, dir = fit_dir, n_na = stats::setNames(by_basin$V3, by_basin$V1))))
stamp("output compared")

verify("after")
parallel::stopCluster(cl)
again <- wet_catalog()
if (!identical(attr(again, "built"), attr(cat_pub, "built")) ||
      !identical(wet_catalog_digest(again), wet_catalog_digest(cat_pub))) {
  stop("the live build changed during the comparison: run it again")
}

# ---- the report -------------------------------------------------------------------------------------
label <- c(sample = sprintf("samples, %d watershed groups", nrow(smp)), fits = "fits.rds",
           held = "copies kept from the lost fit",
           output = sprintf("output, %d basins, %.0f published rows", nrow(parts), sum(parts$rows)))
top <- function(x) sub("[$].*", "", x)
sum_line <- function(k) {
  r <- res[[k]]
  v <- vapply(split(r$verdict, top(r$item)), wrp_worst, "")
  n <- table(factor(v, c("identical", "equivalent", "different")))
  sprintf("%-48s %-10s (%d identical, %d equivalent, %d different; largest relative difference %.3g)",
          label[[k]], wrp_worst(r$verdict), n[[1]], n[[2]], n[[3]], max(r$rel))
}
worst <- wrp_worst(unlist(lapply(res, `[[`, "verdict")))
detail <- do.call(rbind, unname(res))
detail <- detail[detail$verdict != "identical", ]
detail <- detail[order(detail$item, method = "radix"), ]
report <- wb_report("wb_run_published", release)
writeLines(c(
  "# The province run and its fit against what is published from them (#370)", "",
  "scripts/wb_run_published.R. identical: R's identical(); equivalent: within 1e-9 relative;",
  "different: anything else.", "",
  sprintf("code commit %s", code_commit),
  sprintf("run: %s, fit_%s, scoring md5 %s", run, release, score_code_md5),
  sprintf("published: %s, built %s at wet %s; parts digest %s", attr(cat_pub, "id"), attr(cat_pub, "built"),
          prov$wet_commit, wet_catalog_digest(cat_pub)),
  sprintf("published files checked against the manifest before and after the read: %d", nrow(pub)),
  "not published, so not compared: upstream/, the run's rasters and the fit's runoff_annual.tif", "",
  vapply(names(res), sum_line, ""), "",
  if (!nzchar(held)) "No copies kept from the lost fit were given (WET_RUN_HELD).",
  sprintf("fits.rds: %s", if (all(res$fits$verdict == "identical")) res$fits$why else "differs, below"),
  if (nzchar(held)) {
    ok <- res$held[res$held$verdict == "identical", ]
    c(sprintf("%s: %s", ok$item, ok$why),
      if (length(setdiff(held_files, held_have))) paste("not kept, so not compared:",
                                                       paste(setdiff(held_files, held_have), collapse = ", ")))
  },
  "",
  if (nrow(detail)) c("## What is not identical", sprintf("%-40s %-10s %9.3g  %s", detail$item, detail$verdict,
                                                          detail$rel, detail$why), ""),
  sprintf("VERDICT: %s", worst)), report)
message(paste(readLines(report), collapse = "\n"))
if (worst == "different") quit(save = "no", status = 1)
