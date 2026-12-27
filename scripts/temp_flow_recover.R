# air2stream with discharge (#325): the forms and the rule on simulated stations, before any real
# score. scripts/temp_flow.R refuses to score without a committed PASS from this script that names
# the code it ran.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_flow_recover.R
#
# Stations: tf_recover_n of the stations the real run reads (measured flow and a segment_pick
# value, at least one truth year whose season's flow is at most 10 % from the normal), drawn with
# seed tf_recover_seed. Each is simulated on its own calendar, air and flow, observed on the days
# it really was, with AR(1) noise (rho 0.8, sd 1 degC), under three truths built on its own fitted
# a1, a2, a3:
#   none      a2s_3 as fitted
#   seasonal  a2s_5, a6 = 3 a3 (an equilibrium swing of 3 degC), a7 = 0.6
#   flow      a2s_7 on measured flow, a8 = a3 / 2 and a5 = 4 a8 (high flow pulls the water toward
#             4 degC); a8 scaled down where measured theta would take the multiplier on W[t-1] out
#             of (0, 1)
# Each truth is scored as the real run scores (every form held out year by year, on measured flow
# and on segment_pick flow) and the rule's verdict taken. Checks, each PASS or FAIL:
#   1. The fit returns the truth: each truth's own form, fitted to the whole simulated record,
#      gives a series within 0.25 degC RMSE of the noise-free truth, at the median station.
#   2. Flow is found where it drives the water: under "flow", flow explains.
#   3. And not where it does not: under "none", flow does not explain and the reach model starts
#      from a2s_3.
#   4. Seasonality gets its own credit: under "seasonal", the best form without flow is a2s_5,
#      flow does not explain, and the reach model starts from a2s_5.
# Checks 2 and 3 run one verdict on two truths that differ only in whether flow drives the water,
# so the check that flow is found is shown able to come out no.
#
# Writes data/checks/temp_flow_recover.txt (removed when this starts; PASS or FAIL written at the
# end) and <root>/temp_flow/recover_<key>.rds.

lib_md5 <- tools::md5sum("scripts/temp_flow_lib.R")
source("scripts/temp_flow_lib.R")
code_pre <- tf_code_begin(lib_md5)
devtools::load_all(quiet = TRUE)
source("scripts/temp_baseline_lib.R")
source("scripts/temp_flow_forms.R")
source("scripts/temp_flow_rule.R")
tb_take("scripts/temp_fill_validate.R", "gsdd_year", globalenv())
tf_forms_compile()
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- tf_root()
f_report <- file.path("data", "checks", "temp_flow_recover.txt")
if (file.exists(f_report)) file.remove(f_report)
code <- tf_code_loaded(code_pre)

tf_recover_n <- 30L
tf_recover_seed <- 325L
tf_recover_tol <- 0.25   # degC, check 1
fr <- tb_frame_read(file.path(root, "temp_baseline"))
inp <- tf_inputs_read(fr$key, root)
read_years <- tf_read_years(inp, fr$truth)
cand <- sort(unique(read_years$station_number))
set.seed(tf_recover_seed)
pick <- sort(sample(cand, tf_recover_n))
stamp(length(cand), " stations readable; simulating ", length(pick))

ar1 <- function(n, rho, sd) {
  e <- stats::rnorm(n, 0, sd * sqrt(1 - rho^2))
  as.numeric(stats::filter(e, rho, method = "recursive", init = stats::rnorm(1, 0, sd)))
}
truths <- c("none", "seasonal", "flow")
truth_form <- c(none = "a2s_3", seasonal = "a2s_5", flow = "a2s_7")
sim <- lapply(seq_along(pick), function(k) {
  s <- pick[k]
  z <- inp$series[[s]]
  f <- inp$flow[[s]]
  thetas <- list(measured = tf_theta(f$inputs$measured), segment_pick = tf_theta(f$inputs$segment_pick))
  own <- inp$own[s, ]
  base <- c(own[["a1"]], own[["a2"]], own[["a3"]], 0, 0, 0, tf_a7_start, 0)
  a8 <- min(own[["a3"]] / 2, 0.9 * (1 - own[["a3"]]) / max(thetas$measured))
  par <- list(none = base, seasonal = replace(base, 6, 3 * own[["a3"]]), flow = replace(base, c(5, 8), c(4 * a8, a8)))
  lapply(stats::setNames(truths, truths), function(tr) {
    set.seed(tf_recover_seed * 1000L + k * 10L + match(tr, truths))
    clean <- tf_run(truth_form[[tr]], par[[tr]], z$a, thetas$measured, z$date)
    stopifnot(!is.null(clean))
    y <- clean + ar1(length(clean), 0.8, 1)
    y[is.na(z$y)] <- NA
    list(station_number = s, truth = tr, par = par[[tr]], clean = clean,
         z = data.frame(date = z$date, a = z$a, y = y), thetas = thetas,
         years = read_years$year[read_years$station_number == s])
  })
})
jobs <- unlist(sim, recursive = FALSE)

cl <- parallel::makeCluster(min(8L, parallel::detectCores() - 2L))
parallel::clusterCall(cl, function() {
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/temp_baseline_lib.R")
  source("scripts/temp_flow_lib.R")
  source("scripts/temp_flow_forms.R")
  source("scripts/temp_flow_rule.R")
  tb_take("scripts/temp_fill_validate.R", "gsdd_year", globalenv())
  tf_forms_compile()
  tf_code_sums()
}) |> tf_code_workers(code_pre)
stamp(length(jobs), " simulated stations on ", length(cl), " workers")
res <- parallel::parLapplyLB(cl, jobs, function(j) {
  held <- tf_station_scores(j$z, j$thetas, j$years, gsdd_year)
  fit <- tf_fit_all(j$z$y, j$z$a, j$z$date, j$thetas["measured"])
  form <- c(none = "a2s_3", seasonal = "a2s_5", flow = "a2s_7")[[j$truth]]
  r <- if (form %in% tf_noflow) fit[[form]] else fit$flow$measured[[form]]
  list(held = cbind(station_number = j$station_number, truth = j$truth, held),
       fit_rmse = sqrt(mean((r$s - j$clean)^2)), par = r$par, truth_par = j$par)
})
parallel::stopCluster(cl)
stamp("fitted")

need <- c(paste(tf_noflow, "none"), paste(tf_flow, tf_measured), paste(tf_flow, tf_modelled))
out <- lapply(stats::setNames(truths, truths), function(tr) {
  r <- res[vapply(jobs, function(j) j$truth == tr, logical(1))]
  sc <- do.call(rbind, lapply(r, function(x) x$held))
  st <- tf_statistic(sc[!is.na(sc$form), ], need)
  v <- tf_verdict(st$scores[st$scores$run %in% need, c("form", "input", "gsdd_mae")])
  fit_rmse <- vapply(r, function(x) x$fit_rmse, numeric(1))
  par_err <- do.call(rbind, lapply(r, function(x) {
    i <- tf_form_par[[truth_form[[tr]]]]
    abs(x$par[i] - x$truth_par[i])
  }))
  list(stat = st, verdict = v, fit_rmse = fit_rmse, par_err = par_err)
})

checks <- c(
  "1. each truth's own form returns it (median fitted-series RMSE to the noise-free truth under 0.25 degC)" =
    all(vapply(out, function(o) stats::median(o$fit_rmse) < tf_recover_tol, logical(1))),
  "2. under 'flow', flow explains" = out$flow$verdict$flow_explains,
  "3. under 'none', flow does not explain and the reach model starts from a2s_3" =
    !out$none$verdict$flow_explains && out$none$verdict$start == "a2s_3",
  "4. under 'seasonal', a2s_5 is the best form without flow, flow does not explain, the reach model starts from a2s_5" =
    out$seasonal$verdict$best_noflow == "a2s_5" && !out$seasonal$verdict$flow_explains &&
      out$seasonal$verdict$start == "a2s_5")
pass <- all(checks)

tf_code_same(code)
saveRDS(list(inputs = inp$id, code = code, out = out, checks = checks), file.path(root, "temp_flow",
                                                                                   sprintf("recover_%s.rds", inp$key)))
fmt <- function(x) utils::capture.output(print(x, row.names = FALSE, digits = 4))
lines <- c(
  "Recovery of air2stream's discharge forms and the rule on simulated stations (#325)",
  sprintf("inputs: %s", inp$id),
  sprintf("code: %s", code),
  sprintf("stations %d of %d readable (seed %d); AR(1) noise rho 0.8, sd 1 degC", length(pick), length(cand),
          tf_recover_seed),
  "")
for (tr in truths) {
  o <- out[[tr]]
  s <- o$stat$scores[, c("run", "stations", "gsdd_mae")]
  lines <- c(lines, sprintf("## Truth '%s' (%s); station-years read %d", tr, truth_form[[tr]], length(o$stat$paired)),
             fmt(s), "", o$verdict$text,
             sprintf("fitted %s against the noise-free truth, RMSE degC: median %.3f, max %.3f", truth_form[[tr]],
                     stats::median(o$fit_rmse), max(o$fit_rmse)),
             sprintf("median absolute parameter error: %s",
                     paste(sprintf("%s %.3g", colnames(o$par_err), apply(o$par_err, 2, stats::median)), collapse = ", ")),
             "")
}
lines <- c(lines, "## Checks", sprintf("%s: %s", names(checks), ifelse(checks, "PASS", "FAIL")),
           sprintf("Recovery: %s", if (pass) "PASS" else "FAIL"))
writeLines(lines, f_report)
cat(lines, sep = "\n")
