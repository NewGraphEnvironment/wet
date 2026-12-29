# Kriging of air2stream's parameters on the stream network (#223, #239): the model, the simulation it
# is recovered on and the recovery's verdict, as constants and pure functions. Sourced by
# scripts/temp_kriging_recover.R (on simulated stations) and scripts/temp_kriging.R (the real
# scores), and tested by tests/testthat/test-temp_kriging_rule.R. Needs nothing.

# ---- the model ----------------------------------------------------------------------------------------
# The restricted likelihood has more than one peak in the range, and SSN2's search can stop on a low
# one and report that it converged. So a fit is made from four starts, SSN2's own and the three
# below, and the one with the highest restricted likelihood is kept. A start gives the range, in
# metres, and the network's share of the training stations' variance, the nugget taking the rest. A
# start that errors or does not converge is passed over; a fit fails when all four do, or when the
# one kept gives no finite prediction.
tkg_starts <- data.frame(range = c(3000, 10000, 100000), share = c(0.2, 0.8, 0.5))
# SSN2's own start fell short when the kept fit's log-likelihood is over its own by more than this.
tkg_short_min <- 0.5
# A fit sits on a boundary when the network carries none of the variance (under this share of it) or
# its range is beyond the longest stream distance between two stations, `far`.
tkg_sill_min <- 1e-4
tkg_on_boundary <- function(sill, range, nugget, far) {
  sill < tkg_sill_min * (sill + nugget) | range > far
}

# ---- the simulation -------------------------------------------------------------------------------------
tkg_truths <- c("A", "B", "C")
tkg_share <- c(traits = 0.5, network = 0.25, noise = 0.25)   # of theta's variance, the baseline's
tkg_nearest_m <- 30104      # truth B's distance: the median in data/checks/temp_kriging_network.txt, 30.104 km
tkg_range_b <- function() tkg_nearest_m / log(2)
tkg_seed <- 239L
tkg_n_sets <- NA_integer_   # sets a truth
tkg_n_e2e <- 3L             # end-to-end sets, under truth B
tkg_z_max <- 3
tkg_failed_max <- 0.01      # share of the fits that may fail, in each of tkg_failed_of
tkg_failed_of <- c(tkg_truths, "end to end")
tkg_theta <- c("eq0", "eq1", "rate")
# the pools each truth is run in; the two planted pools remove one direction of the related stations
tkg_pools_of <- list(A = c("blocked", "leakfree", "removes upstream only", "removes downstream only"),
                     B = c("blocked", "leakfree"), C = "blocked")

# ---- the recovery's verdict -------------------------------------------------------------------------------
# `leak`: the kriging under truth A, a row per pool and theta, with `pool`, `theta` and `z`, the leak in
# Monte Carlo standard errors. `gain`: under truth B in blocked CV, a row per theta with `theta` and `z`,
# the kriging's squared error less the regression's. `failed`: the share of the kriging's
# fits that failed, under each truth and in the end-to-end sets, each read on its own.
tkg_recover_verdict <- function(leak, gain, failed) {
  one <- function(d, want, what) {
    if (!is.data.frame(d) || !all(c(names(want), "z") %in% names(d)) || nrow(d) != nrow(want) ||
          !setequal(do.call(paste, d[names(want)]), do.call(paste, want))) {
      stop(what, " must hold each ", paste(names(want), collapse = " and "), " exactly once", call. = FALSE)
    }
    if (!is.numeric(d$z) || !all(is.finite(d$z))) stop(what, " holds a z that is not finite", call. = FALSE)
  }
  one(leak, expand.grid(pool = tkg_pools_of$A, theta = tkg_theta, stringsAsFactors = FALSE), "leak")
  one(gain, data.frame(theta = tkg_theta), "gain")
  if (!setequal(names(failed), tkg_failed_of) || length(failed) != length(tkg_failed_of) || !all(is.finite(failed)) ||
        any(failed < 0 | failed > 1)) {
    stop("failed must hold a share for each truth and for the end-to-end sets", call. = FALSE)
  }
  free <- leak$pool == "leakfree"
  pass <- c(leakfree = all(abs(leak$z[free]) < tkg_z_max), can_fail = all(leak$z[!free] < -tkg_z_max),
            found = all(gain$z < -tkg_z_max))
  fits_ok <- all(failed <= tkg_failed_max)
  word <- function(ok) if (ok) "PASS" else "FAIL"
  list(pass = pass, fits_ok = fits_ok, ok = all(pass) && fits_ok, text = c(
    sprintf("1. Leak-free check (truth A, leak-free pool: |z| under %d on every theta): %s", tkg_z_max,
            word(pass[["leakfree"]])),
    sprintf("2. The check can fail (truth A, three pools known to leak: z below -%d on every theta): %s", tkg_z_max,
            word(pass[["can_fail"]])),
    sprintf("3. The network is found (truth B, blocked CV: the kriging's squared error less the regression's, z below -%d on every theta): %s",
            tkg_z_max, word(pass[["found"]])),
    sprintf("Fits that failed (at most %.0f %% under each truth, and in the end-to-end sets): %s",
            100 * tkg_failed_max, word(fits_ok)),
    sprintf("Recovery: %s", word(all(pass) && fits_ok))
  ))
}

# ---- beside the baseline -----------------------------------------------------------------------------------
# The kriging's lines under tb_verdict()'s outcome. `scores`: a named vector of the statistic in
# degC-days, "<pool> <candidate>" for both pools and the candidates `regression` and `kriging`, each pair
# read on the same station-years, the same ones in both pools. Rule 4 of the baseline: reported beside it, never becoming it.
tkg_beside <- function(scores) {
  need <- as.vector(outer(c("blocked", "leakfree"), c("regression", "kriging"), paste))
  if (!all(need %in% names(scores)) || !all(is.finite(scores[need]))) {
    stop("scores must hold ", paste(need, collapse = ", "), call. = FALSE)
  }
  f <- function(x) formatC(x, format = "f", digits = 1)
  by <- function(p) {
    g <- scores[[paste(p, "regression")]] - scores[[paste(p, "kriging")]]
    if (round(abs(g), 1) == 0) return("equals the regression")   # a tie at the report's decimal
    sprintf("%s the regression by %s", if (g > 0) "beats" else "is worse than", f(abs(g)))
  }
  d <- function(k) f(scores[[paste("leakfree", k)]] - scores[[paste("blocked", k)]])
  c("Beside the baseline, deciding nothing (rule 4):",
    sprintf("  kriging %s blocked, %s leak-free degC-days", f(scores[["blocked kriging"]]),
            f(scores[["leakfree kriging"]])),
    sprintf("  it %s blocked, and %s leak-free", by("blocked"), by("leakfree")),
    sprintf("  leaving out the stations up- and downstream costs the kriging %s and the regression %s", d("kriging"),
            d("regression")))
}
