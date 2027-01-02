# Shared by scripts/wb_validate.R, scripts/wb_aet_compare.R and
# scripts/wb_pooled_test.R (#11, #15, #43): the calibration stations with their
# upstream predictors, their blocked-CV folds, and the cross-validation
# procedure, for one fit (a province run and a HYDAT release,
# scripts/wb_fit_lib.R). Sourced, not run on its own. The caller sets
# `cal$raw` for the AET variant it scores (wet:::wet_wb_raw()).

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
key_dir <- wb_key_dir()
release <- wb_release()
# fit_20251014 is #15's frozen record (#81): its unsuffixed reports
# (wb_report()) are what #15 and #18 cite, so this code never rescores it
if (release == "20251014") {
  stop("fit_20251014 is #15's frozen record: reproduce it at tag aet-15-record ",
       "(research/water_balance_method.md, section 0)", call. = FALSE)
}
fit_dir <- wb_fit_dir(key_dir, release)
dir.create(fit_dir, showWarnings = FALSE)
min_frac <- 0.95  # basin share inside BC and on the grid, to calibrate on

# ---- stations with their upstream predictors --------------------------------------------
s <- readRDS(wb_stations_path(release))
stopifnot(identical(s$release, release))
# The area above each gauge (#389). The run's is the one at its polygon's outlet;
# on a segment partway up its polygon the stations file carries the main-flow
# tree's at the segment (scripts/wb_stations.R), which then stands in
# upstream_area_m2, the polygon's kept in polygon_area_m2. Only the area moves:
# the predictors stay the polygon's, as the published depth there is.
gauge_area <- function(st) {
  if (!all(c("gauge_area_m2", "area_source") %in% names(st))) {
    stop("the stations file has no gauge area (#389): make it again with scripts/wb_stations.R", call. = FALSE)
  }
  tree <- st$area_source %in% "mainflow_tree"
  ok <- ifelse(tree, is.finite(st$gauge_area_m2) & st$gauge_area_m2 > 0,
               st$area_source %in% "polygon" & is.na(st$gauge_area_m2))
  if (!all(ok)) {
    stop("the stations file's gauge area and its source do not agree at ",
         paste(st$station_number[!ok], collapse = ", "), call. = FALSE)
  }
  st$polygon_area_m2 <- st$upstream_area_m2
  st$upstream_area_m2[tree] <- st$gauge_area_m2[tree]
  st
}
# Upstream predictors and observed runoff for a set of accepted stations; run
# separately for the calibration and the test stations, so neither changes the
# other's columns.
with_predictors <- function(st, mon) {
  # Basins carry columns only for the zones present in them: fill the rest with
  # share 0 before stacking.
  up <- lapply(list.files(file.path(key_dir, "upstream"), "\\.rds$", full.names = TRUE), function(f) {
    x <- readRDS(f)
    x[x$watershed_feature_id %in% st$watershed_feature_id, ]
  })
  up <- up[vapply(up, nrow, 1L) > 0]  # basins with no stations
  all_cols <- unique(unlist(lapply(up, names)))
  up <- do.call(rbind, lapply(up, function(x) {
    for (k in setdiff(all_cols, names(x))) x[[k]] <- 0
    x[all_cols]
  }))
  cols_up <- setdiff(names(up), c("wscode", "localcode", "area_m2"))
  st <- gauge_area(merge(st, up[cols_up], by = "watershed_feature_id"))
  st$area_km2 <- st$upstream_area_m2 / 1e6
  st$area_ratio_fwa <- st$area_km2 / st$drainage_area_gross_km2

  # observed runoff in mm over the area above the gauge: the accumulated FWA
  # area, or the main-flow tree's where gauge_area() took it (#389)
  days <- c(365.25, wet_month_days())
  mon$area_m2 <- st$upstream_area_m2[match(mon$station_number, st$station_number)]
  mon <- mon[!is.na(mon$area_m2), ]
  mon$obs_mm <- mon$q_m3s * days[mon$month + 1] * 86400 / mon$area_m2 * 1000
  st$obs <- mon$obs_mm[mon$month == 0][match(st$station_number, mon$station_number[mon$month == 0])]
  for (m in 1:12) {
    i <- mon$month == m
    st[[sprintf("share_%02d", m)]] <- mon$share[i][match(st$station_number, mon$station_number[i])]
  }
  st
}
st <- with_predictors(s$stations[s$stations$accepted, ], s$monthly)

cal <- st[st$bc_fraction >= min_frac & st$coverage >= min_frac & !is.na(st$obs), ]
# a zone no calibration station touches carries no information: drop it, so
# it gets no adjustment everywhere (as in scripts/wb_output.R)
zc_all <- sub("^z", "", grep("^z[0-9]+$", names(cal), value = TRUE))
unseen <- zc_all[colSums(cal[paste0("z", zc_all)]) == 0]
cal <- cal[setdiff(names(cal), c(paste0("z", unseen), paste0("zp", unseen)))]
z_only <- grep("^z[0-9]+$", names(cal), value = TRUE)
cal$zone <- sub("^z", "", z_only)[max.col(as.matrix(cal[z_only]), ties.method = "first")]
cal$area_class <- cut(cal$area_km2, c(0, 100, 1000, 10000, Inf),
                      labels = c("<100 km2", "100-1000", "1000-10000", ">10000"))
stamp(nrow(st), " accepted stations with predictors; ", nrow(cal), " to calibrate on")

# ---- cross-validation --------------------------------------------------------------------
folds <- wet_cv_folds(data.frame(station_number = cal$station_number, wscode = cal$wscode,
                                 localcode = cal$localcode, upstream_area_km2 = cal$area_km2))
loo <- wet_cv_folds(data.frame(station_number = cal$station_number, wscode = cal$wscode,
                               localcode = cal$localcode, upstream_area_km2 = cal$area_km2),
                    block = "station")
cal <- merge(cal, folds, by = "station_number")
# Each fold runs the whole procedure on its training stations, pooling
# included (decided from locations only), which is the honest simulation of
# predicting an ungauged basin. The report counts held-out stations whose
# zone was pooled in their fold, and predictions floored to 0.
pooled <- wet_wb_pooled(cal)

variants <- c("other", "none")

# ---- the fit's own decisions (#43) -------------------------------------------------------
# A pooled-zone variant fixed for this fit (<fit>/pooled_variant.txt,
# scripts/wb_pooled_test.R). Every AET variant is scored under it
# (scripts/wb_validate.R), and the AET comparison applies it inside each
# fold (scripts/wb_aet_compare.R, #81), so both read it here.
f_pooled <- file.path(fit_dir, "pooled_variant.txt")
fixed_variant <- if (file.exists(f_pooled)) readLines(f_pooled)[1] else NA_character_
if (!is.na(fixed_variant) && !fixed_variant %in% variants) stop("bad ", f_pooled)
# The per-fit override of the headwater gate (adjust_override.txt, #43) is
# retired: the gate's own margin covers the tie it kept (#47). A copy carried
# into a fit is refused rather than ignored, so no one reads it as in force.
f_override <- file.path(fit_dir, "adjust_override.txt")
if (file.exists(f_override)) {
  stop(f_override, " is retired (#47): the gate's 1.0-point margin covers the tie it kept. Remove it.",
       call. = FALSE)
}
# The AET this fit ships, decided by the user after a comparison sent the
# choice to them (<fit>/aet_decision.txt: the variant on line 1, then who
# decided and why; #81). Without it the fit ships #15's cfu, and only if the
# rule picks it (scripts/wb_aet_compare.R).
f_aet_decision <- file.path(fit_dir, "aet_decision.txt")
aet_decision <- if (file.exists(f_aet_decision)) readLines(f_aet_decision) else NULL
if (!is.null(aet_decision) &&
    (length(aet_decision) < 2 || !aet_decision[1] %in% names(wet:::wet_wb_aet_cols()))) {
  stop(f_aet_decision, " needs an AET variant on line 1 and who decided, and why, after it")
}
# A fit whose fits.rds was made under a recorded decision keeps needing the
# file: fits.rds travels with the fit (a new key, a bundle) and the decision
# file can be left behind. Removing fits.rds is the deliberate way back to
# the default (#81).
f_fits_here <- file.path(fit_dir, "fits.rds")
if (is.null(aet_decision) && file.exists(f_fits_here)) {
  rec <- readRDS(f_fits_here)$aet_decision
  if (length(rec) == 1 && !is.na(rec)) {
    stop(f_fits_here, " was made under a recorded AET decision (", rec, ") and ", f_aet_decision,
         " is missing: copy it back, or remove fits.rds to return this fit to #15's default (#81)", call. = FALSE)
  }
}
# On another release, a decision the shipped fit records must have been copied
# into this fit (or replaced by this fit's own): without it the AET would
# quietly fall back to cfu. Checked here, so the comparison and the scoring
# runs that ship both refuse.
f_ref_decision <- file.path(wb_fit_dir(key_dir, wb_shipped_release), "aet_decision.txt")
if (release != wb_shipped_release && file.exists(f_ref_decision) && is.null(aet_decision)) {
  stop("the shipped fit_", wb_shipped_release, " records its AET (", readLines(f_ref_decision)[1], ") and fit_",
       release, " has no aet_decision.txt: copy it, or record this fit's own decision (#81)", call. = FALSE)
}
# Whether the adjustment ships, from headwater and nested MAE, adjusted and
# raw: the rule registered for #47 (scripts/wb_gate_rule.R, wb_gate()), which
# scores the main stems through the nested gauges.
source("scripts/wb_gate_rule.R")
keep_adjust_for <- function(hw_adj, hw_raw, nes_adj, nes_raw) wb_gate(hw_adj, hw_raw, nes_adj, nes_raw)$keep
# annual only, one variant: held-out predictions for a fold assignment
cv_annual <- function(d, fold, variant) {
  ann <- rep(NA_real_, nrow(d))
  for (f in unique(fold)) {
    tr <- fold != f
    ann[!tr] <- wet_wb_adjust(wet_wb_fit(d[tr, ], pooled_adjust = variant), d[!tr, ])
  }
  ann
}
mae <- function(obs, mod) mean(abs(100 * (mod - obs) / obs), na.rm = TRUE)
# choose how pooled zones are adjusted by blocked CV inside the stations given
choose_variant <- function(d) {
  inner <- substr(d$station_number, 1, 4)
  m <- vapply(variants, function(v) mae(d$obs, cv_annual(d, inner, v)), numeric(1))
  variants[which.min(m)]
}
# The monthly-share specifications scored (#16): the static predictors of
# wet_share_fit() in each. scripts/wb_validate.R ships base or snow by a rule
# fixed before the snow layers were first scored; doy (the melt date alone)
# is reported beside them and decides nothing.
share_static <- list(base = c("elev", "e_km", "n_km"),
                     snow = c("elev", "e_km", "n_km", "snowmelt_doy_50", "swe_max"),
                     doy = c("elev", "e_km", "n_km", "snowmelt_doy_50"))
# held-out annual and monthly predictions; each outer fold runs the whole
# procedure on its training stations: pooling from their locations, and the
# pooled-zone variant chosen by an inner blocked CV (plan decision 5). The
# shares are held out for each specification in share_specs, in the same
# folds (`shares`, by name); `share` is the first of them.
predict_cv <- function(d, fold, variant = "nested", share_specs = names(share_static), share_method = "regression") {
  if (!length(share_specs) || !all(share_specs %in% names(share_static))) stop("unknown share_specs")
  # a station missing a share predictor would leave one specification's fit
  # on fewer stations than another's, and its comparison unfair
  need <- unique(unlist(share_static[share_specs]))
  if (!all(need %in% names(d))) {
    stop("d is missing share predictors: ", paste(setdiff(need, names(d)), collapse = ", "))
  }
  if (anyNA(d[need])) stop("share predictors are NA at ", sum(!stats::complete.cases(d[need])), " stations")
  ann <- rep(NA_real_, nrow(d))
  raw_adj <- rep(NA_real_, nrow(d))
  was_pooled <- rep(FALSE, nrow(d))
  chosen <- character()
  sh <- lapply(stats::setNames(share_specs, share_specs), function(k) matrix(NA_real_, nrow(d), 12))
  for (f in unique(fold)) {
    tr <- fold != f
    v <- if (variant == "nested") choose_variant(d[tr, ]) else variant
    chosen <- c(chosen, v)
    fit <- wet_wb_fit(d[tr, ], pooled_adjust = v)
    ann[!tr] <- wet_wb_adjust(fit, d[!tr, ])
    raw_adj[!tr] <- wet_wb_adjust(fit, d[!tr, ], floor = FALSE)
    was_pooled[!tr] <- d$zone[!tr] %in% fit$pooled
    sfs <- lapply(share_specs, function(k) wet_share_fit(d[tr, ], static = share_static[[k]], method = share_method))
    if (length(unique(vapply(sfs, function(x) x$n, 1L))) != 1) {
      stop("the share specifications were fitted on different stations in fold ", f)
    }
    for (j in seq_along(share_specs)) sh[[share_specs[j]]][!tr, ] <- wet_share_predict(sfs[[j]], d[!tr, ])
  }
  list(ann = ann, share = sh[[1]], shares = sh, n_floored = sum(raw_adj < 0), n_pooled = sum(was_pooled),
       was_pooled = was_pooled,
       chosen = table(factor(chosen, levels = variants)))
}
# How the shares are made (#102; the rule is in scripts/wb_validate.R's
# header): every method's held-out shares on one static set. With `related`
# (share_related()), each held-out gauge is predicted alone from its fold's
# training gauges less those upstream or downstream of it, the leak-free pool.
share_methods <- c("regression", "donor", "blend")
cv_share_methods <- function(d, fold, static, methods = share_methods, related = NULL) {
  sh <- lapply(stats::setNames(methods, methods), function(k) matrix(NA_real_, nrow(d), 12))
  pools <- if (is.null(related)) {
    lapply(unique(fold), function(f) list(te = which(fold == f), tr = fold != f))
  } else {
    lapply(seq_len(nrow(d)), function(i) list(te = i, tr = fold != fold[i] & !related[i, ]))
  }
  for (p in pools) {
    fits <- lapply(methods, function(k) wet_share_fit(d[p$tr, ], static = static, method = k))
    if (length(unique(vapply(fits, function(x) x$n, 1L))) != 1) {
      stop("the share methods were fitted on different stations")
    }
    for (j in seq_along(methods)) sh[[methods[j]]][p$te, ] <- wet_share_predict(fits[[j]], d[p$te, , drop = FALSE])
  }
  sh
}
# related[i, j]: calibration gauge j is upstream or downstream of gauge i (as
# scripts/wb_shape_daily.R builds it for #70's leak test)
share_related <- function(d) {
  up <- matrix(FALSE, nrow(d), nrow(d))
  for (i in seq_len(nrow(d))) up[i, ] <- wet:::wet_fwa_upstream(d$wscode[i], d$localcode[i], d$wscode, d$localcode)
  diag(up) <- FALSE
  up | t(up)
}
long <- function(d, ann, share) {
  obs_m <- as.matrix(d[sprintf("share_%02d", 1:12)]) * d$obs
  rbind(data.frame(station_number = d$station_number, month = 0L, obs = d$obs, mod = ann),
        data.frame(station_number = rep(d$station_number, 12), month = rep(1:12, each = nrow(d)),
                   obs = as.vector(obs_m), mod = as.vector(share * ann)))
}
groups <- cal[c("station_number", "nesting", "zone", "area_class")]
groups$lake <- ifelse(cal$lake %in% TRUE, "lake outlet", "not lake outlet")

source("scripts/wb_score_md5.R")  # score_code_md5
