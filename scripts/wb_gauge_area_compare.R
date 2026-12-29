# What the area the gauges' depths are over does to the balance's held-out error (#389), measured apart
# from the release. It decides nothing.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/wb_gauge_area_compare.R <the published province run> <new release>
#
# Three columns, each the blocked-CV annual balance at the calibration gauges of one release:
#   published     the published fit's stored scores (its run directory, set aside; refused unless it is
#                 the run and scoring code the release's publish report names)
#   polygon area  this tree's fit made again in full, under the same folds, AET and pooled variant, with every
#                 gauge's observed depth over the area at its polygon's outlet
#   gauge area    this tree's fit as stored: observed depths over the area above the gauge (gauge_area(),
#                 scripts/wb_cv_lib.R)
# The first two part only where the snaps or the code moved, the last two only by #389. The error is also
# given on the headwater gauges the acceptance of <new release> scores (scripts/wb_fit_accept.R), whose
# older side is the third column.
#
# Run before the shipped release moves, once both releases' fits are complete. Report:
# data/checks/wb_gauge_area_compare_<release>.txt.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L || !dir.exists(args[1]) || !grepl("^[0-9]{8}$", args[2])) {
  stop("usage: Rscript scripts/wb_gauge_area_compare.R <the published province run> <new release>")
}
source("scripts/wb_cv_lib.R")  # load_all(), cal (with `fold`), cv_annual(), long(), groups, score_code_md5
source("scripts/wb_release_changes_lib.R")  # wrc_published_fit()
stopifnot(release == wb_shipped_release)
dirty <- system2("git", c("status", "--porcelain", "--", "R", "scripts"), stdout = TRUE)
if (length(dirty)) stop("commit these first: ", paste(dirty, collapse = "; "), call. = FALSE)

fit_read <- function(dir) {
  fits <- readRDS(file.path(dir, "fits.rds"))
  cv <- readRDS(file.path(dir, sprintf("cv_aet-%s.rds", fits$aet)))
  if (!identical(fits$code_md5, cv$code_md5)) stop(dir, ": the fit and its scores are not one", call. = FALSE)
  list(fits = fits, cv = cv)
}
pub <- fit_read(file.path(args[1], paste0("fit_", release)))
now <- fit_read(fit_dir)
if (!identical(now$fits$code_md5, score_code_md5)) stop("the fit is not current: complete its chain", call. = FALSE)
if (identical(pub$fits$code_md5, score_code_md5)) stop("the published run is the fit's own", call. = FALSE)
wrc_published_fit(readLines(wb_report("discharge_publish", release)), basename(normalizePath(args[1])),
                  pub$fits$code_md5)
new <- fit_read(wb_fit_dir(key_dir, args[2]))
same <- c("aet", "pooled_variant", "keep_adjust")
if (!identical(pub$fits[same], now$fits[same])) {
  stop("the two fits differ in AET, pooled variant or gate", call. = FALSE)
}
if (is.na(fixed_variant) || !isTRUE(now$fits$keep_adjust)) stop("written for a fixed variant and a kept adjustment")
stopifnot(identical(now$cv$station_number, cal$station_number))

# held-out balance at each gauge with its depth over `area`, by the scoring lib's own functions
cal$raw <- wet:::wet_wb_raw(cal, now$fits$aet)
held <- function(area) {
  d <- cal
  d$obs <- cal$obs * cal$upstream_area_m2 / area
  ann <- cv_annual(d, d$fold, fixed_variant)
  list(ann = ann, v = wet_flow_validate(long(d, ann, matrix(NA_real_, nrow(d), 12)), groups))
}
# the same route over the gauge's own area must be the stored scores
g_area <- held(cal$upstream_area_m2)
if (!isTRUE(all.equal(g_area$ann, now$cv$cv_ann, tolerance = 1e-12))) {
  stop("the fit made again here is not the stored one", call. = FALSE)
}
p_area <- held(cal$polygon_area_m2)

tab <- function(v, nesting) {
  s <- v$stations[c("station_number", "obs", "mod", "err_pct")]
  s$nesting <- nesting$nesting[match(s$station_number, nesting$station_number)]
  s
}
nest <- function(cv) data.frame(station_number = cv$station_number, nesting = cv$nesting)
col <- list("published" = tab(pub$cv$cv_v, nest(pub$cv)), "polygon area" = tab(p_area$v, nest(now$cv)),
            "gauge area" = tab(now$cv$cv_v, nest(now$cv)))
nw <- tab(new$cv$cv_v, nest(new$cv))
hw <- function(x) x$station_number[x$nesting == "headwater" & !is.na(x$err_pct)]
common <- intersect(hw(col[["gauge area"]]), hw(nw))  # as scripts/wb_fit_accept.R pairs the two releases
mae_at <- function(x, k) sprintf("%4d %8.3f", sum(k & !is.na(x$err_pct)), mean(abs(x$err_pct[k]), na.rm = TRUE))
row <- function(lab, pick) {
  sprintf("%-34s %s", lab, paste(vapply(col, function(x) mae_at(x, pick(x)), ""), collapse = "  "))
}
at <- function(x, st, k) x[[k]][match(st, x$station_number)]

case <- cal[cal$area_source == "mainflow_tree", ]
case <- case[order(-abs(log(case$polygon_area_m2 / case$upstream_area_m2)), case$station_number), ]
st_all <- union(col[[1]]$station_number, col[[2]]$station_number)
o1 <- at(col[[1]], st_all, "obs")
o2 <- at(col[[2]], st_all, "obs")
moved <- st_all[!is.na(o1) & !is.na(o2) & abs(o2 / o1 - 1) > 1e-9]
none <- function(x) if (length(x)) paste(x, collapse = " ") else "none"
num <- function(x, f) ifelse(is.na(x), "-", sprintf(f, x))

writeLines(c(
  "# The area the gauges' depths are over, and the balance's held-out error (#389). It decides nothing.", "",
  sprintf("HYDAT %s; AET %s, pooled variant %s; blocked CV, annual runoff", release, now$fits$aet, fixed_variant),
  sprintf("published: province run %s, scoring code %s", basename(normalizePath(args[1])), pub$fits$code_md5),
  sprintf("made again: province run %s, scoring code %s, stations file md5 %s", basename(key_dir), score_code_md5,
          unname(tools::md5sum(wb_stations_path(release)))),
  "polygon area: the fit made again with every observed depth over the area at the polygon's outlet;",
  "gauge area: the fit as it stands, over the area above the gauge",
  "",
  "## Mean absolute error, % of observed (gauges, error)",
  sprintf("%-34s %13s  %13s  %13s", "", names(col)[1], names(col)[2], names(col)[3]),
  row("all", function(x) rep(TRUE, nrow(x))),
  row("headwater", function(x) x$nesting == "headwater"),
  row("nested", function(x) x$nesting == "nested"),
  row(sprintf("headwater, also in HYDAT %s", args[2]), function(x) x$station_number %in% common),
  row("the gauges whose area changes", function(x) x$station_number %in% case$station_number),
  "",
  sprintf("## The %d calibration gauges on a segment partway up its polygon", nrow(case)),
  sprintf("%-8s %-9s %12s %10s %8s %8s   %s", "station", "", "polygon km2", "gauge km2", "obs mm", "obs mm",
          "error %: published, polygon area, gauge area"),
  sprintf("%-8s %-9s %12.2f %10.2f %8.1f %8.1f   %8s %8s %8s", case$station_number, case$nesting,
          case$polygon_area_m2 / 1e6, case$upstream_area_m2 / 1e6, at(col[[2]], case$station_number, "obs"), case$obs,
          num(at(col[[1]], case$station_number, "err_pct"), "%+.2f"),
          num(at(col[[2]], case$station_number, "err_pct"), "%+.2f"),
          num(at(col[[3]], case$station_number, "err_pct"), "%+.2f")),
  "",
  "## Why the first two columns part",
  sprintf("gauges only in the published fit: %s", none(setdiff(col[[1]]$station_number, col[[2]]$station_number))),
  sprintf("gauges only in the fit made again: %s", none(setdiff(col[[2]]$station_number, col[[1]]$station_number))),
  sprintf("gauges whose observed depth moved, the snap being on another polygon: %s", none(moved))
), wb_report("wb_gauge_area_compare", release))
stamp("wrote ", wb_report("wb_gauge_area_compare", release))
