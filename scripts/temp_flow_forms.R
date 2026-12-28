# air2stream's forms (#325): the open-loop run of each and its least-squares fit, as registered in
# scripts/temp_flow.R's header. Separate from scripts/temp_flow_lib.R so the flow inputs' cache does
# not depend on them. It only defines, except tf_forms_compile(), which the caller runs once per
# process (it compiles the run with Rcpp). The three-parameter form is wet's own:
# wet:::wet_a2s_fit() and wet:::wet_a2s_run().

tf_ty <- 365.25        # days in a year, for the seasonal term's t / ty
tf_a7_start <- 0.6     # the seasonal term's starting phase (a summer peak)
tf_maxit <- 4000L      # Nelder-Mead iterations per start, as wet:::wet_a2s_fit()
tf_fail <- 1e10        # the objective of a refused parameter set

# Which parameters each form fits, and whether delta and theta enter (Toffolon and Piccolroaz 2015,
# Table 2): a2s_5 is the full form with theta = 1 and a5 = a8 = 0.
tf_form_par <- list(a2s_3 = c(1, 2, 3), a2s_5 = c(1, 2, 3, 6, 7), a2s_4 = c(1, 2, 3, 4),
                    a2s_7 = c(1, 2, 3, 5, 6, 7, 8), a2s_8 = 1:8)
tf_uses_delta <- c(a2s_3 = FALSE, a2s_5 = FALSE, a2s_4 = TRUE, a2s_7 = FALSE, a2s_8 = TRUE)
tf_uses_theta <- c(a2s_3 = FALSE, a2s_5 = FALSE, a2s_4 = TRUE, a2s_7 = TRUE, a2s_8 = TRUE)

tf_run_cpp <- '
NumericVector tf_run_c(NumericVector p, NumericVector a, NumericVector th, NumericVector t,
                       bool use_delta, bool use_theta, double ty) {
  int n = a.size();
  NumericVector s(n);
  const double two_pi = 6.283185307179586;
  for (int k = 0; k < n; k++) {
    double thk = use_theta ? th[k] : 1.0;
    double del = use_delta ? std::pow(th[k], p[3]) : 1.0;
    double sink = p[2] + thk * p[7];
    double mult = 1.0 - sink / del;
    if (!(mult > 0.0 && mult < 1.0) || !std::isfinite(del)) { s[0] = NA_REAL; return s; }
    double src = p[0] + p[1] * a[k] + thk * (p[4] + p[5] * std::cos(two_pi * (t[k] / ty - p[6])));
    if (k == 0) {
      double w0 = src / sink;
      s[0] = w0 > 0.0 ? w0 : 0.0;
    } else {
      double v = s[k - 1] + (src - sink * s[k - 1]) / del;
      s[k] = v > 0.0 ? v : 0.0;
    }
  }
  return s;
}'

# Compile the run into this process (once; Rcpp caches the build).
tf_forms_compile <- function(envir = globalenv()) {
  Rcpp::cppFunction(tf_run_cpp, env = envir)
  invisible(TRUE)
}

# The open-loop run of `form` with all eight parameters `p` (a1..a8; those the form leaves out are
# ignored), on air `a`, theta `th` and dates `date`. NULL where the parameters are refused (the
# multiplier on W[t-1] outside (0, 1) on some day).
tf_run <- function(form, p, a, th, date) {
  if (length(p) != 8L) stop("p holds a1 to a8", call. = FALSE)
  q <- numeric(8)
  q[tf_form_par[[form]]] <- p[tf_form_par[[form]]]
  if (is.null(th)) th <- rep(1, length(a))
  s <- tf_run_c(q, a, th, as.numeric(date), tf_uses_delta[[form]], tf_uses_theta[[form]], tf_ty)
  if (is.na(s[1])) NULL else s
}

# Least squares of `form` on the observed days of `y`, by Nelder-Mead over its free parameters from
# each start in `starts` (vectors of a1..a8), then once more from the best. Returns list(par, s,
# mse), par all eight with the left-out ones 0.
tf_nm <- function(form, starts, y, a, th, date) {
  free <- tf_form_par[[form]]
  i <- which(!is.na(y))
  full <- function(x) {
    p <- numeric(8)
    p[free] <- x
    p
  }
  obj <- function(x) {
    if (!all(is.finite(x))) return(tf_fail)
    s <- tf_run(form, full(x), a, th, date)
    if (is.null(s)) return(tf_fail)
    v <- mean((s[i] - y[i])^2)
    if (is.finite(v)) v else tf_fail
  }
  best <- NULL
  for (st in starts) {
    o <- stats::optim(st[free], obj, control = list(maxit = tf_maxit))
    if (is.null(best) || o$value < best$value) best <- o
  }
  o <- stats::optim(best$par, obj, control = list(maxit = tf_maxit))
  if (o$value < best$value) best <- o
  if (!(best$value < tf_fail)) stop(form, ": no start gave an accepted parameter set", call. = FALSE)
  p <- full(best$par)
  names(p) <- paste0("a", 1:8)
  list(par = p, s = tf_run(form, p, a, th, date), mse = best$value)
}

# Every form fitted to one station's observed days `y` (NA elsewhere), on air `a`, dates `date`
# and the named theta series `thetas` (one per flow input). The nested starts the registration
# names. Returns list(a2s_3, a2s_5, flow = list(<input> = list(a2s_4, a2s_7, a2s_8))).
tf_fit_all <- function(y, a, date, thetas) {
  f3 <- wet:::wet_a2s_fit(y, a)
  p3 <- c(f3$par[["a1"]], f3$par[["a2"]], f3$par[["a3"]], 0, 0, 0, tf_a7_start, 0)
  r3 <- list(par = stats::setNames(p3, paste0("a", 1:8)), s = f3$s, mse = f3$rmse^2)
  seas <- function(p, a6) replace(p, c(6, 7), c(a6, tf_a7_start))
  starts5 <- list(p3, seas(p3, 1), seas(p3, -1))
  r5 <- tf_nm("a2s_5", starts5, y, a, NULL, date)
  p5 <- unname(r5$par)
  flow <- lapply(thetas, function(th) {
    r4 <- tf_nm("a2s_4", list(p3), y, a, th, date)
    r7 <- tf_nm("a2s_7", c(list(p5), starts5), y, a, th, date)
    p4 <- unname(r4$par)
    r8 <- tf_nm("a2s_8", c(list(unname(r7$par), p4, seas(p4, 1), seas(p4, -1), p5), starts5), y, a, th, date)
    list(a2s_4 = r4, a2s_7 = r7, a2s_8 = r8)
  })
  list(a2s_3 = r3, a2s_5 = r5, flow = flow)
}

# ---- scoring ------------------------------------------------------------------------------------
# One station's runs scored on its truth years, long: one row per year, form and input (input
# "none" for the forms without flow), with tb_score()'s rmse, bias and gsdd and the observed
# year's gsdd_obs. `z` is the station's series (date, a, y), `thetas` its named theta series.
#   held out (insample = FALSE): each year's 1 March - 30 November is hidden, every form fitted
#     again on the rest, run over the whole calendar and the hidden season scored; a year that
#     leaves fewer than tf_min_days observed days is not fitted (n_train says how many were left)
#   in sample (insample = TRUE): every form fitted once to the whole record
tf_station_scores <- function(z, thetas, years, gsdd_year, insample = FALSE) {
  obs <- tb_gsdd_observed(z, years, gsdd_year)
  one <- function(fits, yrs, n_train) {
    runs <- c(list(a2s_3 = list(none = fits$a2s_3), a2s_5 = list(none = fits$a2s_5)),
              lapply(stats::setNames(tf_flow, tf_flow), function(f) lapply(fits$flow, function(x) x[[f]])))
    do.call(rbind, lapply(names(runs), function(f) {
      do.call(rbind, lapply(names(runs[[f]]), function(i) {
        sc <- tb_score(z, runs[[f]][[i]]$s, yrs, gsdd_year)
        cbind(form = f, input = i, sc, gsdd_obs = obs[match(yrs, years)], n_train = n_train,
              stringsAsFactors = FALSE)
      }))
    }))
  }
  if (insample) return(one(tf_fit_all(z$y, z$a, z$date, thetas), years, sum(!is.na(z$y))))
  do.call(rbind, lapply(years, function(yr) {
    hide <- z$date >= as.Date(paste0(yr, "-03-01")) & z$date <= as.Date(paste0(yr, "-11-30"))
    y <- z$y
    y[hide] <- NA
    stopifnot(all(is.na(y[hide])))
    n_train <- sum(!is.na(y))
    if (n_train < tf_min_days) {
      return(data.frame(form = NA_character_, input = NA_character_, year = yr, n = NA_integer_, rmse = NA_real_,
                        bias = NA_real_, gsdd = NA_real_, gsdd_obs = obs[match(yr, years)], n_train = n_train))
    }
    one(tf_fit_all(y, z$a, z$date, thetas), yr, n_train)
  }))
}

# The rule's statistic for every form and input on one set of station-years: those in which the
# observed year and every run in `need` (form-input pairs, "a2s_3 none" and so on) have a GSDD.
# Other runs are scored on the same station-years where they have a GSDD. tb_statistic()'s
# aggregation: per station the mean absolute GSDD error over its years, then the mean over stations.
tf_statistic <- function(sc, need) {
  sc$run <- paste(sc$form, sc$input)
  key <- paste(sc$station_number, sc$year)
  ok <- tapply(seq_len(nrow(sc)), key, function(r) {
    d <- sc[r, ]
    all(need %in% d$run) && all(!is.na(d$gsdd[d$run %in% need])) && !is.na(d$gsdd_obs[1])
  })
  paired <- names(ok)[ok]
  if (!length(paired)) stop("no station-year has a GSDD in every run the verdict reads", call. = FALSE)
  d <- sc[key %in% paired & !is.na(sc$gsdd), ]
  d$err <- d$gsdd - d$gsdd_obs
  st <- tapply(abs(d$err), list(d$station_number, d$run), mean)
  per_run <- lapply(colnames(st), function(r) {
    v <- st[, r]
    v <- v[!is.na(v)]
    data.frame(run = r, stations = length(v), gsdd_mae = mean(v))
  })
  out <- do.call(rbind, per_run)
  out$form <- sub(" .*$", "", out$run)
  out$input <- sub("^[^ ]+ ", "", out$run)
  out$complete <- out$stations == length(unique(sub(" [0-9]+$", "", paired)))
  list(scores = out, by_station = st, paired = paired, data = d)
}
