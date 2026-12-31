# Kriging of air2stream's parameters on the stream network (#223, #239): the real scores, beside the
# whole-station temperature baseline (#213).
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_kriging.R
#
# Each station of the baseline's frame is held out and its three parameters predicted from the
# others, by least squares on the baseline's eight traits with a tail-down exponential covariance
# along the stream network (SSN2; the model is fixed in scripts/temp_kriging_rule.R), in the
# baseline's two pools. Each prediction is run on the station's own air and scored on GSDD as the
# baseline's are. By the baseline's rule 4 the kriging is reported beside the baseline and never
# becomes it. Refused unless data/checks/temp_kriging_recover.txt is committed, says PASS and names
# this code, frame, network and rule. Before any verdict it stops unless
#   - the stored baseline is the run data/checks/temp_baseline.txt reports, and prints as it does;
#   - the regression run again through this script's scoring gives the stored GSDD at every
#     station-year, in both pools;
#   - the kriging with no network part gives the stored regression's held-out parameters.
#
# Writes data/checks/temp_kriging.txt and <root>/temp_kriging/scores_<frame>_<code>.rds, which a rerun
# reads. WET_WORKERS processes, 4 by default.

lib_md5 <- tools::md5sum("scripts/temp_kriging_lib.R")
source("scripts/temp_kriging_lib.R")
code_pre <- tkg_code_begin(lib_md5)
tkg_load()
code <- tkg_code_loaded(code_pre)
rule_md5 <- tkg_rule_held()
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- tkg_root()
fr <- tb_frame_read(file.path(root, "temp_baseline"))
net <- tkg_network_read(root)
tkg_recovery_first(fr$key, code, net$key, rule_md5)

st <- fr$stations
ids <- st$station_number
stopifnot(identical(net$recipe$frame, fr$key), identical(net$stations$station_number, ids))
x <- as.matrix(st[tb_traits])
rownames(x) <- ids
fold <- st$fold
related <- fr$related
f_in <- fill_files(file.path(root, "temp_fill"))
in_line <- tb_inputs_line(f_in)
fmt <- function(d, digits = 3) utils::capture.output(print(d, row.names = FALSE, digits = digits))

# ---- the stored baseline is the reported one ---------------------------------------------------------------
f_base <- file.path("data", "checks", "temp_baseline.txt")
base_txt <- readLines(f_base)
base <- readRDS(file.path(root, "temp_baseline", sprintf("scores_%s.rds", fr$key)))
if (!all(c(paste("frame:", base$frame), paste("code:", base$code), in_line) %in% base_txt) || !identical(base$frame, fr$key)) {
  stop("the stored baseline scores are not the run ", f_base, " reports", call. = FALSE)
}
base_stat <- tb_statistic(base$scores)
base_runs <- colnames(base_stat$by_station)
if (!isTRUE(all.equal(base_stat$statistic[base$summary$run], stats::setNames(base$summary$gsdd_mae, base$summary$run),
                      tolerance = 1e-12)) || !all(fmt(base$summary) %in% base_txt) || !all(base$verdict$text %in% base_txt)) {
  stop("the stored baseline's statistics do not print as ", f_base, " has them", call. = FALSE)
}
th <- base$theta
stopifnot(identical(rownames(th), ids), identical(colnames(th), tkg_theta),
          isTRUE(all.equal(unname(th), unname(tb_theta(fr$fit[c("a1", "a2", "a3")])), tolerance = 1e-12)))

# ---- held out, predicted and scored --------------------------------------------------------------------------
one_theta <- function(job) {
  p <- tkg_krige(ssn, net$total, network = job$network)
  y <- th[, job$theta, drop = FALSE]
  b <- tkg_cv(p, x, y, fold, related, "blocked")
  list(blocked = b, leakfree = tkg_cv(p, x, y, fold, related, "leakfree", blocked = b))
}
one_whole <- function(theta) tkg_predict(ssn, th[, theta], x, rep(TRUE, length(ids)), integer(0), dist = net$total)$fit
one_station <- function(i) {
  z <- series[[i]]
  obs <- tb_gsdd_observed(z, years[[i]], gsdd_year)
  do.call(rbind, lapply(names(runs), function(w) {
    s <- tb_run(z, tb_theta_inv(runs[[w]][i, , drop = FALSE])[1, ])
    cbind(station_number = ids[i], run = w, tb_score(z, s, years[[i]], gsdd_year), gsdd_obs = obs)
  }))
}
f_scores <- file.path(root, "temp_kriging", sprintf("scores_%s_%s.rds", fr$key, substr(code, 1, 10)))
head_of <- list(frame = fr$key, code = code, inputs = in_line, network = net$key, rule = rule_md5)
if (file.exists(f_scores)) {
  r <- readRDS(f_scores)
  if (!identical(r[names(head_of)], head_of)) stop(f_scores, " holds another run", call. = FALSE)
  stamp("scores from ", f_scores)
} else {
  inputs <- fill_load(f_in)
  water <- inputs$water[inputs$water$station_number %in% ids, ]
  air <- inputs$air[inputs$air$id %in% ids, ]
  series <- wet:::wet_fill_prepare(water, air, stats::setNames(substr(ids, 1, 3), ids), NULL, NULL, 365, 0.1^2)$series[ids]
  stopifnot(!vapply(series, is.null, logical(1)))
  years <- split(fr$truth$year, factor(fr$truth$station_number, levels = ids))
  jobs <- unlist(lapply(c(FALSE, TRUE), function(n) lapply(tkg_theta, function(t) list(network = n, theta = t))),
                 recursive = FALSE)
  cl <- parallel::makeCluster(tkg_workers())
  parallel::clusterExport(cl, c("net", "th", "x", "fold", "related", "ids", "series", "years"))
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
  stamp("kriging on ", length(cl), " workers")
  got <- parallel::clusterApplyLB(cl, jobs, one_theta)
  whole <- do.call(rbind, parallel::clusterApplyLB(cl, tkg_theta, one_whole))
  # the thetas side by side again
  join <- function(network, pool) {
    k <- got[vapply(jobs, function(j) j$network == network, logical(1))]
    list(mean = do.call(cbind, lapply(k, function(g) g[[pool]]$mean)), sd = do.call(cbind, lapply(k, function(g) g[[pool]]$sd)),
         df = k[[1]][[pool]]$df, fits = do.call(rbind, lapply(k, function(g) g[[pool]]$fits)))
  }
  cv <- stats::setNames(lapply(tb_pools, function(p) join(TRUE, p)), tb_pools)
  flat <- vapply(tb_pools, function(p) {
    max(abs(join(FALSE, p)$mean - base$cv[[p]]$regression$mean) / rep(apply(th, 2, stats::sd), each = length(ids)))
  }, numeric(1))
  if (!all(flat < 1e-8)) {
    parallel::stopCluster(cl)
    stop("with no network part the kriging is not the stored regression: ", max(flat), call. = FALSE)
  }
  runs <- list()
  for (p in tb_pools) {
    runs[[paste(p, "regression")]] <- tb_cv(x, th, fold, related, p, "regression")$regression$mean
    runs[[paste(p, "kriging")]] <- cv[[p]]$mean
  }
  parallel::clusterExport(cl, "runs")
  sc <- do.call(rbind, parallel::clusterApplyLB(cl, seq_along(ids), one_station))
  parallel::stopCluster(cl)
  rownames(sc) <- NULL
  r <- c(head_of, list(scores = sc, cv = cv, whole = whole, theta = th))
  tkg_code_same(code)
  saveRDS(r, f_scores)
  stamp(nrow(sc), " scores")
}
cv <- r$cv
sc <- r$scores

# the scoring path is the baseline's: the regression's GSDD is the stored one at every station-year
key_of <- function(d) paste(d$station_number, d$year, d$run)
reg <- sc[sc$run %in% paste(tb_pools, "regression"), ]
was <- base$scores[match(key_of(reg), key_of(base$scores)), ]
stopifnot(nrow(reg) == 2 * nrow(fr$truth), !anyNA(was$run), identical(is.na(reg$gsdd), is.na(was$gsdd)))
if (!isTRUE(max(abs(reg$gsdd - was$gsdd), abs(reg$gsdd_obs - was$gsdd_obs), na.rm = TRUE) < 1e-10)) {
  stop("the regression scored here is not the stored one", call. = FALSE)
}

# ---- the statistic ----------------------------------------------------------------------------------------------
# The stored runs on the baseline's station-years. The kriging on those of them it has a GSDD for in both
# pools, and on the same ones what is set beside it: the regression, and the benchmark in its gap.
kr <- sc[sc$run %in% paste(tb_pools, "kriging"), ]
kr <- kr[paste(kr$station_number, kr$year) %in% base_stat$paired, ]
kr$err <- kr$gsdd - kr$gsdd_obs
rg <- reg[match(paste(kr$station_number, kr$year, sub("kriging", "regression", kr$run)), key_of(reg)), ]
none <- unique(kr[is.na(kr$err), c("station_number", "year", "run")])
year_of <- function(d) paste(d$station_number, d$year)
has <- !year_of(kr) %in% year_of(none)
mean_by <- function(v, d) tapply(v, list(factor(d$station_number, levels = rownames(base_stat$by_station)), d$run), mean)
kr_by <- mean_by(abs(kr$err[has]), kr[has, ])
rg_by <- mean_by(abs((rg$gsdd - rg$gsdd_obs)[has]), rg[has, ])
stat <- function(m, keep = TRUE) colMeans(m[keep, , drop = FALSE], na.rm = TRUE)
by_station <- cbind(base_stat$by_station, kr_by)
benchmark <- base$benchmark
own <- base$scores[base$scores$run == "benchmark" & year_of(base$scores) %in% year_of(kr[has, ]), ]
own_by <- mean_by(abs(own$gsdd - own$gsdd_obs), own)
own_here <- stat(own_by)[["benchmark"]]
summ <- rbind(base$summary, do.call(rbind, lapply(paste(tb_pools, "kriging"), function(w) {
  d <- kr[has & kr$run == w, ]
  data.frame(run = w, gsdd_mae = stat(kr_by)[[w]], gsdd_mae_median_station = stats::median(kr_by[, w], na.rm = TRUE),
             gsdd_mae_station_year = mean(abs(d$err)), gsdd_bias = mean(d$err), rmse = mean(d$rmse), bias = mean(d$bias),
             gap = stat(kr_by)[[w]] - own_here, gap_pct = 100 * (stat(kr_by)[[w]] - own_here) / own_here)
})))
scores <- data.frame(candidate = sub("^\\S+ ", "", summ$run[-1]), pool = sub(" .*$", "", summ$run[-1]), gsdd_mae = summ$gsdd_mae[-1])
verdict <- tb_verdict(scores, benchmark)
stopifnot(identical(verdict$text, base$verdict$text), identical(verdict$other, "kriging"))
beside_of <- function(keep = TRUE) c(stat(rg_by, keep), stat(kr_by, keep))
set.seed(tkg_seed)
gain <- rg_by[, paste(tb_pools, "regression")] - kr_by[, paste(tb_pools, "kriging")]
draws <- replicate(10000, colMeans(gain[sample.int(nrow(gain), replace = TRUE), ], na.rm = TRUE))
gain_ci <- apply(draws, 1, stats::quantile, c(0.05, 0.95), names = FALSE)

# ---- with a neighbour on the network, and alone ----------------------------------------------------------------------
alone <- rowSums(!is.na(net$total)) == 1
alone <- alone[match(rownames(kr_by), ids)]
near_tab <- do.call(rbind, lapply(c(FALSE, TRUE), function(a) {
  b <- beside_of(alone == a)
  data.frame(stations = sum(alone == a), on_its_network = if (a) "alone" else "with another station",
             benchmark = stat(own_by, alone == a)[["benchmark"]], b.regression = b[["blocked regression"]],
             b.kriging = b[["blocked kriging"]], lf.regression = b[["leakfree regression"]], lf.kriging = b[["leakfree kriging"]])
}))

# ---- theta ----------------------------------------------------------------------------------------------------------------
theta_tab <- do.call(rbind, lapply(tb_pools, function(p) {
  do.call(rbind, lapply(c(tb_methods, "kriging"), function(m) {
    q <- if (m == "kriging") cv[[p]] else base$cv[[p]][[m]]
    iv <- tb_interval(q)
    data.frame(pool = p, method = m, theta = tb_theta_names, rmse = sqrt(colMeans((q$mean - th)^2)),
               r2 = 1 - colSums((q$mean - th)^2) / colSums(sweep(th, 2, colMeans(th))^2),
               cover = colMeans(th >= iv$lo & th <= iv$hi))
  }))
}))
rownames(theta_tab) <- NULL
cov_tab <- data.frame(theta = tkg_theta, range_km = r$whole$range / 1000,
                      network_share = r$whole$sill / (r$whole$sill + r$whole$nugget), network_sd = sqrt(r$whole$sill),
                      nugget_sd = sqrt(r$whole$nugget), on_a_boundary = r$whole$boundary)
all_fits <- rbind(cv$blocked$fits, cv$leakfree$fits)
fit_tab <- do.call(rbind, lapply(split(all_fits, paste(all_fits$pool, match(all_fits$theta, tkg_theta))), function(d) {
  q <- function(v) paste(formatC(stats::quantile(v, c(0, 0.5, 1)), format = "g", digits = 3), collapse = " / ")
  data.frame(pool = d$pool[1], theta = d$theta[1], fits = nrow(d), own_start_short = sum(d$short > tkg_short_min), boundary = sum(d$boundary),
             range_km = q(d$range / 1000), network_share = q(d$sill / (d$sill + d$nugget)))
}))
rownames(fit_tab) <- NULL

# ---- the baseline's breakdowns, with the kriging's columns ---------------------------------------------------------------
breakdown <- function(class) {
  class <- class[match(rownames(by_station), ids)]
  out <- do.call(rbind, lapply(sort(unique(class)), function(g) {
    data.frame(class = g, stations = sum(class == g), t(stat(by_station, class == g)), check.names = FALSE)
  }))
  names(out) <- sub("^blocked ", "b.", sub("^leakfree ", "lf.", names(out)))
  out
}
cut3 <- function(v) {
  as.character(cut(v, c(-Inf, 0.01, 0.05, Inf), labels = c("under 1 %", "1 to 5 %", "over 5 %"), right = FALSE))
}
bd <- list(
  "WSC sub-drainage" = breakdown(substr(ids, 1, 3)),
  "lake outlet (a lake of 100 ha or more within 3 km upstream, draining most of the basin)" =
    breakdown(ifelse(st$lake %in% TRUE, "lake outlet", "not a lake outlet")),
  "lake and reservoir cover of the upstream area" = breakdown(cut3(st$lake_cover)),
  "glacier cover of the upstream area" = breakdown(ifelse(st$glacier > 0, "some", "none")),
  "HYDAT regulation flag" = breakdown(st$regulated))

# ---- report -----------------------------------------------------------------------------------------------------------------
f1 <- function(v) formatC(v, format = "f", digits = 1)
lines <- c(
  "Kriging of air2stream's parameters on the stream network, beside the whole-station temperature baseline (#223, #239)",
  sprintf("rule %s as registered at %s (md5 %s)", tkg_rule_file, substr(tkg_rule_commit, 1, 8), rule_md5),
  sprintf("frame: %s", fr$key),
  sprintf("code: %s", code),
  sprintf("network: %s", net$key),
  sprintf("gsdd %s, SSN2 %s", utils::packageVersion("gsdd"), utils::packageVersion("SSN2")),
  in_line,
  sprintf("stored baseline: code %s, its statistics as %s prints them", base$code, f_base),
  "the regression scored again here gives the stored GSDD at every station-year in both pools, within 1e-10 degC-days",
  "the kriging with no network part gives the stored regression's held-out theta in both pools, within 1e-8 of theta's spread",
  sprintf("stations %d; truth station-years %d; read by the statistic %d", length(ids), nrow(fr$truth), length(base_stat$paired)),
  sprintf("station-years the kriging has no GSDD for, in either pool: %d%s", nrow(unique(none[c("station_number", "year")])),
          if (nrow(none)) paste0(" (", paste(none$station_number, none$year, none$run, collapse = "; "), ")") else ""),
  sprintf(paste("the kriging's scores, its gap, and what the lines under the rule's outcome and the table by network set beside",
                "it are read on the other %d; the stored runs' rows and columns are on the baseline's"), sum(has) / 2),
  "",
  "## Scores by run (GSDD in degC-days, daily RMSE and bias in degC)",
  "gsdd_mae is the rule's statistic: the mean over stations of each station's mean absolute GSDD error;",
  "gap is to the benchmark, the station's own parameters; b. is blocked CV, lf. the leak-free pool below",
  fmt(summ), "",
  "## The rule's outcome, the kriging among the candidates", verdict$text, tkg_beside(beside_of()),
  sprintf("  90 %% interval on its gain over the regression, 10,000 resamples of the stations: %s to %s blocked, %s to %s leak-free",
          f1(gain_ci[1, 1]), f1(gain_ci[2, 1]), f1(gain_ci[1, 2]), f1(gain_ci[2, 2])),
  sprintf("  stations where it is the better of the two: %d of %d blocked, %d of %d leak-free", sum(gain[, 1] > 0, na.rm = TRUE),
          sum(!is.na(gain[, 1])), sum(gain[, 2] > 0, na.rm = TRUE), sum(!is.na(gain[, 2]))),
  "",
  "## The same scores where another station of the frame is on the station's network, and where none is",
  fmt(near_tab, 4), "",
  "## Held-out theta against the stations' own: error, share of variance explained, 90 % interval coverage",
  fmt(theta_tab), "",
  "## The covariance fitted on every station, deciding nothing",
  "range is the distance over which the network part's correlation falls to 0.37; network_share is its share of the variance",
  "the traits leave",
  fmt(cov_tab), "",
  "## The held-out fits: how many, on a boundary; smallest, median and largest range and network share",
  sprintf("own_start_short: fits where the best of the four starts has a log-likelihood over SSN2's own by more than %g", tkg_short_min),
  fmt(fit_tab), "",
  unlist(lapply(names(bd), function(k) {
    c(sprintf("## GSDD mean absolute error by station, by %s (degC-days)", k), fmt(bd[[k]], 4), "")
  })))
tkg_code_same(code)
writeLines(lines, file.path("data", "checks", "temp_kriging.txt"))
cat(lines, sep = "\n")
