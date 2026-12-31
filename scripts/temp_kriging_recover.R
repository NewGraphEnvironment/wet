# Recovery of the kriging of air2stream's parameters on the stream network (#223, #239): the candidate
# on stations simulated from known values, before any real score. scripts/temp_kriging.R refuses to
# score without a committed PASS from this script that names the code, the frame, the network and
# the rule. The rule, the truths and the three PASS lines are in scripts/temp_kriging_rule.R.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_kriging_recover.R
#
# On the baseline's frame (its real traits, folds and related stations) and the network
# data/checks/temp_kriging_network.txt names. The scale comes from the stations' own fits, which the
# frame carries; nothing here predicts a real station's theta. First, on one simulated set, the
# kriging with no network part must be the baseline's regression in both pools, and no leak-free fit may
# depend on a theta outside its training set. Then, for each truth:
#   bias    mean error of the held-out prediction
#   rmse    beside `floor`, the network part and the noise together, and `null`, theta's spread
#   cover   how often the 90 % interval holds the simulated theta
#   leak_z  at the stations with a related station in another fold: squared error less the same with
#           the held-out station's network part replaced by an independent draw, in Monte Carlo
#           standard errors. Below 0, the prediction used the station's neighbours. Under truths B and
#           C it is read by no line: B's leak-free pool keeps sister tributaries, which B ties.
#   expected  under truth A, that leak as the fit's own weights give it, without the noise between sets,
#           as a share of the floor's variance; the weights must first give SSN2's own predictions
# Then the end-to-end sets, under truth B: daily water simulated at every station, refitted, predicted
# and scored on GSDD as the real run scores it, beside the baseline's candidates.
#
# Writes data/checks/temp_kriging_recover.txt (removed when this starts; PASS or FAIL at the end). Each
# set is kept under <root>/temp_kriging/recover_<key>/, so a stopped run goes on from there and a
# rerun writes the same report. WET_WORKERS processes, 4 by default.
#
# WET_KRIGING_PILOT=<n> runs <n> sets a truth under seed 2390 instead, before the rule is registered,
# prints what the PASS lines read, with the simulated z of lines 1 and 3 as it would be at 50, 100, 200 and
# 400 sets (in the pools known to leak that z is read by no line), and writes no report.

lib_md5 <- tools::md5sum("scripts/temp_kriging_lib.R")
source("scripts/temp_kriging_lib.R")
code_pre <- tkg_code_begin(lib_md5)
tkg_load()
code <- tkg_code_loaded(code_pre)
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
pilot <- suppressWarnings(as.integer(Sys.getenv("WET_KRIGING_PILOT", "0")))
if (is.na(pilot) || pilot < 0L) stop("WET_KRIGING_PILOT must be a number of sets", call. = FALSE)
seed <- if (pilot) 2390L else tkg_seed
n_sets <- if (pilot) stats::setNames(rep(pilot, length(tkg_truths)), tkg_truths) else tkg_n_sets[tkg_truths]
n_e2e <- if (pilot) 0L else tkg_n_e2e
if (!pilot) {
  rule_md5 <- tkg_rule_held()
  if (file.exists(tkg_recover_report)) file.remove(tkg_recover_report)
}

root <- tkg_root()
fr <- tb_frame_read(file.path(root, "temp_baseline"))
net <- tkg_network_read(root)
st <- fr$stations
ids <- st$station_number
stopifnot(identical(net$recipe$frame, fr$key), identical(net$stations$station_number, ids))
x <- as.matrix(st[tb_traits])
rownames(x) <- ids
fold <- st$fold
related <- fr$related
area <- st$area_km2
up <- tb_upstream(st)
stopifnot(identical(up | t(up), related))
leaky <- which(vapply(seq_along(ids), function(i) any(related[i, ] & fold != fold[i]), logical(1)))
nearest <- apply(replace(net$total, cbind(seq_along(ids), seq_along(ids)), NA), 1, function(d) {
  if (all(is.na(d))) NA_real_ else min(d, na.rm = TRUE)
})
if (!isTRUE(abs(stats::median(nearest, na.rm = TRUE) - tkg_nearest_m) < 1)) {
  stop("truth B's distance is not this network's median nearest-station distance, ",
       round(stats::median(nearest, na.rm = TRUE)), " m", call. = FALSE)
}
known <- tkg_known(x, tb_theta(fr$fit[c("a1", "a2", "a3")]), tkg_share, tkg_seed)
factor_b <- tkg_factor(net$total, tkg_range_b())
wt_a <- tb_net_weights(up, area)
known_a <- list(dist = net$total, cov = lapply(stats::setNames(tkg_theta, tkg_theta), function(k) {
  known$sd_net[[k]]^2 * tcrossprod(wt_a)
}))
related_of <- list(blocked = NULL, leakfree = related, "removes upstream only" = up, "removes downstream only" = t(up))
own <- fr$fit[c("rho", "rmse_open")]

f_in <- in_line <- NULL
if (n_e2e) {
  f_in <- fill_files(file.path(root, "temp_fill"))
  in_line <- tb_inputs_line(f_in)   # the two caches' md5s, so sets made from other ones are not reused
}
key <- substr(wet:::wet_md5_text(c(code, fr$key, net$key, seed, in_line)), 1, 10)
dir_sets <- file.path(root, "temp_kriging", paste0("recover_", key))
dir.create(dir_sets, recursive = TRUE, showWarnings = FALSE)
keep <- function(value, name) {
  tmp <- file.path(dir_sets, sprintf(".%s_%d", name, Sys.getpid()))
  saveRDS(value, tmp)
  stopifnot(file.rename(tmp, file.path(dir_sets, paste0(name, ".rds"))))
}
set_name <- function(truth, k) sprintf("%s_%04d", truth, k)

# ---- one job --------------------------------------------------------------------------------------------
# With no network part the kriging is the baseline's regression: the largest difference, in units of
# theta's spread, over both pools of one simulated set
one_parity <- function(theta) {
  set.seed(seed)
  th <- tkg_simulate("A", x, up, area, known, factor_b)$theta[, theta, drop = FALSE]
  p <- tkg_krige(ssn, net$total, network = FALSE)
  b <- tkg_cv(p, x, th, fold, related, "blocked")
  f <- tkg_cv(p, x, th, fold, related, "leakfree", blocked = b)
  want <- lapply(c("blocked", "leakfree"), function(k) tb_cv(x, th, fold, related, k, "regression")$regression$mean)
  max(abs(b$mean - want[[1]]), abs(f$mean - want[[2]])) / known$sd_tot[[theta]]
}
# How many leak-free refits, one at each station with a related station in another fold, move when theta
# outside their training set is changed (tkg_blind()), on the same simulated set
one_blind <- function(theta) {
  set.seed(seed)
  th <- tkg_simulate("A", x, up, area, known, factor_b)$theta[, theta, drop = FALSE]
  krige <- tkg_krige(ssn, net$total, fallback = TRUE)
  sum(!vapply(leaky, function(i) tkg_blind(krige, x, th, unname(fold != fold[i] & !related[i, ]), i), logical(1)))
}
# One simulated set of a truth, kept on disk
one_set <- function(job) {
  set.seed(seed * 100000L + 10000L * match(job$truth, tkg_truths) + job$k)
  sim <- tkg_simulate(job$truth, x, up, area, known, factor_b)
  t0 <- Sys.time()
  r <- tkg_set(sim, x, fold, related_of[tkg_pools_of[[job$truth]]], leaky, tkg_krige(ssn, net$total, fallback = TRUE),
               if (job$truth == "A") known_a)
  r$secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  keep(r, set_name(job$truth, job$k))
  NULL
}
# One end-to-end set, kept on disk: the baseline's recovery's way (its part 2), with the kriging beside
one_e2e <- function(k) {
  set.seed(seed * 100000L + 90000L + k)
  sim <- tkg_simulate("B", x, up, area, known, factor_b)
  par <- tb_theta_inv(sim$theta)
  sigma <- own$rmse_open * sqrt(1 - own$rho^2)
  rec <- lapply(seq_along(ids), function(i) {
    z <- series[[i]]
    s0 <- tb_run(z, par[i, ])
    u <- as.numeric(stats::arima.sim(list(ar = own$rho[i]), length(s0), sd = sigma[i]))
    z$y <- ifelse(is.na(z$y), NA_real_, pmax(s0 + u, 0))
    list(z = z, fit = wet:::wet_a2s_fit(z$y, z$a)$par)
  })
  fitted <- tb_theta(do.call(rbind, lapply(rec, `[[`, "fit")))
  rownames(fitted) <- ids
  runs <- list(simulated = sim$theta, own_fit = fitted)
  krige <- tkg_krige(ssn, net$total, fallback = TRUE)
  b <- tkg_cv(krige, x, fitted, fold, related, "blocked")
  f <- tkg_cv(krige, x, fitted, fold, related, "leakfree", blocked = b)
  for (p in tb_pools) {
    cv <- tb_cv(x, fitted, fold, related, p)
    for (m in tb_methods) runs[[paste(p, m)]] <- cv[[m]]$mean
    runs[[paste(p, "kriging")]] <- (if (p == "blocked") b else f)$mean
  }
  sc <- do.call(rbind, lapply(seq_along(ids), function(i) {
    z <- rec[[i]]$z
    obs <- tb_gsdd_observed(z, years[[i]], gsdd_year)
    do.call(rbind, lapply(names(runs), function(w) {
      s <- tb_run(z, tb_theta_inv(runs[[w]][i, , drop = FALSE])[1, ])
      cbind(station_number = ids[i], run = w, tb_score(z, s, years[[i]], gsdd_year), gsdd_obs = obs)
    }))
  }))
  keep(list(scores = sc, fits = rbind(b$fits, f$fits)), sprintf("e2e_%04d", k))
  NULL
}

# ---- the run ----------------------------------------------------------------------------------------------
series <- years <- NULL
if (n_e2e) {
  inputs <- fill_load(f_in)
  water <- inputs$water[inputs$water$station_number %in% ids, ]
  air <- inputs$air[inputs$air$id %in% ids, ]
  series <- wet:::wet_fill_prepare(water, air, stats::setNames(substr(ids, 1, 3), ids), NULL, NULL, 365, 0.1^2)$series[ids]
  stopifnot(!vapply(series, is.null, logical(1)))
  years <- split(fr$truth$year, factor(fr$truth$station_number, levels = ids))
}
jobs <- unlist(lapply(tkg_truths, function(t) lapply(seq_len(n_sets[[t]]), function(k) list(truth = t, k = k))),
               recursive = FALSE)
done <- function(name) file.exists(file.path(dir_sets, paste0(name, ".rds")))
todo <- jobs[!vapply(jobs, function(j) done(set_name(j$truth, j$k)), logical(1))]
todo_e2e <- Filter(function(k) !done(sprintf("e2e_%04d", k)), seq_len(n_e2e))
if (length(todo) || length(todo_e2e) || !done("parity")) {
  cl <- parallel::makeCluster(tkg_workers())
  parallel::clusterExport(cl, c("x", "up", "area", "fold", "related", "related_of", "leaky", "known", "known_a", "factor_b", "net",
                                "seed", "dir_sets", "keep", "set_name", "ids", "own", "series", "years"))
  # every worker loads the same code, and says which
  sums <- parallel::clusterEvalQ(cl, {
    Sys.setenv(OMP_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1")
    suppressMessages(devtools::load_all(quiet = TRUE))
    source("scripts/temp_kriging_lib.R")
    tkg_load()
    ssn <- tkg_ssn(net)
    tkg_code_sums()
  })
  if (!all(vapply(sums, identical, logical(1), code_pre))) {
    parallel::stopCluster(cl)
    stop("a worker loaded code other than this run hashed: run it again", call. = FALSE)
  }
  tkg_code_same(code)   # all a job runs has been read by now, so no set is kept under another code's key
  if (!done("parity")) {
    off <- unlist(parallel::clusterApplyLB(cl, tkg_theta, one_parity))
    if (!all(off < 1e-8)) {
      parallel::stopCluster(cl)
      stop("with no network part the kriging is not the baseline's regression: ", max(off), call. = FALSE)
    }
    moved <- unlist(parallel::clusterApplyLB(cl, tkg_theta, one_blind))
    if (any(moved > 0)) {
      parallel::stopCluster(cl)
      stop("a leak-free fit depends on theta outside its training set: ", paste(tkg_theta, moved, collapse = ", "), call. = FALSE)
    }
    keep(max(off), "parity")
  }
  stamp("parity held; ", length(todo), " sets and ", length(todo_e2e), " end-to-end sets to run on ", length(cl), " workers")
  invisible(parallel::clusterApplyLB(cl, todo_e2e, one_e2e))
  invisible(parallel::clusterApplyLB(cl, todo, one_set))
  parallel::stopCluster(cl)
}
stamp("sets done")

# ---- what the sets hold --------------------------------------------------------------------------------------
sets <- lapply(jobs, function(j) readRDS(file.path(dir_sets, paste0(set_name(j$truth, j$k), ".rds"))))
truth_of <- vapply(jobs, `[[`, character(1), "truth")
rows <- do.call(rbind, lapply(seq_along(sets), function(i) cbind(truth = truth_of[i], k = jobs[[i]]$k, sets[[i]]$rows)))
fits <- do.call(rbind, lapply(seq_along(sets), function(i) cbind(truth = truth_of[i], sets[[i]]$fits)))
cell <- paste(rows$truth, rows$pool, rows$candidate, rows$theta)
at <- !duplicated(cell)
per <- function(v, f) as.numeric(tapply(v, factor(cell, levels = cell[at]), f))
tab <- cbind(rows[at, c("truth", "pool", "candidate", "theta")], bias = per(rows$err, mean),
             rmse = sqrt(per(rows$sq, mean)), floor = sqrt(known$sd_net^2 + known$sd_noise^2)[rows$theta[at]],
             null = known$sd_tot[rows$theta[at]], cover = per(rows$cover, mean), leak_z = per(rows$leak, tkg_z))
of_floor <- function(v) v / tab$floor^2
tab$expected <- of_floor(per(rows$expected, mean))
tab$expected_z <- per(rows$expected, tkg_z)
tab$expected_max <- of_floor(per(rows$expected_max, max))
rownames(tab) <- NULL
# the kriging's squared error less the regression's, set by set
gain_of <- function(truth, pool) {
  do.call(rbind, lapply(tkg_theta, function(t) {
    of <- function(m) rows$sq[rows$truth == truth & rows$pool == pool & rows$candidate == m & rows$theta == t]
    d <- of("kriging") - of("regression")
    data.frame(truth = truth, pool = pool, theta = t, difference = mean(d), share_of_floor = mean(d) / (known$sd_net[[t]]^2 +
      known$sd_noise[[t]]^2), z = tkg_z(d))
  }))
}
leak <- tab[tab$truth == "A" & tab$candidate == "kriging", c("pool", "theta", "leak_z", "expected", "expected_z", "expected_max")]
names(leak)[3] <- "z"
gain <- gain_of("B", "blocked")
e2e <- lapply(seq_len(n_e2e), function(k) readRDS(file.path(dir_sets, sprintf("e2e_%04d.rds", k))))
e2e_failed <- unlist(lapply(e2e, function(s) s$fits$failed))
failed <- c(vapply(tkg_truths, function(t) mean(fits$failed[fits$truth == t]), numeric(1)),
            "end to end" = if (pilot) 0 else mean(e2e_failed))
verdict <- tkg_recover_verdict(leak, gain, failed)

if (pilot) {
  at_n <- function(d) {
    cbind(d, t(vapply(d$z, function(z) stats::setNames(z * sqrt(c(50, 100, 200, 400) / pilot),
                                                       paste0("n", c(50, 100, 200, 400))), numeric(4))))
  }
  print(at_n(leak), digits = 3)
  print(at_n(gain), digits = 3)
  print(tab, digits = 3)
  secs <- vapply(sets, `[[`, numeric(1), "secs")
  print(data.frame(truth = tkg_truths, seconds_a_set = as.numeric(tapply(secs, truth_of, mean)), failed = failed[tkg_truths],
                   boundary = as.numeric(tapply(fits$boundary, fits$truth, mean)),
                   own_start_short = as.numeric(tapply(fits$short > tkg_short_min, fits$truth, mean))), digits = 3)
  quit(status = 0)
}

# ---- report ----------------------------------------------------------------------------------------------------
fit_tab <- do.call(rbind, lapply(split(fits, paste(fits$truth, match(fits$pool, tkg_pools_of$A), fits$theta)), function(d) {
  q <- function(v) paste(formatC(stats::quantile(v, c(0.25, 0.5, 0.75)), format = "g", digits = 3), collapse = " / ")
  ok <- !d$failed
  data.frame(truth = d$truth[1], pool = d$pool[1], theta = d$theta[1], fits = nrow(d), own_start_short = sum(d$short[ok] > tkg_short_min),
             failed = sum(d$failed), boundary = sum(d$boundary), range_km = q(d$range[ok] / 1000),
             network_share = q((d$sill / (d$sill + d$nugget))[ok]))
}))
rownames(fit_tab) <- NULL
run_names <- unique(e2e[[1]]$scores$run)
e2e_mae <- vapply(e2e, function(s) tb_statistic(s$scores, run_names)$statistic[run_names], numeric(length(run_names)))
e2e_left <- vapply(e2e, function(s) tb_statistic(s$scores, run_names)$left_out, numeric(1))
e2e_tab <- data.frame(run = run_names, gsdd_mae = rowMeans(e2e_mae),
                      range = apply(e2e_mae, 1, function(v) paste(formatC(range(v), format = "f", digits = 1), collapse = " to ")))
fmt <- function(d, digits = 3) utils::capture.output(print(d, row.names = FALSE, digits = digits))
truth_text <- c(A = "the baseline's network part, shared by flow-connected stations only",
                B = "a tail-down exponential part along the stream", C = "no network part, its share given to the noise")
lines <- c(
  "Recovery of the kriging of air2stream's parameters on the stream network, on simulated stations (#223, #239)",
  sprintf("rule %s as registered at %s", tkg_rule_file, substr(tkg_rule_commit, 1, 8)),
  sprintf("rule: %s", rule_md5),
  sprintf("frame: %s", fr$key),
  sprintf("code: %s", code),
  sprintf("network: %s", net$key),
  in_line,
  sprintf("stations %d, %d of them with a related station in another fold; seed %d; sets: %s; %d end-to-end",
          length(ids), length(leaky), seed, paste(names(n_sets), n_sets, collapse = ", "), n_e2e),
  sprintf("theta's variance: %s", paste(sprintf("%s %.0f %%", names(tkg_share), 100 * tkg_share), collapse = ", ")),
  sprintf("truth %s: %s", names(truth_text), truth_text),
  sprintf("truth B's range %.1f km: a correlation of 0.5 at the median nearest-station stream distance, %.1f km",
          tkg_range_b() / 1000, tkg_nearest_m / 1000),
  sprintf("with no network part the kriging is the baseline's regression in both pools: within 1e-8 of theta's spread"),
  sprintf("on one simulated set, each of the %d leak-free refits a theta is identical when every theta outside its training set is changed",
          length(leaky)),
  "",
  "## The known values: mean and spread of theta at the stations' own fits",
  fmt(data.frame(theta = tkg_theta, b0 = known$b0, sd = known$sd_tot, sd_network = known$sd_net, sd_noise = known$sd_noise)),
  "",
  "## Held-out theta",
  "bias and rmse in theta's units; floor is the network part and the noise together, null theta's spread; cover is of the",
  "90 % interval; leak_z is at the stations with a related station in another fold (below 0: neighbours used)",
  fmt(tab[setdiff(names(tab), c("expected", "expected_z", "expected_max"))]), "",
  "## The kriging's leak under truth A, simulated and expected",
  "z: the simulated leak in Monte Carlo standard errors. expected: its mean given each fit's own weights and the known",
  "covariance of the network part, over the variance of the network part and the noise together; expected_z: that mean over",
  "its standard error across the sets; expected_max: the largest at one station in one set, sign aside. The weights gave",
  "SSN2's prediction at each of these stations within 1e-6 of theta's spread. Where no weight falls on a station that shares",
  "the held-out one's network part the expected leak is 0 and has no expected_z",
  fmt(leak), "",
  "## The kriging's squared error less the regression's (below 0: the kriging is better)",
  "share_of_floor is the difference over the variance of the network part and the noise together",
  fmt(rbind(gain, gain_of("B", "leakfree"), gain_of("C", "blocked"))), "",
  "## The covariances fitted: quartiles over the fits that did not fail",
  sprintf("own_start_short: fits where the best of the four starts has a log-likelihood over SSN2's own by more than %g", tkg_short_min),
  sprintf("known: network share %.2f under A and B, 0 under C; range %.1f km under B", tkg_share[["network"]] /
            (tkg_share[["network"]] + tkg_share[["noise"]]), tkg_range_b() / 1000),
  fmt(fit_tab), "",
  "## End to end under truth B: GSDD mean absolute error by station, degC-days, mean and range over the sets",
  "simulated: the run on the simulated parameters; own_fit: the benchmark",
  fmt(e2e_tab),
  sprintf("station-years left out of a set, where a run or the simulated record has no GSDD: %s", paste(e2e_left, collapse = ", ")),
  sprintf("the kriging's fits in these sets: %d, failed %d", length(e2e_failed), sum(e2e_failed)), "",
  "## Checks", verdict$text)
tkg_code_same(code)
writeLines(lines, tkg_recover_report)
cat(lines, sep = "\n")
