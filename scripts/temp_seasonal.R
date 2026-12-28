# air2stream's seasonal form where glaciers feed the stream (#331, #342): does it beat the
# three-parameter form at a station with no record, its parameters predicted from catchment traits.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_seasonal.R
#
# The rule, its group, its margin and what is printed beside it are scripts/temp_seasonal_rule.R,
# registered at the commit scripts/temp_seasonal_lib.R names; this script refuses another version.
# It refuses to score unless data/checks/temp_seasonal_recover.txt (scripts/temp_seasonal_recover.R)
# is HEAD's copy, passed, and names the code and the frame.
#
# Parity, before any verdict: each station's own three-parameter fit is the frame's, and the
# three-parameter regression's predicted GSDD is the stored baseline's
# (<root>/temp_baseline/scores_<frame>.rds, the run data/checks/temp_baseline.txt reports) at every
# station-year in both pools, within 1e-10.
#
# Writes data/checks/temp_seasonal.txt, byte-identical on a rerun from its cache,
# <root>/temp_seasonal/scores_<frame>_<code>.rds. WET_WORKERS processes, 4 by default.

lib_md5 <- tools::md5sum("scripts/temp_seasonal_lib.R")
source("scripts/temp_seasonal_lib.R")
code_pre <- ts_code_begin(lib_md5)
ts_load()
code <- ts_code_loaded(code_pre)
rule_md5 <- held_md5(ts_rule_file, ts_rule_commit)
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- ts_root()
fr <- tb_frame_read(file.path(root, "temp_baseline"))
ts_recovery_first(fr$key, code)

st <- fr$stations
ids <- st$station_number
set <- stats::setNames(ts_set(st$glacier), ids)
x <- as.matrix(st[tb_traits])
rownames(x) <- ids
f_in <- fill_files(file.path(root, "temp_fill"))
in_line <- tb_inputs_line(f_in)

# ---- both forms fitted, predicted and scored ----------------------------------------------------------
f_scores <- file.path(root, "temp_seasonal", sprintf("scores_%s_%s.rds", fr$key, substr(code, 1, 10)))
if (file.exists(f_scores)) {
  r <- readRDS(f_scores)
  if (!identical(r[c("frame", "code", "inputs")], list(frame = fr$key, code = code, inputs = in_line))) {
    stop(f_scores, " holds another run", call. = FALSE)
  }
  stamp("scores from ", f_scores)
} else {
  inputs <- fill_load(f_in)
  water <- split(inputs$water, factor(inputs$water$station_number, levels = ids))
  air <- split(inputs$air, factor(inputs$air$id, levels = ids))
  years <- split(fr$truth$year, factor(fr$truth$station_number, levels = ids))
  cl <- ts_cluster(code_pre)
  stamp("fitting ", length(ids), " stations on ", length(cl), " workers")
  fits <- parallel::clusterMap(cl, function(water, air, station) {
    own <- ts_series(water, air, station)
    f <- ts_fit(own$z)
    o <- !is.na(own$z$y)
    list(z = own$z, open = own$par, par = f$par,
         rmse = vapply(f$s, function(s) sqrt(mean((s[o] - own$z$y[o])^2)), numeric(1)))
  }, water, air, ids, .scheduling = "dynamic")
  par_of <- function(form) {
    m <- do.call(rbind, lapply(fits, function(f) f$par[form, ]))
    rownames(m) <- ids
    m
  }
  own <- list(a2s_3 = tb_theta(par_of("a2s_3")), a2s_5 = ts_theta(par_of("a2s_5")))
  pred <- ts_predict(own, x, st$fold, fr$related, tb_methods)
  runs <- c(list("a2s_3 own" = list(form = "a2s_3", theta = own$a2s_3),
                 "a2s_5 own" = list(form = "a2s_5", theta = own$a2s_5)), pred$runs)
  stamp("scoring ", length(runs), " runs a station")
  sc <- ts_score_all(cl, ids, lapply(fits, `[[`, "z"), years, runs)
  parallel::stopCluster(cl)
  r <- list(frame = fr$key, code = code, inputs = in_line, scores = sc, own = own, cv = pred$cv,
            open = do.call(rbind, lapply(fits, `[[`, "open")), rmse = do.call(rbind, lapply(fits, `[[`, "rmse")))
  ts_code_same(code)
  dir.create(dirname(f_scores), showWarnings = FALSE)
  saveRDS(r, paste0(f_scores, ".part"))
  if (!file.rename(paste0(f_scores, ".part"), f_scores)) stop("could not move the scores into place")
}
sc <- r$scores

# ---- parity with the stored baseline -------------------------------------------------------------------
stopifnot(isTRUE(all.equal(unname(r$open), unname(as.matrix(fr$fit[c("a1", "a2", "a3")])), tolerance = 1e-12)),
          isTRUE(all.equal(unname(r$own$a2s_3), unname(tb_theta(as.matrix(fr$fit[c("a1", "a2", "a3")]))),
                           tolerance = 1e-12)))
base <- readRDS(file.path(root, "temp_baseline", sprintf("scores_%s.rds", fr$key)))
base_report <- readLines(file.path("data", "checks", "temp_baseline.txt"))
stopifnot(identical(base$frame, fr$key), sprintf("frame: %s", base$frame) %in% base_report,
          sprintf("code: %s", base$code) %in% base_report)
parity <- vapply(c("own", paste(ts_pools, "regression")), function(w) {
  a <- sc[sc$run == paste("a2s_3", w), ]
  b <- base$scores[base$scores$run == if (w == "own") "benchmark" else w, ]
  b <- b[match(paste(a$station_number, a$year), paste(b$station_number, b$year)), ]
  stopifnot(nrow(a) == nrow(fr$truth), !anyNA(b$station_number), identical(is.na(a$gsdd), is.na(b$gsdd)),
            max(abs(a$gsdd_obs - b$gsdd_obs)) <= 1e-10)
  max(abs(a$gsdd - b$gsdd), na.rm = TRUE)
}, numeric(1))
if (any(parity > 1e-10)) {
  stop("the three-parameter arm is not the stored baseline: ", paste(names(parity), signif(parity, 3), collapse = ", "),
       call. = FALSE)
}

# ---- the rule --------------------------------------------------------------------------------------------
stat <- ts_statistic(sc, set, fr$truth)
verdict <- ts_verdict_of(stat)
by <- stat$by_station
gain_of <- function(rows) {
  g <- vapply(ts_pools, function(p) {
    by[rows, paste("a2s_3", p, "regression")] - by[rows, paste("a2s_5", p, "regression")]
  }, numeric(sum(rows)))
  ci <- ts_boot(g)
  data.frame(stations = nrow(g), b.gain = mean(g[, "blocked"]), b.lo = ci["blocked", 1], b.hi = ci["blocked", 2],
             lf.gain = mean(g[, "leakfree"]), lf.lo = ci["leakfree", 1], lf.hi = ci["leakfree", 2])
}
info <- st[match(rownames(by), ids), ]
natural <- info$regulated == "natural"
groups <- list(glacier = stat$set == "glacier", rest = stat$set == "rest", "all stations" = rep(TRUE, nrow(by)),
               "glacier, natural" = stat$set == "glacier" & natural, "rest, natural" = stat$set == "rest" & natural)
gains <- cbind(set = names(groups), do.call(rbind, lapply(groups, gain_of)))

# ---- printed beside ----------------------------------------------------------------------------------------
d <- stat$data
d$set <- stat$set[d$station_number]
run_table <- function(rows) {
  runs <- colnames(by)
  k <- d$station_number %in% rownames(by)[rows]
  data.frame(run = runs, stations = colSums(!is.na(by[rows, , drop = FALSE])),
             gsdd_mae = colMeans(by[rows, , drop = FALSE], na.rm = TRUE),
             gsdd_bias = tapply(d$err[k], factor(d$run[k], runs), mean, na.rm = TRUE),
             rmse = tapply(d$rmse[k], factor(d$run[k], runs), mean),
             bias = tapply(d$bias[k], factor(d$run[k], runs), mean))
}
theta_tab <- do.call(rbind, lapply(ts_forms, function(f) {
  do.call(rbind, lapply(ts_pools, function(p) {
    th <- r$own[[f]]
    m <- r$cv[[f]][[p]]$regression$mean
    data.frame(form = f, pool = p, theta = colnames(th), sd = apply(th, 2, stats::sd),
               rmse = sqrt(colMeans((m - th)^2)),
               r2 = 1 - colSums((m - th)^2) / colSums(sweep(th, 2, colMeans(th))^2))
  }))
}))
swing <- sqrt(r$own$a2s_5[, "swing_cos"]^2 + r$own$a2s_5[, "swing_sin"]^2)
short_runs <- c("a2s_3 own", "a2s_5 own", ts_need)
breakdown <- function(class) {
  out <- do.call(rbind, lapply(sort(unique(class)), function(g) {
    data.frame(class = g, stations = sum(class == g),
               t(colMeans(by[class == g, short_runs, drop = FALSE], na.rm = TRUE)), check.names = FALSE)
  }))
  names(out) <- sub(" regression$", "", sub("blocked", "b", sub("leakfree", "lf", names(out))))
  out
}
cut3 <- function(v) {
  as.character(cut(v, c(-Inf, 0.01, 0.05, Inf), labels = c("under 1 %", "1 to 5 %", "over 5 %"), right = FALSE))
}
bd <- list(
  "glacier cover of the upstream area" = breakdown(ifelse(info$glacier > 0, cut3(info$glacier), "none")),
  "WSC sub-drainage" = breakdown(substr(info$station_number, 1, 3)),
  "lake outlet (a lake of 100 ha or more within 3 km upstream, draining most of the basin)" =
    breakdown(ifelse(info$lake %in% TRUE, "lake outlet", "not a lake outlet")),
  "lake and reservoir cover of the upstream area" = breakdown(cut3(info$lake_cover)),
  "HYDAT regulation flag" = breakdown(info$regulated))

# ---- report ----------------------------------------------------------------------------------------------------
power <- grep("^The rule's power: ", readLines(ts_recover_report), value = TRUE)
stopifnot(length(power) == 1L)
fmt <- function(x, digits = 4) utils::capture.output(print(x, row.names = FALSE, digits = digits))
short <- data.frame(run = names(stat$short), short = as.integer(stat$short))
short_lines <- if (any(short$short > 0)) fmt(short[short$short > 0, ]) else "none"
lines <- c(
  "air2stream's seasonal form at stations with no record, parameters predicted from catchment traits (#331, #342)",
  sprintf("rule %s as registered at %s (md5 %s)", ts_rule_file, substr(ts_rule_commit, 1, 8), rule_md5),
  sprintf("frame: %s", fr$key),
  sprintf("code: %s", code),
  sprintf("gsdd %s", utils::packageVersion("gsdd")),
  in_line,
  sprintf("stations %d; truth station-years %d; read by the rule %d", length(ids), nrow(fr$truth), length(stat$paired)),
  fmt(stat$years),
  paste("parity: the three-parameter arm (own fits, blocked and leak-free regression) is the stored baseline's",
        "GSDD at every station-year, within 1e-10"),
  "",
  "## The rule's outcome", verdict$text, power, "",
  paste("## The gain (a2s_3 less a2s_5, degC-days) with a 90 % interval over resampled stations;",
        "the rule reads the first row's gains alone"),
  fmt(gains), "",
  unlist(lapply(c("glacier", "rest", "all stations"), function(g) {
    c(sprintf("## Scores by run: %s (GSDD in degC-days, daily RMSE and bias in degC)", g),
      fmt(run_table(groups[[g]])), "")
  })),
  "GSDD years a run lacks among those read, by run:", short_lines,
  "",
  "## Each station's own fit: the seasonal swing at equilibrium (degC) and the fitted daily RMSE (degC), medians",
  fmt(data.frame(set = ts_sets,
                 swing = vapply(ts_sets, function(s) stats::median(swing[set == s]), numeric(1)),
                 rmse_a2s_3 = vapply(ts_sets, function(s) stats::median(r$rmse[set == s, "a2s_3"]), numeric(1)),
                 rmse_a2s_5 = vapply(ts_sets, function(s) stats::median(r$rmse[set == s, "a2s_5"]), numeric(1)))),
  "",
  "## Held-out theta against the stations' own, regression: spread, error, share of variance explained",
  fmt(theta_tab, 3), "",
  unlist(lapply(names(bd), function(k) {
    c(sprintf("## GSDD mean absolute error by station, by %s (degC-days)", k), fmt(bd[[k]]), "")
  })))
ts_code_same(code)
writeLines(lines, file.path("data", "checks", "temp_seasonal.txt"))
cat(lines, sep = "\n")
