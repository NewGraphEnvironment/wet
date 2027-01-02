# Two stream temperature models trained on every station we can use, scored at places they have not
# seen, and one of them chosen (#428).
#
#   WET_DATA_ROOT=<main checkout's data/> Rscript scripts/temp_retrain.R
#
# The rule is scripts/temp_retrain_rule.R, held to the commit that registered it; the stations are
# scripts/temp_retrain_inputs.R's, whose report must be HEAD's copy and name this code. Every set of
# sites hidden together is left out once per training set and both models fitted again without it, on
# WET_WORKERS processes (4 by default); each set's scores are kept under
# <WET_DATA_ROOT>/temp_retrain/scores_<key>/, so a stopped run goes on when started again. Before any
# score is printed the run gives the baseline's two tracked scores again from its 209 gauges alone,
# and shows that no prediction at a hidden site moves with the days hidden with it. Then both models
# are fitted once on everything the rule trains them on and kept beside the scores, not published.
#
# WET_TRN_PLANT=leak leaves one of the hidden neighbours in, which the leak check must see in each
# model; it writes no report.
#
# Writes data/checks/temp_retrain.txt, byte-identical on a rerun from the kept scores. It holds
# scores of at least 5 sites, and names no PSF station.

lib <- "scripts/temp_retrain_lib.R"
lib_md5 <- tools::md5sum(lib)
source(lib)
code_pre <- trn_code_begin(lib_md5)
trn_load()
self <- "scripts/temp_retrain.R"
self_md5 <- unname(tools::md5sum(self))
code <- trn_code_same(code_pre)
options(width = 170)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
rule_md5 <- tk$held_md5(trn_rule_file, trn_rule_commit)
plant <- Sys.getenv("WET_TRN_PLANT")
if (!plant %in% c("", "leak")) stop("WET_TRN_PLANT is `leak` or unset", call. = FALSE)
report <- file.path("data", "checks", "temp_retrain.txt")

# ---- the stations, as their committed report names them ---------------------------------------
f_rep <- file.path("data", "checks", "temp_retrain_inputs.txt")
if (!tb_committed(f_rep)) stop("commit ", f_rep, " before scoring", call. = FALSE)
stations <- readLines(f_rep)
named <- function(what) sub(paste0("^", what, ": "), "", grep(paste0("^", what, ": "), stations, value = TRUE))
if (!identical(named("code"), code)) {
  stop(f_rep, " was made by other code: run scripts/temp_retrain_inputs.R", call. = FALSE)
}
key <- named("inputs")
out_dir <- file.path(trn_root(), "temp_retrain")
f_inp <- file.path(out_dir, sprintf("inputs_%s.rds", key))
if (!identical(unname(tools::md5sum(f_inp)), named("inputs md5"))) {
  stop(basename(f_inp), " is not the file ", f_rep, " was made with", call. = FALSE)
}
inp <- readRDS(f_inp)
stopifnot(identical(inp$key, key), identical(inp$code, code))
s <- inp$sites
n <- nrow(s)
ids <- s$station_number
fr <- tb_frame_read(file.path(trn_root(), "temp_baseline"))
is209 <- ids %in% fr$stations$station_number

x <- as.matrix(s[tb_traits])
rownames(x) <- ids
theta <- lapply(inp$par, function(p) {
  th <- matrix(NA_real_, n, 3, dimnames = list(ids, tb_theta_names))
  on <- !is.na(p[, 1])
  th[on, ] <- tb_theta(p[on, c("a1", "a2", "a3")])
  th
})
theta$frame <- theta$without
theta$frame[!is209, ] <- NA
air <- lapply(split(inp$air[c("date", "value")], factor(inp$air$id, ids)), function(a) {
  a <- a[order(a$date), ]
  data.frame(date = a$date, a7 = trn_air_mean(a$date, a$value, 7), a30 = trn_air_mean(a$date, a$value, 30))
})
at_days <- function(d, on) {
  d <- data.frame(at = match(d$station_number, ids), date = d$date, t_mean_c = d$t_mean_c)
  d[on[d$at], ]
}
rows <- list(without = trn_rows(at_days(inp$own, s$trains_without), air, x),
             with = trn_rows(at_days(rbind(inp$own, inp$fill), s$trains_with), air, x))
stopifnot(setequal(rows$without$at, which(s$trains_without)), setequal(rows$with$at, which(s$trains_with)))
test <- which(s$test)
z <- list(x = x, group = s$group, related = unname(inp$related), theta = theta, rows = rows,
          fit_series = lapply(stats::setNames(nm = trn_trains), function(t) {
            lapply(inp$calendar, function(f) f[[t]]$series)
          }),
          series = lapply(inp$calendar, function(f) f$without$series), air = air,
          years = unname(split(inp$truth$year, factor(inp$truth$station_number, ids))), gsdd_year = tk$gsdd_year)
# the score of a year reads the whole season's air: it must be there
stopifnot(all(lengths(z$years[test]) == s$n_years[test]))
sets <- trn_sets(test, z$group, z$related)
sets209 <- trn_sets(which(is209), z$group, z$related)
stamp(length(test), " test sites, ", length(sets), " sets of hidden sites; rows that train: ",
      paste(vapply(rows, nrow, 1L), collapse = " without and "), " with PSF")

cl <- parallel::makeCluster(trn_workers())
sums <- parallel::clusterEvalQ(cl, {
  Sys.setenv(OMP_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1")
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/temp_retrain_lib.R")
  trn_load()
  trn_code_sums()
})
if (!all(vapply(sums, identical, NA, code_pre))) {
  parallel::stopCluster(cl)
  stop("a worker loaded code other than this run hashed: run it again", call. = FALSE)
}
parallel::clusterExport(cl, "z")
z$observed <- vector("list", n)
z$observed[test] <- parallel::clusterApplyLB(cl, test, function(i) {
  tb_gsdd_observed(z$series[[i]], z$years[[i]], z$gsdd_year)
})
observed <- z$observed
parallel::clusterExport(cl, "observed")
invisible(parallel::clusterEvalQ(cl, z$observed <- observed))
stamp("the observed degree days of ", sum(lengths(z$observed)), " seasons")

# ---- gate 1: the baseline's scores again, from its own 209 gauges ---------------------------------
frame_sc <- do.call(rbind, parallel::clusterApplyLB(cl, sets209, function(k) {
  trn_job(z, k, "frame", "air2stream", "regression")
}))
frame_mae <- vapply(stats::setNames(nm = trn_pools), function(p) {
  mean(trn_site_mae(frame_sc[frame_sc$pool == p, ])$mae)
}, 0)
tracked <- trn_tracked("data/checks/temp_baseline.txt")
if (!identical(sprintf("%.1f", frame_mae), sprintf("%.1f", tracked))) {
  parallel::stopCluster(cl)
  stop(sprintf("the 209 gauges alone give %.1f and %.1f, not the baseline's %.1f and %.1f",
               frame_mae[1], frame_mae[2], tracked[1], tracked[2]), call. = FALSE)
}
stamp(sprintf("the 209 gauges alone: %.1f blocked, %.1f leak-free, as tracked", frame_mae[1], frame_mae[2]))

# ---- gate 2: no prediction at a hidden site moves with the hidden days -------------------------------
checks <- trn_leak_cases(s, z)
if (plant == "leak") {
  checks <- lapply(checks, function(k) {
    k$hidden <- setdiff(k$hidden, k$neighbour)
    k
  })
}
leak <- do.call(rbind, parallel::clusterApplyLB(cl, checks, function(k) trn_leak_job(z, k)))
if (plant != "" && !all(tapply(leak$hidden_moved, leak$model, all))) {
  parallel::stopCluster(cl)
  stop("the planted leak was not seen in every case of each model", call. = FALSE)
}
if (any(leak$hidden_moved)) {
  parallel::stopCluster(cl)
  m <- tapply(leak$hidden_moved, leak$model, sum)
  stop("the leak check stops this run: a prediction at a hidden site moved with the days hidden with it, in ",
       paste(sprintf("%s %d of %d", names(m), m, table(leak$model)[names(m)]), collapse = ", "), call. = FALSE)
}
if (!all(leak$trainer_moved)) {
  parallel::stopCluster(cl)
  stop("the leak check cannot see a change: a training site's days moved and a prediction did not", call. = FALSE)
}
stamp("leak check: ", nrow(leak), " predictions, none moved with the hidden days, all with a training site's")

# ---- the scores -----------------------------------------------------------------------------------------
# the scores are kept under the md5 of everything they are made from, as it stands
f_z <- tempfile()
con <- file(f_z, "wb")
serialize(z[setdiff(names(z), "gsdd_year")], con, xdr = FALSE, version = 3)
close(con)
score_key <- substr(wet:::wet_md5_text(c(code, rule_md5, unname(tools::md5sum(f_z)),
                                         as.character(utils::packageVersion("mgcv")))), 1, 10)
unlink(f_z)
kept_dir <- file.path(out_dir, paste0("scores_", score_key))
jobs <- unlist(lapply(trn_trains, function(t) lapply(seq_along(sets), function(k) {
  c(sets[[k]], list(train = t, file = file.path(kept_dir, sprintf("%s_%03d.rds", t, k))))
})), recursive = FALSE)
todo <- Filter(function(j) !file.exists(j$file), jobs)
stamp(length(todo), " of ", length(jobs), " sets to score")
invisible(parallel::clusterApplyLB(cl, todo, function(j) trn_save(trn_job(z, j, j$train), j$file)))
parallel::stopCluster(cl)
sc <- do.call(rbind, lapply(jobs, function(j) cbind(readRDS(j$file), train = j$train)))
cases <- expand.grid(at = test, run = trn_runs, train = trn_trains, pool = trn_pools, stringsAsFactors = FALSE)
k_of <- function(d) paste(d$at, d$run, d$train, d$pool)
if (!setequal(unique(k_of(sc)), k_of(cases)) || nrow(sc) != sum(s$n_years[test]) * nrow(cases) / length(test) ||
      anyNA(sc[c("gsdd", "gsdd_obs")])) {
  stop("a test season lacks a score", call. = FALSE)
}
site <- trn_site_mae(sc)
site$site <- ids[site$at]
site[c("group", "class")] <- s[site$at, c("group", "class")]
verdict <- trn_verdict(transform(site[site$run %in% trn_models, ], model = run))

# each site's own fit, on the air and seasons the models are scored on: what a perfect guess of the
# parameters would give
own <- do.call(rbind, lapply(test, function(i) {
  p <- inp$par$with[i, ]
  e <- tb_score(z$series[[i]], tb_run(z$series[[i]], p), z$years[[i]], z$gsdd_year)
  data.frame(at = i, mae = mean(abs(e$gsdd - z$observed[[i]])), rmse = mean(e$rmse), bias = mean(e$bias))
}))
stopifnot(!anyNA(own))

# ---- the two models on everything the rule gives them, kept ----------------------------------------------
finals <- lapply(stats::setNames(nm = trn_models), function(m) {
  f <- file.path(out_dir, sprintf("model_%s_%s.rds", m, score_key))
  t <- verdict$train[[m]]
  if (!file.exists(f)) {
    trn_save(trn_final(m, z, t), f)
  }
  c(file = basename(f), md5 = unname(tools::md5sum(f)), train = t,
    sites = sum(!is.na(theta[[t]][, 1])), days = nrow(rows[[t]]))
})

# ---- the report ---------------------------------------------------------------------------------------------
num <- function(v) formatC(v, format = "f", digits = trn_digits)
show <- function(d) paste0("  ", utils::capture.output(print(d, row.names = FALSE, right = TRUE)))
mae_of <- function(run, train, pool, at = test) {
  k <- site[site$run == run & site$train == train & site$pool == pool, ]
  k$mae[match(at, k$at)]
}
# one row of scores over the sites `at`: each model, with and without PSF, both ways of hiding
row_of <- function(name, at, by = "site") {
  one <- function(v) if (few) "-" else num(trn_mean(v, s$group[at], by))
  v <- expand.grid(pool = trn_pools, train = trn_trains, run = trn_models, stringsAsFactors = FALSE)
  few <- length(at) < trn_least
  out <- data.frame(sites = name, n = if (few) "<5" else format(length(at)),
                    seasons = if (few) "-" else format(sum(s$n_years[at])))
  for (i in seq_len(nrow(v))) {
    lab <- paste(c(air2stream = "a2s", simple = "simple")[v$run[i]], v$train[i],
                 c(blocked = "b", leakfree = "lf")[v$pool[i]], sep = ".")
    out[[lab]] <- one(mae_of(v$run[i], v$train[i], v$pool[i], at))
  }
  out$own <- one(own$mae[match(at, own$at)])
  out
}
is <- function(w) which(s$test & w)
creek <- s$class %in% "creek"
crowded <- names(sort(table(s$group[is(creek)]), decreasing = TRUE))[1:2]
main <- rbind(row_of("all", test), row_of("all, by drainage group", test, "group"),
              row_of("rivers", is(!creek)), row_of("small creeks", is(creek)),
              row_of("  without the two fullest groups", is(creek & !s$group %in% crowded)),
              row_of("  sites we hold", is(creek & s$source != "psf")),
              row_of("  PSF's stations", is(creek & s$source == "psf")),
              row_of("the baseline's 209", is(is209)), row_of("other gauges", is(s$source == "gauge" & !is209)),
              row_of("loggers", is(s$source == "logger")), row_of("PSF's stations", is(s$source == "psf")),
              row_of("  rivers", is(s$source == "psf" & !creek)))
of_order <- trn_orders(s$stream_order)
by_order <- do.call(rbind, lapply(sort(unique(of_order[test])), function(o) {
  row_of(paste("order", o), is(of_order == o))
}))
bins <- trn_area_bins(10^s$log_area)
by_area <- do.call(rbind, lapply(levels(bins), function(b) row_of(b, is(bins == b))))

run_tab <- do.call(rbind, lapply(trn_pools, function(p) do.call(rbind, lapply(trn_trains, function(t) {
  do.call(rbind, lapply(trn_runs, function(r) {
    k <- site[site$pool == p & site$train == t & site$run == r, ]
    data.frame(hidden = p, psf = t, run = r, gsdd = num(mean(k$mae)), gsdd_median_site = num(stats::median(k$mae)),
               gsdd_bias = num(mean(k$gsdd_bias)), rmse = sprintf("%.2f", mean(k$rmse)),
               bias = sprintf("%.2f", mean(k$bias)))
  }))
}))))
run_tab <- rbind(run_tab, data.frame(hidden = "", psf = "", run = "its own fit", gsdd = num(mean(own$mae)),
                                     gsdd_median_site = num(stats::median(own$mae)), gsdd_bias = "",
                                     rmse = sprintf("%.2f", mean(own$rmse)), bias = sprintf("%.2f", mean(own$bias))))

# differences, with the range from resampling whole drainage groups
signed <- function(v) formatC(v, format = "f", digits = trn_digits, flag = "+")
diff_row <- function(name, a, b, at = test) {
  do.call(rbind, lapply(trn_pools, function(p) {
    d <- mae_of(a[1], a[2], p, at) - mae_of(b[1], b[2], p, at)
    r <- trn_boot(d, s$group[at])
    data.frame(difference = name, hidden = p, sites = length(at), change = signed(mean(d)),
               from = signed(r[1]), to = signed(r[2]),
               better_at = sprintf("%.0f %%", 100 * mean(d < 0)))
  }))
}
t1 <- verdict$train
of <- function(m) c(m, t1[[m]])
diffs <- rbind(
  diff_row("air2stream: PSF in, less PSF out", c("air2stream", "with"), c("air2stream", "without")),
  diff_row("  at the sites we hold", c("air2stream", "with"), c("air2stream", "without"), is(s$source != "psf")),
  diff_row("  on small creeks", c("air2stream", "with"), c("air2stream", "without"), is(creek)),
  diff_row("simpler model: PSF in, less PSF out", c("simple", "with"), c("simple", "without")),
  diff_row("  at the sites we hold", c("simple", "with"), c("simple", "without"), is(s$source != "psf")),
  diff_row("  on small creeks", c("simple", "with"), c("simple", "without"), is(creek)),
  diff_row("simpler model less air2stream, as the rule trains each", of("simple"), of("air2stream")),
  diff_row("  on rivers", of("simple"), of("air2stream"), is(!creek)),
  diff_row("  on small creeks", of("simple"), of("air2stream"), is(creek)))

# how far the nearest site left in the training is, when a site is hidden leak-free
km <- tbl_distance_km(s[test, ], s)
near <- vapply(seq_along(test), function(i) {
  on <- setdiff(which(s$trains_with), trn_hidden(test[i], z$group, z$related, "leakfree"))
  min(km[i, on])
}, 0)
far <- cut(near, c(0, 10, 25, 50, 100, Inf),
           c("under 10 km", "10 to 25", "25 to 50", "50 to 100", "100 and over"), right = FALSE)
by_far <- do.call(rbind, lapply(levels(far), function(b) row_of(b, test[far == b])))
by_far <- by_far[c("sites", "n", "seasons", "a2s.with.lf", "simple.with.lf", "own")]

cut_from <- function(from) {
  i <- grep(from, stations, fixed = TRUE)
  j <- which(stations == "" & seq_along(stations) > i)
  stations[(i + 1):(if (length(j)) j[1] - 1 else length(stations))]
}
lines <- c(
  "Two stream temperature models trained on every station we can use, scored where they have not seen (#428)",
  sprintf("rule %s as registered at %s (md5 %s)", trn_rule_file, substr(trn_rule_commit, 1, 8), rule_md5),
  sprintf("inputs: %s (data/checks/temp_retrain_inputs.txt)", key), sprintf("scores: %s", score_key),
  sprintf("code: %s; %s md5 %s", code, self, self_md5),
  sprintf("gsdd %s; mgcv %s", utils::packageVersion("gsdd"), utils::packageVersion("mgcv")),
  "Scores are the mean over sites of each site's mean absolute error in growing season degree days (degC-days).",
  "PSF is the Pacific Salmon Foundation Stream Temperature Database (the citation is at the end).", "",
  "## The rule's outcome", verdict$text, "",
  "## Before any score",
  sprintf("the 209 gauges alone give %.1f blocked and %.1f leak-free, as data/checks/temp_baseline.txt",
          frame_mae[1], frame_mae[2]),
  sprintf("leak check: %d predictions at %d hidden sites, small creeks and rivers, our sites and PSF's, by each model",
          nrow(leak), length(unique(leak$at))),
  "  and training set, both ways of hiding: none moved when the days hidden with the site did,",
  "  and all moved with one training site's days",
  sprintf("sets of sites hidden together: %d blocked, %d leak-free; each model fitted again for each,",
          length(unique(lapply(test, trn_hidden, z$group, z$related, "blocked"))),
          length(unique(lapply(test, trn_hidden, z$group, z$related, "leakfree")))), "with PSF and without", "",
  "## Scores by kind of site",
  "a2s is air2stream; with and without PSF's stations and days; b the drainage group hidden, lf that and every",
  "connected site; own is air2stream with each site's own fit, on all its days and PSF's; - is fewer than 5 sites",
  show(main), "", "## By stream order", show(by_order), "", "## By upstream area (km2)", show(by_area), "",
  "## By distance to the nearest site left in the training (leak-free, PSF in)", show(by_far), "",
  "## Every run",
  "gsdd_bias, rmse and bias are means over sites; rmse and bias are of daily temperature, degC", show(run_tab), "",
  "## Differences, minus is better",
  sprintf("from and to hold 90 %% of %s resamples of whole drainage groups; better_at is the share of sites it helps",
          format(trn_boot_n, big.mark = ",")), show(diffs), "",
  "## The two models fitted on everything, kept with the scores and not published",
  vapply(names(finals), function(m) {
    f <- finals[[m]]
    sprintf("  %-10s %s PSF, %s sites%s: %s md5 %s", m, f[["train"]], f[["sites"]],
            if (m == "simple") sprintf(", %s days", format(as.integer(f[["days"]]), big.mark = ",")) else "",
            f[["file"]], f[["md5"]])
  }, ""), "",
  "## The Pacific Salmon Foundation Stream Temperature Database",
  "Porter, M., Bayly, M., Robinne, F.-N., Bryan, K., Belton, K., Peacock, S., Connors, K. and Honka, L. (2027).",
  "Pacific Salmon Foundation Stream Temperature Database, Version 1.0. Pacific Salmon Foundation and M.J. Bayly",
  "Analytics Ltd. https://streamtemperature.psf-staging.ca, accessed 2027-01-01",
  "Its records used here were collected by, most stations first:",
  cut_from("## Who collected the records of PSF's stations that train"))
trn_code_same(code_pre)
if (!identical(unname(tools::md5sum(self)), self_md5)) stop(self, " changed while it ran: run it again", call. = FALSE)
writeLines(lines, report)
cat(lines, sep = "\n")
