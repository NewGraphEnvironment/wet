# What two published gains on the temperature baseline's holdout rest on (#331, #333, #342).
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_holdout_sensitivity.R
#
# Written after the scores were seen, in review, so nothing here is a test and no rule reads it. It
# bounds what the two reports may be said to show:
#   1. the seasonal form's gain (data/checks/temp_seasonal.txt) with the two stations whose own
#      seasonal fits have the largest swings left out of the regression's training. Every station is
#      still scored. Once with them out of the seasonal form's training alone, once out of both forms'.
#   2. the low-flow share's gain (data/checks/temp_trait_candidates.txt) with the river's own segment
#      at the three gauges whose frame segment is a side channel or a connector
#      (data/checks/temp_baseline_own_line.txt names both).
# Each part first predicts and scores both arms of its published gain again through the functions it
# uses for its own, and stops unless every season's GSDD, predicted and observed, is the cached one
# within 1e-6 degC-days.
#
# Needs both scripts' caches under the code as it stands, the baseline's frame and the temperature
# caches it names, and the live discharge build (its manifest and three groups' monthly parts). Writes
# data/checks/temp_holdout_sensitivity.txt. WET_WORKERS processes, 4 by default.

lib_md5 <- tools::md5sum("scripts/temp_trait_candidates_lib.R")
source("scripts/temp_trait_candidates_lib.R")
pre <- ttc_code_begin(lib_md5)
ttc_load()
code <- ttc_code_loaded(pre)
options(width = 200)
root <- ts_root()
fr <- tb_frame_read(file.path(root, "temp_baseline"))
st <- fr$stations
ids <- st$station_number
x <- as.matrix(st[tb_traits])
rownames(x) <- ids
reported <- function(f, tag) {
  v <- grep(paste0("^", tag, ": "), readLines(file.path("data", "checks", f)), value = TRUE)
  stopifnot(length(v) == 1L)
  sub(paste0("^", tag, ": "), "", v)
}
ts_code <- ts_code_of(ts_code_sums())
stopifnot(identical(reported("temp_seasonal.txt", "code"), ts_code),
          identical(reported("temp_trait_candidates.txt", "code"), code))
r <- readRDS(file.path(root, "temp_seasonal", sprintf("scores_%s_%s.rds", fr$key, substr(ts_code, 1, 10))))
catalog <- wet_catalog()
key <- substr(wet:::wet_md5_text(c(fr$key, code, ttc_release, wet_catalog_digest(catalog))), 1, 10)
cached <- function(w) readRDS(file.path(root, "temp_trait_candidates", sprintf("%s_%s_%s.rds", w, fr$key, key)))
side <- cached("traits")
arms <- cached("scores")

f_in <- fill_files(file.path(root, "temp_fill"))
stopifnot(identical(r$inputs, tb_inputs_line(f_in)), identical(arms$inputs, r$inputs))
inputs <- fill_load(f_in)
cl <- ttc_cluster(pre)
z <- parallel::clusterMap(cl, function(water, air, id) ts_series(water, air, id)$z,
                          split(inputs$water, factor(inputs$water$station_number, levels = ids)),
                          split(inputs$air, factor(inputs$air$id, levels = ids)), ids, .scheduling = "dynamic")
years <- split(fr$truth$year, factor(fr$truth$station_number, levels = ids))
fmt <- function(d, digits = 4) utils::capture.output(print(d, row.names = FALSE, digits = digits))

# ---- 1. the seasonal form without two fits ---------------------------------------------------------------
swing <- sqrt(r$own$a2s_5[, "swing_cos"]^2 + r$own$a2s_5[, "swing_sin"]^2)
o <- order(-swing)
out <- ids[o[1:2]]
# The regression of tb_cv(), trained on the stations of a fold's training set that `keep` holds.
predicted <- function(form, pool, keep) {
  th <- r$own[[form]]
  p <- t(vapply(seq_along(ids), function(i) {
    train <- st$fold != st$fold[i] & keep
    if (pool == "leakfree") train <- train & !fr$related[i, ]
    drop(c(1, x[i, ]) %*% stats::lm.fit(cbind(1, x[train, ]), th[train, ])$coefficients)
  }, numeric(ncol(th))))
  dimnames(p) <- dimnames(th)
  p
}
# Stops unless `new` holds the predicted and observed GSDD of `old` at every station-year of every run.
same_scores <- function(new, old, what) {
  m <- match(paste(new$run, new$station_number, new$year), paste(old$run, old$station_number, old$year))
  if (nrow(new) != nrow(old) || anyNA(m) || anyDuplicated(m) || !identical(is.na(new$gsdd), is.na(old$gsdd[m])) ||
        max(abs(new$gsdd - old$gsdd[m]), na.rm = TRUE) > 1e-6 || max(abs(new$gsdd_obs - old$gsdd_obs[m])) > 1e-6) {
    stop(what, " is not made again", call. = FALSE)
  }
}
all_in <- rep(TRUE, length(ids))
for (f in ts_forms) for (p in ts_pools) {
  stopifnot(max(abs(predicted(f, p, all_in) - r$cv[[f]][[p]]$regression$mean)) < 1e-8)
}
scored <- function(keep) {
  runs <- list()
  for (f in ts_forms) for (p in ts_pools) {
    runs[[paste(f, p, "regression")]] <- list(form = f, theta = predicted(f, p, keep))
  }
  ts_score_all(cl, ids, z, years, runs)
}
published <- r$scores[r$scores$run %in% ts_need, ]
same_scores(scored(all_in), published, "the seasonal form's published score")
sc <- scored(!ids %in% out)
set <- stats::setNames(ts_set(st$glacier), ids)
natural <- stats::setNames(st$regulated == "natural", ids)
gains <- function(sc) {
  b <- ts_statistic(sc, set, fr$truth)
  g <- vapply(ts_pools, function(p) {
    b$by_station[, paste("a2s_3", p, "regression")] - b$by_station[, paste("a2s_5", p, "regression")]
  }, numeric(nrow(b$by_station)))
  n <- natural[rownames(g)]
  k <- list(glacier = b$set == "glacier", rest = b$set == "rest", "glacier, natural" = b$set == "glacier" & n,
            "rest, natural" = b$set == "rest" & n)
  data.frame(set = names(k), stations = vapply(k, sum, integer(1)),
             b.gain = vapply(k, function(i) mean(g[i, 1]), numeric(1)),
             lf.gain = vapply(k, function(i) mean(g[i, 2]), numeric(1)))
}
three <- grepl("^a2s_3", published$run)
tab <- rbind(
  cbind(training = "as published", gains(published)),
  cbind(training = "two out of the seasonal form's",
        gains(rbind(published[three, ], sc[grepl("^a2s_5", sc$run), names(published)]))),
  cbind(training = "two out of both forms'", gains(sc)))
r2 <- function(form, keep) {
  th <- r$own[[form]][keep, "eq0"]
  1 - sum((predicted(form, "blocked", keep)[keep, "eq0"] - th)^2) / sum((th - mean(th))^2)
}
rmse_gap <- do.call(rbind, lapply(ts_sets, function(s) {
  do.call(rbind, lapply(ts_pools, function(p) {
    d <- function(f) published[published$run == paste(f, p, "regression") & set[published$station_number] == s, ]
    a <- d("a2s_5")
    b <- d("a2s_3")
    by <- function(v) mean(tapply(v$rmse, v$station_number, mean))
    data.frame(set = s, pool = p, over_station_years = mean(a$rmse) - mean(b$rmse), over_stations = by(a) - by(b))
  }))
}))

# ---- 2. the low-flow share on the river ------------------------------------------------------------------
river <- c("08KH006" = 702643531, "08MH141" = 701621626, "08NM050" = 707355445)
own_line <- readLines(file.path("data", "checks", "temp_baseline_own_line.txt"))
stopifnot(vapply(names(river), function(s) {
  any(startsWith(trimws(own_line), sprintf("%s %.0f ", s, river[[s]])))
}, logical(1)))
low <- ttc_low_share(wet_segment_monthly(NULL, unname(river), source = "pcic_routed", catalog = catalog,
                                         groups = c("QUES", "LFRA", "OKAN")), unname(river))
# as scripts/temp_trait_candidates.R: the parts themselves are held to the manifest, after the read
parts <- catalog[catalog$dataset == "discharge/fwa/v1/segment_monthly" & catalog$source == "pcic_routed", ]
stopifnot(nrow(parts) > 0, all(wet_catalog_verify(parts)$ok))
share <- side$winter_share
share[match(names(river), ids)] <- low$share
k <- !is.na(side$winter_share)
th <- tb_theta(as.matrix(fr$fit[c("a1", "a2", "a3")]))
rownames(th) <- ids
ctx <- list(ids = ids, z = z, x = x, th = th, fold = st$fold, related = fr$related, cl = cl, years = years)
regression <- function(d) d[grepl(" regression$", d$run), ]
traits <- arms[["winter_share traits"]]
with <- arms[["winter_share with"]]
same_scores(ttc_arm(ctx, k), regression(traits), "the eight traits' published score")
same_scores(ttc_arm(ctx, k, side$winter_share), regression(with), "the low-flow share's published score")
moved <- ttc_arm(ctx, k, share)
parallel::stopCluster(cl)
gain2 <- function(w) colMeans(ttc_compare(regression(traits), w)$gain)
g2 <- rbind(gain2(regression(with)), gain2(moved))

lines <- c(
  "What two gains on the temperature baseline's holdout rest on (#331, #333, #342)",
  "Made after the scores were seen, in review: not a test, and no rule reads it.",
  sprintf("frame: %s; code: seasonal %s, traits %s", fr$key, ts_code, code),
  r$inputs,
  paste("both arms of each published gain predicted and scored again here: the cached GSDD at every station-year,",
        "within 1e-6"),
  "",
  "## The largest seasonal swings among the stations' own fits (degC), with the response rate a3",
  fmt(data.frame(station = ids[o[1:5]], swing = swing[o[1:5]], eq0 = r$own$a2s_5[o[1:5], "eq0"],
                 a3 = stats::plogis(r$own$a2s_5[o[1:5], "rate"]), observed_days = fr$fit$n_obs[o[1:5]],
                 set = unname(set[o[1:5]]), regulated = st$regulated[o[1:5]])),
  sprintf("median swing %.1f degC", stats::median(swing)), "",
  sprintf("## The gain (a2s_3 less a2s_5, degC-days) with %s out of the regression's training; all stations scored",
          paste(out, collapse = " and ")),
  fmt(tab), "",
  sprintf("eq0's variance explained held out, blocked: a2s_3 %.2f, a2s_5 %.2f; without the two stations %.2f and %.2f",
          r2("a2s_3", all_in), r2("a2s_5", all_in), r2("a2s_3", !ids %in% out), r2("a2s_5", !ids %in% out)), "",
  "## Daily RMSE, a2s_5 less a2s_3 (degC), as published: averaged over station-years and over stations",
  fmt(rmse_gap, 2), "",
  "## The low-flow share at three gauges, at the frame's segment and at the river's own",
  fmt(data.frame(station = names(river), river_segment = sprintf("%.0f", river),
                 share_frame = side$winter_share[match(names(river), ids)], share_river = low$share)),
  sprintf("the low-flow share's gain at %d stations, degC-days: %.1f (blocked) and %.1f (leak-free) as published; %s",
          sum(k), g2[1, 1], g2[1, 2],
          sprintf("%.1f and %.1f with the river's segment at the three", g2[2, 1], g2[2, 2])))
ttc_code_same(code)
writeLines(lines, file.path("data", "checks", "temp_holdout_sensitivity.txt"))
cat(lines, sep = "\n")
