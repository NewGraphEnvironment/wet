# air2stream's seasonal form (#331, #342): the form and the rule on simulated stations, before any
# real score. scripts/temp_seasonal.R refuses to score without a committed PASS from this script that
# names the code and the frame.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_seasonal_recover.R
#
# Stations: all of the baseline's holdout frame, each on its own calendar and air, observed on the
# days it really was. Each station's truth is built on its own fitted a1, a2, a3 (the frame's), with
# AR(1) noise (rho 0.8, sd 1 degC), the same noise under every truth. Four truths:
#   none        no seasonal term at any station
#   swing 1.5, swing 3, swing 6
#               a2s_5 at the stations of the group (glacier cover of 1 % or more) with a6 = swing x a3,
#               a swing of that many degC at equilibrium, and a7 = 0.6; no seasonal term outside it
# Both forms are refitted to the simulated days, the regression predicts from the refitted
# thetas, and the rule reads the scores, as the real run does. Checks, each PASS or FAIL:
#   1. The fit returns the truth: each station's own true form, refitted, gives a series within
#      0.25 degC RMSE of the noise-free truth, at the median station of each set, under every truth.
#   2. Under `none` the rule takes the seasonal form on neither set.
#   3. Under `swing 6` it takes it in the group and not outside.
# Checks 2 and 3 run one verdict on truths that differ only in the seasonal term, so the pass is
# shown able to fail. The verdicts at 1.5 and 3 degC are printed and need not pass: they say how
# large a swing the rule can see through parameters predicted from traits.
#
# Writes data/checks/temp_seasonal_recover.txt (removed when this starts; PASS or FAIL at the end)
# and <root>/temp_seasonal/recover_<frame>_<code>.rds. WET_WORKERS processes, 4 by default.

lib_md5 <- tools::md5sum("scripts/temp_seasonal_lib.R")
source("scripts/temp_seasonal_lib.R")
code_pre <- ts_code_begin(lib_md5)
ts_load()
code <- ts_code_loaded(code_pre)
rule_md5 <- held_md5(ts_rule_file, ts_rule_commit)
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
if (file.exists(ts_recover_report)) file.remove(ts_recover_report)

swings <- c(none = 0, "swing 1.5" = 1.5, "swing 3" = 3, "swing 6" = 6)
phase <- tf_a7_start
tol <- 0.25   # degC, check 1
root <- ts_root()
fr <- tb_frame_read(file.path(root, "temp_baseline"))
st <- fr$stations
ids <- st$station_number
set <- stats::setNames(ts_set(st$glacier), ids)
inputs <- fill_load(fill_files(file.path(root, "temp_fill")))
water <- split(inputs$water, factor(inputs$water$station_number, levels = ids))
air <- split(inputs$air, factor(inputs$air$id, levels = ids))
years <- split(fr$truth$year, factor(fr$truth$station_number, levels = ids))
x <- as.matrix(st[tb_traits])
rownames(x) <- ids

# outside the group every truth is the same station, so it is fitted once
jobs <- unlist(lapply(seq_along(ids), function(k) {
  s <- ids[k]
  lapply(if (set[[s]] == "glacier") names(swings) else "none", function(tr) {
    list(k = k, station = s, truth = tr, swing = swings[[tr]], phase = phase, water = water[[s]], air = air[[s]],
         par = unlist(fr$fit[k, c("a1", "a2", "a3")]))
  })
}), recursive = FALSE)
cl <- ts_cluster(code_pre)
stamp(length(jobs), " simulated stations to fit on ", length(cl), " workers")
fits <- parallel::parLapplyLB(cl, jobs, chunk.size = 1, fun = function(j) {
  own <- ts_series(j$water, j$air, j$station)
  stopifnot(isTRUE(all.equal(unname(own$par), unname(j$par), tolerance = 1e-12)))
  z <- own$z
  p <- c(j$par, 0, 0, j$swing * j$par[["a3"]], j$phase, 0)
  clean <- if (j$swing > 0) tf_run("a2s_5", unname(p), z$a, NULL, z$date) else tb_run(z, j$par)
  set.seed(ts_seed * 1000L + j$k)
  e <- stats::rnorm(nrow(z), 0, sqrt(1 - 0.8^2))
  y <- clean + as.numeric(stats::filter(e, 0.8, method = "recursive", init = stats::rnorm(1)))
  y[is.na(z$y)] <- NA
  z$y <- y
  f <- ts_fit(z)
  form <- if (j$swing > 0) "a2s_5" else "a2s_3"
  list(z = z, par = f$par, true = stats::setNames(p, paste0("a", 1:8)), rmse = sqrt(mean((f$s[[form]] - clean)^2)))
})
stamp("fitted")
key <- vapply(jobs, function(j) paste(j$station, j$truth), character(1))
at <- function(tr) match(paste(ids, ifelse(set == "glacier", tr, "none")), key)

sims <- lapply(stats::setNames(names(swings), names(swings)), function(tr) {
  f <- fits[at(tr)]
  par_of <- function(form) {
    m <- do.call(rbind, lapply(f, function(r) r$par[form, ]))
    rownames(m) <- ids
    m
  }
  own <- list(a2s_3 = tb_theta(par_of("a2s_3")), a2s_5 = ts_theta(par_of("a2s_5")))
  runs <- ts_predict(own, x, st$fold, fr$related)$runs
  sc <- ts_score_all(cl, ids, lapply(f, `[[`, "z"), years, runs)
  stamp("scored ", tr)
  stat <- ts_statistic(sc, set, fr$truth)
  true <- ts_theta(do.call(rbind, lapply(f, `[[`, "true")))
  list(stat = stat, verdict = ts_verdict_of(stat), rmse = vapply(f, `[[`, numeric(1), "rmse"),
       theta_err = abs(own$a2s_5 - true))
})
parallel::stopCluster(cl)

fit_median <- vapply(sims, function(o) tapply(o$rmse, factor(set, levels = ts_sets), stats::median), numeric(2))
checks <- c(
  "1. each station's own true form returns it (median RMSE under 0.25 degC, each set and truth)" =
    all(fit_median < tol),
  "2. under 'none' the seasonal form is taken on neither set" = !any(sims$none$verdict$taken),
  "3. under 'swing 6' it is taken in the group and not outside" =
    identical(sims[["swing 6"]]$verdict$taken, c(glacier = TRUE, rest = FALSE)))
pass <- all(checks)

ts_code_same(code)
dir.create(file.path(root, "temp_seasonal"), showWarnings = FALSE)
saveRDS(list(frame = fr$key, code = code, sims = sims, checks = checks),
        file.path(root, "temp_seasonal", sprintf("recover_%s_%s.rds", fr$key, substr(code, 1, 10))))
lines <- c(
  "Recovery of air2stream's seasonal form and its rule on simulated stations (#331, #342)",
  sprintf("rule %s as registered at %s (md5 %s)", ts_rule_file, substr(ts_rule_commit, 1, 8), rule_md5),
  sprintf("frame: %s", fr$key),
  sprintf("code: %s", code),
  tb_inputs_line(inputs$files),
  sprintf(paste("stations %d (%d in the group, %d outside); AR(1) noise rho 0.8, sd 1 degC,",
                "one draw per station (seed %d); a7 %.1f"),
          length(ids), sum(set == "glacier"), sum(set == "rest"), ts_seed, phase),
  "")
for (tr in names(sims)) {
  o <- sims[[tr]]
  g <- o$theta_err[set == "glacier", ]
  lines <- c(
    lines, sprintf("## Truth '%s'; station-years left out: %s", tr,
                   paste(sprintf("%s %d of %d", o$stat$years$set, o$stat$years$left_out, o$stat$years$truth),
                         collapse = ", ")),
    o$verdict$text,
    sprintf(paste("each station's own true form refitted, RMSE to the noise-free truth, degC:",
                  "median %.3f in the group, %.3f outside; largest %.3f"),
            fit_median["glacier", tr], fit_median["rest", tr], max(o$rmse)),
    sprintf("a2s_5 refitted in the group, median absolute error of theta: %s",
            paste(sprintf("%s %.3g", colnames(g), apply(g, 2, stats::median)), collapse = ", ")),
    "")
}
seen <- names(swings)[vapply(sims, function(o) o$verdict$taken[["glacier"]], logical(1))]
lines <- c(lines, sprintf("The rule's power: of the swings simulated, it takes the seasonal form in the group at: %s",
                          if (length(seen)) paste(seen, collapse = ", ") else "none"),
           "", "## Checks", sprintf("%s: %s", names(checks), ifelse(checks, "PASS", "FAIL")),
           sprintf("Recovery: %s", if (pass) "PASS" else "FAIL"))
writeLines(lines, ts_recover_report)
cat(lines, sep = "\n")
