# The flow series air2stream's discharge forms run on (#325), one set per station of the
# whole-station baseline's frame, on the calendar the baseline runs each station on. Built once and
# cached; scripts/temp_flow_recover.R and scripts/temp_flow.R read the cache.
#
#   WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_flow_inputs.R
#
# Needs the frame and its archive caches (<root>/temp_baseline/, <root>/temp_fill/), HYDAT
# 20260717 in wet's cache, the published discharge build over HTTPS (segment_daily and its
# manifest), the published build's fit with its held-out files under
# <root>/temp_flow/fit_<run>_<release>/ (tf_fit_read()), and an fwapg for the segments' watershed
# groups (WET_PG*). Writes <root>/temp_flow/inputs_<key>.rds and
# data/checks/temp_flow_inputs_20260717.txt, byte-identical on a rerun from the cache.

lib_md5 <- tools::md5sum("scripts/temp_flow_lib.R")
source("scripts/temp_flow_lib.R")
code_md5 <- unname(tools::md5sum(tf_inputs_code))   # before anything else is loaded
if (anyNA(code_md5) || !identical(code_md5[[1]], unname(lib_md5))) {
  stop("scripts/temp_flow_lib.R changed between its hash and its source(), or a file is missing", call. = FALSE)
}
devtools::load_all(quiet = TRUE)
source("scripts/temp_baseline_lib.R")
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- tf_root()

fr <- tb_frame_read(file.path(root, "temp_baseline"))
st <- fr$stations
catalog <- wet_catalog()
fit <- tf_fit_read(catalog, root)
stopifnot(identical(tf_inputs_code[[1]], "scripts/temp_flow_lib.R"))
key <- substr(wet:::wet_md5_text(c(fr$key, tf_release, format(tf_flow_to), attr(catalog, "built"), fit$md5,
                                   code_md5)), 1, 10)
dir.create(file.path(root, "temp_flow"), showWarnings = FALSE)
f_cache <- file.path(root, "temp_flow", sprintf("inputs_%s.rds", key))

if (file.exists(f_cache)) {
  inp <- readRDS(f_cache)
  stamp("inputs from ", f_cache)
} else {
  # ---- each station's calendar, air and water, as the baseline runs it -----------------------------
  water <- readRDS(file.path(root, "temp_fill", "water_2002_2025.rds"))
  air <- readRDS(file.path(root, "temp_fill", "air_2002_2025.rds"))
  water <- water[water$station_number %in% st$station_number, ]
  air <- air[air$id %in% st$station_number, ]
  stamp("preparing ", nrow(st), " stations")
  prep <- wet:::wet_fill_prepare(water, air, stats::setNames(substr(st$station_number, 1, 3), st$station_number),
                                 NULL, NULL, 365, 0.1^2)
  stopifnot(all(st$station_number %in% prep$fit_st))
  own <- t(vapply(st$station_number, function(s) prep$open[[s]]$par, numeric(3)))
  stopifnot(isTRUE(all.equal(unname(own), unname(as.matrix(fr$fit[c("a1", "a2", "a3")])), tolerance = 1e-12)))
  series <- lapply(prep$series[st$station_number], function(z) z[c("date", "a", "y")])

  # ---- measured flow -----------------------------------------------------------------------------------
  stamp("reading measured flow")
  # a source that fails to read is a warning in wet_station_daily(); here it stops the build, so a
  # cache never holds a record short of a source
  q <- withCallingHandlers(
    wet_station_daily(st$station_number, hydat = wet:::wet_hydat(tf_release), to = tf_flow_to,
                      sources = tf_flow_sources),
    warning = function(w) if (grepl("^source .* skipped", conditionMessage(w))) stop(conditionMessage(w), call. = FALSE))
  q <- q[!is.na(q$q_m3s), ]
  q <- q[order(q$station_number, q$date, method = "radix"), ]
  flow_md5 <- wet:::wet_md5_text(paste(q$station_number, format(q$date), sprintf("%.17g", q$q_m3s), q$source))
  # a record with no day above 0 (a level gauge's provisional discharge, for one) is not a flow record
  zero <- setdiff(unique(q$station_number), unique(q$station_number[q$q_m3s > 0]))
  q <- q[!q$station_number %in% zero, ]
  q_by <- split(q[c("date", "q_m3s", "source")], factor(q$station_number, levels = st$station_number))

  # ---- published segment days ---------------------------------------------------------------------------
  conn <- DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"), port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"), user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10
  )
  grp <- tf_groups(conn, st$linear_feature_id)
  DBI::dbDisconnect(conn)
  stamp("reading segment_daily for ", length(unique(grp)), " watershed groups")
  # The build is overwritten in place, parts before the manifest: the parts read are held to the
  # manifest before and after the read (as scripts/vignette_data_lib.R's vd_verify()), and the
  # manifest must not move during it.
  parts <- catalog[catalog$dataset == "discharge/fwa/v1/segment_daily" & catalog$scenario == "historical" &
                     catalog$code %in% grp, ]
  stopifnot(nrow(parts) > 0)
  verify <- function() {
    v <- wet:::wet_catalog_verify(parts)
    if (!all(v$ok)) {
      stop("published parts do not match their manifest: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "),
           call. = FALSE)
    }
  }
  verify()
  days <- wet_segment_daily(NULL, st$linear_feature_id, groups = sort(unique(grp)), catalog = catalog)
  verify()
  if (!identical(attr(wet_catalog(), "built"), attr(catalog, "built"))) {
    stop("the discharge build changed while its parts were read: run this again", call. = FALSE)
  }
  days <- days[order(days$linear_feature_id, days$source, days$doy, method = "radix"), ]
  days_md5 <- wet:::wet_md5_text(paste(sprintf("%.0f", days$linear_feature_id), days$source, days$doy,
                                       sprintf("%.17g", days$q_m3s), days$pick))
  seg <- tf_segment_days(days, st$linear_feature_id)
  held <- tf_balance_heldout(fit, st$station_number)
  calib <- st$station_number %in% fit$cv$station_number

  # The published balance at a calibration gauge against the same recipe in sample (its observed
  # shares on its observed weights): how far each is from the gauge's own shape, on theta's scale.
  ins <- matrix(NA_real_, nrow(st), 365)
  i <- match(st$station_number, fit$cv$station_number)
  j <- match(st$station_number, fit$shape$station_number)
  ok <- !is.na(i) & !is.na(j)
  ins[ok, ] <- fit$cv$obs_share[i[ok], wet:::wet_doy_month(), drop = FALSE] * fit$shape$w_obs[j[ok], , drop = FALSE]
  own_gap <- vapply(seq_len(nrow(st)), function(k) {
    b <- seg[[k]]$balance
    if (!ok[k] || is.null(b)) return(NA_real_)
    max(abs(b / mean(b) - ins[k, ] / mean(ins[k, ])))
  }, numeric(1))

  # ---- every input on every calendar ---------------------------------------------------------------------
  flow <- lapply(seq_len(nrow(st)), function(k) {
    cal <- series[[k]]$date
    d <- tf_doy(cal)
    m <- q_by[[k]]
    out <- list(group = grp[k], pick = seg[[k]]$pick, calibration = calib[k], own_gap = own_gap[k],
                rebuilt = FALSE, inputs = list())
    if (nrow(m)) {
      nm <- tf_normal(m$date, m$q_m3s)
      ms <- tf_measured_series(cal, m$date, m$q_m3s, nm)
      out$inputs$measured <- ms$q
      out$how <- ms$how
      out$inputs$gauge_normal <- as.numeric(nm)[d]
      out$normal_basis <- attr(nm, "basis")
      out$normal_years <- attr(nm, "years")
      out$flow_sources <- sort(unique(m$source))
    }
    if (!is.null(seg[[k]]$routed)) out$inputs$segment_routed <- seg[[k]]$routed[d]
    if (!is.null(seg[[k]]$balance)) out$inputs$segment_balance <- seg[[k]]$balance[d]
    pk <- seg[[k]]$pick
    if (identical(pk, "wet_balance") && calib[k]) {
      if (anyNA(held[k, ])) stop(st$station_number[k], " is a calibration gauge with no held-out days", call. = FALSE)
      out$inputs$segment_pick <- held[k, d]
      out$rebuilt <- TRUE
    } else if (identical(pk, "wet_balance")) {
      out$inputs$segment_pick <- out$inputs$segment_balance
    } else if (identical(pk, "pcic_routed")) {
      out$inputs$segment_pick <- out$inputs$segment_routed
    }
    out
  })
  names(flow) <- st$station_number
  inp <- list(key = key, id = tf_inputs_id(key, flow_md5, days_md5), flow_md5 = flow_md5,
              days_md5 = days_md5, frame = fr$key, zero_flow = zero, release = tf_release, built = attr(catalog, "built"), fit = fit$run,
              fit_md5 = fit$md5, code = code_md5, series = series, own = own, flow = flow)
  if (!identical(unname(tools::md5sum(tf_inputs_code)), code_md5)) {
    stop("a file tf_inputs_code names changed while this ran: nothing was written, run it again", call. = FALSE)
  }
  saveRDS(inp, f_cache)
  stamp("wrote ", f_cache)
}

# ---- coverage --------------------------------------------------------------------------------------------
flow <- inp$flow
has <- function(x) vapply(flow, function(f) !is.null(f$inputs[[x]]), logical(1))
truth <- fr$truth
season_normal <- tf_season_normal(inp, truth)
flow_ok <- !is.na(season_normal) & season_normal <= tf_season_normal_max
pick <- vapply(flow, function(f) f$pick, character(1))
rebuilt <- vapply(flow, function(f) f$rebuilt, logical(1))
calib <- vapply(flow, function(f) f$calibration, logical(1))
gap <- vapply(flow, function(f) f$own_gap, numeric(1))
basis <- vapply(flow, function(f) if (is.null(f$normal_basis)) "no measured flow" else f$normal_basis, character(1))
how_all <- unlist(lapply(flow, function(f) f$how))
tab <- function(x) {
  t <- table(x, useNA = "ifany")
  paste(sprintf("%s %d", names(t), as.integer(t)), collapse = "; ")
}
yr25 <- truth$year == 2025
lines <- c(
  "Flow inputs for air2stream's discharge forms (#325), on the whole-station baseline's frame",
  sprintf("frame: %s", inp$frame),
  sprintf("inputs: %s", inp$key),
  sprintf("inputs id (with the md5s of the measured flow and the segment days as read): %s", inp$id),
  sprintf("HYDAT %s, then provisional, to %s; discharge build %s, fit run %s", inp$release, format(tf_flow_to),
          inp$built, inp$fit),
  "",
  "## Stations",
  sprintf("stations %d; with measured flow %d; with a segment_pick value %d; routed %d; balance %d",
          length(flow), sum(has("measured")), sum(has("segment_pick")), sum(has("segment_routed")),
          sum(has("segment_balance"))),
  sprintf("left out as no flow record (no day above 0): %s",
          if (length(inp$zero_flow)) paste(inp$zero_flow, collapse = ", ") else "none"),
  sprintf("gauge normal basis: %s", tab(basis)),
  sprintf("pick at the station's segment: %s", tab(ifelse(is.na(pick), "none", pick))),
  sprintf("balance calibration gauges %d; pick the balance there, rebuilt held out for segment_pick %d",
          sum(calib), sum(rebuilt)),
  sprintf(paste("published balance at a calibration gauge against its own observed shares and shape (theta scale,",
                "largest daily difference): within 1e-6 at %d of %d; median %.3g"),
          sum(gap < 1e-6, na.rm = TRUE), sum(!is.na(gap)), stats::median(gap, na.rm = TRUE)),
  sprintf("measured series, every station's calendar days: %s", tab(how_all)),
  sprintf("stations by the sources their measured flow came from: %s",
          tab(vapply(flow, function(f) if (is.null(f$flow_sources)) "none" else paste(f$flow_sources, collapse = " and "),
                     character(1)))),
  "",
  "## Truth station-years",
  sprintf("truth years %d (2025: %d); with measured flow %d; season at most %d %% from the normal %d (2025: %d)",
          nrow(truth), sum(yr25), sum(!is.na(season_normal)), round(100 * tf_season_normal_max), sum(flow_ok),
          sum(flow_ok & yr25)),
  sprintf("and with a segment_pick value %d at %d stations", sum(flow_ok & has("segment_pick")[truth$station_number]),
          length(unique(truth$station_number[flow_ok & has("segment_pick")[truth$station_number]]))),
  sprintf("season share from the normal, among years with measured flow: %s",
          tab(cut(season_normal[!is.na(season_normal)], c(-Inf, 0, 0.1, 0.5, 1),
                  labels = c("none", "up to 10 %", "10 to 50 %", "over 50 %")))))
writeLines(lines, file.path("data", "checks", sprintf("temp_flow_inputs_%s.txt", tf_release)))
cat(lines, sep = "\n")
