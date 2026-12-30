# Kriging of air2stream's parameters on the stream network (#223, #239): the model, the simulation it
# is recovered on and the recovery's verdict, as constants and pure functions. Sourced by
# scripts/temp_kriging_recover.R (on simulated stations) and scripts/temp_kriging.R (the real
# scores), and tested by tests/testthat/test-temp_kriging_rule.R. Needs nothing.

# ---- The rule ---------------------------------------------------------------------------------------
# Registered in a commit of its own, with its test, before any station's own theta was predicted with a
# network part. It decides nothing new about the baseline: the outcome there is the baseline's own rule
# (scripts/temp_baseline_rule.R), and the kriging is set beside it.
#
# What had been seen when it was registered:
#   - the baseline's scores (data/checks/temp_baseline.txt), its two trait predictions and no network part.
#   - a pilot of the fwapg fork on 22 sites of one basin: a tail-down exponential with a nugget predicted
#     best there, and its fitted ranges ran far beyond the basin.
#   - on this network with simulated theta only: what a fit costs; how often SSN2's own start stops short of
#     the best of 19 (which chose tkg_starts); and a pilot of 20 sets a truth under another seed, with the
#     expected value and spread of the leak and of the kriging's gain worked out from the fitted
#     covariances. They set the number of sets, and showed that the leak in the pools known to leak, 1 to 2 %
#     of the floor's variance, is lost in the noise between sets at any number that can be run. So line 2 of
#     the recovery reads the leak each fit's own weights give (the owner's, 2026-12-29). That was seen to
#     pass before it was registered: on covariances fitted in the pilot's sets it was over 20 standard
#     errors below 0 in each of those pools, and 0 in the leak-free pool. Also seen: how many sets the
#     simulated leak would take with the network's share under truth A at 0.35 and 0.45; a trial of the
#     recovery on 2 sets of each truth under the pilot's seed; and tkg_blind() (below) on one set of them.
#
# Question. Whether the stations around a held-out station, by distance along the stream, predict its
#   air2stream parameters better than its catchment traits alone.
# Stations and truth. The whole-station baseline's holdout frame (209 stations, 889 truth station-years),
#   with its folds, its related stations and the caches it was built from.
# Predicted. Each of theta's three parts on its own, theta = (a1 / a3, a2 / a3, qlogis(a3)), by
#   SSN2::ssn_lm(): the baseline's eight traits as the mean, an exponential tail-down covariance on
#   stream distance and a nugget, by restricted maximum likelihood on the training stations. Two stations
#   on different networks do not covary. Every held-out prediction refits the covariance.
# Pools. The baseline's two: blocked (a fold at a time) and leak-free (each station alone, its fold and
#   every station up- or downstream of it out of the training).
# Statistic. The baseline's: the mean over stations of each station's mean absolute GSDD error over its
#   truth years (degC-days), on the station-years the kriging has a GSDD for in both pools.
#
# 1. No real score before the recovery's committed report says PASS (tkg_recover_verdict()): on simulated
#    stations, the leak-free pool shows no leak, three pools known to leak show one, the kriging beats the
#    regression where a network part is there, and at most 1 % of the fits fail.
# 2. If the recovery says FAIL, nothing is scored and no setting is changed to reach a PASS.
# 3. The kriging is reported beside the baseline in both pools (tkg_beside()), whatever it scores. It
#    does not become the baseline.
#
# The leak statistic: under truth A, the squared error with the held-out station's network part as drawn,
#   less the same with it replaced by an independent draw, at the stations with a related station in another
#   fold. Simulated, it is read in Monte Carlo standard errors over the sets. Expected, it is -2 times the
#   covariance of the prediction with the station's network part, which the fit's weights and the known
#   covariance give, once the weights are shown to give SSN2's own prediction. Under truth A a station's
#   network part is independent of every station not up- or downstream of it, so a pool that leaves those
#   out gives 0. The expected value takes the fitted covariance as given, and the simulated one is too
#   noisy to see a small leak that acts only through that covariance. So the recovery also stops unless,
#   on one simulated set, at every one of those stations in the leak-free pool, the fit and the prediction
#   stay identical when every theta outside the training set is changed (tkg_blind()).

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
tkg_n_sets <- c(A = 50L, B = 200L, C = 50L)
tkg_n_e2e <- 3L             # end-to-end sets, under truth B
tkg_z_max <- 3
tkg_expected_max <- 1e-8    # the largest expected leak the leak-free pool may hold, as a share of the floor
tkg_failed_max <- 0.01      # share of the fits that may fail, in each of tkg_failed_of
tkg_failed_of <- c(tkg_truths, "end to end")
tkg_theta <- c("eq0", "eq1", "rate")
# the pools each truth is run in; the two planted pools remove one direction of the related stations
tkg_pools_of <- list(A = c("blocked", "leakfree", "removes upstream only", "removes downstream only"),
                     B = c("blocked", "leakfree"), C = "blocked")

# ---- the recovery's verdict -------------------------------------------------------------------------------
# `leak`: the kriging under truth A, a row per pool and theta, with `pool`, `theta`, `z`, the simulated
# leak in Monte Carlo standard errors, `expected_z`, the leak its weights are expected to give in the same
# units over the sets, and `expected_max`, the largest of those at one station in one set, sign aside, as a
# share of the network part and the noise's variance. `gain`: under truth B in blocked CV, a row per theta with `theta` and `z`,
# the kriging's squared error less the regression's. `failed`: the share of the kriging's
# fits that failed, under each truth and in the end-to-end sets, each read on its own.
tkg_recover_verdict <- function(leak, gain, failed) {
  one <- function(d, want, what, reads = "z") {
    if (!is.data.frame(d) || !all(c(names(want), reads) %in% names(d)) || nrow(d) != nrow(want) ||
          !setequal(do.call(paste, d[names(want)]), do.call(paste, want))) {
      stop(what, " must hold each ", paste(names(want), collapse = " and "), " exactly once", call. = FALSE)
    }
    if (!is.numeric(d$z) || !all(is.finite(d$z))) stop(what, " holds a z that is not finite", call. = FALSE)
  }
  one(leak, expand.grid(pool = tkg_pools_of$A, theta = tkg_theta, stringsAsFactors = FALSE), "leak",
      c("z", "expected_z", "expected_max"))
  one(gain, data.frame(theta = tkg_theta), "gain")
  if (!setequal(names(failed), tkg_failed_of) || length(failed) != length(tkg_failed_of) || !all(is.finite(failed)) ||
        any(failed < 0 | failed > 1)) {
    stop("failed must hold a share for each truth and for the end-to-end sets", call. = FALSE)
  }
  free <- leak$pool == "leakfree"
  if (!all(is.finite(c(leak$expected_max[free], leak$expected_z[!free])))) {
    stop("leak holds an expected value that is not finite", call. = FALSE)
  }
  pass <- c(leakfree = all(abs(leak$z[free]) < tkg_z_max & leak$expected_max[free] <= tkg_expected_max),
            can_fail = all(leak$expected_z[!free] < -tkg_z_max),
            found = all(gain$z < -tkg_z_max))
  fits_ok <- all(failed <= tkg_failed_max)
  word <- function(ok) if (ok) "PASS" else "FAIL"
  list(pass = pass, fits_ok = fits_ok, ok = all(pass) && fits_ok, text = c(
    sprintf("1. Leak-free check (truth A, leak-free pool: |z| under %d and no expected leak over %g on every theta): %s",
            tkg_z_max, tkg_expected_max, word(pass[["leakfree"]])),
    sprintf("2. The check can fail (truth A, three pools known to leak: the expected leak's z below -%d on every theta): %s",
            tkg_z_max, word(pass[["can_fail"]])),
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
