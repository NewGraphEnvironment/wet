# Two stream temperature models trained on every station we can use (#428): the rule that chooses
# between them, and the whole of the simpler one. Sourced by scripts/temp_retrain.R and tested by
# tests/testthat/test-temp_retrain_rule.R. Needs nothing but mgcv, for the model's two functions.
#
# ---- The rule -------------------------------------------------------------------------------
# Registered in a commit of its own, with its test, before either model was fitted to any station
# of the new set and before any of them was predicted. scripts/temp_retrain.R names that commit and
# refuses any other version; an amendment is dated here and the commit it names moves with it.
#
# What had been seen when it was registered:
#   - the tracked scores of air2stream at the 209 gauges (data/checks/temp_baseline.txt: regression
#     293.9 blocked, 298.0 leak-free; own parameters 97.5) and at the 28 logger sites
#     (data/checks/temp_baseline_loggers.txt: 245.9 and 250.4).
#   - counts of stations, days, seasons, drainage groups and stream orders
#     (planning/, "Measured while planning" of #428).
#   - how long the simpler model takes to fit, on real rows under made-up station labels; no
#     prediction was made from it.
#   No PSF station had been predicted by anything. The scores of the example model made for #425's
#   page had not been read.
#
# Question. Which of two models should predict stream temperature at a reach with no station, and do
#   the stations of the Pacific Salmon Foundation (PSF) Stream Temperature Database help it?
# Models.
#   air2stream  the whole-station baseline's: each station's three parameters, from its own fit,
#               predicted from the eight catchment traits by least squares (tb_predict("regression"))
#               and run open-loop on the hidden station's own air.
#   simple      trn_bam_fit() and trn_bam_predict() below: one regression on days. Not tuned.
# Training sets.
#   without     the stations we hold, on their own days.
#   with        those, PSF's stations at places we do not hold, and the days PSF has at our gauges
#               that we lack.
# Days. 2002-01-01 to 2025-12-31 (trn_window). 2026 is not read: #401 keeps it for a test.
# Test sites. The same for every run: the 209 gauges of the baseline's frame on their tracked truth
#   seasons, and every other training site with at least one truth season (the baseline's: 1 March to
#   30 November with no gap over 2 days, less a season reading one value). Truth is a station's own
#   record: a day PSF fills at a gauge trains, and is never scored.
# Hidden, two ways. blocked: every site of the test site's drainage group (the first four characters
#   of its station number, or of its nearest HYDAT station's). leakfree: those, and every site
#   upstream or downstream of it or on its watershed. Both models are fitted again without them.
# Classes. creek: stream order 1 or 2. river: every other. The order is the reach's the station
#   table gives, not the baseline frame's, which is a side channel at three gauges on large rivers.
# Score. A site's is its mean absolute error in growing-season degree days over its truth seasons.
#   By site: the mean over sites. By group: the mean over drainage groups of the mean over their
#   sites. Differences are not rounded; exactly trn_margin counts as trn_margin.
#
# 1. Training set, for each model on its own. `with`, unless its score by site is worse than
#    `without`'s by trn_margin or more in both ways of hiding.
# 2. Each model on the set 1 gives it: `simple` replaces air2stream only if its score is lower by
#    trn_margin or more in both ways of hiding, by site and by group (four differences).
# 3. And only if it is not worse by trn_margin or more on either class, in either way of hiding, by
#    site (four differences).
# 4. Otherwise air2stream stays. So one model always comes out.
# A run that lacks a score for any test site stops; there is no verdict on part of the sites.
#
# Amendment 1 (2027-01-02, before either model was fitted to or predicted any station of the new
#   set). A logger within tbl_near_km (0.5 km) of one of the 209 gauges trains and is not a test
#   site: it stands at a place the gauge already tests, and "every other training site" above would
#   have scored that place twice. There are two. The loggers' own rule leaves the same two out
#   (scripts/temp_baseline_loggers_rule.R), so the loggers tested are its 28.
#
# trn_margin is the 10 degC-days the owner set for the baseline (2026-11-25), which every
# temperature rule since has used.
#
# Printed beside the rule, deciding nothing: each class and source apart; the 209 alone; the
# creeks without the two drainage groups that hold most of them; the population mean and the
# nearest-stations mean; each site's own fit; daily error and bias; the score by distance to the
# nearest training site; a 90 % interval on each difference (percentiles of trn_boot_n resamples of
# the drainage groups, seed trn_boot_seed).
#
# First. scripts/temp_retrain.R gives the tracked 293.9 and 298.0 again from the 209 alone, and
#   shows that no prediction of a hidden site moves when the days hidden with it do, before a score
#   is printed.
# ---------------------------------------------------------------------------------------------

trn_margin <- 10          # degC-days
trn_models <- c("air2stream", "simple")
trn_trains <- c("without", "with")
trn_pools <- c("blocked", "leakfree")
trn_classes <- c("river", "creek")
trn_creek_order <- 2      # the highest stream order that is a creek
trn_window <- as.Date(c("2002-01-01", "2025-12-31"))
trn_boot_n <- 10000
trn_boot_seed <- 428
trn_digits <- 1           # the report's precision

# The files a score rests on, by md5. The first seven are PSF's, kept privately.
trn_inputs <- c(
  "daily.parquet" = "d3a008b7e86d0e0bb50d5e61707571c0",
  "additions.parquet" = "b0bd993f628434f8876243bc786fb695",
  "records.csv" = "f01f9d73147b016123ee2f9bcb0fff16",
  "placement.csv" = "b27901f28450996fa2849e0064eece3e",
  "choice.csv" = "011d6a81c73367da4f7f50a3f049f7e9",
  "sites.csv" = "77702e9c9c42c35f6af04583313429fa",
  "stations.csv" = "f07442cb744850b7d4b5977fe75b8c60",
  "station.parquet" = "b4834ac0833cfe0377d0c08584f6c247",
  "water_2002_2025_20261203.rds" = "d759be610ebb9eae4e90988855ec7330",
  "air_2002_2025_20261203_cd0.6.13.rds" = "b2456462ae805a8527e9a98172f8bb27",
  "frame_df0de9be8a.rds" = "06134a8c709182ccea5f885c4572abbc",
  "inputs_30d764041e.rds" = "70c98a209379a431e8985a2c1c3ec6ab"
)

trn_class <- function(stream_order) {
  if (!is.numeric(stream_order) || anyNA(stream_order) || any(stream_order < 1)) {
    stop("every test site needs a stream order", call. = FALSE)
  }
  ifelse(stream_order <= trn_creek_order, "creek", "river")
}

# ---- the simpler model ----------------------------------------------------------------------
trn_formula <- t_mean_c ~ te(a7, doy, k = c(6, 8)) + s(a30, k = 6) +
  s(elev, k = 5) + s(log_area, k = 5) + s(lake_cover, k = 5) + s(glacier, k = 5) +
  s(snowmelt_doy_50, k = 5) + s(swe_max, k = 5) + te(e_km, n_km, k = 4) +
  ti(a7, log_area, k = 4) + ti(a7, lake_cover, k = 4) + ti(a7, glacier, k = 4) +
  s(site, bs = "re") + s(site, a7, bs = "re")

# The mean of each day's air and the n - 1 days before it, over one station's whole, unbroken
# air series; NA on its first n - 1 days. Made before the series is cut to the water record.
trn_air_mean <- function(date, value, n) {
  if (length(date) != length(value) || any(diff(as.numeric(date)) != 1)) {
    stop("the air must be one value a day with no day missing", call. = FALSE)
  }
  if (length(value) < n) return(rep(NA_real_, length(value)))
  as.numeric(stats::filter(value, rep(1 / n, n), sides = 1))
}

# The days that train: every fifth of 1 March to 30 November.
trn_bam_days <- function(date) {
  md <- format(date, "%m%d")
  md >= "0301" & md <= "1130" & as.integer(date) %% 5L == 0L
}

# `d`: a row a training day, with the formula's columns. `site` is made a factor of the sites here.
trn_bam_fit <- function(d) {
  d <- d[all.vars(trn_formula)]
  if (!nrow(d) || anyNA(d)) stop("a training day lacks a value", call. = FALSE)
  d$site <- factor(d$site)
  mgcv::bam(trn_formula, data = d, discrete = TRUE, nthreads = 1)
}

# Daily temperature at a place with no station: the station terms are left out by the fit's own
# labels, since bam() names the slope s(a7,site) when `discrete` is TRUE and a label that matches
# nothing is ignored. `label` is the known station predict() needs and does not use. Floored at
# 0 degC, as air2stream's run is. predict() is not discretised: that would round a day's air by
# the other days asked for.
trn_bam_predict <- function(fit, new, label = levels(fit$model$site)[1]) {
  re <- vapply(fit$smooth, inherits, NA, "random.effect")
  if (sum(re) != 2L) stop("the fit does not hold its two station terms", call. = FALSE)
  new$site <- factor(label, levels = levels(fit$model$site))
  pmax(as.numeric(stats::predict(fit, new, exclude = vapply(fit$smooth[re], `[[`, "", "label"),
                                 discrete = FALSE)), 0)
}

# ---- the verdict ----------------------------------------------------------------------------
# The mean over sites, or over drainage groups of the mean over their sites.
trn_mean <- function(mae, group, by = c("site", "group")) {
  by <- match.arg(by)
  if (by == "site") mean(mae) else mean(tapply(mae, as.character(group), mean))
}

# `scores`: a row per test site, model, training set and way of hiding, with `site`, `group`,
# `class`, `model`, `train`, `pool` and `mae`; every combination exactly once.
trn_verdict <- function(scores) {
  need <- c("site", "group", "class", "model", "train", "pool", "mae")
  if (!is.data.frame(scores) || !all(need %in% names(scores)) || !nrow(scores) || anyNA(scores[need])) {
    stop("scores needs ", paste(need, collapse = ", "), ", with none missing", call. = FALSE)
  }
  if (!is.numeric(scores$mae) || any(!is.finite(scores$mae) | scores$mae < 0)) {
    stop("every score must be finite and not negative", call. = FALSE)
  }
  about <- unique(scores[c("site", "group", "class")])
  if (anyDuplicated(about$site)) stop("a site has two groups or two classes", call. = FALSE)
  if (!setequal(about$class, trn_classes)) stop("the test sites must hold both classes and no other", call. = FALSE)
  want <- expand.grid(site = about$site, model = trn_models, train = trn_trains, pool = trn_pools,
                      stringsAsFactors = FALSE)
  key <- function(d) paste(d$model, d$train, d$pool, d$site, sep = "|")
  if (nrow(scores) != nrow(want) || !setequal(key(scores), key(want))) {
    stop("every test site needs each model, training set and way of hiding exactly once", call. = FALSE)
  }
  at <- function(model, train, pool, by = "site", class = trn_classes) {
    i <- scores$model == model & scores$train == train & scores$pool == pool & scores$class %in% class
    trn_mean(scores$mae[i], scores$group[i], by)
  }
  over <- function(f) vapply(trn_pools, f, numeric(1))

  # 1. what PSF's stations and days cost each model; a gain is negative
  cost <- t(vapply(trn_models, function(m) over(function(p) at(m, "with", p) - at(m, "without", p)),
                   numeric(length(trn_pools))))
  train <- stats::setNames(ifelse(rowSums(cost >= trn_margin) == length(trn_pools), "without", "with"), trn_models)
  # 2. and 3. how much less the simpler model misses by, each model on its own set
  less <- function(by = "site", class = trn_classes) {
    over(function(p) {
      at("air2stream", train[["air2stream"]], p, by, class) - at("simple", train[["simple"]], p, by, class)
    })
  }
  gain <- rbind(site = less("site"), group = less("group"))
  by_class <- t(vapply(trn_classes, function(k) less("site", k), numeric(length(trn_pools))))
  wins <- all(gain >= trn_margin)
  harm <- by_class <= -trn_margin
  chosen <- if (wins && !any(harm)) "simple" else "air2stream"
  out <- list(chosen = chosen, chosen_train = train[[chosen]], train = train, cost = cost, gain = gain,
              by_class = by_class, wins = wins, harm = harm)
  out$text <- trn_verdict_text(out)
  out
}

# The verdict in the rule's own words, for the report.
trn_verdict_text <- function(v) {
  f <- function(x) formatC(x, format = "f", digits = trn_digits, flag = "+")
  two <- function(x) sprintf("%s blocked, %s leak-free", f(x[["blocked"]]), f(x[["leakfree"]]))
  name <- c(air2stream = "air2stream", simple = "the simpler model")
  trained <- c(with = "trains with PSF's stations", without = "trains without PSF's stations")
  why <- if (v$chosen == "simple") {
    sprintf("it misses by at least %d less every way counted, and is not %d worse on either class", trn_margin,
            trn_margin)
  } else if (v$wins) {
    sprintf("the simpler model is %d or more worse on: %s", trn_margin,
            paste(rownames(v$harm)[rowSums(v$harm) > 0], collapse = ", "))
  } else {
    sprintf("the simpler model does not miss by at least %d less every way counted", trn_margin)
  }
  c("1. What PSF's stations and days change in each model's miss (degC-days, minus is better):",
    vapply(trn_models, function(m) sprintf("  %s: %s: %s", name[[m]], two(v$cost[m, ]), trained[[v$train[[m]]]]), ""),
    "2. How much less the simpler model misses by (degC-days, minus is worse):",
    sprintf("  counting each site once: %s", two(v$gain["site", ])),
    sprintf("  counting each drainage group once: %s", two(v$gain["group", ])),
    "3. The same on each class of stream:",
    sprintf("  rivers: %s", two(v$by_class["river", ])),
    sprintf("  small creeks: %s", two(v$by_class["creek", ])),
    sprintf("Chosen: %s, which %s (%s)", name[[v$chosen]], trained[[v$chosen_train]], why))
}
