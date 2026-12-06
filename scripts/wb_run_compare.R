# Two province runs' contents, file by file (#24).
#
#   Rscript scripts/wb_run_compare.R data/wb/_pre163/92b893c4da data/wb/<new key>
#
# Compares what scripts/wb_province.R writes into a run, and nothing else:
# sample/ and upstream/ (every file), layers.tif, in_bc.tif, lc_ratios.csv
# and ex_filled_cells.txt, and zone_dist.tif and zone_dist.txt (#263, the
# zone distances the blended shares are made from, and their stamp) when both
# runs hold them; a run made before
# #263 has none, so one run holding it is reported, not counted as a
# difference (the zone columns of sample/ and upstream/ then differ anyway).
# A run's fits (fit_*), set-asides (_pre*) and
# sample_times.txt (wall-clock timings) are not compared. Each run must be
# complete (upstream/_complete and every part above). Every rds must be
# identical() after readRDS, every raster's names, grid and values identical,
# and every other file's lines identical. It reports every difference, file
# sets included, without stopping at the first, and exits 1 on any, 0 when
# the runs hold the same values.
#
# scripts/wb_upstream_order.R is the other check on two runs: it replays
# their stored row orders through the current sums, where this compares what
# they hold. #24 also asked for tracked reports compared as line sets; a
# rescore under unchanged scoring code does that more strictly, since each
# report must then equal the committed one byte for byte apart from its
# "province run:" line (#21, #163).
# Needs whole runs (the machine with the full runs, not a reduced bundle).
# Prints its result and writes nothing.

runs <- commandArgs(trailingOnly = TRUE)
if (length(runs) != 2L || !all(dir.exists(runs))) stop("name two province run directories")
parts <- c("sample", "upstream", "layers.tif", "in_bc.tif", "lc_ratios.csv", "ex_filled_cells.txt")
optional <- c("zone_dist.tif", "zone_dist.txt")
files_of <- function(run) {
  f <- unlist(lapply(c(parts, optional), function(p) {
    path <- file.path(run, p)
    if (dir.exists(path)) file.path(p, list.files(path, recursive = TRUE, all.files = TRUE))
    else if (file.exists(path)) p
  }))
  sort(f, method = "radix")
}
# Each must be a complete province run: upstream/_complete written (as every
# later script requires), and every part present, a directory part holding
# files. Two reduced bundles, or two runs that died while sampling (whose
# sample/ and upstream/ wb_province.R creates first), would otherwise compare
# as identical over what they lack.
for (r in runs) {
  holds <- vapply(parts, function(p) {
    path <- file.path(r, p)
    if (dir.exists(path)) length(list.files(path, recursive = TRUE)) > 0 else file.exists(path)
  }, TRUE)
  if (!file.exists(file.path(r, "upstream", "_complete")) || !all(holds)) {
    stop(r, " is not a complete province run (needs upstream/_complete and ",
         paste(parts, collapse = ", "), "; missing or empty: ",
         paste(c(if (!file.exists(file.path(r, "upstream", "_complete"))) "upstream/_complete", parts[!holds]),
               collapse = ", "), ")", call. = FALSE)
  }
}
fa <- files_of(runs[1])
fb <- files_of(runs[2])
problems <- character()
note <- function(...) problems <<- c(problems, paste0(...))
one_only <- intersect(c(setdiff(fa, fb), setdiff(fb, fa)), optional)
for (f in setdiff(setdiff(fa, fb), optional)) note("only in the first run: ", f)
for (f in setdiff(setdiff(fb, fa), optional)) note("only in the second run: ", f)

# what differs between two values read from one rds, in a few words
describe <- function(a, b) {
  if (!identical(class(a), class(b))) return(sprintf("class %s against %s", class(a)[1], class(b)[1]))
  if (!is.data.frame(a)) return("values differ")
  out <- character()
  na <- setdiff(names(a), names(b))
  nb <- setdiff(names(b), names(a))
  if (length(na)) out <- c(out, paste("columns only in the first:", paste(na, collapse = ", ")))
  if (length(nb)) out <- c(out, paste("columns only in the second:", paste(nb, collapse = ", ")))
  if (nrow(a) != nrow(b)) {
    out <- c(out, sprintf("rows %d against %d", nrow(a), nrow(b)))
  } else {
    both <- intersect(names(a), names(b))
    d <- both[!vapply(both, function(k) identical(a[[k]], b[[k]]), TRUE)]
    if (length(d)) out <- c(out, paste("columns differing:", paste(d, collapse = ", ")))
    if (!length(out) && !identical(names(a), names(b))) out <- "column order differs"
  }
  if (!length(out)) out <- "attributes differ"
  paste(out, collapse = "; ")
}

n <- c(rds = 0L, tif = 0L, text = 0L)
same <- c(rds = 0L, tif = 0L, text = 0L)
bytes_same <- 0L
n_ws <- 0
for (f in intersect(fa, fb)) {
  a <- file.path(runs[1], f)
  b <- file.path(runs[2], f)
  if (identical(unname(tools::md5sum(a)), unname(tools::md5sum(b)))) bytes_same <- bytes_same + 1L
  if (grepl("[.]rds$", f)) {
    n[["rds"]] <- n[["rds"]] + 1L
    xa <- readRDS(a)
    xb <- readRDS(b)
    if (startsWith(f, "upstream/") && is.data.frame(xa)) n_ws <- n_ws + nrow(xa)
    if (identical(xa, xb)) same[["rds"]] <- same[["rds"]] + 1L else note(f, ": ", describe(xa, xb))
  } else if (grepl("[.]tif$", f)) {
    n[["tif"]] <- n[["tif"]] + 1L
    ra <- terra::rast(a)
    rb <- terra::rast(b)
    why <- character()
    if (!identical(names(ra), names(rb))) {
      why <- c(why, sprintf("layers only in the first: %s; only in the second: %s",
                            paste(setdiff(names(ra), names(rb)), collapse = ", "),
                            paste(setdiff(names(rb), names(ra)), collapse = ", ")))
    }
    if (!terra::compareGeom(ra, rb, lyrs = FALSE, stopOnError = FALSE)) {
      why <- c(why, "grids differ")
    } else {
      both <- intersect(names(ra), names(rb))
      d <- both[!vapply(both, function(k) identical(terra::values(ra[[k]]), terra::values(rb[[k]])), TRUE)]
      if (length(d)) why <- c(why, paste("values differ in", paste(d, collapse = ", ")))
    }
    if (length(why)) note(f, ": ", paste(why, collapse = "; ")) else same[["tif"]] <- same[["tif"]] + 1L
  } else {
    n[["text"]] <- n[["text"]] + 1L
    if (identical(readLines(a, warn = FALSE), readLines(b, warn = FALSE))) {
      same[["text"]] <- same[["text"]] + 1L
    } else {
      note(f, ": lines differ")
    }
  }
}

cat(sprintf("first:  %s\nsecond: %s\n", runs[1], runs[2]))
cat(sprintf("files compared: %d of %d and %d (%d byte-identical)\n",
            length(intersect(fa, fb)), length(fa), length(fb), bytes_same))
cat(sprintf("rds identical(): %d of %d (upstream watersheds in the first run: %d)\n",
            same[["rds"]], n[["rds"]], n_ws))
cat(sprintf("rasters identical: %d of %d\n", same[["tif"]], n[["tif"]]))
cat(sprintf("text identical: %d of %d\n", same[["text"]], n[["text"]]))
for (f in one_only) cat(sprintf("only in the %s run, not compared: %s\n", if (f %in% fa) "first" else "second", f))
if (length(problems)) {
  cat(sprintf("DIFFER (%d):\n", length(problems)), paste0("  ", problems, "\n"), sep = "")
  quit(status = 1)
}
cat("IDENTICAL\n")
