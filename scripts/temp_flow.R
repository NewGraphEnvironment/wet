# air2stream with discharge at the gauges (#325): how much of air2stream's held-out error at a
# temperature station flow explains, measured and modelled.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_flow.R
#
# ---- The rule -------------------------------------------------------------------------------
# Registered in this header and in scripts/temp_flow_rule.R before any form was fitted to a real
# station; the threshold is the owner's (2026-12-15), the margin #213's rule used. Registered at
# b71536b0.
#
# Stations and truth. The whole-station baseline's holdout frame (scripts/temp_baseline_traits.R,
#   read by tb_frame_read()): its stations, its truth station-years (1 March - 30 November
#   observed with no gap longer than 2 days) and the archive caches it was built from,
#   data/temp_fill/water_2002_2025.rds and air_2002_2025.rds. Each station runs on the calendar
#   wet:::wet_fill_prepare() gives it (its whole record, air interpolated across gaps of up to 3
#   days), from that calendar's first day, as the baseline runs.
# Forms. Toffolon and Piccolroaz (2015), equations 7-9 (p. 4) and Table 2 (p. 5), with
#   theta = Q / Qbar the dimensionless discharge and delta = theta^a4:
#     dW/dt = (1 / delta) {a1 + a2 A - a3 W + theta [a5 + a6 cos(2 pi (t / ty - a7)) - a8 W]}
#   a2s_8  all eight parameters
#   a2s_7  delta = 1
#   a2s_4  delta = theta^a4, a5 = a6 = a8 = 0
#   a2s_5  dW/dt = a1 + a2 A - a3 W + a6 cos(2 pi (t / ty - a7)): no flow, a seasonal term
#   a2s_3  dW/dt = a1 + a2 A - a3 W: no flow, the form wet_temp_fill() fits
#   Daily steps as wet:::wet_a2s_run(): W[t] = max(0, W[t-1] + dW), dW from A[t], theta[t] and
#   W[t-1]; t in days since 1970-01-01 and ty = 365.25; the first day at the form's equilibrium
#   (dW = 0), floored at 0. A parameter set under which the multiplier on W[t-1],
#   1 - (a3 + theta[t] a8) / delta[t], leaves (0, 1) on any day is refused. theta is floored at
#   0.01, so a dry day leaves delta defined.
# Fit. Least squares of the open-loop run on the observed days. a2s_3 is wet:::wet_a2s_fit()
#   itself. Each other form is fitted by Nelder-Mead (stats::optim(), maxit 4000) from the
#   optima of the forms nested in it, their added parameters at null (a4 = a5 = a6 = a8 = 0) or,
#   for the seasonal term, at a6 = +1 and -1 with a7 = 0.6, and once more from the best of those.
# Flow inputs. Each flow form runs on each of:
#   measured         the station's daily discharge from wet_station_daily() (HYDAT 20260717, then
#                    provisional; sources "hydat" and "provisional", to 2025-12-31), gaps of up to
#                    3 days interpolated; a longer gap, and a day outside the record, takes
#                    gauge_normal's value and is counted
#   gauge_normal     the station's mean discharge by day of year (29 February as 28 February) over
#                    its complete years (measured flow on every day) in 1981-2010 when it has at
#                    least 20 there, else over its complete years in its record, else over every
#                    measured day
#   segment_routed   the published discharge/fwa/v1/segment_daily normal at the frame's
#   segment_balance  linear_feature_id (wet_segment_daily()), by day of year as above: routed
#                    PCIC and the water balance, as published
#   segment_pick     the published source pick takes there (the owner's choice, 2026-12-15),
#                    except where that is the balance at one of the fit's calibration gauges,
#                    whose published days are the gauge's own observed shares and shape: there the
#                    balance's days are rebuilt from the fit's held-out monthly shares (cv_share,
#                    cv_aet-<AET>.rds) laid on its held-out daily shape (cv_shape_daily.rds), what
#                    a reach with no gauge gets. The fit is the one the published build names.
#   theta is each series over its own mean on the station's calendar, so a series' scale cancels
#   and only its shape counts.
# Held out. Each station's series is built once from its whole record. Each truth year's
#   1 March - 30 November observed days are hidden (the season shape of
#   scripts/temp_fill_validate.R), every form is fitted again on the station's other observed
#   days, run over the whole calendar, and the hidden season scored: daily RMSE and bias, and its
#   GSDD (gsdd_year(), taken from scripts/temp_fill_validate.R) against the observed year's.
# Read set. A station-year is read when the record left after its season is hidden has at least
#   365 observed days (wet_temp_fill()'s min_days), its station has measured flow, its season's
#   measured flow has at most 10 % of its days (27 of 275) from gauge_normal (so a 2025 year is in
#   where provisional flow covers it), its segment has a segment_pick value, and the observed year
#   and every run the verdict reads (a2s_3, a2s_5, and each flow form on measured and on
#   segment_pick) have a GSDD. The rest are counted by reason.
#
# The statistic, for each form and input: the mean, over stations, of the station's mean absolute
# GSDD error over its read truth years (degC-days), tb_statistic()'s.
#
# 1. The best form without flow is the lower of a2s_3 and a2s_5 (a2s_3 when they are equal at one
#    decimal).
# 2. Flow explains when some flow form on measured flow beats that best form by at least 10
#    degC-days.
# 3. A reach can use it when some flow form on segment_pick flow beats it by at least 10.
# 4. A flow form qualifies when it beats it by at least 10 on measured flow and on segment_pick
#    flow alike. The reach model (#214) starts from the qualifying form with the lowest
#    segment_pick score, the one with fewer parameters when two are equal at one decimal. With
#    none, it starts from the best form without flow, which is a2s_5 only when a2s_5 beats a2s_3
#    by at least 10.
# 5. A difference exactly on 10 counts.
#
# Printed beside the rule and deciding nothing: daily RMSE and bias; gauge_normal, segment_routed
# and segment_balance as published, on the read station-years they have; every form fitted to the
# whole record
# (in sample), with a2s_3 on the baseline's truth years, which must give the baseline benchmark's
# 97.5 degC-days; held-out a2s_3 beside the hidden-season open-loop score of
# scripts/temp_fill_validate.R on the station-years both have; and the statistic by WSC
# sub-drainage, lake outlet, glacier cover and HYDAT's regulation flag.
#
# Recovery first. This script refuses to score unless data/checks/temp_flow_recover.txt is HEAD's
# copy, says PASS, and names the md5 of the code as this run loaded it. The recovery is
# scripts/temp_flow_recover.R: the forms fitted to stations simulated on real air and flow from
# known parameters.
# ---------------------------------------------------------------------------------------------

# Needs the inputs scripts/temp_flow_inputs.R cached (its tracked report names them), the frame,
# and the baseline's scores (<root>/temp_baseline/scores_<frame>.rds) and the fill validation's
# (<root>/temp_fill/validate_scores.rds) for the two lines held to them. Writes
# data/checks/temp_flow_20260717.txt, byte-identical on a rerun from its cache,
# <root>/temp_flow/scores_<inputs>_<code>.rds.

lib_md5 <- tools::md5sum("scripts/temp_flow_lib.R")
source("scripts/temp_flow_lib.R")
code_pre <- tf_code_begin(lib_md5)
devtools::load_all(quiet = TRUE)
source("scripts/temp_baseline_lib.R")
source("scripts/temp_flow_forms.R")
source("scripts/temp_flow_rule.R")
tb_take("scripts/temp_fill_validate.R", "gsdd_year", globalenv())
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- tf_root()
code <- tf_code_loaded(code_pre)
fr <- tb_frame_read(file.path(root, "temp_baseline"))
inp <- tf_inputs_read(fr$key, root)
st <- fr$stations

# ---- recovery first ------------------------------------------------------------------------------
f_rec <- file.path("data", "checks", "temp_flow_recover.txt")
if (!file.exists(f_rec)) stop(f_rec, " is missing: run scripts/temp_flow_recover.R", call. = FALSE)
if (!tb_committed(f_rec)) stop(f_rec, " is not committed as it stands: commit the recovery run first", call. = FALSE)
rec <- readLines(f_rec)
if (!identical(sub("^code: ", "", grep("^code: ", rec, value = TRUE)), code)) {
  stop("the code a score depends on changed since the recovery ran: run scripts/temp_flow_recover.R again", call. = FALSE)
}
if (!identical(sub("^inputs: ", "", grep("^inputs: ", rec, value = TRUE)), inp$id)) {
  stop("the recovery ran on other inputs", call. = FALSE)
}
if (!identical(utils::tail(rec, 1), "Recovery: PASS")) stop("the recovery did not pass", call. = FALSE)

# ---- every form, held out and in sample -------------------------------------------------------------
rs <- tf_read_years(inp, fr$truth)
f_scores <- file.path(root, "temp_flow", sprintf("scores_%s_%s_%s.rds", fr$key, inp$id, substr(code, 1, 10)))
if (file.exists(f_scores)) {
  sc <- readRDS(f_scores)
  stamp("scores from ", f_scores)
} else {
  thetas_of <- function(s) lapply(inp$flow[[s]]$inputs[intersect(tf_inputs, names(inp$flow[[s]]$inputs))], tf_theta)
  held_jobs <- lapply(sort(unique(rs$station_number)), function(s) {
    list(s = s, insample = FALSE, years = rs$year[rs$station_number == s])
  })
  ins_jobs <- lapply(st$station_number, function(s) {
    list(s = s, insample = TRUE, years = fr$truth$year[fr$truth$station_number == s])
  })
  jobs <- c(held_jobs, ins_jobs)
  jobs <- lapply(jobs, function(j) c(j, list(z = inp$series[[j$s]], thetas = thetas_of(j$s))))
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
  stamp(length(held_jobs), " stations held out and ", length(ins_jobs), " in sample, on ", length(cl), " workers")
  out <- parallel::parLapplyLB(cl, jobs, function(j) {
    r <- tf_station_scores(j$z, j$thetas, j$years, gsdd_year, insample = j$insample)
    cbind(station_number = j$s, insample = j$insample, r)
  })
  parallel::stopCluster(cl)
  sc <- do.call(rbind, out)
  rownames(sc) <- NULL
  tf_code_same(code)
  saveRDS(sc, f_scores)
  stamp("wrote ", f_scores)
}

# ---- the rule ------------------------------------------------------------------------------------------
need <- c(paste(tf_noflow, "none"), paste(tf_flow, tf_measured), paste(tf_flow, tf_modelled))
held <- sc[!sc$insample, ]
short <- unique(held[is.na(held$form), c("station_number", "year")])
stat <- tf_statistic(held[!is.na(held$form), ], need)
scores <- stat$scores
verdict <- tf_verdict(scores[scores$run %in% need, c("form", "input", "gsdd_mae")])
d <- stat$data
daily <- do.call(rbind, lapply(split(d, d$run), function(x) {
  data.frame(run = x$run[1], station_years = nrow(x), rmse = mean(x$rmse), bias = mean(x$bias),
             gsdd_bias = mean(x$err))
}))
tab <- merge(scores[c("run", "stations", "gsdd_mae")], daily, by = "run")
ord <- c(need, setdiff(paste(rep(tf_flow, length(tf_inputs)), rep(tf_inputs, each = length(tf_flow))), need))
tab <- tab[order(match(tab$run, ord)), ]
rownames(tab) <- NULL

# ---- in sample: a2s_3 on the baseline's truth years must give the baseline's benchmark ----------------
ins <- sc[sc$insample & sc$form == "a2s_3", ]
ins_stat <- tb_statistic(transform(ins, run = "a2s_3"), "a2s_3")
bl <- readRDS(file.path(root, "temp_baseline", sprintf("scores_%s.rds", fr$key)))
stopifnot(length(ins_stat$paired) == nrow(fr$truth),
          isTRUE(all.equal(unname(ins_stat$statistic), bl$benchmark, tolerance = 1e-10)))
ins_read <- sc[sc$insample & paste(sc$station_number, sc$year) %in% stat$paired, ]
ins_tab <- tf_statistic(ins_read[!is.na(ins_read$form), ], need)$scores
ins_tab <- ins_tab[ins_tab$run %in% need, c("run", "stations", "gsdd_mae")]
ins_tab <- ins_tab[order(match(ins_tab$run, need)), ]

# ---- held-out a2s_3 against the fill validation's hidden season -----------------------------------------
hs <- readRDS(file.path(root, "temp_fill", "validate_scores.rds"))
hs <- hs[hs$shape == "season" & hs$method == "open", ]
h3 <- held[held$form %in% "a2s_3", ]
common <- intersect(paste(hs$station_number, hs$year), paste(h3$station_number, h3$year))
e_hs <- hs$gsdd_err[match(common, paste(hs$station_number, hs$year))]
e_h3 <- (h3$gsdd - h3$gsdd_obs)[match(common, paste(h3$station_number, h3$year))]
ok_hs <- !is.na(e_hs) & !is.na(e_h3)

# ---- breakdowns -----------------------------------------------------------------------------------------
bs <- stat$by_station[, need, drop = FALSE]
cls <- st[match(rownames(bs), st$station_number), ]
breakdown <- function(class) {
  out <- do.call(rbind, lapply(sort(unique(class)), function(g) {
    data.frame(class = g, stations = sum(class == g), t(colMeans(bs[class == g, , drop = FALSE])), check.names = FALSE)
  }))
  names(out) <- sub(" none$", "", sub(" measured$", ".m", sub(" segment_pick$", ".p", names(out))))
  out
}
bd <- list(
  "WSC sub-drainage" = breakdown(substr(cls$station_number, 1, 3)),
  "lake outlet" = breakdown(ifelse(cls$lake %in% TRUE, "lake outlet", "not a lake outlet")),
  "glacier cover of the upstream area" = breakdown(ifelse(cls$glacier > 0, "some", "none")),
  "HYDAT regulation flag" = breakdown(cls$regulated))

# ---- report ----------------------------------------------------------------------------------------------
fmt <- function(x, digits = 4) utils::capture.output(print(x, row.names = FALSE, digits = digits))
lines <- c(
  "air2stream with discharge at the gauges (#325): held-out GSDD error by form and flow input",
  sprintf("frame: %s", fr$key),
  sprintf("inputs: %s", inp$id),
  sprintf("code: %s", code),
  sprintf("gsdd %s", utils::packageVersion("gsdd")),
  "",
  "## The read set",
  attr(rs, "text"),
  sprintf("held out with fewer than %d observed days left: %d station-years", tf_min_days, nrow(short)),
  sprintf("read by the statistic: %d station-years at %d stations", length(stat$paired),
          length(unique(sub(" [0-9]+$", "", stat$paired)))),
  "",
  "## Held-out scores (GSDD error in degC-days; daily RMSE and bias in degC)",
  "gsdd_mae is the rule's statistic: the mean over stations of each station's mean absolute GSDD error;",
  "a run with fewer stations is scored on the read station-years it has a value for",
  fmt(tab), "",
  "## The rule's outcome", verdict$text, "",
  "## Context, deciding nothing",
  sprintf(paste("in sample (each form fitted to the whole record): a2s_3 on the baseline's %d truth years at %d",
                "stations %.1f degC-days, the baseline benchmark's"), length(ins_stat$paired),
          nrow(ins_stat$by_station), ins_stat$statistic),
  "in sample, on the read station-years:", fmt(ins_tab),
  sprintf(paste("held-out a2s_3 against scripts/temp_fill_validate.R's hidden-season open loop on the %d",
                "station-years both score: GSDD MAE %.1f and %.1f degC-days; largest difference in a year's error %.2g"),
          sum(ok_hs), mean(abs(e_h3[ok_hs])), mean(abs(e_hs[ok_hs])), max(abs(e_h3[ok_hs] - e_hs[ok_hs]))),
  "",
  unlist(lapply(names(bd), function(k) {
    c(sprintf("## GSDD MAE by station, by %s (degC-days; .m measured flow, .p segment_pick flow)", k), fmt(bd[[k]]), "")
  })))
writeLines(lines, file.path("data", "checks", sprintf("temp_flow_%s.txt", tf_release)))
cat(lines, sep = "\n")
