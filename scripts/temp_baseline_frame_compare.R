# Two holdout frames of the whole-station temperature baseline (#213), compared (#276).
#
#   Rscript scripts/temp_baseline_frame_compare.R <old key> [<new key>]
#
# The new frame defaults to the one data/checks/temp_baseline_frame.txt names (tb_frame_read()).
# A station added to the frame can change another station's nesting and leak-free neighbours,
# and a truth year read again can change a station's count, so at the stations both frames keep
# `nesting`, `leak_up`, `leak_down` and `n_years` are reported where they differ. Every other
# column of `stations` must be identical there, and so must `related` between them (it is
# pairwise, so a station added cannot change it); a difference in either is printed and exits 1.
# Folds are the WSC sub-sub-drainage (wet_cv_folds()), so they are among the columns held.
# Reported, deciding nothing: stations and truth station-years each frame alone holds, with the
# reason the other frame gives for dropping the station, and how far each shared station's own
# fit (a1, a2, a3, rmse_open, rho, sigma, n_obs) moved. Prints to stdout; log it.

source("scripts/temp_baseline_lib.R")
options(width = 160)
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% 1:2 || !all(grepl("^[0-9a-f]{10}$", args))) {
  stop("usage: Rscript scripts/temp_baseline_frame_compare.R <old key> [<new key>]", call. = FALSE)
}
dir <- file.path("data", "temp_baseline")
frame_of <- function(key) {
  f <- file.path(dir, sprintf("frame_%s.rds", key))
  if (!file.exists(f)) stop("no frame ", f, call. = FALSE)
  fr <- readRDS(f)
  if (!identical(fr$key, key) || !identical(tb_frame_key(fr), key)) stop(f, " does not hold frame ", key, call. = FALSE)
  fr
}
old <- frame_of(args[1])
new <- if (length(args) == 2) frame_of(args[2]) else tb_frame_read(dir)
fmt <- function(x) utils::capture.output(print(x, row.names = FALSE, digits = 6))
cat(sprintf("old frame %s, new frame %s\n", old$key, new$key))
cat(sprintf("provenance old: %s\n", paste(names(old$provenance), unlist(old$provenance), collapse = "; ")))
cat(sprintf("provenance new: %s\n", paste(names(new$provenance), unlist(new$provenance), collapse = "; ")))

# ---- stations each frame alone holds ------------------------------------------------------------
s_old <- old$stations$station_number
s_new <- new$stations$station_number
shared <- intersect(s_old, s_new)
why <- function(fr, s) {
  r <- fr$dropped$reason[match(s, fr$dropped$station_number)]
  ifelse(is.na(r), "not among its truth stations", r)
}
only_new <- setdiff(s_new, s_old)
only_old <- setdiff(s_old, s_new)
cat(sprintf("\nstations: old %d, new %d, both %d\n", length(s_old), length(s_new), length(shared)))
if (length(only_new)) {
  cat("in the new frame only, with the old frame's reason:\n")
  cat(fmt(data.frame(station_number = only_new, n_years = new$stations$n_years[match(only_new, s_new)],
                     old_reason = why(old, only_new))), sep = "\n")
}
if (length(only_old)) {
  cat("in the old frame only, with the new frame's reason:\n")
  cat(fmt(data.frame(station_number = only_old, n_years = old$stations$n_years[match(only_old, s_old)],
                     new_reason = why(new, only_old))), sep = "\n")
}

# ---- truth station-years ---------------------------------------------------------------------------
ty_key <- function(fr) paste(fr$truth$station_number, fr$truth$year)
t_old <- ty_key(old)
t_new <- ty_key(new)
cat(sprintf("\ntruth station-years: old %d, new %d, both %d; new only %d; old only %d\n", length(t_old),
            length(t_new), length(intersect(t_old, t_new)), length(setdiff(t_new, t_old)),
            length(setdiff(t_old, t_new))))
if (length(setdiff(t_new, t_old))) cat("new only:", setdiff(t_new, t_old), "\n")
if (length(setdiff(t_old, t_new))) cat("old only:", setdiff(t_old, t_new), "\n")

# ---- the columns held at the shared stations ---------------------------------------------------------
moved_ok <- c("nesting", "leak_up", "leak_down", "n_years")
a <- old$stations[match(shared, s_old), ]
b <- new$stations[match(shared, s_new), ]
rownames(a) <- rownames(b) <- NULL
if (!identical(names(a), names(b))) {
  stop("the frames' station columns differ: ",
       paste(setdiff(union(names(a), names(b)), intersect(names(a), names(b))), collapse = ", "), call. = FALSE)
}
bad <- character()
for (col in names(a)) {
  if (identical(a[[col]], b[[col]])) next
  diff <- which(!mapply(identical, a[[col]], b[[col]]))
  if (col %in% moved_ok) {
    cat(sprintf("\n%s moved at %d shared stations:\n", col, length(diff)))
    cat(fmt(data.frame(station_number = shared[diff], old = a[[col]][diff], new = b[[col]][diff])), sep = "\n")
  } else {
    bad <- c(bad, col)
    cat(sprintf("\nHELD COLUMN %s differs at %d shared stations:\n", col, length(diff)))
    cat(fmt(utils::head(data.frame(station_number = shared[diff], old = a[[col]][diff], new = b[[col]][diff]), 20)),
        sep = "\n")
  }
}
rel_same <- identical(unname(old$related[shared, shared]), unname(new$related[shared, shared]))
cat(sprintf("\nrelated between the shared stations identical: %s\n", rel_same))
if (!rel_same) bad <- c(bad, "related")

# ---- the stations' own fits -----------------------------------------------------------------------------
cols_fit <- setdiff(names(old$fit), "station_number")
fa <- old$fit[match(shared, old$fit$station_number), cols_fit]
fb <- new$fit[match(shared, new$fit$station_number), cols_fit]
mv <- data.frame(column = cols_fit,
                 identical_at = vapply(cols_fit, function(k) sum(mapply(identical, fa[[k]], fb[[k]])), numeric(1)),
                 max_abs_change = vapply(cols_fit, function(k) max(abs(fb[[k]] - fa[[k]])), numeric(1)),
                 max_rel_change = vapply(cols_fit, function(k) max(abs(fb[[k]] - fa[[k]]) / pmax(abs(fa[[k]]), 1e-300)),
                                         numeric(1)))
cat(sprintf("\nown fits at the %d shared stations (identical_at counts stations whose value is identical):\n",
            length(shared)))
cat(fmt(mv), sep = "\n")

if (length(bad)) {
  cat("\nFAIL: held columns differ:", bad, "\n")
  quit(status = 1)
}
cat("\nPASS: every held column and the related pairs are identical at the shared stations\n")
